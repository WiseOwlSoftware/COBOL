// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using System.Globalization;
using System.Numerics;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// The floating-point (COMP-1/COMP-2/FLOAT-SHORT/-LONG/-EXTENDED) value helpers (numeric design D16). A float
/// elementary item holds a native IEEE <see cref="float"/>/<see cref="double"/>; the arithmetic pipeline evaluates
/// any float-bearing expression in binary64. This class is the boundary between that native-double world and the
/// scaled-integer substrate (<see cref="CobolNum"/>): <see cref="ToScaled"/> lands a double into an unscaled
/// <see cref="Int128"/> at a receiver's scale (so the existing store funnel applies ROUNDED + SIZE ERROR), and
/// <see cref="Display(double)"/> renders the algebraic value for DISPLAY (ISO §2023:14.9.11.4 GR1 — implementor-defined).
/// </summary>
[GeneratedCodeCallable]
public static class CobolFloat
{
    /// <summary>DISPLAY of a float item (§2023:14.9.11.4 GR1, implementor-defined): the .NET shortest round-trippable
    /// decimal in the invariant culture (a leading '-' only when negative; E-notation for extreme magnitudes, as
    /// .NET produces). The ONE float→string path — never a bare <c>.ToString()</c>.</summary>
    [GeneratedCodeCallable]
    public static string Display(float v) => v.ToString(CultureInfo.InvariantCulture);

    /// <inheritdoc cref="Display(float)"/>
    [GeneratedCodeCallable]
    public static string Display(double v) => v.ToString(CultureInfo.InvariantCulture);

    /// <summary>⛔ THE ONE scaled-value→double conversion: the CORRECTLY-ROUNDED double of the
    /// algebraic value <c>unscaled × 10^(−scale)</c>. Two paths, both single-rounded: when the unscaled magnitude
    /// fits 2^53 and |scale| ≤ 22, both operands are EXACT doubles and one IEEE divide/multiply rounds once; past
    /// either bound, one decimal parse of the value's scientific text (<c>double.Parse</c> is IEEE correctly rounded
    /// in this runtime). It replaced <c>(double)(x) / 10^scale</c> with an emit-time repeated-multiplication
    /// divisor — exact only through 1e22, so at scale ≥ 23 the divisor sat one ulp low and a LEGAL
    /// <c>ASIN(|x| ≤ 1)</c> argument (§2023:15.10.3 AR2) arrived above 1.0, evaluated NaN and drew the §2023:15.3
    /// EC-ARGUMENT-FUNCTION where §2023:15.10.4 RV1 requires an approximation of the arcsine; <c>CobolDec.ToDouble</c>'s
    /// <c>(double)Sig * Math.Pow(10, Exp)</c> failed independently at other scales. A NEGATIVE scale (a PICTURE-P
    /// trailing-scaled operand, or an SDIDI with a positive exponent) multiplies: 10^(−scale).</summary>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double ScaledToDouble(Int128 unscaled, int scale)
    {
        if (scale == 0) return (double)unscaled;
        // ⛔ The magnitude test is on the UNSIGNED magnitude: negating the signed value leaves
        // Int128.MinValue (-2^127, a legal signed 16-byte COMP-5 value) unchanged and NEGATIVE, so it passed
        // "≤ 2^53" and (long)unscaled kept its low 64 bits — zero. DecUnscaled.UAbs is the MinValue-safe magnitude.
        if (DecUnscaled.UAbs(unscaled) <= (1UL << 53) && scale is >= -22 and <= 22)
        {
            double v = (double)(long)unscaled;                 // exact: |value| ≤ 2^53
            return scale > 0 ? v / ExactPow10(scale) : v * ExactPow10(-scale);
        }
        // The slow path: one correctly-rounded decimal parse of "<unscaled>E<-scale>", formatted on the stack.
        Span<char> text = stackalloc char[ScientificTextCapacity];
        return double.Parse(ScientificText(unscaled, scale, text), NumberStyles.Float, CultureInfo.InvariantCulture);
    }

    /// <summary>⛔ THE ONE scaled-value→binary32 conversion: the CORRECTLY-ROUNDED binary32 of the
    /// algebraic value <c>unscaled × 10^(−scale)</c> in ONE rounding (ISO §2023:14.6.8.3 GR2: "in a manner consistent
    /// with the specifications of ISO/IEC 60559:2020", one conversion under roundTiesToEven). Narrowing
    /// <see cref="ScaledToDouble"/> is a SECOND rounding: a value a hair above a binary32 midpoint rounds onto the
    /// midpoint in binary64 and the cast then ties to even, storing the lower neighbour. When the unscaled magnitude
    /// fits 2^24 and |scale| ≤ 10 both operands are exact binary32 values (10^10 = 2^10·5^10, 5^10 &lt; 2^24), so one
    /// IEEE single divide/multiply rounds once; past either bound, one decimal parse of the value's scientific text
    /// (<c>float.Parse</c> is IEEE correctly rounded in this runtime). ±Infinity is the overflow
    /// result — the caller's checked store decides whether that raises.</summary>
    [GeneratedCodeCallable]
    public static float ScaledToSingle(Int128 unscaled, int scale)
    {
        if (unscaled == 0) return 0f;
        if (DecUnscaled.UAbs(unscaled) <= (1UL << 24) && scale is >= -10 and <= 10)   // unsigned magnitude: MinValue-safe
        {
            float v = (float)(int)unscaled;                    // exact: |value| ≤ 2^24
            return scale > 0 ? v / ExactPow10Single(scale) : v * ExactPow10Single(-scale);
        }
        Span<char> text = stackalloc char[ScientificTextCapacity];
        return float.Parse(ScientificText(unscaled, scale, text), NumberStyles.Float, CultureInfo.InvariantCulture);
    }

    /// <summary>The correctly-rounded binary64 of an UNSIGNED magnitude <c>magnitude × 10^(−scale)</c> past the signed
    /// carrier (<c>FloatResultant</c>'s exact magnitude reaches 2^128 − 1): the same decimal parse as
    /// <see cref="ScaledToDouble"/>'s slow path, for the one value range <see cref="Int128"/> cannot hold.</summary>
    internal static double ScaledMagnitudeToDouble(UInt128 magnitude, int scale)
    {
        Span<char> text = stackalloc char[ScientificTextCapacity];
        return double.Parse(ScientificText(magnitude, scale, text), NumberStyles.Float, CultureInfo.InvariantCulture);
    }

    /// <summary>The longest <see cref="ScientificText{T}"/>: a signed <see cref="Int128"/> (39 digits and a sign,
    /// <c>-170141183460469231731687303715884105728</c>; a <see cref="UInt128"/> is 39 digits), the <c>E</c>, and a
    /// signed <see cref="int"/> exponent (10 digits and a sign) is 52 characters; 64 leaves headroom.</summary>
    private const int ScientificTextCapacity = 64;

    /// <summary>The slow-path text of the scaled→binary conversions: the algebraic value <c>mantissa × 10^(−scale)</c>
    /// as <c>&lt;mantissa&gt;E&lt;−scale&gt;</c> in the invariant culture, written into <paramref name="buffer"/> (the
    /// caller's <see cref="ScientificTextCapacity"/> stack buffer) so the parse allocates nothing (it
    /// replaced three intermediate strings per conversion; the witness is
    /// <c>tests/WiseOwl.Cobol.Benchmarks/Numeric/ScaledFloatBenchmarks.cs</c>). Only the 128-bit carriers reach it,
    /// which is what bounds the buffer.</summary>
    private static ReadOnlySpan<char> ScientificText<T>(T mantissa, int scale, Span<char> buffer)
        where T : IBinaryInteger<T>
    {
        if (!mantissa.TryFormat(buffer, out int length, default, CultureInfo.InvariantCulture))
            throw new UnreachableException($"{ScientificTextCapacity} characters hold every 128-bit integer");
        buffer[length++] = 'E';
        if (!(-scale).TryFormat(buffer[length..], out int exponentLength, default, CultureInfo.InvariantCulture))
            throw new UnreachableException($"{ScientificTextCapacity} characters hold every 128-bit integer and int exponent");
        return buffer[..(length + exponentLength)];
    }

    /// <summary>10^<paramref name="n"/> for 0 ≤ n ≤ 10 as a binary32, exact. Switch arms, not an array: an array can be written after its initializer ran, which the [CorrectlyRounded] walk
    /// refuses (kb/Work PB6898 decision 5), and a span over constant data allocates on every read in unoptimized code.</summary>
    private static float ExactPow10Single(int n) => n switch
    {
        0 => 1f, 1 => 1e1f, 2 => 1e2f, 3 => 1e3f, 4 => 1e4f, 5 => 1e5f, 6 => 1e6f, 7 => 1e7f, 8 => 1e8f, 9 => 1e9f, 10 => 1e10f,
        _ => throw new ArgumentOutOfRangeException(nameof(n), n, "10^n is exact in binary32 only for 0..10"),
    };

    /// <summary>⛔ THE ONE WAY GENERATED CODE MATERIALIZES A FLOAT FROM ITS INTERCHANGE BITS (ISO §2023:14.9.39.4 rules
    /// 33–35 — the SET Format-15 canonical values). An OPAQUE call, deliberately: a
    /// <c>BitConverter.Int32BitsToSingle(&lt;constant&gt;)</c> written inline in the generated C# is a JIT
    /// constant, and RyuJIT carries a floating constant as a <c>double</c> — so an optimized build folded the
    /// binary32 signaling NaN <c>0x7F800001</c> through a binary32 → binary64 conversion and stored the QUIET
    /// <c>0x7FC00001</c> (measured: Release, x64, .NET 10; the unoptimized build kept the bits). No arithmetic and
    /// no conversion can reach the bits through a <see cref="MethodImplOptions.NoInlining"/> call whose argument
    /// is an integer, so rule 35's "canonical representation of a signaling NaN" survives by construction, not
    /// by the JIT's current folding policy. The binary64 twin is not affected today and takes the same shape so
    /// there is one mechanism, not a width-dependent pair.</summary>
    [GeneratedCodeCallable]
    [System.Runtime.CompilerServices.MethodImpl(System.Runtime.CompilerServices.MethodImplOptions.NoInlining)]
    public static float FromBinary32Bits(uint bits) => BitConverter.UInt32BitsToSingle(bits);

    /// <inheritdoc cref="FromBinary32Bits"/>
    [GeneratedCodeCallable]
    [System.Runtime.CompilerServices.MethodImpl(System.Runtime.CompilerServices.MethodImplOptions.NoInlining)]
    public static double FromBinary64Bits(ulong bits) => BitConverter.UInt64BitsToDouble(bits);

    /// <summary>10^0 … 10^22 — every power of ten a double represents EXACTLY.</summary>
    private static double ExactPow10(int n) => n switch
    {
        0 => 1e0, 1 => 1e1, 2 => 1e2, 3 => 1e3, 4 => 1e4, 5 => 1e5, 6 => 1e6, 7 => 1e7, 8 => 1e8, 9 => 1e9, 10 => 1e10, 11 => 1e11, 12 => 1e12, 13 => 1e13, 14 => 1e14, 15 => 1e15, 16 => 1e16, 17 => 1e17, 18 => 1e18, 19 => 1e19, 20 => 1e20, 21 => 1e21, 22 => 1e22,
        _ => throw new ArgumentOutOfRangeException(nameof(n), n, "10^n is exact in binary64 only for 0..22"),
    };

    /// <summary>The checked read of a standard-float SENDING operand (ISO §2023:14.6.13.2 GR3): return the value, but
    /// when EC-DATA-NOT-FINITE checking is enabled and the content is NaN or ±Infinity, raise the fatal
    /// EC-DATA-NOT-FINITE (via <see cref="CheckedCondition.DataNotFinite"/>). Always-emitted at the two float
    /// sending-read chokepoints (the numeric-value read and the string-image read), mirroring the always-emitted
    /// <c>CobolString.RefMod</c>: the fast path is a single <c>IsFinite</c> test then an immediate return
    /// (JIT-inlinable), so a directive-free run pays only that test and is byte-behaviour-identical. The four
    /// exemptions (class condition, sign condition, same-usage MOVE, VALIDATE) are realized as a RAW read at those
    /// sites, so this wrap never appears there.</summary>
    [GeneratedCodeCallable]
    public static double Sending(double v)
    {
        if (!double.IsFinite(v))
            ExceptionState.RaiseIfEnabled(CheckedCondition.DataNotFinite, "a NaN or infinite standard-float sending operand was referenced (ISO §2023:14.6.13.2 GR3)");
        return v;
    }

    /// <inheritdoc cref="Sending(double)"/>
    [GeneratedCodeCallable]
    public static float Sending(float v)
    {
        if (!float.IsFinite(v))
            ExceptionState.RaiseIfEnabled(CheckedCondition.DataNotFinite, "a NaN or infinite standard-float sending operand was referenced (ISO §2023:14.6.13.2 GR3)");
        return v;
    }

    /// <summary>⛔ THE OPERAND OF STANDARD-DECIMAL ARITHMETIC THAT IS A SIGNALING NaN: "the EC-DATA-INCOMPATIBLE exception condition is
    /// set to exist when an operand, or a combination of operands, results in the signaling of an 'invalid operation' state"
    /// (§2014:8.8.1.5, §2023:8.8.1.5.1). It is no size error (§2014:14.7.4 and §2023:14.7.5 name none), so a SIZE ERROR phrase does not
    /// take it. With checking for it off the statement goes on with the quiet NaN such an operation gives. A binary32 item's value arrives by
    /// <see cref="WidenContent"/>, which keeps its NaN signaling. A standard floating-point item's NaN has met
    /// EC-DATA-NOT-FINITE before, when that is checked (<see cref="Sending(double)"/>, §2023:14.6.13.2 GR3).</summary>
    [GeneratedCodeCallable]
    public static double SignalInvalid(double v)
    {
        if (double.IsNaN(v) && CobolFloatClass.Is(v, FloatClassTest.SignalingNaN)) ExceptionState.RaiseIfEnabled(CheckedCondition.DataIncompatible, SignalingOperand);
        return v;
    }

    /// <summary>A binary32 item's content as a binary64 of the same value and the same kind of NaN. The hardware's conversion makes a signaling
    /// NaN quiet, so an operand of standard-decimal arithmetic is widened here (<see cref="SignalInvalid"/> then sees which it is).</summary>
    [GeneratedCodeCallable]
    public static double WidenContent(float v) =>
        float.IsNaN(v) && CobolFloatClass.Is(v, FloatClassTest.SignalingNaN) ? BitConverter.UInt64BitsToDouble(SignalingNaN64) : v;

    /// <summary>A binary64 signaling NaN: the greatest exponent, the quiet bit clear and a nonzero fraction.</summary>
    private const ulong SignalingNaN64 = 0x7FF0_0000_0000_0001;

    private const string SignalingOperand =
        "a signaling NaN operand in standard-decimal arithmetic (ISO §2023:8.8.1.5.1 — the ISO/IEC 60559 invalid-operation state)";

    /// <summary>The checked store of a MOVE algebraic value that is a FIXED-POINT scaled sender into a SINGLE-precision
    /// receiver, converted ONCE by <see cref="ScaledToSingle"/>. A scaled value is never
    /// ±Infinity, so an infinite result IS the overflow past the single-precision range (§2023:14.9.25.4 GR6d.4.a).</summary>
    [GeneratedCodeCallable]
    public static float StoreScaledSingleChecked(float converted)
    {
        if (float.IsInfinity(converted))
            ExceptionState.RaiseIfEnabled(CheckedCondition.DataOverflow, "a MOVE algebraic value overflows the single-precision float receiver (ISO §2023:14.9.25.4 GR6d.4.a)");
        return converted;
    }

    /// <summary>The checked store of a MOVE algebraic value into a SINGLE-precision float receiver (ISO
    /// §2023:14.9.25.4 GR6d.4.a: cast to <see cref="float"/> and, when a FINITE source overflows the single-precision
    /// exponent range to ±Infinity and EC-DATA-OVERFLOW checking is enabled, raise the fatal EC-DATA-OVERFLOW (via
    /// <see cref="CheckedCondition.DataOverflow"/>). The <c>double.IsFinite(src)</c> guard keeps a NaN/±Infinity
    /// source out of overflow (that is EC-DATA-NOT-FINITE at the sending read, or the valid §2023:14.6.8.3 GR1 result under
    /// checking OFF). The test is cast-based — never <c>Math.Abs(src) &gt; float.MaxValue</c>, since a double in
    /// (float.MaxValue, ~3.4028235678e38] rounds to a FINITE <c>float.MaxValue</c>, not ±Infinity.
    /// <para>⛔ THIS OVERLOAD CANNOT SEE A DECIMAL SENDER'S MAGNITUDE — use <see cref="StoreChecked(CobolDec,bool)"/>
    /// for one. A binary64 conversion happens before this is called, so an SDIDI past binary64's range arrives
    /// ALREADY ±Infinity and <c>double.IsFinite(src)</c> is false.</para></summary>
    [GeneratedCodeCallable]
    public static float StoreSingleChecked(double src)
    {
        float r = (float)src;
        if (double.IsFinite(src) && float.IsInfinity(r))
            ExceptionState.RaiseIfEnabled(CheckedCondition.DataOverflow, "a MOVE algebraic value overflows the single-precision float receiver (ISO §2023:14.9.25.4 GR6d.4.a)");
        return r;
    }

    /// <summary>The checked store of a MOVE algebraic value that is a STANDARD-DECIMAL intermediate into a float
    /// receiver (ISO §2023:14.9.25.4 GR6d.4a).
    /// <para>⛔ THE TEST IS ON THE ALGEBRAIC VALUE, WHICH MEANS IT MUST HOLD THE <see cref="CobolDec"/> — after
    /// <see cref="CobolDec.ToDouble"/> the magnitude is gone. An SDIDI reaches ±9.999…E+6144, twenty decades past
    /// binary64 and 6100 past binary32, so <c>MOVE 1.0E+400 TO F</c> collapsed to ±Infinity at the conversion and
    /// BOTH float arms then failed to notice: the double arm was a bare cast on the premise that "a double receiver
    /// cannot overflow from a finite double" (true, but the sender reaching it stopped being a finite double), and
    /// <see cref="StoreSingleChecked(double)"/>'s finite-source guard was already false. GR6 d)4.a requires the
    /// fatal EC-DATA-OVERFLOW here: "If the algebraic value of the sending operand is farther from zero than is
    /// permitted by the usage specifications of the receiving data item, the EC-DATA-OVERFLOW exception condition
    /// is set to exist, and the content of the receiving data item is undefined" (cite.py-verified).</para>
    /// <para>A <see cref="CobolDec"/> has no infinity, so <c>IsInfinity</c> on the CORRECTLY-ROUNDED conversion is
    /// exactly "farther from zero than the usage permits" — a value between the receiver's maximum and the next
    /// representable magnitude rounds back to that maximum and is NOT an overflow, which a
    /// <c>&gt; MaxValue</c> comparison would get wrong.</para>
    /// <para>SCOPE. GR6 d)4.a binds a receiver "described with a standard floating-point usage" — FLOAT-BINARY-32
    /// and FLOAT-BINARY-64 here (§2023:13.18.60.4 GR14/GR15). For COMP-1/COMP-2/FLOAT-SHORT/FLOAT-LONG/FLOAT-EXTENDED
    /// §2023:14.6.8.3 GR1 instead says "the implementor specifies any exception conditions that might be set to
    /// exist during data conversion" (cite.py-verified), and WiseOwl COBOL's determination is the SAME condition —
    /// one rule for every float receiver, published in CONFORMANCE.md. The single-precision arm has raised it for
    /// COMP-1 since D21, so this makes the family consistent rather than adding a second regime.</para></summary>
    [GeneratedCodeCallable]
    public static double StoreChecked(CobolDec src, bool single)
    {
        // ONE rounding into the receiver's own format — a binary32 receiver never sees a binary64 detour.
        double r = single ? src.ToSingle() : src.ToDouble();
        if (double.IsInfinity(r))
            ExceptionState.RaiseIfEnabled(CheckedCondition.DataOverflow, "a MOVE algebraic value is farther from zero than the "
                + (single ? "single" : "double") + "-precision float receiver's usage permits "
                + "(ISO §2023:14.9.25.4 GR6 d)4.a)");
        return r;
    }

    /// <summary><see cref="StoreChecked"/> of an exact value. A selected float item's NaN or infinity (<c>MOVE FUNCTION MAX (I W)</c>) is
    /// stored as the item's own MOVE stores it.</summary>
    [GeneratedCodeCallable]
    public static double StoreExactChecked(CobolExact src, bool single) =>
        !src.IsNonFinite(out double content) ? StoreChecked(src.Image, single) : single ? StoreSingleChecked(content) : content;

    /// <summary>⛔ THE SIGN OF A ZERO A MOVE STORES INTO A FLOATING-POINT ITEM: "When a signed numeric item is the receiving item, the sign of
    /// the numeric value shall be represented in the receiving operand" (§2023:14.9.25.4 GR6d.2.a; §1985:VI.6.19.4 GR4b.1 "the sign of the
    /// sending operand is placed in the receiving item"), and ISO/IEC 60559 represents the sign of a zero. <paramref name="stored"/> is
    /// the converted value and <paramref name="senderNegative"/> the sender's sign; a non-zero value has its own.</summary>
    [GeneratedCodeCallable]
    public static double SendersSign(double stored, bool senderNegative) => stored == 0 && senderNegative ? -0.0 : stored;

    /// <inheritdoc cref="SendersSign(double, bool)"/>
    [GeneratedCodeCallable]
    public static float SendersSignSingle(float stored, bool senderNegative) => stored == 0 && senderNegative ? -0f : stored;

    // ── THE ONE binary64 → scaled-integer landing ────────────────────────────────────────────

    /// <summary>The EXACT value of a finite binary64 at <paramref name="scale"/> fraction digits, rounded per
    /// <paramref name="mode"/>, WHEN that value fits the <see cref="Int128"/> carrier — the ONE landing every
    /// float→fixed transfer is defined by. ISO §2023:14.6.8.2 GR1 makes it a rule and not a
    /// latitude: "If the sending operand is an intermediate data item or a data item described with a standard
    /// floating-point usage, the value is treated as if it had been converted to a fixed-point value"
    /// (cite.py-verified) — THE VALUE, which for a binary64 is the exact ±man·2^exp it holds and always a
    /// terminating decimal, never a re-rounded surrogate for it. Rule 2 leaves a FLOAT-SHORT/-LONG/-EXTENDED
    /// sender's conversion to the implementor ("the implementor defines the manner in which the value is
    /// converted to a fixed-point value", cite.py-verified) and WiseOwl COBOL's determination is that SAME exact
    /// conversion — one rule for every float sender rather than two regimes.
    /// <para>⛔ WHY NOT <c>v * 10^scale</c> IN BINARY64, which is what this replaced. That product is ITSELF a
    /// rounded double once |v|·10^scale passes 2^53, so the landing answered with a value the sender never held —
    /// and the two entry points rounded that surrogate at different scales, which is how ONE returned value
    /// reached two receivers differently: <c>MOVE FUNCTION TAN(x) TO PIC S9(28)V99</c> stored 16331239353195368.96
    /// where <c>COMPUTE</c> of the same call stored 16331239353195369.92 and the returned value is exactly
    /// 16331239353195370. §2023:15.4.1 — "the returned value is the same for all instances of a given function within a
    /// single execution of the runtime element so long as the value and order of the arguments, the collating
    /// sequence, and the locale are unchanged" (cite.py-verified) — cannot survive two transfers that disagree,
    /// and its NATIVE latitude is over "the characteristics and representation of the returned value", not over
    /// two different transfers of one representation into one receiver.</para>
    /// <para>THE FAST PATH IS A PREDICATE WITH A PROOF, not a magnitude guess. A finite double is ±man·2^exp
    /// exactly with man &lt; 2^53 (<see cref="CobolBig.SplitBinary64"/>), so v·10^scale = ±man·5^scale·2^(exp+scale): ONE
    /// integer multiply and ONE shift, both exact in the carrier whenever man·5^scale fits it. man &lt; 2^53 and
    /// 5^31 &lt; 2^72 give man·5^scale &lt; 2^125 &lt; 2^127 for every scale ≤ 31 — which covers every PICTURE
    /// fraction, since §2023:13.18.40.3 SR14 caps a PICTURE at 31 digit positions ("For data items of category
    /// numeric, and for fixed-point data items of category numeric-edited, the number of digit positions described
    /// by character-string-1 shall range from 1 through 31", cite.py-verified). A wider scale, a shift
    /// past the carrier, or a negative scale (a trailing-P receiver, whose 5^|scale| is a DIVISOR) falls to the
    /// same expansion over arbitrary precision (<see cref="CobolBig.TryLandBinary64"/>). No binary64 multiply is left anywhere in the landing.</para>
    /// <para>ROUNDING MODE PROHIBITED is never landed cut: an inexact value raises
    /// <see cref="CobolSizeError.ProhibitedInexact"/> from <c>RoundDiv</c>'s one rounding decision (§2023:14.7.4.3 GR7 —
    /// the resultant identifier is unchanged), for the checked, unchecked and intermediate forms alike.
    /// It is asked of the EXACT ratio (<c>CobolBig.TryLandBinary64</c>), never of a binary64 product, which
    /// cannot answer it: the double nearest 0.1 does NOT fit one fraction digit, yet <c>0.1 * 10.0</c> is exactly 1.0
    /// in binary64.</para></summary>
    /// <returns><c>true</c> with the landed value; <c>false</c> when <paramref name="v"/> is not finite or its
    /// exact expansion does not fit the carrier — the caller then applies ITS landing form (the
    /// CHECKED landing saturates so the store's capacity check raises the size error; the UNCHECKED one keeps the
    /// LOW-ORDER digits, which have no sentinel to truncate).</returns>
    public static bool TryExactScaled(double v, int scale, CobolRounding mode, out Int128 landed)
    {
        landed = Int128.Zero;
        if (!double.IsFinite(v)) return false;
        var (neg, man, exp) = CobolBig.SplitBinary64(v);
        if (man == 0) return true;                                  // ±0 lands zero at every scale and every mode
        if ((uint)scale <= FastScaleMax)
        {
            Int128 p = (Int128)man * Pow10.FiveAsWide(scale);       // exact: man < 2^53 and 5^31 < 2^72
            int e2 = exp + scale;
            if (e2 >= 0)
            {
                // p·2^e2 is an INTEGER — every rounding mode agrees on it; it either fits the carrier or the
                // caller's landing form answers.
                if (e2 > 126 || p > Int128.MaxValue >> e2) return false;
                p <<= e2;
                landed = neg ? -p : p;
                return true;
            }
            if (e2 >= -126)                                          // 2^-e2 is representable as the divisor
            {
                landed = CobolNum.RoundDiv(neg ? -p : p, Int128.One << -e2, mode);
                return true;
            }
        }
        return CobolBig.TryLandBinary64(v, scale, mode, out landed);
    }

    /// <summary>The widest scale <see cref="TryExactScaled"/>'s carrier fast path is PROVEN exact for: 5^31 &lt;
    /// 2^72 and a significand below 2^53 put man·5^scale below 2^125. Raising it needs the proof re-run, not a
    /// bigger number.</summary>
    private const uint FastScaleMax = 31;

    /// <summary>The CHECKED landing of a binary64 into a fixed-point receiver: the final transfer of an
    /// arithmetic statement under ON SIZE ERROR / EC-SIZE checking (D16). The value is rounded per
    /// <paramref name="mode"/> at <paramref name="scale"/> fraction digits as an UNSCALED <see cref="Int128"/> and
    /// then flows through the existing <c>FixedPointStore.TryStore</c>/<c>StoreOrRaise</c> funnel (whose rescale is
    /// identity, since we land AT the receiver scale — no double-rounding), which applies the digit capacity +
    /// SIZE ERROR check. NaN → 0 (implementor-defined; the resulting 0 is in range and exact, so the store commits
    /// it silently — NO SIZE ERROR / EC-SIZE is raised for a NaN source).
    /// <para>⛔ A VALUE THE <see cref="Int128"/> CARRIER CANNOT HOLD — ±Infinity included — RAISES
    /// <see cref="CobolSizeError"/> EC-SIZE-TRUNCATION (§2023:14.7.5 case 3 with no-phrase rule 4); it is NEVER a saturated
    /// sentinel. A sentinel handed to the store (<c>Int128.MaxValue</c>, "so the
    /// capacity check fires") would work only for a receiver whose capacity is SMALLER than the carrier. A 16-byte
    /// COMP-5 receiver's capacity IS the carrier (<c>FixedPointStore.InBinaryRange</c>: every <see cref="Int128"/> is in
    /// range), so the sentinel would pass as a legal value: <c>COMPUTE R = FUNCTION VARIANCE(A, 1) ON SIZE ERROR</c>
    /// into <c>PIC S9(19) COMP-5</c> would store 2^127 - 1 and take NOT ON SIZE ERROR, where the same statement into a
    /// <c>PIC S9(18)</c> takes ON SIZE ERROR. A sentinel is an IN-BAND signal about a value that is gone;
    /// the raise is the out-of-band one, and it is the twin of the SDIDI carrier's
    /// <c>CobolDec.ToUnscaledChecked</c>, which raises here too. The statement's size-error
    /// catch already maps it to the flag with the condition's name, and the receiver is left unchanged.</para>
    /// <para>The three float→fixed landings are the SDIDI lane's three, one for one: <see cref="ToScaledUnchecked"/>
    /// (a MOVE (§2023:14.6.8.2 GR4: "truncation on either end"), the no-phrase store (§2023:14.6.13.1.3 GR8, DOC-A.1-70),
    /// INVOKE BY CONTENT — the low-order digits), this one (a final transfer that RAISES), and
    /// <see cref="ToScaledIntermediate"/> (an INTERMEDIATE consumer — <c>CobolDec.ToUnscaledIntermediate</c>'s twin).
    /// The forms differ ONLY in what they do with a value the carrier cannot hold: the VALUE itself is
    /// <see cref="TryExactScaled"/> for all three.</para></summary>
    [GeneratedCodeCallable]
    public static Int128 ToScaled(double v, int scale, CobolRounding mode)
    {
        if (double.IsNaN(v)) return Int128.Zero;
        if (TryExactScaled(v, scale, mode, out Int128 landed)) return landed;
        // §2023:14.7.5 case 3 for a float→fixed FINAL TRANSFER no fixed-point receiver can hold because the carrier
        // cannot: the SDIDI lane's CobolDec.ToUnscaledChecked raises the same condition for the same fact.
        throw CobolSizeError.BeyondCarrier("a float result", mode);
    }

    /// <summary>The INTERMEDIATE landing of a binary64 — for a consumer that has no store and so no capacity check of
    /// its own to refuse a value: an alignment, an argument, a subscript, a count.
    /// <see cref="ToScaled"/> with the intermediate's disposition for a value the carrier cannot hold: EC-SIZE-OVERFLOW,
    /// §2023:14.7.5 case 5 (an operation on an intermediate data item whose value would be farther from zero than the
    /// intermediate allows; checked because the implementor defines the intermediate's range to be checked,
    /// DOC-A.1-179) — the twin of the SDIDI lane's <c>CobolDec.ToUnscaledIntermediate</c>, which raises the same
    /// condition for the same fact. NaN → 0.
    /// <para>⛔ NEVER A SATURATED SENTINEL. This landing does not clamp ±Infinity or a magnitude
    /// beyond the carrier to <see cref="Int128.MaxValue"/>/<see cref="Int128.MinValue"/> "so a later range test reads
    /// a huge value". A sentinel is an in-band signal about a value that is gone, and an intermediate that
    /// COMPARES or SELECTS among values loses their order through it: 1E300 and 1E301 would both land as
    /// <c>Int128.MaxValue</c>, equal. The SDIDI intermediate raises for the same pair, so the lane in force decided
    /// the answer (the two-arm shape). A consumer that WANTS a membership answer for an out-of-range value (the date
    /// functions' "out of the standard numeric time form") states its own screen before it lands
    /// (<c>DateTimeFunctions.SecondsOfReal</c>); it does not get one from this landing.</para></summary>
    [GeneratedCodeCallable]
    public static Int128 ToScaledIntermediate(double v, int scale, CobolRounding mode)
    {
        if (double.IsNaN(v)) return Int128.Zero;
        if (TryExactScaled(v, scale, mode, out Int128 landed)) return landed;
        throw CobolSizeError.IntermediateOverflow("a float intermediate is further from zero than the native Int128 carrier holds at this scale");
    }

    /// <summary>The UNCHECKED landing of a binary64 into a fixed-point receiver — a MOVE (§2023:14.6.8.2
    /// r1/r2/r4: the value converted to fixed point, aligned by decimal point, "zero fill or truncation on either
    /// end"), the no-phrase arithmetic store, INVOKE BY CONTENT. Within the Int128 carrier it is <see cref="ToScaled"/>
    /// exactly (ONE <see cref="TryExactScaled"/> call, so there is no second rounding rule to diverge); beyond it the
    /// value's exact decimal expansion keeps supplying the LOW-ORDER digits (<see cref="CobolBig.LowOrderDigitsOfBinary64"/>) — never a
    /// saturation sentinel, which has no capacity check downstream to expose it. A non-finite value (NaN, ±Infinity —
    /// EC-DATA-NOT-FINITE at the sending read under checking, §2023:14.6.13.2 GR3; with checking off the receiving
    /// operand's disposition is the implementor's, §2023:14.6.13.1.3 GR8) lands as ZERO: not a number, no digits — the
    /// disposition <see cref="ToScaled"/> already gave NaN. Under <see cref="CobolRounding.Prohibited"/> it IS <see cref="ToScaled"/>: no fixed-point resultant
    /// represents an infinity or a value past the carrier exactly, so rule 7 of §2023:14.7.4.3 keeps the resultant instead.</summary>
    [GeneratedCodeCallable]
    public static Int128 ToScaledUnchecked(double v, int scale, CobolRounding mode)
    {
        if (mode == CobolRounding.Prohibited) return ToScaled(v, scale, mode);
        if (!double.IsFinite(v)) return Int128.Zero;
        return TryExactScaled(v, scale, mode, out Int128 landed) ? landed : CobolBig.LowOrderDigitsOfBinary64(v, scale, mode);
    }

    /// <summary><see cref="ToScaledUnchecked"/> into a native binary container of <paramref name="bits"/> bits, which keeps the low-order bits of a value past the
    /// carrier (<see cref="CobolExact.ToUnscaledBits"/>).</summary>
    [GeneratedCodeCallable]
    public static Int128 ToScaledBits(double v, int scale, CobolRounding mode, int bits) =>
        !double.IsFinite(v) ? Int128.Zero : TryExactScaled(v, scale, mode, out Int128 landed) ? landed : CobolBig.LowOrderBitsOfBinary64(v, scale, mode, bits);

    /// <summary><see cref="ToScaledBits"/> of an approximation, by its shortest round-trip decimal.</summary>
    [GeneratedCodeCallable]
    public static Int128 ToScaledApproximationBits(double v, int scale, CobolRounding mode, int bits) =>
        !double.IsFinite(v) ? Int128.Zero : CobolDec.FromApproximation(v).ToUnscaledBits(scale, mode, bits);

    // ── THE APPROXIMATION'S THREE LANDINGS ────────────────────────────────────────────────
    // An engine-produced APPROXIMATION (a §2023:15.4.1 function's returned value, a non-integer native power) is not a
    // floating-point data item's content, so it lands by the value the implementor's determination gives it - its
    // SHORTEST ROUND-TRIP decimal (CobolDec.FromApproximation; docs/CONFORMANCE.md "An implementor-defined
    // APPROXIMATION is not a data item") - and not by the exact binary expansion the three landings above give a
    // float ITEM. §2023:15.4 gives a function ONE returned value ("a returned value in a temporary elementary data item")
    // and §2023:15.4.1 leaves its representation to the implementor: EXP10(-6) is 9.99999999999999955E-7 as a binary
    // expansion and 0.000001 as the approximation, and the operand lift beside an operator
    // (NumericRenderer.LiftApproximation) has always read the second, so a bare `COMPUTE R = FUNCTION EXP10(-6)`
    // stored 0.000000 where `COMPUTE R = 0 + FUNCTION EXP10(-6)` stored 0.000001. These three are the twins of the
    // three above, one for one, and the decimal lane's ToUnscaled / ToUnscaledChecked / ToUnscaledIntermediate do
    // the rounding and the past-the-carrier disposition, so no second rounding rule or sentinel exists here. A
    // non-finite value has no decimal: it keeps its binary64 disposition (zero, or the raise), unchanged.

    /// <summary>The CHECKED landing of an APPROXIMATION - <see cref="ToScaled"/>'s value rule replaced by the
    /// approximation's shortest round-trip decimal, <see cref="CobolDec.ToUnscaledChecked"/>'s past-the-carrier
    /// raise (EC-SIZE-TRUNCATION).</summary>
    [GeneratedCodeCallable]
    public static Int128 ToScaledApproximation(double v, int scale, CobolRounding mode) =>
        double.IsFinite(v) ? CobolDec.FromApproximation(v).ToUnscaledChecked(scale, mode) : ToScaled(v, scale, mode);

    /// <summary>The UNCHECKED landing of an APPROXIMATION (a MOVE, the no-phrase store) - the twin of
    /// <see cref="ToScaledUnchecked"/>: the low-order digits past the carrier, zero for a non-finite value.</summary>
    [GeneratedCodeCallable]
    public static Int128 ToScaledApproximationUnchecked(double v, int scale, CobolRounding mode) =>
        double.IsFinite(v) ? CobolDec.FromApproximation(v).ToUnscaled(scale, mode) : ToScaledUnchecked(v, scale, mode);

    /// <summary>The INTERMEDIATE landing of an APPROXIMATION (an alignment, an argument) - the twin of
    /// <see cref="ToScaledIntermediate"/>, EC-SIZE-OVERFLOW past the carrier.</summary>
    [GeneratedCodeCallable]
    public static Int128 ToScaledApproximationIntermediate(double v, int scale, CobolRounding mode) =>
        double.IsFinite(v) ? CobolDec.FromApproximation(v).ToUnscaledIntermediate(scale, mode) : ToScaledIntermediate(v, scale, mode);


    // ── THE binary64 INTERMEDIATE'S RANGE ───────────────────────────────────
    // Under native arithmetic an expression with a floating-point operand — or whose resultants are all
    // floating-point — evaluates in binary64 (CONFORMANCE.md DOC-A.1-123), so binary64's range IS the intermediate
    // data item's range, and §2023:14.7.5 case 5 makes an operation leaving it the size error condition "if native
    // arithmetic is in effect and the implementor defines that the range of values allowed for the intermediate
    // data item is to be checked" — which WiseOwl COBOL defines (DOC-A.1-179). The no-phrase rule 3 names the
    // condition: "farther from zero or nearer to zero than is allowed for the intermediate data item" —
    // EC-SIZE-OVERFLOW or EC-SIZE-UNDERFLOW (cite.py-verified). "Nearer to zero than allowed" is a nonzero exact
    // result that ROUNDS to zero: a subnormal is a binary64 value (ISO/IEC 60559 gradual underflow), not an
    // underflow. A NON-FINITE operand is not an operation leaving the range — a COMP-2 already holding ±Infinity
    // or NaN keeps its DOC-A.1-70 disposition — so only an operation over finite operands is checked.

    /// <summary>⛔ THE ONE range check of a binary64 intermediate whose exact value the caller KNOWS to be nonzero
    /// or not (<paramref name="nonzero"/>): ±∞ is EC-SIZE-OVERFLOW, a nonzero value rounded to zero is
    /// EC-SIZE-UNDERFLOW (§2023:14.7.5 case 5 / no-phrase rule 3), each the <see cref="CobolSizeError"/> the statement's
    /// SIZE ERROR phrase or EC-SIZE checking takes. <paramref name="what"/> names the operation for the message.
    /// Shared by the float-family returned values (FUNCTION EXP, the list bodies) and the checked native
    /// operations below, so an intrinsic and an operator cannot answer the same range question differently.
    /// <para><paramref name="taken"/> is the set of conditions whose checking is enabled where the operation runs:
    /// a range condition NOT in it is the not-enabled disposition (§2023:14.6.13.1.1 NOTE 3; DOC-A.1-70),
    /// the unchecked kernel's value — the IEEE result — and execution continues. The float-family returned values pass
    /// <see cref="SizeChecks.Range"/>: their range error is raised wherever checking stands, as it always was.</para></summary>
    public static double InBinary64Range(double r, bool nonzero, string what, SizeChecks taken)
    {
        if (double.IsInfinity(r) && (taken & SizeChecks.Overflow) != 0)
            throw CobolSizeError.Overflow($"{what}: the result is farther from zero than the binary64 intermediate "
                + "allows (ISO §2023:14.7.5 GR5; CONFORMANCE.md DOC-A.1-179)");
        if (r == 0 && nonzero && (taken & SizeChecks.Underflow) != 0)
            throw CobolSizeError.Underflow($"{what}: the nonzero result is nearer to zero than the binary64 intermediate "
                + "allows (ISO §2023:14.7.5 GR5; CONFORMANCE.md DOC-A.1-179)");
        return r;
    }

    /// <summary>⛔ AN EXACT VALUE ENTERS A SUM, A DIFFERENCE OR A FUNCTION OF BINARY64 (docs/conformance DOC-A.1-179 (5)): as its nearest
    /// binary64. The conversion is no arithmetic operation, and §2023:14.7.5 case 5 asks what "an arithmetic operation" would cause, so a
    /// value nearer to zero than binary64 permits enters as zero and raises nothing: <c>H + R ** N</c> with R ** N = 1.0E-400 is H, as
    /// <c>FUNCTION SUM (H R ** N)</c> is. A value farther from zero than binary64 permits has no binary64, so neither has the operation
    /// that uses it: that is the condition, <paramref name="taken"/> as <see cref="InBinary64Range"/> reads it. A product, a quotient and a
    /// power are asked by <see cref="Multiply(CobolExact, CobolExact, SizeChecks)"/> and its siblings.</summary>
    [GeneratedCodeCallable]
    public static double OperandChecked(CobolDec value, SizeChecks taken) =>
        value.IsNonFinite ? value.ToDouble() : InBinary64Range(value.ToDouble(), nonzero: false, "an operand", taken);

    /// <inheritdoc cref="OperandChecked(CobolDec, SizeChecks)"/>
    [GeneratedCodeCallable]
    public static double OperandChecked(CobolExact value, SizeChecks taken) =>
        value.IsNonFinite(out double content) ? content : InBinary64Range(value.AsBinary64(), nonzero: false, "an operand", taken);

    /// <summary>⛔ THE BINARY64 PRODUCT WITH AN EXACT OPERAND. Where both operands have a binary64 it is <see cref="MulChecked"/>'s (the IEEE product
    /// where <paramref name="taken"/> is none). An operand outside binary64's range is multiplied as the value it is, in the decimal
    /// intermediate (<see cref="CobolDec"/>), and the product is brought into binary64: a product of two nonzero values is nonzero, so its own
    /// size decides the condition and never the zero or the infinity its operand would have entered as. <c>R ** N * 1.0E+300</c> of
    /// R ** N = 1.0E-400 is 1.0E-100, and <c>R ** N * H</c> is EC-SIZE-UNDERFLOW.</summary>
    [GeneratedCodeCallable]
    public static double Multiply(CobolExact a, CobolExact b, SizeChecks taken) =>
        a.HasBinary64(out double x) & b.HasBinary64(out double y)
            ? taken == SizeChecks.None ? x * y : MulChecked(x, y, taken)
            : FromIntermediate(CobolDec.Mul(a.Image, b.Image, CobolRounding.NearestEven), "multiplication", taken);

    /// <inheritdoc cref="Multiply(CobolExact, CobolExact, SizeChecks)"/>
    [GeneratedCodeCallable]
    public static double Multiply(double a, CobolExact b, SizeChecks taken) =>
        !b.HasBinary64(out double y) ? Multiply(CobolExact.FromBinary64(a), b, taken)
            : taken == SizeChecks.None ? a * y : MulChecked(a, y, taken);

    /// <inheritdoc cref="Multiply(CobolExact, CobolExact, SizeChecks)"/>
    [GeneratedCodeCallable]
    public static double Multiply(CobolExact a, double b, SizeChecks taken) => Multiply(b, a, taken);

    /// <summary>⛔ THE BINARY64 QUOTIENT WITH AN EXACT OPERAND, by the rule of <see cref="Multiply(CobolExact, CobolExact, SizeChecks)"/>. "if the
    /// divisor in a divide operation or in a DIVIDE statement is zero" (§2023:14.7.5 case 2) asks the divisor's value: 1.0E-400 is not
    /// zero, so <c>H / R ** N</c> is EC-SIZE-OVERFLOW and not EC-SIZE-ZERO-DIVIDE.</summary>
    [GeneratedCodeCallable]
    public static double Divide(CobolExact a, CobolExact b, SizeChecks taken) =>
        a.HasBinary64(out double x) & b.HasBinary64(out double y)
            ? taken == SizeChecks.None ? Div(x, y) : DivChecked(x, y, taken)
            : FromIntermediate(CobolDec.Div(a.Image, b.Image, CobolRounding.NearestEven), "division", taken);

    /// <inheritdoc cref="Divide(CobolExact, CobolExact, SizeChecks)"/>
    [GeneratedCodeCallable]
    public static double Divide(double a, CobolExact b, SizeChecks taken) =>
        !b.HasBinary64(out double y) ? Divide(CobolExact.FromBinary64(a), b, taken)
            : taken == SizeChecks.None ? Div(a, y) : DivChecked(a, y, taken);

    /// <inheritdoc cref="Divide(CobolExact, CobolExact, SizeChecks)"/>
    [GeneratedCodeCallable]
    public static double Divide(CobolExact a, double b, SizeChecks taken) =>
        !a.HasBinary64(out double x) ? Divide(a, CobolExact.FromBinary64(b), taken)
            : taken == SizeChecks.None ? Div(x, b) : DivChecked(x, b, taken);

    /// <summary>The value an operation formed in the decimal intermediate, as the binary64 it is brought into, its own range asked.</summary>
    internal static double FromIntermediate(CobolDec value, string operation, SizeChecks taken) =>
        value.IsNonFinite ? value.ToDouble() : InBinary64Range(value.ToDouble(), value.Sig != 0, operation, taken);

    /// <summary>The CHECKED native binary64 sum — emitted where a range condition's checking is enabled (an ON SIZE
    /// ERROR phrase, EC-SIZE-OVERFLOW checking), the twin of <see cref="CobolWide.InIntermediateRange"/> on the scaled carrier. A sum of
    /// finite binary64 values that is nonzero is never rounded to zero (every such sum is a multiple of the smallest
    /// subnormal), so only the overflow half applies. <paramref name="taken"/>: see <see cref="InBinary64Range"/>.</summary>
    [GeneratedCodeCallable]
    public static double AddChecked(double a, double b, SizeChecks taken)
    {
        double r = a + b;
        return double.IsFinite(a) && double.IsFinite(b) ? InBinary64Range(r, nonzero: false, "addition", taken) : r;
    }

    /// <inheritdoc cref="AddChecked"/>
    [GeneratedCodeCallable]
    public static double SubChecked(double a, double b, SizeChecks taken)
    {
        double r = a - b;
        return double.IsFinite(a) && double.IsFinite(b) ? InBinary64Range(r, nonzero: false, "subtraction", taken) : r;
    }

    /// <summary>The CHECKED native binary64 product: overflow, and the
    /// underflow of a product of two nonzero operands. <paramref name="taken"/>: see <see cref="InBinary64Range"/>.</summary>
    [GeneratedCodeCallable]
    public static double MulChecked(double a, double b, SizeChecks taken)
    {
        double r = a * b;
        return double.IsFinite(a) && double.IsFinite(b)
            ? InBinary64Range(r, nonzero: a != 0 && b != 0, "multiplication", taken) : r;
    }

    /// <summary>The CHECKED native binary64 quotient (the twin of <c>CobolNum.Divide</c>): a zero divisor is
    /// §2023:14.7.5 case 2 — "if the divisor in a divide operation or in a DIVIDE statement is zero" (cite.py-verified),
    /// EC-SIZE-ZERO-DIVIDE by the no-phrase rule 2 — whatever the dividend holds (a zero of either sign is zero);
    /// then overflow, and the underflow of a nonzero dividend's quotient. Before it the floating arm rendered a bare
    /// <c>/</c>: <c>COMPUTE FR = FL / FZ ON SIZE ERROR</c> took NOT ON SIZE ERROR and stored +Infinity.
    ///</summary>
    [GeneratedCodeCallable]
    public static double DivChecked(double a, double b, SizeChecks taken)
    {
        double r = Div(a, b);
        return double.IsFinite(a) && double.IsFinite(b) ? InBinary64Range(r, nonzero: a != 0, "division", taken) : r;
    }

    /// <summary>The native binary64 quotient where size-error checking is NOT enabled — the IEEE operator, except that
    /// a zero divisor (either sign) is still §2023:14.7.5 case 2 and raises <see cref="CobolSizeError.ZeroDivide"/>: the
    /// condition exists whether or not checking is enabled, and CONFORMANCE.md DOC-A.1-70's disposition for it with
    /// checking off is abnormal termination, exactly as the scaled lane's <c>CobolNum.Divide</c> and the SDIDI lane's
    /// <c>CobolDec.Div</c>. The bare <c>/</c> this replaced stored +Infinity, or NaN for 0/0, and
    /// the run went on. Overflow and underflow of a nonzero divisor's quotient stay the IEEE results, as the
    /// unchecked sum, difference and product do.</summary>
    [GeneratedCodeCallable]
    public static double Div(double a, double b) => b == 0 ? throw CobolSizeError.ZeroDivide() : a / b;
}
