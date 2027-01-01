// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using Xunit.Abstractions;
using static WiseOwl.Cobol.Tests.Unit.CommitProof.Deed;
using static WiseOwl.Cobol.Tests.Unit.CommitProof.Transaction;

namespace WiseOwl.Cobol.Tests.Unit.CommitProof;

/// <summary>Files that a transaction creates, gives new content or deletes, in one COMMIT or ROLLBACK, with the deaths, refusals and power failures of <see cref="CommitProofTests"/>. What is right is
/// the standard's (<see cref="LifeRun"/>).</summary>
[Trait("Host", "ReFS")]
public sealed class FileLifeProofTests(ITestOutputHelper output) : ProofTests(output)
{
    private static readonly FileOrg[] OneOfEach = [FileOrg.Sequential, FileOrg.Relative, FileOrg.Indexed], TwoPlain = [FileOrg.Sequential, FileOrg.Sequential];

    private static (int, Deed)[] Each(Deed deed) => [(0, deed), (1, deed), (2, deed)];

    private static LifePlan Dies(params Transaction[] transactions) => new("D", transactions, MayDie: true);

    private static LifePlan Lives(params Transaction[] transactions) => new("A", transactions);

    private static readonly Transaction[] Lifetime = [RollsBack(Each(Replace)), Commits(Each(Replace)), RollsBack(Each(Replace)), Commits((0, Replace), (1, Add), (2, Replace))];

    private static readonly Dictionary<string, LifeScene> Scenes = new()
    {
        ["created"] = new(OneOfEach, [Dies(Commits(Each(Replace)), Commits(Each(Add)))], AreThere: false),
        ["created by adding"] = new(OneOfEach, [Dies(Commits(Each(Add)), Commits(Each(Add)))], AreThere: false),
        ["created and rolled back"] = new(OneOfEach, [Dies(RollsBack(Each(Replace)), Commits(Each(Add)))], AreThere: false),
        ["replaced"] = new(OneOfEach, [Dies(Commits(Each(Replace)), RollsBack(Each(Replace)))]),
        ["replaced, of another form"] = new(OneOfEach, [Dies(Commits(Each(Replace)), Commits(Each(Add)))], IsOfAnotherForm: true),
        ["deleted"] = new(OneOfEach, [Dies(Commits(Each(Delete)), Commits(Each(Replace)))]),
        ["deleted and made anew"] = new(OneOfEach, [Dies(RollsBack(Each(Delete)), Commits([.. Each(Delete), .. Each(Replace)]))]),
        ["one of each deed"] = new(OneOfEach, [Dies(Commits((0, Delete), (1, Replace), (2, Add)), Commits((0, Add), (1, Delete), (2, Replace)), Commits((0, Replace), (1, Add), (2, Delete)))]),
        ["by a link"] = new(OneOfEach, [Dies(Lifetime), Lives(Commits(Each(Add)))], LinkedFor: "D"),
        ["created by a link"] = new(OneOfEach, [Dies(Lifetime)], AreThere: false, LinkedFor: "D"),
        ["by the name, and a link is used afterwards"] = new(OneOfEach, [Dies(Lifetime), Lives(Commits(Each(Add)))], LinkedFor: "A" + LifeRun.Afterwards),
        ["by a link, of another form"] = new(OneOfEach, [Dies(Commits(Each(Replace)), Commits(Each(Add)))], LinkedFor: "D", IsOfAnotherForm: true),
        ["created, and another adds"] = new(OneOfEach, [Dies(Commits(Each(Replace))), Lives(Commits(Each(Add)))], AreThere: false),
        ["replaced, and another adds"] = new(OneOfEach, [Dies(Commits(Each(Replace))), Lives(Commits(Each(Add)))]),
        ["deleted, and another adds"] = new(OneOfEach, [Dies(Commits(Each(Delete))), Lives(Commits(Each(Add)))]),
        ["varying"] = new(TwoPlain, [new("W", [Commits((1, Add), (1, Add), (1, Add), (1, Add))], MayDie: true, IsCovered: false), Lives(Commits((0, Add), (1, Add)))], IsVarying: true),
        ["varying, all with a COMMIT"] = new(TwoPlain, [Dies(Commits((0, Add), (1, Add)), Commits((1, Add), (1, Add))), Lives(Commits((0, Add), (1, Add)))], IsVarying: true),
        ["varying, and a COMMIT that is not finished"] = new(TwoPlain,
            [new("W", [Commits((1, Add), (1, Add))], MayDie: true, IsCovered: false), Dies(Commits((0, Add), (1, Add))), Lives(Commits((0, Add), (1, Add)))], IsVarying: true),
        ["changed afterwards without a COMMIT"] = new(TwoPlain, [Dies(Commits((0, Add), (1, Add))), new("W", [Commits((0, Rewrite), (1, Rewrite))], IsCovered: false)]),
    };

    private void Prove(string scene, Budget budget, Budget larger) => Prove(scene, s => LifeRun.Of(Scenes[scene], s), budget, larger, Few);

    /// <summary>Runs in which a wrong rule was wrong, named before each: a change of the protocol that brings it back fails here at once. A schedule that the runtime no longer comes to is looked for anew,
    /// with the wrong rule in the product code for the time of the search.</summary>
    [Theory]
    // A log is removed before its checkpoint is on the medium.
    [InlineData("changed afterwards without a COMMIT", "W: lock the end of f0.dat [1] -> the power fails; a part [9] -> from here on not as before")]
    // A created file stays when its creation died before the first page.
    [InlineData("one of each deed", "D: write page 0 [3] -> D dies")]
    [InlineData("created by adding", "D: write page 1 [2] -> D dies")]
    // A created file goes though its content is committed.
    [InlineData("created by adding", "D: unlock 6000000000000001 of f0.dat [1] -> D dies")]
    // A section stays in the log after a refused decision.
    [InlineData("deleted and made anew", "D: sync log#0 [1] -> refused")]
    // Nobody notes that the space for the records is made.
    [InlineData("created by a link", "D: write log#0 [3] -> D dies")]
    public void A_run_that_a_wrong_rule_got_wrong_is_right(string scene, string schedule) => Replay(LifeRun.Of(Scenes[scene], Schedule.Parse(schedule)));

    public static TheoryData<string> Of(params string[] scenes) => [.. scenes];

    public static TheoryData<string> Alone => Of("created", "created by adding", "created and rolled back", "replaced", "replaced, of another form", "deleted", "deleted and made anew", "one of each deed", "created by a link", "by a link, of another form");

    public static TheoryData<string> Several => Of("by a link", "by the name, and a link is used afterwards", "created, and another adds", "replaced, and another adds", "deleted, and another adds", "varying", "changed afterwards without a COMMIT");

    [Theory]
    [MemberData(nameof(Alone))]
    public void A_refusal_and_a_death_leave_a_transaction_whole(string scene) => Prove(scene, new(Deaths: 1, Refusals: 1), new(Deaths: 1, Refusals: 2));

    [Theory]
    [MemberData(nameof(Alone))]
    [InlineData("varying, all with a COMMIT")]
    public void A_power_failure_leaves_a_transaction_whole(string scene) => Prove(scene, new(PowerFailures: 1, Survivors: 1), new(Switches: 1, Refusals: 1, PowerFailures: 1, Survivors: 2));

    [Theory]
    [MemberData(nameof(Several))]
    public void Another_run_unit_finds_a_transaction_whole_in_any_order(string scene) => Prove(scene, new(Switches: 1, Deaths: 1), new(Switches: 2, Deaths: 1, Refusals: 1));

    /// <summary>A log is removed when its checkpoint is on the medium: one that came back after a power failure without it would do its COMMITs over what others have changed since.</summary>
    [Fact]
    public void A_log_that_comes_back_does_nothing_over_what_was_changed_afterwards() =>
        Prove("changed afterwards without a COMMIT", new(PowerFailures: 1, Survivors: 2), new(Refusals: 1, PowerFailures: 1, Survivors: 2));

    /// <summary>A record of varying length that is not whole stands where the COMMIT of a dead run unit has its place: its writer has had the file open since before that COMMIT.</summary>
    [Fact]
    public void A_record_cut_off_by_a_death_is_not_before_an_unfinished_commit() => Prove("varying, and a COMMIT that is not finished", new(Switches: 1, Deaths: 2), new(Switches: 2, Deaths: 2));
}
