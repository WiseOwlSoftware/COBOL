// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Pipeline;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// <c>--source-format auto</c> (docs/conformance DOC-A.1-158): a line is evidence when one reference format cannot
/// read it, and margin R decides what that leaves open (<see cref="ReferenceFormatDetector"/>). Each case follows from what §2023:6.4 (free form) and §2023:6.3
/// (fixed form) let a line hold.
/// </summary>
public sealed class ReferenceFormatDetectorTests
{
    private static ReferenceFormatEvidence Examine(params string[] lines)
        => ReferenceFormatDetector.Examine(PhysicalLines.Read(string.Join('\n', lines)).Lines);

    /// <summary>A text of <paramref name="start"/> then <paramref name="past"/> from position 73 on.</summary>
    private static string Past(string start, string past) => start.PadRight(72) + past;

    // ── fixed form cannot read it ─────────────────────────────────────────────────────────────────────────────

    [Theory] // §2023:6.3.3: position 7 is the indicator area — anything else there is no fixed-form line
    [InlineData("IDENTIFICATION DIVISION.")]
    [InlineData("identification division.")]
    [InlineData("      MOVE A TO B.")]                       // program text from position 7
    [InlineData("*> a free-form comment")]
    [InlineData("01  SYSTEM-CONSTANTS.")]                    // a copybook's level number at position 1
    public void APositionSevenThatIsNoIndicator_IsFreeForm(string line)
        => Assert.False(Examine(line).Verdict);

    [Theory] // §2023:6.3.1: the program-text area ends at margin R — a statement the margin would cut is read whole in free form
    [InlineData("           DISPLAY \"Date is \" WS-DAY SPACE WS-MONTH SPACE ", "CURRENT-YEAR.")]
    [InlineData("           DISPLAY \"a literal that runs on past the margin of the program ", "text area\".")]
    [InlineData("           DISPLAY \"a closing quotation mark at position seventy three: xx", "\".")]
    [InlineData("               MOVE LNK-IN-LATENCY TO BS-LAT-ENTRY(BS-LAT-SAMPLE-COUNT", ")")]
    [InlineData("                   (BS-TEL-LIQUIDITY / BS-TEL-GROSS-NOTIONAL-AMT) * 100.", "0000")]
    public void AStatementPastMarginR_IsFreeForm_WhereNothingElseSpeaks(string start, string past)
        => Assert.False(Examine(Past(start, past)).Verdict);

    [Theory] // …but text past margin R that loses no statement text says nothing
    [InlineData("      * See https://example.org/a/very/long/path/that/runs/past/the/margin ", "of the line")]
    [InlineData("           MOVE A TO B.", "*> a floating comment past the margin")]
    [InlineData("           MOVE A TO B. *> an inline comment that runs on past the margin of the", " line")]
    [InlineData("           MOVE A TO B.", "CHANGED")]                             // one short word set apart
    public void OtherTextPastMarginR_SaysNothing(string start, string past)
        => Assert.NotEqual(false, Examine(Past(start, past)).Verdict);

    // ── free form cannot read it ──────────────────────────────────────────────────────────────────────────────

    [Theory] // §2023:6.3.2 the sequence number area; §2023:6.3.3 the comment indicator
    [InlineData("000100 IDENTIFICATION DIVISION.")]
    [InlineData("000500")]                                   // a sequence number on an otherwise empty line
    [InlineData("MOD001     MOVE A TO B.")]                  // a change tag
    [InlineData("      * a comment line")]
    [InlineData("      /")]
    [InlineData("      **********************************************************************")]
    public void ASequenceNumberOrACommentIndicator_IsFixedForm(string line)
        => Assert.True(Examine(line).Verdict);

    [Fact] // a column of card tags in positions 73-80 (two lines or more); one alone may be the tail of a statement
    public void CardTagsPastMarginR_AreFixedForm()
    {
        Assert.True(Examine(Past("       IDENTIFICATION DIVISION.", "00010001"), Past("       PROGRAM-ID. P.", "00020001")).Verdict);
        Assert.Null(Examine(Past("       IDENTIFICATION DIVISION.", "00010001")).Verdict);
    }

    // ── how the lines are weighed ─────────────────────────────────────────────────────────────────────────────

    [Fact] // the digits of an indented level number are no sequence number: that would be a free-form copybook read fixed
    public void AnIndentedLevelNumber_SaysNothing()
        => Assert.Null(Examine("    05  WS-AMOUNT PIC 9(4).", "    10  WS-DAY    PIC 99.").Verdict);

    [Fact] // a free-form expression whose operator happens to stand in position 7 is no comment line
    public void AnAsteriskAfterProgramTextInPositionsOneToSix_SaysNothing()
        => Assert.Null(Examine(" SHOW *> x", " ADD  * 2").Verdict);

    [Fact] // no line speaks: the text reads the same in both formats, and the reader's own default stands
    public void TextThatReadsTheSameInBothFormats_HasNoVerdict()
        => Assert.Null(Examine("       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "      *> a comment", "",
            "       PROCEDURE DIVISION.", "           STOP RUN.").Verdict);

    [Fact] // more lines decide; as many for each is fixed form (§2023:7.3.24.3 GR2)
    public void TheFormatMoreLinesSpeakFor_Wins_AndATieIsFixedForm()
    {
        Assert.True(Examine("      * one comment line", "IDENTIFICATION DIVISION.").Verdict);
        Assert.True(Examine("      * one", "      * two", "      MOVE A TO B.").Verdict);
        ReferenceFormatEvidence free = Examine("      * one", "IDENTIFICATION DIVISION.", "PROGRAM-ID. P.");
        Assert.False(free.Verdict);
        Assert.Equal((1, 1, 2, 2, 0), (free.FixedLines, free.FirstFixedLine, free.FreeLines, free.FirstFreeLine, free.CutLines));
    }

    [Fact] // text past margin R is legal fixed form (§2023:6.3.1 ignores it): it outvotes no line that shows the layout
    public void LinesPastMarginR_DoNotOutweighALineOnlyOneFormatCanRead()
    {
        string cut = Past("           DISPLAY \"a literal that runs on past the margin of the program ", "text area\".");
        Assert.True(Examine("      * a comment line", cut, cut, cut).Verdict);
        Assert.False(Examine("IDENTIFICATION DIVISION.", cut).Verdict);
    }

    // ── what the user is told ─────────────────────────────────────────────────────────────────────────────────

    [Fact] // a refused source names the format it was read in, the evidence, and how to state the other one
    public void ARefusedSource_SaysWhichFormatWasDetectedAndWhy()
    {
        var note = Assert.Single(CheckUnderAuto("      * a comment\n       IDENTIFICATION DIVISION.\n       PROGRAM-ID. P.\n"
            + "       PROCEDURE DIVISION.\n           MOVE 1 TO NOWHERE.\n           STOP RUN.\n").Diagnostics,
            d => d.Code == "COBOL9850");
        Assert.Equal("--source-format auto read this source as fixed form: 1 line (line 1) can be read only as fixed form, "
            + "no line can be read only as free form. If it is written in free form, state it: --source-format free.", note.Message);
    }

    [Fact]
    public void ARefusedSourceThatReadsTheSameInBothFormats_SaysSo()
    {
        var note = Assert.Single(CheckUnderAuto("       IDENTIFICATION DIVISION.\n       PROGRAM-ID. P.\n"
            + "       PROCEDURE DIVISION.\n           MOVE 1 TO NOWHERE.\n").Diagnostics, d => d.Code == "COBOL9850");
        Assert.Contains("no line of it tells the two formats apart", note.Message, StringComparison.Ordinal);
    }

    [Fact]
    public void ASourceThatCompiles_AndLosesNoText_DrawsNoNote()
    {
        CompilerDriver.Result result = CheckUnderAuto("IDENTIFICATION DIVISION.\nPROGRAM-ID. P.\nPROCEDURE DIVISION.\n    STOP RUN.\n");
        Assert.Equal(CompilerDriver.Outcome.Success, result.Status);
        Assert.DoesNotContain(result.Diagnostics, d => d.Code == "COBOL9850");
    }

    // ── text a guessed fixed form drops ───────────────────────────────────────────────────────────────────────
    // §2023:6.3.1: the program-text area ends at margin R, so what lies past it is no part of the program and the program
    // compiles as if it were not there. Where the format was only guessed, the compile says what it dropped.

    /// <summary>A program with one comment line (fixed-form evidence) and <paramref name="statements"/> from line 8.</summary>
    private static string Commented(params string[] statements) => string.Join('\n',
        ["      * fixed form", "       IDENTIFICATION DIVISION.", "       PROGRAM-ID. P.", "       DATA DIVISION.",
         "       WORKING-STORAGE SECTION.", "       01  A PIC 9(4).", "       PROCEDURE DIVISION.", .. statements,
         "           STOP RUN.", ""]);

    [Theory]
    [InlineData("           DISPLAY \"SHORT\"", "UPON CONSOLE")]
    [InlineData("           COMPUTE A = 100 + 800", "+ 5")]
    public void AnAcceptedSource_SaysWhatTheGuessedFixedFormDropped(string statement, string past)
    {
        CompilerDriver.Result result = CheckUnderAuto(Commented(Past(statement, past)));

        Assert.Equal(CompilerDriver.Outcome.Success, result.Status);
        var note = Assert.Single(result.Diagnostics, d => d.Code == "COBOL9850");
        Assert.Equal("--source-format auto read this text as fixed form, which ignores what lies past column 72: "
            + $"1 line (line 8, '{past}') has program text there that is not part of the program. If the text is written in "
            + "fixed form, state it with --source-format fixed, which draws no warning; --source-format free reads what "
            + "lies there.", note.Message);
        Assert.Equal((7, 72), (note.Location!.Value.Line, note.Location.Value.Column));
    }

    [Fact]
    public void TheDroppedLines_AreCountedOnce_InOneWarning()
    {
        var note = Assert.Single(CheckUnderAuto(Commented(Past("           DISPLAY \"A\"", "UPON CONSOLE"),
            Past("           DISPLAY \"B\"", "UPON CONSOLE"))).Diagnostics, d => d.Code == "COBOL9850");
        Assert.Contains("2 lines (the first is line 8, 'UPON CONSOLE') have", note.Message, StringComparison.Ordinal);
    }

    [Fact] // the silence of a stated format is the standard's (§2023:6.3.1)
    public void AStatedFixedForm_DropsThePositionsPastMarginR_WithoutAWord()
    {
        CompilerDriver.Result result = CheckUnderAuto(Commented(Past("           DISPLAY \"SHORT\"", "UPON CONSOLE")),
            format: InitialReferenceFormat.Fixed);

        Assert.Equal(CompilerDriver.Outcome.Success, result.Status);
        Assert.DoesNotContain(result.Diagnostics, d => d.Code == "COBOL9850");
    }

    [Theory] // commentary and card numbers are no statement
    [InlineData("*> a floating comment")]
    [InlineData("00010001")]
    public void CommentaryPastMarginR_IsNotReported(string past)
        => Assert.DoesNotContain(CheckUnderAuto(Commented(Past("           DISPLAY \"SHORT\"", past))).Diagnostics,
            d => d.Code == "COBOL9850");

    [Fact] // a tag that recurs is the file's identification column (MarginRCut)
    public void ARecurringTag_IsNotReported()
        => Assert.DoesNotContain(CheckUnderAuto(Commented(Past("           DISPLAY \"A\"", "PAYROLL"),
            Past("           DISPLAY \"B\"", "PAYROLL"))).Diagnostics, d => d.Code == "COBOL9850");

    [Fact] // a token cut in two has its own warning (COBOL6688), and one cut is named once
    public void ACutInsideAToken_IsNamedOnce()
    {
        CompilerDriver.Result result = CheckUnderAuto(Commented("           DISPLAY".PadRight(71) + "AB"));

        Assert.Single(result.Diagnostics, d => d.Code == "COBOL6688");
        Assert.DoesNotContain(result.Diagnostics, d => d.Code == "COBOL9850");
    }

    [Fact] // the compiler never reads a false >>IF branch (§2023:7.3.16.4 GR3), so nothing of it is dropped
    public void ALineOfAnOmittedBranch_IsNotReported()
        => Assert.DoesNotContain(CheckUnderAuto(Commented("       >>IF 1 = 2",
            Past("           DISPLAY \"SHORT\"", "UPON CONSOLE"), "       >>END-IF")).Diagnostics,
            d => d.Code == "COBOL9850");

    [Fact] // library text is read by its own lines, and says for itself what was dropped
    public void LibraryText_SaysWhatItsOwnGuessedFixedFormDropped()
    {
        CompilerDriver.Result result = CheckUnderAuto(Commented("           COPY BOOK."),
            copybook: "      * fixed form\n" + Past("           DISPLAY \"SHORT\"", "UPON CONSOLE") + "\n");

        Assert.Equal(CompilerDriver.Outcome.Success, result.Status);
        var note = Assert.Single(result.Diagnostics, d => d.Code == "COBOL9850");
        Assert.EndsWith("BOOK.cpy", note.Location!.Value.FileName, StringComparison.Ordinal);
        Assert.Equal(1, note.Location.Value.Line);
    }

    private static CompilerDriver.Result CheckUnderAuto(string program, string? copybook = null,
        InitialReferenceFormat format = InitialReferenceFormat.Auto)
    {
        string dir = ScratchDirectory.Create("fmtauto_");
        try
        {
            string path = Path.Combine(dir, "p.cob");
            File.WriteAllText(path, program);
            if (copybook is not null) File.WriteAllText(Path.Combine(dir, "BOOK.cpy"), copybook);
            return CompilerDriver.Compile(new CompilerDriver.Options(path, EditionInfo.Of(2023), CheckOnly: true,
                SourceFormat: format, CopyPaths: [dir]), new RoslynBackend());
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    // ── library text ──────────────────────────────────────────────────────────────────────────────────────────

    private const string FixedCopybook = "000100 01  WS-FIXED PIC X(5) VALUE \"FIXED\".\n000200* its own comment\n";
    private const string FreeCopybook = "*> a free-form copybook\n01  WS-FREE PIC X(4) VALUE \"FREE\".\n";

    /// <summary>Each text is read by its own lines, so a program and the library text it copies may differ; library text
    /// whose lines read the same in both formats takes the format of the COPY statement (§2023:7.3.24.3 GR3).</summary>
    [Theory]
    [InlineData(true, FreeCopybook)]                          // fixed-form program, free-form library text
    [InlineData(false, FixedCopybook)]                        // free-form program, fixed-form library text
    [InlineData(true, "       01  WS-EITHER PIC X.\n")]
    [InlineData(false, "         01  WS-EITHER PIC X.\n")]
    [InlineData(true, "       01  WS-LONG PIC X(80) VALUE\n" + "           \"card\".\n")]
    public void LibraryText_IsReadByItsOwnLines(bool fixedProgram, string copybook)
    {
        string program = fixedProgram
            ? "      * a fixed-form program\n       IDENTIFICATION DIVISION.\n       PROGRAM-ID. P.\n"
              + "       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n       COPY BOOK.\n"
              + "       PROCEDURE DIVISION.\n           STOP RUN.\n"
            : "IDENTIFICATION DIVISION.\nPROGRAM-ID. P.\nDATA DIVISION.\nWORKING-STORAGE SECTION.\nCOPY BOOK.\n"
              + "PROCEDURE DIVISION.\n    STOP RUN.\n";

        Assert.Empty(ErrorsUnderAuto(program, copybook));
    }

    private static List<string> ErrorsUnderAuto(string program, string copybook)
    {
        string dir = ScratchDirectory.Create("fmtauto_");
        try
        {
            File.WriteAllText(Path.Combine(dir, "BOOK.cpy"), copybook);
            string path = Path.Combine(dir, "p.cob");
            File.WriteAllText(path, program);
            var diags = new DiagnosticBag();
            new FrontendDriver(new FrontendOptions
                { InitialFormat = InitialReferenceFormat.Auto, Edition = EditionInfo.Of(2023), CopySearchPaths = [dir] })
                .Parse(path, diags);
            return [.. diags.Diagnostics.Where(d => d.Severity == Editions.Diagnostics.DiagnosticSeverity.Error).Select(d => d.Message)];
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
