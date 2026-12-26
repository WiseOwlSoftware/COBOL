// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.Json;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>The in-process runner writes the adapter's names over the placeholders of a test's source as <c>run.py</c> does
/// (DESIGN-conformance-suite.md §3.3): both are held to <c>conformance-suite/harness/implementor-names-fixture.json</c>.</summary>
public sealed class SuiteImplementorNamesTests
{
    /// <summary>The words are those of the shared fixture, no fewer and no more: a word one runner replaces and the other leaves makes one
    /// test two programs.</summary>
    [Fact]
    public void Placeholders_AreThoseOfTheSharedFixture()
    {
        using var fixture = JsonDocument.Parse(File.ReadAllText(
            TestRepo.At("conformance-suite", "harness", "implementor-names-fixture.json")));
        Assert.Equal(fixture.RootElement.GetProperty("placeholders").EnumerateArray().Select(p => p.GetString()!).Order(StringComparer.Ordinal),
            SuiteImplementorNames.Placeholders.Order(StringComparer.Ordinal));
    }

    /// <summary>Every case of the shared fixture: its source with each placeholder replaced, or refused.</summary>
    [Fact]
    public void Substitute_HoldsTheSharedFixture()
    {
        using var fixture = JsonDocument.Parse(File.ReadAllText(
            TestRepo.At("conformance-suite", "harness", "implementor-names-fixture.json")));
        foreach (JsonElement c in fixture.RootElement.GetProperty("cases").EnumerateArray())
        {
            string name = c.GetProperty("name").GetString()!;
            var names = c.GetProperty("implementor-names").EnumerateObject()
                .ToDictionary(n => n.Name, n => n.Value.GetString()!, StringComparer.Ordinal);
            string? got;
            try
            {
                got = SuiteImplementorNames.Substitute(c.GetProperty("input").GetString()!,
                    c.GetProperty("source-format").GetString()!, names);
            }
            catch (ArgumentException)
            {
                got = null;
            }
            string? expected = c.TryGetProperty("output", out JsonElement output) ? output.GetString() : null;
            Assert.True(expected == got, $"{name}: {got ?? "refused"}");
        }
    }
}
