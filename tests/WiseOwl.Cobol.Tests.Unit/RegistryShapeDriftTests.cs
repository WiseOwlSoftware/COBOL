// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using System.Text.Json;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ NO MERGE DRIVER, AND ONE FILE PER ENTRY (owner: "No custom merge drivers are required").
/// Two branches that each add an entry to a shared registry must add two FILES, so plain git merges them locally and in
/// GitHub's merge queue alike. This class holds that shape: <c>.gitattributes</c> names no <c>merge=</c> driver; each
/// registry that is a directory of files (the construct catalogue, the traceability inventory of every held edition, and
/// the conformance suite's records of its tests: WiseOwl's refusals, compile options, points and status reads, and each
/// compiler's baseline and measurement) holds exactly one entry per file, named by the entry's own key, so no file is
/// shared by two entries; and no JSON file of the suite holds the entries of two tests, so a record kept in one file per
/// edition or per compiler is red wherever it is added (DESIGN-conformance-suite.md section 4, ONE FILE PER TEST). The
/// work notes' own shape (a note is one file, its addenda are files beside it) is checked by
/// <c>scripts/spec/work.py check</c>.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class RegistryShapeDriftTests
{
    [Fact]
    public void GitAttributes_NamesNoMergeDriver()
    {
        var drivers = File.ReadAllLines(TestRepo.At(".gitattributes"))
            .Select((line, n) => (line: line.Trim(), n: n + 1))
            .Where(l => l.line.Length > 0 && !l.line.StartsWith('#') && Regex.IsMatch(l.line, @"(^|\s)merge="))
            .Select(l => $".gitattributes:{l.n}: {l.line}")
            .ToList();
        Assert.True(drivers.Count == 0,
            "a merge= attribute names a custom merge driver, which GitHub's merge queue cannot run (kb/Work PB5110): "
            + string.Join("; ", drivers) + " — make the registry one file per entry instead");
    }

    [Fact]
    public void EveryConstructFile_IsOneConstruct_NamedByItsId()
    {
        var bad = new List<string>();
        // the rows come from TestRepo.ConstructRows (the one reader); this walk is the catalogue's own shape: no subdirectory, only <id>.json
        foreach (string dir in Directory.EnumerateDirectories(TestRepo.ConstructsDir)) bad.Add($"{Path.GetFileName(dir)}/: a directory in the catalogue");
        foreach (string file in Directory.EnumerateFiles(TestRepo.ConstructsDir))
        {
            string stem = Path.GetFileNameWithoutExtension(file);
            if (Path.GetExtension(file) != ".json") { bad.Add($"{Path.GetFileName(file)}: not a <id>.json file"); continue; }
            using var doc = JsonDocument.Parse(File.ReadAllText(file));
            if (doc.RootElement.ValueKind != JsonValueKind.Object || !doc.RootElement.TryGetProperty("id", out var id) || id.GetString() != stem)
                bad.Add($"{stem}.json: not one construct object whose id is the file's name");
        }
        Assert.True(bad.Count == 0, "the construct catalogue is one file per construct: " + string.Join("; ", bad));
        Assert.True(TestRepo.ConstructRows().Count >= 300, "the catalogue lost its rows");
    }

    /// <summary>The suite's records kept as a directory per edition, each path relative to <c>conformance-suite/</c>: every
    /// compiler's baseline and measurement, and WiseOwl's status reads.</summary>
    private static List<string> PerEditionRecords()
    {
        var records = new List<string>();
        foreach (string record in new[] { "baselines", "measurements" })
            records.AddRange(Directory.EnumerateDirectories(TestRepo.Suite(record)).Order(StringComparer.Ordinal)
                .Select(compiler => $"{record}/{Path.GetFileName(compiler)}"));
        records.Add("wiseowl/status-reads");
        return records;
    }

    /// <summary>Every directory of the suite that holds one file per test, relative to <c>conformance-suite/</c>: WiseOwl's
    /// refusals, compile options and points, and each edition's directory of every record of <see cref="PerEditionRecords"/>.</summary>
    public static TheoryData<string> PerTestDirectories
    {
        get
        {
            var data = new TheoryData<string> { "wiseowl/diagnostics", "wiseowl/options", "wiseowl/points" };
            foreach (string record in PerEditionRecords())
                foreach (string edition in Directory.EnumerateDirectories(TestRepo.Suite(record.Split('/'))).Order(StringComparer.Ordinal))
                    data.Add($"{record}/{Path.GetFileName(edition)}");
            return data;
        }
    }

    [Theory]
    [MemberData(nameof(PerTestDirectories))]
    public void EveryPerTestFile_IsOneObject_AndNoTwoNamesDifferOnlyByCase(string directory)
    {
        string root = TestRepo.Suite(directory.Split('/'));
        var bad = new List<string>();
        var seen = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
        foreach (string dir in Directory.EnumerateDirectories(root)) bad.Add($"{Path.GetFileName(dir)}/: a directory among the tests' files");
        foreach (string file in Directory.EnumerateFiles(root, "*", SearchOption.TopDirectoryOnly))
        {
            string name = Path.GetFileName(file);
            if (!name.EndsWith(".json", StringComparison.Ordinal)) { bad.Add($"{name}: not a .json file"); continue; }
            if (seen.TryGetValue(name, out var other)) bad.Add($"{name} and {other} differ only by case (one file on a case-insensitive checkout)");
            else seen[name] = name;
            using var doc = JsonDocument.Parse(File.ReadAllText(file));
            if (doc.RootElement.ValueKind != JsonValueKind.Object) bad.Add($"{name}: not one object (a file is one test's entry)");
        }
        Assert.True(seen.Count > 0, $"{directory}/ holds no test's file: a record's directory is removed with its last entry");
        Assert.True(bad.Count == 0, $"{directory}/ is one file per test: " + string.Join("; ", bad));
    }

    /// <summary>A record of the tests' entries at each edition is a directory per edition and nothing else beside them but
    /// a measurement's <c>record.json</c> (the compiler's version line and the editions whose record is complete, which no
    /// slice that records a test rewrites); a compiler's record is a directory, never one file of every test.</summary>
    [Fact]
    public void EveryPerEditionRecord_IsADirectoryPerEdition()
    {
        var bad = new List<string>();
        foreach (string record in new[] { "baselines", "measurements" })
            foreach (string file in Directory.EnumerateFiles(TestRepo.Suite(record)))
                bad.Add($"{record}/{Path.GetFileName(file)}: a compiler's record is a directory, {record}/<compiler>/<edition>/<test id>.json");
        var records = PerEditionRecords();
        foreach (string record in records)
        {
            string root = TestRepo.Suite(record.Split('/'));
            foreach (string dir in Directory.EnumerateDirectories(root))
                if (!Regex.IsMatch(Path.GetFileName(dir), @"^[0-9]+$")) bad.Add($"{record}/{Path.GetFileName(dir)}/: not an edition's directory");
            foreach (string file in Directory.EnumerateFiles(root))
                if (!(record.StartsWith("measurements/", StringComparison.Ordinal) && Path.GetFileName(file) == "record.json"))
                    bad.Add($"{record}/{Path.GetFileName(file)}: a file beside the editions' directories");
        }
        Assert.True(records.Count >= 3, $"the suite holds {records.Count} record(s) per edition: the baselines, the measurements or the status reads are missing");
        Assert.True(bad.Count == 0, "a record of the suite's tests is a directory per edition of one file per test: " + string.Join("; ", bad));
    }

    /// <summary>The most entries of distinct tests that one object or array of <paramref name="element"/> holds, at any
    /// depth: an object's properties named by a test's id, or an array's objects whose <c>id</c> names a test.</summary>
    internal static int MostTestEntries(JsonElement element, Func<string, bool> isTest)
    {
        int most = 0, here = 0;
        if (element.ValueKind == JsonValueKind.Object)
        {
            foreach (JsonProperty p in element.EnumerateObject())
            {
                if (isTest(p.Name)) here++;
                most = Math.Max(most, MostTestEntries(p.Value, isTest));
            }
        }
        else if (element.ValueKind == JsonValueKind.Array)
        {
            foreach (JsonElement e in element.EnumerateArray())
            {
                if (e.ValueKind == JsonValueKind.Object && e.TryGetProperty("id", out var id) && id.ValueKind == JsonValueKind.String
                    && isTest(id.GetString()!)) here++;
                most = Math.Max(most, MostTestEntries(e, isTest));
            }
        }
        return Math.Max(most, here);
    }

    /// <summary>THE CENSUS: no JSON file of the suite holds the entries of two tests, so a record of the tests that a slice
    /// adds to is one file per test wherever it is kept, and a new record kept in one file per edition or per compiler is
    /// red the day it is added. The build output (<c>suites/</c>, <c>results/</c>) and the harness (its fixture, no record,
    /// and no input of this assembly) are not read.</summary>
    private static readonly string[] NotARecord = ["suites/", "results/", "harness/"];

    [Fact]
    public void NoSuiteFile_HoldsTheEntriesOfTwoTests()
    {
        string suite = TestRepo.Suite();
        var bad = new List<string>();
        int read = 0;
        foreach (string file in Directory.EnumerateFiles(suite, "*.json", SearchOption.AllDirectories))
        {
            string rel = Path.GetRelativePath(suite, file).Replace('\\', '/');
            if (NotARecord.Any(d => rel.StartsWith(d, StringComparison.Ordinal))) continue;
            using var doc = JsonDocument.Parse(File.ReadAllText(file));
            read++;
            int entries = MostTestEntries(doc.RootElement, TestRepo.IsSuiteTest);
            if (entries > 1) bad.Add($"conformance-suite/{rel} holds the entries of {entries} tests");
        }
        Assert.True(read > 1000, $"the census read {read} file(s) under conformance-suite/: the suite's records are missing");
        Assert.True(bad.Count == 0, "a record of the suite's tests is one file per test (DESIGN-conformance-suite.md section 4), so two "
            + "branches that record different tests add different files: " + string.Join("; ", bad));
    }

    [Fact]
    public void TheCensus_CountsTheTestsOfARecordKeptInOneFile_AndOneTestAtTwoEditionsAsOne()
    {
        var tests = new HashSet<string>(StringComparer.Ordinal) { "t1", "t2", "t3" };
        int Entries(string json)
        {
            using var doc = JsonDocument.Parse(json);
            return MostTestEntries(doc.RootElement, tests.Contains);
        }

        Assert.Equal(3, Entries("""{"reading": "r", "tests": {"t1": {"verdict": "none"}, "t2": {"verdict": "none"}, "t3": {}}}"""));
        Assert.Equal(2, Entries("""{"compiler": "c", "verdicts": {"85": {"t1": "PASS", "t2": "FAIL", "other": "PASS"}}}"""));
        Assert.Equal(2, Entries("""{"editions": {"85": {"verdicts": {"t1": "PASS"}, "failures": {}}, "2002": {"verdicts": {"t1": "PASS", "t3": "FAIL"}}}}"""));
        Assert.Equal(2, Entries("""[{"id": "t1", "verdict": "PASS"}, {"id": "t2", "verdict": "PASS"}, {"id": "other"}]"""));
        Assert.Equal(0, Entries("""{"verdict": "FAIL", "bucket": "output: t1", "cause": "unclassified"}"""));
        Assert.Equal(1, Entries("""{"85": {"t1": "PASS"}, "2002": {"t1": "FAIL"}}"""));
    }
}
