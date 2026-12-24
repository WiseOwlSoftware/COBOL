// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.Json;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>How the suite's in-process runner compares an output with the expected one (DESIGN-conformance-suite.md §3.3): the cases
/// of <c>conformance-suite/harness/normalization-fixture.json</c>, to which the self-test of <c>run.py</c> holds the other runner.</summary>
public sealed class OutputComparisonTests
{
    private static JsonElement[] Fixture(string population)
    {
        using var doc = JsonDocument.Parse(File.ReadAllText(Path.Combine(SuiteManifest.Root, "harness", "normalization-fixture.json")));
        JsonElement[] cases = [.. doc.RootElement.GetProperty(population).EnumerateArray().Select(c => c.Clone())];
        Assert.NotEmpty(cases);
        return cases;
    }

    [Fact]
    public void Normalize_MakesOfEachCaseTheTextTheFixtureStates() =>
        Assert.All(Fixture("cases"), c => Assert.Equal(c.GetProperty("normalized").GetString(), CutRunner.Normalize(c.GetProperty("input").GetString()!)));

    [Theory]
    [InlineData("exact")]
    [InlineData("result-lines")]
    public void Difference_JudgesEachComparisonAsTheFixtureStates(string comparison)
    {
        OutputComparison kind = comparison == "exact" ? OutputComparison.Exact : OutputComparison.ResultLines;
        Assert.All(Fixture("comparisons"), c =>
        {
            string? why = ConformanceSuiteRunner.Difference(CutRunner.Normalize(c.GetProperty("expected").GetString()!),
                CutRunner.Normalize(c.GetProperty("actual").GetString()!), "x.out", kind);
            Assert.True(why is null == c.GetProperty(comparison).GetBoolean(), $"{c.GetProperty("name").GetString()}: {why ?? "it holds"}");
        });
    }
}
