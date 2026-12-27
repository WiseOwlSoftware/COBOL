// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>The alphanumeric or national VALUE of a numeric-edited item, checked against the PICTURE from COBOL-2023 on (§2023:E.2 items 27 and 29;
/// D-EDITED-VALUE-FORM): a literal that no editing into the picture yields draws the warning COBOL9821 and nothing else changes.</summary>
public class EditedValueFormTests
{
    private const string Code = "COBOL9821";

    /// <summary>A literal that is no result of the editing the PICTURE describes (§2023:13.18.40.5).</summary>
    [Theory]
    [InlineData("zz9.99", "12")]          // no decimal point, no digit in the position of the 9
    [InlineData("zz9.99", "012.00")]      // the leading zero is suppressed
    [InlineData("zz9.99", "  1.5 ")]
    [InlineData("zz9.99", "abc")]
    [InlineData("+zz9", "  12")]          // the sign is always printed
    [InlineData("--9", "- 2")]            // a floating sign stands beside the digit
    [InlineData("zz9cr", " 12db")]
    [InlineData("$zz9", "  12")]
    [InlineData("***9", "  12")]
    [InlineData("z,zz9", "1234")]
    [InlineData("99/99/99", "123199")]
    [InlineData("9.9e+99", "1.5")]
    public void ALiteralThatNoEditingYields_IsWarnedOf(string picture, string value)
        => Assert.Equal(1, Warnings($"01 v pic {picture} value \"{value}\"."));

    /// <summary>A literal that the editing yields for some value.</summary>
    [Theory]
    [InlineData("zz9.99", " 12.00")]
    [InlineData("zz9.99", "  0.00")]
    [InlineData("-zz9", "- 12")]
    [InlineData("+zz9", "+ 12")]
    [InlineData("--9", "-12")]
    [InlineData("zz9cr", " 12")]
    [InlineData("$$$9.99", "  $1.00")]
    [InlineData("***9", "**12")]
    [InlineData("z,zz9", "   12")]
    [InlineData("99b99", "12 34")]
    [InlineData("9.9e+99", "1.5E+03")]
    public void APossibleEditedForm_IsNot(string picture, string value)
        => Assert.Equal(0, Warnings($"01 v pic {picture} value \"{value}\"."));

    /// <summary>Each format that initializes: a data item, a national one, an item of a type, a table, a report entry and a screen entry.</summary>
    [Theory]
    [InlineData("01 v pic zz9 usage national value n\"12\".", 1)]
    [InlineData("01 v pic zz9 usage national value n\" 12\".", 0)]
    [InlineData("01 t.\n  05 v pic zz9 occurs 3 values \"1\" \"  2\" from (1) to (3).", 1)]
    [InlineData("report section.\nrd r.\n01 d type detail line plus 1.\n  05 column 1 pic zz9 value \"1\".", 1)]
    [InlineData("report section.\nrd r.\n01 d type detail line plus 1.\n  05 column 1 pic zz9 value \"  1\".", 0)]
    [InlineData("screen section.\n01 s.\n  05 line 1 column 1 pic zz9 value \"1\".", 1)]
    public void EveryFormatThatInitializes_IsChecked(string entries, int expected) => Assert.Equal(expected, Warnings(entries));

    /// <summary>What is no attempt at an edited form, or initializes nothing.</summary>
    [Theory]
    [InlineData("01 v pic zz9.99 value spaces.")]
    [InlineData("01 v pic zz9.99 value \"  \".")]
    [InlineData("01 v pic zz9.99 value zero.")]
    [InlineData("01 v pic zz9.99 value quote.")]
    [InlineData("01 v pic zz9.99 value all \"1\".")]
    [InlineData("01 v pic zz9.99 value 12.")]
    [InlineData("01 v pic zz9.99 blank when zero value \"  0.00\".")]
    [InlineData("01 v pic zz9.\n  88 a value \"1\".\n  88 b value \"x\" thru \"y\" false \"bad\".")]
    [InlineData("01 v pic xx/xx value \"abcd\".")]
    public void OtherOperands_AreNot(string entries) => Assert.Equal(0, Warnings(entries));

    /// <summary>The check begins with COBOL-2023.</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2002)]
    [InlineData(2014)]
    public void AnEarlierEdition_IsSilent(int edition) => Assert.Equal(0, Warnings("01 v pic zz9.99 value \"12\".", edition));

    /// <summary>With DECIMAL-POINT IS COMMA the comma is the decimal point of the edited form.</summary>
    [Theory]
    [InlineData(" 12,00", 0)]
    [InlineData(" 12.00", 1)]
    public void TheDecimalPoint_IsTheProgramsOwn(string value, int expected)
        => Assert.Equal(expected, Warnings($"01 v pic zz9,99 value \"{value}\".", 2023, "environment division.\nconfiguration section.\nspecial-names.\n    decimal-point is comma.\n"));

    private static int Warnings(string entries, int edition = 2023, string environment = "")
    {
        string sections = entries.StartsWith("01", StringComparison.Ordinal) ? "working-storage section.\n" + entries : entries;
        string file = entries.StartsWith("report", StringComparison.Ordinal) ? "file section.\nfd f report is r.\n" : "";
        if (file.Length > 0) environment += "environment division.\ninput-output section.\nfile-control.\n    select f assign to \"f\".\n";
        var result = EditionHarness.CompileFull($"identification division.\nprogram-id. edform.\n{environment}data division.\n{file}{sections}\nprocedure division.\np-main.\n    stop run.\n", edition);
        Assert.True(result.Ok, string.Join('\n', result.Errors));
        return result.Warnings.Count(w => w.ToString().Contains(Code, StringComparison.Ordinal));
    }
}
