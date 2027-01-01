// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Diagnostics;
using Xunit;
using Xunit.Abstractions;

namespace WiseOwl.Cobol.Tests.Unit.CommitProof;

/// <summary>The size of a search of a scene: a few runs in every test run, and many when a change of the protocol is to be proved.</summary>
public abstract class ProofTests(ITestOutputHelper output)
{
    private protected ITestOutputHelper Output => output;

    /// <summary>Set in the environment for a change of the protocol: each case then makes as many runs as the variable says (200,000 when it says 1), and as many of a larger budget.</summary>
    private protected static readonly string? Sweep = Environment.GetEnvironmentVariable("WISEOWL_COBOL_TEST_WHOLE_SWEEP");

    /// <summary>The runs of a case that take about a second.</summary>
    private protected const int Few = 30;

    private protected void Prove(string scene, Func<Schedule, RunResult> run, Budget budget, Budget larger, int most)
    {
        if (Sweep is null)
        {
            Search(scene, run, budget, most, threads: 3);
            return;
        }
        int wanted = int.TryParse(Sweep, out int said) && said > 1 ? said : 200_000;
        Search(scene, run, budget, wanted, threads: 6);
        Search(scene, run, larger, wanted, threads: 6);
    }

    /// <summary>A run that a test keeps.</summary>
    private protected void Replay(RunResult result)
    {
        output.WriteLine(string.Join("\n  ", result.Trace));
        Assert.Empty(result.Wrong);
    }

    private void Search(string scene, Func<Schedule, RunResult> run, Budget budget, int most, int threads)
    {
        long started = Stopwatch.GetTimestamp();
        var search = new ScheduleSearch(run, budget, most).Run(threads);
        output.WriteLine($"{scene}, {budget}: {search}\n{Stopwatch.GetElapsedTime(started).TotalSeconds:F0} s");
        Assert.True(search.Wrong.Count == 0, search.ToString());
    }
}
