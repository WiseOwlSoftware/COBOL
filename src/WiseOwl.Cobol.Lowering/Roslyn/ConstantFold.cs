// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;

using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Roslyn;

/// <summary>
/// ⛔ THE ONE COMPILE-TIME FOLD OF AN INTRINSIC-FUNCTION CALL (the compiler folds anything it can at
/// compile time, rather than at runtime; <c>docs/INTRINSICS_DESIGN.md</c> section "Compile-time fold").
/// <para>The renderer has already decided everything about a call: which runtime body, at which argument carrier, with which arguments. The call node
/// it builds (<see cref="IntrinsicNodes"/>) is read as the C# a constant call is written in (<see cref="ConstantHoles"/>) and parsed (<see cref="ConstantExpressionParser"/>),
/// and when every part of it is a constant it is EVALUATED BY THE RUNTIME BODY ITSELF, by reflection over the runtime assembly the program will
/// run against, and the call is replaced by the constant node of the same static type (<see cref="Fold"/>). There is no second implementation of any function in the
/// compiler, and a function added to the runtime folds with no edit here.</para>
/// <para>What keeps a fold the run-time behaviour, not an approximation of it:
/// (1) the body runs with NO ambient run unit (<see cref="RunUnit.TryRunAmbientFree"/>), so a body that reads the clock, the random sequence, the
/// locale, the last-exception register, the activation's edition or the exception-checking flags an argument error consults, is seen to have
/// touched it and keeps its run-time call; (2) a body that throws (a size error, a domain breach under COBOL-85) is not folded and raises at run
/// time as it always did, so SQRT(-1), CHAR out of range and the other argument errors keep their EC-ARGUMENT-FUNCTION behaviour exactly, whatever
/// the statement's checking turns out to be; (3) the body runs under three cultures and a result that differs is not folded; (4) a call or
/// argument typed <c>double</c> or <c>float</c> is never folded (a transcendental function is the C library's of the machine that runs it, and the
/// compiling machine need not be that one); (5) the literal carries the call's declared C# type, so every consumer sees the type it saw before.
/// Any construct this fold does not recognise leaves the call as it is.</para>
/// <para>The switch <c>WISEOWL_COBOL_FOLD</c> is <c>off</c> (no fold: the differential test's baseline) or <c>trace</c> (every decision to standard error).</para>
/// </summary>
internal static class ConstantFold
{
    private enum Mode { On, Off, Trace }

    /// <summary>A fold switched off for the current async flow only (<see cref="Disabled"/>), so a test that compiles a program both ways does not
    /// change what a parallel test compiles.</summary>
    private static readonly AsyncLocal<bool> s_disabledHere = new();

    private static readonly Mode s_mode = Environment.GetEnvironmentVariable("WISEOWL_COBOL_FOLD")?.Trim().ToLowerInvariant() switch   // not a compilation input: a developer switch (off, trace) that exists to diff the fold; // not a COBOL word: a switch value
    {
        "off" or "0" => Mode.Off,
        "trace" => Mode.Trace,
        _ => Mode.On,
    };

    private static readonly string[] s_cultures = ["", "tr-TR", "th-TH"];

    private static long s_folded;
    private static long s_declined;

    /// <summary>The number of calls folded in this process.</summary>
    internal static long Folded => Interlocked.Read(ref s_folded);

    /// <summary>The number of calls examined and left as run-time calls in this process.</summary>
    internal static long Declined => Interlocked.Read(ref s_declined);

    /// <summary>Is the fold on? (Not under <c>WISEOWL_COBOL_FOLD=off</c>, nor inside <see cref="Disabled"/>.)</summary>
    internal static bool Enabled => s_mode != Mode.Off && !s_disabledHere.Value;

    /// <summary>The scope inside which this async flow compiles without the fold: the baseline of the differential test
    /// (<c>ConstantFoldDifferentialTests</c>).</summary>
    internal static IDisposable Disabled()
    {
        bool prior = s_disabledHere.Value;
        s_disabledHere.Value = true;
        return new Restore(prior);
    }

    private sealed class Restore(bool prior) : IDisposable
    {
        public void Dispose() => s_disabledHere.Value = prior;
    }

    /// <summary>⛔ THE TEXT TWIN OF <see cref="Fold"/> (dies with its last text caller, <c>RuntimeApi.Intrinsic</c>, at the switchover): the text of <paramref name="callText"/>, a runtime call the renderer wrote, folded to its literal when it is a constant call;
    /// otherwise <paramref name="callText"/> itself.</summary>
    public static string Call(string callText)
    {
        if (!Enabled) return callText;
        string? folded = null;
        FoldedValue? foldedValue = null;
        string? reason = null;
        try
        {
            var node = ConstantExpressionParser.Parse(ConstantHoles.Expand(callText));
            bool constant = RunUnit.TryRunAmbientFree(() =>
            {
                try { foldedValue = EvaluateAcrossCultures(node); folded = foldedValue.Value.Text; }
                catch (FoldDeclined d) { reason = d.Message; throw; }
            });
            if (!constant && reason is null) reason = "the body touched the run unit or raised";
        }
        catch (FoldDeclined d)
        {
            reason = d.Message;
        }
        if (folded is not null && reason is null)
        {
            Interlocked.Increment(ref s_folded);
            if (s_mode == Mode.Trace) Console.Error.WriteLine($"FOLD   {callText} => {folded}");
            return folded;
        }
        Interlocked.Increment(ref s_declined);
        if (s_mode == Mode.Trace) Console.Error.WriteLine($"KEEP   {ConstantHoles.Expand(callText)}   ({reason})");
        return callText;
    }

    /// <summary><paramref name="call"/>, a runtime call the renderer built, folded to the constant node of its value when it is a constant call; otherwise <paramref name="call"/> itself.</summary>
    public static EmitExpr Fold(EmitBuilder b, EmitExpr call)
    {
        if (!Enabled) return call;
        FoldedValue? folded = null;
        string? reason = null;
        string? callText = ConstantHoles.TextOf(call);
        if (callText is null) reason = "an argument is not a constant";
        else
        {
            try
            {
                var node = ConstantExpressionParser.Parse(callText);
                bool constant = RunUnit.TryRunAmbientFree(() =>
                {
                    try { folded = EvaluateAcrossCultures(node); }
                    catch (FoldDeclined d) { reason = d.Message; throw; }
                });
                if (!constant && reason is null) reason = "the body touched the run unit or raised";
            }
            catch (FoldDeclined d)
            {
                reason = d.Message;
            }
        }
        if (folded is { } value && reason is null && Constant(b, value.Value, value.Type) is { } literal)
        {
            Interlocked.Increment(ref s_folded);
            if (s_mode == Mode.Trace) Console.Error.WriteLine($"FOLD   {callText} => {value.Text}");
            return literal;
        }
        Interlocked.Increment(ref s_declined);
        if (s_mode == Mode.Trace) Console.Error.WriteLine($"KEEP   {callText}   ({reason ?? "the result has no constant node"})");
        return call;
    }

    /// <summary>A folded value: the value, its static type, and its literal text (the culture comparison's witness).</summary>
    private readonly record struct FoldedValue(object Value, Type Type, string Text);

    /// <summary>The constant node of <paramref name="value"/> in the static type <paramref name="type"/> the call declared, or null when the type has no literal: the node
    /// <see cref="Render"/>'s text spells.</summary>
    private static EmitExpr? Constant(EmitBuilder b, object value, Type type)
    {
        var k = new NumNodes(b);
        if (type == typeof(long)) return b.Constant(NumNodes.Long, (long)value);
        if (type == typeof(int)) return b.Constant(NumNodes.Int, (int)value);
        if (type == typeof(bool)) return b.Constant(NumNodes.Bool, (bool)value);
        if (type == typeof(string)) return b.Constant(NumNodes.Str, (string)value);
        if (type == typeof(Int128)) return Wide(b, k, (Int128)value);
        if (type == typeof(CobolDec))
        {
            var d = (CobolDec)value;
            return b.Call(RuntimeRefs.CobolDec.From, null, Wide(b, k, d.Sig), b.Constant(NumNodes.Int, -d.Exp));
        }
        if (type == typeof(double)) return b.Constant(NumNodes.Dbl, (double)value);
        return null;
    }

    private static EmitExpr Wide(EmitBuilder b, NumNodes k, Int128 v)
    {
        if (v >= long.MinValue + 1 && v <= long.MaxValue) return k.W(b.Constant(NumNodes.Long, (long)v));
        var bits = (UInt128)v;
        return b.New(RuntimeRefs.Int128.New, b.Constant(NumNodes.ULong, (ulong)(bits >> 64)), b.Constant(NumNodes.ULong, (ulong)bits));
    }

    private static FoldedValue EvaluateAcrossCultures(ConstantNode node)
    {
        var thread = Thread.CurrentThread;
        var culture = thread.CurrentCulture;
        var uiCulture = thread.CurrentUICulture;
        FoldedValue? first = null;
        try
        {
            foreach (string name in s_cultures)
            {
                CultureInfo c;
                try { c = CultureInfo.GetCultureInfo(name); }
                catch (CultureNotFoundException) { continue; }
                thread.CurrentCulture = c;
                thread.CurrentUICulture = c;
                var (value, type) = ConstantEvaluator.Evaluate(node);
                string text = Render(value, type) ?? throw new FoldDeclined($"result type {type?.Name} has no literal");
                if (first is null) first = new FoldedValue(value!, type!, text);
                else if (first.Value.Text != text) throw new FoldDeclined("the value depends on the culture");
            }
        }
        finally
        {
            thread.CurrentCulture = culture;
            thread.CurrentUICulture = uiCulture;
        }
        return first ?? throw new FoldDeclined("no culture");
    }

    /// <summary>The longest string result written as a literal into the program.</summary>
    private const int MaxStringLiteral = 8192;

    /// <summary>The literal of <paramref name="value"/> in the static type <paramref name="type"/> the call declared, or null when the type has
    /// no literal this fold writes. A literal of the type is a text the parser reads back, so a folded call can be the argument of the next.</summary>
    private static string? Render(object? value, Type? type)
    {
        if (value is null || type is null) return null;
        if (type == typeof(long)) return Long((long)value);
        if (type == typeof(int)) return Int((int)value);
        if (type == typeof(bool)) return (bool)value ? "true" : "false";
        if (type == typeof(string)) return ((string)value).Length <= MaxStringLiteral ? CSharpLiteral.Format((string)value, quote: true) : null;
        if (type == typeof(Int128)) return Wide((Int128)value);
        if (type == typeof(CobolDec))
        {
            var d = (CobolDec)value;
            return $"{nameof(CobolDec)}.{nameof(CobolDec.From)}({Wide(d.Sig)}, {Int(-d.Exp)})";
        }
        if (type == typeof(double)) return Binary64((double)value);
        return null;
    }

    /// <summary>The literal of a binary64 value: the shortest round-trip text ("R") with the <c>D</c> suffix, read back through the parser and compared by bits, so the literal is the value
    /// exactly or no literal. A NaN, an infinity and a negative zero have no such literal and keep the call.</summary>
    internal static string Binary64(double v)
    {
        if (!double.IsFinite(v) || (v == 0 && double.IsNegative(v))) throw new FoldDeclined("a binary64 NaN, infinity or negative zero has no literal");
        string digits = Math.Abs(v).ToString("R", CultureInfo.InvariantCulture);
        string text = (v < 0 ? "(-" : "(") + digits + "D)";
        var (back, _) = ConstantEvaluator.Evaluate(ConstantExpressionParser.Parse(text));
        if (back is not double d || BitConverter.DoubleToInt64Bits(d) != BitConverter.DoubleToInt64Bits(v))
            throw new FoldDeclined("a binary64 literal does not read back to the same bits");
        return text;
    }

    private static string Long(long v) => v switch
    {
        long.MinValue => throw new FoldDeclined("long.MinValue has no literal"),
        < 0 => $"({v.ToString(CultureInfo.InvariantCulture)}L)",
        _ => $"{v.ToString(CultureInfo.InvariantCulture)}L",
    };

    private static string Int(int v) => v switch
    {
        int.MinValue => throw new FoldDeclined("int.MinValue has no literal"),
        < 0 => $"({v.ToString(CultureInfo.InvariantCulture)})",
        _ => v.ToString(CultureInfo.InvariantCulture),
    };

    private static string Wide(Int128 v)
    {
        if (v >= long.MinValue + 1 && v <= long.MaxValue) return $"((global::System.Int128){Long((long)v)})";
        var bits = (UInt128)v;
        return $"new global::System.Int128(0x{(ulong)(bits >> 64):X16}UL, 0x{(ulong)bits:X16}UL)";
    }
}

/// <summary>
/// ⛔ THE CONSTANTS A HOLE STANDS FOR (DESIGN-emit-tree.md section 7): a call the renderer wrote as text names its arguments as holes where an argument is an emit-tree node
/// (<see cref="EmitHole"/>), and the fold reads the constant such a node is. A <see cref="Constant"/>, an <c>Int128</c> widening or <c>Int128.Parse</c>/<c>UInt128.Parse</c> of
/// constants, and a text an unconverted producer wrote (an <see cref="UnconvertedExpr"/> of one line, a folded call's literal) expand to the C# the parser reads; any other node
/// keeps its marker, which the parser declines, so a call whose argument is not a constant is left as it is.
/// </summary>
internal static class ConstantHoles
{
    /// <summary>The C# a constant call node is written as (the grammar <see cref="ConstantExpressionParser"/> reads), or null when any part of it is no constant.</summary>
    public static string? TextOf(EmitExpr call) => Constant(call);

    /// <summary>The text with every constant hole replaced by the literal it stands for.</summary>
    public static string Expand(string text) => EmitHole.Has(text) ? EmitHole.Replace(text, Constant) : text;

    private static string? Constant(EmitNode node)
    {
        switch (node)
        {
            case Constant { ConstantType: RuntimeType enumType, Value: { } enumValue } when Enumerator(enumType, enumValue) is { } members:
                return string.Join(" | ", members.Select(member => enumType.Type.Name.Replace('+', '.') + "." + member));
            case Constant { Value: null, ConstantType: PrimitiveType { Kind: Primitive.String } }: return "null";
            case Constant { Value: long v }: return v < 0 ? $"({v.ToString(CultureInfo.InvariantCulture)}L)" : $"{v.ToString(CultureInfo.InvariantCulture)}L";
            case Constant { Value: int v }: return v < 0 ? $"({v.ToString(CultureInfo.InvariantCulture)})" : v.ToString(CultureInfo.InvariantCulture);
            case Constant { Value: bool v }: return v ? "true" : "false";
            case Constant { Value: char v }: return CSharpLiteral.Format(v, quote: true);
            case New { Ctor.DeclaringType: PrimitiveType { Kind: Primitive.String }, Args: [Constant { Value: char fill }, Constant { Value: int count }] }:
                return $"new string({CSharpLiteral.Format(fill, quote: true)}, {count.ToString(CultureInfo.InvariantCulture)})";   // a figurative constant's one occurrence (§2023:8.3.3.6.4)
            case Constant { Value: string v }: return CSharpLiteral.Format(v, quote: true);
            case Conversion { Operand: { Type: PrimitiveType { Kind: Primitive.Int64 or Primitive.Int32 } } widened, To: PrimitiveType { Kind: Primitive.Int128 }, Kind: ConversionKind.UserDefined }:
                return Expand(widened);   // a long entering an Int128 parameter folds as the long it is, as the text the call used to be
            case Conversion { Operand: var operand, To: PrimitiveType { Kind: Primitive.Int128 }, Kind: ConversionKind.UserDefined }:
                return Expand(operand) is { } inner ? $"((global::System.Int128){inner})" : null;
            case Conversion { Operand: var real, To: PrimitiveType { Kind: Primitive.Double }, Kind: ConversionKind.Identity or ConversionKind.NumericWiden }:
                return Expand(real) is { } realText ? $"((double){realText})" : null;
            case Load { Place: FieldPlace { Instance: null, Field: { IsStatic: true, DeclaringType: RuntimeType owner } field } }:
                return $"{owner.Type.Name}.{field.Name}";   // CobolDec.E, CobolDec.Pi: a static member the parser reads
            case SpanInit { Elements: var spanElements } when ExpandAll(spanElements) is { } spanTexts:
                return $"[{string.Join(", ", spanTexts)}]";
            case ArrayInit { Element: var arrayElement, Elements: var arrayElements } when ElementName(arrayElement) is { } elementName && ExpandAll(arrayElements) is { } arrayTexts:
                return $"new {elementName}[] {{ {string.Join(", ", arrayTexts)} }}";
            case Conversion { Operand: { Type: ArrayType } array, Kind: ConversionKind.UserDefined, UserMethod.Name: "op_Implicit" }:
                return Expand(array);   // an array entering a ReadOnlySpan parameter folds as the array it is
            case Constant { Value: double real }:
                return ConstantFold.Binary64(real);
            case New { Ctor.DeclaringType: GenericInstance { Args: [PrimitiveType { Kind: Primitive.Int32 or Primitive.Int64 }] }, Args: [var present] } when Expand(present) is { } presentText:
                return presentText;   // an int entering an int? parameter (a long a long?) folds as the number it is, as the text the call used to be
            case DefaultValue { ValueType: GenericInstance { Args: [PrimitiveType { Kind: Primitive.Int64 }] } }:
                return "null";
            case DefaultValue { ValueType: GenericInstance { Definition: RuntimeType { Type.Name: "Nullable`1" } } }:
                return "null";   // a nullable enum (the rounding a standard-decimal intermediate leaves unstated)
            case New { Ctor.DeclaringType: var wideType, Args: [Constant { Value: ulong high }, Constant { Value: ulong low }] } when wideType is PrimitiveType { Kind: Primitive.Int128 } or RuntimeType { Type.Name: "Int128" }:
                return $"new global::System.Int128(0x{high:X16}UL, 0x{low:X16}UL)";
            case DefaultValue { ValueType: GenericInstance { Args: [PrimitiveType { Kind: Primitive.Int32 }] } }:
                return "null";
            case Call { Target.Definition: { DeclaringType: RuntimeType callee } method, Receiver: null, Args: var arguments } when ArgumentTexts(method, arguments) is { } texts:
                return $"{callee.Type.Name}.{method.Name}({string.Join(", ", texts)})";
            case Call { Target.Definition: { } instance, Receiver: { } receiver, Args: var instanceArguments } when Constant(receiver) is { } receiverText && ArgumentTexts(instance, instanceArguments) is { } instanceTexts:
                return instance.Name.StartsWith("get_", StringComparison.Ordinal) && instanceTexts.Count == 0
                    ? $"({receiverText}).{instance.Name[4..]}"
                    : $"({receiverText}).{instance.Name}({string.Join(", ", instanceTexts)})";
            case Call { Target.Definition: { Name: "Parse", DeclaringType: RuntimeType { Type.Name: "Int128" or "UInt128" } type }, Args: [Constant { Value: string digits }] }:
                return $"{(type is RuntimeType { Type.Name: "Int128" } ? "global::System.Int128" : "global::System.UInt128")}.Parse({CSharpLiteral.Format(digits, quote: true)})";
            case UnconvertedExpr { Recording: [{ Kind: RecordedKind.Line, Text: { } plain } line] } when line.Holes.IsDefaultOrEmpty:
                return plain;
            case UnconvertedExpr { Recording: [{ Kind: RecordedKind.Line } line] }:
                return ExpandResolved(line);
            default: return null;
        }
    }

    private static string? Expand(EmitExpr operand) => Constant(operand);

    /// <summary>The argument texts of a call as the text it used to be wrote them: an argument that states the parameter's own default is left out, and the arguments after a left-out one are named
    /// (the parser reads no <c>default(T)</c>); null when an argument is no constant.</summary>
    private static List<string>? ArgumentTexts(MethodRef method, System.Collections.Immutable.ImmutableArray<EmitExpr> arguments)
    {
        // a params call's expanded form: the elements are the last arguments, as the text the call used to be wrote them
        if (method.IsParams && arguments is [.., ArrayInit expanded])
        {
            var fixedTexts = ArgumentTexts(method, arguments[..^1]);
            return fixedTexts is not null && ExpandAll(expanded.Elements) is { } elementTexts ? [.. fixedTexts, .. elementTexts] : null;
        }
        int count = arguments.Length;
        while (count > 0 && StatesDefault(method, arguments, count - 1)) count--;
        var texts = new List<string>(count);
        bool omitted = false;
        for (int i = 0; i < count; i++)
        {
            var declared = method.Defaults.FirstOrDefault(d => d.Position == i);
            if (declared is not null && StatesDefault(method, arguments, i))
            {
                omitted = true;
                continue;
            }
            if (Constant(arguments[i]) is not { } text) return null;
            if (!omitted) texts.Add(text);
            else if (declared is not null) texts.Add($"{declared.Name}: {text}");
            else return null;
        }
        return texts;
    }

    private static bool StatesDefault(MethodRef method, System.Collections.Immutable.ImmutableArray<EmitExpr> arguments, int at) =>
        method.Defaults.FirstOrDefault(d => d.Position == at) is { } declared
        && (arguments[at] is DefaultValue && declared.Value is null
            || arguments[at] is Constant { Value: null } && declared.Value is null
            || arguments[at] is Constant { Value: var stated and not null } && Equals(stated, declared.Value));

    private static string? ElementName(EmitType element) => element switch
    {
        PrimitiveType { Kind: Primitive.String } => "string",
        PrimitiveType { Kind: Primitive.Int32 } => "int",
        PrimitiveType { Kind: Primitive.Int64 } => "long",
        PrimitiveType { Kind: Primitive.Double } => "double",
        PrimitiveType { Kind: Primitive.Int128 } => "global::System.Int128",
        _ => null,
    };

    private static List<string>? ExpandAll(System.Collections.Immutable.ImmutableArray<EmitExpr> operands)
    {
        var texts = new List<string>(operands.Length);
        foreach (var operand in operands)
        {
            if (Constant(operand) is not { } text) return null;
            texts.Add(text);
        }
        return texts;
    }

    /// <summary>The member names of the runtime enum constant <paramref name="value"/> (a union of a <c>[Flags]</c> enum's members, in value order), or null when the type is no enum of the runtime.</summary>
    private static string[]? Enumerator(RuntimeType type, object value)
    {
        var enumType = typeof(Runtime.CobolRounding).Assembly.GetType((type.Type.Namespace.Length == 0 ? "" : type.Type.Namespace + ".") + type.Type.Name, throwOnError: false);
        if (enumType is not { IsEnum: true }) return null;
        string name = Enum.ToObject(enumType, Convert.ToInt64(value, CultureInfo.InvariantCulture)).ToString()!;
        return char.IsDigit(name[0]) ? null : name.Split(", ");
    }

    /// <summary>A recorded line whose holes are numbered locally: each hole's node is expanded in place, or the line is not a constant.</summary>
    private static string? ExpandResolved(RecordedOperation line)
    {
        string text = line.Text ?? "";
        for (int i = line.Holes.Length - 1; i >= 0; i--)
        {
            if (Constant(line.Holes[i]) is not { } literal) return null;
            text = text.Replace("\u0001" + i.ToString(CultureInfo.InvariantCulture) + "\u0002", literal, StringComparison.Ordinal);
        }
        return text;
    }
}
