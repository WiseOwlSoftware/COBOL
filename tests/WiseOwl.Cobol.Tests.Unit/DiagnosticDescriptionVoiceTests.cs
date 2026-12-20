// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Editions.Diagnostics;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// A DESCRIPTOR'S TEXT IS PUBLISHED. <c>docs/DIAGNOSTICS.md</c> renders a descriptor's description, the diagnostics
/// reference generates each page's summary from the description, the COBOL-85 message and the reason COBOL-85 has no such
/// rule, and for a declined element the description is the message itself. So each states the rule and what draws the
/// code, in the current state: no work-register note, no compiler type or member, no source line, no design-document
/// pointer, no account of what the compiler used to do, no maintainer marker, and another diagnostic named by its code
/// rather than its descriptor name (kb/Work PB7376).
/// Maintainer prose belongs in the descriptor's doc comment, which is not published.
/// </summary>
public sealed partial class DiagnosticDescriptionVoiceTests
{
    /// <summary>The marks of prose written for the compiler's maintainers.</summary>
    [GeneratedRegex(@"kb/Work|[⛔⚠⭐]|\b[A-Z][a-z]+(?:[A-Z][a-z0-9]*)+\.[A-Z][A-Za-z]+\b|\bline \d{2,}\b|_DESIGN|\bDESIGN(?:\.md| §)|"
        + @"VERSION_CHANGE_REFERENCE|\bThe old (?:binders?|posture|acceptance|fall-throughs?)\b|\bused to (?:be|accept|fall|die|leave|REQUIRE|end)\b|"
        + @"\bUntil kb\b|\bsites? reports?\b|\(:\s|\bof \.")]
    private static partial Regex MaintainerProse();

    private static IEnumerable<(string Where, string Text)> PublishedTexts()
    {
        foreach (var d in DiagnosticCatalog.All)
        {
            yield return ($"{d.Code} {d.Id} description", d.Title);
            if (d.Title1985 is { } t85) yield return ($"{d.Code} {d.Id} 1985 message", t85);
            if (d.No1985Rule is { } none) yield return ($"{d.Code} {d.Id} no-1985-rule reason", none);
        }
    }

    [Fact]
    public void NoPublishedText_CarriesMaintainerProse()
    {
        var offences = new List<string>();
        foreach (var (where, text) in PublishedTexts())
            if (MaintainerProse().Match(text) is { Success: true } m)
                offences.Add($"{where}: '{m.Value}' in ...{Around(text, m.Index)}...");
        Assert.True(offences.Count == 0, "descriptor text written for the maintainers (move it to the doc comment):\n  "
            + string.Join("\n  ", offences));
    }

    /// <summary>Another diagnostic is named by its code: a reader of the reference finds COBOL1802, not
    /// open-norewind-organization.</summary>
    [Fact]
    public void ACrossReference_NamesTheCode_NotTheDescriptor()
    {
        var ids = DiagnosticCatalog.All.Select(d => d.Id).ToHashSet(StringComparer.Ordinal);
        var offences = new List<string>();
        foreach (var (where, text) in PublishedTexts())
            foreach (Match m in DescriptorName().Matches(text))
                if (!where.Contains($" {m.Value} ", StringComparison.Ordinal) && ids.Contains(m.Value))
                    offences.Add($"{where}: names '{m.Value}'");
        Assert.True(offences.Count == 0, "a descriptor name used as a cross-reference:\n  " + string.Join("\n  ", offences));
    }

    [GeneratedRegex(@"(?<![\w-])[a-z0-9]+(?:-[a-z0-9]+){2,}(?![\w-])")]
    private static partial Regex DescriptorName();

    private static string Around(string text, int at) =>
        text.Substring(Math.Max(0, at - 40), Math.Min(text.Length, at + 60) - Math.Max(0, at - 40));
}
