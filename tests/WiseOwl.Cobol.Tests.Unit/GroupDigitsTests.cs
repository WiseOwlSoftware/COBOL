// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Values.Numeric;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The characters a numeric value with no stated representation sends to a group (docs/CONFORMANCE.md D-B4): its digits, in order, without the sign or the decimal separator, and the digits of a
/// floating-point text's SIGNIFICAND (never its exponent). The rule is the owner's determination for the literal
/// and extended to a numeric function's value (§2023:15.2 4)-5, §2023:15.4.1); expected values come from that rule.
/// </summary>
public sealed class GroupDigitsTests
{
    [Theory]
    [InlineData("456", "456")]            // a bare digit run is its own image
    [InlineData("-456", "456")]           // the sign is no digit (§2023:14.9.25.4 GR6a)
    [InlineData("+456", "456")]
    [InlineData("-4.56", "456")]          // the decimal point is no digit
    [InlineData("-4,56", "456")]          // nor the comma of DECIMAL-POINT IS COMMA (§2023:12.3.7.4 GR14a)
    [InlineData("-0.05", "005")]          // leading zeros are digits
    [InlineData("0.00", "000")]
    [InlineData("1.5E+3", "15")]          // a floating-point text sends its significand
    [InlineData("-1.4142135623730951E+00", "14142135623730951")]
    [InlineData("1E-05", "1")]
    [InlineData("", "")]
    [InlineData("NaN", "")]               // no digits, nothing to send
    public void SendsTheDigitsOfTheSignificandOnly(string text, string expected) =>
        Assert.Equal(expected, NumericText.GroupDigits(text));

    /// <summary>The digits of a returned value, through the same text image a DISPLAY of it shows.</summary>
    [Theory]
    [InlineData(-15, 0, "15")]
    [InlineData(-15, 1, "15")]            // -1.5
    [InlineData(-5, 2, "005")]            // -0.05
    [InlineData(325, 2, "325")]           // 3.25
    public void AFunctionValueSendsTheDigitsOfItsText(long unscaled, int scale, string expected) =>
        Assert.Equal(expected, NumericText.GroupDigits(NumericText.FormatFunctionText(unscaled, scale)));

    /// <summary>The characters of a literal or a function's value at its own length, which an ANY LENGTH formal takes (§2023:14.2.3 GR9; docs/CONFORMANCE.md DOC-A.1-92): a negative value is a
    /// signed DISPLAY item, whose last digit carries the sign (§2023:13.18.52.4 GR4), and every other one its digits.</summary>
    [Theory]
    [InlineData("0012", SignEncoding.Ibm, "0012")]
    [InlineData("+45", SignEncoding.Ibm, "45")]
    [InlineData("-45", SignEncoding.Ibm, "4N")]
    [InlineData("-10", SignEncoding.Ibm, "1}")]
    [InlineData("-7", SignEncoding.Ascii, "w")]
    [InlineData("-0", SignEncoding.Ibm, "{")]   // the value zero is positive
    public void ANegativeValueKeepsItsSignOnItsLastDigit(string text, SignEncoding encoding, string expected) =>
        Assert.Equal(expected, NumericText.SignedDigits(text, encoding));
}
