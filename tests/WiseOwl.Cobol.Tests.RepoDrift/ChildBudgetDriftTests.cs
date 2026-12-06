// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.RepoDrift;

/// <summary>
/// ⛔ THE HOST-WIDE CHILD BUDGET IS THE ONE PLACE CHILD PARALLELISM IS SIZED (kb/Work PB6807; DESIGN-test-build-ci.md §3.11.3).
/// One Conformance test host ran 31 run.py at <c>--jobs 8</c>, 203 <c>cobol.exe</c> on 32 processors, because each of 32
/// partitions sized its own parallelism from <c>Environment.ProcessorCount</c> and nothing bounded the sum. The sizing now lives
/// in <c>tests/_shared/ChildSlotPool.cs</c> (and <c>scripts/gate_slot.py</c>'s <c>ChildSlots</c>), and these sweeps refuse a
/// second one: a test source that reads the processor count, or hands a runner a <c>--jobs</c> count, says on that line (or the
/// line above) <c>child-budget-exempt: &lt;why it starts no child process&gt;</c>, or it is red.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class ChildBudgetDriftTests
{
    private static readonly Regex SizesFromProcessors = new(@"Environment\.ProcessorCount|\bGetProcessorCount\(", RegexOptions.NonBacktracking);

    private static readonly Regex HandsAJobsCount = new("\"--jobs\"", RegexOptions.NonBacktracking);

    private static readonly Regex Exemption = new(@"child-budget-exempt:\s*\S", RegexOptions.NonBacktracking);

    /// <summary>The one budget, and this sweep (which quotes its needles).</summary>
    private static readonly string[] Home = ["ChildSlotPool.cs", nameof(ChildBudgetDriftTests) + ".cs"];

    private static readonly TreeScope TestSourceScope = new(Under: ["tests/"], Kinds: [".cs"]);

    private static IEnumerable<string> TestSources() =>
        TrackedTree.Files(TestSourceScope).Select(rel => TestRepo.At(rel.Split('/')))
            .Where(f => !Home.Contains(Path.GetFileName(f)));

    private static List<string> Unexempted(IEnumerable<string> files, Regex needle) =>
        files.SelectMany(f =>
            {
                string[] lines = File.ReadAllLines(f);
                return lines.Select((line, i) => (f, i, line, previous: i > 0 ? lines[i - 1] : ""));
            })
            .Where(x => needle.IsMatch(x.line) && !Exemption.IsMatch(x.line) && !Exemption.IsMatch(x.previous))
            .Select(x => $"{Path.GetRelativePath(TestRepo.Root, x.f)}:{x.i + 1}: {x.line.Trim()}")
            .ToList();

    [Fact]
    public void NoTestSizesParallelismFromTheProcessorCount_OutsideTheOneBudget()
    {
        var offenders = Unexempted(TestSources(), SizesFromProcessors);
        Assert.True(offenders.Count == 0,
            $"{offenders.Count} test source line(s) read the processor count outside the host-wide child budget (kb/Work PB6807):\n"
            + string.Join("\n", offenders)
            + "\nA child process draws a slot of ChildSlotPool (tests/_shared/ChildSlotPool.cs), sized to the processors once for the whole "
            + "machine; a count of threads that start no child says `child-budget-exempt: <why>` on the line or the line above.");
    }

    [Fact]
    public void NoTestHandsARunnerAJobsCount_ThatTheOneBudgetDoesNotBound()
    {
        // A file that observes its runner as a supervisor of slot holders hands --jobs to a runner whose children draw slots.
        var offenders = Unexempted(
            TestSources().Where(f => !File.ReadAllText(f).Contains("ObservationBudget.ForSlotHolders(", StringComparison.Ordinal)),
            HandsAJobsCount);
        Assert.True(offenders.Count == 0,
            $"{offenders.Count} test source line(s) hand a runner a --jobs count (kb/Work PB6807):\n" + string.Join("\n", offenders)
            + "\nA runner's --jobs bounds its OWN threads only; the processes it starts hold slots of the host-wide child budget "
            + "(run.py does), and the observation is a ObservationBudget.ForSlotHolders. Anything else says `child-budget-exempt: <why>`.");
    }

    /// <summary>The runner-drift comparison is the case that failed: it must hand run.py as a supervisor of slot holders, never as
    /// a plain observed process, or run.py would hold a slot while its children wait for theirs.</summary>
    [Fact]
    public void EveryTestThatRunsRunPyObservesItAsASupervisorOfSlotHolders()
    {
        var offenders = TestSources()
            .Select(f => (File: f, Text: File.ReadAllText(f)))
            .Where(x => x.Text.Contains("ConformanceSuite.Harness", StringComparison.Ordinal)
                        && x.Text.Contains("PythonInstrument.Run(", StringComparison.Ordinal)
                        && !x.Text.Contains("ObservationBudget.ForSlotHolders(", StringComparison.Ordinal))
            .Select(x => Path.GetRelativePath(TestRepo.Root, x.File))
            .ToList();
        Assert.True(offenders.Count == 0,
            "a test source runs run.py without ObservationBudget.ForSlotHolders (kb/Work PB6807): " + string.Join(", ", offenders));
    }

    /// <summary>run.py's one child launch holds a slot: <c>execute</c> acquires it and only then starts the process and its hang
    /// guard, so a wait for a slot is never charged to the program (kb/Work PB6807).</summary>
    [Fact]
    public void RunPysOneChildLaunchHoldsASlotBeforeItStartsTheProcessAndItsHangGuard()
    {
        string text = File.ReadAllText(TestRepo.At("conformance-suite", "harness", "run.py"));
        int acquire = text.IndexOf("with child_slots().acquire(", StringComparison.Ordinal);
        int launch = text.IndexOf("subprocess.Popen(", StringComparison.Ordinal);
        Assert.True(acquire > 0 && launch > acquire,
            "run.py's execute must `with child_slots().acquire(...)` before its subprocess.Popen");
        Assert.Equal(1, Regex.Count(text, @"_execute_holding_slot\(", RegexOptions.NonBacktracking) - 1);   // its definition aside, one caller
        Assert.Equal(1, Regex.Count(text, @"subprocess\.Popen\(list\(argv\)", RegexOptions.NonBacktracking));
    }

    /// <summary>A warm compile worker's request holds a slot too (kb/Work PB6808): <c>WorkerPool.request</c> acquires it and only
    /// then hands the compile to its worker, whose hang guard starts inside it; an idle worker holds none. run.py's self-test
    /// measures the hold; this pins its place.</summary>
    [Fact]
    public void RunPysWarmWorkerRequestHoldsASlotWhileItsWorkerCompiles()
    {
        string text = File.ReadAllText(TestRepo.At("conformance-suite", "harness", "run.py"));
        int pool = text.IndexOf("class WorkerPool:", StringComparison.Ordinal);
        int request = pool < 0 ? -1 : text.IndexOf("    def request(", pool, StringComparison.Ordinal);
        int next = request < 0 ? -1 : text.IndexOf("    def ", request + 1, StringComparison.Ordinal);
        Assert.True(pool > 0 && request > pool && next > request, "run.py has no WorkerPool.request");
        string body = text[request..next];
        int acquire = body.IndexOf("with child_slots().acquire(", StringComparison.Ordinal);
        int compile = body.IndexOf("worker.request(", StringComparison.Ordinal);
        Assert.True(acquire > 0 && compile > acquire,
            "run.py's WorkerPool.request must `with child_slots().acquire(...)` before it hands the compile to `worker.request(`");
    }
}
