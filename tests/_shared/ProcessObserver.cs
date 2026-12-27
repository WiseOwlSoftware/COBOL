// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using System.Text;

namespace WiseOwl.Cobol.Tests.Shared;

/// <summary>
/// THE child-process observer for every test project — one rule, one place, and the rule is:
/// <b>a missing observation is not a negative observation.</b>
/// </summary>
/// <remarks>
/// <para>
/// ⛔ WHY THIS TYPE EXISTS (plan §11 A12; DESIGN-test-build-ci.md §3.10). Six separate copies of "start
/// <c>dotnet</c>, wait 30 seconds, return whatever came back" existed across the test tree
/// (<c>CutRunner.RunExit</c>, <c>AcceptDifferentialTests.AcceptRun</c>, <c>WiseOwlCobolTestBase.CompileAndRun</c>,
/// and three in the legacy <c>EndToEndTestBase</c>). Every one of them handled a timeout the same wrong way:
/// kill the process, return <i>partial or empty stdout</i>, and let the caller compare it against a golden.
/// A contention timeout therefore reported as a VALUE MISMATCH — indistinguishable from a semantic
/// regression. That is the mechanism behind the observation §11 A12 was opened for: two full Conformance runs
/// on an IDENTICAL tree returned 4159/4160 then 4160/4160, and the named test passed in isolation.
/// </para>
/// <para>
/// The fix is not a longer timeout — it is refusing to manufacture a value out of a run that never finished.
/// A process that timed out, was killed, or failed to launch produced NO OBSERVATION, and this type raises
/// <see cref="HarnessNonObservationException"/> rather than hand a caller something to compare. No assertion
/// anywhere can mistake that for a wrong answer, whatever it chose to assert on.
/// </para>
/// <para>
/// ⚖ ON THE RETRY. <see cref="ProcessObserver.ObserveOrThrow"/> re-attempts once before giving up, and that is NOT re-rolling
/// a failed assertion — it is re-attempting a MEASUREMENT THAT DID NOT COMPLETE. Nothing about the compiler
/// was learned on the first attempt, so there is no result being discarded. The retry is serialized behind
/// <see cref="ProcessObserver.RetryGate"/> so it runs with the least contention the run can offer, which is the whole point
/// given that contention is the named cause. Every retry is recorded (see <see cref="HarnessLog"/>) so the rate
/// is measurable rather than assumed — a silent retry would trade one blind spot for another.
/// </para>
/// <para>
/// ⚖ ON THE BUDGET. An attempt is bounded by the work it was started to do, never by one fixed number:
/// <see cref="ObservationBudget"/> gives one harness unit to a process plus one per serial round of the child processes
/// it runs, so a script that compiles a whole suite is not killed by a budget sized for one program. A timeout reports
/// the budget, the work it covered, the processor time and the live processes of the child's whole tree
/// (<see cref="ChildTree"/>: a shell's own reading is 0.0 s while its child does the work) and the host's load across the
/// attempt (<see cref="HostLoad"/>), so a reader can tell a starved process from a hung one.
/// </para>
/// <para>
/// ⛔ A CHILD'S CLOCK STARTS WHEN IT HOLDS ITS SLOT OF THE HOST-WIDE CHILD BUDGET. A leaf process
/// (<see cref="ObservationBudget.IsLeaf"/>) takes one slot of <see cref="ChildSlotPool.Host"/>, sized to the processors and
/// shared by every test host, partition, run.py and gate on the machine, BEFORE it starts and before its budget's clock does,
/// and keeps it until it has exited, so the wait for a slot is never charged to it and the sum of children never exceeds the
/// processors (32 partitions each running run.py at <c>--jobs 8</c> held 203 <c>cobol.exe</c> on 32). A supervisor
/// (<see cref="ObservationBudget.ForSlotHolders"/>) holds none; its children draw theirs inside, and each wait they
/// record in the ledger the observer names for it (<see cref="ChildSlotPool.LedgerVariable"/>) credits the supervisor's
/// budget by the wait divided by its parallelism (<see cref="ProcessObserver.WaitForExitWithCredit"/>).
/// </para>
/// <para>
/// ⛔ A RETRY OF A PROGRAM THAT WRITES STARTS FROM THE FIRST ATTEMPT'S STATE, NOT FROM ITS WRECKAGE.
/// "Nothing was learned on the first attempt" holds only for a child that left nothing behind. A compiled COBOL
/// program killed at the budget has already created, appended to and rewritten files in its run directory, and a retry
/// over those files measures a different input: NIST IX216A's OPEN EXTEND of an absent OPTIONAL file answered 00 (file
/// present, created by the killed attempt) where ISO/IEC 1989:2023 §2023:14.9.27.4 GR17 requires 05, one red in 17,812.
/// A caller that runs a program in a directory names it (<c>runDirectory</c>); the observer records that directory
/// before the first attempt and restores it before the retry (<see cref="RunDirectoryState"/>), or raises the
/// non-observation when it cannot.
/// </para>
/// <para>
/// ⛔ THE CHILD IS ITS TREE, AND A KILLED PROCESS HAS NOT NECESSARILY EXITED. The child starts as the root of a tree
/// of its own (<see cref="ChildTree"/>: a job object on Windows, what /proc reads on Linux), and the observation ends only
/// when the tree is empty: the root has exited and every process it started is gone with its handles closed, so a file the
/// tree wrote is free when the caller reads it. A timeout kills the whole tree. A process killed inside a blocking system
/// call (a <c>MoveFileEx</c> on a loaded ReFS volume) can outlive the wait after its kill, and until it exits it holds the
/// program's files. The wait's result is therefore read: <see cref="ProcessOutcome.SurvivedKill"/> names the processes of
/// the tree still alive, held as they were when the wait ended (<see cref="SurvivingTree"/>), and the retry waits for them
/// (<see cref="ProcessObserver.SurvivorWaitMs"/>) before it restores the run directory, or raises the non-observation
/// naming them, so a transient hold ends in a retried observation and a lasting one in a report that names its cause.
/// </para>
/// <para>
/// ⛔ THE OUTPUT IS READ TO ITS END, BOUNDED. Once the tree has ended no process of it can write the child's pipes, so
/// their end comes as soon as the pumps run; a process outside the tree that still holds one (on Linux, a descendant that
/// left the tree, THE RESIDUE <see cref="ChildTree"/> states, keeping the stdout it inherited) would keep the read waiting
/// for ever. The read waits <see cref="ProcessObserver.DrainWaitMs"/>, and an output still open then is
/// <see cref="ProcessOutcome.OutputHeld"/>, naming the processes that hold it.
/// </para>
/// </remarks>
internal enum ProcessOutcome
{
    /// <summary>The process ran to completion and its exit code and streams are real.</summary>
    Completed,
    /// <summary>The process exceeded its wall-clock budget and was killed. Its output is TRUNCATED, not wrong.</summary>
    TimedOut,
    /// <summary>The process exceeded its budget, its tree was killed, and a process of the tree was STILL ALIVE when the
    /// wait after the kill ended (<see cref="ProcessObserver.KillWaitMs"/>). Everything <see cref="TimedOut"/> says holds,
    /// and so does this: a process that has not exited still holds its files and its processor.
    /// <see cref="ProcessObservation.Survivor"/> names every such process.</summary>
    SurvivedKill,
    /// <summary>The process could not be started at all. Nothing about the program under test was observed.</summary>
    LaunchFailed,
    /// <summary>The tree ended, but its output did not: a process outside the tree still held a pipe the observer reads
    /// when the bounded read of its end ran out (<see cref="ProcessObserver.DrainWaitMs"/>). Its output is INCOMPLETE, not
    /// wrong, and is not returned; the detail names the pipe's holders.</summary>
    OutputHeld,
}

/// <summary>One completed observation of a child process — or an explicit statement that none was made.</summary>
/// <param name="Outcome">Whether the process completed; the other members are real only then.</param>
/// <param name="ExitCode">The process's exit code.</param>
/// <param name="Stdout">The whole of its standard output.</param>
/// <param name="Stderr">The whole of its standard error.</param>
/// <param name="Detail">Why nothing was observed: the budget, the processor time and the live processes; empty for a
/// completed process.</param>
/// <param name="Survivor">The processes of the killed tree that had not exited when the wait after its kill ended, held;
/// set only for <see cref="ProcessOutcome.SurvivedKill"/>, and released by the retry once it has waited for them.</param>
internal readonly record struct ProcessObservation(
    ProcessOutcome Outcome, int ExitCode, string Stdout, string Stderr, string Detail, SurvivingTree? Survivor = null)
{
    public bool Completed => Outcome == ProcessOutcome.Completed;
}

/// <summary>
/// Raised when a child process produced NO observation. Distinct from every assertion failure by TYPE and by
/// message, so a contention red can never be read as a semantic one — in a log, in a CI summary, or by a
/// reviewer skimming a verdict line.
/// </summary>
internal sealed class HarnessNonObservationException(string message) : Exception(message);

internal static class ProcessObserver
{
    /// <summary>Serializes RETRIES only. The first attempt of every test still runs fully parallel, so the
    /// suite pays nothing in the normal case; a retry gets the quietest machine the run can offer. <see cref="LiveProcess.StartExpecting"/>
    /// retries a live process's first line under the same gate.</summary>
    internal static readonly SemaphoreSlim RetryGate = new(1, 1);

    private static long _attempts, _retries, _nonObservations;

    /// <summary>Attempt one observation within <paramref name="budget"/> (<see cref="ObservationBudget"/>: the work
    /// the process was started to do). Never throws for a process-level failure — it REPORTS it, and a timeout's
    /// report says how much processor time the child's tree used, which of its processes were alive, and how loaded the
    /// host was across the attempt, so the next reader can tell load from a hang.</summary>
    public static ProcessObservation Observe(ProcessStartInfo psi, string? stdinText, ObservationBudget budget)
    {
        Interlocked.Increment(ref _attempts);
        psi.RedirectStandardOutput = true;
        psi.RedirectStandardError = true;
        psi.RedirectStandardInput = true;
        psi.UseShellExecute = false;
        psi.CreateNoWindow = true;
        // The standard display device writes UTF-8 (CONFORMANCE.md item 59) — decode the capture the same way, or a wide character in a golden reads back as OEM
        // mojibake (Ω arrives as '╬⌐').
        psi.StandardOutputEncoding = new UTF8Encoding(false);
        psi.StandardErrorEncoding = new UTF8Encoding(false);
        // The ACCEPT device decodes a redirected standard input as UTF-8 (CONFORMANCE.md item 1), so
        // the harness encodes what it pipes the same way; left unset, .NET on Windows encodes it in the console's input
        // code page. BOM-less, or the first record of every run would begin with U+FEFF.
        psi.StandardInputEncoding = new UTF8Encoding(false);

        // ⛔ THE HOST-WIDE CHILD BUDGET: a leaf holds one slot until it has exited, taken BEFORE it starts and
        // before its budget's clock does. A supervisor holds none; its children's waits arrive in a ledger it is given.
        using ChildSlotHold? slot = budget.IsLeaf ? ChildSlotPool.Host.Acquire($"{CommandLine(psi)} (test host pid {Environment.ProcessId})") : null;
        string? ledgerDirectory = null;
        string? ledger = null;
        if (!budget.IsLeaf)
        {
            ledgerDirectory = ScratchDirectory.Create("child-ledger-");
            ledger = Path.Combine(ledgerDirectory, "waits");
            psi.Environment[ChildSlotPool.LedgerVariable] = ledger;
        }
        try
        {
            return ObserveHolding(psi, stdinText, budget, ledger);
        }
        finally
        {
            if (ledgerDirectory is not null) ScratchDirectory.Remove(ledgerDirectory);
        }
    }

    private static ProcessObservation ObserveHolding(ProcessStartInfo psi, string? stdinText, ObservationBudget budget, string? ledger)
    {
        HostCpuTimes? hostAtStart = HostLoad.Sample();
        ChildTree tree;
        try
        {
            // The child and every process it starts are one tree, measured, killed and waited for whole; a host that dies
            // first takes the tree with it on Windows (the job's last handle is this host's).
            tree = ChildTree.Start(psi);
        }
        catch (Exception e)                                     // Win32Exception, IOException, …
        {
            return new ProcessObservation(ProcessOutcome.LaunchFailed, -1, "", "",
                $"could not start '{CommandLine(psi)}': {e.GetType().Name}: {e.Message}");
        }

        using (tree)
        {
            Process proc = tree.Root;
            // Read both streams BEFORE waiting, each on a thread of its own (StreamPump): a child that fills a redirected
            // pipe blocks until it is read, and a read that waits for the thread pool waits behind the tests that block the
            // pool, so the child would hang in its write and be killed at its budget, a non-observation that is really our
            // own deadlock. Each is drained into a buffer the timeout can read while the child still runs.
            var outText = new StringBuilder();
            var errText = new StringBuilder();
            var outTask = StreamPump.Into(proc.StandardOutput, outText, "observe stdout");
            var errTask = StreamPump.Into(proc.StandardError, errText, "observe stderr");
            try
            {
                if (stdinText is not null) proc.StandardInput.Write(stdinText);
            }
            catch (IOException) { /* the child closed stdin first — legitimate, and not our observation */ }
            try { proc.StandardInput.Close(); } catch (IOException) { /* same */ }

            long startedAt = Environment.TickCount64;
            int allowedMs;
            // The wait is for the TREE: the root's exit, then every process it started gone with its handles closed.
            if (!WaitForExitWithCredit(tree.WaitForEnd, () => Environment.TickCount64 - startedAt, budget,
                    () => ledger is null ? 0 : ChildSlotPool.CreditMs(ledger, budget.Parallel), out allowedMs))
            {
                // Read before the kill: what the tree had used and which of its processes ran, and what the host was doing.
                string used = tree.Describe();
                string host = HostLoad.Describe(hostAtStart, HostLoad.Sample());
                string flush = HostLoad.DurableFlushLine(psi.WorkingDirectory);
                // What it had written when it ran out of time goes to the observation log, never to the caller: a hung
                // build's last lines name the target or node it waited on.
                HarnessLog.Record($"KILLED-TAIL  {CommandLine(psi)} :: {KilledTail(Snapshot(outText), Snapshot(errText))}");
                // ⛔ Where it waits, BEFORE the kill: the managed stacks of every process of the tree, an orphaned
                // grandchild among them, in a file beside the observation log, named in the line. A kill ends the evidence.
                string stacks = HungChildStacks.Capture(tree.Live());
                HarnessLog.Record($"KILLED-STACKS  {CommandLine(psi)} :: {stacks}");
                used = $"{used}; {stacks}";
                // ⛔ The whole tree is killed, and the kill's wait is read: a killed process that has not exited holds its
                // files. Its survivors are held, so the retry waits on them after the tree is released.
                SurvivingTree survivors = tree.Kill(KillWaitMs);
                // ⛔ The partial stdout is DELIBERATELY NOT RETURNED as output. Handing a caller a truncated
                // report is what turned a contention timeout into a golden mismatch in the first place.
                return ReportKilled(survivors, allowedMs, $"{used}; {host}; {flush}");
            }
            // ⛔ The output is read to its end, bounded: no process of the tree is left to write it, so it ends as soon as
            // the pumps run, unless a process outside the tree holds a pipe (on Linux, a descendant that left the tree).
            if (!Task.WaitAll([outTask, errTask], DrainWaitMs))
                return new ProcessObservation(ProcessOutcome.OutputHeld, proc.ExitCode, "", "",
                    $"its tree ended (exit {proc.ExitCode}) and its output was still open {DrainWaitMs} ms later: "
                    + string.Join("; ", new[] { ("stdout", outTask, proc.StandardOutput), ("stderr", errTask, proc.StandardError) }
                        .Where(pipe => !pipe.Item2.IsCompleted)
                        .Select(pipe => $"{pipe.Item1} held by {HeldFile.PipeHolders(pipe.Item3)}")));
            return new ProcessObservation(ProcessOutcome.Completed, proc.ExitCode,
                outText.ToString(), errText.ToString(), "");
        }
    }

    /// <summary>Wait for the process within its budget, extended by the waits its children recorded for a slot of the host-wide
    /// child budget: when the budget runs out, <paramref name="creditMs"/> (the ledger's waits over the
    /// supervisor's parallelism) is added to it, and the wait goes on while the allowance grows past the time spent. A leaf has
    /// no credit and keeps its budget exactly. <paramref name="allowedMs"/> is the allowance at the end, for the report. The
    /// clock and the credit are injected, so a test steps both and no wall clock decides.</summary>
    /// <returns>True when the process exited.</returns>
    internal static bool WaitForExitWithCredit(Func<int, bool> waitForExit, Func<long> elapsedMs, ObservationBudget budget,
        Func<long> creditMs, out int allowedMs)
    {
        allowedMs = budget.Ms;
        while (true)
        {
            long remaining = allowedMs - elapsedMs();
            if (remaining > 0 && waitForExit((int)Math.Min(remaining, int.MaxValue))) return true;
            long next = budget.Ms + creditMs();
            if (next <= allowedMs && elapsedMs() >= allowedMs) return false;
            allowedMs = (int)Math.Min(int.MaxValue, Math.Max(allowedMs, next));
        }
    }

    private static string Snapshot(StringBuilder text)
    {
        lock (text) return text.ToString();
    }

    /// <summary>How many lines of a killed process's output <see cref="KilledTail"/> keeps from each stream, and how much
    /// of one line.</summary>
    internal const int TailLines = 40, TailLineChars = 400;

    /// <summary>The last <see cref="TailLines"/> non-blank lines of each stream of a killed process, as one log line: lines
    /// joined by " ⏎ ", each cut at <see cref="TailLineChars"/> characters, each stream's line count stated, so a reader
    /// of the observation log sees where the process stood when it was killed.</summary>
    internal static string KilledTail(string stdout, string stderr)
    {
        static string Tail(string name, string text)
        {
            string[] lines = text.Split(["\r\n", "\n"], StringSplitOptions.None)
                .Where(l => l.Trim().Length > 0).ToArray();
            if (lines.Length == 0) return $"{name}: (nothing written)";
            // A long line keeps its END: what a process wrote last is what names where it stopped. `git ls-files -z` writes
            // its whole list as one line, and only its last path and the count of characters say whether the list was
            // complete when the process was killed.
            var kept = lines.Skip(Math.Max(0, lines.Length - TailLines))
                .Select(l => l.TrimEnd())
                .Select(l => l.Length <= TailLineChars ? l : "…" + l[^TailLineChars..]);
            return $"{name} ({text.Length} char(s); last {Math.Min(TailLines, lines.Length)} of {lines.Length} line(s)): "
                + string.Join(" ⏎ ", kept);
        }
        return Tail("stdout", stdout) + " || " + Tail("stderr", stderr);
    }

    /// <summary>How long <see cref="Observe"/> waits for the tree to be empty after it kills it; it stops waiting then, and
    /// <see cref="ReportKilled"/> says whether a process of it was still alive.</summary>
    internal const int KillWaitMs = 5_000;

    /// <summary>How long <see cref="ObserveWithRetry"/> waits for the processes that survived their tree's kill to exit
    /// before it refuses the retry, naming them.</summary>
    internal const int SurvivorWaitMs = 60_000;

    /// <summary>How long a child's output is read after its tree has ended, by <see cref="Observe"/> and by
    /// <see cref="LiveProcess"/>'s kill, before the pipes still open are named: no process of the tree is left to write
    /// them, so their end comes as soon as the pumps run.</summary>
    internal const int DrainWaitMs = 5_000;

    /// <summary>The observation of a process whose budget ran out and whose tree has just been killed. A kill is a request,
    /// and a process is dead only when it has exited: <paramref name="survivors"/> are the processes of the tree still alive
    /// <see cref="KillWaitMs"/> after the kill (<see cref="ChildTree.Kill"/>), and they decide what the observation may say.
    /// None is <see cref="ProcessOutcome.TimedOut"/>; any is <see cref="ProcessOutcome.SurvivedKill"/>, which names them and
    /// carries them, held, so the retry can wait for them before it touches the files they hold.</summary>
    /// <param name="survivors">The processes of the killed tree still alive when the wait after the kill ended, held. The
    /// observation owns them: an empty set is released here, and a carried one by the retry once it has waited.</param>
    /// <param name="budgetMs">The budget the process exceeded.</param>
    /// <param name="measured">What was measured before the kill: the tree's processor time and processes, and the host's load.</param>
    internal static ProcessObservation ReportKilled(SurvivingTree survivors, int budgetMs, string measured)
    {
        if (survivors.IsEmpty)
        {
            survivors.Dispose();
            return new ProcessObservation(ProcessOutcome.TimedOut, -1, "", "",
                $"process did not exit within {budgetMs} ms and was killed with its tree; {measured}");
        }
        return new ProcessObservation(ProcessOutcome.SurvivedKill, -1, "", "",
            $"process did not exit within {budgetMs} ms, and its tree was killed and was STILL ALIVE {KillWaitMs} ms later ({survivors}); {measured}",
            survivors);
    }

    /// <summary>
    /// Observe, re-attempting once (serialized) if the first attempt observed nothing, and raising
    /// <see cref="HarnessNonObservationException"/> if the second attempt observes nothing either. Callers get
    /// a real exit code and real streams, or an exception — never a fabricated value.
    /// </summary>
    /// <param name="psi">The command, its working directory and its environment.</param>
    /// <param name="stdinText">What the process reads from its standard input, which then ends; null for an input that ends at once.</param>
    /// <param name="budget">The work the process was started to do (<see cref="ObservationBudget"/>); null is
    /// <see cref="ObservationBudget.OneProcess"/>, the budget of one program or one script. A process that runs child
    /// processes of its own states them (<see cref="ObservationBudget.ForChildren"/>).</param>
    /// <param name="runDirectory">The directory the child reads and writes its files in, when it is a program under
    /// test (a compiled COBOL program run in its own scratch directory). Its state is captured before the first
    /// attempt and restored before a retry, so the retry measures the same input the first attempt had
    /// (<see cref="RunDirectoryState"/>). Leave it null for a tool run in a directory that is not
    /// the child's to own (git or python in the repository).</param>
    public static ProcessObservation ObserveOrThrow(ProcessStartInfo psi, string? stdinText = null,
        ObservationBudget? budget = null, string? runDirectory = null)
    {
        ObservationBudget within = budget ?? ObservationBudget.OneProcess;
        return ObserveWithRetry(CommandLine(psi), within, runDirectory, () => Observe(psi, stdinText, within));
    }

    /// <summary>The command line as the log and the non-observation name it: <see cref="ProcessStartInfo.Arguments"/>
    /// or, for a caller that built <see cref="ProcessStartInfo.ArgumentList"/>, that list (each argument quoted when it
    /// holds a space). Reading <c>Arguments</c> alone logged a bare <c>python</c> for every script PythonInstrument
    /// runs, so a non-observation of run.py did not say it was run.py.</summary>
    internal static string CommandLine(ProcessStartInfo psi)
    {
        IEnumerable<string> args = psi.ArgumentList.Count > 0
            ? psi.ArgumentList.Select(a => a.Contains(' ', StringComparison.Ordinal) ? $"\"{a}\"" : a)
            : [psi.Arguments];
        return string.Join(" ", args.Prepend(psi.FileName).Where(s => s.Length > 0));
    }

    /// <summary>
    /// The retry policy, separated from the process launch so that it is testable WITHOUT a child process and without a
    /// time limit: a test supplies <paramref name="attempt"/> as an in-process stand-in that writes into the run
    /// directory and reports <see cref="ProcessOutcome.TimedOut"/>, exactly what a killed attempt leaves behind, so no
    /// wall clock decides which attempt the test observes (kb/Work PB3022).
    /// </summary>
    /// <param name="command">The command line, for the log and the non-observation message.</param>
    /// <param name="budget">The per-attempt budget and the work it covers, reported in the message; the attempt
    /// enforces it.</param>
    /// <param name="runDirectory">See <see cref="ObserveOrThrow"/>.</param>
    /// <param name="attempt">One observation of the child.</param>
    internal static ProcessObservation ObserveWithRetry(string command, ObservationBudget budget, string? runDirectory,
        Func<ProcessObservation> attempt)
    {
        var before = runDirectory is null ? null : RunDirectoryState.Capture(runDirectory);
        var first = attempt();
        if (first.Completed) return first;

        Interlocked.Increment(ref _retries);
        HarnessLog.Record($"RETRY  {command} :: {first.Outcome} :: {first.Detail}");
        // Before the gate: this waits for a process that has not exited, not for contention, and holds nobody else's retry.
        if (first.Survivor is not null) AwaitSurvivor(command, first);
        RetryGate.Wait();
        ProcessObservation second;
        try
        {
            if (before is not null) RestoreForRetry(command, before, first);
            second = attempt();
        }
        finally { RetryGate.Release(); }
        if (second.Completed)
        {
            HarnessLog.Record($"RECOVERED  {command} :: exit {second.ExitCode}");
            return second;
        }

        Interlocked.Increment(ref _nonObservations);
        HarnessLog.Record($"NON-OBSERVATION  {command} :: {second.Outcome} :: {second.Detail}");
        second.Survivor?.Dispose();                             // named in the detail; nothing waits for it after the raise
        throw new HarnessNonObservationException(
            "⛔ HARNESS NON-OBSERVATION — this is NOT a value mismatch and NOT a compiler verdict.\n" +
            $"  command : {command}\n" +
            $"  attempt1: {first.Outcome} — {first.Detail}\n" +
            $"  attempt2: {second.Outcome} — {second.Detail}\n" +
            $"  budget  : {budget}, per attempt\n" +
            $"  run so far: {Interlocked.Read(ref _attempts)} attempts, {Interlocked.Read(ref _retries)} retried, " +
            $"{Interlocked.Read(ref _nonObservations)} unobserved\n" +
            "  The process never finished, so NOTHING was learned about the program under test. Do not read\n" +
            "  this as a failing assertion: no output was compared. See plan §11 A12 and the observation log\n" +
            $"  at {HarnessLog.Path}.");
    }

    /// <summary>Wait for the processes the first attempt could not kill to exit, so the retry starts once they have
    /// released their files, or raise the non-observation naming them. A process still alive after
    /// <see cref="SurvivorWaitMs"/> is not the program's to wait for any longer, and a retry over its held files would be
    /// refused for that reason alone, reported as an unrestorable run directory. The survivors are waited for on what holds
    /// them, and released either way.</summary>
    private static void AwaitSurvivor(string command, ProcessObservation first)
    {
        using SurvivingTree survivor = first.Survivor!;
        if (survivor.WaitForExit(SurvivorWaitMs))
        {
            HarnessLog.Record($"SURVIVOR-EXITED  {command} :: {survivor} exited while the retry waited");
            return;
        }
        Interlocked.Increment(ref _nonObservations);
        HarnessLog.Record($"NON-OBSERVATION  {command} :: {survivor} still alive {SurvivorWaitMs} ms into the wait for it");
        throw new HarnessNonObservationException(
            "⛔ HARNESS NON-OBSERVATION — this is NOT a value mismatch and NOT a compiler verdict.\n" +
            $"  command : {command}\n" +
            $"  attempt1: {first.Outcome} — {first.Detail}\n" +
            $"  attempt2: not run — {survivor}, killed after attempt 1, still alive {SurvivorWaitMs} ms into the\n" +
            "            retry's wait for it, and holds the files and the processor attempt 1 gave it; a retry started\n" +
            "            beside it would measure a different input (kb/Work PB4388).\n" +
            $"  See the observation log at {HarnessLog.Path}.");
    }

    /// <summary>Put the run directory back as it was before the first attempt, or raise the non-observation: a retry
    /// over a state that is not the first attempt's would measure a different input and report it as a value.</summary>
    private static void RestoreForRetry(string command, RunDirectoryState before, ProcessObservation first)
    {
        IReadOnlyList<string> unrestorable;
        try { unrestorable = before.Restore(); }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException)
        {
            unrestorable = [$"(the directory could not be reset: {e.GetType().Name}: {e.Message})"];
        }
        if (unrestorable.Count == 0) return;
        Interlocked.Increment(ref _nonObservations);
        HarnessLog.Record($"NON-OBSERVATION  {command} :: run directory cannot be restored :: {string.Join(", ", unrestorable)}");
        throw new HarnessNonObservationException(
            "⛔ HARNESS NON-OBSERVATION — this is NOT a value mismatch and NOT a compiler verdict.\n" +
            $"  command : {command}\n" +
            $"  attempt1: {first.Outcome} — {first.Detail}\n" +
            "  attempt2: not run — the run directory cannot be restored to the state attempt 1 started from, and a\n" +
            "            retry over the first attempt's leftovers measures a different input (kb/Work PB3388).\n" +
            $"  cannot be restored: {string.Join(", ", unrestorable)}\n" +
            $"  (files over {RunDirectoryState.MaxCopiedFileBytes} bytes are not copied; see {nameof(RunDirectoryState)}).");
    }
}
