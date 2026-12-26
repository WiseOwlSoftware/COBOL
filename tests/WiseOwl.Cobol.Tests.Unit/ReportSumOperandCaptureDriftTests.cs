// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A REPORT-SECTION CLAUSE OPERAND IS A WRITTEN REFERENCE.
/// <para><b>The bug this guard is shaped from.</b> Every value operand of the report section was captured with
/// <c>DataNameOperands.KeyReference</c> — the FILE-CONTROL key helper, which keeps the base word and the IN/OF
/// qualifiers and DROPS the subscript and the reference modifier — or, for the <c>UPON</c> operand, with the
/// even weaker <c>cobolWord()?.GetText() ?? GetText()</c> first-word reduction. The consequences were measured
/// on the base tree and are all four kinds of harm at once: <c>SUM WS-CELL(2)</c> compiled and then ABORTED the
/// process at the first GENERATE; <c>SUM WS-TXT(1:2)</c> silently summed the whole item; <c>UPON CFT</c> named a
/// control footing and totalled nothing; <c>UPON NOSUCH</c> named nothing at all and was accepted.</para>
/// <para><b>The invariant.</b> An addend written as identifier-1 is an ORDINARY IDENTIFIER (ISO §2023:8.4.3.1.2
/// Format 2, qualified-data-name-with-subscripts), so the capture keeps the WHOLE reference and the VALUE is
/// bound in the procedure phase through the one expression binder. Every <c>KeyReference</c> call in the report
/// binder therefore sits inside a NAMED capture helper that says which rules it screens, and the test below holds each
/// diagnostic to the rule it enforces.</para>
/// <para>⭐ IT CARRIES NO COPY OF THE RULES. The SR5 / SR7 sentences are re-read from
/// <c>specs/ISO_COBOL_2023.md</c> on every run (the <c>ControlClauseCitationDriftTests</c> pattern), so a
/// transcription repair flows through instead of going stale.</para>
/// </summary>
[Trait("Sweep", "tree")]
public sealed class ReportSumOperandCaptureDriftTests
{
    [Fact]   // The inherited-citation guard: the two new diagnostics must quote the rules they enforce, read
             // out of the spec on every run (CLAUDE.md rule 1's failure mode is INHERITING a clause number).
    public void SumOperandDiagnostics_CiteTheRulesTheyEnforce()
    {
        var rules = SumSyntaxRules();
        Assert.Contains("shall specify a numeric data item not defined in the report section", rules[5]);
        Assert.Contains("shall be the name of a detail", rules[7]);
        Assert.Contains("may be qualified only by a report-name", rules[7]);

        // Read the DESCRIPTORS, not their source text: the concatenation is already resolved, so a re-wrap of
        // the catalogue cannot make this guard pass or fail for the wrong reason.
        var sr5 = DiagnosticCatalog.ReportSumAddendNotNumeric;
        Assert.Equal("COBOL2045", sr5.Code);
        Assert.Contains(rules[5], sr5.Title);
        Assert.Contains("13.18.54.3", sr5.IsoSection);

        var sr7 = DiagnosticCatalog.ReportSumUponNotDetail;
        Assert.Equal("COBOL2046", sr7.Code);
        Assert.Contains(rules[7], sr7.Title);
        Assert.Contains("13.18.54.3", sr7.IsoSection);
    }

    /// <summary>The numbered syntax rules of §2023:13.18.54.3, read out of the spec transcription.</summary>
    private static Dictionary<int, string> SumSyntaxRules()
    {
        string[] lines = File.ReadAllLines(TestRepo.Specs("ISO_COBOL_2023.md"));
        int start = Array.FindIndex(lines, l => Regex.IsMatch(l, @"^#{2,6}\s+13\.18\.54\.3\b"));
        Assert.True(start >= 0, "§2023:13.18.54.3 is missing from specs/ISO_COBOL_2023.md — this guard must follow the clause.");
        int end = Array.FindIndex(lines, start + 1, l => Regex.IsMatch(l, @"^#{2,6}\s+13\.18\.54\.4\b"));
        Assert.True(end > start, "§2023:13.18.54.4 not found after §2023:13.18.54.3 — the heading shape changed.");

        var rules = new Dictionary<int, string>();
        foreach (string l in lines[start..end])
            if (Regex.Match(l, @"^(\d+)\\?\)\s+(.*)$") is { Success: true } m)
                rules[int.Parse(m.Groups[1].Value)] = m.Groups[2].Value.Trim();
        Assert.True(rules.Count >= 9,
            $"only {rules.Count} syntax rules parsed from §2023:13.18.54.3 — fix the scanner, do not lower the floor.");
        return rules;
    }
}
