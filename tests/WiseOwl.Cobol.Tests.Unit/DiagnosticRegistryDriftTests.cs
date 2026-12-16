// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Editions.Diagnostics;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The P2.10 diagnostic-registry drift check (mirrors <c>ConstructRegistryDriftTests</c> /
/// <c>ReservedWordsDriftTests</c>): the first-class <see cref="DiagnosticCatalog"/> is THE source, so
/// (a) every descriptor's stable <see cref="DiagnosticDescriptor.Id"/> is unique and its code is unique outside the
/// deliberate split families, (b) every code the exception-checking PERFORM emits is a catalog descriptor, and (c) <c>docs/DIAGNOSTICS.md</c> is a RENDERED VIEW of the catalogue
/// (kb/Work PB3026, <c>scripts/rendered_views.py</c>): gitignored and never committed, because two pull requests that each
/// add a diagnostic would both rewrite it. This test is that view's render check: the catalogue must render one row per
/// descriptor. Render it: <c>pwsh scripts/gen-diagnostics-doc.ps1</c> (which runs this test with
/// <c>WISEOWL_COBOL_WRITE_DIAGNOSTICS_DOC=&lt;raw file&gt;</c> and places that file as the stamped view).
/// </summary>
[Trait("Sweep", "tree")]
public sealed class DiagnosticRegistryDriftTests
{
    /// <summary>Codes DELIBERATELY shared by multiple descriptors: the split families. Any other shared code is a
    /// collision — COBOL1535 has one descriptor, like every other code outside the split families.</summary>
    private static readonly string[] SharedCodes = ["COBOL0899", "COBOL1533"];

    [Fact]
    public void EveryDescriptor_HasUniqueId()
    {
        var dupes = DiagnosticCatalog.All
            .GroupBy(d => d.Id, StringComparer.Ordinal)
            .Where(g => g.Count() > 1)
            .Select(g => g.Key)
            .ToList();
        Assert.True(dupes.Count == 0, $"duplicate descriptor Id(s): [{string.Join(", ", dupes)}]");
    }

    /// <summary>No two descriptors may share a COBOL#### Code — one user-visible code, one meaning — except the
    /// deliberate split-code families (<see cref="SplitCodes"/>: many staged-loud descriptors share 0899/1533 by
    /// design). Id-uniqueness alone cannot catch a code collision (two kebab names, one code) — the shipped
    /// COBOL1573 collision class.</summary>
    [Fact]
    public void EveryDescriptor_HasUniqueCode_OutsideSplitFamilies()
    {
        var dupes = DiagnosticCatalog.All
            .Where(d => !SharedCodes.Contains(d.Code))
            .GroupBy(d => d.Code, StringComparer.Ordinal)
            .Where(g => g.Count() > 1)
            .Select(g => $"{g.Key} [{string.Join(", ", g.Select(d => d.Id))}]")
            .ToList();
        Assert.True(dupes.Count == 0, $"descriptor code collision(s): {string.Join("; ", dupes)}");
    }

    /// <summary>⛔ THE EXCEPTION-CHECKING (FORMAT-3) PERFORM'S CODES ARE ALL CATALOG DESCRIPTORS. The
    /// family COBOL1597-1617 was written as bare string literals at <c>ctx.Edition.Error("COBOL16nn", …)</c>,
    /// so the whole family had no catalogue row, no DIAGNOSTICS.md entry and no suppress key. Every code the
    /// binder emits has a descriptor (1598, 1602, 1603 and 1609 are reserved numbers no rule emits).</summary>
    [Fact]
    public void ExceptionCheckingPerformCodes_AreCatalogDescriptors()
    {
        string[] emitted =
        [
            "COBOL1597", "COBOL1599", "COBOL1600", "COBOL1601", "COBOL1604", "COBOL1605", "COBOL1606",
            "COBOL1607", "COBOL1608", "COBOL1610", "COBOL1611", "COBOL1612", "COBOL1613", "COBOL1614",
            "COBOL1615", "COBOL1616", "COBOL1617",
        ];
        var known = DiagnosticCatalog.All.Where(d => d.Severity == WiseOwl.Cobol.Editions.Diagnostics.DiagnosticSeverity.Error)
            .Select(d => d.Code).ToHashSet(StringComparer.Ordinal);
        Assert.All(emitted, code => Assert.True(known.Contains(code), $"{code} has no error-severity descriptor"));
    }

    [Fact]
    public void DiagnosticsDoc_RendersTheWholeCatalogue()
    {
        string rendered = RenderMarkdown();

        // The raw render, to the file the render script names: the script places it as the view, stamped, through the one
        // writer of a view (`rendered_views.py --write diagnostics`), so this test never writes docs/DIAGNOSTICS.md itself.
        if (Environment.GetEnvironmentVariable("WISEOWL_COBOL_WRITE_DIAGNOSTICS_DOC") is { Length: > 0 } rawRender)
        {
            File.WriteAllText(rawRender, rendered);
            return;
        }

        // The view is not compared with a copy on disk (a copy is not promised to be current, and is gitignored):
        // what can go wrong is the renderer, so each descriptor must come out as exactly one table row.
        string[] rows = rendered.Split('\n').Where(l => l.StartsWith("| ", StringComparison.Ordinal)).Skip(2).ToArray();
        Assert.Equal(DiagnosticCatalog.All.Count, rows.Length);
        Assert.All(DiagnosticCatalog.All, d =>
            Assert.Contains(rows, r => r.Contains($"| {Cell(d.Id)} |", StringComparison.Ordinal)));
    }

    /// <summary>Render the catalogue as the canonical <c>docs/DIAGNOSTICS.md</c> content.</summary>
    internal static string RenderMarkdown()
    {
        var sb = new StringBuilder();
        sb.Append("# WiseOwl COBOL diagnostics\n\n");
        sb.Append("> **Rendered view** of `src/WiseOwl.Cobol.Editions/Diagnostics/DiagnosticCatalog.cs` — gitignored, never committed or edited.\n");
        sb.Append("> Render: `pwsh scripts/gen-diagnostics-doc.ps1` (or `python scripts/rendered_views.py diagnostics`).\n\n");
        sb.Append("This catalogue is the first-class registry that replaced bare `COBOLnnnn` string literals\n");
        sb.Append("(rearch PHASE 02, P2.10). A **Code** may repeat across rows — the emitted number is byte-stable, the\n");
        sb.Append("stable **Id** is the identity. The `recognized-not-implemented` suppress key groups every\n");
        sb.Append("legal-but-deferred feature so it can be muted as a group: `cobol --suppress <code|id|key>` mutes every WARNING\n");
        sb.Append("a name names (an error is never muted; kb/Work PB2652). Scope: the edition band + the `COBOL0899`\n");
        sb.Append("split + the reused `COBOL1533`; the broader every-code→descriptor migration is the P7 follow-on.\n\n");
        sb.Append("| Code | Id | Severity | ISO § | Suppress key | Title |\n");
        sb.Append("| --- | --- | --- | --- | --- | --- |\n");
        foreach (var d in DiagnosticCatalog.All)
            sb.Append($"| {Cell(d.Code)} | {Cell(d.Id)} | {d.Severity} | {Cell(d.IsoSection)} "
                + $"| {Cell(d.ResolvedSuppressKey)} | {Cell(d.Title)} |\n");
        return sb.ToString();
    }

    /// <summary>Escape a markdown table cell (pipes + collapse any stray newlines).</summary>
    private static string Cell(string s) => s.Replace("|", "\\|").Replace("\r", "").Replace("\n", " ");
}
