// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>A store into a FLOATING-POINT numeric-edited item rounds its significand by the statement's mode.
/// §2023:14.7.4.3 GR4: "the arithmetic value is rounded to the nearest value that can be
/// represented in the resultant identifier" — for <c>+9.99E+99</c> a three-digit significand — and rules 3, 5, 6, 8 and 9
/// give the other modes; rule 7: PROHIBITED and an inexact value is the size error condition with the resultant
/// unchanged. A MOVE passes TRUNCATION (§2023:14.6.8.4 GR2). §2023:14.7.5 case 3 is tested "after … any applicable
/// rounding", so a carry out of the last digit is renormalized and its exponent re-checked.</summary>
public sealed class CobolEditFloatRoundingTests
{
    private const string Mask = "+9.99E+99";

    [Theory]
    // Nearest-away-from-zero (the bare ROUNDED): the tie goes away from zero (rule 4's last sentence).
    [InlineData(1235, 3, CobolRounding.NearestAwayFromZero, "+1.24E+00")]
    [InlineData(-1235, 3, CobolRounding.NearestAwayFromZero, "-1.24E+00")]
    [InlineData(1234, 3, CobolRounding.NearestAwayFromZero, "+1.23E+00")]
    [InlineData(1236, 3, CobolRounding.NearestAwayFromZero, "+1.24E+00")]
    // Nearest-even and nearest-toward-zero differ only on the tie.
    [InlineData(1225, 3, CobolRounding.NearestEven, "+1.22E+00")]
    [InlineData(1235, 3, CobolRounding.NearestEven, "+1.24E+00")]
    [InlineData(1225, 3, CobolRounding.NearestTowardZero, "+1.22E+00")]
    [InlineData(1226, 3, CobolRounding.NearestTowardZero, "+1.23E+00")]
    // Directed modes (rules 3, 8 and 9) see the SIGN.
    [InlineData(1231, 3, CobolRounding.AwayFromZero, "+1.24E+00")]
    [InlineData(-1231, 3, CobolRounding.AwayFromZero, "-1.24E+00")]
    [InlineData(1231, 3, CobolRounding.TowardGreater, "+1.24E+00")]
    [InlineData(-1239, 3, CobolRounding.TowardGreater, "-1.23E+00")]
    [InlineData(1239, 3, CobolRounding.TowardLesser, "+1.23E+00")]
    [InlineData(-1231, 3, CobolRounding.TowardLesser, "-1.24E+00")]
    // No ROUNDED phrase (rule 2) and a PROHIBITED unchecked landing truncate.
    [InlineData(1239, 3, CobolRounding.Truncation, "+1.23E+00")]
    [InlineData(-1239, 3, CobolRounding.Truncation, "-1.23E+00")]
    // A carry out of the last digit renormalizes: 9.996 -> 10.0 -> 1.00E+01.
    [InlineData(9996, 3, CobolRounding.NearestAwayFromZero, "+1.00E+01")]
    [InlineData(-9996, 3, CobolRounding.NearestAwayFromZero, "-1.00E+01")]
    public void TryFormatFloat_RoundsTheSignificandByTheMode(long unscaled, int scale, CobolRounding mode, string expected)
    {
        Assert.True(CobolEdit.TryFormatFloat(unscaled, scale, Mask, out string image, mode, underflowIsSizeError: true, blankWhenZero: false, commaMode: false, edits: null));
        Assert.Equal(expected, image);
        // The unchecked landing agrees (it differs only in not reporting).
        Assert.Equal(expected, CobolEdit.FormatFloatStore(unscaled, scale, Mask, mode));
    }

    /// <summary>Below the smallest nonzero value of <c>+9.99E+99</c>, 1.00E-99, the mode chooses between zero and that value (§2023:14.7.4.3 GR3
    /// to GR10); a nonzero value it rounds to zero is §2023:14.7.5 case 4, refused exactly when the caller's edition makes it a size error.</summary>
    [Theory]
    [InlineData(6, 1, CobolRounding.NearestAwayFromZero, "+1.00E-99")]     // 0.6 of the smallest: nearer to it
    [InlineData(-6, 1, CobolRounding.NearestAwayFromZero, "-1.00E-99")]
    [InlineData(5, 1, CobolRounding.NearestAwayFromZero, "+1.00E-99")]     // the tie, away from zero
    [InlineData(5, 1, CobolRounding.NearestTowardZero, null)]
    [InlineData(5, 1, CobolRounding.NearestEven, null)]                    // zero is the even one
    [InlineData(4, 1, CobolRounding.NearestAwayFromZero, null)]
    [InlineData(1, 9, CobolRounding.AwayFromZero, "+1.00E-99")]
    [InlineData(1, 9, CobolRounding.TowardGreater, "+1.00E-99")]
    [InlineData(-1, 9, CobolRounding.TowardGreater, null)]
    [InlineData(9, 1, CobolRounding.Truncation, null)]
    public void TryFormatFloat_BelowTheSmallestValueTheModeChooses(int significand, int scale, CobolRounding mode, string? stored)
    {
        var value = new CobolDec(significand, -99 - scale);
        Assert.Equal(stored is not null, CobolEdit.TryFormatFloat(value, Mask, out _, mode, underflowIsSizeError: true, blankWhenZero: false, commaMode: false, edits: null));
        Assert.True(CobolEdit.TryFormatFloat(value, Mask, out string image, mode, underflowIsSizeError: false, blankWhenZero: false, commaMode: false, edits: null));
        Assert.Equal(stored ?? "+0.00E+00", image);
    }

    /// <summary>A MOVE (TRUNCATION) never rounds — the MOVE disposition is the one that was always right.</summary>
    [Fact]
    public void FormatFloatStore_WithTruncation_IsTheMoveStore() =>
        Assert.Equal("+1.23E+00", CobolEdit.FormatFloatStore(1239, 3, Mask, CobolRounding.Truncation));

    /// <summary>Rule 7: PROHIBITED and a value the three-digit significand cannot hold exactly is the size error
    /// condition; an exact value is stored. The unchecked store raises the same rule-7 condition instead of landing
    /// the inexact one truncated (the resultant is unchanged whether or not checking is enabled).</summary>
    [Fact]
    public void Prohibited_IsASizeErrorOnlyWhenInexact()
    {
        Assert.False(CobolEdit.TryFormatFloat(1234, 3, Mask, out _, CobolRounding.Prohibited, underflowIsSizeError: true, blankWhenZero: false, commaMode: false, edits: null));
        Assert.True(CobolEdit.TryFormatFloat(1230, 3, Mask, out string exact, CobolRounding.Prohibited, underflowIsSizeError: true, blankWhenZero: false, commaMode: false, edits: null));
        Assert.Equal("+1.23E+00", exact);
        Assert.True(Assert.Throws<CobolSizeError>(
            () => CobolEdit.FormatFloatStore(1234, 3, Mask, CobolRounding.Prohibited)).IsProhibitedInexact);
        Assert.Equal("+1.23E+00", CobolEdit.FormatFloatStore(1230, 3, Mask, CobolRounding.Prohibited));
        Assert.True(Assert.Throws<CobolSizeError>(   // farther from zero than the picture permits
            () => CobolEdit.FormatFloatStore(1, -100, Mask, CobolRounding.Prohibited)).IsProhibitedInexact);
    }

    /// <summary>The rounding precedes the range test (§2023:14.7.5 case 3, "after … any applicable rounding"): a value
    /// that rounds past the exponent's capacity is a size error and the same value truncated is not.</summary>
    [Fact]
    public void ACarryPastTheExponentCapacity_IsASizeErrorAfterRounding()
    {
        const string OneDigitExponent = "+9.99E+9";
        Assert.False(CobolEdit.TryFormatFloat(9995000000, 0, OneDigitExponent, out _, CobolRounding.NearestAwayFromZero, underflowIsSizeError: true, blankWhenZero: false, commaMode: false, edits: null));
        Assert.True(CobolEdit.TryFormatFloat(9995000000, 0, OneDigitExponent, out string image, CobolRounding.Truncation, underflowIsSizeError: true, blankWhenZero: false, commaMode: false, edits: null));
        Assert.Equal("+9.99E+9", image);
    }

    /// <summary>The same rounding for the other two sender carriers (a standard-decimal intermediate and a
    /// binary64) — one kernel behind the three entries.</summary>
    [Fact]
    public void TheDecAndDoubleSendersRoundLikeTheScaledOne()
    {
        Assert.True(CobolEdit.TryFormatFloat(new CobolDec(1235, -3), Mask, out string d, CobolRounding.NearestAwayFromZero, underflowIsSizeError: true, blankWhenZero: false, commaMode: false, edits: null));
        Assert.Equal("+1.24E+00", d);
        Assert.True(CobolEdit.TryFormatFloat(1.235, Mask, out string r, CobolRounding.NearestAwayFromZero, underflowIsSizeError: true, blankWhenZero: false, commaMode: false, edits: null));
        Assert.Equal("+1.24E+00", r);
    }

    /// <summary>An infinity is farther from zero than the picture permits, through every carrier of a floating-point sender (kb/Work PB8250).
    /// §2023:14.9.25.4 GR6d 4 a: a MOVE of it is EC-DATA-OVERFLOW and the content is undefined, the saturated image with the value's sign here
    /// (docs/conformance D-FLOAT-EDITED-RECEIVER). §2023:14.7.5 case 3: an arithmetic store of it is the size error condition, never an
    /// exception from the conversion.</summary>
    [Theory]
    [InlineData(double.PositiveInfinity, "+9.99E+99")]
    [InlineData(double.NegativeInfinity, "-9.99E+99")]
    public void AnInfinity_IsFartherFromZeroThanThePicturePermits(double infinity, string saturated)
    {
        Assert.Equal(saturated, CobolEdit.FormatFloatStore(infinity, Mask, CobolRounding.Truncation));
        Assert.Equal(saturated, CobolEdit.FormatFloatStore(CobolDec.FromNativeApproximation(infinity), Mask, CobolRounding.Truncation));
        Assert.Equal(saturated, CobolEdit.FormatFloatStoreExact(CobolExact.FromStandardFloat(infinity), Mask, CobolRounding.Truncation, blankWhenZero: false, commaMode: false, edits: null));
        Assert.False(CobolEdit.TryFormatFloat(infinity, Mask, out _, CobolRounding.Truncation, underflowIsSizeError: false, blankWhenZero: false, commaMode: false, edits: null));
        Assert.False(CobolEdit.TryFormatFloat(CobolDec.FromNativeApproximation(infinity), Mask, out _, CobolRounding.Truncation, underflowIsSizeError: false, blankWhenZero: false, commaMode: false, edits: null));
        Assert.False(CobolEdit.TryFormatFloatExact(CobolExact.FromStandardFloat(infinity), Mask, out _, CobolRounding.Truncation, underflowIsSizeError: false, blankWhenZero: false, commaMode: false, edits: null));
    }

    /// <summary>The largest exponent a picture can state has four digits (§2023:13.18.40.4 GR13 b), and an infinity is past it too.</summary>
    [Fact]
    public void AnInfinity_IsPastTheLargestExponentAPictureHas() =>
        Assert.Equal("-9.99E+9999", CobolEdit.FormatFloatStore(double.NegativeInfinity, "+9.99E+9999", CobolRounding.Truncation));

    /// <summary>A NaN has no digits: the zero image, blank under BLANK WHEN ZERO (docs/conformance D-FLOAT-EDITED-RECEIVER).</summary>
    [Fact]
    public void ANaN_IsTheZeroImage()
    {
        Assert.Equal("+0.00E+00", CobolEdit.FormatFloatStore(double.NaN, Mask, CobolRounding.Truncation));
        Assert.Equal("+0.00E+00", CobolEdit.FormatFloatStoreExact(CobolExact.FromStandardFloat(double.NaN), Mask, CobolRounding.Truncation, blankWhenZero: false, commaMode: false, edits: null));
        Assert.Equal(new string(' ', 9), CobolEdit.FormatFloatStore(double.NaN, Mask, CobolRounding.Truncation, blankWhenZero: true));
    }
}
