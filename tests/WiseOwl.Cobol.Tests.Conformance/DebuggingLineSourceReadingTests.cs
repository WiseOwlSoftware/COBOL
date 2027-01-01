// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using Xunit;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⭐ THE EXACT ERROR SET of the two COBOL-85 debugging-line shapes whose goldens can only assert that a diagnostic APPEARS
/// (<c>EditionHarness.AssertHasDiagnostic</c>; the wiseowl/diagnostics schema has no absent or exact form). §1985:VI.7.3 reads the
/// debugging lines of a unit without WITH DEBUGGING MODE as source too (COBOL7061); that reading must blame a
/// hidden line only for an error ON a hidden line, and must not ask again of a line COBOL7060 already refused. A revert of either
/// filter in <c>DebuggingLineSyntax.ReportBreakingTheProgramAsSource</c> adds a COBOL7061 these tests count.
/// </summary>
public sealed class DebuggingLineSourceReadingTests
{
    private static Diagnostic[] Errors(params string[] lines) => ErrorsAt(85, lines);

    private static Diagnostic[] ErrorsAt(int edition, params string[] lines) => ErrorsAt(EditionInfo.Of(edition), lines);

    private static Diagnostic[] ErrorsAt(EditionInfo edition, params string[] lines)
    {
        var (_, errors, _) = EditionHarness.CompileFull(string.Join(Environment.NewLine, lines) + Environment.NewLine, edition, format: InitialReferenceFormat.Fixed);
        return [.. errors];
    }

    /// <summary>A unit whose SOURCE-COMPUTER paragraph says <paramref name="mode"/>, a one-digit COUNTER, and <paramref name="body"/>
    /// as the procedure division's statements from line 001000 on (fixed form, each line its own sequence number).</summary>
    private static string[] Program(string mode, params string[] body) =>
    [
        "000100 IDENTIFICATION DIVISION.", "000200 PROGRAM-ID. PB7393.", "000300 ENVIRONMENT DIVISION.",
        "000400 CONFIGURATION SECTION.", $"000500 SOURCE-COMPUTER. COMPUTER-1{mode}.", "000600 OBJECT-COMPUTER. COMPUTER-1.",
        "000700 DATA DIVISION.", "000750 WORKING-STORAGE SECTION.", "000800 01  COUNTER PIC 9 VALUE 0.",
        "000850 PROCEDURE DIVISION.", "000900 P1.",
        .. body.Select((line, i) => $"{1000 + 100 * i:D6}{line}"),
    ];

    /// <summary>§1985:VI.7.3: "The content of a debugging line must be such that a syntactically correct program is formed with or
    /// without the debugging lines being considered as comment lines." Under WITH DEBUGGING MODE the D line completes `ADD 1`; read as a
    /// comment it leaves `ADD 1`, which no format of the ADD statement admits (§1985:VI.6.6.2; the binder's COBOL1689). The grammar
    /// parses that reading, so only the binder's syntax rules find it: COBOL7061 once, at the D line, naming COBOL1689.
    /// COBOL 2002 has no such rule, and the program as written is complete: no error there.</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2002)]
    public void ADebuggingLineThatCompletesAStatement_IsCobol7061At85Only(int edition)
    {
        var errors = ErrorsAt(edition, Program(" WITH DEBUGGING MODE",
            "     ADD 1", "D        TO COUNTER", "     DISPLAY COUNTER", "     STOP RUN."));
        if (edition == 2002)
        {
            Assert.Empty(errors);
            return;
        }
        var only = Assert.Single(errors);
        Assert.Contains("(13,", only.ToString());   // the D line (001100), the 13th line of the source
        Assert.Contains("error COBOL7061", only.ToString());
        Assert.Contains("COBOL1689", only.Message);
    }

    /// <summary>The converse direction: without the mode the D line is a comment and `ADD 1 TO COUNTER` stands complete; read as
    /// source, the D line's `ADD 1` has no TO or GIVING (COBOL1689 in that reading), so the program is COBOL7061 at 85, once, at the
    /// D line. At 2002 the D line is a comment and the program compiles.</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2002)]
    public void ADebuggingLineThatIsAnIncompleteStatement_IsCobol7061At85Only(int edition)
    {
        var errors = ErrorsAt(edition, Program("",
            "D    ADD 1", "     ADD 1 TO COUNTER", "     DISPLAY COUNTER", "     STOP RUN."));
        if (edition == 2002)
        {
            Assert.Empty(errors);
            return;
        }
        var only = Assert.Single(errors);
        Assert.Contains("(12,", only.ToString());
        Assert.Contains("error COBOL7061", only.ToString());
    }

    /// <summary>A debugging line that is a whole statement reads correctly both ways, with the mode and without: no error.</summary>
    [Theory]
    [InlineData(" WITH DEBUGGING MODE")]
    [InlineData("")]
    public void ADebuggingLineCompleteBothWays_IsAccepted(string mode) =>
        Assert.Empty(Errors(Program(mode, "     ADD 1 TO COUNTER", "D    DISPLAY COUNTER", "     STOP RUN.")));

    /// <summary>An error the program draws as written is its own, whichever reading: the other reading draws the same error at the
    /// same place, and that is no debugging-line fault. One error, COBOL1639 (§1985:IV.4.3.8: the reference identifies no item).</summary>
    [Fact]
    public void AnErrorBothReadingsDraw_IsNotADebuggingLineFault()
    {
        var errors = Errors(Program(" WITH DEBUGGING MODE",
            "     MOVE 1 TO NOPE", "D    DISPLAY COUNTER", "     STOP RUN."));
        var only = Assert.Single(errors);
        Assert.Equal("COBOL1639", only.Code);
    }

    /// <summary>A valid D line followed by a plain line that breaks a separator rule (the plain line's own COBOL2633): the valid
    /// debugging line is not blamed, so the one error is COBOL2633.</summary>
    [Fact]
    public void AValidDebuggingLine_IsNotBlamedForAnErrorOnAPlainLine()
    {
        var errors = ErrorsAt(EditionHarness.Strict(85),
            "000100 IDENTIFICATION DIVISION.", "000200 PROGRAM-ID. PB5990G.", "000300 ENVIRONMENT DIVISION.",
            "000400 CONFIGURATION SECTION.", "000500 SOURCE-COMPUTER. COMPUTER-1.", "000600 OBJECT-COMPUTER. COMPUTER-1.",
            "000700 PROCEDURE DIVISION.", "000800 P1.", "000900     DISPLAY \"START\".",
            "001000D    DISPLAY \"OK\".", "001100     DISPLAY \"A\"\"B\"'C'.", "001200     STOP RUN.");
        Assert.Single(errors);
        Assert.Equal("COBOL2633", errors[0].Code);
        Assert.DoesNotContain(errors, e => e.Code == "COBOL7061");
    }

    /// <summary>A D line before the end of OBJECT-COMPUTER in a unit without the mode is COBOL7060 once: it stays a comment in the
    /// as-source reading, so one cause draws one code. The line is no valid source where it stands, so a reading
    /// that took it as source would add COBOL7061.</summary>
    [Fact]
    public void AMisplacedDebuggingLine_IsReportedOnce_AsCobol7060()
    {
        var errors = Errors(
            "000100 IDENTIFICATION DIVISION.", "000200 PROGRAM-ID. PB5990E.", "000300D    DISPLAY \"X\".",
            "000400 ENVIRONMENT DIVISION.", "000500 CONFIGURATION SECTION.", "000600 SOURCE-COMPUTER. COMPUTER-1.",
            "000700 OBJECT-COMPUTER. COMPUTER-1.", "000800 PROCEDURE DIVISION.", "000900 P1.",
            "001000     DISPLAY \"END\".", "001100     STOP RUN.");
        Assert.Single(errors);
        Assert.Equal("COBOL7060", errors[0].Code);
        Assert.DoesNotContain(errors, e => e.Code == "COBOL7061");
    }
}
