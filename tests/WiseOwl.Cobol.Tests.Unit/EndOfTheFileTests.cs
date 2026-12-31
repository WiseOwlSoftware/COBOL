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
/// Connectors that share a file add their records at its end, wherever another has put it meanwhile: under <see cref="HostRegionLocks.AppendByte"/>, and by the host's own append where
/// it has one (<see cref="SharedAppendStream"/>). What depends on where the end is is one step with the write: a record's place, and the end of a line that the file ended in. §2023:14.9.51.4 GR19: the added records <i>"follow the records present in the physical file when it was opened"</i>; GR12: a successful WRITE
/// <i>"releases a logical record to the operating environment"</i>.
/// </summary>
public sealed class EndOfTheFileTests : SequentialCommitControlHarness
{
    private static bool HostHasByteLocks => OperatingSystem.IsWindows() || OfdRegionLocks.Available;   // else the host's own append alone keeps the writers apart (DOC-A.1-75)

    private static void OnAFile(string content, Action<string> body)
    {
        string dir = ScratchDirectory.Create("end-of-file-");
        try
        {
            string f = Path.Combine(dir, "f.dat");
            File.WriteAllText(f, content, Encoding.Latin1);
            SidecarLockFiles.PauseObserver.Value = _ => Thread.Yield();
            body(f);
            Assert.DoesNotContain(Directory.GetFileSystemEntries(dir), name => Path.GetFileName(name).StartsWith(".wolk", StringComparison.Ordinal));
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

    /// <summary>A transaction adds records and is rolled back again and again beside another writer. Its records are in no place of the file before the COMMIT, so
    /// what the other writes stands whole and nothing is between.</summary>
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

    /// <summary>The file ends in a line with no line end. Two programs each add a record at once: the line is ended by one of them (§2023:9.1.7.2: the characters
    /// after the last delimiter are a record), so there is no empty record between.</summary>
    [Fact]
    public void Two_connectors_end_the_line_the_file_ends_in_once() => OnAFile("", f =>
    {
        if (!HostHasByteLocks) return;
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

    /// <summary>The CLOSE of a print file ends the line that is open, and a WRITE of another program ends it for its own record. They never
    /// both do: no line of the file is empty.</summary>
    [Fact]
    public void A_line_that_is_open_is_ended_by_the_close_or_by_the_next_record() => OnAFile("", f =>
    {
        if (!HostHasByteLocks) return;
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

    /// <summary>A record that follows another connector's open line stands on a line of its own (§2023:9.1.7.2), and an advance that would end a line which has been ended already adds
    /// none.</summary>
    [Fact]
    public void A_record_that_follows_another_connectors_open_line_is_a_record_of_its_own() => OnAFile("", f =>
    {
        Unit u = Printer(f, 2023), v = Printer(f, 2023);
        WriteAfter(u, "X1");
        Ok(v.Write("V1"));
        Assert.Equal("/X1/V1/", Content(f));
        WriteAfter(u, "X2");
        WriteAfter(v, "V2");
        Assert.Equal("/X1/V1/X2/V2", Content(f));
        WriteAfter(u, "X3", lines: 2);
        Assert.Equal("/X1/V1/X2/V2//X3", Content(f));   // an advance of two lines from the open line: one empty line
        Ok(v.Write(""));
        Assert.Equal("/X1/V1/X2/V2//X3//", Content(f));   // an empty record
        WriteAfter(u, "X4");
        WriteAfter(v, "V3");
        Ok(v.Close());
        Ok(u.Close());
        Assert.Equal("/X1/V1/X2/V2//X3//X4/V3/", Content(f));   // each open line is ended once
    });

    /// <summary>The records of a COBOL-85 program wait in its areas while another connector leaves a line open at the end of the file. They go out as records of their own.</summary>
    [Fact]
    public void Waiting_records_do_not_join_a_line_that_was_left_open_meanwhile() => OnAFile("", f =>
    {
        const string expected = "/X1/V1/V2/";
        Unit u = Printer(f, 2023), v = Printer(f, 85);
        Ok(v.Write("V1"));
        WriteAfter(u, "X1");
        Ok(v.Write("V2"));
        v.Reg.ReleaseWaitingRecords();
        Assert.Equal(expected, Content(f));
        Ok(u.Close());
        Assert.Equal(expected, Content(f));
        Ok(v.Close());
        Assert.Equal(expected, Content(f));
    });

    private static void WriteAfter(Unit u, string record, int lines = 1)
    {
        u.Reg.WriteAdvancing(Unit.N, record, lines, before: false, page: null);
        Ok(u.Reg.Status(Unit.N));
    }

    private static Unit Printer(string f, int edition)
    {
        var unit = new Unit(f, covered: false, line: true, sharing: edition == 85 ? null : FileSharing.AllOther, edition: edition);
        Ok(unit.Open(FileOpenMode.Extend));
        return unit;
    }

    /// <summary>A file system that gives no byte lock. Where the host appends by itself every record of both programs is in the file, each once and whole. Where it does not (Windows)
    /// nothing keeps two writers apart: the WRITE is unsuccessful with the permanent error (§2023:9.1.13.6 GR1) and leaves nothing; it never writes unprotected and answers '00'.</summary>
    [Theory]
    [InlineData(85, false)]
    [InlineData(2023, false)]
    [InlineData(85, true)]
    [InlineData(2023, true)]
    public void With_no_byte_lock_two_writers_lose_nothing_or_are_told(int edition, bool locksWholeFiles) => OnAFile("C1", f =>
    {
        if (OperatingSystem.IsWindows() && locksWholeFiles) return;   // it has no other lock than the byte range
        var host = locksWholeFiles ? SidecarRegionLocks.Host : new NoLockAtTheEnd();
        const int Each = 3000;
        Together(() => Add('X'), () => Add('Y'));
        if (OperatingSystem.IsWindows())
        {
            Assert.Equal("C1", Content(f));
            return;
        }
        string content = Content(f);
        Assert.Equal(2 + 2 * 2 * Each, content.Length);
        string[] records = [.. content.Chunk(2).Select(c => new string(c))];
        foreach (char who in "XY") Assert.Equal(Enumerable.Range(0, Each).Select(i => $"{who}{(char)('0' + i % 10)}"), records.Where(r => r[0] == who));

        void Add(char who)
        {
            using var forced = HostRegionLocks.Forcing(host);
            var u = Plain(f, edition);
            if (OperatingSystem.IsWindows())
            {
                string status = u.Write("X1");
                Assert.Contains("30", (string[])[status, u.Close()]);
                return;
            }
            for (int i = 0; i < Each; i++) Ok(u.Write($"{who}{(char)('0' + i % 10)}"));
            Ok(u.Close());
        }
    });

    /// <summary>Two programs that know the file by different names add to it at once, with the locks of this host: no record is written over another, none is lost.</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2023)]
    public void Two_writers_by_two_names_lose_nothing(int edition) => OnAFile("C1", f =>
    {
        string other = Path.Combine(Directory.CreateDirectory(Path.Combine(Path.GetDirectoryName(f)!, "other")).FullName, "g.dat");
        HardLink.Create(other, f);
        const int Each = 3000;
        Together(() => Add(f, 'X'), () => Add(other, 'Y'));
        string[] records = [.. Content(f).Chunk(2).Select(c => new string(c))];
        Assert.Equal(1 + 2 * Each, records.Length);
        foreach (char who in "XY") Assert.Equal(Enumerable.Range(0, Each).Select(i => $"{who}{(char)('0' + i % 10)}"), records.Where(r => r[0] == who));

        void Add(string name, char who)
        {
            var u = Plain(name, edition);
            for (int i = 0; i < Each; i++) Ok(u.Write($"{who}{(char)('0' + i % 10)}"));
            Ok(u.Close());
        }
    });

    /// <summary>A connector outside commit control, open EXTEND beside others: every file of COBOL-85, SHARING WITH ALL OTHER later.</summary>
    private static Unit Plain(string f, int edition, IHostMedium? medium = null)
    {
        var u = new Unit(f, covered: false, medium, sharing: edition == 85 ? null : FileSharing.AllOther, edition: edition);
        Ok(u.Open(FileOpenMode.Extend));
        return u;
    }

    /// <summary>What the host took of a write it refused is cut off again: the WRITE was unsuccessful, and no reader finds a part of its record. Where the end is not held another
    /// program may have written behind the part; its record stays.</summary>
    [Theory]
    [InlineData(true, false)]
    [InlineData(false, false)]
    [InlineData(false, true)]
    public void What_the_host_took_of_a_refused_write_is_cut_off(bool isHeld, bool anotherWrites) => OnAFile("C1", f =>
    {
        if (isHeld ? !HostHasByteLocks : OperatingSystem.IsWindows()) return;
        using var forced = isHeld ? null : HostRegionLocks.Forcing(SidecarRegionLocks.Host);
        using (var stream = new SharedAppendStream(new HalfWritten(f, () => { if (anotherWrites) File.AppendAllText(f, "Y1Y2Y3Y4", Encoding.Latin1); })))
            Assert.Throws<IOException>(() => stream.Write("X1X2"u8));
        Assert.Equal(anotherWrites ? "C1X1Y1Y2Y3Y4" : "C1", Content(f));
    });

    private sealed class HalfWritten(string f, Action then) : FileStream(f, FileMode.Open, FileAccess.ReadWrite, FileShare.ReadWrite | FileShare.Delete, bufferSize: 1)
    {
        public override void Write(byte[] buffer, int offset, int count)
        {
            base.Write(buffer, offset, count / 2);
            Flush();
            then();
            throw new IOException("the disk is full");
        }
    }

    // ── What a program outside any transaction leaves and costs ─────────────────────────────────────────────────────

    /// <summary>A program that uses no transaction makes nothing beside its data, not while the file is open and not afterwards, though others may write to it.</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2023)]
    public void Nothing_is_made_beside_the_data(int edition) => OnAFile("", f =>
    {
        using var denied = RecordsBesideTransactionsTests.ThatRefusesNewNames(Path.GetDirectoryName(f)!);   // nor is it needed
        var u = Plain(f, edition);
        Ok(u.Write("X1"));
        Only();
        Ok(u.Close());
        Ok(u.Open(FileOpenMode.IO));
        Ok(u.Read(out _));
        Ok(u.Rewrite("X2"));
        Only();
        Ok(u.Close());
        Only();
        Assert.Equal("X2", Content(f));

        void Only() => Assert.Equal([f], Directory.GetFileSystemEntries(Path.GetDirectoryName(f)!));
    });

    /// <summary>The WRITEs of COBOL-85 make no operation of the host but the writes of full areas, and the CLOSE one for what is left; from 2002 a WRITE that other run units may read beside
    /// is one write (§2023:14.9.51.4 GR12).</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2023)]
    public void A_write_makes_no_operation_but_its_own(int edition) => OnAFile("", f =>
    {
        const int Records = 100_000;
        int auxiliary = 0;
        var medium = new FaultHostMedium { OnAuxiliary = () => auxiliary++ };
        var u = Plain(f, edition, medium);
        int before = medium.Log.Count;
        auxiliary = 0;
        for (int i = 0; i < Records; i++) Ok(u.Write("X1"));
        string[] log = [.. medium.Log.Skip(before)];
        Assert.All(log, operation => Assert.Equal("write f.dat", operation));
        if (edition == 85) Assert.InRange(log.Length, 1, Records * 2 / 4096 + 1); else Assert.Equal(Records, log.Length);
        Assert.Equal(0, auxiliary);
        Ok(u.Close());
        Assert.InRange(medium.Log.Count - before - log.Length, 0, 1);
        Assert.Equal(2 * Records, new FileInfo(f).Length);
    });

    /// <summary>The host refuses a write. The statement that made it says so (§2023:9.1.13.6 GR1), whether it is the WRITE that filled the areas or the CLOSE; records reported as
    /// written stay in the areas until they are sent.</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2023)]
    public void Records_reported_as_written_are_in_the_file_or_a_later_statement_says_not(int edition) => OnAFile("", f =>
    {
        for (int target = 1; ; target++)
        {
            File.WriteAllText(f, "");
            var medium = new FaultHostMedium(FaultHostMedium.Fault.Refuse, target);
            var u = new Unit(f, covered: false, medium, sharing: edition == 85 ? null : FileSharing.AllOther, edition: edition);
            u.Reg.OpenStatic(Unit.N, FileOpenMode.Extend);
            if (u.Reg.Status(Unit.N) != "00")
            {
                Assert.True(medium.Fired);
                continue;
            }
            int written = 0, told = 0;
            for (int i = 0; i < (edition == 85 ? 40_000 : 5); i++)
                if (u.Write("X1") == "00") written++; else told++;
            if (u.Close() != "00") told++;
            string content = Content(f);
            Assert.Equal(content.Length / 2, content.Split("X1").Length - 1);
            if (medium.Fired) Assert.NotEqual(0, told); else Assert.Equal(0, told);
            Assert.True(content.Length / 2 == written || told > 0, $"{written} records reported as written, {content.Length / 2} in the file, nobody told");
            if (!medium.Fired) return;
        }
    });

    /// <summary>A program that waits, or opens another file, has sent its records first (docs/conformance DOC-A.1-164), and so has one whose DELETE FILE may wait.</summary>
    [Fact]
    public void A_wait_point_sends_what_the_areas_hold() => OnAFile("C1", f =>
    {
        string g = Path.Combine(Path.GetDirectoryName(f)!, "g.dat");
        File.WriteAllText(g, "D1", Encoding.Latin1);
        var u = Plain(f, 85);
        u.Reg.Registration.Register("G", g, recordWidth: 2, lineSequential: false, optional: false, varyMin: -1, varyMax: -1);
        Ok(u.Write("X1"));
        Assert.Equal("C1", Content(f));
        u.Reg.ReleaseWaitingRecords();
        Assert.Equal("C1X1", Content(f));
        Ok(u.Write("X2"));
        u.Reg.OpenStatic("G", FileOpenMode.Input);
        Assert.Equal("C1X1X2", Content(f));
        Ok(u.Write("X3"));
        u.Reg.Close("G");
        Ok(u.Reg.DeleteFile("G"));
        Assert.Equal("C1X1X2X3", Content(f));
        Ok(u.Close());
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

    /// <summary>A transaction puts its records at the end of the file while another writer is in the middle of its write, of which the host shows a part. The end is where that write ends:
    /// both records are whole.</summary>
    [Fact]
    public void A_commit_does_not_take_the_end_of_the_file_inside_a_record() => OnAFile("C1", f =>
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
        OkCommit(t);
        Assert.True(whole);
        Assert.Equal("C1Y1T1", Content(f));
        Ok(t.Close());
        OkCommit(t);
    });

    // ── Another program's lock on the whole file ────────────────────────────────────────────────────────────────────

    /// <summary>Another program's lock from the first byte to the end of all offsets, as <c>lockf</c> and a backup take it; the bytes of the runtime's own map lie in it. It
    /// stands until it is disposed.</summary>
    private sealed class AnotherProgramsLock : IDisposable
    {
        private readonly FileStream _file;

        internal AnotherProgramsLock(string path, bool exclusive)
        {
            _file = new FileStream(path, FileMode.Open, FileAccess.ReadWrite, FileShare.ReadWrite | FileShare.Delete);
            Assert.Equal(RegionLockResult.Ok, OperatingSystem.IsWindows()
                ? WindowsByteRangeLocks.Lock(_file.SafeFileHandle, 0, long.MaxValue, exclusive, wait: false)
                : OfdRegionLocks.Hold(_file.SafeFileHandle, 0, exclusive, wait: false, length: 0));
        }

        public void Dispose()
        {
            if (_file.SafeFileHandle.IsClosed) return;
            if (OperatingSystem.IsWindows()) WindowsByteRangeLocks.Unlock(_file.SafeFileHandle, 0, long.MaxValue);
            _file.Dispose();
        }
    }

    /// <summary>Windows keeps every other program from the bytes a lock covers, so the host refuses the write itself; Unix leaves the lock to those who ask for it.</summary>
    private static string TheHostsAnswer => OperatingSystem.IsWindows() ? "30" : "00";

    /// <summary>Another program's lock on the whole file covers the byte of the end too. Where the host appends by itself the record is in the file all the same; Windows refuses the write
    /// itself, after a bounded time, and a statement says that the record is not in the file (§2023:9.1.13.6 GR1).</summary>
    [Theory]
    [InlineData(85, false, false)]
    [InlineData(85, false, true)]
    [InlineData(85, true, false)]
    [InlineData(85, true, true)]
    [InlineData(2023, false, false)]
    [InlineData(2023, true, false)]
    public void Another_programs_lock_on_the_whole_file_loses_no_record_in_silence(int edition, bool beforeTheOpen, bool exclusive) => OnAFile("C1", f =>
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
        Ok(u.Open(FileOpenMode.Extend));
        Ok(u.Write("X2"));
        Ok(u.Close());
        Assert.EndsWith("X2", Content(f));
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

    /// <summary>A backup's or a scanner's lock usually goes away. Where the host does not append by itself the WRITE, or the CLOSE that sends what is in the areas, asks again for a bounded
    /// time, and is successful when the lock goes within it: the record is there once.</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2023)]
    public void A_record_is_written_when_another_programs_lock_goes_in_time(int edition) => OnAFile("C1", f =>
    {
        if (!OperatingSystem.IsWindows()) return;
        var u = new Unit(f, covered: false, sharing: edition == 85 ? null : FileSharing.AllOther, edition: edition);
        using var locked = new AnotherProgramsLock(f, exclusive: edition == 85);   // an exclusive one refuses the OPEN of the other
        Ok(u.Open(FileOpenMode.Extend));
        int longest = 0;
        SidecarLockFiles.PauseObserver.Value = retry =>
        {
            longest = Math.Max(longest, retry);
            if (retry == SidecarLockFiles.PublishAttempts - 1) locked.Dispose();   // the last pause of the bounded time
        };
        Ok(u.Write("X1"));
        Ok(u.Close());
        Assert.Equal(SidecarLockFiles.PublishAttempts - 1, longest);
        Assert.Equal("C1X1", Content(f));
    });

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
        using (stoppedWriter ? null : new AnotherProgramsLock(f, exclusive: true)) RecordWriter.ReleaseAll(f);
        Assert.Equal(stoppedWriter || !OperatingSystem.IsWindows() ? "C1X1" : "C1", Content(f));
        writer?.Dispose();
        Ok(u.Close());
        Assert.Equal("C1X1", Content(f));
    });

    /// <summary>A process that has been told to end executes statements until it does, and nobody sends what they leave in the areas: from then on each WRITE sends its own record. A record
    /// whose WRITE answered '00' is in the file (§2023:14.9.51.4 GR12).</summary>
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

    /// <summary>A device has no end that two writers could both find: it takes no lock and refuses no record.</summary>
    [Fact]
    public void A_device_needs_no_lock()
    {
        var u = new Unit(OperatingSystem.IsWindows() ? "NUL" : "/dev/null", covered: false, edition: 85);
        Ok(u.Open(FileOpenMode.Output));
        Ok(u.Write("X1"));
        Ok(u.Close());
    }
}
