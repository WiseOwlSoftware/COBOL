// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.Json;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ THE C# READING OF WISEOWL'S RECORDED FAILURES AND THE PYTHON READING AGREE (DESIGN-conformance-suite.md §5, kb/Work PB7195, PB7228).
/// <c>measurements.py</c> is the one reader of <c>conformance-suite/measurements/wiseowl/&lt;edition&gt;/&lt;test id&gt;.json</c>: the generator folds each
/// record into the wiseowl manifest and <see cref="RecordedFailure"/> reads it from there. Three witnesses hold the two sides to one schema and
/// one set of records, each failing when either side reads a record the other does not: the files read raw here against the manifest's and
/// against <c>measurements.py read</c>'s; the bucket kinds of the two tables; and a planted record of each shape that one side accepts and the
/// other refuses.
/// </summary>
public sealed class WiseOwlFailureRecordDriftTests
{
    private static readonly string Reader = TestRepo.Suite("harness", "measurements.py");

    private static (string Edition, string Id, string Verdict, string Bucket, string Cause, string? Note) Row(string edition, string id, JsonElement e) =>
        (edition, id, e.GetProperty("verdict").GetString()!, e.GetProperty("bucket").GetString()!, e.GetProperty("cause").GetString()!,
         e.TryGetProperty("note", out JsonElement n) ? n.GetString() : null);

    /// <summary>The records under <paramref name="suite"/>'s <c>measurements/wiseowl/</c>, read here from the files as <c>config.sidecar_key</c> names
    /// them (an id is the file's name up to its first dot), sorted.</summary>
    private static List<(string Edition, string Id, string Verdict, string Bucket, string Cause, string? Note)> RawFiles(string suite)
    {
        var rows = new List<(string, string, string, string, string, string?)>();
        string root = Path.Combine(suite, "measurements", "wiseowl");
        if (!Directory.Exists(root)) return [];
        foreach (string dir in Directory.GetDirectories(root))
            foreach (string file in Directory.GetFiles(dir, "*.json"))
            {
                using JsonDocument doc = JsonDocument.Parse(File.ReadAllText(file));
                rows.Add(Row(Path.GetFileName(dir), Path.GetFileName(file).Split('.')[0], doc.RootElement));
            }
        return [.. rows.OrderBy(r => r.Item1, StringComparer.Ordinal).ThenBy(r => r.Item2, StringComparer.Ordinal)];
    }

    /// <summary>What <c>measurements.py read --root</c> prints for <paramref name="suite"/>: its records and its problems.</summary>
    private static (List<(string Edition, string Id, string Verdict, string Bucket, string Cause, string? Note)> Failures, int Problems, string[] Kinds) PythonReads(string suite)
    {
        ProcessObservation run = PythonInstrument.Run(ObservationBudget.OneProcess, Reader, "read", "--root", suite);
        Assert.True(run.ExitCode == 0, $"measurements.py read exited {run.ExitCode}: {run.Stdout}{run.Stderr}");
        using JsonDocument doc = JsonDocument.Parse(run.Stdout);
        var rows = new List<(string, string, string, string, string, string?)>();
        foreach (JsonProperty edition in doc.RootElement.GetProperty("failures").EnumerateObject())
            foreach (JsonProperty test in edition.Value.EnumerateObject())
                rows.Add(Row(edition.Name, test.Name, test.Value));
        return ([.. rows.OrderBy(r => r.Item1, StringComparer.Ordinal).ThenBy(r => r.Item2, StringComparer.Ordinal)],
            doc.RootElement.GetProperty("problems").GetArrayLength(),
            [.. doc.RootElement.GetProperty("kinds").EnumerateArray().Select(k => k.GetString()!)]);
    }

    [Fact]
    public void TheRecordsOfTheTree_AreTheSameInTheFilesTheManifestAndThePythonReading()
    {
        var files = RawFiles(SuiteManifest.Root);
        var manifest = SuiteManifest.Manifest.Editions
            .SelectMany(e => e.Value.Values.Where(t => t.Failure is not null)
                .Select(t => (Edition: e.Key, t.Id, t.Failure!.Verdict, t.Failure.Bucket, t.Failure.Cause, t.Failure.Note)))
            .OrderBy(r => r.Edition, StringComparer.Ordinal).ThenBy(r => r.Id, StringComparer.Ordinal).ToList();
        var (python, problems, _) = PythonReads(SuiteManifest.Root);
        Assert.True(problems == 0, $"measurements.py reads {problems} problem(s) in the record, which generate.py would have refused");
        Assert.True(files.SequenceEqual(manifest),
            $"the C# reading (the wiseowl manifest) and the files disagree.\nfiles: {string.Join("; ", files)}\nmanifest: {string.Join("; ", manifest)}");
        Assert.True(files.SequenceEqual(python),
            $"measurements.py and the files disagree.\nfiles: {string.Join("; ", files)}\npython: {string.Join("; ", python)}");
    }

    [Fact]
    public void TheBucketKinds_AreTheSameInBothTables()
    {
        string[] csharp = [.. RecordedFailure.Kinds.Select(k => k.Prefix)];
        var (_, _, python) = PythonReads(SuiteManifest.Root);
        Assert.True(csharp.SequenceEqual(python), $"RecordedFailure.Kinds {string.Join("|", csharp)} and measurements.py FAILURE_KINDS {string.Join("|", python)} differ");
    }

    /// <summary>Each shape of one test's file with whether the schema accepts it. Both readers must give the verdict in the second column.</summary>
    public static TheoryData<string, bool> Shapes() => new()
    {
        { """{"verdict":"FAIL","bucket":"refused-legal: x","cause":"unclassified"}""", true },
        { """{"verdict":"NO VERDICT","bucket":"hang: the program exceeded the hang guard","cause":"test-defect"}""", true },
        { """{"verdict":"FAIL","bucket":"accepted-must-reject: 1.1.1","cause":"wiseowl-defect","note":"PB7228"}""", true },
        { """{"verdict":"PASS","bucket":"refused-legal: x","cause":"unclassified"}""", false },
        { """{"verdict":"FAIL","bucket":"output: x","cause":"unclassified"}""", false },
        { """{"verdict":"FAIL","bucket":"","cause":"unclassified"}""", false },
        { """{"verdict":"FAIL","bucket":"refused-legal: x","cause":"non-portable-test"}""", false },
        { """{"verdict":"FAIL","bucket":"refused-legal: x","cause":"wiseowl-defect"}""", false },
        { """{"verdict":"FAIL","bucket":"refused-legal: x","cause":"unclassified","note":"PB1"}""", false },
        { """{"verdict":"FAIL","bucket":"refused-legal: x","cause":"wiseowl-defect","note":"x"}""", false },
        { """{"verdict":"FAIL","bucket":"refused-legal: x"}""", false },
    };

    [Theory]
    [MemberData(nameof(Shapes))]
    public void APlantedRecord_IsAcceptedOrRefusedByBothReaders(string json, bool accepted)
    {
        string suite = ScratchDirectory.Create("failrec");
        try
        {
            string dir = Path.Combine(suite, "measurements", "wiseowl", "85");
            Directory.CreateDirectory(dir);
            File.WriteAllText(Path.Combine(dir, "planted.json"), json + "\n");
            var (python, problems, _) = PythonReads(suite);
            using JsonDocument doc = JsonDocument.Parse(json);
            bool csharp;
            try { RecordedFailure.Parse(doc.RootElement); csharp = true; }
            catch (Exception e) when (e is InvalidOperationException or KeyNotFoundException) { csharp = false; }
            Assert.True(csharp == accepted, $"the C# reader {(csharp ? "accepts" : "refuses")} {json}, the schema {(accepted ? "accepts" : "refuses")} it");
            Assert.True((problems == 0) == accepted, $"measurements.py {(problems == 0 ? "accepts" : "refuses")} {json}, the schema {(accepted ? "accepts" : "refuses")} it");
            Assert.Equal(accepted ? 1 : 0, python.Count);
        }
        finally { ScratchDirectory.Remove(suite); }
    }
}
