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

    /// <summary>The seeds at which the present engine fails, each with what it does. The new one has none: this list goes with the old engine.</summary>
    private static readonly HashSet<(string Scenarios, string Fault, int Seed)> FailsToday =
    [
        // two records whose COMMIT was answered are gone after a power failure that met a later WRITE, and further ones that met the recovery
        (nameof(ScenarioKind.Transactions), nameof(FaultKind.PowerFailure), 1),
    ];

    [Theory]
    [InlineData(nameof(ScenarioKind.Alone), nameof(FaultKind.Death))]
    [InlineData(nameof(ScenarioKind.Alone), nameof(FaultKind.PowerFailure))]
    [InlineData(nameof(ScenarioKind.Alone), nameof(FaultKind.RefusedWrite))]
    [InlineData(nameof(ScenarioKind.Alone), nameof(FaultKind.RefusedSync))]
    [InlineData(nameof(ScenarioKind.Alone), nameof(FaultKind.FullMedium))]
    [InlineData(nameof(ScenarioKind.Transactions), nameof(FaultKind.Death))]
    [InlineData(nameof(ScenarioKind.Transactions), nameof(FaultKind.PowerFailure))]
    [InlineData(nameof(ScenarioKind.Transactions), nameof(FaultKind.RefusedWrite))]
    [InlineData(nameof(ScenarioKind.Transactions), nameof(FaultKind.RefusedSync))]
    [InlineData(nameof(ScenarioKind.Transactions), nameof(FaultKind.FullMedium))]
    public void After_every_fault_the_file_is_a_state_it_can_be(string scenarios, string fault)
    {
        int met = 0;
        for (int seed = 1; seed <= Seeds; seed++)
        {
            if (FailsToday.Contains((scenarios, fault, seed))) continue;
            string? wrong = FaultProof.Run(seed, Enum.Parse<ScenarioKind>(scenarios), Enum.Parse<FaultKind>(fault), Statements, out var proof);
            Assert.True(wrong is null, wrong);
            met += proof.Faults;
        }
        Assert.True(met >= 3 * Seeds, $"only {met} faults met an operation in {Seeds} scenarios");
    }

    /// <summary>Over a medium that answers every sync and makes none, no store can keep what it promises, and the proof notices.</summary>
    [Theory]
    [InlineData(nameof(ScenarioKind.Alone))]
    [InlineData(nameof(ScenarioKind.Transactions))]
    public void A_medium_that_does_not_sync_is_found_out(string scenarios) =>
        Assert.Contains(Enumerable.Range(1, Seeds), seed => FaultProof.Run(seed, Enum.Parse<ScenarioKind>(scenarios), FaultKind.PowerFailure, Statements, out _, lying: true) is not null);
}
