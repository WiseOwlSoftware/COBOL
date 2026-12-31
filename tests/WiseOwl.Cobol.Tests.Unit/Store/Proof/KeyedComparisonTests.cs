// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Store.Proof;

/// <summary>
/// The runtime against the reference over random statement sequences on relative and indexed files (<see cref="KeyedComparison"/>). The seeds are fixed, so a
/// run on any host executes the same statements; the message of a failure holds the seed, the shortest sequence found that shows the difference and what both
/// sides answered. README.md beside this file says how to run other seeds, and more of them.
/// </summary>
public sealed class KeyedComparisonTests
{
    private const int Seeds = 60, Statements = 100;

    [Theory]
    [InlineData(nameof(ScenarioKind.Alone))]
    [InlineData(nameof(ScenarioKind.TwoConnectors))]
    [InlineData(nameof(ScenarioKind.TwoRunUnits))]
    [InlineData(nameof(ScenarioKind.Transactions))]
    [InlineData(nameof(ScenarioKind.TransactionsShared))]
    public void Every_statement_answers_as_the_general_rules_say(string name)
    {
        var kind = Enum.Parse<ScenarioKind>(name);
        for (int seed = 1; seed <= Seeds; seed++)
            if (KeyedComparison.Compare(seed, kind, Statements) is { } difference) Assert.Fail(KeyedComparison.Describe(difference, kind));
    }

    /// <summary>The scenarios of a kind reach what they are for: every statement succeeds and is refused, and every I-O status a program can meet in a file
    /// that has no fault occurs. Without this a change of the generator could leave the comparison green and empty.</summary>
    [Fact]
    public void The_scenarios_reach_every_statement_and_every_status()
    {
        var seen = new HashSet<(Verb, bool Indexed, string Status)>();
        foreach (var kind in Enum.GetValues<ScenarioKind>())
            for (int seed = 1; seed <= Seeds; seed++)
            {
                var scenario = ScenarioGenerator.Make(seed, kind, Statements);
                var reference = new ReferenceSide(scenario);
                foreach (var step in scenario.Steps.Where(reference.Judges)) seen.Add((step.Verb, scenario.Shape.Indexed, reference.Run(step).Status));
            }

        string[] both = ["Open 00", "Open 05", "Open 35", "Open 41", "Open 61", "Close 00", "ReadNext 00", "ReadNext 10", "ReadNext 46", "ReadNext 47", "ReadNext 51",
            "ReadPrevious 00", "ReadPrevious 10", "ReadPrevious 46", "ReadPrevious 51", "ReadKey 00", "ReadKey 23", "ReadKey 47", "ReadKey 51", "Start 00", "Start 23",
            "StartFirst 00", "StartLast 00", "Write 00", "Write 22", "Write 44", "Write 48", "Rewrite 00", "Rewrite 23", "Rewrite 43", "Rewrite 44", "Rewrite 49",
            "Rewrite 51", "Delete 00", "Delete 23", "Delete 43", "Delete 49", "Delete 51"];
        string[] indexedOnly = ["ReadNext 02", "ReadPrevious 02", "Write 02", "Write 21", "Rewrite 02", "Rewrite 21", "Rewrite 22"], relativeOnly = ["Write 24", "Write 34", "ReadNext 14"];
        var expected = both.Select(s => $"indexed {s}").Concat(both.Select(s => $"relative {s}")).Concat(indexedOnly.Select(s => $"indexed {s}")).Concat(relativeOnly.Select(s => $"relative {s}"));
        Assert.Empty(expected.Except(seen.Select(s => $"{(s.Indexed ? "indexed" : "relative")} {s.Item1} {s.Status}")));
    }

    /// <summary>A comparison that cannot fail proves nothing: with one status of the reference changed, the difference is found and named.</summary>
    [Fact]
    public void A_wrong_answer_is_found_and_reported_with_its_seed()
    {
        var scenario = KeyedComparison.WithAudit(ScenarioGenerator.Make(3, ScenarioKind.Alone, Statements));
        // the engine is given a file in which an alternate key admits no duplicates, the reference the declared one
        var wrong = scenario with { Shape = new ReferenceShape(15, 15, [new([(1, 1)]), new([(6, 1)], Duplicates: true)]) };
        Step[] steps =
        [
            new(Verb.Open, 0, FileOpenMode.Output),
            new(Verb.Write, 0, Area: "x1xxxxAxxxxxxxx", Number: 1),
            new(Verb.Write, 0, Area: "x2xxxxAxxxxxxxx", Number: 2),
        ];
        var engine = wrong with { Shape = new ReferenceShape(15, 15, [new([(1, 1)]), new([(6, 1)])]) };
        var found = KeyedComparison.Run(wrong with { Connectors = [Dynamic, .. wrong.Connectors.Skip(1)] }, steps, engineShape: engine.Shape);
        Assert.NotNull(found);
        Assert.Equal((2, "02", "22"), (found.At, found.Reference.Status, found.Engine.Status));
        Assert.Contains("seed 3", KeyedComparison.Describe(found with { Scenario = found.Scenario with { Steps = steps } }, ScenarioKind.Alone));
    }

    private static readonly Declaration Dynamic = new(FileAccessMode.Dynamic, FileSharing.NoOther, FileLockMode.Manual, Multiple: false, Optional: false, RelativeKeyDigits: 0, CommitControlled: false);
}
