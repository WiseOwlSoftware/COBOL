// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Values.Numeric;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>The edited-mask (digits, scale) geometry — ISO §2023:13.18.40.3's P scaling against EVERY kind of
/// digit position, not only the literal 9/Z/* (`PIC $$$$PP` has no 9/Z/* at all, so its
/// rightmost P run classified as LEADING and the scale came out +2 where the value is a multiple of 10^2,
/// scale −2 — mis-shaping both the §2023:14.7.7 composite of operands and the §2023:13.18.63.3 VALUE window).
/// <see cref="EditMask.Scale"/>/<see cref="EditMask.Capacity"/> are the ONE canonical geometry
/// (PicInfo.StoredShape consumes them), so these facts are its drift pin.</summary>
public class CobolEditMaskGeometryTests
{
    [Theory]
    // trailing P anchored on 9/Z/* (the NC124A shape) — a multiple of 10^P, scale −P
    [InlineData("ZZZPP", -2)]
    [InlineData("99PP", -2)]
    // trailing P anchored on a FLOATING string's digit positions (no 9/Z/* at all)
    [InlineData("$$$$PP", -2)]
    [InlineData("++++PP", -2)]
    // trailing P with a trailing FIXED sign after it — the fixed insertion is NOT a digit position and
    // must not un-trail the P run
    [InlineData("99PPCR", -2)]
    // leading P — every digit position fractional: scale = P + digit positions (floating members count)
    [InlineData("PPP99", 5)]
    [InlineData("PPP$$$$", 6)]
    // the point forms
    // The place of a P, V or '.' beside symbols that are no digit positions (a fixed sign, an insertion symbol).
    [InlineData("+PZZ", 3)]
    [InlineData("VPZZ", 3)]
    [InlineData("PBZ/Z", 3)]
    [InlineData("ZZPPV", -2)]
    [InlineData("+$ZZPP", -2)]
    [InlineData("$VB$", 1)]
    [InlineData("--V/-B-", 2)]
    [InlineData("ZZ9.99", 2)]
    [InlineData("Z9.9(29)", 29)]
    [InlineData("9(5)", 0)]
    public void MaskScale_ShapesThePDecimalGeometry(string picture, int expected) =>
        Assert.Equal(expected, new EditMask(Expand(picture), null).Scale);

    [Theory]
    // Capacity = digit positions (9/Z/* + floating members less the one symbol position); P holds none.
    [InlineData("$$$$PP", 3)]
    [InlineData("PPP$$$$", 3)]
    [InlineData("ZZZPP", 3)]
    [InlineData("ZZ9.99", 5)]
    public void MaskCapacity_CountsDigitPositionsOnly(string picture, int expectedCapacity) =>
        Assert.Equal(expectedCapacity, new EditMask(Expand(picture), null).Capacity);

    /// <summary>THE DECIMAL POINT POSITION ENDS THE EDITING STRING. ISO §2023:13.18.40.5 GR6 a) and GR7 a) stop the floating
    /// symbol and the suppression at "the decimal point position", and GR6 b) and GR7 b) read a nonzero value as if the
    /// string "were defined only to the left of" it; §2023:13.18.40.4 GR14 (P) puts the point left of leading P. The value
    /// is given unscaled at the mask's own scale, and the image read back gives it again.</summary>
    [Theory]
    [InlineData("PZZ", 4, "04")]              // no position is left of the point: nothing is suppressed
    [InlineData("PZZ", 0, "  ")]              // zero: every position (GR7 b)
    [InlineData("P**", 4, "04")]
    [InlineData("+PZZ", -4, "-04")]
    [InlineData("PPZBZ", 4, "0 4")]
    [InlineData("ZZPP", 5, " 5")]             // the point is right of the P: suppression as in ZZ
    [InlineData("$VB$", 4, "$ 4")]            // the symbol stands before the point, not on the B after it
    [InlineData("--V/-", -4, " -/4")]
    [InlineData("$$VB9", 4, " $ 4")]
    [InlineData("$$,VB9", 4, "  $ 4")]        // the comma left of the point is part of the string
    [InlineData("$$.B9", 4, " $. 4")]
    public void Format_TheDecimalPointEndsTheString(string picture, long unscaled, string expected)
    {
        Assert.Equal(expected, CobolEdit.Format(unscaled, new EditMask(picture, null).Scale, new EditMask(picture, null)));
        Assert.Equal((Int128)unscaled, CobolEdit.DeEdit(expected, new EditMask(picture, null)));
    }

    /// <summary>The same place for the strings whose landed text is their own: a floating extended editing sign control
    /// symbol, a PICTURE EDITING literal of a space right of the point, and a currency string of three characters
    /// (§2023:13.18.40.5 GR6; §2023:13.18.40.4 GR14 'cs').</summary>
    [Fact]
    public void Format_TheDecimalPointEndsTheString_ForEditingAndCurrencyStrings()
    {
        CobolEdit.EditRule[] sign = [new('L', "-", "+", SimpleInsertion: false, Floating: true)];
        Assert.Equal("- 4", CobolEdit.Format(-4, 1, new EditMask("LVBL", sign)));
        Assert.Equal((Int128)(-4), CobolEdit.DeEdit("- 4", new EditMask("LVBL", sign)));
        CobolEdit.EditRule[] gap = [new('T', " ", " ", SimpleInsertion: true, Floating: false)];
        Assert.Equal("$ 4", CobolEdit.Format(4, 1, new EditMask("$VT$", gap)));
        Assert.Equal(" EUR 4", CobolEdit.Format(4, 1, new EditMask("$$VB$", null, currencyString: "EUR")));
        Assert.Equal((Int128)4, CobolEdit.DeEdit(" EUR 4", new EditMask("$$VB$", null, currencyString: "EUR")));
    }

    private static string Expand(string picture)
    {
        var sb = new System.Text.StringBuilder();
        for (int i = 0; i < picture.Length; i++)
        {
            if (i + 1 < picture.Length && picture[i + 1] == '(')
            {
                int close = picture.IndexOf(')', i);
                int n = int.Parse(picture[(i + 2)..close]);
                sb.Append(picture[i], n);
                i = close;
            }
            else sb.Append(picture[i]);
        }
        return sb.ToString();
    }
}
