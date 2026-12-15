// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.ComponentModel;
using System.Diagnostics;
using System.Globalization;
using System.Runtime.InteropServices;
using System.Runtime.Versioning;
using Microsoft.Win32.SafeHandles;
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
        // Which of the two killed outcomes a real child gets is the host's, not the observer's: its exit
        // seen within KillWaitMs of the kill is TimedOut, seen later is SurvivedKill, which carries the process so the retry
        // waits for it. On a host 100 % busy a killed child outlived the 5 s wait, and this test went red with no
        // regression. The arms are each pinned deterministically by the stand-ins below; here the kill must have ended
        // the child, which a survivor proves by exiting within the wait the retry itself gives it (SurvivorWaitMs), and one
        // that does not is what the retry would raise: a non-observation.
        Assert.True(obs.Outcome is ProcessOutcome.TimedOut or ProcessOutcome.SurvivedKill, $"{obs.Outcome}: {obs.Detail}");
        if (obs.Outcome == ProcessOutcome.SurvivedKill)
        {
            using SurvivingTree survivor = obs.Survivor!;
            AwaitKilled(survivor.WaitForExit, survivor.ToString(), ProcessObserver.SurvivorWaitMs);
        }
        else
            Assert.Null(obs.Survivor);
        // ⛔ And it is EMPTY on purpose: the partial stdout of a killed run is exactly what must never reach a
        // comparison. If this ever starts returning content, the A12 defect is back.
        Assert.Equal("", obs.Stdout);
    }

    // ── A killed tree that has not ended ──────────────────────────────────────────────
    //
    // The observer reads the result of its wait after the tree's kill: the processes of the tree still alive then. The three
    // arms are driven by in-process stand-ins whose survivors and exits are chosen by the test (no child, no clock decides
    // which arm runs): the tree ends within the wait after its kill; a process of it exits after that wait, while the retry
    // waits for it; it never exits.

    /// <summary>Arm 1: the tree ends within the wait after its kill. The observation is a timeout with no survivor, and its
    /// detail says the process was killed with its tree.</summary>
    [Fact]
    public void AKilledTreeThatEndsWithinTheWait_IsATimeoutWithNoSurvivor()
    {
        var obs = ProcessObserver.ReportKilled(new SurvivingTree([]), 1_000, "measured");

        Assert.Equal(ProcessOutcome.TimedOut, obs.Outcome);
        Assert.Null(obs.Survivor);
        Assert.Contains("did not exit within 1000 ms and was killed with its tree; measured", obs.Detail, StringComparison.Ordinal);
    }

    /// <summary>A killed process's output goes to the observation log as its tail: the last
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

    /// <summary>Arm 2a: a process of the tree is still alive when the wait after the kill ends. The observation does not
    /// claim a completed kill: it names every survivor and carries them for the retry to wait for.</summary>
    [Fact]
    public void AKilledTreeStillAliveAfterTheWait_IsASurvivedKillThatNamesItsSurvivors()
    {
        var waits = new List<(int id, int ms)>();
        HeldProcess StandIn(int id, string name) => new(new TreeMember(id, name), ms => { waits.Add((id, ms)); return true; });
        var obs = ProcessObserver.ReportKilled(new SurvivingTree([StandIn(4242, "cobol"), StandIn(4343, "dotnet")]), 1_000, "measured");

        Assert.Equal(ProcessOutcome.SurvivedKill, obs.Outcome);
        Assert.False(obs.Completed);
        Assert.NotNull(obs.Survivor);
        Assert.Equal([4242, 4343], obs.Survivor!.Processes.Select(p => p.Id));
        Assert.Contains("process 4242 (cobol), process 4343 (dotnet)", obs.Detail, StringComparison.Ordinal);
        Assert.Contains("STILL ALIVE", obs.Detail, StringComparison.Ordinal);
        Assert.DoesNotContain("killed with its tree;", obs.Detail, StringComparison.Ordinal);  // the timeout's claim, untrue here
        Assert.Equal("", obs.Stdout);                                                    // partial output is never returned

        Assert.True(obs.Survivor.WaitForExit(77));                                       // each survivor is waited for on its hold
        Assert.Equal(4242, waits[0].id);
        Assert.Equal(77, waits[0].ms);                                                   // the first wait has the whole allowance
        Assert.Equal(4343, waits[1].id);
        Assert.InRange(waits[1].ms, 0, 77);                                              // the next, what is left of it
    }

    /// <summary>A survivor that exits during the retry's wait (a transient hold): the directory the survivor
    /// held is restored AFTER it exited, and the retry runs and is observed. What held the survivor is released once the
    /// wait is over, before the retry.</summary>
    [Fact]
    public void ARetryWaitsForTheSurvivorToExit_ThenRestoresTheDirectoryAndRuns()
    {
        var (outer, run) = WritingProbeDirectories();
        try
        {
            var events = new List<string>();
            int calls = 0;
            string? createdSeenByRetry = null;
            var survivor = new SurvivingTree([new HeldProcess(new TreeMember(4242, "cobol"),
                ms => { events.Add($"wait 4242 {ms}"); return true; }, new Released(() => events.Add("released 4242")))]);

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
            Assert.Equal(["attempt 1", $"wait 4242 {ProcessObserver.SurvivorWaitMs}", "released 4242", "attempt 2"], events);
            Assert.Equal("False", createdSeenByRetry);
        }
        finally { ScratchDirectory.Remove(outer); }
    }

    /// <summary>Arm 2b/3: a survivor that never exits. The retry is not made, the directory is left as the survivor holds
    /// it (it is not restored over a held file), the non-observation names the process, and what held it is released.</summary>
    [Fact]
    public void ARetryWhoseSurvivorNeverExits_RaisesNamingTheSurvivorAndDoesNotRetry()
    {
        var (outer, run) = WritingProbeDirectories();
        try
        {
            int calls = 0;
            bool released = false;
            var survivor = new SurvivingTree([new HeldProcess(new TreeMember(4242, "cobol"), _ => false, new Released(() => released = true))]);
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
            Assert.DoesNotContain("cannot be restored", ex.Message, StringComparison.Ordinal);   // not mistaken for the restore refusal
            Assert.True(File.Exists(Path.Combine(run, "created.txt")));
            Assert.True(released, "the survivor's hold was not released after the wait for it");
        }
        finally { ScratchDirectory.Remove(outer); }
    }

    /// <summary>A stand-in for what holds a process (a handle), which records its release.</summary>
    private sealed class Released(Action release) : IDisposable
    {
        public void Dispose() => release();
    }

    /// <summary>The real hold: a process held while it runs is seen alive, and after its tree's kill it is seen ended, on what
    /// holds it (a handle open on it, its start time), never by an id another process may have taken since. An id no process
    /// has is held as nothing (process 0: <c>OpenProcess</c> refuses it with <c>ERROR_INVALID_PARAMETER</c>, and
    /// <c>/proc</c> has no entry for it). A one-millisecond wait cannot outlast a sleeper that never ends by itself, and the
    /// tree's kill returns only once the tree is empty, so no clock decides an assertion.</summary>
    [Fact]
    public void AHeldProcess_IsSeenAliveWhileItRuns_AndEndedAfterItsTreesKill()
    {
        Assert.Null(ChildTree.Hold(0));
        using var sleeper = LiveProcess.Start(RunsForever());
        using HeldProcess held = Held(sleeper.Id);
        Assert.False(held.WaitForExit(1));
        sleeper.Kill();                                     // returns once the tree is empty, or raises the non-observation naming a survivor
        Assert.True(held.WaitForExit(0), $"{held} still runs after its tree's kill returned");
    }

    /// <summary>⛔ A TREE'S SURVIVORS ARE THE PROCESSES ALIVE WHEN ITS WAIT ENDS. A wait that, when it runs out, names every
    /// process it holds and has not seen end reports a process that has exited as alive, and the retry then waits for it by an
    /// id that may be another process's. Here the root starts a child that waits for its stdin, and a first wait, run out at
    /// once, names both; the root then ends the child and waits for it, and a second wait names the root and not the child.
    /// On Windows the root is the first process the job lists, so a wait that names every held process it has not seen end
    /// names the exited child after it.</summary>
    [Fact]
    public void ATreesSurvivors_AreTheProcessesAliveWhenItsWaitEnds_NotOneThatEndedBefore()
    {
        string dir = ScratchDirectory.Create("child-tree-survivors-");
        try
        {
            using var root = LiveProcess.Start(Python(Script(dir, "ends.py", EndsItsChildOnALine)));
            int child = int.Parse(root.ExpectLine(), NumberStyles.None, CultureInfo.InvariantCulture);
            using (SurvivingTree both = root.Tree.AwaitEnd(0))
            {
                Assert.Contains(both.Processes, m => m.Id == root.Id);
                Assert.Contains(both.Processes, m => m.Id == child);
            }
            root.Send("end");
            Assert.Equal("ENDED", root.ExpectLine());       // the root has waited for its child: the child has exited
            using SurvivingTree left = root.Tree.AwaitEnd(0);
            Assert.Contains(left.Processes, m => m.Id == root.Id);
            Assert.DoesNotContain(left.Processes, m => m.Id == child);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>⛔ ONLY AN ID NO PROCESS HAS READS AS AN END. A wait that reads every refusal to open a listed process but
    /// <c>ERROR_ACCESS_DENIED</c> as its end passes over a live grandchild holding the output on a host out of a resource,
    /// returns, and leaves the observer reading that output until it ends. Only <c>ERROR_INVALID_PARAMETER</c> says no process
    /// has the id; every other refusal leaves the process unopened, and the wait looks again until its deadline and names
    /// it.</summary>
    [Theory]
    [InlineData(87, true)]                                  // ERROR_INVALID_PARAMETER: no process has the id
    [InlineData(5, false)]                                  // ERROR_ACCESS_DENIED
    [InlineData(8, false)]                                  // ERROR_NOT_ENOUGH_MEMORY
    [InlineData(1450, false)]                               // ERROR_NO_SYSTEM_RESOURCES
    [InlineData(1455, false)]                               // ERROR_COMMITMENT_LIMIT
    public void ARefusedOpen_ReadsAsAnEnd_OnlyWhenNoProcessHasTheId(int error, bool ended) =>
        Assert.Equal(ended, ChildTree.OpenRefusalIsAnEnd(error));

    // ── The tree: the child and every process it starts (ChildTree) ─────────────────────────────────────────────
    //
    // Each witness stands for one class of the gate reds the landing pipeline's measurement counted
    // (DESIGN-landing-pipeline.md §1 and §3.3) and names the record it replays. The children are python scripts written
    // to a scratch directory, so each order of events is a line the test reads, never a delay.

    /// <summary>⛔ A TREE RELEASED WITHOUT A KILL DIES, AS IT DOES WHEN ITS HOST DIES. On Windows the host's death closes the
    /// tree's job's last handle, and releasing the tree here is that event, so the child and the sleeper it started both
    /// exit (NIST DB205A, run without its MCS definitions, busy-looped a core for five hours after its host and worktree
    /// were gone). On Linux releasing the tree kills its members; a dead host does not, by decision (<see cref="ChildTree"/>).</summary>
    [Fact]
    public void ATreeReleasedWithoutAKill_Dies_AsWhenItsHostDies()
    {
        string dir = ScratchDirectory.Create("child-tree-release-");
        HeldProcess? root = null, sleeper = null;
        try
        {
            var psi = Python(Script(dir, "start.py", StartsASleeper));
            psi.RedirectStandardInput = psi.RedirectStandardOutput = true;
            using (var tree = ChildTree.Start(psi))
            {
                root = Held(tree.Root.Id);
                string? said = null;
                using var read = new ManualResetEventSlim();
                _ = StreamPump.Run(() =>
                {
                    try { said = tree.Root.StandardOutput.ReadLine(); }
                    finally { read.Set(); }
                }, "released tree's stdout");
                if (!read.Wait(ObservationBudget.UnitMs))
                    throw new HarnessNonObservationException($"⛔ HARNESS NON-OBSERVATION — {root} named no sleeper within "
                        + $"{ObservationBudget.UnitMs} ms ({tree.Describe()}); this is NOT a value mismatch and NOT a compiler verdict.");
                Assert.True(int.TryParse(said, NumberStyles.None, CultureInfo.InvariantCulture, out int id),
                    $"{root} named no sleeper: it said '{said}'");
                sleeper = Held(id);
                Assert.Contains(tree.Live(), m => m.Id == id);
            }
            AwaitKilled(root.WaitForExit, $"{root}, the root of a released tree", ObservationBudget.UnitMs);
            AwaitKilled(sleeper.WaitForExit, $"{sleeper}, which {root} started, of a released tree (a dead host would orphan it)",
                ObservationBudget.UnitMs);
        }
        finally
        {
            root?.Dispose();
            sleeper?.Dispose();
            ScratchDirectory.Remove(dir);
        }
    }

    /// <summary>⛔ A FILE A GRANDCHILD HOLDS AFTER ITS PARENT EXITS IS READ AFTER THE TREE ENDS. The child starts a grandchild
    /// that inherits none of the observer's pipes (its standard handles the null device, every other handle closed) and
    /// exits at once; the grandchild writes the file, holds it, and finishes it. The observation ends with the tree, so the
    /// read that follows finds the file finished and free; an observer that ends with the root reads it while the
    /// grandchild still writes. It stands for the file-in-use class of gate reds (3 gates):
    /// <c>train-lane-20261201T184213Z-gate1.log</c> line 70, an <see cref="IOException"/> at <c>OemConsoleCli.Run</c>'s read
    /// of a <c>stdout.bin</c> another process still held.</summary>
    [Fact]
    public void AFileAGrandchildHoldsAfterItsParentExits_IsReadAfterTheTreeEnds()
    {
        string dir = ScratchDirectory.Create("child-tree-file-");
        try
        {
            string file = Path.Combine(dir, "held.txt");
            var run = ProcessObserver.ObserveOrThrow(
                Python(Script(dir, "spawn.py", StartsADetachedHolder), Script(dir, "hold.py", WritesHoldsAndFinishes), file));
            Assert.Equal(0, run.ExitCode);
            Assert.Equal("started\ndone\n", HeldFile.ReadAllText(file));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>⛔ A FILE STILL HELD AFTER THE TREE NAMES ITS HOLDER. A process outside the observed tree holds the file (a
    /// live process of the test's own, holding it open for writing and, on Linux, under the exclusive lock a .NET reader's
    /// share is refused by). The read is a <see cref="HarnessNonObservationException"/> that names a process of the holder's
    /// tree (Windows: the Restart Manager's list; Linux: the descriptors <c>/proc</c> shows), never an
    /// <see cref="IOException"/> a test reports as its own red; once the holder is gone the same read returns the file. It
    /// stands for the file-in-use class's other arm: the <see cref="IOException"/> of
    /// <c>train-lane-20261201T184213Z-gate1.log</c> line 70, had its holder been outside the tree.</summary>
    [Fact]
    public void AFileStillHeldAfterTheTree_IsANonObservationThatNamesItsHolder()
    {
        string dir = ScratchDirectory.Create("child-tree-holder-");
        try
        {
            string file = Path.Combine(dir, "held.txt");
            File.WriteAllText(file, "x");
            using (var holder = LiveProcess.Start(Python(Script(dir, "hold.py", HoldsUntilStdinCloses), file)))
            {
                Assert.Equal("HELD", holder.ExpectLine());
                var refused = Assert.Throws<HarnessNonObservationException>(() => HeldFile.ReadAllBytes(file));
                Assert.Contains("held by : ", refused.Message, StringComparison.Ordinal);
                IReadOnlyList<TreeMember> tree = holder.Tree.Live();
                Assert.True(tree.Any(m => refused.Message.Contains($"process {m.Id} (", StringComparison.Ordinal)),
                    $"the non-observation names no process of the holder's tree ({string.Join(", ", tree)}): {refused.Message}");
            }
            Assert.Equal("x", HeldFile.ReadAllText(file));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>⛔ A FILE HELD THROUGH A LINKED DIRECTORY NAMES ITS HOLDER. On Linux the kernel names an open file in
    /// <c>/proc/&lt;id&gt;/fd</c> by its resolved path, every symbolic link in it followed, so the holder of a file read
    /// through a linked directory is found by the file's real path; a search by the path as written finds none and reports
    /// a hold that ended before it was asked. Windows' Restart Manager names a file's users itself.</summary>
    [Fact]
    public void AFileHeldThroughALinkedDirectory_IsANonObservationThatNamesItsHolder()
    {
        if (!OperatingSystem.IsLinux()) return;
        string dir = ScratchDirectory.Create("child-tree-linked-holder-");
        try
        {
            string real = Directory.CreateDirectory(Path.Combine(dir, "real")).FullName;
            string linked = Path.Combine(dir, "linked");
            Directory.CreateSymbolicLink(linked, real);
            string file = Path.Combine(linked, "held.txt");
            File.WriteAllText(file, "x");
            using var holder = LiveProcess.Start(Python(Script(dir, "hold.py", HoldsUntilStdinCloses), file));
            Assert.Equal("HELD", holder.ExpectLine());
            var refused = Assert.Throws<HarnessNonObservationException>(() => HeldFile.ReadAllBytes(file));
            IReadOnlyList<TreeMember> tree = holder.Tree.Live();
            Assert.True(tree.Any(m => refused.Message.Contains($"process {m.Id} (", StringComparison.Ordinal)),
                $"the non-observation names no process of the holder's tree ({string.Join(", ", tree)}): {refused.Message}");
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>A search for a file's holders that could not read every process never calls the hold ended: it says how many
    /// processes it could not read and names the first <see cref="HeldFile.MaxNamedUnread"/>. Only a search that read every
    /// process and found no holder says the hold had ended.</summary>
    [Fact]
    public void TheHoldersReport_NamesWhatItCouldNotRead_AndCallsAHoldEndedOnlyWhenItReadEveryProcess()
    {
        Assert.Equal("no process the platform names (the hold ended before it was asked)", HeldFile.DescribeHolders([], []));
        List<int> unread = [.. Enumerable.Range(1, HeldFile.MaxNamedUnread + 2)];
        string none = HeldFile.DescribeHolders([], unread);
        Assert.DoesNotContain("ended", none, StringComparison.Ordinal);
        Assert.StartsWith($"no process this host could read; not read: {unread.Count} process(es) whose descriptors this host "
            + "may not read (1, 2, ", none, StringComparison.Ordinal);
        Assert.EndsWith($", {HeldFile.MaxNamedUnread}, …)", none, StringComparison.Ordinal);
        Assert.Equal("process 7 (python3); not read: 1 process(es) whose descriptors this host may not read (1)",
            HeldFile.DescribeHolders([new TreeMember(7, "python3")], [1]));
    }

    /// <summary>⛔ AN OUTPUT A PROCESS OUTSIDE THE TREE HOLDS IS A NON-OBSERVATION THAT NAMES IT. On Linux a descendant that
    /// leaves the tree (THE RESIDUE, <see cref="ChildTree"/>: in a session of its own, its environment without the tree's mark,
    /// its parent exited) keeps the stdout and stderr it inherited, so the tree ends while the pipes stay open, and a read of
    /// the output to its end waits for as long as that process lives. The observer reads it
    /// <see cref="ProcessObserver.DrainWaitMs"/> after the tree has ended and reports <see cref="ProcessOutcome.OutputHeld"/>,
    /// naming the holder and returning no output. On Windows no process outside the tree can hold the pipe: every descendant
    /// is in the job, which nothing leaves.</summary>
    [Fact]
    public void AnOutputAProcessOutsideTheTreeHolds_IsANonObservationThatNamesIt()
    {
        if (!OperatingSystem.IsLinux()) return;
        string dir = ScratchDirectory.Create("child-tree-escaped-");
        int escaped = 0;
        try
        {
            string named = Path.Combine(dir, "escaped.pid");
            var obs = ProcessObserver.Observe(Python(Script(dir, "escape.py", LeavesTheTreeHoldingItsOutput), named), null,
                ObservationBudget.OneProcess);
            escaped = int.Parse(File.ReadAllText(named), NumberStyles.None, CultureInfo.InvariantCulture);
            Assert.Equal(ProcessOutcome.OutputHeld, obs.Outcome);
            Assert.Contains($"process {escaped} (", obs.Detail, StringComparison.Ordinal);
            Assert.Equal("", obs.Stdout);
        }
        finally
        {
            EndEscaped(escaped);
            ScratchDirectory.Remove(dir);
        }
    }

    /// <summary>⛔ A LIVE PROCESS WHOSE OUTPUT OUTLIVES ITS TREE: ITS KILL RAISES, ITS DISPOSE RECORDS AND RETURNS. The same
    /// escape under a live process: the explicit kill raises the non-observation naming the process that holds its stderr,
    /// and the dispose records what did not end and returns, because it runs while a test's own failure may be on its way
    /// out and every disposal after it must still run (a test disposes its live processes in a loop, then its directory).</summary>
    [Fact]
    public void ALiveProcessWhoseOutputOutlivesItsTree_RaisesOnItsKill_AndItsDisposeReturns()
    {
        if (!OperatingSystem.IsLinux()) return;
        string dir = ScratchDirectory.Create("child-tree-escaped-live-");
        int escaped = 0;
        LiveProcess? root = null;
        try
        {
            root = LiveProcess.Start(Python(Script(dir, "escape.py", LeavesTheTreeHoldingItsOutput), Path.Combine(dir, "escaped.pid")));
            escaped = int.Parse(root.ExpectLine(), NumberStyles.None, CultureInfo.InvariantCulture);
            var unended = Assert.Throws<HarnessNonObservationException>(root.Kill);
            Assert.Contains($"process {escaped} (", unended.Message, StringComparison.Ordinal);
            LiveProcess disposing = root;
            root = null;                                    // disposed here, whatever its dispose does
            Assert.Null(Record.Exception(disposing.Dispose));
        }
        finally
        {
            EndEscaped(escaped);                            // first: a dispose after a failure above then drains at once
            root?.Dispose();
            ScratchDirectory.Remove(dir);
        }
    }

    /// <summary>⛔ A TREE WHOSE ROOT IS KILLED DIES WHOLE, AN ORPHANED GRANDCHILD WITH IT. The child starts a middle process
    /// that starts a sleeper and exits, so the sleeper is an orphan: no process of the tree is its parent. A kill that walks
    /// the root's descendants by parent (<c>Process.Kill(entireProcessTree: true)</c>) misses it, and it runs on holding
    /// what it holds into the next attempt and the next test; the tree's kill ends it and returns with no survivor. It
    /// stands for the child-no-output class of gate reds (9 gates), whose kills walked parents and waited for the root
    /// alone: <c>train-lane-20261129T065133Z-gate1.log</c> line 48, a holder that printed nothing within its 120 000 ms.</summary>
    [Fact]
    public void ATreeWhoseRootIsKilled_DiesWhole_AnOrphanedGrandchildWithIt()
    {
        string dir = ScratchDirectory.Create("child-tree-orphan-");
        try
        {
            using var root = LiveProcess.Start(Python(Script(dir, "orphan.py", OrphansASleeper)));
            string said = root.ExpectLine();
            Assert.StartsWith("ORPHANED ", said, StringComparison.Ordinal);
            using HeldProcess orphan = Held(int.Parse(said["ORPHANED ".Length..], CultureInfo.InvariantCulture));
            Assert.Contains(root.Tree.Live(), m => m.Id == orphan.Member.Id);

            root.Tree.Root.Kill(entireProcessTree: true);                    // the kill by parent
            root.Tree.Root.WaitForExit();
            Assert.False(orphan.WaitForExit(0), $"{orphan} died with its root: the kill by parent did not miss it, so nothing is proven");

            root.Kill();                                                      // the tree's kill: it returns once the tree is empty
            Assert.True(orphan.WaitForExit(0), $"{orphan} outlived its tree's kill");
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>⛔ A PROCESS IN A SESSION OF ITS OWN IS IN THE TREE, AND DIES WITH IT. The child starts a sleeper that leads a
    /// session of its own (on Linux <c>setsid</c>, as Python's <c>start_new_session</c>, a process job's root and a daemon do;
    /// on Windows a process group of its own with no console), names it and exits, so the sleeper is in no group of the tree
    /// and no process of the tree is its parent. It is the tree's all the same: <see cref="ChildTree.Live"/> lists it, a wait
    /// for the tree's end does not answer that the tree ended while it runs, and the tree's kill ends it and returns with no
    /// survivor. On Linux it is the tree's by the mark it inherited (<see cref="JobMark"/>); a tree that is the process group
    /// alone misses it all three ways, and it runs on after the kill, holding what it holds. A run that fails leaves no process
    /// behind either: a sleeper the tree did not end is ended by its id.</summary>
    [Fact]
    public void AProcessInASessionOfItsOwn_IsInTheTree_AndDiesWithIt()
    {
        string dir = ScratchDirectory.Create("child-tree-session-");
        int id = 0;
        HeldProcess? session = null;
        try
        {
            using var root = LiveProcess.Start(Python(Script(dir, "session.py", StartsASessionAndExits)));
            id = int.Parse(root.ExpectLine(), NumberStyles.None, CultureInfo.InvariantCulture);
            session = Held(id);
            Assert.Equal(0, root.WaitForExit());               // no process of the tree is its parent now
            IReadOnlyList<TreeMember> live = root.Tree.Live();
            Assert.True(live.Any(m => m.Id == id),
                $"{session}, in a session of its own, is not among the tree's live processes ({string.Join(", ", live)})");
            using (SurvivingTree running = root.Tree.AwaitEnd(0))
                Assert.True(running.Processes.Any(m => m.Id == id), $"the tree read ended while {session} ran");
            root.Kill();                                       // returns once the tree is empty, or raises naming a survivor
            Assert.True(session.WaitForExit(0), $"{session} outlived its tree's kill");
        }
        finally
        {
            if (session is not null && !session.WaitForExit(0)) EndEscaped(id);    // unheld: it had ended or was never named
            session?.Dispose();
            ScratchDirectory.Remove(dir);
        }
    }

    /// <summary>What the burner spins for: far above what a waiting shell uses, small enough to cost little.</summary>
    private static readonly TimeSpan Burn = TimeSpan.FromMilliseconds(500);

    /// <summary>What a reading of the tree may fall short of the burner's own clock by: the burner reads the precise process
    /// clock, while <c>/proc</c> counts each of user and system time in whole clock ticks (10 ms at the usual 100 a second) and
    /// Windows in its clock interval (15.6 ms).</summary>
    private static readonly TimeSpan ReadingGrain = TimeSpan.FromMilliseconds(50);

    /// <summary>⛔ A SHELL WHOSE CHILD DOES THE WORK READS THE TREE'S PROCESSOR TIME, NOT THE SHELL'S. The shell runs a burner
    /// that spins until it has used <see cref="Burn"/> and says so; the tree's reading then holds that, short of it by no more
    /// than a reading's grain (<see cref="ReadingGrain"/>), while the shell's own reading stays below it, and the report a
    /// non-observation carries reads the tree. It replays
    /// <c>train-lane-20261203T015015Z-gate1.log</c> lines 51 to 67 (the child-no-output class): <c>ListingCliTests</c>' probe,
    /// <c>cmd.exe /c probe.cmd</c>, killed at 120 000 ms on both attempts, each reading "0.0 s of processor time itself" for
    /// the shell while the <c>cobol</c> it ran held the work.</summary>
    [Fact]
    public void AShellWhoseChildBurnsProcessorTime_ReportsTheTreesTime_NotTheShells()
    {
        string dir = ScratchDirectory.Create("child-tree-burn-");
        try
        {
            string burner = Script(dir, "burn.py", BurnsProcessorTime);
            string python = PythonInstrument.Interpreter.Value;
            string seconds = Burn.TotalSeconds.ToString(CultureInfo.InvariantCulture);
            // cmd.exe's /s keeps the quoted command after /c as it is written; sh's "; exit $?" keeps the shell from exec'ing python.
            var psi = OperatingSystem.IsWindows()
                ? new ProcessStartInfo("cmd.exe", $"/d /s /c \"\"{python}\" \"{burner}\" {seconds}\"")
                : new ProcessStartInfo("/bin/sh") { ArgumentList = { "-c", $"'{python}' '{burner}' {seconds}; exit $?" } };
            using var shell = LiveProcess.Start(psi);
            Assert.Equal("BURNED", shell.ExpectLine());

            TimeSpan tree = shell.Tree.ProcessorTime();
            TimeSpan own = shell.Tree.Root.TotalProcessorTime;
            Assert.True(tree >= Burn - ReadingGrain,
                $"the tree read {tree} of processor time, short of the {Burn} its burner spun for by more than {ReadingGrain}");
            Assert.True(own < Burn - ReadingGrain, $"the shell itself read {own}: it did the work, so nothing is proven");
            Assert.Contains("its tree had used", shell.Tree.Describe(), StringComparison.Ordinal);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>⛔ A CHILD THAT MAKES A JOB OF ITS OWN AT ITS START IS IN ITS TREE FROM BIRTH, AND SO IS WHAT IT STARTS. On
    /// Windows the child's first act is what libuv does for node's first spawn: it makes a job (breakaway allowed and silent,
    /// kill on close) and joins it; then it starts a child of its own, which breaks away from that job silently. The launch
    /// is not refused, the child's join is not refused, and both processes are in the tree's job, because the child was put
    /// in it before it ran an instruction and the tree's job lets nothing break away. That it had run nothing is read, not
    /// inferred: when it is put in the job, every thread of it is suspended (<see cref="ChildTree.AtBirth"/>), which a child
    /// started running fails whether or not it wins the race this time. The suspension is read as the thread's own count of
    /// it (<see cref="Suspensions"/>), which the same thread reads 0 of once the tree has resumed it and it has spoken. A job
    /// assigned after the start loses that race with
    /// ERROR_ACCESS_DENIED: the five gate reds of <c>ArchReviewFleetDriftTests.TheWorkflow_DryRunDrivesEveryArm</c>
    /// (node running <c>test_wf_r2_review.mjs</c>, whose first statement spawns python), and 25 refusals in 40 starts when
    /// a probe held the assignment back up to 100 ms. On Linux there is no job, and the child and what it starts are the
    /// tree's members, in the process group the child leads.</summary>
    [Fact]
    public void AChildThatMakesAJobOfItsOwnAtItsStart_IsInItsTreeFromBirth_AndSoIsWhatItStarts()
    {
        string dir = ScratchDirectory.Create("child-tree-job-");
        try
        {
            // Before the look is set: the interpreter is found by a run of its own, which is a birth too.
            ProcessStartInfo psi = Python(Script(dir, "job.py", JoinsAJobOfItsOwnThenStartsAChild));
            var atBirth = new List<(int Thread, int Suspensions)>();
            ChildTree.AtBirth.Value = born =>
            {
                if (!OperatingSystem.IsWindows()) return;               // only a Windows root is looked at
                foreach (ProcessThread thread in born.Threads) atBirth.Add((thread.Id, Suspensions(thread.Id)));
            };
            LiveProcess started;
            try { started = LiveProcess.Start(psi); }
            finally { ChildTree.AtBirth.Value = null; }
            using var root = started;
            if (OperatingSystem.IsWindows())
            {
                Assert.NotEmpty(atBirth);
                Assert.All(atBirth, thread => Assert.True(thread.Suspensions > 0,
                    $"thread {thread.Thread} of the root was under no suspension when the root was put in its tree's job"));
            }

            string said = root.ExpectLine();
            Assert.StartsWith(OperatingSystem.IsWindows() ? "JOINED " : "NOJOB ", said, StringComparison.Ordinal);
            // The reading tells a suspended thread from a running one: the root's first thread has run, since it has spoken.
            if (OperatingSystem.IsWindows()) Assert.Equal(0, Suspensions(atBirth[0].Thread));
            using HeldProcess child = Held(int.Parse(said[(said.LastIndexOf(' ') + 1)..], CultureInfo.InvariantCulture));
            IReadOnlyList<TreeMember> members = root.Tree.Live();
            Assert.Contains(members, m => m.Id == root.Id);
            Assert.Contains(members, m => m.Id == child.Member.Id);

            root.Kill();
            Assert.True(child.WaitForExit(0), $"{child} outlived its tree's kill");
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>⛔ A BIRTH THAT FAILS KILLS ITS ROOT AND RAISES ITS OWN ERROR. A root the job does not take would wait
    /// suspended, outside any tree, for ever; the failed birth kills it and releases it and the job, and the caller reads
    /// the birth's own error. The birth is made to fail between the root's start and its assignment
    /// (<see cref="ChildTree.AtBirth"/>), with the root held there so its end is read after.</summary>
    [Fact]
    public void ABirthThatFails_KillsItsRoot_AndRaisesItsOwnError()
    {
        if (!OperatingSystem.IsWindows()) return;                       // a birth in a job is Windows'; Linux's tree is read
        // Before the look is set: the interpreter is found by a run of its own, a birth the look would refuse too.
        ProcessStartInfo psi = Python("-c", "pass");
        var refusal = new InvalidOperationException("the witness refuses the birth");
        HeldProcess? root = null;
        ChildTree.AtBirth.Value = born =>
        {
            root = Held(born.Id);
            throw refusal;
        };
        try
        {
            var raised = Assert.ThrowsAny<Exception>(() => ChildTree.Start(psi).Dispose());
            Assert.Same(refusal, raised);
            Assert.NotNull(root);
            AwaitKilled(root.WaitForExit, $"{root}, the root of a failed birth", ObservationBudget.UnitMs);
        }
        finally
        {
            ChildTree.AtBirth.Value = null;
            root?.Dispose();
        }
    }

    /// <summary>⛔ THE UNDOING OF A FAILED BIRTH NEVER REPLACES ITS ERROR. Its kill comes first, and a kill that fails too (a
    /// <see cref="System.ComponentModel.Win32Exception"/> from <c>TerminateProcess</c>) is recorded, never raised; the root and
    /// the job are released either way. Read apart from a real process (<see cref="ChildTree.Undo"/>): none of a test's
    /// processes can be made to refuse its kill.</summary>
    [Fact]
    public void AFailedBirthsUndoing_RecordsAKillThatFails_AndReleasesTheRootAndTheJob()
    {
        var done = new List<string>();
        ChildTree.Undo("process 4242", () =>
        {
            done.Add("kill");
            throw new System.ComponentModel.Win32Exception(5);
        }, () => done.Add("root released"), () => done.Add("job released"));
        Assert.Equal(["kill", "root released", "job released"], done);
    }

    // ── The retry of a program that WRITES────────────────────────────────────────────────
    //
    // The retry policy is exercised through ProcessObserver.ObserveWithRetry with an IN-PROCESS attempt, not a child
    // process under a short budget: a real child killed at a literal 1 s budget makes WHICH attempt a test observes a
    // function of host load (kb/Work PB3022). The first attempt here does what a killed COBOL program leaves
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
    /// ⛔ THE ONE THAT PINS THE DIRECTORY RESTORE. The killed first attempt created <c>created.txt</c> and rewrote <c>data.txt</c>; the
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

    // ── The budget rule ─────────────────────────────────────────────────────────────────────
    //
    // The budget scales with the work a process was started to do: one unit for the process, one per serial round of
    // its children. The two observation tests below put ONE slow child (it sleeps about 3 s) under a 1 s unit: as one
    // process it is killed (it cannot exit in 1 s, so that direction holds on any host), and as a process stated to run
    // children it gets at least the harness unit, so that direction is exactly as robust as every observation the
    // harness makes. Neither direction is a time expectation of this test.

    /// <summary>The unit these tests choose: short, so a child that never finishes costs about 2×1 s.</summary>
    private static readonly ObservationBudget OneSecond = ObservationBudget.For(1_000, children: 0, parallel: 1, "a probe");

    /// <summary>The rule as a table: units = 1 + ceil(children / parallel), and the budget is units × unit. The
    /// 78-process row is the conformance suite's run.py at 8 jobs (39 tests, two processes each).</summary>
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

    /// <summary>A process that waits on its own clock by design (CCVS CM102M's three 30-second delays) gets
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
    /// ⛔ A process past ONE unit is a non-observation, and its report carries the budget, the
    /// work it covered, the process's own processor time and the host's load across each attempt.
    /// </summary>
    /// <remarks>The child never ends by itself (<see cref="RunsForever"/>), so no scheduling can make it finish within
    /// the budget. The budget's clock starts when the observer's wait does, after <c>Process.Start</c> returns and stdin
    /// is closed: with a slow 3 s child, a test host starved for 2 s on a host 85-100 % busy would see it exit before the
    /// wait began, and the wait would return at once with exit 0.</remarks>
    [Fact]
    public void AProcessPastOneUnit_IsANonObservationThatNamesItsWorkAndTheHostLoad()
    {
        var ex = Assert.Throws<HarnessNonObservationException>(
            () => ProcessObserver.ObserveOrThrow(RunsForever(), budget: OneSecond));
        Assert.Contains("budget  : 1000 ms for a probe (1 unit(s) of 1000 ms", ex.Message, StringComparison.Ordinal);
        Assert.Contains("its tree had used", ex.Message, StringComparison.Ordinal);
        Assert.Contains("live process(es)", ex.Message, StringComparison.Ordinal);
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
    /// no probes, and a directory that cannot be probed, say so instead of reporting a number.</summary>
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
    /// is the directory the flush probe times, never the temp directory.</summary>
    [Fact]
    public void TheFlushProbe_OfAStartWithNoWorkingDirectory_TimesTheCurrentDirectory()
    {
        Assert.Equal(Environment.CurrentDirectory, HostLoad.RunDirectory(null));
        Assert.Equal(Environment.CurrentDirectory, HostLoad.RunDirectory(""));
        Assert.Equal(Path.GetTempPath(), HostLoad.RunDirectory(Path.GetTempPath()));
    }

    /// <summary>A non-observation names the command a caller built with <c>ArgumentList</c>, not a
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

    /// <summary>The interpreter that launches here (<see cref="PythonInstrument.Interpreter"/>) running <paramref name="arguments"/>.</summary>
    private static ProcessStartInfo Python(params string[] arguments)
    {
        var psi = new ProcessStartInfo(PythonInstrument.Interpreter.Value);
        foreach (string argument in arguments) psi.ArgumentList.Add(argument);
        return psi;
    }

    /// <summary>Write <paramref name="text"/> as <paramref name="name"/> in <paramref name="directory"/>, and return its path.</summary>
    private static string Script(string directory, string name, string text)
    {
        string path = Path.Combine(directory, name);
        File.WriteAllText(path, text);
        return path;
    }

    /// <summary>Hold process <paramref name="id"/>, which a witness has just seen running and which ends only with its tree.</summary>
    private static HeldProcess Held(int id) => ChildTree.Hold(id)
        ?? throw new Xunit.Sdk.XunitException($"process {id} ended before it was held: it ends only with its tree, so nothing is proven");

    /// <summary>How many suspensions thread <paramref name="id"/> is under: the count a suspension of this witness's own
    /// finds there, which its resume takes back before it returns. The count is the suspension itself, held from the
    /// thread's creation by one created suspended. The scheduler's state of the thread is not the suspension: such a thread
    /// takes its suspension on its first turn on a processor, so it reads Ready, not "Wait, Suspended", for as long as a host
    /// with no processor free keeps it waiting for that turn (the Unit leg of gate run <c>000001-20261213T201343Z</c> read
    /// <c>thread 208848: Ready</c> on a host 97 % busy).</summary>
    [SupportedOSPlatform("windows")]
    private static int Suspensions(int id)
    {
        const uint SuspendResume = 0x0002, Failed = 0xFFFFFFFF;
        using SafeWaitHandle thread = OpenThread(SuspendResume, false, id);
        if (thread.IsInvalid) throw new Win32Exception(Marshal.GetLastPInvokeError(), $"OpenThread({id}) failed");
        uint found = SuspendThread(thread);
        if (found == Failed) throw new Win32Exception(Marshal.GetLastPInvokeError(), $"SuspendThread({id}) failed");
        if (ResumeThread(thread) == Failed) throw new Win32Exception(Marshal.GetLastPInvokeError(), $"ResumeThread({id}) failed");
        return checked((int)found);
    }

    // DllImport, not LibraryImport: the generated stub needs AllowUnsafeBlocks, which no test project sets.
    [DllImport("kernel32.dll", SetLastError = true)]
    private static extern SafeWaitHandle OpenThread(uint access, bool inheritHandle, int threadId);

    [DllImport("kernel32.dll", SetLastError = true)]
    private static extern uint SuspendThread(SafeWaitHandle thread);

    [DllImport("kernel32.dll", SetLastError = true)]
    private static extern uint ResumeThread(SafeWaitHandle thread);

    /// <summary>Wait for a process held while it ran to exit after its tree's kill or release. A killed process can outlive
    /// any wait inside a blocking system call, so one still alive <paramref name="ms"/> later is what the observer's retry
    /// reads it as, a non-observation naming it, never this test's red; one the kill never reached reads so on every run,
    /// and the gate holds that red (UNJUDGED TWICE).</summary>
    private static void AwaitKilled(Func<int, bool> waitForExit, string what, int ms)
    {
        if (!waitForExit(ms))
            throw new HarnessNonObservationException($"⛔ HARNESS NON-OBSERVATION — {what} still ran {ms} ms after its tree's "
                + "end; this is NOT a value mismatch and NOT a compiler verdict.");
    }

    /// <summary>End process <paramref name="id"/>, which a witness let leave its tree and no tree's kill reaches; 0 is none.</summary>
    private static void EndEscaped(int id)
    {
        if (id <= 0) return;
        try
        {
            using var escaped = Process.GetProcessById(id);
            escaped.Kill();
        }
        catch (Exception e) when (e is ArgumentException or InvalidOperationException) { /* it has ended */ }
    }

    /// <summary>Starts a sleeper that inherits none of this process's handles, names it, and waits for its stdin.</summary>
    private const string StartsASleeper = """
        import subprocess, sys
        sleeper = subprocess.Popen([sys.executable, '-c', 'import time\nwhile True: time.sleep(1)'], stdin=subprocess.DEVNULL,
                                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, close_fds=True)
        print(sleeper.pid, flush=True)
        sys.stdin.readline()
        """;

    /// <summary>Starts the script its first argument names, with its second, as a grandchild that inherits none of this
    /// process's handles (its standard handles the null device, every other handle closed), and exits at once.</summary>
    private const string StartsADetachedHolder = """
        import subprocess, sys
        subprocess.Popen([sys.executable, sys.argv[1], sys.argv[2]], stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL,
                         stderr=subprocess.DEVNULL, close_fds=True)
        """;

    /// <summary>Writes the file its argument names, holds it open through a pause its parent's exit falls in, and finishes it.</summary>
    private const string WritesHoldsAndFinishes = """
        import sys, time
        with open(sys.argv[1], 'wb') as f:
            f.write(b'started\n')
            f.flush()
            time.sleep(2)
            f.write(b'done\n')
        """;

    /// <summary>Holds the file its argument names open for writing (on Linux under the exclusive lock a .NET reader's share
    /// is refused by), says so, and keeps it until its stdin closes.</summary>
    private const string HoldsUntilStdinCloses = """
        import sys
        f = open(sys.argv[1], 'ab')
        if sys.platform != 'win32':
            import fcntl
            fcntl.flock(f, fcntl.LOCK_EX)
        print('HELD', flush=True)
        sys.stdin.readline()
        """;

    /// <summary>Starts a middle process that starts a sleeper and exits, so the sleeper is an orphan whose parent is gone;
    /// then names the sleeper and waits for its stdin.</summary>
    private const string OrphansASleeper = """
        import subprocess, sys
        sleeper = "import time\nwhile True: time.sleep(1)"
        middle = ("import subprocess, sys; p = subprocess.Popen([sys.executable, '-c', sys.argv[1]], stdin=subprocess.DEVNULL, "
                  "stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL); print(p.pid)")
        pid = subprocess.run([sys.executable, '-c', middle, sleeper], capture_output=True, text=True, check=True).stdout.strip()
        print('ORPHANED ' + pid, flush=True)
        sys.stdin.readline()
        """;

    /// <summary>Starts a child that waits for its stdin, names it, and waits for a line; then closes the child's stdin, waits
    /// for it to exit, says ENDED, and waits for another line.</summary>
    private const string EndsItsChildOnALine = """
        import subprocess, sys
        child = subprocess.Popen([sys.executable, '-c', 'import sys; sys.stdin.readline()'], stdin=subprocess.PIPE,
                                 stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        print(child.pid, flush=True)
        sys.stdin.readline()
        child.stdin.close()
        child.wait()
        print('ENDED', flush=True)
        sys.stdin.readline()
        """;

    /// <summary>Plants THE RESIDUE (<see cref="ChildTree"/>): runs a middle process that starts a sleeper in a session and
    /// group of its own (<c>setsid</c>), its environment without the tree's mark (<see cref="JobMark.Variable"/>), which keeps
    /// the stdout and stderr it inherits, writes the sleeper's id to the file its argument names and exits; then, the
    /// sleeper's parent gone, prints the id and waits for its stdin.</summary>
    private const string LeavesTheTreeHoldingItsOutput = $$"""
        import subprocess, sys
        middle = ("import os, subprocess, sys\n"
                  "unmarked = {k: v for k, v in os.environ.items() if k != '{{JobMark.Variable}}'}\n"
                  "escaped = subprocess.Popen([sys.executable, '-c', 'import time; time.sleep(3600)'], start_new_session=True, "
                  "env=unmarked)\n"
                  "with open(sys.argv[1], 'w') as f:\n"
                  "    f.write(str(escaped.pid))\n")
        subprocess.run([sys.executable, '-c', middle, sys.argv[1]], check=True)
        with open(sys.argv[1]) as f:
            print(f.read(), flush=True)
        sys.stdin.readline()
        """;

    /// <summary>Starts a sleeper that leads a session of its own (Windows: a process group of its own with no console) and
    /// inherits none of this process's handles, names it, and exits.</summary>
    private const string StartsASessionAndExits = """
        import subprocess, sys
        own = ({'creationflags': subprocess.CREATE_NEW_PROCESS_GROUP | subprocess.DETACHED_PROCESS} if sys.platform == 'win32'
               else {'start_new_session': True})
        sleeper = subprocess.Popen([sys.executable, '-c', 'import time\nwhile True: time.sleep(1)'], stdin=subprocess.DEVNULL,
                                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, close_fds=True, **own)
        print(sleeper.pid, flush=True)
        """;

    /// <summary>Spins until it has used the processor time its argument names in seconds, says so, and waits for its stdin.</summary>
    private const string BurnsProcessorTime = """
        import sys, time
        while time.process_time() < float(sys.argv[1]):
            pass
        print('BURNED', flush=True)
        sys.stdin.readline()
        """;

    /// <summary>On Windows makes a job of its own as its first act, with the limits libuv gives node's (breakaway allowed and
    /// silent, kill on close: JOBOBJECT_EXTENDED_LIMIT_INFORMATION, 144 bytes, its LimitFlags at offset 16) and joins it;
    /// then starts a child, prints the join's result and the child's id, and waits for its stdin.</summary>
    private const string JoinsAJobOfItsOwnThenStartsAChild = """
        import subprocess, sys
        status = 'NOJOB'
        if sys.platform == 'win32':
            import ctypes
            from ctypes import wintypes
            k = ctypes.WinDLL('kernel32', use_last_error=True)
            k.CreateJobObjectW.restype = wintypes.HANDLE
            k.CreateJobObjectW.argtypes = [wintypes.LPVOID, wintypes.LPCWSTR]
            k.SetInformationJobObject.argtypes = [wintypes.HANDLE, ctypes.c_int, ctypes.c_void_p, wintypes.DWORD]
            k.GetCurrentProcess.restype = wintypes.HANDLE
            k.AssignProcessToJobObject.argtypes = [wintypes.HANDLE, wintypes.HANDLE]
            job = k.CreateJobObjectW(None, None)
            limits = (ctypes.c_byte * 144)()
            ctypes.c_uint32.from_buffer(limits, 16).value = 0x800 | 0x1000 | 0x2000
            if not k.SetInformationJobObject(job, 9, limits, 144):
                status = 'LIMITS-REFUSED %d' % ctypes.get_last_error()
            elif k.AssignProcessToJobObject(job, k.GetCurrentProcess()):
                status = 'JOINED'
            else:
                status = 'REFUSED %d' % ctypes.get_last_error()
        child = subprocess.Popen([sys.executable, '-c', 'import sys; sys.stdin.readline()'], stdin=subprocess.PIPE,
                                 stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        print('%s %d' % (status, child.pid), flush=True)
        sys.stdin.readline()
        """;
}
