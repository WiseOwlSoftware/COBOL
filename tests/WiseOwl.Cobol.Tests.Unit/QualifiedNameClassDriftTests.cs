// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>kb/Work PB919 — ISO §2023:8.4.2.2.3 SR1's uniqueness obligation covers EVERY user-defined name, and it was
/// enforced per name class with one class (index-names) never done. <see cref="QualifiedNameClasses"/> names the
/// resolution of each §2023:8.4.2.2.2 qualified-name format; these tests hold it to the standard's own format list, in
/// both directions, and hold each named member to existence — so a name class added later cannot arrive unrouted.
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

    [Fact]
    public void EveryRow_NamesAMemberThatExists()
    {
        const BindingFlags all = BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.Instance | BindingFlags.Static;
        var dead = QualifiedNameClasses.All
            .Where(r => r.Owner.GetMember(r.Member, all).Length == 0)
            .Select(r => $"{r.Format} → {r.Owner.Name}.{r.Member}")
            .ToList();
        Assert.True(dead.Count == 0, "a QualifiedNameClasses row names a member that does not exist: "
            + string.Join("; ", dead));
    }

    /// <summary>kb/Work PB6302 — every resolution a row names as a verdict site exists and hands its candidate set to the ONE
    /// §2023:8.4.2.2.3 SR1 verdict (<c>DataBinder.UniqueOrReportAmbiguous</c>): the report-group funnel and the sum-counter
    /// resolutions each counted their candidates and worded the ambiguity themselves, an error at every option setting and a
    /// citation of their own. The member's body is read from the compiler source (its declaration to its closing brace at member
    /// indentation), so a site that goes back to counting for itself fails here.</summary>
    [Fact]
    public void EveryVerdictSite_CallsTheOneVerdict()
    {
        var sites = QualifiedNameClasses.All.SelectMany(r => r.VerdictSites ?? []).ToList();
        Assert.True(sites.Count >= 3, $"only {sites.Count} verdict sites are registered — the scan measured nothing");
        string[] sources = new[] { TestRepo.Src("WiseOwl.Cobol.Compiler"), TestRepo.Src("WiseOwl.Cobol.Lowering"), TestRepo.Src("WiseOwl.Cobol.Backend.CSharp") }.SelectMany(d => Directory.EnumerateFiles(d, "*.cs", SearchOption.AllDirectories))
            .Where(f => !f.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}", StringComparison.Ordinal))
            .Select(File.ReadAllText).ToArray();
        const BindingFlags all = BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.Instance | BindingFlags.Static;
        var faults = new List<string>();
        foreach (var site in sites)
        {
            if (site.Owner.GetMember(site.Member, all).Length == 0)
            {
                faults.Add($"{site.Owner.Name}.{site.Member} does not exist");
                continue;
            }
            var declaration = new Regex(@"^    (?:public|internal|private)[^\r\n;=]*\b" + Regex.Escape(site.Member) + @"\(",
                RegexOptions.Multiline);
            var owner = new Regex(@"\b(?:class|record|struct)\s+" + Regex.Escape(site.Owner.Name) + @"\b");
            var bodies = sources
                .Where(text => owner.IsMatch(text))
                .Select(text => (Text: text, Match: declaration.Match(text)))
                .Where(t => t.Match.Success)
                .Select(t => t.Text[t.Match.Index..BodyEnd(t.Text, t.Match.Index)])
                .ToList();
            if (bodies.Count != 1)
                faults.Add($"{site.Owner.Name}.{site.Member}: {bodies.Count} declarations found in the compiler source");
            else if (!bodies[0].Contains("UniqueOrReportAmbiguous(", StringComparison.Ordinal))
                faults.Add($"{site.Owner.Name}.{site.Member} ({site.NameClass}) no longer calls DataBinder.UniqueOrReportAmbiguous");
        }
        Assert.True(faults.Count == 0, "a §2023:8.4.2.2.3 SR1 verdict site counts or words its own ambiguity (kb/Work PB6302): "
            + string.Join("; ", faults));

        static int BodyEnd(string text, int from)
        {
            var close = MemberClose.Match(text, from);
            return close.Success ? close.Index + close.Length : text.Length;
        }
    }

    /// <summary>A member's closing brace: four spaces of indentation on a line of its own.</summary>
    private static readonly Regex MemberClose = new(@"\r?\n    \}\r?\n", RegexOptions.Compiled);

    /// <summary>The index-name row's resolution returns a COUNTABLE set — the shape that makes SR1 enforceable.</summary>
    [Fact]
    public void IndexNameResolution_ReturnsTheCountedCandidateSet()
    {
        // The one store's since listing step 6b (kb/Work PB5932), its index-name table's since the decomposition's step 11 (kb/Work
        // PB6483): Identify answers the set it returns.
        var m = typeof(IndexNames).GetMethod("IndexCandidates", BindingFlags.NonPublic | BindingFlags.Instance);
        Assert.NotNull(m);
        Assert.Equal(typeof(NameCandidates<IndexDeclaration>?), m!.ReturnType);
    }
}
