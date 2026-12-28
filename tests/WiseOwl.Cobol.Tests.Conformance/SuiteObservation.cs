// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Concurrent;
using System.Globalization;
using System.Runtime.ExceptionServices;
using WiseOwl.Cobol.Cli;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>How an operation of the in-process runner ended: it answered, the compiler threw (the crash the adapter's crash exit codes
/// name), or it never finished (<see cref="HarnessNonObservationException"/>).</summary>
internal enum ObservedOutcome { Done, Crashed, Hung }

/// <summary>
/// One operation the in-process runner performed for a test, in the terms of the Wise Owl adapter's operations (<c>compile</c>,
/// <c>flag</c>, <c>run</c>): what <c>run.py</c> would read of the same operation done by the <c>cobol</c> command or the program's
/// own process.
/// </summary>
/// <param name="Id">The test whose source the operation compiled or ran: a flagged test's control compile is the CONTROL's.</param>
/// <param name="Operation"><c>compile</c>, <c>flag</c> or <c>run</c>.</param>
/// <param name="Outcome">How it ended.</param>
/// <param name="Exit">The exit code: a compile's the command's own (<see cref="Program.Report"/>); a run's, its process's, which is
/// judged where the test declares how its run unit ends (DESIGN-conformance-suite.md §3.2).</param>
/// <param name="Stdout">What it wrote to standard output.</param>
/// <param name="Stderr">What it wrote to standard error; a crash's text.</param>
/// <param name="Options">The options a compile used (null for a run): what the structural comparison holds against the command line
/// <c>run.py</c> built for the same operation.</param>
/// <param name="OutputFile">The declared output file the run left in its directory, null when the test declares none or the program
/// left none.</param>
internal sealed record ObservedOperation(string Id, string Operation, ObservedOutcome Outcome, int Exit, string Stdout, string Stderr,
    CompilerDriver.Options? Options, ObservedFile? OutputFile = null);

/// <summary>A file a run left: its name in the run directory and its bytes.</summary>
internal sealed record ObservedFile(string Name, byte[] Content);

/// <summary>What the in-process runner observed while it judged one test (<see cref="ConformanceSuiteRunner.JudgeObserved"/>): every
/// compile and the run, in order. The replay hands these to <c>run.py</c> to judge (<see cref="RunnerReplay"/>).</summary>
internal sealed class SuiteObservation
{
    private readonly List<ObservedOperation> _operations = [];

    /// <summary>The operations in the order they were made.</summary>
    internal IReadOnlyList<ObservedOperation> Operations => _operations;

    /// <summary>A compile that answered: its output as the command prints it, and its exit code (<see cref="Program.Report"/>).</summary>
    internal void Compiled(string id, string operation, CompilerDriver.Options options, CompilerDriver.Result result)
    {
        using var stdout = new StringWriter { NewLine = "\n" };
        using var stderr = new StringWriter { NewLine = "\n" };
        int exit = Program.Report(result, stdout, stderr);
        _operations.Add(new(id, operation, ObservedOutcome.Done, exit, stdout.ToString(), stderr.ToString(), options));
    }

    /// <summary>A compile the compiler crashed on (an exception), recorded as the command reports one: <see cref="Program.RunGuarded"/>, the
    /// command's one last line of defence, prints the fault and its stack and exits <see cref="Program.InternalErrorExitCode"/>, which
    /// <c>run.py</c> reads as a compile that did not translate.</summary>
    internal void Crashed(string id, string operation, CompilerDriver.Options options, Exception crash)
    {
        using var stderr = new StringWriter { NewLine = "\n" };
        string[] command = [Path.GetFileName(options.SourcePath), "--std", options.Edition.Year.ToString(CultureInfo.InvariantCulture)];
        int exit = Program.RunGuarded(command, () => { ExceptionDispatchInfo.Capture(crash).Throw(); return 0; }, stderr);
        _operations.Add(new(id, operation, ObservedOutcome.Crashed, exit, "", stderr.ToString(), options));
    }

    /// <summary>An operation that never finished.</summary>
    internal void Hung(string id, string operation, CompilerDriver.Options? options) =>
        _operations.Add(new(id, operation, ObservedOutcome.Hung, 0, "", "", options));

    /// <summary>The run of a compiled program: its standard output and the output file it left, if one is declared and present.</summary>
    internal void Ran(string id, int exit, string stdout, ObservedFile? outputFile) =>
        _operations.Add(new(id, "run", ObservedOutcome.Done, exit, stdout, "", null, outputFile));
}

/// <summary>A test's verdict with what the in-process runner observed in reaching it.</summary>
internal sealed record JudgedTest(SuiteResult Result, SuiteObservation Observation);

/// <summary>
/// ⛔ THE IN-PROCESS JUDGEMENT OF A MANIFEST TEST, MADE ONCE PER TEST AND HOST. The suite's tests are judged for
/// <c>ConformanceSuiteTests</c> and again by the runner-drift comparison; each judgement compiles (through the compiled-program cache)
/// and runs a program, and the second would repeat the first in the same host. Both read the one judgement here, whichever asks first
/// making it and the other waiting for it, so a host judges a test at most once.
/// </summary>
internal static class JudgedSuite
{
    private static readonly ConcurrentDictionary<(string Edition, string Id), Lazy<JudgedTest>> Judged = new();

    /// <summary>The judgement of manifest test <paramref name="test"/> at <paramref name="edition"/>, made on the first ask.</summary>
    internal static JudgedTest Of(string edition, SuiteTest test) =>
        Judged.GetOrAdd((edition, test.Id), _ => new Lazy<JudgedTest>(() => ConformanceSuiteRunner.JudgeObserved(edition, test),
            LazyThreadSafetyMode.ExecutionAndPublication)).Value;
}
