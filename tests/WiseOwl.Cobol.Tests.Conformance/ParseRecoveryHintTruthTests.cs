// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using Xunit;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// The parse-error recovery hints say only what is TRUE. A hint keyed on a word's spelling would win
/// the message wherever the parse happens to fail at that word, and each such hint would claim a limitation the compiler
/// does not have: <c>MOVE 1 SET X TO 2</c> (MOVE lacks its TO) answered "This SET form may not be supported",
/// <c>MOVE 1 SEARCH …</c> "SEARCH statement may not be fully supported", and <c>EVALUATE X ALSO ALSO X …</c>
/// "EVALUATE with ALSO (multi-subject) may not be fully supported". Those hints do not exist, so each row is refused
/// with no "may not be" claim. The misplaced-scope-terminator hint (ISO §2023:14.5.3.2: an explicit scope terminator closes
/// the most recent unterminated statement having its statement-name) is keyed on the token TYPE and on the statement
/// rules the ATN says can match it: END-SEARCH inside SEARCH ALL has its matching statement, so the hint is silent; an
/// END-IF or END-SEARCH outside any IF or SEARCH names the statement it lacks; and a user-defined word spelled END-…
/// is no terminator, so it is never told it lacks a statement named after its spelling.
/// </summary>
public sealed class ParseRecoveryHintTruthTests
{
    [Theory]
    [InlineData("PBHT01", "MOVE 1 SET W-N TO 2")]
    [InlineData("PBHT02", "MOVE 1 SEARCH T-E WHEN T-E (IX) = \"A\" DISPLAY 1 END-SEARCH")]
    [InlineData("PBHT03", "EVALUATE W-N ALSO ALSO W-N WHEN 1 ALSO 2 DISPLAY 1 END-EVALUATE")]
    [InlineData("PBHT04", "SEARCH ALL T-E END-SEARCH")]
    [InlineData("PBHT05", "SEARCH T-E END-SEARCH")]
    [InlineData("PBHT06", "MOVE 1 END-FLAG")]
    public void ARefusedStatement_IsNeverToldItsConstructIsUnsupported_OrUnmatched(string pid, string statement)
    {
        var (ok, diagnostics) = EditionHarness.Compile(Program(pid, statement), 2023);
        Assert.False(ok, $"{pid}: '{statement}' is outside its general format, and it compiled");
        EditionHarness.AssertNoDiagnostic(diagnostics, "may not be");
        EditionHarness.AssertNoDiagnostic(diagnostics, "COBOL0306");
    }

    /// <summary>
    /// A literal whose text spells a verb after a period is a literal, not a paragraph name run into a statement: no COBOL
    /// word can carry a period (ISO §2023:8.3.2.1), so the deleted COBOL0304 hint, keyed on a token's text containing ".MOVE"
    /// and its siblings, could only ever fire on a literal or a PICTURE string, and there it was false.
    /// </summary>
    [Theory]
    [InlineData("PBHT21", "MOVE W-N \"A.MOVE\"")]
    [InlineData("PBHT22", "GO TO \"PARA.PERFORM\"")]
    public void ALiteralSpellingPeriodVerb_IsNeverToldAParagraphPeriodIsMissing(string pid, string statement)
    {
        var (ok, diagnostics) = EditionHarness.Compile(Program(pid, statement), 2023);
        Assert.False(ok, $"{pid}: '{statement}' is outside its general format, and it compiled");
        EditionHarness.AssertNoDiagnostic(diagnostics, "COBOL0304");
        EditionHarness.AssertNoDiagnostic(diagnostics, "paragraph name");
        EditionHarness.AssertNoDiagnostic(diagnostics, "qualified reference");
    }

    /// <summary>An explicit scope terminator terminates "the most-recently preceding unterminated statement having the
    /// statement-name for which that scope terminator is defined" (ISO §2023:14.5.3.2 GR1), so one written where no such
    /// statement is unterminated draws COBOL0306 naming the statement it lacks, ONCE, on the fault's one report. The
    /// rows from PBHT13: where the parse's prediction looks past the terminator (a
    /// statement follows it), the report reads the rules open at the terminator off a re-simulation of the parse, and
    /// that reading must not count every statement rule a statement may BEGIN with there as open, nor the IF a terminator has
    /// just completed (PBHT16), or the terminator would find its statement and draw a bare COBOL0001.</summary>
    [Theory]
    [InlineData("PBHT11","MOVE 1 TO W-N END-IF", "END-IF appears without a matching IF statement.")]
    [InlineData("PBHT12", "MOVE 1 TO W-N END-SEARCH", "END-SEARCH appears without a matching SEARCH statement.")]
    [InlineData("PBHT13", "MOVE 1 TO W-N END-IF MOVE 2 TO W-N.", "END-IF appears without a matching IF statement.")]
    [InlineData("PBHT14", "MOVE 1 TO W-N END-IF.", "END-IF appears without a matching IF statement.")]
    [InlineData("PBHT15", "ADD 1 TO W-N ON SIZE ERROR DISPLAY \"X\" END-IF.", "END-IF appears without a matching IF statement.")]
    [InlineData("PBHT16", "IF W-N = 0 IF W-N = 1 DISPLAY \"A\" END-IF END-IF END-IF.", "END-IF appears without a matching IF statement.")]
    [InlineData("PBHT17", "DISPLAY \"A\" END-PERFORM DISPLAY \"B\".", "END-PERFORM appears without a matching PERFORM statement.")]
    [InlineData("PBHT18", "IF W-N = 0 MOVE 1 TO W-N END-ADD MOVE 2 TO W-N.", "END-ADD appears without a matching ADD statement.")]
    public void AScopeTerminatorOutsideItsStatement_NamesTheStatement(string pid, string statement, string message)
    {
        var (ok, diagnostics) = EditionHarness.Compile(Program(pid, statement), 2023);
        Assert.False(ok, $"{pid}: '{statement}' closes a statement that is not open, and it compiled");
        Assert.Equal(["COBOL0306"], Codes(diagnostics));
        EditionHarness.AssertHasDiagnostic(diagnostics, message);
    }

    /// <summary>COBOL0306 gives the rule of the edition in force that leaves the terminator with no statement. END-PERFORM after a PERFORM
    /// statement that names a procedure: §1985:VI.6.21.3 SR1 "if procedure-name-1 is specified, imperative-statement-1 and the
    /// END-PERFORM phrase must not be specified", and from COBOL-2002 the general format of PERFORM, whose Format 1 has no END-PERFORM. Any
    /// other terminator, and an END-PERFORM with no such PERFORM before it in its sentence: the rule of explicit scope termination.</summary>
    [Theory]
    [InlineData("PBHR01", "PERFORM MAIN-PARA VARYING W-N FROM 1 BY 1 UNTIL W-N > 1 END-PERFORM", true)]
    [InlineData("PBHR02", "PERFORM MAIN-PARA END-PERFORM", true)]
    [InlineData("PBHR03", "PERFORM MAIN-PARA W-N TIMES DISPLAY \"A\" END-PERFORM DISPLAY \"B\"", true)]
    [InlineData("PBHR04", "PERFORM MAIN-PARA THRU MAIN-PARA END-PERFORM", true)]
    [InlineData("PBHR05", "IF W-N = 0 PERFORM MAIN-PARA DISPLAY \"A\" END-PERFORM END-IF", true)]
    [InlineData("PBHR06", "PERFORM MAIN-PARA PERFORM W-N TIMES DISPLAY \"A\" END-PERFORM END-PERFORM", true)]
    [InlineData("PBHR07", "PERFORM W-N TIMES PERFORM MAIN-PARA END-PERFORM END-PERFORM", false)]
    [InlineData("PBHR08", "PERFORM W-N TIMES DISPLAY \"A\" END-PERFORM END-PERFORM", false)]
    [InlineData("PBHR09", "PERFORM MAIN-PARA. DISPLAY \"A\" END-PERFORM", false)]
    [InlineData("PBHR10", "PERFORM MAIN-PARA END-IF", false)]
    public void AnUnownedTerminator_CitesTheRuleOfTheEditionInForce(string pid, string statement, bool namesAProcedure)
    {
        foreach (var (edition, perform, scope) in new[]
                 {
                     (85, "(§1985:VI.6.21.3 SR1)", "(§1985:IV.6.4.3)"),
                     (2002, "(ISO §2002:14.8.27.1)", "(ISO §2002:14.4.2.1)"),
                     (2014, "(ISO §2014:14.9.27.1)", "(ISO §2014:14.5.2.1)"),
                     (2023, "(ISO §2023:14.9.28.2)", "(ISO §2023:14.5.3.2)"),
                 })
        {
            var (ok, diagnostics) = EditionHarness.Compile(Program(pid, statement), edition);
            Assert.False(ok, $"{pid}: '{statement}' closes a statement that is not open, and it compiled at {edition}");
            Assert.Equal(["COBOL0306"], Codes(diagnostics));
            EditionHarness.AssertHasDiagnostic(diagnostics, namesAProcedure ? "names a procedure" : "most recently preceding");
            EditionHarness.AssertHasDiagnostic(diagnostics, namesAProcedure ? perform : scope);
        }
    }

    /// <summary>A sentence's last statement "is terminated by a separator period" (ISO §2023:14.5.1), so a section or
    /// paragraph header written after a statement with no period between draws COBOL0307 "A period may be missing",
    /// once, on the fault's FIRST report, at depth 0 and inside an open statement alike.
    /// The parse fails there as a failed prediction, whose report carries no expected set, so the hint would speak only on
    /// the recovery's repeat at the same token, and the one-report-per-fault rule drops that repeat: the commonest
    /// COBOL syntax error would draw a bare COBOL0001. Each row pins the report kind its fault takes: the header is
    /// the token the sentence's statement loop cannot take ("unexpected"), after nested statements (PBHT37) as at depth 0, and
    /// in a section exactly as in a division without sections.</summary>
    [Theory]
    [InlineData("PBHT31", "MOVE 1 TO W-N", "S2 SECTION.", "unexpected 'SECTION'")]
    [InlineData("PBHT32", "DISPLAY \"X\"", "S2 SECTION.", "unexpected 'SECTION'")]
    [InlineData("PBHT33", "ADD 1 TO W-N", "S2 SECTION.", "unexpected 'SECTION'")]
    [InlineData("PBHT34", "COMPUTE W-N = W-N + 1", "P2.", "unexpected 'P2'")]
    [InlineData("PBHT35", "STOP RUN", "P2.", "unexpected 'P2'")]
    [InlineData("PBHT36", "IF W-N = 0 MOVE 1 TO W-N", "S2 SECTION.", "unexpected 'SECTION'")]
    [InlineData("PBHT37", "IF W-N = 0 DISPLAY \"A\" ELSE IF W-N = 2 DISPLAY \"B\" END-IF DISPLAY \"C\"", "S2 SECTION.",
        "unexpected 'SECTION'")]
    // a context-sensitive word is a legal paragraph-name, so this header IS the next sentence: the
    // negative of PBHT42, whose IGNORING is followed by a LOCK no paragraph header takes
    [InlineData("PBHT38", "CONTINUE", "IGNORING.", "unexpected 'IGNORING'")]
    public void AMissingSeparatorPeriod_IsNamedOnTheFaultsOneReport(string pid, string statement, string header, string report)
    {
        var (ok, diagnostics) = EditionHarness.Compile($"""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. {pid}.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01 W-N PIC 9(4) VALUE 0.
                   PROCEDURE DIVISION.
                   S1 SECTION.
                   P1.
                       {statement}
                   {header}
                       STOP RUN.

            """, 2023);
        Assert.False(ok, $"{pid}: '{statement}' lacks the period that ends its sentence, and it compiled");
        Assert.Equal(["COBOL0307"], Codes(diagnostics));
        EditionHarness.AssertHasDiagnostic(diagnostics, $"{report}. A period may be missing");
    }

    /// <summary>A statement whose last operand is optional takes no header for it. <c>STOP RUN</c>, <c>STOP RUN WITH ERROR STATUS</c> and <c>GOBACK WITH NORMAL</c> may each end with a
    /// value, which the header after a forgotten period would be read as. A paragraph header is a name and a period (ISO §2023:14.4.3), a section header has SECTION after its name
    /// (§2023:14.2.1); a paragraph-name of digits is one where the program performs it. GOBACK and EXIT PROGRAM take a value only after RETURNING. In both reference formats, and at 85, whose
    /// area A shows the header.</summary>
    [Theory]
    [InlineData("STOP RUN", 85, 2002, 2014, 2023)]
    [InlineData("EXIT PROGRAM", 85, 2002, 2014, 2023)]
    [InlineData("STOP RUN WITH ERROR STATUS", 2002, 2014, 2023)]
    [InlineData("GOBACK", 2002, 2014, 2023)]
    [InlineData("GOBACK WITH NORMAL", 2023)]
    public void AHeaderAfterAStatementWithoutItsPeriod_IsNotItsOperand(string statement, params int[] editions)
    {
        foreach (int edition in editions)
            foreach (var (header, name) in new[] { ("P2.", "P2"), ("S2 SECTION.\n       P3.", "S2"), ("100.", "100") })
                foreach (bool free in edition == 85 ? new[] { false } : [false, true])
                {
                    var (ok, diagnostics) = CompileValueHost(statement, "       " + header, edition, free);
                    Assert.False(ok);
                    Assert.Equal(["COBOL0307"], Codes(diagnostics));
                    EditionHarness.AssertHasDiagnostic(diagnostics, $"'{name}'. A period may be missing at the end of the previous sentence");
                }
    }

    /// <summary>The value on a line of its own is the value where the program declares the word as data, since one word is of one type in a source element (ISO §2023:8.3.2.2), where the word is the
    /// register RETURN-CODE, and where it is a number no PERFORM names. A word nothing declares, on the statement's own line, is reported by its name.</summary>
    [Fact]
    public void AValueOnTheNextLine_IsTheValue()
    {
        foreach (string value in new[] { "W-N.", "RETURN-CODE.", "16." })
            foreach (bool free in new[] { false, true })
            {
                var (ok, diagnostics) = CompileValueHost("STOP RUN", "           " + value, 2023, free);
                Assert.True(ok, value + ": " + string.Join(" | ", diagnostics));
            }
        var (accepted, undefined) = CompileValueHost("STOP RUN W-NN.", "       P2.", 2023, free: false);
        Assert.False(accepted);
        Assert.Equal(["COBOL1639"], Codes(undefined));
    }

    private static (bool Ok, IReadOnlyList<Diagnostic> Diagnostics) CompileValueHost(string statement, string next, int edition, bool free)
    {
        string source = $"""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. PBHTVAL.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01 W-N PIC 9(4) VALUE 0.
                   PROCEDURE DIVISION.
                   S1 SECTION.
                   P1.
                       IF W-N = 1 PERFORM {(next.Contains("100", StringComparison.Ordinal) ? "100" : "P1")}.
                       {statement}
            """.ReplaceLineEndings("\n") + "\n" + next + "\n           CONTINUE.\n";
        return EditionHarness.Compile(free ? string.Join('\n', source.Split('\n').Select(l => l.TrimStart())) : source, edition,
            format: free ? InitialReferenceFormat.Free : InitialReferenceFormat.Fixed);
    }

    /// <summary>A COMPLETE statement followed by a word its general formats do not print there is that statement written
    /// with an unprinted phrase, a bracket's second alternative, a repeated phrase or a phrase out of its sequence
    /// (ISO §2023:5.2.1), and the diagnostic says so: COBOL2269 naming the statement, never "A period may be missing". The hint must not blame punctuation wherever the word could ALSO be a paragraph-name (<c>WRITE R IGNORING
    /// LOCK.</c>: <c>. IGNORING</c> parses, and only the LOCK after it fails), so the period must let the whole next
    /// sentence follow before it is called missing. The statement named is the one whose own syntax prints the word
    /// (PBHT44: the IF of a second ELSE, not the DISPLAY before it) when its format prints the word AFTER a statement it
    /// holds, the nested statement itself when the enclosing format prints it only before one (PBHT47-50: the
    /// operators of an IF's condition), and a SET format is named SET (PBHT45).</summary>
    [Theory]
    [InlineData("PBHT41", "MOVE 1 TO W-N ROUNDED", "MOVE", "ROUNDED")]
    [InlineData("PBHT42", "CONTINUE IGNORING LOCK", "CONTINUE", "IGNORING")]
    [InlineData("PBHT43", "ADD 1 TO W-N ROUNDED ROUNDED", "ADD", "ROUNDED")]
    [InlineData("PBHT44", "IF W-N = 1 DISPLAY \"A\" ELSE DISPLAY \"B\" ELSE DISPLAY \"C\" END-IF", "IF", "ELSE")]
    [InlineData("PBHT45", "SET IX UP BY 1 DOWN BY 1", "SET", "DOWN")]
    [InlineData("PBHT46", "IF W-N = 1 MOVE 1 TO W-N ROUNDED END-IF", "MOVE", "ROUNDED")]
    // a token the enclosing statement prints only BEFORE the statement it holds (its condition's operators) is not the
    // enclosing statement's to end before: the nested statement is the one that ended.
    [InlineData("PBHT47", "IF W-N = 1 MOVE 1 TO W-N > 2 END-IF", "MOVE", ">")]
    [InlineData("PBHT48", "PERFORM UNTIL W-N = 1 MOVE 1 TO W-N > 2 END-PERFORM", "MOVE", ">")]
    [InlineData("PBHT49", "EVALUATE W-N WHEN 1 MOVE 1 TO W-N = 2 END-EVALUATE", "MOVE", "=")]
    [InlineData("PBHT50", "IF W-N = 1 MOVE 1 TO W-N AND W-N END-IF", "MOVE", "AND")]
    [InlineData("PBHT51", "MOVE 1 TO W-N > 2", "MOVE", ">")]
    public void AStatementFollowedByAPhraseItsFormatDoesNotPrint_NamesTheStatement_NotAMissingPeriod(
        string pid, string statement, string named, string near)
    {
        var (ok, diagnostics) = EditionHarness.Compile(Program(pid, statement), 2023);
        Assert.False(ok, $"{pid}: '{statement}' writes a phrase its format does not print there, and it compiled");
        Assert.Equal("COBOL2269", Codes(diagnostics).First());
        EditionHarness.AssertHasDiagnostic(diagnostics, $"unexpected '{near}'. The {named} statement ends before this token: "
            + $"no general format of {named} prints it after what is written");
        EditionHarness.AssertNoDiagnostic(diagnostics, "A period may be missing");
    }

    private static string[] Codes(IEnumerable<Diagnostic> diagnostics) =>
        [.. diagnostics.SelectMany(d => Regex.Matches(d.ToString(), @"\bCOBOL\d{4}\b").Select(m => m.Value))];

    private static string Program(string pid, string statement) => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. {pid}.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 W-N PIC 9(4) VALUE 0.
        01 END-FLAG PIC 9.
        01 T.
           05 T-E PIC X OCCURS 5 ASCENDING KEY T-E INDEXED BY IX.
        PROCEDURE DIVISION.
        MAIN-PARA.
            {statement}
            STOP RUN.

        """;
}
