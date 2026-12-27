// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using System.Numerics;
using WiseOwl.Cobol.Runtime.Intrinsics;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The rule of docs/conformance DOC-A.1-92b: a native function of the floating-math family, and the native <c>**</c> with a non-integer exponent, over
/// exact arguments returns the binary64 nearest its value wherever that value is a decimal number. Each expected value is that number, chosen
/// first with its argument derived from it, and read by .NET's correctly rounded parse.
/// </summary>
public sealed class DecimalValuedFunctionTests
{
    private static double Nearest(BigInteger unscaled, int scale) =>
        double.Parse(unscaled.ToString(CultureInfo.InvariantCulture) + "E" + (-scale).ToString(CultureInfo.InvariantCulture), CultureInfo.InvariantCulture);

    [Fact]
    public void Sqrt_OfThePerfectSquareOfADecimal_IsThatDecimal()
    {
        foreach (int scale in new[] { 0, 1, 3, 5, 8, 15 })
            foreach (long root in Roots())
            {
                Int128 square = (Int128)root * root;
                double expected = Nearest(root, scale);
                Assert.Equal(expected, NumericFunctions.Sqrt(new CobolDec(square, -2 * scale)));
                Assert.Equal(expected, NumericFunctions.Sqrt((CobolExact?)CobolExact.From(square, 2 * scale)));
                Assert.Equal(expected, NumericFunctions.SqrtWide(CobolWide.From(square), 2 * scale));
            }
        // outside binary64's normal range the root is formed in the decimal intermediate
        Assert.Equal(3e-200, NumericFunctions.Sqrt(new CobolDec(9, -400)));
        Assert.Equal(3e-150, NumericFunctions.Sqrt(new CobolDec(9, -300)));
        Assert.Equal(3e+200, NumericFunctions.Sqrt(new CobolDec(9, 400)));
        Assert.Equal(0.0, NumericFunctions.Sqrt(new CobolDec(0, -3)));
        Assert.True(double.IsNaN(NumericFunctions.SqrtWide(null, 0)));
    }

    /// <summary>The root of any decimal is the nearest binary64: the exact squares of the two points halfway to its neighbors lie on either side of the
    /// argument.</summary>
    [Fact]
    public void Sqrt_OfAnyDecimal_IsTheNearestBinary64()
    {
        for (int i = 1; i < 3000; i++)
        {
            var argument = new CobolDec((Int128)i * 7_919 + 3, -(i % 26));
            double r = NumericFunctions.Sqrt(argument);
            CobolExact v = CobolExact.FromDec(argument);
            Assert.True(CobolExact.Compare(SquareOfMidpoint(Math.BitDecrement(r), r), v) <= 0, $"SQRT of {argument}: {r:R} is above the nearest");
            Assert.True(CobolExact.Compare(SquareOfMidpoint(r, Math.BitIncrement(r)), v) >= 0, $"SQRT of {argument}: {r:R} is below the nearest");
        }

        static CobolExact SquareOfMidpoint(double a, double b)
        {
            CobolExact half = CobolExact.Mul(CobolExact.Add(CobolExact.FromStandardFloat(a), CobolExact.FromStandardFloat(b)), CobolExact.From(5, 1));
            return CobolExact.Mul(half, half);
        }
    }

    /// <summary>One period repays the principal and its interest: ANNUITY (r 1) is 1 + r.</summary>
    [Fact]
    public void Annuity_OfOnePeriod_IsOnePlusTheRate()
    {
        for (int rate = 1; rate <= 3000; rate++)
            Assert.Equal(Nearest(10_000 + rate, 4), FinancialFunctions.Annuity(CobolRounding.NearestEven, CobolExact.From(rate, 4), CobolDec.From(1, 0)));
        Assert.Equal(0.9, FinancialFunctions.Annuity(CobolRounding.NearestEven, CobolExact.From(5, 1), CobolDec.From(2, 0)));     // 0.5 / (1 − 4/9)
        Assert.Equal(0.125, FinancialFunctions.Annuity(CobolRounding.NearestEven, CobolExact.From(0, 2), CobolDec.From(8, 0)));   // §2023:15.9.4 RV1a: 1 / 8
    }

    [Fact]
    public void Exp10_OfAnInteger_IsTheNearestBinary64()
    {
        for (int n = -307; n <= 308; n++)
        {
            Assert.Equal(Nearest(1, -n), NumericFunctions.Exp10(n));
            Assert.Equal(Nearest(1, -n), NumericFunctions.Exp10(new CobolDec(n, 0)));
        }
    }

    /// <summary><c>(root ** q) ** (p/q)</c> is <c>root ** p</c>.</summary>
    [Fact]
    public void Power_OfAPerfectPower_IsTheRootsPower()
    {
        foreach ((int e, int places, int p, int q) in new[]
                 {
                     (5, 1, 1, 2), (15, 1, 3, 2), (2, 1, 1, 5), (4, 1, 2, 5), (25, 2, 1, 4), (75, 2, 3, 4), (125, 3, 1, 8), (5, 2, 1, 20),
                     (20, 1, 2, 1), (-20, 1, -2, 1), (-5, 1, -1, 2),
                 })
            foreach (int root in new[] { 2, 3, 7, 12, 95, 1024 })
                foreach (int scale in new[] { 0, 1, 2 })
                {
                    BigInteger power = BigInteger.Pow(root, q);
                    if (power > Int128.MaxValue) continue;
                    double actual = CobolPower.Binary64(CobolExact.From((Int128)power, scale * q), CobolExact.From(e, places), SizeChecks.None, negativeBaseRealRoots: false);
                    // a negative p: the binary64 nearest 10^(scale × −p) / root^−p, one division of two integers a binary64 holds
                    double expected = p > 0 ? Nearest(BigInteger.Pow(root, p), scale * p)
                        : (double)BigInteger.Pow(10, scale * -p) / (double)BigInteger.Pow(root, -p);
                    Assert.True(expected == actual, $"({root}E-{scale} ** {q}) ** {e}E-{places}: expected {expected:R}, got {actual:R}");
                }
        // a power of ten has its root wherever the exponent's denominator divides its own exponent
        Assert.Equal(1e-7, CobolPower.Binary64(CobolExact.From(1, 28), CobolExact.From(25, 2), SizeChecks.None, negativeBaseRealRoots: false));
        // a 17-digit root is found past the digits a binary64 estimate has
        Int128 square = (Int128)12_345_678_901_234_567 * 12_345_678_901_234_567;
        Assert.Equal(12_345_678_901_234_567d, CobolPower.Binary64(CobolExact.From(square, 0), CobolExact.From(5, 1), SizeChecks.None, negativeBaseRealRoots: false));
        // an irrational power is the approximation, and the neighbor of a perfect power is not taken for it
        Assert.Equal(Math.Sqrt(2), CobolPower.Binary64(CobolExact.From(2, 0), CobolExact.From(5, 1), SizeChecks.None, negativeBaseRealRoots: false));
        Assert.False(CobolExact.TryRationalPower(CobolExact.From(square + 1, 0), CobolExact.From(5, 1), out _));
        Assert.False(CobolExact.TryRationalPower(CobolExact.From(4, 0), CobolExact.From(Int128.Parse("8333333333333333333333333", CultureInfo.InvariantCulture), 26), out _));
        // the COBOL-85 root of a negative base, which every later edition refuses (§2023:8.8.1.2 GR6c)
        Assert.Equal(-0.2, CobolPower.Binary64(CobolExact.From(-32, 5), CobolExact.From(2, 1), SizeChecks.None, negativeBaseRealRoots: true));
        Assert.Throws<CobolSizeError>(() => CobolPower.Binary64(CobolExact.From(-32, 5), CobolExact.From(2, 1), SizeChecks.None, negativeBaseRealRoots: false));
    }

    private static IEnumerable<long> Roots()
    {
        for (long r = 1; r < 1500; r++) yield return r;
        foreach (long r in new[] { 99_999L, 123_457, 94_906_267, 1_234_567_891, 999_999_999_999_999, 123_456_789_012_345 }) yield return r;
    }
}
