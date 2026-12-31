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
/// retrieves a record.
/// <para>§2023:9.1.18.5 takes back what a transaction did whose run unit ended abnormally.</para>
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

    // ── A directory this process may not write ──────────────────────────────────────────────────────────────────────

    /// <summary>An OPEN EXTEND that finds the file ending inside a record because another connector is in the middle of its write waits for the end of that write: the record is whole then, and
    /// the OPEN is successful (§2023:14.9.51.4 GR19). A file that still ends inside a record is not what the description says ('39', §2023:9.1.13.6 GR7).</summary>
    [Theory]
    [InlineData(85, "2", "00")]
    [InlineData(2023, "2", "00")]
    [InlineData(85, "", "39")]
    public void An_open_does_not_take_a_write_in_progress_for_a_file_that_ends_inside_a_record(int edition, string rest, string expected) => OnAFile("C1C", f =>
    {
        if (!OperatingSystem.IsWindows() && !OfdRegionLocks.Available) return;   // a host with no byte locks waits for the write by the clock
        Task? writer = null;
        var medium = new FaultHostMedium
        {
            OnAuxiliary = () =>
            {
                if (writer is not null) return;
                var file = HostFile.OpenAuxiliary(f, FileMode.Open, FileAccess.ReadWrite);
                Assert.Equal(RegionLockResult.Ok, HandleRegionLocks.Host.Open(file.SafeFileHandle, f, writable: true).Hold(HostRegionLocks.AppendByte, exclusive: true, wait: false));
                writer = Task.Factory.StartNew(() =>
                {
                    Thread.Sleep(50);   // time for an OPEN that does not wait to look at the file as it is
                    file.Seek(0, SeekOrigin.End);
                    file.Write(Encoding.Latin1.GetBytes(rest));
                    file.Dispose();     // the byte goes with the handle
                }, TaskCreationOptions.LongRunning);
            },
        };
        var u = new Unit(f, covered: false, medium, sharing: edition == 85 ? null : FileSharing.AllOther, edition: edition);
        Assert.Equal(expected, u.Open(FileOpenMode.Extend));
        Assert.NotNull(writer);
        if (expected != "00") return;
        Ok(u.Write("X1"));
        Ok(u.Close());
        Assert.Equal("C1C2X1", File.ReadAllText(f, Encoding.Latin1));
    });

    /// <summary>In a directory where this process may make no name, the entry mutex cannot be held and the statements go on without it. The first hold makes sure of the denial;
    /// from then on a hold asks the host for the lock file once and never waits. The first statement after the denial is lifted holds the mutex again, with the connector
    /// open all the time.</summary>
    [Theory]
    [InlineData(FileOpenMode.Input)]
    [InlineData(FileOpenMode.Extend)]
    public void In_a_directory_that_may_not_be_written_a_statement_asks_once_for_the_lock_file_and_never_pauses_until_it_may(FileOpenMode mode) =>
        OnAFile(string.Concat(Enumerable.Range(0, 51).Select(i => $"{i:D2}")), f =>
        {
            if (Environment.IsPrivilegedProcess && !OperatingSystem.IsWindows()) return;   // no mode stops this user
            string dir = Path.GetDirectoryName(f)!;
            int pauses = 0, holds = 0, granted = 0;
            var medium = new FaultHostMedium
            {
                OnEntryMutexMoment = m =>
                {
                    if (m == EntryMutex.Moment.Asked) holds++;
                    if (m == EntryMutex.Moment.Granted) granted++;
                },
            };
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
                Assert.Equal(0, granted);
            }
            SidecarLockFiles.PauseObserver.Value = null;
            Ok(Statement(50));
            Assert.InRange(granted, 1, 2);
            Ok(u.Close());
            Assert.Equal(mode == FileOpenMode.Extend ? 204 : 102, new FileInfo(f).Length);
            Assert.False(Directory.Exists(SidecarLockFiles.LockDirectoryOf(f)));

            string Statement(int i)
            {
                if (mode == FileOpenMode.Extend) return u.Write($"{i:D2}");
                string status = u.Read(out string image);
                Assert.Equal($"{i:D2}", image);
                return status;
            }
        }, "rbt-denied-");

    internal static IDisposable ThatRefusesNewNames(string dir)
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
