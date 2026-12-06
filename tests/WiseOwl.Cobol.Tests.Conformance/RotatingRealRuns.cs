// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using System.Security.Cryptography;
using System.Text;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ THE REAL TWO-PROCESS PATH, ON A SAMPLE THAT ROTATES WITH THE TREE (kb/Work PB6829). The replay (<see cref="RunnerReplay"/>)
/// holds <c>run.py</c>'s verdict logic and its inputs equal to the in-process runner's; this holds that the <c>cobol</c> command and
/// the program's own process, which only <c>run.py</c> starts, give a test the verdict the in-process runner gave it. A fixed sample
/// would watch the same dozen tests for ever and a random one could not be reproduced, so the sample is a function of the git TREE
/// hash: the same tree always checks the same tests, and each commit that changes the tree checks others.
/// </summary>
internal static class RotatingRealRuns
{
    /// <summary>The tests each stratum contributes to the sample.</summary>
    internal const int PerStratum = 2;

    /// <summary>The seed: the hash of the tree at <c>HEAD</c> (<c>git rev-parse HEAD^{tree}</c>), never a clock or a random source. A
    /// checkout without git has no seed and the test fails, naming it, rather than running no sample.</summary>
    internal static string TreeSeed()
    {
        var psi = new ProcessStartInfo("git") { WorkingDirectory = TestRepo.Root };
        psi.ArgumentList.Add("rev-parse");
        psi.ArgumentList.Add("HEAD^{tree}");
        ProcessObservation seed = ProcessObserver.ObserveOrThrow(psi);
        Assert.True(seed.ExitCode == 0 && seed.Stdout.Trim().Length >= 40,
            $"git cannot name the tree of HEAD, so the rotating sample has no seed (exit {seed.ExitCode}): {seed.Stderr}");
        return seed.Stdout.Trim();
    }

    /// <summary>The sample for <paramref name="seed"/>: from each stratum of in-suite tests, edition by kind, the <see cref="PerStratum"/>
    /// whose hash with the seed is least. The kinds are the ones a runner can differ on: a flagged test (the control compile and the
    /// warning mechanism), an accepted test that declares files, standard input or an output file (the staging and the run's
    /// environment), and any other accepted test. A pure function of its arguments.</summary>
    internal static IReadOnlyList<(string Edition, string Id)> Pick(IEnumerable<(string Edition, SuiteTest Test)> tests, string seed) =>
    [
        .. tests.GroupBy(t => (t.Edition, Kind: KindOf(t.Test)))
            .OrderBy(g => g.Key.Edition, StringComparer.Ordinal).ThenBy(g => g.Key.Kind, StringComparer.Ordinal)
            .SelectMany(g => g.OrderBy(t => Hash(seed, t.Edition, t.Test.Id), StringComparer.Ordinal).ThenBy(t => t.Test.Id, StringComparer.Ordinal)
                .Take(PerStratum).Select(t => (t.Edition, t.Test.Id))),
    ];

    private static string KindOf(SuiteTest test) =>
        test.Expect != "accept" ? "flagged"
        : test.Files.Count > 0 || test.Stdin is not null || test.OutputFile is not null ? "accepted-with-inputs"
        : "accepted";

    private static string Hash(string seed, string edition, string id) =>
        Convert.ToHexStringLower(SHA256.HashData(Encoding.UTF8.GetBytes($"{seed}/{edition}/{id}")));
}

/// <summary>The real command and the real program runs, on the rotating sample (<see cref="RotatingRealRuns"/>).</summary>
public sealed class BothRunnersRealCommandDriftTests
{
    /// <summary>The sample is the same for the same seed, differs for another, and holds every stratum (an edition and a kind that has
    /// tests) <see cref="RotatingRealRuns.PerStratum"/> times, or all of it when smaller.</summary>
    [Fact]
    public void TheRotatingSample_IsAFunctionOfTheSeedAndCoversEveryStratum()
    {
        var all = SuiteManifest.Manifest.Editions.SelectMany(e => e.Value.Values.Where(t => t.InSuite).Select(t => (e.Key, t))).ToList();
        var first = RotatingRealRuns.Pick(all, "seed-one");
        Assert.Equal(first, RotatingRealRuns.Pick(all, "seed-one"));
        Assert.Equal(first, RotatingRealRuns.Pick(all.AsEnumerable().Reverse(), "seed-one"));
        Assert.NotEqual(first, RotatingRealRuns.Pick(all, "seed-two"));
        Assert.Equal(first.Count, first.Distinct().Count());
        foreach (var edition in all.Select(t => t.Key).Distinct())
        {
            Assert.Contains(first, p => p.Edition == edition && all.Any(t => t.Key == edition && t.t.Id == p.Id && t.t.Expect != "accept"));
            Assert.Contains(first, p => p.Edition == edition && all.Any(t => t.Key == edition && t.t.Id == p.Id && t.t.Expect == "accept"));
        }
    }

    /// <summary>run.py drives the real <c>cobol</c> command and the compiled programs over this tree's sample, and each test's verdict
    /// is the verdict the in-process runner gave it (<see cref="JudgedSuite"/>): the one place the two-process path itself is held to
    /// the in-process runner, every commit, on tests that change as the tree does.</summary>
    [Fact]
    public void BothRunners_GiveTheRotatingSampleTheSameVerdictThroughTheRealCommand()
    {
        string cli = TestRepo.CobolCommand;
        Assert.True(File.Exists(cli), $"{cli} does not exist: the Conformance project builds the cobol command");
        string seed = RotatingRealRuns.TreeSeed();
        var sample = RotatingRealRuns.Pick(
            SuiteManifest.Manifest.Editions.SelectMany(e => e.Value.Values.Where(t => t.InSuite).Select(t => (e.Key, t))), seed);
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
                $"through the real cobol command and program runs, {differing.Count} test(s) of the tree {seed}'s sample have different "
                + $"verdicts in the two runners:\n{string.Join("\n", differing)}");
        }
        finally { ScratchDirectory.Remove(scratch); }
    }
}
