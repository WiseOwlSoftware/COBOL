// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Values;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The EDGES of the two review-finding fixes that <see cref="FixedFormRecordTests"/> and
/// <see cref="WideTransferKernelTests"/> do not reach: a layout with
/// fixed material before the first and after the last dynamic member and a multi-character unit; the sticky-only tail of
/// a product (round digit zero, a nonzero digit further down) in every mode and sign; negative quotients and ties; and
/// the three ways a quotient or a product leaves the carrier. Every expected value is exact decimal arithmetic.
/// </summary>
public sealed class FixedFormAndWideTransferEdgeTests
{
    private static Int128 Big(string digits) => Int128.Parse(digits);

    [Fact]
    public void AMemberWithFixedMaterialOnBothSides_AndAMultiCharacterUnit_IsPaddedByItsUnitWidth()
    {
        // K · member (maximum 3 units of 2 characters) · XYZ: fixed run "KXYZ" (4), the component at fixed offset 1.
        var layout = new CobolContiguousLayout(4, [1], [2], [3L]);
        var extents = layout.ExtentsOf(new CobolVarGroup("KXYZ", ["abcd"]));       // two units written
        string image = "K" + "abcd" + "XYZ";
        string form = layout.ToFixedForm(image, extents);
        Assert.Equal("K" + "abcd" + "  " + "XYZ", form);                            // one more unit (2 characters) of padding
        Assert.Equal(4 + 3 * 2, form.Length);
        var read = layout.Decompose(form, null, fixedForm: true);
        Assert.Equal("abcd", read.Dyn(0));
        Assert.Equal("KXYZ", read.Fixed);
    }

    [Theory]
    [InlineData(CobolRounding.Truncation, 0)]
    [InlineData(CobolRounding.NearestAwayFromZero, 0)]
    [InlineData(CobolRounding.NearestEven, 0)]
    [InlineData(CobolRounding.AwayFromZero, 1)]
    [InlineData(CobolRounding.TowardGreater, 1)]
    [InlineData(CobolRounding.TowardLesser, 0)]
    public void AStickyOnlyTail_RoundsByItsSign_Positive(CobolRounding mode, int expected) =>
        // 1e-30 × 1e-30 = 1e-60 into scale 0: round digit 0, a nonzero digit far below.
        Assert.Equal(expected, (int)CobolDec.MulAtScale(1, 30, 1, 30, 0, mode, true));

    [Theory]
    [InlineData(CobolRounding.Truncation, 0)]
    [InlineData(CobolRounding.NearestEven, 0)]
    [InlineData(CobolRounding.AwayFromZero, -1)]
    [InlineData(CobolRounding.TowardGreater, 0)]
    [InlineData(CobolRounding.TowardLesser, -1)]
    public void AStickyOnlyTail_RoundsByItsSign_Negative(CobolRounding mode, int expected) =>
        Assert.Equal(expected, (int)CobolDec.MulAtScale(-1, 30, 1, 30, 0, mode, true));

    [Fact]
    public void AProductPastTheCarrier_AtAFinerScale_IsTheSizeError_Checked_AndTheLowOrderDigits_Unchecked()
    {
        Int128 g = Big("99999999999999999999");            // g × g × 100 is a 42-digit value
        var ex = Assert.Throws<CobolSizeError>(() => CobolDec.MulAtScale(g, 0, g, 0, 2, CobolRounding.Truncation, true));
        Assert.Equal("EC-SIZE-TRUNCATION", ex.EcName);
        Assert.Equal(Big("99999999999999980000000000000000000100"),
            CobolDec.MulAtScale(g, 0, g, 0, 2, CobolRounding.Truncation, false));
    }

    // −A / 4 with A = 12345678901234567890123456789012345678: −3086419725308641972530864197253086419.5, an exact tie.
    private static readonly Int128 A38 = Big("12345678901234567890123456789012345678");
    private static readonly Int128 Four = Big("4000000000000000000000000000000");

    [Theory]
    [InlineData(CobolRounding.Truncation, "-3086419725308641972530864197253086419")]
    [InlineData(CobolRounding.NearestEven, "-3086419725308641972530864197253086420")]
    [InlineData(CobolRounding.NearestTowardZero, "-3086419725308641972530864197253086419")]
    [InlineData(CobolRounding.NearestAwayFromZero, "-3086419725308641972530864197253086420")]
    [InlineData(CobolRounding.TowardGreater, "-3086419725308641972530864197253086419")]
    [InlineData(CobolRounding.TowardLesser, "-3086419725308641972530864197253086420")]
    public void ANegativeQuotientTie_RoundsByItsSign(CobolRounding mode, string expected) =>
        Assert.Equal(Big(expected), CobolNum.Divide(-A38, 0, Four, 30, 0, mode));

    [Fact]
    public void ANegativeDivisor_FlipsTheSign_AndAnExactQuotientHasNoRemainder()
    {
        Assert.Equal(-A38, CobolNum.Divide(A38, 0, -Big("1000000000000000000000000000000"), 30, 0, CobolRounding.Prohibited));
        Assert.True(Assert.Throws<CobolSizeError>(() => CobolNum.Divide(A38, 0, Four, 30, 0, CobolRounding.Prohibited)).IsProhibitedInexact);
        // An alignment past 10^38 is exact too: 1 / 10^30 at scale 62 is 10^32.
        Assert.Equal(Big("100000000000000000000000000000000"), CobolNum.Divide(1, 0, Big("1000000000000000000000000000000"), 0, 62, CobolRounding.Prohibited));
    }

    /// <summary>A quotient past the carrier lands as every value does (§2023:14.7.5 case 3; docs/conformance DOC-A.1-70): EC-SIZE-TRUNCATION checked; unchecked the low-order 38
    /// digits, or the low-order bits of a native binary container.</summary>
    [Fact]
    public void AQuotientPastTheCarrier_LandsAsEveryValueDoes()
    {
        Assert.Equal("EC-SIZE-TRUNCATION", Assert.Throws<CobolSizeError>(() => CobolNum.Divide(Int128.MaxValue, 0, 1, 0, 38, CobolRounding.Truncation)).EcName);
        Assert.Equal(0, CobolNum.Divide(Int128.MaxValue, 0, 1, 0, 38, CobolRounding.Truncation, checkedTransfer: false));
        // 1.2e38 × 10 / 5 = 2.4e38: below 2^128 but past Int128.MaxValue.
        Int128 a = Big("120000000000000000000000000000000000000");
        Assert.Equal("EC-SIZE-TRUNCATION", Assert.Throws<CobolSizeError>(() => CobolNum.Divide(a, 0, 5, 0, 1, CobolRounding.Truncation)).EcName);
        Assert.Equal(Big("40000000000000000000000000000000000000"), CobolNum.Divide(a, 0, 5, 0, 1, CobolRounding.Truncation, checkedTransfer: false));
        Assert.Equal(-Big("40000000000000000000000000000000000000"), CobolNum.Divide(a, 0, -5, 0, 1, CobolRounding.Truncation, checkedTransfer: false));
        // 2.4e38 - 2^128 = -100282366920938463463374607431768211456, the two's-complement content of a signed 16-byte container.
        Assert.Equal(Big("-100282366920938463463374607431768211456"), CobolNum.Divide(a, 0, 5, 0, 1, CobolRounding.Truncation, checkedTransfer: false, lowOrderBits: 128));
        // Int128.MinValue has no signed magnitude: ÷ -1 is 2^127, ÷ -3 truncates to 56713727820156410577229101238628035242.
        Assert.Equal("EC-SIZE-TRUNCATION", Assert.Throws<CobolSizeError>(() => CobolNum.Divide(Int128.MinValue, 0, -1, 0, 0, CobolRounding.Truncation)).EcName);
        Assert.Equal(Big("56713727820156410577229101238628035242"), CobolNum.Divide(Int128.MinValue, 0, -3, 0, 0, CobolRounding.Truncation));
        Assert.Equal(1, CobolNum.Divide(Int128.MinValue, 0, Int128.MinValue, 0, 0, CobolRounding.Truncation));
    }
}
