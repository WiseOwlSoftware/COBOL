// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ <b>A REJECTED DECLARATION IS DIAGNOSED ONCE</b>. When a PICTURE fails ISO §2023:13.18.40.3's
/// syntax rules the binder substitutes a RECOVERY profile so binding can continue; its <c>Category</c> is a storage
/// placeholder (alphanumeric), not an analysis of anything the program wrote. Every §2023:8.5.2.1 class/category
/// reader a syntax-rule screen consults now reads <c>PicInfo.AnalyzedCategory</c>, which is null for a recovery
/// profile, so the screens fail open instead of telling the user their <c>PIC 9V9V9</c> item is "of category
/// alphanumeric".
/// <para>⭐ THE ASSERTION IS AN ABSENCE, and it is a DRIFT TEST over operand CONTEXTS: each row puts the rejected
/// item in one more operand position, and the ONLY diagnostic allowed is the declaration's own. A new screen that
/// reads the storage category instead of the analyzed one turns its row red.</para>
/// </summary>
public sealed class RecoveryCategoryCascadeTests
{
    private static string Prog(string stmt) => $"""
               IDENTIFICATION DIVISION.
               PROGRAM-ID. PB960CC.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 W-BAD PIC 9V9V9.
               01 W-N   PIC 9(4) VALUE 0.
               01 W-E   PIC ZZ9.
               01 W-X   PIC X(4).
               01 W-B   PIC 1(4).
               01 W-TG.
                  05 W-T PIC X OCCURS 3 INDEXED BY IX.
               PROCEDURE DIVISION.
               MAIN.
                   {stmt}
                   STOP RUN.
        """;

    [Theory]
    [InlineData("ADD W-BAD TO W-N")]                                  // §2023:8.8.1.1 sending operand
    [InlineData("COMPUTE W-N = W-BAD * 2")]                           // §2023:8.8.1.1 in an expression
    [InlineData("ADD 1 TO W-BAD")]                                    // the arithmetic resultant screen
    [InlineData("COMPUTE W-BAD = 1")]
    [InlineData("DIVIDE W-N BY 2 GIVING W-N REMAINDER W-BAD")]
    [InlineData("MOVE W-T (W-BAD) TO W-X")]                           // a subscript (§2023:8.4.2.3.2)
    [InlineData("MOVE FUNCTION SQRT (W-BAD) TO W-N")]                 // a §2023:15.3 class-numeric argument
    [InlineData("SET IX TO W-BAD")]
    [InlineData("IF W-BAD = W-B DISPLAY \"Y\" END-IF")]               // §2023:8.8.4.2.2 boolean relation
    [InlineData("IF W-BAD > 3 DISPLAY \"Y\" END-IF")]
    [InlineData("MOVE W-BAD TO W-E")]
    [InlineData("MOVE W-B TO W-BAD")]
    [InlineData("EVALUATE W-BAD WHEN 1 THRU 2 CONTINUE END-EVALUATE")]
    [InlineData("STRING W-BAD DELIMITED BY SIZE INTO W-X")]
    [InlineData("INSPECT W-BAD TALLYING W-N FOR ALL \"1\"")]
    public void RejectedPicture_IsDiagnosedOnce_AtItsDeclaration(string stmt)
    {
        var diags = EditionHarness.GetDiagnostics(Prog(stmt), 2023);
        Assert.Contains(diags, d => d.Code == "COBOL1934");
        Assert.All(diags, d => Assert.Contains("W-BAD", d.Message));
        Assert.Single(diags);
    }

    /// <summary>The refused DESCRIPTION, written with a VALUE clause (format 1, and format 3's condition-name) and used as a
    /// MOVE receiver and sender and an arithmetic resultant, at each edition (kb/Work PB7360). Each declaration is refused by one rule of
    /// its own, and the recovery profile the refusal leaves is no category the program declared, so neither the §2023:13.18.63.3
    /// SR2 class rule nor the Table 16 MOVE rule (§2023:14.9.25.3 SR10) may refuse the same mistake again:
    /// <list type="bullet">
    /// <item>COBOL7078 — at COBOL-85 a repetition factor follows only the symbols §1985:VI.5.9.4 GR7 lists, so
    /// <c>PIC 9V(1)99</c> is no COBOL-85 character-string (COBOL-2002 gives the factor to any symbol);</item>
    /// <item>COBOL1934 — <c>PIC 9V9V9</c> writes 'V' twice (§2023:13.18.40.3 SR12b), at every edition;</item>
    /// <item>COBOL0881 — <c>PIC X(4) USAGE COMP</c>: COMPUTATIONAL requires a numeric picture (§2023:13.18.60.3 SR3;
    /// §1985:VI.5.14.3 SR3), and nothing says which of the two clauses the programmer meant;</item>
    /// <item>COBOL0801 — 40 digit positions, where §2023:13.18.40.3 SR14 allows 1 through 31.</item>
    /// </list></summary>
    [Theory]
    [InlineData(85, "PIC 9V(1)99", "COBOL7078")]
    [InlineData(85, "PIC 9V9V9", "COBOL1934")]
    [InlineData(2023, "PIC 9V9V9", "COBOL1934")]
    [InlineData(85, "PIC X(4) USAGE COMP", "COBOL0881")]
    [InlineData(2002, "PIC X(4) USAGE COMP", "COBOL0881")]
    [InlineData(2023, "PIC X(4) USAGE COMP", "COBOL0881")]
    [InlineData(2023, "PIC 9(20)9(20)", "COBOL0801")]
    // kb/Work PB7378: a floating-point numeric-edited PICTURE whose exponent §2023:13.18.40.4 GR13 b) refuses.
    [InlineData(2023, "PIC +9.99E99", "COBOL1658")]
    // kb/Work PB7383: a zero repetition factor (§1985:VI.5.9.4 GR7; §2023:13.18.40.3 SR6) and the implementor's size limit.
    [InlineData(85, "PIC X(0)", "COBOL2147")]
    [InlineData(2023, "PIC X(0)", "COBOL2147")]
    [InlineData(2023, "PIC X(200000000)", "COBOL2148")]
    public void RefusedDescription_IsDiagnosedOnce_WhateverItsValueClauseAndMoves(int edition, string description, string code)
    {
        string source = $"""
               IDENTIFICATION DIVISION.
               PROGRAM-ID. PB7360.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 W-BAD {description} VALUE 1.5.
                  88 W-BAD-SET VALUE 2.5.
               01 W-TBL.
                  05 W-BAD-T {description} OCCURS 3 TIMES.
               01 W-E PIC ZZ9.99.
               PROCEDURE DIVISION.
               MAIN.
                   MOVE 1.5 TO W-BAD W-BAD-T (1).
                   MOVE W-E TO W-BAD.
                   ADD 1 TO W-BAD.
                   MOVE W-BAD TO W-E.
                   STOP RUN.
        """;
        var diags = EditionHarness.GetDiagnostics(source, edition);
        // One diagnostic per refused entry, each the entry's own rule: W-BAD's and W-BAD-T's.
        Assert.Equal(2, diags.Count);
        Assert.All(diags, d => Assert.Equal(code, d.Code));
        Assert.Single(diags, d => d.Message.Contains("'W-BAD'"));
        Assert.Single(diags, d => d.Message.Contains("'W-BAD-T'"));
    }

    /// <summary>kb/Work PB7383 — a refused description has no SIZE either. Its recovery profile's length is a storage placeholder
    /// (one position when the PICTURE gave nothing usable), so no rule that measures a size may judge it, nor a group that
    /// contains it: a reference modification's range (§2023:8.4.3.3.4 GR5c; §1985:IV.4.3.8.4.4 GR4b), a VALUE literal against
    /// its group (§2023:13.18.63.3 SR4), a REDEFINES storage area (§2023:13.18.44.3 SR8), a STRING pointer's capacity
    /// (§2023:14.9.43.3 SR7). Nor any rule about its CATEGORY at the positions the first sweep did not reach: an INSPECT
    /// TALLYING counter (§2023:14.9.22.3 SR5), an OCCURS DEPENDING object (§2023:13.18.38.3 SR17), a PERFORM TIMES count
    /// (§2023:14.9.28.3 SR2) and a SET receiver, whose undecidable class is no class index (§2023:14.9.39.3 SR3). Each
    /// program declares three refused entries and draws exactly their three refusals.</summary>
    [Theory]
    [InlineData(85, "PIC X(0)", "COBOL2147")]
    [InlineData(2023, "PIC X(0)", "COBOL2147")]
    [InlineData(2023, "PIC X(200000000)", "COBOL2148")]
    [InlineData(85, "PIC X(4) USAGE COMP", "COBOL0881")]
    [InlineData(2023, "PIC X(4) USAGE COMP", "COBOL0881")]
    [InlineData(85, "PIC 9V9V9", "COBOL1934")]
    [InlineData(2023, "PIC +9.99E99", "COBOL1658")]
    public void RefusedDescription_HasNoSizeOrCategoryALaterRuleMayJudge(int edition, string description, string code)
    {
        string source = $"""
               IDENTIFICATION DIVISION.
               PROGRAM-ID. PB7383.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 W-BAD {description}.
               01 W-G VALUE "ABCDEFGHIJ".
                  05 W-GBAD {description}.
                  05 W-GF PIC X.
               01 W-R.
                  05 W-RB {description}.
                  05 W-RR REDEFINES W-RB PIC X(6).
                  05 W-RF PIC X.
               01 W-T.
                  05 W-TE PIC X OCCURS 1 TO 5 DEPENDING ON W-BAD.
               01 W-X PIC X(20).
               01 W-Y PIC X(20).
               PROCEDURE DIVISION.
               MAIN.
                   MOVE W-BAD (1:5) TO W-X.
                   MOVE W-G (1:9) TO W-X.
                   STRING W-Y DELIMITED BY SIZE INTO W-X
                       WITH POINTER W-BAD.
                   INSPECT W-X TALLYING W-BAD FOR ALL "A".
                   PERFORM W-BAD TIMES
                       DISPLAY "Y"
                   END-PERFORM.
                   SET W-BAD TO 1.
                   STOP RUN.
        """;
        var diags = EditionHarness.GetDiagnostics(source, edition);
        Assert.Equal(3, diags.Count);
        Assert.All(diags, d => Assert.Equal(code, d.Code));
    }

    /// <summary>kb/Work PB8596 — a refused description leaves its storage area without a layout, so nothing that needs the area may
    /// report a second time: not the area's own report (a file's shared record area, a file record, an EXTERNAL record's or a
    /// BASED item's cell), and not a statement that names the item, its group or a redefinition of it. The statements below are
    /// legal for a numeric item of each usage, so the entry's own rule is the program's one diagnostic: COBOL1564 for a usage
    /// WiseOwl does not provide (§2023:A.3 item 19), COBOL0900 for one the edition lacks, the PICTURE rule for the others.</summary>
    [Theory]
    [InlineData(2014, "USAGE FLOAT-DECIMAL-16", "COBOL1564")]
    [InlineData(2023, "USAGE FLOAT-DECIMAL-16", "COBOL1564")]
    [InlineData(2023, "USAGE FLOAT-DECIMAL-34", "COBOL1564")]
    [InlineData(2023, "USAGE FLOAT-BINARY-128", "COBOL1564")]
    [InlineData(2002, "USAGE FLOAT-BINARY-32", "COBOL0900")]
    [InlineData(85, "USAGE FLOAT-SHORT", "COBOL0900")]
    [InlineData(85, "PIC 9V9V9", "COBOL1934")]
    [InlineData(2023, "PIC 9V9V9", "COBOL1934")]
    [InlineData(2023, "PIC X(0)", "COBOL2147")]
    public void RefusedDescription_IsTheOneDiagnosticInEveryStorageArea(int edition, string description, string code)
    {
        const string Redefined = """
                   01 W-G.
                      05 W-BAD {0}.
                   01 W-R REDEFINES W-G PIC X.
            """;
        const string Member = """
                   01 W-G.
                      05 W-BAD {0}.
                      05 W-R REDEFINES W-BAD PIC X.
            """;
        const string Clause = """
                   01 W-G {1}.
                      05 W-BAD {0}.
                      05 W-R PIC X.
            """;
        var areas = new List<(string File, string Working)>
        {
            ("", string.Format(Redefined, description)),
            ("", string.Format(Member, description)),
            ("", string.Format(Clause, description, "EXTERNAL")),
            (string.Format(Clause, description, "") + "\n       01 W-S PIC X.", ""),
        };
        if (edition >= 2002) areas.Add(("", string.Format(Clause, description, "BASED")));
        foreach (var (file, working) in areas)
        {
            string source = $"""
                       IDENTIFICATION DIVISION.
                       PROGRAM-ID. PB8596.
                       ENVIRONMENT DIVISION.
                       INPUT-OUTPUT SECTION.
                       FILE-CONTROL.
                           SELECT F ASSIGN TO "F".
                       DATA DIVISION.
                       FILE SECTION.
                       FD F.
                {(file.Length > 0 ? file : "       01 F-R PIC X.")}
                       WORKING-STORAGE SECTION.
                {working}
                       01 W-N PIC 9(4).
                       01 W-X PIC X(8).
                       PROCEDURE DIVISION.
                       MAIN.
                           MOVE 1 TO W-BAD.
                           MOVE W-BAD TO W-N.
                           ADD 1 TO W-BAD.
                           COMPUTE W-N = W-BAD + 1.
                           IF W-BAD > 1 DISPLAY W-BAD.
                           IF W-BAD IS NUMERIC DISPLAY "N".
                           INITIALIZE W-BAD.
                           CALL "P" USING W-G.
                           MOVE W-G TO W-X.
                           MOVE SPACES TO W-G.
                           DISPLAY W-G.
                           MOVE W-R TO W-X.
                           MOVE "A" TO W-R.
                           STOP RUN.
                """;
            var diags = EditionHarness.GetDiagnostics(source, edition);
            Assert.True(diags.Count == 1 && diags[0].Code == code, $"{file}{working}\n{string.Join("\n", diags)}");
        }
    }

    /// <summary>kb/Work PB8596 — a refused PICTURE says neither that the item is an integer nor that it is not, so SET ... UP BY
    /// (§2023:14.9.39.2, which admits an index-name, a data-pointer or a capacity register) does not name the item's kind.</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2002)]
    [InlineData(2023)]
    public void RefusedPicture_IsNoKindASetStatementMayName(int edition)
    {
        const string Source = """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. PB8596S.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01 W-BAD PIC 9V9V9.
                   PROCEDURE DIVISION.
                   MAIN.
                       SET W-BAD UP BY 1.
                       STOP RUN.
            """;
        Assert.Equal("COBOL1934", Assert.Single(EditionHarness.GetDiagnostics(Source, edition)).Code);
    }

    /// <summary>kb/Work PB8596 — a group's USAGE clause "applies only to each elementary item in the group" (§2023:13.18.60.4 GR1), so where the
    /// edition lacks the usage the group's entry, which wrote the clause, has the one report. A member that writes the usage, or a
    /// national or boolean PICTURE, itself is a mistake of its own.</summary>
    [Theory]
    [InlineData(85, "USAGE POINTER", "", 1)]
    [InlineData(85, "USAGE FLOAT-LONG", "", 1)]
    [InlineData(85, "USAGE NATIONAL", "PIC 9(3)", 1)]
    [InlineData(2002, "USAGE FLOAT-BINARY-64", "", 1)]
    [InlineData(85, "USAGE NATIONAL", "PIC N(3)", 2)]
    [InlineData(85, "USAGE FLOAT-LONG", "USAGE FLOAT-LONG", 2)]
    public void GroupUsageTheEditionLacks_IsReportedWhereItIsWritten(int edition, string group, string member, int reports)
    {
        string source = $"""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. PB8596G.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01 W-G {group}.
                      05 W-M {member}.
                   PROCEDURE DIVISION.
                   MAIN.
                       STOP RUN.
            """;
        var diags = EditionHarness.GetDiagnostics(source, edition);
        Assert.Equal(reports, diags.Count);
        Assert.All(diags, d => Assert.Equal("COBOL0900", d.Code));
        Assert.Contains("'W-G'", diags[0].Message);
    }

    /// <summary>⛔ THE EDITION GATE BEFORE THE USAGE SCREEN. COBOL-85 has no PICTURE symbol 'N' or '1' (§1985:VI.5.9.3 SR2)
    /// and no USAGE NATIONAL or BIT, so at <c>--std 85</c> each of these entries is one fault, national or boolean data
    /// before COBOL-2002, and the introduction gate COBOL0900 is its one diagnostic. The usage × picture rules
    /// (§2023:13.18.60.3 SR5, SR12, SR20) are a later edition's and stay silent; at COBOL-2002 they refuse the same entries
    /// with COBOL0881 and the gate is silent.</summary>
    [Theory]
    [InlineData("PIC N(3) USAGE DISPLAY", "national data")]
    [InlineData("PIC 1(4) USAGE COMP", "boolean data")]
    [InlineData("PIC X(4) USAGE BIT", "boolean data")]
    [InlineData("PIC X(4) USAGE NATIONAL", "national data")]
    public void NationalOrBooleanDataAt85_IsTheEditionGateAlone_AndTheUsageRuleAt2002(string description, string what)
    {
        string source = $"""
               IDENTIFICATION DIVISION.
               PROGRAM-ID. PB7360N.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 W-BAD {description}.
               PROCEDURE DIVISION.
               MAIN.
                   STOP RUN.
        """;
        var at85 = EditionHarness.GetDiagnostics(source, 85);
        Assert.Single(at85);
        Assert.Equal("COBOL0900", at85[0].Code);
        Assert.Contains(what, at85[0].ToString());
        var at2002 = EditionHarness.GetDiagnostics(source, 2002);
        Assert.Single(at2002);
        Assert.Equal("COBOL0881", at2002[0].Code);
    }
}
