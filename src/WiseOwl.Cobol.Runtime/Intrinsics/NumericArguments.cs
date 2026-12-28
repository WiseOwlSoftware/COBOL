// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Runtime.Intrinsics;

/// <summary>
/// The arguments of the numeric functions, one rule for every carrier (ISO §2023:15.3): the landing of an integer argument (type 6) on the
/// carrier a body takes, with the one integrality test; the check of an integer argument the compile-time screen left undecided; the
/// value domain a function's argument rule states (<see cref="ArgumentDomain"/>); and the routing of an exact argument to the body its
/// own carrier has.
/// </summary>
/// <remarks>
/// <para>One argument VALUE, one returned VALUE, whatever carries it. "The returned value is the same for all instances of a given
/// function … so long as the value and order of the arguments … are unchanged" (§2023:15.4.1, of the standard modes of arithmetic; under native
/// arithmetic the approximation is the implementor's, and Wise Owl COBOL's keeps the same rule), so 17.25 in a FLOAT-LONG item, in a fixed-point item, written as a literal or
/// selected by MAX gives one result. A binary64 argument takes the binary64 body and an exact one the exact-intake
/// body, whose last bit can be another, so two rules join them:
/// <list type="bullet">
/// <item>an exact argument whose value is a binary64 takes the binary64 body (<see cref="IsBinary64(CobolDec, out double)"/>):
/// nothing was lost in narrowing it, which is all the exact-intake body is for;</item>
/// <item>an argument whose form only the run time knows (<see cref="CobolExact"/>, a value selected among fixed-point and
/// floating-point arguments) takes the body its value has on its own carrier (<see cref="OfExact"/>): a floating-point item's
/// content the binary64 body, never its 34-digit image, which for 1.0E300 is another angle.</item>
/// </list>
/// ATAN needs neither: it narrows every argument to the one binary64 nearest it. SQRT needs neither: every body returns the binary64 nearest
/// the root of its argument. LOG and LOG10 need the second only:
/// about an exact x − 1 that is a binary64 their formulation is the binary64 body's.</para>
/// </remarks>
[GeneratedCodeCallable]
public static class NumericArguments
{
    // ── The landing of an integer argument ───────────────────────────────────────────────────────────────────────────────

    /// <summary>
    /// The §2023:15.3 integer-argument landing: the one place a wide intrinsic argument narrows
    /// to the <c>long</c> the integer bodies take. A bare <c>(long)(…)</c> cast over an
    /// <c>Int128</c>-typed expression would not do: <c>RoslynBackend</c> sets no <c>checkOverflow</c>, so that cast wraps
    /// modulo 2⁶⁴, silently, and before the function's own range guard can see the value.
    /// <para>
    /// The guard inside <c>DateTimeFunctions.IntegerOfDay</c> (§2023:15.5.2; a year above 1600, at most 9999 from 2002, and a day 1..366) is correct but
    /// would be unreachable behind a bare cast: <c>FUNCTION INTEGER-OF-DAY(P * 100 + 62)</c> with <c>P PIC 9(18) VALUE 184467440737115466</c>
    /// evaluates 18446744073711546662, which is 2⁶⁴ + 1995046, so the cast would deliver 1995046 and the function
    /// would answer 143951, a plausible date, from an argument nineteen orders of magnitude away, with NO
    /// EC-ARGUMENT-FUNCTION even under enabled checking.
    /// </para>
    /// <para>
    /// The narrowing is shared by many renderer arms and functions, so it is one landing: a value the receiving body
    /// cannot represent is an incorrect argument (§2023:15.3), and the place to say so is where the narrowing happens.
    /// </para>
    /// <para>With checking off the function still answers with its documented result for a broken argument rule (DOC-A.1-90), so the
    /// value handed on is the carrier's extreme of the argument's sign (<see cref="PastTheFunction"/>), which every body behind this
    /// landing refuses by its own range rule; a 0 would be a valid argument to some (<c>YEAR-TO-YYYY (5 0 2000)</c> is 1905).</para></summary>
    /// <param name="v">The value of the argument.</param>
    [GeneratedCodeCallable]
    public static long IntegerArg(Int128 v) =>
        v >= long.MinValue && v <= long.MaxValue
            ? (long)v
            : PastTheFunction(v < 0, $"{v}");

    /// <summary>The one refusal of an integer argument whose magnitude no body behind <see cref="IntegerArg"/> can take: the condition
    /// with the argument's own value, and then the extreme of its sign, for the body to refuse.</summary>
    private static long PastTheFunction(bool negative, string shown)
    {
        RunUnit.Current.Exceptions.Arguments.ArgumentError(
            $"the intrinsic integer argument {shown} is outside the range the function can represent ({RunUnit.Current.Exceptions.EditionRule("§1989:A.2.2 p3", "ISO §2023:15.3")})");
        return negative ? long.MinValue : long.MaxValue;
    }

    // ── The §2023:15.3 TYPE-6 integrality rule, one predicate, one RAISE site, every carrier ──────
    // §2023:15.3 type 6: "An arithmetic expression that will always result in an integer value or an integer data item
    // shall be specified", and the closing paragraph of §2023:15.3 makes a value the function's argument rules do not
    // admit an "incorrect value for that argument": the EC-ARGUMENT-FUNCTION exception condition is set to exist,
    // and "if … checking for EC-ARGUMENT-FUNCTION is not enabled, the implementor defines the result of the
    // function reference". The compile-time screen (IntrinsicArgumentRules) can only refuse an argument that is
    // provably not always integral and fails open on everything else, so the VALUE is the rule's real test: an
    // argument that is an integer is an integer exactly (docs/conformance DOC-A.1-124, the one definition the
    // subscript, reference-modification and SET-index intakes use, CobolNum.HasFraction, a subscript or
    // reference-modification bound that is an expression or a float item is tested on its own carrier before it is
    // stored, CobolPosition<PositionUse.Subscript>.Value / CobolPosition<PositionUse.RefMod>.Value), never a rounded or truncated copy. A truncating intake would drop the fraction silently on every carrier, so
    // FACTORIAL(X / 2 + 1) with X = 5 would answer FACTORIAL(3) with no condition even under enabled checking.
    // Wise Owl COBOL's determination for the unchecked result is the truncated integer (the lenient continue
    // CobolNum.PositionOf documents for the same rule at a subscript), so checking off changes nothing a program
    // could observe beyond the missing condition; checking on raises it, fatal, per Table 13.

    /// <summary>An infinity or a NaN is the value of no integer, whatever the function admits (§2023:15.3 AR6), so every intake refuses it here
    /// with EC-ARGUMENT-FUNCTION. With checking off the function still answers with its documented result for a broken argument rule
    /// (DOC-A.1-90), so the intake hands on <paramref name="refused"/>, which the arm that takes the argument chose: a value for which the
    /// function gives that result. Most functions refuse a negative integer by a rule of their own; MOD answers 0 for a dividend or a divisor
    /// of 0, and FIND-STRING 0 once more matches are ignored than there are.</summary>
    private static long NoInteger(double v, long refused)
    {
        RunUnit.Current.Exceptions.Arguments.ArgumentError(
            $"the intrinsic integer argument {v} is not the value of any integer ({RunUnit.Current.Exceptions.EditionRule("§1989:A.2.2 AR4", "ISO §2023:15.3")})");
        return refused;
    }

    /// <summary>The one raise site of the §2023:15.3 type-6 integrality rule. <paramref name="fractional"/> is the
    /// carrier's own exact test of "the value has a nonzero digit right of the decimal point"; the value is shown
    /// as its plain decimal text, built only on the failing path.</summary>
    private static void RequireIntegral(bool fractional, Func<string> shown)
    {
        if (fractional)
            RunUnit.Current.Exceptions.Arguments.ArgumentError(
                $"the intrinsic integer argument {shown()} is not an integer ({RunUnit.Current.Exceptions.EditionRule("§1989:A.2.2 AR4", "ISO §2023:15.3 AR6")} — an integer "
                + "argument shall have an integral value; DOC-A.1-124)");
    }

    /// <summary>A scaled fixed-point integer argument's value, de-scaled to scale 0 with the §2023:15.3 type-6
    /// integrality test applied to the exact value (<see cref="CobolNum.HasFraction(Int128, int)"/>). A negative scale is a
    /// trailing-P item whose value is the stored digits times 10^|scale|; a product the Int128 carrier cannot
    /// form is past every integer argument's range (the §2023:15.3 incorrect-value path, default 0).</summary>
    private static Int128 IntegerValue(Int128 unscaled, int scale)
    {
        if (scale > 0)
        {
            RequireIntegral(CobolNum.HasFraction(unscaled, scale), () => NumericText.PlainValue(unscaled, scale));
            return CobolNum.WholePart(unscaled, scale);
        }
        if (scale < 0 && unscaled != 0)
        {
            if (!CobolNum.WideningFits(unscaled, -scale))
            {
                RunUnit.Current.Exceptions.Arguments.ArgumentError(
                    $"the intrinsic integer argument {unscaled}E{-scale} is outside the range the function can represent ({RunUnit.Current.Exceptions.EditionRule("§1989:A.2.2 p3", "ISO §2023:15.3")})");
                return 0;
            }
            return unscaled * Pow10.AsWide(-scale);
        }
        return unscaled;
    }

    /// <summary>The SDIDI operand's value at scale 0 with the same integrality test (<see cref="CobolDec.HasFraction"/>);
    /// a magnitude past the Int128 intermediate is EC-SIZE-OVERFLOW (A.1 item 179, the landing's own answer).</summary>
    private static Int128 IntegerValue(CobolDec v)
    {
        RequireIntegral(v.HasFraction, () => v.ToDouble().ToString("R", System.Globalization.CultureInfo.InvariantCulture));
        return v.TruncatedInteger();
    }

    /// <summary>The binary64 operand's integrality test: a finite value is an integer exactly when it equals its
    /// own truncation (COMP-2 <c>2.0</c> is, <c>2 + 1.0E-10</c> is not). ±∞ and NaN are not fractional, they are
    /// out of every range, which each landing's own guard answers.</summary>
    private static void RequireIntegralReal(double v) =>
        RequireIntegral(CobolNum.HasFraction(v),
            () => v.ToString("R", System.Globalization.CultureInfo.InvariantCulture));

    /// <summary>The scaled-operand intake for a bounded (<c>long</c>) integer argument: <see cref="IntegerArg(Int128)"/>
    /// behind the §2023:15.3 type-6 integrality test. Scale 0 needs no test and takes <see cref="IntegerArg(Int128)"/> itself.</summary>
    /// <param name="unscaled">The value of the argument, unscaled: the digits without the decimal point.</param>
    /// <param name="scale">The number of fraction digits of the argument; below zero for the positions of a trailing
    /// P.</param>
    [GeneratedCodeCallable]
    public static long IntegerArgScaled(Int128 unscaled, int scale) =>
        scale < 0 && !CobolNum.WideningFits(unscaled, -scale)
            ? PastTheFunction(unscaled < 0, $"{unscaled}E{-scale}")
            : IntegerArg(IntegerValue(unscaled, scale));

    /// <summary>The SDIDI-operand intake for a bounded integer argument (see <see cref="IntegerArgScaled"/>).</summary>
    /// <param name="v">The value of the argument.</param>
    [GeneratedCodeCallable]
    public static long IntegerArgDec(CobolDec v)
    {
        double magnitude = v.ToDouble();   // far past a long the SDIDI's integer may be past Int128 too, which the narrowing never needs
        if (magnitude is > -1e19 and < 1e19) return IntegerArg(IntegerValue(v));
        RequireIntegral(v.HasFraction, () => magnitude.ToString("R", System.Globalization.CultureInfo.InvariantCulture));
        return PastTheFunction(magnitude < 0, magnitude.ToString("R", System.Globalization.CultureInfo.InvariantCulture));
    }

    /// <summary>The scaled-operand intake for a TOTAL (<c>Int128</c>) integer argument, no narrowing, therefore no
    /// range raise point, but the same integrality test (§2023:15.90.3 AR1 / §2023:15.91.3 AR1 / §2023:15.37.3 AR3 / §2023:15.75.3 AR2 all
    /// still require an INTEGER; they place no constraint on its magnitude).</summary>
    /// <param name="unscaled">The value of the argument, unscaled: the digits without the decimal point.</param>
    /// <param name="scale">The number of fraction digits of the argument; below zero for the positions of a trailing
    /// P.</param>
    [GeneratedCodeCallable]
    public static Int128 IntegerArgWideScaled(Int128 unscaled, int scale) => IntegerValue(unscaled, scale);

    /// <summary>The SDIDI-operand intake for a TOTAL integer argument (see <see cref="IntegerArgWideScaled"/>); <paramref name="refused"/> is
    /// <see cref="NoInteger"/>'s.</summary>
    /// <param name="v">The value of the argument.</param>
    /// <param name="refused">The value answered for an argument that is infinite or no number.</param>
    [GeneratedCodeCallable]
    public static Int128 IntegerArgWideDec(CobolDec v, long refused) =>
        v.IsNonFinite ? NoInteger(v.ToDouble(), refused) : IntegerValue(v);

    /// <summary>The SDIDI operand at a §2023:15.3 type-6 position as its integer ON the SDIDI: the same integrality test
    /// (<see cref="CobolDec.HasFraction"/>; with checking off the fraction truncates toward zero, DOC-A.1-124) and no
    /// landing on any narrower carrier. An SDIDI holds 34 significant digits at ANY exponent, so its integer can lie far
    /// past <c>Int128</c> (MOD(10 ** 40, 3), MOD(A ** 3, B) of a 15-digit A); landing it there
    /// is EC-SIZE-OVERFLOW for a value the function's own SDIDI body evaluates exactly.</summary>
    /// <param name="v">The value of the argument.</param>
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

    /// <summary>The <see cref="IntegerArg(Int128)"/> twin for a floating-point argument, a distinct NAME rather
    /// than an overload, deliberately: an integer literal converts implicitly to both <c>Int128</c> and
    /// <c>double</c>, so an overload pair would make <c>FUNCTION FACTORIAL(5)</c> a CS0121 ambiguity. That exact
    /// collision is documented on <see cref="NumericFunctions"/> and it broke six corpus programs once.
    /// <para>Reached by every bounded integer argument whose operand is floating-point: the §2023:15.3 type-6
    /// integrality test applies to it like any other carrier's.</para></summary>
    /// <param name="v">The value of the argument.</param>
    [GeneratedCodeCallable]
    public static long IntegerArgReal(double v)
    {
        RequireIntegralReal(v);
        return double.IsFinite(v) && v > -9.2e18 && v < 9.2e18
            ? (long)Math.Truncate(v)
            : PastTheFunction(v < 0, $"{v}");
    }

    /// <summary>The wide floating-point twin of <see cref="IntegerArgReal"/>, the Int128-carrier intake for the
    /// §15 integer arguments whose domain exceeds <c>long</c>: BOOLEAN-OF-INTEGER's argument-1 (§2023:15.13.3 AR1
    /// admits any positive integer, and the bit configuration of a value at or above 2⁶³ is legal and
    /// representable). The range guard is
    /// 1.7e38, below <c>Int128.MaxValue</c>, so the boundary value cannot slip through
    /// the cast (the same argument as for the long landing, here at the wide carrier). <paramref name="refused"/> is
    /// <see cref="NoInteger"/>'s, for a finite value past the carrier too.</summary>
    /// <param name="v">The value of the argument.</param>
    /// <param name="refused">The value answered for an argument that is infinite or no number.</param>
    [GeneratedCodeCallable]
    public static Int128 IntegerArgWideReal(double v, long refused)
    {
        if (!double.IsFinite(v)) return NoInteger(v, refused);
        RequireIntegralReal(v);
        if (v > -1.7e38 && v < 1.7e38) return (Int128)Math.Truncate(v);
        RunUnit.Current.Exceptions.Arguments.ArgumentError(
            $"the intrinsic integer argument {v} is outside the range the function can represent ({RunUnit.Current.Exceptions.EditionRule("§1989:A.2.2 p3", "ISO §2023:15.3")})");
        return refused;
    }

    /// <summary>
    /// The CLAMPING BINARY64 intake of a TOTAL INTEGER argument whose function answers the same past a bound: the
    /// integer the operand holds, on the <c>Int128</c> carrier, clamped past it instead of raised.
    /// Its members are TEST-DATE-YYYYMMDD / TEST-DAY-YYYYDDD argument-1 (§2023:15.90.4 RV1a / §2023:15.91.4 RV1a, a
    /// catch-all verdict) and FIND-STRING argument-3 (§2023:15.37.4 RV2/r3, 0 once every match is ignored); the renderer
    /// emits it from <c>IntrinsicRenderer.IntArgWideSaturating</c> alone.
    /// </summary>
    /// <param name="v">The value of the argument.</param>
    /// <param name="refused">The value answered for an argument that is infinite or no number.</param>
    /// <remarks>
    /// A clamp answers for a different INTEGER, so it is wrong for every function whose value depends on its argument's
    /// value: MOD(1.0E39, 7) would answer 1 through it, where the operand's integer answers 5. Such an argument
    /// takes <see cref="IntegerArgExact"/>, which keeps the value.
    /// The integrality test is the one every carrier shares (<see cref="RequireIntegralReal"/>): with
    /// EC-ARGUMENT-FUNCTION checking off a fraction truncates toward zero (docs/conformance DOC-A.1-124). A finite
    /// magnitude inside the carrier converts exactly; a larger one saturates to the extreme of its sign:
    /// verdict-preserving for these members only, whose answer past the bound they state depends on being outside it,
    /// never on how far. The 1.7e38 bound is below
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
    /// <see cref="IntegerArgWideDec"/> would make the total <c>FUNCTION TEST-DATE-YYYYMMDD(10 ** 40)</c> a fatal
    /// EC-SIZE-OVERFLOW under ARITHMETIC IS STANDARD-DECIMAL, where §2023:15.90.4 RV1a answers 1.
    /// The integrality test is the one every carrier shares. A magnitude inside ±1.7e38 is the exact integer, and a larger
    /// one saturates to the extreme of its sign. That is verdict-preserving here, and only here.</summary>
    /// <param name="v">The value of the argument.</param>
    /// <param name="refused">The value answered for an argument that is infinite or no number.</param>
    [GeneratedCodeCallable]
    public static Int128 IntegerArgSaturatingDec(CobolDec v, long refused)
    {
        if (v.IsNonFinite) return NoInteger(v.ToDouble(), refused);
        RequireIntegral(v.HasFraction, () => v.ToDouble().ToString("R", System.Globalization.CultureInfo.InvariantCulture));
        double d = v.ToDouble();
        return d >= 1.7e38 ? Int128.MaxValue : d <= -1.7e38 ? Int128.MinValue : v.TruncatedInteger();
    }

    /// <summary>§2023:15.3 type 6 on the exact wide carrier: the argument's integer at scale 0, behind the same integrality test every
    /// carrier's intake applies (<see cref="RequireIntegral"/>; with checking off the fraction truncates toward zero,
    /// DOC-A.1-124). The integer stays wide, so MOD and REM see every digit of a 39-digit dividend.</summary>
    /// <param name="v">The value of the argument, unscaled: the digits without the decimal point.</param>
    /// <param name="scale">The number of fraction digits of the argument; below zero for the positions of a trailing
    /// P.</param>
    [GeneratedCodeCallable]
    public static CobolWide IntegerArgWide(CobolWide v, int scale)
    {
        CobolWide integer = IntegerPart(v, scale, out CobolWide fraction);
        RequireIntegral(fraction.Sign != 0, () => v.ToDouble(scale).ToString("R", System.Globalization.CultureInfo.InvariantCulture));
        return integer;
    }

    /// <summary>The value at <paramref name="scale"/> cut to an integer toward zero, with the cut fraction (the dividend's sign).
    /// A non-positive scale is already an integer: the trailing P positions are multiplied in. A value whose scale has a power of ten past the wide
    /// form is all fraction: every value of the form is below that power.</summary>
    internal static CobolWide IntegerPart(CobolWide v, int scale, out CobolWide fraction)
    {
        if (scale <= 0)
        {
            fraction = default;
            return CobolWide.Up(v, -scale);
        }
        if (CobolWide.TryUp(OneWide, scale, out CobolWide unit)) return CobolWide.DivRem(v, unit, out fraction);
        fraction = v;
        return default;
    }

    /// <summary>§2023:15.3 type 6 on an exact value whose scale only the run time knows (<see cref="CobolExact"/>): the
    /// wide arm of <see cref="IntegerArgWide"/> for a value on the wide form, <see cref="IntegerArgUnboundedDec"/> for one the SDIDI
    /// carries, so the integer keeps every digit the value has and the one integrality test applies to both.</summary>
    /// <param name="v">The value of the argument.</param>
    /// <remarks>A value at a scale of 0 or less is an integer already and is its own integer, even where its digits written out pass
    /// the wide form (<c>P * 1.0E40</c>), which <see cref="CobolExact.TryWide"/> cannot write and whose image would round it. An infinity or a
    /// NaN is no integer (<see cref="NoInteger"/>): it is refused and handed on as it is, since this form can hold it, and each body
    /// that takes an integer on this form gives its documented result for it.</remarks>
    [GeneratedCodeCallable]
    public static CobolExact IntegerArgExact(CobolExact v) =>
        v.IsNonFinite(out double nonFinite) ? RefusedExact(v, nonFinite)
        : v.Scale <= 0 ? v.WithPrecision(0)
        : v.TryWide(out CobolWide wide, out int scale)
            ? CobolExact.FromWide(IntegerArgWide(wide, scale), 0)
            : v.IsBig ? BigIntegerArg(v)
            : CobolExact.FromDec(IntegerArgUnboundedDec(v.Image), 0);

    private static CobolExact RefusedExact(CobolExact v, double nonFinite)
    {
        NoInteger(nonFinite, 0);
        return v;
    }

    /// <summary>§2023:15.3 type 6 on a value past the wide form: its integer on the arbitrary-precision form behind the same
    /// integrality test, so <c>MOD (P * P + 1, 1000)</c> of a 39-digit P sees all 78 digits of its dividend.</summary>
    private static CobolExact BigIntegerArg(CobolExact v)
    {
        CobolExact integer = v.IntegerPartBig(floor: false, out bool fraction);
        RequireIntegral(fraction, () => v.ToDouble().ToString("R", System.Globalization.CultureInfo.InvariantCulture));
        return integer;
    }

    // ── The run-time check of an integer argument the compile-time screen left undecided ───────────────────
    // The type 6 screen refuses an arithmetic-expression argument only when it can name a value of the operands at which the
    // expression is not an integer, and accepts one it neither proves nor refutes (S2 - FUNCTION MAX (S2), FUNCTION ORD (A) / 2):
    // the absence of a proof is never a refusal, because a program whose expression does always result in an integer is
    // conforming (§2023:4.2.2; §1985:I.1.5.2). Such an argument is checked here, before its intake, and the check names the function,
    // the argument and the value. From COBOL-2002 a value that is not an integer is an incorrect argument (§2023:15.3 AR14:
    // EC-ARGUMENT-FUNCTION, fatal, under the edition's checking rules; with checking off the intake's truncated integer is the
    // result the implementor defines, DOC-A.1-124). COBOL-85 has no exception conditions; the result is undefined (§1985:I.1.6), and
    // the Correction Amendment's clarification "allows an implementation of amended third Standard COBOL to terminate processing"
    // (§1993:p.B-46), so there the run unit is terminated (docs/conformance D-INTEGER-ARGUMENT-SCREEN). Which of the two a breach
    // takes is not this check's to decide: it is the activation's edition, read by the one answer to every broken argument rule,
    // ArgumentExceptions.ArgumentError. The emitter renders the check only for an undecided argument
    // (TypeSixClassifier.NeedsRunTimeIntegerCheck), so a proven or literal argument carries no test it cannot fail.

    /// <summary>The check of an undecided fixed-point integer argument at its own scale; the value is returned unchanged.</summary>
    /// <param name="unscaled">The value of the argument, unscaled: the digits without the decimal point.</param>
    /// <param name="scale">The number of fraction digits of the argument; below zero for the positions of a trailing
    /// P.</param>
    /// <param name="function">The name of the function, for the message.</param>
    /// <param name="argument">The ordinal number of the argument in the function's list, from 1, for the message.</param>
    [GeneratedCodeCallable]
    public static Int128 CheckedIntegerArgumentScaled(Int128 unscaled, int scale, string function, int argument)
    {
        if (scale > 0 && CobolNum.HasFraction(unscaled, scale))
            NotAnIntegerArgument(function, argument, NumericText.PlainValue(unscaled, scale));
        return unscaled;
    }

    /// <summary>The check of an undecided SDIDI integer argument (see <see cref="CheckedIntegerArgumentScaled"/>).</summary>
    /// <param name="v">The value of the argument.</param>
    /// <param name="function">The name of the function, for the message.</param>
    /// <param name="argument">The ordinal number of the argument in the function's list, from 1, for the message.</param>
    [GeneratedCodeCallable]
    public static CobolDec CheckedIntegerArgumentDec(CobolDec v, string function, int argument)
    {
        if (v.HasFraction)
            NotAnIntegerArgument(function, argument,
                v.ToDouble().ToString("R", System.Globalization.CultureInfo.InvariantCulture));
        return v;
    }

    /// <summary>The check of an undecided binary64 integer argument (see <see cref="CheckedIntegerArgumentScaled"/>).</summary>
    /// <param name="v">The value of the argument.</param>
    /// <param name="function">The name of the function, for the message.</param>
    /// <param name="argument">The ordinal number of the argument in the function's list, from 1, for the message.</param>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double CheckedIntegerArgumentReal(double v, string function, int argument)
    {
        if (CobolNum.HasFraction(v))
            NotAnIntegerArgument(function, argument, v.ToString("R", System.Globalization.CultureInfo.InvariantCulture));
        return v;
    }

    /// <summary>The check of an undecided integer argument on the exact wide carrier at <paramref name="scale"/>.</summary>
    /// <param name="v">The value of the argument, unscaled: the digits without the decimal point.</param>
    /// <param name="scale">The number of fraction digits of the argument; below zero for the positions of a trailing
    /// P.</param>
    /// <param name="function">The name of the function, for the message.</param>
    /// <param name="argument">The ordinal number of the argument in the function's list, from 1, for the message.</param>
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
    /// <param name="v">The value of the argument.</param>
    /// <param name="function">The name of the function, for the message.</param>
    /// <param name="argument">The ordinal number of the argument in the function's list, from 1, for the message.</param>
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

    /// <summary>The one raise site of the check: the message names the function, the argument and its value, and the breach takes the
    /// one path every broken argument rule takes, <see cref="ArgumentExceptions.ArgumentError"/>: at COBOL-85
    /// the run unit is terminated; from COBOL-2002 it is EC-ARGUMENT-FUNCTION (fatal when checking is enabled, otherwise the intake
    /// that follows truncates). The rule the message cites is the activation's edition's: §1989:A.2.2 AR4 ("An arithmetic expression
    /// which will always result in an integer value must be specified") at COBOL-85, §2023:15.3 AR6 and AR14 after it.</summary>
    private static void NotAnIntegerArgument(string function, int argument, string value) =>
        RunUnit.Current.Exceptions.Arguments.ArgumentError($"FUNCTION {function} argument-{argument} is {value}, which is not an integer"
            + $" ({RunUnit.Current.Exceptions.EditionRule("§1989:A.2.2 AR4", "ISO §2023:15.3 AR6")})");

    // ── The argument-1 VALUE domains (ISO §2023:15.3 AR14) ────────────────────────────────────────

    /// <summary>The rational bounds a §15.x.3 "The value of argument-1 shall be …" rule states for the §2023:15.4.1
    /// binary64 family: the whole set, read off the standard (<c>IntrinsicArgumentDomainDriftTests</c> keeps the
    /// catalog's <c>Domain</c> column equal to it).</summary>
    [GeneratedCodeCallable]
    public enum ArgumentDomain
    {
        /// <summary>[−1, +1]: ACOS §2023:15.8.3 AR2, ASIN §2023:15.10.3 rule 2.</summary>
        ClosedUnit,
        /// <summary>[0, ∞): SQRT §2023:15.84.3 AR2 ("zero or positive"), ANNUITY §2023:15.9.3 rule 2.</summary>
        NonNegative,
        /// <summary>(0, ∞): LOG §2023:15.55.3 AR2, LOG10 §2023:15.56.3 AR2 ("greater than zero").</summary>
        Positive,
        /// <summary>(−1, ∞): PRESENT-VALUE §2023:15.74.3 AR2 ("greater than −1").</summary>
        AboveMinusOne,
    }

    /// <summary>The one argument-domain screen of the binary64 family, and it runs on the exact operand, before the
    /// binary64 conversion. §2023:15.3 AR14: "If the evaluation of an argument results in an incorrect
    /// value for that argument … the EC-ARGUMENT-FUNCTION exception condition is set to exist", a rule about the
    /// argument's value, and the binary64 the body computes on is not that value. Deciding it
    /// after the conversion is partial two ways: ACOS/ASIN by the NaN <c>Math.Acos</c> returns past ±1,
    /// SQRT/LOG/LOG10 by an explicit test on the double. A correctly-rounded conversion moves a value
    /// across a bound: <c>1.000000000000000001</c> (PIC 9V9(18), held exactly) becomes 1.0, so under armed checking
    /// <c>ASIN</c> would answer π/2 and raise nothing; <c>-0.99999999999999999999</c> becomes −1.0, so PRESENT-VALUE
    /// would raise on a legal rate; an SDIDI's <c>ToDouble</c> underflows a tiny negative to −0.0, which SQRT's
    /// <c>x &lt; 0</c> would admit. So each carrier is screened on its own terms: an exact scaled integer
    /// (<see cref="DomainScaled"/>), the SDIDI (<see cref="DomainDec"/>), or a value that is a binary64 already,
    /// a float operand, whose double is its exact value (<see cref="DomainReal"/>).</summary>
    /// <param name="unscaled">The value of the argument, unscaled: the digits without the decimal point.</param>
    /// <param name="scale">The number of fraction digits of the argument; below zero for the positions of a trailing
    /// P.</param>
    /// <param name="domain">The values the function admits.</param>
    /// <param name="function">The name of the function, for the message.</param>
    /// <param name="rule">The clause that states the domain, for the message.</param>
    /// <returns>The binary64 the body computes on; when the argument is outside the domain, the condition is
    /// raised (fatal under checking) and NaN is returned, so the body's result is NaN and <see cref="NumericResults.RealResult"/>,
    /// which the renderer wraps around every domain row's result and no other, hands back the §2023:15.3
    /// documented default exactly as for every other rejected argument.</returns>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double DomainScaled(Int128 unscaled, int scale, ArgumentDomain domain, string function, string rule) =>
        Admits(domain, CompareScaled(unscaled, scale, -1), (int)Int128.Sign(unscaled),
               CompareScaled(unscaled, scale, 1))
            ? CobolFloat.ScaledToDouble(unscaled, scale)
            : DomainViolation(domain, function, rule);

    /// <inheritdoc cref="DomainScaled"/>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double DomainDec(CobolDec value, ArgumentDomain domain, string function, string rule) =>
        AdmitsDec(value, domain) ? value.ToDouble() : DomainViolation(domain, function, rule);

    /// <summary>The same screen as <see cref="DomainDec"/> (one predicate, <see cref="AdmitsDec"/>) for a body
    /// that takes its argument on the SDIDI carrier without narrowing (the renderer's
    /// <c>Binary64Intake</c>). It returns the admitted value itself rather than its binary64,
    /// because the SDIDI reaches 10^±6144 and binary64 does not: <c>DomainDec</c>'s <c>ToDouble</c> would turn the
    /// legal argument 10^−400 into +0.0, and LOG10 of it into −∞ where §2023:15.56.4 RV1 requires −400. A rejected
    /// argument raises exactly as <c>DomainDec</c> does and comes back <c>null</c> (the carrier's NaN) which the
    /// body turns into the NaN every rejected argument becomes on its way to the §2023:15.3 default.</summary>
    /// <param name="value">The value of the argument.</param>
    /// <param name="domain">The values the function admits.</param>
    /// <param name="function">The name of the function, for the message.</param>
    /// <param name="rule">The clause that states the domain, for the message.</param>
    [GeneratedCodeCallable]
    public static CobolDec? DomainDecAdmitted(CobolDec value, ArgumentDomain domain, string function, string rule)
    {
        if (AdmitsDec(value, domain)) return value;
        DomainViolation(domain, function, rule);
        return null;
    }

    /// <inheritdoc cref="DomainScaled"/>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double DomainReal(double value, ArgumentDomain domain, string function, string rule) =>
        AdmitsReal(value, domain) ? value : DomainViolation(domain, function, rule);

    /// <summary>The same argument-1 domain screen as <see cref="DomainDecAdmitted"/> (one predicate, <see cref="Admits"/>) over
    /// an exact wide operand: the admitted value itself, or <c>null</c> after the condition is raised.</summary>
    /// <param name="value">The value of the argument, unscaled: the digits without the decimal point.</param>
    /// <param name="scale">The number of fraction digits of the argument; below zero for the positions of a trailing
    /// P.</param>
    /// <param name="domain">The values the function admits.</param>
    /// <param name="function">The name of the function, for the message.</param>
    /// <param name="rule">The clause that states the domain, for the message.</param>
    [GeneratedCodeCallable]
    public static CobolWide? DomainWideAdmitted(CobolWide value, int scale, ArgumentDomain domain, string function, string rule)
    {
        if (Admits(domain, Math.Sign(CobolWide.Compare(value, scale, MinusOneWide, 0)), value.Sign,
                Math.Sign(CobolWide.Compare(value, scale, OneWide, 0))))
            return value;
        DomainViolation(domain, function, rule);
        return null;
    }

    /// <summary>The same argument-1 domain screen as <see cref="DomainDecAdmitted"/> (one predicate, <see cref="Admits"/>) over
    /// an exact operand of any form: the admitted value itself, or <c>null</c> after the condition is raised.</summary>
    /// <param name="value">The value of the argument.</param>
    /// <param name="domain">The values the function admits.</param>
    /// <param name="function">The name of the function, for the message.</param>
    /// <param name="rule">The clause that states the domain, for the message.</param>
    [GeneratedCodeCallable]
    public static CobolExact? DomainExactAdmitted(CobolExact value, ArgumentDomain domain, string function, string rule)
    {
        if (AdmitsExact(value, domain)) return value;
        DomainViolation(domain, function, rule);
        return null;
    }

    /// <summary>The same screen for a body that screens its own exact argument-1 (ANNUITY and PRESENT-VALUE, whose lead stays one element of
    /// the exact argument list): whether the value is admitted, after the condition is raised for one that is not. The body supplies the rule of
    /// each edition (<see cref="ExceptionEngine.EditionRule"/>), read only for a breach.</summary>
    internal static bool Admitted(CobolExact value, ArgumentDomain domain, string function, string rule1985, string later)
    {
        if (AdmitsExact(value, domain)) return true;
        DomainViolation(domain, function, RunUnit.Current.Exceptions.EditionRule(rule1985, later));
        return false;
    }

    private static bool AdmitsExact(CobolExact value, ArgumentDomain domain) =>
        value.TryBinary64(out double d) ? AdmitsReal(d, domain)
            : Admits(domain, CobolExact.Compare(value, MinusOneExact), value.Sign, CobolExact.Compare(value, OneExact));

    private static bool AdmitsDec(CobolDec value, ArgumentDomain domain) =>
        Admits(domain, Math.Sign(CobolDec.Compare(value, MinusOneDec)), Math.Sign(value.Sig.CompareTo(Int128.Zero)),
               Math.Sign(CobolDec.Compare(value, OneDec)));

    private static bool AdmitsReal(double value, ArgumentDomain domain) =>
        !double.IsNaN(value) && Admits(domain, value.CompareTo(-1d), Math.Sign(value), value.CompareTo(1d));

    internal static readonly CobolDec OneDec = CobolDec.From(1, 0);
    private static readonly CobolDec MinusOneDec = CobolDec.From(-1, 0);

    internal static readonly CobolWide OneWide = CobolWide.From(1);
    private static readonly CobolWide MinusOneWide = CobolWide.From(-1);

    private static readonly CobolExact OneExact = CobolExact.From(1, 0);
    private static readonly CobolExact MinusOneExact = CobolExact.From(-1, 0);

    /// <summary>The domain decided from the argument's sign against −1, 0 and +1: the only bounds the rules state.</summary>
    private static bool Admits(ArgumentDomain domain, int vsMinusOne, int vsZero, int vsOne) => domain switch
    {
        ArgumentDomain.ClosedUnit => vsMinusOne >= 0 && vsOne <= 0,
        ArgumentDomain.NonNegative => vsZero >= 0,
        ArgumentDomain.Positive => vsZero > 0,
        ArgumentDomain.AboveMinusOne => vsMinusOne > 0,
        _ => throw new ArgumentOutOfRangeException(nameof(domain), domain, "no such argument domain"),
    };

    /// <summary>sign(<c>unscaled × 10^−scale</c> − <paramref name="bound"/>) for a bound of ±1, exactly: against
    /// 10^scale when the scale is non-negative (a magnitude past 10^38 at scale ≥ 39 is below 1); a negative scale
    /// is an integer multiple of ten, so only zero lies inside (−10, 10).</summary>
    private static int CompareScaled(Int128 unscaled, int scale, int bound)
    {
        if (scale < 0) return unscaled == 0 ? -bound : Math.Sign(unscaled.CompareTo(Int128.Zero));
        if (scale > 38) return -bound;
        Int128 unit = Pow10.AsWide(scale);
        return Math.Sign(unscaled.CompareTo(bound > 0 ? unit : -unit));
    }

    /// <summary>The breach of a domain screen. <paramref name="rule"/> is the rule as the message prints it, chosen and designated by
    /// the compiler for the compilation's edition (<c>IntrinsicRenderer.DomainRuleCited</c>: <c>§1989:A.2.5.3 AR2</c> at COBOL-85,
    /// <c>ISO §2023:15.8.3 AR2</c> after it).</summary>
    private static double DomainViolation(ArgumentDomain domain, string function, string rule)
    {
        RunUnit.Current.Exceptions.Arguments.ArgumentError($"{function} argument-1 shall be {domain switch
        {
            ArgumentDomain.ClosedUnit => "greater than or equal to -1 and less than or equal to +1",
            ArgumentDomain.NonNegative => "greater than or equal to zero",
            ArgumentDomain.Positive => "greater than zero",
            _ => "greater than -1",
        }} ({rule})");
        return double.NaN;
    }

    // ── The body an exact argument takes ───────────────────────────────────────────────────────────────────────────────

    /// <summary>Whether x is exactly a binary64, and which. x = Sig · 10^Exp = (Sig · 5^Exp) · 2^Exp, so it is one when Sig · 5^Exp
    /// is an integer whose odd part has at most 53 bits, within the exponents a normal binary64 has.</summary>
    internal static bool IsBinary64(CobolDec x, out double binary64)
    {
        binary64 = x.ToDouble();
        if (x.IsNonFinite || x.Sig == 0) return true;
        const long Limit = 1L << 53;
        UInt128 odd = (UInt128)Int128.Abs(x.Sig);
        for (int e = x.Exp; e < 0; e++)
        {
            (odd, UInt128 digit) = UInt128.DivRem(odd, 5);
            if (digit != 0) return false;
        }
        odd >>= (int)UInt128.TrailingZeroCount(odd);
        for (int e = x.Exp; e > 0; e--)
            if ((odd *= 5) > Limit) return false;
        return odd <= Limit && double.IsNormal(binary64);
    }

    /// <summary>Whether an exact wide value is exactly a binary64, and which.</summary>
    internal static bool IsBinary64(CobolWide x, int scale, out double binary64)
    {
        binary64 = x.ToDouble(scale);
        return CobolExact.Compare(CobolExact.FromWide(x, scale), CobolExact.FromBinary64(binary64)) == 0;
    }

    /// <summary>The body the value of <paramref name="x"/> takes on its own carrier: <paramref name="binary64"/> for a floating-point
    /// item's content, an engine's approximation and an exact value past the wide form that is a binary64, <paramref name="sdidi"/> for a
    /// value the <see cref="Int128"/> carrier or the SDIDI holds, and <paramref name="wide"/> for one past them. A null argument was
    /// rejected by the domain screen.</summary>
    internal static double OfExact(CobolExact? x, Func<double, double> binary64, Func<CobolDec, double> sdidi, Func<CobolWide, int, double> wide) =>
        x is not { } v ? double.NaN
        : v.TryBinary64(out double d) ? binary64(d)
        : v.IsBig && double.IsFinite(d = v.ToDouble()) && CobolExact.Compare(v, CobolExact.FromBinary64(d)) == 0 ? binary64(d)
        : !v.TryWide(out CobolWide w, out int scale) ? sdidi(v.Image)
        : w.TryToInt128(out Int128 unscaled) ? sdidi(CobolDec.From(unscaled, scale))
        : wide(w, scale);
}
