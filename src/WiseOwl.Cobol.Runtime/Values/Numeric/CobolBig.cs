// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Numerics;

namespace WiseOwl.Cobol.Runtime.Values.Numeric;

/// <summary>
/// The third form of an exact native value: an arbitrary-precision integer at a scale, used only where the 256-bit form fails
/// (docs/conformance DOC-A.1-123).
/// An exact native intermediate is a scaled <see cref="Int128"/>, an expression of 39 to 77 digits on <see cref="CobolWide"/>, or an
/// SDIDI significand at its exponent (<see cref="CobolExact"/>); the value a step of the work leaves those forms is this: its exact
/// integer and the scale it is written at, nothing rounded. GnuCOBOL 3.2's <c>cob_decimal</c> sum, difference, product, truncated
/// quotient and integer power are exact over an arbitrary-precision integer at any size (this implementation follows it where
/// ISO §2023:8.8.1.3 and §2023:11.9.11.2 GR1 leave latitude), and so is this form: <c>(P * FUNCTION NUMVAL ("1")) ** 2 / P - P</c>
/// of a 39-digit P is 0, where a 34-digit image of the 78-digit P² would leave 99001.
/// <para>The published bound (§2023:14.7.5 5): "if native arithmetic is in effect and the implementor defines that the range of values allowed
/// for the intermediate data item is to be checked", the range is the SDIDI's: <c>|value| &lt; 10^6145</c> (<see cref="MaxIntegerDigits"/>;
/// decimal128's largest magnitude is 9.999…E+6144). The bound is on the value: one past it raises EC-SIZE-OVERFLOW at the operation that
/// formed it, except a <see cref="Working"/> value, a number an intrinsic's body forms that is no value of the program.</para>
/// <para>The size of the representation is no size error. A value is exact while its integer fits <see cref="MaxBits"/> bits; one whose exact
/// integer would be longer (<c>1.000001 ** 215000</c>, the value 1.24 with 1.29 million digits) is held to its first <see cref="HeldDigits"/>
/// significant digits by round-to-odd (<see cref="Of"/>), whatever operation formed it, which also bounds the time of <c>X ** N</c> for every N.
/// Toward zero there is no bound: a nonzero value below 10^-<see cref="LeastMagnitudeScale"/> (a <see cref="Working"/> value excepted) is held at
/// that magnitude with its sign, so it stays nonzero and no receiver, whose finest place is far above it, tells it from the value.</para>
/// <para>Nothing changes on the fast path: <see cref="CobolExact"/> reaches this form only where the <see cref="CobolWide"/> operation
/// it tries first fails, and normalizes a result that fits the 256-bit form back onto it, so a lane within 77 digits keeps its code.
/// This file is the one file of the runtime's value model that holds an arbitrary-precision integer for the exact path
/// (<c>scripts/semgrep/invariants.yml</c>, rule <c>wiseowl-cobol-no-biginteger</c>); every consumer reads it through <see cref="CobolExact"/>.</para>
/// </summary>
internal readonly struct CobolBig
{
    /// <summary>The largest integer-digit count a value may have: <c>|value| &lt; 10^6145</c>, the decimal128 range (§2023:8.8.1.5.2 NOTE 2).</summary>
    internal const int MaxIntegerDigits = 6145;

    /// <summary>The largest integer a value is held in exactly, in bits (39 456 digits). The exact sum of two SDIDI values spans at most 12 320
    /// digits (10^6144 down to 10^-6176), so that sum, and the product of two such sums, are exact.</summary>
    internal const long MaxBits = 1L << 17;

    /// <summary>No integer of <see cref="MaxBits"/> bits has more decimal digits.</summary>
    private const int ExactDigits = 39_457;

    /// <summary>The significant digits kept of a value whose exact integer would pass <see cref="MaxBits"/>: every integer digit a value of
    /// the program can have (<see cref="MaxIntegerDigits"/>), the 38 fraction digits of the finest fixed-point receiver, and guard digits, so such a
    /// value lands in any receiver, in any rounding mode, as the exact value would.</summary>
    internal const int HeldDigits = 6_200;

    /// <summary>The scale of the least magnitude a nonzero value of the program is held at, 10^-40000: far below 10^-6176, the least magnitude
    /// the SDIDI has.</summary>
    internal const int LeastMagnitudeScale = 40_000;

    /// <summary>An order of magnitude past every range: a power whose order leaves ±2^28 while it is formed is out of the range of a value of the
    /// program, or below its least magnitude, whatever factors are left.</summary>
    private const long FarOrder = 1L << 28;

    /// <summary>The most zeros an alignment appends: more than the span of any two values of the program.</summary>
    private const long MaxShift = 1L << 20;

    /// <summary>The exact integer; the value is <c>Value × 10^-Scale</c>.</summary>
    internal BigInteger Value { get; }

    /// <summary>The decimal scale the integer is written at (negative for an integer with trailing zeros).</summary>
    internal int Scale { get; }

    /// <summary>A working value: a number a body forms on the way to its result (the numerator <c>n·Σdᵢ² − (Σdᵢ)²</c> of
    /// VARIANCE, the discount's power <c>(1 + rate)^n</c> of PRESENT-VALUE) which is n² times the variance, or the value times the
    /// power, and so may pass the <see cref="MaxIntegerDigits"/> of a program's value while the result they form is in range. It has
    /// no range of its own, and neither has any sum, difference, product or power it takes part in;
    /// the result is range-checked where a consumer lands it (<see cref="CobolDec"/>'s carrier), as every value of the program is.</summary>
    internal bool Working { get; }

    private CobolBig(BigInteger value, int scale, bool working = false) => (Value, Scale, Working) = (value, scale, working);

    /// <summary>This value as a working value (<see cref="Working"/>).</summary>
    internal CobolBig AsWorking() => Working ? this : new(Value, Scale, working: true);

    internal int Sign => Value.Sign;

    /// <summary>The decimal digits of the unscaled magnitude.</summary>
    internal string MagnitudeDigits() => BigInteger.Abs(Value).ToString(System.Globalization.CultureInfo.InvariantCulture);

    // ── construction ────────────────────────────────────────────────────────────────────────────────────────

    private static CobolSizeError Overflow() => CobolSizeError.Overflow("a native intermediate exceeds the exact range "
        + "(|value| >= 10^6145; ISO §2023:14.7.5 GR5 — the implementor-defined intermediate range is checked, "
        + "WiseOwl COBOL's conformance statement, DOC-A.1-179: EC-SIZE-OVERFLOW)");

    /// <summary>The one place a value this form computed is held: <c>value × 10^-scale</c>, exact while its integer fits <see cref="MaxBits"/> bits,
    /// else its first <see cref="HeldDigits"/> digits by round-to-odd (an inexact value keeps an odd last digit, so whatever rounds it next, two
    /// digits coarser or more, sees the exact value on the same side of every boundary). The range is asked of the value: EC-SIZE-OVERFLOW past
    /// <see cref="MaxIntegerDigits"/> integer digits (a <paramref name="working"/> value is exempt), and a nonzero value below
    /// 10^-<see cref="LeastMagnitudeScale"/> is held at that magnitude.</summary>
    private static CobolBig Of(BigInteger value, long scale, bool working = false)
    {
        if (value.IsZero) return new(value, (int)Math.Clamp(scale, -MaxIntegerDigits, LeastMagnitudeScale), working);
        if (value.GetBitLength() > MaxBits)
        {
            int drop = Digits(BigInteger.Abs(value)) - HeldDigits;
            value = BigInteger.DivRem(value, Pow10(drop), out BigInteger dropped);
            if (!dropped.IsZero && value.IsEven) value += dropped.Sign;
            scale -= drop;
        }
        if (working) return Math.Abs(scale) < FarOrder ? new(value, (int)scale, working: true) : throw Overflow();
        long order = Digits(BigInteger.Abs(value)) - scale;
        return order > MaxIntegerDigits ? throw Overflow()
            : order <= -LeastMagnitudeScale ? new(value.Sign, LeastMagnitudeScale)
            : new(value, (int)scale);
    }

    /// <summary>The digits this nonzero value has before its decimal point (zero or fewer for one below 1/10): it lies in
    /// <c>[10^(Order - 1), 10^Order)</c>.</summary>
    private long Order => Digits(BigInteger.Abs(Value)) - (long)Scale;

    /// <summary>Is this a nonzero value nearer to zero than every value the SDIDI holds?</summary>
    internal bool IsBelowSdidi => Scale > -CobolDec.MinExp && !Value.IsZero && Order <= CobolDec.MinExp;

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

    /// <summary>The magnitude of an integer value as little-endian bytes; digits past the point, which an integer position's intake has
    /// already removed, are truncated.</summary>
    internal byte[] IntegerMagnitudeBytes() => BigInteger.Abs(IntegerPart(floor: false, out _).Value).ToByteArray(isUnsigned: true);

    /// <summary>This value written as an integer at scale 0, the exponent of a power (<see cref="Pow"/>), when it is one.</summary>
    internal bool TryInteger(out CobolBig integer)
    {
        integer = IntegerPart(floor: false, out bool fraction);
        return !fraction;
    }

    /// <summary>An integer (<see cref="TryInteger"/>) as its nearest binary64.</summary>
    internal double IntegerToDouble() => (double)Value;

    /// <summary>An SDIDI value exactly, at its own exponent.</summary>
    internal static CobolBig FromDec(CobolDec value) => new(value.Sig, -value.Exp);

    /// <summary>A binary64's exact value: <c>m × 2^e</c> with <c>m</c> odd, as <c>m × 5^k</c> at scale <c>k</c> for a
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

    /// <summary>A finite binary64 as <c>(-1)^negative × mantissa × 2^exponent</c> with the mantissa odd (a zero has mantissa 0): the one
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

    /// <summary>The exact value of a finite binary64 at a decimal scale, rounded to an integer: the value is formed as a signed
    /// numerator over a positive denominator, <c>v·10^scale = ±mantissa·5^scale·2^(exponent+scale)</c> from <see cref="SplitBinary64"/>, with a
    /// negative scale's 5^|scale| and a negative exponent+scale's 2^|exponent+scale| joining the denominator. The mantissa is odd,
    /// so the ratio is in lowest terms as to 2 and "the denominator is 1" is exactly "the value has no digits past this scale".
    /// The binary64 lane's landing rounds this ratio (<see cref="TryLandBinary64"/>) and keeps its low-order digits
    /// (<see cref="LowOrderDigitsOfBinary64"/>); the one decomposition lives here, so <c>CobolFloat</c> keeps none of its own and does no such
    /// arithmetic outside the one file the value model's BigInteger ban exempts.</summary>
    private static BigInteger Binary64AtScale(double v, int scale, CobolRounding mode)
    {
        var (negative, mantissa, exponent) = SplitBinary64(v);
        BigInteger num = negative ? -mantissa : mantissa, den = BigInteger.One;
        if (scale >= 0) num *= BigInteger.Pow(5, scale); else den = BigInteger.Pow(5, -scale);
        int e2 = exponent + scale;
        if (e2 >= 0) num <<= e2; else den <<= -e2;
        // The quotient rounds through the one CobolNum.RoundDiv kernel (its divisor is positive by construction).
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

    /// <summary>The 38 low-order digits, sign kept, of a finite binary64's exact value at <paramref name="scale"/> fraction digits,
    /// rounded per <paramref name="mode"/>, the digits a truncating landing keeps of a value the Int128 carrier
    /// cannot hold (the receiver's own store then keeps its low-order digits of these, so the composition is exact whenever the
    /// receiver's digit positions fit under 38 minus the landing's excess scale, which <c>ReceiverContext.WorkingScale</c>'s cap
    /// guarantees). It is <see cref="Binary64AtScale"/>, the same exact expansion the in-carrier landing uses, taken modulo
    /// 10^38, so "past the carrier" changes only which digits survive, never what the value is. Its callers guard non-finite
    /// before calling.</summary>
    internal static Int128 LowOrderDigitsOfBinary64(double v, int scale, CobolRounding mode) =>
        (Int128)(Binary64AtScale(v, scale, mode) % Pow10(38));        // sign-preserving remainder: the low-order digits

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

    /// <summary>The value as an SDIDI, when it has at most 34 digits and an exponent of the SDIDI's.</summary>
    internal bool TryToDec(out CobolDec dec)
    {
        bool fits = Scale <= -CobolDec.MinExp && BigInteger.Abs(Value) < Pow10(34);
        dec = fits ? new CobolDec((Int128)Value, -Scale) : default;
        return fits;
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

    private static int Guard(long digits) => digits > MaxShift ? throw Overflow() : (int)digits;

    // ── the operations ──────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The integer of this value written at <paramref name="scale"/> (at least <see cref="Scale"/>): only zeros appended.</summary>
    private BigInteger At(int scale) => scale == Scale || Value.IsZero ? Value : Value * Pow10(Guard((long)scale - Scale));

    /// <summary>The exact sum or difference, at the larger of the two scales. Where one operand lies wholly below the digits that are kept of the
    /// other (<see cref="Of"/>), only its sign is read: it moves the last kept digit of the larger one off that operand's own value.</summary>
    internal static CobolBig Add(CobolBig a, CobolBig b, bool subtract)
    {
        if (subtract) b = Negate(b);
        int scale = Math.Max(a.Scale, b.Scale);
        bool working = a.Working || b.Working;
        if (!a.Value.IsZero && !b.Value.IsZero && Math.Abs((long)a.Scale - b.Scale) > ExactDigits)
        {
            long orderA = a.Order, orderB = b.Order;
            if (Math.Max(orderA, orderB) + scale > 2 * ExactDigits + 2)   // neither is longer than ExactDigits, so there is a gap between them
            {
                (CobolBig large, CobolBig small, long order) = orderA > orderB ? (a, b, orderA) : (b, a, orderB);
                long place = Math.Max(large.Scale, HeldDigits - order) + 2;
                return Of(large.Value * Pow10(Guard(place - large.Scale)) + small.Sign, place, working);
            }
        }
        return Of(a.At(scale) + b.At(scale), scale, working);
    }

    internal static CobolBig Negate(CobolBig a) => new(-a.Value, a.Scale, a.Working);

    /// <summary>The exact product, at the sum of the scales.</summary>
    internal static CobolBig Mul(CobolBig a, CobolBig b) => Of(a.Value * b.Value, (long)a.Scale + b.Scale, a.Working || b.Working);

    /// <summary>The power <c>b ** n</c> of an integer n ≥ 1 (<see cref="TryInteger"/>), held as every value of this form is (<see cref="Of"/>): exact,
    /// GnuCOBOL's <c>cob_decimal_pow</c> (<c>mpz_pow_ui</c> with the scale times n), while its integer fits <see cref="MaxBits"/> bits, else its first
    /// <see cref="HeldDigits"/> digits. Only the value decides whether it is in range, and the time is bounded for every exponent.</summary>
    internal static CobolBig Pow(CobolBig b, CobolBig n)
    {
        var (value, scale) = Power(b, n.Value);
        return Of(value, scale, b.Working);
    }

    /// <summary><c>1 / (b ** n)</c> of a nonzero b and an integer n ≥ 1, the value of <c>b ** (-n)</c> (§2023:8.8.1.5.4 GR3): the quotient of the
    /// power reduced once, by round-to-odd, to <paramref name="digits"/> significant digits. The power is no value of the program and has no
    /// range; the reciprocal has.</summary>
    internal static CobolBig ReciprocalPower(CobolBig b, CobolBig n, int digits)
    {
        var (value, scale) = Power(b, n.Value);
        var (magnitude, exponent) = OddQuotient(BigInteger.One, 0, BigInteger.Abs(value), -scale, digits);
        return Of(value.Sign < 0 ? -(BigInteger)magnitude : magnitude, -(long)exponent);
    }

    /// <summary>The integer and the scale of <c>b ** n</c>, before its range is asked. The base's trailing zero digits move into the scale
    /// first (<c>1000 ** 30</c> stays small), and a base of magnitude one is closed-form.</summary>
    private static (BigInteger Value, long Scale) Power(CobolBig b, BigInteger n)
    {
        if (b.Value.IsZero) return (BigInteger.Zero, Saturated(b.Scale * n));
        var (magnitude, scale) = Stripped(b);
        var (power, powerScale) = magnitude.IsOne ? (BigInteger.One, Saturated(scale * n))
            : magnitude.GetBitLength() * n <= MaxBits ? (BigInteger.Pow(magnitude, (int)n), scale * (long)n)
            : HeldPower(magnitude, scale, n);
        return (b.Value.Sign < 0 && !n.IsEven ? -power : power, powerScale);
    }

    /// <summary>The magnitude of a nonzero value as an integer that is no multiple of 10, and its scale.</summary>
    private static (BigInteger Magnitude, long Scale) Stripped(CobolBig v)
    {
        BigInteger magnitude = BigInteger.Abs(v.Value);
        long scale = v.Scale;
        while (magnitude.IsEven && (magnitude % 10).IsZero)
        {
            magnitude /= 10;
            scale--;
        }
        return (magnitude, scale);
    }

    /// <summary>Is <c>b ** e</c> a rational number, and of which root is it a power (a zero base or exponent answers false):
    /// with e = p/q in lowest terms, <c>b ** e</c> is <c>root ** p</c> for the decimal number <paramref name="root"/> = b ** (1/q), when there is one.
    /// An integer e has b itself for its root. For any other, b is written u × 10^k with u no multiple of 10; the root is g × 10^j, g no multiple of 10 either,
    /// and g ** q is none, so u = g ** q and k = j × q, each asked by itself. (A rational root of a decimal number is a decimal number: its denominator's q-th power divides a power
    /// of 10.)</summary>
    internal static bool TryRoot(CobolBig b, CobolBig e, out CobolBig root, out CobolBig power)
    {
        (root, power) = (b, e);
        if (e.Value.IsZero || b.Value.IsZero) return false;
        var (p, places) = Stripped(e);
        // p is no multiple of 10, so q has the whole of 2^places or of 5^places; no q past the base's bits, or its scale for a power of ten, has a root.
        if (places > 17) return false;
        if (places > 0)
        {
            BigInteger ten = Pow10((int)places), common = BigInteger.GreatestCommonDivisor(p, ten);
            long q = (long)(ten / common);
            p /= common;
            var (magnitude, scale) = Stripped(b);
            if (b.Value.Sign < 0 || scale % q != 0 || !TryIntegerRoot(magnitude, q, out BigInteger g)) return false;
            root = new(g, (int)(scale / q));
        }
        else if (places < 0) p *= Pow10(Guard(-places));
        power = new(e.Value.Sign < 0 ? -p : p, 0);
        return true;
    }

    /// <summary>The integer whose <paramref name="q"/>-th power (q ≥ 2) <paramref name="u"/> ≥ 1 is, if there is one: Newton's iteration from the binary64
    /// estimate, whose fixed point the root is, and the exact power decides.</summary>
    private static bool TryIntegerRoot(BigInteger u, long q, out BigInteger root)
    {
        root = u;
        if (u.IsOne) return true;
        double estimate = Math.Exp(BigInteger.Log(u) / q);
        if (q >= u.GetBitLength() || double.IsInfinity(estimate)) return false;   // the root would be below 2, or is past every binary64 result
        root = new BigInteger(Math.Round(estimate));
        // An estimate below 2^40 is within a half of the root; a longer one is refined.
        while (root > 1L << 40)
        {
            BigInteger step = (u / BigInteger.Pow(root, (int)q - 1) - root) / q;
            root += step;
            if (step.IsZero) break;
        }
        for (BigInteger near = root - 1; near <= root + 1; near++)
            if (near > BigInteger.One && BigInteger.Pow(near, (int)q) == u)
            {
                root = near;
                return true;
            }
        return false;
    }

    private static long Saturated(BigInteger scale) => (long)BigInteger.Clamp(scale, -FarOrder, FarOrder);

    /// <summary>The first <see cref="HeldDigits"/> digits of a power whose exact integer is longer than <see cref="MaxBits"/>, by round-to-odd: square and
    /// multiply on truncated integers. A truncation to p digits loses less than the relative part 10^(1 - p), and the losses of a product add, so
    /// the power lies between the integer formed and that integer plus a bound the loop counts. When both begin with the same digits, those are the
    /// power's own, and it is inexact in them, because its integer has no factor 10. Otherwise (a power like <c>(1 + 10^-9000) ** 5</c>, whose
    /// digits past the first are far away) the precision doubles, at most until nothing is truncated.</summary>
    private static (BigInteger Value, long Scale) HeldPower(BigInteger magnitude, long scale, BigInteger n)
    {
        for (int precision = HeldDigits + 64; ; precision *= 2)
        {
            (int Digits, BigInteger Power) divisor = (0, BigInteger.One);
            BigInteger factor = magnitude, factorLosses = BigInteger.Zero;
            long factorScale = scale;
            Shorten(ref factor, ref factorScale, ref factorLosses);
            BigInteger power = factor, losses = factorLosses;
            long powerScale = factorScale;
            for (int bit = (int)n.GetBitLength() - 2; bit >= 0; bit--)
            {
                (power, powerScale, losses) = (power * power, powerScale * 2, losses * 2);
                Shorten(ref power, ref powerScale, ref losses);
                if (!(n >> bit).IsEven)
                {
                    (power, powerScale, losses) = (power * factor, powerScale + factorScale, losses + factorLosses);
                    Shorten(ref power, ref powerScale, ref losses);
                }
                // A power out of every range is farther out with each factor left: only its order counts.
                long order = LeastDigits(power) - powerScale;
                if (Math.Abs(order) > FarOrder) return (BigInteger.One, order > 0 ? -FarOrder : FarOrder);
            }
            int below = Digits(power) - HeldDigits;
            BigInteger unit = Pow10(below), held = power / unit;
            // power < 10^(precision + 1) and the whole loss is below 2 × losses × 10^(1 - precision) of it, so below 200 × losses.
            if (held == (power + 200 * losses + 1) / unit) return (held.IsEven ? held + 1 : held, powerScale - below);

            void Shorten(ref BigInteger value, ref long valueScale, ref BigInteger valueLosses)
            {
                int drop = LeastDigits(value) - precision;
                if (drop <= 0) return;
                if (divisor.Digits != drop) divisor = (drop, Pow10(drop));
                value /= divisor.Power;
                valueScale -= drop;
                valueLosses += 1;
            }
        }
    }

    /// <summary>The digits of a positive integer, or one fewer, from its bit length alone.</summary>
    private static int LeastDigits(BigInteger magnitude) => (int)((magnitude.GetBitLength() - 1) * 0.30102999566398119) + 1;

    /// <summary>The quotient truncated toward zero at <paramref name="scale"/> fraction digits (<c>trunc(a × 10^(bScale + scale − aScale) / b)</c>).
    /// A zero divisor raises <see cref="CobolSizeError.ZeroDivide"/> (ISO §2023:14.7.5 case 2).</summary>
    internal static CobolBig DivTruncated(CobolBig a, CobolBig b, int scale)
    {
        if (b.Value.IsZero) throw CobolSizeError.ZeroDivide();
        long exp = (long)b.Scale + scale - a.Scale;
        BigInteger numerator = a.Value, denominator = b.Value;
        if (exp >= 0) numerator *= Pow10(Guard(exp)); else denominator *= Pow10(Guard(-exp));
        return Of(BigInteger.Divide(numerator, denominator), scale);
    }

    /// <summary>The exact quotient of two values reduced to the SDIDI's 34 digits once (<see cref="CobolWide.QuotientDec(int, CobolWide, int, CobolRounding, bool)"/>'s
    /// rule over this form): the dividend scaled until the integer quotient has 36 to 37 digits, the true remainder the sticky bit, and
    /// <see cref="CobolDec.Round34Wide"/> the one rounding, round-to-odd with <paramref name="jam"/> (a native final-transfer quotient),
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

    /// <summary>The exact quotient of two decimal values reduced by round-to-odd to <paramref name="digits"/> significant digits (DOC-A.1-123):
    /// numerator × 10^<paramref name="numeratorExp"/> over denominator × 10^<paramref name="denominatorExp"/>, the
    /// dividend scaled until the integer quotient holds more than <paramref name="digits"/> digits, the true remainder and any dropped
    /// digit the sticky bit, and an inexact quotient keeps an odd last digit. A receiver at least two digits coarser than
    /// <paramref name="digits"/> then rounds this value, in any §2023:14.7.4.3 mode, exactly as it would round the exact quotient.
    /// <see cref="QuotientDec"/> is the 34-digit form for an SDIDI result; this one serves a floating-point edited receiver whose significand
    /// holds 33 to 36 digits (§2023:13.18.40.3 SR15), which an SDIDI cannot round once. <paramref name="digits"/> is at most 38, so the
    /// significand is an <see cref="Int128"/>. An exact quotient keeps the preferred exponent, the dividend's less the divisor's. A zero
    /// divisor raises <see cref="CobolSizeError.ZeroDivide"/>.</summary>
    internal static CobolDec QuotientToOdd(BigInteger numerator, long numeratorExp, BigInteger denominator, long denominatorExp, int digits)
    {
        if (denominator.IsZero) throw CobolSizeError.ZeroDivide();
        if (numerator.IsZero) return CobolDec.Zero(numeratorExp - denominatorExp);
        var (magnitude, exponent) = OddQuotient(BigInteger.Abs(numerator), numeratorExp, BigInteger.Abs(denominator), denominatorExp, digits);
        return new CobolDec((numerator.Sign < 0) != (denominator.Sign < 0) ? -(Int128)magnitude : (Int128)magnitude, exponent);
    }

    /// <summary>The magnitude and the exponent of <see cref="QuotientToOdd"/>, of positive operands.</summary>
    private static (UInt128 Magnitude, int Exponent) OddQuotient(BigInteger numerator, long numeratorExp, BigInteger denominator, long denominatorExp, int digits)
    {
        long preferred = numeratorExp - denominatorExp;
        var (quotient, steps, inexact) = TruncatedQuotient(numerator, denominator, headroom: digits + 1, cap: digits);
        int exp = (int)Math.Clamp(preferred - steps, int.MinValue, int.MaxValue);
        if (inexact && quotient.IsEven) quotient += 1;                       // round to odd: an inexact quotient keeps an odd digit
        UInt128 low = (UInt128)quotient;
        // An exact quotient is held at the preferred exponent: the one reduction every SDIDI quotient takes (CobolDec.Div's).
        if (!inexact) low = DecUnscaled.ToPreferredExponent(low, ref exp, (int)Math.Clamp(preferred, int.MinValue, int.MaxValue));
        return (low, exp);
    }

    /// <summary>The digit phase of every exact SDIDI quotient, once: <paramref name="magnitude"/> pre-scaled so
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

    /// <summary>The exact quotient landed once at <paramref name="toScale"/>: the final transfer of a native
    /// <c>COMPUTE R = a / b</c> over exact operands, rounded once in the receiver's <paramref name="mode"/> from the true remainder and
    /// landed as <see cref="ToUnscaled"/> lands a value, a quotient the receiver cannot hold keeps the exact quotient's own low-order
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
        BigInteger dividend = a.At(scale), divisor = b.At(scale);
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
        return BigInteger.Compare(a.At(scale), b.At(scale));
    }

    // ── landing in a binary64 ───────────────────────────────────────────────────────────────────────────────

    /// <summary>The magnitude of this value, for <see cref="FloatResultant"/>'s binary64 rounding.</summary>
    internal Binary64Magnitude Magnitude() => new(BigInteger.Abs(Value), Scale);

    /// <summary>The exact magnitude <c>Mag × 10^-Scale</c> and the four questions the BINARY64 rounding asks of it, answered in integer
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

    /// <summary>The value reduced to the SDIDI's 34 significant digits once: round-to-odd with <paramref name="jam"/> (the lowering a
    /// consumer with no exact form takes, <see cref="CobolWide.ToDec"/>'s rule), else in <paramref name="mode"/>.</summary>
    internal CobolDec ToDec(CobolRounding mode, bool jam)
    {
        if (Value.IsZero) return CobolDec.Zero(-(long)Scale);
        // 35 digits are kept (the 34 of the image and the round digit) because CobolDec.Round34Wide reads the round digit from the one
        // digit it drops itself: cut to exactly 34 here, the digit is gone and a nearest mode never rounds up.
        var (significand, exponent, sticky) = LeadingDigits(35);
        return CobolDec.Round34Wide(0, DecUnscaled.UAbs(significand), Value.Sign < 0, exponent, mode, sticky, jam);
    }

    /// <summary>The leading <paramref name="kept"/> digits (at most 38) of the value: the signed significand (the whole of a shorter value), the power
    /// of ten of its last digit, and whether any digit below it is nonzero.</summary>
    internal (Int128 Significand, int Exponent, bool Sticky) LeadingDigits(int kept)
    {
        BigInteger magnitude = BigInteger.Abs(Value);
        int excess = Digits(magnitude) - kept;
        bool sticky = false;
        long exponent = -(long)Scale;
        if (excess > 0)
        {
            magnitude = BigInteger.DivRem(magnitude, Pow10(excess), out BigInteger dropped);
            sticky = !dropped.IsZero;
            exponent += excess;
        }
        return ((Int128)(Value.Sign < 0 ? -magnitude : magnitude), (int)Math.Clamp(exponent, int.MinValue, int.MaxValue), sticky);
    }

    /// <summary>The final transfer (<see cref="CobolWide.ToUnscaled"/>'s rule over this form): moved to <paramref name="toScale"/> and
    /// rounded once in the receiver's <paramref name="mode"/> (PROHIBITED raises on an inexact value), then landed as <see cref="Land"/>.</summary>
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

    /// <summary>The magnitude of a binary64 at <paramref name="scale"/>, rounded once, below 2^128 (<see cref="LandMagnitude"/>).</summary>
    internal static UInt128 MagnitudeOfBinary64(double v, int scale, CobolRounding mode, bool checkedTransfer) => LandMagnitude(Binary64AtScale(v, scale, mode), mode, checkedTransfer);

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
