// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// Keeps the child-process observer collapsed to ONE implementation, and proves it can actually tell a
/// non-observation from a wrong answer.
/// </summary>
/// <remarks>
/// <para>
/// ⛔ THE DEFECT THIS GUARDS (plan §11 A12; DESIGN-test-build-ci.md §3.10). Six copies of "start
/// <c>dotnet</c>, wait N seconds, return whatever came back" existed across five test projects, and every one
/// of them, on a timeout, KILLED THE PROCESS AND RETURNED ITS PARTIAL OR EMPTY STDOUT. The caller then compared
/// that against a golden, so a contention timeout was indistinguishable from a semantic regression — which is
/// the mechanism behind two full Conformance runs on an identical tree returning 4159/4160 then 4160/4160.
/// </para>
/// <para>
/// The extraction alone is not the fix, exactly as <c>TestRepoDriftTests</c> records for the repo-root walkers:
/// writing a fifteen-line process launcher is cheaper in the moment than finding the one that already exists,
/// so the copies grow back one project at a time. The sweeps that make it stay fixed read every test source, so they
/// are the RepoDrift assembly's <c>ProcessObservationDriftTests</c> (kb/Work PB5230); this class proves the observer
/// (<c>feedback_one_rule_one_place</c>, <c>feedback_scan_all_similar</c>).
/// </para>
/// </remarks>
public sealed class ProcessObservationDriftTests
{
    // ── The observer's own behaviour, proven rather than assumed ───────────────────────────────────────────

    /// <summary>The ordinary case still works: a process that finishes yields its real exit code and streams.</summary>
    [Fact]
    public void ACompletedProcess_IsObservedNormally()
    {
        var obs = ProcessObserver.ObserveOrThrow(ExitsWith(7));
        Assert.Equal(ProcessOutcome.Completed, obs.Outcome);
        Assert.Equal(7, obs.ExitCode);
    }

    /// <summary>stdout is captured, not merely awaited.</summary>
    [Fact]
    public void ACompletedProcess_YieldsItsStdout()
    {
        var obs = ProcessObserver.ObserveOrThrow(Echoes("HELLO-FROM-CHILD"));
        Assert.Contains("HELLO-FROM-CHILD", obs.Stdout, StringComparison.Ordinal);
    }

    /// <summary>
    /// ⛔ THE ONE THAT MATTERS. A process that never finishes must raise — never hand back an empty string that
    /// an <c>Assert.Equal(expected, stdout)</c> would report as a wrong answer.
    /// <c>feedback_green_gates_arent_evidence</c>: this is the guard failing once, on purpose, forever.
    /// </summary>
    [Fact]
    public void AProcessThatNeverFinishes_RaisesInsteadOfReturningEmptyOutput()
    {
        // A short budget so the test costs ~2×1s rather than 2×120s; the retry path is exercised either way.
        var ex = Assert.Throws<HarnessNonObservationException>(
            () => ProcessObserver.ObserveOrThrow(RunsForever(), budget: OneSecond));
        Assert.Contains("HARNESS NON-OBSERVATION", ex.Message, StringComparison.Ordinal);
        Assert.Contains("NOT a value mismatch", ex.Message, StringComparison.Ordinal);
        // Both attempts must be reported — a single-attempt message would mean the retry never ran.
        Assert.Contains("attempt1", ex.Message, StringComparison.Ordinal);
        Assert.Contains("attempt2", ex.Message, StringComparison.Ordinal);
    }

    /// <summary>A process that cannot be started produced no observation either, and says which.</summary>
    [Fact]
    public void AProcessThatCannotStart_RaisesAsALaunchFailure()
    {
        var psi = new ProcessStartInfo(ScratchDirectory.Create("wiseowl-cobol-no-such-exe-"));
        var ex = Assert.Throws<HarnessNonObservationException>(() => ProcessObserver.ObserveOrThrow(psi, budget: OneSecond));
        Assert.Contains("LaunchFailed", ex.Message, StringComparison.Ordinal);
    }

    /// <summary>The non-fatal probe reports rather than throws, so a caller that wants to inspect can.</summary>
    [Fact]
    public void Observe_ReportsATimeoutWithoutThrowing()
    {
        var obs = ProcessObserver.Observe(RunsForever(), null, OneSecond);
        // Which of the two killed outcomes a real child gets is the host's, not the observer's (kb/Work PB6707): its exit
        // seen within KillWaitMs of the kill is TimedOut, seen later is SurvivedKill, which carries the process so the retry
        // waits for it. On a host 100 % busy a killed child outlived the 5 s wait, and this test went red with no
        // regression. The arms are each pinned deterministically by the stand-ins below; here the kill must have ended
        // the child, which a survivor proves by exiting within the wait the retry itself gives it (SurvivorWaitMs).
        Assert.True(obs.Outcome is ProcessOutcome.TimedOut or ProcessOutcome.SurvivedKill, $"{obs.Outcome}: {obs.Detail}");
        if (obs.Outcome == ProcessOutcome.SurvivedKill)
            Assert.True(obs.Survivor!.WaitForExit(ProcessObserver.SurvivorWaitMs),
                $"the killed process {obs.Survivor.Id} is still alive {ProcessObserver.SurvivorWaitMs} ms after its kill: {obs.Detail}");
        else
            Assert.Null(obs.Survivor);
        // ⛔ And it is EMPTY on purpose: the partial stdout of a killed run is exactly what must never reach a
        // comparison. If this ever starts returning content, the A12 defect is back.
        Assert.Equal("", obs.Stdout);
    }

    // ── A killed process that has not exited (kb/Work PB4388) ──────────────────────────────────────────────
    //
    // The observer reads the result of its wait after the kill. The three arms are driven by an in-process stand-in whose
    // exit is chosen by the test (no child, no clock decides which arm runs): the process exits within the wait after its
    // kill; it exits after that wait, while the retry waits for it; it never exits.

    /// <summary>Arm 1: the process exits within the wait after its kill. The observation is the timeout it always was, with
    /// no survivor, and its detail may say "killed".</summary>
    [Fact]
    public void AKilledProcessThatExitsWithinTheWait_IsATimeoutWithNoSurvivor()
    {
        var waits = new List<int>();
        var obs = ProcessObserver.ReportKilled(4242, 1_000, "measured", ms => { waits.Add(ms); return true; },
            (_, _) => throw new InvalidOperationException("no survivor to wait for"));

        Assert.Equal(ProcessOutcome.TimedOut, obs.Outcome);
        Assert.Null(obs.Survivor);
        Assert.Equal([ProcessObserver.KillWaitMs], waits);
        Assert.Contains("did not exit within 1000 ms and was killed; measured", obs.Detail, StringComparison.Ordinal);
    }

    /// <summary>A killed process's output goes to the observation log as its tail (kb/Work PB6641): the last
    /// <see cref="ProcessObserver.TailLines"/> non-blank lines of each stream, counted, a long line cut, so a hung build
    /// names the target it stood in.</summary>
    [Fact]
    public void AKilledProcesssTail_KeepsTheLastLinesOfEachStream_Counted_AndKeepsALongLinesEnd()
    {
        string stdout = string.Join("\r\n", Enumerable.Range(1, 50).Select(i => $"line {i}")) + "\r\n\r\n";
        string longLine = "first" + new string('x', ProcessObserver.TailLineChars) + "last";
        string stderr = "\n" + longLine + "\n";
        string tail = ProcessObserver.KilledTail(stdout, stderr);

        Assert.Contains($"stdout ({stdout.Length} char(s); last {ProcessObserver.TailLines} of 50 line(s)): line 11 ⏎ line 12", tail,
            StringComparison.Ordinal);
        Assert.EndsWith($"⏎ line 50 || stderr ({stderr.Length} char(s); last 1 of 1 line(s)): …" + longLine[^ProcessObserver.TailLineChars..],
            tail, StringComparison.Ordinal);
        Assert.DoesNotContain("first", tail, StringComparison.Ordinal);
        Assert.DoesNotContain("line 10 ", tail, StringComparison.Ordinal);
        Assert.Equal("stdout: (nothing written) || stderr: (nothing written)", ProcessObserver.KilledTail("", " \n"));
    }

    /// <summary>Arm 2a: the process is still alive when the wait after its kill ends. The observation does not claim a
    /// completed kill: it names the process and carries it for the retry to wait for.</summary>
    [Fact]
    public void AKilledProcessStillAliveAfterTheWait_IsASurvivedKillThatNamesIt()
    {
        var byId = new List<(int id, int ms)>();
        var obs = ProcessObserver.ReportKilled(4242, 1_000, "measured", _ => false, (id, ms) => { byId.Add((id, ms)); return true; });

        Assert.Equal(ProcessOutcome.SurvivedKill, obs.Outcome);
        Assert.False(obs.Completed);
        Assert.NotNull(obs.Survivor);
        Assert.Equal(4242, obs.Survivor!.Id);
        Assert.Contains("process 4242", obs.Detail, StringComparison.Ordinal);
        Assert.Contains("STILL ALIVE", obs.Detail, StringComparison.Ordinal);
        Assert.DoesNotContain("and was killed", obs.Detail, StringComparison.Ordinal);   // the claim that was untrue
        Assert.Equal("", obs.Stdout);                                                    // partial output is never returned

        Assert.True(obs.Survivor.WaitForExit(77));                                       // the survivor waits by id
        Assert.Equal([(4242, 77)], byId);
    }

    /// <summary>A survivor that exits during the retry's wait (the transient hold of PB4387): the directory the survivor
    /// held is restored AFTER it exited, and the retry runs and is observed.</summary>
    [Fact]
    public void ARetryWaitsForTheSurvivorToExit_ThenRestoresTheDirectoryAndRuns()
    {
        var (outer, run) = WritingProbeDirectories();
        try
        {
            var events = new List<string>();
            int calls = 0;
            string? createdSeenByRetry = null;
            var survivor = new SurvivingProcess(4242, (id, ms) => { events.Add($"wait {id} {ms}"); return true; });

            var obs = ProcessObserver.ObserveWithRetry("probe", OneSecond, run, () =>
            {
                if (++calls == 1)
                {
                    events.Add("attempt 1");
                    File.WriteAllText(Path.Combine(run, "created.txt"), "x");
                    return new ProcessObservation(ProcessOutcome.SurvivedKill, -1, "", "", "still alive", survivor);
                }
                events.Add("attempt 2");
                createdSeenByRetry = File.Exists(Path.Combine(run, "created.txt")).ToString();
                return new ProcessObservation(ProcessOutcome.Completed, 0, "", "", "");
            });

            Assert.Equal(ProcessOutcome.Completed, obs.Outcome);
            Assert.Equal(["attempt 1", $"wait 4242 {ProcessObserver.SurvivorWaitMs}", "attempt 2"], events);
            Assert.Equal("False", createdSeenByRetry);
        }
        finally { ScratchDirectory.Remove(outer); }
    }

    /// <summary>Arm 2b/3: a survivor that never exits. The retry is not made, the directory is left as the survivor holds
    /// it (it is not restored over a held file), and the non-observation names the process.</summary>
    [Fact]
    public void ARetryWhoseSurvivorNeverExits_RaisesNamingTheSurvivorAndDoesNotRetry()
    {
        var (outer, run) = WritingProbeDirectories();
        try
        {
            int calls = 0;
            var survivor = new SurvivingProcess(4242, (_, _) => false);
            var ex = Assert.Throws<HarnessNonObservationException>(() => ProcessObserver.ObserveWithRetry("probe", OneSecond, run, () =>
            {
                ++calls;
                File.WriteAllText(Path.Combine(run, "created.txt"), "x");
                return new ProcessObservation(ProcessOutcome.SurvivedKill, -1, "", "", "still alive", survivor);
            }));

            Assert.Equal(1, calls);
            Assert.Contains("HARNESS NON-OBSERVATION", ex.Message, StringComparison.Ordinal);
            Assert.Contains("process 4242", ex.Message, StringComparison.Ordinal);
            Assert.Contains("attempt2: not run", ex.Message, StringComparison.Ordinal);
            Assert.DoesNotContain("cannot be restored", ex.Message, StringComparison.Ordinal);   // not mistaken for the PB3388 refusal
            Assert.True(File.Exists(Path.Combine(run, "created.txt")));
        }
        finally { ScratchDirectory.Remove(outer); }
    }

    /// <summary>The real by-id wait: a process that is running is waited for and reported alive; once it has exited (or
    /// when no process has the id) it is reported exited. A one-millisecond wait cannot outlast a 30 s sleeper, so no clock
    /// decides the first assertion.</summary>
    [Fact]
    public void TheSurvivorsWaitById_SeesALiveProcessAliveAndAnExitedOneExited()
    {
        using var sleeper = Process.Start(RunsForever())!;
        int id = sleeper.Id;
        try
        {
            Assert.False(SurvivingProcess.WaitForExitById(id, 1));
            sleeper.Kill(entireProcessTree: true);
            sleeper.WaitForExit();
        }
        finally { if (!sleeper.HasExited) sleeper.Kill(entireProcessTree: true); }
        Assert.True(SurvivingProcess.WaitForExitById(id, ObservationBudget.UnitMs));
    }

    /// <summary>⛔ A child the host started dies with the host (kb/Work PB5057). The host's death closes every handle it held;
    /// closing the job's last handle here is that event, so a sleeper in the job must exit, its own child (cmd's ping) with it.
    /// It ran for ever before the job existed: NIST DB205A busy-looped five hours after its host and worktree were gone. On
    /// a host that is not Windows the job does not exist (the decision in <see cref="HostBoundChildren"/>), and says so.</summary>
    [Fact]
    public void AChildInTheHostsJob_DiesWhenTheJobsLastHandleCloses()
    {
        if (!OperatingSystem.IsWindows())
        {
            Assert.Throws<PlatformNotSupportedException>(KillOnCloseJob.Create);
            return;
        }
        using var sleeper = Process.Start(RunsForever())!;
        try
        {
            using (var job = KillOnCloseJob.Create())
            {
                job.Assign(sleeper);
                Assert.False(sleeper.WaitForExit(0), "the sleeper ended before its job closed: nothing was proven");
            }
            Assert.True(sleeper.WaitForExit(ObservationBudget.UnitMs),
                "the job's last handle closed and its process is still running: a dead host would orphan its children");
        }
        finally { if (!sleeper.HasExited) sleeper.Kill(entireProcessTree: true); }
    }

    /// <summary>⛔ The host is in its kill-on-close job before its first child starts (kb/Work PB6117), so a child is born
    /// in it and nothing the child does first can keep it out. The binding used to assign each child after
    /// <c>Process.Start</c>, a race a node child won five times in gates; under that shape the host was never in the job
    /// and this fact was false on every run.</summary>
    [Fact]
    public void TheHost_IsInItsJobBeforeItStartsAChild()
    {
        HostBoundChildren.BindHost();
        if (!OperatingSystem.IsWindows())
        {
            Assert.Null(HostBoundChildren.Job);
            return;
        }
        Assert.True(HostBoundChildren.Job!.ContainsCurrentProcess(),
            "the test host is not in its own kill-on-close job: a child bound after its start can join a job of its own first");
    }

    /// <summary>⛔ A child that joins a job of its own as its first act is still in the host's job (kb/Work PB6117), and
    /// the race the old shape lost is reproduced without a clock. The child (python, through the same Win32 call libuv makes
    /// for node's first spawn) creates a job and joins it, then says so on stdout; only then does the test act, so the
    /// order is a message, never a delay. The host's job holds the child, because the child was born in it. And a job
    /// that already holds a process, as the host's job did when it bound each child after its start, now refuses the
    /// child with ERROR_ACCESS_DENIED, which is the five gate reds' error, named in the exception as the fix requires.</summary>
    [Fact]
    public void AChildThatJoinsAJobOfItsOwnFirst_IsStillInTheHostsJob()
    {
        if (!OperatingSystem.IsWindows())
        {
            Assert.Throws<PlatformNotSupportedException>(KillOnCloseJob.Create);
            return;
        }
        var psi = new ProcessStartInfo("python");
        psi.ArgumentList.Add("-c");
        psi.ArgumentList.Add(
            "import ctypes, sys; from ctypes import wintypes; k = ctypes.WinDLL('kernel32', use_last_error=True); "
            + "k.CreateJobObjectW.restype = wintypes.HANDLE; k.CreateJobObjectW.argtypes = [wintypes.LPVOID, wintypes.LPCWSTR]; "
            + "k.GetCurrentProcess.restype = wintypes.HANDLE; k.AssignProcessToJobObject.argtypes = [wintypes.HANDLE, wintypes.HANDLE]; "
            + "job = k.CreateJobObjectW(None, None); "
            + "print('JOINED' if k.AssignProcessToJobObject(job, k.GetCurrentProcess()) else 'REFUSED %d' % ctypes.get_last_error(), flush=True); "
            + "sys.stdin.readline()");
        using var child = LiveProcess.Start(psi);
        Assert.Equal("JOINED", child.ExpectLine());
        using var handle = Process.GetProcessById(child.Id);
        Assert.True(HostBoundChildren.Job!.Contains(handle),
            "a child that joined a job of its own is not in the host's job: the host's death would orphan it");

        using var sleeper = Process.Start(RunsForever())!;
        try
        {
            using var late = KillOnCloseJob.Create();
            late.Assign(sleeper);
            var refused = Assert.Throws<System.ComponentModel.Win32Exception>(() => late.Assign(handle));
            Assert.Equal(5, refused.NativeErrorCode);                          // ERROR_ACCESS_DENIED
            Assert.Contains("Win32 error 5 (", refused.Message, StringComparison.Ordinal);
        }
        finally { if (!sleeper.HasExited) sleeper.Kill(entireProcessTree: true); }
    }

    // ── The retry of a program that WRITES (kb/Work PB3388)────────────────────────────────────────────────
    //
    // The retry policy is exercised through ProcessObserver.ObserveWithRetry with an IN-PROCESS attempt, not a child
    // process under a short budget: a real child killed at a literal 1 s budget makes WHICH attempt a test observes a
    // function of host load (kb/Work PB1590, PB3022). The first attempt here does what a killed COBOL program leaves
    // behind (writes into the run directory, then reports TimedOut); the second reports the run directory it found.
    // That is NIST IX216A's failure in miniature: its OPEN EXTEND of an absent OPTIONAL file answered 00 on the retry,
    // because the killed attempt had created the file (ISO/IEC 1989:2023 §2023:14.9.27.4 GR17: an absent OPTIONAL file is
    // created and the status is 05). The process-level wiring (Observe over a real child) is covered by the
    // never-finishes tests above; the three call sites that run a program are pinned by the drift test below.

    /// <summary>What the attempts of one probe saw: the retry's view of the run directory.</summary>
    private sealed class WritingAttempts(string run, bool touchBig)
    {
        public int Calls;
        public bool CreatedFileSeenByRetry;
        public string? DataSeenByRetry;

        public ProcessObservation Attempt()
        {
            if (++Calls == 1)
            {
                // The killed first attempt's leftovers: a created file, a file rewritten in place, and (optionally) a
                // change to a file over the copy bound.
                File.WriteAllText(Path.Combine(run, "created.txt"), "x");
                File.WriteAllText(Path.Combine(run, "data.txt"), "after");
                if (touchBig) File.AppendAllText(Path.Combine(run, "big.bin"), "x");
                return new ProcessObservation(ProcessOutcome.TimedOut, -1, "", "", "killed at the budget");
            }
            CreatedFileSeenByRetry = File.Exists(Path.Combine(run, "created.txt"));
            DataSeenByRetry = File.ReadAllText(Path.Combine(run, "data.txt"));
            return new ProcessObservation(ProcessOutcome.Completed, CreatedFileSeenByRetry ? 9 : 0, "", "", "");
        }
    }

    /// <summary>A run directory holding what a chain predecessor leaves a program: a data file the killed attempt
    /// rewrites, a subdirectory, and a file over the copy bound (the runtime assembly's stand-in).</summary>
    private static (string outer, string run) WritingProbeDirectories()
    {
        string outer = ScratchDirectory.Create("WiseOwlCobol_RetryProbe_");
        string run = Path.Combine(outer, "run");
        Directory.CreateDirectory(Path.Combine(run, "sub"));
        File.WriteAllText(Path.Combine(run, "data.txt"), "before");
        File.WriteAllText(Path.Combine(run, "sub", "kept.txt"), "kept");
        File.WriteAllBytes(Path.Combine(run, "big.bin"), new byte[RunDirectoryState.MaxCopiedFileBytes + 1]);
        return (outer, run);
    }

    /// <summary>
    /// ⛔ THE ONE THAT PINS PB3388. The killed first attempt created <c>created.txt</c> and rewrote <c>data.txt</c>; the
    /// retry must find neither and the directory must end as it began. A file over the copy bound that no attempt
    /// touched does not refuse the retry.
    /// </summary>
    [Fact]
    public void ARetryOfAProgramThatWrites_StartsFromTheStateTheFirstAttemptStartedFrom()
    {
        var (outer, run) = WritingProbeDirectories();
        try
        {
            var attempts = new WritingAttempts(run, touchBig: false);
            var obs = ProcessObserver.ObserveWithRetry("probe", OneSecond, run, attempts.Attempt);

            Assert.Equal(2, attempts.Calls);
            Assert.Equal(0, obs.ExitCode);   // 9 = the retry found what the killed attempt created
            Assert.False(attempts.CreatedFileSeenByRetry, "a file the killed attempt created is deleted before the retry");
            Assert.Equal("before", attempts.DataSeenByRetry);   // rewritten in place by the killed attempt, restored
            Assert.False(File.Exists(Path.Combine(run, "created.txt")));
            Assert.Equal("kept", File.ReadAllText(Path.Combine(run, "sub", "kept.txt")));
            Assert.Equal(RunDirectoryState.MaxCopiedFileBytes + 1, new FileInfo(Path.Combine(run, "big.bin")).Length);
        }
        finally { ScratchDirectory.Remove(outer); }
    }

    /// <summary>
    /// The exception path of the restoration. A file over the copy bound that the killed attempt CHANGED cannot be put
    /// back, and the retry is then not made: a non-observation that names the file, never a value measured over a
    /// state that is not the first attempt's.
    /// </summary>
    [Fact]
    public void ARetryWhoseRunDirectoryCannotBeRestored_RaisesInsteadOfMeasuringTheWrongState()
    {
        var (outer, run) = WritingProbeDirectories();
        try
        {
            var attempts = new WritingAttempts(run, touchBig: true);
            var ex = Assert.Throws<HarnessNonObservationException>(
                () => ProcessObserver.ObserveWithRetry("probe", OneSecond, run, attempts.Attempt));

            Assert.Equal(1, attempts.Calls);   // the retry is not made
            Assert.Contains("HARNESS NON-OBSERVATION", ex.Message, StringComparison.Ordinal);
            Assert.Contains("cannot be restored", ex.Message, StringComparison.Ordinal);
            Assert.Contains("big.bin", ex.Message, StringComparison.Ordinal);
            Assert.Contains("attempt2: not run", ex.Message, StringComparison.Ordinal);
        }
        finally { ScratchDirectory.Remove(outer); }
    }

    /// <summary>A caller that names no run directory (a tool run in the repository, which is not the child's to
    /// own) is NOT restored: the retry sees what the killed attempt left. The two behaviours are the caller's choice,
    /// stated at the call, so the test pins that the opt-in is what restores.</summary>
    [Fact]
    public void ARetryWithoutARunDirectory_LeavesTheDirectoryAlone()
    {
        var (outer, run) = WritingProbeDirectories();
        try
        {
            var attempts = new WritingAttempts(run, touchBig: false);
            var obs = ProcessObserver.ObserveWithRetry("probe", OneSecond, runDirectory: null, attempts.Attempt);

            Assert.Equal(9, obs.ExitCode);
            Assert.True(File.Exists(Path.Combine(run, "created.txt")));
        }
        finally { ScratchDirectory.Remove(outer); }
    }

    /// <summary>The abnormal arm of the retry itself: a retry that also observes nothing raises, and the directory it
    /// ran over is the restored one, not the first attempt's leftovers.</summary>
    [Fact]
    public void ARetryThatAlsoTimesOut_RaisesAfterRestoringTheDirectory()
    {
        var (outer, run) = WritingProbeDirectories();
        try
        {
            int calls = 0;
            string? createdSeenByRetry = null;
            var ex = Assert.Throws<HarnessNonObservationException>(() => ProcessObserver.ObserveWithRetry("probe", OneSecond, run, () =>
            {
                if (++calls == 1) File.WriteAllText(Path.Combine(run, "created.txt"), "x");
                else createdSeenByRetry = File.Exists(Path.Combine(run, "created.txt")).ToString();
                return new ProcessObservation(ProcessOutcome.TimedOut, -1, "", "", "killed at the budget");
            }));

            Assert.Equal(2, calls);
            Assert.Equal("False", createdSeenByRetry);
            Assert.Contains("attempt2", ex.Message, StringComparison.Ordinal);
        }
        finally { ScratchDirectory.Remove(outer); }
    }

    // ── The budget rule (kb/Work PB3108) ─────────────────────────────────────────────────────────────────────
    //
    // The budget scales with the work a process was started to do: one unit for the process, one per serial round of
    // its children. The two observation tests below put ONE slow child (it sleeps about 3 s) under a 1 s unit: as one
    // process it is killed (it cannot exit in 1 s, so that direction holds on any host), and as a process stated to run
    // children it gets at least the harness unit, so that direction is exactly as robust as every observation the
    // harness makes. Neither direction is a time expectation of this test.

    /// <summary>The unit these tests choose: short, so a child that never finishes costs about 2×1 s.</summary>
    private static readonly ObservationBudget OneSecond = ObservationBudget.For(1_000, children: 0, parallel: 1, "a probe");

    /// <summary>The rule as a table: units = 1 + ceil(children / parallel), and the budget is units × unit. The
    /// 78-process row is the conformance suite's run.py at 8 jobs (39 tests, two processes each, 2026-10-22).</summary>
    [Theory]
    [InlineData(0, 1, 1)]
    [InlineData(1, 1, 2)]
    [InlineData(1, 8, 2)]
    [InlineData(8, 8, 2)]
    [InlineData(9, 8, 3)]
    [InlineData(24, 8, 4)]
    [InlineData(78, 8, 11)]
    [InlineData(78, 1, 79)]
    [InlineData(2_000, 8, 251)]
    public void TheBudget_ScalesWithTheWork(int children, int parallel, long units)
    {
        var budget = ObservationBudget.For(1_000, children, parallel, "a table row");
        Assert.Equal(units, budget.Units);
        Assert.Equal(units * 1_000, budget.Ms);
        Assert.Contains($"{units} unit(s) of 1000 ms", budget.ToString(), StringComparison.Ordinal);
        Assert.Contains("a table row", budget.ToString(), StringComparison.Ordinal);
    }

    /// <summary>The edges of the rule: one process is one harness unit; a budget past an int clamps (WaitForExit takes
    /// an int) rather than wrapping to a negative wait; and a parallelism below one, a negative child count, a unit
    /// below one or a budget that names no work is refused.</summary>
    [Fact]
    public void TheBudget_IsOneUnitForOneProcess_ClampsAtItsLimit_AndRefusesNonsense()
    {
        Assert.Equal(ObservationBudget.UnitMs, ObservationBudget.OneProcess.Ms);
        Assert.Equal(1, ObservationBudget.OneProcess.Units);
        Assert.Equal(int.MaxValue, ObservationBudget.For(int.MaxValue, children: int.MaxValue, parallel: 1, "huge").Ms);
        Assert.Throws<ArgumentOutOfRangeException>(() => ObservationBudget.For(1_000, children: 1, parallel: 0, "x"));
        Assert.Throws<ArgumentOutOfRangeException>(() => ObservationBudget.For(1_000, children: -1, parallel: 1, "x"));
        Assert.Throws<ArgumentOutOfRangeException>(() => ObservationBudget.For(0, children: 0, parallel: 1, "x"));
        Assert.Throws<ArgumentException>(() => ObservationBudget.For(1_000, children: 0, parallel: 1, " "));
        Assert.Throws<ArgumentOutOfRangeException>(() => ObservationBudget.For(1_000, children: 0, parallel: 1, "x", TimeSpan.FromMilliseconds(-1)));
        Assert.Equal(0, ObservationBudget.OneProcess.OwnWaitMs);
    }

    /// <summary>A process that waits on its own clock by design (kb/Work PB5154, CCVS CM102M's three 30-second delays) gets
    /// its units PLUS the wait, added once and never multiplied by the units, and its report names the wait; the wait
    /// does not count as a unit, and a fractional millisecond rounds up so the stated wait is never shortened.</summary>
    [Theory]
    [InlineData(0, 1, 90_000.0, 1, 91_000)]
    [InlineData(9, 8, 90_000.0, 3, 93_000)]
    [InlineData(0, 1, 0.5, 1, 1_001)]
    public void TheBudget_AddsAStatedOwnWait_OnceOnTopOfTheUnits(int children, int parallel, double waitMs, long units, int ms)
    {
        var budget = ObservationBudget.For(1_000, children, parallel, "a program with delays", TimeSpan.FromMilliseconds(waitMs));
        Assert.Equal(units, budget.Units);
        Assert.Equal(ms, budget.Ms);
        Assert.Contains($"+ {ms - units * 1_000} ms it waits on its own clock", budget.ToString(), StringComparison.Ordinal);
        var waiting = ObservationBudget.OneProcessWaiting(TimeSpan.FromSeconds(90), "CM102M");
        Assert.Equal(ObservationBudget.UnitMs + 90_000L, waiting.Ms);
        Assert.Equal(1, waiting.Units);
    }

    /// <summary>A slow process stated to run children is observed: its budget is at least the harness unit.</summary>
    [Fact]
    public void ASlowProcess_UnderTheBudgetOfItsWork_IsObserved()
    {
        var work = ObservationBudget.For(1_000, children: Math.Max(1, ObservationBudget.UnitMs / 1_000), parallel: 1,
            "a stand-in for a script that runs one child after another");
        Assert.True(work.Ms > ObservationBudget.UnitMs);
        var obs = ProcessObserver.ObserveOrThrow(SleepsAFewSeconds(), budget: work);
        Assert.Equal(ProcessOutcome.Completed, obs.Outcome);
        Assert.Equal(0, obs.ExitCode);
    }

    /// <summary>
    /// ⛔ A process past ONE unit is a non-observation, and its report carries what PB3108 asked for: the budget, the
    /// work it covered, the process's own processor time and the host's load across each attempt.
    /// </summary>
    /// <remarks>The child never ends by itself (<see cref="RunsForever"/>), so no scheduling can make it finish within
    /// the budget. The budget's clock starts when the observer's wait does, after <c>Process.Start</c> returns and stdin
    /// is closed: with the slow 3 s child, a test host starved for 2 s on a host 85-100 % busy saw it exit before the
    /// wait began, and the wait returned at once with exit 0 (gate run 000003-20261101T003516Z, its observation log:
    /// <c>RETRY … ping -n 4 … TimedOut</c>, then <c>RECOVERED … exit 0</c>).</remarks>
    [Fact]
    public void AProcessPastOneUnit_IsANonObservationThatNamesItsWorkAndTheHostLoad()
    {
        var ex = Assert.Throws<HarnessNonObservationException>(
            () => ProcessObserver.ObserveOrThrow(RunsForever(), budget: OneSecond));
        Assert.Contains("budget  : 1000 ms for a probe (1 unit(s) of 1000 ms", ex.Message, StringComparison.Ordinal);
        Assert.Contains("of processor time itself", ex.Message, StringComparison.Ordinal);
        Assert.Contains("durable flush on the run volume:", ex.Message, StringComparison.Ordinal);
        // child-budget-exempt: the expected text of HostLoad's report, sizes nothing.
        Assert.Contains($"host: {Environment.ProcessorCount} logical processor(s)", ex.Message, StringComparison.Ordinal);
        if (OperatingSystem.IsWindows() || OperatingSystem.IsLinux())
            Assert.Contains("% busy across the attempt", ex.Message, StringComparison.Ordinal);
        if (OperatingSystem.IsLinux())
            Assert.Contains("load average", ex.Message, StringComparison.Ordinal);
    }

    /// <summary>The load line's arithmetic, and its honest arm: the busy share is 1 - idle/total across the two
    /// samples, and a host with no reading says so instead of reporting a number.</summary>
    [Fact]
    public void TheHostLoadLine_IsTheBusyShareAcrossTheAttempt_OrSaysItHasNone()
    {
        Assert.Contains("75 % busy across the attempt",
            HostLoad.Describe(new HostCpuTimes(Idle: 100, Total: 1_000), new HostCpuTimes(Idle: 125, Total: 1_100)),
            StringComparison.Ordinal);
        Assert.Contains("processor use not readable on this host", HostLoad.Describe(null, null), StringComparison.Ordinal);
        if (OperatingSystem.IsWindows() || OperatingSystem.IsLinux())
            Assert.NotNull(HostLoad.Sample());
    }

    /// <summary>The flush line's arithmetic (the median and the worst of the probes, in milliseconds) and its honest arms:
    /// no probes, and a directory that cannot be probed, say so instead of reporting a number (kb/Work PB5147).</summary>
    [Fact]
    public void TheDurableFlushLine_IsTheMedianAndWorstOfTheProbes_OrSaysItWasNotProbed()
    {
        Assert.Equal("durable flush on the run volume: median 30.0 ms, worst 160.0 ms of 3 probes; write-through append: median 2.0 ms, worst 7.0 ms of 3 probes",
            HostLoad.DescribeFlushes([TimeSpan.FromMilliseconds(160), TimeSpan.FromMilliseconds(10), TimeSpan.FromMilliseconds(30)],
                [TimeSpan.FromMilliseconds(1), TimeSpan.FromMilliseconds(7), TimeSpan.FromMilliseconds(2)]));
        Assert.Equal("durable flush on the run volume: not probed", HostLoad.DescribeFlushes([], [TimeSpan.FromMilliseconds(1)]));
        Assert.Equal("durable flush on the run volume: not probed", HostLoad.DescribeFlushes([TimeSpan.FromMilliseconds(1)], []));
        Assert.Contains("not probed (", HostLoad.DurableFlushLine(Path.Combine(Path.GetTempPath(), Guid.NewGuid().ToString("N"), "absent")),
            StringComparison.Ordinal);
    }

    /// <summary>A non-observation's line carries the flush time of the run volume, and the probe file it makes is gone.</summary>
    [Fact]
    public void TheDurableFlushProbe_TimesFlushesOnTheDirectory_AndLeavesNothingBehind()
    {
        string dir = ScratchDirectory.Create("WiseOwlCobol_FlushProbe_");
        try
        {
            string line = HostLoad.DurableFlushLine(dir);
            Assert.Contains($"of {HostLoad.FlushProbes} probes; write-through append: median ", line, StringComparison.Ordinal);
            Assert.Empty(Directory.GetFileSystemEntries(dir));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>A start that names no working directory runs its child in this process's current directory, and that
    /// is the directory the flush probe times, never the temp directory (kb/Work PB5147, review R1-2).</summary>
    [Fact]
    public void TheFlushProbe_OfAStartWithNoWorkingDirectory_TimesTheCurrentDirectory()
    {
        Assert.Equal(Environment.CurrentDirectory, HostLoad.RunDirectory(null));
        Assert.Equal(Environment.CurrentDirectory, HostLoad.RunDirectory(""));
        Assert.Equal(Path.GetTempPath(), HostLoad.RunDirectory(Path.GetTempPath()));
    }

    /// <summary>A non-observation names the command a caller built with <c>ArgumentList</c>: before PB3108 the log read a
    /// bare <c>python</c> for every script, run.py included.</summary>
    [Fact]
    public void TheCommandLine_IncludesAnArgumentList()
    {
        var psi = new ProcessStartInfo("python");
        foreach (string a in new[] { "run.py", "--out", "a b" }) psi.ArgumentList.Add(a);
        Assert.Equal("python run.py --out \"a b\"", ProcessObserver.CommandLine(psi));
        Assert.Equal("cmd.exe /c exit", ProcessObserver.CommandLine(new ProcessStartInfo("cmd.exe", "/c exit")));
    }

    // ⛔ THE SHELL COMMANDS ARE WRITTEN PER-OS, NOT TRANSLATED. The first version of this helper took one
    // cmd.exe string and string-replaced `>nul` for `>/dev/null` on POSIX — which left `exit /b 7` intact, and
    // `/bin/sh` does not accept it. The Windows leg was green, the Linux CI leg was red, and the defect was a
    // TRANSLATION that only covered the token I happened to think of. A cross-platform helper validated on one
    // platform is not cross-platform (`feedback_wsl_linux_repro`: build on Windows, RUN under WSL).
    private static ProcessStartInfo Shell(string windows, string posix) =>
        OperatingSystem.IsWindows()
            ? new ProcessStartInfo("cmd.exe", $"/c {windows}")
            : new ProcessStartInfo("/bin/sh", $"-c \"{posix}\"");

    /// <summary>A process that terminates immediately with a chosen exit code.</summary>
    private static ProcessStartInfo ExitsWith(int code) => Shell($"exit /b {code}", $"exit {code}");

    /// <summary>A process that writes one marker line to stdout and exits.</summary>
    private static ProcessStartInfo Echoes(string marker) => Shell($"echo {marker}", $"echo {marker}");

    /// <summary>A process that sleeps about 3 s and exits 0: longer than one 1 s unit on any host.</summary>
    private static ProcessStartInfo SleepsAFewSeconds() => Shell("ping -n 4 127.0.0.1 >nul", "sleep 3");

    /// <summary>A process that never ends by itself (the observer kills its tree), so a test that needs a timeout gets
    /// one whatever the host's load: a 30 s child could still exit before a wait that a starved test host began late.</summary>
    private static ProcessStartInfo RunsForever() =>
        Shell("ping -t 127.0.0.1 >nul", "exec sleep infinity");
}
