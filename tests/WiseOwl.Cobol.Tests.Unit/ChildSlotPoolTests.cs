// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE HOST-WIDE CHILD BUDGET (kb/Work PB6807; DESIGN-test-build-ci.md §3.11.3): a counting semaphore across the threads and
/// processes of the machine, in C# (<see cref="ChildSlotPool"/>) and in Python (<c>scripts/gate_slot.py</c>'s <c>ChildSlots</c>,
/// the pool run.py draws from), over one lock-file protocol. Every test names a directory of its own, never the host's.
/// </summary>
public sealed class ChildSlotPoolTests : IDisposable
{
    private readonly string _work = ScratchDirectory.Create("child-slots-");

    public void Dispose() => ScratchDirectory.Remove(_work);

    /// <summary>A cap of two: two holders take two distinct slots (two THREADS of this process included: a POSIX lock does not
    /// exclude them, the in-process claim does), a third finds none, and the slot a holder releases is the one the next takes.</summary>
    [Fact]
    public async Task ACapOfTwoHoldsTwo_AndAReleasedSlotIsTheNextWaitersTake()
    {
        var pool = new ChildSlotPool(Path.Combine(_work, "two"), cap: 2, pollMs: 5);
        using var first = pool.Acquire("first");
        using var second = pool.Acquire("second");
        Assert.NotEqual(first.Index, second.Index);
        Assert.Null(pool.TryAcquire("third", 2));
        Assert.Equal(2, pool.Held().Count);

        // The pool is full, so this acquire waits; releasing a slot is what lets it return, and it returns THAT slot.
        int freed = second.Index;
        var waiter = Task.Run(() => pool.Acquire("waiter"));
        second.Dispose();
        using var third = await waiter;
        Assert.Equal(freed, third.Index);
        Assert.Equal(2, pool.Held().Count);
    }

    /// <summary>Many threads over few slots never run more holders than the cap at once.</summary>
    [Fact]
    public void ManyThreadsOverAFewSlots_NeverExceedTheCap()
    {
        var pool = new ChildSlotPool(Path.Combine(_work, "few"), cap: 3, pollMs: 1);
        int inside = 0, peak = 0;
        Parallel.For(0, 24, new ParallelOptions { MaxDegreeOfParallelism = 12 }, _ =>
        {
            using var slot = pool.Acquire("worker");
            int now = Interlocked.Increment(ref inside);
            int seen;
            while (now > (seen = Volatile.Read(ref peak)) && Interlocked.CompareExchange(ref peak, now, seen) != seen) { }
            Thread.Sleep(5);
            Interlocked.Decrement(ref inside);
        });
        Assert.InRange(peak, 1, 3);
        Assert.Empty(pool.Held());
    }

    /// <summary>The directory's cap file wins over the processors; a malformed one is refused, never defaulted.</summary>
    [Fact]
    public void TheDirectorysCapFileFixesTheCap_AMalformedOneIsRefused()
    {
        string dir = Path.Combine(_work, "cap");
        Directory.CreateDirectory(dir);
        var pool = new ChildSlotPool(dir);
        // child-budget-exempt: asserts the budget's own default, sizes nothing.
        Assert.Equal(Environment.ProcessorCount, pool.Cap);
        File.WriteAllText(Path.Combine(dir, ChildSlotPool.CapFile), "5");
        Assert.Equal(5, pool.Cap);
        File.WriteAllText(Path.Combine(dir, ChildSlotPool.CapFile), "many");
        Assert.Throws<InvalidOperationException>(() => pool.Cap);
    }

    /// <summary>A PYTHON holder (<c>gate_slot.py child-run</c>, what run.py's every child is) excludes this pool, its label is
    /// visible here, and the OS frees its slot when it dies: the two languages are one semaphore.</summary>
    [Fact]
    public void APythonHolderExcludesThePool_AndTheOsFreesItsSlotWhenItDies()
    {
        string dir = Path.Combine(_work, "shared");
        Directory.CreateDirectory(dir);
        File.WriteAllText(Path.Combine(dir, ChildSlotPool.CapFile), "1");
        var psi = new ProcessStartInfo("python") { WorkingDirectory = TestRepo.Root };
        psi.Environment[ChildSlotPool.DirectoryVariable] = dir;
        psi.Environment["PYTHONIOENCODING"] = "utf-8";
        foreach (string a in (string[])[TestRepo.At("scripts", "gate_slot.py"), "child-run", "--label", "python-holder", "--",
                     "python", "-c", "import sys; print('held', flush=True); sys.stdin.read()"])
            psi.ArgumentList.Add(a);
        using var holder = LiveProcess.Start(psi);
        Assert.Equal("held", holder.ExpectLine());

        var pool = new ChildSlotPool(dir);
        Assert.Null(pool.TryAcquire("csharp", pool.Cap));
        Assert.Contains("python-holder", Assert.Single(pool.Held()).Value);

        holder.Kill();
        Assert.True(SpinWait.SpinUntil(() => pool.Held().Count == 0, ObservationBudget.UnitMs),
            "the killed Python holder's slot was never freed by the operating system");
        using var taken = pool.TryAcquire("csharp", pool.Cap);
        Assert.NotNull(taken);
    }

    /// <summary>The slot directory is the git common directory's, found from the files git keeps and equal to what git says, in
    /// a main checkout and in a linked worktree alike (gate_slot.py's <c>slot_dir</c> asks git).</summary>
    [Fact]
    public void TheGitCommonDirectoryIsWhatGitSays()
    {
        var psi = new ProcessStartInfo("git") { WorkingDirectory = TestRepo.Root };
        foreach (string a in (string[])["rev-parse", "--git-common-dir"]) psi.ArgumentList.Add(a);
        string said = ProcessObserver.ObserveOrThrow(psi).Stdout.Trim();
        string expected = Path.GetFullPath(said, TestRepo.Root);
        Assert.Equal(expected, ChildSlotPool.GitCommonDirectory(TestRepo.Root), StringComparer.OrdinalIgnoreCase);
    }

    /// <summary>A supervisor of slot holders holds no slot and is the only observed process that does not; the units are the
    /// same as <see cref="ObservationBudget.ForChildren"/>'s.</summary>
    [Fact]
    public void OnlyASupervisorOfSlotHoldersHoldsNoSlot()
    {
        Assert.True(ObservationBudget.OneProcess.IsLeaf);
        Assert.True(ObservationBudget.ForChildren(8, 4, "a build").IsLeaf);
        var supervisor = ObservationBudget.ForSlotHolders(8, 4, "run.py");
        Assert.False(supervisor.IsLeaf);
        Assert.Equal(ObservationBudget.ForChildren(8, 4, "a build").Units, supervisor.Units);
        Assert.Equal((8, 4), (supervisor.Children, supervisor.Parallel));
    }

    /// <summary>A supervisor's budget runs out only after the waits its children recorded for a slot, over its parallelism, are
    /// added: a stepped clock and ledger, so no wall clock decides. A leaf (no credit) keeps its budget exactly.</summary>
    [Fact]
    public void ASupervisorsBudgetIsCreditedWithItsChildrensWaits_ALeafsIsNot()
    {
        var budget = ObservationBudget.For(unitMs: 1000, children: 4, parallel: 2, "run.py", supervisesSlotHolders: true);   // 3 units
        Assert.Equal(3000, budget.Ms);

        // The ledger says 4000 ms of waits over two at a time: 2000 ms more. The process exits at 5000 ms.
        long now = 0;
        bool exited = ProcessObserver.WaitForExitWithCredit(ms => { now += ms; return now >= 5000; }, () => now, budget,
            () => now >= 3000 ? 4000 / 2 : 0, out long allowed);
        Assert.True(exited);
        Assert.Equal(5000, allowed);

        // It never exits: killed at the credited allowance, not before.
        now = 0;
        exited = ProcessObserver.WaitForExitWithCredit(ms => { now += ms; return false; }, () => now, budget,
            () => 2000, out allowed);
        Assert.False(exited);
        Assert.Equal(5000, allowed);
        Assert.Equal(5000, now);

        // No credit: exactly the budget.
        now = 0;
        exited = ProcessObserver.WaitForExitWithCredit(ms => { now += ms; return false; }, () => now, budget, () => 0, out allowed);
        Assert.False(exited);
        Assert.Equal((3000, 3000), (allowed, now));
    }

    /// <summary>The ledger's credit: its lines summed, over the parallelism, rounded up; a missing ledger credits nothing.</summary>
    [Fact]
    public void TheLedgersCreditIsItsWaitsOverTheParallelismRoundedUp()
    {
        string ledger = Path.Combine(_work, "waits");
        Assert.Equal(0, ChildSlotPool.CreditMs(ledger, 4));
        File.WriteAllText(ledger, "100\n250\n7\n");
        Assert.Equal(90, ChildSlotPool.CreditMs(ledger, 4));      // 357 / 4, rounded up
        Assert.Equal(357, ChildSlotPool.CreditMs(ledger, 1));
    }
}
