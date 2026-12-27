// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Pipeline;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The reference formats PUSH directives save are one stack of the compilation group (ISO §2023:7.3.4 GR3, §2023:7.3.20.4 GR1):
/// a POP in one text restores what a PUSH in another saved (<see cref="SavedFormatFlow"/>).
/// </summary>
public sealed class SavedFormatFlowTests
{
    private static readonly SavedFormats Fixed = SavedFormats.Of([true]);
    private static readonly SavedFormats Free = SavedFormats.Of([false]);

    /// <summary>What a library text did, applied to what was saved before it: the restored ones go, its own stay; restoring more
    /// than is saved leaves none.</summary>
    [Fact]
    public void AChange_TakesTheRestoredOff_AndPutsItsOwnOn()
    {
        Assert.Equal(Fixed.Then(Free), new SavedFormatChange(1, Free).ApplyTo(Fixed.Then(Fixed)));
        Assert.Equal(SavedFormats.Empty, new SavedFormatChange(3, SavedFormats.Empty).ApplyTo(Fixed));
        Assert.True(new SavedFormatChange(0, SavedFormats.Empty).IsNone);
    }

    /// <summary>A chain of library texts, each copying the next, the last of which restores the one format saved before the
    /// first: the stages settle, whatever the depth, and the source text after it reads its own POP as finding nothing.</summary>
    [Theory]
    [InlineData(1)]
    [InlineData(2)]
    [InlineData(8)]
    public void APop_AnyNumberOfLibraryTextsDeep_RestoresTheSaveOfTheSourceText(int depth)
    {
        var texts = new Dictionary<string, string>();
        for (int i = 1; i < depth; i++) texts[$"T{i}.cpy"] = $"           COPY T{i + 1}.\n";
        texts[$"T{depth}.cpy"] = ">>POP SOURCE\n      * Fixed form.\n000100     DISPLAY \"LIBRARY\"\n";
        var warnings = Parse(texts, """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. PB8026U.
                   PROCEDURE DIVISION.
                   >>PUSH SOURCE
                   >>SOURCE FORMAT IS FREE
            COPY T1.
                   >>SOURCE FORMAT IS FREE
            >>POP SOURCE
            DISPLAY "STILL FREE"
            STOP RUN.
            """);
        Assert.Equal(["COBOL2297"], warnings);
    }

    /// <summary>Library text copied many times, each time saving one format: the source text restores each, and one more POP
    /// finds nothing.</summary>
    [Fact]
    public void EachInclusionOfOneText_SavesItsOwnFormat()
    {
        const int Times = 12;
        string source = "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. PB8026V.\n       PROCEDURE DIVISION.\n"
            + string.Concat(Enumerable.Repeat("           COPY T1.\n", Times))
            + string.Concat(Enumerable.Repeat("       >>SOURCE FORMAT IS FREE\nDISPLAY \"FREE\"\n>>POP SOURCE\n      * Fixed form.\n", Times))
            + "       >>POP SOURCE\n           STOP RUN.\n";
        Assert.Equal(["COBOL2297"], Parse(new() { ["T1.cpy"] = "       >>PUSH SOURCE\n" }, source));
    }

    /// <summary>A PUSH or POP of SOURCE in a false path saves or restores the format (ISO §2023:7.2.1 step 1: "SOURCE FORMAT directives in
    /// the false path shall be processed to correctly interpret input lines"), and the warning of an unsuccessful POP (§2023:7.3.20.4 GR2) says
    /// what the format did; another directive's PUSH or POP there is not processed.</summary>
    [Theory]
    [InlineData("PUSH SOURCE", "POP SOURCE", 0)]
    [InlineData("PUSH ALL", "POP SOURCE", 0)]
    [InlineData("PUSH TURN", "POP SOURCE", 1)]
    [InlineData("POP SOURCE", "PUSH SOURCE", 1)]
    [InlineData("POP ALL", "PUSH SOURCE", 0)]
    [InlineData("PUSH TURN", "POP TURN", 1)]
    [InlineData("PUSH ALL", "POP TURN", 1)]
    [InlineData("POP TURN", "PUSH TURN", 0)]
    public void APushOrPopOfSourceInAFalsePath_HasOneAnswer(string inFalsePath, string after, int unsuccessful)
    {
        string program = $"""
                   >>IF 1 = 2
                   >>{inFalsePath}
                   >>END-IF
                   >>{after}
            000100 IDENTIFICATION DIVISION.
            000200 PROGRAM-ID. PB8340U.
            000300 PROCEDURE DIVISION.
            000400     STOP RUN.
            """;
        var expected = Enumerable.Repeat("COBOL2297", unsuccessful);
        Assert.Equal(expected, Parse([], program));
        // The same lines as library text.
        string[] lines = program.Split('\n');
        Assert.Equal(expected, Parse(new() { ["T1.cpy"] = string.Join('\n', lines[..4]) + "\n" },
            "       COPY T1.\n" + string.Join('\n', lines[4..])));
    }

    /// <summary>An edition without the POP, PUSH or COBOL-WORDS directive refuses the line and says nothing of what it would restore or of
    /// where it may stand, whichever path it is in and whichever directive it names.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    public void BelowItsEdition_APopIsRefusedAndNoMore(int edition)
    {
        var diagnostics = new DiagnosticBag();
        string dir = ScratchDirectory.Create("pb8340_");
        try
        {
            string path = Path.Combine(dir, "pb8340.cob");
            File.WriteAllText(path, """
                       >>IF 1 = 2
                       >>POP SOURCE
                       >>END-IF
                       >>POP SOURCE
                       >>POP DEFINE
                       IDENTIFICATION DIVISION.
                       PROGRAM-ID. PB8340V.
                       PROCEDURE DIVISION.
                       >>POP COBOL-WORDS
                       >>PUSH COBOL-WORDS
                       >>COBOL-WORDS RESERVE "PB8340W"
                           STOP RUN.
                """);
            _ = new FrontendDriver(new FrontendOptions { InitialFormat = InitialReferenceFormat.Fixed, Edition = EditionInfo.Of(edition) }).Parse(path, diagnostics);
        }
        finally { ScratchDirectory.Remove(dir); }
        Assert.Equal(Enumerable.Repeat("COBOL0900", 6), diagnostics.Diagnostics.Select(d => d.Code));
    }

    /// <summary>The codes the front end reports of <paramref name="source"/>, which shall parse.</summary>
    private static IReadOnlyList<string> Parse(Dictionary<string, string> libraryTexts, string source)
    {
        string dir = ScratchDirectory.Create("pb8026_");
        try
        {
            foreach (var (name, text) in libraryTexts) File.WriteAllText(Path.Combine(dir, name), text);
            string path = Path.Combine(dir, "pb8026.cob");
            File.WriteAllText(path, source + "\n");
            var diagnostics = new DiagnosticBag();
            var tree = new FrontendDriver(new FrontendOptions
                { InitialFormat = InitialReferenceFormat.Fixed, Edition = EditionInfo.Of(2023), CopySearchPaths = [dir] }).Parse(path, diagnostics).Tree;
            Assert.True(tree is not null && !diagnostics.HasErrors, string.Join("\n", diagnostics.Diagnostics));
            return [.. diagnostics.Diagnostics.Select(d => d.Code)];
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
