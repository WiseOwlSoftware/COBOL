// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// The numeric kernels as emit-tree nodes (the numeric expression families): every runtime member the numeric renderer calls, one method
/// each, taking the operands as nodes and returning the call, so no numeric rule is written twice (a node of this file is the one spelling of the kernel it names). The
/// carriers are the node's own types: the scaled lane is a <c>long</c> or <c>Int128</c> (widened through <c>Int128</c>'s implicit operator where a runtime parameter takes an
/// <c>Int128</c>, the conversion written out as a call), the unsigned-wide lane <c>UInt128</c>, the SDIDI <c>CobolDec</c>, binary64 <c>double</c>, and the exact intermediates
/// <c>CobolWide</c> and <c>CobolExact</c>. The caller holds the <see cref="EmitBuilder.Family"/> scope the nodes are stamped with.
/// </summary>
internal readonly struct NumNodes(EmitBuilder b)
{
    internal static readonly PrimitiveType Int = new(Primitive.Int32);
    internal static readonly PrimitiveType Long = new(Primitive.Int64);
    internal static readonly PrimitiveType ULong = new(Primitive.UInt64);
    internal static readonly PrimitiveType Wide128 = new(Primitive.Int128);
    internal static readonly PrimitiveType Dbl = new(Primitive.Double);
    internal static readonly PrimitiveType Bool = new(Primitive.Boolean);
    internal static readonly PrimitiveType Str = new(Primitive.String);

    /// <summary>The builder the nodes are made by.</summary>
    public EmitBuilder B => b;

    [ThreadStatic] private static EmitBuilder? s_shared;

    /// <summary>The kernels over the builder the numeric, condition and intrinsic renderers share, one per thread: a value they build is stamped with the family each opens, and
    /// it stands wherever its consumer places it in the unit's tree. It allocates no identity (<see cref="EmitBuilder.WithoutIdentities"/>).</summary>
    public static NumNodes Shared => new(s_shared ??= EmitBuilder.WithoutIdentities());

    // ── constants ────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>An <c>int</c> constant.</summary>
    public EmitExpr I(int value) => b.Constant(Int, value);
    /// <summary>A <c>bool</c> constant.</summary>
    public EmitExpr Flag(bool value) => b.Constant(Bool, value);
    /// <summary>A <c>long</c> constant.</summary>
    public EmitExpr L(long value) => b.Constant(Long, value);
    /// <summary>A string constant.</summary>
    public EmitExpr S(string value) => b.Constant(Str, value);
    /// <summary>The <see cref="CobolRounding"/> member <paramref name="mode"/>.</summary>
    public EmitExpr Mode(CobolRounding mode) => b.Constant(RuntimeRefs.Types.CobolRounding, (int)mode);
    /// <summary><c>CobolFloat.OperandChecked</c>: an SDIDI (<paramref name="dec"/>) or an exact value as the operand of a checked binary64 operation.</summary>
    public EmitExpr RealOperandChecked(EmitExpr value, bool dec, EmitExpr taken) =>
        b.Call(dec ? RuntimeRefs.CobolFloat.OperandChecked_CobolDec_SizeChecks : RuntimeRefs.CobolFloat.OperandChecked_CobolExact_SizeChecks, null, value, taken);
    /// <summary>The <see cref="SizeChecks"/> union <paramref name="checks"/>.</summary>
    public EmitExpr Checks(SizeChecks checks) => b.Constant(RuntimeRefs.Types.SizeChecks, (int)checks);
    /// <summary>The checks the run time enables (<c>ExceptionEngine.SizeChecksEnabled</c>), read where the statement runs.</summary>
    public EmitExpr RuntimeChecks() => b.Call(RuntimeRefs.ExceptionEngine.get_SizeChecksEnabled, RunUnitNodes.Exceptions(b));
    /// <summary>Whether size-truncation checking is enabled at run time (<c>ExceptionEngine.IsChecked(CheckedCondition.SizeTruncation)</c>).</summary>
    public EmitExpr RuntimeTruncationChecking() => b.Call(RuntimeRefs.ExceptionEngine.IsChecked, RunUnitNodes.Exceptions(b), CheckingScopeEmitter.Condition(b, CheckedCondition.SizeTruncation));

    /// <summary>The unscaled integer <paramref name="signedDigits"/> as <see cref="EmitText.IntLiteralCore"/> carries it: a <c>long</c> constant up to 18 digits, <c>Int128.Parse</c> of
    /// its digits past them, <c>UInt128.Parse</c> past <c>Int128</c> (the unsigned-wide lane, <paramref name="unsigned"/>).</summary>
    public EmitExpr IntLiteral(string signedDigits, out bool unsigned)
    {
        var core = EmitText.IntLiteralCore(signedDigits);
        unsigned = core.U;
        return core.Carrier switch
        {
            "long" => L(long.Parse(signedDigits, CultureInfo.InvariantCulture)),
            "Int128" => b.Call(RuntimeRefs.Int128.Parse, null, S(signedDigits)),
            _ => b.Call(RuntimeRefs.UInt128.Parse, null, S(signedDigits)),
        };
    }

    /// <summary><c>NotImplemented.Value&lt;T&gt;(feature)</c>: the value of a construct the compiler does not give a number, which fails loud when it is reached.</summary>
    public EmitExpr Loud(EmitType type, string feature) => b.Call(new MethodInstance(RuntimeRefs.NotImplemented.Value, [type]), null, S(feature));

    // ── the scaled lane ──────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>A scaled value or a count as the <c>Int128</c> a runtime parameter takes (<see cref="NumValue.Widened"/>).</summary>
    public EmitExpr W(EmitExpr scaled) =>
        NumValue.Widened(b, scaled) ?? throw new InvalidOperationException($"a scaled value is an int, a long, a ulong, an Occurrence or an Int128, not {EmitTypeText.Format(scaled.Type)}");

    /// <summary><c>Int128</c> sum of two scaled values (<c>(Int128)(a) + (b)</c>).</summary>
    public EmitExpr Add(EmitExpr a, EmitExpr c) => b.Call(RuntimeRefs.Int128.op_Addition, null, W(a), W(c));
    /// <summary><c>Int128</c> difference.</summary>
    public EmitExpr Sub(EmitExpr a, EmitExpr c) => b.Call(RuntimeRefs.Int128.op_Subtraction, null, W(a), W(c));
    /// <summary><c>Int128</c> product.</summary>
    public EmitExpr Mul(EmitExpr a, EmitExpr c) => b.Call(RuntimeRefs.Int128.op_Multiply, null, W(a), W(c));
    /// <summary><c>CobolNum.Pow</c>: the <c>Int128</c> power.</summary>
    public EmitExpr Pow(EmitExpr a, int exponent) => b.Call(RuntimeRefs.CobolNum.Pow, null, W(a), I(exponent));
    /// <summary><c>Int128</c> negation.</summary>
    public EmitExpr Neg(EmitExpr a) => b.Call(RuntimeRefs.Int128.op_UnaryNegation, null, W(a));

    /// <summary><c>CobolNum.Divide</c>: the quotient of two scaled values at <paramref name="resultScale"/>, rounded by <paramref name="mode"/>.</summary>
    /// <param name="a">The dividend, unscaled.</param>
    /// <param name="aScale">Its scale.</param>
    /// <param name="c">The divisor, unscaled.</param>
    /// <param name="cScale">Its scale.</param>
    /// <param name="resultScale">The scale of the quotient.</param>
    /// <param name="mode">The rounding of the digits after it.</param>
    /// <param name="checkedTransfer">A quotient past the carrier is the size error, else its low-order digits.</param>
    /// <param name="lowOrderBits">The bits of a native binary receiver, whose low-order bits an unchecked transfer keeps (<c>ReceiverContext.LowOrderBits</c>).</param>
    public EmitExpr Divide(EmitExpr a, int aScale, EmitExpr c, int cScale, int resultScale, CobolRounding mode, bool checkedTransfer = true, int lowOrderBits = 0) =>
        b.Call(RuntimeRefs.CobolNum.Divide, null, W(a), I(aScale), W(c), I(cScale), I(resultScale), Mode(mode), Flag(checkedTransfer), I(lowOrderBits));

    /// <summary><c>CobolNum.RescaleChecked</c> or <c>RescaleStoreCap</c>: a scaled value moved from one scale to another.</summary>
    public EmitExpr RescaleStore(EmitExpr value, int fromScale, int toScale, CobolRounding mode, bool checkedPath) =>
        b.Call(checkedPath ? RuntimeRefs.CobolNum.RescaleChecked : RuntimeRefs.CobolNum.RescaleStoreCap, null, W(value), I(fromScale), I(toScale), Mode(mode));

    /// <summary>The unsigned-wide twin of <see cref="RescaleStore"/> (<c>RescaleCheckedU</c> / <c>RescaleStoreCapU</c>).</summary>
    public EmitExpr RescaleStoreU(EmitExpr value, int fromScale, int toScale, CobolRounding mode, bool checkedPath) =>
        b.Call(checkedPath ? RuntimeRefs.CobolNum.RescaleCheckedU : RuntimeRefs.CobolNum.RescaleStoreCapU, null, value, I(fromScale), I(toScale), Mode(mode));

    /// <summary><c>CobolNum.RescaleEscape</c>: a scaled value moved to another scale with no capacity test (the value that never lands in a receiver).</summary>
    public EmitExpr RescaleEscape(EmitExpr value, int fromScale, int toScale, CobolRounding mode) =>
        b.Call(RuntimeRefs.CobolNum.RescaleEscape, null, W(value), I(fromScale), I(toScale), Mode(mode));

    /// <summary><c>CobolNum.Widen</c>: the unsigned-wide value as an <c>Int128</c>, loud beyond it.</summary>
    public EmitExpr Widen(EmitExpr unsigned) => b.Call(RuntimeRefs.CobolNum.Widen, null, unsigned);

    /// <summary><c>CobolNum.Position</c>: an integer value as the host <c>long</c> a position takes, saturating.</summary>
    public EmitExpr HostInt64(EmitExpr integer) => b.Call(RuntimeRefs.CobolNum.Position_Int128, null, W(integer));
    /// <summary><c>CobolNum.Position32</c>: an integer value as a host <c>int</c>, saturating.</summary>
    public EmitExpr HostInt32(EmitExpr integer) => b.Call(RuntimeRefs.CobolNum.Position32, null, W(integer));

    // ── the SDIDI lane ───────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary><c>CobolDec.From(unscaled, scale)</c>: an exact fixed-point value lifted into the SDIDI.</summary>
    public EmitExpr DecFrom(EmitExpr unscaled, int scale) => b.Call(RuntimeRefs.CobolDec.From, null, W(unscaled), I(scale));
    /// <summary><c>CobolDec.FromParsed(unscaled, -scale, mode)</c>: the lift that rounds a significand past 34 digits.</summary>
    public EmitExpr DecLiftRounded(EmitExpr unscaled, int scale, EmitExpr mode) => b.Call(RuntimeRefs.CobolDec.FromParsed, null, W(unscaled), I(-scale), mode);
    /// <summary><c>CobolDec.FromParsed(significand, exponent, mode)</c> of a floating-point literal's exact value (§2023:8.3.3.3.3 GR5).</summary>
    public EmitExpr DecFromParsedLiteral(Int128 significand, int exp10, EmitExpr mode) =>
        b.Call(RuntimeRefs.CobolDec.FromParsed, null, W(IntLiteral(significand.ToString(CultureInfo.InvariantCulture), out _)), I(exp10), mode);
    /// <summary><c>CobolDec.FromUnsigned</c>: the unsigned-wide lift.</summary>
    public EmitExpr DecLiftRoundedUnsigned(EmitExpr unsigned, int scale, EmitExpr mode) => b.Call(RuntimeRefs.CobolDec.FromUnsigned, null, unsigned, I(scale), mode);
    /// <summary><c>CobolDec.ToSidi(mode)</c>.</summary>
    public EmitExpr DecToSidi(EmitExpr value, EmitExpr mode) => b.Call(RuntimeRefs.CobolDec.ToSidi, value, mode);
    /// <summary><c>CobolDec.ToSidiRounded(mode)</c>.</summary>
    public EmitExpr DecToSidiRounded(EmitExpr value, EmitExpr mode) => b.Call(RuntimeRefs.CobolDec.ToSidiRounded, value, mode);
    /// <summary><c>CobolFloat.SignalInvalid(x)</c>: a floating-point operand of standard-decimal arithmetic.</summary>
    public EmitExpr FloatSignalInvalid(EmitExpr real) => b.Call(RuntimeRefs.CobolFloat.SignalInvalid, null, real);

    /// <summary><c>CobolFloat.WidenContent(x)</c>: a binary32 content as a binary64, a signaling NaN kept signaling.</summary>
    public EmitExpr FloatWidenContent(EmitExpr single) => b.Call(RuntimeRefs.CobolFloat.WidenContent, null, single);

    /// <summary><c>CobolDec.FromBinary64(x, mode)</c>: a float item's value as the SDIDI (§2023:8.8.1.5.1). Outside standard-decimal arithmetic
    /// (<paramref name="native"/>) an infinity is the native one, <c>CobolDec.OfNative(x, mode)</c>: an invalid operation over it is no exception condition.</summary>
    public EmitExpr DecFromBinary64(EmitExpr real, EmitExpr mode, bool native) =>
        b.Call(native ? RuntimeRefs.CobolDec.OfNative : RuntimeRefs.CobolDec.FromBinary64, null, real, mode);
    /// <summary><c>CobolDec.FromApproximation(x)</c>: an approximation's shortest round-trip decimal, <c>CobolDec.FromNativeApproximation(x)</c> outside
    /// standard-decimal arithmetic (<paramref name="native"/>, as <see cref="DecFromBinary64"/>'s).</summary>
    public EmitExpr DecFromApproximation(EmitExpr real, bool native) =>
        b.Call(native ? RuntimeRefs.CobolDec.FromNativeApproximation : RuntimeRefs.CobolDec.FromApproximation, null, real);
    /// <summary><c>CobolDec.Add/Sub/Mul/Div</c> under <paramref name="mode"/>.</summary>
    public EmitExpr DecDyadic(char op, EmitExpr left, EmitExpr right, EmitExpr mode) => b.Call(op switch
    {
        '+' => RuntimeRefs.CobolDec.Add,
        '-' => RuntimeRefs.CobolDec.Sub,
        '*' => RuntimeRefs.CobolDec.Mul,
        '/' => RuntimeRefs.CobolDec.Div,
        _ => throw new ArgumentException($"no decimal operator '{op}'", nameof(op)),
    }, null, left, right, mode);
    /// <summary><c>CobolDec.Negate</c>.</summary>
    public EmitExpr DecNegate(EmitExpr value) => b.Call(RuntimeRefs.CobolDec.Negate, null, value);
    /// <summary><c>CobolDec.Pow</c> or <c>PowStandard</c>.</summary>
    public EmitExpr DecPow(EmitExpr value, EmitExpr exponent, EmitExpr mode, bool standardIntermediate) =>
        b.Call(standardIntermediate ? RuntimeRefs.CobolDec.PowStandard : RuntimeRefs.CobolDec.Pow, null, value, exponent, mode);
    /// <summary><c>CobolDec.DivFinal</c>: the final-transfer quotient (<paramref name="floatSignificandDigits"/> is 0 unless the receiver is floating-point edited).</summary>
    public EmitExpr DecDivFinal(EmitExpr left, EmitExpr right, EmitExpr mode, int floatSignificandDigits) =>
        b.Call(RuntimeRefs.CobolDec.DivFinal, null, left, right, mode, I(floatSignificandDigits));
    /// <summary><c>CobolDec.DivTruncatedToOdd</c>: the nested quotient at <paramref name="resultScale"/>.</summary>
    public EmitExpr DecDivTruncatedToOdd(EmitExpr left, EmitExpr right, int resultScale) => b.Call(RuntimeRefs.CobolDec.DivTruncatedToOdd, null, left, right, I(resultScale));
    /// <summary><c>CobolDec.SubsidiaryQuotient</c>.</summary>
    public EmitExpr DecSubsidiaryQuotient(EmitExpr quotient, int scale) => b.Call(RuntimeRefs.CobolDec.SubsidiaryQuotient, null, quotient, I(scale));
    /// <summary><c>CobolDec.MulAtScale</c>: the product of two scaled values rounded once to the result scale.</summary>
    public EmitExpr DecMulAtScale(EmitExpr left, int leftScale, EmitExpr right, int rightScale, int resultScale, CobolRounding mode, bool checkedTransfer) =>
        b.Call(RuntimeRefs.CobolDec.MulAtScale, null, W(left), I(leftScale), W(right), I(rightScale), I(resultScale), Mode(mode), Flag(checkedTransfer));
    /// <summary><c>(dec).ToUnscaled</c>, <c>ToUnscaledChecked</c> or <c>ToUnscaledIntermediate</c>.</summary>
    public EmitExpr DecToUnscaled(EmitExpr dec, int scale, CobolRounding mode, bool checkedTransfer = false, bool intermediate = false) =>
        b.Call(intermediate ? RuntimeRefs.CobolDec.ToUnscaledIntermediate : checkedTransfer ? RuntimeRefs.CobolDec.ToUnscaledChecked : RuntimeRefs.CobolDec.ToUnscaled,
            dec, I(scale), Mode(mode));
    /// <summary><c>CobolDec.ToDouble</c>.</summary>
    public EmitExpr DecToDouble(EmitExpr dec) => b.Call(RuntimeRefs.CobolDec.ToDouble, dec);
    /// <summary>The §2023:15.27.3 FUNCTION E constant (<c>CobolDec.E</c>).</summary>
    public EmitExpr DecE() => b.Load(b.FieldAt(null, RuntimeRefs.CobolDec.E));
    /// <summary>The §2023:15.73.3 FUNCTION PI constant (<c>CobolDec.Pi</c>).</summary>
    public EmitExpr DecPi() => b.Load(b.FieldAt(null, RuntimeRefs.CobolDec.Pi));

    // ── an SDIDI value with the precision its operands carry ─────────────────────────────────────────────────────────────────────────────────

    /// <summary><c>CobolDecWithPrecision.Own(value)</c>.</summary>
    public EmitExpr DecOwnPrecision(EmitExpr dec) => b.Call(RuntimeRefs.CobolDecWithPrecision.Own, null, dec);
    /// <summary><c>new CobolDecWithPrecision(value, precision)</c>.</summary>
    public EmitExpr DecWithKnownPrecision(EmitExpr dec, int precision) => b.New(RuntimeRefs.CobolDecWithPrecision.New, dec, I(precision));
    /// <summary><c>pair.Value</c>.</summary>
    public EmitExpr DecWithPrecisionValue(EmitExpr pair) => b.Call(RuntimeRefs.CobolDecWithPrecision.get_Value, pair);
    /// <summary><c>CobolDecWithPrecision.Add/Sub/Mul</c>.</summary>
    public EmitExpr DecWithPrecisionOperation(char op, EmitExpr left, EmitExpr right, EmitExpr mode) => b.Call(op switch
    {
        '+' => RuntimeRefs.CobolDecWithPrecision.Add,
        '-' => RuntimeRefs.CobolDecWithPrecision.Sub,
        '*' => RuntimeRefs.CobolDecWithPrecision.Mul,
        _ => throw new ArgumentException($"no precision-carrying decimal operator '{op}'", nameof(op)),
    }, null, left, right, mode);
    /// <summary><c>CobolDecWithPrecision.Negate</c>.</summary>
    public EmitExpr DecWithPrecisionNegate(EmitExpr pair) => b.Call(RuntimeRefs.CobolDecWithPrecision.Negate, null, pair);
    /// <summary><c>CobolDecWithPrecision.DivTruncatedToOdd</c>.</summary>
    public EmitExpr DecWithPrecisionDivTruncatedToOdd(EmitExpr left, EmitExpr right, int resultScale) =>
        b.Call(RuntimeRefs.CobolDecWithPrecision.DivTruncatedToOdd, null, left, right, I(resultScale));

    // ── the exact wide intermediate ──────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary><c>CobolWide.From</c>.</summary>
    public EmitExpr WideFrom(EmitExpr scaled) => b.Call(RuntimeRefs.CobolWide.From, null, W(scaled));
    /// <summary><c>CobolWide.FromUnsigned</c>.</summary>
    public EmitExpr WideFromUnsigned(EmitExpr unsigned) => b.Call(RuntimeRefs.CobolWide.FromUnsigned, null, unsigned);
    /// <summary><c>CobolWide.Up(wide, digits)</c>, the wide itself for 0.</summary>
    public EmitExpr WideUp(EmitExpr wide, int digits) => digits == 0 ? wide : b.Call(RuntimeRefs.CobolWide.Up, null, wide, I(digits));
    /// <summary><c>CobolWide.Add</c> or <c>Sub</c>.</summary>
    public EmitExpr WideAdditive(EmitExpr left, bool subtract, EmitExpr right) => b.Call(subtract ? RuntimeRefs.CobolWide.Sub : RuntimeRefs.CobolWide.Add, null, left, right);
    /// <summary><c>CobolWide.InIntermediateRange(value, taken)</c>.</summary>
    public EmitExpr WideInIntermediateRange(EmitExpr wide, EmitExpr taken) => b.Call(RuntimeRefs.CobolWide.InIntermediateRange, null, wide, taken);
    /// <summary><c>CobolWide.Mul</c>.</summary>
    public EmitExpr WideMul(EmitExpr left, EmitExpr right) => b.Call(RuntimeRefs.CobolWide.Mul, null, left, right);
    /// <summary><c>CobolWide.Negate</c>.</summary>
    public EmitExpr WideNegate(EmitExpr wide) => b.Call(RuntimeRefs.CobolWide.Negate, null, wide);
    /// <summary><c>CobolWide.Pow</c>.</summary>
    public EmitExpr WidePow(EmitExpr wide, int exponent) => b.Call(RuntimeRefs.CobolWide.Pow, null, wide, I(exponent));
    /// <summary><c>CobolWide.DivTruncated</c>.</summary>
    public EmitExpr WideDivTruncated(EmitExpr left, int leftScale, EmitExpr right, int rightScale, int resultScale) =>
        b.Call(RuntimeRefs.CobolWide.DivTruncated, null, left, I(leftScale), right, I(rightScale), I(resultScale));
    /// <summary><c>CobolWide.Compare</c>.</summary>
    public EmitExpr WideCompare(EmitExpr left, int leftScale, EmitExpr right, int rightScale) =>
        b.Call(RuntimeRefs.CobolWide.Compare, null, left, I(leftScale), right, I(rightScale));
    /// <summary><c>(wide).ToUnscaled(scale, toScale, mode, checked)</c>.</summary>
    public EmitExpr WideToUnscaled(EmitExpr wide, int scale, int toScale, CobolRounding mode, bool checkedTransfer) =>
        b.Call(RuntimeRefs.CobolWide.ToUnscaled, wide, I(scale), I(toScale), Mode(mode), Flag(checkedTransfer));
    /// <summary><c>(wide).ToDec(scale)</c>.</summary>
    public EmitExpr WideToDec(EmitExpr wide, int scale) => b.Call(RuntimeRefs.CobolWide.ToDec, wide, I(scale));
    /// <summary><c>(wide).ToDouble(scale)</c>.</summary>
    public EmitExpr WideToDouble(EmitExpr wide, int scale) => b.Call(RuntimeRefs.CobolWide.ToDouble, wide, I(scale));

    // ── the exact value ──────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The nullable precision argument of the exact intake: the default <c>int?</c> when <paramref name="precision"/> is null or the <paramref name="unlessItIs"/> scale, else
    /// <c>new int?(precision)</c>.</summary>
    public EmitExpr Precision(int? precision, int? unlessItIs = null) =>
        precision is { } p && p != unlessItIs
            ? b.New(RuntimeRefs.Nullable_1.New.On(Int), I(p))
            : b.Default(new GenericInstance(RuntimeRefs.Types.Nullable_1, [Int]));

    /// <summary><c>CobolExact.From(scaled, scale, precision)</c>.</summary>
    public EmitExpr ExactFrom(EmitExpr scaled, int scale, int precision) => b.Call(RuntimeRefs.CobolExact.From, null, W(scaled), I(scale), Precision(precision, scale));
    /// <summary><c>CobolExact.FromUnsigned</c>.</summary>
    public EmitExpr ExactFromUnsigned(EmitExpr unsigned, int scale) => b.Call(RuntimeRefs.CobolExact.FromUnsigned, null, unsigned, I(scale));
    /// <summary><c>CobolExact.FromWide</c>.</summary>
    public EmitExpr ExactFromWide(EmitExpr wide, int scale, int precision) => b.Call(RuntimeRefs.CobolExact.FromWide, null, wide, I(scale), Precision(precision, scale));
    /// <summary><c>CobolExact.FromDec(dec, precision)</c>.</summary>
    public EmitExpr ExactFromDec(EmitExpr dec, int? precision) => b.Call(RuntimeRefs.CobolExact.FromDec_CobolDec_Nullable_Int32, null, dec, Precision(precision));
    /// <summary><c>CobolExact.FromDec(pair)</c>.</summary>
    public EmitExpr ExactFromDecWithPrecision(EmitExpr pair) => b.Call(RuntimeRefs.CobolExact.FromDec_CobolDecWithPrecision, null, pair);
    /// <summary><c>CobolExact.Add/Sub/Mul</c>.</summary>
    public EmitExpr ExactOperation(char op, EmitExpr left, EmitExpr right) => b.Call(op switch
    {
        '+' => RuntimeRefs.CobolExact.Add,
        '-' => RuntimeRefs.CobolExact.Sub,
        '*' => RuntimeRefs.CobolExact.Mul,
        _ => throw new ArgumentOutOfRangeException(nameof(op), op, "an exact operation is +, - or *"),
    }, null, left, right);
    /// <summary><c>CobolExact.DivTruncated</c>.</summary>
    public EmitExpr ExactDivTruncated(EmitExpr left, EmitExpr right, int receiverScale) => b.Call(RuntimeRefs.CobolExact.DivTruncated, null, left, right, I(receiverScale));
    /// <summary><c>CobolExact.DivToOdd</c>.</summary>
    public EmitExpr ExactDivToOdd(EmitExpr left, EmitExpr right, EmitExpr mode, int floatSignificandDigits) =>
        b.Call(RuntimeRefs.CobolExact.DivToOdd, null, left, right, mode, I(floatSignificandDigits));
    /// <summary><c>CobolExact.SubsidiaryQuotient</c>.</summary>
    public EmitExpr ExactSubsidiaryQuotient(EmitExpr left, EmitExpr right, int scale) => b.Call(RuntimeRefs.CobolExact.SubsidiaryQuotient, null, left, right, I(scale));
    /// <summary><c>CobolExact.QuotientMagnitudeAtScale</c>, a <c>UInt128</c>.</summary>
    public EmitExpr ExactQuotientMagnitudeAtScale(EmitExpr left, EmitExpr right, int scale, CobolRounding mode, bool checkedTransfer) =>
        b.Call(RuntimeRefs.CobolExact.QuotientMagnitudeAtScale, null, left, right, I(scale), Mode(mode), Flag(checkedTransfer));
    /// <summary><c>CobolExact.QuotientAtScale</c>.</summary>
    public EmitExpr ExactQuotientAtScale(EmitExpr left, EmitExpr right, int scale, CobolRounding mode, bool checkedTransfer) =>
        b.Call(RuntimeRefs.CobolExact.QuotientAtScale, null, left, right, I(scale), Mode(mode), Flag(checkedTransfer));
    /// <summary><c>CobolExact.Negate</c>.</summary>
    public EmitExpr ExactNegate(EmitExpr exact) => b.Call(RuntimeRefs.CobolExact.Negate, null, exact);
    /// <summary><c>CobolExact.Pow</c>.</summary>
    public EmitExpr ExactPow(EmitExpr exact, EmitExpr int128Exponent) => b.Call(RuntimeRefs.CobolExact.Pow, null, exact, W(int128Exponent));
    /// <summary><c>CobolExact.PowReal</c>: <paramref name="taken"/> is the enabled range conditions, <c>None</c> for the unchecked power.</summary>
    public EmitExpr ExactPowReal(EmitExpr exact, EmitExpr exponent, EmitExpr taken, bool negativeBaseRealRoots) =>
        b.Call(RuntimeRefs.CobolExact.PowReal, null, exact, exponent, taken, Flag(negativeBaseRealRoots));
    /// <summary><c>CobolExact.FromBinary64</c>, a float item's content of its kind.</summary>
    public EmitExpr ExactFromBinary64(EmitExpr real, FloatKind kind) => b.Call(RuntimeRefs.CobolExact.FromBinary64, null, real, Kind(kind));
    /// <summary><c>CobolExact.FromStandardFloat</c>.</summary>
    public EmitExpr ExactFromStandardFloat(EmitExpr real) => b.Call(RuntimeRefs.CobolExact.FromStandardFloat, null, real);
    /// <summary><c>(exact).AsSumOperand(resultants)</c>.</summary>
    public EmitExpr ExactAsSumOperand(EmitExpr exact, SumResultants resultants) => b.Call(RuntimeRefs.CobolExact.AsSumOperand, exact, b.Constant(RuntimeRefs.Types.SumResultants, (int)resultants));
    /// <summary><c>CobolExact.FromApproximation</c>.</summary>
    public EmitExpr ExactFromApproximation(EmitExpr real) => b.Call(RuntimeRefs.CobolExact.FromApproximation, null, real);
    /// <summary><c>FloatResultant.FromExact</c> / <c>FromExactOrRaise</c>: the final transfer of an exact value into a float receiver.</summary>
    public EmitExpr ExactToBinary64(EmitExpr exact, CobolRounding mode, bool single, bool checkedTransfer, bool underflowIsSizeError) =>
        checkedTransfer
            ? b.Call(RuntimeRefs.FloatResultant.FromExactOrRaise, null, exact, Mode(mode), Flag(single), Flag(underflowIsSizeError))
            : b.Call(RuntimeRefs.FloatResultant.FromExact, null, exact, Mode(mode), Flag(single));
    /// <summary>The one choice of <c>FloatResultant</c> entry for a value's carrier (§2023:14.7.5 case 3: the transfer of an arithmetic value into a floating-point resultant): the
    /// unchecked landing, the checked one that answers whether it fit (<c>Try…</c>), the raising one an argument crossing with no SIZE ERROR phrase takes (<c>…OrRaise</c>, rule 4),
    /// and the value's leading arguments (a binary64, an exact value, an SDIDI, an unsigned-wide or a signed scaled value and its scale). The mode and the binary32 flag follow them, and in a
    /// checked entry whether an underflow is a size error (<see cref="FloatUnderflow"/>).</summary>
    public (MethodRef Store, MethodRef Try, MethodRef Raise, EmitExpr[] Leading) FloatResultantEntry(NumX value) => value.Carrier switch
    {
        Binary64Carrier => (RuntimeRefs.FloatResultant.FromReal, RuntimeRefs.FloatResultant.TryFromReal, RuntimeRefs.FloatResultant.FromRealOrRaise, [value.Node]),
        ExactCarrier => (RuntimeRefs.FloatResultant.FromExact, RuntimeRefs.FloatResultant.TryFromExact, RuntimeRefs.FloatResultant.FromExactOrRaise, [value.Node]),
        SdidiCarrier => (RuntimeRefs.FloatResultant.FromDec, RuntimeRefs.FloatResultant.TryFromDec, RuntimeRefs.FloatResultant.FromDecOrRaise, [value.Node]),
        UnsignedWideCarrier => (RuntimeRefs.FloatResultant.FromUnsignedScaled, RuntimeRefs.FloatResultant.TryFromUnsignedScaled, RuntimeRefs.FloatResultant.FromUnsignedScaledOrRaise,
            [value.Node, I(value.Scale)]),
        ScaledCarrier => (RuntimeRefs.FloatResultant.FromScaled, RuntimeRefs.FloatResultant.TryFromScaled, RuntimeRefs.FloatResultant.FromScaledOrRaise,
            [NumValue.Widened(b, value.Node) ?? throw new InvalidOperationException("a floating-point resultant of a value no Int128 holds"), I(value.Scale)]),
        WideCarrier => throw value.Carrier.Unsettled(),
    };
    /// <summary>The landing of <paramref name="value"/> in a floating-point resultant (<see cref="FloatResultantEntry"/>): the raising entry when <paramref name="raise"/>, else the
    /// unchecked one. <paramref name="underflowIsSizeError"/> is <see cref="FloatUnderflow"/>'s answer.</summary>
    public EmitExpr FloatResultantStore(NumX value, CobolRounding mode, bool single, bool raise, bool underflowIsSizeError)
    {
        var (store, _, raising, leading) = FloatResultantEntry(value);
        return raise
            ? b.Call(raising, null, [.. leading, Mode(mode), Flag(single), Flag(underflowIsSizeError)])
            : b.Call(store, null, [.. leading, Mode(mode), Flag(single)]);
    }
    /// <summary><c>(exact).ToUnscaled(toScale, mode, checked)</c>.</summary>
    public EmitExpr ExactToUnscaled(EmitExpr exact, int toScale, CobolRounding mode, bool checkedTransfer) =>
        b.Call(RuntimeRefs.CobolExact.ToUnscaled, exact, I(toScale), Mode(mode), Flag(checkedTransfer));
    /// <summary><c>(exact).ToUnscaledMagnitude(toScale, mode, checked)</c>, a <c>UInt128</c>.</summary>
    public EmitExpr ExactToUnscaledMagnitude(EmitExpr exact, int toScale, CobolRounding mode, bool checkedTransfer) =>
        b.Call(RuntimeRefs.CobolExact.ToUnscaledMagnitude, exact, I(toScale), Mode(mode), Flag(checkedTransfer));
    /// <summary><c>(exact).Image</c>.</summary>
    public EmitExpr ExactImage(EmitExpr exact) => b.Call(RuntimeRefs.CobolExact.get_Image, exact);
    /// <summary><c>(exact).ToUnscaledBits(toScale, mode, bits)</c>.</summary>
    public EmitExpr ExactToUnscaledBits(EmitExpr exact, int toScale, CobolRounding mode, int bits) =>
        b.Call(RuntimeRefs.CobolExact.ToUnscaledBits, exact, I(toScale), Mode(mode), I(bits));
    /// <summary><c>CobolExact.QuotientBitsAtScale</c>.</summary>
    public EmitExpr ExactQuotientBitsAtScale(EmitExpr left, EmitExpr right, int toScale, CobolRounding mode, int bits) =>
        b.Call(RuntimeRefs.CobolExact.QuotientBitsAtScale, null, left, right, I(toScale), Mode(mode), I(bits));
    /// <summary><c>(exact).ImageWithPrecision</c>.</summary>
    public EmitExpr ExactImageWithPrecision(EmitExpr exact) => b.Call(RuntimeRefs.CobolExact.get_ImageWithPrecision, exact);
    /// <summary><c>(exact).ToDouble()</c>.</summary>
    public EmitExpr ExactToDouble(EmitExpr exact) => b.Call(RuntimeRefs.CobolExact.ToDouble, exact);
    /// <summary><c>CobolExact.OrderBinary64</c>: the order of a binary64 and an exact value.</summary>
    public EmitExpr OrderBinary64(EmitExpr binary64, EmitExpr exact) => b.Call(RuntimeRefs.CobolExact.OrderBinary64, null, binary64, exact);
    public EmitExpr OrderWithBinary64(EmitExpr exact, EmitExpr binary64) => b.Call(RuntimeRefs.CobolExact.OrderWithBinary64, null, exact, binary64);

    /// <summary><c>CobolExact.Compare</c>.</summary>
    public EmitExpr ExactCompare(EmitExpr left, EmitExpr right) => b.Call(RuntimeRefs.CobolExact.Compare, null, left, right);

    // ── binary64 ─────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary><c>CobolFloat.ScaledToDouble</c>.</summary>
    public EmitExpr ScaledToDouble(EmitExpr scaled, int scale) => b.Call(RuntimeRefs.CobolFloat.ScaledToDouble, null, W(scaled), I(scale));
    /// <summary><c>CobolFloat.ScaledMagnitudeToDouble</c>: an unsigned 16-byte value, which no <c>Int128</c> holds whole.</summary>
    public EmitExpr ScaledMagnitudeToDouble(EmitExpr unsigned, int scale) => b.Call(RuntimeRefs.CobolFloat.ScaledMagnitudeToDouble, null, unsigned, I(scale));
    /// <summary><c>CobolFloat.ScaledMagnitudeToSingle</c>.</summary>
    public EmitExpr ScaledMagnitudeToSingle(EmitExpr unsigned, int scale) => b.Call(RuntimeRefs.CobolFloat.ScaledMagnitudeToSingle, null, unsigned, I(scale));
    /// <summary><c>CobolFloat.ScaledToSingle</c>.</summary>
    public EmitExpr ScaledToSingle(EmitExpr scaled, int scale) => b.Call(RuntimeRefs.CobolFloat.ScaledToSingle, null, W(scaled), I(scale));
    /// <summary><c>CobolFloat.Sending</c>: the checked read of a standard float.</summary>
    public EmitExpr FloatSending(EmitExpr real) =>
        b.Call(real.Type is PrimitiveType { Kind: Primitive.Single } ? RuntimeRefs.CobolFloat.Sending_Single : RuntimeRefs.CobolFloat.Sending_Double, null, real);
    /// <summary><c>CobolFloat.Display</c> of a binary32 or binary64 value, by its carrier: a floating-point item's characters (§2023:14.9.11.4 GR1).</summary>
    public EmitExpr FloatDisplay(EmitExpr real) =>
        b.Call(real.Type is PrimitiveType { Kind: Primitive.Single } ? RuntimeRefs.CobolFloat.Display_Single : RuntimeRefs.CobolFloat.Display_Double, null, real);
    /// <summary>A binary32 or binary64 content read as a binary64 (the explicit widening of a <c>float</c>).</summary>
    public EmitExpr AsDouble(EmitExpr real) => b.Convert(real, Dbl, real.Type is PrimitiveType { Kind: Primitive.Double } ? ConversionKind.Identity : ConversionKind.NumericWiden);
    /// <summary>A binary64 operation: the IEEE operator, or the checked kernel where <paramref name="taken"/> enables range conditions.</summary>
    public EmitExpr FloatBinary(char op, EmitExpr x, EmitExpr y, EmitExpr? taken) =>
        (op, taken is not null) switch
        {
            ('/', false) => b.Call(RuntimeRefs.CobolFloat.Div, null, x, y),
            ('+', false) => b.Binary(BinaryOp.Add, x, y),
            ('-', false) => b.Binary(BinaryOp.Subtract, x, y),
            ('*', false) => b.Binary(BinaryOp.Multiply, x, y),
            ('+', true) => b.Call(RuntimeRefs.CobolFloat.AddChecked, null, x, y, taken!),
            ('-', true) => b.Call(RuntimeRefs.CobolFloat.SubChecked, null, x, y, taken!),
            ('*', true) => b.Call(RuntimeRefs.CobolFloat.MulChecked, null, x, y, taken!),
            ('/', true) => b.Call(RuntimeRefs.CobolFloat.DivChecked, null, x, y, taken!),
            _ => throw new InvalidOperationException($"no binary64 operator '{op}'"),
        };
    /// <summary><c>CobolFloat.Multiply</c> / <c>Divide</c>: a binary64 product or quotient of which an operand is an exact value.</summary>
    public EmitExpr FloatOfExact(char op, EmitExpr x, EmitExpr y, EmitExpr taken) =>
        b.Call((op, x.Type is PrimitiveType, y.Type is PrimitiveType) switch
        {
            ('*', true, false) => RuntimeRefs.CobolFloat.Multiply_Double_CobolExact_SizeChecks,
            ('*', false, true) => RuntimeRefs.CobolFloat.Multiply_CobolExact_Double_SizeChecks,
            ('*', false, false) => RuntimeRefs.CobolFloat.Multiply_CobolExact_CobolExact_SizeChecks,
            ('/', true, false) => RuntimeRefs.CobolFloat.Divide_Double_CobolExact_SizeChecks,
            ('/', false, true) => RuntimeRefs.CobolFloat.Divide_CobolExact_Double_SizeChecks,
            ('/', false, false) => RuntimeRefs.CobolFloat.Divide_CobolExact_CobolExact_SizeChecks,
            _ => throw new InvalidOperationException($"no binary64 operator '{op}' over an exact operand"),
        }, null, x, y, taken);
    /// <summary><c>CobolPower.Binary64</c> of an exact base and a binary64 exponent.</summary>
    public EmitExpr Binary64PowOfExact(EmitExpr exact, EmitExpr realExponent, EmitExpr taken) =>
        b.Call(RuntimeRefs.CobolPower.Binary64_CobolExact_Double_SizeChecks, null, exact, realExponent, taken);
    /// <summary><c>CobolPower.Binary64</c> of an exact base and an exact exponent.</summary>
    public EmitExpr Binary64PowOfExacts(EmitExpr exact, EmitExpr exactExponent, EmitExpr taken, bool negativeBaseRealRoots) =>
        b.Call(RuntimeRefs.CobolPower.Binary64_CobolExact_CobolExact_SizeChecks_Boolean, null, exact, exactExponent, taken, Flag(negativeBaseRealRoots));
    /// <summary>The negation of a binary64 value.</summary>
    public EmitExpr FloatNegate(EmitExpr real) => b.Unary(UnaryOp.Negate, real);
    /// <summary><c>CobolPower.Binary64</c> or <c>Binary64Checked</c>.</summary>
    public EmitExpr Binary64Pow(EmitExpr value, EmitExpr exponent, EmitExpr? taken) => taken is null
        ? b.Call(exponent.Type is PrimitiveType ? RuntimeRefs.CobolPower.Binary64_Double_Double : RuntimeRefs.CobolPower.Binary64_Double_CobolExact, null, value, exponent)
        : b.Call(exponent.Type is PrimitiveType ? RuntimeRefs.CobolPower.Binary64Checked_Double_Double_SizeChecks : RuntimeRefs.CobolPower.Binary64Checked_Double_CobolExact_SizeChecks,
            null, value, exponent, taken);
    /// <summary><c>CobolFloat.FromBinary32Bits</c> / <c>FromBinary64Bits</c>: the carrier's value from its interchange bits (§2023:14.9.39.4).</summary>
    public EmitExpr FloatFromBits(ulong bits, bool single) => single
        ? b.Call(RuntimeRefs.CobolFloat.FromBinary32Bits, null, b.Constant(new PrimitiveType(Primitive.UInt32), (uint)bits))
        : b.Call(RuntimeRefs.CobolFloat.FromBinary64Bits, null, b.Constant(new PrimitiveType(Primitive.UInt64), bits));
    /// <summary>A <see cref="FloatKind"/> as the runtime's landings take it.</summary>
    public EmitExpr Kind(FloatKind kind) => b.Constant(RuntimeRefs.Types.FloatKind, (int)kind);
    /// <summary><c>CobolFloat.ToScaled</c> / <c>ToScaledUnchecked</c>: a binary64 value landed at <paramref name="scale"/>, by the value its kind gives it.</summary>
    public EmitExpr FloatToScaled(EmitExpr real, FloatKind kind, int scale, CobolRounding mode, bool checkedLanding) =>
        b.Call(checkedLanding ? RuntimeRefs.CobolFloat.ToScaled : RuntimeRefs.CobolFloat.ToScaledUnchecked, null, real, Kind(kind), I(scale), Mode(mode));
    /// <summary><c>CobolFloat.ToScaledIntermediate</c>.</summary>
    public EmitExpr FloatToScaledIntermediate(EmitExpr real, FloatKind kind, int scale, CobolRounding mode) =>
        b.Call(RuntimeRefs.CobolFloat.ToScaledIntermediate, null, real, Kind(kind), I(scale), Mode(mode));

    // ── reads the numeric renderer owns ──────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary><c>NumericText.FromAlphanumeric</c> / <c>FromAlphanumericSending</c>: the characters of an alphanumeric or national operand as an unsigned integer (§2023:14.9.25.4 GR6d.3).</summary>
    public EmitExpr FromAlphanumeric(EmitExpr image, bool sending, bool wide = false) =>
        b.Call(wide ? RuntimeRefs.NumericText.FromAlphanumericSendingWide : sending ? RuntimeRefs.NumericText.FromAlphanumericSending : RuntimeRefs.NumericText.FromAlphanumeric, null, image);
    /// <summary><c>CobolFile.LinageCounter(key)</c>: the LINAGE-COUNTER register (§2023:8.4.3.14.4 GR1).</summary>
    public EmitExpr LinageCounter(EmitExpr fileKey) => b.Call(RuntimeRefs.CobolFile.LinageCounter, null, fileKey);
    /// <summary><c>CobolTable.OdoExtentTrimmed</c>.</summary>
    public EmitExpr OdoExtentTrimmed(EmitExpr count, int min, int max, int fixedWidth, int elemWidth, int trailingWidth) =>
        b.Call(RuntimeRefs.CobolTable.OdoExtentTrimmed, null, count, I(min), I(max), I(fixedWidth), I(elemWidth), I(trailingWidth));
    /// <summary><c>CobolTable.OdoExtentChars</c>.</summary>
    public EmitExpr OdoExtentChars(EmitExpr count, int min, int max, int fixedWidth, int elemWidth, int trailingWidth, int positionsPerChar) =>
        b.Call(RuntimeRefs.CobolTable.OdoExtentChars, null, count, I(min), I(max), I(fixedWidth), I(elemWidth), I(trailingWidth), I(positionsPerChar));
    /// <summary><c>NumericImage.ParseImageSingle</c> / <c>ParseImageFloat</c>: a float item's window decoded onto its carrier.</summary>
    public EmitExpr ParseImageFloat(EmitExpr image, EmitExpr profile, bool binary32Carrier) =>
        b.Call(binary32Carrier ? RuntimeRefs.NumericImage.ParseImageSingle : RuntimeRefs.NumericImage.ParseImageFloat, null, image, profile);

    // ── conversions, negation and the stores ─────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary><c>CobolDec.ToSingle</c>: the standard decimal in one rounding to binary32.</summary>
    public EmitExpr DecToSingle(EmitExpr dec) => b.Call(RuntimeRefs.CobolDec.ToSingle, dec);

    /// <summary>An integer carrier (<c>long</c>, <c>ulong</c>, <c>int</c>, <c>Int128</c>, <c>UInt128</c>) as a binary64: C#'s numeric conversion, or the 128-bit types' explicit operator to <c>double</c>.</summary>
    public EmitExpr IntegerToDouble(EmitExpr integer) => integer.Type switch
    {
        PrimitiveType { Kind: Primitive.Int128 } => b.Convert(integer, Dbl, ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Explicit_Int128_Returns_Double),
        PrimitiveType { Kind: Primitive.UInt128 } => b.Convert(integer, Dbl, ConversionKind.UserDefined, false, RuntimeRefs.UInt128.op_Explicit_UInt128),
        PrimitiveType { Kind: Primitive.Int64 or Primitive.UInt64 or Primitive.Int32 } => b.Convert(integer, Dbl, ConversionKind.NumericWiden),
        _ => throw new InvalidOperationException($"an integer carrier is a long, a ulong, an int, an Int128 or a UInt128, not {EmitTypeText.Format(integer.Type)}"),
    };

    /// <summary>The negation of a scaled value in the type it is held in: C#'s unary minus on a <c>long</c> or <c>int</c>, <c>Int128</c>'s operator method on an <c>Int128</c>.</summary>
    public EmitExpr NegScaled(EmitExpr scaled) => scaled.Type is PrimitiveType { Kind: Primitive.Int128 } ? Neg(scaled) : b.Unary(UnaryOp.Negate, scaled);

    /// <summary><c>FixedPointStore.Store</c> / <c>StoreOrRaise</c> of a scaled value into the receiver the profile describes, its low-order digits where it does not fit (§2023:14.6.8.2 GR4) or the size error (§2023:14.7.5).</summary>
    public EmitExpr StoreScaled(EmitExpr value, int scale, EmitExpr profile, CobolRounding mode, bool raise) =>
        b.Call(raise ? RuntimeRefs.FixedPointStore.StoreOrRaise_Int128_Int32_RefNumProfile_CobolRounding : RuntimeRefs.FixedPointStore.Store_Int128_Int32_RefNumProfile_CobolRounding,
            null, W(value), I(scale), profile, Mode(mode));
    /// <summary>The binary64 lane's store (<c>FixedPointStore.StoreReal</c> / <c>StoreRealOrRaise</c>): the value its kind gives it, landed once.</summary>
    public EmitExpr StoreReal(EmitExpr real, FloatKind kind, EmitExpr profile, CobolRounding mode, bool raise) =>
        b.Call(raise ? RuntimeRefs.FixedPointStore.StoreRealOrRaise : RuntimeRefs.FixedPointStore.StoreReal,
            null, real, Kind(kind), profile, Mode(mode));
    /// <summary>The unsigned-wide twin (<c>FixedPointStore.StoreU</c> / <c>StoreUOrRaise</c>).</summary>
    public EmitExpr StoreUnsigned(EmitExpr value, int scale, EmitExpr profile, CobolRounding mode, bool raise) =>
        b.Call(raise ? RuntimeRefs.FixedPointStore.StoreUOrRaise : RuntimeRefs.FixedPointStore.StoreU, null, value, I(scale), profile, Mode(mode));
    /// <summary>The standard decimal's store (<c>FixedPointStore.Store(CobolDec, profile, mode)</c> / <c>StoreOrRaise</c>).</summary>
    public EmitExpr StoreDecimal(EmitExpr dec, EmitExpr profile, CobolRounding mode, bool raise) =>
        b.Call(raise ? RuntimeRefs.FixedPointStore.StoreOrRaise_CobolDec_RefNumProfile_CobolRounding : RuntimeRefs.FixedPointStore.Store_CobolDec_RefNumProfile_CobolRounding,
            null, dec, profile, Mode(mode));
}
