// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The one layout of a signed zoned image (kb/Work PB6556). With SEPARATE CHARACTER the sign is "the leading (or, respectively,
/// trailing) character position" and "this character position is not a digit position" (§2023:13.18.52.4 GR6a), '+' or '-'
/// (GR6b); without it the sign is "associated with the leading (or, respectively, trailing) digit position" (GR5a), an
/// over-punch whose characters are ZonedSign's; with no SIGN clause the implementor places it (GR4: here the trailing
/// over-punch). The binary minus is this runtime's leading '-' present only when negative. The writer and every reader ask this layout.
/// </summary>
public sealed class ZonedLayoutTests
{
    [Theory]
    [InlineData(NumericSign.LeadingSeparate, true, true, false, 1, 1)]
    [InlineData(NumericSign.TrailingSeparate, false, true, false, 1, 1)]
    [InlineData(NumericSign.LeadingOverpunch, true, false, true, 0, 0)]
    [InlineData(NumericSign.TrailingOverpunch, false, false, true, 0, 0)]
    [InlineData(NumericSign.BinaryMinus, true, false, false, 1, 0)]
    public void TheLayout_PlacesAndSizesTheSign(NumericSign kind, bool leading, bool separate, bool overpunch, int extraNegative, int extraPositive)
    {
        var layout = new ZonedLayout(kind);
        Assert.Equal(leading, layout.Leading);
        Assert.Equal(separate, layout.AlwaysSeparate);
        Assert.Equal(overpunch, layout.Overpunch);
        Assert.Equal(extraNegative, layout.ExtraWidth(negative: true));
        Assert.Equal(extraPositive, layout.ExtraWidth(negative: false));
        Assert.Equal(leading ? 0 : 4, layout.SignIndex(5));
    }

    [Theory]
    [InlineData(NumericSign.LeadingSeparate, "-0123", true, 0, -1)]
    [InlineData(NumericSign.LeadingSeparate, "+0123", false, 0, -1)]
    [InlineData(NumericSign.LeadingSeparate, "50123", false, 0, -1)]   // a separate sign's position is a sign position whatever it holds
    [InlineData(NumericSign.TrailingSeparate, "0123-", true, 4, -1)]
    [InlineData(NumericSign.BinaryMinus, "-123", true, 0, -1)]
    [InlineData(NumericSign.BinaryMinus, "0123", false, -1, -1)]      // present only when negative
    [InlineData(NumericSign.TrailingOverpunch, "012L", true, 3, 3)]    // IBM convention: 'L' is a negative 3
    [InlineData(NumericSign.TrailingOverpunch, "012C", false, 3, 3)]   // and 'C' a positive 3
    [InlineData(NumericSign.LeadingOverpunch, "J123", true, 0, 1)]
    [InlineData(NumericSign.TrailingOverpunch, "0123", false, -1, -1)] // a plain digit is in neither IBM table: no sign carried
    [InlineData(NumericSign.TrailingSeparate, "", false, -1, -1)]
    public void Read_FindsTheSignWhereTheLayoutPutsIt(NumericSign kind, string image, bool negative, int index, int digit)
    {
        var read = new ZonedLayout(kind).Read(image, SignEncoding.Ibm);
        Assert.Equal(new ZonedLayout.SignRead(negative, index, digit), read);
    }
}
