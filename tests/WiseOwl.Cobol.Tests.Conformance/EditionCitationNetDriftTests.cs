// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>Diagnostics whose citation is chosen by edition, compiled from their suite refusals: each names the rule of
/// the edition in force, and at COBOL-85 no later edition.</summary>
public sealed class EditionCitationNetDriftTests
{
    /// <summary>⛔ A MESSAGE THAT CITES BOTH A 1985 RULE AND A 2023 CLAUSE PASSES THE NET (a 1985 citation beside it is a way out), yet
    /// one arm of it can still name only the later edition: COBOL2318's switch-mnemonic arm, COBOL1639's unreserved-word arm and
    /// COBOL0862's START NOT EQUAL arm did. The net cannot tell such an arm from a message that quotes 2023 on purpose, so each arm that note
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

    /// <summary>⛔ COBOL2318's alphabet-name arm is edition-chosen in its prefix as well as its suffix: COBOL-85's class condition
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

    /// <summary>⛔ USE BEFORE REPORTING naming no report group cites the rule of the edition in force: §1985:XIII.4.9.3 SR2,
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
