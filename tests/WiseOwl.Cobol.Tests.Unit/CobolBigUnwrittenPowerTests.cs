// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Numerics;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// A long native power, and a sum or a product it takes part in, is not written out (<c>CobolBig</c>): its readers take the leading digits that
/// settle their answer. The answers here are compared with those of the same operations on the integers written out, which
/// <see cref="CobolBigExactFormTests"/> compares with <see cref="BigInteger"/> arithmetic, and <see cref="CobolBig.IsUnwritten"/> after an operation
/// shows that it did not write the integer: the work a long power costs is a property of the code, not a time.
/// </summary>
public sealed class CobolBigUnwrittenPowerTests
{
    private static readonly CobolRounding[] Modes = Enum.GetValues<CobolRounding>();

    private static CobolBig Of(Int128 unscaled, int scale) => CobolBig.From(CobolWide.From(unscaled), scale);

    private static CobolBig Power(Int128 unscaled, int scale, int n) => CobolBig.Pow(Of(unscaled, scale), Of(n, 0));

    /// <summary>The answer of an operation, or the kind of size error it takes.</summary>
    private static string Answer<T>(Func<T> read)
    {
        try { return $"{read()}"; }
        catch (CobolSizeError e) { return $"size error {e.Message}"; }
    }

    private static (BigInteger Value, int Scale) Written(CobolBig value) => (value.Value, value.Scale);

    private static void AssertReads(CobolBig unwritten, CobolBig written, Random random, string what)
    {
        Assert.Equal(written.Scale, unwritten.Scale);
        Assert.Equal(written.Sign, unwritten.Sign);
        Assert.Equal(written.IsBelowSdidi, unwritten.IsBelowSdidi);
        foreach (CobolRounding mode in Modes)
        {
            int to = random.Next(-3, 39);
            Assert.True(Answer(() => written.ToUnscaled(to, mode, true)) == Answer(() => unwritten.ToUnscaled(to, mode, true)), $"{what} at {to} {mode} checked");
            Assert.True(Answer(() => written.ToUnscaled(to, mode, false)) == Answer(() => unwritten.ToUnscaled(to, mode, false)), $"{what} at {to} {mode}");
            Assert.True(Answer(() => written.ToUnscaledBits(to, mode, 64)) == Answer(() => unwritten.ToUnscaledBits(to, mode, 64)), $"{what} at {to} {mode} bits");
            Assert.True(Answer(() => written.ToDec(mode, jam: false)) == Answer(() => unwritten.ToDec(mode, jam: false)), $"{what} image {mode}");
        }
        Assert.True(Answer(() => written.ToDec(CobolRounding.Truncation, jam: true)) == Answer(() => unwritten.ToDec(CobolRounding.Truncation, jam: true)), $"{what} image");
        if (written.Sign != 0) Assert.Equal(written.LeadingDigits(20), unwritten.LeadingDigits(20));
        CobolBig whole = written.IntegerPart(floor: true, out bool cut), read = unwritten.IntegerPart(floor: true, out bool readCut);
        Assert.Equal((whole.Value, whole.Scale, cut), (read.Value, read.Scale, readCut));
        Assert.Equal(written.Value, unwritten.Value);
    }

    private static void AssertQuotients(CobolBig a, CobolBig b, CobolBig x, CobolBig y, Random random, string what)
    {
        foreach (CobolRounding mode in Modes)
        {
            int to = random.Next(-3, 39);
            Assert.True(Answer(() => CobolBig.QuotientAtScale(x, y, to, mode, true)) == Answer(() => CobolBig.QuotientAtScale(a, b, to, mode, true)), $"{what} at {to} {mode}");
            Assert.True(Answer(() => CobolBig.QuotientDec(x, y, mode, jam: false)) == Answer(() => CobolBig.QuotientDec(a, b, mode, jam: false)), $"{what} {mode}");
        }
        Assert.True(Answer(() => CobolBig.QuotientDec(x, y, CobolRounding.Truncation, jam: true)) == Answer(() => CobolBig.QuotientDec(a, b, CobolRounding.Truncation, jam: true)), what);
        Assert.True(Answer(() => CobolBig.QuotientToOdd(x, y, 38)) == Answer(() => CobolBig.QuotientToOdd(a, b, 38)), what);
        int places = random.Next(0, 60);
        Assert.True(Answer(() => Written(CobolBig.DivTruncated(x, y, places))) == Answer(() => Written(CobolBig.DivTruncated(a, b, places))), $"{what} cut at {places}");
        Assert.Equal(CobolBig.Compare(x, y), CobolBig.Compare(a, b));
        Assert.Equal(CobolBig.Compare(y, x), CobolBig.Compare(b, a));
    }

    /// <summary>Powers of random bases near one and far from it, exact and past the exact size, alone and in sums, differences, products and quotients
    /// with each other and with a constant, among them those that cancel and those that end exactly.</summary>
    [Fact]
    public void EveryReader_TakesWhatTheWrittenIntegerGives()
    {
        var random = new Random(20261228);
        int unwritten = 0;
        for (int i = 0; i < 250; i++)
        {
            int scale = random.Next(0, 13), n = random.Next(3) switch { 0 => random.Next(2, 200), 1 => random.Next(200, 3_000), _ => random.Next(3_000, 9_000) };
            Int128 one = (Int128)BigInteger.Pow(10, scale);
            Int128 unscaled = random.Next(3) switch
            {
                0 => one + random.Next(-1_000, 1_000),                                      // near one
                1 => random.Next(1, 40) * (Int128)BigInteger.Pow(5, random.Next(0, 6)),     // short: quotients of its powers end
                _ => random.NextInt64(1, 1_000_000_000_000),
            };
            if (unscaled == 0) unscaled = 7;
            if (random.Next(4) == 0) unscaled = -unscaled;
            string what = $"{unscaled}E-{scale} ** {n}";
            CobolBig written, before;
            try
            {
                CobolBig power = Fresh();
                if (power.IsUnwritten) unwritten++;
                (written, before) = (power.Written(), Before().Written());
            }
            catch (CobolSizeError)
            {
                continue;                                                                   // out of the range of a value of the program
            }
            AssertReads(Fresh(), written, random, what);
            CobolBig constant = Of(random.NextInt64(-1_000_000, 1_000_000) | 1, random.Next(0, 9)), one0 = Of(1, 0);
            AssertReads(CobolBig.Add(Fresh(), constant, subtract: false), CobolBig.Add(written, constant, subtract: false), random, what + " + c");
            AssertReads(CobolBig.Add(Fresh(), Before(), subtract: true), CobolBig.Add(written, before, subtract: true), random, what + " - the one before");
            if (!IsFarFromTheRange(written)) continue;
            AssertReads(CobolBig.Mul(Fresh(), constant), CobolBig.Mul(written, constant), random, what + " * c");
            AssertQuotients(Fresh(), Before(), written, before, random, what + " / the one before");
            AssertQuotients(constant, Fresh(), constant, written, random, "c / " + what);
            if (CobolBig.Add(written, one0, subtract: true).Sign != 0)
                AssertQuotients(CobolBig.Mul(constant, Fresh()), CobolBig.Add(Fresh(), one0, subtract: true),
                    CobolBig.Mul(constant, written), CobolBig.Add(written, one0, subtract: true), random, "the payment of " + what);
            Assert.Equal(0, CobolBig.Compare(Fresh(), written));

            CobolBig Fresh() => Power(unscaled, scale, n);
            CobolBig Before() => Power(unscaled, scale, n - 1);
        }
        Assert.InRange(unwritten, 100, 250);                                                // most of the powers were read from their leading digits
    }

    private static bool IsFarFromTheRange(CobolBig value) => value.LeadingDigits(1).Exponent < 6_000;

    /// <summary>What a transfer, a quotient, a comparison and the loan payment read of a long power does not write it out, at one exponent, at four times it and past the
    /// exact size.</summary>
    [Theory]
    [InlineData(360)]
    [InlineData(1_440)]
    [InlineData(5_760)]
    [InlineData(23_040)]
    public void ATransfer_AQuotientAndAComparison_WriteNoLongPowerOut(int n)
    {
        CobolBig power = Power(1_000_000_123, 9, n), rate = Of(4_167, 6), one = Of(1, 0);
        Assert.True(power.IsUnwritten);
        power.ToUnscaled(9, CobolRounding.NearestAwayFromZero, checkedTransfer: true);
        power.ToDec(CobolRounding.Truncation, jam: true);
        CobolBig.Compare(power, one);
        CobolBig above = CobolBig.Add(power, one, subtract: true), share = CobolBig.Mul(rate, power);
        Assert.True(above.IsUnwritten && share.IsUnwritten);
        CobolBig.QuotientAtScale(share, above, 9, CobolRounding.Truncation, checkedTransfer: true);
        CobolBig.QuotientDec(share, above, CobolRounding.Truncation, jam: true);
        CobolBig.DivTruncated(share, above, 40);
        above.IntegerPart(floor: true, out _);
        Assert.True(power.IsUnwritten && above.IsUnwritten && share.IsUnwritten);
    }

    /// <summary>A sum that cancels to zero, and a quotient that ends, are the integers' own.</summary>
    [Fact]
    public void WhatTheLeadingDigitsCannotSettle_TheIntegerSettles()
    {
        CobolBig power = Power(1_000_000_123, 9, 360);
        Assert.Equal(0, CobolBig.Add(power, Power(1_000_000_123, 9, 360), subtract: true).Sign);
        Assert.Equal(1_000_000_123, CobolBig.QuotientAtScale(Power(1_000_000_123, 9, 361), power, 9, CobolRounding.Prohibited, checkedTransfer: true));
        Assert.Equal(0, CobolBig.Compare(power, Power(1_000_000_123, 9, 360)));
    }

    /// <summary>A run of sums over a power is written out before it is so long that reading it takes the stack.</summary>
    [Fact]
    public void ALongRunOfOperations_OverAPower_IsWrittenOut()
    {
        CobolBig sum = Power(1_000_000_123, 9, 360), one = Of(1, 0);
        for (int i = 0; i < 100_000; i++) sum = CobolBig.Add(sum, one, subtract: false);
        Assert.Equal(100_001, sum.IntegerPart(floor: true, out _).Value);
    }
}
