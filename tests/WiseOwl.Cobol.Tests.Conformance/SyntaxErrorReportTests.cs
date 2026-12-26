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
}
