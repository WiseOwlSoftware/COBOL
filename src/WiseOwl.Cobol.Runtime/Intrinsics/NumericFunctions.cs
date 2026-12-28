// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Runtime.Intrinsics;

/// <summary>
/// The functions of one numeric value, or of two (ISO §2023:15): ABS, SIGN, INTEGER, INTEGER-PART, FRACTION-PART, MOD, REM, FACTORIAL, SQRT, LOG,
/// LOG10, EXP, EXP10, E, PI and RANDOM.
/// </summary>
/// <remarks>
/// <para>Each function has one body per carrier, and they stand together, so a rule corrected in one is corrected in all:</para>
/// <list type="bullet">
/// <item><c>…Scaled</c> (and the plain names): exact base-10 values as unscaled <see cref="Int128"/> at a known scale, never binary64 and never
/// <see cref="decimal"/>. MOD and REM take their two arguments already aligned to one scale, so arithmetic on the unscaled values is
/// arithmetic on the values.</item>
/// <item><c>…Real</c>: a floating-point argument. It is legal for every one of these functions (§2023:15.7.3 AR1 and its siblings require class
/// numeric; §2023:8.5.2.12 GR2 makes a floating-point item numeric), and under native arithmetic the function's equivalent expression is evaluated
/// in binary64, the arithmetic of its own operands (§2023:15.4.1). The bodies are named, not overloads of the exact ones: an integer literal
/// converts implicitly to both carriers, so a call of an overload with integer arguments would be ambiguous.</item>
/// <item><c>…Dec</c>: the value of the equivalent arithmetic expression on <see cref="CobolDec"/>, each operation rounded as the
/// <see cref="DecArithmetic"/> in effect says: the 34 digits of STANDARD-DECIMAL (§2023:15.4.1 RV1, §2023:8.8.1.5.2), or the 32-digit standard
/// intermediate data item of ARITHMETIC IS STANDARD, each result truncated (§2002:8.8.1.3.2). No argument lands on a working scale first:
/// <c>FUNCTION SIGN (A − 0)</c> of 1E-9 is +1 (§2023:15.81.4 RV1a).</item>
/// <item><c>…Exact</c> and <c>…Whole</c>: native arithmetic over the arguments' exact values (<see cref="CobolExact"/>), the function's value rounded
/// once; <c>…Wide</c>: the same over an exact value past <see cref="Int128"/> (<see cref="CobolWide"/>), which the compiler sends here only when the
/// digit bounds prove that the work fits <see cref="CobolWide.MaxDigits"/> (<c>IntrinsicCarrierRules.WideWork</c>).</item>
/// </list>
/// <para>Why the native bodies round once. Under native arithmetic the method of evaluating "all integer and numeric functions" is the
/// implementor's (§2023:8.8.1.3), and §2023:15.4.1 makes the value "an implementor-defined approximation of the value of that expression". Wise Owl
/// COBOL's choice is GnuCOBOL's, which evaluates these functions from the exact argument values: <c>VARIANCE (P, P - 1)</c> of a
/// 39-digit P is 0.25, and <c>FUNCTION ABS (BIG * BIG * K3)</c> of 18-, 18- and 3-digit items is every digit of the 39-digit product
/// (docs/conformance DOC-A.1-123). A 34-digit image of an argument would answer for another argument.</para>
/// <para>Under a standard mode a function whose exact body would first align its arguments to one scale (MOD, REM, SUM, RANGE, MEDIAN, MIDRANGE)
/// takes its <c>…Dec</c> body (<c>ValueShapes.StandardValueIsTheSdidiBodys</c>): alignment multiplies, and a 31-digit integer beside a scale-18
/// operand needs 49 digits, past the <see cref="Int128"/> carrier. Under native arithmetic a list that may leave that carrier takes the exact
/// bodies (<c>IntrinsicCarrierRules.AlignmentMayLeaveCarrier</c>), and a step past it is the size error condition, never a wrap
/// (<see cref="NumericResults.SizeEscape"/>).</para>
/// <para>No body takes an integer argument (§2023:15.3 type 6) as a binary64. The renderer takes such an argument's integer through the one
/// intake of <see cref="NumericArguments"/> before a carrier is chosen, so MOD has no <c>…Real</c> body.</para>
/// <para>LOG, LOG10, EXP, EXP10, E and PI are binary64 in every mode of arithmetic: their returned-value rules are prose approximations, not
/// equivalent arithmetic expressions, so the value is the implementor's (§2023:15.4.1, last paragraph), and one that enters a standard-decimal
/// expression converts through the one operand rule (<c>CobolDec.FromApproximation</c>). SQRT has a value of its own under
/// STANDARD-DECIMAL (§2023:15.84.4 RV2, <see cref="SqrtDec"/>).</para>
/// </remarks>
[GeneratedCodeCallable]
public static class NumericFunctions
{
    // ── ABS (ISO §2023:15.7) ──────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>ABS (§2023:15.7.4, COBOL-2002+): the absolute value, at the argument's own scale.</summary>
    /// <param name="v">Argument-1, unscaled: the digits without the decimal point.</param>
    /// <remarks><see cref="Int128.MinValue"/> has no representable magnitude. A signed 16-byte binary
    /// item holds −2^127 (its container, DOC-A.1-208), and <c>-v</c> on it wraps to itself, so a plain
    /// <c>v &lt; 0 ? -v : v</c> would return a negative "absolute value" that a signed receiver then stores as garbage. This
    /// is the size error condition, like every other step that leaves the carrier, §2023:14.7.5 rule 5 with the range checked
    /// (DOC-A.1-179), the one <see cref="NumericResults.SizeEscape"/> every exact function shares, and never a wrap. (A UInt128
    /// result would hold it, but it changes this public entry's signature, an incompatible change of the runtime
    /// surface that raises the runtime major; the unsigned-wide argument is handled by the renderer without a call,
    /// |U| being U.)</remarks>
    [GeneratedCodeCallable]
    public static Int128 AbsScaled(Int128 v) => v == Int128.MinValue ? NumericResults.SizeEscape("ABS") : v < 0 ? -v : v;

    /// <summary>§2023:15.7 ABS: the absolute value of a floating-point argument. A NaN has none (<see cref="NumericResults.NoReturnedValue"/>).</summary>
    /// <param name="v">Argument-1.</param>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double AbsReal(double v) => NumericResults.NoReturnedValue(double.IsNaN(v), "ABS", "§2023:15.7.4 RV1") ? 0 : Math.Abs(v);

    /// <summary>§2023:15.7 ABS: |argument|, exponent untouched.</summary>
    /// <param name="a">Argument-1.</param>
    [GeneratedCodeCallable]
    public static CobolDec AbsDec(CobolDec a) =>
        NumericResults.NoReturnedValue(a.IsNaN, "ABS", "§2023:15.7.4 RV1") ? CobolDec.From(0, 0) : a.Sig < 0 ? new CobolDec(-a.Sig, a.Exp) : a;

    // The unary exact family on the run-time-scaled exact value: ABS, SIGN, INTEGER,
    // INTEGER-PART and FRACTION-PART of an argument expression in which a wide value met an SDIDI operand (CobolExact). Their value is
    // the argument's own digits, so each keeps every one: a value on the wide form through the …Wide body at its run-time scale, an
    // SDIDI-carried one (past 77 digits) through the …Dec body over its own exact significand (Image is the value then: TryWide
    // fails at a positive scale only for an SDIDI value). Passing the argument as its 34-digit round-to-odd image would make
    // INTEGER (P + 0.0E0) - P of a 39-digit P the image's residue once the subtraction keeps P exact.

    /// <summary>ABS (§2023:15.7.4) of an exact value: its magnitude, the same precision.</summary>
    /// <param name="v">Argument-1.</param>
    [GeneratedCodeCallable]
    public static CobolExact AbsExact(CobolExact v) =>
        NumericResults.NoReturnedValue(v.IsNotANumber, "ABS", "§2023:15.7.4 RV1") ? CobolExact.From(0, 0) : v.Sign < 0 ? CobolExact.Negate(v) : v;

    /// <summary>ABS (§2023:15.7.4): the magnitude, at the argument's own scale. Unlike the <see cref="Int128"/> body there is no
    /// unrepresentable magnitude: the wide form is sign and magnitude.</summary>
    /// <param name="v">Argument-1, unscaled: the digits without the decimal point.</param>
    [GeneratedCodeCallable]
    public static CobolWide AbsWide(CobolWide v) => CobolWide.Abs(v);

    // ── SIGN (ISO §2023:15.81) ────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>SIGN (§2023:15.81.4, COBOL-2002+): −1 / 0 / +1 by the argument's algebraic sign (scale-independent,
    /// the unscaled carrier has the value's sign).</summary>
    /// <param name="v">Argument-1, unscaled: the digits without the decimal point.</param>
    [GeneratedCodeCallable]
    public static long SignOf(Int128 v) => v > 0 ? 1 : v < 0 ? -1 : 0;

    /// <summary>SIGN (§2023:15.81.4) of an unsigned-wide argument (a 16-byte unsigned COMP-5 item's full container, or a
    /// fold past <see cref="Int128.MaxValue"/>): never negative, so 0 or +1. A separate U-named entry (see
    /// <see cref="ZonedImage.FormatDisplayU"/> for why the lanes are named, not overloaded): narrowing the argument
    /// through <see cref="CobolNum.Widen"/> would raise a size error for a function whose result is −1, 0 or +1.</summary>
    /// <param name="v">Argument-1, unscaled: the digits without the decimal point.</param>
    [GeneratedCodeCallable]
    public static long SignOfU(UInt128 v) => v == 0 ? 0 : 1;

    /// <summary>§2023:15.81 SIGN: −1 / 0 / +1. Mirrors the exact body: only a value that is zero returns 0, so a
    /// negative zero reports 0 rather than −1 (IEEE −0.0 compares equal to 0.0).</summary>
    /// <param name="v">Argument-1.</param>
    [GeneratedCodeCallable]
    public static long SignOfReal(double v) =>
        NumericResults.NoReturnedValue(double.IsNaN(v), "SIGN", "§2023:15.81.4 RV1") ? 0 : v > 0 ? 1 : v < 0 ? -1 : 0;

    /// <summary>§2023:15.81 SIGN over the SDIDI: the sign of the significand is the sign of the value.</summary>
    /// <param name="a">Argument-1.</param>
    [GeneratedCodeCallable]
    public static long SignDec(CobolDec a) =>
        NumericResults.NoReturnedValue(a.IsNaN, "SIGN", "§2023:15.81.4 RV1") ? 0 : a.Sig == 0 ? 0 : a.Sig < 0 ? -1 : 1;

    /// <summary>SIGN (§2023:15.81.4) of an exact value: −1, 0 or +1.</summary>
    /// <param name="v">Argument-1.</param>
    [GeneratedCodeCallable]
    public static long SignExact(CobolExact v) => NumericResults.NoReturnedValue(v.IsNotANumber, "SIGN", "§2023:15.81.4 RV1") ? 0 : v.Sign;

    /// <summary>SIGN (§2023:15.81.4): −1, 0 or +1.</summary>
    /// <param name="v">Argument-1, unscaled: the digits without the decimal point.</param>
    [GeneratedCodeCallable]
    public static long SignWide(CobolWide v) => v.Sign;

    // ── INTEGER (ISO §2023:15.44) ─────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>INTEGER (§2023:15.44.4): the greatest integer ≤ the argument (floor). <paramref name="v"/> is the
    /// unscaled value at <paramref name="scale"/> fraction digits; the result is a scale-0 integer.</summary>
    /// <param name="v">Argument-1, unscaled: the digits without the decimal point.</param>
    /// <param name="scale">The number of fraction digits of the argument; below zero for the positions of a trailing
    /// P.</param>
    [GeneratedCodeCallable]
    public static Int128 Floor(Int128 v, int scale)
    {
        if (scale <= 0) return NumericResults.ExactMul(v, Pow10.AsWide(-scale), "INTEGER");   // already an integer (negative scale = P-trailing zeros); the ×10^k is a step on the carrier, so it escapes loud
        Int128 q = CobolNum.WholePart(v, scale);
        return v < 0 && CobolNum.HasFraction(v, scale) ? q - 1 : q;
    }

    /// <summary>§2023:15.44 INTEGER: the greatest integer not greater than the argument (a floor, so −3.5 gives −4).</summary>
    /// <param name="v">Argument-1.</param>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double FloorReal(double v) => NumericResults.Returned(Math.Floor(v), "INTEGER", "§2023:15.44.4 RV1");

    /// <summary>§2023:15.44 INTEGER: the greatest integer not greater than the argument (floor).</summary>
    /// <param name="a">Argument-1.</param>
    /// <remarks>Computed on the decimal, never through an Int128 landing: <c>ToUnscaled</c> is the unchecked
    /// final-transfer arm, which keeps only the low-order digits of a magnitude of 10^38 or more, so INTEGER(10 ** 40)
    /// would answer 0 where §2023:15.44.4 RV1 requires 10^40, which the SDIDI holds exactly. The one rule is
    /// <see cref="CobolDec.FloorToInteger"/>.</remarks>
    [GeneratedCodeCallable]
    public static CobolDec FloorDec(CobolDec a) =>
        NumericResults.NoReturnedValue(a.IsNonFinite, "INTEGER", "§2023:15.44.4 RV1") ? CobolDec.From(0, 0) : a.FloorToInteger();

    /// <summary>INTEGER (§2023:15.44.4) of an exact value: the greatest integer not greater than it, held at precision 0.</summary>
    /// <param name="v">Argument-1.</param>
    [GeneratedCodeCallable]
    public static CobolExact FloorExact(CobolExact v) => NumericResults.Returned(IntegerOfExact(v, floor: true), "INTEGER", "§2023:15.44.4 RV1");

    private static CobolExact IntegerOfExact(CobolExact v, bool floor) =>
        v.Scale <= 0 ? v.WithPrecision(0)
        : v.TryWide(out CobolWide wide, out int scale)
            ? CobolExact.FromWide(floor ? FloorWide(wide, scale) : TruncateWide(wide, scale), 0)
            : v.IsBig ? v.IntegerPartBig(floor, out _)
            : CobolExact.FromDec(floor ? v.Image.FloorToInteger() : v.Image.TruncateToInteger(), 0);

    /// <summary>INTEGER (§2023:15.44.4): the greatest integer less than or equal to the argument, at scale 0.</summary>
    /// <param name="v">Argument-1, unscaled: the digits without the decimal point.</param>
    /// <param name="scale">The number of fraction digits of the argument; below zero for the positions of a trailing
    /// P.</param>
    [GeneratedCodeCallable]
    public static CobolWide FloorWide(CobolWide v, int scale)
    {
        CobolWide integer = NumericArguments.IntegerPart(v, scale, out CobolWide fraction);
        return fraction.Sign < 0 ? CobolWide.Sub(integer, CobolWide.From(1)) : integer;
    }

    // ── INTEGER-PART (ISO §2023:15.49) ────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>INTEGER-PART (§2023:15.49.4): the integer part of the argument (truncation toward zero), scale 0.</summary>
    /// <param name="v">Argument-1, unscaled: the digits without the decimal point.</param>
    /// <param name="scale">The number of fraction digits of the argument; below zero for the positions of a trailing
    /// P.</param>
    [GeneratedCodeCallable]
    public static Int128 Truncate(Int128 v, int scale) => scale <= 0 ? NumericResults.ExactMul(v, Pow10.AsWide(-scale), "INTEGER-PART") : CobolNum.WholePart(v, scale);

    /// <summary>INTEGER (§2023:15.44.4) and INTEGER-PART (§2023:15.49.4) of an unsigned-wide argument at
    /// <paramref name="scale"/> fraction digits: floor and truncation agree on a non-negative value, so one body
    /// answers both. The result is a scale-0 integer in the unsigned-wide lane: an argument of 2^127 + 1 at scale 0
    /// is its own integer part, which the Int128 body cannot hold. A negative scale (trailing P)
    /// multiplies, and a product past 2^128 is the §2023:14.7.5 rule 5 size error like every other exact step.</summary>
    /// <param name="v">Argument-1, unscaled: the digits without the decimal point.</param>
    /// <param name="scale">The number of fraction digits of the argument; below zero for the positions of a trailing
    /// P.</param>
    [GeneratedCodeCallable]
    public static UInt128 IntegerPartU(UInt128 v, int scale)
    {
        if (scale > 0) return CobolNum.WholePart(v, scale);
        try { return checked(v * (UInt128)Pow10.AsWide(-scale)); }
        catch (OverflowException) { throw NumericResults.SizeEscapeError("INTEGER-PART"); }
    }

    /// <summary>§2023:15.49 INTEGER-PART: truncation toward zero (so −3.5 gives −3, unlike §2023:15.44).</summary>
    /// <param name="v">Argument-1.</param>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double TruncateReal(double v) => NumericResults.Returned(Math.Truncate(v), "INTEGER-PART", "§2023:15.49.4 RV1");

    /// <summary>§2023:15.49 INTEGER-PART: truncation toward zero (<see cref="CobolDec.TruncateToInteger"/>; the same
    /// no-landing rule as <see cref="FloorDec"/>), by its equivalent arithmetic expression under ARITHMETIC IS STANDARD
    /// (<see cref="DecArithmetic.IntegerPart"/>), so FRACTION-PART and REM inherit it.</summary>
    /// <param name="ar">The arithmetic in effect.</param>
    /// <param name="a">Argument-1.</param>
    [GeneratedCodeCallable]
    public static CobolDec TruncDec(DecArithmetic ar, CobolDec a) =>
        NumericResults.NoReturnedValue(a.IsNonFinite, "INTEGER-PART", "§2023:15.49.4 RV1") ? CobolDec.From(0, 0) : ar.IntegerPart(a);

    /// <summary>INTEGER-PART (§2023:15.49.4) of an exact value: its integer part (truncation toward zero), held at precision 0.</summary>
    /// <param name="v">Argument-1.</param>
    [GeneratedCodeCallable]
    public static CobolExact TruncateExact(CobolExact v) => NumericResults.Returned(IntegerOfExact(v, floor: false), "INTEGER-PART", "§2023:15.49.4 RV1");

    /// <summary>INTEGER-PART (§2023:15.49.4): the integer part of the argument (truncation toward zero), at scale 0.</summary>
    /// <param name="v">Argument-1, unscaled: the digits without the decimal point.</param>
    /// <param name="scale">The number of fraction digits of the argument; below zero for the positions of a trailing
    /// P.</param>
    [GeneratedCodeCallable]
    public static CobolWide TruncateWide(CobolWide v, int scale) => NumericArguments.IntegerPart(v, scale, out _);

    // ── FRACTION-PART (ISO §2023:15.42) ───────────────────────────────────────────────────────────────────────────────────────

    /// <summary>FRACTION-PART (§2023:15.42.4, COBOL-2002+): <c>argument − FUNCTION INTEGER-PART(argument)</c>, the
    /// fractional part with the argument's sign, at the argument's own scale.</summary>
    /// <param name="v">Argument-1, unscaled: the digits without the decimal point.</param>
    /// <param name="scale">The number of fraction digits of the argument; below zero for the positions of a trailing
    /// P.</param>
    [GeneratedCodeCallable]
    public static Int128 FractionPart(Int128 v, int scale) => scale <= 0 ? 0 : CobolNum.FractionOf(v, scale);

    /// <summary>FRACTION-PART (§2023:15.42.4) of an unsigned-wide argument: <c>argument − INTEGER-PART(argument)</c>,
    /// at the argument's own scale. The fraction is below 10^scale, so it always fits the Int128 carrier: the one
    /// unary exact function whose unsigned-wide result needs no wide lane.</summary>
    /// <param name="v">Argument-1, unscaled: the digits without the decimal point.</param>
    /// <param name="scale">The number of fraction digits of the argument; below zero for the positions of a trailing
    /// P.</param>
    [GeneratedCodeCallable]
    public static Int128 FractionPartU(UInt128 v, int scale) => scale <= 0 ? 0 : (Int128)CobolNum.FractionOf(v, scale);

    /// <summary>§2023:15.42 FRACTION-PART: argument minus its integer part, keeping the argument's sign.</summary>
    /// <param name="v">Argument-1.</param>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double FractionPartReal(double v) => NumericResults.Returned(v - Math.Truncate(v), "FRACTION-PART", "§2023:15.42.4 RV1");

    /// <summary>§2023:15.42 FRACTION-PART: argument − INTEGER-PART(argument), exact (aligned subtraction).</summary>
    /// <param name="ar">The arithmetic in effect.</param>
    /// <param name="a">Argument-1.</param>
    [GeneratedCodeCallable]
    public static CobolDec FractionPartDec(DecArithmetic ar, CobolDec a) =>
        NumericResults.NoReturnedValue(a.IsNonFinite, "FRACTION-PART", "§2023:15.42.4 RV1") ? CobolDec.From(0, 0) : ar.Sub(a, ar.IntegerPart(a));

    /// <summary>FRACTION-PART (§2023:15.42.4) of an exact value: <c>argument − FUNCTION INTEGER-PART (argument)</c>, at its own scale.</summary>
    /// <param name="mode">The rounding of the intermediate result.</param>
    /// <param name="v">Argument-1.</param>
    [GeneratedCodeCallable]
    public static CobolExact FractionPartExact(CobolRounding mode, CobolExact v) =>
        v.Scale <= 0 ? CobolExact.From(0, 0)
        : v.TryWide(out CobolWide wide, out int scale) ? CobolExact.FromWide(FractionPartWide(wide, scale), scale)
        : v.IsBig ? v.FractionPartBig()
        : CobolExact.FromDec(FractionPartDec(DecArithmetic.Sdidi(mode), v.Image));

    /// <summary>FRACTION-PART (§2023:15.42.4): <c>argument − FUNCTION INTEGER-PART (argument)</c>, at the argument's own scale.</summary>
    /// <param name="v">Argument-1, unscaled: the digits without the decimal point.</param>
    /// <param name="scale">The number of fraction digits of the argument; below zero for the positions of a trailing
    /// P.</param>
    [GeneratedCodeCallable]
    public static CobolWide FractionPartWide(CobolWide v, int scale)
    {
        if (scale <= 0) return default;
        NumericArguments.IntegerPart(v, scale, out CobolWide fraction);
        return fraction;
    }

    // ── MOD (ISO §2023:15.64) ─────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>
    /// The §2023:15.64.3 AR2 zero-divisor rule: one RAISE site per rule, not one per carrier.
    /// </summary>
    /// <remarks>
    /// MOD is implemented on two carriers: the exact <see cref="ModScaled"/> and the SDIDI <c>ModDec</c>; REM on those
    /// and binary64 (<c>RemReal</c>). MOD has no binary64 body: both its positions are §2023:15.3 type 6,
    /// so the renderer takes their integers before a lane is chosen. A zero-divisor rule written per body could drift: a
    /// body guarding with <c>b == 0 ? 0 : …</c> would return a finite 0.0 and never call
    /// <see cref="Exceptions.ArgumentExceptions.ArgumentError"/>, so the exception condition would never be set, and execution
    /// would continue past a condition Table 13 (§2023:14.6.13.1.1) makes fatal. The result screen (<c>RealResult</c>, a
    /// domain row's only) tests only for NaN and would not catch it.
    /// <para>The <c>long</c> return converts implicitly to both <see cref="Int128"/> and <see cref="double"/>, so
    /// every carrier's body can <c>return</c> this directly and the §2023:15.3 default, the message and the clause
    /// citation cannot drift apart. <c>IntrinsicCarrierAgreementDriftTests</c> asserts the two carriers
    /// agree on it.</para>
    /// </remarks>
    internal static long ModZeroDivisor() =>
        RunUnit.Current.Exceptions.Arguments.ArgumentError($"MOD with a zero divisor ({RunUnit.Current.Exceptions.EditionRule("§1989:A.2.28.3 AR2", "ISO §2023:15.64.3 AR2")})");

    /// <summary>MOD (§2023:15.64.4): <c>a − b × FUNCTION INTEGER(a / b)</c>: the floored modulus (the spec NOTE's sign
    /// table: −11 MOD 5 = 4, 11 MOD −5 = −4). Operands aligned to one scale, result at that scale (0 for the §2023:15.64.3
    /// integer arguments). A zero divisor violates rule 2 → <see cref="ModZeroDivisor"/>.</summary>
    /// <param name="a">Argument-1, unscaled at the scale of both arguments.</param>
    /// <param name="b">Argument-2, unscaled at the scale of both arguments; it shall not be zero.</param>
    [GeneratedCodeCallable]
    public static Int128 ModScaled(Int128 a, Int128 b)
    {
        if (b == 0) return ModZeroDivisor();                 // the one §2023:15.64.3 AR2 raise site (both carriers)
        Int128 q = a / b;                                    // truncating quotient of the ALIGNED values
        if (a % b != 0 && (a < 0) != (b < 0)) q -= 1;        // → floor (FUNCTION INTEGER of the true ratio)
        // §2023:15.64.3 AR1 makes both arguments integers, so on conforming source the common scale is 0, no alignment
        // happens and |b×q| ≤ |a| ≤ 10³¹, so the Int128 boundary is unreachable. It is reachable under --permissive,
        // whose coercion extension admits a scaled operand and so a nonzero common scale: the floor adjustment
        // then lets |b×q| reach |a|+|b|, and with two aligned near-carrier operands that product wraps. Loud, by
        // the same policy as every other exact-carrier step (see SizeEscape).
        try { return checked(a - b * q); }
        catch (OverflowException) { return NumericResults.SizeEscape("MOD"); }
    }

    /// <summary>§2023:15.64 MOD: argument-1 − argument-2 × INTEGER(argument-1 / argument-2) (§2023:15.64.4 RV1's EAE).
    /// A zero divisor violates §2023:15.64.3 AR2 → the one raise site shared with the exact carrier.</summary>
    /// <param name="ar">The arithmetic in effect.</param>
    /// <param name="a">Argument-1.</param>
    /// <param name="b">Argument-2, which shall not be zero.</param>
    [GeneratedCodeCallable]
    public static CobolDec ModDec(DecArithmetic ar, CobolDec a, CobolDec b)
    {
        if (a.IsNonFinite || b.IsNonFinite) return CobolDec.From(0, 0);   // no integer: the intake refused it, and the value is 0 (DOC-A.1-90)
        if (b.IsZero) return CobolDec.From(ModZeroDivisor(), 0);
        // The expression's own quotient and product, never the exact remainder: "the returned value shall equal the value of the
        // equivalent arithmetic expression" (§2023:15.4.1 RV1). For a dividend of 31 digits the two agree; the integer expression
        // X * Y of 10 ** 37 modulo 7 is 0 on the SDIDI (the 34-digit quotient times 7 rounds to 10 ** 37) and 3 exactly, and under
        // ARITHMETIC IS STANDARD MOD (-99999999999999999999999999999997, 3) is -1 (§2002:15.52.3 RV1) where the exact remainder is 2.
        // The expression's FUNCTION INTEGER rounds its argument to 31 digits at 2014 (DecArithmetic.Integer).
        return ar.Sub(a, ar.Mul(b, ar.Integer(ar.Div(a, b))));
    }

    /// <summary>An argument of MOD that the integer intake refused (<see cref="NumericArguments.IntegerArgExact"/>): the value is 0 (DOC-A.1-90).</summary>
    private static bool ModOfNoInteger(CobolExact a, CobolExact b) => a.IsNonFinite(out _) || b.IsNonFinite(out _);

    /// <summary>MOD (§2023:15.64.4 RV1): <c>argument-1 − argument-2 × FUNCTION INTEGER (argument-1 / argument-2)</c>, the floored modulus of the
    /// exact values (the renderer passes the §2023:15.3 type-6 integers; <see cref="ModWide"/>), returned whole for the receiver to round once
    /// (§2023:14.7.4.3), never cut to the SDIDI's 34 digits: the value is below the divisor's magnitude, which may be 62 digits, and the 34-digit
    /// image of <c>MOD (AP * AP * E, A * A2)</c> stored zeros where the exact value's low 31 digits are 0000000099999899999999999000002.
    /// A zero divisor is §2023:15.64.3 AR2's one raise site (<see cref="ModZeroDivisor"/>), shared with every other carrier's body.</summary>
    /// <param name="a">Argument-1.</param>
    /// <param name="b">Argument-2, which shall not be zero.</param>
    [GeneratedCodeCallable]
    public static CobolExact ModWhole(CobolExact a, CobolExact b)
    {
        if (ModOfNoInteger(a, b)) return CobolExact.From(0, 0);
        if (b.Sign == 0) return CobolExact.From(ModZeroDivisor(), 0);
        return CobolExact.TryAlign([a, b], out CobolWide[] v, out int s)
            ? CobolExact.FromWide(ModWide(v[0], v[1]), s)
            : CobolExact.Remainder(a, b, floored: true);
    }

    /// <summary>MOD (§2023:15.64.4): <c>a − b × FUNCTION INTEGER (a / b)</c>, the floored modulus, over aligned values. A zero divisor
    /// is §2023:15.64.3 AR2's one raise site (<see cref="ModZeroDivisor"/>), shared with every other carrier's body.</summary>
    /// <param name="a">Argument-1, unscaled at the scale of both arguments.</param>
    /// <param name="b">Argument-2, unscaled at the scale of both arguments; it shall not be zero.</param>
    [GeneratedCodeCallable]
    public static CobolWide ModWide(CobolWide a, CobolWide b)
    {
        if (b.Sign == 0) return CobolWide.From(ModZeroDivisor());
        CobolWide.DivRem(a, b, out CobolWide remainder);
        // The truncated remainder has the dividend's sign; the floored one has the divisor's (−11 MOD 5 = 4, 11 MOD −5 = −4).
        return remainder.Sign != 0 && remainder.Sign != b.Sign ? CobolWide.Add(remainder, b) : remainder;
    }

    // ── REM (ISO §2023:15.77) ─────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The §2023:15.77.3 AR2 zero-divisor rule: one raise site for REM, whichever carrier evaluates it
    /// (see <see cref="ModZeroDivisor"/> for why this is not written per body).</summary>
    internal static long RemZeroDivisor() =>
        RunUnit.Current.Exceptions.Arguments.ArgumentError($"REM with a zero divisor ({RunUnit.Current.Exceptions.EditionRule("§1989:A.2.37.3 AR2", "ISO §2023:15.77.3 AR2")})");

    /// <summary>REM (§2023:15.77.4): <c>a − b × FUNCTION INTEGER-PART(a / b)</c>: the truncated remainder (sign follows
    /// the dividend). Operands aligned to one scale, result at that scale. Zero divisor → <see cref="RemZeroDivisor"/>.</summary>
    /// <param name="a">Argument-1, unscaled at the scale of both arguments.</param>
    /// <param name="b">Argument-2, unscaled at the scale of both arguments; it shall not be zero.</param>
    [GeneratedCodeCallable]
    public static Int128 RemScaled(Int128 a, Int128 b) => b == 0
        ? RemZeroDivisor()                                   // the one §2023:15.77.3 AR2 raise site (both carriers)
        : a % b;   // C# % truncates toward zero: exactly INTEGER-PART

    /// <summary>§2023:15.77 REM: the truncated remainder, whose result takes the sign of argument-1
    /// (§2023:15.77.4: <c>argument-1 − (argument-2 × FUNCTION INTEGER-PART (argument-1 / argument-2))</c>).
    /// Distinct from MOD exactly as the two exact bodies are: REM(−7, 3) is −1 where MOD(−7, 3) is 2. MOD has no
    /// binary64 body: both its positions are §2023:15.3 type 6, so the renderer takes their integers first and the call
    /// never reaches this lane. Shares <see cref="RemZeroDivisor"/> with the exact carrier (one raise
    /// site per rule), and computes C#'s <c>%</c> on the two doubles: IEC 60559's exact truncated
    /// remainder, which IS §2023:15.77.4's value; the literal <c>a − (b × truncate(a / b))</c> cancels catastrophically
    /// once <c>b·⌊a/b⌋</c> passes 2⁵³.</summary>
    /// <param name="a">Argument-1.</param>
    /// <param name="b">Argument-2, which shall not be zero.</param>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double RemReal(double a, double b) => b == 0 ? RemZeroDivisor() : NumericResults.Returned(a % b, "REM", "§2023:15.77.4 RV1");

    /// <summary>§2023:15.77 REM: argument-1 − argument-2 × INTEGER-PART(argument-1 / argument-2), each step on the intermediate as
    /// <see cref="ModDec"/>'s; the native value is <see cref="RemWhole"/>'s.
    /// A zero divisor violates §2023:15.77.3 AR2 (REM's own rule, identically worded to MOD's §2023:15.64.3 AR2) → the one
    /// REM raise site shared with the exact and binary64 carriers.</summary>
    /// <param name="ar">The arithmetic in effect.</param>
    /// <param name="a">Argument-1.</param>
    /// <param name="b">Argument-2, which shall not be zero.</param>
    [GeneratedCodeCallable]
    public static CobolDec RemDec(DecArithmetic ar, CobolDec a, CobolDec b)
    {
        if (b.IsZero) return CobolDec.From(RemZeroDivisor(), 0);
        // The expression's own steps, as MOD's: an infinite divisor is multiplied by the zero its quotient is, the invalid operation.
        // The quotient is the argument of its INTEGER-PART: an infinite or NaN one has no integer part, so REM has no value.
        CobolDec quotient = ar.Div(a, b);
        return NumericResults.NoReturnedValue(quotient.IsNonFinite, "REM", "§2023:15.77.4 RV1")
            ? CobolDec.From(0, 0)
            : ar.Sub(a, ar.Mul(b, ar.IntegerPart(quotient)));
    }

    /// <summary>REM (§2023:15.77.4 RV1): <c>argument-1 − argument-2 × FUNCTION INTEGER-PART (argument-1 / argument-2)</c>, the truncated
    /// remainder of the exact values (<see cref="RemWide"/>), returned whole (see <see cref="ModWhole"/>). A zero divisor is §2023:15.77.3 AR2's
    /// one raise site (<see cref="RemZeroDivisor"/>).</summary>
    /// <param name="a">Argument-1.</param>
    /// <param name="b">Argument-2, which shall not be zero.</param>
    [GeneratedCodeCallable]
    public static CobolExact RemWhole(CobolExact a, CobolExact b)
    {
        if (b.Sign == 0) return CobolExact.From(RemZeroDivisor(), 0);
        return CobolExact.TryAlign([a, b], out CobolWide[] v, out int s)
            ? CobolExact.FromWide(RemWide(v[0], v[1]), s)
            : CobolExact.Remainder(a, b, floored: false);
    }

    /// <summary>REM (§2023:15.77.4): <c>a − b × FUNCTION INTEGER-PART (a / b)</c>, the truncated remainder, over aligned values.</summary>
    /// <param name="a">Argument-1, unscaled at the scale of both arguments.</param>
    /// <param name="b">Argument-2, unscaled at the scale of both arguments; it shall not be zero.</param>
    [GeneratedCodeCallable]
    public static CobolWide RemWide(CobolWide a, CobolWide b)
    {
        if (b.Sign == 0) return CobolWide.From(RemZeroDivisor());
        CobolWide.DivRem(a, b, out CobolWide remainder);
        return remainder;
    }

    // ── FACTORIAL (ISO §2023:15.36) ───────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The largest argument whose factorial the <see cref="Int128"/> carrier holds: 33! is 8.68E+36, 34! is 2.95E+38.</summary>
    public const int ScaledFactorialArgument = 33;

    /// <summary>FACTORIAL (§2023:15.36.4) under native arithmetic for an argument the compiler knows is at most
    /// <see cref="ScaledFactorialArgument"/>: 0 ⇒ 1; n ⇒ n × (n−1)!. Any other argument takes <see cref="FactorialExact"/>
    /// (<c>IntrinsicCarrierFacts.ValueMayLeaveCarrier</c>), and a standard mode <see cref="FactorialDec"/>. A negative
    /// argument violates §2023:15.36.3 AR1: EC-ARGUMENT-FUNCTION, the §2023:15.3 default 0 with checking disabled.</summary>
    /// <param name="n">Argument-1: the number whose factorial is wanted, zero or more.</param>
    [GeneratedCodeCallable]
    public static Int128 Factorial(Int128 n)
    {
        if (n < 0)                                           // EC-ARGUMENT-FUNCTION raise point / §2023:15.3 default 0
            return RunUnit.Current.Exceptions.Arguments.ArgumentError($"FACTORIAL argument {n} violates {RunUnit.Current.Exceptions.EditionRule("§1989:A.2.14.3 AR1", "§2023:15.36.3 AR1")} (shall be an integer greater than or equal to zero)");
        if (n > ScaledFactorialArgument)
            throw new ArgumentOutOfRangeException(nameof(n), n, "the factorial has no Int128 form (FactorialExact)");
        Int128 r = 1;
        for (long i = 2; i <= n; i++) r *= i;
        return r;
    }

    /// <summary>FACTORIAL of any argument under native arithmetic: every digit of n! (§2023:15.36.4 RV1), as GnuCOBOL forms it, since
    /// §2023:15.36.3 AR1 admits every nonnegative integer. A value of 10^6145 or more is the size error condition of the published native
    /// range (docs/conformance DOC-A.1-179; §2023:14.7.5 5)), raised by the multiplication that passes it, so the loop ends there however
    /// large the argument.</summary>
    /// <param name="n">Argument-1: the number whose factorial is wanted, zero or more.</param>
    [GeneratedCodeCallable]
    public static CobolExact FactorialExact(Int128 n)
    {
        CobolExact r = CobolExact.From(Factorial(Int128.Min(n, ScaledFactorialArgument)), 0);
        for (Int128 i = ScaledFactorialArgument + 1; i <= n; i++) r = CobolExact.Mul(r, CobolExact.From(i, 0));
        return r;
    }

    /// <summary>FACTORIAL under a standard arithmetic mode (§2023:15.36.4 RV1c): the equivalent
    /// arithmetic expression n × (n−1) × … × 1 evaluated literally on the SDIDI carrier. The returned value equals that
    /// expression's (§2023:15.4.1 RV1), whose multiplications are done "from left to right" (§2023:8.8.1.2 GR3) and each
    /// rounded (§2023:8.8.1.5.3), so the product starts at n: from the first product that does not fit (n = 38 at 34 digits)
    /// the other direction rounds to another value. FACTORIAL(34) is the exact 34!, every intermediate
    /// product's dropped digits being its trailing zeros. The native value is <see cref="FactorialExact"/>'s, every digit. A result past decimal128's range raises
    /// EC-SIZE-OVERFLOW inside <see cref="CobolDec.Mul"/> (§2023:8.8.1.5.2 GR2), which also ends the loop for a large
    /// argument. §2023:15.36.3 AR1's negative screen is the runtime's
    /// (values are runtime data): EC-ARGUMENT-FUNCTION with the §2023:15.3 default 0.</summary>
    /// <param name="ar">The arithmetic in effect.</param>
    /// <param name="n">Argument-1: the number whose factorial is wanted, zero or more.</param>
    [GeneratedCodeCallable]
    public static CobolDec FactorialDec(DecArithmetic ar, Int128 n)
    {
        if (n < 0)
            return CobolDec.From(RunUnit.Current.Exceptions.Arguments.ArgumentError(
                $"FACTORIAL argument {n} violates {RunUnit.Current.Exceptions.EditionRule("§1989:A.2.14.3 AR1", "§2023:15.36.3 AR1")} (shall be an integer greater than or equal to zero)"), 0);
        CobolDec r = CobolDec.From(1, 0);
        for (Int128 i = n; i >= 2; i--) r = ar.Mul(r, CobolDec.From(i, 0));
        return r;
    }

    // ── SQRT (ISO §2023:15.84) ────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>SQRT (§2023:15.84) on the native carrier.</summary>
    /// <param name="x">Argument-1.</param>
    /// <remarks><para>§2023:15.84.3 <b>rule 2</b> ("The value of argument-1 shall be zero or positive") is decided by the
    /// <see cref="NumericArguments.DomainScaled"/> screen on the exact operand (an explicit <c>x &lt; 0</c> test
    /// here would be the right rule on the wrong value: an SDIDI's <c>ToDouble</c> underflows a tiny negative
    /// argument to −0.0, which it would admit).</para>
    /// <para>§2023:15.84.4 <b>rule 4</b>, "When native arithmetic is in effect, the returned value is the
    /// ABSOLUTE VALUE of the approximation of the square root of argument-1". IEC 60559 mandates
    /// <c>sqrt(−0) = −0</c> precisely so that sqrt is not the absolute value there, while <c>|−0.0|</c> is +0.0.
    /// −0.0 is a legal argument-1 (rule 2 admits zero) that a COMP-1/COMP-2 item reaches by ordinary underflow,
    /// and the receiver-less/float arm renders it unquantized through <c>CobolFloat.Display</c>, which is
    /// IEEE-faithful and prints the sign. <c>Math.Abs</c> is rule 4, and it is the only input on which it does
    /// any work.</para>
    /// <para>The approximation half needs nothing for an argument that is a binary64: <c>Math.Sqrt</c> is IEC 60559 correctly-rounded. An exact
    /// argument that is none takes <see cref="Sqrt(CobolDec?)"/>.</para></remarks>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double Sqrt(double x) => Math.Abs(Math.Sqrt(x));   // §2023:15.84.4 RV4: the absolute value (|−0.0| = +0.0)

    /// <summary>§2023:15.84 SQRT of an SDIDI argument under NATIVE arithmetic (§2023:15.84.4 RV4; the standard modes take
    /// <see cref="SqrtDec"/>): the binary64 nearest the root of the argument's own value (<see cref="RootNear"/>), not of its binary64,
    /// so <c>SQRT (0.053824)</c> is 0.232 and a truncating store shows it. For an argument below <see cref="ResidualFloor"/> or past binary64's largest
    /// value the root is taken on the exact carrier (<see cref="CobolDec.Sqrt"/>) and only then narrowed (SQRT(10^−400) is the representable
    /// 10^−200, not the root of an underflowed +0.0), and a root outside binary64's own range is the size error condition
    /// (<see cref="NumericResults.InBinary64Range"/>), as EXP's value is. <c>null</c> = rejected by §2023:15.84.3 r2.</summary>
    /// <param name="x">Argument-1, or null when its value was refused.</param>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double Sqrt(CobolDec? x) =>
        x is not { } v ? double.NaN
        : v.ToDouble() is var d && (v.Sig == 0 || v.IsNonFinite) ? Sqrt(d)
        : d >= ResidualFloor && double.IsFinite(d) ? RootNear(v, d)
        : NumericResults.InBinary64Range(CobolDec.Sqrt(v, CobolRounding.NearestEven).ToDouble(), nonzero: true, "SQRT");

    /// <summary>From here up <c>d − r²</c> of a root r of d is a binary64 (<see cref="RootNear"/>).</summary>
    private const double ResidualFloor = 1e-290;

    /// <summary>The root of <paramref name="v"/>, whose binary64 is <paramref name="d"/>: the root r of d and one Newton step on what v is more than r²,
    /// <c>(v − r²) / 2r</c>, with v − r² = (d − r²) + (v − d) and the first term exact. The step carries the root past 100 bits, so the one
    /// rounding is the root's own.</summary>
    private static double RootNear(CobolDec v, double d)
    {
        double r = Math.Sqrt(d);
        double beyond;
        if (v.Exp is <= 0 and >= -22 && Int128.Abs(v.Sig) <= 1L << 53)
        {
            double tens = CobolFloat.ScaledToDouble(1, v.Exp);              // exact, and so is the remainder of the division d is the quotient of
            beyond = -Math.FusedMultiplyAdd(d, tens, -(double)v.Sig) / tens;
        }
        else beyond = CobolDec.Sub(v, CobolExact.FromBinary64(d).Image, CobolRounding.NearestEven).ToDouble();
        return r + (Math.FusedMultiplyAdd(-r, r, d) + beyond) / (2 * r);
    }

    /// <summary>§2023:15.84 SQRT of an argument whose form only the run time knows: a floating-point item's content takes the binary64 body and every other
    /// form its 34-digit image (<see cref="SqrtWide"/> says why that is enough). <c>null</c> = rejected by §2023:15.84.3 r2.</summary>
    /// <param name="x">Argument-1, or null when its value was refused.</param>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double Sqrt(CobolExact? x) => x is not { } v ? double.NaN : v.TryBinary64(out double d) ? Sqrt(d) : Sqrt(v.Image);

    /// <summary>§2023:15.84 SQRT of an exact wide argument: the root of its 34-digit image, whose condition number of ½ leaves the root right to more digits than
    /// a binary64 has. <c>null</c> = rejected by §2023:15.84.3 r2.</summary>
    /// <param name="x">Argument-1, unscaled, or null when its value was refused.</param>
    /// <param name="scale">The number of fraction digits of the argument; below zero for the positions of a trailing
    /// P.</param>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double SqrtWide(CobolWide? x, int scale) => x is { } v ? Sqrt(v.ToDec(scale)) : double.NaN;

    /// <summary>SQRT under STANDARD-DECIMAL arithmetic (§2023:15.84.4 RV2, the 34-digit correctly-rounded value)
    /// §2023:15.84.3 AR2's "zero or positive" is the runtime's value screen here (the bind-time class
    /// screen cannot see values): a negative argument is EC-ARGUMENT-FUNCTION with the §2023:15.3 default 0.</summary>
    /// <param name="ar">The arithmetic in effect.</param>
    /// <param name="v">Argument-1.</param>
    [GeneratedCodeCallable]
    public static CobolDec SqrtDec(DecArithmetic ar, CobolDec v)
    {
        if (v.Sig < 0 || v.IsNaN)   // a NaN is neither zero nor positive, as the native screen reads it (AdmitsReal)
            return CobolDec.From(RunUnit.Current.Exceptions.Arguments.ArgumentError(
                $"SQRT argument-1 shall be zero or positive ({RunUnit.Current.Exceptions.EditionRule("§1989:A.2.40.3 AR2", "ISO §2023:15.84.3 AR2")})"), 0);
        return ar.Sqrt(v);
    }

    // ── LOG and LOG10 (ISO §2023:15.55, §2023:15.56) ──────────────────────────────────────────────────────────────────────────

    /// <summary>§2023:15.55 LOG of a floating-point argument: its natural logarithm.</summary>
    /// <param name="x">Argument-1.</param>
    [GeneratedCodeCallable]
    public static double Log(double x) => Math.Log(x);       // §2023:15.55: domain: the screen (§2023:15.55.3 AR2)

    // ── The exact-intake bodies: an exact argument taken unnarrowed ─────────────────────
    // The returned value is an approximation of the function of argument-1, not of its binary64. §2023:15.4.1 licenses
    // the approximation of the result; the argument is the exact value a scaled item or an SDIDI holds, and a body
    // that narrows it first would answer for a different argument wherever the function amplifies the narrowing error:
    //   · past binary64's range (the SDIDI reaches 10^±6144): LOG10(10^−400) would compute log10(+0.0) = −∞, SQRT(10^−400)
    //     would answer 0, SIN(10^400) would compute sin(+∞) = NaN and raise EC-ARGUMENT-FUNCTION on a legal argument;
    //   · where the body is ill-conditioned (its relative error per unit of argument relative error, |x·f′(x)/f(x)|,
    //     is unbounded on the domain): sin / cos / tan at every multiple of π/2 (SIN(3.14159265358979323) would answer
    //     1.22·10^−16 where the value is 8.46·10^−18), LOG / LOG10 at 1 (LOG(1.00000000000000000000000001) would answer
    //     0, not 10^−26), ACOS / ASIN at ±1 (ACOS(0.99999999999999999999999999) would answer 0, not 1.414·10^−13), and
    //     EXP / EXP10, whose condition number |x| reaches 709 (EXP(700.1234567890123456789) would be 150 ulps off).
    // So each overload below takes the CobolDec itself (a domain row through the one screen, DomainDecAdmitted,
    // whose null is a rejected argument) and forms, on the exact carrier, the quantity the function is well
    // conditioned in (the quadrant and residue about the nearest multiple of π/2, x − 1, 1 − |x|, the integer and
    // fraction parts of x, or the decimal's own exponent) and narrows only that. Where no amplification exists
    // (|x| ≤ π/4 for the periodic trio, |x − 1| ≥ ½ for LOG, |x| ≤ ½ for ACOS / ASIN, |x| &lt; 1 for EXP), and where x is
    // exactly a binary64 (IsBinary64: narrowing loses nothing), the overload is the double body above, ulp for ulp. Not members, each because its condition number is bounded by
    // a constant on the whole domain: ATAN (≤ 1) and SQRT inside binary64's range (½; SQRT takes an SDIDI only, for
    // the range). The renderer's half of this set is each recipe's Binary64Intake.

    /// <summary>§2023:15.55 LOG of an exact argument: ln(Sig·10^Exp) = ln Sig + Exp·ln 10 off the normal binary64 range
    /// (|result| ≥ ~700 there, so the sum loses nothing to cancellation), and ln(1 + u) of the exact u = x − 1 near 1
    /// (<see cref="LogOnePlus"/>), where ln is ill-conditioned. <c>null</c> = rejected by §2023:15.55.3 r2.</summary>
    /// <param name="x">Argument-1, or null when its value was refused.</param>
    [GeneratedCodeCallable]
    public static double Log(CobolDec? x) =>
        x is not { } v ? double.NaN
        : NearOne(v, out double u) ? LogOnePlus(u)
        : v.ToDouble() is var d && (double.IsNormal(d) || v.IsInfinite) ? Math.Log(d) : Math.Log((double)v.Sig) + v.Exp * Ln10;

    /// <summary>§2023:15.55 LOG of an exact argument of any form (<see cref="NumericArguments.OfExact"/>). <c>null</c> = rejected by §2023:15.55.3 r2.</summary>
    /// <param name="x">Argument-1, or null when its value was refused.</param>
    [GeneratedCodeCallable]
    public static double Log(CobolExact? x) => NumericArguments.OfExact(x, Log, v => Log(v), (v, scale) => LogWide(v, scale));

    /// <summary>§2023:15.55 LOG of an exact wide argument: ln(1 + u) of the exact u = x − 1 within ½ of 1
    /// (<see cref="NearOneWide"/>), the logarithm of the value elsewhere, where its relative error is the image's 10^−34.
    /// <c>null</c> = rejected by §2023:15.55.3 r2.</summary>
    /// <param name="x">Argument-1, unscaled, or null when its value was refused.</param>
    /// <param name="scale">The number of fraction digits of the argument; below zero for the positions of a trailing
    /// P.</param>
    [GeneratedCodeCallable]
    public static double LogWide(CobolWide? x, int scale) =>
        x is not { } v ? double.NaN
        : NearOneWide(v, scale, out double u) ? LogOnePlus(u) : Math.Log(v.ToDouble(scale));

    /// <summary>§2023:15.56 LOG10 of a floating-point argument: its logarithm to the base 10.</summary>
    /// <param name="x">Argument-1.</param>
    [GeneratedCodeCallable]
    public static double Log10(double x) => Math.Log10(x);   // §2023:15.56: domain: the screen (§2023:15.56.3 AR2)

    /// <summary>§2023:15.56 LOG10 of an exact argument: log10 Sig + Exp off the normal binary64 range, and log10(1 + u)
    /// of the exact u = x − 1 near 1. <c>null</c> = rejected by §2023:15.56.3 r2.</summary>
    /// <param name="x">Argument-1, or null when its value was refused.</param>
    [GeneratedCodeCallable]
    public static double Log10(CobolDec? x) =>
        x is not { } v ? double.NaN
        : NearOne(v, out double u) ? Log10OnePlus(u)
        : v.ToDouble() is var d && (double.IsNormal(d) || v.IsInfinite) ? Math.Log10(d) : Math.Log10((double)v.Sig) + v.Exp;

    /// <summary>§2023:15.56 LOG10 of an exact argument of any form (<see cref="NumericArguments.OfExact"/>). <c>null</c> = rejected by §2023:15.56.3 r2.</summary>
    /// <param name="x">Argument-1, or null when its value was refused.</param>
    [GeneratedCodeCallable]
    public static double Log10(CobolExact? x) => NumericArguments.OfExact(x, Log10, v => Log10(v), (v, scale) => Log10Wide(v, scale));

    /// <summary>§2023:15.56 LOG10 of an exact wide argument (<see cref="LogWide"/>'s formulation over log10). <c>null</c> = rejected by
    /// §2023:15.56.3 r2.</summary>
    /// <param name="x">Argument-1, unscaled, or null when its value was refused.</param>
    /// <param name="scale">The number of fraction digits of the argument; below zero for the positions of a trailing
    /// P.</param>
    [GeneratedCodeCallable]
    public static double Log10Wide(CobolWide? x, int scale) =>
        x is not { } v ? double.NaN
        : NearOneWide(v, scale, out double u) ? Log10OnePlus(u) : Math.Log10(v.ToDouble(scale));

    /// <summary>Whether x lies within ½ of 1, where ln x ≈ x − 1 and the logarithm's condition number 1/|ln x| is
    /// unbounded, and, if so, <paramref name="u"/> = x − 1 formed on the exact carrier (one 34-digit rounding at
    /// most, far below binary64's) and only then narrowed.</summary>
    private static bool NearOne(CobolDec v, out double u)
    {
        u = 0;
        if (!(Math.Abs(v.ToDouble() - 1) < 0.5)) return false;
        u = CobolDec.Sub(v, NumericArguments.OneDec, CobolRounding.NearestEven).ToDouble();
        return true;
    }

    /// <summary>Whether x lies within ½ of 1 and, if so, <paramref name="u"/> = x − 1 formed on the exact wide value (the
    /// alignment of 1 is exact: a value within ½ of 1 has at most 77 places) and only then narrowed.</summary>
    private static bool NearOneWide(CobolWide v, int scale, out double u)
    {
        u = 0;
        if (!(Math.Abs(v.ToDouble(scale) - 1) < 0.5)) return false;
        u = CobolWide.Sub(v, CobolWide.Up(NumericArguments.OneWide, scale)).ToDouble(scale);
        return true;
    }

    /// <summary>ln(1 + u) for a u that carries binary64's relative precision (Kahan's formulation: w = 1 + u rounds,
    /// and ln w · u / (w − 1) cancels that rounding exactly, since w − 1 is exact).</summary>
    internal static double LogOnePlus(double u)
    {
        double w = 1 + u;
        return w == 1 ? u : double.IsPositiveInfinity(w) ? w : Math.Log(w) * (u / (w - 1));
    }

    /// <summary>log10(1 + u): <see cref="LogOnePlus"/>'s formulation over log10.</summary>
    private static double Log10OnePlus(double u)
    {
        double w = 1 + u;
        return w == 1 ? u * Log10E : Math.Log10(w) * (u / (w - 1));
    }

    /// <summary>ln 10, correctly rounded.</summary>
    private const double Ln10 = 2.302585092994045684017991454684364208;

    /// <summary>log10 e, correctly rounded.</summary>
    private const double Log10E = 0.4342944819032518276511289189166051;

    // ── EXP and EXP10 (ISO §2023:15.34, §2023:15.35) ──────────────────────────────────────────────────────────────────────────

    /// <summary>§2023:15.34 EXP of a floating argument: e^x is never zero, so a finite argument's zero is an underflow.</summary>
    /// <param name="x">Argument-1.</param>
    [GeneratedCodeCallable]
    public static double Exp(double x) =>                      // §2023:15.34: e ** argument (COBOL-2002+)
        double.IsFinite(x) ? NumericResults.InBinary64Range(Math.Exp(x), nonzero: true, "EXP") : Math.Exp(x);

    /// <summary>§2023:15.34 EXP of an exact argument: e^i · e^f over x's integer part i and its exact fraction f = x − i.
    /// EXP's condition number is |x|, so the narrowed argument's error of |x|·2^−53 would be a relative result error of
    /// the same size (150 ulps at x ≈ 700), while i is exact in binary64 and f is below 1. Below |x| = 1 nothing is
    /// amplified and the overload is the double body; past |x| = 1000 the result is outside binary64 whatever the
    /// argument's digits, which <see cref="NumericResults.InBinary64Range"/> makes the size error condition: an
    /// SDIDI argument past binary64's own range narrows to ±∞ and lands there too, correctly.</summary>
    /// <param name="x">Argument-1.</param>
    [GeneratedCodeCallable]
    public static double Exp(CobolDec x)
    {
        if (NumericArguments.IsBinary64(x, out double d)) return Exp(d);
        if (!(Math.Abs(d) is >= 1 and <= 1000)) return NumericResults.InBinary64Range(Math.Exp(d), nonzero: true, "EXP");
        double i = Math.Truncate(d);
        return NumericResults.InBinary64Range(Math.Exp(i) * Math.Exp(FractionAfter(x, i)), nonzero: true, "EXP");
    }

    /// <summary>§2023:15.34 EXP of an exact argument of any form (<see cref="NumericArguments.OfExact"/>).</summary>
    /// <param name="x">Argument-1.</param>
    [GeneratedCodeCallable]
    public static double Exp(CobolExact x) => NumericArguments.OfExact(x, Exp, Exp, ExpWide);

    /// <summary>§2023:15.34 EXP of an exact wide argument: the binary64 body for a value that is a binary64, the SDIDI body over the
    /// image for another.</summary>
    /// <param name="x">Argument-1, unscaled: the digits without the decimal point.</param>
    /// <param name="scale">The number of fraction digits of the argument; below zero for the positions of a trailing
    /// P.</param>
    [GeneratedCodeCallable]
    public static double ExpWide(CobolWide x, int scale) => NumericArguments.IsBinary64(x, scale, out double d) ? Exp(d) : Exp(x.ToDec(scale));

    /// <summary>§2023:15.35 EXP10 of a floating argument, as <see cref="Exp(double)"/>.</summary>
    /// <param name="x">Argument-1.</param>
    [GeneratedCodeCallable]
    public static double Exp10(double x) =>                    // §2023:15.35: 10 ** argument (COBOL-2002+)
        double.IsFinite(x) ? NumericResults.InBinary64Range(PowerOfTen(x), nonzero: true, "EXP10") : Math.Pow(10, x);

    /// <summary>10^x: the binary64 nearest it for an integer x of magnitude up to 400, where the power is a decimal number, else the approximation.</summary>
    private static double PowerOfTen(double x) =>
        Math.Abs(x) <= 400 && x == Math.Truncate(x) ? CobolFloat.ScaledToDouble(1, -(int)x) : Math.Pow(10, x);

    /// <summary>§2023:15.35 EXP10 of an exact argument: 10^i · 10^f, as <see cref="Exp(CobolDec)"/> (condition number
    /// |x|·ln 10).</summary>
    /// <param name="x">Argument-1.</param>
    [GeneratedCodeCallable]
    public static double Exp10(CobolDec x)
    {
        if (NumericArguments.IsBinary64(x, out double d)) return Exp10(d);
        if (!(Math.Abs(d) is >= 1 and <= 400)) return NumericResults.InBinary64Range(Math.Pow(10, d), nonzero: true, "EXP10");
        double i = Math.Truncate(d);
        return NumericResults.InBinary64Range(PowerOfTen(i) * Math.Pow(10, FractionAfter(x, i)), nonzero: true, "EXP10");
    }

    /// <summary>§2023:15.35 EXP10 of an exact argument of any form, as <see cref="Exp(CobolExact)"/>.</summary>
    /// <param name="x">Argument-1.</param>
    [GeneratedCodeCallable]
    public static double Exp10(CobolExact x) => NumericArguments.OfExact(x, Exp10, Exp10, Exp10Wide);

    /// <summary>§2023:15.35 EXP10 of an exact wide argument, as <see cref="ExpWide"/>.</summary>
    /// <param name="x">Argument-1, unscaled: the digits without the decimal point.</param>
    /// <param name="scale">The number of fraction digits of the argument; below zero for the positions of a trailing
    /// P.</param>
    [GeneratedCodeCallable]
    public static double Exp10Wide(CobolWide x, int scale) => NumericArguments.IsBinary64(x, scale, out double d) ? Exp10(d) : Exp10(x.ToDec(scale));

    /// <summary>x − <paramref name="integer"/>, formed on the exact carrier and then narrowed. <paramref name="integer"/>
    /// is the truncated binary64 of x, so the difference is below 1 in magnitude (a binary64 that rounded up to the
    /// next integer leaves a small negative fraction, which is as good).</summary>
    private static double FractionAfter(CobolDec x, double integer) =>
        CobolDec.Sub(x, CobolDec.From((Int128)integer, 0), CobolRounding.NearestEven).ToDouble();

    // ── E and PI (ISO §2023:15.27, §2023:15.73) ───────────────────────────────────────────────────────────────────────────────

    /// <summary>E (§2023:15.27, COBOL-2002+): the value of e, 2.718281828459045235360287… approximated in double.</summary>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double E() => Math.E;

    /// <summary>PI (§2023:15.73, COBOL-2002+): the value of π, 3.141592653589793238462643… approximated in double.</summary>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double Pi() => Math.PI;

    // ── RANDOM (ISO §2023:15.75) ────────────────────────────────────────────────────────────────────────────────────

    /// <summary>RANDOM with no argument (§2023:15.75.3 AR5): the next number of the current sequence; 0 ≤ r &lt; 1
    /// (§2023:15.75.4 RV1). The sequence is run-unit state (§2023:15.75.3 AR4 scopes the implementor seed to "the first
    /// reference to this function in the run unit") and lives on <see cref="RunUnit.Random"/>: a process-global
    /// static here would let a second run unit in one process continue the first's seeded sequence.
    /// The spec form (one current sequence that seeded calls restart and argument-less calls
    /// continue) is implemented here; it also satisfies the 0 ≤ r &lt; 1 NIST range checks.</summary>
    [GeneratedCodeCallable]
    public static double Random() => RunUnit.Current.Random.Next();

    /// <summary>RANDOM (seed) (§2023:15.75.3 rules 2/3): starts a new sequence from the seed and returns its first
    /// value. Same seed ⇒ same sequence on a given implementation (§2023:15.75.4 RV2, per-process determinism is
    /// what NIST IF131A exercises). Seeds 0..32767 must yield distinct sequences (rule 3): the .NET
    /// generator satisfies this for the whole int range. A negative seed violates r2 ("zero or a positive
    /// integer") and raises EC-ARGUMENT-FUNCTION (a mask would fold it onto a positive seed
    /// and RANDOM(-5) would silently alias RANDOM(0x7FFFFFFB &amp; …)); the mask remains only as the documented
    /// wide-seed mapping for legal values beyond the generator's int range.</summary>
    /// <param name="seed">Argument-1: the seed, zero or more.</param>
    /// <remarks>
    /// The seed is a <b>total</b> §15 integer argument, and the <c>Int128</c> carrier is that claim
    /// (see <c>FunctionIntegerIntake.AsIntWide</c>, the intake a total argument takes).
    /// §2023:15.75.3 AR2 constrains the SIGN and nothing else ("If argument-1 is specified, it shall be zero or a
    /// positive integer") and §2023:15.75.4 RV3 makes the distinct-sequence subset a floor, not a domain: "This
    /// subset shall include the values from 0 through at least 32767", so a seed outside that subset is still a
    /// legal argument whose sequence r1/r2 define. §2023:15.3's closing paragraph raises EC-ARGUMENT-FUNCTION only on
    /// "an incorrect value for that argument … according to the rules specified in the function definition", and
    /// no rule here makes a large seed incorrect. A <c>long</c> parameter would make the renderer's narrowing
    /// intake screen the argument first: <c>FUNCTION RANDOM(S)</c> with <c>S PIC 9(19)</c> holding
    /// 9,999,999,999,999,999,999 would terminate the run unit under <c>&gt;&gt;TURN EC-ARGUMENT-FUNCTION CHECKING
    /// ON</c> and, with checking off, substitute the argument 0 and run the seed-0 sequence without a word.
    /// <para>The reduction to the generator's state is the documented one
    /// (<c>docs/conformance</c> row DOC-A.1-145 under §2023:15.75.4 RV3): the low 31 bits,
    /// <c>seed AND 0x7FFFFFFF</c>. It is the identity on 0..2³¹−1 (so the required 0..32 767 floor is injective
    /// with a wide margin) and folds every wider seed onto that window, which r3 permits: the subset yielding
    /// distinct sequences need only include the floor, not exhaust the domain.</para>
    /// </remarks>
    [GeneratedCodeCallable]
    public static double Random(Int128 seed)
    {
        if (seed < 0)
        {
            RunUnit.Current.Exceptions.Arguments.ArgumentError($"RANDOM argument-1 {seed} is not zero or a positive integer ({RunUnit.Current.Exceptions.EditionRule("§1989:A.2.35.3 AR1", "§2023:15.75.3 AR2")})");
            return 0;
        }
        return RunUnit.Current.Random.Restart((int)(seed & 0x7FFFFFFF));
    }

    /// <summary>A seed past the <see cref="Int128"/> carrier as <see cref="Random(Int128)"/> takes it: the low-order bits its documented
    /// reduction keeps (DOC-A.1-145), or a negative number for a negative seed, which §2023:15.75.3 AR2 refuses.</summary>
    /// <param name="seed">Argument-1: the seed, zero or more.</param>
    [GeneratedCodeCallable]
    public static Int128 RandomSeed(CobolExact seed)
    {
        if (seed.Sign < 0 || seed.IsNonFinite(out _)) return -1;   // the second is refused by the intake already, and the function's result is 0
        ReadOnlySpan<byte> bytes = seed.IntegerMagnitudeBytes();
        uint low = 0;
        for (int i = 0; i < Math.Min(4, bytes.Length); i++) low |= (uint)bytes[i] << (8 * i);
        return low & 0x7FFFFFFF;
    }
}
