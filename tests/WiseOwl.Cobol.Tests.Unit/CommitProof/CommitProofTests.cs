// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using Xunit.Abstractions;
using static WiseOwl.Cobol.Tests.Unit.CommitProof.CommitScene;

namespace WiseOwl.Cobol.Tests.Unit.CommitProof;

/// <summary>
/// COMMITs of several run units over several files, in every order of their steps that a budget allows (<see cref="Interleaving"/>), with a run unit that dies at each step, a host that refuses each
/// step, and a power failure at each step with the states of the disk that it permits. What is right is the standard's (<see cref="CommitRun"/>).
/// <para>Each case makes as many of its runs as take seconds, spread over all. With <c>WISEOWL_COBOL_TEST_WHOLE_SWEEP</c> set (<see cref="ProofTests.Sweep"/>), it makes many more, and as many of a larger
/// budget, which takes hours. What is wrong is told with its schedule, and <c>CommitRun.Of(scene, Schedule.Parse("..."))</c> makes that run again.</para>
/// </summary>
[Trait("Host", "ReFS")]
public sealed class CommitProofTests(ITestOutputHelper output) : ProofTests(output)
{
    private static readonly int[] Both = [0, 1], All = [0, 1, 2];

    private static UnitPlan Dies(string name, int[] opens, params int[][] commits) => new(name, opens, commits, MayDie: true);

    private static UnitPlan Lives(string name, int[] opens, params int[][] commits) => new(name, opens, commits);

    private static UnitPlan LivesBefore(string name, int[] opens, params int[][] commits) => new(name, opens, commits, IsOpenBefore: true);

    private static readonly FileOrg[] OneOfEach = [FileOrg.Sequential, FileOrg.Relative, FileOrg.Indexed];

    private static readonly Dictionary<string, CommitScene> Scenes = new()
    {
        ["one dies, two go on"] = new(Plain(2), [Dies("D", Both, Both), Lives("A", Both, Both, Both), Lives("B", Both, Both)]),
        ["a living one and a reader"] = new(Plain(2), [Dies("D", Both, Both), LivesBefore("A", [0], [0], [0]), UnitPlan.Reads("R", 1)]),
        ["a living one and a reader, decided"] = new(Plain(2), [new("D", Both, [Both], DiesDecided: true), LivesBefore("A", [0], [0], [0]), UnitPlan.Reads("R", 1)]),
        ["the same, stopped at reads"] = new(Plain(2), [Dies("D", Both, Both), LivesBefore("A", [0], [0], [0]), UnitPlan.Reads("R", 1)], StopsAtReads: true),
        ["three files, each pair"] = new(Plain(3), [Dies("D", All, All), Lives("A", [0, 2], [0, 2]), Lives("B", [2, 1], [2, 1])]),
        ["opened the other way round"] = new(Plain(2), [Dies("D", [1, 0], [1, 0]), Lives("A", Both, Both), Lives("B", [1, 0], [1, 0])], AreEndsInOrder: false),
        ["two at once"] = new(Plain(2), [Lives("A", Both, Both, Both), Lives("B", [1, 0], [1, 0])], AreEndsInOrder: false),
        ["two at once, one of each"] = new(OneOfEach, [Lives("A", All, All), Lives("B", [2, 1, 0], [2, 1, 0])]),
        ["rewritten"] = new(Plain(2), [Dies("D", Both, Both), Lives("A", Both, Both, Both), Lives("B", [1, 0], Both)], Rewrites: true),
        ["over the border of two blocks"] = new(Plain(2), [Dies("D", Both, Both), Lives("A", Both, Both), UnitPlan.Reads("R", 1, 0)], Fill: 510, PerCommit: 2),
        ["sequential, relative, indexed"] = new(OneOfEach, [Dies("D", All, All), Lives("A", All, All), Lives("B", [2, 0, 1], All)]),
        ["sequential, relative, indexed, rewritten"] = new(OneOfEach, [Dies("D", All, All), Lives("A", All, All), Lives("B", [2, 0, 1], All)], Rewrites: true),
        ["a plain file and a store"] = new([FileOrg.Sequential, FileOrg.Indexed], [Dies("D", Both, Both), LivesBefore("A", [0], [0], [0]), UnitPlan.Reads("R", 1)]),
        ["two that can die"] = new(Plain(2), [Dies("D", Both, Both), Dies("E", [1, 0], Both), Lives("A", Both, Both)]),
        ["two that can die, one of each"] = new(OneOfEach, [Dies("D", All, All), Dies("E", [2, 1, 0], All), Lives("A", All, All)]),
        ["one alone"] = new(Plain(2), [Dies("D", Both, Both, Both)]),
        ["one alone, rewritten"] = new(Plain(2), [Dies("D", Both, Both, Both)], Rewrites: true),
        ["one alone over the border"] = new(Plain(2), [Dies("D", Both, Both, Both)], Fill: 510, PerCommit: 2),
        ["one alone, one of each"] = new(OneOfEach, [Dies("D", All, All, All)]),
    };

    private void Prove(string scene, Budget budget, Budget larger, int most = Few) => Prove(scene, s => CommitRun.Of(Scenes[scene], s), budget, larger, most);

    /// <summary>Runs in which a wrong rule was wrong, named before each: a change of the protocol that brings it back fails here at once. A schedule that the runtime no longer comes to is looked for anew,
    /// with the wrong rule in the product code for the time of the search.</summary>
    [Theory]
    // The decision is not synced.
    [InlineData("one dies, two go on", "A: write log#0 [6] -> the power fails")]
    [InlineData("one alone, one of each", "D: write page 2 [20] -> the power fails")]
    // The sections of the other files are not synced before the decision.
    [InlineData("one alone", "D: write log#0 [6] -> the power fails")]
    [InlineData("one alone, rewritten", "D: unlock all of turn [4] -> the power fails")]
    // A section stays in the log after a refused decision.
    [InlineData("one alone, one of each", "D: sync log#0 [1] -> refused")]
    [InlineData("opened the other way round", "D: transient turn [1] -> D dies; A: sync log#0 [1] -> refused")]
    // What was written before a refused sync is not written again.
    [InlineData("one alone, rewritten", "D: sync f1.dat [2] -> refused; D: lock the lock of turn [8] -> the power fails")]
    // Nobody notes that the space for the records is made.
    [InlineData("one dies, two go on", "D: write log#0 [3] -> D dies")]
    [InlineData("one alone over the border", "D: the second block of write f0.dat [2] -> D dies")]
    // The log that decides goes before every other file has its answer.
    [InlineData("three files, each pair", "D: write log#1 [4] -> D dies")]
    [InlineData("a living one and a reader", "D: write log#1 [3] -> R goes on; D: write log#1 [4] -> D dies")]
    // Who asks a log for a decision cuts what a living run unit writes there.
    [InlineData("a living one and a reader, decided", "A: the middle of write log#0 [1] -> R goes on")]
    [InlineData("a living one and a reader, decided", "A: the middle of write log#0 [4] -> R goes on")]
    [InlineData("a living one and a reader, decided", "A: the middle of write log#0 [7] -> R goes on")]
    public void A_run_that_a_wrong_rule_got_wrong_is_right(string scene, string schedule) => Replay(CommitRun.Of(Scenes[scene], Schedule.Parse(schedule)));

    /// <summary>A run unit dies at any step, and two others go on, in any order of their steps with one that is stopped.</summary>
    [Theory]
    [InlineData("one dies, two go on")]
    [InlineData("a living one and a reader")]
    [InlineData("the same, stopped at reads")]
    [InlineData("three files, each pair")]
    [InlineData("opened the other way round")]
    [InlineData("rewritten")]
    [InlineData("over the border of two blocks")]
    [InlineData("sequential, relative, indexed")]
    [InlineData("sequential, relative, indexed, rewritten")]
    [InlineData("a plain file and a store")]
    public void Every_answered_commit_is_whole_in_any_order(string scene) => Prove(scene, new(Switches: 1, Deaths: 1), new(Switches: 2, Deaths: 1));

    /// <summary>Every place at which the living one can be stopped, for the reader to ask its log what was decided.</summary>
    [Fact]
    public void A_reader_who_asks_a_log_leaves_what_a_living_run_unit_writes_there() => Prove("a living one and a reader, decided", new(Switches: 1), new(Switches: 2), most: int.MaxValue);

    /// <summary>Two living ones, which name the files in opposite orders: none is refused, and none waits for ever.</summary>
    [Theory]
    [InlineData("two at once")]
    [InlineData("two at once, one of each")]
    public void Two_living_run_units_commit_at_once(string scene) => Prove(scene, new(Switches: 1), new(Switches: 2), most: int.MaxValue);

    /// <summary>The second one dies while it finishes, or asks about, what the first one left.</summary>
    [Theory]
    [InlineData("two that can die")]
    [InlineData("two that can die, one of each")]
    public void Every_answered_commit_is_whole_after_two_deaths(string scene) => Prove(scene, new(Deaths: 2), new(Switches: 1, Deaths: 2));

    /// <summary>The host refuses any step, and the run unit dies at any step, before or behind that.</summary>
    [Theory]
    [InlineData("one alone")]
    [InlineData("one alone, rewritten")]
    [InlineData("one alone over the border")]
    [InlineData("one alone, one of each")]
    [InlineData("a living one and a reader")]
    [InlineData("opened the other way round")]
    public void A_refused_step_and_a_death_leave_no_half_commit(string scene) => Prove(scene, new(Deaths: 1, Refusals: 1), new(Switches: 1, Deaths: 1, Refusals: 1));

    /// <summary>The power fails at any step. Of what was not synced the medium has nothing or all, but for one part, or from one part on.</summary>
    [Theory]
    [InlineData("one alone")]
    [InlineData("one alone, rewritten")]
    [InlineData("one alone over the border")]
    [InlineData("one alone, one of each")]
    [InlineData("one dies, two go on")]
    [InlineData("a living one and a reader, decided")]
    public void Every_answered_commit_survives_a_power_failure(string scene) => Prove(scene, new(PowerFailures: 1, Survivors: 1), new(Switches: 1, Deaths: 1, PowerFailures: 1, Survivors: 2));

    /// <summary>A refused sync may have thrown away what it was to bring to the medium.</summary>
    [Theory]
    [InlineData("one alone")]
    [InlineData("one alone, rewritten")]
    public void Every_answered_commit_survives_a_refused_step_and_a_power_failure(string scene) =>
        Prove(scene, new(Refusals: 1, PowerFailures: 1, Survivors: 1), new(Refusals: 1, PowerFailures: 1, Survivors: 2));

    /// <summary>The search finds the fault it is there for: who asks another file's log for a decision cuts off the section that a living run unit is writing there, and an answered COMMIT is lost.</summary>
    [Fact]
    public void The_search_finds_a_reader_that_cuts_what_a_living_run_unit_writes()
    {
        var search = new ScheduleSearch(s => CommitRun.Of(Scenes["a living one and a reader, decided"] with { IsSpoilt = true }, s), new(Switches: 1), 1_000).Run(3);
        Output.WriteLine(search.ToString());
        Assert.True(search.IsWhole);
        Assert.NotEmpty(search.Wrong);
    }
}
