// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using System.Text.Json;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// The drift guard for the conformance suite's two runners (DESIGN-conformance-suite.md §5, §9): the
/// in-process runner (<see cref="ConformanceSuiteRunner"/>) and <c>conformance-suite/harness/run.py</c> driving the
/// <c>cobol</c> command through the WiseOwl adapter give EVERY test of the per-edition suites the same verdict, and
/// run exactly the same tests; and the two output normalizations, <see cref="CutRunner.Normalize"/> and
/// <c>run.py</c>'s <c>normalize()</c>, both map every case of the one shared fixture
/// (<c>conformance-suite/harness/normalization-fixture.json</c>) to its stated result; and the WiseOwl adapter runs a
/// program under the same default locales as <see cref="CutRunner"/>.
/// </summary>
/// <remarks>
/// <para><b>Why both runners exist and why they must agree.</b> <c>run.py</c> is what any compiler runs (Python standard
/// library only, z/OS included); the in-process runner is WiseOwl's fast one, compiling through the compiled-program
/// cache. Each states the verdict logic once in its own language, and each reads the adapter's diagnostic pattern and
/// the profile its own way; a difference between them would make WiseOwl's own gate green on a suite a user's
/// <c>run.py</c> run reports red. These tests run both on the same generated suites and name every test whose verdict
/// differs, with both reasons.</para>
/// <para><b>The verdict comparison is a REPLAY</b> (<see cref="RunnerReplay"/>): <c>run.py</c> judges the
/// in-process runner's RECORDED observations (each compile's output and exit code, each program's output and output file)
/// through the real adapter's templates, so the comparison needs no second program run and no second compile but the 85
/// compiles the real command makes with its default listing (<see cref="RunnerReplay.CommandCompiles"/>) (it does not
/// start a <c>cobol</c> process per compile and a <c>dotnet</c> process per run). What the replay cannot see, it holds elsewhere: that <c>run.py</c> BUILDS the same command
/// line, environment, input and files the in-process runner compiled with (<see cref="RunnerReplay.InputDifferences"/>, for
/// every test), and that the real two-process path agrees on a sample that rotates with the commit
/// (<see cref="RotatingRealRuns"/>, every test of every stratum within its period of first-parent commits).</para>
/// <para><b>The verdict comparison is PARTITIONED</b> (<see cref="BothRunnersVerdictDriftTestsBase{TSlot}"/>;
/// <see cref="TestPartitioning"/>): the in-process judgement of each test (a compile and a program run,
/// made once per host, <see cref="JudgedSuite"/>) is the cost that remains, and the partitions share it across the host's
/// threads. The class below holds the whole-population assertions that no partition can make.</para>
/// </remarks>
public sealed class ConformanceSuiteRunnerDriftTests
{
    /// <summary>The two runners run exactly the same tests: the tests of the generator's per-edition suites (what
    /// <c>run.py</c> runs) are the wiseowl manifest's in-suite tests (what the in-process runner judges), edition by
    /// edition. A WHOLE-population assertion, so it lives here and not on the partitioned base, where each partition
    /// would repeat it. It starts no process: both sides are read from the one generation
    /// (<see cref="SuiteManifest.Generated"/>).</summary>
    [Fact]
    public void BothRunners_RunExactlyTheSameTests()
    {
        var theirs = RunPyHarness.GeneratedSuites(SuiteManifest.Generated)
            .SelectMany(s => s.Ids.Select(id => (s.Edition, Id: id)))
            .ToHashSet();
        Assert.NotEmpty(theirs);
        var ours = RunPyHarness.InSuiteTests().Select(t => (t.Edition, t.Id)).ToHashSet();
        Assert.NotEmpty(ours);

        var onlyOurs = ours.Except(theirs).Order().ToList();
        var onlyTheirs = theirs.Except(ours).Order().ToList();
        Assert.True(onlyOurs.Count == 0 && onlyTheirs.Count == 0,
            "the two runners run different tests: the wiseowl manifest's in-suite tests and the per-edition suites "
            + $"disagree. Only in-process: {string.Join(", ", onlyOurs.Select(t => $"{t.Edition}/{t.Id}"))}. "
            + $"Only run.py: {string.Join(", ", onlyTheirs.Select(t => $"{t.Edition}/{t.Id}"))}.");
    }

    /// <summary>The two runners run a program under the same default locales: <see cref="CutRunner.RunExit"/> pins
    /// both to <see cref="CutRunner.LocalePin"/>, and the WiseOwl adapter's <c>environment</c> must set the same pin
    /// for <c>run.py</c>, or a host's regional setting would reach one runner's verdict and not the other's
    /// (docs/CONFORMANCE.md DOC-A.1-118: the defaults are the environment's).</summary>
    [Fact]
    public void BothRunners_RunAProgramUnderTheSameDefaultLocales()
    {
        string adapter = Path.Combine(SuiteManifest.Root, "adapters", ConformanceSuite.Compiler + ".json");
        using var doc = JsonDocument.Parse(File.ReadAllText(adapter));
        Assert.True(doc.RootElement.TryGetProperty("environment", out JsonElement environment),
            $"{adapter} sets no environment, so run.py runs a program under the host's default locales");
        foreach (string variable in new[] { WiseOwl.Cobol.Runtime.LocaleState.UserDefaultVariable, WiseOwl.Cobol.Runtime.LocaleState.SystemDefaultVariable })
        {
            Assert.True(environment.TryGetProperty(variable, out JsonElement value) && value.GetString() == CutRunner.LocalePin,
                $"{adapter} must set {variable} to {CutRunner.LocalePin}, the pin of CutRunner.RunExit");
        }
        // The MCS directory (DESIGN-message-control.md §7.1): each runner gives a test its own, its working directory.
        Assert.True(environment.TryGetProperty(CutRunner.McsDirectoryVariable, out JsonElement mcs) && mcs.GetString() == "{work}",
            $"{adapter} must set {CutRunner.McsDirectoryVariable} to {{work}}, as CutRunner.RunExit sets it to the run's working directory");
    }

    /// <summary>The variables a test's <c>environment</c> may not set are the ones the in-process runner sets itself: the generator's
    /// <c>RUNNER_ENVIRONMENT</c> names exactly the variables of <see cref="CutRunner.ProgramPins(string, IReadOnlyDictionary{string, string?}?)"/>,
    /// so a pin added to one runner is refused in a header or the list is corrected. The two runners then apply an accepted test's
    /// <c>environment</c> over the same pins: <see cref="CutRunner.RunExit"/> through <c>ProgramPins</c>'s <c>env</c>, <c>run.py</c> in its
    /// operation for a run (its self-test holds that), and <see cref="RunnerReplay"/> compares the two environments of every replayed run.</summary>
    [Fact]
    public void TheGeneratorRefusesAHeaderThatSetsExactlyTheVariablesTheRunnerPins()
    {
        const string Code = "import json, sys; sys.path.insert(0, sys.argv[1]); import generate; print(json.dumps(generate.RUNNER_ENVIRONMENT))";
        ProcessObservation python = PythonInstrument.Run(ObservationBudget.OneProcess, "-c", Code, Path.GetDirectoryName(ConformanceSuite.Harness)!);
        Assert.True(python.ExitCode == 0, $"the generator's RUNNER_ENVIRONMENT could not be read:\n{python.Stdout}\n{python.Stderr}");
        string[] refused = JsonSerializer.Deserialize<string[]>(python.Stdout.Trim())!;
        string[] pinned = [.. CutRunner.ProgramPins("work").Keys.Order(StringComparer.Ordinal)];
        Assert.True(refused.Order(StringComparer.Ordinal).SequenceEqual(pinned),
            $"generate.py RUNNER_ENVIRONMENT ({string.Join(", ", refused)}) must name exactly the variables CutRunner.ProgramPins sets ({string.Join(", ", pinned)})");
    }

    [Fact]
    public void BothNormalizations_MapTheSharedFixtureToItsStatedResults()
    {
        string fixture = TestRepo.At("conformance-suite", "harness", "normalization-fixture.json");
        using var doc = JsonDocument.Parse(File.ReadAllText(fixture));
        var cases = doc.RootElement.GetProperty("cases").EnumerateArray()
            .Select(c => (Name: c.GetProperty("name").GetString()!, Input: c.GetProperty("input").GetString()!,
                Normalized: c.GetProperty("normalized").GetString()!))
            .ToList();
        Assert.NotEmpty(cases);

        // Python: run.py's own normalize(), imported from the harness, over the same inputs. json.dumps escapes every
        // non-ASCII character, so the console's encoding cannot alter what comes back.
        const string Code = "import json, sys; sys.path.insert(0, sys.argv[2]); import run; "
            + "cases = json.load(open(sys.argv[1], encoding='utf-8'))['cases']; "
            + "print(json.dumps([run.normalize(c['input']) for c in cases]))";
        ProcessObservation python = PythonInstrument.Run(ObservationBudget.OneProcess, "-c", Code, fixture, Path.GetDirectoryName(ConformanceSuite.Harness)!);
        Assert.True(python.ExitCode == 0, $"run.py's normalize() could not be run on the fixture:\n{python.Stdout}\n{python.Stderr}");
        string[] pythonResults = JsonSerializer.Deserialize<string[]>(python.Stdout.Trim())!;
        Assert.Equal(cases.Count, pythonResults.Length);

        var wrong = new List<string>();
        for (int i = 0; i < cases.Count; i++)
        {
            var (name, input, normalized) = cases[i];
            string csharp = CutRunner.Normalize(input);
            if (csharp != normalized) wrong.Add($"  CutRunner.Normalize, '{name}': {JsonSerializer.Serialize(csharp)}");
            if (pythonResults[i] != normalized) wrong.Add($"  run.py normalize(), '{name}': {JsonSerializer.Serialize(pythonResults[i])}");
        }
        Assert.True(wrong.Count == 0,
            $"the output normalizations differ from the shared fixture {fixture} (each line: the normalization, the "
            + $"case, what it produced):\n{string.Join("\n", wrong)}");
    }

    /// <summary>The computer-name placeholder (DESIGN-conformance-suite.md §3.3): <see cref="SuiteComputerName.Substitute"/>
    /// and <c>cobol_source.substitute_computer_name</c>, the substitutions of the two runners' <c>Stage</c> and
    /// <c>stage</c>, both map every case of the one shared fixture (<c>conformance-suite/harness/computer-name-fixture.json</c>)
    /// to its stated output or refusal. The replay holds the other half, that <c>run.py</c> stages every test's source as
    /// <see cref="SuiteComputerName"/> does (<see cref="RunnerReplay"/>).</summary>
    [Fact]
    public void BothComputerNameSubstitutions_MapTheSharedFixtureToItsStatedResults()
    {
        string fixture = TestRepo.At("conformance-suite", "harness", "computer-name-fixture.json");
        using var doc = JsonDocument.Parse(File.ReadAllText(fixture));
        var cases = doc.RootElement.GetProperty("cases").EnumerateArray()
            .Select(c => (Name: c.GetProperty("name").GetString()!, Format: c.GetProperty("source-format").GetString()!,
                Computer: c.GetProperty("computer-name").GetString()!, Input: c.GetProperty("input").GetString()!,
                Output: c.TryGetProperty("refused", out JsonElement refused) && refused.GetBoolean()
                    ? null : c.GetProperty("output").GetString()!))
            .ToList();
        Assert.Contains(cases, c => c.Output is null);
        Assert.Contains(cases, c => c.Output is not null && c.Output != c.Input);

        // Python: the harness's own substitute_computer_name over the same inputs, null where it refuses (ValueError).
        const string Code = "import json, sys; sys.path.insert(0, sys.argv[2]); import cobol_source as C\n"
            + "def one(c):\n"
            + "    try:\n"
            + "        return C.substitute_computer_name(c['input'], c['source-format'], c['computer-name'])\n"
            + "    except ValueError:\n"
            + "        return None\n"
            + "print(json.dumps([one(c) for c in json.load(open(sys.argv[1], encoding='utf-8'))['cases']]))";
        ProcessObservation python = PythonInstrument.Run(ObservationBudget.OneProcess, "-c", Code, fixture, Path.GetDirectoryName(ConformanceSuite.Harness)!);
        Assert.True(python.ExitCode == 0, $"substitute_computer_name could not be run on the fixture:\n{python.Stdout}\n{python.Stderr}");
        string?[] pythonResults = JsonSerializer.Deserialize<string?[]>(python.Stdout.Trim())!;
        Assert.Equal(cases.Count, pythonResults.Length);

        var wrong = new List<string>();
        for (int i = 0; i < cases.Count; i++)
        {
            var (name, format, computer, input, output) = cases[i];
            string? csharp;
            try { csharp = SuiteComputerName.Substitute(input, format, computer); }
            catch (ArgumentException) { csharp = null; }
            if (csharp != output) wrong.Add($"  SuiteComputerName.Substitute, '{name}': {JsonSerializer.Serialize(csharp)}");
            if (pythonResults[i] != output) wrong.Add($"  substitute_computer_name, '{name}': {JsonSerializer.Serialize(pythonResults[i])}");
        }
        Assert.True(wrong.Count == 0,
            $"the computer-name substitutions differ from the shared fixture {fixture} (each line: the substitution, the "
            + $"case, what it produced; null is a refusal):\n{string.Join("\n", wrong)}");
    }
}

/// <summary>
/// Both runners give THIS PARTITION'S share of the suite's tests the same verdict: the
/// in-process runner judges each test, <c>run.py</c> judges what the in-process runner observed of it (the replay,
/// <see cref="RunnerReplay"/>), and every test whose two verdicts differ, or that only one side ran, is named with both
/// reasons. The same replay holds that <c>run.py</c> builds the in-process runner's compile options, environment, input and files.
/// </summary>
/// <remarks>
/// <para>⛔ THIS FAMILY IS PARTITIONED (<see cref="TestPartitioning"/>), because a single
/// <c>[Fact]</c> running <c>run.py</c> over every edition's suite, one observation per edition and the editions in
/// series, would be the longest case of every run and make CI's "rest" shard longer than its other cases need. <see cref="Partitions"/>
/// classes run in parallel, each holding its even share of the rows (<see cref="TestPartitionAudit"/> refuses a lost
/// row); a partition replays <c>run.py</c> once per edition its share names, the edition's tests given by <c>--test</c>.
/// What a partition spends is the in-process judgement of its share (<see cref="JudgedSuite"/>, once per test and host,
/// shared with <c>ConformanceSuiteTests</c>): the replay itself starts one script and no compiler, and a partition that
/// finds its tests already judged by <c>ConformanceSuiteTests</c> in the same host spends almost nothing.</para>
/// <para>The row set is the wiseowl manifest's in-suite tests, <c>(edition, id)</c>. That it equals the set <c>run.py</c>
/// runs is asserted ONCE, by <see cref="ConformanceSuiteRunnerDriftTests.BothRunners_RunExactlyTheSameTests"/> (an
/// inherited <c>[Fact]</c> would run in every partition); each partition still asserts that <c>run.py</c> ran exactly
/// the tests it was asked to: a test <c>run.py</c> was given and left out of its results reads "only in-process", and
/// one the chosen suite does not hold at all fails <c>run.py</c> itself (<c>--test names X, which no chosen suite
/// holds</c>, exit 2), which <see cref="RunnerReplay.Run"/> reports first.</para>
/// </remarks>
/// <typeparam name="TSlot">This partition's slot.</typeparam>
public abstract class BothRunnersVerdictDriftTestsBase<TSlot>
    where TSlot : ITestPartitionSlot
{
    /// <summary>Partition count: 32, by the rule of DESIGN-test-build-ci.md section 3.11 (P ≥ T × the family's share of
    /// the leg), never by the row total: the stride gives each partition a 32nd of the rows whatever the suite's size, so
    /// the suite grows with no edit here. The family's cost is the in-process judgement of its tests (a
    /// compile and a program run each), which the partitions spread across the host's threads exactly as
    /// <c>ConformanceSuiteTests</c> spreads it; <c>ConformancePartitioningDriftTests</c> holds the count at its floor
    /// of 16.</summary>
    public const int Partitions = 32;

    [PartitionedRowSource(nameof(Tests))]
    public static IEnumerable<object[]> AllTests() =>
        RunPyHarness.InSuiteTests().Select(t => new object[] { t.Edition, t.Id });

    /// <summary>This partition's share of the suite's in-suite tests.</summary>
    public static IEnumerable<object[]> Tests() => TestPartitioning.SliceRows<TSlot>(AllTests(), Partitions);

    [Fact]
    public void BothRunners_GiveThisPartitionsSuiteTestsTheSameVerdict()
    {
        string cli = TestRepo.CobolCommand;
        Assert.True(File.Exists(cli),
            $"{cli} does not exist: the Conformance project builds the cobol command (its ProjectReference to "
            + "WiseOwl.Cobol.Cli) so that run.py can drive it");
        var share = Tests().Select(r => (Edition: (string)r[0], Id: (string)r[1])).ToList();
        Assert.NotEmpty(share);

        string scratch = ScratchDirectory.Create("suitedrift");
        try
        {
            var differentTests = new List<string>();
            var differing = new List<string>();
            var inputs = new List<string>();
            foreach (var byEdition in share.GroupBy(t => t.Edition, StringComparer.Ordinal))
            {
                string edition = byEdition.Key;
                (string Id, JudgedTest Judged)[] judged =
                    [.. byEdition.Select(t => (t.Id, JudgedSuite.Of(edition, SuiteManifest.Manifest.Editions[edition][t.Id])))];
                Replayed replayed = RunnerReplay.Run(cli, edition, judged, Path.Combine(scratch, edition));
                Dictionary<string, SuiteResult> theirs = replayed.Theirs;
                Dictionary<string, SuiteResult> ours = judged.ToDictionary(j => j.Id, j => j.Judged.Result, StringComparer.Ordinal);

                var onlyOurs = ours.Keys.Except(theirs.Keys).Order(StringComparer.Ordinal).ToList();
                var onlyTheirs = theirs.Keys.Except(ours.Keys).Order(StringComparer.Ordinal).ToList();
                if (onlyOurs.Count > 0 || onlyTheirs.Count > 0)
                    differentTests.Add($"  {edition}: only in-process: {string.Join(", ", onlyOurs)}. "
                        + $"Only run.py: {string.Join(", ", onlyTheirs)}.");
                differing.AddRange(ours.Where(o => theirs.ContainsKey(o.Key) && o.Value.Verdict != theirs[o.Key].Verdict)
                    .OrderBy(o => o.Key, StringComparer.Ordinal)
                    .Select(o => $"  {edition}/{o.Key}: in-process {o.Value.Verdict} ({o.Value.Reason}); "
                        + $"run.py {theirs[o.Key].Verdict} ({theirs[o.Key].Reason})"));
                inputs.AddRange(RunnerReplay.InputDifferences(edition, judged, replayed));
            }
            Assert.True(differentTests.Count == 0,
                "the two runners ran different tests, though this partition asked run.py for the in-process side's:\n"
                + string.Join("\n", differentTests));
            Assert.True(differing.Count == 0,
                $"{differing.Count} test(s) of the suite have different verdicts in the two runners:\n{string.Join("\n", differing)}");
            Assert.True(inputs.Count == 0,
                $"run.py builds {inputs.Count} operation input(s) that differ from what the in-process runner used:\n{string.Join("\n", inputs)}");
        }
        finally { ScratchDirectory.Remove(scratch); }
    }
}

/// <summary>What the partitioned verdict comparison and the whole-population test share: the suite's in-suite tests,
/// the generator's per-edition suites, and one <c>run.py</c> observation.</summary>
internal static class RunPyHarness
{
    /// <summary>The processes run.py starts for one test, at most: an accepted test's compile and run, or a flagged
    /// test's control compile and its flagged compile (run.py's <c>accept</c> and <c>flagged</c>); a test NOT APPLICABLE
    /// starts none.</summary>
    internal const int ProcessesPerTest = 2;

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
    /// WiseOwl manifest, not a suite).</summary>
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

    /// <summary>What run.py reported in <paramref name="results"/> for ONE edition's suite, by test id.</summary>
    internal static Dictionary<string, SuiteResult> ReadResults(string edition, string results)
    {
        using var doc = JsonDocument.Parse(File.ReadAllText(Path.Combine(results, "results.json")));
        var ran = doc.RootElement.GetProperty("tests").EnumerateArray()
            .Select(t => (Edition: t.GetProperty("edition").GetString()!, Id: t.GetProperty("id").GetString()!,
                Result: new SuiteResult(t.GetProperty("verdict").GetString()!, t.GetProperty("reason").GetString()!)))
            .ToList();
        Assert.True(ran.All(t => t.Edition == edition),
            $"run.py --editions {edition} reported tests of another edition: "
            + string.Join(", ", ran.Where(t => t.Edition != edition).Select(t => $"{t.Edition}/{t.Id}")));
        return ran.ToDictionary(t => t.Id, t => t.Result, StringComparer.Ordinal);
    }
}

// ⛔ THE 32 PARTITIONS — each its own xUnit collection. TestPartitionAudit proves they cover the in-suite tests
// exactly once, each partition its even share; a deleted partition class drops a 32nd of the suite from the verdict
// comparison without it.

/// <summary>Runner-drift partition 0 of <see cref="BothRunnersVerdictDriftTestsBase{TSlot}.Partitions"/>.</summary>
public sealed class BothRunnersVerdictDriftTests_P0 : BothRunnersVerdictDriftTestsBase<Slot0>;

/// <summary>Runner-drift partition 1.</summary>
public sealed class BothRunnersVerdictDriftTests_P1 : BothRunnersVerdictDriftTestsBase<Slot1>;

/// <summary>Runner-drift partition 2.</summary>
public sealed class BothRunnersVerdictDriftTests_P2 : BothRunnersVerdictDriftTestsBase<Slot2>;

/// <summary>Runner-drift partition 3.</summary>
public sealed class BothRunnersVerdictDriftTests_P3 : BothRunnersVerdictDriftTestsBase<Slot3>;

/// <summary>Runner-drift partition 4.</summary>
public sealed class BothRunnersVerdictDriftTests_P4 : BothRunnersVerdictDriftTestsBase<Slot4>;

/// <summary>Runner-drift partition 5.</summary>
public sealed class BothRunnersVerdictDriftTests_P5 : BothRunnersVerdictDriftTestsBase<Slot5>;

/// <summary>Runner-drift partition 6.</summary>
public sealed class BothRunnersVerdictDriftTests_P6 : BothRunnersVerdictDriftTestsBase<Slot6>;

/// <summary>Runner-drift partition 7.</summary>
public sealed class BothRunnersVerdictDriftTests_P7 : BothRunnersVerdictDriftTestsBase<Slot7>;

/// <summary>Runner-drift partition 8.</summary>
public sealed class BothRunnersVerdictDriftTests_P8 : BothRunnersVerdictDriftTestsBase<Slot8>;

/// <summary>Runner-drift partition 9.</summary>
public sealed class BothRunnersVerdictDriftTests_P9 : BothRunnersVerdictDriftTestsBase<Slot9>;

/// <summary>Runner-drift partition 10.</summary>
public sealed class BothRunnersVerdictDriftTests_P10 : BothRunnersVerdictDriftTestsBase<Slot10>;

/// <summary>Runner-drift partition 11.</summary>
public sealed class BothRunnersVerdictDriftTests_P11 : BothRunnersVerdictDriftTestsBase<Slot11>;

/// <summary>Runner-drift partition 12.</summary>
public sealed class BothRunnersVerdictDriftTests_P12 : BothRunnersVerdictDriftTestsBase<Slot12>;

/// <summary>Runner-drift partition 13.</summary>
public sealed class BothRunnersVerdictDriftTests_P13 : BothRunnersVerdictDriftTestsBase<Slot13>;

/// <summary>Runner-drift partition 14.</summary>
public sealed class BothRunnersVerdictDriftTests_P14 : BothRunnersVerdictDriftTestsBase<Slot14>;

/// <summary>Runner-drift partition 15.</summary>
public sealed class BothRunnersVerdictDriftTests_P15 : BothRunnersVerdictDriftTestsBase<Slot15>;

/// <summary>Runner-drift partition 16.</summary>
public sealed class BothRunnersVerdictDriftTests_P16 : BothRunnersVerdictDriftTestsBase<Slot16>;

/// <summary>Runner-drift partition 17.</summary>
public sealed class BothRunnersVerdictDriftTests_P17 : BothRunnersVerdictDriftTestsBase<Slot17>;

/// <summary>Runner-drift partition 18.</summary>
public sealed class BothRunnersVerdictDriftTests_P18 : BothRunnersVerdictDriftTestsBase<Slot18>;

/// <summary>Runner-drift partition 19.</summary>
public sealed class BothRunnersVerdictDriftTests_P19 : BothRunnersVerdictDriftTestsBase<Slot19>;

/// <summary>Runner-drift partition 20.</summary>
public sealed class BothRunnersVerdictDriftTests_P20 : BothRunnersVerdictDriftTestsBase<Slot20>;

/// <summary>Runner-drift partition 21.</summary>
public sealed class BothRunnersVerdictDriftTests_P21 : BothRunnersVerdictDriftTestsBase<Slot21>;

/// <summary>Runner-drift partition 22.</summary>
public sealed class BothRunnersVerdictDriftTests_P22 : BothRunnersVerdictDriftTestsBase<Slot22>;

/// <summary>Runner-drift partition 23.</summary>
public sealed class BothRunnersVerdictDriftTests_P23 : BothRunnersVerdictDriftTestsBase<Slot23>;

/// <summary>Runner-drift partition 24.</summary>
public sealed class BothRunnersVerdictDriftTests_P24 : BothRunnersVerdictDriftTestsBase<Slot24>;

/// <summary>Runner-drift partition 25.</summary>
public sealed class BothRunnersVerdictDriftTests_P25 : BothRunnersVerdictDriftTestsBase<Slot25>;

/// <summary>Runner-drift partition 26.</summary>
public sealed class BothRunnersVerdictDriftTests_P26 : BothRunnersVerdictDriftTestsBase<Slot26>;

/// <summary>Runner-drift partition 27.</summary>
public sealed class BothRunnersVerdictDriftTests_P27 : BothRunnersVerdictDriftTestsBase<Slot27>;

/// <summary>Runner-drift partition 28.</summary>
public sealed class BothRunnersVerdictDriftTests_P28 : BothRunnersVerdictDriftTestsBase<Slot28>;

/// <summary>Runner-drift partition 29.</summary>
public sealed class BothRunnersVerdictDriftTests_P29 : BothRunnersVerdictDriftTestsBase<Slot29>;

/// <summary>Runner-drift partition 30.</summary>
public sealed class BothRunnersVerdictDriftTests_P30 : BothRunnersVerdictDriftTestsBase<Slot30>;

/// <summary>Runner-drift partition 31.</summary>
public sealed class BothRunnersVerdictDriftTests_P31 : BothRunnersVerdictDriftTestsBase<Slot31>;
