// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.RepoDrift;

/// <summary>
/// ⛔ A LEVEL-NUMBER'S VALUE IS READ BY ONE READER, <c>LevelNumberCst.Value</c> (kb/Work PB6392). Seven stages parsed the
/// <c>levelNumber</c> token's text themselves and gave four answers for one spelling: 0, -1 or null when the parse failed, and one
/// compared the TEXT with "66" and "88", so <c>088</c> was a data entry to the edition gate and a condition-name to the binder. A
/// source that reads <c>levelNumber().GetText()</c> outside the reader writes that disagreement again; it asks the reader instead.
/// The level-number screen itself (<c>LevelNumberPass</c>) reads the token's spelling, not through <c>levelNumber()</c>, because the
/// spelling is its rule.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class LevelNumberReaderDriftTests
{
    private static readonly TreeScope Sources = new(Under: ["src/"], Kinds: [".cs"]);

    private static readonly Regex TextRead = new(@"\blevelNumber\(\)\??\.GetText\(\)", RegexOptions.Compiled);

    [Fact]
    public void NoSourceParsesALevelNumberText_OutsideTheReader()
    {
        var files = TrackedTree.Files(Sources)
            .Where(f => !f.EndsWith(".g.cs", StringComparison.Ordinal) && !f.Contains("/Generated/", StringComparison.Ordinal))
            .ToList();
        Assert.True(files.Count > 500, $"the source listing found only {files.Count} C# files; it is broken");
        var offenders = files
            .SelectMany(f => File.ReadLines(Path.Combine(TestRepo.Root, f)).Select((line, i) => (f, i, line)))
            .Where(x => !x.line.TrimStart().StartsWith("//", StringComparison.Ordinal) && TextRead.IsMatch(x.line))
            .Select(x => $"{x.f}:{x.i + 1}")
            .ToList();
        Assert.True(offenders.Count == 0, "a source reads a level-number's token text instead of asking LevelNumberCst.Value "
            + "(kb/Work PB6392):\n  " + string.Join("\n  ", offenders));
    }
}
