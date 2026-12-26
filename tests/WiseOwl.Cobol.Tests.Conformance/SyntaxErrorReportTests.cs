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
