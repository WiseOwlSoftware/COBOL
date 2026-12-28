// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using System.Numerics;
using WiseOwl.Cobol.Runtime.Intrinsics;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE ARBITRARY-PRECISION THIRD FORM OF <see cref="CobolExact"/> AGAINST AN EXACT ORACLE
/// (docs/CONFORMANCE.md DOC-A.1-123): past the 256-bit wide form a native sum, difference, product, truncated quotient and
/// integer power is exact, and every consumer that lowers it reduces the EXACT value to the SDIDI's 34 digits ONCE, by round-to-odd.
/// The oracle is <see cref="BigInteger"/> arithmetic written out in this file, from the value's definition and not from the code
/// under test.
/// </summary>
public sealed class CobolBigExactFormTests
{
    /// <summary>An exact decimal <c>value × 10^-scale</c>.</summary>
    private readonly record struct Dec(BigInteger Value, int Scale);

    private static Dec Parse(string text)
    {
        int point = text.IndexOf('.', StringComparison.Ordinal);
        string digits = point < 0 ? text : text.Remove(point, 1);
        return new(BigInteger.Parse(digits, CultureInfo.InvariantCulture), point < 0 ? 0 : text.Length - point - 1);
    }

    private static CobolExact Exact(Dec d) =>
        d.Value >= Int128.MinValue && d.Value <= Int128.MaxValue
            ? CobolExact.From((Int128)d.Value, d.Scale)
            : throw new InvalidOperationException("an oracle operand is built within Int128");

    private static BigInteger Ten(int n) => BigInteger.Pow(10, n);

    private static int Digits(BigInteger magnitude) => magnitude.IsZero ? 1 : magnitude.ToString(CultureInfo.InvariantCulture).Length;

    /// <summary>The exact value <c>numerator / denominator × 10^exp10</c> reduced ONCE to 34 digits by round-to-odd, as a rational
    /// <c>(significand, exponent)</c>: the oracle of every lowering.</summary>
    private static (BigInteger Significand, int Exponent) RoundToOdd34(BigInteger numerator, BigInteger denominator, int exp10)
    {
        if (numerator.IsZero) return (0, exp10);
        bool negative = numerator.Sign < 0 != denominator.Sign < 0;
        BigInteger n = BigInteger.Abs(numerator), d = BigInteger.Abs(denominator);
        int up = Math.Max(0, 40 + Digits(d) - Digits(n));
        BigInteger q = BigInteger.DivRem(n * Ten(up), d, out BigInteger rem);
        bool sticky = !rem.IsZero;
        int exp = exp10 - up;
        int drop = Math.Max(0, Digits(q) - 34);
        BigInteger kept = BigInteger.DivRem(q, Ten(drop), out BigInteger dropped);
        sticky |= !dropped.IsZero;
        exp += drop;
        if (sticky && kept.IsEven) kept += 1;
        if (kept == Ten(34)) { kept /= 10; exp++; }
        return (negative ? -kept : kept, exp);
    }

    private static void AssertImage(BigInteger numerator, BigInteger denominator, int exp10, CobolExact actual, string what)
    {
        var (significand, exponent) = RoundToOdd34(numerator, denominator, exp10);
        CobolDec image = actual.Image;
        Assert.True(CobolDec.Compare(image, new CobolDec((Int128)significand, exponent)) == 0,
            $"{what}: expected {significand}E{exponent}, got {image.Sig}E{image.Exp}");
    }

    public static IEnumerable<object[]> Bases() =>
        new[] { "2", "3", "7", "-3", "1.01", "2.5", "0.7", "1.5", "-0.3", "123456789.123456789", "1000", "99999999999999999999999999999999" }
            .Select(b => new object[] { b });

    /// <summary>⛔ A POWER IS THE EXACT POWER REDUCED ONCE, and a negative exponent its exact reciprocal reduced once:
    /// the chain of round-to-odd products it replaces drifted 2 to 8 units in the 34th digit (<c>1.01 ** 119</c> stored …852 for …851).</summary>
    [Theory, MemberData(nameof(Bases))]
    public void Pow_IsTheExactPowerReducedOnce(string text)
    {
        Dec b = Parse(text);
        foreach (int e in new[] { 1, 2, 3, 5, 8, 13, 21, 34, 55, 89, 100, 119, 181, 200, 297 })
        {
            BigInteger power = BigInteger.Pow(b.Value, e);
            if (Digits(BigInteger.Abs(power)) - b.Scale * e > 6144) continue;   // past the published bound: ThePublishedBound_IsTheSdidiRange
            AssertImage(power, BigInteger.One, -b.Scale * e, CobolExact.Pow(Exact(b), e), $"{text} ** {e}");
            AssertImage(BigInteger.One, power, b.Scale * e, CobolExact.Pow(Exact(b), -e), $"{text} ** -{e}");
        }
    }

    /// <summary>The sum, difference, product and truncated quotient of values past the wide form are exact: the
    /// cancellation of two equal large values leaves nothing, where their 34-digit images left the rounding residue.</summary>
    [Fact]
    public void ArithmeticPastTheWideForm_IsExact()
    {
        Dec a = Parse("7"), b = Parse("3"), c = Parse("1.01");
        CobolExact big7 = CobolExact.Pow(Exact(a), 90), big3 = CobolExact.Pow(Exact(b), 200), small = CobolExact.Pow(Exact(c), 150);
        BigInteger n7 = BigInteger.Pow(7, 90), n3 = BigInteger.Pow(3, 200), n101 = BigInteger.Pow(101, 150);
        // exact sums, differences and products at their common scale
        AssertImage(n7 * Ten(600) + n101, BigInteger.One, -300, CobolExact.Add(CobolExact.Mul(big7, CobolExact.Pow(Exact(Parse("10")), 300)), small), "7^90 * 10^300 + 1.01^150");
        AssertImage(n7 * n3, BigInteger.One, 0, CobolExact.Mul(big7, big3), "7^90 * 3^200");
        AssertImage(n3 - n7, BigInteger.One, 0, CobolExact.Sub(big3, big7), "3^200 - 7^90");
        // cancellation: (A + B) - A is B, exactly
        CobolExact sum = CobolExact.Add(big3, small);
        Assert.Equal(0, CobolExact.Compare(CobolExact.Sub(sum, big3), small));
        Assert.Equal(1, CobolExact.Compare(sum, big3));
        // the truncated quotient keeps every integer digit: 10^75 / 3 at scale 10 is an 85-digit integer past the form
        CobolExact quotient = CobolExact.SubsidiaryQuotient(CobolExact.Pow(Exact(Parse("10")), 75), CobolExact.From(3, 0), 10);
        AssertImage(Ten(85) / 3, BigInteger.One, -10, quotient, "10^75 / 3 truncated at 10 places");
        // an exact quotient of exact values is not the quotient of their images: 3^200 / 3^199 = 3
        Assert.Equal(0, CobolDec.Compare(CobolDec.From(3, 0), CobolExact.DivToOdd(big3, CobolExact.Pow(Exact(b), 199), CobolRounding.Truncation)));
    }

    /// <summary>A float ITEM's content is its exact binary expansion: 2.5E+40 is the 41-digit integer, 0.1 its 55-place expansion.</summary>
    [Fact]
    public void FromBinary64_IsTheExactExpansion()
    {
        // 25000000000000000155002161260194579873792 = 25000000000000000155002161260194579 * 10^6 + 873792
        CobolExact expansion = CobolExact.Add(
            CobolExact.Mul(CobolExact.From(Int128.Parse("25000000000000000155002161260194579", CultureInfo.InvariantCulture), 0), CobolExact.From(1_000_000, 0)),
            CobolExact.From(873792, 0));
        Assert.Equal(0, CobolExact.Compare(CobolExact.FromBinary64(2.5E+40), expansion));
        Assert.Equal(0, CobolExact.Compare(CobolExact.FromBinary64(-2.5E+40), CobolExact.Negate(expansion)));
        // 0.1 is 0.1000000000000000055511151231257827021181583404541015625: its first 34 places end in 7 (odd), so one rounding
        // of the full expansion keeps them, where the place after the 34th is nonzero
        Assert.Equal(new CobolDec(Int128.Parse("1000000000000000055511151231257827", CultureInfo.InvariantCulture), -34), CobolExact.FromBinary64(0.1).Image);
        Assert.Equal(0, CobolExact.Compare(CobolExact.FromBinary64(0.5), CobolExact.From(5, 1)));
        Assert.Equal(0, CobolExact.Compare(CobolExact.FromBinary64(-3.0), CobolExact.From(-3, 0)));
        Assert.Equal(0, CobolExact.Compare(CobolExact.FromBinary64(0.0), CobolExact.From(0, 0)));
        Assert.True(double.IsNaN(CobolExact.FromBinary64(double.NaN).ToDouble()));   // a NaN stays one: it is no size error
        Assert.True(double.IsPositiveInfinity(CobolExact.FromBinary64(double.PositiveInfinity).ToDouble()));   // and so does an infinity, on its SDIDI image too
        Assert.True(double.IsPositiveInfinity(CobolExact.FromBinary64(double.PositiveInfinity).Image.ToDouble()));
    }

    /// <summary>The final-transfer quotient lands from the EXACT quotient: a quotient the receiver cannot hold keeps the
    /// exact quotient's own low-order digits, not those of its 34-digit image; checked, it is EC-SIZE-TRUNCATION; PROHIBITED raises on an inexact one.</summary>
    [Fact]
    public void QuotientAtScale_LandsTheExactQuotient()
    {
        // (10^42 + 3000) / 1000 = 10^39 + 3 exactly: its low-order 38 digits are 000…003, where the 34-digit image ends in zeros
        CobolExact dividend = CobolExact.Add(CobolExact.Pow(Exact(Parse("10")), 42), CobolExact.From(3000, 0));
        Assert.Equal((Int128)3, CobolExact.QuotientAtScale(dividend, CobolExact.From(1000, 0), 0, CobolRounding.Truncation, checkedTransfer: false));
        Assert.Throws<CobolSizeError>(() =>
            CobolExact.QuotientAtScale(dividend, CobolExact.From(1000, 0), 0, CobolRounding.Truncation, checkedTransfer: true));
        // a quotient that fits lands rounded once from the true remainder
        Assert.Equal((Int128)3333, CobolExact.QuotientAtScale(CobolExact.From(10000, 0), CobolExact.From(3, 0), 0, CobolRounding.Truncation, false));
        Assert.Equal((Int128)3334, CobolExact.QuotientAtScale(CobolExact.From(10000, 0), CobolExact.From(3, 0), 0, CobolRounding.AwayFromZero, false));
        Assert.Throws<CobolSizeError>(() =>
            CobolExact.QuotientAtScale(CobolExact.From(10000, 0), CobolExact.From(3, 0), 0, CobolRounding.Prohibited, false));
        Assert.Throws<CobolSizeError>(() =>
            CobolExact.QuotientAtScale(dividend, CobolExact.From(0, 0), 0, CobolRounding.Truncation, false));
    }

    /// <summary>The oracle of a quotient rounded ONCE to an integer in a receiver's mode (§2023:14.7.4.3), from the numerator and denominator.</summary>
    private static BigInteger RoundQuotient(BigInteger numerator, BigInteger denominator, CobolRounding mode)
    {
        bool negative = (numerator.Sign < 0) != (denominator.Sign < 0);
        BigInteger q = BigInteger.DivRem(BigInteger.Abs(numerator), BigInteger.Abs(denominator), out BigInteger r);
        BigInteger twice = 2 * r, d = BigInteger.Abs(denominator);
        bool up = !r.IsZero && mode switch
        {
            CobolRounding.Truncation => false,
            CobolRounding.AwayFromZero => true,
            CobolRounding.TowardGreater => !negative,
            CobolRounding.TowardLesser => negative,
            CobolRounding.NearestAwayFromZero => twice >= d,
            CobolRounding.NearestTowardZero => twice > d,
            CobolRounding.NearestEven => twice > d || (twice == d && !q.IsEven),
            _ => throw new ArgumentOutOfRangeException(nameof(mode)),
        };
        if (up) q += 1;
        return negative ? -q : q;
    }

    /// <summary>⛔ THE FINAL-TRANSFER QUOTIENT ON THE 256-BIT FORM: the third form is reached only where the 256-bit form
    /// fails, and the answer is the same either way. A dividend past 38 digits over a divisor, both on the wide form, at several receiver
    /// scales (the alignment up and down), both signs, every ROUNDED mode, against an integer oracle; a quotient past the carrier keeps its
    /// low-order 38 digits unchecked and is EC-SIZE-TRUNCATION checked; a quotient past 128 bits is the third form's.</summary>
    [Fact]
    public void QuotientAtScale_OnTheWideForm_IsTheExactQuotientRoundedOnce()
    {
        BigInteger big = BigInteger.Parse("98765432109876543210987654321098765432109876543210987654321", CultureInfo.InvariantCulture);   // 59 digits
        foreach (BigInteger n in new[] { big, -big, BigInteger.Pow(7, 50), big * 1000 + 5, 25 * Ten(37), -25 * Ten(37) })
        foreach (BigInteger d in new[] { 1, 3, -7, 1000003, BigInteger.Parse("12345678901234567", CultureInfo.InvariantCulture) })
        foreach (int sa in new[] { 0, 2, 9 })
        foreach (int sb in new[] { 0, 3 })
        foreach (int toScale in new[] { 0, 4, 12 })
        foreach (CobolRounding mode in new[]
                 { CobolRounding.Truncation, CobolRounding.NearestAwayFromZero, CobolRounding.NearestEven, CobolRounding.NearestTowardZero,
                   CobolRounding.AwayFromZero, CobolRounding.TowardGreater, CobolRounding.TowardLesser })
        {
            CobolExact a = CobolExact.Mul(ExactOf(n), CobolExact.From(1, sa)), b = CobolExact.Mul(ExactOf(d), CobolExact.From(1, sb));
            int e = sb + toScale - sa;
            BigInteger expected = RoundQuotient(e >= 0 ? n * Ten(e) : n, e >= 0 ? d : d * Ten(-e), mode);
            if (BigInteger.Abs(expected) > (BigInteger)Int128.MaxValue)
            {
                Assert.Throws<CobolSizeError>(() => CobolExact.QuotientAtScale(a, b, toScale, mode, checkedTransfer: true));
                BigInteger low = BigInteger.Remainder(expected, Ten(38));
                Assert.True(low == (BigInteger)CobolExact.QuotientAtScale(a, b, toScale, mode, checkedTransfer: false),
                    $"{n}/{d} sa={sa} sb={sb} to={toScale} {mode}: the low-order 38 digits of {expected}");
            }
            else
                Assert.True(expected == (BigInteger)CobolExact.QuotientAtScale(a, b, toScale, mode, checkedTransfer: true),
                    $"{n}/{d} sa={sa} sb={sb} to={toScale} {mode}: expected {expected}");
        }
    }

    /// <summary>A float item's content on the 256-bit form: the integer <c>m &lt;&lt; e</c> up to 203 bits and <c>m × 5^k</c> at scale k
    /// while the product fits are the same exact values the third form writes, in both signs; a tiny magnitude whose expansion is
    /// wider is the third form's and lands the same.</summary>
    [Fact]
    public void FromBinary64_OnTheWideForm_IsTheExactExpansion()
    {
        foreach (double d in new[] { 1.0, 3.0, 0.1, 0.5, 123456.789, 1e22, 2.5E+40, 1e60, 1.5e61, 0.001, 1.0 / 3, 1e-20, 1e-25, 5e-324, 1e300, double.Epsilon, 4503599627370496.0 })
            foreach (double v in new[] { d, -d })
            {
                CobolExact x = CobolExact.FromBinary64(v);
                // the value, by the exact comparison against the definition m * 2^e
                var (negative, mantissa, exponent) = CobolBig.SplitBinary64(v);
                BigInteger expectedNumerator = mantissa, expectedDenominator = 1;
                if (exponent >= 0) expectedNumerator <<= exponent; else expectedDenominator <<= -exponent;
                // x == numerator/denominator: x.Scale-scaled integer compare through the oracle's own FromBinary64 on the third form
                Assert.Equal(0, CobolExact.Compare(x, CobolExact.Mul(ExactOf(negative ? -expectedNumerator : expectedNumerator),
                    exponent >= 0 ? CobolExact.From(1, 0) : CobolExact.Pow(CobolExact.From(5, 1), -exponent))));
            }
    }

    /// <summary>The published bound (DOC-A.1-179) is on the VALUE: below 10^6145 in magnitude, EC-SIZE-OVERFLOW past it, whatever the exponent.</summary>
    [Fact]
    public void ThePublishedBound_IsTheSdidiRange()
    {
        CobolExact ten = CobolExact.From(10, 0);
        CobolExact atTheBound = CobolExact.Pow(ten, 6144);
        Assert.Equal(1, atTheBound.Sign);
        Assert.Throws<CobolSizeError>(() => CobolExact.Pow(ten, 6145));
        Assert.Throws<CobolSizeError>(() => CobolExact.Pow(CobolExact.From(2, 0), 100_000_000));
        CobolSizeError huge = Assert.Throws<CobolSizeError>(() => CobolExact.Pow(CobolExact.From(5, 0), 100_000_000));
        Assert.Equal("EC-SIZE-OVERFLOW", huge.EcName);
        // a value on the wide form at a negative scale is checked where it is lowered: 10^6145 is past the decimal128 range
        Assert.Throws<CobolSizeError>(() => CobolExact.Mul(atTheBound, CobolExact.From(10, 0)).Image);
    }

    /// <summary>⛔ A POWER WHOSE EXACT INTEGER IS TOO LONG TO BE KEPT LANDS AS THE EXACT POWER DOES: its image, its landing at a receiver's scale
    /// in every ROUNDED mode, and its reciprocal, against the exact power the oracle writes out (up to 1.3 million digits).</summary>
    [Theory]
    [InlineData("1.000001", 215_000)]
    [InlineData("-1.01", 40_001)]
    [InlineData("1.0000000000123", 9_999)]
    [InlineData("-0.9999999999999999", 9_000)]
    [InlineData("0.3", 90_000)]
    public void Pow_PastTheExactSize_IsTheExactPowerReducedOnce(string text, int e)
    {
        Dec b = Parse(text);
        CobolExact power = CobolExact.Pow(Exact(b), e);
        BigInteger exact = BigInteger.Pow(b.Value, e);
        Assert.True(exact.GetBitLength() > CobolBig.MaxBits, "the exact power is past the exact size");
        // The oracle reads 7 000 digits of the exact power and whether anything follows them.
        int drop = (int)BigInteger.Log10(BigInteger.Abs(exact)) - 7_000;
        BigInteger head = BigInteger.DivRem(exact, Ten(drop), out BigInteger rest) * 10 + rest.Sign;
        int scale = b.Scale * e - drop + 1;
        if (text == "0.3") Assert.Equal(new CobolDec(1, -6176), power.Image);   // 10^-47060: the least magnitude the SDIDI has is its image
        else
        {
            AssertImage(head, BigInteger.One, -scale, power, $"{text} ** {e}");
            AssertImage(BigInteger.One, head, scale, CobolExact.Pow(Exact(b), -e), $"{text} ** -{e}");
        }
        foreach (int toScale in new[] { 0, 4, 31 })
        foreach (CobolRounding mode in new[]
                 { CobolRounding.Truncation, CobolRounding.NearestAwayFromZero, CobolRounding.NearestEven, CobolRounding.NearestTowardZero,
                   CobolRounding.AwayFromZero, CobolRounding.TowardGreater, CobolRounding.TowardLesser })
        {
            BigInteger expected = RoundQuotient(head, Ten(scale - toScale), mode);
            if (BigInteger.Abs(expected) < Ten(38))
                Assert.True(expected == (BigInteger)power.ToUnscaled(toScale, mode, checkedTransfer: true), $"{text} ** {e} at {toScale} {mode}");
            else
                Assert.Equal("EC-SIZE-TRUNCATION", Assert.Throws<CobolSizeError>(() => power.ToUnscaled(toScale, mode, checkedTransfer: true)).EcName);
        }
        Assert.Throws<CobolSizeError>(() => power.ToUnscaled(31, CobolRounding.Prohibited, checkedTransfer: true));
    }

    /// <summary>The digits a held power keeps are its own where the ones after the first are thousands of places away: <c>(1 + 10^-9000) ** 5</c>
    /// is greater than 1 by 5 × 10^-9000, and so is the value formed.</summary>
    [Fact]
    public void Pow_OfABaseWhoseDigitsAreFarApart_KeepsTheSideOfOne()
    {
        CobolExact one = CobolExact.From(1, 0), tiny = CobolExact.Pow(CobolExact.From(1, 1), 9_000);
        foreach (CobolExact b in new[] { CobolExact.Add(one, tiny), CobolExact.Sub(one, tiny) })
        {
            int side = CobolExact.Compare(b, one);
            Assert.NotEqual(0, side);
            CobolExact power = CobolExact.Pow(b, 5);
            Assert.Equal(side, CobolExact.Compare(power, one));
            Assert.Equal((Int128)(side > 0 ? 1_000_001 : 1_000_000), power.ToUnscaled(6, CobolRounding.AwayFromZero, checkedTransfer: true));
            Assert.Equal((Int128)(side > 0 ? 1_000_000 : 999_999), power.ToUnscaled(6, CobolRounding.Truncation, checkedTransfer: true));
        }
    }

    /// <summary>⛔ NO VALUE IS TOO NEAR TO ZERO: a nonzero power of any exponent keeps its sign and compares and stores as the value near zero it
    /// is, raising nothing (DOC-A.1-179: the range has no lower bound), while the same exponent on the other side of 1 is past the range.</summary>
    [Fact]
    public void APowerNearZero_IsNoSizeError()
    {
        foreach ((CobolExact b, Int128 e) in new[]
                 {
                     (CobolExact.From(5, 1), (Int128)999_999_999), (CobolExact.From(2, 0), -999_999_999), (CobolExact.From(-5, 1), 999_999_999),
                     (CobolExact.From(3, 0), -Int128.MaxValue), (CobolExact.From(1, 9), 100_000), (CobolExact.From(2, 0), -30_000),
                     (CobolExact.From(3, 0), Int128.MinValue),
                 })
        {
            CobolExact power = CobolExact.Pow(b, e);
            Assert.Equal(b.Sign, power.Sign);
            Assert.Equal(b.Sign, CobolExact.Compare(power, CobolExact.From(0, 0)));
            Assert.Equal(Int128.Zero, power.ToUnscaled(31, CobolRounding.Truncation, checkedTransfer: true));
            Assert.Equal((Int128)b.Sign, power.ToUnscaled(31, CobolRounding.AwayFromZero, checkedTransfer: true));
            Assert.Equal(new CobolDec(b.Sign, -6176), power.Image);
            Assert.Equal(1, CobolExact.Mul(power, power).Sign);
            // a sum with it lies on the side of the other operand that its sign says
            CobolExact seven = CobolExact.From(7, 0);
            Assert.Equal(b.Sign, CobolExact.Compare(CobolExact.Add(seven, power), seven));
            Assert.Equal(-b.Sign, CobolExact.Compare(CobolExact.Sub(seven, power), seven));
        }
        foreach ((CobolExact b, Int128 e) in new[]
                 { (CobolExact.From(5, 1), (Int128)(-999_999_999)), (CobolExact.From(2, 0), 999_999_999), (CobolExact.From(3, 0), Int128.MaxValue) })
            Assert.Equal("EC-SIZE-OVERFLOW", Assert.Throws<CobolSizeError>(() => CobolExact.Pow(b, e)).EcName);
        // zero stays zero, and a power of one stays one, at every exponent and scale
        Assert.Equal(0, CobolExact.Pow(CobolExact.From(0, 9), Int128.MaxValue).Sign);
        Assert.Equal(0, CobolExact.Compare(CobolExact.Pow(CobolExact.From(1000, 3), Int128.MaxValue), CobolExact.From(1, 0)));
        Assert.Equal(0, CobolExact.Compare(CobolExact.Pow(CobolExact.From(-1000, 3), -Int128.MaxValue), CobolExact.From(-1, 0)));
    }

    /// <summary>The remainder and integer-part members of the third form (MOD and REM past the wide form).</summary>
    [Fact]
    public void ModAndRem_PastTheWideForm_AreExact()
    {
        CobolExact p2 = CobolExact.Pow(CobolExact.From(7, 0), 100);   // 7^100, 85 digits
        BigInteger n = BigInteger.Pow(7, 100);
        CobolDec rem = NumericFunctions.RemWhole(p2, CobolExact.From(1000, 0)).Image;
        CobolDec mod = NumericFunctions.ModWhole(p2, CobolExact.From(1000, 0)).Image;
        Assert.Equal((Int128)(n % 1000), rem.Sig);
        Assert.Equal((Int128)(n % 1000), mod.Sig);
        CobolDec negMod = NumericFunctions.ModWhole(CobolExact.Negate(p2), CobolExact.From(1000, 0)).Image;
        Assert.Equal((Int128)(1000 - n % 1000), negMod.Sig);
        CobolDec negRem = NumericFunctions.RemWhole(CobolExact.Negate(p2), CobolExact.From(1000, 0)).Image;
        Assert.Equal((Int128)(-(n % 1000)), negRem.Sig);
    }
    /// <summary>The oracle of a COMPUTED value's one rounding to 34 significant digits in a §2023:14.7.4.3 mode: the digit dropped (the round
    /// digit) and everything below it decide, in integers, from the value's definition.</summary>
    private static BigInteger Round34(BigInteger value, CobolRounding mode)
    {
        bool negative = value.Sign < 0;
        BigInteger magnitude = BigInteger.Abs(value);
        int drop = Digits(magnitude) - 34;
        BigInteger kept = BigInteger.DivRem(magnitude, Ten(drop), out BigInteger tail);
        BigInteger half = 5 * Ten(drop - 1);
        bool up = mode switch
        {
            CobolRounding.Truncation => false,
            CobolRounding.NearestAwayFromZero => tail >= half,
            CobolRounding.NearestEven => tail > half || (tail == half && !kept.IsEven),
            _ => throw new ArgumentOutOfRangeException(nameof(mode)),
        };
        if (up) kept += 1;
        return (negative ? -kept : kept) * Ten(drop);
    }

    /// <summary>⛔ THE ROUND DIGIT IS READ: a SUM, RANGE, MOD or REM value past the wide form is rounded to 34 digits in the
    /// intermediate mode from the 35th digit and the tail beneath it, as the same value on the wide form is. Cut to exactly 34 digits first,
    /// the digit was gone and NEAREST-AWAY-FROM-ZERO and NEAREST-EVEN never rounded up. The values are 7^k (and their negations) for
    /// a spread of k, and 35-digit numbers ending in 5 followed by zeros (the exact tie), in every mode 11.9.11.1 offers (PROHIBITED raises
    /// on an inexact value and is held below).</summary>
    [Theory]
    [InlineData(CobolRounding.Truncation)]
    [InlineData(CobolRounding.NearestAwayFromZero)]
    [InlineData(CobolRounding.NearestEven)]
    public void ToDecRounded_PastTheWideForm_RoundsFromTheRoundDigit(CobolRounding mode)
    {
        var values = new List<BigInteger>();
        for (int k = 95; k <= 140; k++) values.Add(BigInteger.Pow(7, k));
        BigInteger odd = BigInteger.Parse("12345678901234567890123456789012345", CultureInfo.InvariantCulture);   // 35 digits, last 5: an exact tie
        BigInteger even = BigInteger.Parse("12345678901234567890123456789012355", CultureInfo.InvariantCulture);  // last kept digit odd
        foreach (int zeros in new[] { 50, 60, 100 }) { values.Add(odd * Ten(zeros)); values.Add(even * Ten(zeros)); values.Add(odd * Ten(zeros) + 1); }
        foreach (BigInteger positive in values.ToArray()) values.Add(-positive);
        foreach (BigInteger v in values)
        {
            CobolExact exact = ExactOf(v);
            Assert.True(exact.IsBig, $"{v} is past the wide form");
            CobolDec rounded = exact.ToDecRounded(mode);
            BigInteger expected = Round34(v, mode);
            BigInteger actual = (BigInteger)rounded.Sig * Ten(rounded.Exp);
            Assert.True(expected == actual, $"{mode} of {v}: expected {expected}, got {actual}");
        }
    }

    /// <summary>INTERMEDIATE ROUNDING IS PROHIBITED (§2023:11.9.11.1) raises on a value past the wide form that is inexact in 34 digits and
    /// reduces one that is exact.</summary>
    [Fact]
    public void ToDecRounded_PastTheWideForm_ProhibitedRaisesOnlyOnAnInexactValue()
    {
        CobolExact inexact = ExactOf(BigInteger.Pow(7, 120));
        Assert.Throws<CobolSizeError>(() => inexact.ToDecRounded(CobolRounding.Prohibited));
        CobolExact exact = CobolExact.Mul(ExactOf(BigInteger.Parse("12345678901234567890123456789012345", CultureInfo.InvariantCulture)), CobolExact.Pow(CobolExact.From(10, 0), 60));
        // 35 significant digits ending in 5 then zeros: inexact in 34 digits
        Assert.Throws<CobolSizeError>(() => exact.ToDecRounded(CobolRounding.Prohibited));
        CobolExact fits = CobolExact.Mul(ExactOf(BigInteger.Parse("1234567890123456789012345678901234", CultureInfo.InvariantCulture)), CobolExact.Pow(CobolExact.From(10, 0), 60));
        CobolDec landed = fits.ToDecRounded(CobolRounding.Prohibited);
        Assert.Equal(BigInteger.Parse("1234567890123456789012345678901234", CultureInfo.InvariantCulture) * Ten(60), (BigInteger)landed.Sig * Ten(landed.Exp));
    }

    /// <summary>An integer of any size as an exact value, built from products of <see cref="Int128"/> parts.</summary>
    private static CobolExact ExactOf(BigInteger v)
    {
        if (v.Sign < 0) return CobolExact.Negate(ExactOf(-v));
        CobolExact result = CobolExact.From(0, 0);
        BigInteger chunk = BigInteger.Pow(10, 36);
        CobolExact place = CobolExact.From(1, 0), step = CobolExact.Pow(CobolExact.From(10, 0), 36);
        for (; !v.IsZero; v /= chunk)
        {
            result = CobolExact.Add(result, CobolExact.Mul(CobolExact.From((Int128)(v % chunk), 0), place));
            place = CobolExact.Mul(place, step);
        }
        return result;
    }

    /// <summary>The exact value <c>numerator / denominator</c>'s binary64 neighbors by the oracle: the largest binary64 not above it and
    /// the smallest not below it, from the exact comparison <c>m × 2^e</c> against the value (never a rounding).</summary>
    private static (double Floor, double Ceiling, bool Tie) Binary64Around(BigInteger numerator, BigInteger denominator)
    {
        // the value is numerator / denominator with both positive; compare each candidate c = m × 2^e as c × denominator against numerator
        static int Compare(double c, BigInteger n, BigInteger d)
        {
            long bits = BitConverter.DoubleToInt64Bits(c);
            int exponent = (int)((bits >> 52) & 0x7FF);
            BigInteger m = (bits & 0xFFFFFFFFFFFFFL) | (exponent == 0 ? 0 : 1L << 52);
            int e = (exponent == 0 ? 1 : exponent) - 1075;
            BigInteger left = m * d, right = n;
            if (e >= 0) left <<= e; else right <<= -e;
            return left.CompareTo(right);
        }
        double near = (double)numerator / (double)denominator;   // a starting point only: the neighbors are found by exact comparison
        while (Compare(near, numerator, denominator) > 0) near = Math.BitDecrement(near);
        while (Compare(Math.BitIncrement(near), numerator, denominator) <= 0) near = Math.BitIncrement(near);
        double floor = near, ceiling = Compare(near, numerator, denominator) == 0 ? near : Math.BitIncrement(near);
        bool tie = false;
        if (floor != ceiling)
        {
            // the midpoint of floor and ceiling is (floor + ceiling) / 2, exact in binary64 plus one bit: compare 2 × value against the sum
            BigInteger lowUnits = Units(floor), highUnits = Units(ceiling);
            // value × 2^1075 == lowUnits + highUnits  <=>  numerator × 2^1075 == (lowUnits + highUnits) × denominator
            tie = (numerator << 1075) == (lowUnits + highUnits) * denominator;
        }
        return (floor, ceiling, tie);

        static BigInteger Units(double c)
        {
            long bits = BitConverter.DoubleToInt64Bits(c);
            int exponent = (int)((bits >> 52) & 0x7FF);
            BigInteger m = (bits & 0xFFFFFFFFFFFFFL) | (exponent == 0 ? 0 : 1L << 52);
            int e = (exponent == 0 ? 1 : exponent) - 1075;
            return m << (e + 1074);
        }
    }

    /// <summary>The landing the oracle owes mode <paramref name="mode"/> for a value between two binary64 neighbors.</summary>
    private static double Expected(double floor, double ceiling, bool tie, CobolRounding mode, bool negative, BigInteger numerator, BigInteger denominator)
    {
        if (floor == ceiling) return floor;
        // nearer neighbor by exact comparison of the value against the midpoint
        double nearer;
        if (tie) nearer = double.NaN;
        else
        {
            BigInteger mid = Units(floor) + Units(ceiling);
            nearer = (numerator << 1075).CompareTo(mid * denominator) < 0 ? floor : ceiling;
        }
        return mode switch
        {
            CobolRounding.Truncation => floor,
            CobolRounding.AwayFromZero => ceiling,
            CobolRounding.TowardGreater => negative ? floor : ceiling,   // magnitudes: the negative's greater value is its smaller magnitude
            CobolRounding.TowardLesser => negative ? ceiling : floor,
            CobolRounding.NearestAwayFromZero => tie ? ceiling : nearer,
            CobolRounding.NearestTowardZero => tie ? floor : nearer,
            CobolRounding.NearestEven => tie ? (BitConverter.DoubleToInt64Bits(floor) % 2 == 0 ? floor : ceiling) : nearer,
            _ => throw new ArgumentOutOfRangeException(nameof(mode)),
        };

        static BigInteger Units(double c)
        {
            long bits = BitConverter.DoubleToInt64Bits(c);
            int exponent = (int)((bits >> 52) & 0x7FF);
            BigInteger m = (bits & 0xFFFFFFFFFFFFFL) | (exponent == 0 ? 0 : 1L << 52);
            int e = (exponent == 0 ? 1 : exponent) - 1075;
            return m << (e + 1074);
        }
    }

    public static IEnumerable<object[]> FloatLandingModes() =>
        new[] { CobolRounding.Truncation, CobolRounding.NearestAwayFromZero, CobolRounding.NearestEven, CobolRounding.NearestTowardZero,
                CobolRounding.AwayFromZero, CobolRounding.TowardGreater, CobolRounding.TowardLesser }.Select(m => new object[] { m });

    /// <summary>⛔ AN EXACT VALUE LANDS IN A BINARY64 FROM ALL ITS DIGITS: the receiver's mode rounds the exact
    /// value ONCE, and a value that is a binary64 lands as itself in every mode. The values are the decimals 0.1, 0.001, 1/3 scaled,
    /// the integers 7^k and their products past the wide form, a float item's 41-digit content (2.5E+40), the exact tie
    /// 1 + 2^-53, and their negations; the expectation is the exact comparison against the binary64 neighbors, never a rounding.</summary>
    [Theory, MemberData(nameof(FloatLandingModes))]
    public void FromExact_LandsFromEveryDigit(CobolRounding mode)
    {
        var cases = new List<(CobolExact Value, BigInteger Numerator, BigInteger Denominator)>
        {
            (CobolExact.From(1, 1), 1, 10),
            (CobolExact.From(1, 3), 1, 1000),
            (CobolExact.From(12345678901234567, 20), 12345678901234567, Ten(20)),
            (CobolExact.Pow(CobolExact.From(7, 0), 100), BigInteger.Pow(7, 100), 1),
            (CobolExact.Pow(CobolExact.From(7, 0), 300), BigInteger.Pow(7, 300), 1),
            (CobolExact.Pow(CobolExact.From(3, 1), 80), BigInteger.Pow(3, 80), Ten(80)),
            (CobolExact.FromBinary64(2.5E+40), (BigInteger)2.5E+40, 1),
            (CobolExact.FromBinary64(0.1), BigInteger.Parse("3602879701896397", CultureInfo.InvariantCulture), BigInteger.One << 55),
            (CobolExact.Add(CobolExact.From(1, 0), CobolExact.Pow(CobolExact.From(5, 1), 53)), (BigInteger.One << 53) + 1, BigInteger.One << 53),
        };
        foreach (var (value, numerator, denominator) in cases)
        {
            foreach (bool negative in new[] { false, true })
            {
                CobolExact signed = negative ? CobolExact.Negate(value) : value;
                var (floor, ceiling, tie) = Binary64Around(numerator, denominator);
                double expected = Expected(floor, ceiling, tie, mode, negative, numerator, denominator);
                double actual = FloatResultant.FromExact(signed, mode, single: false);
                Assert.True((negative ? -expected : expected) == actual,
                    $"{mode} of {(negative ? "-" : "")}{numerator}/{denominator}: expected {(negative ? -expected : expected):R}, got {actual:R}");
            }
        }
    }

    /// <summary>The negation of an approximation is the approximation of the negated binary64: the sign flip is exact,
    /// so the double still lands whole, where the negated decimal truncated sits one binary64 below -0.001's double; and the negation of
    /// the decimal-only value does truncate, which is what separates the two.</summary>
    [Fact]
    public void Negate_KeepsTheBinary64OfAnApproximation()
    {
        CobolExact negated = CobolExact.Negate(CobolExact.FromApproximation(0.001));
        Assert.Equal(-0.001, FloatResultant.FromExact(negated, CobolRounding.Truncation, single: false));
        Assert.Equal(0.001, FloatResultant.FromExact(CobolExact.Negate(negated), CobolRounding.Truncation, single: false));
        Assert.NotEqual(-0.001, FloatResultant.FromExact(CobolExact.Negate(CobolExact.From(1, 3)), CobolRounding.Truncation, single: false));
    }

    /// <summary>⛔ A FLOAT ITEM'S CONTENT CARRIES ITS BINARY64 MARK: a selection returns it whole and a negation and a
    /// precision change keep it, an operation over it is a binary64 operation and one over fixed-point values forms an unmarked value, and an even MEDIAN reads it off its two middles, so the mean
    /// of the content MAX selected beside 0.5 is the binary64 mean 0.3 (§2023:15.61.4 RV2, DOC-A.1-92b), not the exact mean
    /// .30000000000000000277..., in both lanes; two fixed-point middles keep the exact mean whatever else the list holds.</summary>
    [Fact]
    public void FloatContent_CarriesItsBinary64MarkIntoAnEvenMedian()
    {
        CobolExact f = CobolExact.FromBinary64(0.1), half = CobolExact.From(5, 1);
        Assert.True(f.TryBinary64(out double d) && d == 0.1);
        CobolExact selected = SelectionFunctions.MaxExact(f, CobolExact.From(5, 2));
        Assert.True(selected.TryBinary64(out _));
        Assert.True(CobolExact.Negate(selected).TryBinary64(out double negated) && negated == -0.1);
        Assert.True(selected.WithPrecision(0).TryBinary64(out _));
        // An operation over a float item's content is a binary64 operation: its value is itself a binary64's content.
        Assert.True(CobolExact.Add(selected, CobolExact.From(0, 0)).TryBinary64(out double sum) && sum == 0.1);
        Assert.False(CobolExact.Add(CobolExact.From(1, 1), CobolExact.From(0, 0)).TryBinary64(out _));
        Assert.False(half.TryBinary64(out _));
        double binaryMean = (0.1 + 0.5) / 2;
        Assert.Equal(binaryMean, FloatResultant.FromExact(StatisticalFunctions.MedianExact(CobolRounding.NearestEven, selected, half),
            CobolRounding.Truncation, single: false));
        Assert.Equal(binaryMean, FloatResultant.FromExact(StatisticalFunctions.MedianWhole(selected, half), CobolRounding.Truncation, single: false));
        CobolExact fixedMean = StatisticalFunctions.MedianExact(CobolRounding.NearestEven, f, half, CobolExact.From(6, 1), CobolExact.From(7, 1));
        Assert.Equal(0, CobolExact.Compare(CobolExact.From(55, 2), fixedMean));
        Assert.False(fixedMean.TryBinary64(out _));
    }

    /// <summary>⛔ A NON-INTEGER POWER OVER A FLOAT ITEM'S CONTENT IS THE BINARY64 POWER IN ITS KIND:
    /// `M ** MAX (F M2)` is `M ** F` when MAX selected F, in the base and in the exponent position, and its value is itself a float
    /// item's content; over fixed-point operands alone it is an engine approximation (shortest decimal, no float-item mark).</summary>
    [Fact]
    public void PowReal_OverAFloatContent_IsTheBinary64PowerInItsKind()
    {
        CobolExact f = CobolExact.FromBinary64(0.1), half = CobolExact.From(5, 1);
        CobolExact asExponent = CobolExact.PowReal(half, f), asBase = CobolExact.PowReal(f, half);
        Assert.True(asExponent.TryBinary64(out double e) && e == System.Math.Pow(0.5, 0.1) && asExponent.IsFloatContent);
        Assert.True(asBase.TryBinary64(out double b) && b == System.Math.Pow(0.1, 0.5) && asBase.IsFloatContent);
        CobolExact fixedOnly = CobolExact.PowReal(CobolExact.From(2, 1), half);
        Assert.True(fixedOnly.TryBinary64(out double a) && a == System.Math.Pow(0.2, 0.5));
        Assert.False(fixedOnly.IsFloatContent);
        Assert.Throws<CobolSizeError>(() => CobolExact.PowReal(CobolExact.From(-5, 1), half));   // §2023:8.8.1.2 rule 6c
    }

    /// <summary>An engine's approximation lands as the binary64 it is, in every mode (its decimal, truncated, would sit one below
    /// 0.001's double); a PROHIBITED landing of an inexact value raises, an exact one does not; a checked landing past the format's range
    /// is the size error; a binary32 receiver rounds once.</summary>
    [Fact]
    public void FromExact_ApproximationsOverflowsProhibitedAndBinary32()
    {
        Assert.Equal(0.001, FloatResultant.FromExact(CobolExact.FromApproximation(0.001), CobolRounding.Truncation, single: false));
        Assert.NotEqual(0.001, FloatResultant.FromExact(CobolExact.From(1, 3), CobolRounding.Truncation, single: false));   // the decimal truncates below it
        Assert.Equal(-0.001, FloatResultant.FromExact(CobolExact.FromApproximation(-0.001), CobolRounding.TowardLesser, single: false));
        Assert.Equal(0.25, FloatResultant.FromExact(CobolExact.From(25, 2), CobolRounding.Prohibited, single: false));       // exactly representable
        Assert.Throws<CobolSizeError>(() => FloatResultant.FromExact(CobolExact.From(1, 1), CobolRounding.Prohibited, single: false));
        // 0.1 into a binary32: truncation lands below it, the nearest above (Python struct)
        Assert.Equal(0.0999999940395355224609375, FloatResultant.FromExact(CobolExact.From(1, 1), CobolRounding.Truncation, single: true));
        Assert.Equal(0.100000001490116119384765625, FloatResultant.FromExact(CobolExact.From(1, 1), CobolRounding.NearestEven, single: true));
        // 10^400 is past the binary64 range: unchecked, the format's overflow result; checked, EC-SIZE-TRUNCATION
        CobolExact huge = CobolExact.Pow(CobolExact.From(10, 0), 400);
        Assert.Equal(double.MaxValue, FloatResultant.FromExact(huge, CobolRounding.Truncation, single: false));
        Assert.Equal(double.PositiveInfinity, FloatResultant.FromExact(huge, CobolRounding.AwayFromZero, single: false));
        Assert.False(FloatResultant.TryFromExact(huge, CobolRounding.Truncation, single: false, underflowIsSizeError: false, out _));
        Assert.Throws<CobolSizeError>(() => FloatResultant.FromExactOrRaise(huge, CobolRounding.Truncation, single: false, underflowIsSizeError: false));
        Assert.Equal(0.0, FloatResultant.FromExact(CobolExact.From(0, 0), CobolRounding.NearestEven, single: false));
    }

    /// <summary>INTEGER, INTEGER-PART and FRACTION-PART of a value past the wide form keep every digit: a negative value
    /// with a fraction floors one below its truncation, and its fraction part keeps the sign.</summary>
    [Fact]
    public void IntegerAndFractionParts_PastTheWideForm_AreExact()
    {
        CobolExact power = CobolExact.Pow(CobolExact.From(7, 0), 100);                       // 7^100, 85 digits
        CobolExact value = CobolExact.Add(CobolExact.Negate(power), CobolExact.From(-5, 1));  // -(7^100 + 0.5)
        Assert.Equal(0, CobolExact.Compare(NumericFunctions.TruncateExact(value), CobolExact.Negate(power)));
        Assert.Equal(0, CobolExact.Compare(NumericFunctions.FloorExact(value), CobolExact.Sub(CobolExact.Negate(power), CobolExact.From(1, 0))));
        Assert.Equal(0, CobolExact.Compare(NumericFunctions.FractionPartExact(CobolRounding.Truncation, value), CobolExact.From(-5, 1)));
        Assert.Equal(0, CobolExact.Compare(NumericFunctions.FloorExact(CobolExact.Negate(power)), CobolExact.Negate(power)));
    }

    /// <summary>A value of the wide form at a scale whose power of ten is past that form is all fraction: its integer part is 0 and its floor 0 or -1. The scales
    /// about 77, the last whose power the form holds, against <see cref="BigInteger"/> division.</summary>
    [Theory]
    [InlineData(75)]
    [InlineData(76)]
    [InlineData(77)]
    [InlineData(78)]
    [InlineData(79)]
    [InlineData(600)]
    [InlineData(6_000)]
    public void IntegerAndFractionParts_OnTheWideForm_AreExact_AtEveryScale(int scale)
    {
        BigInteger most = (BigInteger.One << 256) - 1;
        foreach (BigInteger magnitude in new[] { BigInteger.One, Ten(76), Ten(77) - 1, Ten(77), most })
            foreach (int sign in new[] { 1, -1 })
            {
                CobolWide wide = CobolWide.FromParts(sign < 0, (UInt128)(magnitude >> 128), (UInt128)(magnitude & UInt128.MaxValue));
                CobolExact value = CobolExact.FromWide(wide, scale);
                BigInteger whole = BigInteger.DivRem(sign * magnitude, Ten(scale), out BigInteger rest);
                BigInteger floor = rest.Sign < 0 ? whole - 1 : whole;
                Assert.Equal(0, CobolExact.Compare(CobolExact.From((Int128)whole, 0), NumericFunctions.TruncateExact(value)));
                Assert.Equal(0, CobolExact.Compare(CobolExact.From((Int128)floor, 0), NumericFunctions.FloorExact(value)));
                Assert.Equal(0, CobolExact.Compare(CobolExact.Sub(value, CobolExact.From((Int128)whole, 0)), NumericFunctions.FractionPartExact(CobolRounding.Truncation, value)));
            }
    }
}
