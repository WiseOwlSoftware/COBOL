// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using System.Globalization;
using System.Text.Json;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>The suite's in-suite tests, the generator's per-edition suites, and one <c>run.py</c> observation: what the
/// replay and the real-command sample share.</summary>
internal static class RunPyHarness
{
    /// <summary>The processes run.py starts for one test, at most: the two compilations of a test that is flagged where it is accepted and
    /// uses the external repository, the two of its control, and its run (run.py's <c>accept</c>); a test NOT APPLICABLE starts none.</summary>
    internal const int ProcessesPerTest = 5;

    /// <summary>run.py's thread ceiling, stated here so its budget and its run agree: eight, run.py's own default. ⛔ It is a
    /// ceiling on THIS run's threads, never a count of processes: every child run.py starts holds one slot of the host-wide
    /// child budget for its life (<see cref="ChildSlotPool"/>, sized to the processors and shared by every partition, test host
    /// and gate), so 32 partitions of eight threads start at most that many processes, not 256. Sizing it
    /// from the processors, as each partition did, multiplied it by the partitions instead.</summary>
    internal const int Jobs = 8;

    /// <summary>The wiseowl manifest's in-suite tests, <c>(edition, id)</c>, in a stable order: the population the
    /// in-process runner judges and <c>run.py</c> must run.</summary>
    internal static IEnumerable<(string Edition, string Id)> InSuiteTests() =>
        SuiteManifest.Manifest.Editions.OrderBy(e => e.Key, StringComparer.Ordinal)
            .SelectMany(e => e.Value.Values.Where(t => t.InSuite).OrderBy(t => t.Id, StringComparer.Ordinal)
                .Select(t => (Edition: e.Key, t.Id)));

    /// <summary>The generator's per-edition suites, each with the ids of its tests: the population run.py runs (a suite
    /// is <c>suites/&lt;edition&gt;/manifest.json</c>, an edition being all digits; <c>suites/wiseowl</c> is the
    /// Wise Owl manifest, not a suite).</summary>
    internal static IEnumerable<(string Edition, IReadOnlyList<string> Ids)> GeneratedSuites(string suites)
    {
        foreach (string dir in Directory.EnumerateDirectories(suites).Order(StringComparer.Ordinal))
        {
            string edition = Path.GetFileName(dir);
            string manifest = Path.Combine(dir, "manifest.json");
            if (!edition.All(char.IsAsciiDigit) || !File.Exists(manifest)) continue;
            using var doc = JsonDocument.Parse(File.ReadAllText(manifest));
            yield return (edition,
                [.. doc.RootElement.GetProperty("tests").EnumerateArray().Select(t => t.GetProperty("id").GetString()!)]);
        }
    }

    /// <summary>
    /// run.py over the tests <paramref name="ids"/> of ONE edition's suite, within the budget of the work it does:
    /// one harness unit for run.py itself and one per round of its at most
    /// <see cref="ProcessesPerTest"/> processes per test. One observation per edition and partition, so a retry re-runs
    /// one partition's share of one edition and no observation covers the whole suite. One run.py process
    /// per edition keeps each observation inside its own budget (a whole-suite run.py process would run every edition under
    /// one program's 120 s and go RED on load alone; its 78 processes take 30 s on a quiet host). Returns what run.py reported, by test id.
    /// </summary>
    internal static Dictionary<string, SuiteResult> Run(string cli, string suites, string edition,
        IReadOnlyList<string> ids, string results)
    {
        int jobs = Math.Min(Jobs, ids.Count);
        var budget = ObservationBudget.ForSlotHolders(ProcessesPerTest * ids.Count, jobs,
            $"run.py over {ids.Count} test(s) of the {edition} suite (at most {ProcessesPerTest} processes each, "
            + $"{jobs} threads; each process holds a slot of the host-wide child budget, whose waits credit this budget)");
        var args = new List<string>
        {
            "--compiler", ConformanceSuite.Compiler, "--set", $"cobol={cli}",
            "--suites", suites, "--editions", edition, "--jobs", jobs.ToString(CultureInfo.InvariantCulture),
            "--out", results,
        };
        foreach (string id in ids)
        {
            args.Add("--test");
            args.Add(id);
        }
        ProcessObservation run = PythonInstrument.Run(budget, ConformanceSuite.Harness, [.. args]);
        // 0 GREEN, 1 RED (a FAIL: the in-process runner must then say FAIL too); 2 is a usage or configuration error.
        Assert.True(run.ExitCode is 0 or 1,
            $"run.py could not run the {edition} suite (exit {run.ExitCode}):\n{run.Stdout}\n{run.Stderr}");
        return ReadResults(edition, results);
    }

    /// <summary>run.py's UNLOCATED, a diagnostic away from the marked line (DESIGN-conformance-suite §3.2), is a FAIL of this
    /// runner, which judges Wise Owl alone: Wise Owl's diagnostic belongs at the marked line, as its own record of failures has it
    /// (measurements.py <c>own_result</c>).</summary>
    private static string AsJudgedHere(string verdict) => verdict == "UNLOCATED" ? ConformanceSuiteRunner.Fail : verdict;

    /// <summary>What run.py reported in <paramref name="results"/> for ONE edition's suite, by test id.</summary>
    internal static Dictionary<string, SuiteResult> ReadResults(string edition, string results)
    {
        using var doc = JsonDocument.Parse(File.ReadAllText(Path.Combine(results, "results.json")));
        var ran = doc.RootElement.GetProperty("tests").EnumerateArray()
            .Select(t => (Edition: t.GetProperty("edition").GetString()!, Id: t.GetProperty("id").GetString()!,
                Result: new SuiteResult(AsJudgedHere(t.GetProperty("verdict").GetString()!), t.GetProperty("reason").GetString()!)))
            .ToList();
        Assert.True(ran.All(t => t.Edition == edition),
            $"run.py --editions {edition} reported tests of another edition: "
            + string.Join(", ", ran.Where(t => t.Edition != edition).Select(t => $"{t.Edition}/{t.Id}")));
        return ran.ToDictionary(t => t.Id, t => t.Result, StringComparer.Ordinal);
    }
}
