// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using static WiseOwl.Cobol.Tests.Shared.FileHarness;
using static WiseOwl.Cobol.Tests.Unit.Store.TransactionTrees;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>
/// The end of a transaction that is too long for one record of the store's log: each record gives back a part of what the transaction holds, and the first one of a COMMIT decides. A death, a power
/// failure that keeps any of the last writes, and a refusal at every operation leave all of its changes or none (§2023:14.9.7.4 GR3, §2023:14.9.36.4 GR3).
/// </summary>
public sealed partial class TransactionFaultMatrixTests
{
    /// <summary>Who ends the transaction, and how.</summary>
    public enum Ending { Commit, Decided, Rollback, DeadOwner }

    public static TheoryData<FileOrg, Ending> OrgsByEnding()
    {
        var data = new TheoryData<FileOrg, Ending>();
        foreach (var org in KeyedOrgs)
            foreach (var ending in Enum.GetValues<Ending>()) data.Add(org, ending);
        return data;
    }

    /// <summary>A file with an open transaction that <paramref name="ending"/> ends: the run unit that does it, and what it does.</summary>
    private static (Unit Who, Action End) Long(World w, Ending ending)
    {
        var b = ending is Ending.DeadOwner ? w.Open("B", commit: false) : null;
        if (ending is Ending.Decided)
        {
            var (prepared, file) = Prepared(w);
            file.Decide();
            return (prepared, () => _ = Connector(prepared).CommitDecidedTransaction());
        }
        var a = w.Open("A", commit: true);
        Change(a);
        if (b is not null)
        {
            a.Kill();
            return (b, () => _ = b.Write(4, "A004"));   // the record is there: the statement changes nothing of its own
        }
        return ending is Ending.Commit ? (a, () => _ = a.Reg.Transactions.Commit()) : (a, () => _ = a.Reg.Transactions.Rollback());
    }

    [Theory]
    [MemberData(nameof(OrgsByEnding))]
    public void A_transaction_that_ends_in_several_records_ends_whole_whatever_interrupts_it(FileOrg org, Ending ending)
    {
        PageMediumObserver.LargestSettlement = 1;   // each holding in a record of its own
        try
        {
            List<string> measured;
            using (var m = new World($"measure-long-{ending}", org).Seeded())
            {
                var (who, end) = Long(m, ending);
                measured = Measure(who, end);
            }
            int writes = measured.Count(op => op[0] == 'W'), sync = measured.IndexOf("S");
            Assert.True(writes >= (ending is Ending.Commit or Ending.Decided ? 6 : 4), string.Join(' ', measured));
            // Of a COMMIT alone the first record decides; the others were decided before, or are no COMMIT.
            bool isCommitted = ending is Ending.Commit or Ending.Decided;
            for (int k = 0; k <= writes; k++)
                foreach (int seed in new[] { -2, -1, 1, 2, 3 })
                {
                    using var w = new World($"long-{ending}-{k}-{seed}", org).Seeded();
                    var (who, end) = Long(w, ending);
                    who.Dying.DieAfter = who.Dying.Writes + k;
                    end();
                    who.Kill();
                    var random = new Random(seed);
                    if (seed >= -1) w.PowerLoss(seed < 0 ? null : _ => random.Next(2) == 0);
                    if (ending is not Ending.Commit) AssertReopened(w, isCommitted ? Committed() : Seed());
                    else if (seed == -2) AssertReopened(w, k == 0 ? Seed() : Committed());
                    else AssertReopenedAsEither(w, k == writes ? null : Seed(), Committed());
                }
            for (int k = 0; k < measured.Count; k++)
            {
                using var w = new World($"long-refused-{ending}-{k}", org).Seeded();
                var (who, end) = Long(w, ending);
                int at = who.Log.Count + k;
                who.Refuse = (n, _) => n == at ? Refusal : null;
                end();
                who.Refuse = null;
                if (ending is Ending.Decided) Assert.Equal(StoreStatus.Ok, Connector(who).CommitDecidedTransaction());
                else if (ending is Ending.Rollback) Assert.Null(who.Reg.Transactions.Rollback());
                w.PowerLoss();
                if (ending is not Ending.Commit) AssertReopened(w, isCommitted ? Committed() : Seed());
                else AssertReopenedAsEither(w, k > sync ? null : Seed(), Committed());
            }
        }
        finally { PageMediumObserver.LargestSettlement = null; }
    }

    /// <summary>The file is as it was before the COMMIT, where <paramref name="before"/> says that it may be, or as it is after it.</summary>
    private static void AssertReopenedAsEither(World w, string?[]? before, string?[] after)
    {
        var c = w.Open($"reopen-{Guid.NewGuid():N}", commit: false);
        string?[] found = c.Contents();
        Assert.Equal(before is not null && found.SequenceEqual(before) ? before : after, found);
        AssertNoTransactionLeft(c.Reg);
        c.End();
    }

    /// <summary>A COMMIT of which the medium has not said whether it has it stays its run unit's. Where its record did arrive, others read it as committed; where it did not, they meet its records locked
    /// ('51', §2023:9.1.13.8) and do not roll them back. Only the ROLLBACK that has to follow (§2023:14.6.13.1.3 GR8) says what became of it: nothing is refused when it took the changes back, '30'
    /// when they stay.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void A_commit_that_got_no_answer_is_ended_by_nobody_else(FileOrg org)
    {
        foreach (bool arrives in new[] { true, false })
        {
            using var w = new World($"no-answer-{arrives}", org).Seeded();
            var a = w.Open("A", commit: true);
            var b = w.Open("B", commit: false);
            Change(a);
            bool wrote = false;
            a.Refuse = (_, op) => op == "S" || !arrives && (wrote |= op[0] == 'W') ? Refusal : null;   // neither the record nor the look for it
            Assert.Equal("F", a.Reg.Transactions.Commit());
            Assert.NotEqual(0ul, a.Transaction());
            Assert.Equal("00", b.Write(9, "B009"));
            Assert.Equal(arrives ? "00" : "51", b.Rewrite(1, "X001"));
            a.Refuse = null;
            Assert.Equal(arrives ? "F" : null, a.Reg.Transactions.Rollback());
            Assert.Equal(0ul, a.Transaction());
            w.PowerLoss();
            AssertReopened(w, With(arrives ? Committed() : Seed(), 9, "B009"));
        }
    }
}
