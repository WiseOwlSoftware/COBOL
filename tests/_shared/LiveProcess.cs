// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Concurrent;
using System.ComponentModel;
using System.Diagnostics;
using System.Text;

namespace WiseOwl.Cobol.Tests.Shared;

/// <summary>
/// A child process that STAYS ALIVE while the test acts on the rest of the machine — the second half of the
/// child-process instruments, beside <see cref="ProcessObserver"/> (which observes a process that RUNS TO
/// COMPLETION). A witness that needs two real run units (a file lock held by one process and tried
/// by another, a lock that dies with its holder, a descendant that inherits what its parent holds) cannot be built
/// from an observation of a finished run: the holder must still be holding when the second process asks.
/// <para>The protocol is the program's own stdin and stdout: the test <see cref="Send"/>s a line the program
/// <c>ACCEPT</c>s and <see cref="ReadLine"/>s a line the program <c>DISPLAY</c>ed, so every step is ordered by a
/// message and never by a delay. ⛔ A line that never comes is a NON-OBSERVATION, bounded by the one harness budget
/// (<see cref="ObservationBudget.UnitMs"/>) and raised as <see cref="HarnessNonObservationException"/> — never a
/// value to compare (plan §11 A12), and never a private literal timeout in a test.</para>
/// </summary>
internal sealed class LiveProcess : IDisposable
{
    private readonly ChildTree _tree;
    private readonly Process _process;
    private readonly StringBuilder _stderr = new();
    private readonly string _command;
    private readonly BlockingCollection<string> _stdout = [];

    /// <summary>The stderr pump (<see cref="StreamPump"/>). A wait for the program's end also waits for it, as
    /// <c>Process.WaitForExit()</c> waited for the event reader it replaces, so <see cref="Stderr"/> after a wait holds
    /// everything the program wrote.</summary>
    private Task _stderrPump = Task.CompletedTask;

    private readonly HostCpuTimes? _hostAtStart = HostLoad.Sample();

    private LiveProcess(ChildTree tree, string command)
    {
        _tree = tree;
        _process = tree.Root;
        _command = command;
    }

    /// <summary>
    /// Start <paramref name="psi"/> and take its FIRST stdout line, the line it prints before the test has sent it anything
    /// (a holder's <c>HELD 00</c>). ⛔ THE OBSERVER'S RETRY RULE ON A LIVE PROCESS'S START (ProcessObserver's
    /// <c>ObserveWithRetry</c>, DESIGN-test-build-ci.md's ProcessObserver row): a first line that does not come within one
    /// harness unit is a start that was not observed, not a failed assertion; the process is killed and started once more,
    /// serialized with every other retry (<see cref="ProcessObserver.RetryGate"/>), so the retry gets the quietest machine
    /// the run can offer, and only a second miss is the non-observation, naming both attempts' processor time and the
    /// host's load. A start that ends before its first line returns null, as <see cref="ReadLine"/> does.
    /// <para>Only the first line: nothing was exchanged yet, so a second start measures what the first would have. A
    /// process killed before its first line held its files only for the life of its process (the holder's lock dies with
    /// it, <c>RunUnitProcessBoundaryTests.AKilledHoldersLockDiesWithItsProcess</c>).</para>
    /// </summary>
    public static LiveProcess StartExpecting(ProcessStartInfo psi, out string? firstLine)
    {
        var (live, line) = FirstLineWithRetry(ProcessObserver.CommandLine(psi), () =>
        {
            var p = Start(psi);
            return (p, p.TryFirstLine(ObservationBudget.UnitMs));
        });
        firstLine = line;
        return live;
    }

    /// <summary>One outcome of waiting for a first line: <c>Observed</c> with its <c>Line</c> (null: the process ended
    /// first), or not, with what the process and the host did (<c>Detail</c>).</summary>
    internal readonly record struct FirstLine(bool Observed, string? Line, string Detail);

    /// <summary>The retry policy of <see cref="StartExpecting"/>, apart from the launch so it is testable without a child
    /// process and without a clock (the shape of <c>ProcessObserver.ObserveWithRetry</c>): <paramref name="attempt"/> starts
    /// one process and waits for its first line.</summary>
    internal static (TProcess Process, string? Line) FirstLineWithRetry<TProcess>(string command,
        Func<(TProcess Process, FirstLine First)> attempt) where TProcess : IDisposable
    {
        var (first, firstLine) = attempt();
        if (firstLine.Observed) return (first, firstLine.Line);
        first.Dispose();
        HarnessLog.Record($"RETRY  {command} :: no first stdout line :: {firstLine.Detail}");
        ProcessObserver.RetryGate.Wait();
        try
        {
            var (second, secondLine) = attempt();
            if (secondLine.Observed)
            {
                HarnessLog.Record($"RECOVERED  {command} :: its first stdout line came at the retry");
                return (second, secondLine.Line);
            }
            second.Dispose();
            HarnessLog.Record($"NON-OBSERVATION  {command} :: no first stdout line :: {secondLine.Detail}");
            throw new HarnessNonObservationException(
                "⛔ HARNESS NON-OBSERVATION — this is NOT a value mismatch and NOT a compiler verdict.\n" +
                $"  command : {command}\n" +
                $"  attempt1: no first stdout line — {firstLine.Detail}\n" +
                $"  attempt2: no first stdout line — {secondLine.Detail}\n" +
                $"  budget  : {ObservationBudget.UnitMs} ms per attempt (WISEOWL_COBOL_RUN_TIMEOUT_MS)\n" +
                $"  The process never printed its first line, so NOTHING was learned about the program under test (plan §11 A12;\n" +
                $"  the observation log at {HarnessLog.Path}).");
        }
        finally { ProcessObserver.RetryGate.Release(); }
    }

    /// <summary>Wait up to <paramref name="ms"/> for the first line (<see cref="StartExpecting"/>).</summary>
    private FirstLine TryFirstLine(int ms)
    {
        if (_stdout.TryTake(out var line, ms)) return new(true, line, "");
        if (_stdout.IsCompleted) return new(true, null, "");
        return new(false, null, $"none within {ms} ms; {Load()}{Environment.NewLine}{Report()}");
    }

    /// <summary>What the process's tree and the host did since its start, for a non-observation: the tree's processor time
    /// and live processes (near zero is blocked or starved, near the wait is spinning; <see cref="ChildTree.Describe"/>) and
    /// the host's load (the observer's diagnosis).</summary>
    private string Load() => $"{_tree.Describe()}; {HostLoad.Describe(_hostAtStart, HostLoad.Sample())}";

    /// <summary>Start <paramref name="psi"/> with all three standard streams redirected and its stderr drained.</summary>
    public static LiveProcess Start(ProcessStartInfo psi)
    {
        psi.RedirectStandardInput = true;
        psi.RedirectStandardOutput = true;
        psi.RedirectStandardError = true;
        psi.UseShellExecute = false;
        psi.CreateNoWindow = true;
        psi.StandardOutputEncoding = new UTF8Encoding(false);
        psi.StandardErrorEncoding = new UTF8Encoding(false);
        psi.StandardInputEncoding = new UTF8Encoding(false);
        // The child starts as the root of a tree of its own: Kill and Dispose end the whole tree, and a host that dies
        // first takes the tree with it on Windows (the job's last handle is this host's).
        var live = new LiveProcess(ChildTree.Start(psi), $"{psi.FileName} {psi.Arguments}");
        // Both streams are read on threads of their own, never the thread pool (a pool read waits behind
        // the tests that block the pool, and the child hangs in a full pipe).
        live._stderrPump = StreamPump.Run(live.PumpStderr, "live stderr");
        _ = StreamPump.Run(live.PumpStdout, "live stdout");
        return live;
    }

    /// <summary>Reads the program's stdout into a queue for as long as it runs, so a line the test never asked for is still there to report when another step
    /// of the test finds nothing to observe (the diagnosis of a hang between two processes needs both processes' output).</summary>
    private void PumpStderr()
    {
        try
        {
            while (_process.StandardError.ReadLine() is { } line) lock (_stderr) _stderr.AppendLine(line);
        }
        catch (Exception e) when (e is IOException or ObjectDisposedException or InvalidOperationException)
        {
            // the process was killed or disposed under the read: stderr is over
        }
    }

    private void PumpStdout()
    {
        try
        {
            while (_process.StandardOutput.ReadLine() is { } line) _stdout.Add(line);
        }
        catch (Exception e) when (e is IOException or ObjectDisposedException or InvalidOperationException)
        {
            // the process was killed or disposed under the read: stdout is over
        }
        finally
        {
            _stdout.CompleteAdding();
        }
    }

    /// <summary>The processes whose state a non-observation reports besides this one: the test's other live processes, whose last words say which step of the
    /// exchange each had reached. Null reports this process alone.</summary>
    public IEnumerable<LiveProcess>? Companions { get; set; }

    /// <summary>This process's state for a failure message: its command, whether it exited, the stdout lines no step took and its stderr.</summary>
    public string Report() =>
        $"'{_command}' ({(_process.HasExited ? "exited with " + _process.ExitCode : "still running")}); stdout not yet read: [{string.Join(" | ", _stdout.ToArray())}]; stderr:{Environment.NewLine}{Stderr}";

    /// <summary>The program's next stdout line, or null when it closed stdout (it exited) first.</summary>
    public string? ReadLine()
    {
        if (_stdout.TryTake(out var line, ObservationBudget.UnitMs)) return line;
        if (_stdout.IsCompleted) return null;
        string everyone = string.Join(Environment.NewLine, (Companions ?? [this]).Select(p => p.Report()));
        throw new HarnessNonObservationException(
            $"⛔ HARNESS NON-OBSERVATION — no stdout line from '{_command}' within {ObservationBudget.UnitMs} ms "
            + $"(WISEOWL_COBOL_RUN_TIMEOUT_MS; {Load()}); this is NOT a value mismatch and NOT a compiler verdict.{Environment.NewLine}{everyone}");
    }

    /// <summary>The program's next stdout line; a program that exited without printing it fails the test with its stderr.</summary>
    public string ExpectLine() =>
        ReadLine() ?? throw new Xunit.Sdk.XunitException(
            $"'{_command}' ended without the stdout line the test was waiting for; stderr:{Environment.NewLine}{Stderr}");

    /// <summary>Send one line to the program's stdin (what its <c>ACCEPT</c> reads).</summary>
    public void Send(string line)
    {
        _process.StandardInput.WriteLine(line);
        _process.StandardInput.Flush();
    }

    /// <summary>Write <paramref name="text"/> to the program's stdin as it is, with no line end added: the keys of a screen
    /// <c>ACCEPT</c>, or a part of a line.</summary>
    public void SendText(string text)
    {
        _process.StandardInput.Write(text);
        _process.StandardInput.Flush();
    }

    public bool HasExited => _process.HasExited;

    /// <summary>The operating-system process id.</summary>
    public int Id => _process.Id;

    /// <summary>The program's tree: its processor time and its live processes, as the launcher's witnesses read them.</summary>
    internal ChildTree Tree => _tree;

    /// <summary>What the program wrote to stderr so far.</summary>
    public string Stderr { get { lock (_stderr) return _stderr.ToString(); } }

    /// <summary>Wait for the program to end by itself (its stdin closed so an <c>ACCEPT</c> cannot block it) and
    /// return its exit code. The unbounded wait is deliberate: a program that never ends is bounded by the gate's
    /// own limit, and a bounded wait here would turn a slow host into a value (plan §11 A12).</summary>
    public int WaitForExit()
    {
        try { _process.StandardInput.Close(); } catch (IOException) { /* it exited first */ }
        _process.WaitForExit();
        _stderrPump.GetAwaiter().GetResult();
        return _process.ExitCode;
    }

    /// <summary>Wait as <see cref="WaitForExit"/> does and assert the exit code. A different code fails with the program's stderr in the message: an exit
    /// assertion over the bare code loses the <c>Unhandled exception</c> text the CLR wrote before it aborted the process (134 on Linux), and an intermittent abort at exit
    /// would then never name its exception.</summary>
    public void ExpectExit(int expected = 0)
    {
        int code = WaitForExit();
        Xunit.Assert.True(code == expected, $"'{_command}' exited with {code}, expected {expected}; stderr:{Environment.NewLine}{Stderr}");
    }

    /// <summary>Wait as <see cref="WaitForExit"/> does and assert a clean end: exit 0 with nothing on stderr, and the stderr in the message when either fails.
    /// The runtime survives a fault it can name without aborting (a messaging thread's or the messaging end's report, <c>MessagingThreads</c>), so the exit code alone would
    /// pass a run that reported one; a test whose program prints nothing to stderr asserts the end this way, and a recurrence of such a fault fails it with its stack.</summary>
    public void ExpectCleanExit()
    {
        ExpectExit();
        string stderr = Stderr;
        Xunit.Assert.True(stderr.Length == 0, $"'{_command}' exited 0 but wrote to stderr:{Environment.NewLine}{stderr}");
    }

    /// <summary>End the program as a crash would: every process of its tree is killed, with no CLOSE, no run-unit
    /// termination and no flush. Returns once the tree is empty, every process of it gone with its handles closed, so every
    /// handle and lock they held is released, and its stderr read to its end. A process still alive
    /// <see cref="ProcessObserver.SurvivorWaitMs"/> after the kill, or a stderr a process outside the tree still holds open
    /// <see cref="ProcessObserver.DrainWaitMs"/> after the tree has ended, is a non-observation that names it.</summary>
    public void Kill()
    {
        if (KillTree() is { } unended)
            throw new HarnessNonObservationException(
                $"⛔ HARNESS NON-OBSERVATION — the tree of '{_command}' was killed and {unended}; this is NOT a value mismatch "
                + "and NOT a compiler verdict.");
    }

    /// <summary>Kill the tree as <see cref="Kill"/> does and release it, recording what did not end in the observation log
    /// rather than raising it: a dispose runs while the test's own failure may be on its way out, and an exception here
    /// would replace that failure and skip every disposal after this one.</summary>
    public void Dispose()
    {
        try
        {
            if (KillTree() is { } unended) HarnessLog.Record($"NOT-ENDED  {_command} :: disposed: its tree was killed and {unended}");
        }
        catch (Exception e) when (e is Win32Exception or IOException or UnauthorizedAccessException or InvalidOperationException)
        {
            HarnessLog.Record($"NOT-ENDED  {_command} :: disposed: its tree's kill failed ({e.GetType().Name}: {e.Message})");
        }
        finally { _tree.Dispose(); }
    }

    /// <summary>Kill the tree, wait for it to be empty and then for its stderr to end. Null when both came; otherwise what
    /// did not end, as a report names it.</summary>
    private string? KillTree()
    {
        using (SurvivingTree survivors = _tree.Kill(ProcessObserver.SurvivorWaitMs))
            if (!survivors.IsEmpty) return $"{survivors} still ran {ProcessObserver.SurvivorWaitMs} ms later";
        _process.WaitForExit();                                 // the tree is empty: the root has exited
        if (!_stderrPump.Wait(ProcessObserver.DrainWaitMs))
            return $"its stderr was still open {ProcessObserver.DrainWaitMs} ms after the tree ended, held by "
                + HeldFile.PipeHolders(_process.StandardError);
        return null;
    }
}
