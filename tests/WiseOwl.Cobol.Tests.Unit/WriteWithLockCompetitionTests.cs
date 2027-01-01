// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Microsoft.Win32.SafeHandles;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// A statement that changes a record holds it from its last test for another connector's lock through the change, and a WRITE or
/// REWRITE WITH LOCK that answers success holds the lock it was to set. §2023:14.9.51.4 GR11 sets the lock on the
/// record written <i>"when the execution of the WRITE statement is successful"</i>, §2023:14.9.35.4 GR12 c) on the record replaced
/// <i>"at completion"</i>, and §2023:12.4.5.9.4 GR8 makes that <i>"part of the operation of an I-O statement"</i>. So another run unit
/// that competes for the record at the instant the lock is taken either finds it locked (§2023:9.1.16) or has it first, and then
/// the statement is unsuccessful ('51', §2023:9.1.13.8 GR1) and leaves the record as it was (§2023:14.9.35.4 GR11 c), GR14).
/// Each <see cref="FileRegistry"/> is one run unit.
/// </summary>
public sealed class WriteWithLockCompetitionTests
{
    /// <summary>The host of this process, whose endpoints run an action once before the next record lock any of them takes, or refuse
    /// that lock as a host does while another handle holds it; or run an action once after the next question about a lock is
    /// answered, the instant a test for a conflicting lock has passed.</summary>
    private sealed class CompetingHost : IRegionLockHost
    {
        public HoldCost HoldCost => HostRegionLocks.HostOfThisProcess.HoldCost;

        internal Action? BeforeNextRecordLock;
        internal Action? AfterNextRecordLock;
        internal bool RefuseRecordLocks;
        internal Action? AfterNextQuestion;
        internal bool QuestionIsAboutARecord;

        /// <summary>Called before and after each hold and each question of the flow that sets it.</summary>
        internal static readonly AsyncLocal<Action<long>?> OnThisFlow = new();

        /// <summary>A record lock was taken through some endpoint.</summary>
        internal readonly ManualResetEventSlim RecordLockTaken = new();

        /// <summary>A record's byte was refused, because somebody has it.</summary>
        internal readonly ManualResetEventSlim RecordLockRefused = new();

        /// <summary>Starts the READ WITH LOCK of another run unit that competes with the statement the case executes next, in a thread of its own, because its retrieval waits for a
        /// change in progress. It has found its record there and unchanged and is about to ask for the lock when this returns; it asks, and has the lock, at the instant the
        /// statement is about to ask for it (<see cref="BeforeNextRecordLock"/>).</summary>
        internal Task<string> CompetingRead(FileRegistry reader)
        {
            var goOn = new ManualResetEventSlim();
            var asks = new TaskCompletionSource();
            reader.ReadLockWindow = _ =>
            {
                asks.TrySetResult();
                goOn.Wait();
            };
            var competing = Task.Run(() => Read(reader, FileRecordLock.WithLock, out _));
            Assert.True(Task.WaitAny(asks.Task, competing) == 0, "the competing READ asked for no record lock");
            BeforeNextRecordLock = () =>
            {
                goOn.Set();
                RecordLockTaken.Wait();
            };
            return competing;
        }

        private static bool IsRecordByte(long offset) => offset >= HostRegionLocks.RegionBase + (1L << 60);   // HostRegionLocks.RecordLockByte

        public RegionLocks Open(SafeFileHandle handle, string hostPath, bool writable) =>
            new Endpoint(HostRegionLocks.HostOfThisProcess.Open(handle, hostPath, writable), this);

        private sealed class Endpoint(RegionLocks inner, CompetingHost host) : RegionLocks(inner.Writable)
        {
            internal override bool ExclusiveNeedsWritableHandle => inner.ExclusiveNeedsWritableHandle;

            internal override RegionLockResult Hold(long offset, bool exclusive, bool wait)
            {
                OnThisFlow.Value?.Invoke(offset);
                if (IsRecordByte(offset))
                {
                    if (host.RefuseRecordLocks) return RegionLockResult.Held;
                    if (Interlocked.Exchange(ref host.BeforeNextRecordLock, null) is { } compete) compete();
                }
                var answer = inner.Hold(offset, exclusive, wait);
                if (IsRecordByte(offset) && answer == RegionLockResult.Held) host.RecordLockRefused.Set();
                if (IsRecordByte(offset) && answer == RegionLockResult.Ok)
                {
                    host.RecordLockTaken.Set();
                    if (Interlocked.Exchange(ref host.AfterNextRecordLock, null) is { } follow) follow();
                }
                OnThisFlow.Value?.Invoke(offset);
                return answer;
            }

            internal override RegionLockResult HeldByAnother(long offset)
            {
                OnThisFlow.Value?.Invoke(offset);
                if (offset == HostRegionLocks.LockPresenceByte && host.RefuseRecordLocks) return RegionLockResult.Held;   // whoever has the records' locks says so
                var answer = inner.HeldByAnother(offset);
                OnThisFlow.Value?.Invoke(offset);
                if (IsRecordByte(offset) == host.QuestionIsAboutARecord
                    && Interlocked.Exchange(ref host.AfterNextQuestion, null) is { } compete) compete();
                return answer;
            }

            internal override void Release(long offset) => inner.Release(offset);

            public override void Dispose() => inner.Dispose();
        }
    }

    private static FileRegistry Sequential(string host, bool lines, FileOpenMode mode, FileLockMode locks = FileLockMode.Manual,
        FileSharing sharing = FileSharing.AllOther, IHostMedium? medium = null)
    {
        var unit = new FileRegistry { Medium = medium ?? HostMedium.Production };
        unit.Registration.Register("F", host, recordWidth: 8, lineSequential: lines, optional: false, varyMin: -1, varyMax: -1);
        return Opened(unit, mode, locks, sharing);
    }

    private static FileRegistry Opened(FileRegistry unit, FileOpenMode mode, FileLockMode locks = FileLockMode.Manual,
        FileSharing sharing = FileSharing.AllOther)
    {
        unit.Sharing.RegisterSharing("F", sharing, locks, multiple: false);
        unit.OpenStatic("F", mode);
        Assert.Equal("00", unit.Status("F"));
        return unit;
    }

    private static string Read(FileRegistry unit, FileRecordLock phrase, out string image) =>
        unit.ReadShared("F", previous: false, phrase, advancingOnLock: false, ignoringLock: false, FileRetryKind.None, 0, out image);

    private static void Seed(string host, bool lines)
    {
        var unit = Sequential(host, lines, FileOpenMode.Output);
        Assert.Equal("00", unit.WriteShared("F", TransferRecord.Undivided("RECORD-1"), -1, FileRecordLock.None, FileRetryKind.None, 0, page: null));
        unit.Close("F");
    }

    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public async Task Write_OtherRunUnitReadsTheRecordAsTheLockIsTaken_FindsItLocked(bool lines)
    {
        string host = FileHarness.Tmp("wlock");
        var medium = new CompetingHost();
        using var forced = HostRegionLocks.Forcing(medium);
        try
        {
            Seed(host, lines);
            FileRegistry writer = Sequential(host, lines, FileOpenMode.Extend), reader = Sequential(host, lines, FileOpenMode.Input);
            Assert.Equal("00", Read(reader, FileRecordLock.None, out _));
            Task<string>? competing = null;
            medium.BeforeNextRecordLock = () => competing = Task.Run(() => Read(reader, FileRecordLock.WithLock, out _));
            Assert.Equal("00", writer.WriteShared("F", TransferRecord.Undivided("RECORD-2"), -1, FileRecordLock.WithLock, FileRetryKind.None, 0, page: null));
            Assert.NotNull(competing);
            Assert.Contains(await competing, (string[])["10", "51"]);   // the record is not there yet, or it is there and locked: never had

            var third = Sequential(host, lines, FileOpenMode.Input);
            Assert.Equal("00", Read(third, FileRecordLock.None, out _));
            Assert.Equal("51", Read(third, FileRecordLock.None, out _));   // locked by the writer: §2023:14.9.51.4 GR11
            writer.Close("F");
            Assert.Equal("00", Read(third, FileRecordLock.None, out string image));
            Assert.Equal("RECORD-2", image);
            reader.Close("F");
            third.Close("F");
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>§2023:9.1.16 locks records: a READ at the end of the file finds none, so it asks neither for a lock nor whether one is set, and the WRITE of another run unit
    /// that brings the next record is never refused for it, however long the READ stands still between any two of its steps. The READ is halted at each step in turn, for as long as
    /// the WRITE runs. The lock a third run unit holds on the record that is there makes even
    /// a READ that sets none ask about its record.</summary>
    [Theory]
    [InlineData(false, true)]
    [InlineData(true, true)]
    [InlineData(false, false)]
    [InlineData(true, false)]
    public async Task Write_WhileAnotherRunUnitsReadIsHaltedAtTheEndOfTheFile_IsSuccessful(bool lines, bool readLocks)
    {
        int halts = 0;
        for (int step = 0; ; step++)
        {
            string host = FileHarness.Tmp("halted");
            using var forced = HostRegionLocks.Forcing(new CompetingHost());
            try
            {
                Seed(host, lines);
                using var halted = new ManualResetEventSlim();
                using var goOn = new ManualResetEventSlim();
                int left = step, recordQuestions = 0;
                FileRegistry writer = Sequential(host, lines, FileOpenMode.Extend),
                    reader = Sequential(host, lines, FileOpenMode.Input),
                    third = Sequential(host, lines, FileOpenMode.Input);
                Assert.Equal("00", Read(reader, FileRecordLock.None, out _));
                Assert.Equal("00", Read(third, FileRecordLock.WithLock, out _));
                var read = Task.Run(() =>
                {
                    CompetingHost.OnThisFlow.Value = offset =>
                    {
                        if (HostRegionLocks.IsRecordLockByte(offset)) recordQuestions++;
                        Step(offset);
                    };
                    return Read(reader, readLocks ? FileRecordLock.WithLock : FileRecordLock.None, out _);
                });
                bool stopped = await Task.WhenAny(read, Task.Run(halted.Wait)) != read || halted.IsSet;
                halted.Set();
                Assert.Equal("00", writer.WriteShared("F", TransferRecord.Undivided("RECORD-2"), -1, step % 2 == 0 ? FileRecordLock.WithLock : FileRecordLock.None,
                    FileRetryKind.None, 0, page: null));
                goOn.Set();
                string status = await read;
                if (!stopped)
                {
                    Assert.Equal("10", status);
                    Assert.Equal(0, recordQuestions);
                }
                writer.Close("F");
                reader.Close("F");
                third.Close("F");
                if (!stopped) break;
                halts++;

                void Step(long offset)
                {
                    if (CompetingHost.OnThisFlow.Value is null || offset == HostRegionLocks.AppendByte || left-- != 0) return;   // what holds the end of the file lets it go in time
                    halted.Set();
                    goOn.Wait();
                }
            }
            finally { FileHarness.TryDelete(host); }
        }
        if (readLocks) Assert.Equal(0, halts); else Assert.NotEqual(0, halts);   // a READ WITH LOCK that finds no record asks the host for nothing; the other asks whether anybody has locks
    }

    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public async Task Rewrite_OtherRunUnitLocksTheRecordFirst_Is51_AndTheRecordIsAsItWas(bool lines)
    {
        string host = FileHarness.Tmp("rlock");
        var medium = new CompetingHost();
        using var forced = HostRegionLocks.Forcing(medium);
        try
        {
            Seed(host, lines);
            FileRegistry writer = Sequential(host, lines, FileOpenMode.IO), reader = Sequential(host, lines, FileOpenMode.Input);
            Assert.Equal("00", Read(writer, FileRecordLock.None, out _));
            var competing = medium.CompetingRead(reader);
            Assert.Equal("51", writer.RewriteShared("F", TransferRecord.Undivided("REWRITE1"), -1, FileRecordLock.WithLock, FileRetryKind.None, 0));
            Assert.Equal("51", writer.Status("F"));
            Assert.Equal("00", await competing);

            var third = Sequential(host, lines, FileOpenMode.Input);
            Assert.Equal("51", Read(third, FileRecordLock.None, out _));   // the reader's lock stands
            reader.Close("F");
            Assert.Equal("00", Read(third, FileRecordLock.None, out string image));
            Assert.Equal("RECORD-1", image);
            writer.Close("F");
            third.Close("F");
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>A REWRITE with no LOCK phrase asks for no lock, and §2023:14.9.35.4 GR11 holds for it all the same: another run unit that
    /// locks the record after the statement's test and before its change makes the statement unsuccessful, and the record is as
    /// it was (GR14). A successful one leaves no lock (§2023:12.4.5.9.4 GR5).</summary>
    [Theory]
    [InlineData(false, FileLockMode.Manual, FileSharing.AllOther)]
    [InlineData(true, FileLockMode.Manual, FileSharing.AllOther)]
    [InlineData(false, FileLockMode.None, FileSharing.AllOther)]
    [InlineData(true, FileLockMode.None, FileSharing.ReadOnly)]
    public void Rewrite_WithoutTheLockPhrase_OtherRunUnitLocksTheRecordAfterTheTest_Is51(bool lines, FileLockMode locks, FileSharing sharing)
    {
        string host = FileHarness.Tmp("rplain");
        var medium = new CompetingHost();
        using var forced = HostRegionLocks.Forcing(medium);
        try
        {
            Seed(host, lines);
            FileRegistry writer = Sequential(host, lines, FileOpenMode.IO, locks, sharing), reader = Sequential(host, lines, FileOpenMode.Input);
            Assert.Equal("00", Read(writer, FileRecordLock.None, out _));
            string competing = "";
            medium.QuestionIsAboutARecord = locks == FileLockMode.Manual;   // a connector that sets no locks asks only whether any stands
            medium.AfterNextQuestion = () => competing = Read(reader, FileRecordLock.WithLock, out _);
            Assert.Equal("51", writer.RewriteShared("F", TransferRecord.Undivided("REWRITE1"), -1, FileRecordLock.None, FileRetryKind.None, 0));
            Assert.Equal("00", competing);

            var third = Sequential(host, lines, FileOpenMode.Input);
            Assert.Equal("51", Read(third, FileRecordLock.None, out _));   // the reader's lock stands
            reader.Close("F");
            Assert.Equal("00", Read(third, FileRecordLock.None, out string image));
            Assert.Equal("RECORD-1", image);
            third.Close("F");

            writer.Close("F");
            writer.OpenStatic("F", FileOpenMode.IO);
            Assert.Equal("00", Read(writer, FileRecordLock.None, out _));
            Assert.Equal("00", writer.RewriteShared("F", TransferRecord.Undivided("REWRITE2"), -1, FileRecordLock.None, FileRetryKind.None, 0));
            var last = Sequential(host, lines, FileOpenMode.Input);
            Assert.Equal("00", Read(last, FileRecordLock.WithLock, out image));   // the statement left no lock on the record
            Assert.Equal("REWRITE2", image);
            last.Close("F");
            writer.Close("F");
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>Two run units that set no locks and rewrite one record at the same time are both successful: no record is locked, so
    /// §2023:14.9.35.4 GR11's conflict does not exist, and the second waits for the first's change to end.</summary>
    [Fact]
    public async Task Rewrite_ByTwoRunUnitsWithoutLocks_NeitherRefusesTheOther()
    {
        string host = FileHarness.Tmp("rtwo");
        var medium = new CompetingHost();
        using var forced = HostRegionLocks.Forcing(medium);
        try
        {
            Seed(host, lines: false);
            FileRegistry one = Sequential(host, false, FileOpenMode.IO, FileLockMode.None), two = Sequential(host, false, FileOpenMode.IO, FileLockMode.None);
            Assert.Equal("00", Read(one, FileRecordLock.None, out _));
            Assert.Equal("00", Read(two, FileRecordLock.None, out _));
            Task<string>? second = null;
            medium.AfterNextRecordLock = () =>   // the first has the record, so the second's change comes after it, and it meets the first's
            {
                medium.RecordLockRefused.Reset();
                second = Task.Run(() => two.RewriteShared("F", TransferRecord.Undivided("REWRITE2"), -1, FileRecordLock.None, FileRetryKind.None, 0));
                Assert.Equal(0, Task.WaitAny(Task.Run(medium.RecordLockRefused.Wait), second));
            };
            Assert.Equal("00", one.RewriteShared("F", TransferRecord.Undivided("REWRITE1"), -1, FileRecordLock.None, FileRetryKind.None, 0));
            Assert.NotNull(second);   // the first statement held the record for its change
            Assert.Equal("00", await second);
            one.Close("F");
            two.Close("F");
            var last = Sequential(host, false, FileOpenMode.Input);
            Assert.Equal("00", Read(last, FileRecordLock.None, out string image));
            Assert.Equal("REWRITE2", image);
            last.Close("F");
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>§2023:14.9.35.4 GR11 — "additional attempts may be made to rewrite the record": the holder gives the record back
    /// while the statement waits, and the statement is successful "as if the … record operation conflict had never occurred"
    /// (§2023:14.7.9.3 GR4).</summary>
    [Fact]
    public void Rewrite_RetryForever_WaitsForTheLockAnotherRunUnitTookFirst()
    {
        string host = FileHarness.Tmp("rlockretry");
        var medium = new CompetingHost();
        using var forced = HostRegionLocks.Forcing(medium);
        try
        {
            Seed(host, lines: false);
            FileRegistry writer = Sequential(host, false, FileOpenMode.IO), reader = Sequential(host, false, FileOpenMode.Input);
            Assert.Equal("00", Read(writer, FileRecordLock.None, out _));
            var competing = medium.CompetingRead(reader);
            int waits = 0;
            RetryDiscipline.PauseObserver.Value = _ =>
            {
                waits++;
                Assert.Equal("00", competing.GetAwaiter().GetResult());
                reader.Close("F");
            };
            try
            {
                Assert.Equal("00", writer.RewriteShared("F", TransferRecord.Undivided("REWRITE1"), -1, FileRecordLock.WithLock, FileRetryKind.Forever, 0));
            }
            finally { RetryDiscipline.PauseObserver.Value = null; }
            Assert.Equal(1, waits);

            var third = Sequential(host, false, FileOpenMode.Input);
            Assert.Equal("51", Read(third, FileRecordLock.None, out _));   // GR12 c): set at completion
            writer.Close("F");
            Assert.Equal("00", Read(third, FileRecordLock.None, out string image));
            Assert.Equal("REWRITE1", image);
            third.Close("F");
        }
        finally { FileHarness.TryDelete(host); }
    }

    private static FileRegistry Of(string organization, string host, FileOpenMode mode)
    {
        if (organization is "sequential") return Sequential(host, lines: false, mode);
        var unit = new FileRegistry();
        if (organization is "relative")
            unit.Registration.RegisterRelative("F", host, recordWidth: 8, optional: false, FileAccessMode.Sequential, relativeKeyDigits: 4, varyMin: -1, varyMax: -1);
        else
            unit.Registration.RegisterIndexed("F", host, recordWidth: 8, optional: false, FileAccessMode.Sequential, primeKey: [new(0, 8)], varyMin: -1, varyMax: -1);
        return Opened(unit, mode);
    }

    /// <summary>In every organization a WRITE and a REWRITE whose lock the host refuses are '51' and change nothing; the same
    /// statement succeeds once the lock can be had, and then holds it.</summary>
    [Theory]
    [InlineData("sequential")]
    [InlineData("relative")]
    [InlineData("indexed")]
    public void AStatementWhoseLockIsRefused_Is51_AndChangesNothing(string organization)
    {
        string host = FileHarness.Tmp("refused");
        var medium = new CompetingHost();
        using var forced = HostRegionLocks.Forcing(medium);
        try
        {
            var seed = Of(organization, host, FileOpenMode.Output);
            Assert.Equal("00", seed.WriteShared("F", TransferRecord.Undivided("RECORD-1"), -1, FileRecordLock.None, FileRetryKind.None, 0, page: null));
            seed.Close("F");

            var writer = Of(organization, host, FileOpenMode.Extend);
            medium.RefuseRecordLocks = true;
            Assert.Equal("51", writer.WriteShared("F", TransferRecord.Undivided("RECORD-2"), -1, FileRecordLock.WithLock, FileRetryKind.Times, 2, page: null));
            medium.RefuseRecordLocks = false;
            Assert.Equal("00", writer.WriteShared("F", TransferRecord.Undivided("RECORD-3"), -1, FileRecordLock.WithLock, FileRetryKind.None, 0, page: null));

            var other = Of(organization, host, FileOpenMode.IO);
            Assert.Equal("00", Read(other, FileRecordLock.None, out string first));
            Assert.Equal("RECORD-1", first);
            Assert.Equal("51", Read(other, FileRecordLock.None, out _));
            writer.Close("F");
            Assert.Equal("00", Read(other, FileRecordLock.None, out string second));
            Assert.Equal("RECORD-3", second);   // the refused WRITE released no record

            medium.RefuseRecordLocks = true;
            Assert.Equal("51", other.RewriteShared("F", TransferRecord.Undivided("RECORD-3"), -1, FileRecordLock.WithLock, FileRetryKind.None, 0));
            medium.RefuseRecordLocks = false;
            other.Close("F");

            // The refused statements left no lock behind.
            var last = Of(organization, host, FileOpenMode.Input);
            Assert.Equal("00", Read(last, FileRecordLock.WithLock, out _));
            Assert.Equal("00", Read(last, FileRecordLock.WithLock, out _));
            Assert.Equal("10", Read(last, FileRecordLock.WithLock, out _));
            last.Close("F");
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>COBOL-85 has no record locks: its READ makes the record available that a later program has locked, and asks the host about no lock at all. The READ of a later edition asks
    /// once, because a locked record is not available to it (§2023:14.9.30.4 GR9), and one that ignores locks does not (GR12).</summary>
    [Theory]
    [InlineData(85, false, "00")]
    [InlineData(2023, true, "00")]
    [InlineData(2023, false, "51")]
    public void A_read_that_no_lock_can_refuse_asks_about_none(int edition, bool ignoring, string expected)
    {
        string host = FileHarness.Tmp("nolock");
        using var forced = HostRegionLocks.Forcing(new CompetingHost());
        try
        {
            Seed(host, lines: false);
            var holder = Sequential(host, lines: false, FileOpenMode.IO);
            Assert.Equal("00", Read(holder, FileRecordLock.WithLock, out _));
            var reader = new FileRegistry();
            reader.Registration.Register("F", host, recordWidth: 8, lineSequential: false, optional: false, varyMin: -1, varyMax: -1, edition: edition);
            if (edition != 85) reader.Sharing.RegisterSharing("F", FileSharing.AllOther, FileLockMode.Manual, multiple: false);
            reader.OpenStatic("F", FileOpenMode.Input);
            Assert.Equal("00", reader.Status("F"));
            int questions = 0;
            CompetingHost.OnThisFlow.Value = offset => { if (offset != HostRegionLocks.AppendByte) questions++; };   // a fill holds the end of the file, whoever locks what
            Assert.Equal(expected, reader.ReadShared("F", previous: false, FileRecordLock.None, advancingOnLock: false, ignoring, FileRetryKind.None, 0, out string image));
            CompetingHost.OnThisFlow.Value = null;
            Assert.Equal(expected == "00" ? "RECORD-1" : "", image);
            if (expected == "00") Assert.Equal(0, questions); else Assert.NotEqual(0, questions);
            reader.Close("F");
            holder.Close("F");
        }
        finally { FileHarness.TryDelete(host); }
    }
}
