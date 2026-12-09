// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The instrument that holds a child process open while a test acts (<see cref="LiveProcess"/>): every stdout line the program prints is kept in order for the step
/// that asks and for a failure message, so a non-observation in a two-process test can say what the other process had printed (kb/Work PB6134).
/// </summary>
public sealed class LiveProcessTests
{
    /// <summary>A child that prints one line per installed runtime and ends.</summary>
    private static LiveProcess StartRuntimeLister()
    {
        var psi = new ProcessStartInfo("dotnet");
        psi.ArgumentList.Add("--list-runtimes");
        return LiveProcess.Start(psi);
    }

    [Fact]
    public void EveryStdoutLineIsReadInOrderThenNullAtTheEnd_AndALineNoStepReadIsInTheReport()
    {
        using var read = StartRuntimeLister();
        using var unread = StartRuntimeLister();
        var lines = new List<string>();
        while (read.ReadLine() is { } line) lines.Add(line);
        Assert.NotEmpty(lines);
        Assert.Null(read.ReadLine());                                                 // stdout is over: null again, not a non-observation
        Assert.Equal(0, read.WaitForExit());
        Assert.Contains("exited with 0", read.Report());
        Assert.DoesNotContain(lines[0], read.Report());                               // every line was taken by a step, none is left to report

        Assert.Equal(0, unread.WaitForExit());
        Assert.True(SpinWait.SpinUntil(() => unread.Report().Contains(lines[0], StringComparison.Ordinal), ObservationBudget.UnitMs),   // the pump drains stdout on its own thread
            "the pump never held the program's first line");
        Assert.Equal(lines[0], unread.ExpectLine());                                  // and the line is still there for the step that asks
    }

    [Fact]
    public void AnExitCodeThatIsNotExpectedFailsWithTheProgramsStderr()
    {
        // kb/Work PB6887: a messaging server that aborted at exit (134) lost the exception text the CLR wrote, because the assertion saw only the code.
        var psi = new ProcessStartInfo("git");
        psi.ArgumentList.Add("no-such-pb6887");
        using var failing = LiveProcess.Start(psi);
        var failure = Assert.ThrowsAny<Exception>(() => failing.ExpectExit());
        Assert.Contains("expected 0", failure.Message);
        Assert.Contains("stderr:", failure.Message);
        Assert.Contains("no-such-pb6887", failure.Message);                 // the program's own stderr text names what it refused
        using var ok = StartRuntimeLister();
        ok.ExpectExit();
    }

    [Fact]
    public void ACleanExitFailsOnAnyStderrEvenWhenTheCodeIsZero()
    {
        // kb/Work PB6921: the runtime reports a messaging fault it survives on stderr and still exits 0, so the clean-exit assertion is what turns such a report into a red
        // that carries it. GIT_TRACE=2 has git write its trace to stderr and exit 0.
        var psi = new ProcessStartInfo("git");
        psi.ArgumentList.Add("--version");
        psi.Environment["GIT_TRACE"] = "2";
        using var traced = LiveProcess.Start(psi);
        var failure = Assert.ThrowsAny<Exception>(() => traced.ExpectCleanExit());
        Assert.Contains("exited 0 but wrote to stderr", failure.Message);
        Assert.Contains("trace:", failure.Message);                          // the stderr itself is in the message
        using var ok = StartRuntimeLister();
        ok.ExpectCleanExit();
    }

    /// <summary>A planted start: what its attempt reports, and whether the policy disposed (killed) it.</summary>
    private sealed class PlantedStart(LiveProcess.FirstLine first) : IDisposable
    {
        public LiveProcess.FirstLine First { get; } = first;
        public bool Disposed { get; private set; }
        public void Dispose() => Disposed = true;
    }

    /// <summary>⛔ THE OBSERVER'S RETRY RULE ON A LIVE START (kb/Work PB6076), over planted attempts, no child and no clock: a
    /// first line that comes is returned at once; one that does not is the first attempt killed and ONE retry, whose line is
    /// returned; two misses are the non-observation naming both attempts, each attempt killed.</summary>
    [Fact]
    public void AStartWhoseFirstLineDoesNotCome_IsRetriedOnce_AndASecondMissIsTheNonObservation()
    {
        var seen = new Queue<PlantedStart>([new(new(true, "HELD 00", ""))]);
        var (once, line) = LiveProcess.FirstLineWithRetry("planted", () => { var p = seen.Dequeue(); return (p, p.First); });
        Assert.Equal(("HELD 00", false, 0), (line, once.Disposed, seen.Count));

        var missThenLine = new List<PlantedStart> { new(new(false, null, "planted: none within 1 ms")), new(new(true, "HELD 00", "")) };
        var queue = new Queue<PlantedStart>(missThenLine);
        var (second, retried) = LiveProcess.FirstLineWithRetry("planted", () => { var p = queue.Dequeue(); return (p, p.First); });
        Assert.Equal(("HELD 00", true, false), (retried, missThenLine[0].Disposed, second.Disposed));

        var twoMisses = new List<PlantedStart> { new(new(false, null, "planted miss one")), new(new(false, null, "planted miss two")) };
        var misses = new Queue<PlantedStart>(twoMisses);
        var e = Assert.Throws<HarnessNonObservationException>(() =>
            LiveProcess.FirstLineWithRetry("planted", () => { var p = misses.Dequeue(); return (p, p.First); }));
        Assert.Contains("planted miss one", e.Message);
        Assert.Contains("planted miss two", e.Message);
        Assert.True(twoMisses.All(p => p.Disposed), "each unobserved attempt is killed");
    }
}
