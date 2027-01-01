// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using Xunit;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Backend.CSharp;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// COBOL-85's areas A and B (<c>AreaPlacementPass</c>). ANSI X3.23-1985 begins an area-A item — a
/// division, section or paragraph header, a level indicator, level-number 01 or 77, DECLARATIVES, END DECLARATIVES,
/// an end marker — on its line in area A (positions 8–11), and every other line's text in area B; ISO/IEC 1989:2002
/// removed the areas (ISO §2023:6.3.1). Each case is compiled at --std 85, where the placement is refused, and at --std 2002,
/// where the same source is legal. The positions are the reference format's own (a tab advances to the next tab stop,
/// DOC-A.1-157) and travel through COPY (a header in library text is placed where the library text writes it).
/// </summary>
public sealed class AreaPlacementPassTests
{
    /// <summary>A fixed-form line: an empty sequence area, a space indicator, then <paramref name="programText"/> from
    /// position 8.</summary>
    private static string L(string programText) => "       " + programText;

    private static string Source(params string[] lines) => string.Join("\n", lines) + "\n";

    private static CompilerDriver.Result Check(int edition, string source, params (string Name, string Text)[] library) =>
        Check(EditionInfo.Of(edition), source, library);

    private static CompilerDriver.Result Check(EditionInfo edition, string source, params (string Name, string Text)[] library)
    {
        string dir = ScratchDirectory.Create("areas");
        try
        {
            string src = Path.Combine(dir, "MAIN.cob");
            File.WriteAllText(src, source);
            foreach (var (name, text) in library) File.WriteAllText(Path.Combine(dir, name), text);
            return CompilerDriver.Compile(new CompilerDriver.Options(src, edition, CopyPaths: [dir],
                CheckOnly: true, SourceFormat: InitialReferenceFormat.Fixed), new RoslynBackend());
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    private static void AssertRejectedAt85Only(string source, string expected, params (string Name, string Text)[] library)
    {
        var at85 = Check(85, source, library);
        Assert.False(at85.Success);
        Assert.Contains(at85.Diagnostics.Errors(), e => e.ToString().Contains(expected, StringComparison.OrdinalIgnoreCase));   // a library file is named as the resolver spelled it
        var at2002 = Check(2002, source, library);
        Assert.True(at2002.Success, string.Join("\n", at2002.Diagnostics.Errors()));
    }

    [Fact] // the note's repro: a paragraph header written in column 12
    public void ParagraphHeaderInAreaB_IsRefusedAt85()
        => AssertRejectedAt85Only(Source(
            L("IDENTIFICATION DIVISION."),
            L("PROGRAM-ID. ARPARA."),
            L("PROCEDURE DIVISION."),
            L("MAIN-PARA."),
            L("    DISPLAY \"A\"."),
            L("    NEXT-PARA."),
            L("    STOP RUN.")), "(6,12): error COBOL3734");

    [Fact] // an area-A item that does not BEGIN its line is not in area A either
    public void ParagraphHeaderAfterASentence_IsRefusedAt85()
        => AssertRejectedAt85Only(Source(
            L("IDENTIFICATION DIVISION."),
            L("PROGRAM-ID. ARMID."),
            L("PROCEDURE DIVISION."),
            L("MAIN-PARA. DISPLAY \"A\". NEXT-PARA."),
            L("    STOP RUN.")), "(4,32): error COBOL3734");

    [Fact]
    public void StatementInAreaA_IsRefusedAt85()
        => AssertRejectedAt85Only(Source(
            L("IDENTIFICATION DIVISION."),
            L("PROGRAM-ID. ARSTMT."),
            L("PROCEDURE DIVISION."),
            L("MAIN-PARA."),
            L("DISPLAY \"A\"."),
            L("    STOP RUN.")), "(5,8): error COBOL3735");

    [Fact] // a level-number other than 01 and 77 may begin in either area; an entry continued on a new line may not
    public void EntryContinuedInAreaA_IsRefusedAt85_ButAnIndentedLevelIsNot()
    {
        string source = Source(
            L("IDENTIFICATION DIVISION."),
            L("PROGRAM-ID. ARLEVEL."),
            L("DATA DIVISION."),
            L("WORKING-STORAGE SECTION."),
            L("01  G."),
            L("05  X PIC X."),
            L("88  X-ON VALUE \"Y\"."),
            L("01  H"),
            L("PIC X."),
            L("PROCEDURE DIVISION."),
            L("MAIN-PARA."),
            L("    STOP RUN."));
        AssertRejectedAt85Only(source, "(9,8): error COBOL3735");
        Assert.Single(Check(85, source).Diagnostics.Errors(), e => e.Code.StartsWith("COBOL373", StringComparison.Ordinal));
    }

    [Fact] // DOC-A.1-157: a tab advances to the next tab stop, so a tab-indented header stands at position 9 (area A)
    public void TabIndentedText_IsPlacedByItsReferenceFormatPosition()
    {
        var r = Check(85, Source(
            "\tIDENTIFICATION DIVISION.",
            "\tPROGRAM-ID. ARTAB.",
            "\tPROCEDURE DIVISION.",
            "\tMAIN-PARA.",
            "\t\tDISPLAY \"A\".",
            "\t\tSTOP RUN."));
        Assert.True(r.Success, string.Join("\n", r.Diagnostics.Errors()));
    }

    [Fact] // a header in library text is placed, and reported, where the library text writes it
    public void HeaderInAreaBOfLibraryText_IsReportedAtTheLibraryText()
        => AssertRejectedAt85Only(Source(
            L("IDENTIFICATION DIVISION."),
            L("PROGRAM-ID. ARCOPY."),
            L("PROCEDURE DIVISION."),
            L("MAIN-PARA."),
            L("    PERFORM LIB-PARA."),
            L("    STOP RUN."),
            L("COPY ARLIB.")),
            "ARLIB.cpy(1,12): error COBOL3734",
            ("ARLIB.cpy", Source(L("    LIB-PARA."), L("    DISPLAY \"L\"."))));

    [Fact] // every area-A item of the family, each written in area A, compiles at 85
    public void EveryAreaAItemInAreaA_IsAccepted()
    {
        var r = Check(85, Source(
            L("IDENTIFICATION DIVISION."),
            L("PROGRAM-ID. ARALL."),
            L("ENVIRONMENT DIVISION."),
            L("CONFIGURATION SECTION."),
            L("SOURCE-COMPUTER. X."),
            L("INPUT-OUTPUT SECTION."),
            L("FILE-CONTROL."),
            L("    SELECT F ASSIGN TO \"F\"."),
            L("DATA DIVISION."),
            L("FILE SECTION."),
            L("FD  F."),
            L("01  R PIC X."),
            L("WORKING-STORAGE SECTION."),
            L("77  Y PIC X."),
            L("PROCEDURE DIVISION."),
            L("DECLARATIVES."),
            L("D1 SECTION."),
            L("    USE AFTER STANDARD ERROR PROCEDURE ON F."),
            L("END DECLARATIVES."),
            L("M SECTION."),
            L(" P0."),
            L("    STOP RUN."),
            L("END PROGRAM ARALL.")));
        Assert.True(r.Success, string.Join("\n", r.Diagnostics.Errors()));
    }

    // ── X3.23-1985 "Area A of a continuation line must be blank" ─────────────────────────────

    /// <summary>A fixed-form CONTINUATION line: a hyphen in position 7, then <paramref name="programText"/> from position 8.</summary>
    private static string C(string programText) => "      -" + programText;

    /// <summary>The first 52 characters of a literal: positions 21-72 of a line whose DISPLAY stands in position 12, so the
    /// literal runs to margin R without a closing delimiter and the next line continues it with a FIXED continuation
    /// indicator (§2023:6.3.5 SR1); that next line is the continuation line, by §2023:6.3.5's paragraph common to both indicators:
    /// "the next line that is not a comment line or a blank line is the continuation line".</summary>
    private const string FirstPartOfContinuedLiteral = "ABCDEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKLMNOPQRSTUVWXYZ";

    private static string ContinuedLiteral(string continuation) => Source(
        L("IDENTIFICATION DIVISION."),
        L("PROGRAM-ID. ARCONT."),
        L("PROCEDURE DIVISION."),
        L("MAIN-PARA."),
        L("    DISPLAY \"" + FirstPartOfContinuedLiteral),
        continuation,
        L("    STOP RUN."));

    [Theory] // the literal's tail is no token's start, so only the reference format can see it: every position of area A
    [InlineData("\"JK\".", 8)]
    [InlineData(" \"JK\".", 9)]
    [InlineData("   \"JK\".", 11)]
    public void ContinuedLiteralTextInAreaA_IsRefusedAt85Only(string text, int column)
        => AssertRejectedAt85Only(ContinuedLiteral(C(text)), $"(6,{column}): error COBOL3735");

    [Fact] // position 12 is area B: the same continuation compiles at 85
    public void ContinuedLiteralTextInAreaB_IsAccepted()
    {
        var r = Check(85, ContinuedLiteral(C("    \"JK\".")));
        Assert.True(r.Success, string.Join("\n", r.Diagnostics.Errors()));
    }

    /// <summary>A non-literal continuation line is a continuation line too, and its period is ONE diagnostic, not two:
    /// the logical conversion reports it as a FRONT-END error, so the compilation ends before the bind, and the area
    /// pass, which would place the period's token in area A, never runs.</summary>
    [Fact]
    public void ContinuationLineHoldingAPeriodInAreaA_IsReportedOnce()
    {
        string source = Source(
            L("IDENTIFICATION DIVISION."),
            L("PROGRAM-ID. ARPERIOD."),
            L("PROCEDURE DIVISION."),
            L("MAIN-PARA."),
            L("    DISPLAY \"A\""),
            C("  ."),
            L("    STOP RUN."));
        AssertRejectedAt85Only(source, "(6,10): error COBOL3735");
        var r = Check(85, source);
        Assert.Equal(CompilerDriver.Outcome.FrontendError, r.Status);
        Assert.Single(r.Diagnostics.Errors(), e => e.Code.StartsWith("COBOL373", StringComparison.Ordinal));
    }

    [Fact] // a blank continuation line has no text to place; a library text's continuation line is reported where it is written
    public void ContinuationLineOfLibraryTextInAreaA_IsReportedAtTheLibraryText()
        => AssertRejectedAt85Only(Source(
            L("IDENTIFICATION DIVISION."),
            L("PROGRAM-ID. ARCOPYC."),
            L("PROCEDURE DIVISION."),
            L("MAIN-PARA."),
            L("    COPY ARCONT."),
            L("    STOP RUN.")),
            "ARCONT.cpy(2,8): error COBOL3735",
            ("ARCONT.cpy", Source(L("    DISPLAY \"" + FirstPartOfContinuedLiteral), C("\"JK\"."), C("        "))));

    /// <summary>⛔ THE PARSE KNOWS AREA A. "Each Data Division entry begins with a level indicator or a
    /// level-number ... The last clause is always terminated by a separator period" (§1985:IV.7.4), and an entry continued
    /// on a later line goes on in area B (§1985:IV.7.3.3), so an integer that begins its line in area A is the next entry's
    /// level-number. A literal list (VALUE, a condition-name's VALUE THRU) whose period is forgotten before it must not read
    /// the level-number and the next entry's name as two more operands (COBOL3735 at the 01 and cascades). At --std 85 it
    /// is the ONE report, at the place the period is missing; from COBOL-2002 on there are no areas (§2023:6.3.1), and the same report
    /// comes from the list itself: no reading takes the integer as an operand of it.</summary>
    [Theory]
    [InlineData("01  A PIC X VALUE \"A\"", "01  B PIC X.")]
    [InlineData("01  A PIC 9 VALUE 1.  88 A-OK VALUE 1 THRU 5", "01  B PIC X.")]
    [InlineData("77  A PIC 9 VALUE 3", "77  B PIC X.")]
    [InlineData("01  A PIC 9 VALUE 3", "05  B PIC X.")]   // any level-number may begin in area A (§1985:IV.7.4)
    public void AMissingPeriodBeforeAnAreaALevelNumber_IsReportedOnce_WhereItIsMissing(string entry, string next)
    {
        string source = Source(
            L("IDENTIFICATION DIVISION."),
            L("PROGRAM-ID. ARNOPER."),
            L("DATA DIVISION."),
            L("WORKING-STORAGE SECTION."),
            L(entry),
            L(next),
            L("PROCEDURE DIVISION."),
            L("MAIN-PARA."),
            L("    STOP RUN."));
        var at85 = Check(85, source);
        Assert.False(at85.Success);
        var only = Assert.Single(at85.Diagnostics.Errors());
        Assert.Contains($"(6,8): error COBOL0307: missing token before '{next[..2]}'. A period may be missing", only.ToString());
        Assert.Contains($"(6,8): error COBOL0307: missing token before '{next[..2]}'. A period may be missing",
            Assert.Single(Check(2002, source).Diagnostics.Errors()).ToString());
    }

    /// <summary>The operands of a VALUE clause end where the next entry begins, in every section, wherever on the line it is written: "missing token before"
    /// the level-number is the one report, and the entry is declared (its name is used below). Each entry ends with a separator period
    /// (§2023:13.16.2, §2023:13.17.2, §2023:13.15.2).</summary>
    [Theory]
    [InlineData("WORKING-STORAGE SECTION.", "01  G.", "  05  A PIC X VALUE \"h\"", "05", "  05  B PIC X.")]
    [InlineData("WORKING-STORAGE SECTION.", "01  G.", "  05  A PIC X(5) VALUE SPACES", "05", "  05  B.", "    10  C PIC X.")]
    [InlineData("WORKING-STORAGE SECTION.", "01  G.", "  05  A PIC 9 VALUE 3", "05", "  05  FILLER PIC X.", "  05  B PIC X.")]
    [InlineData("WORKING-STORAGE SECTION.", "01  G.", "  05  A PIC 9 VALUE 3", "05", "  05  PIC X.", "  05  B PIC X.")]
    [InlineData("WORKING-STORAGE SECTION.", "01  G.", "  05  B PIC 9.", "    88  V VALUES 1 THRU 3 5", "88", "    88  W VALUE 7.")]
    [InlineData("WORKING-STORAGE SECTION.", "01  B PIC 9.", "    88  V VALUE ALL \"7\"", "77", "  77  W PIC X VALUE \"i\".")]
    [InlineData("SCREEN SECTION.", "01  B.", "  05  A LINE 1 VALUE \"h\"", "05", "  05  C LINE 7 PIC X FROM W.")]
    [InlineData("SCREEN SECTION.", "01  B.", "  05  A LINE 1 VALUE \"h\"", "05", "  05  LINE 7 PIC X FROM W.")]
    public void AnEntryAfterTheOperandsOfAValueClause_IsReportedOnce_WhereItsPeriodIsMissing(string section, params string[] lines)
    {
        int level = Array.FindIndex(lines, l => l.Length == 2);
        string[] entries = [.. lines.Where((_, i) => i != level)];
        string source = Source([L("IDENTIFICATION DIVISION."), L("PROGRAM-ID. VALRUN."), L("DATA DIVISION."), L(section), .. entries.Select(L),
            L("PROCEDURE DIVISION."), L("MAIN-PARA."), L("    DISPLAY B."), L("    STOP RUN.")]);
        foreach (int edition in new[] { 85, 2002, 2014, 2023 })
        {
            var only = Assert.Single(Check(edition, source).Diagnostics.Errors());
            Assert.Contains($"({5 + level},{8 + lines[level + 1].IndexOf(lines[level], StringComparison.Ordinal)}): error COBOL0307: missing token before '{lines[level]}'. A period may be missing",
                only.ToString());
        }
    }

    /// <summary>An integer that is an operand ends no list: literals over several lines, a constant-name declared before the list or after it
    /// (§2023:13.10.3 SR2), a symbolic-character, and the literals of a table before their FROM phrase (§2023:13.18.63.2 format 2).</summary>
    [Theory]
    [InlineData("88  V VALUES 1", "    5", "    7.")]
    [InlineData("88  V VALUES 1", "    5 K-1 THRU 8.")]
    [InlineData("88  V VALUES 1", "    5 K-2.")]
    [InlineData("88  V VALUES 1 5 K-2 WHEN SET TO FALSE 0.")]
    [InlineData("05  T PIC 9 OCCURS 3 VALUES 1", "    5 K-1 FROM (1).")]
    public void AnIntegerThatIsAnOperand_EndsNoList(params string[] entry)
    {
        var result = Check(2023, Source([L("IDENTIFICATION DIVISION."), L("PROGRAM-ID. VALLIST."), L("DATA DIVISION."), L("WORKING-STORAGE SECTION."),
            L("01  K-1 CONSTANT AS 6."), L("01  G."), L("  05  A PIC 9."), .. entry.Select(e => L("    " + e)), L("01  K-2 CONSTANT AS 9."),
            L("PROCEDURE DIVISION."), L("MAIN-PARA."), L("    STOP RUN.")]));
        Assert.True(result.Success, string.Join('\n', result.Diagnostics.Errors()));
    }

    /// <summary>The number of another clause after the list is that clause's, whatever follows it (a screen entry's clauses, §2023:13.17.2).</summary>
    [Theory]
    [InlineData("FOREGROUND-COLOR 4 HIGHLIGHT.")]
    [InlineData("COLUMN 5 HIGHLIGHT.")]
    [InlineData("LINE 4 COLUMN 5 BACKGROUND-COLOR 2 BLINK.")]
    [InlineData("FOREGROUND-COLOR 4", "    BACKGROUND-COLOR 2", "    UNDERLINE.")]
    public void TheNumberOfAClauseAfterAValueList_BeginsNoEntry(params string[] clauses)
    {
        foreach (int edition in new[] { 2002, 2023 })
        {
            var result = Check(edition, Source([L("IDENTIFICATION DIVISION."), L("PROGRAM-ID. VALSCR."), L("DATA DIVISION."), L("SCREEN SECTION."), L("01  SCR."),
                L("    05  VALUE \"ALERT\""), .. clauses.Select(e => L("        " + e)), L("PROCEDURE DIVISION."), L("MAIN-PARA."), L("    DISPLAY SCR."), L("    STOP RUN.")]));
            Assert.True(result.Success, string.Join('\n', result.Diagnostics.Errors()));
        }
    }

    /// <summary>A period that ends no statement (§2023:14.5.1) is the one fault: the paragraph goes on after it, and the programs that follow, a contained
    /// one and the end markers among them, are where they were. The rule is enforced here (<c>--strict</c>); without the option the period is ignored.</summary>
    [Theory]
    [InlineData("MAIN-PARA.", "    DISPLAY \"A\". .", "    DISPLAY \"B\".")]
    [InlineData("MAIN-PARA.", "    DISPLAY \"A\". . . .", "    DISPLAY \"B\".")]
    [InlineData("    DISPLAY \"A\". .", "MAIN-PARA.", "    DISPLAY \"B\".")]
    [InlineData("S-1 SECTION.", "P-1.", "    DISPLAY \"A\". .", "S-2 SECTION.", "    DISPLAY \"B\".")]
    [InlineData("DECLARATIVES.", "D-1 SECTION.", "    USE AFTER ERROR PROCEDURE ON INPUT.", "D-P.", "    DISPLAY \"A\". .", "END DECLARATIVES.", "S-2 SECTION.", "P-2.")]
    public void APeriodThatEndsNoStatement_IsTheOneFault(params string[] body)
    {
        int at = Array.FindIndex(body, l => l.Contains(". .", StringComparison.Ordinal));
        string source = Source([L("IDENTIFICATION DIVISION."), L("PROGRAM-ID. TWOPER."), L("PROCEDURE DIVISION."), .. body.Select(L), L("    STOP RUN."),
            L("IDENTIFICATION DIVISION."), L("PROGRAM-ID. INNERPER."), L("PROCEDURE DIVISION."), L("P-I."), L("    DISPLAY \"I\"."),
            L("END PROGRAM INNERPER."), L("END PROGRAM TWOPER.")]);
        foreach (int edition in new[] { 85, 2002, 2023 })
        {
            string only = Assert.Single(Check(EditionInfo.Of(edition, Acceptance.Strict), source).Diagnostics.Errors()).ToString();
            Assert.Contains($"({4 + at},{8 + body[at].IndexOf(". .", StringComparison.Ordinal) + 2}): error COBOL9641: unexpected '.'", only);
        }
    }

    /// <summary>A second period after a header, an entry or an end marker ends nothing either (each general format prints one: §2023:12.4.2, §2023:13.4.2,
    /// §2023:13.16.2, §2023:10.7): it is reported where it stands, and nothing after it is.</summary>
    [Theory]
    [InlineData("ENVIRONMENT DIVISION.")]
    [InlineData("INPUT-OUTPUT SECTION.")]
    [InlineData("    SELECT F ASSIGN TO \"F\".")]
    [InlineData("DATA DIVISION.")]
    [InlineData("FILE SECTION.")]
    [InlineData("FD  F.")]
    [InlineData("01  R PIC X VALUE \"R\".")]
    [InlineData("WORKING-STORAGE SECTION.")]
    [InlineData("01  W PIC X VALUE \"W\".")]
    [InlineData("LINKAGE SECTION.")]
    [InlineData("END PROGRAM INNERPER.")]
    [InlineData("END PROGRAM TWOPER.")]
    public void ASecondPeriodOutsideTheProcedureDivision_IsTheOneFault(string line)
    {
        string[] lines =
        [
            "IDENTIFICATION DIVISION.", "PROGRAM-ID. TWOPER.", "ENVIRONMENT DIVISION.", "INPUT-OUTPUT SECTION.", "FILE-CONTROL.",
            "    SELECT F ASSIGN TO \"F\".", "DATA DIVISION.", "FILE SECTION.", "FD  F.", "01  R PIC X VALUE \"R\".",
            "WORKING-STORAGE SECTION.", "01  W PIC X VALUE \"W\".", "LINKAGE SECTION.", "PROCEDURE DIVISION.", "P-T.", "    DISPLAY W.",
            "    STOP RUN.", "IDENTIFICATION DIVISION.", "PROGRAM-ID. INNERPER.", "PROCEDURE DIVISION.", "P-I.", "    DISPLAY \"I\".",
            "END PROGRAM INNERPER.", "END PROGRAM TWOPER.",
        ];
        int at = Array.IndexOf(lines, line);
        Assert.True(Check(2023, Source([.. lines.Select(L)])).Success);
        lines[at] += " .";
        foreach (int edition in new[] { 85, 2002, 2023 })
            Assert.Contains($"({at + 1},{7 + lines[at].Length}): error", Assert.Single(Check(EditionInfo.Of(edition, Acceptance.Strict), Source([.. lines.Select(L)])).Diagnostics.Errors()).ToString());
    }

    /// <summary>⛔ THE MISSING PERIOD DOES NOT HIDE THE FOREIGN RUN IT ENDS. The entry
    /// before the virtual period parses whole with its run in the error production, and the run is refused by name beside the
    /// missing period (§1985:VI.5.3.2 lists the clauses of the data description entry, and BAR is none whichever way the period
    /// goes), at 85 as at 2023 where the parse dies at the level-number. The run of an entry whose period is written is
    /// refused too: the fault is another entry's.</summary>
    [Theory]
    [InlineData(85, "§1985:VI.5.3.2")]
    [InlineData(2023, "ISO §2023:13.16.2")]
    public void AForeignRunBeforeAMissingAreaAPeriod_IsRefusedByName_BesideIt(int edition, string format)
    {
        string source = Source(
            L("IDENTIFICATION DIVISION."),
            L("PROGRAM-ID. ARRUN."),
            L("DATA DIVISION."),
            L("WORKING-STORAGE SECTION."),
            L("01 W-A PIC X FOO."),
            L("01 W-X PIC X BAR"),
            L("01 W-Y PIC X."),
            L("PROCEDURE DIVISION."),
            L("MAIN-P."),
            L("    STOP RUN."));
        var result = Check(edition, source);
        Assert.False(result.Success);
        Assert.Collection(result.Diagnostics.Errors(),
            e => Assert.Contains($"(5,21): error COBOL1941: 'FOO' is not a clause of the data description entry for 'W-A' — the {format} Format 1", e.ToString()),
            e => Assert.Contains($"(6,21): error COBOL1941: unexpected 'BAR'. 'BAR' is not a clause of the data description entry for 'W-X' — the {format} Format 1", e.ToString()),
            e => Assert.Contains("(7,8): error COBOL0307: missing token before '01'. A period may be missing", e.ToString()));
    }

    /// <summary>⛔ THE PROCEDURE DIVISION'S TWIN. "The paragraph header or paragraph-name starts in area A"
    /// (§1985:IV.7.3.3), "the section header must start in area A" (§1985:IV.7.3.2), and a sentence is continued "by starting
    /// subsequent line(s) in area B" (§1985:IV.7.2.2), so a word or integer that begins its line in area A and writes a header
    /// (the period or SECTION follows it) is the next paragraph's or section's name, never one more operand of the sentence
    /// before it: a receiver (MOVE), an operand (DISPLAY, of a word or of an all-digit paragraph-name), a procedure-name (GO TO,
    /// PERFORM, a required one included), or the operand of a statement nested in an IF. At --std 85 each is the ONE report at
    /// the header, where the period is missing; from COBOL-2002 on there are no areas (§2023:6.3.1), and the parse there is
    /// unchanged (<c>DISPLAY "X" 100.</c> is a legal sentence at 2002, so only the refused ones are asserted refused).</summary>
    [Theory]
    [InlineData("P0.", "    MOVE \"B\" TO A", "P1.", true)]
    [InlineData("P0.", "    DISPLAY A", "P1.", true)]
    [InlineData("P0.", "    IF A = \"A\" MOVE \"B\" TO A", "P1.", true)]
    [InlineData("P0.", "    GO TO P2", "P1.", true)]
    [InlineData("P0.", "    PERFORM P2", "P1.", true)]
    [InlineData("P0.", "    PERFORM", "P1.", true)]
    [InlineData("P0.", "    DISPLAY \"X\"", "100.", false)]
    [InlineData("P0.", "    GO TO", "100.", true)]
    [InlineData("S0 SECTION.", "    MOVE \"B\" TO A", "S1 SECTION.", true)]
    public void AMissingPeriodBeforeAnAreaAProcedureHeader_IsReportedOnce_AtTheHeader(
        string opening, string statement, string header, bool refusedAt2002)
    {
        string source = Source(
            L("IDENTIFICATION DIVISION."),
            L("PROGRAM-ID. ARNOPP."),
            L("DATA DIVISION."),
            L("WORKING-STORAGE SECTION."),
            L("01  A PIC X VALUE \"A\"."),
            L("PROCEDURE DIVISION."),
            L(opening),
            L(statement),
            L(header),
            L("    DISPLAY A."),
            L("P2."),
            L("    STOP RUN."));
        var at85 = Check(85, source);
        Assert.False(at85.Success);
        var only = Assert.Single(at85.Diagnostics.Errors());
        Assert.Contains($"(9,8): error COBOL0307: ", only.ToString());
        Assert.Contains($"'{header.Split(' ', '.')[0]}'. A period may be missing", only.Message);
        if (refusedAt2002) Assert.False(Check(2002, source).Success);
        else Assert.True(Check(2002, source).Success, string.Join("\n", Check(2002, source).Diagnostics.Errors()));
    }

    /// <summary>The other side of the procedure-division rule: an operand continued on the next line in AREA
    /// B is part of the sentence (§1985:IV.7.2.2), a header after a period begins in area A, and both stand at --std 85.</summary>
    [Fact]
    public void AnOperandContinuedInAreaB_AndAHeaderAfterThePeriod_Stand_At85()
    {
        var r = Check(85, Source(
            L("IDENTIFICATION DIVISION."),
            L("PROGRAM-ID. ARCONTB."),
            L("DATA DIVISION."),
            L("WORKING-STORAGE SECTION."),
            L("01  A PIC X VALUE \"A\"."),
            L("PROCEDURE DIVISION."),
            L("S0 SECTION."),
            L("P0."),
            L("    MOVE \"B\" TO"),
            L("      A."),
            L("    GO TO P1."),
            L("P1."),
            L("    PERFORM 100."),
            L("S1 SECTION."),
            L("100."),
            L("    STOP RUN.")));
        Assert.True(r.Success, string.Join("\n", r.Diagnostics.Errors()));
    }

    /// <summary>The other side of the same rule: a literal list continued on a later line in AREA B is one entry
    /// (§1985:IV.7.3.3), and the next entry's level-number after the period begins in area A as it must.</summary>
    [Fact]
    public void ALiteralListContinuedInAreaB_IsOneEntry_At85()
    {
        var r = Check(85, Source(
            L("IDENTIFICATION DIVISION."),
            L("PROGRAM-ID. ARVLIST."),
            L("DATA DIVISION."),
            L("WORKING-STORAGE SECTION."),
            L("01  A PIC 9 VALUE 1."),
            L("    88 A-OK VALUE 1 2"),
            L("        3 THRU 5."),
            L("01  B PIC X VALUE \"B\"."),
            L("PROCEDURE DIVISION."),
            L("MAIN-PARA."),
            L("    STOP RUN.")));
        Assert.True(r.Success, string.Join("\n", r.Diagnostics.Errors()));
    }
}
