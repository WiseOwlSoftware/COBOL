// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Security.AccessControl;
using System.Security.Principal;
using System.Text;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// What becomes of a connector's records when another run unit's transaction is on the file: one whose owner was killed, met by every statement that changes or
/// retrieves a record, and one that lives while records of successful WRITEs still wait in the connector's input-output areas.
/// <para>§2023:9.1.18.5 takes back what a transaction did whose run unit ended abnormally; §2023:14.9.51.4 GR12 releases the record of a successful WRITE to the
/// operating environment; §2023:14.9.36.4 GR3 lets a ROLLBACK take back the changes of its own run unit and no others.</para>
/// </summary>
[Trait("Host", "ReFS")]
public sealed class RecordsBesideTransactionsTests : SequentialCommitControlHarness
{
    private static void OnAFile(string content, Action<string> body, string prefix = "rbt-")
    {
        string dir = ScratchDirectory.Create(prefix);
        try
        {
            string f = Path.Combine(dir, "f.dat");
            File.WriteAllText(f, content, Encoding.Latin1);
            body(f);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>A run unit under commit control that rewrote record 1 to <c>ZZ</c> and was killed.</summary>
    private static void KilledAfterARewriteOfRecordOne(string f)
    {
        var medium = new FaultHostMedium();
        using var columns = medium.OwnColumnLocks();
        var killed = new Unit(f, covered: true, medium, sharing: FileSharing.AllOther);
        Ok(killed.Open(FileOpenMode.IO));
        Ok(killed.Read(out _));
        Ok(killed.Rewrite("ZZ"));
        medium.Kill();
        Assert.StartsWith("ZZ", Content(f));
    }

    /// <summary>What is in the file now, read beside the connectors that have it open.</summary>
    private static string Content(string f)
    {
        using var file = new StreamReader(new FileStream(f, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete), Encoding.Latin1);
        return file.ReadToEnd();
    }

    // ── A transaction whose owner was killed ────────────────────────────────────────────────────────────────────────

    /// <summary>The WRITE of every kind of connector meets the dead transaction and goes on: it takes the change of the killed run unit back and its record is in the file. A
    /// connector under commit control has a transaction of its own by then, one of COBOL-85 leaves the record in its areas. Nobody else is kept out afterwards.</summary>
    [Theory]
    [InlineData(true, 2023)]
    [InlineData(false, 2023)]
    [InlineData(false, 85)]
    public void A_write_that_meets_a_killed_run_units_transaction_takes_it_back_and_goes_on(bool covered, int edition) => OnAFile("C1C2", f =>
    {
        var u = new Unit(f, covered, sharing: edition == 85 ? null : FileSharing.AllOther, edition: edition);
        Ok(u.Open(FileOpenMode.Extend));
        Ok(u.Write("U1"));
        KilledAfterARewriteOfRecordOne(f);
        Ok(u.Write("U2"));
        Assert.StartsWith("C1C2", Content(f));
        var other = new Unit(f, covered: false, sharing: FileSharing.AllOther);
        Ok(other.Open(FileOpenMode.Input));
        Ok(other.Read(out string image));
        Assert.Equal("C1", image);
        Ok(other.Close());
        Ok(u.Close());
        if (covered) OkCommit(u);
        Assert.Equal("C1C2U1U2", Content(f));
        AssertNoLitter(f);
    });

    [Theory]
    [InlineData(true, 2023)]
    [InlineData(false, 2023)]
    [InlineData(false, 85)]
    public void A_rewrite_and_a_read_that_meet_a_killed_run_units_transaction_take_it_back_and_go_on(bool covered, int edition) => OnAFile("C1C2C3C4", f =>
    {
        var u = new Unit(f, covered, sharing: edition == 85 ? null : FileSharing.AllOther, edition: edition);
        Ok(u.Open(FileOpenMode.IO));
        Ok(u.Read(out _));
        if (covered) OkCommit(u);   // record 1 is not locked any more
        Ok(u.Read(out _));
        Ok(u.Rewrite("U2"));
        Ok(u.Read(out _));
        KilledAfterARewriteOfRecordOne(f);
        Ok(u.Rewrite("U3"));
        Assert.Equal("C1U2U3C4", Content(f));
        KilledAfterARewriteOfRecordOne(f);
        Ok(u.Read(out string image));
        Assert.Equal("C4", image);
        Assert.Equal("C1U2U3C4", Content(f));
        Ok(u.Close());
        if (covered) OkCommit(u);
        Assert.Equal("C1U2U3C4", Content(f));
        AssertNoLitter(f);
    });

    /// <summary>The CLOSE that sends records from the areas takes the dead transaction back first, so its appends do not stay between them.</summary>
    [Fact]
    public void A_close_that_sends_records_takes_a_killed_run_units_transaction_back() => OnAFile("C1", f =>
    {
        var u = new Unit(f, covered: false, edition: 85);
        Ok(u.Open(FileOpenMode.Extend));
        Ok(u.Write("X1"));
        var medium = new FaultHostMedium();
        using (medium.OwnColumnLocks())
        {
            var killed = new Unit(f, covered: true, medium, sharing: FileSharing.AllOther);
            Ok(killed.Open(FileOpenMode.Extend));
            Ok(killed.Write("T1"));
            medium.Kill();
        }
        Assert.Equal("C1T1", Content(f));
        Ok(u.Close());
        Assert.Equal("C1X1", Content(f));
        AssertNoLitter(f);
    });

    // ── A transaction that lives ────────────────────────────────────────────────────────────────────────────────────

    /// <summary>A COBOL-85 connector's WRITE is successful and its record waits in the areas; another run unit then appends under commit control. The CLOSE, written or
    /// implicit at the end of the run unit, waits for the end of the transaction and answers '00', and the record is in the file whether the transaction is
    /// committed or rolled back.</summary>
    [Theory]
    [InlineData(false, false, "C1X1")]
    [InlineData(true, false, "C1T1X1")]
    [InlineData(false, true, "C1X1")]
    [InlineData(true, true, "C1T1X1")]
    public void A_close_waits_for_another_run_units_transaction_and_loses_no_record(bool commits, bool implicitly, string expected) => OnAFile("C1", f =>
    {
        var u = new Unit(f, covered: false, edition: 85);
        Ok(u.Open(FileOpenMode.Extend));
        Ok(u.Write("X1"));
        var t = new Unit(f, covered: true, sharing: FileSharing.AllOther);
        Ok(t.Open(FileOpenMode.Extend));
        OkCommit(t);   // the OPEN stands when the transaction is rolled back (§2023:14.9.36.4 GR3)
        Ok(t.Write("T1"));
        int waits = 0;
        WhileWaiting(() =>
        {
            Assert.Equal("C1T1", Content(f));
            if (++waits < 3) return;
            if (commits) OkCommit(t); else OkRollback(t);
        }, () =>
        {
            if (implicitly) u.Reg.CloseAll(); else Ok(u.Close());
        });
        Assert.Equal(3, waits);
        Assert.False(u.Reg.LostRecordsAtTheEnd);
        Assert.Equal(expected, Content(f));
        Ok(t.Close());
        OkCommit(t);
        Assert.Equal(expected, Content(f));
    });

    /// <summary>The line a WRITE BEFORE or AFTER ADVANCING leaves open is ended by the CLOSE, which is a change like the record's: it waits for the transaction too, and is
    /// not cut off with the transaction's records.</summary>
    [Fact]
    public void The_line_a_close_ends_is_not_taken_back_with_another_run_units_transaction() => OnAFile("", f =>
    {
        var u = new Unit(f, covered: false, line: true, sharing: FileSharing.AllOther);
        Ok(u.Open(FileOpenMode.Extend));
        u.Reg.WriteAdvancing(Unit.N, "X1", 1, before: false, page: null);
        Ok(u.Reg.Status(Unit.N));
        string open = Content(f);
        Assert.EndsWith("X1", open);
        var t = new Unit(f, covered: true, line: true, sharing: FileSharing.AllOther);
        Ok(t.Open(FileOpenMode.Extend));
        OkCommit(t);   // the OPEN stands when the transaction is rolled back (§2023:14.9.36.4 GR3)
        Ok(t.Write("T1"));
        WhileWaiting(() => OkRollback(t), () => Ok(u.Close()));
        Assert.Equal(open + Environment.NewLine, Content(f));
        Ok(t.Close());
    });

    /// <summary>At the points where the run unit waits or opens another file, records that wait stay in the areas while another run unit's transaction is on the file, and go
    /// out at the next such point after it.</summary>
    [Fact]
    public void Records_that_wait_stay_in_the_areas_while_another_run_units_transaction_stands() => OnAFile("C1", f =>
    {
        var u = new Unit(f, covered: false, edition: 85);
        Ok(u.Open(FileOpenMode.Extend));
        Ok(u.Write("X1"));
        var t = new Unit(f, covered: true, sharing: FileSharing.AllOther);
        Ok(t.Open(FileOpenMode.Extend));
        OkCommit(t);   // the OPEN stands when the transaction is rolled back (§2023:14.9.36.4 GR3)
        Ok(t.Write("T1"));
        u.Reg.ReleaseWaitingRecords();
        Assert.Equal("C1T1", Content(f));
        OkRollback(t);
        Assert.Equal("C1", Content(f));
        u.Reg.ReleaseWaitingRecords();
        Assert.Equal("C1X1", Content(f));
        Ok(t.Write("T2"));   // a transaction that begins after them counts them
        OkRollback(t);
        Assert.Equal("C1X1", Content(f));
        Ok(t.Close());
        Ok(u.Close());
        Assert.Equal("C1X1", Content(f));
    });

    /// <summary>Run <paramref name="statement"/>, with <paramref name="meanwhile"/> in place of every wait it makes for another run unit.</summary>
    private static void WhileWaiting(Action meanwhile, Action statement)
    {
        RetryDiscipline.PauseObserver.Value = _ => meanwhile();
        try { statement(); }
        finally { RetryDiscipline.PauseObserver.Value = null; }
    }

    // ── A directory this process may not write ──────────────────────────────────────────────────────────────────────

    /// <summary>In a directory where this process may make no name, the entry mutex cannot be held and the statements go on without it. The first hold makes sure of the denial;
    /// from then on a hold asks the host for the lock file once and never waits.</summary>
    [Theory]
    [InlineData(FileOpenMode.Input)]
    [InlineData(FileOpenMode.Extend)]
    public void In_a_directory_that_may_not_be_written_a_statement_asks_once_for_the_lock_file_and_never_pauses(FileOpenMode mode) =>
        OnAFile(string.Concat(Enumerable.Range(0, 50).Select(i => $"{i:D2}")), f =>
        {
            if (Environment.IsPrivilegedProcess && !OperatingSystem.IsWindows()) return;   // no mode stops this user
            string dir = Path.GetDirectoryName(f)!;
            int pauses = 0, holds = 0;
            var medium = new FaultHostMedium { OnEntryMutexMoment = m => { if (m == EntryMutex.Moment.Asked) holds++; } };
            var u = new Unit(f, covered: false, medium, sharing: FileSharing.AllOther);
            SidecarLockFiles.PauseObserver.Value = _ => pauses++;
            using (ThatRefusesNewNames(dir))
            {
                Assert.Throws<UnauthorizedAccessException>(() => File.WriteAllText(Path.Combine(dir, "x"), ""));
                Ok(u.Open(mode));
                Ok(Statement(0));
                (pauses, holds) = (0, 0);
                int tries = medium.MutexTries;
                for (int i = 1; i < 50; i++) Ok(Statement(i));
                Assert.Equal(0, pauses);
                Assert.InRange(holds, 49, 2 * 49);
                Assert.Equal(holds, medium.MutexTries - tries);
                Ok(u.Close());
            }
            SidecarLockFiles.PauseObserver.Value = null;
            Assert.Equal(mode == FileOpenMode.Extend ? 200 : 100, new FileInfo(f).Length);

            string Statement(int i)
            {
                if (mode == FileOpenMode.Extend) return u.Write($"{i:D2}");
                string status = u.Read(out string image);
                Assert.Equal($"{i:D2}", image);
                return status;
            }
        }, "rbt-denied-");

    private static IDisposable ThatRefusesNewNames(string dir)
    {
        if (OperatingSystem.IsWindows()) return new DeniedByAccessList(dir);
        var mode = File.GetUnixFileMode(dir);
        File.SetUnixFileMode(dir, UnixFileMode.UserRead | UnixFileMode.UserExecute);
        return new Restored(() => { if (!OperatingSystem.IsWindows()) File.SetUnixFileMode(dir, mode); });
    }

    private sealed class Restored(Action restore) : IDisposable
    {
        public void Dispose() => restore();
    }

    [System.Runtime.Versioning.SupportedOSPlatform("windows")]
    private sealed class DeniedByAccessList : IDisposable
    {
        private readonly DirectoryInfo _directory;
        private readonly FileSystemAccessRule _rule;

        internal DeniedByAccessList(string dir)
        {
            _directory = new DirectoryInfo(dir);
            _rule = new FileSystemAccessRule(WindowsIdentity.GetCurrent().User!, FileSystemRights.CreateFiles | FileSystemRights.CreateDirectories, AccessControlType.Deny);
            var acl = _directory.GetAccessControl();
            acl.AddAccessRule(_rule);
            _directory.SetAccessControl(acl);
        }

        public void Dispose()
        {
            var acl = _directory.GetAccessControl();
            acl.RemoveAccessRuleSpecific(_rule);
            _directory.SetAccessControl(acl);
        }
    }
}
