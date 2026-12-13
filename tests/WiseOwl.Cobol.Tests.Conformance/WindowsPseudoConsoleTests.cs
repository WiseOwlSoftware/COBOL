// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// The pseudoconsole runner's timeout path (kb/Work PB5970). A console case that ran past its budget used to end only the
/// console's child, cmd.exe: the programs its script had started lived on and held the case directory (the observation
/// log's SCRATCH-LEFT line after each timeout), and nothing recorded where the run waited. The runner now records the
/// stacks of the child's whole tree before the kill, as <see cref="ProcessObserver"/> does for a hung child, and ends the
/// whole tree before it throws.
/// </summary>
public sealed class WindowsPseudoConsoleTests
{
    [Fact]
    public void A_run_past_its_budget_names_the_stacks_and_leaves_no_process_of_its_tree()
    {
        if (!OperatingSystem.IsWindows()) return;   // the pseudoconsole is a Windows facility
        string dir = ScratchDirectory.Create("ptytmo");
        string script = Path.Combine(dir, "run.cmd");
        // The script's own child never ends and never lets the sentinel be written, so the run times out by construction,
        // whatever the host's load; the child's working directory is the case directory, which it holds while it lives.
        File.WriteAllText(script, "@echo off\r\nping -n 100000 127.0.0.1 >nul\r\necho NEVER-WRITTEN\r\n");
        string cmd = Environment.GetEnvironmentVariable("ComSpec") ?? "cmd.exe";
        var budget = ObservationBudget.For(unitMs: 3000, children: 0, parallel: 1, "a script whose child never ends");

        var timeout = Assert.Throws<TimeoutException>(() =>
            WindowsPseudoConsole.Run($"\"{cmd}\" /d /c call \"{script}\"", dir, "", "NEVER-WRITTEN-SENTINEL", budget));

        Assert.Contains("stacks: ", timeout.Message, StringComparison.Ordinal);
        // Every process of the tree has ended when Run returns, so nothing holds the directory: the removal succeeds now.
        Assert.Null(ScratchDirectory.TryRemove(dir));
    }
}
