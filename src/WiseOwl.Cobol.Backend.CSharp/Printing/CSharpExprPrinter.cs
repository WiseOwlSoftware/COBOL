// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Globalization;
using System.Text;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Backend.CSharp.Printing;

/// <summary>
/// ⛔ THE C# PRINTER'S EXPRESSIONS AND PLACES (kb/Work PB6838; DESIGN-emit-tree.md section 2.3). It prints a node as the text the emitters wrote before the node existed (the
/// byte-identity oracle holds it), from three sources and no per-node flag: the node's semantics, the spelling tables of the printer (<see cref="CSharpTypeText"/>), and the
/// precedence rule below.
/// <para><b>Precedence.</b> An operand of an operator, a conversion or a member access is parenthesized unless it is an atom (a constant, a place, a call, a construction); an
/// argument, an initializer, a hole in text that is primary and a statement's own expression is not. A conversion prints <c>(T)(operand)</c>, which is how every emitter
/// spelled one.</para>
/// <para><b>Implicit conversions (B2).</b> A <see cref="Conversion"/> marked <c>Implicit</c> prints as its operand, and only as the value of a typed target
/// (<see cref="Target"/>: a store, a local's initializer, a return, an array element), where C# applies that same conversion; the checker refuses one anywhere else, and the
/// printer throws on one met through any other arm, since printing nothing would let C# type the operand by its own type.</para>
/// <para>A node kind no converted family builds yet throws <see cref="NotSupportedException"/> naming the package that adds its arm, so a family that starts building one fails its
/// own test at once, never prints something else.</para>
/// </summary>
internal sealed class CSharpExprPrinter(string? selfType, string? moduleNamespace = null, IReadOnlySet<string>? importedNamespaces = null)
    : IEmitExprVisitor<string>, IEmitPlaceVisitor<string>
{
    /// <summary>⛔ THE SPELLING OF AN EXPLICIT INTERFACE SPECIFIER (kb/Work PB6902): C# names the method that implements an interface member explicitly by the
    /// specifier AS WRITTEN, an alias qualifier included (<c>global::N.I.M</c> is the metadata name of <c>int global::N.I.M()</c>), while ECMA-335 II.22.27 names it by
    /// the interface's full name (<c>N.I.M</c>, what the IL printer writes). So the specifier is the interface's simple name when the module imports its namespace
    /// (a module type never spells an imported type's simple name, <c>CsNames.ImportedTypeNames</c>), and its <see cref="CSharpTypeText"/> spelling otherwise.</summary>
    public string InterfaceSpecifier(EmitType type) => type is RuntimeType runtime ? InterfaceSpecifier(runtime) : CSharpTypeText.Of(type);

    /// <summary>A runtime interface as an explicit implementation names it: by its simple name where its namespace is imported, else in full.</summary>
    public string InterfaceSpecifier(RuntimeType type) =>
        importedNamespaces?.Contains(type.Type.Namespace) == true && !type.Type.Name.Contains('`', StringComparison.Ordinal) && !type.Type.Name.Contains('+', StringComparison.Ordinal)
            ? type.Type.Name : CSharpTypeText.Of(type);

    private PatternPrinter? _patterns;
    private MemberInitPrinter? _memberInits;

    /// <summary>The printer of code that stands in no type (a unit with no <see cref="EmitUnit.SelfType"/>).</summary>
    public static CSharpExprPrinter OutsideAnyType => new(null);

    /// <summary>⛔ THE PRINTER OF A NESTED TYPE'S MEMBERS (kb/Work PB6902): the same module, with the nested type <paramref name="name"/> of this printer's type as the type being
    /// printed. A bare name inside a nested type binds to the nested type's member first, so a static member is bare only when it is the nested type's own: a static member of
    /// the type that contains it (a RECURSIVE program's static data, read by a contained program's GLOBAL bridge of the same name) is qualified, never captured by the bridge.</summary>
    public CSharpExprPrinter Nested(string name) => new(selfType is null ? name : selfType + "." + name, moduleNamespace, importedNamespaces);

    /// <summary>The C# text of <paramref name="expression"/>.</summary>
    public string Print(EmitExpr expression) => expression.Accept(this);

    /// <summary>The C# text of <paramref name="value"/> as the value of a typed target (a store, a local's initializer, a return, an array element): an implicit conversion
    /// there prints as its operand, since C# applies the same conversion at that position (B2).</summary>
    public string Target(EmitExpr value) => value is Conversion { Implicit: true } c ? Print(c.Operand) : Print(value);

    /// <summary>The C# text of <paramref name="place"/>.</summary>
    public string Print(EmitPlace place) => place.Accept(this);

    /// <summary>An operand: the text of <paramref name="expression"/>, parenthesized unless it is an atom (<see cref="IsAtom"/>). A hole in text is one too
    /// (<see cref="HolePrinter"/>): nothing is known of the text around it, so it binds like any operand.</summary>
    internal string Operand(EmitExpr expression)
    {
        string text = Print(expression);
        return IsAtom(expression, text) ? text : "(" + text + ")";
    }

    /// <summary>Whether <paramref name="text"/>, which prints <paramref name="expression"/>, binds tighter than every operator, a conversion and a member access. A negative
    /// numeric constant is not one (<c>-(-5L)</c>, never <c>--5L</c>); the text of unconverted code is judged by <see cref="IsPrimaryText"/>, since nothing else is known of it.</summary>
    private static bool IsAtom(EmitExpr expression, string text) => expression switch
    {
        Constant c => !IsNegativeNumber(c.Value),
        // a call of an operator method that prints as an infix or prefix operator (Int128's + - * and unary -, a comparison) is no atom
        Call { Target.Definition.Role: MethodRole.Operator, Receiver: null } call when ArithmeticSymbol(call.Target.Definition.Name) is not null
            || EqualitySymbol(call.Target.Definition.Name) is not null || call.Target.Definition.Name == "op_UnaryNegation" => false,
        DefaultValue or Load or Call or New or NewArray or ArrayInit or SpanInit or ObjectInit or ArrayLength or PostIncrement => true,
        UnconvertedExpr => IsPrimaryText(text),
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

    /// <summary>Whether <paramref name="text"/> is one primary expression: names, dots, digits and string or character literals, with bracketed groups (parentheses, brackets,
    /// braces) following them, and no operator, space or leading parenthesis at the top level. A leading <c>new </c> is a construction, which is one. Anything else is
    /// parenthesized as an operand, which only ever adds parentheses.</summary>
    internal static bool IsPrimaryText(string text)
    {
        int i = text.StartsWith("new ", StringComparison.Ordinal) ? 4 : 0;
        if (i >= text.Length || text[i] == '(') return false;
        int depth = 0;
        for (; i < text.Length; i++)
        {
            char c = text[i];
            if (c is '"' or '\'')
            {
                for (i++; i < text.Length && text[i] != c; i++)
                {
                    if (text[i] == '\\') i++;
                }
                if (i >= text.Length) return false;
            }
            else if (c is '(' or '[' or '{') depth++;
            else if (c is ')' or ']' or '}')
            {
                if (--depth < 0) return false;
            }
            else if (depth == 0 && !(char.IsLetterOrDigit(c) || c is '_' or '.' or '@')) return false;   // not a COBOL character: a character of the C# text an emitter wrote
        }
        return depth == 0;
    }

    private static NotSupportedException Unbuilt(EmitNode node) =>
        new($"the C# printer prints no {node.GetType().Name} yet: the family package that first builds one adds its arm (kb/Work PB6838, PB6863)");

    // ── places ───────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    string IEmitPlaceVisitor<string>.Visit(LocalPlace n) => n.Local.Name;

    string IEmitPlaceVisitor<string>.Visit(ParamPlace n) => n.Name;

    // C# binds the bare name inside a local function to the enclosing method's parameter (a captured outer variable)
    string IEmitPlaceVisitor<string>.Visit(EnclosingParamPlace n) => n.Name;

    string IEmitPlaceVisitor<string>.Visit(ThisPlace n) => "this";

    /// <summary>A field of <c>this</c> prints by its name alone (as every emitter wrote a program field); another instance prints <c>instance.name</c>; a static field prints
    /// <c>Type.name</c>, or its name alone inside its own type (<see cref="EmitUnit.SelfType"/>).</summary>
    string IEmitPlaceVisitor<string>.Visit(FieldPlace n) => n.Instance switch
    {
        null when n.Field.DeclaringType is ModuleType m && IsSelf(m) => n.Field.Name,
        null => $"{StaticQualifier(n.Field.DeclaringType)}.{n.Field.Name}",
        Load { Place: ThisPlace } => n.Field.Name,
        var instance => $"{Receiver(instance)}.{n.Field.Name}",
    };

    /// <summary>Whether <paramref name="type"/> is the type being printed: its qualified name is <see cref="EmitUnit.SelfType"/>, or the last of it when it is a private nested type a module
    /// names by its simple name alone (a record struct, <c>ModuleTypeKeys</c>).</summary>
    private bool IsSelf(ModuleType type) =>
        type.QualifiedName == selfType || selfType is not null && selfType.EndsWith("." + type.QualifiedName, StringComparison.Ordinal);

    /// <summary>The type a static member is reached through. A type nested in another module type (<c>Host.Record</c>) is rooted at the module's namespace
    /// (<c>global::Cobol.S.Host.Record</c>): an expression's first name finds a MEMBER of the enclosing type before a type, so a record member spelled like the host
    /// class would capture <c>Host</c> and the call would not bind. The same capture reaches a top-level type's static named from INSIDE a nested type
    /// (<see cref="Nested"/>): the nested type's member spelled like the outer class hides it, so that qualifier is rooted too. A type in a type context (a declaration,
    /// <c>new</c>, a cast) finds only types and stays as written. A type of another module is already rooted (<c>NamingConvention.ImportedTypeName</c>: <c>global::Cobol.LIB.LEDGER</c>)
    /// and stays as written too.</summary>
    private string StaticQualifier(EmitType declaring) =>
        moduleNamespace is not null && declaring is ModuleType { QualifiedName: var name } && !name.StartsWith("global::", StringComparison.Ordinal)
        && (name.Contains('.', StringComparison.Ordinal) || selfType?.Contains('.', StringComparison.Ordinal) == true)
            ? $"global::{moduleNamespace}.{name}"
            : CSharpTypeText.Of(declaring);

    /// <summary>The receiver of a member access: a struct's address (<see cref="AddressOf"/>, which the IL printer takes as <c>ldflda</c>) is the struct's place, since C# reaches a member of a
    /// struct place by name; any other receiver is an operand.</summary>
    private string Receiver(EmitExpr receiver) => receiver switch
    {
        AddressOf address => Print(address.Place),
        // a lambda names no delegate type until it is converted to one: `new Func<bool>(() => …).Invoke()`
        Lambda lambda => $"new {CSharpTypeText.Of(lambda.Type)}({Print(lambda)})",
        _ => Operand(receiver),
    };

    string IEmitPlaceVisitor<string>.Visit(ElementPlace n) => $"{Operand(n.Array)}[{Print(n.Index)}]";

    /// <summary>The place a by-reference value refers to prints as the value itself: a call that returns <c>ref T</c> is an lvalue in C#.</summary>
    string IEmitPlaceVisitor<string>.Visit(DerefPlace n) => Print(n.ByRef);

    /// <summary>The temporary that holds a value prints as the value: C# makes the temporary itself where a struct value's member is accessed (<c>__SegOf[__pc]</c>).</summary>
    string IEmitPlaceVisitor<string>.Visit(ValuePlace n) => Operand(n.Value);

    string IEmitPlaceVisitor<string>.Visit(CapturedPlace n) => n.Variable.Name;

    // ── expressions ──────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    string IEmitExprVisitor<string>.Visit(Constant n) => ConstantText.Of(n);

    string IEmitExprVisitor<string>.Visit(DefaultValue n) => $"default({CSharpTypeText.Of(n.ValueType)})";

    string IEmitExprVisitor<string>.Visit(Load n) => Print(n.Place);

    string IEmitExprVisitor<string>.Visit(AddressOf n) => n.Kind switch
    {
        EmitRefKind.Ref => "ref " + Print(n.Place),
        EmitRefKind.Out => n.Declares ? "out var " + Print(n.Place) : "out " + Print(n.Place),
        EmitRefKind.In => "in " + Print(n.Place),
        _ => throw new InvalidOperationException("the address of a place is not a by-value reference"),
    };

    string IEmitExprVisitor<string>.Visit(Store n) => $"{Print(n.Place)} = {Target(n.Value)}";

    /// <summary>A call prints as the C# that names it: <c>Type.Method(args)</c> or <c>receiver.Method(args)</c>; a property accessor prints as the property (<c>receiver.Prop</c>,
    /// <c>receiver[args]</c>, <c>receiver.Prop = value</c>), since C# cannot call <c>get_Prop</c> by name. A user-defined operator has no arm until a family builds one, and an init accessor never is one (a <see cref="PropertyInit"/> sets it).</summary>
    string IEmitExprVisitor<string>.Visit(Call n)
    {
        var method = n.Target.Definition;
        // a base call (rule B17) names its receiver `base`: C# then binds the base class's member non-virtually, as the CLI's `call` does
        string callee = n.IsBaseCall ? "base" : n.Receiver is { } receiver ? Receiver(receiver) : StaticQualifier(method.DeclaringType);
        switch (method.Role)
        {
            // a property of `this` prints by its name alone, as a field of `this` does and as every emitter wrote a program member
            case MethodRole.Getter when n is { Args.IsEmpty: true, Receiver: Load { Place: ThisPlace }, IsBaseCall: false }:
                return PropertyName(method);
            // a static property of the class being printed prints by its name alone, as a static field of it does (a static cell-backed backing's bridge)
            case MethodRole.Getter when n is { Args.IsEmpty: true, Receiver: null } && method.DeclaringType is ModuleType self && IsSelf(self):
                return PropertyName(method);
            case MethodRole.Getter:
                return n.Args.IsEmpty ? $"{callee}.{PropertyName(method)}" : $"{callee}[{string.Join(", ", n.Args.Select(Print))}]";
            case MethodRole.Setter:
                string value = Print(n.Args[^1]);
                return n.Args.Length == 1 ? $"{callee}.{PropertyName(method)} = {value}" : $"{callee}[{string.Join(", ", n.Args.Take(n.Args.Length - 1).Select(Print))}] = {value}";
            case MethodRole.Initializer:
                throw new NotSupportedException($"the C# printer prints no call of the init accessor {method.Name}: an init-only property is set by a PropertyInit (kb/Work PB6838, PB6870)");
            case MethodRole.Operator when n.Receiver is null && n.Args.Length == 2 && EqualitySymbol(method.Name) is { } symbol:
                // string's == and != (kb/Work PB6908: the USE tiers' `__f == key`): C# binds the operator the tree names, so the call prints as it
                return $"{Operand(n.Args[0])} {symbol} {Operand(n.Args[1])}";
            case MethodRole.Operator when n.Receiver is null && n.Args.Length == 2 && ArithmeticSymbol(method.Name) is { } arithmetic:
                // Int128's + - * (the numeric lane's scaled arithmetic, NumNodes): C# binds the operator the tree names
                return $"{Operand(n.Args[0])} {arithmetic} {Operand(n.Args[1])}";
            case MethodRole.Operator when n.Receiver is null && n.Args.Length == 1 && method.Name == "op_UnaryNegation":
                return $"-{Operand(n.Args[0])}";
            case MethodRole.Operator:
                throw new NotSupportedException($"the C# printer prints no call of the operator {method.Name} yet: the family package that first builds one adds its arm (kb/Work PB6838, PB6870)");
        }
        string generic = CallStyle.PrintsTypeArguments(n.Target) ? "<" + string.Join(", ", n.Target.TypeArguments.Select(CSharpTypeText.Of)) + ">" : "";
        var named = CallStyle.NamedArguments(method);
        bool outer = _implicitLambdaParameters;
        _implicitLambdaParameters = CallStyle.InfersLambdaParameters(method);
        var args = named.IsEmpty ? Arguments(n.Args, method.ParameterTypes, method.Defaults, method.IsParams) : NamedArguments(n.Args, method, named);
        string text = $"{callee}.{method.Name}{generic}({string.Join(", ", args)})";
        _implicitLambdaParameters = outer;
        return text;
    }

    /// <summary>The runtime type object of a type (rule B18): <c>typeof(T)</c>, the type by its C# text with no nullable annotation.</summary>
    string IEmitExprVisitor<string>.Visit(TypeOf n) => $"typeof({CSharpTypeText.Of(n.Operand)})";

    /// <summary>A call of a local function (kb/Work PB6907): its name and every argument, each at its parameter's typed target.</summary>
    string IEmitExprVisitor<string>.Visit(LocalFunctionCall n) => $"{n.Function.Name}({string.Join(", ", n.Args.Select(Target))})";

    /// <summary>The C# symbol of an equality or comparison operator method of <c>string</c> or <c>Int128</c> (the condition families' scaled comparisons), or null.</summary>
    private static string? EqualitySymbol(string name) => name switch { "op_Equality" => "==", "op_Inequality" => "!=", "op_LessThan" => "<", "op_LessThanOrEqual" => "<=", "op_GreaterThan" => ">", "op_GreaterThanOrEqual" => ">=", _ => null };

    /// <summary>The C# symbol of an arithmetic operator method of <c>Int128</c>, or null.</summary>
    private static string? ArithmeticSymbol(string name) => name switch { "op_Addition" => "+", "op_Subtraction" => "-", "op_Multiply" => "*", _ => null };

    /// <summary>The argument texts of a call whose options are named (<see cref="CallStyle.NamedArguments"/>): every argument of a parameter not named there by position, then each
    /// named one in the order given, <c>name: value</c>, left out when it is a constant equal to its default.</summary>
    private IEnumerable<string> NamedArguments(ImmutableArray<EmitExpr> args, MethodRef method, ImmutableArray<string> names) =>
        NamedArguments(args, method.ParameterTypes, method.Defaults, method.Name, names);

    /// <summary><see cref="NamedArguments(ImmutableArray{EmitExpr}, MethodRef, ImmutableArray{string})"/> for any member: <paramref name="member"/> names it in a refusal. A
    /// <c>default(T)</c> of a value type is its parameter's default as a constant is.</summary>
    private IEnumerable<string> NamedArguments(ImmutableArray<EmitExpr> args, ImmutableArray<EmitType> parameters, ImmutableArray<ParameterDefault> defaults, string member,
        ImmutableArray<string> names)
    {
        var options = names.Select(name => defaults.SingleOrDefault(d => d.Name == name)
            ?? throw new InvalidOperationException($"{member} has no optional parameter '{name}' for its call to name (CallStyle.NamedArguments)")).ToList();
        int first = options.Min(o => o.Position);
        if (options.Count != args.Length - first || options.Any(o => o.Position >= args.Length))
            throw new InvalidOperationException($"{member}: CallStyle.NamedArguments names {options.Count} option(s), and they are not every parameter from position {first} of {args.Length}");
        static bool AtDefault(ParameterDefault option, EmitExpr arg) => arg is Constant c && option.Matches(c.Value) || arg is DefaultValue && option.Value is null;
        return args.Take(first).Select((a, i) => Argument(parameters[i], a))
            .Concat(options.Where(o => !AtDefault(o, args[o.Position])).Select(o => $"{o.Name}: {Argument(parameters[o.Position], args[o.Position])}"));
    }

    /// <summary>The argument texts of a call: the tree states every argument, and the C# leaves out each last one that is a constant equal to its parameter's default (what the
    /// emitters wrote, since the runtime member declares the default). Only trailing arguments can be left out, never one with another after it.</summary>
    private IEnumerable<string> Arguments(ImmutableArray<EmitExpr> args, ImmutableArray<EmitType> parameters, ImmutableArray<ParameterDefault> defaults, bool isParams)
    {
        // a params call's expanded form (rule B3): the elements are the last arguments, as every emitter wrote them
        if (isParams && args is [.., ArrayInit expanded])
            return args.Take(args.Length - 1).Select((a, i) => Argument(parameters[i], a)).Concat(expanded.Elements.Select(e => ExpandedElement(e, expanded.Element, expanded.Elements.Length)));
        int count = args.Length;
        while (count > 0 && !defaults.IsDefaultOrEmpty && defaults.FirstOrDefault(d => d.Position == count - 1) is { } d
            && (args[count - 1] is Constant c && d.Matches(c.Value) || args[count - 1] is OmittedArgument)) count--;
        int omitted = args.Take(count).ToList().FindIndex(a => a is OmittedArgument);
        if (omitted < 0) return args.Take(count).Select((a, i) => Argument(parameters[i], a));
        // an argument left out before one passed (rule B20): every later argument passed is named, as C# requires and as Roslyn compiles it (the named ones into temporaries)
        return args.Take(omitted).Select((a, i) => Argument(parameters[i], a))
            .Concat(Enumerable.Range(omitted, count - omitted).Where(i => args[i] is not OmittedArgument)
                .Select(i => $"{ParameterName(defaults, i)}: {Argument(parameters[i], args[i])}"));
    }

    /// <summary>The name of the optional parameter at <paramref name="position"/>, which a call names after an omitted argument (every parameter after an optional one is optional).</summary>
    private static string ParameterName(ImmutableArray<ParameterDefault> defaults, int position) =>
        (defaults.IsDefaultOrEmpty ? null : defaults.FirstOrDefault(d => d.Position == position))?.Name
            ?? throw new InvalidOperationException($"the argument at position {position} follows an omitted one and its parameter declares no default to name it by (rule B20)");

    /// <summary>An omitted argument prints only inside its call's argument list (<see cref="Arguments"/>), which leaves it out; anywhere else it is a defect of the tree (rule B20).</summary>
    string IEmitExprVisitor<string>.Visit(OmittedArgument n) =>
        throw new InvalidOperationException("an omitted argument stands outside a call's argument list (rule B20)");

    /// <summary>An argument. C# passes a value to an <c>in</c> parameter with no keyword, which is how every emitter wrote it.</summary>
    private string Argument(EmitType parameter, EmitExpr argument) =>
        parameter is ByRefType { Kind: EmitRefKind.In } && argument is AddressOf address ? Print(address.Place) : Print(argument);

    /// <summary>One element of a params call's expanded form. A lone element that could convert to the params collection itself (a null, an <c>object</c>, an array) would bind the NORMAL
    /// form in C# (<c>MaxString(null)</c> is the empty span, not a span of one null), so it prints cast to the element type, which only the expanded form accepts.</summary>
    private string ExpandedElement(EmitExpr element, EmitType elementType, int count) =>
        count == 1 && (element is Constant { Value: null } || EmitTypeText.Is(elementType, Primitive.Object) || elementType is ArrayType)
            ? $"({CSharpTypeText.Of(elementType)}){Operand(element)}"
            : Print(element);

    /// <summary>The property an accessor belongs to (<c>get_Numeric</c> is <c>Numeric</c>; an indexer's is never printed by name).</summary>
    private static string PropertyName(MethodRef accessor) =>
        accessor.Name.Length > 4 && accessor.Name.IndexOf('_') == 3 ? accessor.Name[4..] : throw new InvalidOperationException($"the accessor {accessor.Name} is no get_/set_ name");

    string IEmitExprVisitor<string>.Visit(New n)
    {
        var named = CallStyle.NamedArguments(n.Ctor);
        var args = named.IsEmpty ? Arguments(n.Args, n.Ctor.ParameterTypes, n.Ctor.Defaults, n.Ctor.IsParams) : NamedArguments(n.Args, n.Ctor.ParameterTypes, n.Ctor.Defaults, "new " + CSharpTypeText.Of(n.Ctor.DeclaringType), named);
        return $"new {CSharpTypeText.Of(n.Ctor.DeclaringType)}({string.Join(", ", args)})";
    }

    string IEmitExprVisitor<string>.Visit(NewArray n) => $"new {CSharpTypeText.Of(n.Element)}[{Print(n.Length)}]";

    /// <summary>A span of constants prints as the collection expression <c>[a, b]</c> the emitters wrote (kb/Work PB6912): its target, a <c>ReadOnlySpan&lt;T&gt;</c> parameter, types it.</summary>
    string IEmitExprVisitor<string>.Visit(SpanInit n) => $"[{string.Join(", ", n.Elements.Select(Target))}]";

    string IEmitExprVisitor<string>.Visit(ArrayInit n) =>
        $"new {CSharpTypeText.Of(n.Element)}[] {{ {string.Join(", ", n.Elements.Select(Target))} }}";

    /// <summary><c>new T { Member = value, … }</c>: a construction with no arguments prints without its parentheses, as C# source states an initializer; one with arguments keeps them.</summary>
    string IEmitExprVisitor<string>.Visit(ObjectInit n)
    {
        string construction = n.New.Args.IsDefaultOrEmpty ? $"new {CSharpTypeText.Of(n.New.Ctor.DeclaringType)}" : Print(n.New);
        return $"{construction} {{ {string.Join(", ", n.Inits.Select(i => i.Accept(_memberInits ??= new MemberInitPrinter(this))))} }}";
    }

    /// <summary>The exhaustive printer of a member initializer (a kind added to the tree fails to compile here).</summary>
    private sealed class MemberInitPrinter(CSharpExprPrinter printer) : IMemberInitVisitor<string>
    {
        public string Visit(PropertyInit n) => $"{n.Property.Name} = {printer.Target(n.Value)}";
        public string Visit(FieldInit n) => $"{n.Field.Name} = {printer.Target(n.Value)}";
    }

    /// <summary><c>record with { P = value, … }</c> (kb/Work PB6912: the host entry's argument with its length and description, <c>CallEmitter.Described</c>).</summary>
    string IEmitExprVisitor<string>.Visit(CloneWith n) =>
        $"{Operand(n.Record)} with {{ {string.Join(", ", n.Inits.Select(i => i.Accept(_memberInits ??= new MemberInitPrinter(this))))} }}";

    string IEmitExprVisitor<string>.Visit(Conversion n) => n.Implicit
        ? throw new InvalidOperationException($"an implicit conversion to {CSharpTypeText.Of(n.To)} stands where C# would not apply it (B2): the lowering writes it explicit")
        : n.Kind == ConversionKind.TryReference ? $"({Print(n.Operand)} as {CSharpTypeText.Of(n.To)})"
        : $"({CSharpTypeText.Of(n.To)})({Print(n.Operand)})";

    string IEmitExprVisitor<string>.Visit(Unary n) => n.Op switch
    {
        UnaryOp.Negate => "-" + Operand(n.Operand),
        UnaryOp.Not => "!" + Operand(n.Operand),
        _ => "~" + Operand(n.Operand),
    };

    string IEmitExprVisitor<string>.Visit(Binary n) =>
        $"{Operand(n.Left)} {(n.Checked ? throw Unbuilt(n) : BinarySymbol(n.Op))} {Operand(n.Right)}";

    string IEmitExprVisitor<string>.Visit(Logical n) => string.Join(n.Op == LogicalOp.AndAlso ? " && " : " || ", n.Operands.Select(Operand));

    string IEmitExprVisitor<string>.Visit(Conditional n) => $"{Operand(n.Condition)} ? {Arm(n.WhenTrue)} : {Arm(n.WhenFalse)}";

    /// <summary><c>x is pattern d</c> (kb/Work PB6912): the designation, when there is one, after the pattern.</summary>
    string IEmitExprVisitor<string>.Visit(IsPattern n) => $"{Operand(n.Operand)} is {Pattern(n.Pattern)}{(n.Designation is { } d ? " " + d.Name : "")}";

    /// <summary><c>x?.P</c> (kb/Work PB6912). It is no atom: as an operand it is parenthesized, so a member access after it never joins its null-propagating chain.</summary>
    string IEmitExprVisitor<string>.Visit(NullConditionalGet n) => $"{Operand(n.Receiver)}?.{PropertyName(n.Getter)}";

    /// <summary><c>a.Length</c> of an array (kb/Work PB6912).</summary>
    string IEmitExprVisitor<string>.Visit(ArrayLength n) => $"{Operand(n.Array)}.Length";

    /// <summary><c>local++</c>: the old value, the local increased by one.</summary>
    /// <summary><c>receiver[index] op= value</c>.</summary>
    string IEmitExprVisitor<string>.Visit(IndexerCompound n) => $"{Receiver(n.Receiver)}[{Print(n.Index)}] {CompoundOperator(n.Op)}= {Print(n.Value)}";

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

    string IEmitExprVisitor<string>.Visit(PostIncrement n) => $"{Print(n.Place)}++";

    /// <summary><c>a ?? b</c> (kb/Work PB6912).</summary>
    string IEmitExprVisitor<string>.Visit(Coalesce n) => $"{Operand(n.Left)} ?? {Arm(n.Right)}";

    /// <summary>An arm of a conditional or the right of <c>??</c>: an operand, or a throw expression unparenthesized (C# refuses <c>(throw e)</c>, CS8115).</summary>
    private string Arm(EmitExpr arm) => arm is ThrowExpr ? Print(arm) : Operand(arm);

    /// <summary><c>throw e</c> as an expression (kb/Work PB6912): the checker admits it only where C# does.</summary>
    string IEmitExprVisitor<string>.Visit(ThrowExpr n) => $"throw {Operand(n.Exception)}";

    string IEmitExprVisitor<string>.Visit(IsNull n) => $"{Operand(n.Operand)} is {(n.Negated ? "not " : "")}null";

    string IEmitExprVisitor<string>.Visit(IsType n) => $"{Operand(n.Operand)} is {CSharpTypeText.Of(n.Tested)}";

    string IEmitExprVisitor<string>.Visit(AsType n) => $"{Operand(n.Operand)} as {CSharpTypeText.Of(n.Target)}";

    string IEmitExprVisitor<string>.Visit(StringConcat n) => string.Join(" + ", n.Parts.Select(Operand));

    /// <summary>A lambda whose body is the one expression it returns prints expression-bodied (<c>(int p) =&gt; value</c>), a <c>static</c> one with the modifier; a <see cref="ParamPlace"/>
    /// inside it prints its own name, which the checker holds to the lambda's parameter at its index (kb/Work PB6893). A body of statements prints on the lambda's one line,
    /// <c>(string v) =&gt; { stmt; … }</c>, each statement as <see cref="CSharpStmtPrinter.OneLine"/> writes it (kb/Work PB6912: the host entry's write-back closure
    /// <c>__v =&gt; { cell.Ref = __v; }</c>). A lambda of an environment (<see cref="Lambda.EnvironmentId"/>) reads its captured variables by name (<see cref="CapturedPlace"/>):
    /// C# makes the display class from what it captures.</summary>
    string IEmitExprVisitor<string>.Visit(Lambda n)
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

    /// <summary>A method group: the method's name, qualified by its type unless it is the type being printed (kb/Work PB6902); an instance method's by its receiver unless
    /// the receiver is <c>this</c>, which C# leaves implicit as it does for a call (kb/Work PB6977).</summary>
    string IEmitExprVisitor<string>.Visit(MethodGroup n) => n.Receiver switch
    {
        Load { Place: ThisPlace } => n.Method.Name,
        { } receiver => $"{Receiver(receiver)}.{n.Method.Name}",
        null => n.Method.DeclaringType is ModuleType m && IsSelf(m) ? n.Method.Name : $"{StaticQualifier(n.Method.DeclaringType)}.{n.Method.Name}",
    };

    /// <summary><c>subject switch { pattern =&gt; value, …, _ =&gt; default }</c>.</summary>
    string IEmitExprVisitor<string>.Visit(SwitchExpr n) =>
        $"{Operand(n.Subject)} switch {{ {string.Concat(n.Arms.Select(a => $"{Pattern(a.Pattern)} => {Target(a.Value)}, "))}_ => {Target(n.Default)} }}";

    private string Pattern(EmitPattern pattern) => pattern.Accept(_patterns ??= new PatternPrinter(this));

    /// <summary>The exhaustive printer of a pattern (a pattern kind added to the tree fails to compile here).</summary>
    private sealed class PatternPrinter(CSharpExprPrinter printer) : IEmitPatternVisitor<string>
    {
        public string Visit(ConstantPattern n) => printer.Print(n.Value);
        public string Visit(RelationalPattern n) => $"{BinarySymbol(n.Op)} {printer.Print(n.Bound)}";
        public string Visit(AndPattern n) => $"{Conjunct(n.Left)} and {Conjunct(n.Right)}";
        public string Visit(TypePattern n) => CSharpTypeText.Of(n.Tested);
        public string Visit(OrPattern n) => $"{n.Left.Accept(this)} or {n.Right.Accept(this)}";
        public string Visit(VarPattern n) => "var";

        /// <summary>An operand of <c>and</c>: C# binds <c>and</c> tighter than <c>or</c>, so a disjunction there is parenthesized.</summary>
        private string Conjunct(EmitPattern operand) => operand is OrPattern ? $"({operand.Accept(this)})" : operand.Accept(this);
        public string Visit(PropertyPattern n) => n.Subpatterns.IsEmpty ? "{ }" : $"{{ {string.Join(", ", n.Subpatterns.Select(s => $"{s.Property.Name}: {s.Pattern.Accept(this)}"))} }}";
    }

    /// <summary>The hatch's expression: the text its recording holds (one line), its holes printed in place.</summary>
    string IEmitExprVisitor<string>.Visit(UnconvertedExpr n)
    {
        var text = new StringBuilder();
        foreach (var operation in n.Recording)
        {
            if (operation.Kind != RecordedKind.Line) throw new InvalidOperationException($"an unconverted expression ({n.Site}) recorded a {operation.Kind}: it holds lines of text only");
            text.Append(HolePrinter.Splice(operation, this));
        }
        return text.ToString();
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

    public static string Of(Constant n)
    {
        if (n.Value is null) return "null";
        if (n.ConstantType is RuntimeType enumType)
        {
            string typeText = CSharpTypeText.Of(enumType);
            return string.Join(" | ", RuntimeEnumNames.Members(enumType.Type, n.Value).Select(member => typeText + "." + member));
        }
        return n.Value switch
        {
            string s => CSharpLiteral.Format(s, quote: true),
            char c => CSharpLiteral.Format(c, quote: true),
            bool b => b ? "true" : "false",
            int i => i.ToString(CultureInfo.InvariantCulture),
            byte by => by.ToString(CultureInfo.InvariantCulture),   // an element of a byte span initializer, a constant conversion (the segment table of an overlayed program)
            ushort us => us.ToString(CultureInfo.InvariantCulture),   // an element of a ushort[] initializer, a constant conversion (kb/Work PB6902: a collating table)
            long l => l.ToString(CultureInfo.InvariantCulture) + "L",
            uint u => u.ToString(CultureInfo.InvariantCulture) + "U",
            ulong ul => ul.ToString(CultureInfo.InvariantCulture) + "UL",
            double d => DoubleText(d),
            float f => SingleText(f),
            _ => throw new NotSupportedException($"the C# printer has no spelling of a {n.Value.GetType().Name} constant yet (kb/Work PB6863)"),
        };
    }
}
