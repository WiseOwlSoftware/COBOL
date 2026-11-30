// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Listing;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE LINE-ENTRY STAGE IS THE ONLY PLACE A TEXT BECOMES LINES (kb/Work PB1800). Before it, six places split or
/// indexed the raw text on their own, so a TAB (DOC-A.1-157), the terminator set (DOC-A.1-156), the 255-position
/// limit (§2023:6.1 SR3a) and the CCVS archive markers (PB1803) each had to be written into every splitter — and were
/// written into none. <c>PhysicalLines</c> reads lines; everything after it sees no tab and no CR LF, so a later
/// stage that spells <c>'\t'</c> or <c>'\r'</c> is dead code that looks like a rule, and a raw-text consumer that
/// splits on its own is the next place a determination is forgotten. Source-form guards, because no behavioral test
/// can see either: the code compiles and every golden passes.
/// <para><b>A column is a character position, never a string index (kb/Work PB1966).</b> A supplementary-plane character
/// is two UTF-16 units and one position (DOC-A.1-157), so <c>line[6]</c>, <c>line[7..72]</c> or <c>line.Length &gt; 72</c>
/// puts margin R, the indicator area and the free-form 255 limit early on a line that holds one. Every column read goes
/// through <c>FixedFormLine</c> and <c>CharacterPositions</c>.</para>
/// </summary>
[Trait("Sweep", "tree")]
public sealed class PhysicalLinesDriftTests
{
    private static readonly Regex TabOrCr = new(@"\\[rt]", RegexOptions.Compiled);

    private static IEnumerable<string> PipelineFiles()
    {
        foreach (string f in Directory.EnumerateFiles(TestRepo.Src("WiseOwl.Cobol.Frontend", "Preprocessor"), "*.cs"))
            if (Path.GetFileName(f) != "PhysicalLines.cs") yield return f;
        yield return TestRepo.Src("WiseOwl.Cobol.Frontend", "Parsing", "SeparatorRule.cs");
        yield return TestRepo.Src("WiseOwl.Cobol.Frontend", "Grammar", "Core", "CobolLexer.g4");
        // The WiseOwl.Cobol.Editions assembly reads the lines too: CompilerDirectiveLine.TryParse and the directive
        // catalogue take line text the line-entry stage produced (kb/Work PB4310 — the file carried a dead tab rule
        // and a live CR trim here, outside this population).
        foreach (string f in Directory.EnumerateFiles(TestRepo.Src("WiseOwl.Cobol.Editions"), "*.cs", SearchOption.AllDirectories))
            if (!IsBuildOutput(f)) yield return f;
    }

    private static bool IsBuildOutput(string file) =>
        file.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}")
        || file.Contains($"{Path.DirectorySeparatorChar}bin{Path.DirectorySeparatorChar}");

    private static IEnumerable<(string File, int Line, string Text)> CodeLines(string file)
    {
        string[] lines = File.ReadAllLines(file);
        for (int i = 0; i < lines.Length; i++)
        {
            string trimmed = lines[i].TrimStart();
            if (trimmed.StartsWith("//", StringComparison.Ordinal)) continue;   // a comment, /// included
            yield return (Path.GetRelativePath(TestRepo.Root, file), i + 1, lines[i]);
        }
    }

    [Fact] // No stage after the line-entry stage (the Editions assembly's directive parse included) has a tab or a CR rule: none survives it.
    public void NoPipelineStage_SpellsATabOrACarriageReturn()
    {
        var offenders = PipelineFiles().SelectMany(CodeLines).Where(l => TabOrCr.IsMatch(l.Text))
            .Select(l => $"{l.File}:{l.Line}: {l.Text.Trim()}").ToList();
        Assert.True(offenders.Count == 0,
            "A stage after PhysicalLines spells a tab or a carriage return. The line-entry stage expands every tab "
            + "(DOC-A.1-157) and takes CR LF to LF (DOC-A.1-156), so no later stage sees either — a rule for one is dead "
            + "code that reads like a determination. Put the determination in PhysicalLines. Offending sites:\n  "
            + string.Join("\n  ", offenders));
    }

    [Fact] // The raw text is split in ONE place; the reference-format walkers read PhysicalLine values.
    public void TheReferenceFormatWalkers_NeverSplitRawText()
    {
        // The §2023:6.5 conversion's files (kb/Work PB2328): the converter, the two classifiers and the builder they feed.
        string[] walkers = [.. new[] { "LogicalLineConverter.cs", "FixedFormConverter.cs", "FreeFormConverter.cs", "LogicalLineBuilder.cs" }
            .Select(f => Path.Combine(TestRepo.Src("WiseOwl.Cobol.Frontend", "Preprocessor"), f))];
        Assert.All(walkers, f => Assert.True(File.Exists(f), $"the walker file {f} is gone: name its successor here"));
        var offenders = walkers
            .SelectMany(CodeLines).Where(l => l.Text.Contains(".Split(", StringComparison.Ordinal)
                                              || l.Text.Contains(".Lines(", StringComparison.Ordinal)
                                              || l.Text.Contains("ReadAllLines", StringComparison.Ordinal))
            .Select(l => $"{l.File}:{l.Line}: {l.Text.Trim()}").ToList();
        Assert.True(offenders.Count == 0,
            "A reference-format walker splits text itself. Lines come from PhysicalLines.Read, once, at the entry — "
            + "that is what keeps the terminator set, the tab stops, the 255-position check and the archive-marker strip "
            + "single-sourced (kb/Work PB1800). Offending sites:\n  " + string.Join("\n  ", offenders));
    }

    [Fact] // One reader: the production code calls PhysicalLines.Read at exactly one site.
    public void PhysicalLinesRead_HasOneProductionCaller()
    {
        var callers = new List<string>();
        foreach (string file in Directory.EnumerateFiles(TestRepo.Src(), "*.cs", SearchOption.AllDirectories))
        {
            if (IsBuildOutput(Path.GetRelativePath(TestRepo.Src(), file)) || Path.GetFileName(file) == "PhysicalLines.cs") continue;
            callers.AddRange(CodeLines(file).Where(l => l.Text.Contains("PhysicalLines.Read(", StringComparison.Ordinal))
                .Select(l => $"{l.File}:{l.Line}"));
        }
        Assert.True(callers.Count == 1 && callers[0].Contains("LogicalLineConverter.cs", StringComparison.Ordinal),
            "PhysicalLines.Read has one production caller, the reference-format walker's entry "
            + "(NormalizeToFreeFormMapped). Callers found:\n  " + string.Join("\n  ", callers));
    }

    private static readonly Regex ColumnAsIndex = new(
        @"\[\s*(FixedFormLine\.)?(IndicatorColumn|SourceAreaStart|SourceAreaWidth|MarginR|SequenceAreaLength)\b"
        + @"|\.Length\s*[<>]=?\s*(FixedFormLine\.)?(IndicatorColumn|SourceAreaStart|MarginR|FreeFormMaxPositions|72|255)\b"
        + @"|AsSpan\(\s*(FixedFormLine\.)?(MarginR|SourceAreaStart)\b|\[(6|7)\]\s+(is|==|!=)",
        RegexOptions.Compiled);

    [Fact] // A column is a CHARACTER POSITION: no stage indexes a line, or compares its length, by a column number.
    public void NoPipelineStage_ReadsAColumnAsAStringIndex()
    {
        var files = PipelineFiles().Append(TestRepo.Src("WiseOwl.Cobol.Frontend", "Pipeline", "FrontendDriver.cs"))
            .Where(f => Path.GetFileName(f) is not ("FixedFormLine.cs" or "CharacterPositions.cs"));
        var offenders = files.SelectMany(CodeLines).Where(l => ColumnAsIndex.IsMatch(l.Text))
            .Select(l => $"{l.File}:{l.Line}: {l.Text.Trim()}").ToList();
        Assert.True(offenders.Count == 0,
            "A stage reads a fixed-form column, or the free-form 255-position limit, as a UTF-16 index. A position is one "
            + "CHARACTER (DOC-A.1-157, kb/Work PB1966): a supplementary-plane letter is two units and one position, so the "
            + "read lands early on any line holding one. Read the columns through FixedFormLine (sequence area, indicator, "
            + "program-text area, margin R) and count positions with CharacterPositions. Offending sites:\n  "
            + string.Join("\n  ", offenders));
    }

    // The one spelling of the rule (kb/Work PB6227): a surrogate test or a surrogate code unit in source.
    private static readonly Regex SurrogateRule = new(@"char\.Is(High|Low)?Surrogate|\\u[dD][89a-fA-F]", RegexOptions.Compiled);

    /// <summary>The two definitions of a character position, the front end's and the listing's, which references no project.</summary>
    private static readonly string[] PositionDefinitions = ["CharacterPositions.cs", "ListingPositions.cs"];

    [Fact] // kb/Work PB6227: no front-end or listing site re-derives a character position; each asks CharacterPositions or ListingPositions.
    public void NoListingSite_ReDerivesACharacterPosition()
    {
        var files = new[] { TestRepo.Src("WiseOwl.Cobol.Frontend"), TestRepo.Src("WiseOwl.Cobol.Listing"),
                            TestRepo.Src("WiseOwl.Cobol.Compiler", "Listing") }
            .SelectMany(d => Directory.EnumerateFiles(d, "*.cs", SearchOption.AllDirectories))
            .Where(f => !IsBuildOutput(f) && !PositionDefinitions.Contains(Path.GetFileName(f)));
        var offenders = files.SelectMany(CodeLines).Where(l => SurrogateRule.IsMatch(l.Text))
            .Select(l => $"{l.File}:{l.Line}: {l.Text.Trim()}").ToList();
        Assert.True(offenders.Count == 0,
            "A front-end or listing site decides on its own what a character position is (a valid surrogate pair is one, "
            + "kb/Work PB1966). Every listing column is a position the front end counted, so a second spelling drifts the caret, "
            + "the wrap and the HTML marks from it when the definition changes. Ask CharacterPositions (front end) or "
            + "ListingPositions (the Listing assembly and the compiler's listing builder). Offending sites:\n  "
            + string.Join("\n  ", offenders));
    }

    [Fact] // kb/Work PB6227: ListingPositions answers as CharacterPositions does, on every text of up to four of {X, space, high, low}.
    public void TheListingPositions_AreTheFrontEndsPositions()
    {
        char[] alphabet = ['X', ' ', '\uD801', '\uDC00'];
        var texts = new List<string> { "" };
        for (int length = 1; length <= 4; length++)
            texts.AddRange(texts.Where(t => t.Length == length - 1).SelectMany(t => alphabet.Select(c => t + c)).ToList());
        Assert.Equal(1 + 4 + 16 + 64 + 256, texts.Count);
        foreach (string text in texts)
        {
            Assert.Equal(CharacterPositions.Count(text), ListingPositions.Count(text));
            for (int position = 0; position <= text.Length + 1; position++)
                Assert.Equal(CharacterPositions.IndexAt(text, position), ListingPositions.IndexAt(text, position));
            for (int index = 0; index <= text.Length; index++)
                Assert.Equal(CharacterPositions.PositionAt(text, index), ListingPositions.PositionAt(text, index));
            for (int index = 0; index < text.Length; index++)
                Assert.Equal(CharacterPositions.UnitsAt(text, index), ListingPositions.UnitsAt(text, index));
        }
    }
}
