// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ THE HOST-WIDE CHILD BUDGET IS ONE SEMAPHORE ACROSS TWO LANGUAGES (kb/Work PB6807; DESIGN-test-build-ci.md §3.11.3): run.py's
/// children hold slots through <c>scripts/gate_slot.py</c>, the test host's through <see cref="ChildSlotPool"/>, and they must
/// exclude each other. These two witnesses start <c>gate_slot.py</c> and git, so they live with the assembly that runs run.py;
/// the pool's own behaviour is Unit's <c>ChildSlotPoolTests</c>. Each names a directory of its own, never the host's.
/// </summary>
public sealed class ChildSlotCrossLanguageTests : IDisposable
{
    private readonly string _work = ScratchDirectory.Create("child-slots-x-");

    public void Dispose() => ScratchDirectory.Remove(_work);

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
}
