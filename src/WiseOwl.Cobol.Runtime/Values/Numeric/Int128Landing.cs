// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// ⛔ THE ONE LANDING OF AN EXACT VALUE IN THE <see cref="Int128"/> CARRIER: a value the carrier holds, from
/// <see cref="Int128.MinValue"/> (the least value of a signed 16-byte binary item, §2023:13.18.60.4 GR12) to
/// <see cref="Int128.MaxValue"/>, lands as itself; one past it raises the §2023:14.7.5 case-3
/// size error under a checked transfer (EC-SIZE-TRUNCATION, <see cref="CobolSizeError.BeyondCarrier"/>: no fixed-point receiver
/// can hold what the carrier cannot) and otherwise keeps its low-order 38 decimal digits, the most a native store can use, to
/// which the store's own capacity rules then apply. Under <see cref="CobolRounding.Prohibited"/> it raises checked or not: a value past the
/// carrier is one no resultant represents exactly (§2023:14.7.4.3 GR7). Every exact lane lands here: the 256-bit product and nested intermediate
/// (<c>DecUnscaled.TransferWide</c>), the standard-decimal transfer (<c>CobolDec.ToUnscaledCore</c>) and the exact quotient
/// (<c>CobolBig</c>'s two magnitudes). The rule is written once here, not in each, with its own reduction modulo 10^38 and its
/// own message, so a change to what an unchecked store keeps had to be made four times.
/// </summary>
internal static class Int128Landing
{
    private static readonly UInt128 TenTo38 = (UInt128)Pow10.AsWide(38);

    /// <summary>The 256-bit magnitude <paramref name="hi"/>:<paramref name="lo"/> (sign <paramref name="negative"/>) landed in the
    /// carrier; <paramref name="what"/> names the value in the checked raise ("the product", "the value").</summary>
    internal static Int128 Land(bool negative, UInt128 hi, UInt128 lo, CobolRounding mode, bool checkedTransfer, string what)
    {
        if (hi == 0 && lo <= (UInt128)Int128.MaxValue + (negative ? 1u : 0u)) return Signed(negative, lo);
        if (checkedTransfer || mode == CobolRounding.Prohibited) throw CobolSizeError.BeyondCarrier(what, mode);
        return Signed(negative, LowOrder38(hi, lo));
    }

    /// <summary><see cref="Land"/> of the magnitude <paramref name="hi"/>:<paramref name="lo"/> with <paramref name="zeros"/> zero
    /// digits appended — a value aligned UP to the receiver's scale: exact, never rounded. A magnitude past 2^128 before the zeros,
    /// or 39 and more of them, is past the carrier whatever its digits, and its low-order 38 digits are formed from the
    /// magnitude's own (the zeros only shift them).</summary>
    internal static Int128 LandAppended(bool negative, UInt128 hi, UInt128 lo, int zeros, CobolRounding mode, bool checkedTransfer, string what)
    {
        if (hi == 0 && zeros <= 38)
        {
            var (ph, pl) = CobolWide.Mul128(lo, (UInt128)Pow10.AsWide(zeros));
            return Land(negative, ph, pl, mode, checkedTransfer, what);
        }
        if (checkedTransfer || mode == CobolRounding.Prohibited) throw CobolSizeError.BeyondCarrier(what, mode);
        if (zeros >= 38) return 0;
        var (sh, sl) = CobolWide.Mul128(LowOrder38(hi, lo), (UInt128)Pow10.AsWide(zeros));
        return Signed(negative, LowOrder38(sh, sl));
    }

    /// <summary>The 256-bit magnitude <paramref name="hi"/>:<paramref name="lo"/> modulo 10^38 — the low-order 38 decimal digits.
    /// Reducing <c>hi</c> first keeps the division's quotient inside 2^128 (<see cref="CobolWide.DivRem"/>'s bound): after
    /// <c>hi %= 10^38</c> the dividend is below 10^38 × 2^128.</summary>
    internal static UInt128 LowOrder38(UInt128 hi, UInt128 lo) => CobolWide.DivRem(hi % TenTo38, lo, TenTo38).Remainder;

    // unchecked: the magnitude 2^127 of a negative value is Int128.MinValue, which its own negation is
    private static Int128 Signed(bool negative, UInt128 magnitude) => unchecked(negative ? -(Int128)magnitude : (Int128)magnitude);
}
