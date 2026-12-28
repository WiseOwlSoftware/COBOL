// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Globalization;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using static WiseOwl.Cobol.Backend.CSharp.Printing.CSharpText;

namespace WiseOwl.Cobol.Backend.CSharp.Printing;

/// <summary>
/// The C# printer's expressions and places. It prints a node from three sources and no per-node flag: the node's semantics, the spelling tables of the
/// printer (<see cref="CSharpTypeText"/>), and the precedence rule below.
/// <para><b>Precedence.</b> An operand of an operator, a conversion or a member access is parenthesized unless it is an atom (a constant, a place, a call, a construction); an
/// argument, an initializer and a statement's own expression is not. A conversion prints <c>(T)(operand)</c>.</para>
/// <para><b>Implicit conversions.</b> A <see cref="Conversion"/> marked <c>Implicit</c> prints as its operand, and only as the value of a typed target
/// (<see cref="Target"/>: a store, a local's initializer, a return, an array element), where C# applies that same conversion; the checker refuses one anywhere else, and the
/// printer throws on one met through any other arm, since printing nothing would let C# type the operand by its own type.</para>
/// <para>A node form the printer does not print throws <see cref="NotSupportedException"/>, so a lowering that starts building one fails its
/// own test at once, never prints something else.</para>
/// </summary>
internal sealed class CSharpExprPrinter(string? selfType, string? moduleNamespace = null, IReadOnlySet<string>? importedNamespaces = null, IReadOnlyDictionary<string, string>? importedTypes = null)
    : IEmitExprVisitor<CSharpText>, IEmitPlaceVisitor<CSharpText>
{
    /// <summary>The spelling of an explicit interface specifier: C# names the method that implements an interface member explicitly by the
    /// specifier as written, an alias qualifier included (<c>global::N.I.M</c> is the metadata name of <c>int global::N.I.M()</c>), while ECMA-335 II.22.27 names it by
    /// the interface's full name (<c>N.I.M</c>, what the IL emitter writes). So the specifier is the interface's simple name when the module imports its namespace
    /// (a module type never spells an imported type's simple name, <c>CsNames.ImportedTypeNames</c>), and its <see cref="CSharpTypeText"/> spelling otherwise.</summary>
    public string InterfaceSpecifier(EmitType type) => type is RuntimeType runtime ? InterfaceSpecifier(runtime) : CSharpTypeText.Of(type);

    /// <summary>A runtime interface as an explicit implementation names it: by its simple name where its namespace is imported, else in full.</summary>
    public string InterfaceSpecifier(RuntimeType type) =>
        importedNamespaces?.Contains(type.Type.Namespace) == true && !type.Type.Name.Contains('`', StringComparison.Ordinal) && !type.Type.Name.Contains('+', StringComparison.Ordinal)
            ? type.Type.Name : CSharpTypeText.Of(type);

    private PatternPrinter? _patterns;
    private MemberInitPrinter? _memberInits;

    /// <summary>What it prints stands before the file's imports (the assembly attributes): the types an attribute argument names, an enum constant's and an array's
    /// element, are spelled in full.</summary>
    public bool BeforeImports { get; init; }

    private string ArgumentType(EmitType type) => BeforeImports ? CSharpTypeText.BeforeImports(type) : CSharpTypeText.Of(type);

    /// <summary>The printer of code that stands in no type (a unit with no <see cref="EmitUnit.SelfType"/>).</summary>
    public static CSharpExprPrinter OutsideAnyType => new(null);

    /// <summary>The printer of a nested type's members: the same module, with the nested type <paramref name="name"/> of this printer's type as the type being
    /// printed. A bare name inside a nested type binds to the nested type's member first, so a static member is bare only when it is the nested type's own: a static member of
    /// the type that contains it (a RECURSIVE program's static data, read by a contained program's GLOBAL bridge of the same name) is qualified, never captured by the bridge.</summary>
    public CSharpExprPrinter Nested(string name) => new(selfType is null ? name : selfType + "." + name, moduleNamespace, importedNamespaces, importedTypes);

    /// <summary>The C# text of <paramref name="expression"/>.</summary>
    public string Print(EmitExpr expression) => Text(expression).Flat();

    /// <summary>The C# of <paramref name="expression"/>, as a part of a longer text.</summary>
    internal CSharpText Text(EmitExpr expression) => expression.Accept(this);

    /// <summary>The C# text of <paramref name="value"/> as the value of a typed target (a store, a local's initializer, a return, an array element): an implicit conversion
    /// there prints as its operand, since C# applies the same conversion at that position.</summary>
    public CSharpText Target(EmitExpr value) => value is Conversion { Implicit: true } c ? Text(c.Operand) : Text(value);

    /// <summary>The C# text of <paramref name="place"/>.</summary>
    public string Print(EmitPlace place) => Text(place).Flat();

    /// <summary>The C# of <paramref name="place"/>, as a part of a longer text.</summary>
    private CSharpText Text(EmitPlace place) => place.Accept(this);

    /// <summary>An operand: the text of <paramref name="expression"/>, parenthesized unless it is an atom (<see cref="IsAtom"/>).</summary>
    internal CSharpText Operand(EmitExpr expression)
    {
        var text = Text(expression);
        return IsAtom(expression) ? text : $"({text})";
    }

    /// <summary>Whether the C# of <paramref name="expression"/> binds tighter than every operator, a conversion and a member access. A negative numeric constant is not one
    /// (<c>-(-5L)</c>, never <c>--5L</c>).</summary>
    private static bool IsAtom(EmitExpr expression) => expression switch
    {
        Constant c => !IsNegativeNumber(c.Value),
        // a call of an operator method that prints as an infix or prefix operator (Int128's + - * and unary -, a comparison) is no atom
        Call { Target.Definition.Role: MethodRole.Operator, Receiver: null } call when ArithmeticSymbol(call.Target.Definition.Name) is not null
            || EqualitySymbol(call.Target.Definition.Name) is not null || call.Target.Definition.Name == "op_UnaryNegation" => false,
        DefaultValue or Load or Call or New or NewArray or ArrayInit or SpanInit or ObjectInit or ArrayLength or PostIncrement => true,
        _ => false,
    };

    private static bool IsNegativeNumber(object? value) => value switch
    {
        int i => i < 0,
        long l => l < 0,
        double d => double.IsNegative(d),
        float f => float.IsNegative(f),
        _ => false,
    };

    private static NotSupportedException Unbuilt(EmitNode node) =>
        new($"the C# printer prints no {node.GetType().Name} yet: the family package that first builds one adds its arm");

    // ── places ───────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    CSharpText IEmitPlaceVisitor<CSharpText>.Visit(LocalPlace n) => n.Local.Name;

    CSharpText IEmitPlaceVisitor<CSharpText>.Visit(ParamPlace n) => n.Name;

    // C# binds the bare name inside a local function to the enclosing method's parameter (a captured outer variable)
    CSharpText IEmitPlaceVisitor<CSharpText>.Visit(EnclosingParamPlace n) => n.Name;

    CSharpText IEmitPlaceVisitor<CSharpText>.Visit(ThisPlace n) => "this";

    /// <summary>A field of <c>this</c> prints by its name alone; another instance prints <c>instance.name</c>; a static field prints
    /// <c>Type.name</c>, or its name alone inside its own type (<see cref="EmitUnit.SelfType"/>).</summary>
    CSharpText IEmitPlaceVisitor<CSharpText>.Visit(FieldPlace n) => n.Instance switch
    {
        null when n.Field.DeclaringType is ModuleType m && IsSelf(m) => n.Field.Name,
        null => $"{StaticQualifier(n.Field.DeclaringType)}.{n.Field.Name}",
        Load { Place: ThisPlace } => n.Field.Name,
        var instance => Of($"{Receiver(instance)}.{n.Field.Name}"),
    };

    /// <summary>Whether <paramref name="type"/> is the type being printed: its qualified name is <see cref="EmitUnit.SelfType"/>, or the last of it when it is a nested type the tree
    /// names by its simple name (a record struct, <c>ModuleTypeKeys</c>).</summary>
    private bool IsSelf(ModuleType type) =>
        type.QualifiedName == selfType || selfType is not null && selfType.EndsWith("." + type.QualifiedName, StringComparison.Ordinal);

    /// <summary>The type a static member is reached through. A type nested in another module type (<c>Host.Record</c>) is rooted at the module's namespace
    /// (<c>global::Cobol.S.Host.Record</c>): an expression's first name finds a member of the enclosing type before a type, so a record member spelled like the host
    /// class would capture <c>Host</c> and the call would not bind. The same capture reaches a top-level type's static named from inside a nested type
    /// (<see cref="Nested"/>): the nested type's member spelled like the outer class hides it, so that qualifier is rooted too. A type in a type context (a declaration,
    /// <c>new</c>, a cast) finds only types and stays as written. A type of another module is always rooted (<see cref="CSharpTypeText.Of"/>: <c>global::Cobol.LIB.LEDGER</c>)
    /// and stays as written too; one that the module imports under an alias (an expansion in an assembly of its own) is rooted at the namespace it is imported from.</summary>
    private string StaticQualifier(EmitType declaring) =>
        moduleNamespace is not null && declaring is ModuleType { OfAnotherModule: false, QualifiedName: var name }
        && (name.Contains('.', StringComparison.Ordinal) || selfType?.Contains('.', StringComparison.Ordinal) == true)
            ? importedTypes?.GetValueOrDefault(name) ?? $"global::{moduleNamespace}.{name}"
            : CSharpTypeText.Of(declaring);

    /// <summary>The receiver of a member access: a struct's address (<see cref="AddressOf"/>, which the IL emitter takes as <c>ldflda</c>) is the struct's place, since C# reaches a member of a
    /// struct place by name; any other receiver is an operand.</summary>
    private CSharpText Receiver(EmitExpr receiver) => receiver switch
    {
        AddressOf address => Text(address.Place),
        // a lambda names no delegate type until it is converted to one: `new Func<bool>(() => …).Invoke()`
        Lambda lambda => Of($"new {CSharpTypeText.Of(lambda.Type)}({Text(lambda)})"),
        _ => Operand(receiver),
    };

    CSharpText IEmitPlaceVisitor<CSharpText>.Visit(ElementPlace n) => $"{Operand(n.Array)}[{Text(n.Index)}]";

    /// <summary>The place a by-reference value refers to prints as the value itself: a call that returns <c>ref T</c> is an lvalue in C#.</summary>
    CSharpText IEmitPlaceVisitor<CSharpText>.Visit(DerefPlace n) => Text(n.ByRef);

    /// <summary>The temporary that holds a value prints as the value: C# makes the temporary itself where a struct value's member is accessed (<c>__SegOf[__pc]</c>).</summary>
    CSharpText IEmitPlaceVisitor<CSharpText>.Visit(ValuePlace n) => Operand(n.Value);

    CSharpText IEmitPlaceVisitor<CSharpText>.Visit(CapturedPlace n) => n.Variable.Name;

    // ── expressions ──────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    CSharpText IEmitExprVisitor<CSharpText>.Visit(Constant n) => ConstantText.Of(n, ArgumentType);

    CSharpText IEmitExprVisitor<CSharpText>.Visit(DefaultValue n) => $"default({CSharpTypeText.Of(n.ValueType)})";

    CSharpText IEmitExprVisitor<CSharpText>.Visit(Load n) => Text(n.Place);

    CSharpText IEmitExprVisitor<CSharpText>.Visit(AddressOf n) => n.Kind switch
    {
        EmitRefKind.Ref => "ref " + Text(n.Place),
        EmitRefKind.Out => n.Declares ? "out var " + Text(n.Place) : "out " + Text(n.Place),
        EmitRefKind.In => "in " + Text(n.Place),
        _ => throw new InvalidOperationException("the address of a place is not a by-value reference"),
    };

    CSharpText IEmitExprVisitor<CSharpText>.Visit(Store n) => $"{Text(n.Place)} = {Target(n.Value)}";

    /// <summary>A call prints as the C# that names it: <c>Type.Method(args)</c> or <c>receiver.Method(args)</c>; a property accessor prints as the property (<c>receiver.Prop</c>,
    /// <c>receiver[args]</c>, <c>receiver.Prop = value</c>), since C# cannot call <c>get_Prop</c> by name. An operator method prints as its operator for an equality or comparison
    /// method of two operands, an arithmetic one (<c>+ - *</c>) and unary negation; any other operator is refused. A call of an init accessor is refused too (a <see cref="PropertyInit"/> sets the property).</summary>
    CSharpText IEmitExprVisitor<CSharpText>.Visit(Call n)
    {
        var method = n.Target.Definition;
        // a base call names its receiver `base`: C# then binds the base class's member non-virtually, as the CLI's `call` does
        CSharpText callee = n.IsBaseCall ? "base" : n.Receiver is { } receiver ? Receiver(receiver) : StaticQualifier(method.DeclaringType);
        switch (method.Role)
        {
            // a property of `this` prints by its name alone, as a field of `this` does
            case MethodRole.Getter when n is { Args.IsEmpty: true, Receiver: Load { Place: ThisPlace }, IsBaseCall: false }:
                return PropertyName(method);
            // a static property of the class being printed prints by its name alone, as a static field of it does (a static cell-backed backing's bridge)
            case MethodRole.Getter when n is { Args.IsEmpty: true, Receiver: null } && method.DeclaringType is ModuleType self && IsSelf(self):
                return PropertyName(method);
            case MethodRole.Getter:
                return n.Args.IsEmpty ? Of($"{callee}.{PropertyName(method)}") : Of($"{callee}[{CSharpText.Join(", ", n.Args.Select(Text))}]");
            case MethodRole.Setter:
                var value = Text(n.Args[^1]);
                return n.Args.Length == 1 ? Of($"{callee}.{PropertyName(method)} = {value}") : Of($"{callee}[{CSharpText.Join(", ", n.Args.Take(n.Args.Length - 1).Select(Text))}] = {value}");
            case MethodRole.Initializer:
                throw new NotSupportedException($"the C# printer prints no call of the init accessor {method.Name}: an init-only property is set by a PropertyInit");
            case MethodRole.Operator when n.Receiver is null && n.Args.Length == 2 && EqualitySymbol(method.Name) is not null:
                // string's == and != (the USE tiers' `__f == key`): C# binds the operator the tree names, so the call prints as it
                return Chain(n);
            case MethodRole.Operator when n.Receiver is null && n.Args.Length == 2 && ArithmeticSymbol(method.Name) is not null:
                // Int128's + - * (the numeric lane's scaled arithmetic, NumNodes): C# binds the operator the tree names
                return Chain(n);
            case MethodRole.Operator when n.Receiver is null && n.Args.Length == 1 && method.Name == "op_UnaryNegation":
                return $"-{Operand(n.Args[0])}";
            case MethodRole.Operator:
                throw new NotSupportedException($"the C# printer prints no call of the operator {method.Name} yet: the family package that first builds one adds its arm");
        }
        if (NestsCalls(n)) return Chain(n);
        var named = CallStyle.NamedArguments(method);
        bool outer = _implicitLambdaParameters;
        _implicitLambdaParameters = CallStyle.InfersLambdaParameters(method);
        var args = named.IsEmpty ? Arguments(n.Args, method.ParameterTypes, method.Defaults, method.IsParams) : NamedArguments(n.Args, method, named);
        CSharpText text = $"{Named(n, callee)}({CSharpText.Join(", ", args)})";
        _implicitLambdaParameters = outer;
        return text;
    }

    /// <summary>What an ordinary call names: the method of <paramref name="of"/>, its receiver or type, and the type arguments C# cannot infer.</summary>
    private static CSharpText Named(Call n, CSharpText of) =>
        $"{of}.{n.Target.Definition.Name}{(CallStyle.PrintsTypeArguments(n.Target) ? "<" + string.Join(", ", n.Target.TypeArguments.Select(CSharpTypeText.Of)) + ">" : "")}";

    /// <summary>The runtime type object of a type: <c>typeof(T)</c>, the type by its C# text with no nullable annotation.</summary>
    CSharpText IEmitExprVisitor<CSharpText>.Visit(TypeOf n) => $"typeof({CSharpTypeText.Of(n.Operand)})";

    /// <summary>A call of a local function: its name and every argument, each at its parameter's typed target.</summary>
    CSharpText IEmitExprVisitor<CSharpText>.Visit(LocalFunctionCall n) => $"{n.Function.Name}({CSharpText.Join(", ", n.Args.Select(Target))})";

    /// <summary>The C# symbol of an equality or comparison operator method of <c>string</c> or <c>Int128</c> (the condition families' scaled comparisons), or null.</summary>
    private static string? EqualitySymbol(string name) => name switch { "op_Equality" => "==", "op_Inequality" => "!=", "op_LessThan" => "<", "op_LessThanOrEqual" => "<=", "op_GreaterThan" => ">", "op_GreaterThanOrEqual" => ">=", _ => null };

    /// <summary>The C# symbol of an arithmetic operator method of <c>Int128</c>, or null.</summary>
    private static string? ArithmeticSymbol(string name) => name switch { "op_Addition" => "+", "op_Subtraction" => "-", "op_Multiply" => "*", _ => null };

    /// <summary>The argument texts of a call whose options are named (<see cref="CallStyle.NamedArguments(MethodRef)"/>): every argument of a parameter not named there by position, then each
    /// named one in the order given, <c>name: value</c>, left out when it is a constant equal to its default.</summary>
    private IEnumerable<CSharpText> NamedArguments(ImmutableArray<EmitExpr> args, MethodRef method, ImmutableArray<string> names) =>
        NamedArguments(args, method.ParameterTypes, method.Defaults, method.Name, names);

    /// <summary><see cref="NamedArguments(ImmutableArray{EmitExpr}, MethodRef, ImmutableArray{string})"/> for any member: <paramref name="member"/> names it in a refusal. A
    /// <c>default(T)</c> of a value type is its parameter's default as a constant is.</summary>
    private IEnumerable<CSharpText> NamedArguments(ImmutableArray<EmitExpr> args, ImmutableArray<EmitType> parameters, ImmutableArray<ParameterDefault> defaults, string member,
        ImmutableArray<string> names)
    {
        var options = names.Select(name => defaults.SingleOrDefault(d => d.Name == name)
            ?? throw new InvalidOperationException($"{member} has no optional parameter '{name}' for its call to name (CallStyle.NamedArguments)")).ToList();
        int first = options.Min(o => o.Position);
        if (options.Count != args.Length - first || options.Any(o => o.Position >= args.Length))
            throw new InvalidOperationException($"{member}: CallStyle.NamedArguments names {options.Count} option(s), and they are not every parameter from position {first} of {args.Length}");
        static bool AtDefault(ParameterDefault option, EmitExpr arg) => arg is Constant c && option.Matches(c.Value) || arg is DefaultValue && option.Value is null;
        return args.Take(first).Select((a, i) => Argument(parameters[i], a))
            .Concat(options.Where(o => !AtDefault(o, args[o.Position])).Select(o => Of($"{o.Name}: {Argument(parameters[o.Position], args[o.Position])}")));
    }

    /// <summary>The argument texts of a call: the tree states every argument, and the C# leaves out each last one that is a constant equal to its parameter's default (the runtime
    /// member declares the default). Only trailing arguments can be left out this way; an argument the tree itself omits (<see cref="OmittedArgument"/>) may stand before passed
    /// ones, which are then named. The first <paramref name="from"/> arguments, 0 or 1 passed by position, are left to the caller.</summary>
    private IEnumerable<CSharpText> Arguments(ImmutableArray<EmitExpr> args, ImmutableArray<EmitType> parameters, ImmutableArray<ParameterDefault> defaults, bool isParams, int from = 0)
    {
        // a params call's expanded form: the elements are the last arguments
        if (isParams && args is [.., ArrayInit expanded])
            return args.Take(args.Length - 1).Select((a, i) => Argument(parameters[i], a)).Concat(expanded.Elements.Select(e => ExpandedElement(e, expanded.Element, expanded.Elements.Length)));
        int count = args.Length;
        while (count > 0 && !defaults.IsDefaultOrEmpty && defaults.FirstOrDefault(d => d.Position == count - 1) is { } d
            && (args[count - 1] is Constant c && d.Matches(c.Value) || args[count - 1] is OmittedArgument)) count--;
        int omitted = args.Take(count).ToList().FindIndex(a => a is OmittedArgument);
        if (omitted < 0) return args.Take(count).Skip(from).Select((a, i) => Argument(parameters[from + i], a));
        // an argument left out before one passed: every later argument passed is named, as C# requires and as Roslyn compiles it (the named ones into temporaries)
        return args.Take(omitted).Skip(from).Select((a, i) => Argument(parameters[from + i], a))
            .Concat(Enumerable.Range(omitted, count - omitted).Where(i => args[i] is not OmittedArgument)
                .Select(i => Of($"{ParameterName(defaults, i)}: {Argument(parameters[i], args[i])}")));
    }

    /// <summary>The name of the optional parameter at <paramref name="position"/>, which a call names after an omitted argument (every parameter after an optional one is optional);
    /// refused when the parameter there declares no default.</summary>
    private static string ParameterName(ImmutableArray<ParameterDefault> defaults, int position) =>
        (defaults.IsDefaultOrEmpty ? null : defaults.FirstOrDefault(d => d.Position == position))?.Name
            ?? throw new InvalidOperationException($"the argument at position {position} follows an omitted one and its parameter declares no default to name it by (rule B20)");

    /// <summary>An omitted argument prints only inside its call's argument list (<see cref="Arguments"/>), which leaves it out; anywhere else it is a defect of the tree.</summary>
    CSharpText IEmitExprVisitor<CSharpText>.Visit(OmittedArgument n) =>
        throw new InvalidOperationException("an omitted argument stands outside a call's argument list (rule B20)");

    /// <summary>An argument. C# passes a value to an <c>in</c> parameter with no keyword, and it prints so.</summary>
    private CSharpText Argument(EmitType parameter, EmitExpr argument) =>
        parameter is ByRefType { Kind: EmitRefKind.In } && argument is AddressOf address ? Text(address.Place) : Text(argument);

    /// <summary>One element of a params call's expanded form. A lone element that could convert to the params collection itself (a null, an <c>object</c>, an array) would bind the normal
    /// form in C# (<c>MaxString(null)</c> is the empty span, not a span of one null), so it prints cast to the element type, which only the expanded form accepts.</summary>
    private CSharpText ExpandedElement(EmitExpr element, EmitType elementType, int count) =>
        count == 1 && (element is Constant { Value: null } || EmitTypeText.Is(elementType, Primitive.Object) || elementType is ArrayType)
            ? Of($"({CSharpTypeText.Of(elementType)}){Operand(element)}")
            : Text(element);

    /// <summary>The property an accessor belongs to (<c>get_Numeric</c> is <c>Numeric</c>; an indexer's is never printed by name).</summary>
    private static string PropertyName(MethodRef accessor) =>
        accessor.Name.Length > 4 && accessor.Name.IndexOf('_') == 3 ? accessor.Name[4..] : throw new InvalidOperationException($"the accessor {accessor.Name} is no get_/set_ name");

    CSharpText IEmitExprVisitor<CSharpText>.Visit(New n)
    {
        var named = CallStyle.NamedArguments(n.Ctor);
        var args = named.IsEmpty ? Arguments(n.Args, n.Ctor.ParameterTypes, n.Ctor.Defaults, n.Ctor.IsParams) : NamedArguments(n.Args, n.Ctor.ParameterTypes, n.Ctor.Defaults, "new " + CSharpTypeText.Of(n.Ctor.DeclaringType), named);
        return $"new {CSharpTypeText.Of(n.Ctor.DeclaringType)}({CSharpText.Join(", ", args)})";
    }

    CSharpText IEmitExprVisitor<CSharpText>.Visit(NewArray n) => $"new {CSharpTypeText.Of(n.Element)}[{Text(n.Length)}]";

    /// <summary>A span of constants prints as the collection expression <c>[a, b]</c>: its target, a <c>ReadOnlySpan&lt;T&gt;</c> parameter, types it.</summary>
    CSharpText IEmitExprVisitor<CSharpText>.Visit(SpanInit n) => $"[{CSharpText.Join(", ", n.Elements.Select(Target))}]";

    CSharpText IEmitExprVisitor<CSharpText>.Visit(ArrayInit n) =>
        $"new {ArgumentType(n.Element)}[] {{ {CSharpText.Join(", ", n.Elements.Select(Target))} }}";

    /// <summary><c>new T { Member = value, … }</c>: a construction with no arguments prints without its parentheses, as C# source states an initializer; one with arguments keeps them.</summary>
    CSharpText IEmitExprVisitor<CSharpText>.Visit(ObjectInit n)
    {
        CSharpText construction = n.New.Args.IsDefaultOrEmpty ? $"new {CSharpTypeText.Of(n.New.Ctor.DeclaringType)}" : Text(n.New);
        return $"{construction} {{ {CSharpText.Join(", ", n.Inits.Select(i => i.Accept(_memberInits ??= new MemberInitPrinter(this))))} }}";
    }

    /// <summary>The exhaustive printer of a member initializer (a kind added to the tree fails to compile here).</summary>
    private sealed class MemberInitPrinter(CSharpExprPrinter printer) : IMemberInitVisitor<CSharpText>
    {
        public CSharpText Visit(PropertyInit n) => $"{n.Property.Name} = {printer.Target(n.Value)}";
        public CSharpText Visit(FieldInit n) => $"{n.Field.Name} = {printer.Target(n.Value)}";
    }

    /// <summary><c>record with { P = value, … }</c> (a CALL argument that carries further facts, built by <c>CallArgumentRenderer</c> and <c>ArgumentFacts</c>).</summary>
    CSharpText IEmitExprVisitor<CSharpText>.Visit(CloneWith n) =>
        $"{Operand(n.Record)} with {{ {CSharpText.Join(", ", n.Inits.Select(i => i.Accept(_memberInits ??= new MemberInitPrinter(this))))} }}";

    CSharpText IEmitExprVisitor<CSharpText>.Visit(Conversion n) => n.Implicit
        ? throw new InvalidOperationException($"an implicit conversion to {CSharpTypeText.Of(n.To)} stands where C# would not apply it (B2): the lowering writes it explicit")
        : n.Kind == ConversionKind.TryReference ? Of($"({Text(n.Operand)} as {CSharpTypeText.Of(n.To)})")
        // the conversion alone is checked, as the IL instruction is: an unchecked addition in the operand stays one
        : n.Kind == ConversionKind.NumericNarrowChecked ? Of($"checked(({CSharpTypeText.Of(n.To)})unchecked({Text(n.Operand)}))")
        : Of($"({CSharpTypeText.Of(n.To)})({Text(n.Operand)})");

    CSharpText IEmitExprVisitor<CSharpText>.Visit(Unary n) => n.Op switch
    {
        UnaryOp.Negate => "-" + Operand(n.Operand),
        UnaryOp.Not => "!" + Operand(n.Operand),
        _ => "~" + Operand(n.Operand),
    };

    CSharpText IEmitExprVisitor<CSharpText>.Visit(Binary n) => Chain(n);

    /// <summary>The operands and the symbol of an operation that prints between its operands: a <see cref="Binary"/>, or a call of a two-operand operator method; null for any other
    /// expression. None is an atom (<see cref="IsAtom"/>).</summary>
    private static (EmitExpr Left, string Symbol, EmitExpr Right)? InfixParts(EmitExpr expression) => expression switch
    {
        Binary n => (n.Left, n.Checked ? throw Unbuilt(n) : BinarySymbol(n.Op), n.Right),
        Call { Target.Definition: { Role: MethodRole.Operator } method, Receiver: null, Args: [var left, var right] } when (EqualitySymbol(method.Name) ?? ArithmeticSymbol(method.Name)) is { } symbol
            => (left, symbol, right),
        _ => null,
    };

    /// <summary>Whether <paramref name="expression"/> is a call of a static method whose first argument, passed by position, is itself an operation or a call.</summary>
    private static bool NestsCalls(EmitExpr expression) =>
        expression is Call { Receiver: null, IsBaseCall: false, Args: [Call or Binary, ..], Target.Definition: { Role: MethodRole.Ordinary, IsParams: false } method }
        && CallStyle.NamedArguments(method).IsEmpty && !CallStyle.InfersLambdaParameters(method);

    /// <summary>The text of <paramref name="call"/> (<see cref="NestsCalls"/>) before its first argument, and after it.</summary>
    private (CSharpText Head, CSharpText Tail) AroundFirstArgument(Call call)
    {
        var method = call.Target.Definition;
        var rest = Arguments(call.Args, method.ParameterTypes, method.Defaults, isParams: false, from: 1);
        return (Named(call, StaticQualifier(method.DeclaringType)) + "(", CSharpText.Concat(rest.Select(a => ", " + a)) + ")");
    }

    /// <summary><c>left symbol right</c>, or a call. A chain of them, each the left operand or the first argument of the one around it (<c>((a + b) + c) + d</c>,
    /// <c>Add(Add(Add(a, b), c), d)</c>: a sum of thousands of terms), is written into one text from its first operand on, not copied once per operation.</summary>
    private CSharpText Chain(EmitExpr expression)
    {
        bool outer = _implicitLambdaParameters;
        _implicitLambdaParameters = false;
        var tails = new Stack<CSharpText>();
        var text = new CSharpText();
        var first = expression;
        bool operand = false;   // `first` stands as an operand, not as an argument or alone
        while (true)
        {
            if (InfixParts(first) is { } infix)
            {
                if (operand) text.Add("(");
                tails.Push(Of($" {infix.Symbol} {Operand(infix.Right)}{(operand ? ")" : "")}"));
                (first, operand) = (infix.Left, true);
            }
            else if (NestsCalls(first))
            {
                var call = (Call)first;
                var (head, tail) = AroundFirstArgument(call);
                text.Add(head);
                tails.Push(tail);
                (first, operand) = (call.Args[0], false);
            }
            else break;
        }
        text.Add(operand ? Operand(first) : Text(first));
        while (tails.TryPop(out var after)) text.Add(after);
        _implicitLambdaParameters = outer;
        return text;
    }

    CSharpText IEmitExprVisitor<CSharpText>.Visit(Logical n) => CSharpText.Join(n.Op == LogicalOp.AndAlso ? " && " : " || ", n.Operands.Select(Operand));

    CSharpText IEmitExprVisitor<CSharpText>.Visit(Conditional n) => $"{Operand(n.Condition)} ? {Arm(n.WhenTrue)} : {Arm(n.WhenFalse)}";

    /// <summary><c>x is pattern d</c>: the designation, when there is one, after the pattern.</summary>
    CSharpText IEmitExprVisitor<CSharpText>.Visit(IsPattern n) => $"{Operand(n.Operand)} is {Pattern(n.Pattern)}{(n.Designation is { } d ? " " + d.Name : "")}";

    /// <summary><c>a.Length</c> of an array.</summary>
    CSharpText IEmitExprVisitor<CSharpText>.Visit(ArrayLength n) => $"{Operand(n.Array)}.Length";

    /// <summary><c>receiver[index] op= value</c>.</summary>
    CSharpText IEmitExprVisitor<CSharpText>.Visit(IndexerCompound n) => $"{Receiver(n.Receiver)}[{Text(n.Index)}] {CompoundOperator(n.Op)}= {Text(n.Value)}";

    private static string CompoundOperator(BinaryOp op) => op switch
    {
        BinaryOp.Add => "+",
        BinaryOp.Subtract => "-",
        BinaryOp.Multiply => "*",
        BinaryOp.Divide => "/",
        BinaryOp.Remainder => "%",
        BinaryOp.And => "&",
        BinaryOp.Or => "|",
        BinaryOp.Xor => "^",
        BinaryOp.ShiftLeft => "<<",
        BinaryOp.ShiftRight => ">>",
        _ => throw new NotSupportedException($"{op} is no compound assignment operator"),
    };

    /// <summary><c>local++</c>: the old value, the local increased by one.</summary>
    CSharpText IEmitExprVisitor<CSharpText>.Visit(PostIncrement n) => $"{Text(n.Place)}++";

    /// <summary><c>a ?? b</c>.</summary>
    CSharpText IEmitExprVisitor<CSharpText>.Visit(Coalesce n) => $"{Operand(n.Left)} ?? {Arm(n.Right)}";

    /// <summary>An arm of a conditional or the right of <c>??</c>: an operand, or a throw expression unparenthesized (C# refuses <c>(throw e)</c>, CS8115).</summary>
    private CSharpText Arm(EmitExpr arm) => arm is ThrowExpr ? Text(arm) : Operand(arm);

    /// <summary><c>throw e</c> as an expression: the checker admits it only where C# does.</summary>
    CSharpText IEmitExprVisitor<CSharpText>.Visit(ThrowExpr n) => $"throw {Operand(n.Exception)}";

    CSharpText IEmitExprVisitor<CSharpText>.Visit(IsNull n) => $"{Operand(n.Operand)} is {(n.Negated ? "not " : "")}null";

    CSharpText IEmitExprVisitor<CSharpText>.Visit(StringConcat n) => CSharpText.Join(" + ", n.Parts.Select(Operand));

    /// <summary>A lambda whose body is the one expression it returns prints expression-bodied (<c>(int p) =&gt; value</c>), a <c>static</c> one with the modifier; a <see cref="ParamPlace"/>
    /// inside it prints its own name, which the checker holds to the lambda's parameter at its index. A body of statements prints on the lambda's one line,
    /// <c>(string v) =&gt; { stmt; … }</c>, each statement as <see cref="CSharpStmtPrinter.OneLine"/> writes it (the host entry's write-back closure
    /// <c>__v =&gt; { cell.Ref = __v; }</c>). A lambda of an environment (<see cref="Lambda.EnvironmentId"/>) reads its captured variables by name (<see cref="CapturedPlace"/>):
    /// C# makes the display class from what it captures.</summary>
    CSharpText IEmitExprVisitor<CSharpText>.Visit(Lambda n)
    {
        // an argument of a call whose method infers its type arguments from the lambda (CallStyle.InfersLambdaParameters) names its parameters and no types: written out, a
        // reference type is annotated non-null in the nullable-annotated context, which the inferred one is not
        bool implicitTypes = _implicitLambdaParameters;
        _implicitLambdaParameters = false;
        string parameters = string.Join(", ", n.Parameters.Select(p => implicitTypes ? p.Name : $"{CSharpTypeText.Of(p.Type)}{(p.Nullability == Nullability.Nullable ? "?" : "")} {p.Name}"));
        string head = $"{(n.IsStatic ? "static " : "")}({parameters}) => ";
        return n.Body.Statements is [Return { Value: { } value }]
            ? head + Target(value)
            : head + "{ " + CSharpStmtPrinter.JoinOneLines(n.Body.Statements.Select(s => CSharpStmtPrinter.OneLine(s, this))) + " }";
    }

    /// <summary>Whether the lambda about to print is an argument of a call that infers its type arguments (see <see cref="CallStyle.InfersLambdaParameters"/>).</summary>
    private bool _implicitLambdaParameters;

    /// <summary>A method group: the method's name, qualified by its type unless it is the type being printed; an instance method's by its receiver unless
    /// the receiver is <c>this</c>, which C# leaves implicit as it does for a call.</summary>
    CSharpText IEmitExprVisitor<CSharpText>.Visit(MethodGroup n) => n.Receiver switch
    {
        Load { Place: ThisPlace } => n.Method.Name,
        { } receiver => Of($"{Receiver(receiver)}.{n.Method.Name}"),
        null => n.Method.DeclaringType is ModuleType m && IsSelf(m) ? n.Method.Name : $"{StaticQualifier(n.Method.DeclaringType)}.{n.Method.Name}",
    };

    /// <summary><c>subject switch { pattern =&gt; value, …, _ =&gt; default }</c>.</summary>
    CSharpText IEmitExprVisitor<CSharpText>.Visit(SwitchExpr n) =>
        $"{Operand(n.Subject)} switch {{ {CSharpText.Concat(n.Arms.Select(a => Of($"{Pattern(a.Pattern)} => {Target(a.Value)}, ")))}_ => {Target(n.Default)} }}";

    private CSharpText Pattern(EmitPattern pattern) => pattern.Accept(_patterns ??= new PatternPrinter(this));

    /// <summary>The exhaustive printer of a pattern (a pattern kind added to the tree fails to compile here).</summary>
    private sealed class PatternPrinter(CSharpExprPrinter printer) : IEmitPatternVisitor<CSharpText>
    {
        public CSharpText Visit(ConstantPattern n) => printer.Text(n.Value);
        public CSharpText Visit(RelationalPattern n) => $"{BinarySymbol(n.Op)} {printer.Text(n.Bound)}";
        public CSharpText Visit(AndPattern n) => $"{Conjunct(n.Left)} and {Conjunct(n.Right)}";
        public CSharpText Visit(TypePattern n) => CSharpTypeText.Of(n.Tested);
        public CSharpText Visit(OrPattern n) => $"{n.Left.Accept(this)} or {n.Right.Accept(this)}";
        public CSharpText Visit(VarPattern n) => "var";

        /// <summary>An operand of <c>and</c>: C# binds <c>and</c> tighter than <c>or</c>, so a disjunction there is parenthesized.</summary>
        private CSharpText Conjunct(EmitPattern operand) => operand is OrPattern ? Of($"({operand.Accept(this)})") : operand.Accept(this);
        public CSharpText Visit(PropertyPattern n) => "{ }";
    }

    private static string BinarySymbol(BinaryOp op) => op switch
    {
        BinaryOp.Add => "+",
        BinaryOp.Subtract => "-",
        BinaryOp.Multiply => "*",
        BinaryOp.Divide => "/",
        BinaryOp.Remainder => "%",
        BinaryOp.And => "&",
        BinaryOp.Or => "|",
        BinaryOp.Xor => "^",
        BinaryOp.ShiftLeft => "<<",
        BinaryOp.ShiftRight => ">>",
        BinaryOp.Equal => "==",
        BinaryOp.NotEqual => "!=",
        BinaryOp.Less => "<",
        BinaryOp.LessOrEqual => "<=",
        BinaryOp.Greater => ">",
        BinaryOp.GreaterOrEqual => ">=",
        _ => throw new InvalidOperationException($"no C# operator for {op}"),
    };
}

/// <summary>A constant's C# spelling, by its type.</summary>
internal static class ConstantText
{
    /// <summary>A double prints with a decimal point or an exponent, so C# types it as a double (2.0, never the int 2): the tree's constant is a double and the overload chosen
    /// from it must be the tree's.</summary>
    private static string DoubleText(double d)
    {
        if (double.IsNaN(d)) return "double.NaN";
        if (double.IsPositiveInfinity(d)) return "double.PositiveInfinity";
        if (double.IsNegativeInfinity(d)) return "double.NegativeInfinity";
        string text = d.ToString("R", CultureInfo.InvariantCulture);
        return text.AsSpan().IndexOfAny('.', 'E', 'e') >= 0 ? text : text + ".0";
    }

    /// <summary>A float prints with the <c>f</c> suffix, so C# types it as a float; its shortest round-trip digits are the value's (<c>R</c>).</summary>
    private static string SingleText(float f)
    {
        if (float.IsNaN(f)) return "float.NaN";
        if (float.IsPositiveInfinity(f)) return "float.PositiveInfinity";
        if (float.IsNegativeInfinity(f)) return "float.NegativeInfinity";
        return f.ToString("R", CultureInfo.InvariantCulture) + "f";
    }

    /// <summary><paramref name="n"/> with the type of an enum constant spelled by <paramref name="typeOf"/>.</summary>
    public static string Of(Constant n, Func<EmitType, string> typeOf)
    {
        if (n.Value is null) return "null";
        if (n.ConstantType is RuntimeType enumType)
        {
            string typeText = typeOf(enumType);
            return string.Join(" | ", RuntimeEnumNames.Members(enumType.Type, n.Value).Select(member => typeText + "." + member));
        }
        return n.Value switch
        {
            string s => CSharpLiteral.Format(s, quote: true),
            char c => CSharpLiteral.Format(c, quote: true),
            bool b => b ? "true" : "false",
            int i => i.ToString(CultureInfo.InvariantCulture),
            byte by => by.ToString(CultureInfo.InvariantCulture),   // an element of a byte span initializer, a constant conversion (the segment table of an overlayed program)
            ushort us => us.ToString(CultureInfo.InvariantCulture),   // an element of a ushort[] initializer, a constant conversion (a collating table)
            long l => l.ToString(CultureInfo.InvariantCulture) + "L",
            uint u => u.ToString(CultureInfo.InvariantCulture) + "U",
            ulong ul => ul.ToString(CultureInfo.InvariantCulture) + "UL",
            double d => DoubleText(d),
            float f => SingleText(f),
            _ => throw new NotSupportedException($"the C# printer has no spelling of a {n.Value.GetType().Name} constant yet"),
        };
    }
}
