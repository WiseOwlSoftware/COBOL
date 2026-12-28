// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Globalization;
using System.Runtime.CompilerServices;

using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Roslyn;

/// <summary>
/// A runtime call whose parts are all constants, as the compile-time fold (<see cref="ConstantFold"/>) evaluates it: literals, enum values and static members of the runtime,
/// conversions to a numeric type, arrays, and calls over them. A call inside it that the fold has judged already is its value (<see cref="Held"/>).
/// </summary>
internal abstract record ConstantNode
{
    /// <summary>A value of a CLR type (<c>int</c>, <c>long</c>, <c>double</c>, <c>string</c>, <c>char</c>, <c>bool</c>, <c>Int128</c>) or null.</summary>
    internal sealed record Literal(object? Value) : ConstantNode;

    /// <summary>The value a call was found to have, under each culture the fold evaluates in.</summary>
    internal sealed record Held(ConstantEvaluator.Typed[] ByCulture) : ConstantNode;

    /// <summary>An enum value or a static field, by the name of its type and its own.</summary>
    internal sealed record Member(string Type, string Name) : ConstantNode;

    /// <summary>One argument of a call, given by position or by the name of its parameter.</summary>
    internal sealed record Argument(string? Name, ConstantNode Value);

    /// <summary>A static call.</summary>
    internal sealed record Call(string Type, string Method, Argument[] Arguments) : ConstantNode;

    /// <summary>A call of a method on a value of a runtime type.</summary>
    internal sealed record InstanceCall(ConstantNode Target, string Name, Argument[] Arguments) : ConstantNode;

    /// <summary>A property of a value of a runtime type.</summary>
    internal sealed record Property(ConstantNode Target, string Name) : ConstantNode;

    /// <summary>An array of <paramref name="Element"/>.</summary>
    internal sealed record NewArray(Type Element, ConstantNode[] Items) : ConstantNode;

    /// <summary>The elements of a span, typed by the parameter they initialize.</summary>
    internal sealed record Collection(ConstantNode[] Items) : ConstantNode;

    /// <summary>A conversion to a numeric type.</summary>
    internal sealed record Cast(Type Target, ConstantNode Operand) : ConstantNode;
}

/// <summary>The fold gave up: the expression is not a constant the compiler can evaluate, or evaluating it would not be the run-time
/// call. Never an error; the call stays in the generated program.</summary>
internal sealed class FoldDeclined(string reason) : Exception(reason);

/// <summary>
/// Reads a runtime call node whose arguments are constants as a <see cref="ConstantNode"/>. Constants, the conversions, arrays, static runtime fields and calls over them that
/// <see cref="Read"/> names are read; any other node makes the call no constant, so it is left as it is.
/// <para>The fold is offered a call before the call around it, and what it finds is kept with the node (<see cref="Judge"/>), so a call is read and evaluated once however
/// deep it stands in others.</para>
/// </summary>
internal static class ConstantCalls
{
    /// <summary>What the fold found of a call: its value under each culture, or null where it has none.</summary>
    private sealed record Judgement(ConstantEvaluator.Typed[]? ByCulture);

    private static readonly ConditionalWeakTable<EmitExpr, Judgement> s_judged = [];

    /// <summary>Records what the fold found of <paramref name="call"/>: <paramref name="byCulture"/>, or null, no value. A call that has one without a value among its arguments has
    /// none either.</summary>
    public static void Judge(EmitExpr call, ConstantEvaluator.Typed[]? byCulture) => s_judged.AddOrUpdate(call, new Judgement(byCulture));

    /// <summary>The constant expression <paramref name="node"/> is, or null when any part of it is no constant.</summary>
    public static ConstantNode? Read(EmitExpr node)
    {
        switch (node)
        {
            case Call judged when s_judged.TryGetValue(judged, out var found): return found.ByCulture is { } values ? new ConstantNode.Held(values) : null;
            case Constant { ConstantType: RuntimeType enumType, Value: { } enumValue } when Enumerator(enumType, enumValue) is { } member:
                return new ConstantNode.Member(enumType.Type.Name, member);
            case Constant { Value: null, ConstantType: PrimitiveType { Kind: Primitive.String } }: return new ConstantNode.Literal(null);
            case Constant { Value: long or int or bool or char or string } literal: return new ConstantNode.Literal(literal.Value);
            case Constant { Value: double real }: return HasLiteral(real) ? new ConstantNode.Literal(real) : null;
            case New { Ctor.DeclaringType: PrimitiveType { Kind: Primitive.String }, Args: [Constant { Value: char fill }, Constant { Value: int count }] }:
                return new ConstantNode.Literal(new string(fill, count));   // a figurative constant's one occurrence (§2023:8.3.3.6.4)
            case New { Ctor.DeclaringType: var wideType, Args: [Constant { Value: ulong high }, Constant { Value: ulong low }] } when wideType is PrimitiveType { Kind: Primitive.Int128 } or RuntimeType { Type.Name: "Int128" }:
                return new ConstantNode.Literal(new Int128(high, low));
            case New { Ctor.DeclaringType: GenericInstance { Args: [PrimitiveType { Kind: Primitive.Int32 or Primitive.Int64 }] }, Args: [var present] }:
                return Read(present);   // an int entering an int? parameter (a long a long?) folds as the number it is
            case DefaultValue { ValueType: GenericInstance { Args: [PrimitiveType { Kind: Primitive.Int32 or Primitive.Int64 }] } }:
            case DefaultValue { ValueType: GenericInstance { Definition: RuntimeType { Type.Name: "Nullable`1" } } }:   // a nullable enum (the rounding a standard-decimal intermediate leaves unstated)
                return new ConstantNode.Literal(null);
            case Conversion { Operand: { Type: PrimitiveType { Kind: Primitive.Int64 or Primitive.Int32 } } widened, To: PrimitiveType { Kind: Primitive.Int128 }, Kind: ConversionKind.UserDefined }:
                return Read(widened);   // a long entering an Int128 parameter folds as the long it is
            case Conversion { Operand: var operand, To: PrimitiveType { Kind: Primitive.Int128 }, Kind: ConversionKind.UserDefined }:
                return Read(operand) is { } inner ? new ConstantNode.Cast(typeof(Int128), inner) : null;
            case Conversion { Operand: { Type: ArrayType } array, Kind: ConversionKind.UserDefined, UserMethod.Name: "op_Implicit" }:
                return Read(array);   // an array entering a ReadOnlySpan parameter folds as the array it is
            case Conversion { Operand: var real, To: PrimitiveType { Kind: Primitive.Double }, Kind: ConversionKind.Identity or ConversionKind.NumericWiden }:
                return Read(real) is { } number ? new ConstantNode.Cast(typeof(double), number) : null;
            case Load { Place: FieldPlace { Instance: null, Field: { IsStatic: true, DeclaringType: RuntimeType owner } field } }:
                return new ConstantNode.Member(owner.Type.Name, field.Name);   // CobolDec.E, CobolDec.Pi
            case SpanInit { Elements: var elements }:
                return ReadAll(elements) is { } items ? new ConstantNode.Collection(items) : null;
            case ArrayInit { Element: var element, Elements: var elements }:
                return ElementType(element) is { } type && ReadAll(elements) is { } entries ? new ConstantNode.NewArray(type, entries) : null;
            case Call { Target.Definition: { DeclaringType: RuntimeType callee } method, Receiver: null, Args: var arguments }:
                return Arguments(method, arguments) is { } read ? new ConstantNode.Call(callee.Type.Name, method.Name, read) : null;
            case Call { Target.Definition: { } method, Receiver: { } receiver, Args: var arguments }:
                if (Read(receiver) is not { } target || Arguments(method, arguments) is not { } given) return null;
                return method.Name.StartsWith("get_", StringComparison.Ordinal) && given.Length == 0
                    ? new ConstantNode.Property(target, method.Name[4..])
                    : new ConstantNode.InstanceCall(target, method.Name, given);
            default: return null;
        }
    }

    /// <summary>Has <paramref name="v"/> a literal in the generated program? A NaN, an infinity and a negative zero have none.</summary>
    internal static bool HasLiteral(double v) => double.IsFinite(v) && !(v == 0 && double.IsNegative(v));

    /// <summary>The arguments of a call: one that states the parameter's own default is left out, and the arguments after a left-out one are named; null when an argument is no
    /// constant.</summary>
    private static ConstantNode.Argument[]? Arguments(MethodRef method, ImmutableArray<EmitExpr> arguments)
    {
        // a params call's expanded form: the elements are the last arguments
        if (method.IsParams && arguments is [.., ArrayInit expanded])
            return Arguments(method, arguments[..^1]) is { } before && ReadAll(expanded.Elements) is { } elements
                ? [.. before, .. elements.Select(static e => new ConstantNode.Argument(null, e))] : null;
        int count = arguments.Length;
        while (count > 0 && StatesDefault(method, arguments, count - 1)) count--;
        var read = new List<ConstantNode.Argument>(count);
        bool omitted = false;
        for (int i = 0; i < count; i++)
        {
            if (StatesDefault(method, arguments, i))
            {
                omitted = true;
                continue;
            }
            string? name = omitted ? method.Defaults.FirstOrDefault(d => d.Position == i)?.Name : null;
            if (omitted && name is null || Read(arguments[i]) is not { } value) return null;
            read.Add(new ConstantNode.Argument(name, value));
        }
        return [.. read];
    }

    private static bool StatesDefault(MethodRef method, ImmutableArray<EmitExpr> arguments, int at) =>
        method.Defaults.FirstOrDefault(d => d.Position == at) is { } declared
        && (arguments[at] is DefaultValue && declared.Value is null
            || arguments[at] is Constant { Value: null } && declared.Value is null
            || arguments[at] is Constant { Value: var stated and not null } && Equals(stated, declared.Value));

    private static Type? ElementType(EmitType element) => element switch
    {
        PrimitiveType { Kind: Primitive.String } => typeof(string),
        PrimitiveType { Kind: Primitive.Int32 } => typeof(int),
        PrimitiveType { Kind: Primitive.Int64 } => typeof(long),
        PrimitiveType { Kind: Primitive.Double } => typeof(double),
        PrimitiveType { Kind: Primitive.Int128 } => typeof(Int128),
        _ => null,
    };

    private static ConstantNode[]? ReadAll(ImmutableArray<EmitExpr> operands)
    {
        var read = new ConstantNode[operands.Length];
        for (int i = 0; i < read.Length; i++)
        {
            if (Read(operands[i]) is not { } value) return null;
            read[i] = value;
        }
        return read;
    }

    /// <summary>The member name of the runtime enum constant <paramref name="value"/>, or null when the type is no enum of the runtime or the value is no one member of it.</summary>
    private static string? Enumerator(RuntimeType type, object value)
    {
        var enumType = typeof(Runtime.Values.Numeric.CobolRounding).Assembly.GetType((type.Type.Namespace.Length == 0 ? "" : type.Type.Namespace + ".") + type.Type.Name, throwOnError: false);
        return enumType is { IsEnum: true } ? Enum.GetName(enumType, Enum.ToObject(enumType, Convert.ToInt64(value, CultureInfo.InvariantCulture))) : null;
    }
}
