// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ <b>THE EDITION GATE FIRST AND ALONE</b> (kb/Work PB7384, PB7430). A data construct the targeted edition lacks is not
/// that edition's language: COBOL-85's PICTURE symbols (§1985:VI.5.9.3 SR2) have no N, 1 or E, its USAGE clause
/// (§1985:VI.5.14.2) is <c>BINARY | COMPUTATIONAL | COMP | DISPLAY | INDEX | PACKED-DECIMAL</c> and nothing else, and its
/// data description entry has no ANY LENGTH, SAME AS, TYPE, ALIGNED, PROPERTY or constant entry. So the one fault of each
/// entry below is its construct's introduction gate (COBOL0900), and no rule of the edition that introduced the construct
/// (§2023:13.16.3 SR8/SR10/SR12/SR14, §2023:13.18.60.3, §2023:13.18.63.3, the clause's own syntax rules) is asked beside it,
/// nor any rule that would read the category or size such a description gives its item at a later edition.
/// <para>Each row is written so that at the construct's own edition it breaks a rule of that edition: the absence of every
/// other diagnostic below the edition is what is measured, and <see cref="TheSameEntry_BreaksItsOwnEditionsRule_AtThatEdition"/>
/// shows the rule is still asked where the construct exists.</para>
/// </summary>
public sealed class EditionGateAloneTests
{
    private static string Program(string entries, string statements = "") => $"""
               IDENTIFICATION DIVISION.
               PROGRAM-ID. PB7430G.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
        {Indent(entries)}
               PROCEDURE DIVISION.
               MAIN.
        {Indent(statements)}
                   STOP RUN.
        """;

    private static string Indent(string lines) =>
        string.Join("\n", lines.Split('|', StringSplitOptions.RemoveEmptyEntries).Select(l => "       " + l));

    [Theory]
    // the floating-point numeric-edited PICTURE (pic-external-float-2002): its shape rules, its usage rule, its VALUE rule
    [InlineData(85, "01 W PIC +9.99E99.")]
    [InlineData(85, "01 W PIC +9X9E+99.")]
    [InlineData(85, "01 W PIC +9.99E+99 USAGE COMP.")]
    [InlineData(85, "01 W PIC +9.99E+99 VALUE 1.5.")]
    // national and boolean data: the VALUE, BLANK WHEN ZERO, SIGN and level-88 rules written against their categories,
    // and the uses of such an item
    [InlineData(85, "01 W PIC N(4) VALUE \"AB\".")]
    [InlineData(85, "01 W PIC N(4) BLANK WHEN ZERO.")]
    [InlineData(85, "01 W PIC 9(4) USAGE NATIONAL VALUE \"A\".")]
    [InlineData(85, "01 W PIC NNBNN VALUE 5.")]
    [InlineData(85, "01 W PIC 1(4) VALUE 5.")]
    [InlineData(85, "01 W PIC 1(4) SIGN LEADING SEPARATE.")]
    [InlineData(85, "01 W PIC 1(4).|   88 W-ON VALUE \"Y\".")]
    [InlineData(85, "01 W PIC 1(4).|01 N PIC 9(4).", "    MOVE N TO W.|    MOVE W TO N.|    ADD W TO N.")]
    // the picture-less 2002 usages: §2023:13.16.3 SR8 (written and inherited), SR10, the clause-subject and VALUE rules
    [InlineData(85, "01 W PIC 9(4) USAGE BINARY-LONG.")]
    [InlineData(85, "01 W PIC 9(4) USAGE FLOAT-LONG.")]
    [InlineData(85, "01 W PIC 9(4) USAGE POINTER.")]
    [InlineData(85, "01 W PIC 9(4) USAGE PROGRAM-POINTER.")]
    [InlineData(85, "01 W PIC 9(4) USAGE OBJECT REFERENCE.")]
    [InlineData(85, "01 W USAGE POINTER VALUE 5.")]
    [InlineData(85, "01 W USAGE FLOAT-LONG VALUE \"A\".")]
    [InlineData(85, "01 W USAGE BINARY-CHAR JUSTIFIED.")]
    [InlineData(85, "01 W USAGE BINARY-LONG SIGN LEADING.")]
    [InlineData(85, "01 W USAGE BINARY-CHAR UNSIGNED VALUE -1.")]
    [InlineData(85, "01 G USAGE BINARY-SHORT.|   05 W PIC 9(4).")]
    [InlineData(85, "01 G USAGE POINTER.|   05 W PIC 9(4).")]
    [InlineData(85, "01 W USAGE POINTER.|01 N PIC 9(4).", "    MOVE N TO W.|    ADD 1 TO W.")]
    // the 2002 data-description clauses: each clause's own rules
    [InlineData(85, "01 A PIC X(4).|01 B SAME AS A PIC X(4).")]
    [InlineData(85, "01 T TYPEDEF PIC 9(3).|01 W TYPE T PIC 9(3).")]
    [InlineData(85, "01 T TYPEDEF PIC 9(3).|01 W TYPE T VALUE \"A\".")]
    [InlineData(85, "01 W PIC X(4) ALIGNED.")]
    [InlineData(85, "01 W PIC X(4) PROPERTY.")]
    [InlineData(85, "01 W PIC 9 DYNAMIC LENGTH.")]
    // a 2014 usage and a 2014 clause at COBOL-2002, and a 2023 VALUE form at COBOL-2002
    [InlineData(2002, "01 W PIC 9(4) USAGE FLOAT-BINARY-32.")]
    [InlineData(2002, "01 W PIC 9(4) USAGE FUNCTION-POINTER.")]
    [InlineData(2002, "01 W PIC 9 DYNAMIC LENGTH.")]
    [InlineData(2002, "01 W PIC +9.99E+99 VALUE 1.5.")]
    public void ADataConstructTheEditionLacks_DrawsItsGateAlone(int edition, string entries, string statements = "")
    {
        var diags = EditionHarness.GetDiagnostics(Program(entries, statements), edition);
        Assert.NotEmpty(diags);
        Assert.All(diags, d => Assert.Contains("COBOL0900", d));
    }

    /// <summary>A constant entry at COBOL-85 is its gate's alone; the 25-digit literal it names is a second construct the
    /// edition lacks, refused by its own capacity rule (COBOL0802), and the constant entry's operand rule (§2023:13.10.3,
    /// COBOL1547) does not report the same literal again.</summary>
    [Fact]
    public void AConstantEntryAt85_IsItsGate_AndItsLiteralsCapacityRule()
    {
        var diags = EditionHarness.GetDiagnostics(Program("01 K CONSTANT AS|    1234567890123456789012345."), 85);
        Assert.Equal(2, diags.Count);
        Assert.Single(diags, d => d.Contains("COBOL0900"));
        Assert.Single(diags, d => d.Contains("COBOL0802"));
    }

    /// <summary>The same entries, at an edition that has the construct, break that edition's rule — the stand-down is the
    /// gate's, never the rule's.</summary>
    [Theory]
    [InlineData(2002, "01 W PIC 9(4) USAGE BINARY-LONG.", "COBOL0870")]
    [InlineData(2002, "01 W PIC 9(4) USAGE FLOAT-LONG.", "COBOL1521")]
    [InlineData(2002, "01 W PIC 9(4) USAGE POINTER.", "COBOL0881")]
    [InlineData(2002, "01 W USAGE POINTER VALUE 5.", "COBOL2168")]
    [InlineData(2002, "01 W PIC N(4) VALUE \"AB\".", "COBOL0898")]
    [InlineData(2002, "01 W PIC +9.99E99.", "COBOL1658")]
    [InlineData(2002, "01 W USAGE BINARY-CHAR JUSTIFIED.", "COBOL2405")]
    [InlineData(2002, "01 A PIC X(4).|01 B SAME AS A PIC X(4).", "COBOL1555")]
    [InlineData(2002, "01 W PIC X(4) ALIGNED.", "COBOL1942")]
    [InlineData(2014, "01 W PIC 9 DYNAMIC LENGTH.", "COBOL1561")]
    [InlineData(2023, "01 W PIC +9.99E+99 VALUE 1.5.", "COBOL1659")]
    public void TheSameEntry_BreaksItsOwnEditionsRule_AtThatEdition(int edition, string entries, string code) =>
        Assert.Contains(code, Assert.Single(EditionHarness.GetDiagnostics(Program(entries), edition)));
}
