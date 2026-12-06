// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections;
using System.Globalization;
using System.Reflection;
using System.Security.Cryptography;
using System.Text.Json;
using System.Text.Json.Nodes;
using WiseOwl.Cobol.Cli;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>One operation <c>run.py</c> handed the replay adapter's hook, as the hook logged it: the inputs <c>run.py</c> built for it
/// from the real adapter (<c>Replay/replay_hook.py</c>).</summary>
/// <param name="Id">The test whose source the operation concerns.</param>
/// <param name="Operation"><c>compile</c>, <c>flag</c> or <c>run</c>.</param>
/// <param name="Argv">The command <c>run.py</c> filled from the adapter's template, the <c>cobol</c> path first.</param>
/// <param name="Cwd">The operation's working directory.</param>
/// <param name="Environment">The <c>WISEOWL_COBOL_*</c> variables of the environment <c>run.py</c> built.</param>
/// <param name="Stdin">The SHA-256 of the standard input fed to a run, null when it is closed.</param>
/// <param name="Files">The files of the working directory before a compile, by relative path, with their SHA-256 (empty for a run).</param>
internal sealed record LoggedOperation(string Id, string Operation, string[] Argv, string Cwd,
    IReadOnlyDictionary<string, string> Environment, string? Stdin, IReadOnlyDictionary<string, string> Files);

/// <summary>What one replay of <c>run.py</c> over the in-process runner's observations produced.</summary>
/// <param name="Theirs">The verdicts <c>run.py</c> reached, by test id.</param>
/// <param name="Log">The operations it asked for, with the inputs it built.</param>
internal sealed record Replayed(Dictionary<string, SuiteResult> Theirs, IReadOnlyList<LoggedOperation> Log);

/// <summary>
/// ⛔ <c>run.py</c> JUDGES WHAT THE IN-PROCESS RUNNER OBSERVED (kb/Work PB6829; DESIGN-conformance-suite.md §5). The two runners agree
/// when each reaches the same verdict from the same observations, and when they make the same observations. The first needs no
/// compiler and no program: <see cref="Run"/> drives <c>run.py</c> through the REPLAY adapter, the real WiseOwl adapter with its
/// operations answered by <c>Replay/replay_hook.py</c> from the recording of what the in-process runner saw (<see cref="SuiteObservation"/>),
/// so <c>run.py</c>'s whole verdict logic runs at Python speed over the in-process runner's compiles and runs. The second is
/// <see cref="InputDifferences"/>: the replay adapter builds every command, environment, input and staged file exactly as the real
/// adapter does (it IS the real adapter, by construction), and the hook logs them, so a difference between what <c>run.py</c> hands the
/// <c>cobol</c> command and what the in-process runner compiled with is named here for every test. The two-process path itself is
/// exercised on a rotating sample (<see cref="RotatingRealRuns"/>).
/// </summary>
internal static class RunnerReplay
{
    private const string AdapterName = "replay";
    private const string HookFile = "replay_hook.py";
    private static readonly string Hook = TestRepo.At("tests", "WiseOwl.Cobol.Tests.Conformance", "Replay", HookFile);

    /// <summary>The command's parser, built once: <see cref="Program.BuildParser"/> is pure.</summary>
    private static readonly Lazy<(System.CommandLine.RootCommand Command, Func<System.CommandLine.ParseResult, CliOptions> Resolve)> Parser =
        new(Program.BuildParser, LazyThreadSafetyMode.ExecutionAndPublication);

    /// <summary>run.py over the tests <paramref name="tests"/> of ONE edition's suite, every operation answered from the observations
    /// they carry, in <paramref name="scratch"/>.</summary>
    internal static Replayed Run(string cli, string edition, IReadOnlyList<(string Id, JudgedTest Judged)> tests, string scratch)
    {
        string adapters = Path.Combine(scratch, "adapters");
        Directory.CreateDirectory(adapters);
        string recording = Path.Combine(scratch, "recording.json"), log = Path.Combine(scratch, "log.jsonl");
        File.WriteAllText(recording, Recording(tests.Select(t => t.Judged.Observation)));
        File.WriteAllText(log, "");
        File.WriteAllText(Path.Combine(adapters, AdapterName + ".json"), ReplayAdapter(recording, log));
        File.Copy(Hook, Path.Combine(adapters, HookFile));

        string results = Path.Combine(scratch, "results");
        int jobs = Math.Min(RunPyHarness.Jobs, tests.Count);
        var args = new List<string>
        {
            "--compiler", AdapterName, "--adapters", adapters, "--set", $"cobol={cli}",
            "--suites", SuiteManifest.Generated, "--editions", edition, "--jobs", jobs.ToString(CultureInfo.InvariantCulture), "--out", results,
        };
        foreach ((string id, _) in tests)
        {
            args.Add("--test");
            args.Add(id);
        }
        // The hook answers every operation, so run.py starts no child; the budget is the same supervisor's, sized to the operations it answers
        // (at most RunPyHarness.ProcessesPerTest a test), the one way a test observes run.py (ChildBudgetDriftTests).
        var budget = ObservationBudget.ForSlotHolders(RunPyHarness.ProcessesPerTest * tests.Count, jobs,
            $"run.py replaying {tests.Count} test(s) of the {edition} suite ({jobs} threads, no process but its own)");
        ProcessObservation run = PythonInstrument.Run(budget, ConformanceSuite.Harness, [.. args]);
        Assert.True(run.ExitCode is 0 or 1,
            $"run.py could not replay the {edition} suite (exit {run.ExitCode}):\n{run.Stdout}\n{run.Stderr}");
        return new(RunPyHarness.ReadResults(edition, results), ReadLog(log));
    }

    /// <summary>The replay adapter: the real WiseOwl adapter's own text with the compile server dropped (no process is started), the
    /// hook named, and the recording's and the log's paths as its two variables. Nothing else differs, which is the point: the
    /// templates, the environment, the editions and the diagnostic pattern <c>run.py</c> reads are the real adapter's.</summary>
    private static string ReplayAdapter(string recording, string log)
    {
        string real = Path.Combine(SuiteManifest.Root, "adapters", ConformanceSuite.Compiler + ".json");
        var adapter = JsonNode.Parse(File.ReadAllText(real))!.AsObject();
        adapter.Remove("compile-server");
        adapter["compiler"] = AdapterName;
        adapter["hook"] = HookFile;
        var variables = adapter["variables"]!.AsObject();
        variables["recording"] = recording;
        variables["log"] = log;
        return adapter.ToJsonString();
    }

    /// <summary>The recording the hook reads: each distinct (test, operation) once. A control's compile is made by every flagged test
    /// naming it, and each made the same one.</summary>
    private static string Recording(IEnumerable<SuiteObservation> observations)
    {
        var rows = new List<JsonObject>();
        var seen = new HashSet<(string, string)>();
        foreach (ObservedOperation op in observations.SelectMany(o => o.Operations))
        {
            if (!seen.Add((op.Id, op.Operation))) continue;
            rows.Add(new JsonObject
            {
                ["id"] = op.Id,
                ["operation"] = op.Operation,
                ["outcome"] = op.Outcome.ToString().ToLowerInvariant(),
                ["exit"] = op.Exit,
                ["stdout"] = op.Stdout,
                ["stderr"] = op.Stderr,
                ["output-file"] = op.OutputFile is null ? null
                    : new JsonObject { ["name"] = op.OutputFile.Name, ["content"] = Convert.ToBase64String(op.OutputFile.Content) },
            });
        }
        return new JsonArray([.. rows]).ToJsonString();
    }

    private static List<LoggedOperation> ReadLog(string log)
    {
        var operations = new List<LoggedOperation>();
        foreach (string line in File.ReadLines(log).Where(l => l.Length > 0))
        {
            using var doc = JsonDocument.Parse(line);
            JsonElement r = doc.RootElement;
            operations.Add(new(r.GetProperty("id").GetString()!, r.GetProperty("operation").GetString()!,
                [.. r.GetProperty("argv").EnumerateArray().Select(a => a.GetString()!)], r.GetProperty("cwd").GetString()!,
                r.GetProperty("environment").EnumerateObject().ToDictionary(p => p.Name, p => p.Value.GetString()!),
                r.GetProperty("stdin").GetString(),
                r.GetProperty("files").EnumerateObject().ToDictionary(p => p.Name, p => p.Value.GetString()!)));
        }
        return operations;
    }

    /// <summary>Every way what <c>run.py</c> handed an operation differs from what the in-process runner used for the same one, one line
    /// each; empty when they agree. Per logged operation: the command line, parsed by the command's own parser and read through its own
    /// options mapping (<see cref="Program.ToDriverOptions"/>), gives the options the in-process compile used (every public property of
    /// <see cref="CompilerDriver.Options"/> but the paths, so an option added later is compared with no edit here; the paths are held
    /// to the same source, assembly and copy library); a run's environment pins the locales and the message control directory as
    /// <see cref="CutRunner.RunExit"/> does; a run is fed the test's declared standard input; and a compile finds in its directory the
    /// test's source and declared files, byte for byte, and nothing else.</summary>
    internal static IReadOnlyList<string> InputDifferences(string edition, IReadOnlyList<(string Id, JudgedTest Judged)> tests,
        IReadOnlyList<LoggedOperation> log)
    {
        var observed = new Dictionary<(string Id, string Operation), ObservedOperation>();
        foreach (ObservedOperation op in tests.SelectMany(t => t.Judged.Observation.Operations))
            observed.TryAdd((op.Id, op.Operation), op);

        var differences = new List<string>();
        foreach (LoggedOperation op in log)
        {
            string at = $"{edition}/{op.Id} {op.Operation}";
            if (!observed.TryGetValue((op.Id, op.Operation), out ObservedOperation? seen))
            {
                differences.Add($"  {at}: run.py made an operation the in-process runner never made");
                continue;
            }
            SuiteTest test = SuiteManifest.Manifest.Editions[edition][op.Id];
            if (op.Operation == "run") differences.AddRange(RunDifferences(at, op, test));
            else differences.AddRange(CompileDifferences(at, op, seen, test));
        }
        // And the other way: an operation the in-process runner made that run.py never asked for.
        var asked = log.Select(o => (o.Id, o.Operation)).ToHashSet();
        foreach (var (id, operation) in observed.Keys.Where(k => !asked.Contains(k)).Order())
            differences.Add($"  {edition}/{id} {operation}: the in-process runner made it and run.py never asked for it");
        return differences;
    }

    private static IEnumerable<string> RunDifferences(string at, LoggedOperation op, SuiteTest test)
    {
        foreach (var (variable, value) in CutRunner.PinnedEnvironment)
            if (!op.Environment.TryGetValue(variable, out string? got) || got != value)
                yield return $"  {at}: run.py's environment sets {variable} to {got ?? "nothing"}, the in-process run to {value}";
        if (!op.Environment.TryGetValue(CutRunner.McsDirectoryVariable, out string? mcs) || mcs != op.Cwd)
            yield return $"  {at}: run.py's message control directory is {mcs ?? "unset"}, the in-process run's is its working directory {op.Cwd}";
        string? expected = test.Stdin is null ? null : Hash(File.ReadAllBytes(Path.Combine(SuiteManifest.Root, test.Stdin)));
        if (op.Stdin != expected)
            yield return $"  {at}: run.py feeds the program {(op.Stdin is null ? "no standard input" : "input " + op.Stdin)}, "
                + $"the in-process run {(expected is null ? "none" : "the declared input " + expected)}";
    }

    private static IEnumerable<string> CompileDifferences(string at, LoggedOperation op, ObservedOperation seen, SuiteTest test)
    {
        string[] command = [.. op.Argv.Skip(1)];
        var parse = Parser.Value.Command.Parse(command);
        if (parse.Errors.Count > 0)
        {
            yield return $"  {at}: the command line run.py builds does not parse: {string.Join("; ", parse.Errors.Select(e => e.Message))}";
            yield break;
        }
        CompilerDriver.Options theirs = Program.ToDriverOptions(Parser.Value.Resolve(parse)), ours = seen.Options!;
        foreach (PropertyInfo property in typeof(CompilerDriver.Options).GetProperties(BindingFlags.Public | BindingFlags.Instance))
        {
            object? a = property.GetValue(theirs), b = property.GetValue(ours);
            switch (property.Name)
            {
                case nameof(CompilerDriver.Options.SourcePath):
                    if (Path.GetFileName((string)a!) != Path.GetFileName((string)b!) || Path.GetFileName((string)b!) != op.Id + ".cob")
                        yield return $"  {at}: run.py compiles {a}, the in-process runner {b}";
                    break;
                case nameof(CompilerDriver.Options.OutputPath):
                    if (Path.GetFileName((string?)a) != Path.GetFileName((string?)b))
                        yield return $"  {at}: run.py's assembly is {a}, the in-process runner's {b}";
                    break;
                case nameof(CompilerDriver.Options.CopyPaths):
                    // run.py compiles in the working directory, which the command searches first (DOC-A.1-40); the in-process compile names the
                    // directory of its staged source, so each searches the source's own directory and no other.
                    string[] copyOurs = [.. (IEnumerable<string>?)b ?? []], copyTheirs = [.. (IEnumerable<string>?)a ?? []];
                    if (copyTheirs.Length != 0 || copyOurs.Length != 1 || copyOurs[0] != Path.GetDirectoryName(ours.SourcePath))
                        yield return $"  {at}: the copy library differs: run.py's command names [{string.Join(", ", copyTheirs)}] "
                            + $"(and so the working directory), the in-process runner [{string.Join(", ", copyOurs)}] (its source's directory)";
                    break;
                case nameof(CompilerDriver.Options.Listing):
                    // The one accepted difference: the command's DEFAULT listing, on where the edition requires one (§1985:IV.7.1), which the in-process
                    // compile omits because the listing's bytes carry the output directory (the compiled-program cache keeps that out of a compile's
                    // output) and no verdict reads it. The command must still resolve exactly that default, and no other listing.
                    bool commandDefault = a is not null && ours.Edition.RequiresSourceListing && Equals(a, new WiseOwl.Cobol.Listing.ListingRequest());
                    if (!Same(a, b) && !(b is null && commandDefault))
                        yield return $"  {at}: option {property.Name} is {Show(a)} through run.py's command and {Show(b)} in the in-process compile";
                    if (b is null && a is null && ours.Edition.RequiresSourceListing)
                        yield return $"  {at}: the command writes no listing at --std {ours.Edition.Year}, where the edition requires one (§1985:IV.7.1)";
                    break;
                case nameof(CompilerDriver.Options.ReferencePaths):
                    // The driver reads an absent list as an empty one (CompilerDriver: `ReferencePaths ?? []`); the command's parser gives the empty one.
                    if (!Same(a ?? Array.Empty<string>(), b ?? Array.Empty<string>()))
                        yield return $"  {at}: option {property.Name} is {Show(a)} through run.py's command and {Show(b)} in the in-process compile";
                    break;
                default:
                    if (!Same(a, b))
                        yield return $"  {at}: option {property.Name} is {Show(a)} through run.py's command and {Show(b)} in the in-process compile";
                    break;
            }
        }
        // The files the compile finds: the source, and the test's declared files at their places beside it, byte for byte.
        string folder = Path.GetDirectoryName(test.Source)!;
        var expected = test.Files.ToDictionary(f => Path.GetRelativePath(folder, f).Replace('\\', '/'),
            f => Hash(File.ReadAllBytes(Path.Combine(SuiteManifest.Root, f))), StringComparer.Ordinal);
        foreach (var (name, hash) in expected)
            if (!op.Files.TryGetValue(name, out string? got) || got != hash)
                yield return $"  {at}: the declared file {name} is {(got is null ? "absent from" : "different in")} run.py's working directory";
        foreach (string name in op.Files.Keys.Where(n => !expected.ContainsKey(n) && n != op.Id + ".cob" && !n.StartsWith("control/", StringComparison.Ordinal)))
            yield return $"  {at}: run.py's working directory holds {name}, which the test does not declare";
        if (!op.Files.ContainsKey(op.Id + ".cob"))
            yield return $"  {at}: run.py's working directory holds no source {op.Id}.cob";
    }

    private static bool Same(object? a, object? b) =>
        a is IEnumerable sa and not string && b is IEnumerable sb and not string
            ? sa.Cast<object?>().SequenceEqual(sb.Cast<object?>())
            : Equals(a, b);

    private static string Show(object? value) => value switch
    {
        null => "null",
        string s => $"'{s}'",
        IEnumerable items => "[" + string.Join(", ", items.Cast<object?>().Select(Show)) + "]",
        _ => Convert.ToString(value, CultureInfo.InvariantCulture) ?? "",
    };

    private static string Hash(byte[] bytes) => Convert.ToHexStringLower(SHA256.HashData(bytes));
}
