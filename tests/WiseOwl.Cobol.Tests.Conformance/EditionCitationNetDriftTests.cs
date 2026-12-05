// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>The 1985 citation rule's own arithmetic (kb/Work PB4950), against planted diagnostics: a later-edition-only
/// citation fails under any code, and each of the three ways out (a 1985 citation beside it, the edition gate's words, a
/// descriptor's <see cref="DiagnosticDescriptor.No1985Rule"/>) passes.</summary>
public sealed class EditionCitationNetDriftTests
{
    [Fact]
    public void ALaterEditionOnlyCitation_Fails_AndEachWayOutPasses()
    {
        // A code with a 1985 rule: no descriptor of it records No1985Rule.
        string code = DiagnosticCatalog.All.First(d => !EditionCitationNet.Exempt.Contains(d.Code)).Code;
        string offence = $"prog.cob(1,8): error {code}: planted (ISO §2023:14.9.37.3 SR7)";
        Assert.Equal([offence], EditionCitationNet.Offences([offence]));
        Assert.Single(EditionCitationNet.Offences([$"prog.cob(1,8): warning {code}: planted (ISO/IEC 1989:2002 A.1.2.2 SR6)"]));

        // The 1985 citation beside it, or the 1989 amendment's.
        Assert.Empty(EditionCitationNet.Offences([$"prog.cob(1,8): error {code}: planted (ISO §2023:14.9.37.3 SR7; §1985:VI.6.22.3 SR1)"]));
        Assert.Empty(EditionCitationNet.Offences([$"prog.cob(1,8): error {code}: planted (ISO §1989:A.2.14.3 AR1)"]));
        // The edition gate's own words.
        Assert.Empty(EditionCitationNet.Offences(
            [$"prog.cob(1,8): error {code}: X requires COBOL-2002 (targeting COBOL-85) (ISO §2023:14.9.37.3 SR7)"]));
        // A descriptor that records why 1985 has no rule.
        string exempt = Assert.IsType<string>(EditionCitationNet.Exempt.Order(StringComparer.Ordinal).FirstOrDefault());
        Assert.Empty(EditionCitationNet.Offences([$"prog.cob(1,8): error {exempt}: planted (ISO §2023:14.9.37.3 SR7)"]));
    }

    /// <summary>The 2002 and 2014 arm (kb/Work PB5922): a citation of a later edition alone fails under a code the open sweep does not
    /// hold; its own edition's citation beside it, or the edition gate's words naming the edition, passes; a code the sweep holds passes
    /// until it leaves.</summary>
    [Fact]
    public void AtTwoThousandTwoAndFourteen_ALaterEditionOnlyCitation_Fails_AndEachWayOutPasses()
    {
        foreach (var (edition, later) in new[] { ("2002", "§2014:14.8.4.2 SR19"), ("2002", "§2023:14.9.4.3 SR22"), ("2014", "§2023:14.9.4.3 SR22") }) // citation-audit: example
        {
            string code = DiagnosticCatalog.All.Select(d => d.Code)
                .First(c => !EditionCitationNet.OpenSweep[edition].Contains(c));
            string offence = $"prog.cob(1,8): error {code}: planted (ISO {later})";
            Assert.Equal([offence], EditionCitationNet.OffencesAt([offence], edition));
            Assert.Empty(EditionCitationNet.OffencesAt([$"prog.cob(1,8): error {code}: planted (ISO {later}; §{edition}:14.8.4.2 SR19)"], edition)); // citation-audit: example
            Assert.Empty(EditionCitationNet.OffencesAt(
                [$"prog.cob(1,8): error {code}: X begins in COBOL-2023 (targeting COBOL-{edition}) (ISO {later})"], edition));
            if (EditionCitationNet.OpenSweep[edition].Order(StringComparer.Ordinal).FirstOrDefault() is { } open)
                Assert.Empty(EditionCitationNet.OffencesAt([$"prog.cob(1,8): error {open}: planted (ISO {later})"], edition));
        }
        // An older edition's citation is not this arm's offence: 2014 may cite the 2002 text it kept only beside its own.
        Assert.False(EditionCitationNet.CitesOnlyALaterEditionAt("prog.cob(1,8): error COBOL0001: planted (ISO §2002:14.8.4.2 SR19)", "2014")); // citation-audit: example
    }

    /// <summary>The open sweep only shrinks (kb/Work PB6118): every code it holds is a code of the catalog or of the front end's descriptors.</summary>
    [Fact]
    public void TheOpenSweep_HoldsOnlyCatalogCodes()
    {
        var codes = DiagnosticCatalog.All.Select(d => d.Code)
            .Concat(typeof(Frontend.Diagnostics.DiagnosticDescriptors).GetFields()
                .Where(f => f.FieldType == typeof(Frontend.Diagnostics.DiagnosticDescriptor))
                .Select(f => ((Frontend.Diagnostics.DiagnosticDescriptor)f.GetValue(null)!).Code))
            .ToHashSet(StringComparer.Ordinal);
        foreach (var (edition, open) in EditionCitationNet.OpenSweep)
            Assert.True(open.All(codes.Contains), $"{EditionCitationNet.SweepFile} at {edition} names a code the catalog has not: "
                + string.Join(", ", open.Where(c => !codes.Contains(c))));
    }

    /// <summary>A code whose descriptors record their 1985 rule (<see cref="DiagnosticDescriptor.Rule1985"/>, kb/Work PB5993): a
    /// message citing that rule passes, one citing another 1985 rule is mis-recorded, and one citing no 1985 rule is not this arm's.</summary>
    [Fact]
    public void ARecorded1985Rule_IsTheRuleTheMessageCites()
    {
        var (code, rules) = EditionCitationNet.Rules1985.OrderBy(p => p.Key, StringComparer.Ordinal).First();
        Assert.Empty(EditionCitationNet.MisRecorded([$"prog.cob(1,8): error {code}: planted ({rules[0]})"]));
        Assert.Single(EditionCitationNet.MisRecorded([$"prog.cob(1,8): error {code}: planted (§1985:XVII.9.9.9 SR99)"])); // citation-audit: example
        Assert.Empty(EditionCitationNet.MisRecorded([$"prog.cob(1,8): error {code}: planted (ISO §2023:14.9.37.3 SR7)"]));
    }

    /// <summary>A code whose every descriptor records that 1985 has no such rule (<see cref="DiagnosticDescriptor.No1985Rule"/>):
    /// a message at 85 that cites a 1985 rule contradicts it (kb/Work PB5993); one citing only the later rule does not, and a code
    /// that records its 1985 rule is not this arm's.</summary>
    [Fact]
    public void ANo1985RuleCode_CitingA1985Rule_IsContradicted()
    {
        string exempt = EditionCitationNet.Exempt.Order(StringComparer.Ordinal).First();
        Assert.Single(EditionCitationNet.Contradicted([$"prog.cob(1,8): error {exempt}: planted (§1985:X.4.5.3 SR2)"]));
        Assert.Empty(EditionCitationNet.Contradicted([$"prog.cob(1,8): error {exempt}: planted (ISO §2023:14.9.37.3 SR7)"]));
        string recorded = EditionCitationNet.Rules1985.Keys.Order(StringComparer.Ordinal).First();
        Assert.Empty(EditionCitationNet.Contradicted([$"prog.cob(1,8): error {recorded}: planted (§1985:X.4.5.3 SR2)"]));
    }

    /// <summary>⛔ A MESSAGE THAT CITES BOTH A 1985 RULE AND A 2023 CLAUSE PASSES THE NET (a 1985 citation beside it is a way out), yet
    /// one arm of it can still name only the later edition: COBOL2318's switch-mnemonic arm, COBOL1639's unreserved-word arm and
    /// COBOL0862's START NOT EQUAL arm did (kb/Work PB6712). The net cannot tell such an arm from a message that quotes 2023 on purpose, so each arm that note
    /// closed is pinned here: the refusal's rendered diagnostic at --std 85 names no later edition at all.</summary>
    [Theory]
    [InlineData("pb6712-switch-mnemonic-as-condition", "COBOL2318")]
    [InlineData("pb6712-address-unreserved-receiver", "COBOL1639")]
    [InlineData("pb6761-alphabet-name-as-condition", "COBOL2318")]
    [InlineData("pb6746-use-before-reporting-not-a-report-group", "COBOL0897")]
    [InlineData("pb6712-start-not-equal", "COBOL0862")]
    public void AnArmClosedByPb6712_CitesNoLaterEditionAt85(string id, string code)
    {
        var result = ConformanceSuiteRunner.CompileRefusal(SuiteManifest.Manifest.Refusals[id], "85");
        var lines = result.Errors.Concat(result.Warnings).Where(l => l.Contains(code, StringComparison.Ordinal)).ToList();
        Assert.NotEmpty(lines);
        Assert.All(lines, l =>
        {
            Assert.DoesNotContain("§2023", l, StringComparison.Ordinal);
            Assert.Contains("§1985:", l, StringComparison.Ordinal);
        });
    }

    /// <summary>⛔ COBOL2318's alphabet-name arm is edition-chosen in its prefix as well as its suffix (kb/Work PB6761): COBOL-85's class condition
    /// names a class-name only (§1985:VI.6.3.1.2), so the 85 text never says an alphabet-name forms a class condition, and it states what does.
    /// Every later edition's class condition takes an alphabet-name (§2002:8.8.4.1.3, §2014:8.8.4.1.3, §2023:8.8.4.4.2), and says so.</summary>
    [Theory]
    [InlineData("85", false)]
    [InlineData("2002", true)]
    [InlineData("2014", true)]
    [InlineData("2023", true)]
    public void AnAlphabetNameAsACondition_ClaimsAClassConditionOnlyWhereTheEditionHasOne(string edition, bool claims)
    {
        var result = ConformanceSuiteRunner.CompileRefusal(SuiteManifest.Manifest.Refusals["pb6761-alphabet-name-as-condition"], edition);
        string line = Assert.Single(result.Errors, l => l.Contains("COBOL2318", StringComparison.Ordinal));
        Assert.Equal(claims, line.Contains("forms a class condition", StringComparison.Ordinal));
        if (!claims) Assert.Contains("is no class-name", line, StringComparison.Ordinal);
    }

    /// <summary>⛔ USE BEFORE REPORTING naming no report group cites the rule of the edition in force (kb/Work PB6746): §1985:XIII.4.9.3 SR2,
    /// §2002:14.8.45.2 SR9, §2014:14.9.45.2 SR9, §2023:14.9.49.3 SR9.</summary>
    [Theory]
    [InlineData("85", "(§1985:XIII.4.9.3 SR2)")]
    [InlineData("2002", "(ISO §2002:14.8.45.2 SR9)")]
    [InlineData("2014", "(ISO §2014:14.9.45.2 SR9)")]
    [InlineData("2023", "(ISO §2023:14.9.49.3 SR9)")]
    public void AUseBeforeReportingNamingNoReportGroup_CitesTheRuleOfTheEdition(string edition, string cite)
    {
        var result = ConformanceSuiteRunner.CompileRefusal(SuiteManifest.Manifest.Refusals["pb6746-use-before-reporting-not-a-report-group"], edition);
        string line = Assert.Single(result.Errors, l => l.Contains("COBOL0897", StringComparison.Ordinal));
        Assert.EndsWith(cite, line.TrimEnd(), StringComparison.Ordinal);
    }
}
