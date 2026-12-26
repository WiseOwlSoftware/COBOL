// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Numerics;

namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// ⛔ THE THIRD FORM OF AN EXACT NATIVE VALUE: AN ARBITRARY-PRECISION INTEGER AT A SCALE, USED ONLY WHERE THE 256-BIT FORM FAILS
/// (owner decision "Exact, lift the ban"; docs/DESIGN.md §1.2 invariant 2; docs/CONFORMANCE.md DOC-A.1-123).
/// An exact native intermediate is a scaled <see cref="Int128"/>, an expression of 39 to 77 digits on <see cref="CobolWide"/>, or an
/// SDIDI significand at its exponent (<see cref="CobolExact"/>); the value a step of the work leaves those forms is THIS: its exact
/// integer and the scale it is written at, nothing rounded. GnuCOBOL 3.2's <c>cob_decimal</c> sum, difference, product, truncated
/// quotient and integer power are exact over an arbitrary-precision integer at any size (CLAUDE.md rule 1 sends the latitude of
/// ISO §2023:8.8.1.3 and §2023:11.9.11.2 GR1 to it), and so is this form: <c>(P * FUNCTION NUMVAL ("1")) ** 2 / P - P</c> of a 39-digit P is 0, where the 34-digit
/// image of the 78-digit P² left 99001.
/// <para>THE PUBLISHED BOUND (§2023:14.7.5 5): "if native arithmetic is in effect and the implementor defines that the range of values allowed
/// for the intermediate data item is to be checked" — the range is the SDIDI's: <c>|value| &lt; 10^6145</c> (<see cref="MaxIntegerDigits"/>;
/// decimal128's largest magnitude is 9.999…E+6144), plus a working-size cap of <see cref="MaxBits"/> bits on the integer, which holds the
/// cost of <c>X ** N</c> finite. A value past either raises EC-SIZE-OVERFLOW at the operation that formed it; a <see cref="Working"/> value, a
/// number an intrinsic's body forms that is no value of the program, is held to <see cref="MaxBits"/> alone.</para>
/// <para>NOTHING CHANGES ON THE FAST PATH: <see cref="CobolExact"/> reaches this form only where the <see cref="CobolWide"/> operation
/// it tries first fails, and normalizes a result that fits the 256-bit form back onto it, so a lane within 77 digits keeps its code.
/// This file is the ONE file of the runtime's value model that holds an arbitrary-precision integer for the exact path
/// (<c>scripts/semgrep/invariants.yml</c>, rule <c>wiseowl-cobol-no-biginteger</c>); every consumer reads it through <see cref="CobolExact"/>.</para>
/// </summary>
internal readonly struct CobolBig
{
    /// <summary>The largest integer-digit count a value may have: <c>|value| &lt; 10^6145</c>, the decimal128 range (§2023:8.8.1.5.2 NOTE 2).</summary>
    internal const int MaxIntegerDigits = 6145;

    /// <summary>The largest integer a value may hold, in bits (about 1.26 million digits): the working-size cap on a power or a product.</summary>
    internal const long MaxBits = 1L << 22;

    /// <summary>The exact integer; the value is <c>Value × 10^-Scale</c>.</summary>
    internal BigInteger Value { get; }

    /// <summary>The decimal scale the integer is written at (negative for an integer with trailing zeros).</summary>
    internal int Scale { get; }

    /// <summary>⛔ A WORKING VALUE: a number a body forms on the way to its result — the numerator <c>n·Σdᵢ² − (Σdᵢ)²</c> of
    /// VARIANCE, the discount's power <c>(1 + rate)^n</c> of PRESENT-VALUE — which is n² times the variance, or the value times the
    /// power, and so may pass the <see cref="MaxIntegerDigits"/> of a program's value while the result they form is in range. It is
    /// bounded by the working size <see cref="MaxBits"/> alone, and so is every sum, difference, product and power it takes part in;
    /// the RESULT is range-checked where a consumer lands it (<see cref="CobolDec"/>'s carrier), as every value of the program is.</summary>
    internal bool Working { get; }

    private CobolBig(BigInteger value, int scale, bool working = false) => (Value, Scale, Working) = (value, scale, working);

    /// <summary>This value as a working value (<see cref="Working"/>).</summary>
    internal CobolBig AsWorking() => Working ? this : new(Value, Scale, working: true);

    internal int Sign => Value.Sign;

    /// <summary>The decimal digits of the unscaled magnitude.</summary>
    internal string MagnitudeDigits() => BigInteger.Abs(Value).ToString(System.Globalization.CultureInfo.InvariantCulture);

    // ── construction ────────────────────────────────────────────────────────────────────────────────────────

    private static CobolSizeError Overflow() => CobolSizeError.Overflow("a native intermediate exceeds the exact range "
        + "(|value| >= 10^6145 or an integer past 2^22 bits; ISO §2023:14.7.5 GR5 — the implementor-defined intermediate range is checked, "
        + "CONFORMANCE.md DOC-A.1-179: EC-SIZE-OVERFLOW)");

    /// <summary>A power of a base below one in magnitude whose integer would pass the working cap: far below the decimal128 range's
    /// smallest magnitude, 10^-6176 (ISO §2023:8.8.1.5.2 GR2: a nonzero value too small to be contained is EC-SIZE-UNDERFLOW).</summary>
    private static CobolSizeError Underflow() => CobolSizeError.Underflow("a native power is too small to be contained "
        + "(|value| below 10^-6176; ISO §2023:8.8.1.5.2 GR2, §2023:14.7.5 GR5: EC-SIZE-UNDERFLOW)");

    /// <summary>The value <c>value × 10^-scale</c>, range-checked: EC-SIZE-OVERFLOW past <see cref="MaxIntegerDigits"/> integer digits (a
    /// <paramref name="working"/> value is exempt) or <see cref="MaxBits"/> bits.</summary>
    private static CobolBig Of(BigInteger value, long scale, bool working = false)
    {
        if (scale is < int.MinValue or > int.MaxValue) throw Overflow();
        if (!value.IsZero)
        {
            if (value.GetBitLength() > MaxBits) throw Overflow();
            if (!working && Digits(BigInteger.Abs(value)) - scale > MaxIntegerDigits) throw Overflow();
        }
        return new(value, (int)scale, working);
    }

    /// <summary>A wide value at its scale, exactly.</summary>
    internal static CobolBig From(CobolWide wide, int scale)
    {
        var (negative, hi, lo) = wide.Parts;
        BigInteger magnitude = ((BigInteger)hi << 128) | lo;
        return new(negative ? -magnitude : magnitude, scale);
    }

    /// <summary>The unsigned binary value of a bit configuration, most-significant position first ('0' and '1' only), range-checked
    /// as every value of the program is.</summary>
    internal static CobolBig FromBits(string bits) => Of(BigInteger.Parse("0" + bits, System.Globalization.NumberStyles.AllowBinarySpecifier,
        System.Globalization.CultureInfo.InvariantCulture), 0);

    /// <summary>The magnitude of an INTEGER value as little-endian bytes; digits past the point, which an integer position's intake has
    /// already removed, are truncated.</summary>
    internal byte[] IntegerMagnitudeBytes() => BigInteger.Abs(IntegerPart(floor: false, out _).At(0).Value).ToByteArray(isUnsigned: true);

    /// <summary>This value as the exponent of an exact power, when it is an integer. An integer past 100 bits is given as 2^100 with its
    /// sign and parity, all that a power at so large an exponent depends on (<see cref="CobolExact.Pow"/>).</summary>
    internal bool TryIntegerExponent(out Int128 exponent)
    {
        BigInteger whole = IntegerPart(floor: false, out bool fraction).At(0).Value;
        exponent = fraction ? 0
            : whole.GetBitLength() <= 100 ? (Int128)whole
            : whole.Sign * ((Int128.One << 100) + (whole.IsEven ? 0 : 1));
        return !fraction;
    }

    /// <summary>An SDIDI value exactly, at its own exponent.</summary>
    internal static CobolBig FromDec(CobolDec value) => new(value.Sig, -value.Exp);

    /// <summary>⛔ A BINARY64'S EXACT VALUE: <c>m × 2^e</c> with <c>m</c> odd, as <c>m × 5^k</c> at scale <c>k</c> for a
    /// negative <c>e = -k</c> (0.1 is 3602879701896397 × 5^55 at scale 55, every digit of its 55-place expansion), else the integer
    /// <c>m × 2^e</c>. Finite only: the caller screens a NaN or an infinity.</summary>
    internal static CobolBig FromBinary64(double d)
    {
        var (negative, mantissa, exponent) = SplitBinary64(d);
        if (mantissa == 0) return new(BigInteger.Zero, 0);
        BigInteger magnitude = mantissa;
        if (exponent >= 0) return new(negative ? -(magnitude << exponent) : magnitude << exponent, 0);
        int k = -exponent;
        magnitude *= BigInteger.Pow(5, k);
        return new(negative ? -magnitude : magnitude, k);
    }

    /// <summary>A finite binary64 as <c>(-1)^negative × mantissa × 2^exponent</c> with the mantissa ODD (a zero has mantissa 0): the one
    /// decomposition both exact forms write a float item's content from (<see cref="FromBinary64"/>, <c>CobolExact.FromBinary64</c>'s wide arm).</summary>
    internal static (bool Negative, long Mantissa, int Exponent) SplitBinary64(double d)
    {
        long bits = BitConverter.DoubleToInt64Bits(d);
        bool negative = bits < 0;
        int exponent = (int)((bits >> 52) & 0x7FF);
        long mantissa = bits & 0xFFFFFFFFFFFFFL;
        if (exponent == 0) exponent = 1; else mantissa |= 1L << 52;
        if (mantissa == 0) return (negative, 0, 0);
        exponent -= 1075;
        int trailing = BitOperations.TrailingZeroCount(mantissa);
        return (negative, mantissa >> trailing, exponent + trailing);
    }

    /// <summary>⛔ THE EXACT VALUE OF A FINITE BINARY64 AT A DECIMAL SCALE, as a signed numerator over a
    /// POSITIVE denominator: <c>v·10^scale = ±mantissa·5^scale·2^(exponent+scale)</c> from <see cref="SplitBinary64"/>, with a
    /// negative scale's 5^|scale| and a negative exponent+scale's 2^|exponent+scale| joining the denominator. The mantissa is odd,
    /// so the ratio is in lowest terms as to 2 and "the denominator is 1" is exactly "the value has no digits past this scale".
    /// The binary64 lane's landing rounds this ratio (<see cref="TryLandBinary64"/>) and keeps its low-order digits
    /// (<see cref="LowOrderDigitsOfBinary64"/>); the one decomposition lives here, so <c>CobolFloat</c> keeps none of its own and this arithmetic
    /// outside the one file the value model's BigInteger ban exempts.</summary>
    private static BigInteger Binary64AtScale(double v, int scale, CobolRounding mode)
    {
        var (negative, mantissa, exponent) = SplitBinary64(v);
        BigInteger num = negative ? -mantissa : mantissa, den = BigInteger.One;
        if (scale >= 0) num *= BigInteger.Pow(5, scale); else den = BigInteger.Pow(5, -scale);
        int e2 = exponent + scale;
        if (e2 >= 0) num <<= e2; else den <<= -e2;
        // The quotient rounds through the ONE CobolNum.RoundDiv kernel (its divisor is positive by construction).
        return den.IsOne ? num : CobolNum.RoundDiv(num, den, mode);
    }

    /// <summary>A finite binary64's exact value at <paramref name="scale"/> fraction digits, rounded per <paramref name="mode"/>
    /// (<see cref="Binary64AtScale"/>), landed in <paramref name="landed"/> when the <see cref="Int128"/> carrier holds it; false
    /// otherwise, and the caller applies its own landing form. The cold arm of <c>CobolFloat.TryExactScaled</c>, whose native
    /// arm answers every PICTURE-shaped scale inside the carrier. ROUNDING MODE PROHIBITED raises
    /// <see cref="CobolSizeError.ProhibitedInexact"/> from the rounding decision when the ratio does not divide.</summary>
    internal static bool TryLandBinary64(double v, int scale, CobolRounding mode, out Int128 landed)
    {
        BigInteger exact = Binary64AtScale(v, scale, mode);
        bool fits = exact >= (BigInteger)Int128.MinValue && exact <= (BigInteger)Int128.MaxValue;
        landed = fits ? (Int128)exact : Int128.Zero;
        return fits;
    }

    /// <summary>The 38 LOW-ORDER digits, sign kept, of a finite binary64's EXACT value at <paramref name="scale"/> fraction digits,
    /// rounded per <paramref name="mode"/> — the digits a truncating landing keeps of a value the Int128 carrier
    /// cannot hold (the receiver's own store then keeps ITS low-order digits of these, so the composition is exact whenever the
    /// receiver's digit positions fit under 38 minus the landing's excess scale — which <c>ReceiverContext.WorkingScale</c>'s cap
    /// guarantees). It is <see cref="Binary64AtScale"/>, the same exact expansion the in-carrier landing uses, taken modulo
    /// 10^38, so "past the carrier" changes only WHICH digits survive, never WHAT the value is. Its callers guard non-finite
    /// before calling.</summary>
    internal static Int128 LowOrderDigitsOfBinary64(double v, int scale, CobolRounding mode) =>
        (Int128)(Binary64AtScale(v, scale, mode) % Pow10(38));        // sign-preserving remainder — the low-order digits

    /// <summary>The value on the 256-bit form at its own scale when its integer fits, else false (the form this struct exists for).</summary>
    internal bool TryToWide(out CobolWide wide)
    {
        BigInteger magnitude = BigInteger.Abs(Value);
        if (magnitude.GetBitLength() > 256)
        {
            wide = default;
            return false;
        }
        wide = CobolWide.FromParts(Value.Sign < 0, (UInt128)(magnitude >> 128), (UInt128)(magnitude & UInt128.MaxValue));
        return true;
    }

    // ── powers of ten and digit counts ──────────────────────────────────────────────────────────────────────

    internal static BigInteger Pow10(int n) => BigInteger.Pow(10, n);

    /// <summary>The decimal digits of a positive integer: the logarithm's estimate, verified against the powers of ten around it.</summary>
    internal static int Digits(BigInteger magnitude)
    {
        if (magnitude < 10) return 1;
        int digits = (int)Math.Floor(BigInteger.Log10(magnitude)) + 1;
        if (magnitude < Pow10(digits - 1)) digits--;
        else if (magnitude >= Pow10(digits)) digits++;
        return digits;
    }

    private static int Guard(long digits) => digits > MaxBits ? throw Overflow() : (int)digits;

    // ── the operations ──────────────────────────────────────────────────────────────────────────────────────

    /// <summary>This value written at <paramref name="scale"/> (at least <see cref="Scale"/>): only zeros appended.</summary>
    internal CobolBig At(int scale) =>
        scale == Scale ? this : Of(Value * Pow10(Guard((long)scale - Scale)), scale, Working);

    /// <summary>The exact sum or difference, at the larger of the two scales.</summary>
    internal static CobolBig Add(CobolBig a, CobolBig b, bool subtract)
    {
        int scale = Math.Max(a.Scale, b.Scale);
        BigInteger left = a.At(scale).Value, right = b.At(scale).Value;
        return Of(subtract ? left - right : left + right, scale, a.Working || b.Working);
    }

    internal static CobolBig Negate(CobolBig a) => new(-a.Value, a.Scale, a.Working);

    /// <summary>The exact product, at the sum of the scales.</summary>
    internal static CobolBig Mul(CobolBig a, CobolBig b)
    {
        if (a.Value.GetBitLength() + b.Value.GetBitLength() > MaxBits + 1) throw Overflow();
        return Of(a.Value * b.Value, (long)a.Scale + b.Scale, a.Working || b.Working);
    }

    /// <summary>⛔ THE EXACT POWER <c>b ** n</c> (n ≥ 1): <c>mpz_pow_ui</c> with the scale times n, GnuCOBOL's
    /// <c>cob_decimal_pow</c>. The base's trailing zero digits move into the scale first (<c>1000 ** 30</c> stays small); a base of
    /// magnitude one is closed-form, and a power whose integer would pass <see cref="MaxBits"/> is EC-SIZE-OVERFLOW before it is formed.</summary>
    internal static CobolBig Pow(CobolBig b, long n)
    {
        BigInteger value = b.Value;
        long scale = b.Scale;
        if (value.IsZero) return new(BigInteger.Zero, (int)Math.Clamp(scale * n, int.MinValue, int.MaxValue), b.Working);
        while (value.IsEven && (value % 10).IsZero)
        {
            value /= 10;
            scale--;
        }
        if (value.IsOne || (-value).IsOne)
            return Of(value.Sign < 0 && (n & 1) != 0 ? BigInteger.MinusOne : BigInteger.One, scale * n, b.Working);
        if ((double)value.GetBitLength() * n > MaxBits)
            throw Digits(BigInteger.Abs(value)) - scale > 0 ? Overflow() : Underflow();   // |base| above one grows past the range, below one shrinks past it
        return Of(BigInteger.Pow(value, (int)n), scale * n, b.Working);
    }

    /// <summary>The quotient TRUNCATED toward zero at <paramref name="scale"/> fraction digits (<c>trunc(a × 10^(bScale + scale − aScale) / b)</c>).
    /// A zero divisor raises <see cref="CobolSizeError.ZeroDivide"/> (ISO §2023:14.7.5 case 2).</summary>
    internal static CobolBig DivTruncated(CobolBig a, CobolBig b, int scale)
    {
        if (b.Value.IsZero) throw CobolSizeError.ZeroDivide();
        long exp = (long)b.Scale + scale - a.Scale;
        BigInteger numerator = a.Value, denominator = b.Value;
        if (exp >= 0) numerator *= Pow10(Guard(exp)); else denominator *= Pow10(Guard(-exp));
        return Of(BigInteger.Divide(numerator, denominator), scale);
    }

    /// <summary>⛔ THE EXACT QUOTIENT OF TWO VALUES REDUCED TO THE SDIDI'S 34 DIGITS ONCE (<see cref="CobolWide.QuotientDec(int, CobolWide, int, CobolRounding, bool)"/>'s
    /// rule over this form): the dividend scaled until the integer quotient has 36 to 37 digits, the true remainder the sticky bit, and
    /// <see cref="CobolDec.Round34Wide"/> the one rounding — ROUND-TO-ODD with <paramref name="jam"/> (a native final-transfer quotient),
    /// else in <paramref name="mode"/> (MEAN's and MEDIAN's single division). An exact quotient keeps the preferred exponent, the dividend's less
    /// the divisor's (ISO/IEC 60559 5.4.1). A zero divisor raises <see cref="CobolSizeError.ZeroDivide"/>.</summary>
    internal static CobolDec QuotientDec(CobolBig a, CobolBig b, CobolRounding mode, bool jam)
    {
        if (b.Value.IsZero) throw CobolSizeError.ZeroDivide();
        long preferred = (long)b.Scale - a.Scale;
        if (a.Value.IsZero) return CobolDec.Zero(preferred);
        var (quotient, steps, inexact) = TruncatedQuotient(BigInteger.Abs(a.Value), BigInteger.Abs(b.Value), headroom: 36, cap: 37);
        int exp = (int)Math.Clamp(preferred - steps, int.MinValue, int.MaxValue);
        UInt128 low = (UInt128)quotient;
        if (!inexact && steps > 0) low = DecUnscaled.ToPreferredExponent(low, ref exp, (int)Math.Clamp(preferred, int.MinValue, int.MaxValue));
        return CobolDec.Round34Wide(0, low, (a.Value.Sign < 0) != (b.Value.Sign < 0), exp, mode, extraSticky: inexact, jam: jam);
    }

    /// <summary>⛔ THE EXACT QUOTIENT OF TWO DECIMAL VALUES REDUCED BY ROUND-TO-ODD TO <paramref name="digits"/> SIGNIFICANT DIGITS (DOC-A.1-123):
    /// numerator × 10^<paramref name="numeratorExp"/> over denominator × 10^<paramref name="denominatorExp"/>, the
    /// dividend scaled until the integer quotient holds more than <paramref name="digits"/> digits, the true remainder and any dropped
    /// digit the sticky bit, and an inexact quotient keeps an ODD last digit. A receiver at least two digits coarser than
    /// <paramref name="digits"/> then rounds this value, in any §2023:14.7.4.3 mode, exactly as it would round the exact quotient.
    /// <see cref="QuotientDec"/> is the 34-digit form for an SDIDI result; this one serves a floating-point edited receiver whose significand
    /// holds 33 to 36 digits (§2023:13.18.40.3 SR15), which an SDIDI cannot round once. <paramref name="digits"/> is at most 38, so the
    /// significand is an <see cref="Int128"/>. An exact quotient keeps the preferred exponent, the dividend's less the divisor's. A zero
    /// divisor raises <see cref="CobolSizeError.ZeroDivide"/>.</summary>
    internal static CobolDec QuotientToOdd(BigInteger numerator, long numeratorExp, BigInteger denominator, long denominatorExp, int digits)
    {
        if (denominator.IsZero) throw CobolSizeError.ZeroDivide();
        long preferred = numeratorExp - denominatorExp;
        if (numerator.IsZero) return CobolDec.Zero(preferred);
        var (quotient, steps, inexact) = TruncatedQuotient(BigInteger.Abs(numerator), BigInteger.Abs(denominator), headroom: digits + 1, cap: digits);
        int exp = (int)Math.Clamp(preferred - steps, int.MinValue, int.MaxValue);
        if (inexact && quotient.IsEven) quotient += 1;                       // round to odd: an inexact quotient keeps an odd digit
        UInt128 low = (UInt128)quotient;
        // An exact quotient is held at the preferred exponent: the ONE reduction every SDIDI quotient takes (CobolDec.Div's).
        if (!inexact) low = DecUnscaled.ToPreferredExponent(low, ref exp, (int)Math.Clamp(preferred, int.MinValue, int.MaxValue));
        Int128 significand = (Int128)low;
        return new CobolDec((numerator.Sign < 0) != (denominator.Sign < 0) ? -significand : significand, exp);
    }

    /// <summary>⛔ THE DIGIT PHASE OF EVERY EXACT SDIDI QUOTIENT, ONCE: <paramref name="magnitude"/> pre-scaled so
    /// that its truncated quotient by <paramref name="divisor"/> carries <paramref name="headroom"/> or one more significant digits,
    /// then trimmed to at most <paramref name="cap"/>, every digit the division or the trim leaves behind folded into
    /// <c>Inexact</c>; <c>Steps</c> is the net power of ten applied, which the caller subtracts from the preferred exponent.
    /// <see cref="QuotientDec"/> (36 / 37, for the 34-digit rounding) and <see cref="QuotientToOdd"/> (digits + 1 / digits, for a
    /// floating-point edited receiver's round-to-odd) differ only in these two numbers and in the rounding that follows.</summary>
    private static (BigInteger Quotient, long Steps, bool Inexact) TruncatedQuotient(BigInteger magnitude, BigInteger divisor, int headroom, int cap)
    {
        int up = Math.Max(0, headroom + Digits(divisor) - Digits(magnitude));
        BigInteger quotient = BigInteger.DivRem(magnitude * Pow10(up), divisor, out BigInteger remainder);
        bool inexact = !remainder.IsZero;
        long steps = up;
        int held = Digits(quotient);
        if (held > cap)
        {
            quotient = BigInteger.DivRem(quotient, Pow10(held - cap), out remainder);
            inexact |= !remainder.IsZero;
            steps -= held - cap;
        }
        return (quotient, steps, inexact);
    }

    /// <summary>⛔ THE EXACT QUOTIENT LANDED ONCE AT <paramref name="toScale"/>: the final transfer of a native
    /// <c>COMPUTE R = a / b</c> over exact operands, rounded ONCE in the receiver's <paramref name="mode"/> from the true remainder and
    /// landed as <see cref="ToUnscaled"/> lands a value — a quotient the receiver cannot hold keeps the exact quotient's own low-order
    /// digits (GnuCOBOL's <c>cob_decimal_div</c> then <c>cob_decimal_get_field</c>), not the low-order digits of a 34-digit image.</summary>
    internal static Int128 QuotientAtScale(CobolBig a, CobolBig b, int toScale, CobolRounding mode, bool checkedTransfer)
        => Land(RoundedQuotient(a, b, toScale, mode), mode, checkedTransfer);

    /// <summary><see cref="QuotientAtScale"/> landed as a magnitude (<see cref="ToUnscaledMagnitude"/>).</summary>
    internal static UInt128 QuotientMagnitudeAtScale(CobolBig a, CobolBig b, int toScale, CobolRounding mode, bool checkedTransfer)
        => LandMagnitude(RoundedQuotient(a, b, toScale, mode), mode, checkedTransfer);

    /// <summary>The quotient at <paramref name="toScale"/>, rounded once in <paramref name="mode"/> from the true remainder.</summary>
    private static BigInteger RoundedQuotient(CobolBig a, CobolBig b, int toScale, CobolRounding mode)
    {
        if (b.Value.IsZero) throw CobolSizeError.ZeroDivide();
        long exp = (long)b.Scale + toScale - a.Scale;
        BigInteger numerator = a.Value, denominator = b.Value;
        if (exp >= 0) numerator *= Pow10(Guard(exp)); else denominator *= Pow10(Guard(-exp));
        if (denominator.Sign < 0) (numerator, denominator) = (-numerator, -denominator);
        return CobolNum.RoundDiv(numerator, denominator, mode);
    }

    /// <summary>The truncated remainder (<c>a − b × trunc(a / b)</c>, REM; the sign of the dividend) or the floored modulus (MOD; the sign
    /// of the divisor) of two values, exact, at their larger scale. A zero divisor is the caller's own rule.</summary>
    internal static CobolBig Remainder(CobolBig a, CobolBig b, bool floored)
    {
        int scale = Math.Max(a.Scale, b.Scale);
        BigInteger dividend = a.At(scale).Value, divisor = b.At(scale).Value;
        BigInteger remainder = BigInteger.Remainder(dividend, divisor);
        if (floored && !remainder.IsZero && remainder.Sign != divisor.Sign) remainder += divisor;
        return new(remainder, scale);
    }

    /// <summary>The integer part (truncation toward zero, or the floor) at scale 0, and whether a fraction was dropped.</summary>
    internal CobolBig IntegerPart(bool floor, out bool hadFraction)
    {
        if (Scale <= 0)
        {
            hadFraction = false;
            return new(Value * Pow10(Guard(-(long)Scale)), 0);
        }
        BigInteger integer = BigInteger.DivRem(Value, Pow10(Guard(Scale)), out BigInteger remainder);
        hadFraction = !remainder.IsZero;
        if (floor && hadFraction && Value.Sign < 0) integer -= 1;
        return new(integer, 0);
    }

    /// <summary>The value less its integer part (<c>argument − FUNCTION INTEGER-PART (argument)</c>), at the value's own scale: the
    /// fraction, with the sign of the value.</summary>
    internal CobolBig FractionPart() =>
        Scale <= 0 ? new(BigInteger.Zero, 0) : new(BigInteger.Remainder(Value, Pow10(Guard(Scale))), Scale);

    /// <summary>Is this value <c>U × 10^−s</c> the fraction p/q in lowest terms with q odd, and is p odd (
    /// <see cref="CobolExact.HasOddDenominator"/>)? q is odd exactly when 2^s divides U (an integer, s ≤ 0, is p/1), and p's parity is
    /// then that of <c>U / 2^s</c>, the factors of 5 the reduction also removes being odd.</summary>
    internal bool HasOddDenominator(out bool oddNumerator)
    {
        BigInteger magnitude = BigInteger.Abs(Value);
        if (Scale <= 0 || magnitude.IsZero)
        {
            // An integer: p/1. Written out at a negative scale it is a multiple of 10, so even.
            oddNumerator = Scale == 0 && !magnitude.IsEven;
            return true;
        }
        if (BigInteger.TrailingZeroCount(magnitude) < Scale)
        {
            oddNumerator = false;
            return false;
        }
        oddNumerator = !(magnitude >> Scale).IsEven;
        return true;
    }

    /// <summary>The algebraic comparison (−1/0/+1), exact for every pair.</summary>
    internal static int Compare(CobolBig a, CobolBig b)
    {
        int sa = a.Sign, sb = b.Sign;
        if (sa != sb) return sa < sb ? -1 : 1;
        if (sa == 0) return 0;
        int scale = Math.Max(a.Scale, b.Scale);
        BigInteger left = a.Value * (a.Scale == scale ? BigInteger.One : Pow10(Guard((long)scale - a.Scale)));
        BigInteger right = b.Value * (b.Scale == scale ? BigInteger.One : Pow10(Guard((long)scale - b.Scale)));
        return BigInteger.Compare(left, right);
    }

    // ── landing in a binary64 ───────────────────────────────────────────────────────────────────────────────

    /// <summary>The magnitude of this value, for <see cref="FloatResultant"/>'s binary64 rounding.</summary>
    internal Binary64Magnitude Magnitude() => new(BigInteger.Abs(Value), Scale);

    /// <summary>⛔ THE EXACT MAGNITUDE <c>Mag × 10^-Scale</c> AND THE FOUR QUESTIONS THE BINARY64 ROUNDING ASKS OF IT, answered in integer
    /// arithmetic (<see cref="IBinary64Magnitude"/>; the 128-bit carrier's twin is <c>FloatResultant.ExactMagnitude</c>): every comparison is
    /// <c>m × 2^e</c> against the value with both sides cleared of their negative powers, so no step rounds.</summary>
    internal readonly struct Binary64Magnitude(BigInteger magnitude, int scale) : IBinary64Magnitude
    {
        /// <summary>The correctly rounded (ties-to-even) binary64: .NET's parse is IEEE-correct for any digit count and exponent, and
        /// returns the infinity a magnitude past the range rounds to.</summary>
        public double NearestBinary64() => double.Parse(
            magnitude.ToString(System.Globalization.CultureInfo.InvariantCulture) + "E" + (-(long)scale).ToString(System.Globalization.CultureInfo.InvariantCulture),
            System.Globalization.NumberStyles.Float, System.Globalization.CultureInfo.InvariantCulture);

        /// <summary>sign(m × 2^e − V): <c>m × 2^e × 10^scale</c> against <c>Mag</c>, each side multiplied up until neither has a negative power.</summary>
        private int SignOfDyadicMinusValue(BigInteger m, int e)
        {
            BigInteger left = m, right = magnitude;
            if (e > 0) left <<= e; else if (e < 0) right <<= -e;
            if (scale > 0) left *= Pow10(Guard(scale)); else if (scale < 0) right *= Pow10(Guard(-(long)scale));
            return left.CompareTo(right);
        }

        /// <summary>sign(c − V) for a finite binary64 <paramref name="c"/> ≥ 0, read as its integer significand and binary exponent.</summary>
        public int SignAgainst(double c)
        {
            (BigInteger m, int e) = Decompose(c);
            return SignOfDyadicMinusValue(m, e);
        }

        public bool AtLeastTwoTo1024() => SignOfDyadicMinusValue(BigInteger.One, 1024) <= 0;

        /// <summary>V is a midpoint exactly when it equals <c>(a + b) / 2</c> for two adjacent binary64 values a &lt; b: each is an integer multiple
        /// of 2^-1074, so <c>(A + B) × 2^-1075</c> with A and B their integers is the midpoint, and the nearest binary64 is one of its two ends.
        /// MaxValue and the virtual 2^1024 have the midpoint <c>(2^54 - 1) × 2^970</c>.</summary>
        public bool IsBinary64Tie()
        {
            double near = NearestBinary64();
            if (double.IsPositiveInfinity(near))
                return SignOfDyadicMinusValue((BigInteger.One << 54) - 1, 970) == 0;
            BigInteger nearUnits = Units(near);
            if (near < double.MaxValue && SignOfDyadicMinusValue(nearUnits + Units(Math.BitIncrement(near)), -1075) == 0) return true;
            return near > 0 && SignOfDyadicMinusValue(nearUnits + Units(Math.BitDecrement(near)), -1075) == 0;
        }

        /// <summary>A finite binary64 of at least 0 as an integer count of its least unit, 2^-1074.</summary>
        private static BigInteger Units(double c)
        {
            (BigInteger m, int e) = Decompose(c);
            return m << (e + 1074);
        }

        /// <summary>A finite binary64 of at least 0 as <c>m × 2^e</c>: the significand with its hidden bit, and its exponent (-1074 for a subnormal).</summary>
        private static (BigInteger Significand, int Exponent) Decompose(double c)
        {
            long bits = BitConverter.DoubleToInt64Bits(c);
            int exponent = (int)((bits >> 52) & 0x7FF);
            long fraction = bits & 0xFFFFFFFFFFFFFL;
            return exponent == 0 ? (fraction, -1074) : (fraction | (1L << 52), exponent - 1075);
        }
    }

    // ── settling ────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The value reduced to the SDIDI's 34 significant digits once: ROUND-TO-ODD with <paramref name="jam"/> (the lowering a
    /// consumer with no exact form takes, <see cref="CobolWide.ToDec"/>'s rule), else in <paramref name="mode"/>.</summary>
    internal CobolDec ToDec(CobolRounding mode, bool jam)
    {
        if (Value.IsZero) return CobolDec.Zero(-(long)Scale);
        BigInteger magnitude = BigInteger.Abs(Value);
        int digits = Digits(magnitude);
        bool sticky = false;
        long exp = -(long)Scale;
        // 35 digits are kept — the 34 of the image and the ROUND DIGIT — because CobolDec.Round34Wide reads the round digit from the one
        // digit it drops itself: cut to exactly 34 here, the digit is gone and a nearest mode never rounds up.
        if (digits > 35)
        {
            magnitude = BigInteger.DivRem(magnitude, Pow10(digits - 35), out BigInteger dropped);
            sticky = !dropped.IsZero;
            exp += digits - 35;
        }
        return CobolDec.Round34Wide(0, (UInt128)magnitude, Value.Sign < 0, (int)Math.Clamp(exp, int.MinValue, int.MaxValue), mode, sticky, jam);
    }

    /// <summary>⛔ THE FINAL TRANSFER (<see cref="CobolWide.ToUnscaled"/>'s rule over this form): moved to <paramref name="toScale"/> and
    /// rounded ONCE in the receiver's <paramref name="mode"/> (PROHIBITED raises on an inexact value), then landed as <see cref="Land"/>.</summary>
    internal Int128 ToUnscaled(int toScale, CobolRounding mode, bool checkedTransfer) => Land(RoundedAt(toScale, mode), mode, checkedTransfer);

    /// <summary><see cref="ToUnscaled"/> for an unchecked transfer into a native binary container of <paramref name="bits"/> bits
    /// (<see cref="CobolExact.ToUnscaledBits"/>).</summary>
    internal Int128 ToUnscaledBits(int toScale, CobolRounding mode, int bits) => LowOrderBits(RoundedAt(toScale, mode), bits);

    /// <summary>The low-order <paramref name="bits"/> bits of an integer's magnitude, with its sign: congruent to it modulo 2^<paramref name="bits"/>, and the
    /// integer itself when the container's magnitude holds it. Of 128 bits the result is their two's-complement reading.</summary>
    private static Int128 LowOrderBits(BigInteger integer, int bits)
    {
        var magnitude = (UInt128)(BigInteger.Abs(integer) & ((BigInteger.One << bits) - 1));
        return integer.Sign < 0 ? unchecked((Int128)(UInt128.Zero - magnitude)) : unchecked((Int128)magnitude);
    }

    /// <summary>The final-transfer quotient (<see cref="RoundedQuotient"/>) into a native binary container of <paramref name="bits"/> bits.</summary>
    internal static Int128 QuotientBitsAtScale(CobolBig a, CobolBig b, int toScale, CobolRounding mode, int bits) => LowOrderBits(RoundedQuotient(a, b, toScale, mode), bits);

    /// <summary>A binary64 at <paramref name="scale"/>, rounded once, into a native binary container of <paramref name="bits"/> bits.</summary>
    internal static Int128 LowOrderBitsOfBinary64(double v, int scale, CobolRounding mode, int bits) => LowOrderBits(Binary64AtScale(v, scale, mode), bits);

    /// <summary><see cref="ToUnscaled"/> for the unsigned 16-byte binary container, whose values reach 2^128 - 1 (DOC-A.1-208): the
    /// magnitude below 2^128 is itself (<see cref="LandMagnitude"/>).</summary>
    internal UInt128 ToUnscaledMagnitude(int toScale, CobolRounding mode, bool checkedTransfer) => LandMagnitude(RoundedAt(toScale, mode), mode, checkedTransfer);

    /// <summary>This value at <paramref name="toScale"/>, rounded once in <paramref name="mode"/>.</summary>
    private BigInteger RoundedAt(int toScale, CobolRounding mode)
    {
        if (Value.IsZero) return BigInteger.Zero;
        long shift = (long)Scale - toScale;
        BigInteger landed = Value;
        if (shift > 0)
        {
            // A shift past the value's own digits leaves a fraction below one hundredth of a unit whatever its size: the clamp keeps
            // the divisor small and the rounding decision (the remainder against the half) the same.
            int drop = (int)Math.Min(shift, (long)Digits(BigInteger.Abs(Value)) + 2);
            landed = CobolNum.RoundDiv(Value, Pow10(drop), mode);
        }
        else if (shift < 0) landed = Value * Pow10(Guard(-shift));
        return landed;
    }

    /// <summary>The magnitude of an integer in the unsigned 16-byte container (§2023:14.9.25.4 GR6 d 2 b: an unsigned receiver stores the
    /// absolute value): itself below 2^128, else EC-SIZE-TRUNCATION under a checked transfer and the container's low-order bits otherwise (DOC-A.1-70).</summary>
    private static UInt128 LandMagnitude(BigInteger integer, CobolRounding mode, bool checkedTransfer)
    {
        BigInteger magnitude = BigInteger.Abs(integer);
        if (magnitude.GetBitLength() <= 128) return (UInt128)magnitude;
        if (checkedTransfer || mode == CobolRounding.Prohibited) throw CobolSizeError.BeyondCarrier("the value", mode);
        return (UInt128)(magnitude & UInt128.MaxValue);
    }

    /// <summary>An integer landed in the <see cref="Int128"/> carrier by the one landing rule (<see cref="Int128Landing.Land"/>):
    /// itself when it fits, else EC-SIZE-TRUNCATION under a checked transfer (§2023:14.7.5 case 3) and the value's low-order 38
    /// digits otherwise. A magnitude past 2^256 is past the carrier by that fact; reduced modulo 10^76 and kept 10^76 above that
    /// remainder (below 2^256), it keeps the two facts the landing reads, past the carrier and its low-order 38 digits.</summary>
    private static Int128 Land(BigInteger integer, CobolRounding mode, bool checkedTransfer)
    {
        BigInteger magnitude = BigInteger.Abs(integer);
        if (magnitude.GetBitLength() > 256) magnitude = BigInteger.Remainder(magnitude, Pow10(76)) + Pow10(76);
        return Int128Landing.Land(integer.Sign < 0, (UInt128)(magnitude >> 128), (UInt128)(magnitude & UInt128.MaxValue),
            mode, checkedTransfer, "the value");
    }
}
