// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.Json;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.RepoDrift;

/// <summary>⛔ NO RUN-TIME MESSAGE JOINS THE ONES THAT CITE ONLY THE 2023 STANDARD UNCOUNTED (kb/Work PB6712, PB4950's decision: "a
/// diagnostic cite the rule of the edition the program was compiled under"). The conformance suite's <c>EditionCitationNet</c> reads
/// the rendered text of compile-time diagnostics, so it never sees a message the run time builds, and a run-time message cited
/// §2023 at <c>--std 85</c> (the CALL of a program not found) without any test noticing. The run time has no edition, so a message
/// that must cite another edition's rule takes it from its call site (<c>ProgramTable.CallProgram</c>'s <c>notFoundRule</c>, chosen
/// by <c>EditionInfo.CiteRule</c> in the emitter). This ratchet counts, per runtime source file, the code lines holding a string
/// literal that names a §2023 clause: a file's count above its recorded one is a NEW message citing the 2023 rule alone (give it
/// its call site's edition, or, where the rule has no earlier counterpart, record the count here with the reason in the note that
/// owns the sweep); a count below it fails until the entry is lowered, so the file only shrinks. The counts are the open sweep of
/// the run-time half of PB6712, read from <c>runtime-message-2023-ratchet.json</c>; setting <c>WISEOWL_COBOL_RECORD_RUNTIME_RATCHET</c>
/// to a file path writes the measured counts there and asserts nothing.</summary>
[Trait("Sweep", "tree")]
public sealed class RuntimeMessageEditionRatchetDriftTests
{
    private static readonly TreeScope RuntimeSources = new(Under: ["src/WiseOwl.Cobol.Runtime/"], Kinds: [".cs"]);

    public const string RecordVariable = "WISEOWL_COBOL_RECORD_RUNTIME_RATCHET";

    private static string RatchetFile => TestRepo.At("tests", "WiseOwl.Cobol.Tests.RepoDrift", "runtime-message-2023-ratchet.json");

    /// <summary>The code lines of <paramref name="source"/> that hold a string literal naming a §2023 clause: the text before a
    /// line comment (a <c>//</c> outside a literal) is read, a whole-line comment is not.</summary>
    public static int Count2023Literals(IEnumerable<string> source) => source.Count(Has2023Literal);

    private static bool Has2023Literal(string line)
    {
        bool inString = false;
        int literalStart = -1;
        for (int i = 0; i < line.Length; i++)
        {
            char c = line[i];
            if (inString)
            {
                if (c == '\\') i++;
                else if (c == '"')
                {
                    if (line.AsSpan(literalStart, i - literalStart).Contains("§2023", StringComparison.Ordinal)) return true;
                    inString = false;
                }
            }
            else if (c == '"') { inString = true; literalStart = i + 1; }
            else if (c == '/' && i + 1 < line.Length && line[i + 1] == '/') return false;
        }
        // A literal still open at the end of the line (a raw or verbatim string) is read to the end.
        return inString && line.AsSpan(literalStart).Contains("§2023", StringComparison.Ordinal);
    }

    private static SortedDictionary<string, int> Measure()
    {
        var counts = new SortedDictionary<string, int>(StringComparer.Ordinal);
        foreach (string path in TrackedTree.Files(RuntimeSources))
        {
            int n = Count2023Literals(File.ReadAllLines(Path.Combine(TestRepo.Root, path)));
            if (n > 0) counts[path] = n;
        }
        return counts;
    }

    [Fact]
    public void ARuntimeFile_HoldsNoMoreMessagesCitingOnly2023ThanItsRecordedCount_AndNoFewer()
    {
        var measured = Measure();
        if (Environment.GetEnvironmentVariable(RecordVariable) is { Length: > 0 } target)
        {
            File.WriteAllText(target, JsonSerializer.Serialize(measured, new JsonSerializerOptions { WriteIndented = true }).ReplaceLineEndings("\n") + "\n");
            return;
        }
        var recorded = JsonSerializer.Deserialize<Dictionary<string, int>>(File.ReadAllText(RatchetFile))!;
        var problems = new List<string>();
        foreach (var (path, n) in measured)
            if (!recorded.TryGetValue(path, out int was)) problems.Add($"{path}: {n} line(s) cite a §2023 clause and the ratchet records none — a NEW run-time message citing only the 2023 rule");
            else if (n > was) problems.Add($"{path}: {n} line(s) where the ratchet records {was} — a NEW run-time message citing only the 2023 rule");
            else if (n < was) problems.Add($"{path}: {n} line(s) where the ratchet records {was} — lower the entry");
        foreach (var (path, _) in recorded)
            if (!measured.ContainsKey(path)) problems.Add($"{path}: no line cites a §2023 clause any more — remove the entry");
        Assert.True(problems.Count == 0,
            "the run time has no edition, so a message it builds that cites §2023 at --std 85 contradicts kb/Work PB4950's decision; take the "
            + $"citation from the call site (see ProgramTable.CallProgram's notFoundRule) — {RatchetFile}:\n  " + string.Join("\n  ", problems));
    }

    [Theory]
    [InlineData("throw new X(\"a (ISO §2023:14.9.4.4 GR3b)\");", true)]
    [InlineData("var s = $\"a {x} (ISO §2023:14.9.4.4 GR3b)\";", true)]
    [InlineData("throw new X(\"a (§1985:X.5.2.4 GR3)\");", false)]
    [InlineData("    // §2023:14.9.4.4 GR3b in a comment", false)]
    [InlineData("var s = \"a\"; // §2023:14.9.4.4 GR3b in a trailing comment", false)]
    [InlineData("var s = \"http://x §2023:14.9.4.4 GR3b\";", true)]
    public void TheCount_ReadsALiteralAndNeverAComment(string line, bool counted) =>
        Assert.Equal(counted ? 1 : 0, Count2023Literals([line]));
}
