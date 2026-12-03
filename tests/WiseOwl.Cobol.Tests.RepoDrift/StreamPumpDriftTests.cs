using System.Diagnostics;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.RepoDrift;

/// <summary>The starvation witness runs alone: it blocks the thread pool on purpose, which would stall any test beside it.</summary>
[CollectionDefinition(Name, DisableParallelization = true)]
public sealed class ThreadPoolStarvationCollection
{
    public const string Name = "thread pool starvation";
}

/// <summary>
/// kb/Work PB6706: a child's redirected output is read on a thread of its own (<see cref="StreamPump"/>), so a starved thread
/// pool (a test host's normal state: parallel tests blocking their pool threads, many on one shared observation) can never
/// leave the child blocked in a full pipe. Both tests read the whole tracked tree, so they live in RepoDrift.
/// </summary>
[Collection(ThreadPoolStarvationCollection.Name)]
[Trait("Sweep", "tree")]
public sealed class StreamPumpDriftTests
{
    /// <summary>Far more blockers than the pool has threads or will inject within the observation's budget (it adds a few a
    /// second), queued before the child starts, as the tests waiting on <c>TrackedTree.List()</c>'s <c>Lazy</c> are.</summary>
    private const int Blockers = 3_000;

    /// <summary>Every test source but this file, whose rule names the forbidden calls.</summary>
    private static readonly TreeScope TestSources = new(Under: ["tests/"], Except: ["tests/WiseOwl.Cobol.Tests.RepoDrift/StreamPumpDriftTests.cs"], Kinds: [".cs"]);

    /// <summary>THE WITNESS. `git ls-files -z` writes about 3.7 MB as one line. With the pool starved, a pool read leaves it
    /// blocked in its write until it is killed (reproduced: not exited after 30 s, 0 characters read); read on threads of their
    /// own it completes, and its output is the whole list, which the same command gives with the pool idle.</summary>
    [Fact]
    public void AChildWritingMoreThanAPipeHolds_IsReadToItsEnd_WhileThePoolIsStarved()
    {
        var psi = new ProcessStartInfo("git", "ls-files -z") { WorkingDirectory = TestRepo.Root };
        ProcessObservation idle = ProcessObserver.Observe(psi, null, ObservationBudget.OneProcess);
        Assert.True(idle.Completed, idle.Detail);

        // Every blocker touches both events, so both outlive the last blocker: the finally releases them and then waits until
        // each has run. A blocker the pool starts after the method returned would otherwise wait on a disposed event and throw
        // on a pool thread, which ends the test host (train 20261203T021901Z: ObjectDisposedException at release.Wait()).
        // The drain also returns the pool to the next test unstarved.
        using var release = new ManualResetEventSlim(false);
        using var drained = new CountdownEvent(Blockers);
        ProcessObservation starved;
        try
        {
            for (int i = 0; i < Blockers; i++)
                ThreadPool.UnsafeQueueUserWorkItem(_ => { release.Wait(); drained.Signal(); }, null);
            starved = ProcessObserver.Observe(new ProcessStartInfo("git", "ls-files -z") { WorkingDirectory = TestRepo.Root },
                null, ObservationBudget.OneProcess);
        }
        finally
        {
            release.Set();
            drained.Wait();
        }

        Assert.True(starved.Completed, starved.Detail);
        Assert.Equal(0, starved.ExitCode);
        Assert.True(idle.Stdout.Length > 64 * 1024, $"the witness needs output larger than a pipe holds; it had {idle.Stdout.Length} chars");
        Assert.Equal(idle.Stdout, starved.Stdout);
    }

    /// <summary>The rule in one place: no test source reads a child's stream through the thread pool. The forms are the ones
    /// .NET offers for it (the Process event readers, and the async reads of its StandardOutput and StandardError).</summary>
    [Fact]
    public void NoTestSource_ReadsAChildsStreamThroughTheThreadPool()
    {
        var pool = new Regex(@"\.Begin(Output|Error)ReadLine\s*\(|\.Standard(Output|Error)\s*\.\s*Read\w*Async\s*\(", RegexOptions.CultureInvariant);
        var offenders = TrackedTree.Files(TestSources)
            .SelectMany(f => File.ReadLines(Path.Combine(TestRepo.Root, f)).Select((line, i) => (f, i, line)))
            .Where(x => pool.IsMatch(x.line))
            .Select(x => $"{x.f}:{x.i + 1}: {x.line.Trim()}")
            .ToList();
        Assert.True(offenders.Count == 0,
            "read a child's stream with StreamPump (tests/_shared/StreamPump.cs, kb/Work PB6641), never through the thread pool:\n" +
            string.Join("\n", offenders));
    }
}
