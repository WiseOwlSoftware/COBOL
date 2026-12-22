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
/// ⛔ THE EMIT TREE'S OWN CHECK (kb/Work PB6838, PB6848; the plan's section 3, D7): what the IL emitter would otherwise discover as a corrupt image, found in the tree, in the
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
        var declared = new Dictionary<string, TypeDecl>(StringComparer.Ordinal);
        foreach (var type in module.Declaration.Types) Declare(type, null, declared, findings);
        var all = new DeclaredTypes(declared, scope: null);
        EmitDeclarationChecker.Check(all, module.Declaration, findings);
        DeclarationConstants(module.Declaration.AssemblyAttributes, all, findings, "module " + module.Declaration.Name);
        foreach (var (qualified, type) in declared)
        {
            var types = all.In(qualified);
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

        HashSet<string> ooTypes = module.OoTypes.IsDefault ? [] : [.. module.OoTypes.Select(t => t.Name)];
        var shape = new ShapeWalker(all, ooTypes, findings);
        shape.Walk(module.Declaration, "module " + module.Declaration.Name);
        foreach (var unit in module.Units)
        {
            shape.Walk(unit.Body, "unit " + unit.Name, unit.SelfType);
            new EmitBodyChecker(all.In(unit.SelfType), findings, "unit " + unit.Name, selfType: null, method: null, ooTypes).CheckBody(unit.Body);
        }
        foreach (var (qualified, type) in declared)
        {
            var types = all.In(qualified);
            foreach (var method in type.Methods.Where(m => m.Slot != MethodSlot.Abstract).Concat(type.Properties.Select(EmitDeclarationChecker.Getter)).Concat(type.Constructors.Select(EmitDeclarationChecker.AsMethod))
                .Concat(type.StaticConstructors.Select(EmitDeclarationChecker.AsMethod)))
                new EmitBodyChecker(types, findings, qualified + "." + method.Name, qualified, method, ooTypes).CheckBody(method.Body);
            // a constructor's base call reads its parameters and no instance (rule D23): checked against a static method of them
            foreach (var ctor in type.Constructors.Where(c => c.Base is not null))
                new EmitBodyChecker(types, findings, qualified + "." + ConstructorDecl.MetadataName + "(base)", qualified, EmitDeclarationChecker.AsMethod(ctor) with { IsStatic = true }, ooTypes)
                    .CheckBaseConstructorCall(ctor.Base!);
        }
        return [.. findings];
    }

    /// <summary>Check <paramref name="module"/> and throw an <see cref="EmitTreeCheckException"/> naming every finding.</summary>
    public static void CheckOrThrow(EmitModule module)
    {
        var findings = Check(module);
        if (!findings.IsEmpty) throw new EmitTreeCheckException(findings);
    }

    /// <summary>⛔ D18 (kb/Work PB6879): a field's initializer is checked as an expression of no method: of the field's type, naming no <c>this</c>, parameter or local. The findings
    /// that are no body rule's (B1, B2) are stated as the rule's.</summary>
    private static void CheckInitializer(DeclaredTypes types, List<EmitTreeFinding> findings, string qualified, FieldDecl field, EmitExpr initializer)
    {
        var own = new List<EmitTreeFinding>();
        new EmitBodyChecker(types, own, qualified + "." + field.Name, qualified, method: null).CheckInitializer(field, initializer);
        foreach (var finding in own) findings.Add(finding.Message.StartsWith('B') ? finding : finding with { Message = "D18: " + finding.Message });
    }

    /// <summary>The constants a declaration holds (attribute arguments, a field's value, a parameter's default) obey the body's constant rule.</summary>
    private static void DeclarationConstants(ImmutableArray<AttributeUse> attributes, DeclaredTypes types, List<EmitTreeFinding> findings, string where)
    {
        if (attributes.IsDefault) return;
        foreach (var attribute in attributes)
            foreach (var argument in attribute.PositionalArgs.Concat(attribute.NamedArgs.Select(n => n.Value)))
                AttributeArgumentConstants(argument, types, findings, where);
    }

    /// <summary>The constants of one attribute argument: the constant itself, or each element of an array argument (kb/Work PB6912); any other expression is D15's.</summary>
    private static void AttributeArgumentConstants(EmitExpr argument, DeclaredTypes types, List<EmitTreeFinding> findings, string where)
    {
        if (argument is Constant constant) DeclaredConstant(constant, types, findings, where);
        else if (argument is ArrayInit array)
            foreach (var element in array.Elements.OfType<Constant>()) DeclaredConstant(element, types, findings, where);
    }

    /// <summary>The constants of a parameter list: each parameter's default and its attributes' arguments.</summary>
    private static void ParameterConstants(ImmutableArray<ParameterDecl> parameters, DeclaredTypes types, List<EmitTreeFinding> findings, string where)
    {
        foreach (var parameter in parameters)
        {
            if (parameter.DefaultValue is { } constant) DeclaredConstant(constant, types, findings, where);
            DeclarationConstants(parameter.Attributes, types, findings, where + "(" + parameter.Name + ")");
        }
    }

    private static void DeclaredConstant(Constant constant, DeclaredTypes types, List<EmitTreeFinding> findings, string where)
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
    private sealed class ShapeWalker(DeclaredTypes types, HashSet<string> ooTypes, List<EmitTreeFinding> findings) : IEmitShapeSink
    {
        public bool DescribesScalars => true;

        private readonly record struct Frame(string Kind, EmitFamily Family, StatementSpan? Span, string Where, string? Scope);

        private readonly Stack<Frame> _stack = new();
        private string _root = "";
        private string? _rootScope;

        /// <summary>Walk <paramref name="node"/>, which stands inside the type whose key is <paramref name="scope"/>, or in no type.</summary>
        public void Walk(object node, string root, string? scope = null)
        {
            (_root, _rootScope) = (root, scope);
            EmitShape.Describe(node, this);
        }

        public void Begin(string kind)
        {
            var top = _stack.Count > 0 ? _stack.Peek() : new Frame("", EmitFamily.None, null, _root, _rootScope);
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
                    top = top with
                    {
                        Where = top.Where + "." + declared,
                        Scope = top.Kind is not nameof(TypeDecl) ? top.Scope : top.Scope is null ? declared : top.Scope + "." + declared,
                    };
                    break;
                case ("QualifiedName", string qualified) when top.Kind == nameof(ModuleType):
                    if (!types.In(top.Scope).ContainsKey(qualified) && !ooTypes.Contains(qualified)) findings.Add(new(top.Family, top.Span, top.Where, $"the module declares no type '{qualified}'"));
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

        public void ScalarItem(object? value) { }
    }
}
