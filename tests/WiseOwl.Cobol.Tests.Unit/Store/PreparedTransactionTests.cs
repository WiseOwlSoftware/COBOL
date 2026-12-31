// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Sharing;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using static WiseOwl.Cobol.Tests.Unit.Store.TransactionTrees;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>
/// The keyed file's part in a COMMIT over several files (§2023:9.1.18.1, <i>"the changes to the records in those files are interdependent for that unit of work"</i>): once its transaction is
/// prepared, whoever finds it after its run unit has died commits it exactly when the decide file says that the COMMIT was decided, rolls it back when the decide file says that it was not, and
/// answers '30' when it cannot be asked. The cases go through the four operations alone (prepare, commit, roll back, settle a dead owner's) and are killed and refused at every operation of
/// the medium, with the power lost or not.
/// </summary>
public sealed partial class TransactionFaultMatrixTests
{
    private enum Decided { Yes, No }

    private static KeyedConnector Connector(Unit u) => (KeyedConnector)u.Reg.Connectors["F"];

    /// <summary>The decide file of a COMMIT over <paramref name="w"/>'s file, which is the first, and <paramref name="others"/> more.</summary>
    private static (DecideFile File, PreparedCommit Commit) Decide(World w, int others = 0)
    {
        var id = new TransactionId(Guid.NewGuid());
        string host = Path.GetFullPath(w.Host);
        CommitParticipant[] participants = [new(IsStore: true, null, host), .. Enumerable.Range(0, others).Select(n => new CommitParticipant(IsStore: true, null, $"{host}.other{n}"))];
        var file = DecideFile.Create(HostMedium.Production, id, participants);
        return (file, new PreparedCommit(id.Value, file.Path, 0));
    }

    /// <summary>The run unit that owns the decide file dies with it <paramref name="decided"/>.</summary>
    private static void Leave(DecideFile file, Decided decided)
    {
        if (decided is Decided.Yes) file.Decide();
        file.Dispose();
    }

    private static string?[] Outcome(Decided decided) => decided is Decided.Yes ? Committed() : Seed();

    private static (Unit A, DecideFile File) Prepared(World w)
    {
        var a = w.Open("A", commit: true);
        Change(a);
        var (file, commit) = Decide(w);
        Assert.Equal(StoreStatus.Ok, Connector(a).PrepareTransaction(commit));
        return (a, file);
    }

    /// <summary>A, dead with a prepared transaction, and B, which has the file open.</summary>
    private static Unit Abandoned(World w, Decided decided)
    {
        var b = w.Open("B", commit: false);
        var (a, file) = Prepared(w);
        Leave(file, decided);
        a.Kill();
        return b;
    }

    [Theory]
    [MemberData(nameof(Orgs))]
    public void A_prepared_transaction_survives_the_power_loss_and_follows_the_decision(FileOrg org)
    {
        foreach (var decided in new[] { Decided.Yes, Decided.No })
            foreach (bool anotherWrites in new[] { false, true })
            {
                using var w = new World($"prepared-{decided}-{anotherWrites}", org).Seeded();
                var b = w.Open("B", commit: false);
                var (_, file) = Prepared(w);
                // A later statement of another run unit writes page 2 again, and the power loss takes it: what is left must hold the prepared transaction.
                if (anotherWrites) Assert.Equal("00", b.Write(9, "B009"));
                Leave(file, decided);
                w.PowerLoss();
                AssertReopened(w, Outcome(decided));
                Assert.False(File.Exists(file.Path));
                w.PowerLoss();
                AssertReopened(w, Outcome(decided));   // the decide file is gone, and nothing asks for it
            }
    }

    [Theory]
    [MemberData(nameof(Orgs))]
    public void A_prepared_transaction_whose_decide_file_is_gone_is_neither_committed_nor_rolled_back(FileOrg org)
    {
        using var w = new World("undecidable", org).Seeded();
        var b = w.Open("B", commit: false);
        var (a, file) = Prepared(w);
        Leave(file, Decided.Yes);
        byte[] kept = File.ReadAllBytes(file.Path);
        File.Delete(file.Path);
        a.Kill();
        Assert.Equal("30", b.Write(9, "B009"));
        b.Kill();
        Directory.CreateDirectory(Path.GetDirectoryName(file.Path)!);
        File.WriteAllBytes(file.Path, kept);   // the volume is mounted again
        AssertReopened(w, Committed());
    }

    [Theory]
    [MemberData(nameof(Orgs))]
    public void The_decide_file_stays_while_another_file_of_the_commit_needs_it(FileOrg org)
    {
        using var w = new World("two-participants", org).Seeded();
        var a = w.Open("A", commit: true);
        Change(a);
        var (file, commit) = Decide(w, others: 1);
        Assert.Equal(StoreStatus.Ok, Connector(a).PrepareTransaction(commit));
        Leave(file, Decided.Yes);
        a.Kill();
        AssertReopened(w, Committed());
        Assert.True(File.Exists(file.Path));
        DecideFile.NoteSettled(HostMedium.Production, commit with { Index = 1 });
        Assert.False(File.Exists(file.Path));
    }

    /// <summary>Killed or refused at any point of the preparation, the COMMIT was not decided: the file is as before the transaction, whether or not the medium has the preparation.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void A_preparation_killed_or_refused_at_every_point_is_rolled_back(FileOrg org)
    {
        List<string> measured;
        using (var m = new World("measure-prepare", org).Seeded())
        {
            var a = m.Open("A", commit: true);
            Change(a);
            var (file, commit) = Decide(m);
            measured = Measure(a, () => Assert.Equal(StoreStatus.Ok, Connector(a).PrepareTransaction(commit)));
            Assert.Equal(2, measured.Count(op => op == "S"));
            file.Remove();
        }
        int writes = measured.Count(op => op[0] == 'W');
        for (int k = 0; k <= writes; k++)
            foreach (bool power in new[] { false, true })
            {
                using var w = new World($"kill-prepare-{k}-{power}", org).Seeded();
                var a = w.Open("A", commit: true);
                Change(a);
                var (file, commit) = Decide(w);
                a.Dying.DieAfter = a.Dying.Writes + k;
                _ = Connector(a).PrepareTransaction(commit);
                a.Kill();
                Leave(file, Decided.No);
                if (power) w.PowerLoss();
                AssertReopened(w, Seed());
            }
        for (int k = 0; k < measured.Count; k++)
        {
            using var w = new World($"refuse-prepare-{k}", org).Seeded();
            var a = w.Open("A", commit: true);
            Change(a);
            var (file, commit) = Decide(w);
            int at = a.Log.Count + k;
            a.Refuse = (n, _) => n == at ? Refusal : null;
            _ = Connector(a).PrepareTransaction(commit);
            a.Refuse = null;
            Assert.Null(a.Reg.Transactions.Rollback());
            Assert.Equal(0ul, a.Transaction());
            file.Remove();
            AssertReopened(w, Seed());
        }
    }

    /// <summary>A decided COMMIT is carried out whatever its run unit meets: by the next one when it died at any point, by itself when the medium refused any operation.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void A_decided_commit_killed_or_refused_at_every_point_is_carried_out(FileOrg org)
    {
        List<string> measured;
        using (var m = new World("measure-decided", org).Seeded())
        {
            var (a, file) = Prepared(m);
            file.Decide();
            measured = Measure(a, () => Assert.Equal(StoreStatus.Ok, Connector(a).CommitDecidedTransaction()));
            Assert.Equal(2, measured.Count(op => op == "S"));
            file.Remove();
        }
        int writes = measured.Count(op => op[0] == 'W');
        for (int k = 0; k <= writes; k++)
            foreach (bool power in new[] { false, true })
            {
                using var w = new World($"kill-decided-{k}-{power}", org).Seeded();
                var (a, file) = Prepared(w);
                file.Decide();
                a.Dying.DieAfter = a.Dying.Writes + k;
                _ = Connector(a).CommitDecidedTransaction();
                a.Kill();
                file.Dispose();
                if (power) w.PowerLoss();
                AssertReopened(w, Committed());
            }
        for (int k = 0; k < measured.Count; k++)
        {
            using var w = new World($"refuse-decided-{k}", org).Seeded();
            var (a, file) = Prepared(w);
            file.Decide();
            int at = a.Log.Count + k;
            a.Refuse = (n, _) => n == at ? Refusal : null;
            _ = Connector(a).CommitDecidedTransaction();   // refused, but for a refusal behind the second sync
            a.Refuse = null;
            Assert.Equal(StoreStatus.Ok, Connector(a).CommitDecidedTransaction());
            Assert.Equal(Committed(), a.Contents());
            file.Remove();
            w.PowerLoss();
            AssertReopened(w, Committed());
        }
    }

    /// <summary>The second death: the run unit that settles the dead one's prepared transaction dies, with the power or without, or is refused, at every point; the next one arrives at the same
    /// file, and never finds a transaction whose decide file is gone.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void The_settle_of_a_prepared_transaction_killed_or_refused_at_every_point_is_finished_by_the_next_run_unit(FileOrg org)
    {
        foreach (var decided in new[] { Decided.Yes, Decided.No })
        {
            List<string> measured;
            using (var m = new World($"measure-settle-{decided}", org).Seeded())
            {
                var b = Abandoned(m, decided);
                measured = Measure(b, () => Assert.Equal("00", b.Write(9, "B009")));
            }
            int writes = measured.Count(op => op[0] == 'W');
            for (int k = 0; k <= writes; k++)
                foreach (bool power in new[] { false, true })
                {
                    using var w = new World($"kill-settle-{decided}-{k}-{power}", org).Seeded();
                    var b = Abandoned(w, decided);
                    b.Dying.DieAfter = b.Dying.Writes + k;
                    _ = b.Write(9, "B009");
                    b.Kill();
                    if (power) w.PowerLoss();
                    AssertReopened(w, k == writes && !power ? With(Outcome(decided), 9, "B009") : Outcome(decided));
                }
            for (int k = 0; k < measured.Count; k++)
            {
                using var w = new World($"refuse-settle-{decided}-{k}", org).Seeded();
                var b = Abandoned(w, decided);
                int at = b.Log.Count + k;
                b.Refuse = (n, _) => n == at ? Refusal : null;
                _ = b.Write(9, "B009");
                b.Kill();
                var c = w.Open("C", commit: false);
                Assert.Equal(Outcome(decided)[..9], c.Contents()[..9]);
                AssertNoTransactionLeft(c.Reg);
            }
        }
    }
}
