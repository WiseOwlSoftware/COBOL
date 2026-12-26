// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using System.Numerics;
using WiseOwl.Cobol.Runtime;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The decimal-digit drop of a 256-bit magnitude and the carrier landing, against an independent reference.
/// <c>DecUnscaled.DropDigits</c> drops up to 19 digits per division; the reference here is the slower one-digit walk (one per six
/// divisions) — one digit at a time, the last dropped digit the round digit, every earlier
/// nonzero digit (and the round digit brought in) folded into the sticky bit, stopped by a magnitude that reaches zero — over
/// <see cref="BigInteger"/>, so nothing it computes comes from the code under test. The final transfer
/// (<c>DecUnscaled.TransferWide</c>) is checked whole against the arithmetic it states: the value moved <c>shift</c> places,
/// rounded once by <c>RoundingRule.BumpsOnDigit</c>, landed as itself when it fits <see cref="Int128.MaxValue"/>, else
/// EC-SIZE-TRUNCATION when checked and the low-order 38 digits otherwise.
/// </summary>
public sealed class DecimalDigitDropTests
{
    private static readonly BigInteger Two128 = BigInteger.One << 128;

    private static (UInt128 Hi, UInt128 Lo) Split(BigInteger v) => ((UInt128)(v >> 128), (UInt128)(v & (Two128 - 1)));

    private static BigInteger Join(UInt128 hi, UInt128 lo) => ((BigInteger)hi << 128) + lo;

    /// <summary>A magnitude below 2^256 of a random bit length (so every digit count from 0 to 77 is reached), sometimes with a
    /// run of trailing zero digits (so the stop at zero and a zero round digit are reached).</summary>
    private static BigInteger RandomMagnitude(Random rng)
    {
        int bits = rng.Next(0, 257);
        var bytes = new byte[33];
        rng.NextBytes(bytes);
        bytes[32] = 0;
        BigInteger v = new BigInteger(bytes) & ((BigInteger.One << bits) - 1);
        if (rng.Next(4) == 0)
        {
            int zeros = rng.Next(1, 30);
            v -= v % BigInteger.Pow(10, zeros);
        }
        return v;
    }

    private static (BigInteger Kept, int RoundDigit, bool Sticky) ReferenceDrop(BigInteger v, int count, int roundDigit, bool sticky)
    {
        for (int i = 0; i < count; i++)
        {
            sticky |= roundDigit != 0;
            if (v.IsZero) { roundDigit = 0; break; }
            roundDigit = (int)(v % 10);
            v /= 10;
        }
        return (v, roundDigit, sticky);
    }

    [Fact]
    public void DropDigits_AgreesWithTheOneDigitWalk()
    {
        var rng = new Random(6535);
        for (int n = 0; n < 20000; n++)
        {
            BigInteger v = RandomMagnitude(rng);
            int count = rng.Next(0, 90);
            int roundIn = rng.Next(3) == 0 ? rng.Next(10) : 0;
            bool stickyIn = rng.Next(5) == 0;
            var (hi, lo) = Split(v);
            int roundDigit = roundIn;
            bool sticky = stickyIn;
            var (kh, kl) = DecUnscaled.DropDigits(hi, lo, count, ref roundDigit, ref sticky);
            var expected = ReferenceDrop(v, count, roundIn, stickyIn);
            Assert.True(expected == (Join(kh, kl), roundDigit, sticky), $"DropDigits({v}, {count}, {roundIn}, {stickyIn})");
        }
    }

    [Fact]
    public void DropTo34_DropsExactlyTheDigitsBeyond34()
    {
        var rng = new Random(34);
        BigInteger limit = BigInteger.Pow(10, 34);
        for (int n = 0; n < 20000; n++)
        {
            BigInteger v = RandomMagnitude(rng);
            var (hi, lo) = Split(v);
            int exp = 0, roundDigit = 0;
            bool sticky = false;
            var (kh, kl) = DecUnscaled.DropTo34(hi, lo, ref exp, ref roundDigit, ref sticky);
            int excess = Math.Max(0, v.ToString().Length - 34);
            var expected = ReferenceDrop(v, excess, 0, false);
            Assert.True(expected == (Join(kh, kl), roundDigit, sticky) && exp == excess && Join(kh, kl) < limit, $"DropTo34({v})");
        }
    }

    [Fact]
    public void TransferWide_IsTheStatedArithmetic_InEveryMode()
    {
        var rng = new Random(6532);
        BigInteger max = (BigInteger)Int128.MaxValue, ten38 = BigInteger.Pow(10, 38);
        CobolRounding[] modes = Enum.GetValues<CobolRounding>();
        for (int n = 0; n < 20000; n++)
        {
            BigInteger v = RandomMagnitude(rng);
            if (v.IsZero) continue;
            bool negative = rng.Next(2) == 0, checkedTransfer = rng.Next(2) == 0;
            int shift = rng.Next(-80, 81);
            CobolRounding mode = modes[rng.Next(modes.Length)];

            BigInteger kept;
            bool raises = false;
            if (shift >= 0)
            {
                var (k, roundDigit, sticky) = ReferenceDrop(v, shift, 0, false);
                kept = k;
                if (roundDigit != 0 || sticky)
                {
                    try { if (RoundingRule.BumpsOnDigit(mode, negative, !k.IsEven, roundDigit, sticky)) kept++; }
                    catch (CobolSizeError) { raises = true; }
                }
            }
            else kept = v * BigInteger.Pow(10, -shift);
            Int128? expected = raises ? null
                : kept <= max ? (Int128)(negative ? -kept : kept)
                : checkedTransfer || mode is CobolRounding.Prohibited ? null   // §2023:14.7.4.3 rule 7: past the carrier is not exact either (kb/Work PB8252)
                : (Int128)(negative ? -(kept % ten38) : kept % ten38);

            var (hi, lo) = Split(v);
            Int128? actual;
            try { actual = DecUnscaled.TransferWide(negative, hi, lo, shift, mode, checkedTransfer); }
            catch (CobolSizeError) { actual = null; }
            Assert.True(expected == actual, $"TransferWide({(negative ? "-" : "")}{v}, shift {shift}, {mode}, checked {checkedTransfer})");
        }
    }
}
