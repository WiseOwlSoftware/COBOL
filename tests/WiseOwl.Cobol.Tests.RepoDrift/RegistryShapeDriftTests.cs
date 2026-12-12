// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using System.Text.Json;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.RepoDrift;

/// <summary>
/// The REPOSITORY half of the registry-shape guard (kb/Work PB5230): the traceability inventory's store is one file per
/// rule, named by its rule-id (kb/Work PB5110), and every pin and baseline holds entries only, never a scalar summary
/// of them (DESIGN-landing-pipeline.md section 5.3). The construct catalogue's and the suite sidecars' shape stay in Unit's
/// <c>RegistryShapeDriftTests</c>.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class RegistryShapeDriftTests
{
    [Theory]
    [InlineData("inventory")]
    [InlineData("inventory-1985")]
    public void EveryInventoryFile_IsOneRule_NamedByItsRuleId(string directory)
    {
        string root = TestRepo.VersionMatrix(directory);
        if (!Directory.Exists(root)) return;   // an edition's store starts with no directory at all (inventory_store.py)
        var bad = new List<string>();
        foreach (string dir in Directory.EnumerateDirectories(root)) bad.Add($"{Path.GetFileName(dir)}/: a directory in the store");
        foreach (string file in Directory.EnumerateFiles(root))
        {
            string stem = Path.GetFileNameWithoutExtension(file);
            if (Path.GetExtension(file) != ".json") { bad.Add($"{Path.GetFileName(file)}: not a <rule-id>.json file"); continue; }
            using var doc = JsonDocument.Parse(File.ReadAllText(file));
            if (doc.RootElement.ValueKind != JsonValueKind.Object || !doc.RootElement.TryGetProperty("rule-id", out var id) || id.GetString() != stem)
                bad.Add($"{stem}.json: not one rule object whose rule-id is the file's name");
        }
        Assert.True(bad.Count == 0, $"{directory}/ is one file per rule: " + string.Join("; ", bad));
    }

    /// <summary>A top-level property of a pin that summarises its entries: a count, a total or a ceiling.</summary>
    private static readonly Regex ScalarSummary = new("^(count|total|ceiling)$|(Count|Ceiling|Total|_count|_total)$", RegexOptions.CultureInvariant);

    /// <summary>The pins and baselines a drift test or an audit compares the tree with: the architecture edges, the name
    /// table's two classifications, the citation baseline (one file per source), and every <c>*baseline*.json</c> under
    /// <c>scripts/</c> and the suite's baselines.</summary>
    private static IEnumerable<string> PinFiles()
    {
        yield return TestRepo.Docs("rearchitecture", "architecture-edges.json");
        yield return TestRepo.Tests("WiseOwl.Cobol.Tests.Unit", "Listing", "string-parameter-members.json");
        yield return TestRepo.Tests("WiseOwl.Cobol.Tests.Unit", "Listing", "name-comparisons.json");
        foreach (string f in Directory.EnumerateFiles(TestRepo.Scripts(), "*.json", SearchOption.AllDirectories))
            if (Path.GetFileName(f).Contains("baseline", StringComparison.OrdinalIgnoreCase)
                || f.Replace('\\', '/').Contains("/cite-resolve-baseline/", StringComparison.Ordinal))
                yield return f;
        string suite = TestRepo.At("conformance-suite", "baselines");
        if (Directory.Exists(suite))
            foreach (string f in Directory.EnumerateFiles(suite, "*.json")) yield return f;
    }

    /// <summary>A pin holds entries only (DESIGN-landing-pipeline.md section 5.4). A count, a total or a
    /// ceiling stored beside the entries is the one shape plain git merges wrongly: two branches each raise 135 to 136, git
    /// sees one identical edit, and the true count is 137. A ceiling is the number of entries, computed where it is read;
    /// a count the merged tree alone determines is a settler's (<c>scripts/settle.py</c>).</summary>
    [Fact]
    public void EveryPinAndBaseline_HoldsEntriesOnly()
    {
        var bad = new List<string>();
        int read = 0;
        foreach (string file in PinFiles())
        {
            using var doc = JsonDocument.Parse(File.ReadAllText(file));
            read++;
            if (doc.RootElement.ValueKind != JsonValueKind.Object) continue;
            foreach (JsonProperty p in doc.RootElement.EnumerateObject())
                if (p.Value.ValueKind == JsonValueKind.Number && ScalarSummary.IsMatch(p.Name))
                    bad.Add($"{Path.GetRelativePath(TestRepo.Root, file).Replace('\\', '/')}: `{p.Name}` = {p.Value}");
        }
        Assert.True(read > 3, $"the pin census read {read} file(s): the citation baseline's directory or the named pins are missing");
        Assert.True(bad.Count == 0, "a pin holds entries only, never a count beside them (kb/Work PB7083): " + string.Join("; ", bad));
    }
}
