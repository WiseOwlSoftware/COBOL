// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Store.Proof;

/// <summary>
/// Random statement sequences on relative and indexed files over a medium that fails (<see cref="FaultProof"/>): after every fault the file is one of the states it
/// can be, and the work goes on from there. Fixed seeds; the message of a failure holds the seed, the statements and the faults.
/// </summary>
public sealed class FaultProofTests
{
    private const int Seeds = 12, Statements = 150;

    [Theory]
    [InlineData(nameof(ScenarioKind.Alone), nameof(FaultKind.Death))]
    [InlineData(nameof(ScenarioKind.Alone), nameof(FaultKind.PowerFailure))]
    [InlineData(nameof(ScenarioKind.Alone), nameof(FaultKind.RefusedWrite))]
    [InlineData(nameof(ScenarioKind.Alone), nameof(FaultKind.RefusedSync))]
    [InlineData(nameof(ScenarioKind.Alone), nameof(FaultKind.FullMedium))]
    [InlineData(nameof(ScenarioKind.Alone), nameof(FaultKind.PowerFailureWhenFull))]
    [InlineData(nameof(ScenarioKind.Transactions), nameof(FaultKind.Death))]
    [InlineData(nameof(ScenarioKind.Transactions), nameof(FaultKind.PowerFailure))]
    [InlineData(nameof(ScenarioKind.Transactions), nameof(FaultKind.RefusedWrite))]
    [InlineData(nameof(ScenarioKind.Transactions), nameof(FaultKind.RefusedSync))]
    [InlineData(nameof(ScenarioKind.Transactions), nameof(FaultKind.FullMedium))]
    [InlineData(nameof(ScenarioKind.Transactions), nameof(FaultKind.PowerFailureWhenFull))]
    public void After_every_fault_the_file_is_a_state_it_can_be(string scenarios, string fault)
    {
        int met = 0;
        for (int seed = 1; seed <= Seeds; seed++)
        {
            string? wrong = FaultProof.Run(seed, Enum.Parse<ScenarioKind>(scenarios), Enum.Parse<FaultKind>(fault), Statements, out var proof);
            Assert.True(wrong is null, wrong);
            met += proof.Faults;
        }
        Assert.True(met >= Seeds, $"only {met} faults met an operation in {Seeds} scenarios");
    }

    /// <summary>COMMITs over several files on a disk that stays full, by programs of which most are killed: one at a time, and two or three at once.</summary>
    [Fact]
    public void Killed_commits_over_several_files_on_a_full_disk_leave_every_file_of_one_commit()
    {
        int kills = 0, refusals = 0;
        for (int seed = 1; seed <= 36; seed++)
        {
            string? wrong = SeveralFilesProof.Run(seed, rounds: 15, out var proof);
            Assert.True(wrong is null, wrong);
            kills += proof.Kills;
            refusals += proof.Refusals;
        }
        Assert.True(kills > 200 && refusals > 20, $"{kills} killed, {refusals} refused something");
    }

    /// <summary>On a full medium the log goes on in free pages of the file, and not in pages that the meta on the medium still needs: a scenario in which the next OPEN reads those.</summary>
    [Fact]
    public void The_log_takes_no_page_that_waits_for_a_checkpoint() =>
        Assert.Null(FaultProof.Run(377, ScenarioKind.Alone, FaultKind.FullMedium, Statements, out _));

    /// <summary>Pages that the log makes an extent, gives up and makes an extent again have one owner in a recovery, also where the newest meta knows the file as shorter than that: a scenario in which a
    /// power failure takes the meta of a checkpoint between the two.</summary>
    [Fact]
    public void Pages_that_were_an_extent_twice_have_one_owner_in_a_recovery() =>
        Assert.Null(FaultProof.Run(30015, ScenarioKind.Transactions, FaultKind.PowerFailure, 120, out _));

    /// <summary>A power failure can take a meta and leave the log behind it. The recovery then starts from the meta before, whose list says that pages wait, and the log says that an extent was made of them:
    /// they are in use, and no checkpoint makes them free.</summary>
    [Fact]
    public void Pages_that_wait_for_the_older_meta_are_in_use_when_the_log_says_so() =>
        Assert.Null(FaultProof.Run(81, ScenarioKind.Transactions, FaultKind.PowerFailureWhenFull, 200, out _));

    /// <summary>Over a medium that answers every sync and makes none, no store can keep what it promises, and the proof notices.</summary>
    [Theory]
    [InlineData(nameof(ScenarioKind.Alone))]
    [InlineData(nameof(ScenarioKind.Transactions))]
    public void A_medium_that_does_not_sync_is_found_out(string scenarios) =>
        Assert.Contains(Enumerable.Range(1, Seeds), seed => FaultProof.Run(seed, Enum.Parse<ScenarioKind>(scenarios), FaultKind.PowerFailure, Statements, out _, lying: true) is not null);
}
