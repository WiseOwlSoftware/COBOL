// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text;
using Microsoft.Win32.SafeHandles;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// A connector that can have no entry mutex (its user may make no name beside the file) adds its records at the end of the file under the byte of the file itself
/// (<see cref="HostRegionLocks.AppendByte"/>). Everything that depends on where the end is has to be one step under it: a record's place, the cut of a ROLLBACK, the end of a line that
/// the file ended in. §2023:14.9.51.4 GR19: the added records <i>"follow the records present in the physical file when it was opened"</i>; GR12: a successful WRITE
/// <i>"releases a logical record to the operating environment"</i>.
/// </summary>
public sealed class EndOfTheFileTests : SequentialCommitControlHarness
{
    private static bool HostHasByteLocks => OperatingSystem.IsWindows() || OfdRegionLocks.Available;   // else the entry mutex alone keeps the writers apart (DOC-A.1-75)

    private static void OnAFile(string content, Action<string> body)
    {
        string dir = ScratchDirectory.Create("end-of-file-");
        try
        {
            string f = Path.Combine(dir, "f.dat");
            File.WriteAllText(f, content, Encoding.Latin1);
            SidecarLockFiles.PauseObserver.Value = _ => Thread.Yield();   // an OPEN in a directory that refuses the lock file tries it several times
            body(f);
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
        return reader.ReadToEnd().Replace(Environment.NewLine, "/", StringComparison.Ordinal);
    }

    private static void Together(params Action[] bodies)
    {
        var failures = new Exception?[bodies.Length];
        using var start = new Barrier(bodies.Length);
        var threads = bodies.Select((body, i) => new Thread(() =>
        {
            start.SignalAndWait();
            try { body(); }
            catch (Exception e) { failures[i] = e; }
        })).ToArray();
        foreach (var thread in threads) thread.Start();
        foreach (var thread in threads) thread.Join();
        Assert.All(failures, Assert.Null);
    }

    /// <summary>A transaction adds records and is rolled back again and again beside a writer without the mutex. The cut never falls between the writer's look for the end and its write: a
    /// record that landed past the new end would leave zero bytes before it.</summary>
    [Fact]
    public void A_rollback_never_leaves_bytes_that_nobody_wrote() => OnAFile("C1", f =>
    {
        if (!HostHasByteLocks) return;
        bool done = false;
        Together(
            () =>
            {
                try
                {
                    var t = new Unit(f, covered: true, sharing: FileSharing.AllOther);
                    Ok(t.Open(FileOpenMode.Extend));
                    OkCommit(t);
                    for (int i = 0; i < 400; i++)
                    {
                        for (int k = 0; k < 20; k++) Ok(t.Write("T1"));
                        OkRollback(t);
                    }
                    Ok(t.Close());
                    OkCommit(t);
                }
                finally { Volatile.Write(ref done, true); }
            },
            () =>
            {
                byte[] record = [.. Enumerable.Repeat((byte)'W', 40)];
                using var stream = HostFile.OpenConnectorWriteStream(f, FileMode.Append, FileAccess.Write, FileShare.ReadWrite | FileShare.Delete);
                while (!Volatile.Read(ref done)) stream.Write(record);
            });
        Assert.DoesNotContain((byte)0, File.ReadAllBytes(f));
    });

    /// <summary>The file ends in a line with no line end. Two programs that may make no lock file each add a record at once: the line is ended by one of them (§2023:9.1.7.2: the characters
    /// after the last delimiter are a record), so there is no empty record between.</summary>
    [Fact]
    public void Two_connectors_end_the_line_the_file_ends_in_once() => OnAFile("", f =>
    {
        if (!HostHasByteLocks) return;
        using var denied = RecordsBesideTransactionsTests.ThatRefusesNewNames(Path.GetDirectoryName(f)!);
        for (int round = 0; round < 200; round++)
        {
            File.WriteAllText(f, "C1", Encoding.Latin1);
            Together(() => Add("X1"), () => Add("Y1"));
            Assert.Contains(Content(f), (string[])["C1/X1/Y1/", "C1/Y1/X1/"]);
        }

        void Add(string record)
        {
            var u = new Unit(f, covered: false, line: true, sharing: FileSharing.AllOther);
            Ok(u.Open(FileOpenMode.Extend));
            Ok(u.Write(record));
            Ok(u.Close());
        }
    });

    /// <summary>The CLOSE of a print file ends the line that is open, and a WRITE of another program ends it for its own record. In a directory where neither can make a lock file they never
    /// both do: no line of the file is empty.</summary>
    [Fact]
    public void A_line_that_is_open_is_ended_by_the_close_or_by_the_next_record() => OnAFile("", f =>
    {
        if (!HostHasByteLocks) return;
        using var denied = RecordsBesideTransactionsTests.ThatRefusesNewNames(Path.GetDirectoryName(f)!);
        const int Lines = 1500;
        bool done = false;
        int others = 0;
        Together(
            () =>
            {
                try
                {
                    for (int i = 0; i < Lines; i++)
                    {
                        var u = Printer();
                        u.Reg.WriteAdvancing(Unit.N, "X1", 0, before: false, page: null);
                        Ok(u.Reg.Status(Unit.N));
                        Ok(u.Close());
                    }
                }
                finally { Volatile.Write(ref done, true); }
            },
            () =>
            {
                var v = Printer();
                for (; !Volatile.Read(ref done); others++) Ok(v.Write("Y1"));
                Ok(v.Close());
            });
        string[] lines = File.ReadAllLines(f, Encoding.Latin1);
        Assert.DoesNotContain("", lines);
        Assert.Empty(lines.Where(line => line is not ("X1" or "Y1")).Take(3));
        Assert.Equal((Lines, others), (lines.Count(line => line == "X1"), lines.Count(line => line == "Y1")));

        Unit Printer()
        {
            var unit = new Unit(f, covered: false, line: true, sharing: FileSharing.AllOther);
            Ok(unit.Open(FileOpenMode.Extend));
            return unit;
        }
    });

    /// <summary>A file system without locks: the byte is refused, and where the directory refuses the lock file as well nothing keeps two writers apart. The WRITE is unsuccessful with the
    /// permanent error (§2023:9.1.13.6 GR1) and leaves nothing; it never writes unprotected and answers '00'. Where the entry mutex can be had it protects the record and the WRITE is
    /// successful.</summary>
    [Theory]
    [InlineData(85, true)]
    [InlineData(85, false)]
    [InlineData(2023, true)]
    [InlineData(2023, false)]
    public void A_record_is_not_written_where_nothing_keeps_two_writers_apart(int edition, bool mayMakeNames) => OnAFile("C1", f =>
    {
        if (!HostHasByteLocks) return;
        using var forced = HostRegionLocks.Forcing(new NoLockAtTheEnd());
        using var denied = mayMakeNames ? null : RecordsBesideTransactionsTests.ThatRefusesNewNames(Path.GetDirectoryName(f)!);
        var u = new Unit(f, covered: false, sharing: edition == 85 ? null : FileSharing.AllOther, edition: edition);
        Ok(u.Open(FileOpenMode.Extend));
        Assert.Equal(mayMakeNames ? "00" : "30", u.Write("X1"));
        u.Close();
        Assert.Equal(mayMakeNames ? "C1X1" : "C1", Content(f));
    });

    /// <summary>A host that locks whole files has no byte at the end of the file, so there the entry mutex alone keeps two writers, and a writer and a ROLLBACK, apart. Without it the WRITE is
    /// unsuccessful too: it does not answer '00' for a record that another run unit may write over or cut off.</summary>
    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public void A_record_is_not_written_without_the_mutex_on_a_host_that_locks_whole_files(bool mayMakeNames) => OnAFile("C1", f =>
    {
        if (OperatingSystem.IsWindows()) return;   // it has no other lock than the byte range
        using var forced = HostRegionLocks.Forcing(SidecarRegionLocks.Host);
        var u = new Unit(f, covered: false, edition: 85);
        Ok(u.Open(FileOpenMode.Extend));
        using var denied = mayMakeNames ? null : RecordsBesideTransactionsTests.ThatRefusesNewNames(Path.GetDirectoryName(f)!);
        Assert.Equal(mayMakeNames ? "00" : "30", u.Write("X1"));
        u.Close();
        Assert.Equal(mayMakeNames ? "C1X1" : "C1", Content(f));
    });

    private sealed class NoLockAtTheEnd : IRegionLockHost
    {
        public HoldCost HoldCost => HandleRegionLocks.Host.HoldCost;

        public RegionLocks Open(SafeFileHandle handle, string hostPath, bool writable) => new Refusing(HandleRegionLocks.Host.Open(handle, hostPath, writable));

        private sealed class Refusing(RegionLocks host) : RegionLocks(host.Writable)
        {
            internal override bool ExclusiveNeedsWritableHandle => host.ExclusiveNeedsWritableHandle;

            internal override RegionLockResult Hold(long offset, bool exclusive, bool wait) =>
                offset == HostRegionLocks.AppendByte ? RegionLockResult.Unavailable : host.Hold(offset, exclusive, wait);

            internal override RegionLockResult HeldByAnother(long offset) => host.HeldByAnother(offset);

            internal override void Release(long offset) => host.Release(offset);

            public override void Dispose() => host.Dispose();
        }
    }

    /// <summary>A transaction takes the end of the file while a writer without the mutex is in the middle of its write, of which the host shows a part. The end is where that write ends:
    /// the ROLLBACK leaves the record whole.</summary>
    [Fact]
    public void A_transaction_does_not_take_the_end_of_the_file_inside_a_record() => OnAFile("C1", f =>
    {
        if (!HostHasByteLocks) return;
        var t = new Unit(f, covered: true, sharing: FileSharing.AllOther);
        Ok(t.Open(FileOpenMode.Extend));
        OkCommit(t);
        using var file = new FileStream(f, FileMode.Open, FileAccess.ReadWrite, FileShare.ReadWrite | FileShare.Delete, bufferSize: 0);
        using RegionLocks writer = HostRegionLocks.OpenTheEnd(file, writable: true)!;
        Assert.Equal(RegionLockResult.Ok, writer.Hold(HostRegionLocks.AppendByte, exclusive: true, wait: false));
        file.Seek(0, SeekOrigin.End);
        file.WriteByte((byte)'Y');
        bool whole = false;
        SidecarLockFiles.PauseObserver.Value = _ =>
        {
            if (whole) return;
            whole = true;
            file.WriteByte((byte)'1');
            writer.Release(HostRegionLocks.AppendByte);
        };
        Ok(t.Write("T1"));
        Assert.True(whole);
        OkRollback(t);
        Assert.Equal("C1Y1", Content(f));
    });

    // ── Another program's lock on the whole file ────────────────────────────────────────────────────────────────────

    /// <summary>Another program's lock from the first byte to the end of all offsets, as <c>lockf</c> and a backup take it; the bytes of the runtime's own map lie in it. It
    /// stands until it is disposed. Beside records that wait in the areas of a connector the host refuses it (<see cref="Another_program_cannot_lock_a_file_with_unsent_records"/>), so
    /// there it ends before the bytes of the claims (<see cref="EndClaim"/>).</summary>
    private sealed class AnotherProgramsLock : IDisposable
    {
        private readonly FileStream _file;

        internal AnotherProgramsLock(string path, bool exclusive, bool besideUnsent = false)
        {
            _file = new FileStream(path, FileMode.Open, FileAccess.ReadWrite, FileShare.ReadWrite | FileShare.Delete);
            Assert.Equal(RegionLockResult.Ok, Ask(_file, exclusive, besideUnsent ? HostRegionLocks.EndClaimsStart : null));
        }

        /// <summary>Ask the host for the lock through <paramref name="file"/>, on the first <paramref name="length"/> bytes or on all (null).</summary>
        internal static RegionLockResult Ask(FileStream file, bool exclusive, long? length) => OperatingSystem.IsWindows()
            ? WindowsByteRangeLocks.Lock(file.SafeFileHandle, 0, length ?? long.MaxValue, exclusive, wait: false)
            : OfdRegionLocks.Hold(file.SafeFileHandle, 0, exclusive, wait: false, length: length ?? 0);

        public void Dispose()
        {
            if (_file.SafeFileHandle.IsClosed) return;
            if (OperatingSystem.IsWindows()) WindowsByteRangeLocks.Unlock(_file.SafeFileHandle, 0, long.MaxValue);
            _file.Dispose();
        }
    }

    /// <summary>Windows keeps every other program from the bytes a lock covers, so the host refuses the write itself; Unix leaves the lock to those who ask for it.</summary>
    private static string TheHostsAnswer => OperatingSystem.IsWindows() ? "30" : "00";

    /// <summary>A program that locks the file keeps no statement waiting: the entry mutex keeps two writers apart as well. The record is in the file, or the statement says that it is
    /// not (§2023:9.1.13.6 GR1).</summary>
    [Theory]
    [InlineData(85, false, false)]
    [InlineData(85, false, true)]
    [InlineData(85, true, false)]
    [InlineData(85, true, true)]
    [InlineData(2023, false, false)]
    [InlineData(2023, true, false)]
    public void Another_programs_lock_on_the_whole_file_keeps_no_statement_waiting(int edition, bool beforeTheOpen, bool exclusive) => OnAFile("C1", f =>
    {
        // The file lock of a 2023 connector is a lock as well: Windows refuses the other program's after the OPEN, and Unix the OPEN after the other program's.
        if (!HostHasByteLocks || edition == 2023 && beforeTheOpen != OperatingSystem.IsWindows()) return;
        var u = new Unit(f, covered: false, sharing: edition == 85 ? null : FileSharing.AllOther, edition: edition);
        if (!beforeTheOpen) Ok(u.Open(FileOpenMode.Extend));
        using (new AnotherProgramsLock(f, exclusive))
        {
            if (beforeTheOpen) Ok(u.Open(FileOpenMode.Extend));
            string written = u.Write("X1"), closed = u.Close();
            Assert.Equal(TheHostsAnswer, written == "00" ? closed : written);
        }
        Assert.Equal(OperatingSystem.IsWindows() ? "C1" : "C1X1", Content(f));
    });

    /// <summary>Another program's lock covers the claim of a transaction on the end of the file too (<see cref="EndClaim"/>), and a connector with another name of the file sees nothing else of
    /// it: a transaction that began without the claim would take that connector's records with its ROLLBACK (§2023:14.9.51.4 GR12, §2023:14.9.36.4 GR3). So its first WRITE is a conflict
    /// (§2023:9.1.13.8 GR1) until the lock is gone.</summary>
    [Fact]
    public void A_transaction_does_not_begin_beside_another_programs_lock() => OnAFile("C1", f =>
    {
        if (!HostHasByteLocks) return;
        string other = Path.Combine(Directory.CreateDirectory(Path.Combine(Path.GetDirectoryName(f)!, "other")).FullName, "g.dat");
        HardLink.Create(other, f);
        var t = new Unit(f, covered: true, sharing: FileSharing.AllOther);
        var u = new Unit(other, covered: false, sharing: FileSharing.AllOther);
        bool beforeTheOpen = OperatingSystem.IsWindows();   // see Another_programs_lock_on_the_whole_file_keeps_no_statement_waiting
        if (!beforeTheOpen) Open();
        using (new AnotherProgramsLock(f, exclusive: false))
        {
            if (beforeTheOpen) Open();
            Assert.Equal("51", t.Write("T1"));
            Assert.Equal("51", t.Write("T1", FileRetryKind.Times, 2));
        }
        Ok(u.Write("X1"));
        Ok(t.Write("T2"));
        Assert.Equal("51", u.Write("X2"));
        OkRollback(t);
        Assert.Equal("C1X1", Content(f));

        void Open()
        {
            Ok(t.Open(FileOpenMode.Extend));
            OkCommit(t);
            Ok(u.Open(FileOpenMode.Extend));
        }
    });

    /// <summary>An OPEN OUTPUT takes the whole file for its transaction. Beside another program's lock it is unsuccessful, and the file is not affected (§2023:14.9.27.4 GR25).</summary>
    [Fact]
    public void A_transaction_does_not_replace_a_file_that_another_program_has_locked() => OnAFile("C1", f =>
    {
        if (!HostHasByteLocks) return;
        var t = new Unit(f, covered: true, sharing: FileSharing.AllOther);
        using (new AnotherProgramsLock(f, exclusive: false)) Assert.Contains(t.Open(FileOpenMode.Output), (string[])["30", "61"]);
        Assert.Equal("C1", Content(f));
        Ok(t.Open(FileOpenMode.Output));
        Ok(t.Write("T1"));
        OkRollback(t);
        Assert.Equal("C1", Content(f));
    });

    /// <summary>With no entry mutex either, nothing keeps two writers apart: the record of the WRITE in progress is not written and its statement is unsuccessful. After the lock
    /// is gone and the file has been opened again a WRITE is successful.</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2023)]
    public void A_record_is_not_written_beside_another_programs_lock_with_no_mutex(int edition) => OnAFile("C1", f =>
    {
        if (!HostHasByteLocks) return;
        using var denied = RecordsBesideTransactionsTests.ThatRefusesNewNames(Path.GetDirectoryName(f)!);
        var u = new Unit(f, covered: false, sharing: edition == 85 ? null : FileSharing.AllOther, edition: edition);
        bool beforeTheOpen = OperatingSystem.IsWindows();   // see the test above
        if (!beforeTheOpen) Ok(u.Open(FileOpenMode.Extend));
        using (new AnotherProgramsLock(f, exclusive: false))
        {
            if (beforeTheOpen) Ok(u.Open(FileOpenMode.Extend));
            Assert.Equal("30", u.Write("X1"));
            u.Close();
        }
        Assert.Equal("C1", Content(f));
        Ok(u.Open(FileOpenMode.Extend));
        Ok(u.Write("X2"));
        Ok(u.Close());
        Assert.Equal("C1X2", Content(f));
    });

    /// <summary>A backup's or a scanner's lock usually goes away. The WRITE asks again for a bounded time, and is successful when the lock goes within it: its record is there
    /// once.</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2023)]
    public void A_record_is_written_when_another_programs_lock_goes_in_time(int edition) => OnAFile("C1", f =>
    {
        if (!HostHasByteLocks) return;
        using var denied = RecordsBesideTransactionsTests.ThatRefusesNewNames(Path.GetDirectoryName(f)!);
        var u = new Unit(f, covered: false, sharing: edition == 85 ? null : FileSharing.AllOther, edition: edition);
        bool beforeTheOpen = OperatingSystem.IsWindows();
        if (!beforeTheOpen) Ok(u.Open(FileOpenMode.Extend));
        using var locked = new AnotherProgramsLock(f, exclusive: false);
        if (beforeTheOpen) Ok(u.Open(FileOpenMode.Extend));
        int longest = 0;
        SidecarLockFiles.PauseObserver.Value = retry =>
        {
            longest = Math.Max(longest, retry);
            if (retry == SidecarLockFiles.PublishAttempts - 1) locked.Dispose();   // the last pause of the bounded time
        };
        Ok(u.Write("X1"));
        Assert.Equal(SidecarLockFiles.PublishAttempts - 1, longest);
        Ok(u.Close());
        Assert.Equal("C1X1", Content(f));
    });

    /// <summary>Records whose WRITE was successful wait in the areas and are not in the file. A backup that would lock the whole file, and miss them, is told that the file is in use until
    /// they are sent.</summary>
    [Fact]
    public void Another_program_cannot_lock_a_file_with_unsent_records() => OnAFile("C1", f =>
    {
        if (!HostHasByteLocks) return;
        var u = new Unit(f, covered: false, edition: 85);
        Ok(u.Open(FileOpenMode.Extend));
        Ok(u.Write("X1"));
        using var file = new FileStream(f, FileMode.Open, FileAccess.ReadWrite, FileShare.ReadWrite | FileShare.Delete);
        Assert.Equal(RegionLockResult.Held, AnotherProgramsLock.Ask(file, exclusive: true, length: null));
        u.Reg.ReleaseWaitingRecords();
        Assert.Equal("C1X1", Content(f));
        Assert.Equal(RegionLockResult.Ok, AnotherProgramsLock.Ask(file, exclusive: true, length: null));
    });

    /// <summary>The CLOSE of a COBOL-85 program sends the records of successful WRITEs. It asks again as long, where the host refuses the write itself, and answers '00' when the other
    /// program's lock goes within that time: its records are in the file, each once.</summary>
    [Fact]
    public void A_close_is_successful_when_another_programs_lock_goes_in_time() => OnAFile("C1", f =>
    {
        if (!HostHasByteLocks) return;
        var u = new Unit(f, covered: false, edition: 85);
        Ok(u.Open(FileOpenMode.Extend));
        Ok(u.Write("X1"));
        using var locked = new AnotherProgramsLock(f, exclusive: true, besideUnsent: true);
        SidecarLockFiles.PauseObserver.Value = retry => { if (retry == SidecarLockFiles.PublishAttempts - 1) locked.Dispose(); };
        Ok(u.Close());
        Assert.Equal("C1X1", Content(f));
    });

    /// <summary>A backup locks the data file and the lock file of the mutex. The records whose WRITE was successful wait in the areas; the CLOSE, or the WRITE that fills the areas, sends
    /// them after a bounded time, with its own: kept back they would be lost for certain. Where the host refuses the write itself the statement says so.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void Records_whose_write_was_successful_are_sent_whatever_another_program_has_locked(bool byAWrite) => OnAFile("C1", f =>
    {
        if (!HostHasByteLocks) return;
        var u = new Unit(f, covered: false, edition: 85);
        Ok(u.Open(FileOpenMode.Extend));
        Ok(u.Write("X1"));
        Assert.Equal("C1", Content(f));
        using (new AnotherProgramsLock(f, exclusive: false, besideUnsent: true))
        using (new AnotherProgramsLock(LockFileOf(f), exclusive: false))
        {
            if (byAWrite)
            {
                string status = "00";
                int more = 0;
                for (; status == "00" && new FileInfo(f).Length == 2; more++) status = u.Write("X2");
                Assert.Equal(TheHostsAnswer, status);
                if (OperatingSystem.IsWindows()) return;
                Assert.Equal("C1X1" + string.Concat(Enumerable.Repeat("X2", more)), Content(f));
            }
            Assert.Equal(byAWrite ? "00" : TheHostsAnswer, u.Close());
        }
        if (!byAWrite) Assert.Equal(OperatingSystem.IsWindows() ? "C1" : "C1X1", Content(f));
    });

    private static string LockFileOf(string f) => Path.Combine(SidecarLockFiles.LockDirectoryOf(f), EntryMutex.FenceName, EntryMutex.FileName);

    /// <summary>The end of the process sends what waits in the areas in a bounded time: beside another program's lock, and beside a connector that has been stopped in the middle of
    /// its write.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void The_end_of_the_process_waits_for_nobody_without_a_bound(bool stoppedWriter) => OnAFile("C1", f =>
    {
        if (!HostHasByteLocks) return;
        var u = new Unit(f, covered: false, edition: 85);
        Ok(u.Open(FileOpenMode.Extend));
        Ok(u.Write("X1"));
        using var file = new FileStream(f, FileMode.Open, FileAccess.ReadWrite, FileShare.ReadWrite | FileShare.Delete);
        using RegionLocks? writer = stoppedWriter ? HostRegionLocks.OpenTheEnd(file, writable: true) : null;
        if (writer is not null) Assert.Equal(RegionLockResult.Ok, writer.Hold(HostRegionLocks.AppendByte, exclusive: true, wait: false));
        using (stoppedWriter ? null : new AnotherProgramsLock(f, exclusive: false, besideUnsent: true)) RecordWriter.ReleaseAll(f);
        Assert.Equal(stoppedWriter || !OperatingSystem.IsWindows() ? "C1X1" : "C1", Content(f));
        writer?.Dispose();
        Ok(u.Close());
        Assert.Equal("C1X1", Content(f));
    });

    /// <summary>A process that has been told to end executes statements until it does, and nobody sends what they leave in the areas: from then on each WRITE sends its own record. A record
    /// whose WRITE answered '00' is in the file (§2023:14.9.51.4 GR12), shared or not, and so is one of a file that is written by ADVANCING lines.</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2023)]
    public void A_record_that_is_written_while_the_process_ends_waits_for_nobody(int edition) => OnAFile("C1", f =>
    {
        var u = new Unit(f, covered: false, edition: edition);
        Ok(u.Open(FileOpenMode.Extend));
        Ok(u.Write("X1"));
        Assert.Equal(2, new FileInfo(f).Length);
        RecordWriter.ReleaseAll(f);
        Assert.Equal(4, new FileInfo(f).Length);
        for (int i = 2; i <= 4; i++)
        {
            Ok(u.Write($"X{i}"));
            Assert.Equal(2 + 2 * i, new FileInfo(f).Length);
        }
        Ok(u.Close());
        Assert.Equal("C1X1X2X3X4", Content(f));
    });

    /// <summary>An OPEN looks at the length of the file between two writes. Another program's lock is no write in progress: a file that ends inside a record is reported as it is
    /// (§2023:9.1.13.6 GR7).</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2023)]
    public void An_open_does_not_wait_for_another_programs_lock(int edition) => OnAFile("C1C", f =>
    {
        if (!HostHasByteLocks) return;
        using var locked = new AnotherProgramsLock(f, exclusive: true);
        Assert.Equal("39", new Unit(f, covered: false, sharing: edition == 85 ? null : FileSharing.AllOther, edition: edition).Open(FileOpenMode.Extend));
    });

    /// <summary>Another program's lock on the mutex's lock file is not the byte of a connector with unsent records: no '51' is answered for it. The transaction does not begin, because the
    /// mutex cannot be had, and the WRITE is unsuccessful with the permanent error.</summary>
    [Fact]
    public void Another_programs_lock_on_the_lock_file_is_no_unsent_record() => OnAFile("C1", f =>
    {
        if (!HostHasByteLocks) return;
        var t = new Unit(f, covered: true, sharing: FileSharing.AllOther);
        Ok(t.Open(FileOpenMode.Extend));
        OkCommit(t);
        var other = new Unit(f, covered: false, edition: 85);
        Ok(other.Open(FileOpenMode.Extend));
        Ok(other.Write("X1"));   // the lock file is there, and stays while this connector is open
        other.Reg.ReleaseWaitingRecords();
        using (new AnotherProgramsLock(LockFileOf(f), exclusive: false)) Assert.Equal("30", t.Write("T1"));
        t.Close();
        Ok(other.Close());
        Assert.Equal("C1X1", Content(f));
    });

    /// <summary>A device has no end that two writers could both find: it takes no lock and refuses no record.</summary>
    [Fact]
    public void A_device_needs_no_lock()
    {
        var u = new Unit(OperatingSystem.IsWindows() ? "NUL" : "/dev/null", covered: false, edition: 85);
        Ok(u.Open(FileOpenMode.Output));
        Ok(u.Write("X1"));
        Ok(u.Close());
    }

    /// <summary>A fence that was retired as another endpoint made the lock file in it, and that its remover no longer found: the last CLOSE takes it away with what is in it. Nothing stays
    /// beside the file, under the directory's own name or a retired one.</summary>
    [Fact]
    public void The_last_close_leaves_no_retired_directory() => OnAFile("C1", f =>
    {
        string retired = Path.Combine(SidecarLockFiles.LockDirectoryOf(f), $".wolk-gone-{Guid.NewGuid():N}");
        Directory.CreateDirectory(retired);
        File.WriteAllBytes(Path.Combine(retired, EntryMutex.FileName), []);
        var u = new Unit(f, covered: false, edition: 85);
        Ok(u.Open(FileOpenMode.Extend));
        Ok(u.Write("X1"));
        Ok(u.Close());
        Assert.Equal([f], Directory.GetFileSystemEntries(Path.GetDirectoryName(f)!));
    });

    /// <summary>What a process leaves that is killed as it publishes a lock file goes with the last CLOSE, and so does the lock directory. One that another process is publishing stays.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void The_last_close_takes_away_what_a_killed_process_left(bool livePublisher) => OnAFile("C1", f =>
    {
        string directory = SidecarLockFiles.LockDirectoryOf(f), pending = Path.Combine(directory, $"pending-{Guid.NewGuid():N}");
        Directory.CreateDirectory(directory);
        var publisher = livePublisher ? HostFile.OpenLockHolder(pending) : null;
        if (!livePublisher) File.WriteAllBytes(pending, []);
        AddOne("X1");
        Assert.Equal(livePublisher, File.Exists(pending));
        Assert.Equal(livePublisher, Directory.Exists(directory));
        if (publisher is null) return;
        publisher.Dispose();
        AddOne("X2");
        Assert.False(Directory.Exists(directory));

        void AddOne(string record)
        {
            var u = new Unit(f, covered: false, edition: 85);
            Ok(u.Open(FileOpenMode.Extend));
            Ok(u.Write(record));
            Ok(u.Close());
        }
    });
}
