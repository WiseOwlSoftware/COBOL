// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Globalization;

namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// Family F2 — exact numeric / integer / statistics / NUMVAL intrinsics (ISO §15; deep-dive D1: exact-numeric
/// functions stay base-10 EXACT as unscaled <see cref="Int128"/> values at a known decimal scale — never double,
/// never decimal). The "<c>…Scaled</c>" variadic entries take arguments ALREADY ALIGNED by the emitter to one
/// common scale (the same Align machinery the arithmetic verbs use, ISO §2023:8.8.1), so value comparison/arithmetic on
/// the unscaled longs IS comparison/arithmetic on the algebraic values.
/// <para>
/// ⚠ <b>"Never double" scopes the ARGUMENT REPRESENTATION these bodies accept, not the family's whole surface.</b>
/// A floating-point argument is legal for every one of these functions (§2023:15.7.3 AR1 and siblings require class
/// NUMERIC; §2023:8.5.2.12 GR2 makes COMP-1/COMP-2 category numeric, hence class numeric by §2023:8.5.2.1 Table 2), and
/// it is served by the <c>…Real</c> twins in <c>CobolIntrinsics.RealArgs.cs</c> — reached by routing on the
/// ARGUMENT's type rather than the function's family. Nothing exact is surrendered: once the operand arrives as
/// binary64 there is no exact value left to preserve, and §2023:15.4.1 makes the returned value implementor-defined
/// under native arithmetic. Read as an absolute, the sentence above would say a legal program had no path at all —
/// which is what a raw Roslyn <c>CS1503</c> compile error would convey for such a program.
/// </para>
/// <para><b>Standard arithmetic (ISO §2023:15.4.1 r1 / §2023:8.8.1.5, P10 Step 12).</b> Under ARITHMETIC IS STANDARD /
/// STANDARD-DECIMAL a function with an equivalent arithmetic expression must return EXACTLY that expression's
/// SDIDI-evaluated value. Where the two carriers agree they agree DIGIT-FOR-DIGIT (§2023:8.8.1.5.2 — an exact ≤34-digit
/// result never rounds), which covers ABS/SIGN/INTEGER/INTEGER-PART/FRACTION-PART and the pure-SELECTION
/// MAX/MIN/ORD-MAX/ORD-MIN outright.
/// <para>⛔ <b>They do NOT agree wherever the emitter first ALIGNS the arguments to one common scale</b>.
/// The bounds "MOD/REM … ≤31 digits" and "SUM (≤32-digit sums per step)" hold only for UNALIGNED arguments.
/// Alignment multiplies: a 31-digit integer beside a scale-18 operand needs 49
/// digits, past this carrier entirely, and three aligned 38-digit SUM arguments exceed it while each one passes the
/// per-argument escape. Bounding one arm at a time cannot catch that, so the always-SDIDI routing is
/// structural and lives in ONE place — the compiler's
/// <c>ValueShapes.StandardValueIsTheSdidiBodys</c>: <b>every function whose native arm cross-aligns (MOD · REM · SUM ·
/// RANGE · MEDIAN · MIDRANGE) routes to its <c>…Dec</c> body under a standard mode</b>, so §2023:15.4.1 r1 is satisfied by the
/// SDIDI and not by a bound on this carrier; MEAN, whose quotient is inexact, takes <c>MeanDec</c> in every mode.
/// Under NATIVE arithmetic these bodies keep the exact-Int128 lane unless the aligned arguments may
/// leave it (<c>IntrinsicCarrierRules.AlignmentMayLeaveCarrier</c>), and reaching the D1 boundary is the
/// §2023:14.7.5 SIZE ERROR condition, never a wrap (see <c>SizeEscape</c>).</para>
/// <para>The ONE recorded residue: a result whose exact form exceeds 34 significant digits (FACTORIAL of 31–33)
/// stays exact-Int128 here where the SDIDI evaluation would round each step to 34 digits — a divergence in the
/// direction of MORE precision, undetectable at bind time (argument values are runtime data) and recorded in
/// NUMERIC_DESIGN §D3 rather than staged.</para>
/// </summary>
public static partial class CobolIntrinsics
{
    // ── Integer functions (ISO §2023:15.36 / §2023:15.44 / §2023:15.49 / §2023:15.81) ─────────────────────────────────────────────

    /// <summary>The largest argument whose factorial the <see cref="Int128"/> carrier holds: 33! is 8.68E+36, 34! is 2.95E+38.</summary>
    public const int ScaledFactorialArgument = 33;

    /// <summary>FACTORIAL (§2023:15.36.4) under native arithmetic for an argument the compiler knows is at most
    /// <see cref="ScaledFactorialArgument"/>: 0 ⇒ 1; n ⇒ n × (n−1)!. Any other argument takes <see cref="FactorialExact"/>
    /// (<c>IntrinsicCarrierFacts.ValueMayLeaveCarrier</c>), and a standard mode <see cref="FactorialDec"/>. A NEGATIVE
    /// argument violates §2023:15.36.3 AR1: EC-ARGUMENT-FUNCTION, the §2023:15.3 default 0 with checking disabled.</summary>
    [GeneratedCodeCallable]
    public static Int128 Factorial(Int128 n)
    {
        if (n < 0)                                           // EC-ARGUMENT-FUNCTION raise point / §2023:15.3 default 0
            return Exceptions.ExceptionState.ArgumentError($"FACTORIAL argument {n} violates {Exceptions.ExceptionState.EditionRule("§1989:A.2.14.3 AR1", "§2023:15.36.3 AR1")} (shall be an integer greater than or equal to zero)");
        if (n > ScaledFactorialArgument)
            throw new ArgumentOutOfRangeException(nameof(n), n, "the factorial has no Int128 form (FactorialExact)");
        Int128 r = 1;
        for (long i = 2; i <= n; i++) r *= i;
        return r;
    }

    /// <summary>⛔ FACTORIAL OF ANY ARGUMENT UNDER NATIVE ARITHMETIC: every digit of n! (§2023:15.36.4 RV1), as GnuCOBOL forms it, since
    /// §2023:15.36.3 AR1 admits every nonnegative integer. A value of 10^6145 or more is the size error condition of the published native
    /// range (docs/conformance DOC-A.1-179; §2023:14.7.5 5)), raised by the multiplication that passes it, so the loop ends there however
    /// large the argument.</summary>
    [GeneratedCodeCallable]
    public static CobolExact FactorialExact(Int128 n)
    {
        CobolExact r = CobolExact.From(Factorial(Int128.Min(n, ScaledFactorialArgument)), 0);
        for (Int128 i = ScaledFactorialArgument + 1; i <= n; i++) r = CobolExact.Mul(r, CobolExact.From(i, 0));
        return r;
    }

    /// <summary>SIGN (§2023:15.81.4, COBOL-2002+): −1 / 0 / +1 by the argument's algebraic sign (scale-independent —
    /// the unscaled carrier has the value's sign).</summary>
    [GeneratedCodeCallable]
    public static long SignOf(Int128 v) => v > 0 ? 1 : v < 0 ? -1 : 0;

    /// <summary>INTEGER (§2023:15.44.4): the greatest integer ≤ the argument (floor). <paramref name="v"/> is the
    /// unscaled value at <paramref name="scale"/> fraction digits; the result is a scale-0 integer.</summary>
    [GeneratedCodeCallable]
    public static Int128 Floor(Int128 v, int scale)
    {
        if (scale <= 0) return ExactMul(v, Pow10.AsWide(-scale), "INTEGER");   // already an integer (negative scale = P-trailing zeros); the ×10^k is a step on the carrier, so it escapes loud
        Int128 d = Pow10.AsWide(scale);
        Int128 q = v / d;
        return v < 0 && v % d != 0 ? q - 1 : q;
    }

    /// <summary>INTEGER-PART (§2023:15.49.4): the integer part of the argument (truncation toward zero), scale 0.</summary>
    [GeneratedCodeCallable]
    public static Int128 Truncate(Int128 v, int scale) => scale <= 0 ? ExactMul(v, Pow10.AsWide(-scale), "INTEGER-PART") : v / Pow10.AsWide(scale);

    /// <summary>ABS (§2023:15.7.4, COBOL-2002+): the absolute value, at the argument's own scale.</summary>
    /// <remarks>⛔ <see cref="Int128.MinValue"/> HAS NO REPRESENTABLE MAGNITUDE. A signed 16-byte binary
    /// item holds −2^127 (its container, DOC-A.1-208), <c>-v</c> on it wraps to itself, and the former
    /// <c>v &lt; 0 ? -v : v</c> returned a NEGATIVE "absolute value" that a signed receiver then stored as garbage. The
    /// result 2^127 is past the native intermediate data item (a scaled <see cref="Int128"/>, DOC-A.1-123), so it is
    /// the size error condition like every other step that leaves the carrier — §2023:14.7.5 rule 5 with the range CHECKED
    /// (DOC-A.1-179), the ONE <see cref="SizeEscape"/> every exact function shares — and never a wrap. (A UInt128
    /// result would hold it, but it changes this public entry's signature, an incompatible change of the runtime
    /// surface that raises the runtime major; the unsigned-wide ARGUMENT is handled by the renderer without a call,
    /// |U| being U.)</remarks>
    [GeneratedCodeCallable]
    public static Int128 AbsScaled(Int128 v) => v == Int128.MinValue ? SizeEscape("ABS") : v < 0 ? -v : v;

    /// <summary>SIGN (§2023:15.81.4) of an UNSIGNED-WIDE argument (a 16-byte unsigned COMP-5 item's full container, or a
    /// fold past <see cref="Int128.MaxValue"/>): never negative, so 0 or +1. A separate U-named entry (see
    /// <see cref="CobolNum.FormatDisplayU"/> for why the lanes are named, not overloaded) — narrowing the argument
    /// through <see cref="CobolNum.Widen"/> would raise a size error for a function whose result is −1, 0 or +1
    ///.</summary>
    [GeneratedCodeCallable]
    public static long SignOfU(UInt128 v) => v == 0 ? 0 : 1;

    /// <summary>INTEGER (§2023:15.44.4) and INTEGER-PART (§2023:15.49.4) of an UNSIGNED-WIDE argument at
    /// <paramref name="scale"/> fraction digits: floor and truncation agree on a non-negative value, so one body
    /// answers both. The result is a scale-0 integer in the unsigned-wide lane — an argument of 2^127 + 1 at scale 0
    /// IS its own integer part, which the Int128 body cannot hold. A negative scale (trailing P)
    /// multiplies, and a product past 2^128 is the §2023:14.7.5 rule 5 size error like every other exact step.</summary>
    [GeneratedCodeCallable]
    public static UInt128 IntegerPartU(UInt128 v, int scale)
    {
        if (scale > 0) return v / (UInt128)Pow10.AsWide(scale);
        try { return checked(v * (UInt128)Pow10.AsWide(-scale)); }
        catch (OverflowException) { throw SizeEscapeError("INTEGER-PART"); }
    }

    /// <summary>FRACTION-PART (§2023:15.42.4) of an UNSIGNED-WIDE argument: <c>argument − INTEGER-PART(argument)</c>,
    /// at the argument's own scale. The fraction is below 10^scale, so it always fits the Int128 carrier — the one
    /// unary exact function whose unsigned-wide result needs no wide lane.</summary>
    [GeneratedCodeCallable]
    public static Int128 FractionPartU(UInt128 v, int scale) => scale <= 0 ? 0 : (Int128)(v % (UInt128)Pow10.AsWide(scale));

    /// <summary>FRACTION-PART (§2023:15.42.4, COBOL-2002+): <c>argument − FUNCTION INTEGER-PART(argument)</c> — the
    /// fractional part with the argument's sign, at the argument's own scale.</summary>
    [GeneratedCodeCallable]
    public static Int128 FractionPart(Int128 v, int scale) => scale <= 0 ? 0 : v % Pow10.AsWide(scale);

    // ── MOD / REM (ISO §2023:15.64 / §2023:15.77) — over scale-ALIGNED unscaled values ──────────────────────────────────

    /// <summary>
    /// ⛔ THE §2023:15.64.3 AR2 ZERO-DIVISOR RULE — ONE RAISE SITE PER RULE, NOT ONE PER CARRIER.
    /// </summary>
    /// <remarks>
    /// MOD is implemented on two carriers — the exact <see cref="ModScaled"/> and the SDIDI <c>ModDec</c>; REM on those
    /// and binary64 (<c>RemReal</c>). MOD has no binary64 body: both its positions are §2023:15.3 type 6,
    /// so the renderer takes their integers before a lane is chosen. A MOD binary64 body would carry the rule twice, and
    /// a fix to one copy would miss the other: a binary64 body reading <c>b == 0 ? 0 : …</c> is a SECOND, INDEPENDENT
    /// zero-divisor guard that returns a finite 0.0 and never calls <see cref="Exceptions.ExceptionState.ArgumentError"/>,
    /// so the exception condition would not be mis-defaulted — it would never be SET. Neither screen the renderer relies on
    /// could see it either, because the result screen (<c>RealResult</c>, a domain row's only) tests only for NaN. Measured under
    /// <c>&gt;&gt;TURN EC-ARGUMENT-FUNCTION CHECKING ON</c>: <c>DISPLAY FUNCTION MOD(A ** 2, Z)</c> printed 0 and
    /// execution CONTINUED past a condition Table 13 (§2023:14.6.13.1.1) makes FATAL, while the very next statement —
    /// the same function through the exact body — correctly terminated the run unit.
    /// <para>The <c>long</c> return converts implicitly to both <see cref="Int128"/> and <see cref="double"/>, so
    /// every carrier's body can <c>return</c> this directly and the §2023:15.3 default, the message and the clause
    /// citation cannot drift apart again. <c>IntrinsicCarrierAgreementDriftTests</c> asserts the two carriers
    /// agree on it.</para>
    /// </remarks>
    internal static long ModZeroDivisor() =>
        Exceptions.ExceptionState.ArgumentError($"MOD with a zero divisor ({Exceptions.ExceptionState.EditionRule("§1989:A.2.28.3 AR2", "ISO §2023:15.64.3 AR2")})");

    /// <summary>The §2023:15.77.3 AR2 zero-divisor rule — one raise site for REM, whichever carrier evaluates it
    /// (see <see cref="ModZeroDivisor"/> for why this is not written per body).</summary>
    internal static long RemZeroDivisor() =>
        Exceptions.ExceptionState.ArgumentError($"REM with a zero divisor ({Exceptions.ExceptionState.EditionRule("§1989:A.2.37.3 AR2", "ISO §2023:15.77.3 AR2")})");

    /// <summary>MOD (§2023:15.64.4): <c>a − b × FUNCTION INTEGER(a / b)</c> — the floored modulus (the spec NOTE's sign
    /// table: −11 MOD 5 = 4, 11 MOD −5 = −4). Operands aligned to one scale, result at that scale (0 for the §2023:15.64.3
    /// integer arguments). A zero divisor violates rule 2 → <see cref="ModZeroDivisor"/>.</summary>
    [GeneratedCodeCallable]
    public static Int128 ModScaled(Int128 a, Int128 b)
    {
        if (b == 0) return ModZeroDivisor();                 // the ONE §2023:15.64.3 AR2 raise site (both carriers)
        Int128 q = a / b;                                    // truncating quotient of the ALIGNED values
        if (a % b != 0 && (a < 0) != (b < 0)) q -= 1;        // → floor (FUNCTION INTEGER of the true ratio)
        // §2023:15.64.3 AR1 makes both arguments INTEGERS, so on conforming source the common scale is 0, no alignment
        // happens and |b×q| ≤ |a| ≤ 10³¹ — the D1 boundary is unreachable. It IS reachable under --permissive,
        // whose coercion extension admits a scaled operand and so a nonzero common scale: the floor adjustment
        // then lets |b×q| reach |a|+|b|, and with two aligned near-carrier operands that product wraps. Loud, by
        // the same policy as every other exact-carrier step (see SizeEscape).
        try { return checked(a - b * q); }
        catch (OverflowException) { return SizeEscape("MOD"); }
    }

    /// <summary>REM (§2023:15.77.4): <c>a − b × FUNCTION INTEGER-PART(a / b)</c> — the truncated remainder (sign follows
    /// the dividend). Operands aligned to one scale, result at that scale. Zero divisor → <see cref="RemZeroDivisor"/>.</summary>
    [GeneratedCodeCallable]
    public static Int128 RemScaled(Int128 a, Int128 b) => b == 0
        ? RemZeroDivisor()                                   // the ONE §2023:15.77.3 AR2 raise site (both carriers)
        : a % b;   // C# % truncates toward zero — exactly INTEGER-PART

    // ── Variadic statistics over scale-ALIGNED unscaled values (ISO §2023:15.59–§2023:15.63, §2023:15.71–72, §2023:15.76, §2023:15.88) ──

    /// <summary>The greatest of scale-ALIGNED values: RANGE's and MIDRANGE's operand (§2023:15.76.4 RV1, §2023:15.62.4 RV1). FUNCTION MAX
    /// itself is a selection that compares each argument at its own scale (<see cref="MaxAt"/>).</summary>
    private static Int128 MaxScaled(ReadOnlySpan<Int128> xs) => xs[ExtremeIndex(new ValueOrder<Int128>(xs), true, "MAX")];

    /// <summary>The least of scale-ALIGNED values: RANGE's and MIDRANGE's operand. FUNCTION MIN itself is <see cref="MinAt"/>.</summary>
    private static Int128 MinScaled(ReadOnlySpan<Int128> xs) => xs[ExtremeIndex(new ValueOrder<Int128>(xs), false, "MIN")];

    /// <summary>SUM (§2023:15.88.4): Σ arguments, at the common scale, EXACT in Int128 or not at all. (MEAN's numerator is
    /// not this body's: MEAN is the SDIDI quotient in every mode - <see cref="MeanDec"/>.)</summary>
    /// <remarks>The accumulator is <c>checked</c> under ONE try for the whole loop (entering a try region is free;
    /// a per-iteration guard would not be). §2023:15.88.3 AR1 admits any class-numeric argument list, so the aligned
    /// values are bounded only by <see cref="NumericRenderer"/>'s PER-ARGUMENT escape — which says nothing about
    /// their SUM: three aligned 38-digit arguments exceed the carrier while each one passes. See
    /// <see cref="SizeEscape"/> for why a wrap is never the answer.</remarks>
    [GeneratedCodeCallable]
    public static Int128 SumScaled(params ReadOnlySpan<Int128> xs)
    {
        IntrinsicArguments.RequireArguments(xs.Length, "SUM");
        try
        {
            Int128 s = 0;
            foreach (var x in xs) s = checked(s + x);
            return s;
        }
        catch (OverflowException) { return SizeEscape("SUM"); }
    }

    /// <summary>RANGE (§2023:15.76.4 RV1): <c>FUNCTION MAX − FUNCTION MIN</c>, at the common scale. The SUBTRACTION is
    /// the escape: both operands are argument CONTENTS that individually passed the per-argument escape, and their
    /// difference is up to twice the larger — a positive maximum less a negative minimum wrapped to a NEGATIVE
    /// range, a value §2023:15.76.4 RV1 cannot produce.</summary>
    [GeneratedCodeCallable]
    public static Int128 RangeScaled(params ReadOnlySpan<Int128> xs)
    {
        IntrinsicArguments.RequireArguments(xs.Length, "RANGE");
        return ExactSub(MaxScaled(xs), MinScaled(xs), "RANGE");
    }

    /// <summary>
    /// ⛔ THE EXACT CARRIER'S ESCAPE BOUNDARY, WRITTEN ONCE, FOR THE WHOLE EXACT
    /// FAMILY.
    /// </summary>
    /// <remarks>
    /// MEDIAN and MIDRANGE return at scale common+1 so that their halving is EXACT (odd: ×10; even/midrange: ×5).
    /// That trick is correct in the middle of the range and is exactly where they break at the top of it: it
    /// spends a decimal digit of <see cref="Int128"/> headroom that MAX / MIN / SUM / RANGE do not spend, so these
    /// two wrap at ONE FIFTH the magnitude their siblings survive. MEASURED, with an <c>ON SIZE ERROR</c> phrase
    /// present and NOT taken: for <c>P PIC S9(29)V99 = 99999999999999999999999999999.98</c> and
    /// <c>Q PIC SV9(9) = 0.000000002</c>, MAX returned <c>…999.98</c> and MIN returned <c>0.00</c> — both exact —
    /// while MIDRANGE returned <c>15971763307906153653662539256.81</c> against a true value of
    /// <c>49999999999999999999999999999.99</c> that FITS the receiver, and the compiler's OWN hand-written
    /// §2023:15.62.4 EAE <c>(FUNCTION MAX(P Q) + FUNCTION MIN(P Q)) / 2</c> produced that correct value in the same run.
    /// <para><c>NUMERIC_DESIGN.md</c>'s substrate paragraph already fixes the policy and the code simply
    /// did not implement it: "the Int128 escape boundary is reached only when a single product … exceeds Int128
    /// (~38 digits) → EC-SIZE-OVERFLOW". A wrap is never a conforming answer — §2023:15.4.1 asks at worst for "an
    /// implementor-defined approximation", and a value 3.2× out with its top thirty digits wrong approximates
    /// nothing. <see cref="CobolSizeError"/> is the runtime's own carrier for that condition and lands on the
    /// statement's ON SIZE ERROR arm through the existing <c>ArithmeticEmitter</c> handler, leaving the receiver
    /// unchanged (§2023:14.7.5 rule 1 under the SIZE ERROR phrase).</para>
    /// <para>⛔ The GOVERNING clause is <b>§2023:14.7.5 rule 5</b>: "if native arithmetic is in effect and the
    /// implementor defines that the range of values allowed for the intermediate data item is to be checked, when
    /// an arithmetic operation on the intermediate data item would cause the new value to be outside of the
    /// allowed range". §2023:8.8.1.3 makes native arithmetic implementor-defined, D1 defines the intermediate as
    /// Int128 and declares its range CHECKED, and r5 then makes each step past it the size error condition
    /// exactly. The user-visible message does not cite "§2023:8.8.1.2 GR7" — a REAL clause answering a DIFFERENT question
    /// (arithmetic expressions are exempt from the composite-of-operands limit; every other citation of r7 in the
    /// tree uses it correctly for that). Citing it for the size error would be wrong.</para>
    /// <para>Left-to-right accumulation is normative (§2023:8.8.1.2 GR3), so a partial sum that escapes the carrier
    /// IS an r5 size error even when later terms would bring the total back inside — the modular cancellation the
    /// unchecked <c>s += x</c> would deliver for such a list is never the standard's answer, it is
    /// two's complement's.</para>
    /// <para>⛔ The policy covers every exact-carrier step, not MEDIAN/MIDRANGE only (a halving-only name such as <c>ScaleForHalving</c>,
    /// <c>AddForHalving</c>) would leave SUM's and RANGE's identical accumulators unguarded.
    /// The policy is the FILE's, not
    /// MEDIAN's, so the primitives are named for the OPERATION they guard and every arithmetic step on the
    /// exact carrier goes through one of them or an inline <c>checked</c> block —
    /// <c>ExactCarrierBoundaryDriftTests</c> holds that closed by REFLECTION over the whole entry-point set, so a
    /// new exact function is guarded or explicitly exempted before it can ship.</para>
    /// <para>Note this is deliberately per-site <c>checked</c> and NOT
    /// <c>&lt;CheckForOverflowUnderflow&gt;</c> on the project: the runtime's binary-field stores and truncation
    /// paths wrap MODULARLY on purpose (§2023:13.18.40, §2023:14.9.25.4 GR6), and a project-wide switch would turn every one
    /// of those conforming wraps into an exception.</para>
    /// </remarks>
    internal static Int128 SizeEscape(string fn) => throw SizeEscapeError(fn);

    /// <summary>The §2023:14.7.5 rule 5 condition itself, for the bodies whose carrier is not <see cref="Int128"/>
    /// (the unsigned-wide <see cref="IntegerPartU"/>) — the ONE message and EC name (see <see cref="SizeEscape"/>).</summary>
    private static CobolSizeError SizeEscapeError(string fn) =>
        CobolSizeError.Overflow($"FUNCTION {fn}: an arithmetic operation took the intermediate outside the Int128 carrier's range "
            + "(NUMERIC_DESIGN.md D1; ISO §2023:14.7.5 GR5)");

    /// <summary>The sum of two aligned unscaled operands at the exact carrier's boundary
    /// (see <see cref="SizeEscape"/>).</summary>
    internal static Int128 ExactAdd(Int128 a, Int128 b, string fn)
    {
        try { return checked(a + b); }
        catch (OverflowException) { return SizeEscape(fn); }
    }

    /// <summary>The difference of two aligned unscaled operands at the exact carrier's boundary
    /// (see <see cref="SizeEscape"/>).</summary>
    private static Int128 ExactSub(Int128 a, Int128 b, string fn)
    {
        try { return checked(a - b); }
        catch (OverflowException) { return SizeEscape(fn); }
    }

    /// <summary>The product of two unscaled operands at the exact carrier's boundary — the ×10 / ×5 that makes
    /// MEDIAN's and MIDRANGE's halving exact (see <see cref="SizeEscape"/>).</summary>
    internal static Int128 ExactMul(Int128 a, Int128 b, string fn)
    {
        try { return checked(a * b); }
        catch (OverflowException) { return SizeEscape(fn); }
    }

    /// <summary>MEDIAN (§2023:15.61.4): odd count ⇒ the middle of the sorted arguments (rule 1); even count ⇒ the mean
    /// of the two middles, <c>(b + c) / 2</c> (rule 2). Returned at scale common+1 — the ×10 makes the halving
    /// EXACT in both branches (odd: middle × 10; even: (b + c) × 5), so no rounding decision is buried here.
    /// The scale bump costs a decimal digit of carrier headroom, which is why both branches go through
    /// <see cref="ExactMul"/> rather than multiplying raw.</summary>
    [GeneratedCodeCallable]
    public static Int128 MedianScaled(params ReadOnlySpan<Int128> xs)
    {
        IntrinsicArguments.RequireArguments(xs.Length, "MEDIAN");
        var sorted = xs.ToArray();
        Array.Sort(sorted);
        int mid = sorted.Length / 2;
        return sorted.Length % 2 != 0
            ? ExactMul(sorted[mid], 10, "MEDIAN")
            : ExactMul(ExactAdd(sorted[mid - 1], sorted[mid], "MEDIAN"), 5, "MEDIAN");
    }

    /// <summary>MIDRANGE (§2023:15.62.4): <c>(MAX + MIN) / 2</c> — returned at scale common+1 ((max+min) × 5, exact),
    /// through <see cref="ExactMul"/> for the headroom reason documented there.</summary>
    [GeneratedCodeCallable]
    public static Int128 MidrangeScaled(params ReadOnlySpan<Int128> xs)
    {
        IntrinsicArguments.RequireArguments(xs.Length, "MIDRANGE");
        return ExactMul(ExactAdd(MaxScaled(xs), MinScaled(xs), "MIDRANGE"), 5, "MIDRANGE");
    }

    // ── MAX/MIN/ORD-MAX/ORD-MIN over all-alphanumeric/national arguments (category-polymorphic; §2023:15.59/§2023:15.63/§2023:15.71/§2023:15.72) ──
    // §2023:15.59.4 RV1 etc.: the greatest/least is determined by §2023:8.8.4.2 simple-condition rules — the alphanumeric PROGRAM
    // COLLATING SEQUENCE (§2023:8.8.4.2.7) or national PCS (§2023:8.8.4.2.9), WITH §2023:8.8.4.2.7 GR2 space-padding of unequal-length
    // operands. All realized by CobolString.Compare, NEVER string.CompareOrdinal (which ignores the PCS and does not
    // space-pad). Three collation variants funnel through the ONE selection rule (ExtremeIndex over a StringOrder): the
    // native sequence (the parameterless pad-compare body), a non-identity alphanumeric PCS (weights table — the emitter
    // passes __COLLATE first), and a non-native national PCS (the emitter passes __COLLATE_NAT first). (CA23.)

    /// <summary>MAX (§2023:15.59) — the greatest argument per the effective collating sequence; the value IS the selected string.</summary>
    [GeneratedCodeCallable]
    public static string MaxString(params ReadOnlySpan<string> xs) => xs[ExtremeIndex(new StringOrder(xs, null), true, "MAX")];
    [GeneratedCodeCallable]
    public static string MaxString(CobolCollation collation, params ReadOnlySpan<string> xs) => xs[ExtremeIndex(new StringOrder(xs, collation), true, "MAX")];

    /// <summary>MIN (§2023:15.63) — the least argument per the effective collating sequence.</summary>
    [GeneratedCodeCallable]
    public static string MinString(params ReadOnlySpan<string> xs) => xs[ExtremeIndex(new StringOrder(xs, null), false, "MIN")];
    [GeneratedCodeCallable]
    public static string MinString(CobolCollation collation, params ReadOnlySpan<string> xs) => xs[ExtremeIndex(new StringOrder(xs, collation), false, "MIN")];

    /// <summary>ORD-MAX (§2023:15.71) — 1-based position of the greatest; tie = first.</summary>
    [GeneratedCodeCallable]
    public static long OrdMaxString(params ReadOnlySpan<string> xs) => ExtremeIndex(new StringOrder(xs, null), true, "ORD-MAX") + 1;
    [GeneratedCodeCallable]
    public static long OrdMaxString(CobolCollation collation, params ReadOnlySpan<string> xs) => ExtremeIndex(new StringOrder(xs, collation), true, "ORD-MAX") + 1;

    /// <summary>ORD-MIN (§2023:15.72) — 1-based position of the least; tie = first.</summary>
    [GeneratedCodeCallable]
    public static long OrdMinString(params ReadOnlySpan<string> xs) => ExtremeIndex(new StringOrder(xs, null), false, "ORD-MIN") + 1;
    [GeneratedCodeCallable]
    public static long OrdMinString(CobolCollation collation, params ReadOnlySpan<string> xs) => ExtremeIndex(new StringOrder(xs, collation), false, "ORD-MIN") + 1;

    // ── NUMVAL / NUMVAL-C (ISO §2023:15.67 / §2023:15.68) ───────────────────────────────────────────────────────────────

    /// <summary>
    /// ⛔ THE NUMVAL-FAMILY DIGIT CAP — ONE RAISE SITE FOR THE VALUE-PRODUCING HALF.
    /// </summary>
    /// <remarks>
    /// §2023:15.67.3 AR3/r4 (NUMVAL), §2023:15.68.3 AR6/r7 (NUMVAL-C) and §2023:15.69.3 AR2/r3 (NUMVAL-F) all cap argument-1 at
    /// <b>31 digits under native arithmetic, 34 under standard-decimal</b> (35 standard-binary, unreachable —
    /// that mode is loudly refused). At COBOL-85 the cap of the first two is 18 (§1989:A.2.29.3 AR2, §1989:A.2.30.3 AR3). ⚠ NUMVAL-F counts the digits of the <b>significand</b>, not of the whole
    /// literal, which is why the check sits on each body's own count rather than on a shared scan.
    /// <para><b>THE THREE VALIDATORS ENFORCE IT AND THE THREE VALUE PRODUCERS MUST TOO</b> — the same
    /// validating-twin-fixed asymmetry as MOD's, three times over. Without the cap, at <c>--std 2023</c> under
    /// <c>&gt;&gt;TURN EC-ARGUMENT-FUNCTION CHECKING ON</c>, with a 34-digit argument:
    /// <c>TEST-NUMVAL</c> and <c>TEST-NUMVAL-C</c> both correctly report position 32, while <c>NUMVAL</c>,
    /// <c>NUMVAL-C</c> and <c>NUMVAL-F</c> each return an <c>Int128.MaxValue</c> SATURATION ARTIFACT
    /// (0141183460469231731687303715884) and <b>execution continues past all three</b> — a fatal exception
    /// condition never set, and a plausible-looking 31-digit number returned instead.</para>
    /// </remarks>
    internal static Int128 DigitCapExceeded(string fn, int digits, int cap, string clause) =>
        Exceptions.ExceptionState.ArgumentError(
            $"{fn}: argument-1 has more than {cap} digits ({digits} so far), the most it may have ({clause})");

    /// <summary>The §2023:15.67 reject projection of a non-conforming scan — ONE message per family, shared by the
    /// native (Int128) and standard-decimal (<see cref="NumvalDec"/>) value projections so the two arithmetic
    /// modes cannot drift apart on what they say about the same malformed argument. Returns the §2023:15.3
    /// implementor-defined default (0) with checking off.</summary>
    private static Int128 NumvalReject(NvParse p, string text, int digitCap) =>
        p.CapHit
            ? DigitCapExceeded("NUMVAL", digitCap + 1, digitCap, Exceptions.ExceptionState.EditionRule("§1989:A.2.29.3 AR2", "ISO §2023:15.67.3 AR3, AR4"))
            : Exceptions.ExceptionState.ArgumentError(
                $"NUMVAL argument-1 \"{text}\" does not conform to the {Exceptions.ExceptionState.EditionRule("§1989:A.2.29.3 AR1", "§2023:15.67.3")} formats (first character "
                + $"in error at position {p.ErrPos}{Exceptions.ExceptionState.EditionRule("", "; §2023:15.93 TEST-NUMVAL reports the same position")})");

    // ── The SDIDI projections of the same scans ────────────────
    // §2023:15.4.1: under a standard arithmetic mode "the returned value for numeric and integer functions is
    // contained in a temporary standard data item in the intermediate form defined for the arithmetic mode in
    // effect" — the SDIDI (§2023:8.8.1.5.2, 34 digits). §2023:15.67.4 RV1 / §2023:15.68.4 RV1 fix that value with no latitude
    // ("the numeric value represented by argument-1"), and §2023:15.69.4 RV3 says it outright for NUMVAL-F ("If
    // standard-decimal arithmetic is in effect, the returned value is the numeric value represented by
    // argument-1" — where r2 grants native arithmetic only an approximation, which the implementor resolves to the
    // same exact value). So the value is the scan's (sign, unscaled, frac[, exp]) lifted to
    // CobolDec EXACTLY at the parsed scale in EVERY mode — no working scale, no receiver, no ≥6/≥9 floor. The NATIVE Int128 projection at
    // the item-92 working scale is not used: a receiver-less DISPLAY of NUMVAL("1.2345678") would print 1.234567, and a 34-digit
    // argument (legal under the r4 cap) would rescale past the Int128 carrier and render a SATURATION artifact
    // (170141183460469231731687303715884.105727) as if it were the value. The digit cap keeps the significand
    // ≤34 digits, which Int128 carries exactly, so the lift itself never rounds; NUMVAL-F's E-exponent can reach
    // past decimal128's range and passes through the ONE §2023:8.8.1.5.2 GR2 range check (CobolDec.FromParsed).
    //
    // ⛔ THE WHOLE FAMILY REACHES HERE UNDER **NATIVE** ARITHMETIC TOO. §2023:15.4.1's closing
    // sentence withdraws the implementor latitude "unless otherwise specified in the function definition", and
    // §2023:15.67.4 RV1 / §2023:15.68.4 RV1 specify it — with no arithmetic-mode qualification — so the native value of NUMVAL
    // and NUMVAL-C is the parsed value exactly, and only the REPRESENTATION is the implementor's. NUMVAL-F is the
    // one whose definition leaves the native value an approximation (§2023:15.69.4 RV2, which is why r3 states the
    // standard-decimal value separately); the implementor's determination is the SAME exact value, because every
    // other approximation made the value depend on the receiver (an Int128 truncation at a receiver-capped working
    // scale for a fixed-point receiver, a binary64 for the rest) and rounded a fixed-point receiver's value twice.
    //
    // ⛔ ONE digitCap CONVENTION FOR THE WHOLE FAMILY: the omitted default is the NATIVE cap 31 (§2023:15.67.3 AR3), and
    // the emitter NAMES the cap exactly when the mode's cap differs (IntrinsicRenderer.DigitCapFlag, keyed on
    // ArithmeticModes.NumvalDigitCap and the edition, against its DefaultDigitCap = 31). These four bodies default to 31, as
    // every Int128 body and every TEST- validator do;
    // a default of 34 would admit 34 digits silently under native arithmetic.

    /// <summary>NUMVAL's §2023:15.67.4 RV1 value as an SDIDI, exact at the parsed scale — the projection EVERY
    /// arithmetic mode uses (see the family comment above). Same <see cref="NvScan"/>, same reject projection as
    /// the TEST- validator, so the value can never accept what the validator rejects.</summary>
    /// <param name="text">Argument-1.</param>
    /// <param name="commaMode">DECIMAL-POINT IS COMMA.</param>
    /// <param name="digitCap">The mode's digit cap.</param>
    /// <param name="spacesBeforeFirstDigitIgnored">The edition's embedded-space rule (<see cref="NvScan"/>): from 2014.</param>
    [GeneratedCodeCallable]
    public static CobolDec NumvalDec(string text, bool commaMode = false, int digitCap = 31, bool spacesBeforeFirstDigitIgnored = true)
    {
        NvParse p = NvScan(text, commaMode, "", false, digitCap, allowGroup: false, spacesBeforeFirstDigitIgnored: spacesBeforeFirstDigitIgnored);
        if (p.ErrPos != 0) return CobolDec.From(NumvalReject(p, text, digitCap), 0);
        return CobolDec.From(p.Neg ? -p.Unscaled : p.Unscaled, p.Frac);
    }

    /// <summary>NUMVAL-C's §2023:15.68.4 RV1 value as an SDIDI, exact at the parsed scale — the projection EVERY
    /// arithmetic mode uses; the currency and grouping rules are the one scan's. <paramref name="contentUnrestricted"/> is
    /// the COBOL-85 rule (<c>DialectBehavior.NumvalCCurrencyContentRules</c> inactive): the 1989 module
    /// puts no rule on argument-2's characters (§1989:A.2.30.3 AR1, AR4), so §2023:15.68.3 AR2's content screen is not
    /// applied and the scan looks for the currency string as written.</summary>
    [GeneratedCodeCallable]
    public static CobolDec NumvalCDec(string text, string currency, bool commaMode = false, bool anycase = false,
                                      int digitCap = 31, LocaleFacts? classification = null, bool contentUnrestricted = false)
    {
        if (!contentUnrestricted && CurrencyStringViolatesContentRules(currency))
            return CobolDec.From(NumvalCInvalidCurrency(currency), 0);
        NvParse p = NvScan(text, commaMode, currency, anycase, digitCap, allowGroup: true, classification);
        if (p.ErrPos != 0) return CobolDec.From(NumvalCReject(p, text, digitCap), 0);
        return CobolDec.From(p.Neg ? -p.Unscaled : p.Unscaled, p.Frac);
    }

    /// <summary>NUMVAL-F's value in EVERY arithmetic mode (§2023:15.69.4 RV3's exact value as an SDIDI; native and
    /// standard-binary arithmetic are granted "an approximation" by r2, which the implementor resolves to the same value so
    /// the function has one value in every channel):
    /// significand × 10^(exponent − fraction digits), through the §2023:8.8.1.5.2 GR2 range check (a 4-digit
    /// E-exponent can exceed decimal128's ±6144 adjusted exponent — EC-SIZE-OVERFLOW / UNDERFLOW, the same
    /// disposition every SDIDI operation result gets). <paramref name="mode"/> is the INTERMEDIATE ROUNDING
    /// mode (§2023:11.9.11) the range check's subnormal re-round uses. <paramref name="exponentDigits"/> and
    /// <paramref name="embeddedSpacesIgnored"/> are the edition's argument rules (<see cref="NvfScan"/>).</summary>
    [GeneratedCodeCallable]
    public static CobolDec NumvalFDec(CobolRounding mode, string text, bool commaMode = false, int digitCap = 31, int exponentDigits = 4,
                                      bool embeddedSpacesIgnored = true)
    {
        NvfParse p = NvfScan(text, commaMode, digitCap, exponentDigits, embeddedSpacesIgnored, capacityExponent: null);
        if (p.ErrPos != 0) return CobolDec.From(NumvalFReject(p, text, digitCap), 0);
        return CobolDec.FromParsed(p.Neg ? -p.Unscaled : p.Unscaled, p.Exp - p.Frac, mode);
    }

    /// <summary>NUMVAL-F's value converted ONCE into a BINARY32 receiver of an ACCEPT device transfer (ISO §2023:14.6.8.3 GR2: "in a manner
    /// consistent with the specifications of ISO/IEC 60559:2020" — one correctly rounded conversion):
    /// <see cref="CobolFloat.ScaledToSingle"/> of the scan's exact (significand, scale). Narrowing
    /// <see cref="NumvalFDouble"/> would round twice — a text a hair above a binary32 midpoint lands ON that
    /// midpoint in binary64 and the cast then ties to even. The result is returned as the binary64 that holds the
    /// binary32 EXACTLY, so the caller's <c>(float)</c> cast is exact (the <see cref="FloatResultant"/>
    /// convention). Same scan and reject projection as <see cref="NumvalFDouble"/>; <paramref name="exponentDigits"/> and
    /// <paramref name="embeddedSpacesIgnored"/> are the edition's argument rules (<see cref="NvfScan"/>).</summary>
    [CorrectlyRounded]
    public static double NumvalFSingle(string text, bool commaMode = false, int digitCap = 31, int exponentDigits = 4,
                                       bool embeddedSpacesIgnored = true)
    {
        NvfParse p = NvfScan(text, commaMode, digitCap, exponentDigits, embeddedSpacesIgnored, capacityExponent: null);
        if (p.ErrPos != 0) return (double)NumvalFReject(p, text, digitCap);
        // The scan accumulates a NON-NEGATIVE magnitude below 10^digitCap (the cap is tested BEFORE each digit and
        // is at most 34), so negating it is total: Int128.MinValue is unreachable here;
        // CobolIntrinsicsMinValueTests pins the largest admitted significand.
        return CobolFloat.ScaledToSingle(p.Neg ? -p.Unscaled : p.Unscaled, p.Frac - p.Exp);
    }

    /// <summary>NUMVAL-F's value as the ONE correctly rounded binary64 of the scan's exact (significand, scale): the text
    /// of an ACCEPT device transfer into a binary64 receiver (<see cref="IO.AcceptSource.DeviceFloat"/>), where the record
    /// IS the NUMVAL-F argument format and no function-reference lands it. ⛔ THE FUNCTION REFERENCE DOES NOT USE IT:
    /// <c>FUNCTION NUMVAL-F</c> returns <see cref="NumvalFDec"/>'s exact value in every channel, and a
    /// COMP-2 receiver converts that exact value once, so the binary64 here and the one the receiver stores are the
    /// same number. The conversion is <see cref="CobolFloat.ScaledToDouble"/>, the ONE correctly rounded scaled→binary64
    /// conversion (as <see cref="NumvalFSingle"/> is <see cref="CobolFloat.ScaledToSingle"/>) — never a
    /// multiply chain of two roundings; a magnitude past binary64 is ±Infinity. Same scan, same reject projection as the
    /// twins; <paramref name="exponentDigits"/> and <paramref name="embeddedSpacesIgnored"/> are the edition's argument rules
    /// (<see cref="NvfScan"/>).</summary>
    [CorrectlyRounded]
    public static double NumvalFDouble(string text, bool commaMode = false, int digitCap = 31, int exponentDigits = 4,
                                       bool embeddedSpacesIgnored = true)
    {
        NvfParse p = NvfScan(text, commaMode, digitCap, exponentDigits, embeddedSpacesIgnored, capacityExponent: null);
        if (p.ErrPos != 0) return (double)NumvalFReject(p, text, digitCap);
        // A non-negative magnitude below 10^digitCap, so the negation is total (see NumvalFSingle).
        return CobolFloat.ScaledToDouble(p.Neg ? -p.Unscaled : p.Unscaled, p.Frac - p.Exp);
    }

    /// <summary>The §2023:15.69 reject projection — shared by <see cref="NumvalFSingle"/>, <see cref="NumvalFDouble"/> and
    /// <see cref="NumvalFDec"/> (see <see cref="NumvalReject"/>).</summary>
    private static Int128 NumvalFReject(NvfParse p, string text, int digitCap) =>
        p.CapHit
            ? DigitCapExceeded("NUMVAL-F", digitCap + 1, digitCap, "ISO §2023:15.69.3 AR2, AR3")
            : Exceptions.ExceptionState.ArgumentError(
                $"NUMVAL-F argument-1 \"{text}\" does not conform to the §2023:15.69.3 format (first character "
                + $"in error at position {p.ErrPos}; §2023:15.95 TEST-NUMVAL-F reports the same position)");

    /// <summary>TEST-NUMVAL-F (§2023:15.95, COBOL-2014+): 0 if the string conforms to the NUMVAL-F format; else the
    /// 1-based position of the first character in error (an embedded space inside the significand ⇒ the first
    /// non-space after it, r b.1; a significand longer than the cap ⇒ the cap+1-th significand digit, r b.2;
    /// a standard-decimal magnitude past the SDIDI's ±6144 range ⇒ the exponent's first digit, r b.6);
    /// else (all spaces, empty, or a valid-but-incomplete string like <c>" +."</c>) LENGTH+1
    /// (r c). A projection of the ONE <see cref="NvfScan"/> the NUMVAL-F value path also rides.</summary>
    /// <param name="digitCap">The §2023:15.95.4 RV1b sub-note cap — 31 native, 34 standard-decimal; the emitter's
    /// <c>DigitCapFlag</c>, exactly as TEST-NUMVAL/TEST-NUMVAL-C already receive it (a hardcoded 31 would not
    /// follow the mode's cap).</param>
    /// <param name="exponentDigits">The edition's exponent width: 3 at 2002, 4 from 2014 (<see cref="NvfScan"/>).</param>
    /// <param name="embeddedSpacesIgnored">Whether §2014:15.64.2 AR5 ignores an embedded space outside the significand's digits
    /// (inside the exponent's digits, or after a lone decimal point before the first digit): from 2014, not at 2002, whose
    /// figure alone admits spaces (<see cref="NvfScan"/>).</param>
    /// <param name="capacityExponent">The largest adjusted exponent the mode's standard intermediate data item admits for the
    /// r1b.6 leg, or null where the edition and mode state no such leg (the emitter's <c>ArithmeticModes.NumvalFCapacityExponent</c>).</param>
    [GeneratedCodeCallable]
    public static long TestNumvalF(string text, bool commaMode = false, int digitCap = 31, int exponentDigits = 4,
                                   bool embeddedSpacesIgnored = true, int? capacityExponent = null)
    {
        // §2023:15.95.4 RV1b.6: a conforming scan can still carry the capacity
        // flag — TEST-NUMVAL-F reports it; the value twins do not (their own range check disposes).
        NvfParse p = NvfScan(text, commaMode, digitCap, exponentDigits, embeddedSpacesIgnored, capacityExponent);
        return p.ErrPos != 0 ? p.ErrPos : p.CapPos;
    }

    /// <summary>The §2023:15.68.3 AR2 runtime reject of an invalid argument-2 of <see cref="NumvalCDec"/> (TEST-NUMVAL-C
    /// carries its own r1c LENGTH+1 leg beside its own raise).</summary>
    private static Int128 NumvalCInvalidCurrency(string currency) =>
        Exceptions.ExceptionState.ArgumentError(
            $"NUMVAL-C argument-2 \"{currency}\" shall contain at least one non-space character and none "
            + "of the digits 0-9, the characters '*' '+' '-' ',' '.', or the letter pair CR/DB in any "
            + "case (§2023:15.68.3 AR2)");

    /// <summary>The §2023:15.68 reject projection of <see cref="NumvalCDec"/> (see <see cref="NumvalReject"/>).</summary>
    private static Int128 NumvalCReject(NvParse p, string text, int digitCap) =>
        p.CapHit
            ? DigitCapExceeded("NUMVAL-C", digitCap + 1, digitCap, Exceptions.ExceptionState.EditionRule("§1989:A.2.30.3 AR3", "ISO §2023:15.68.3 AR6, AR7"))
            : Exceptions.ExceptionState.ArgumentError(
                $"NUMVAL-C argument-1 \"{text}\" does not conform to either {Exceptions.ExceptionState.EditionRule("§1989:A.2.30.3 AR1", "§2023:15.68.3 AR4a")} format "
                + $"(first character in error at position {p.ErrPos}{Exceptions.ExceptionState.EditionRule("", "; §2023:15.94 TEST-NUMVAL-C reports the same position")})");

    /// <summary>§2023:15.68.3 AR2's content bans on the currency string (after the rule's own edge-space trim):
    /// empty/all-space, any digit 0-9, any of <c>* + - , .</c> (the characters are named outright — the
    /// comma/period ban does not flex with DECIMAL-POINT IS COMMA), or a CR/DB letter pair in any case.
    /// ⛔ THE ONE COPY OF THE RULE: the binder asks it of a LITERAL argument-2 at compile time
    /// (<c>IntrinsicBinder.BindNumvalCFamily</c>, COBOL1627) and NUMVAL-C and TEST-NUMVAL-C of a data item's content at run time
    /// (§2023:15.94.3 AR1 mirrors the argument rules), each only where the edition has the rule (from 2002,
    /// <c>DialectBehavior.NumvalCCurrencyContentRules</c>; TEST-NUMVAL-C is itself a 2002 function).</summary>
    public static bool CurrencyStringViolatesContentRules(string currency)
    {
        string cur = currency.Trim();
        return cur.Length == 0
            || cur.Any(c => char.IsAsciiDigit(c) || c is '*' or '+' or '-' or ',' or '.')
            || cur.Contains("CR", StringComparison.OrdinalIgnoreCase)   // not a COBOL word: a currency-string character test on data
            || cur.Contains("DB", StringComparison.OrdinalIgnoreCase);   // not a COBOL word: a currency-string character test on data
    }

    // ── The §2023:15.93/§2023:15.94 TEST validators — position-reporting scanners beside their value parsers ────────────

    /// <summary>TEST-NUMVAL (§2023:15.93.4): 0 when argument-1 conforms to the §2023:15.67.3 NUMVAL formats (r1a); else
    /// the 1-based ordinal position of the first character in error (r1b — an embedded space after the first
    /// digit reports the first NON-space character following it, sub-note 1: <c>"0 1"</c> → 3; the
    /// <paramref name="digitCap"/>+1-th digit reports its own position, sub-notes 2/4 — 31 native, 34
    /// standard-decimal and 2002's STANDARD [sub-note 3's standard-binary 35 is in
    /// <c>ArithmeticModes.NumvalDigitCap</c> and unreachable: the mode is declined at bind, kb/Work PB198]);
    /// else — no specific character in error: zero-length, only spaces, or valid-but-incomplete like
    /// <c>" +."</c> — LENGTH+1 (r1c). A pure projection of the ONE <see cref="NvScan"/> the NUMVAL value path also rides
    /// — positions are ordinal in the ORIGINAL string, which is exactly why the scan never
    /// pre-normalizes.</summary>
    [GeneratedCodeCallable]
    public static long TestNumval(string text, bool commaMode = false, int digitCap = 31, bool spacesBeforeFirstDigitIgnored = true) =>
        NvScan(text, commaMode, "", false, digitCap, allowGroup: false, spacesBeforeFirstDigitIgnored: spacesBeforeFirstDigitIgnored).ErrPos;

    /// <summary>TEST-NUMVAL-C (§2023:15.94.4): the §2023:15.93.4-shaped verdict over the §2023:15.68.3 NUMVAL-C formats —
    /// <c>[sp] [sign] [sp] [currency] [sp] digits[,digits]… [dec [digits]] [sp]</c> (format A, sign BEFORE the
    /// currency) or <c>[sp] [currency] [sp] digits… [sp] [sign|CR|DB] [sp]</c> (format B, trailing sign). The
    /// currency (argument-2, or the binder-injected compilation-unit currency, §2023:15.68.3 AR3) matches character
    /// for character (r4a) — case-folded under ANYCASE (r4f); it appears at most once, BEFORE the digits (no
    /// trailing-currency or currency-then-sign form). Grouping separators are ARBITRARY-length digit groups
    /// (r4a's <c>digit [, digit]…</c> — no 3-digit constraint; <c>"1,23,4.5"</c> conforms) and are illegal
    /// after the decimal separator; DECIMAL-POINT IS COMMA SWAPS the two roles (r4d). Verdicts: 0 (r1a) /
    /// first-error position (r1b, same sub-notes as TEST-NUMVAL) / LENGTH+1 (r1c). <paramref name="contentUnrestricted"/> is the
    /// COBOL-2002 rule (<c>DialectBehavior.TestNumvalCImportsNumvalCArgumentRules</c> inactive): §2002:15.76.2 AR2 asks
    /// argument-2 only the class of argument-1, so the content screen is not applied and the scan looks for the currency string as written.</summary>
    [GeneratedCodeCallable]
    public static long TestNumvalC(string text, string currency, bool commaMode = false, bool anycase = false,
        int digitCap = 31, LocaleFacts? classification = null, bool contentUnrestricted = false)
    {
        // §2023:15.68.3 AR2 via §2023:15.94.3 AR1 — an invalid runtime currency raises EC-ARGUMENT-FUNCTION; the
        // checking-off verdict is the r1c "no specific character in error" LENGTH+1 leg (no character OF
        // ARGUMENT-1 is in error — the argument-2 is — and 0 would falsely certify conformance).
        if (!contentUnrestricted && CurrencyStringViolatesContentRules(currency))
        {
            Exceptions.ExceptionState.ArgumentError(
                $"TEST-NUMVAL-C argument-2 \"{currency}\" shall contain at least one non-space character and "
                + "none of the digits 0-9, the characters '*' '+' '-' ',' '.', or the letter pair CR/DB in "
                + "any case (§2023:15.68.3 AR2 via §2023:15.94.3 AR1)");
            return text.Length + 1;
        }
        return NvScan(text, commaMode, currency, anycase, digitCap, allowGroup: true, classification).ErrPos;
    }

    // ── The ONE positional format scan per family ─────────────────────────────────────────────
    // §2023:15.67.3 (NUMVAL) and §2023:15.68.3 AR4a (NUMVAL-C) share one grammar shape — [sp] [sign] [sp] [currency] [sp]
    // digit-groups [dec [digits]] [sp] [trailing sign|CR|DB] [sp] — differing only in whether a currency and
    // grouping separators are admitted. §2023:15.69.3 (NUMVAL-F) is the E-form. Each scan VALIDATES positionally
    // (the §2023:15.93/94/95 error-position contract, r1b/r1c) and ACCUMULATES the value in the same pass, so the
    // TEST- twins and the value functions are projections of ONE parse and can never disagree about what
    // conforms — the structural end of the remove-then-scan shape (Trim/Replace pre-normalization) whose
    // measured costs were a TAB-led argument valuing clean, "-12-" valuing positive, an embedded significand
    // space valuing clean, and a conforming "R123.45CR" valuing 0 because the currency Replace consumed the R
    // of CR. The digit cap is tested BEFORE accumulating, so the cap+1-th digit reports its own position
    // (§2023:15.93.4 RV1b sub-notes 2/4) and the accumulator can never saturate into a plausible value.

    /// <summary>One scan's result: <c>ErrPos</c> 0 = conforming (the TEST- verdict), else the 1-based first
    /// error position (LENGTH+1 for the no-specific-character legs); <c>CapHit</c> distinguishes the digit-cap
    /// error so value projections raise the dedicated §2023:15.67.3 AR3/r4-family message; the value fields are
    /// meaningful only when <c>ErrPos</c> is 0.</summary>
    private readonly record struct NvParse(long ErrPos, bool CapHit, bool Neg, Int128 Unscaled, int Frac);

    /// <param name="spacesBeforeFirstDigitIgnored">NUMVAL's §2014:15.62.2 AR2 (§2023:15.67.3 AR2): "Embedded spaces in argument-1
    /// are ignored only if they appear before the first digit" - from 2014, for NUMVAL alone (NUMVAL-C has no such rule,
    /// §2023:15.68.3 AR4e). The figure already admits every space before the first digit but one after a lone decimal
    /// point, so that space is the one this decides: ignored from 2014 (" . 5" conforms), the first character in error at
    /// 85 and 2002, whose figure alone admits spaces (§1989:A.2.29.3 AR1, §2002:15.54.2 AR1; " . 5" → 3).</param>
    private static NvParse NvScan(string text, bool commaMode, string currency, bool anycase,
        int digitCap, bool allowGroup, LocaleFacts? classification = null, bool spacesBeforeFirstDigitIgnored = false)
    {
        // The figure brackets the currency (§2023:15.68.3 AR4a), so the content is read with it and, when that reading fails,
        // without it. The first character in error (§2023:15.94.4 RV1b) is the first one no conforming content could have there:
        // the further of the two readings.
        NvParse with = NvScanAs(text, commaMode, currency, anycase, digitCap, allowGroup, classification, spacesBeforeFirstDigitIgnored);
        if (with.ErrPos == 0 || currency.Length == 0) return with;
        NvParse without = NvScanAs(text, commaMode, "", false, digitCap, allowGroup, null, spacesBeforeFirstDigitIgnored);
        return without.ErrPos == 0 || without.ErrPos > with.ErrPos ? without : with;
    }

    /// <summary>One reading of the content for <see cref="NvScan"/>: with the currency string where the text has it, or, given an
    /// empty <paramref name="currency"/>, without one.</summary>
    private static NvParse NvScanAs(string text, bool commaMode, string currency, bool anycase,
        int digitCap, bool allowGroup, LocaleFacts? classification, bool spacesBeforeFirstDigitIgnored)
    {
        char dec = commaMode ? ',' : '.';
        char group = commaMode ? '.' : ',';
        string cur = currency.Trim();                                 // r2 — argument-2's edge spaces are ignored
        // §2023:15.68.3 AR4f: ANYCASE matches the currency "as if all uppercase letters in argument-1 and in the currency
        // string were replaced by their corresponding lowercase letters as specified in the rules for the LOWER-CASE
        // function without the LOCALE argument" - the ONE fold (CobolLocale.FoldLower, the module's CHARACTER
        // CLASSIFICATION per §2023:15.57.4 RV3 when it has one), applied to the comparison images only: it is
        // length-preserving, so every error position stays ordinal in the ORIGINAL text (the
        // UPPERCASE fold of OrdinalIgnoreCase would disagree with FIND-STRING and SUBSTITUTE).
        string matchText = anycase ? CobolLocale.FoldLower(text, classification) : text;
        string matchCur = anycase ? CobolLocale.FoldLower(cur, classification) : cur;
        int n = text.Length, i = 0, digits = 0, frac = -1;
        Int128 unscaled = 0;
        bool anyDigit = false, sawDot = false, leadSign = false, neg = false, pendingGroup = false;
        while (i < n && text[i] == ' ') i++;                          // leading space-string (§2023:15.67.3 AR2 — SPACE only)
        if (i < n && text[i] is '+' or '-') { leadSign = true; neg = text[i] == '-'; i++; }   // format-A sign, BEFORE the currency
        while (i < n && text[i] == ' ') i++;
        // The at-most-once currency, at its r4a position: "matching character for character the currency string", so of a partly
        // matching string the characters that match conform, and the one that does not is the first in error ("EUX 5" with EUR → 3,
        // as "12CX" → 4 below); text that ends inside it is valid but incomplete (r1c, LENGTH+1).
        int matched = matchText.AsSpan(i).CommonPrefixLength(matchCur);
        i += matched;
        if (matched > 0 && matched < cur.Length) return new(i + 1, false, false, 0, 0);
        while (i < n && text[i] == ' ') i++;                          // spaces after the currency / before the first digit
        for (; i < n; i++)                                            // digit groups + one decimal separator
        {
            char c = text[i];
            if (char.IsAsciiDigit(c))
            {
                anyDigit = true;
                pendingGroup = false;                                 // r4a: a grouping separator is ", digit" - a digit clears it
                if (++digits > digitCap) return new(i + 1, true, false, 0, 0);   // r1b sub-notes 2/4
                unscaled = unscaled * 10 + (c - '0');
                if (frac >= 0) frac++;
                continue;
            }
            // §2023:15.68.3 AR4a: a grouping separator is `digit [ , digit ] ...` - admitted only as ", digit", never
            // doubled and never ahead of the decimal separator, a space, a sign or the end of the text.
            // Grouping only BEFORE the decimal separator (§2023:15.68.4 RV2).
            if (allowGroup && c == group && !sawDot && anyDigit && !pendingGroup) { pendingGroup = true; continue; }
            if (pendingGroup) break;
            if (c == dec && !sawDot) { sawDot = true; frac = 0; continue; }
            if (c == ' ' && sawDot && !anyDigit && spacesBeforeFirstDigitIgnored) continue;
            break;
        }
        // A grouping separator no digit followed: the character that is not a digit is the first one in error
        // (§2023:15.94.4 RV1b); text that ends right after the separator is valid-but-incomplete (r1c, LENGTH+1).
        if (pendingGroup) return new(i < n ? i + 1 : n + 1, false, false, 0, 0);
        // No digit anywhere: a scan that BROKE on a real character reports that character (r1b — e.g. a
        // misplaced sign); a scan that ran off the end with only valid-but-incomplete content (" +.",
        // all-spaces, zero-length) is the r1c LENGTH+1 leg.
        if (!anyDigit) return new(i < n ? i + 1 : n + 1, false, false, 0, 0);
        while (i < n && text[i] == ' ') i++;                          // spaces before a trailing sign
        if (i < n)
        {
            char c = text[i];
            // Format-B trailing sign / CR / DB (any case, §2023:15.67.3 AR1) — only when no leading sign was taken
            // (the two formats are ALTERNATIVES, so a second sign is an ERROR POSITION, never a toggle).
            // §2023:15.67.4 RV2's "contains CR, DB, or the minus sign, the returned value is negative" holds by construction: the one
            // sign the format admits decides.
            if (!leadSign && c is '+' or '-') { neg = c == '-'; i++; }
            else if (!leadSign && i + 1 < n
                     && ((c is 'C' or 'c' && text[i + 1] is 'R' or 'r')
                         || (c is 'D' or 'd' && text[i + 1] is 'B' or 'b'))) { neg = true; i += 2; }
            // A C or D that opens the CR / DB pair but is not completed (only when no leading sign was taken: with
            // one, CR/DB is not admitted at all and the C or D itself is the character in error): the C or D is a
            // valid prefix, so the first character in error is the one that fails to complete it (§2023:15.93.4 RV1b) -
            // "12CX" → 4, "1 D B" → 4), and when the text ends right after it the argument is valid but incomplete
            // (§2023:15.93.4 RV1c, NOTE: LENGTH+1 - "4.5 D" → 6).
            else if (!leadSign && c is 'C' or 'c' or 'D' or 'd') return new(i + 1 < n ? i + 2 : n + 1, false, false, 0, 0);
            else return new(i + 1, false, false, 0, 0);               // r1b — first char in error ("0 1" → 3)
        }
        while (i < n && text[i] == ' ') i++;                          // trailing space-string
        if (i != n) return new(i + 1, false, false, 0, 0);
        return new(0, false, neg, unscaled, frac < 0 ? 0 : frac);
    }

    /// <summary>The §2023:15.69.3 E-form scan (see the family comment above): mantissa sign · significand with one
    /// decimal separator · optional <c>E{+|-}n(1..4)</c>. Spaces are legal leading, trailing, between sign and
    /// first digit, and around the exponent parts. A space may not split the significand (§2023:15.69.3 AR5's
    /// except-clause; §2023:15.95.4 RV1b 1 reports the first non-space character following it); from 2014 a space
    /// inside the exponent's <c>n</c> is ignored (AR5), at 2002 it ends <c>n</c> (the exponent loop below).</summary>
    /// <param name="CapPos">§2023:15.95.4 RV1b sub-note 6: when the scan CONFORMS but the magnitude
    /// exceeds the standard intermediate data item's capacity for the mode in effect (the scan's
    /// <c>capacityExponent</c>: the SDIDI's 6144 adjusted exponent under standard-decimal, §2023:8.8.1.5.2 NOTE 2; 999 under
    /// standard arithmetic from 2014, §2014:8.8.1.3.1.1), the 1-based position of the FIRST DIGIT of the exponent; else 0. A separate field, not an <c>ErrPos</c>, because the
    /// twins project it differently: TEST-NUMVAL-F reports it (r1b.6), while NUMVAL-F's ARGUMENT rules
    /// (§2023:15.69.3) say nothing about magnitude — there the value path's own §2023:8.8.1.5.2 range check disposes
    /// (EC-SIZE-OVERFLOW), so the scan must NOT reject. Native arithmetic has no r1b.6 leg — the rule names only the
    /// standard modes — nor has 2002 (§2002:15.77.3 RV1 states none).</param>
    private readonly record struct NvfParse(long ErrPos, bool CapHit, bool Neg, Int128 Unscaled, int Frac, int Exp,
        long CapPos = 0);

    /// <summary>The ONE NUMVAL-F scan. <paramref name="exponentDigits"/> is the width of the exponent's <c>n</c>: "n is one, two,
    /// or three digits representing the exponent" at 2002 (§2002:15.56.2 AR1), "one, two, three, or four digits" from 2014
    /// (§2014:15.64.2 AR1), the digit past it the character in error (§2002:15.77.3 RV1 NOTE 2, the 4th; §2014:15.88.3 RV1 NOTE 5,
    /// the fifth). <paramref name="embeddedSpacesIgnored"/> is §2014:15.64.2 AR5 ("Embedded spaces in argument-1 are ignored
    /// except between the first numeric digit and the last digit that precedes a letter 'E'"), false at 2002, whose figure
    /// alone admits spaces. <paramref name="capacityExponent"/> is the largest adjusted exponent of the r1b.6 leg, null
    /// where none applies.</summary>
    private static NvfParse NvfScan(string text, bool commaMode, int digitCap, int exponentDigits, bool embeddedSpacesIgnored,
                                    int? capacityExponent)
    {
        char dec = commaMode ? ',' : '.';
        int n = text.Length, i = 0, sig = 0, frac = -1, exp = 0;
        Int128 unscaled = 0;
        bool anyDigit = false, sawDot = false, pendingSpace = false, neg = false;
        long Pos() => i + 1;
        while (i < n && text[i] == ' ') i++;                          // leading spaces (r5)
        if (i < n && (text[i] == '+' || text[i] == '-')) { neg = text[i] == '-'; i++; }
        while (i < n && text[i] == ' ') i++;                          // spaces before the first digit (r5)
        for (; i < n; i++)                                            // significand: { digit [ . [digit] ] | . digit }
        {
            char c = text[i];
            if (char.IsAsciiDigit(c))
            {
                // §2023:15.95.4 RV1b 1 — the first non-space character following a space embedded in a digit run.
                // The significand is where §2023:15.69.3 AR5's EXCEPT-clause puts it beyond argument; the exponent's
                // run answers the same way, by the determination at the exponent loop below.
                if (pendingSpace) return new(Pos(), false, false, 0, 0, 0);
                anyDigit = true;
                if (++sig > digitCap) return new(Pos(), true, false, 0, 0, 0);   // r b.2 — the cap+1-th significand digit
                unscaled = unscaled * 10 + (c - '0');
                if (frac >= 0) frac++;
                continue;
            }
            if (c == dec && !sawDot) { if (pendingSpace) return new(Pos(), false, false, 0, 0, 0); sawDot = true; frac = 0; continue; }
            // A space after a decimal point with no digit before it, ahead of the first digit. At 2002 the figure decides
            // alone: the `. digit` alternative puts the digit straight after the point and the figure's [space] stands
            // only after the whole significand, so the space is the first character in error (§2002:15.56.2 AR1,
            // §2002:15.77.3 RV1b): " . 5" → 3, " +. " → 4 (text ending at the point is RV1c's incomplete leg, " +." → 4).
            // From 2014 AR5 ignores it, being an embedded space before the first numeric digit (§2014:15.64.2 AR5,
            // §2023:15.69.3 AR5): " . 5" conforms, and " +. " is incomplete (LENGTH+1).
            if (c == ' ' && sawDot && !anyDigit)
            {
                if (!embeddedSpacesIgnored) return new(Pos(), false, false, 0, 0, 0);
                continue;
            }
            if (c == ' ') { pendingSpace = true; continue; }          // trailing/interior space — decided by what follows
            break;                                                    // 'E' or a bad char — the exponent scan decides
        }
        // No digit anywhere: a scan that BROKE on a real character reports that character (r1b — "ABC" → 1,
        // "--1" → 2, "$1.5" → 1); only a scan that ran off the end with valid-but-incomplete content
        // (zero-length, all-spaces, " +.") is the r1c LENGTH+1 leg — the same discrimination NvScan makes
        // (returning n+1 unconditionally would misreport leg b as leg c).
        if (!anyDigit) return new(i < n ? Pos() : n + 1, false, false, 0, 0, 0);
        pendingSpace = false;
        long expDig1 = 0;                                             // position of the exponent's first digit (r1b.6)
        if (i < n && (text[i] == 'E' || text[i] == 'e'))
        {
            i++;
            while (i < n && text[i] == ' ') i++;
            if (i >= n) return new(n + 1, false, false, 0, 0, 0);     // r c — dangling E
            bool eneg;
            if (text[i] == '+') { eneg = false; i++; }
            else if (text[i] == '-') { eneg = true; i++; }
            else return new(Pos(), false, false, 0, 0, 0);            // a sign is required after E (§2023:15.69.3)
            while (i < n && text[i] == ' ') i++;
            int ed = 0, ev = 0;
            // ⛔ A SPACE INSIDE THE EXPONENT'S `n` IS IGNORED FROM 2014. §2023:15.69.3 AR5 (§2014:15.64.2 AR5 the
            // same): "Embedded spaces in argument-1 are ignored except between the first numeric digit and the last
            // digit that precedes a letter 'E'". The except-clause spans the significand alone, so a space between two
            // exponent digits is ignored and the digits on either side are one `n`: "1E+1 234" conforms (0), and
            // "1E+1 2345" has a five-digit exponent whose fifth digit, at 9, is the character in error. §2023:15.95.4
            // RV1b 1 ("the position of the first non-space character following the spaces") is a leg of RV1b, which
            // applies only to content that does not conform, so it reaches the significand's spaces, not these.
            // §2002:15.56.2 has no such rule: its figure alone admits spaces, around `n` and not inside it, so at
            // 2002 a space ends `n` and the next non-space character is in error (DialectBehavior.NumvalFExponentRules).
            // Pinned by conformance:cases/15.95.4-Returned-value-rule/pb256_test_numval_f_spaces (kb/Work PB7481).
            while (i < n && (char.IsAsciiDigit(text[i]) || (embeddedSpacesIgnored && text[i] == ' ')))
            {
                if (text[i] == ' ') { i++; continue; }
                // §2014:15.88.3 RV1 NOTE 5 — the FIFTH digit; §2002:15.77.3 RV1 NOTE 2 — the 4th
                if (++ed > exponentDigits) return new(Pos(), false, false, 0, 0, 0);
                if (ed == 1) expDig1 = Pos();
                ev = ev * 10 + (text[i] - '0');
                i++;
            }
            // No exponent digit. The spaces after the sign are already consumed, so a remaining character IS a
            // character in error (§2023:15.95.4 RV1b): "12.34E+AB" → 8, "1E++2" → 4, "1E+ A" → 5 — only text that ENDS
            // here is valid-but-incomplete (r1 c: "1E+" → 4, "1E+ " → 5), the same discrimination the significand
            // arm and NvScan make.
            if (ed == 0) return new(i < n ? Pos() : n + 1, false, false, 0, 0, 0);
            exp = eneg ? -ev : ev;
        }
        while (i < n && text[i] == ' ') i++;                          // trailing spaces (r5)
        if (i != n) return new(Pos(), false, false, 0, 0, 0);         // any leftover char is in error
        // §2023:15.95.4 RV1b.6: under a standard mode with a capacity leg (see CapPos) a conforming
        // argument whose magnitude exceeds the intermediate's range flags the exponent's first digit. The most-significant
        // digit's exponent is (digits₁₀(unscaled) − 1) + exp − frac; with the significand within the mode's digit cap the value
        // is within the range iff that is ≤ capacityExponent. Underflow is NOT this leg — a small magnitude does not "exceed
        // the capacity" (the value twin's range check disposes of it). Overflow implies a written exponent, so expDig1 is
        // always set when this fires.
        long capPos = 0;
        if (capacityExponent is int maxAdjusted && unscaled != 0)
        {
            int d10 = DecUnscaled.DigitCount((UInt128)unscaled);
            if (d10 - 1 + exp - (frac < 0 ? 0 : frac) > maxAdjusted) capPos = expDig1;
        }
        return new(0, false, neg, unscaled, frac < 0 ? 0 : frac, exp, capPos);
    }
}
