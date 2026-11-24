// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.RepoDrift;

/// <summary>
/// ⛔ THE COPY AND REPLACE STATEMENTS SHARE ONE OPERAND READER AND ONE MATCHER, AND LIBRARY TEXT IS FOUND IN ONE PLACE
/// (kb/Work PB2324; DESIGN-architecture-review §8.3, R0-0029). The text-manipulation stage was one 1,874-line type that
/// located library text, parsed both statements, read and screened their operands and applied the replacing action. It is
/// five types now, and these facts keep the seams where the extract put them: the text stage probes and reads library
/// text only through <c>CopyTextLocator</c>; the replacing action (§2023:7.2.3.4 GR9, §2023:7.2.4.4 GR8) is written once,
/// in <c>ReplacingMatcher</c>, and the operand pairs are read once, in <c>ReplacingOperandReader</c>, and BOTH statements
/// ask both, so COPY REPLACING and REPLACE can never disagree about what an operand is or what matches.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class CopyProcessorBoundaryDriftTests
{
    private static readonly string Preprocessor = TestRepo.Src("WiseOwl.Cobol.Frontend", "Preprocessor");

    private static IEnumerable<(string File, string Text)> PreprocessorSources()
        => Directory.EnumerateFiles(Preprocessor, "*.cs", SearchOption.TopDirectoryOnly)
            .Select(f => (Path.GetFileName(f), File.ReadAllText(f)));

    /// <summary>A code line (not a comment) of <paramref name="text"/> that matches <paramref name="pattern"/>.</summary>
    private static bool InCode(string text, Regex pattern)
        => text.Split('\n').Any(l => !l.TrimStart().StartsWith("//", StringComparison.Ordinal) && pattern.IsMatch(l));

    [Fact]
    public void LibraryText_IsProbedAndReadOnlyByTheLocator()
    {
        var probe = new Regex(@"\.(?:LocateFile|DirectoryExists|FileExists|ReadSourceText)\(", RegexOptions.Compiled);
        var sites = PreprocessorSources().Where(s => InCode(s.Text, probe)).Select(s => s.File).Order(StringComparer.Ordinal).ToList();
        Assert.True(sites.SequenceEqual(["CopyTextLocator.cs"]),
            $"the text stage probes or reads the host's files at [{string.Join(", ", sites)}]: where library text is and its read "
            + "are CopyTextLocator's (kb/Work PB2324), the one place the DOC-A.1-40 library search is written");
    }

    [Theory]
    [InlineData("ApplyReplacements", "ReplacingMatcher.cs")]
    [InlineData("ForbiddenIn", "ReplacingMatcher.cs")]
    [InlineData("ParseReplacingOperands", "ReplacingOperandReader.cs")]
    [InlineData("ScreenOperandPair", "ReplacingOperandReader.cs")]
    [InlineData("FindCopybook", "CopyTextLocator.cs")]
    [InlineData("ApplyReplaceStatements", "ReplaceStatementProcessor.cs")]
    [InlineData("FindStatementKeyword", "StatementCursor.cs")]
    public void EachTextManipulationRule_IsDeclaredInItsOneType(string member, string owner)
    {
        var declaration = new Regex(@"^\s*(?:private|internal|public)\s+(?:static\s+)?[\w<>?\[\], .]+\s" + member + @"\(",
            RegexOptions.Multiline);
        var declaring = PreprocessorSources().Where(s => declaration.IsMatch(s.Text)).Select(s => s.File).ToList();
        Assert.True(declaring.SequenceEqual([owner]),
            $"{member} is declared in [{string.Join(", ", declaring)}], expected [{owner}] (kb/Work PB2324): a second declaration "
            + "is a second copy of the rule the next fix will miss");
    }

    [Theory]
    [InlineData("CopyProcessor.cs")]
    [InlineData("ReplaceStatementProcessor.cs")]
    public void BothStatements_ReadTheirOperandsAndReplaceThroughTheSharedTypes(string statement)
    {
        string text = File.ReadAllText(Path.Combine(Preprocessor, statement));
        Assert.True(InCode(text, new Regex(@"\bParseReplacingOperands\(")) && InCode(text, new Regex(@"\bApplyReplacements\(")),
            $"{statement} no longer reads its operands with ReplacingOperandReader.ParseReplacingOperands and applies them with "
            + "ReplacingMatcher.ApplyReplacements (kb/Work PB2324): COPY REPLACING and REPLACE share one reader and one matcher");
    }
}
