// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// ⛔ THE INTRINSIC FUNCTIONS' RUNTIME CALLS AS EMIT-TREE NODES (ISO §2023:15; DESIGN-emit-tree.md section 4): the one builder of a call of a runtime body
/// (<c>CobolIntrinsics</c>, <c>CobolDate</c>, <c>CobolLocale</c>, <c>EcFunctions</c>, <c>CobolModule</c>, <c>FunctionValueField</c>) that the intrinsic renderer names by the
/// <c>nameof</c>-anchored constants of <see cref="IntrinsicBody"/>, <see cref="DateBody"/>, <see cref="LocaleBody"/> and <see cref="EcBody"/>. The renderer's arms are keyed on the
/// function, never on the C# overload set, so the overload the call binds is chosen here, once, as C# chooses it: the candidates of the name are the catalogue's
/// (<see cref="RuntimeRefs.All"/>), an argument converts to its parameter by the implicit conversions C# applies (a <c>long</c> or an <c>int</c> to an <c>Int128</c> through
/// <c>Int128</c>'s operator, an <c>int</c> to a <c>long</c> or a <c>double</c>, a value to its <c>Nullable</c>), an argument the call omits takes the parameter's own default, a named
/// argument its parameter's place, and trailing arguments of a <c>params</c> body are its elements. A call that binds no overload, or two equally, is a defect of the renderer and throws.
/// <para>A call whose arguments are all constants is folded to its value by the one compile-time fold (<see cref="ConstantFold.Fold"/>), as the text channel's call was.</para>
/// The caller holds the <see cref="EmitBuilder.Family"/> scope the nodes are stamped with.
/// </summary>
internal readonly struct IntrinsicNodes(EmitBuilder b)
{
    /// <summary>A named argument: the parameter it fills and its value.</summary>
    internal readonly record struct Named(string Parameter, EmitExpr Value);

    /// <summary>The builder the nodes are made by.</summary>
    public EmitBuilder B => b;

    /// <summary>The numeric kernels over the same builder.</summary>
    public NumNodes K => new(b);

    private static readonly PrimitiveType Str = new(Primitive.String);

    // ── constants ────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>A string constant.</summary>
    public EmitExpr S(string value) => b.Constant(Str, value);

    /// <summary>A string constant, or the null string when <paramref name="value"/> is null.</summary>
    public EmitExpr SOrNull(string? value) => b.Constant(Str, value);

    /// <summary>An <c>int</c> constant.</summary>
    public EmitExpr I(int value) => b.Constant(NumNodes.Int, value);

    /// <summary>A <c>bool</c> constant.</summary>
    public EmitExpr Flag(bool value) => b.Constant(NumNodes.Bool, value);

    /// <summary>The runtime enum member <paramref name="member"/> of <paramref name="type"/>, as the typed constant of its underlying value.</summary>
    public EmitExpr Enum(EmitType type, int member) => b.Constant(type, member);

    // ── the runtime bodies ───────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>A call of the <c>CobolIntrinsics</c> body <paramref name="method"/> (an <see cref="IntrinsicBody"/> constant), folded when every argument is a constant.</summary>
    public EmitExpr Body(string method, params EmitExpr[] arguments) => Fold(Call("CobolIntrinsics", method, arguments, []));

    /// <summary><see cref="Body(string, EmitExpr[])"/> with named arguments (<c>commaMode: true</c>, <c>anycase: true</c>).</summary>
    public EmitExpr BodyNamed(string method, EmitExpr[] arguments, params Named[] named) => Fold(Call("CobolIntrinsics", method, arguments, named));

    /// <summary>A call of the <c>CobolDate</c> body <paramref name="method"/> (a <see cref="DateBody"/> constant), folded when every argument is a constant.</summary>
    public EmitExpr Date(string method, params EmitExpr[] arguments) => Fold(Call("CobolDate", method, arguments, []));

    /// <summary><see cref="Date(string, EmitExpr[])"/> with named arguments (<c>leapSecond: true</c>, <c>unbounded: true</c>).</summary>
    public EmitExpr DateNamed(string method, EmitExpr[] arguments, params Named[] named) => Fold(Call("CobolDate", method, arguments, named));

    /// <summary>A call of the <c>CobolLocale</c> body <paramref name="method"/> (a <see cref="LocaleBody"/> constant).</summary>
    public EmitExpr Locale(string method, params EmitExpr[] arguments) => Call("CobolLocale", method, arguments, []);

    /// <summary><see cref="Locale(string, EmitExpr[])"/> with named arguments.</summary>
    public EmitExpr LocaleNamed(string method, EmitExpr[] arguments, params Named[] named) => Call("CobolLocale", method, arguments, named);

    /// <summary>A last-exception read, <c>EcFunctions.{method}(arguments)</c> (an <see cref="EcBody"/> constant).</summary>
    public EmitExpr Ec(string method, params EmitExpr[] arguments) => Call("EcFunctions", method, arguments, []);

    /// <summary>A call of the static member <paramref name="method"/> of the runtime type <paramref name="type"/>, folded when every argument is a constant.</summary>
    public EmitExpr Static(string type, string method, params EmitExpr[] arguments) => Fold(Call(type, method, arguments, []));

    /// <summary>A call of the static member <paramref name="method"/> of the runtime type <paramref name="type"/>, never folded (a body that reads the run unit).</summary>
    public EmitExpr StaticUnfolded(string type, string method, params EmitExpr[] arguments) => Call(type, method, arguments, []);

    private EmitExpr Fold(EmitExpr call) => ConstantFold.Fold(b, call);

    // ── overload resolution ──────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    private static readonly Lazy<ILookup<(string Type, string Method), MethodRef>> Catalogue = new(() =>
        RuntimeRefs.All.Select(r => r.Reference).OfType<MethodRef>()
            .Where(m => m is { IsStatic: true, DeclaringType: RuntimeType })
            .ToLookup(m => (((RuntimeType)m.DeclaringType).Type.Name, m.Name)));

    private EmitExpr Call(string type, string method, EmitExpr[] positional, Named[] named)
    {
        var candidates = Catalogue.Value[(type, method)].ToList();
        if (candidates.Count == 0) throw new InvalidOperationException($"the runtime catalogue has no static member {type}.{method}");
        (MethodRef Method, ImmutableArray<EmitExpr> Arguments, int Rank)? best = null;
        bool ambiguous = false;
        foreach (var candidate in candidates)
        {
            if (Bind(candidate, positional, named) is not { } bound) continue;
            if (best is null || bound.Rank < best.Value.Rank) { best = (candidate, bound.Arguments, bound.Rank); ambiguous = false; }
            else if (bound.Rank == best.Value.Rank) ambiguous = true;
        }
        if (best is null)
            throw new InvalidOperationException($"no overload of {type}.{method} takes ({string.Join(", ", positional.Select(a => EmitTypeText.Format(a.Type)))}"
                + (named.Length == 0 ? "" : "; " + string.Join(", ", named.Select(n => n.Parameter))) + ")");
        if (ambiguous) throw new InvalidOperationException($"the call of {type}.{method} binds more than one overload equally");
        return b.Call(best.Value.Method, null, best.Value.Arguments);
    }

    /// <summary>The arguments of a call of <paramref name="method"/> as written, each converted to its parameter and the omitted ones defaulted, with the rank of the binding
    /// (the number of conversions, a <c>params</c> expansion counting one more); null when the call binds no such overload.</summary>
    private (ImmutableArray<EmitExpr> Arguments, int Rank)? Bind(MethodRef method, EmitExpr[] positional, Named[] named)
    {
        var parameters = method.ParameterTypes;
        int fixedCount = method.IsParams ? parameters.Length - 1 : parameters.Length;
        bool expanded = method.IsParams && (positional.Length != parameters.Length || Convert(positional[^1], parameters[^1]) is null);
        if (!expanded && positional.Length > parameters.Length) return null;
        if (expanded && positional.Length < fixedCount) return null;
        if (expanded && named.Length != 0) return null;
        var arguments = new EmitExpr?[parameters.Length];
        int rank = expanded ? 1 : 0;
        for (int i = 0; i < Math.Min(positional.Length, expanded ? fixedCount : parameters.Length); i++)
        {
            if (Convert(positional[i], parameters[i]) is not { } converted) return null;
            arguments[i] = converted.Value;
            rank += converted.Rank;
        }
        if (expanded)
        {
            var element = ParamsElement(parameters[^1]);
            var elements = new List<EmitExpr>();
            for (int i = fixedCount; i < positional.Length; i++)
            {
                if (Convert(positional[i], element) is not { } converted) return null;
                elements.Add(converted.Value);
                rank += converted.Rank;
            }
            arguments[^1] = b.ArrayInit(element, [.. elements]);
        }
        foreach (var n in named)
        {
            int at = method.Defaults.FirstOrDefault(d => d.Name == n.Parameter)?.Position ?? -1;
            if (at < 0 || arguments[at] is not null) return null;
            if (Convert(n.Value, parameters[at]) is not { } converted) return null;
            arguments[at] = converted.Value;
            rank += converted.Rank;
        }
        for (int i = 0; i < arguments.Length; i++)
        {
            if (arguments[i] is not null) continue;
            if (method.Defaults.FirstOrDefault(d => d.Position == i) is not { } declared) return null;
            arguments[i] = DefaultOf(parameters[i], declared.Value);
        }
        return ([.. arguments.Select(a => a!)], rank);
    }

    private static EmitType ParamsElement(EmitType parameter) => parameter switch
    {
        ArrayType a => a.Element,
        GenericInstance { Args: [var element] } => element,
        _ => throw new InvalidOperationException($"{EmitTypeText.Format(parameter)} is no params parameter"),
    };

    /// <summary>The value an omitted optional argument of type <paramref name="type"/> takes, the parameter's own default.</summary>
    private EmitExpr DefaultOf(EmitType type, object? value)
    {
        if (value is null)
            return type is PrimitiveType { Kind: Primitive.String or Primitive.Object } ? b.Constant(type, null) : b.Default(type);
        return type switch
        {
            PrimitiveType { Kind: Primitive.Boolean } => b.Constant(type, (bool)value),
            PrimitiveType { Kind: Primitive.Int32 } => b.Constant(type, System.Convert.ToInt32(value, System.Globalization.CultureInfo.InvariantCulture)),
            PrimitiveType { Kind: Primitive.Int64 } => b.Constant(type, System.Convert.ToInt64(value, System.Globalization.CultureInfo.InvariantCulture)),
            PrimitiveType { Kind: Primitive.String } => b.Constant(type, (string)value),
            GenericInstance { Args: [PrimitiveType { Kind: Primitive.Int32 }] } nullable => b.New(RuntimeRefs.Nullable_1.New.On(NumNodes.Int), I(System.Convert.ToInt32(value, System.Globalization.CultureInfo.InvariantCulture))),
            _ => throw new InvalidOperationException($"a default of {EmitTypeText.Format(type)} that is {value}"),
        };
    }

    /// <summary><paramref name="argument"/> converted to <paramref name="parameter"/> as C# converts an argument (identity rank 0, an implicit conversion rank 1), or null.</summary>
    private (EmitExpr Value, int Rank)? Convert(EmitExpr argument, EmitType parameter)
    {
        if (EmitTypeText.Same(argument.Type, parameter)) return (argument, 0);
        switch (parameter)
        {
            case PrimitiveType { Kind: Primitive.Int128 }:
                return argument.Type is PrimitiveType { Kind: Primitive.Int32 or Primitive.Int64 or Primitive.UInt64 } ? (K.W(argument), 1) : null;
            case PrimitiveType { Kind: Primitive.Int64 } when argument.Type is PrimitiveType { Kind: Primitive.Int32 }:
                return (argument is Constant { Value: int v } ? b.Constant(parameter, (long)v) : b.Convert(argument, parameter, ConversionKind.NumericWiden), 1);
            case PrimitiveType { Kind: Primitive.Double } when argument.Type is PrimitiveType { Kind: Primitive.Int32 or Primitive.Int64 }:
                return (b.Convert(argument, parameter, ConversionKind.NumericWiden), 1);
            case GenericInstance { Definition: RuntimeType { Type.Name: "Nullable`1" }, Args: [var inner] } when EmitTypeText.Same(argument.Type, inner):
                return (b.New(RuntimeRefs.Nullable_1.New.On(inner), argument), 1);
            case GenericInstance { Definition: RuntimeType { Type.Name: "ReadOnlySpan`1" }, Args: [var spanElement] } when argument.Type is ArrayType array && EmitTypeText.Same(array.Element, spanElement):
                return (b.Convert(argument, parameter, ConversionKind.UserDefined, false, RuntimeRefs.ReadOnlySpan_1.op_Implicit.On(spanElement)), 1);
            case GenericInstance { Definition: RuntimeType { Type.Name: "ReadOnlySpan`1" }, Args: [var readOnlyElement] }
                when argument.Type is GenericInstance { Definition: RuntimeType { Type.Name: "Span`1" }, Args: [var spanOf] } && EmitTypeText.Same(spanOf, readOnlyElement):
                return (b.Convert(argument, parameter, ConversionKind.UserDefined, false, RuntimeRefs.Span_1.op_Implicit.On(readOnlyElement)), 1);
            default:
                return null;
        }
    }

    /// <summary>The span type <c>ReadOnlySpan&lt;T&gt;</c> of <paramref name="element"/>.</summary>
    public static EmitType SpanOf(EmitType element) => new GenericInstance(RuntimeRefs.Types.ReadOnlySpan_1, [element]);

    /// <summary>The array <c>T[]</c> of the written <paramref name="items"/>.</summary>
    public EmitExpr Array(EmitType element, IEnumerable<EmitExpr> items) => b.ArrayInit(element, [.. items]);

    /// <summary>The return type of the body <paramref name="method"/> of the runtime type <paramref name="type"/> (its first overload's: the bodies of a name agree).</summary>
    public static EmitType ReturnOf(string type, string method) =>
        Catalogue.Value[(type, method)].FirstOrDefault()?.ReturnType ?? throw new InvalidOperationException($"the runtime catalogue has no static member {type}.{method}");
}
