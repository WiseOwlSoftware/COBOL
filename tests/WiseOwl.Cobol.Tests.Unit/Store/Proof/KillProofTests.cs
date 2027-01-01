// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Store.Proof;

/// <summary>A few rounds of <see cref="KillProof"/>, for every merge; README.md beside this file says how the long runs are made.</summary>
public sealed class KillProofTests
{
    /// <summary>What a killed process was answered is in the file, which every next process can open and read.</summary>
    [Theory]
    [InlineData(nameof(ScenarioKind.Alone), 1, 4)]
    [InlineData(nameof(ScenarioKind.TransactionsShared), 1, 4)]
    [InlineData(nameof(ScenarioKind.Transactions), 3, 2)]
    public void The_statements_a_killed_process_acknowledged_are_in_the_file(string scenarios, int writers, int rounds)
    {
        string? wrong = KillProof.Run(1, Enum.Parse<ScenarioKind>(scenarios), writers, rounds, out var proof);
        Assert.True(wrong is null, wrong);
        Assert.True(proof.Kills >= rounds && proof.Acknowledged > 0, "no process was killed while it wrote");
    }
}
