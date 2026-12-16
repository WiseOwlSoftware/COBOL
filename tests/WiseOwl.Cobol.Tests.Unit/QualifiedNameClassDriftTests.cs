// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>ISO §2023:8.4.2.2.3 SR1's uniqueness obligation covers EVERY user-defined name, and it is
/// enforced per name class with no class (index-names included) left undone. <see cref="QualifiedNameClasses"/> names the
/// resolution of each §2023:8.4.2.2.2 qualified-name format; this test holds it to the standard's own format list, in
/// both directions — so a name class added later cannot arrive unrouted.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class QualifiedNameClassDriftTests
{
    private static readonly Regex FormatHeading =
        new(@"^Format \d+ \((qualified-[a-z-]+)\):\s*$", RegexOptions.Compiled);

    /// <summary>The §2023:8.4.2.2.2 formats as the standard prints them.</summary>
    private static List<string> SpecFormats()
    {
        string[] lines = File.ReadAllLines(TestRepo.Specs("ISO_COBOL_2023.md"));
        int start = Array.FindIndex(lines, l => l.StartsWith("###### 8.4.2.2.2 General format", StringComparison.Ordinal));
        Assert.True(start >= 0, "specs/ISO_COBOL_2023.md has no §2023:8.4.2.2.2 heading — the scan measured nothing");
        var formats = new List<string>();
        for (int i = start + 1; i < lines.Length && !lines[i].StartsWith("###### ", StringComparison.Ordinal); i++)
            if (FormatHeading.Match(lines[i]) is { Success: true } m) formats.Add(m.Groups[1].Value);
        Assert.True(formats.Count >= 8, $"§2023:8.4.2.2.2 yielded only {formats.Count} formats — the scan measured nothing");
        return formats;
    }

    [Fact]
    public void EveryPrintedQualifiedNameFormat_HasExactlyOneRow()
    {
        var spec = SpecFormats();
        var rows = QualifiedNameClasses.All.Select(r => r.Format).ToList();
        Assert.True(rows.Distinct(StringComparer.Ordinal).Count() == rows.Count, "a format has two rows");
        var missing = spec.Except(rows, StringComparer.Ordinal).ToList();
        var extra = rows.Except(spec, StringComparer.Ordinal).ToList();
        Assert.True(missing.Count == 0 && extra.Count == 0,
            $"QualifiedNameClasses disagrees with ISO §2023:8.4.2.2.2 — unrouted: [{string.Join(", ", missing)}]; not "
            + $"in the standard: [{string.Join(", ", extra)}]. Route each qualified-name format's references through "
            + "ONE resolution that counts candidates (§2023:8.4.2.2.3 SR1), and name it here (kb/Work PB919).");
    }
}
