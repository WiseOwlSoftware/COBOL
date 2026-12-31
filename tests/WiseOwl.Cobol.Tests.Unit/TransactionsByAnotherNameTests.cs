// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// A sequential file that two connectors opened by two names (a hard link) has two entry mutexes and two places for the files of a transaction, and a directory that takes no new name has
/// none. What keeps a transaction and a writer apart there is on the file itself (<see cref="EndClaim"/>): a WRITE beside a transaction that has the end of the file is a conflict
/// (§2023:9.1.13.8 GR1), and so is the first WRITE of a transaction beside records that wait. A ROLLBACK (§2023:14.9.36.4 GR3) takes back the changes of its own transaction, never a
/// record that another connector released (§2023:14.9.51.4 GR12).
/// </summary>
public sealed class TransactionsByAnotherNameTests : SequentialCommitControlHarness
{
    private static bool HostHasByteLocks => OperatingSystem.IsWindows() || OfdRegionLocks.Available;   // without them a file is known by its name alone (DOC-A.1-75)

    /// <summary>Run <paramref name="body"/> on a file that holds <c>C1</c> and its two names, each in a directory of its own.</summary>
    private static void OnTwoNames(Action<string, string> body)
    {
        if (!HostHasByteLocks) return;
        string dir = ScratchDirectory.Create("two-names-");
        try
        {
            string one = Path.Combine(dir, "f.dat"), other = Path.Combine(Directory.CreateDirectory(Path.Combine(dir, "other")).FullName, "g.dat");
            File.WriteAllText(one, "C1", Encoding.Latin1);
            HardLink.Create(other, one);
            SidecarLockFiles.PauseObserver.Value = _ => Thread.Yield();
            body(one, other);
        }
        finally
        {
            SidecarLockFiles.PauseObserver.Value = null;
            ScratchDirectory.Remove(dir);
        }
    }

    private static string Content(string f)
    {
        using var reader = new StreamReader(new FileStream(f, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete), Encoding.Latin1);
        return reader.ReadToEnd();
    }

    private static Unit Plain(string f, int edition) => new(f, covered: false, sharing: edition == 85 ? null : FileSharing.AllOther, edition: edition);

    /// <summary>A transaction of a run unit that was open before it, as a program under commit control has it.</summary>
    private static Unit Covered(string f)
    {
        var t = new Unit(f, covered: true, sharing: FileSharing.AllOther);
        Ok(t.Open(FileOpenMode.Extend));
        OkCommit(t);
        return t;
    }

    /// <summary>The I-O status of a WRITE that meets a transaction: '51', and before 2002 the implementor's '93' (DOC-A.1-110).</summary>
    private static void Conflict(int edition, string status) => Assert.Contains(status, edition == 85 ? ["51", "93"] : (string[])["51"]);

    [Theory]
    [InlineData(85, false, true)]
    [InlineData(85, false, false)]
    [InlineData(85, true, true)]
    [InlineData(2023, false, true)]
    [InlineData(2023, false, false)]
    [InlineData(2023, true, true)]
    public void A_record_does_not_go_behind_a_transaction_that_has_the_file_by_another_name(int edition, bool noLockFile, bool rollsBack) => OnTwoNames((one, other) =>
    {
        using var denied = noLockFile ? RecordsBesideTransactionsTests.ThatRefusesNewNames(Path.GetDirectoryName(other)!) : null;
        var t = Covered(one);
        var u = Plain(other, edition);
        Ok(u.Open(FileOpenMode.Extend));
        Ok(t.Write("T1"));
        Conflict(edition, u.Write("X1"));
        Assert.Equal("C1T1", Content(one));
        if (rollsBack) OkRollback(t); else OkCommit(t);
        Ok(u.Write("X2"));
        Ok(u.Close());
        Assert.Equal(rollsBack ? "C1X2" : "C1T1X2", Content(one));
    });

    /// <summary>A COBOL-85 connector whose file has another name leaves no record in its areas: the sign of a transaction that was refused because of it would be in the lock file of the
    /// other name. So one that writes without a pause keeps no transaction out, whichever comes first.</summary>
    [Fact]
    public void A_run_unit_that_never_pauses_keeps_no_transaction_by_another_name_out() => OnTwoNames((one, other) =>
    {
        var t = Covered(one);
        var u = Plain(other, 85);
        Ok(u.Open(FileOpenMode.Extend));
        string expected = "C1";
        for (int i = 1; i <= 3; i++)
        {
            Ok(u.Write($"X{i}"));
            Assert.Equal(expected += $"X{i}", Content(one));
            Ok(t.Write($"T{i}"));
            OkRollback(t);
        }
        Ok(u.Close());
        Assert.Equal(expected, Content(one));
    });

    /// <summary>The file gets its other name while a record waits in the areas. The transaction that comes by it is refused until the record is sent, which the thread that looks after awaited
    /// records does at its next look, and its ROLLBACK leaves the record. The connector's next records do not wait.</summary>
    [Fact]
    public void A_record_that_waits_when_the_file_gets_another_name_is_sent_beside_a_program_that_computes() => OnTwoNames((one, other) =>
    {
        File.Delete(other);
        var u = Plain(one, 85);
        Ok(u.Open(FileOpenMode.Extend));
        Ok(u.Write("X1"));
        u.Reg.Transactions.Journals.SendWhatIsAwaited();
        Assert.Equal("C1", Content(one));   // one name: nobody has asked for the end of the file
        HardLink.Create(other, one);
        var t = Covered(other);
        Assert.Equal("51", t.Write("T1"));
        u.Reg.Transactions.Journals.SendWhatIsAwaited();
        Assert.Equal("C1X1", Content(one));
        Ok(t.Write("T1"));
        OkRollback(t);
        Ok(u.Write("X2"));
        Assert.Equal("C1X1X2", Content(one));
        Ok(u.Close());
        Assert.Equal("C1X1X2", Content(one));
    });

    /// <summary>Two transactions by two names: the second one's first WRITE is a conflict until the first is over.</summary>
    [Fact]
    public void A_transaction_does_not_begin_beside_one_by_another_name() => OnTwoNames((one, other) =>
    {
        Unit t = Covered(one), v = Covered(other);
        Ok(t.Write("T1"));
        Assert.Equal("51", v.Write("V1"));
        OkRollback(t);
        Ok(v.Write("V2"));
        Assert.Equal("51", t.Write("T2"));
        OkCommit(v);
        Assert.Equal("C1V2", Content(one));
    });

    /// <summary>The end stays the transaction's when its connector closes the file, and when it opens it again.</summary>
    [Theory]
    [InlineData(FileOpenMode.Extend)]
    [InlineData(FileOpenMode.Input)]
    public void A_close_and_an_open_in_the_transaction_leave_it_the_end_of_the_file(FileOpenMode again) => OnTwoNames((one, other) =>
    {
        var t = Covered(one);
        var u = Plain(other, 2023);
        Ok(u.Open(FileOpenMode.Extend));
        Ok(t.Write("T1"));
        Ok(t.Close());
        Assert.Equal("51", u.Write("X1"));
        Ok(t.Open(again));
        Assert.Equal("51", u.Write("X2"));
        OkRollback(t);
        Assert.Equal("C1", Content(one));
        Ok(u.Write("X3"));
        Assert.Equal("C1X3", Content(one));
    });

    /// <summary>An OPEN OUTPUT is a transaction before any WRITE: its ROLLBACK puts back the file as it was.</summary>
    [Fact]
    public void A_record_does_not_go_into_a_file_that_a_transaction_has_replaced() => OnTwoNames((one, other) =>
    {
        var t = new Unit(one, covered: true, sharing: FileSharing.AllOther);
        Ok(t.Open(FileOpenMode.Output));
        var u = Plain(other, 2023);
        Ok(u.Open(FileOpenMode.Extend));
        Assert.Equal("51", u.Write("X1"));
        OkRollback(t);
        Ok(u.Write("X2"));
        Assert.Equal("C1X2", Content(one));
    });

    /// <summary>One run unit has the file by both names. A WRITE beside its own transaction is a conflict that no wait releases, so RETRY FOREVER does not wait for it and
    /// answers the deadlock of §2023:9.1.13.8 GR2.</summary>
    [Fact]
    public void A_run_unit_does_not_wait_for_its_own_transaction() => OnTwoNames((one, other) =>
    {
        var t = Covered(one);
        AlsoOpen(t, other, 2023);
        Ok(t.Write("T1"));
        Assert.Equal("51", WriteOther(t, "X1"));
        Assert.Equal("52", WriteOther(t, "X1", FileRetryKind.Forever));
        OkCommit(t);
        Ok(WriteOther(t, "X2", FileRetryKind.Forever));
        Assert.Equal("C1T1X2", Content(one));
    });

    /// <summary>One run unit has the file by both names, and its own records wait: they are sent when its transaction begins, which waits for nobody.</summary>
    [Fact]
    public void A_run_unit_does_not_wait_for_its_own_records() => OnTwoNames((one, other) =>
    {
        var t = new Unit(one, covered: true, sharing: FileSharing.AllOther);
        AlsoOpen(t, other, 85);
        Ok(t.Open(FileOpenMode.Extend));
        OkCommit(t);
        Ok(WriteOther(t, "X1"));
        Ok(t.Write("T1", FileRetryKind.Forever));
        Assert.Equal("C1X1T1", Content(one));
        OkRollback(t);
        Assert.Equal("C1X1", Content(one));
    });

    private const string Other = "G";

    private static void AlsoOpen(Unit unit, string host, int edition)
    {
        unit.Reg.Registration.Register(Other, host, recordWidth: 2, lineSequential: false, optional: false, varyMin: -1, varyMax: -1, edition: edition);
        if (edition != 85) unit.Reg.Sharing.RegisterSharing(Other, FileSharing.AllOther, FileLockMode.Manual, multiple: false);
        unit.Reg.OpenStatic(Other, FileOpenMode.Extend);
        Ok(unit.Reg.Status(Other));
    }

    private static string WriteOther(Unit unit, string record, FileRetryKind retry = FileRetryKind.None) =>
        unit.Reg.WriteShared(Other, TransferRecord.Undivided(record), -1, FileRecordLock.None, retry, 0, page: null);
}
