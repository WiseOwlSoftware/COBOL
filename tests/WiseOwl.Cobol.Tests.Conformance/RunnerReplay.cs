// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections;
using System.Globalization;
using System.Reflection;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using WiseOwl.Cobol.Cli;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>One operation <c>run.py</c> handed the replay adapter's hook, as the hook logged it: the inputs <c>run.py</c> built for it
/// from the real adapter (<c>Replay/replay_hook.py</c>).</summary>
/// <param name="Id">The test whose source the operation concerns.</param>
/// <param name="Operation"><c>compile</c>, <c>flag</c> or <c>run</c>.</param>
/// <param name="Argv">The command <c>run.py</c> filled from the adapter's template, the <c>cobol</c> path first.</param>
/// <param name="Cwd">The operation's working directory.</param>
/// <param name="Environment">EVERY change the environment <c>run.py</c> built for the operation makes to the environment <c>run.py</c>
/// inherited: each variable it set or changed with its value, each it removed with null.</param>
/// <param name="Stdin">The SHA-256 of the standard input fed to a run, null when it is closed.</param>
/// <param name="Files">The files of the working directory before a compile, by relative path, with their SHA-256 (empty for a run).</param>
internal sealed record LoggedOperation(string Id, string Operation, string[] Argv, string Cwd,
    IReadOnlyDictionary<string, string?> Environment, string? Stdin, IReadOnlyDictionary<string, string> Files);

/// <summary>What one replay of <c>run.py</c> over the in-process runner's observations produced.</summary>
/// <param name="Theirs">The verdicts <c>run.py</c> reached, by test id.</param>
/// <param name="Log">The operations it asked for, with the inputs it built.</param>
/// <param name="Inherited">The environment <c>run.py</c> inherited, against which each operation's <see cref="LoggedOperation.Environment"/>
/// is read (empty when it made no operation).</param>
internal sealed record Replayed(Dictionary<string, SuiteResult> Theirs, IReadOnlyList<LoggedOperation> Log,
    IReadOnlyDictionary<string, string> Inherited);

/// <summary>
/// ⛔ <c>run.py</c> JUDGES WHAT THE IN-PROCESS RUNNER OBSERVED (DESIGN-conformance-suite.md §5). The two runners agree
/// when each reaches the same verdict from the same observations, and when they make the same observations. The first needs no
/// compiler and no program: <see cref="Run"/> drives <c>run.py</c> through the REPLAY adapter, the real WiseOwl adapter with its
/// operations answered by <c>Replay/replay_hook.py</c> from the recording of what the in-process runner saw (<see cref="SuiteObservation"/>),
/// so <c>run.py</c>'s whole verdict logic runs at Python speed over the in-process runner's compiles and runs; the one compile the
/// in-process runner does not make as the command does, an 85 compile with the command's default listing (<see cref="CommandCompiles"/>),
/// the hook declines and the real command makes, through the adapter's warm compile server. The second is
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

    /// <summary>The command's parser, built once under the process environment (the one <see cref="CompiledProgramCache.DefaultBackend"/> reads): <see cref="Program.BuildParser"/> is pure.</summary>
    private static readonly Lazy<(System.CommandLine.RootCommand Command, Func<System.CommandLine.ParseResult, CliOptions> Resolve)> Parser =
        new(() => Program.BuildParser(), LazyThreadSafetyMode.ExecutionAndPublication);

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
            // ONE warm compile worker, started only when a compile is declined to the command (CommandCompiles): its cold start is paid once
            // per replay that needs it, and the compiles it serves are a small program's each.
            "--compile-workers", "1",
        };
        foreach ((string id, _) in tests)
        {
            args.Add("--test");
            args.Add(id);
        }
        // The hook answers every run and every compile but the ones it declines to the command's warm worker, so run.py starts at most that
        // one child; the budget is the same supervisor's, sized to the operations (at most RunPyHarness.ProcessesPerTest a test), the one way
        // a test observes run.py (ChildBudgetDriftTests).
        var budget = ObservationBudget.ForSlotHolders(RunPyHarness.ProcessesPerTest * tests.Count, jobs,
            $"run.py replaying {tests.Count} test(s) of the {edition} suite ({jobs} threads, at most one compile worker)");
        ProcessObservation run = PythonInstrument.Run(budget, ConformanceSuite.Harness, [.. args]);
        Assert.True(run.ExitCode is 0 or 1,
            $"run.py could not replay the {edition} suite (exit {run.ExitCode}):\n{run.Stdout}\n{run.Stderr}");
        string inherited = log + ".inherited.json";
        return new(RunPyHarness.ReadResults(edition, results), ReadLog(log),
            File.Exists(inherited) ? JsonSerializer.Deserialize<Dictionary<string, string>>(File.ReadAllText(inherited))! : []);
    }

    /// <summary>⛔ THE COMPILES THE COMMAND MAKES ITSELF: a compile the in-process runner made without the
    /// source listing the command writes by default at an edition that requires one (§1985:IV.7.1; <c>ConformanceSuiteRunner.Options</c>
    /// omits it because a listing reads the compile clock and so is never cached). Its recorded answer is not the command's (the listing
    /// path never ran), so the hook declines it and <c>run.py</c>'s own compile command makes it: every such test's listing path is
    /// compiled and judged by <c>run.py</c>, and <see cref="InputDifferences"/> accepts the missing listing for exactly these.</summary>
    internal static bool CommandCompiles(ObservedOperation op) =>
        op.Options is { Listing: null } options && options.Edition.RequiresSourceListing;

    /// <summary>The replay adapter: the real WiseOwl adapter's own text with the hook named and the recording's and the log's paths as
    /// its two variables. Nothing else differs, which is the point: the templates, the compile server, the environment, the editions and
    /// the diagnostic pattern <c>run.py</c> reads are the real adapter's.</summary>
    private static string ReplayAdapter(string recording, string log)
    {
        string real = Path.Combine(SuiteManifest.Root, "adapters", ConformanceSuite.Compiler + ".json");
        var adapter = JsonNode.Parse(File.ReadAllText(real))!.AsObject();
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
                ["command"] = CommandCompiles(op),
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
                r.GetProperty("environment").EnumerateObject().ToDictionary(p => p.Name, p => p.Value.GetString()),
                r.GetProperty("stdin").GetString(),
                r.GetProperty("files").EnumerateObject().ToDictionary(p => p.Name, p => p.Value.GetString()!)));
        }
        return operations;
    }

    /// <summary>Every way what <c>run.py</c> handed an operation differs from what the in-process runner used for the same one, one line
    /// each; empty when they agree. Per logged operation: the command line, parsed by the command's own parser and read through its own
    /// options mapping (<see cref="Program.ToDriverOptions"/>), gives the options the in-process compile used (every public property of
    /// <see cref="CompilerDriver.Options"/> but the paths, so an option added later is compared with no edit here; the paths are held
    /// to the same source, assembly and copy library); every operation's WHOLE environment equals the in-process runner's
    /// (<see cref="EnvironmentDifferences"/>); a run is fed the test's declared standard input; and a compile finds in its directory the
    /// test's source and declared files, byte for byte, and nothing else.</summary>
    internal static IReadOnlyList<string> InputDifferences(string edition, IReadOnlyList<(string Id, JudgedTest Judged)> tests,
        Replayed replayed)
    {
        IReadOnlyList<LoggedOperation> log = replayed.Log;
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
            differences.AddRange(EnvironmentDifferences(at, op, replayed.Inherited, test));
            if (op.Operation == "run") differences.AddRange(RunDifferences(at, op, test));
            else differences.AddRange(CompileDifferences(at, op, seen, test));
        }
        // And the other way: an operation the in-process runner made that run.py never asked for.
        var asked = log.Select(o => (o.Id, o.Operation)).ToHashSet();
        foreach (var (id, operation) in observed.Keys.Where(k => !asked.Contains(k)).Order())
            differences.Add($"  {edition}/{id} {operation}: the in-process runner made it and run.py never asked for it");
        return differences;
    }

    /// <summary>⛔ THE WHOLE ENVIRONMENT, BOTH WAYS, NO LIST. Each runner starts from the environment it
    /// inherits and changes it: <c>run.py</c> by the adapter's <c>environment</c> (and anything else it does), the in-process runner by
    /// <see cref="CutRunner.ProgramPins"/> for a program's run and by nothing for a compile, which runs inside the test host. Every
    /// variable either side sets, changes or removes is compared, with its value, so an extra variable in the adapter, a pin dropped,
    /// a value changed or a variable removed is a difference whatever its name. The two inherited environments are not compared with
    /// each other, and that is the principled exclusion: they differ only by how this test starts <c>run.py</c>
    /// (<see cref="PythonInstrument"/> sets PYTHONIOENCODING, the child budget its ledger variable), which is the test's
    /// doing, not a runner's, and a user's <c>run.py</c> inherits the user's environment as the in-process runner inherits the host's;
    /// reading the host's own environment here would also race the tests that set a variable in it for a moment.
    /// <para>ONE named difference is accepted, for a compile only: <c>run.py</c> gives every operation the adapter's one environment
    /// (config.py), so its compile carries the program's pins too, which the in-process compile, inside the test host, cannot. It is
    /// inert: the compiler reads the environment only for a directive that names a variable (CompilationInputs.GetEnvironmentVariable,
    /// <c>EveryAmbientReadInTheCompiler_IsRecorded</c>), and none names a pin. A compile is therefore held to the same pins as a run:
    /// any OTHER variable is still a difference.</para>
    /// <para>Variable names compare as the host's environment does: without case on Windows, where Python also upper-cases them.</para></summary>
    private static IEnumerable<string> EnvironmentDifferences(string at, LoggedOperation op, IReadOnlyDictionary<string, string> inherited,
        SuiteTest test)
    {
        var comparer = OperatingSystem.IsWindows() ? StringComparer.OrdinalIgnoreCase : StringComparer.Ordinal;
        var theirs = new Dictionary<string, string?>(op.Environment, comparer);
        // A run also carries the variables its test's header sets (`environment`); a compile never does.
        var ours = new Dictionary<string, string?>(CutRunner.ProgramPins(op.Cwd,
            op.Operation == "run" ? test.Environment?.ToDictionary(v => v.Key, v => (string?)v.Value) : null), comparer);
        var before = new Dictionary<string, string>(inherited, comparer);
        foreach (string variable in theirs.Keys.Union(ours.Keys, comparer).Order(StringComparer.Ordinal))
        {
            string? got = theirs.TryGetValue(variable, out string? t) ? t : before.GetValueOrDefault(variable);
            string? want = ours.TryGetValue(variable, out string? o) ? o : before.GetValueOrDefault(variable);
            if (got != want)
                yield return $"  {at}: run.py's environment has {variable} {(got is null ? "unset" : $"= '{got}'")}, the in-process "
                    + $"{(op.Operation == "run" ? "run's" : "compile's (with the program pins)")} {(want is null ? "unset" : $"= '{want}'")}";
        }
    }

    private static IEnumerable<string> RunDifferences(string at, LoggedOperation op, SuiteTest test)
    {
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
        CliOptions resolved = Parser.Value.Resolve(parse);
        CompilerDriver.Options theirs = Program.ToDriverOptions(resolved), ours = seen.Options!;
        // The back end is the compile's other input, beside its options (CompilerDriver.Compile, kb/Work PB6834): the in-process runner compiles with the cache's default back end
        // (ConformanceSuiteRunner, CompiledProgramCache.Compile), which reads WISEOWL_COBOL_BACKEND as the command line does (BackendSelection), and the command run.py builds is
        // parsed here under the same process environment, so both read the one variable; they must select a back end of the same COMPOSITION (kb/Work PB6855, F8: auto and csharp
        // write the same program today, and are two compositions).
        string theirComposition = Backends.Create(resolved.Backend).Composition, ourComposition = Backends.Create(CompiledProgramCache.DefaultBackend).Composition;
        if (theirComposition != ourComposition)
            yield return $"  {at}: run.py's command selects the back end {theirComposition}, the in-process compile {ourComposition}";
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
                    // compile omits (a listing reads the compile clock, so it is never cached). It is accepted only for a compile the replay had the
                    // command make itself (CommandCompiles), so the listing path ran and run.py judged it; and the command must resolve exactly that
                    // default, and no other listing.
                    bool commandDefault = a is not null && CommandCompiles(seen) && Equals(a, new WiseOwl.Cobol.Listing.ListingRequest());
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
        if (!op.Files.TryGetValue(op.Id + ".cob", out string? source))
        {
            yield return $"  {at}: run.py's working directory holds no source {op.Id}.cob";
            yield break;
        }
        // The source itself: run.py stages it with the adapter's computer-name written over the placeholder (DESIGN-conformance-suite.md §3.3), byte for
        // byte otherwise; the in-process runner stages it through SuiteComputerName. Both read the same bytes, so the hash
        // run.py's staged source has is the one SuiteComputerName gives them.
        string? staged;
        try
        {
            staged = Hash(Encoding.Latin1.GetBytes(SuiteComputerName.Substitute(
                Encoding.Latin1.GetString(File.ReadAllBytes(Path.Combine(SuiteManifest.Root, test.Source))), test.SourceFormat,
                ConformanceSuite.ComputerName)));
        }
        catch (ArgumentException)
        {
            staged = null;
        }
        if (source != staged)
            yield return $"  {at}: run.py stages the source {op.Id}.cob "
                + (staged is null ? "though SuiteComputerName refuses it" : "other than SuiteComputerName stages it")
                + $" (the computer-name {ConformanceSuite.ComputerName}, DESIGN-conformance-suite.md §3.3)";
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
