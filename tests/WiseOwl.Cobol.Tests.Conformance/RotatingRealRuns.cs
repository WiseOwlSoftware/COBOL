// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using System.Globalization;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ THE REAL TWO-PROCESS PATH, ON A SAMPLE THAT WALKS EVERY STRATUM. The replay (<see cref="RunnerReplay"/>)
/// holds <c>run.py</c>'s verdict logic and its inputs equal to the in-process runner's; this holds that the <c>cobol</c> command and
/// the program's own process, which only <c>run.py</c> starts, give a test the verdict the in-process runner gave it. A fixed sample
/// would watch the same dozen tests for ever, a random one could not be reproduced, and one drawn by a hash reaches a given test of a
/// large stratum only by chance (2 of 1,751 a tree for the 85 accepted tests). So each stratum, sorted by id, is cut into at most
/// <see cref="Period"/> consecutive windows sized by the stratum (<c>ceil(n / Period)</c> tests each), and the commit's first-parent
/// count picks the window: the same commit always checks the same tests, and EVERY test of every stratum is checked within
/// <see cref="Period"/> consecutive first-parent commits (on main, one per landing).
/// </summary>
internal static class RotatingRealRuns
{
    /// <summary>The bound: every in-suite test runs through the real command and its own process at least once in this many consecutive
    /// first-parent commits.</summary>
    internal const int Period = 64;

    /// <summary>The counter: the commit's first-parent count (<c>git rev-list --count --first-parent HEAD</c>), never a clock or a random
    /// source; it advances by one per commit of a branch and per landing on main. A checkout without git has no counter, and a shallow one
    /// counts the commits it was given (1 for every commit, so one sample for ever): on both the test fails, naming it (kb/Work PB9761).</summary>
    internal static long CommitCounter()
    {
        ProcessObservation shallow = Git("rev-parse", "--is-shallow-repository");
        Assert.True(shallow.ExitCode == 0 && shallow.Stdout.Trim() == "false",
            "this checkout has no whole history, so the commit counter would pick one sample for ever: git fetch --filter=tree:0 --unshallow "
            + $"(exit {shallow.ExitCode}, '{shallow.Stdout.Trim()}') {shallow.Stderr}");
        ProcessObservation count = Git("rev-list", "--count", "--first-parent", "HEAD");
        long counter = -1;
        Assert.True(count.ExitCode == 0 && long.TryParse(count.Stdout.Trim(), NumberStyles.None, CultureInfo.InvariantCulture, out counter),
            $"git cannot count the commits of HEAD, so the rotating sample has no counter (exit {count.ExitCode}): {count.Stderr}");
        return counter;
    }

    private static ProcessObservation Git(params string[] arguments)
    {
        var psi = new ProcessStartInfo("git") { WorkingDirectory = TestRepo.Root };
        foreach (string argument in arguments) psi.ArgumentList.Add(argument);
        return ProcessObserver.ObserveOrThrow(psi);
    }

    /// <summary>The sample for commit counter <paramref name="counter"/>: from each stratum of in-suite tests, edition by kind, sorted by id
    /// and cut into windows of <c>ceil(n / Period)</c> tests, the window <c>counter mod (number of windows)</c>. The kinds are the ones a
    /// runner can differ on: a flagged test (the control compile and the warning mechanism), an accepted test that declares files,
    /// standard input or an output file (the staging and the run's environment), and any other accepted test. A pure function of its
    /// arguments.</summary>
    internal static IReadOnlyList<(string Edition, string Id)> Pick(IEnumerable<(string Edition, SuiteTest Test)> tests, long counter) =>
    [
        .. tests.GroupBy(t => (t.Edition, Kind: KindOf(t.Test)))
            .OrderBy(g => g.Key.Edition, StringComparer.Ordinal).ThenBy(g => g.Key.Kind, StringComparer.Ordinal)
            .SelectMany(g =>
            {
                var sorted = g.Select(t => (t.Edition, t.Test.Id)).OrderBy(t => t.Id, StringComparer.Ordinal).ToList();
                int size = (sorted.Count + Period - 1) / Period, windows = (sorted.Count + size - 1) / size;
                return sorted.Skip((int)(counter % windows) * size).Take(size);
            }),
    ];

    private static string KindOf(SuiteTest test) =>
        test.Expect != "accept" ? "flagged"
        : test.Files.Count > 0 || test.Stdin is not null || test.OutputFile is not null ? "accepted-with-inputs"
        : "accepted";
}

/// <summary>The real command and the real program runs, on the rotating sample (<see cref="RotatingRealRuns"/>).</summary>
public sealed class BothRunnersRealCommandDriftTests
{
    /// <summary>The sample is the same for the same counter and differs for the next; each counter's sample holds every edition's
    /// flagged and accepted tests and one window of each stratum; and over any <see cref="RotatingRealRuns.Period"/> consecutive counters
    /// it reaches EVERY in-suite test (the bound).</summary>
    [Fact]
    public void TheRotatingSample_IsAFunctionOfTheCounter_AndReachesEveryTestWithinItsPeriod()
    {
        var all = SuiteManifest.Manifest.Editions.SelectMany(e => e.Value.Values.Where(t => t.InSuite).Select(t => (e.Key, t))).ToList();
        const long start = 1_000_003;
        var first = RotatingRealRuns.Pick(all, start);
        Assert.Equal(first, RotatingRealRuns.Pick(all, start));
        Assert.Equal(first, RotatingRealRuns.Pick(all.AsEnumerable().Reverse(), start));
        Assert.NotEqual(first, RotatingRealRuns.Pick(all, start + 1));
        Assert.Equal(first.Count, first.Distinct().Count());
        foreach (var edition in all.Select(t => t.Key).Distinct())
        {
            Assert.Contains(first, p => p.Edition == edition && all.Any(t => t.Key == edition && t.t.Id == p.Id && t.t.Expect != "accept"));
            Assert.Contains(first, p => p.Edition == edition && all.Any(t => t.Key == edition && t.t.Id == p.Id && t.t.Expect == "accept"));
        }
        int strata = all.Select(t => (t.Key, t.t.Expect == "accept", t.t.Files.Count > 0 || t.t.Stdin is not null || t.t.OutputFile is not null)).Distinct().Count();
        Assert.True(first.Count <= all.Count / RotatingRealRuns.Period + strata,
            $"one counter's sample is {first.Count} of {all.Count} tests: more than one window of each of the {strata} strata");
        var reached = Enumerable.Range(0, RotatingRealRuns.Period).SelectMany(i => RotatingRealRuns.Pick(all, start + i)).ToHashSet();
        var missed = all.Select(t => (Edition: t.Key, t.t.Id)).Where(t => !reached.Contains(t)).ToList();
        Assert.True(missed.Count == 0,
            $"{RotatingRealRuns.Period} consecutive counters never reach {missed.Count} test(s), among them {string.Join(", ", missed.Take(5))}");
    }

    /// <summary>run.py drives the real <c>cobol</c> command and the compiled programs over this commit's sample, and each test's verdict
    /// is the verdict the in-process runner gave it (<see cref="JudgedSuite"/>): the one place the two-process path itself is held to
    /// the in-process runner, every commit, on tests that change as the commits do.</summary>
    [Fact]
    public void BothRunners_GiveTheRotatingSampleTheSameVerdictThroughTheRealCommand()
    {
        string cli = TestRepo.CobolCommand;
        Assert.True(File.Exists(cli), $"{cli} does not exist: the Conformance project builds the cobol command");
        long counter = RotatingRealRuns.CommitCounter();
        var sample = RotatingRealRuns.Pick(
            SuiteManifest.Manifest.Editions.SelectMany(e => e.Value.Values.Where(t => t.InSuite).Select(t => (e.Key, t))), counter);
        Assert.NotEmpty(sample);

        string scratch = ScratchDirectory.Create("suitereal");
        try
        {
            var differing = new List<string>();
            foreach (var byEdition in sample.GroupBy(t => t.Edition, StringComparer.Ordinal))
            {
                string edition = byEdition.Key;
                string[] ids = [.. byEdition.Select(t => t.Id)];
                Dictionary<string, SuiteResult> theirs = RunPyHarness.Run(cli, SuiteManifest.Generated, edition, ids,
                    Path.Combine(scratch, "results", edition));
                foreach (string id in ids)
                {
                    SuiteResult ours = JudgedSuite.Of(edition, SuiteManifest.Manifest.Editions[edition][id]).Result;
                    if (!theirs.TryGetValue(id, out SuiteResult ran))
                        differing.Add($"  {edition}/{id}: in-process {ours.Verdict}; run.py reported none");
                    else if (ran.Verdict != ours.Verdict)
                        differing.Add($"  {edition}/{id}: in-process {ours.Verdict} ({ours.Reason}); run.py {ran.Verdict} ({ran.Reason})");
                }
            }
            Assert.True(differing.Count == 0,
                $"through the real cobol command and program runs, {differing.Count} test(s) of commit counter {counter}'s sample have "
                + $"different verdicts in the two runners:\n{string.Join("\n", differing)}");
        }
        finally { ScratchDirectory.Remove(scratch); }
    }
}
