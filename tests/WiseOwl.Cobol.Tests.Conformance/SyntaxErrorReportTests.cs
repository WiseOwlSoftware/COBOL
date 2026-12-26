// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>What one compile says of a source with syntax errors. ISO §2023:4.2.2 asks for the violations of the general formats to be
/// indicated, so each violation is named where it stands, a fault never hides the next one, and a list cut short says so.</summary>
public sealed class SyntaxErrorReportTests
{
    public static TheoryData<int> EveryEdition => [.. EditionHarness.Editions];

    private static IReadOnlyList<Diagnostic> Compile(string source, int edition)
        => EditionHarness.Compile(source, edition).Diagnostics;

    private static string[] Places(IEnumerable<Diagnostic> diagnostics)
        => [.. diagnostics.Where(d => d.IsError).OrderBy(d => d.Location!.Value.Line).ThenBy(d => d.Location!.Value.Column)
            .Select(d => $"{d.Code}@{d.Location!.Value.Line + 1}")];

    // ── The limit ──

    private static string FaultyMoves(int count) => $"""
               IDENTIFICATION DIVISION.
               PROGRAM-ID. LIMITP.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 A PIC X.
               01 B PIC X.
               PROCEDURE DIVISION.
               MAIN.
        {string.Join("\n", Enumerable.Repeat("           MOVE A B.", count))}
                   STOP RUN.

        """;

    /// <summary>A source with more syntax errors than are reported says that there are more, once, where the next one stands.</summary>
    [Theory, MemberData(nameof(EveryEdition))]
    public void SyntaxErrorsPastTheLimit_AreAnnounced(int edition)
    {
        var places = Places(Compile(FaultyMoves(CobolErrorListener.MaxErrors + 5), edition));
        Assert.Equal(CobolErrorListener.MaxErrors + 1, places.Length);
        Assert.Equal($"COBOL0314@{9 + CobolErrorListener.MaxErrors}", places[^1]);
        Assert.Single(places, p => p.StartsWith("COBOL0314", StringComparison.Ordinal));
    }

    /// <summary>A source with exactly as many syntax errors as are reported has no others to announce.</summary>
    [Theory, MemberData(nameof(EveryEdition))]
    public void AsManySyntaxErrorsAsTheLimit_AreAllReported(int edition)
    {
        var places = Places(Compile(FaultyMoves(CobolErrorListener.MaxErrors), edition));
        Assert.Equal(CobolErrorListener.MaxErrors, places.Length);
        Assert.DoesNotContain(places, p => p.StartsWith("COBOL0314", StringComparison.Ordinal));
    }

    // ── An integer that is no level-number ──

    /// <summary>A level-number is "a one-digit or two-digit number" (ISO §2023:8.3.2.2.13), so 123 after a data entry's clauses begins no
    /// entry and no period is missing before it: it is refused as no clause of the entry. The one-digit 5 may begin one.</summary>
    [Theory, MemberData(nameof(EveryEdition))]
    public void AnIntegerThatIsNoLevelNumber_DrawsNoMissingPeriod(int edition)
    {
        var diagnostics = Compile("""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. LEVELP.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01 A PIC X 123.
                   01 B PIC X VALEU 123.
                   01 C PIC X
                   05 D PIC X.
                   PROCEDURE DIVISION.
                   MAIN.
                       STOP RUN.

            """, edition);
        Assert.Equal(["COBOL1941@5", "COBOL1941@6", "COBOL0307@8"], Places(diagnostics));
        EditionHarness.AssertHasDiagnostic(diagnostics, "'123' is not a clause of the data description entry for 'A'");
        EditionHarness.AssertHasDiagnostic(diagnostics, "'VALEU' is not a clause of the data description entry for 'B'");
    }

    // ── A missing period before a sentence with a fault of its own ──

    /// <summary>The period missing after a paragraph-name is the fault, however near the sentence after it has one of its own.</summary>
    [Theory]
    [InlineData("IF A > 1 AND A < 9 AND A NOT = 5 AND A NOT = 6 AND (A < 9")]
    [InlineData("IF (A > 1 AND (A < 9)")]
    [InlineData("IF (A < 9")]
    public void AMissingPeriod_IsNamedHoweverNearTheNextFaultIs(string condition)
    {
        foreach (int edition in EditionHarness.Editions)
        {
            var places = Places(Compile($"""
                       IDENTIFICATION DIVISION.
                       PROGRAM-ID. PERIODP.
                       DATA DIVISION.
                       WORKING-STORAGE SECTION.
                       01 A PIC 9 VALUE 1.
                       PROCEDURE DIVISION.
                       MAIN
                           {condition}
                             DISPLAY "Y" END-IF.
                           STOP RUN.

                """, edition));
            Assert.Equal("COBOL0307@8", places[0]);
        }
    }

    // ── A comma decimal is one literal ──

    /// <summary>A comma that no space follows is no separator (ISO §2023:8.3.5 SR2), so 1,5 is one character-string: a clause that takes an
    /// integer refuses the whole literal, never the half of it after the comma.</summary>
    [Theory, MemberData(nameof(EveryEdition))]
    public void ACommaDecimal_IsRefusedWhole(int edition)
    {
        var diagnostics = Compile("""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. COMMAP.
                   ENVIRONMENT DIVISION.
                   CONFIGURATION SECTION.
                   SPECIAL-NAMES.
                       DECIMAL-POINT IS COMMA.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01 T.
                      05 X PIC X OCCURS 1,5 TIMES.
                   01 V PIC X(3) JUSTIFIED 1,5.
                   01 W PIC X(3) 1,5 JUSTIFIED.
                   PROCEDURE DIVISION.
                   MAIN.
                       PERFORM 1,5 TIMES DISPLAY "A" END-PERFORM.
                       STOP RUN.

            """, edition);
        Assert.Equal(["COBOL5506@10", "COBOL1941@11", "COBOL1941@12", "COBOL5506@15"], Places(diagnostics));
        Assert.All(diagnostics.Where(d => d.IsError), d => Assert.Contains("unexpected '1,5'.", d.Message, StringComparison.Ordinal));
        Assert.All(diagnostics.Where(d => d.Code == "COBOL5506"),
            d => Assert.Contains("The fixed-point numeric literal 1,5 is not expected here", d.Message, StringComparison.Ordinal));
        EditionHarness.AssertHasDiagnostic(diagnostics, "'1,5' is not a clause of the data description entry for 'V'");
    }

    /// <summary>One wrong operand is one error, whether or not the literal opens a run the recovery reads.</summary>
    [Theory, MemberData(nameof(EveryEdition))]
    public void ASignedOperandAnIntegerPositionRefuses_IsReportedOnce(int edition)
        => Assert.Equal(["6", "7", "8"], Places(Compile("""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. SIGNP.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01 T.
                      05 X PIC X OCCURS +1.5 TIMES.
                      05 Y PIC X OCCURS "A" TIMES.
                      05 Z PIC X OCCURS - 1 TIMES.
                   PROCEDURE DIVISION.
                   MAIN.
                       STOP RUN.

            """, edition)).Select(p => p.Split('@')[1]));

    // ── The entry after a refused run ──

    /// <summary>An entry of the SPECIAL-NAMES paragraph may begin with a word that is no reserved word (ISO §2023:12.3.7.2:
    /// device-name-1), and a refused run before it is not a reason to pass over its own fault.</summary>
    [Theory]
    [InlineData("FOO GLOBAL\n           CONSOLE IS 5", "COBOL1970@6 COBOL5506@7")]
    [InlineData("GLOBAL\n           CONSOLE IS 5", "COBOL1970@6 COBOL5506@7")]
    [InlineData("FOO BAR BAZ\n           CONSOLE IS 5", "COBOL1970@6 COBOL5506@7")]
    [InlineData("FOO GLOBAL CONSOLE IS 5\n", "COBOL1970@6 COBOL5506@6")]
    // the words after the refused one are its run's, not an entry's
    [InlineData("LOCAL FR IS \"fr-FR\"\n", "COBOL1970@6")]
    [InlineData("FOO GLOBAL\n           CONSOLE IS CRT-1", "COBOL1970@6")]
    public void TheEntryAfterARefusedRun_KeepsItsOwnFault(string entries, string expected)
    {
        foreach (int edition in EditionHarness.Editions)
            Assert.Equal(expected.Split(' '), Places(Compile($"""
                       IDENTIFICATION DIVISION.
                       PROGRAM-ID. ENTRYP.
                       ENVIRONMENT DIVISION.
                       CONFIGURATION SECTION.
                       SPECIAL-NAMES.
                           {entries}
                           SYSOUT IS OUT-1.
                       PROCEDURE DIVISION.
                       MAIN.
                           STOP RUN.

                """, edition)));
    }

    // ── The violations of a general format beside a syntax error ──

    /// <summary>A clause no format prints and an arithmetic statement no format prints are named beside a syntax error elsewhere in
    /// the source, each once.</summary>
    [Theory, MemberData(nameof(EveryEdition))]
    public void AFormatViolation_IsNamedBesideASyntaxError(int edition)
    {
        var places = Places(Compile("""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. BESIDEP.
                   ENVIRONMENT DIVISION.
                   INPUT-OUTPUT SECTION.
                   FILE-CONTROL.
                       SELECT F1 FOO ASSIGN TO "F1".
                   DATA DIVISION.
                   FILE SECTION.
                   FD F1.
                   01 R1 PIC X(10).
                   WORKING-STORAGE SECTION.
                   01 A PIC 9.
                   01 B PIC 9 VALEU 5.
                   01 C PIC 9 WIBBLE.
                   PROCEDURE DIVISION.
                   MAIN.
                       MOVE A B.
                       ADD 1 C.
                       ADD A GIVING C.
                       SUBTRACT 1 C.
                       DIVIDE A BY B.
                       DIVIDE A INTO B REMAINDER C.
                       STOP RUN.

            """, edition));
        Assert.Equal(["COBOL1970@6", "COBOL1941@13", "COBOL1941@14", "COBOL5506@17", "COBOL1689@18", "COBOL1689@19", "COBOL1689@20",
            "COBOL1689@21", "COBOL1689@22"], places.Where(p => p != "COBOL0307@13"));
    }

    /// <summary>A statement that a syntax error cut short is not judged: its missing phrase may be what the error hides.</summary>
    [Theory, MemberData(nameof(EveryEdition))]
    public void AStatementCutShortByASyntaxError_DrawsThatErrorAlone(int edition)
        => Assert.Single(Places(Compile("""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. CUTP.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01 C PIC 9.
                   PROCEDURE DIVISION.
                   MAIN.
                       ADD 1 = TO C.
                       STOP RUN.

            """, edition)));

    // ── A removed construct beside a declaration of its word ──

    /// <summary>With the removed constructs admitted, a program may declare a word the edition no longer reserves and still write the
    /// construct the word was reserved for: the construct draws the warning of its removal and no syntax error, whichever word of it
    /// the program declares.</summary>
    [Theory]
    [InlineData("AUTHOR", "COBOL0902", 2002)]
    [InlineData("AUTHOR", "COBOL0902", 2014)]
    [InlineData("AUTHOR", "COBOL0902", 2023)]
    [InlineData("INSTALLATION", "COBOL0902", 2023)]
    [InlineData("DATE-WRITTEN", "COBOL0902", 2023)]
    [InlineData("DATE-COMPILED", "COBOL0902", 2023)]
    [InlineData("SECURITY", "COBOL0902", 2023)]
    [InlineData("ALTER", "COBOL0810", 2002)]
    [InlineData("ALTER", "COBOL0810", 2014)]
    [InlineData("ALTER", "COBOL0810", 2023)]
    [InlineData("PROCEED", "COBOL0810", 2002)]
    [InlineData("PROCEED", "COBOL0810", 2023)]
    public void ARemovedConstruct_KeepsItsWarning_WhereTheProgramDeclaresItsWord(string word, string code, int edition)
    {
        string paragraph = code == "COBOL0902" ? $"{word}. TEXT." : "";
        string statement = code == "COBOL0810" ? "ALTER P1 TO PROCEED TO P2." : "CONTINUE.";
        var (ok, _, warnings) = EditionHarness.CompileFull($"""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. REMOVEDP.
                   {paragraph}
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01 {word} PIC X VALUE "A".
                   PROCEDURE DIVISION.
                   MAIN.
                       {statement}
                       DISPLAY {word}.
                   P1.
                       GO TO P3.
                   P2.
                       DISPLAY "2".
                   P3.
                       STOP RUN.

            """, edition, permissive: true);
        Assert.True(ok);
        Assert.Contains(warnings, w => w.Code == code);
    }

    /// <summary>The same of the words of the environment and data divisions' removed clauses.</summary>
    [Theory]
    [InlineData("LABEL", "", "", "LABEL RECORDS ARE STANDARD", 2002)]
    [InlineData("LABEL", "", "", "LABEL RECORDS ARE STANDARD", 2014)]
    [InlineData("LABEL", "", "", "LABEL RECORDS ARE STANDARD", 2023)]
    [InlineData("MEMORY", "MEMORY SIZE 10 WORDS", "", "", 2023)]
    [InlineData("WORDS", "MEMORY SIZE 10 WORDS", "", "", 2023)]
    [InlineData("SEGMENT-LIMIT", "SEGMENT-LIMIT IS 10", "", "", 2023)]
    [InlineData("MULTIPLE", "", "MULTIPLE FILE TAPE CONTAINS F1", "", 2023)]
    [InlineData("TAPE", "", "MULTIPLE FILE TAPE CONTAINS F1", "", 2023)]
    [InlineData("RERUN", "", "RERUN ON CHECKPOINT-1 EVERY 10 RECORDS OF F1", "", 2023)]
    [InlineData("EVERY", "", "RERUN ON CHECKPOINT-1 EVERY 10 RECORDS OF F1", "", 2023)]
    public void ARemovedClause_KeepsItsWarning_WhereTheProgramDeclaresItsWord(
        string word, string computer, string control, string file, int edition)
    {
        var (_, errors, warnings) = EditionHarness.CompileFull($"""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. REMOVEDC.
                   ENVIRONMENT DIVISION.
                   CONFIGURATION SECTION.
                   OBJECT-COMPUTER. XYZ {computer}.
                   INPUT-OUTPUT SECTION.
                   FILE-CONTROL.
                       SELECT F1 ASSIGN TO "F1".
                   {(control == "" ? "" : $"I-O-CONTROL. {control}.")}
                   DATA DIVISION.
                   FILE SECTION.
                   FD F1 {file}.
                   01 R1 PIC X(10).
                   WORKING-STORAGE SECTION.
                   01 {word} PIC X VALUE "A".
                   PROCEDURE DIVISION.
                   MAIN.
                       DISPLAY {word}.
                       STOP RUN.

            """, edition, permissive: true);
        Assert.Empty(errors);
        Assert.Contains(warnings, w => w.Code == "COBOL0902");
    }
}
