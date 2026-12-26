// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// The intrinsic-function runtime (ISO/IEC 1989:2023 §15; INTRINSICS_DESIGN spine 1). One static partial
/// class per the deep-dive's runtime home: this file holds the shared conversion spine; the families live in
/// <c>CobolIntrinsics.Float.cs</c> (§2023:15.4.1 double math), <c>CobolIntrinsics.Exact.cs</c> (exact scaled-long
/// numerics + NUMVAL), and <c>CobolIntrinsics.Text.cs</c> (character functions); date/time is
/// <see cref="CobolDate"/>. Typed-native discipline (design D1): exact numerics flow as UNSCALED
/// <see cref="Int128"/>/<see cref="long"/> values at a known decimal scale, floating-point math computes in
/// <see cref="double"/> (the §2023:15.4.1 native-arithmetic implementor-approximation license), strings are UTF-16
/// <see cref="string"/>s. NO decimal, NO byte substrate.
/// </summary>
[GeneratedCodeCallable]
public static partial class CobolIntrinsics
{
    /// <summary>
    /// ⛔ THE §2023:15.3 INTEGER-ARGUMENT LANDING — the ONE place a wide intrinsic argument narrows
    /// to the <c>long</c> the integer bodies take. A bare <c>(long)(…)</c> cast over an
    /// <c>Int128</c>-typed expression would not do: <c>RoslynBackend</c> sets no <c>checkOverflow</c>, so that cast WRAPS
    /// MODULO 2⁶⁴ — silently, and BEFORE the function's own range guard can see the value.
    /// <para>
    /// The guard inside <c>CobolDate.IntegerOfDay</c> (§2023:15.5.2 — 1601..9999 / 1..366) is correct but
    /// would be unreachable behind a bare cast: <c>FUNCTION INTEGER-OF-DAY(P * 100 + 62)</c> with <c>P PIC 9(18) VALUE 184467440737115466</c>
    /// evaluates 18446744073711546662, which is 2⁶⁴ + 1995046, so the cast would deliver 1995046 and the function
    /// would answer 143951 — a plausible date, from an argument nineteen orders of magnitude away, with NO
    /// EC-ARGUMENT-FUNCTION even under enabled checking.
    /// </para>
    /// <para>
    /// ⚠ ONE CAST FED SEVEN RENDERER ARMS over eleven functions, which is why this is a landing rather than
    /// seven repairs: a value the receiving body cannot represent is an incorrect argument (§2023:15.3), and the
    /// place to say so is where the narrowing happens.
    /// </para>
    /// <para>With checking off the function still answers with ITS documented result for a broken argument rule (DOC-A.1-90), so the
    /// value handed on is the carrier's extreme of the argument's sign (<see cref="PastTheFunction"/>), which every body behind this
    /// landing refuses by its own range rule; a 0 would be a valid argument to some (<c>YEAR-TO-YYYY (5 0 2000)</c> is 1905).</para></summary>
    [GeneratedCodeCallable]
    public static long IntegerArg(Int128 v) =>
        v >= long.MinValue && v <= long.MaxValue
            ? (long)v
            : PastTheFunction(v < 0, $"{v}");

    /// <summary>The one refusal of an integer argument whose magnitude no body behind <see cref="IntegerArg"/> can take: the condition
    /// with the argument's own value, and then the extreme of its sign, for the body to refuse.</summary>
    private static long PastTheFunction(bool negative, string shown)
    {
        Exceptions.ExceptionState.ArgumentError(
            $"the intrinsic integer argument {shown} is outside the range the function can represent ({Exceptions.ExceptionState.EditionRule("§1989:A.2.2 p3", "ISO §2023:15.3")})");
        return negative ? long.MinValue : long.MaxValue;
    }

    // ── THE §2023:15.3 TYPE-6 INTEGRALITY RULE — ONE PREDICATE, ONE RAISE SITE, EVERY CARRIER ──────
    // §2023:15.3 type 6: "An arithmetic expression that will always result in an integer value or an integer data item
    // shall be specified", and the closing paragraph of §2023:15.3 makes a value the function's argument rules do not
    // admit an "incorrect value for that argument": the EC-ARGUMENT-FUNCTION exception condition is set to exist,
    // and "if … checking for EC-ARGUMENT-FUNCTION is not enabled, the implementor defines the result of the
    // function reference". The compile-time screen (IntrinsicArgumentRules) can only refuse an argument that is
    // PROVABLY not always integral and fails open on everything else, so the VALUE is the rule's real test: an
    // argument that is an integer is an integer EXACTLY (docs/CONFORMANCE.md DOC-A.1-124 — the ONE definition the
    // subscript, reference-modification and SET-index intakes use, CobolNum.HasFraction — a subscript or
    // reference-modification bound that is an EXPRESSION or a float item is tested on its own carrier before it is
    // stored, CobolPosition<PositionUse.Subscript>.Value / CobolPosition<PositionUse.RefMod>.Value), never a rounded or truncated copy. A truncating intake would drop the fraction silently on every carrier, so
    // FACTORIAL(X / 2 + 1) with X = 5 would answer FACTORIAL(3) with no condition even under enabled checking.
    // WiseOwl COBOL's determination for the unchecked result is the truncated integer (the lenient continue
    // CobolNum.PositionOf documents for the same rule at a subscript), so checking off changes nothing a program
    // could observe beyond the missing condition; checking on raises it, fatal, per Table 13.

    /// <summary>⛔ AN INFINITY OR A NAN IS THE VALUE OF NO INTEGER, whatever the function admits (§2023:15.3 AR6), so every intake refuses it here
    /// with EC-ARGUMENT-FUNCTION. With checking off the function still answers with its documented result for a broken argument rule
    /// (DOC-A.1-90), so the intake hands on <paramref name="refused"/>, which the arm that takes the argument chose: a value for which the
    /// function gives that result. Most functions refuse a negative integer by a rule of their own; MOD answers 0 for a dividend or a divisor
    /// of 0, and FIND-STRING 0 once more matches are ignored than there are.</summary>
    private static long NoInteger(double v, long refused)
    {
        Exceptions.ExceptionState.ArgumentError(
            $"the intrinsic integer argument {v} is not the value of any integer ({Exceptions.ExceptionState.EditionRule("§1989:A.2.2 AR4", "ISO §2023:15.3")})");
        return refused;
    }

    /// <summary>The ONE raise site of the §2023:15.3 type-6 integrality rule. <paramref name="fractional"/> is the
    /// carrier's own exact test of "the value has a nonzero digit right of the decimal point"; the value is shown
    /// as its plain decimal text, built only on the failing path.</summary>
    private static void RequireIntegral(bool fractional, Func<string> shown)
    {
        if (fractional)
            Exceptions.ExceptionState.ArgumentError(
                $"the intrinsic integer argument {shown()} is not an integer ({Exceptions.ExceptionState.EditionRule("§1989:A.2.2 AR4", "ISO §2023:15.3 AR6")} — an integer "
                + "argument shall have an integral value; DOC-A.1-124)");
    }

    /// <summary>A scaled fixed-point integer argument's value, de-scaled to scale 0 with the §2023:15.3 type-6
    /// integrality test applied to the EXACT value (<see cref="CobolNum.HasFraction"/>). A negative scale is a
    /// trailing-P item whose value is the stored digits times 10^|scale|; a product the Int128 carrier cannot
    /// form is past every integer argument's range (the §2023:15.3 incorrect-value path, default 0).</summary>
    private static Int128 IntegerValue(Int128 unscaled, int scale)
    {
        if (scale > 0)
        {
            RequireIntegral(CobolNum.HasFraction(unscaled, scale), () => NumericText.PlainValue(unscaled, scale));
            return unscaled / Pow10.AsWide(scale);
        }
        if (scale < 0 && unscaled != 0)
        {
            if (!CobolNum.WideningFits(unscaled, -scale))
            {
                Exceptions.ExceptionState.ArgumentError(
                    $"the intrinsic integer argument {unscaled}E{-scale} is outside the range the function can represent ({Exceptions.ExceptionState.EditionRule("§1989:A.2.2 p3", "ISO §2023:15.3")})");
                return 0;
            }
            return unscaled * Pow10.AsWide(-scale);
        }
        return unscaled;
    }

    /// <summary>The SDIDI operand's value at scale 0 with the same integrality test (<see cref="CobolDec.HasFraction"/>);
    /// a magnitude past the Int128 intermediate is EC-SIZE-OVERFLOW (A.1 item 179 — the landing's own answer).</summary>
    private static Int128 IntegerValue(CobolDec v)
    {
        RequireIntegral(v.HasFraction, () => v.ToDouble().ToString("R", System.Globalization.CultureInfo.InvariantCulture));
        return v.TruncatedInteger();
    }

    /// <summary>The binary64 operand's integrality test: a finite value is an integer exactly when it equals its
    /// own truncation (COMP-2 <c>2.0</c> is, <c>2 + 1.0E-10</c> is not). ±∞ and NaN are not fractional — they are
    /// out of every range, which each landing's own guard answers.</summary>
    private static void RequireIntegralReal(double v) =>
        RequireIntegral(CobolNum.HasFraction(v),
            () => v.ToString("R", System.Globalization.CultureInfo.InvariantCulture));

    // ── THE RUN-TIME CHECK OF AN INTEGER ARGUMENT THE COMPILE-TIME SCREEN LEFT UNDECIDED (kb/Work PB5889) ───────────────────
    // The type 6 screen refuses an arithmetic-expression argument only when it can name a value of the operands at which the
    // expression is not an integer, and accepts one it neither proves nor refutes (S2 - FUNCTION MAX (S2), FUNCTION ORD (A) / 2):
    // the absence of a proof is never a refusal, because a program whose expression does always result in an integer is
    // conforming (§2023:4.2.2; §1985:I.1.5.2). Such an argument is checked HERE, before its intake, and the check NAMES the function,
    // the argument and the value. From COBOL-2002 a value that is not an integer is an incorrect argument (§2023:15.3 AR14:
    // EC-ARGUMENT-FUNCTION, fatal, under the edition's checking rules; with checking off the intake's truncated integer is the
    // result the implementor defines, DOC-A.1-124). COBOL-85 has no exception conditions; the result is undefined (§1985:I.1.6), and
    // the Correction Amendment's clarification "allows an implementation of amended third Standard COBOL to terminate processing"
    // (§1993:p.B-46), so there the run unit is terminated (docs/conformance D-INTEGER-ARGUMENT-SCREEN). Which of the two a breach
    // takes is not this check's to decide: it is the activation's edition, read by the one answer to every broken argument rule,
    // ExceptionEngine.ArgumentError. The emitter renders the check only for an undecided argument
    // (TypeSixClassifier.NeedsRunTimeIntegerCheck), so a proven or literal argument carries no test it cannot fail.

    /// <summary>The check of an undecided fixed-point integer argument at its own scale; the value is returned unchanged.</summary>
    [GeneratedCodeCallable]
    public static Int128 CheckedIntegerArgumentScaled(Int128 unscaled, int scale, string function, int argument)
    {
        if (scale > 0 && CobolNum.HasFraction(unscaled, scale))
            NotAnIntegerArgument(function, argument, NumericText.PlainValue(unscaled, scale));
        return unscaled;
    }

    /// <summary>The check of an undecided SDIDI integer argument (see <see cref="CheckedIntegerArgumentScaled"/>).</summary>
    [GeneratedCodeCallable]
    public static CobolDec CheckedIntegerArgumentDec(CobolDec v, string function, int argument)
    {
        if (v.HasFraction)
            NotAnIntegerArgument(function, argument,
                v.ToDouble().ToString("R", System.Globalization.CultureInfo.InvariantCulture));
        return v;
    }

    /// <summary>The check of an undecided binary64 integer argument (see <see cref="CheckedIntegerArgumentScaled"/>).</summary>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double CheckedIntegerArgumentReal(double v, string function, int argument)
    {
        if (CobolNum.HasFraction(v))
            NotAnIntegerArgument(function, argument, v.ToString("R", System.Globalization.CultureInfo.InvariantCulture));
        return v;
    }

    /// <summary>The check of an undecided integer argument on the exact wide carrier at <paramref name="scale"/>.</summary>
    [GeneratedCodeCallable]
    public static CobolWide CheckedIntegerArgumentWide(CobolWide v, int scale, string function, int argument)
    {
        IntegerPart(v, scale, out CobolWide fraction);
        if (fraction.Sign != 0)
            NotAnIntegerArgument(function, argument,
                v.ToDouble(scale).ToString("R", System.Globalization.CultureInfo.InvariantCulture));
        return v;
    }

    /// <summary>The check of an undecided integer argument whose scale only the run time knows (<see cref="CobolExact"/>): the same
    /// three forms <see cref="IntegerArgExact"/> reads.</summary>
    [GeneratedCodeCallable]
    public static CobolExact CheckedIntegerArgumentExact(CobolExact v, string function, int argument)
    {
        if (v.Scale <= 0) return v;
        if (v.TryWide(out CobolWide wide, out int scale)) CheckedIntegerArgumentWide(wide, scale, function, argument);
        else if (v.IsBig)
        {
            v.IntegerPartBig(floor: false, out bool fraction);
            if (fraction)
                NotAnIntegerArgument(function, argument,
                    v.ToDouble().ToString("R", System.Globalization.CultureInfo.InvariantCulture));
        }
        else CheckedIntegerArgumentDec(v.Image, function, argument);
        return v;
    }

    /// <summary>⛔ THE ONE RAISE SITE OF THE CHECK: the message names the function, the argument and its value, and the breach takes the
    /// one path every broken argument rule takes, <see cref="Exceptions.ExceptionState.ArgumentError"/>: at COBOL-85
    /// the run unit is terminated; from COBOL-2002 it is EC-ARGUMENT-FUNCTION (fatal when checking is enabled, otherwise the intake
    /// that follows truncates). The rule the message cites is the activation's edition's: §1989:A.2.2 AR4 ("An arithmetic expression
    /// which will always result in an integer value must be specified") at COBOL-85, §2023:15.3 AR6 and AR14 after it.</summary>
    private static void NotAnIntegerArgument(string function, int argument, string value) =>
        Exceptions.ExceptionState.ArgumentError($"FUNCTION {function} argument-{argument} is {value}, which is not an integer"
            + $" ({Exceptions.ExceptionState.EditionRule("§1989:A.2.2 AR4", "ISO §2023:15.3 AR6")})");

    /// <summary>The scaled-operand intake for a BOUNDED (<c>long</c>) integer argument — <see cref="IntegerArg(Int128)"/>
    /// behind the §2023:15.3 type-6 integrality test. Scale 0 needs no test and takes <see cref="IntegerArg(Int128)"/> itself.</summary>
    [GeneratedCodeCallable]
    public static long IntegerArgScaled(Int128 unscaled, int scale) =>
        scale < 0 && !CobolNum.WideningFits(unscaled, -scale)
            ? PastTheFunction(unscaled < 0, $"{unscaled}E{-scale}")
            : IntegerArg(IntegerValue(unscaled, scale));

    /// <summary>The SDIDI-operand intake for a BOUNDED integer argument (see <see cref="IntegerArgScaled"/>).</summary>
    [GeneratedCodeCallable]
    public static long IntegerArgDec(CobolDec v)
    {
        double magnitude = v.ToDouble();   // far past a long the SDIDI's integer may be past Int128 too, which the narrowing never needs
        if (magnitude is > -1e19 and < 1e19) return IntegerArg(IntegerValue(v));
        RequireIntegral(v.HasFraction, () => magnitude.ToString("R", System.Globalization.CultureInfo.InvariantCulture));
        return PastTheFunction(magnitude < 0, magnitude.ToString("R", System.Globalization.CultureInfo.InvariantCulture));
    }

    /// <summary>The scaled-operand intake for a TOTAL (<c>Int128</c>) integer argument — no narrowing, therefore no
    /// range raise point, but the same integrality test (§2023:15.90.3 AR1 / §2023:15.91.3 AR1 / §2023:15.37.3 AR3 / §2023:15.75.3 AR2 all
    /// still require an INTEGER; they place no constraint on its magnitude).</summary>
    [GeneratedCodeCallable]
    public static Int128 IntegerArgWideScaled(Int128 unscaled, int scale) => IntegerValue(unscaled, scale);

    /// <summary>The SDIDI-operand intake for a TOTAL integer argument (see <see cref="IntegerArgWideScaled"/>); <paramref name="refused"/> is
    /// <see cref="NoInteger"/>'s.</summary>
    [GeneratedCodeCallable]
    public static Int128 IntegerArgWideDec(CobolDec v, long refused) =>
        v.IsNonFinite ? NoInteger(v.ToDouble(), refused) : IntegerValue(v);

    /// <summary>The SDIDI operand at a §2023:15.3 type-6 position as its integer ON THE SDIDI — the same integrality test
    /// (<see cref="CobolDec.HasFraction"/>; with checking off the fraction truncates toward zero, DOC-A.1-124) and no
    /// landing on any narrower carrier. An SDIDI holds 34 significant digits at ANY exponent, so its integer can lie far
    /// past <c>Int128</c> (MOD(10 ** 40, 3), MOD(A ** 3, B) of a 15-digit A); landing it there
    /// is EC-SIZE-OVERFLOW for a value the function's own SDIDI body evaluates exactly.</summary>
    [GeneratedCodeCallable]
    public static CobolDec IntegerArgUnboundedDec(CobolDec v)
    {
        if (v.IsNonFinite)
        {
            NoInteger(v.ToDouble(), 0);
            return v;   // the function's body, or the landing of a bounded one, gives the documented result
        }
        RequireIntegral(v.HasFraction, () => v.ToDouble().ToString("R", System.Globalization.CultureInfo.InvariantCulture));
        return v.TruncateToInteger();
    }

    /// <summary>The <see cref="IntegerArg(Int128)"/> twin for a FLOATING-POINT argument — a distinct NAME rather
    /// than an overload, deliberately: an integer literal converts implicitly to BOTH <c>Int128</c> and
    /// <c>double</c>, so an overload pair would make <c>FUNCTION FACTORIAL(5)</c> a CS0121 ambiguity. That exact
    /// collision is documented in <c>CobolIntrinsics.RealArgs.cs</c> and it broke six corpus programs once.
    /// <para>Reached by every bounded integer argument whose operand is floating-point — the §2023:15.3 type-6
    /// integrality test applies to it like any other carrier's.</para></summary>
    [GeneratedCodeCallable]
    public static long IntegerArgReal(double v)
    {
        RequireIntegralReal(v);
        return double.IsFinite(v) && v > -9.2e18 && v < 9.2e18
            ? (long)Math.Truncate(v)
            : PastTheFunction(v < 0, $"{v}");
    }

    /// <summary>The WIDE floating-point twin of <see cref="IntegerArgReal"/> — the Int128-carrier intake for the
    /// §15 integer arguments whose domain exceeds <c>long</c>: BOOLEAN-OF-INTEGER's argument-1 (§2023:15.13.3 AR1
    /// admits any positive integer, and the bit configuration of a value at or above 2⁶³ is legal and
    /// representable). The range guard follows <see cref="FromDouble"/>'s
    /// saturation constant: 1.7e38 is BELOW <c>Int128.MaxValue</c>, so the boundary value cannot slip through
    /// the cast (the same argument as for the long landing, here at the wide carrier). <paramref name="refused"/> is
    /// <see cref="NoInteger"/>'s, for a finite value past the carrier too.</summary>
    [GeneratedCodeCallable]
    public static Int128 IntegerArgWideReal(double v, long refused)
    {
        if (!double.IsFinite(v)) return NoInteger(v, refused);
        RequireIntegralReal(v);
        if (v > -1.7e38 && v < 1.7e38) return (Int128)Math.Truncate(v);
        Exceptions.ExceptionState.ArgumentError(
            $"the intrinsic integer argument {v} is outside the range the function can represent ({Exceptions.ExceptionState.EditionRule("§1989:A.2.2 p3", "ISO §2023:15.3")})");
        return refused;
    }

    /// <summary>
    /// ⛔ THE CLAMPING BINARY64 INTAKE OF A TOTAL INTEGER ARGUMENT WHOSE FUNCTION ANSWERS THE SAME PAST A BOUND — the
    /// integer the operand holds, on the <c>Int128</c> carrier, CLAMPED past it instead of raised.
    /// Its members are TEST-DATE-YYYYMMDD / TEST-DAY-YYYYDDD argument-1 (§2023:15.90.4 RV1a / §2023:15.91.4 RV1a, a
    /// CATCH-ALL verdict) and FIND-STRING argument-3 (§2023:15.37.4 RV2/r3, 0 once every match is ignored); the renderer
    /// emits it from <c>IntrinsicRenderer.IntArgWideSaturating</c> alone.
    /// </summary>
    /// <remarks>
    /// ⛔ A CLAMP ANSWERS FOR A DIFFERENT INTEGER, so it is wrong for every function whose value depends on its argument's
    /// value — MOD(1.0E39, 7) answered 1 through it, where the operand's integer answers 5. Such an argument
    /// takes <see cref="IntegerArgExact"/>, which keeps the value.
    /// The integrality test is the one every carrier shares (<see cref="RequireIntegralReal"/>): with
    /// EC-ARGUMENT-FUNCTION checking off a fraction truncates toward zero (docs/CONFORMANCE.md DOC-A.1-124). A finite
    /// magnitude inside the carrier converts exactly; a larger one SATURATES to the extreme of its sign —
    /// verdict-preserving for these members only, whose answer past the bound they state depends on being outside it,
    /// never on how far. The 1.7e38 bound is <see cref="FromDouble"/>'s saturation constant, below
    /// <see cref="Int128.MaxValue"/>, so the boundary value cannot slip through the cast. An infinity or a NaN is
    /// the value of no integer (<see cref="NoInteger"/>, whose <paramref name="refused"/> it hands on).
    /// </remarks>
    [GeneratedCodeCallable]
    public static Int128 IntegerArgSaturatingReal(double v, long refused)
    {
        if (!double.IsFinite(v)) return NoInteger(v, refused);
        RequireIntegralReal(v);
        return v >= 1.7e38 ? Int128.MaxValue : v <= -1.7e38 ? Int128.MinValue : (Int128)Math.Truncate(v);
    }

    /// <summary>The SDIDI twin of <see cref="IntegerArgSaturatingReal"/>, for the same members only. An SDIDI integer
    /// reaches far past <c>Int128</c> (34 significant digits at any exponent), and landing it there through
    /// <see cref="IntegerArgWideDec"/> made the TOTAL <c>FUNCTION TEST-DATE-YYYYMMDD(10 ** 40)</c> a fatal
    /// EC-SIZE-OVERFLOW under ARITHMETIC IS STANDARD-DECIMAL, where §2023:15.90.4 RV1a answers 1.
    /// The integrality test is the one every carrier shares. A magnitude inside ±1.7e38 is the exact integer, and a larger
    /// one SATURATES to the extreme of its sign. That is verdict-preserving here, and only here.</summary>
    [GeneratedCodeCallable]
    public static Int128 IntegerArgSaturatingDec(CobolDec v, long refused)
    {
        if (v.IsNonFinite) return NoInteger(v.ToDouble(), refused);
        RequireIntegral(v.HasFraction, () => v.ToDouble().ToString("R", System.Globalization.CultureInfo.InvariantCulture));
        double d = v.ToDouble();
        return d >= 1.7e38 ? Int128.MaxValue : d <= -1.7e38 ? Int128.MinValue : v.TruncatedInteger();
    }

    /// <summary>
    /// The EC-ARGUMENT-FUNCTION screen for a float-family result that is NOT quantized — the receiver-less and
    /// float-receiver arms of <c>IntrinsicRenderer.RenderFloat</c>, which keep the value in binary64.
    /// <para>
    /// ⛔ THIS EXISTS BECAUSE THE RAISE SITE IS IN <see cref="FromDouble"/>, NOT IN THOSE ARMS. <see cref="FromDouble"/> is
    /// where an out-of-domain NaN becomes the §2023:15.3 default result (or the raise, under checking), and keeping a
    /// receiver-less render in binary64 skips it — so <c>COMPUTE R = FUNCTION ACOS(2)</c> would yield the default 0
    /// while the receiver-less <c>IF FUNCTION ACOS(2) = 0</c> would propagate a raw NaN and compare FALSE. Two things
    /// are wrong with that: a function's returned value must not depend on the shape of its receiver (§2023:15.4 puts
    /// it in a temporary of the function's own characteristics), and with EC-ARGUMENT-FUNCTION checking ENABLED
    /// §2023:14.6.13.1 requires the condition to be RAISED — which cannot happen if nothing looks at the value.
    /// </para>
    /// <para>The domain
    /// violation itself is still caught at the FUNCTION BODY where the body can name its own rule (see
    /// <see cref="Float.Log"/>, §2023:15.55.3 AR2); this is the catch-all for the families whose out-of-domain result
    /// is simply NaN — ACOS/ASIN of |x|&gt;1 (§2023:15.8.3/§2023:15.10.3), SQRT of a negative (§2023:15.84.3).</para>
    /// <para>±∞ is deliberately NOT screened here, exactly as <see cref="FromDouble"/> does not screen it: an
    /// overflowing EXP is a legal huge result, not a domain error (CA24).</para>
    /// <para>⛔ ONLY A DOMAIN ROW'S RESULT PASSES HERE (<c>IntrinsicRenderer.DomainScreenedResult</c>). A NaN
    /// result means "argument outside the domain" only for a function whose catalog row carries a §15.x.3 value domain
    /// (ACOS, ASIN, SQRT, LOG, LOG10, ANNUITY, PRESENT-VALUE): its screen (<see cref="DomainScaled"/> and its carrier twins)
    /// raises and returns NaN, and a NaN argument is outside every domain, since it satisfies no bound the rules state
    /// (§2023:15.3 AR14). Every other row's NaN result is a NaN argument carried through (MAX, EXP of a NaN float item; ABS and SIN of one below COBOL-2023, whose own check is <see cref="NoReturnedValue"/>),
    /// a value whose reference is §2023:14.6.13.2 GR3's EC-DATA-NOT-FINITE and which transfers unchanged with that checking
    /// off (DOC-A.1-70). Screening it here named the wrong condition and replaced the value by 0.</para>
    /// </summary>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double RealResult(double d) => double.IsNaN(d)
        ? Exceptions.ExceptionState.ArgumentError("floating-point intrinsic argument out of domain (NaN result)")
        : d;

    /// <summary>
    /// THE one canonical double → scaled-long quantization (every floating-point intrinsic result funnels through
    /// here — singular-pattern rule). <paramref name="scale"/> and <paramref name="mode"/> are the landing the
    /// emitter chose, together, at <c>ReceiverContext.FloatLanding</c> — the resultant identifier's scale and the
    /// statement's ROUNDED mode for a FINAL TRANSFER, the ≥ 9 working scale (hazard H1's floor) with TRUNCATION
    /// for a nested intermediate.
    /// <para>⛔ IT DOES NOT ROUND NEAREST-AWAY-FROM-ZERO UNCONDITIONALLY, THOUGH ROUNDING IS THE
    /// BETTER APPROXIMATION (numeric-design hazard H2 — truncation turns the double artifact
    /// LOG10(1000) = 2.9999999999999996 into 2.999999999). THAT RATIONALE DOES NOT APPLY. It is a
    /// statement about the returned VALUE, which §2023:15.4.1's last paragraph does leave to the implementor; the
    /// rounding of the TRANSFER into a resultant identifier is not left to the implementor — §2023:14.7.4.1 puts it
    /// "relative to the size provided for the resultant identifier" and §2023:14.7.4.3 GR2 makes a no-phrase store
    /// TRUNCATION. Preferring the better approximation here would mean `MOVE FUNCTION LOG10(1000) TO R` and
    /// `COMPUTE R = FUNCTION LOG10(1000)` disagree about ONE returned value, which §2023:15.4.1's identity sentence
    /// forbids; when the two readings collide, the identity outranks the approximation, and a program that wants
    /// the rounded landing writes ROUNDED — which on this family has an effect.</para>
    /// NaN (ACOS of |x|&gt;1, SQRT of a negative)
    /// maps to the EC-ARGUMENT-FUNCTION default result 0 — §2023:15.3: "the implementor defines the result of the function
    /// reference" while EC checking is disabled. ±∞ SATURATES to long.Max/MinValue: it is NOT necessarily a domain
    /// error — a LEGAL class-numeric argument whose e**x / 10**x result merely overflows binary64 (EXP(710) ≈ 2.25e308
    /// = +∞) is a genuine huge result under §2023:14.7.5 receiver handling, exactly like a FINITE over-range value
    /// (EXP10(30)). The domain-edge −∞ of LOG(0)/LOG10(0) is a real §2023:15.55.3/§2023:15.56.3 violation and is caught at the
    /// FUNCTION BODY (see <see cref="Float.Log"/>), never here — so this saturation cannot mask it. (CA24.)
    /// <para>
    /// ⛔ <b><paramref name="scale"/> IS NOT FREE — IT MUST BE THE RECEIVER'S OWN SCALE (<c>ReceiverContext.FloatLanding</c>).</b> Landing AT the receiver's scale keeps a value that FITS the receiver inside the
    /// <see cref="Int128"/> carrier, so the checked landing's raise past the carrier is exactly "does
    /// not fit any receiver". That is a property of the CALLER, not of this function — it cannot be checked here,
    /// because a scaled unscaled-value carries no receiver; a landing at a WORKING scale above the receiver's, and a
    /// later rescale down, is what would hide a saturation sentinel, which this landing does not produce.
    /// </para>
    /// </summary>
    /// <remarks>
    /// ⛔ RETURNS <see cref="Int128"/>, NOT <see cref="long"/> — for CORRECTNESS, not a widening for
    /// comfort. The scaled domain of this compiler IS Int128 (every <c>…Scaled</c> body takes
    /// one), but a long return would saturate at <c>long.MaxValue</c>. A caller that quantizes at
    /// <c>ws = max(Receiver.Scale, 9)</c> would meet a long clamp biting at |value| ≈ <b>9.2 × 10⁹</b> — an utterly
    /// ordinary COBOL magnitude. A twelve-digit money field is routine, and every float-family result at or above
    /// that magnitude would be silently replaced by 9223372036.85:
    /// <code>
    ///   01 R PIC 9(12)V99.
    ///       COMPUTE R = FUNCTION ANNUITY(10000000000 1)   *> §2023:15.9.4 RV1b gives exactly 10000000001.00
    ///         ON SIZE ERROR ... NOT ON SIZE ERROR ...     *> prints NO SIZE ERROR
    ///   R = 00922337203685
    /// </code>
    /// <c>SQRT(1e20)</c>, <c>EXP(23.3)</c>, <c>ABS</c> and <c>MAX</c> over a COMP-2 would all produce the same constant.
    /// No diagnostic, no size error — §2023:14.7.4 would never see an overflow because the value would already be clamped to
    /// something that fits. §2023:15.4.1's native-arithmetic licence permits an implementor-defined APPROXIMATION of
    /// the equivalent arithmetic expression; 9223372036.85 is not an approximation of 10000000001.
    /// <para>
    /// ⛔ <b>A LONG CLAMP IS REACHABLE FROM A DECLARABLE RECEIVER.</b>
    /// Two facts make it so. (1) A PICTURE can describe far more than 10¹⁸: <c>PictureAnalyzer</c> caps digit
    /// positions at 31 (CA33), so <c>PIC 9(31)</c> is legal and holds 10³⁰ comfortably. (2) The clamp does not
    /// need a receiver at all — it fires at the FUNCTION's quantization point, before any store.
    /// Both are reproduced here:
    /// <code>
    ///   01 R PIC 9(31).
    ///       COMPUTE R = FUNCTION EXP(70) ON SIZE ERROR … NOT ON SIZE ERROR …
    ///   -> prints NO SIZE ERROR;  R = 0170141183460469231731687303715
    ///      where §2023:15.34.4 RV1 + §2023:15.4.1 require ≈2.5154386709191670×10³⁰ — wrong by a factor of ~15, silently.
    ///
    ///   IF FUNCTION EXP10(30) = FUNCTION EXP10(31)   -> TRUE
    ///   -> two values a FACTOR OF TEN apart compare equal, with no receiver in the statement: a relation
    ///      operand renders under ReceiverContext.None, so ws = 9 and both sides saturate to Int128.MaxValue.
    /// </code>
    /// The saturation is therefore REACHABLE and SILENT, which is the defect PB5 fixed one instance of.
    /// ⚠ Do not "fix" this by widening the clamp: at ws = 9 the intermediate needs
    /// (receiver integer digits + 9) decimal digits, and Int128 supplies ~38, so a 31-digit receiver is 2 digits
    /// short no matter what constant is chosen.
    /// </para>
    /// <para>
    /// ✅ <b>BOTH CASES ARE CLOSED, AND THE FIX IS ENTIRELY EMITTER-SIDE — WHICH THE QUEUE ENTRY SAID IT COULD NOT
    /// BE.</b> Its recipe read "the runtime must stop silently saturating, which no emitter-side choice can
    /// reach"; that followed from taking the only emitter lever to be the working SCALE. The actual lever is
    /// WHETHER TO QUANTIZE AT ALL, and using it makes this function's saturation correct as it stands:
    /// <list type="number">
    ///   <item><b>With a receiver</b> — <c>ReceiverContext.FloatLanding</c> quantizes at the receiver's own scale, so
    ///         a value that fits cannot saturate, and a value that does not raises the size error at the
    ///         landing (§2023:14.7.5 case 5: a native intermediate out of its implementor-defined range). <c>COMPUTE R = FUNCTION EXP(700)</c> into <c>PIC 9(31)</c> reports
    ///         SIZE ERROR, and no saturated value is stored silently.</item>
    ///   <item><b>With no receiver</b> — the render never reaches this function. §2023:15.4.1 leaves "the
    ///         characteristics and representation of the returned value" to the implementor under native
    ///         arithmetic, and WiseOwl COBOL's determination is that the float family's value IS a binary64; the
    ///         quantization exists only to land it in a fixed-point receiver, whose scale defines it. A relation
    ///         then compares natively (§2023:8.8.4.2.4) and the text channel renders through
    ///         <c>CobolFloat.Display</c>, which is what docs/CONFORMANCE.md already required.</item>
    /// </list>
    /// ⚠ So this function is NOT the place to add a raise. Doing so would convert an EC-SIZE-TRUNCATION that the
    /// capacity check already reports correctly into an EC-SIZE-OVERFLOW with different fatality, for no gain.
    /// What keeps the guarantee true for the Int128 working-scale landing that remains (the SDIDI intermediate,
    /// <c>ReceiverContext.WorkingScale</c>) is <c>FloatQuantizeHeadroomDriftTests</c>, which proves both invariants over
    /// every legal picture shape and fails if a caller hand-rolls the working scale again.
    /// </para>
    /// <para>⛔ THE LANDING ROUNDS ONCE AND NOTHING CUTS IT AFTERWARDS, WHATEVER THE FUNCTION'S CODOMAIN.
    /// A §15.x.4 returned-value rule bounds the RETURNED VALUE, the §2023:15.4
    /// "temporary elementary data item" (§2023:15.8.4 RV1: ACOS's "is greater than or equal to zero and less than or equal
    /// to π"; §2023:15.75.4 RV1: RANDOM's "is greater than or equal to zero and less than one"), and the binary64 this
    /// family returns is always inside it. What the RESULTANT IDENTIFIER receives is a different value, governed by
    /// §2023:14.9.8.4 GR2 ("stored, in conformance with the specifications in 14.6.8, Alignment and transfer of data into
    /// data items, 14.7.4, ROUNDED phrase, and 14.7.5, SIZE ERROR phrase and size error condition"): ROUNDED rounds the
    /// returned value to the nearest value the receiver can represent (§2023:14.7.4.3 GR4), which for ACOS(-1) at four places
    /// is 3.1416 > π, and a rounded value the receiver cannot hold is a size error (§2023:14.7.5 3)), never a value cut back
    /// inside the codomain. A codomain clamp here would return 3.1415 for <c>COMPUTE R ROUNDED = FUNCTION ACOS(-1)</c>
    /// while <c>FUNCTION ACOS(-1) + 0</c> stores 3.1416, and would turn RANDOM's size error into a silent 0.9999.</para>
    /// </remarks>
    /// <param name="checkedLanding">The LANDING's form (the same two-form rule as
    /// <c>CobolFloat.ToScaled</c> / <c>ToScaledUnchecked</c> and <c>CobolDec.ToUnscaledChecked</c> / <c>ToUnscaled</c>):
    /// <c>true</c> under ON SIZE ERROR / EC-SIZE checking, where a value past the carrier RAISES the size error
    /// (<see cref="CobolSizeError.BeyondCarrier"/>, EC-SIZE-TRUNCATION; saturating and leaving
    /// the receiver's capacity check to notice does not work for a receiver as wide as the carrier); <c>false</c> for the no-phrase store (§2023:14.6.13.1.3 GR8 — the receiver takes the
    /// LOW-ORDER digits of the result, the documented disposition), where a sentinel would have no check to expose it and
    /// its low digits would be stored as the answer (<c>COMPUTE X = FUNCTION EXP10(40)</c> stores 03715 in PIC 9(5)). An
    /// unchecked ±∞ lands as zero (no digits), exactly as the MOVE landing does. The §2023:14.7.4.3 GR7 PROHIBITED
    /// raise does not depend on it.</param>
    /// <param name="mode">⛔ THE STATEMENT'S ROUNDING DECISION, AND IT HAS NO DEFAULT ON PURPOSE.
    /// This quantizer is the ARITHMETIC channel's float→fixed landing; <c>CobolFloat.ToScaledUnchecked</c> is the
    /// MOVE channel's, and it has always taken the receiver's mode. While this one hard-coded
    /// <see cref="CobolRounding.NearestAwayFromZero"/>, ONE returned value landed TWO ways in ONE receiver —
    /// <c>MOVE FUNCTION SQRT(3) TO S</c> gave 1.732050807 into <c>PIC 9V9(9)</c> and
    /// <c>COMPUTE S = FUNCTION SQRT(3)</c> gave 1.732050808 — which §2023:15.4.1 forbids ("the returned value is the
    /// same for all instances of a given function within a single execution of the runtime element so long as the
    /// value and order of the arguments, the collating sequence, and the locale are unchanged", cite.py-verified),
    /// and the ROUNDED phrase was a no-op on the whole family. <c>ReceiverContext.FloatLanding</c> is the ONE
    /// emitter-side rule that chooses it: the resultant identifier's own mode for a final transfer
    /// (§2023:14.7.4.3 GR2 — "If the ROUNDED phrase is not specified, execution is as if ROUNDED MODE IS TRUNCATION
    /// had been specified"), TRUNCATION for a nested intermediate. A new call site must decide, not inherit.</param>
    [GeneratedCodeCallable]
    public static Int128 FromDouble(double d, int scale, CobolRounding mode, bool checkedLanding = false)
    {
        // ⛔ NO NaN SCREEN HERE. A NaN reaching this landing is a VALUE: a NaN argument the body carried
        // through (§2023:14.6.13.2 GR3 raised EC-DATA-NOT-FINITE at the argument's reference, or checking for it is off), and a
        // non-finite binary64 in a fixed-point landing stores zero (DOC-A.1-70), the CobolFloat.ToScaled* disposition below.
        // An argument-domain violation never arrives as a NaN: the renderer lands a domain row's result through RealResult
        // first, which turns the screen's NaN into the §2023:15.3 default (IntrinsicRenderer.DomainScreenedResult). Reading
        // every NaN as EC-ARGUMENT-FUNCTION here raised that condition for `COMPUTE N = FUNCTION ABS (X)`, X a NaN float item.
        //
        // ⛔ THE VALUE IS THE APPROXIMATION'S, AND ITS LANDING IS THE ONE EVERY OTHER CHANNEL TAKES. The
        // binary64 this family returns is an engine-produced APPROXIMATION, not a float item's content, so it lands by its
        // shortest round-trip decimal (CobolFloat.ToScaledApproximation*: CobolDec.FromApproximation, then the decimal
        // lane's one rounding and past-the-carrier disposition) - the value the operand lift beside an operator
        // (NumericRenderer.LiftApproximation) and a MOVE or numeric-edited landing of the same returned value read.
        // Landing the binary EXPANSION here stored 0.000000 for `COMPUTE R = FUNCTION EXP10(-6)` (9.99999999999999955E-7
        // truncated at six places) where `COMPUTE R = 0 + FUNCTION EXP10(-6)` stored 0.000001, one returned value
        // (§2023:15.4 - "a returned value in a temporary elementary data item") landing two ways.
        //
        // The form of the landing is still the STATEMENT's: checked raises past the carrier (never a saturated
        // sentinel), unchecked keeps the low-order digits. An infinity has no decimal and keeps the binary64
        // disposition (unchecked zero, checked the EC-SIZE-TRUNCATION raise).
        //
        // ⛔ ROUNDING MODE IS PROHIBITED is answered by the landing's own rounding decision (§2023:14.7.4.3 GR7: "If the
        // PROHIBITED phrase is specified, and the arithmetic value cannot be represented exactly in the resultant
        // identifier, the EC-SIZE-TRUNCATION exception condition is set to exist, the size error condition exists, and
        // the content of the resultant identifier is unchanged", cite.py-verified): a final transfer lands AT the
        // resultant identifier's scale, so the store's rescale is the identity and only this rounding sees the
        // discarded fraction (the unchecked form must not land the value truncated).
        return checkedLanding
            ? CobolFloat.ToScaledApproximation(d, scale, mode)
            : CobolFloat.ToScaledApproximationUnchecked(d, scale, mode);
    }

}
