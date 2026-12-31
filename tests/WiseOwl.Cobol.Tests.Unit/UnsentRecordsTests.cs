// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// Records of successful WRITEs that wait in a connector's input-output areas, and the line a print file has open, beside a transaction on the same file: no transaction
/// takes the end of the file over them, so none that is rolled back takes them with it (docs/rearchitecture/DESIGN-runtime-library.md 2.2.2.3).
/// <para>§2023:14.9.51.4 GR12: the successful WRITE releases its record to the operating environment. §2023:14.9.36.4 GR3: a ROLLBACK takes back the changes of its
/// own run unit. §2023:9.1.13.8 GR1: the WRITE that meets another connector's record answers '51', and its RETRY phrase applies (§2023:14.7.9.3). No statement waits
/// without that phrase, so every case but the ones with RETRY fails when a statement pauses. Each case runs with the byte-range lock of the host and, on Linux, with the
/// whole-file lock of a host without it.</para>
/// </summary>
[Trait("Host", "ReFS")]
public sealed class UnsentRecordsTests : SequentialCommitControlHarness
{
    /// <summary>Run <paramref name="body"/> on a file that holds <paramref name="content"/>. A statement that pauses fails the case, unless the case
    /// says what happens in the pause.</summary>
    private static void OnAFile(bool wholeFile, string content, Action<string> body)
    {
        if (wholeFile && OperatingSystem.IsWindows()) return;   // Windows has no other lock than the byte range
        string dir = ScratchDirectory.Create("unsent-");
        using var forced = wholeFile ? HostRegionLocks.Forcing(SidecarRegionLocks.Host) : null;
        RetryDiscipline.PauseObserver.Value = _ => Assert.Fail("a statement waited for another run unit");
        try
        {
            string f = Path.Combine(dir, "f.dat");
            File.WriteAllText(f, content, Encoding.Latin1);
            body(f);
            Assert.False(Directory.Exists(SidecarLockFiles.LockDirectoryOf(f)), "the last connector took the lock directory away");
        }
        finally
        {
            RetryDiscipline.PauseObserver.Value = null;
            UnsentRest.Clock.Value = null;
            ScratchDirectory.Remove(dir);
        }
    }

    /// <summary>What is in the file now, read beside the connectors that have it open, a line end shown as <c>/</c>.</summary>
    private static string Content(string f)
    {
        using var file = new StreamReader(new FileStream(f, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete), Encoding.Latin1);
        return file.ReadToEnd().Replace(Environment.NewLine, "/", StringComparison.Ordinal);
    }

    /// <summary>A COBOL-85 connector open EXTEND, whose WRITE leaves its record in the areas.</summary>
    private static Unit Plain(string f, bool line = false, IHostMedium? medium = null)
    {
        var u = new Unit(f, covered: false, medium, line: line, edition: 85);
        Ok(u.Open(FileOpenMode.Extend));
        return u;
    }

    /// <summary>A connector under commit control open EXTEND, its OPEN committed so that a ROLLBACK leaves it open (§2023:14.9.36.4 GR3).</summary>
    private static Unit Covered(string f, bool line = false)
    {
        var t = new Unit(f, covered: true, line: line, sharing: FileSharing.AllOther);
        Ok(t.Open(FileOpenMode.Extend));
        OkCommit(t);
        return t;
    }

    /// <summary>Every combination of <paramref name="flags"/> flags, after each value of <paramref name="first"/>.</summary>
    private static IEnumerable<object[]> Combinations(int flags, params object[] first)
    {
        for (int bits = 0; bits < 1 << flags; bits++)
        {
            object[] row = [.. Enumerable.Range(0, flags).Select(i => (object)((bits >> i & 1) != 0))];
            if (first.Length == 0) yield return row;
            foreach (object value in first) yield return [value, .. row];
        }
    }

    public static IEnumerable<object[]> Of(int flags) => Combinations(flags);

    public static IEnumerable<object[]> OfAnEdition(int flags) => Combinations(flags, 85, 2023);

    // ── Another run unit's unsent records ───────────────────────────────────────────────────────────────────────────

    /// <summary>The record is in the file after the CLOSE, whether the transaction that wanted to begin before it is committed or rolled back later.</summary>
    [Theory]
    [MemberData(nameof(Of), 3)]
    public void A_record_that_waits_when_another_run_unit_wants_to_append_is_not_lost(bool wholeFile, bool commits, bool implicitly) => OnAFile(wholeFile, "C1", f =>
    {
        var u = Plain(f);
        Ok(u.Write("X1"));
        Assert.Equal("C1", Content(f));
        var t = Covered(f);
        Assert.Equal("51", t.Write("T1"));
        Assert.Equal("C1", Content(f));
        if (implicitly) u.Reg.CloseAll(); else Ok(u.Close());
        Ok(t.Write("T1"));
        Assert.Equal("C1X1T1", Content(f));
        if (commits) OkCommit(t); else OkRollback(t);
        Ok(t.Close());
        OkCommit(t);
        Assert.Equal(commits ? "C1X1T1" : "C1X1", Content(f));
    });

    /// <summary>A run unit that waits at an ACCEPT, a CONTINUE AFTER or a RECEIVE, or opens another file, has sent its records first, so it keeps nobody out.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void A_run_unit_that_pauses_keeps_no_transaction_out(bool wholeFile) => OnAFile(wholeFile, "C1", f =>
    {
        var u = Plain(f);
        var t = Covered(f);
        Ok(u.Write("X1"));
        u.Reg.ReleaseWaitingRecords();
        Ok(t.Write("T1"));
        Assert.Equal("51", u.Write("X2"));
        OkRollback(t);
        Ok(u.Write("X3"));
        Assert.Equal("51", t.Write("T2"));   // it keeps one out again
        Ok(u.Close());
        Ok(t.Close());
        OkCommit(t);
        Assert.Equal("C1X1X3", Content(f));
    });

    /// <summary>A program that computes executes no statement that would send its record. Another thread of its run unit sends it once a transaction has been refused because of it, and only
    /// then, and the program's next WRITE finds the connector as any statement leaves it.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void A_record_that_a_refused_transaction_awaits_is_sent_beside_a_program_that_computes(bool wholeFile) => OnAFile(wholeFile, "C1", f =>
    {
        long now = 1_000;
        UnsentRest.Clock.Value = () => now;
        var u = Plain(f);
        var t = Covered(f);
        Ok(u.Write("X1"));
        Look();
        Assert.Equal("C1", Content(f));   // nobody has asked for the end of the file
        Assert.Equal("51", t.Write("T1"));
        Look();
        Assert.Equal("C1X1", Content(f));
        Ok(t.Write("T1"));
        Look();
        OkRollback(t);
        Ok(u.Write("X2"));
        Assert.Equal("C1X1X2", Content(f));   // the rest that every refusal begins
        now += (long)UnsentRest.Longest.TotalMilliseconds;
        Ok(u.Write("X3"));
        Assert.Equal("C1X1X2", Content(f));
        Assert.Equal("51", t.Write("T2"));
        Look();
        Ok(t.Write("T2"));
        OkCommit(t);
        Ok(u.Close());
        Ok(t.Close());
        OkCommit(t);
        Assert.Equal("C1X1X2X3T2", Content(f));

        void Look()
        {
            var thread = new Thread(u.Reg.Transactions.Journals.SendWhatIsAwaited);
            thread.Start();
            thread.Join();
        }
    });

    /// <summary>The other thread looks without a pause while the run unit writes, closes and opens and transactions begin beside it. Every record is in the file once, in the order of its
    /// WRITE, and none of a transaction that was rolled back. The race runs with byte locks: a host that locks
    /// whole files can lose the mutex, and records with it, when endpoints close and open without a pause, whether a thread looks or not (kb/Work PB11870).</summary>
    [Fact]
    public void The_thread_that_sends_awaited_records_changes_nothing_a_statement_does() => OnAFile(wholeFile: false, "C1", f =>
    {
        RetryDiscipline.PauseObserver.Value = null;
        const int Records = 600;
        long clock = 0;
        UnsentRest.Clock.Value = () => Interlocked.Add(ref clock, 50);   // rests are short: the areas fill, and are awaited, again and again
        var u = Plain(f);
        var t = Covered(f);
        int transactions = 0;
        bool done = false;
        Exception? failed = null;
        var looking = new Thread(() =>
        {
            try { while (!Volatile.Read(ref done)) u.Reg.Transactions.Journals.SendWhatIsAwaited(); }
            catch (Exception e) { failed = e; }
        });
        var other = new Thread(() =>
        {
            try
            {
                while (!Volatile.Read(ref done))
                {
                    if (t.Write("TT") != "00") continue;
                    OkRollback(t);
                    transactions++;
                }
            }
            catch (Exception e) { failed = e; }
        });
        looking.Start();
        other.Start();
        for (int i = 0; i < Records; i++)
        {
            while (u.Write($"{i % 100:D2}") is var status && status != "00") Assert.Equal("51", status);
            if (i % 100 != 99) continue;
            Ok(u.Close());
            Ok(u.Open(FileOpenMode.Extend));
        }
        Volatile.Write(ref done, true);
        looking.Join();
        other.Join();
        Assert.Null(failed);
        Ok(u.Close());
        Ok(t.Close());
        OkCommit(t);
        Assert.NotEqual(0, transactions);
        Assert.Equal("C1" + string.Concat(Enumerable.Range(0, Records).Select(i => $"{i % 100:D2}")), Content(f));
    });

    /// <summary>The WRITE's RETRY phrase waits for the records, one interval at a time (§2023:14.7.9.3 GR1), and the WRITE goes on once they are sent.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void A_retry_phrase_waits_for_the_records_to_be_sent(bool wholeFile) => OnAFile(wholeFile, "C1", f =>
    {
        var u = Plain(f);
        var t = Covered(f);
        Ok(u.Write("X1"));
        int waits = 0;
        RetryDiscipline.PauseObserver.Value = _ => { if (++waits == 3) u.Reg.ReleaseWaitingRecords(); };
        Assert.Equal("51", t.Write("T1", FileRetryKind.Times, 2));
        Assert.Equal(2, waits);
        Ok(t.Write("T1", FileRetryKind.Forever));
        Assert.Equal(3, waits);
        OkRollback(t);
        Ok(t.Close());
        Ok(u.Close());
        Assert.Equal("C1X1", Content(f));
    });

    // ── A run unit that writes without a pause ──────────────────────────────────────────────────────────────────────

    /// <summary>A program that goes on writing always has a record in its areas. The WRITE after a refused transaction sends all of them, with its own, and so does every WRITE in
    /// the rest that follows, so the transaction gets the end of the file at its next try. Its RETRY phrase or a repeated WRITE are the same to it (§2023:14.7.9.3 GR1, GR3).
    /// After the rest the records wait again.</summary>
    [Theory]
    [MemberData(nameof(Of), 2)]
    public void A_run_unit_that_never_pauses_lets_a_refused_transaction_in(bool wholeFile, bool retries) => OnAFile(wholeFile, "C1", f =>
    {
        long now = 1_000;
        UnsentRest.Clock.Value = () => now;
        var u = Plain(f);
        var t = Covered(f);
        Ok(u.Write("X1"));
        if (retries)
        {
            int waits = 0;
            RetryDiscipline.PauseObserver.Value = _ =>
            {
                Assert.Equal(1, ++waits);
                Ok(u.Write("X2"));
                Ok(u.Write("X3"));
            };
            Ok(t.Write("T1", FileRetryKind.Forever));
            Assert.Equal(1, waits);
        }
        else
        {
            Assert.Equal("51", t.Write("T1"));
            Ok(u.Write("X2"));
            Ok(u.Write("X3"));
            Assert.Equal("C1X1X2X3", Content(f));
            Ok(t.Write("T1"));
        }
        OkCommit(t);
        now += (long)UnsentRest.Shortest.TotalMilliseconds - 1;
        Ok(u.Write("X4"));
        Assert.Equal("C1X1X2X3T1X4", Content(f));
        now++;
        Ok(u.Write("X5"));
        Assert.Equal("C1X1X2X3T1X4", Content(f));   // the areas are used again
        Ok(u.Close());
        Ok(t.Close());
        OkCommit(t);
        Assert.Equal("C1X1X2X3T1X4X5", Content(f));
    });

    /// <summary>The WRITE that fills the areas finds the refusal too: it does not leave its own record behind.</summary>
    [Fact]
    public void A_write_that_fills_the_areas_leaves_nothing_in_them_after_a_refusal() => OnAFile(wholeFile: false, "", f =>
    {
        const int Width = 1_000;
        var reg = new FileRegistry();
        reg.Registration.Register("F", f, recordWidth: Width, lineSequential: false, optional: false, varyMin: -1, varyMax: -1, edition: 85);
        reg.OpenStatic("F", FileOpenMode.Extend);
        int fit = 0;   // how many records the areas take
        while (new FileInfo(f).Length == 0) { Write(); fit++; }
        reg.Close("F");
        long before = new FileInfo(f).Length;
        reg.OpenStatic("F", FileOpenMode.Extend);
        for (int i = 1; i < fit; i++) Write();
        Assert.Equal(before, new FileInfo(f).Length);
        var t = Covered(f);
        Assert.Equal("51", t.Write("T1"));
        Write();
        Assert.Equal(before + (fit * Width), new FileInfo(f).Length);
        Ok(t.Write("T1"));
        OkRollback(t);
        Ok(t.Close());
        OkCommit(t);
        reg.CloseAll();
        Assert.Equal(before + (fit * Width), new FileInfo(f).Length);

        void Write()
        {
            reg.Write("F", new string('X', Width), -1, page: null);
            Ok(reg.Status("F"));
        }
    });

    /// <summary>A program without RETRY may ask again later than the rest lasts. Each refusal that comes begins a rest of twice the time since the last, so the
    /// program is let in at its third try at the latest; and a rest is never longer than <see cref="UnsentRest.Longest"/>, however long ago the last refusal was.</summary>
    [Theory]
    [InlineData(1_500)]
    [InlineData(5_000)]
    [InlineData(50_000)]
    [InlineData(3_600_000)]
    public void A_transaction_that_asks_again_after_the_rest_is_let_in(int interval) => OnAFile(wholeFile: false, "C1", f =>
    {
        long now = 1_000;
        UnsentRest.Clock.Value = () => now;
        var u = Plain(f);
        var t = Covered(f);
        for (int tries = 1; tries <= 2; tries++)
        {
            Ok(u.Write("X1"));
            Assert.Equal("51", t.Write("T1"));
            Ok(u.Write("X2"));                       // sends, and the rest begins
            now += interval;
        }
        Ok(u.Write("X3"));
        bool letIn = interval <= UnsentRest.Longest.TotalMilliseconds;
        Assert.Equal(letIn ? "00" : "51", t.Write("T1"));
        if (letIn) OkRollback(t);
        Ok(u.Close());
        Ok(t.Close());
        OkCommit(t);
        Assert.Equal("C1X1X2X1X2X3", Content(f));
    });

    /// <summary>Several run units write and several want to begin: every writer finds the refusal at its next WRITE, each transaction gets the end of the file in its turn, and a refused run
    /// unit that is killed leaves nothing that has to be taken away.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void Several_run_units_that_never_pause_let_several_transactions_in(bool wholeFile) => OnAFile(wholeFile, "C1", f =>
    {
        UnsentRest.Clock.Value = static () => 1_000;
        Unit a = Plain(f), b = Plain(f), s = Covered(f), t = Covered(f);
        Ok(a.Write("A1"));
        Ok(b.Write("B1"));
        Assert.Equal("51", s.Write("S1"));
        Ok(a.Write("A2"));
        Assert.Equal("51", s.Write("S1"));   // b has not come to a WRITE yet
        Assert.Equal("51", t.Write("T1"));
        Ok(b.Write("B2"));
        Ok(a.Write("A3"));
        Ok(s.Write("S1"));
        Assert.Equal("51", t.Write("T1"));   // the transaction itself
        OkCommit(s);
        Ok(b.Write("B3"));
        Ok(t.Write("T1"));
        OkRollback(t);
        Ok(a.Close());
        Ok(b.Close());
        Ok(s.Close());
        Ok(t.Close());
        OkCommit(s);
        OkCommit(t);
        Assert.Equal("C1A1A2B1B2A3S1B3", Content(f));
    });

    /// <summary>A holder that was killed keeps nobody out. Its record was still in its areas and is gone with it (docs/conformance/7/DOC-A.1-164.md).</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void A_killed_run_unit_keeps_no_transaction_out(bool wholeFile) => OnAFile(wholeFile, "C1", f =>
    {
        var medium = new FaultHostMedium();
        var t = Covered(f);
        using (medium.OwnColumnLocks())
        {
            Ok(Plain(f, medium: medium).Write("X1"));
            Assert.Equal("51", t.Write("T1"));
            medium.Kill();
        }
        Ok(t.Write("T1"));
        OkCommit(t);
        Ok(t.Close());
        OkCommit(t);
        Assert.Equal("C1T1", Content(f));
    });

    /// <summary>The byte follows the areas: a WRITE that fills them sends them and leaves its own record, and one record as large as the areas leaves none.</summary>
    [Fact]
    public void A_transaction_is_kept_out_for_as_long_as_something_waits() => OnAFile(wholeFile: false, "", f =>
    {
        var u = Plain(f);
        var t = Covered(f);
        long written = 0;
        while (new FileInfo(f).Length == 0)
        {
            Ok(u.Write("X1"));
            written += 2;
        }
        Assert.Equal(written > new FileInfo(f).Length ? "51" : "00", t.Write("T1"));
        if (written == new FileInfo(f).Length - 2) OkRollback(t);
        u.Reg.ReleaseWaitingRecords();
        Assert.Equal(written, new FileInfo(f).Length);
        Ok(t.Write("T1"));
        OkRollback(t);
        Ok(u.Close());
        Ok(t.Close());
        OkCommit(t);
        Assert.Equal(written, new FileInfo(f).Length);
    });

    /// <summary>A transaction that has only rewritten records has not taken the end of the file: its first append asks. The COBOL-85 WRITE that meets the transaction sends
    /// what waits, so the two do not keep each other out for ever.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void The_first_append_of_a_transaction_that_stands_asks_too(bool wholeFile) => OnAFile(wholeFile, "C1", f =>
    {
        var u = Plain(f);
        var reg = new FileRegistry();
        foreach (string name in new[] { "RW", "AP" })
        {
            reg.Registration.Register(name, f, recordWidth: 2, lineSequential: false, optional: false, varyMin: -1, varyMax: -1, edition: 2023);
            reg.Sharing.RegisterSharing(name, FileSharing.AllOther, FileLockMode.Manual, multiple: false);
            reg.Transactions.RegisterCommitControl(name);
        }
        reg.OpenStatic("RW", FileOpenMode.IO);
        reg.OpenStatic("AP", FileOpenMode.Extend);
        Assert.Null(reg.Transactions.Commit());
        Ok(u.Write("X1"));
        Ok(reg.ReadShared("RW", previous: false, FileRecordLock.None, advancingOnLock: false, ignoringLock: false, FileRetryKind.None, 0, out _));
        Ok(reg.RewriteShared("RW", TransferRecord.Undivided("ZZ"), -1, FileRecordLock.None, FileRetryKind.None, 0));
        Assert.Equal("51", Append("T1"));
        Assert.Equal("51", u.Write("X2"));
        Assert.Equal("ZZX1", Content(f));
        Ok(Append("T1"));
        Assert.Equal("ZZX1T1", Content(f));
        Assert.Null(reg.Transactions.Rollback());
        Assert.Equal("C1X1", Content(f));
        reg.CloseAll();
        Ok(u.Close());
        Assert.Equal("C1X1", Content(f));

        string Append(string record) => reg.WriteShared("AP", TransferRecord.Undivided(record), -1, FileRecordLock.None, FileRetryKind.None, 0, page: null);
    });

    /// <summary>Where this process may not make the lock file, nothing could keep a transaction out: the record does not wait and is in the file when its WRITE ends.</summary>
    [Fact]
    public void A_record_does_not_wait_where_nothing_would_keep_a_transaction_out() => OnAFile(wholeFile: false, "C1", f =>
    {
        if (HostFile.ShareModesAreMandatory) return;   // the seam says nothing of a host that takes no name from an open file
        EntryMutex.DoesNotTellFiles.Value = true;
        try
        {
            var u = Plain(f);
            Ok(u.Write("X1"));
            Assert.Equal("C1X1", Content(f));
            Ok(u.Close());
            Directory.Delete(SidecarLockFiles.LockDirectoryOf(f), recursive: true);   // an endpoint that cannot tell its own lock file from another's leaves it
        }
        finally { EntryMutex.DoesNotTellFiles.Value = false; }
    });

    /// <summary>A DELETE FILE can wait for another run unit (its RETRY phrase), so it sends the run unit's waiting records first, those of every file.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void A_delete_file_has_sent_the_waiting_records(bool wholeFile) => OnAFile(wholeFile, "C1", f =>
    {
        string g = Path.Combine(Path.GetDirectoryName(f)!, "g.dat");
        File.WriteAllText(g, "D1", Encoding.Latin1);
        var u = Plain(f);
        u.Reg.Registration.Register("G", g, recordWidth: 2, lineSequential: false, optional: false, varyMin: -1, varyMax: -1);
        Ok(u.Write("X1"));
        Assert.Equal("C1", Content(f));
        Ok(u.Reg.DeleteFile("G"));
        Assert.Equal("C1X1", Content(f));
        Ok(u.Close());
    });

    // ── The run unit's own unsent records ───────────────────────────────────────────────────────────────────────────

    /// <summary>One run unit has the file open under commit control and outside it. Its waiting record goes out when its transaction takes the end of the file, and the
    /// CLOSE answers '00': the record stays whether the run unit commits or rolls back.</summary>
    [Theory]
    [MemberData(nameof(Of), 2)]
    public void A_run_units_own_transaction_begins_after_its_waiting_records(bool wholeFile, bool commits) => OnAFile(wholeFile, "C1", f =>
    {
        var reg = new FileRegistry();
        reg.Registration.Register("A", f, recordWidth: 2, lineSequential: false, optional: false, varyMin: -1, varyMax: -1, edition: 85);
        reg.Registration.Register("T", f, recordWidth: 2, lineSequential: false, optional: false, varyMin: -1, varyMax: -1, edition: 2023);
        reg.Sharing.RegisterSharing("T", FileSharing.AllOther, FileLockMode.Manual, multiple: false);
        reg.Transactions.RegisterCommitControl("T");
        reg.OpenStatic("A", FileOpenMode.Extend);
        reg.OpenStatic("T", FileOpenMode.Extend);
        Ok(reg.Status("A"));
        Ok(reg.Status("T"));
        Assert.Null(reg.Transactions.Commit());
        Ok(Write("A", "X1"));
        Assert.Equal("C1", Content(f));
        Ok(Write("T", "T1"));
        Assert.Equal("C1X1T1", Content(f));
        reg.Close("A");
        Ok(reg.Status("A"));
        Assert.Null(commits ? reg.Transactions.Commit() : reg.Transactions.Rollback());
        reg.CloseAll();
        Assert.Equal(commits ? "C1X1T1" : "C1X1", Content(f));

        string Write(string name, string record) => reg.WriteShared(name, TransferRecord.Undivided(record), -1, FileRecordLock.None, FileRetryKind.None, 0, page: null);
    });

    // ── Two run units, each with a file the other has under commit control ──────────────────────────────────────────

    /// <summary>A run unit has a file outside commit control (<c>Log</c>) and one under it (<c>Data</c>).</summary>
    private sealed class Pair(string log, string data, int edition)
    {
        internal readonly FileRegistry Reg = Made(log, data, edition);

        private static FileRegistry Made(string log, string data, int edition)
        {
            var reg = new FileRegistry();
            reg.Registration.Register("Log", log, recordWidth: 2, lineSequential: true, optional: false, varyMin: -1, varyMax: -1, edition: edition);
            if (edition != 85) reg.Sharing.RegisterSharing("Log", FileSharing.AllOther, FileLockMode.Manual, multiple: false);
            reg.Registration.Register("Data", data, recordWidth: 2, lineSequential: true, optional: false, varyMin: -1, varyMax: -1, edition: 2023);
            reg.Sharing.RegisterSharing("Data", FileSharing.AllOther, FileLockMode.Manual, multiple: false);
            reg.Transactions.RegisterCommitControl("Data");
            return reg;
        }

        internal void Open()
        {
            Reg.OpenStatic("Log", FileOpenMode.Extend);
            Ok(Reg.Status("Log"));
            Reg.OpenStatic("Data", FileOpenMode.Extend);
            Ok(Reg.Status("Data"));
            Assert.Null(Reg.Transactions.Commit());
        }

        /// <summary>Leaves an unsent record at COBOL-85, and at COBOL-2023 an open line.</summary>
        internal void WriteLog(string record)
        {
            if (edition == 85) Reg.Write("Log", record, -1, page: null);
            else Reg.WriteAdvancing("Log", record, 1, before: false, page: null);
            Ok(Reg.Status("Log"));
        }

        internal string WriteData(string record, FileRetryKind retry = FileRetryKind.None) =>
            Reg.WriteShared("Data", TransferRecord.Undivided(record), -1, FileRecordLock.None, retry, 0, page: null);

        internal void CloseLog()
        {
            Reg.Close("Log");
            Ok(Reg.Status("Log"));
        }
    }

    /// <summary>Each run unit writes to both its files and closes its log before its COMMIT. No statement has a RETRY phrase, none waits, every CLOSE answers '00', and every
    /// record whose WRITE answered '00' is in its file, one that was rolled back excepted.</summary>
    [Theory]
    [MemberData(nameof(OfAnEdition), 2)]
    public void Two_run_units_that_cross_their_files_do_not_wait_for_each_other(int edition, bool wholeFile, bool commits) =>
        OnAFile(wholeFile, "", f =>
        {
            string g = f + "2";
            File.WriteAllText(g, "");
            Pair one = new(f, g, edition), two = new(g, f, edition);
            one.Open();
            two.Open();
            one.WriteLog("X1");
            two.WriteLog("Y1");
            string first = edition == 85 ? "51" : "00";   // an unsent record is in the way, an open line is not
            Assert.Equal(first, one.WriteData("T1"));
            Assert.Equal(first, two.WriteData("T2"));
            one.CloseLog();
            two.CloseLog();
            if (edition == 85)
            {
                Ok(one.WriteData("T1"));
                Ok(two.WriteData("T2"));
            }
            foreach (var unit in new[] { one, two }) Assert.Null(commits ? unit.Reg.Transactions.Commit() : unit.Reg.Transactions.Rollback());
            one.Reg.CloseAll();
            two.Reg.CloseAll();
            string advance = edition == 85 ? "" : "/";
            Assert.Equal((advance + (commits ? "X1/T2/" : "X1/"), advance + (commits ? "Y1/T1/" : "Y1/")), (Content(f), Content(g)));
        });

    /// <summary>With RETRY FOREVER on both WRITEs each run unit sends its own waiting records before it waits, so neither waits for one that waits for it.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void A_run_unit_that_waits_has_sent_its_records(bool wholeFile) => OnAFile(wholeFile, "", f =>
    {
        string g = f + "2";
        File.WriteAllText(g, "");
        Pair one = new(f, g, 85), two = new(g, f, 85);
        one.Open();
        two.Open();
        one.WriteLog("X1");
        two.WriteLog("Y1");
        int waits = 0;
        RetryDiscipline.PauseObserver.Value = _ =>
        {
            Assert.Equal(1, ++waits);
            Assert.Equal("X1/", Content(f));
            Ok(two.WriteData("T2", FileRetryKind.Forever));   // finds the end of the file free
            two.CloseLog();
        };
        Ok(one.WriteData("T1", FileRetryKind.Forever));
        Assert.Equal(1, waits);
        one.Reg.CloseAll();
        two.Reg.CloseAll();
        Assert.Equal(("X1/T2/", "Y1/T1/"), (Content(f), Content(g)));
    });

    // ── The open line of a print file ───────────────────────────────────────────────────────────────────────────────

    /// <summary>A line that WRITE AFTER ADVANCING leaves open is in the file, and the transaction of another run unit does not wait for its end: it ends the line itself, before
    /// what a ROLLBACK takes back. The CLOSE that comes then has no line to end, so each record stands on a line of its own and no line is added.</summary>
    [Theory]
    [MemberData(nameof(Of), 4)]
    public void A_line_that_is_open_is_ended_once_and_stays_ended(bool wholeFile, bool commits, bool closesFirst, bool advances) => OnAFile(wholeFile, "", f =>
    {
        var u = new Unit(f, covered: false, line: true, sharing: FileSharing.AllOther);
        Ok(u.Open(FileOpenMode.Extend));
        var t = Covered(f, line: true);
        WriteAfter(u, "X1");
        Assert.Equal("/X1", Content(f));
        if (advances) WriteAfter(t, "T1"); else Ok(t.Write("T1"));
        Assert.Equal(advances ? "/X1/T1" : "/X1/T1/", Content(f));
        if (closesFirst) Ok(u.Close());
        if (commits) OkCommit(t); else OkRollback(t);
        if (!closesFirst) Ok(u.Close());
        Ok(t.Close());
        OkCommit(t);
        Assert.Equal(commits ? "/X1/T1/" : "/X1/", Content(f));
    });

    /// <summary>The CLOSE of a connector under commit control ends the line its last COMMIT left open, though another run unit has an unsent record: it answers '00' and does
    /// not wait, and a ROLLBACK that opens the file again goes on after the line as after the COMMIT.</summary>
    [Theory]
    [MemberData(nameof(Of), 2)]
    public void A_covered_close_ends_its_line_beside_unsent_records(bool wholeFile, bool rollsBack) => OnAFile(wholeFile, "", f =>
    {
        var u = Plain(f, line: true);
        var t = new Unit(f, covered: true, line: true, sharing: FileSharing.AllOther);
        Ok(t.Open(FileOpenMode.Extend));
        WriteAfter(t, "T1");
        OkCommit(t);
        Ok(u.Write("X1"));
        Assert.Equal("/T1", Content(f));
        Ok(t.Close());
        Assert.Equal("/T1/", Content(f));
        Ok(u.Close());
        Assert.Equal("/T1/X1/", Content(f));
        if (!rollsBack)
        {
            OkCommit(t);
            return;
        }
        OkRollback(t);
        WriteAfter(t, "T2");
        OkCommit(t);
        Ok(t.Close());
        OkCommit(t);
        Assert.Equal("/T1/X1/T2/", Content(f));
    });

    /// <summary>The same when the other run unit is killed and its record never comes: the line the CLOSE ended is the last of the file, and the record that the ROLLBACK's reopened file gets
    /// is on the next line, with no empty line between.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void A_rollback_finds_the_line_that_a_covered_close_ended(bool wholeFile) => OnAFile(wholeFile, "", f =>
    {
        var medium = new FaultHostMedium();
        var t = new Unit(f, covered: true, line: true, sharing: FileSharing.AllOther);
        using (medium.OwnColumnLocks())
        {
            var u = Plain(f, line: true, medium: medium);
            Ok(t.Open(FileOpenMode.Extend));
            WriteAfter(t, "T1");
            OkCommit(t);
            Ok(u.Write("X1"));
            Ok(t.Close());
            medium.Kill();
        }
        Assert.Equal("/T1/", Content(f));
        OkRollback(t);
        WriteAfter(t, "T2");
        OkCommit(t);
        Ok(t.Close());
        OkCommit(t);
        Assert.Equal("/T1/T2/", Content(f));
    });

    /// <summary>Two connectors outside commit control: a record that follows another connector's open line stands on a line of its own (§2023:9.1.7.2).</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void A_record_that_follows_another_connectors_open_line_is_a_record_of_its_own(bool wholeFile) => OnAFile(wholeFile, "", f =>
    {
        var u = new Unit(f, covered: false, line: true, sharing: FileSharing.AllOther);
        var v = new Unit(f, covered: false, line: true, sharing: FileSharing.AllOther);
        Ok(u.Open(FileOpenMode.Extend));
        Ok(v.Open(FileOpenMode.Extend));
        WriteAfter(u, "X1");
        Ok(v.Write("V1"));
        Assert.Equal("/X1/V1/", Content(f));
        WriteAfter(u, "X2");
        WriteAfter(v, "V2");
        Ok(u.Close());
        Ok(v.Close());
        Assert.Equal("/X1/V1/X2/V2/", Content(f));
    });

    private static void WriteAfter(Unit u, string record)
    {
        u.Reg.WriteAdvancing(Unit.N, record, 1, before: false, page: null);
        Ok(u.Reg.Status(Unit.N));
    }
}
