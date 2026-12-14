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
/// of them (DESIGN-landing-pipeline.md section 5.4). The construct catalogue's and the suite sidecars' shape stay in Unit's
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

    /// <summary>THE PINS AND BASELINES, declared once beside this test: each file a drift test or an audit compares the
    /// tree with, by repository path, a path ending in <c>/</c> naming every <c>*.json</c> file under it. The PIN GROWTH
    /// audit (<c>scripts/pin_growth.py</c>) reads the same declaration, with the kind of each pin's entries.</summary>
    internal static readonly string PinsFile = TestRepo.Tests("WiseOwl.Cobol.Tests.RepoDrift", "pins.json");

    /// <summary>What a directory pin can name: the committed <c>*.json</c> files, of which <see cref="PinFiles"/> takes
    /// the ones under each directory the declaration names. The PIN GROWTH audit reads a directory pin the same way, as a
    /// prefix of the paths git tracks (<c>scripts/pin_growth.py</c>).</summary>
    private static readonly TreeScope PinDirectoryFiles = new(Under: [""], Kinds: [".json"]);

    /// <summary>The files a pin declaration (the text of <see cref="PinsFile"/>) names in the repository, and each declared
    /// path that names nothing: a file that does not exist, or a directory with no committed <c>*.json</c> file under
    /// it.</summary>
    internal static (List<string> Files, List<string> Missing) PinFiles(string declaration)
    {
        var files = new List<string>();
        var missing = new List<string>();
        IReadOnlyList<string> committed = TrackedTree.Files(PinDirectoryFiles);
        using var doc = JsonDocument.Parse(declaration);
        foreach (JsonProperty pin in doc.RootElement.GetProperty("pins").EnumerateObject())
        {
            List<string> named = pin.Name.EndsWith('/')
                ? [.. committed.Where(p => p.StartsWith(pin.Name, StringComparison.Ordinal)).Select(p => TestRepo.At(p.Split('/')))]
                : File.Exists(TestRepo.At(pin.Name.Split('/'))) ? [TestRepo.At(pin.Name.Split('/'))] : [];
            if (named.Count == 0) missing.Add(pin.Name);
            files.AddRange(named);
        }
        return (files, missing);
    }

    /// <summary>A pin holds entries only (DESIGN-landing-pipeline.md section 5.4). A count, a total or a
    /// ceiling stored beside the entries is the one shape plain git merges wrongly: two branches each raise 135 to 136, git
    /// sees one identical edit, and the true count is 137. A ceiling is the number of entries, computed where it is read;
    /// a count the merged tree alone determines is a settler's (<c>scripts/settle.py</c>); and "the file only shrinks" is
    /// the PIN GROWTH audit's comparison with the base, which requires each added entry's decision.</summary>
    [Fact]
    public void EveryPinAndBaseline_HoldsEntriesOnly()
    {
        var bad = new List<string>();
        int read = 0;
        var (files, missing) = PinFiles(File.ReadAllText(PinsFile));
        Assert.True(missing.Count == 0, $"{PinsFile} declares paths that name no file: " + string.Join(", ", missing));
        foreach (string file in files)
        {
            using var doc = JsonDocument.Parse(File.ReadAllText(file));
            read++;
            bad.AddRange(ScalarSummaries(doc.RootElement).Select(s => $"{Path.GetRelativePath(TestRepo.Root, file).Replace('\\', '/')}: {s}"));
        }
        Assert.True(read > 3, $"the pin census read {read} file(s): the citation baseline's directory or the named pins are missing");
        Assert.True(bad.Count == 0, "a pin holds entries only, never a count beside them (kb/Work PB7083): " + string.Join("; ", bad));
    }

    /// <summary>The scalar summaries among a pin's top-level properties: a number named as a count, a total or a ceiling
    /// (<see cref="ScalarSummary"/>), and every number of a pin that holds numbers alone, a count per name (a rule, a file)
    /// whatever the names. Two branches that each fix one finding of a rule both lower its count from 17 to 16, git sees
    /// one identical edit, and the tree holds 15.</summary>
    internal static List<string> ScalarSummaries(JsonElement pin)
    {
        if (pin.ValueKind != JsonValueKind.Object) return [];
        var properties = pin.EnumerateObject().ToList();
        bool countsAlone = properties.Count > 0 && properties.All(p => p.Value.ValueKind == JsonValueKind.Number);
        return properties.Where(p => p.Value.ValueKind == JsonValueKind.Number && (countsAlone || ScalarSummary.IsMatch(p.Name)))
                         .Select(p => $"`{p.Name}` = {p.Value}").ToList();
    }

    /// <summary>The census's reading of a pin's top level, on planted pins: a number named as a count is a summary beside
    /// the entries, a pin of numbers alone is a count per name, and a schema version beside the entries is neither.</summary>
    [Fact]
    public void AScalarSummary_IsANumberNamedAsOne_OrEveryNumberOfAPinOfNumbersAlone()
    {
        using var named = JsonDocument.Parse("""{ "note": "n", "entryCount": 3, "entries": [] }""");
        using var perRule = JsonDocument.Parse("""{ "wiseowl-cobol-no-biginteger": 17, "wiseowl-cobol-no-decimal": 2 }""");
        using var versioned = JsonDocument.Parse("""{ "schema": 1, "rows": [] }""");
        using var listed = JsonDocument.Parse("""[ { "line": 3 } ]""");
        Assert.Equal(["`entryCount` = 3"], ScalarSummaries(named.RootElement));
        Assert.Equal(["`wiseowl-cobol-no-biginteger` = 17", "`wiseowl-cobol-no-decimal` = 2"], ScalarSummaries(perRule.RootElement));
        Assert.Empty(ScalarSummaries(versioned.RootElement));
        Assert.Empty(ScalarSummaries(listed.RootElement));
    }

    /// <summary>The declaration names a file by its path and a directory by its path and a closing <c>/</c>, every
    /// <c>*.json</c> file under it at any depth; a declared path that names nothing is reported, so a pin renamed or
    /// moved without its declaration is red rather than unread.</summary>
    [Fact]
    public void ThePinDeclaration_NamesFilesAndDirectories_AndReportsAPathThatNamesNothing()
    {
        const string Declared = """
            { "pins": { "docs/rearchitecture/architecture-edges.json": "edges", "scripts/spec/data/cite-resolve-baseline/": "citations",
                        "docs/no-such-pin.json": "edges", "docs/no-such-pins/": "citations" } }
            """;
        var (files, missing) = PinFiles(Declared);
        Assert.Equal(["docs/no-such-pin.json", "docs/no-such-pins/"], missing);
        Assert.Contains(TestRepo.Docs("rearchitecture", "architecture-edges.json"), files);
        Assert.Contains(files, f => Path.GetDirectoryName(Path.GetRelativePath(TestRepo.Scripts("spec", "data", "cite-resolve-baseline"), f)) != "");
    }
}
