// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>One defect <see cref="EmitTreeChecker"/> found: the family that built the node, the COBOL statement it belongs to, where in the module it is and what is wrong.</summary>
/// <param name="Family">The <see cref="EmitNode.Origin"/> of the node the finding names.</param>
/// <param name="Span">The COBOL statement the node lies in, or null outside every <see cref="StatementScope"/>.</param>
/// <param name="Where">The declaration it lies in, <c>Type.Method</c>, or the unit's name.</param>
/// <param name="Message">What is wrong, in terms of the tree's own rules.</param>
public sealed record EmitTreeFinding(EmitFamily Family, StatementSpan? Span, string Where, string Message)
{
    /// <inheritdoc/>
    public override string ToString() =>
        $"[{Family}] {Where}{(Span is null ? "" : $" ({Span.File}:{Span.Line})")}: {Message}";
}

/// <summary>The tree failed its check: an internal error of the lowering, never of the COBOL program (kb/Work PB6838).</summary>
public sealed class EmitTreeCheckException(ImmutableArray<EmitTreeFinding> findings)
    : InvalidOperationException($"the emit tree failed its check, {findings.Length} finding(s): {string.Join(" | ", findings.Take(5))}")
{
    /// <summary>Every finding.</summary>
    public ImmutableArray<EmitTreeFinding> Findings { get; } = findings;
}

/// <summary>
/// ⛔ THE EMIT TREE'S OWN CHECK (kb/Work PB6838, PB6848; the plan's section 3, D7): what the IL printer would otherwise discover as a corrupt image, found in the tree, in the
/// lowering's terms. It checks that
/// <list type="bullet">
/// <item>every node carries a family (<see cref="EmitNode.Origin"/> is not <see cref="EmitFamily.None"/>) and every <see cref="ModuleType"/> names a declared type or an object type the module does not declare (<see cref="EmitModule.OoTypes"/>);</item>
/// <item>every type and member declaration obeys the declaration rules C# and ECMA-335 Partition II state that the narrowed declaration node set can break
/// (<see cref="EmitDeclarationChecker"/>, its rule table D1-D18 and B1: names, interface lists, static classes, signatures, record structs, layout, declared types,
/// parameters, constants, accessibility, attributes), and every body names a module member as it is declared (B1);</item>
/// <item>argument types equal parameter types, a store's value equals its place's type, every operator takes the operands <see cref="EmitOperators"/> admits and yields
/// the type it gives (so a narrowing store needs its <see cref="Conversion"/>: the tree has no implicit conversion), every conversion has the operands its kind
/// states, one marked implicit stands only at a typed target (B2), and every constant, in a body or a declaration, holds a value of its type;</item>
/// <item>every <see cref="Goto"/> names a label of an enclosing block of its own method body and does not leave a <c>finally</c>, a <see cref="Return"/> does not either, and a
/// <see cref="Rethrow"/> lies in a catch;</item>
/// <item>every local is declared once, used only inside the block that declares it, and definitely assigned where it is read;</item>
/// <item>every closure variable is reached through the environment that holds it.</item>
/// </list>
/// It never throws on a defective tree: it reports, computing every node's type itself (a node's own <c>Type</c> is defined only on a tree that passes).
/// <see cref="CheckOrThrow"/> is the mode a test host runs on every compile: <c>Lowerer.Lower</c> runs it when the host sets the AppContext switch
/// <see cref="TestHostSwitch"/>, which <c>tests/Directory.Build.props</c> sets for every test project (the plan's D7).
/// </summary>
public static class EmitTreeChecker
{
    /// <summary>The AppContext switch under which <c>Lowerer.Lower</c> checks every module it lowers in throwing mode: set by the test hosts, never by the product.</summary>
    public const string TestHostSwitch = "WiseOwl.Cobol.Lowering.CheckEmitTree";

    /// <summary>Whether this process asked for the check on every lowering (<see cref="TestHostSwitch"/>).</summary>
    public static bool CheckedOnEveryLowering => AppContext.TryGetSwitch(TestHostSwitch, out bool on) && on;

    /// <summary>Every defect of <paramref name="module"/>; empty when the tree is sound.</summary>
    public static ImmutableArray<EmitTreeFinding> Check(EmitModule module)
    {
        var findings = new List<EmitTreeFinding>();
        var types = new Dictionary<string, TypeDecl>(StringComparer.Ordinal);
        foreach (var type in module.Declaration.Types) Declare(type, null, types, findings);
        EmitDeclarationChecker.Check(types, module.Declaration, findings);
        DeclarationConstants(module.Declaration.AssemblyAttributes, types, findings, "module " + module.Declaration.Name);
        foreach (var (qualified, type) in types)
        {
            DeclarationConstants(type.Attributes, types, findings, qualified);
            foreach (var constant in type.Constants) DeclaredConstant(constant.Value, types, findings, qualified + "." + constant.Name);
            foreach (var field in type.Fields)
            {
                DeclarationConstants(field.Attributes, types, findings, qualified + "." + field.Name);
                if (field.Initializer is { } initializer) CheckInitializer(types, findings, qualified, field, initializer);
            }
            foreach (var ctor in type.Constructors)
                ParameterConstants(ctor.Parameters, types, findings, qualified + "." + ConstructorDecl.MetadataName);
            foreach (var method in type.Methods)
            {
                DeclarationConstants(method.Attributes, types, findings, qualified + "." + method.Name);
                DeclarationConstants(method.ReturnAttributes, types, findings, qualified + "." + method.Name + "(return)");
                ParameterConstants(method.Parameters, types, findings, qualified + "." + method.Name);
            }
        }

        HashSet<string> ooTypes = module.OoTypes.IsDefault ? [] : [.. module.OoTypes];
        // a record struct still declared as text is a name the module declares, which the shape walk resolves and nothing more (EmitModule.TextRecords)
        var shape = new ShapeWalker(types, [.. ooTypes, .. module.TextRecords.IsDefault ? [] : module.TextRecords], findings);
        shape.Walk(module.Declaration, "module " + module.Declaration.Name);
        foreach (var unit in module.Units)
        {
            shape.Walk(unit.Body, "unit " + unit.Name);
            new EmitBodyChecker(types, findings, "unit " + unit.Name, selfType: null, method: null, ooTypes).CheckBody(unit.Body);
            CheckFragments(shape, types, ooTypes, findings, "unit " + unit.Name);
        }
        foreach (var (qualified, type) in types)
        {
            foreach (var method in type.Methods.Where(m => m.Slot != MethodSlot.Abstract).Concat(type.Properties.Select(EmitDeclarationChecker.Getter)).Concat(type.Constructors.Select(EmitDeclarationChecker.AsMethod))
                .Concat(type.StaticConstructors.Select(EmitDeclarationChecker.AsMethod)))
                new EmitBodyChecker(types, findings, qualified + "." + method.Name, qualified, method, ooTypes).CheckBody(method.Body);
            // a constructor's base call reads its parameters and no instance (rule D23): checked against a static method of them
            foreach (var ctor in type.Constructors.Where(c => c.Base is not null))
                new EmitBodyChecker(types, findings, qualified + "." + ConstructorDecl.MetadataName + "(base)", qualified, EmitDeclarationChecker.AsMethod(ctor) with { IsStatic = true }, ooTypes)
                    .CheckBaseConstructorCall(ctor.Base!);
        }
        CheckFragments(shape, types, ooTypes, findings, "module " + module.Declaration.Name);
        return [.. findings];
    }

    /// <summary>⛔ The converted fragments the recordings met so far hold (<see cref="RecordedOperation.Node"/> and <see cref="RecordedOperation.Holes"/>; kb/Work PB6863): each
    /// is walked for its origins and checked as a fragment (<see cref="EmitBodyChecker.ForFragment"/>); a recording a fragment holds is queued and checked in its turn.</summary>
    private static void CheckFragments(ShapeWalker shape, Dictionary<string, TypeDecl> types, IReadOnlySet<string> ooTypes, List<EmitTreeFinding> findings, string where)
    {
        while (shape.TakeFragment() is { } fragment)
        {
            shape.WalkFragment(fragment, where);
            EmitBodyChecker.ForFragment(types, findings, where + " (fragment)", ooTypes).CheckFragment(fragment);
        }
    }

    /// <summary>Check <paramref name="module"/> and throw an <see cref="EmitTreeCheckException"/> naming every finding.</summary>
    public static void CheckOrThrow(EmitModule module)
    {
        var findings = Check(module);
        if (!findings.IsEmpty) throw new EmitTreeCheckException(findings);
    }

    /// <summary>⛔ D18 (kb/Work PB6879): a field's initializer is checked as an expression of no method: of the field's type, naming no <c>this</c>, parameter or local. The findings
    /// that are no body rule's (B1, B2) are stated as the rule's.</summary>
    private static void CheckInitializer(Dictionary<string, TypeDecl> types, List<EmitTreeFinding> findings, string qualified, FieldDecl field, EmitExpr initializer)
    {
        var own = new List<EmitTreeFinding>();
        new EmitBodyChecker(types, own, qualified + "." + field.Name, qualified, method: null).CheckInitializer(field, initializer);
        foreach (var finding in own) findings.Add(finding.Message.StartsWith('B') ? finding : finding with { Message = "D18: " + finding.Message });
    }

    /// <summary>The constants a declaration holds (attribute arguments, a field's value, a parameter's default) obey the body's constant rule.</summary>
    private static void DeclarationConstants(ImmutableArray<AttributeUse> attributes, Dictionary<string, TypeDecl> types, List<EmitTreeFinding> findings, string where)
    {
        if (attributes.IsDefault) return;
        foreach (var attribute in attributes)
            foreach (var argument in attribute.PositionalArgs.Concat(attribute.NamedArgs.Select(n => n.Value)))
                AttributeArgumentConstants(argument, types, findings, where);
    }

    /// <summary>The constants of one attribute argument: the constant itself, or each element of an array argument (kb/Work PB6912); any other expression is D15's.</summary>
    private static void AttributeArgumentConstants(EmitExpr argument, Dictionary<string, TypeDecl> types, List<EmitTreeFinding> findings, string where)
    {
        if (argument is Constant constant) DeclaredConstant(constant, types, findings, where);
        else if (argument is ArrayInit array)
            foreach (var element in array.Elements.OfType<Constant>()) DeclaredConstant(element, types, findings, where);
    }

    /// <summary>The constants of a parameter list: each parameter's default and its attributes' arguments.</summary>
    private static void ParameterConstants(ImmutableArray<ParameterDecl> parameters, Dictionary<string, TypeDecl> types, List<EmitTreeFinding> findings, string where)
    {
        foreach (var parameter in parameters)
        {
            if (parameter.DefaultValue is { } constant) DeclaredConstant(constant, types, findings, where);
            DeclarationConstants(parameter.Attributes, types, findings, where + "(" + parameter.Name + ")");
        }
    }

    private static void DeclaredConstant(Constant constant, Dictionary<string, TypeDecl> types, List<EmitTreeFinding> findings, string where)
    {
        if (EmitBodyChecker.ConstantProblem(constant, types) is { } problem) findings.Add(new(constant.Origin, null, where, problem));
    }

    private static void Declare(TypeDecl type, string? outer, Dictionary<string, TypeDecl> into, List<EmitTreeFinding> findings)
    {
        string qualified = ModuleTypeKeys.Of(type, outer);
        if (!into.TryAdd(qualified, type)) findings.Add(new(type.Origin, null, qualified, "D1: two types of the module have this name"));
        foreach (var nested in type.Nested) Declare(nested, qualified, into, findings);
    }

    /// <summary>The structural pass over everything the module holds: origins, and every type a node names. It reads each kind's state from <see cref="EmitShape"/>.</summary>
    private sealed class ShapeWalker(Dictionary<string, TypeDecl> types, HashSet<string> ooTypes, List<EmitTreeFinding> findings) : IEmitShapeSink
    {
        private readonly record struct Frame(string Kind, EmitFamily Family, StatementSpan? Span, string Where);

        private readonly Stack<Frame> _stack = new();
        private readonly Queue<EmitNode> _fragments = new();      // the converted nodes the recordings met hold, to be checked as fragments
        private string _root = "";
        private bool _inFragment;                                 // a fragment of unconverted text: the type its fields name may be the program class, which the module does not declare yet

        public void Walk(object node, string root)
        {
            _root = root;
            EmitShape.Describe(node, this);
        }

        /// <summary>The next converted node a recording held, or null.</summary>
        public EmitNode? TakeFragment() => _fragments.Count > 0 ? _fragments.Dequeue() : null;

        /// <summary>The structural pass over one fragment: its nodes' origins; a module type it names that the module does not declare is the text's (the program class is not a declaration until P2).</summary>
        public void WalkFragment(EmitNode fragment, string root)
        {
            _inFragment = true;
            try { Walk(fragment, root + " (fragment)"); }
            finally { _inFragment = false; }
        }

        public void Begin(string kind)
        {
            var top = _stack.Count > 0 ? _stack.Peek() : new Frame("", EmitFamily.None, null, _root);
            _stack.Push(top with { Kind = kind });
        }

        public void End() => _stack.Pop();

        public void Scalar(string name, object? value)
        {
            var top = _stack.Pop();
            switch (name, value)
            {
                case ("Origin", EmitFamily origin):
                    if (origin == EmitFamily.None) findings.Add(new(top.Family, top.Span, top.Where, $"a {top.Kind} was built outside every EmitBuilder.Family scope"));
                    top = top with { Family = origin };
                    break;
                case ("Name", string declared) when top.Kind is nameof(TypeDecl) or nameof(MethodDecl):
                    top = top with { Where = top.Where + "." + declared };
                    break;
                case ("QualifiedName", string qualified) when top.Kind == nameof(ModuleType):
                    if (!_inFragment && !types.ContainsKey(qualified) && !ooTypes.Contains(qualified)) findings.Add(new(top.Family, top.Span, top.Where, $"the module declares no type '{qualified}'"));
                    break;
                case ("Span", StatementSpan span): top = top with { Span = span }; break;
            }
            _stack.Push(top);
        }

        public void Child(string name, object? node)
        {
            if (node is not null) EmitShape.Describe(node, this);
        }

        public void BeginList(string name, int count) { }

        public void EndList() { }

        public void Item(object? node) => Child("", node);

        public void ScalarItem(object? value)
        {
            if (value is not RecordedOperation op) return;
            if (op.Node is not null) _fragments.Enqueue(op.Node);
            if (!op.Holes.IsDefaultOrEmpty)
                foreach (var hole in op.Holes) _fragments.Enqueue(hole);
        }
    }
}
