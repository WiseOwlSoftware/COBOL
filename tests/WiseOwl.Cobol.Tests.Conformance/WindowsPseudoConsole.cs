// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Runtime.Versioning;
using System.Text;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ A REAL WINDOWS CONSOLE FOR A CHILD PROCESS, WITH NO WINDOW: the Windows pseudoconsole (ConPTY,
/// <c>CreatePseudoConsole</c>) runs a command line on a console the TEST owns. Its standard handles are real console
/// handles (<c>GetConsoleMode</c> succeeds on them), which no redirected pipe is, so it is the one way to observe what a
/// program does to a console: the console's code pages, and what an interactive <c>ACCEPT</c> reads from it. The child's
/// console is the pseudoconsole's, so the developer's own terminal is never touched (the same isolation
/// <c>CreateNoWindow</c> gave <c>CliDiagnosticEncodingTests</c>) and no window opens.
/// </summary>
/// <remarks>
/// The child's keyboard is the input text of <see cref="Run"/>, written to the pseudoconsole's input pipe as UTF-8 (the
/// pseudoconsole's own wire format, whatever the console's code pages are) before the child reads it; what the child
/// writes to its console comes back as the host's VT stream, with the escape sequences removed by <see cref="Plain"/>.
/// The run is bounded by <see cref="ObservationBudget"/> like every observed process, and a run that
/// does not complete raises: a timeout is a non-observation, never a value to compare. The child is the root of a tree of
/// its own, as every child a test starts is (DESIGN-landing-pipeline.md §3.3): <see cref="PseudoConsoleChild"/> starts it on
/// the pseudoconsole. The run returns once the whole tree has ended, so nothing a script started still writes a file the test
/// reads, and a run that does not complete kills the whole tree.
/// </remarks>
internal static class WindowsPseudoConsole
{
    /// <summary>The VT control sequences a pseudoconsole interleaves with the text: CSI sequences and OSC strings.</summary>
    private static readonly Regex VtSequence = new(@"\u001b\[[0-9;?<>=!]*[ -/]*[@-~]|\u001b\][^\u0007\u001b]*(?:\u0007|\u001b\\)|\u001b[()][0-9A-B]",
        RegexOptions.NonBacktracking);

    /// <summary>The text the child wrote to its console, with the host's VT control sequences removed and line endings
    /// normalized to <c>\n</c>.</summary>
    public static string Plain(string vt) => VtSequence.Replace(vt, "").ReplaceLineEndings("\n");

    /// <summary>A run that did not complete: a non-observation, recorded in the observation log, never a failed assertion.</summary>
    private static HarnessNonObservationException NotObserved(string what)
    {
        HarnessLog.Record($"NON-OBSERVATION  pseudoconsole :: {what}");
        return new HarnessNonObservationException(
            $"⛔ HARNESS NON-OBSERVATION — {what}; this is NOT a value mismatch and NOT a compiler verdict (the observation log at {HarnessLog.Path}).");
    }

    /// <summary>Run <paramref name="commandLine"/> (a full Windows command line, e.g. <c>cmd.exe /c "…"</c>) on a new
    /// pseudoconsole with <paramref name="input"/> typed at its keyboard, and return its exit code and everything it wrote
    /// to the console (VT stream, UTF-8). ⚠ THE CONSOLE'S LAST OUTPUT IS NOT WHERE THE CHILD'S EXIT PUTS IT: the host
    /// renders the child's writes asynchronously, and closing the pseudoconsole straight after the child exits drops what
    /// it has not rendered yet (measured: a whole run's text was lost). The child therefore ends by writing
    /// <paramref name="sentinel"/>, and the run waits for it to come back before it closes the console.</summary>
    [SupportedOSPlatform("windows")]
    public static (int ExitCode, string Vt) Run(string commandLine, string workDir, string input, string sentinel)
    {
        var budget = ObservationBudget.OneProcess;
        var utf8 = new UTF8Encoding(false);
        var captured = new MemoryStream();
        using var sentinelSeen = new ManualResetEventSlim(false);
        byte[] sentinelBytes = utf8.GetBytes(sentinel);
        using var child = new PseudoConsoleChild(commandLine, workDir, columns: 200, lines: 50, block =>
        {
            lock (captured)
            {
                captured.Write(block);
                if (new ReadOnlySpan<byte>(captured.GetBuffer(), 0, (int)captured.Length).IndexOf(sentinelBytes) >= 0)
                    sentinelSeen.Set();
            }
        });
        child.Send(utf8.GetBytes(input));
        if (!sentinelSeen.Wait(budget.Ms) || !child.Tree.WaitForEnd(budget.Ms))
        {
            // Read before the kill, as the observer reads its own: the tree's time and processes, and where each
            // process of it waits (its managed stacks, in a file beside the observation log). A kill ends the evidence.
            string used = child.Tree.Describe();
            string stacks = HungChildStacks.Capture(child.Tree.Live());
            using SurvivingTree survivors = child.Tree.Kill(ProcessObserver.KillWaitMs);
            string alive = survivors.IsEmpty ? ""
                : $"; its tree was killed and {survivors} still ran {ProcessObserver.KillWaitMs} ms later";
            throw NotObserved($"the pseudoconsole child did not finish within {budget}: {commandLine}; {used}; {stacks}{alive}");
        }
        int exit = child.ExitCode;
        if (!child.Close(budget.Ms)) throw NotObserved($"the pseudoconsole output did not end within {budget}: {commandLine}");
        lock (captured) return (exit, utf8.GetString(captured.ToArray()));
    }
}
