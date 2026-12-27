// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.Values.Numeric;

/// <summary>
/// The unscaled-decimal arithmetic over a raw significand and exponent that <see cref="CobolDec"/>'s operations and the
/// exact kernels are written with, beside <see cref="Pow10"/>, whose table it reads: the magnitude and the digit count of a
/// significand, the digit drops and trailing-zero strips, the division by a power of ten with its rounding, the scaled
/// quotient, the exact integer square root and the transfer of a 256-bit value into the <see cref="Int128"/> carrier.
/// Do not write another: a digit count, a digit drop or a trailing-zero strip over a significand reads this.
/// </summary>
internal static class DecUnscaled
{
    /// <summary>The count of decimal digits of the magnitude <paramref name="mag"/>; 0 counts as one digit. Read off the
    /// <see cref="Pow10"/> table by comparison, never by repeated division: the smallest n with mag &lt; 10^n, and 39 for a
    /// magnitude of 10^38 or more (UInt128 holds up to 39 digits; the table stops at 10^38).</summary>
    public static int DigitCount(UInt128 mag)
    {
        int n = 1;
        while (n <= 38 && mag >= (UInt128)Pow10.AsWide(n)) n++;
        return n;
    }

    /// <summary>The pair (<paramref name="sig"/>, <paramref name="exp"/>) with its trailing zero digits moved from the
    /// significand into the exponent, while the exponent stays below <paramref name="ceiling"/>: the same value held at the
    /// fewest places that carry it. <paramref name="ceiling"/> 0 normalizes only the fraction places (an integer value then
    /// has exponent 0 or more: 0.00 is 0 × 10^0); <see cref="int.MaxValue"/> strips every trailing zero of a nonzero
    /// significand. A zero has no last nonzero digit to stop at, so its exponent rises straight to the ceiling (or stays,
    /// when already there), in one step rather than one division per place.</summary>
    public static (Int128 Sig, int Exp) StripTrailingZeros(Int128 sig, int exp, int ceiling)
    {
        if (sig == 0) return (sig, Math.Max(exp, ceiling));
        while (exp < ceiling && sig % 10 == 0) { sig /= 10; exp++; }
        return (sig, exp);
    }

    /// <summary>10^34: a significand of the standard-decimal intermediate data item is below it (ISO §2023:8.8.1.5.2).</summary>
    public static readonly Int128 Limit34 = Pow10.AsWide(34);

    /// <summary>The magnitude of an Int128 carrier value, the one spelling of "the absolute value" (ISO
    /// §2023:14.9.25.4 GR6 b: "When an unsigned numeric item is the receiving item, the absolute value of the sending
    /// value is used") and of every digit-capacity test over a carrier value (§2023:14.7.5 case 3), total over
    /// <see cref="Int128"/>: <c>-Int128.MinValue</c> wraps to itself and its bit pattern is 2^127 as a
    /// <see cref="UInt128"/>, where <c>Int128.Abs</c> throws and a negated ternary stays negative.
    /// Do not write a second one: <c>CobolNum</c>, <c>FixedPointStore</c>, <c>CobolEdit</c>, <c>CobolLocaleEdit</c>,
    /// <c>FloatResultant</c> and the divide kernels all read this.</summary>
    public static UInt128 UAbs(Int128 v) => v < 0 ? (UInt128)(-v) : (UInt128)v;

    /// <summary>Drop the digits of <paramref name="hi"/>:<paramref name="lo"/> beyond 34 (<see cref="DropTo"/>): the digit phase of
    /// <see cref="CobolDec.Round34Wide"/>.</summary>
    public static (UInt128 Hi, UInt128 Lo) DropTo34(UInt128 hi, UInt128 lo, ref int exp, ref int roundDigit, ref bool sticky) =>
        DropTo(34, hi, lo, ref exp, ref roundDigit, ref sticky);

    /// <summary>Drop the digits of <paramref name="hi"/>:<paramref name="lo"/> beyond <paramref name="kept"/> of them, at most 38
    /// (<see cref="DropDigits"/>), raising <paramref name="exp"/> by the count.</summary>
    public static (UInt128 Hi, UInt128 Lo) DropTo(int kept, UInt128 hi, UInt128 lo, ref int exp, ref int roundDigit, ref bool sticky)
    {
        UInt128 limit = (UInt128)Pow10.AsWide(kept);
        while (hi != 0 || lo >= limit)
        {
            // A magnitude of b bits has at least ⌊(b − 1)·log10 2⌋ + 1 digits (0.30102 < log10 2), so dropping that many
            // beyond the kept ones never drops past the significand; the loop drops the rest, if any, on its next turn.
            int bits = hi != 0 ? 256 - (int)UInt128.LeadingZeroCount(hi) : 128 - (int)UInt128.LeadingZeroCount(lo);
            int excess = Math.Max(1, (int)((bits - 1) * 30102L / 100000) + 1 - kept);
            (hi, lo) = DropDigits(hi, lo, excess, ref roundDigit, ref sticky);
            exp += excess;
        }
        return (hi, lo);
    }

    /// <summary>The one decimal-digit drop of a 256-bit magnitude: <paramref name="hi"/>:<paramref name="lo"/>
    /// divided by 10^<paramref name="count"/>, the last (highest) dropped digit left in <paramref name="roundDigit"/> and every
    /// earlier nonzero digit, with the round digit the caller brought in, folded into <paramref name="sticky"/>, the facts
    /// <see cref="RoundingRule.BumpsOnDigit"/> reads. It drops up to 19 digits per division (<see cref="CobolWide.DivRemSmall"/>),
    /// the round digit and the sticky tail read off the remainder, not one digit per six divisions; a magnitude
    /// that reaches zero stops it, as only zero digits remain.</summary>
    public static (UInt128 Hi, UInt128 Lo) DropDigits(UInt128 hi, UInt128 lo, int count, ref int roundDigit, ref bool sticky)
    {
        while (count > 0)
        {
            sticky |= roundDigit != 0;
            if (hi == 0 && lo == 0) { roundDigit = 0; break; }   // only zero digits remain: the tail adds nothing
            int k = Math.Min(count, 19);
            ulong below = (ulong)Pow10.AsWide(k - 1);             // the place value of the chunk's highest digit
            (hi, lo, ulong remainder) = CobolWide.DivRemSmall(hi, lo, below * 10);
            sticky |= remainder % below != 0;
            roundDigit = (int)(remainder / below);
            count -= k;
        }
        return (hi, lo);
    }

    /// <summary>The one final transfer of an exact 256-bit value into the <c>Int128</c> carrier:
    /// the magnitude <paramref name="hi"/>:<paramref name="lo"/> (sign <paramref name="negative"/>) moves
    /// <paramref name="shift"/> decimal places down to the receiver's scale (a positive shift drops digits, a negative one
    /// appends zeros), rounded once with the receiver's mode and landed with the two statement dispositions
    /// <see cref="CobolDec.MulAtScale"/> documents. <see cref="CobolDec.MulAtScale"/> forms its exact product and calls it; so does
    /// <see cref="CobolWide.ToUnscaled"/> for an exact nested intermediate: one transfer rule, whichever way the
    /// exact value was formed.</summary>
    public static Int128 TransferWide(bool negative, UInt128 hi, UInt128 lo, int shift, CobolRounding mode,
                                        bool checkedTransfer)
    {
        // Appending -shift zero digits is exact, never rounded: the carrier landing's own (Int128Landing.LandAppended).
        if (shift < 0) return Int128Landing.LandAppended(negative, hi, lo, -shift, mode, checkedTransfer, "the product");
        if (shift > 0)
        {
            bool sticky = false;
            int roundDigit = 0;
            (hi, lo) = DropDigits(hi, lo, shift, ref roundDigit, ref sticky);
            // The one rounding decision (RoundingRule), asked with the dropped run's round digit and sticky tail and the
            // kept magnitude's parity: the one fact of it NEAREST-EVEN reads. PROHIBITED raises in there.
            if ((roundDigit != 0 || sticky) && RoundingRule.BumpsOnDigit(mode, negative, (lo & 1) != 0, roundDigit, sticky))
                if (++lo == 0) hi++;                                               // the magnitude grows by one unit
        }
        return Int128Landing.Land(negative, hi, lo, mode, checkedTransfer, "the product");
    }

    /// <summary>The exact quotient <c>a × 10^exp / b</c> rounded once: the radix alignment of <see cref="CobolNum.Divide"/>
    /// when the aligned dividend would leave <c>Int128</c> although the quotient need not (the DIVIDE sibling of
    /// <see cref="CobolDec.MulAtScale"/>). The dividend scales into the exact 256-bit numerator
    /// (<paramref name="exp"/> ≤ 38), the 256÷128 division yields quotient and true remainder, and the receiver's mode
    /// rounds by that remainder, so a 38-digit quotient reaches a 16-byte COMP-5 receiver whole, where the SDIDI's 34
    /// digits (<see cref="CobolDec.DivToOdd"/>) would have lost the last four. A quotient past the carrier is the §2023:14.7.5 case-5
    /// size error (EC-SIZE-OVERFLOW), never a wrapped digit string.</summary>
    public static Int128 QuotientAtScale(Int128 a, Int128 b, int exp, CobolRounding mode)
    {
        bool negative = (a < 0) ^ (b < 0);
        UInt128 den = UAbs(b);
        var (hi, lo) = CobolWide.Mul128(UAbs(a), (UInt128)Pow10.AsWide(exp));
        if (hi >= den) throw CobolSizeError.QuotientOverflow();             // the quotient would be 2^128 or more
        var (q, rem) = CobolWide.DivRem(hi, lo, den);
        // The rounding and the landing in Int128 are CobolNum.LandQuotient's: on magnitudes, so a divisor of exactly
        // Int128.MinValue (magnitude 2^127) is a divisor like any other, and PROHIBITED with a
        // nonzero remainder raises from its one rounding decision (§2023:14.7.4.3 GR7).
        return CobolNum.LandQuotient(q, rem, den, negative, mode);
    }

    /// <summary>Does <c>a × 10^exp / b</c> leave a remainder: the exact test <see cref="CobolNum.Divide"/>'s PROHIBITED
    /// check needs when the aligned dividend does not fit <c>Int128</c> and the quotient is formed on the SDIDI.</summary>
    public static bool QuotientHasRemainder(Int128 a, Int128 b, int exp)
    {
        // a × 10^exp mod |b|, one decimal digit at a time: the running remainder stays below |b| ≤ 2^127, so each step's
        // product is below 2^131 and its quotient below 10 (inside CobolWide.DivRem's bound) for ANY exp, with no
        // numerator wider than 256 bits to form.
        UInt128 den = UAbs(b), r = UAbs(a) % den;
        for (int i = 0; i < exp && r != 0; i++)
        {
            var (hi, lo) = CobolWide.Mul128(r, 10);
            r = CobolWide.DivRem(hi, lo, den).Remainder;
        }
        return r != 0;
    }

    /// <summary>The one exact-result reduction: the exact magnitude <paramref name="mag"/> ×
    /// 10^<paramref name="exp"/> moves toward ISO/IEC 60559:2020 5.4.1's <paramref name="preferred"/> exponent by dropping
    /// trailing zero digits (exact, so the value is unchanged) and stops at the preferred exponent or at its last
    /// nonzero digit. An exact result whose exponent is already at or past the preferred one comes back untouched (the
    /// format cannot hold it nearer). Only a result known exact comes here: every digit of an inexact one is significant.
    /// The twin of <see cref="CobolDec.AddSigned"/>'s sum reduction, which reaches the same exponent from the other side (zeros
    /// appended).</summary>
    public static UInt128 ToPreferredExponent(UInt128 mag, ref int exp, int preferred)
    {
        while (exp < preferred && mag != 0)
        {
            (UInt128 quotient, UInt128 digit) = UInt128.DivRem(mag, 10);   // one division per dropped digit
            if (digit != 0) break;
            mag = quotient;
            exp++;
        }
        return mag;
    }

    /// <summary>The integer quotient and remainder of <paramref name="num"/> × 10^<paramref name="up"/> by
    /// <paramref name="den"/>, for any <paramref name="up"/> from 0 to <c>CobolDec.QuotientPlan</c>'s pre-scale (the quotient then has at
    /// most 36 digits, inside <see cref="CobolWide.DivRem(UInt128, UInt128, UInt128)"/>'s bound).</summary>
    public static (UInt128 Quotient, UInt128 Remainder) ScaledQuotient(UInt128 num, int up, UInt128 den)
    {
        // The scale is applied in two exact steps: first inside the numerator's own Int128 headroom
        // (k = 38 − digits(num), exact), then the remainder through the 256-bit product, which is at most 10^36
        // (up − k ≤ digits(den) − 3 ≤ 36 for a ≤39-digit divisor), so the second factor always fits.
        // A 39-digit numerator has no headroom: an Int128 significand reaches 1.7E+38, so 38 - digits(num) is -1
        // there, and a negative first step would be counted again as an extra step by the second factor below,
        // scaling the quotient 10 times too far. The first step is clamped to zero; the second then carries the
        // whole pre-scale.
        int k = Math.Max(0, Math.Min(up, 38 - DigitCount(num)));
        num *= (UInt128)Pow10.AsWide(k);                                    // exact: digits(num) + k ≤ 38 (k = 0 above it)
        var (hi, lo) = CobolWide.Mul128(num, (UInt128)Pow10.AsWide(up - k));         // up − k ≤ 36
        return CobolWide.DivRem(hi, lo, den);
    }

    /// <summary>Does the remainder <paramref name="rem"/> of a division by <paramref name="den"/> carry a nonzero digit in
    /// the next <paramref name="places"/> decimal places of the quotient: is ⌊rem × 10^places / den⌋ nonzero?</summary>
    public static bool RemainderReaches(UInt128 rem, UInt128 den, int places)
    {
        if (rem == 0 || places <= 0) return false;
        if (places > 38) return true;                       // rem ≥ 1 and 10^39 exceeds any divisor
        var (hi, lo) = CobolWide.Mul128(rem, (UInt128)Pow10.AsWide(places));
        return hi != 0 || lo >= den;
    }

    /// <summary>The exact floor integer square root (Newton over <see cref="System.Numerics.BigInteger"/>,
    /// monotone descent from an over-estimate; terminates in O(log log n) iterations).</summary>
    public static System.Numerics.BigInteger ISqrt(System.Numerics.BigInteger n)
    {
        if (n < 2) return n;
        var x = System.Numerics.BigInteger.One << (int)(n.GetBitLength() / 2 + 1);
        while (true)
        {
            var y = (x + n / x) >> 1;
            if (y >= x) return x;
            x = y;
        }
    }

    /// <summary>The truncated quotient <paramref name="q"/> of a division by the positive power of ten
    /// <paramref name="den"/> rounded by its remainder <paramref name="rem"/> (<see cref="DivRemPow10"/>'s triple) with
    /// the one rounding decision (<see cref="RoundingRule"/>; PROHIBITED with a nonzero remainder raises there).
    /// |<paramref name="rem"/>| &lt; <paramref name="den"/> ≤ 10^38, so its magnitude is representable.</summary>
    public static Int128 RoundFromRemainder(Int128 q, Int128 rem, Int128 den, CobolRounding mode)
    {
        if (rem == 0) return q;
        bool negative = q < 0 || rem < 0;
        return RoundingRule.Bumps(mode, negative, q % 2 != 0, Int128.Abs(rem), den) ? (negative ? q - 1 : q + 1) : q;
    }

    /// <summary>Divide by 10^<paramref name="n"/> keeping the true remainder for the rounding decision. Past the
    /// Int128 carrier (<paramref name="n"/> &gt; 38) the quotient is 0 and the value is a nonzero remainder that is
    /// strictly below half a unit: the marker is <c>(0, ±1, 4)</c>, i.e. rem/den = ¼ carrying the value's sign.
    /// A marker of <c>(0, 1, 2)</c>, exactly half, would make <see cref="RoundFromRemainder"/>'s nearest arms treat a
    /// value 10⁻⁴⁴ units below the target scale as a tie and lift it to one unit: under STANDARD-DECIMAL
    /// <c>COMPUTE R9 ROUNDED = 10 ** -20</c> would store 0.000000001 into <c>V9(9)</c> (§2023:14.7.4.3 GR4, "the nearest value
    /// that can be represented"; a tie is "two such values equally near", which this is not), and an unsigned
    /// marker would turn AWAY-FROM-ZERO / TOWARD-GREATER of a negative value toward +∞. The 34-digit significand
    /// makes the shape common (1/10²⁰ is 10³³×10⁻⁵³, 44 places below scale 9).</summary>
    public static (Int128 Q, Int128 Rem, Int128 Den) DivRemPow10(Int128 v, int n)
    {
        Int128 den = Pow10.AsWide(Math.Min(n, 38));
        if (n > 38) return (0, v == 0 ? 0 : v < 0 ? -1 : 1, 4);   // far below precision: below-half inexact marker
        return (v / den, v % den, den);
    }

    public static (Int128 Sig, bool Sticky) ShiftDownSticky(Int128 sig, int n)
    {
        if (n > 38) return (0, sig != 0);
        Int128 den = Pow10.AsWide(n);
        return (sig / den, sig % den != 0);
    }
}
