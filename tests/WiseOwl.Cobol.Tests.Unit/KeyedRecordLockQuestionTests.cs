// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Microsoft.Win32.SafeHandles;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using static WiseOwl.Cobol.Tests.Shared.FileHarness;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// A statement on a shared RELATIVE or INDEXED file asks the host once whether another run unit has its record locked: inside the store's
/// mutex the answer stays true until the statement ends or waits (<see cref="FileConnector.FoundUnlocked"/>). §2023:9.1.16: <i>"While locked
/// by a given file connector, a record is not accessible to another file connector in the same or a different run unit"</i>. A second
/// <see cref="FileRegistry"/> is a second run unit here.
/// </summary>
public sealed class KeyedRecordLockQuestionTests
{
    /// <summary>The host of this process; it notes what its endpoints are asked about the locks of records.</summary>
    private sealed class ListeningHost : IRegionLockHost
    {
        public HoldCost HoldCost => HostRegionLocks.HostOfThisProcess.HoldCost;

        /// <summary>Holds and questions of a record's byte.</summary>
        internal int OfARecord;

        /// <summary>Holds and questions of the byte that says whether any record is locked.</summary>
        internal int OfAnyRecord;

        private readonly HashSet<long> _records =
            [.. Enumerable.Range(1, 9).SelectMany(n => new[] { HostRegionLocks.RecordLockByte($"{n}"), HostRegionLocks.RecordLockByte($"{n:0000}") })];

        public RegionLocks Open(SafeFileHandle handle, string hostPath, bool writable) =>
            new Endpoint(HostRegionLocks.HostOfThisProcess.Open(handle, hostPath, writable), this);

        private void Note(long offset)
        {
            if (offset == HostRegionLocks.LockPresenceByte) OfAnyRecord++;
            else if (_records.Contains(offset)) OfARecord++;
        }

        private sealed class Endpoint(RegionLocks inner, ListeningHost host) : RegionLocks(inner.Writable)
        {
            internal override bool ExclusiveNeedsWritableHandle => inner.ExclusiveNeedsWritableHandle;

            internal override RegionLockResult Hold(long offset, bool exclusive, bool wait)
            {
                host.Note(offset);
                return inner.Hold(offset, exclusive, wait);
            }

            internal override RegionLockResult HeldByAnother(long offset)
            {
                host.Note(offset);
                return inner.HeldByAnother(offset);
            }

            internal override void Release(long offset) => inner.Release(offset);

            public override void Dispose() => inner.Dispose();
        }
    }

    private static FileRegistry OpenIO(string host, FileOrg org, FileLockMode lockMode = FileLockMode.Manual)
    {
        var reg = new FileRegistry();
        Register(reg, "F", host, org, lockMode: lockMode);
        reg.OpenStatic("F", FileOpenMode.IO);
        Assert.Equal("00", reg.Status("F"));
        return reg;
    }

    /// <summary>Whether some run unit says that it has a record of the file locked.</summary>
    private static bool AnyRecordIsLocked(string host)
    {
        using var probe = HostStream.Open(host, FileMode.Open, FileAccess.ReadWrite, FileShare.ReadWrite, bufferSize: 1, FileOptions.None);
        using var regions = HostRegionLocks.Open(probe.SafeFileHandle, host, writable: true);
        var answer = regions.HeldByAnother(HostRegionLocks.LockPresenceByte);
        Assert.NotEqual(RegionLockResult.Unavailable, answer);
        return answer == RegionLockResult.Held;
    }

    /// <summary>LOCK MODE AUTOMATIC, single record locking: each READ gives back the lock of the READ before it and sets its own
    /// (§2023:12.4.5.9.4 GR6), and taking the lock is the question. A REWRITE of a record that is not locked asks for that record, and no more.</summary>
    [Theory]
    [InlineData(FileOrg.Relative)]
    [InlineData(FileOrg.Indexed)]
    public void AStatementAsksTheHostAboutARecordsLockOnce(FileOrg org)
    {
        string host = Tmp($"asks-{org}");
        try
        {
            Seed(host, org, ["AAAA", "BBBB", "CCCC", "DDDD"]);
            var listening = new ListeningHost();
            FileRegistry a;
            using (HostRegionLocks.Forcing(listening)) a = OpenIO(host, org, FileLockMode.Automatic);
            Assert.Equal("00", ReadNext(a, "F", out _));

            (listening.OfARecord, listening.OfAnyRecord) = (0, 0);
            Assert.Equal("00", ReadNext(a, "F", out string second));
            Assert.Equal(Rec(2, "BBBB"), second);
            Assert.Equal((1, 0), (listening.OfARecord, listening.OfAnyRecord));

            (listening.OfARecord, listening.OfAnyRecord) = (0, 0);
            Assert.Equal("00", Read(a, "F", org, 4, out string fourth));
            Assert.Equal(Rec(4, "DDDD"), fourth);
            Assert.Equal((1, 0), (listening.OfARecord, listening.OfAnyRecord));

            a.Unlock("F", records: true);
            (listening.OfARecord, listening.OfAnyRecord) = (0, 0);
            Assert.Equal("00", Rewrite(a, "F", org, 3, "cccc"));
            Assert.Equal((1, 0), (listening.OfARecord, listening.OfAnyRecord));
            a.CloseAll();
        }
        finally { TryDelete(host); }
    }

    /// <summary>The byte that says that a record is locked stays through a statement that changes one lock for another, and is given back at
    /// the end of the statement that leaves none, whether that was successful or not.</summary>
    [Theory]
    [InlineData(FileOrg.Relative, true)]
    [InlineData(FileOrg.Indexed, true)]
    [InlineData(FileOrg.Relative, false)]
    [InlineData(FileOrg.Indexed, false)]
    public void AStatementThatLeavesNoLockSaysSo(FileOrg org, bool successful)
    {
        string host = Tmp($"leaves-{org}");
        try
        {
            Seed(host, org, ["AAAA", "BBBB"]);
            var a = OpenIO(host, org);
            Assert.False(AnyRecordIsLocked(host));
            Assert.Equal("00", Read(a, "F", org, 1, out _, phrase: FileRecordLock.WithLock));
            Assert.True(AnyRecordIsLocked(host));
            Assert.Equal("00", Read(a, "F", org, 2, out _, phrase: FileRecordLock.WithLock));
            Assert.True(AnyRecordIsLocked(host));

            if (successful) Assert.Equal("00", Read(a, "F", org, 1, out _));
            else Assert.Equal("23", Read(a, "F", org, 7, out _, phrase: FileRecordLock.WithLock));
            Assert.False(AnyRecordIsLocked(host));
            a.CloseAll();
        }
        finally { TryDelete(host); }
    }

    /// <summary>A connector that holds the most locks it may (§2023:12.4.5.9.4 GR7) meets a record another run unit has locked with '51'
    /// (§2023:9.1.13.8 GR1), and a free one with '54' (GR4).</summary>
    [Theory]
    [InlineData(FileOrg.Relative)]
    [InlineData(FileOrg.Indexed)]
    public void ALockedRecordIs51_AlsoForAConnectorThatMaySetNoMoreLocks(FileOrg org)
    {
        string host = Tmp($"limit-{org}");
        try
        {
            Seed(host, org, [.. Enumerable.Repeat("AAAA", 17)]);
            var a = OpenIO(host, org);
            var b = new FileRegistry();
            Register(b, "F", host, org, sharing: null);
            b.Sharing.RegisterSharing("F", FileSharing.AllOther, FileLockMode.Manual, multiple: true);
            b.OpenStatic("F", FileOpenMode.IO);
            for (int n = 1; n <= 15; n++) Assert.Equal("00", Read(b, "F", org, n, out _, phrase: FileRecordLock.WithLock));
            Assert.Equal("00", Read(a, "F", org, 16, out _, phrase: FileRecordLock.WithLock));

            Assert.Equal("51", Read(b, "F", org, 16, out string locked, phrase: FileRecordLock.WithLock));
            Assert.Equal("", locked);
            Assert.Equal("54", Read(b, "F", org, 17, out string free, phrase: FileRecordLock.WithLock));
            Assert.Equal("", free);
            a.CloseAll();
            b.CloseAll();
        }
        finally { TryDelete(host); }
    }

    /// <summary>What a READ NEXT found before it waited for a lock (§2023:14.7.9.3) is forgotten: while it waits, the holder rewrites the
    /// record, or deletes it, or brings one ahead of it, and the READ gives the record that is next then (§2023:14.9.30.4 GR21), as it is
    /// then, and has that one locked.</summary>
    [Theory]
    [InlineData(FileOrg.Relative, "rewrite")]
    [InlineData(FileOrg.Indexed, "rewrite")]
    [InlineData(FileOrg.Relative, "delete")]
    [InlineData(FileOrg.Indexed, "delete")]
    [InlineData(FileOrg.Relative, "write")]
    [InlineData(FileOrg.Indexed, "write")]
    public void AReadThatWaitedGivesTheRecordThatIsNextThen(FileOrg org, string change)
    {
        string host = Tmp($"waited-{org}-{change}");
        try
        {
            Seed(host, org, [(3, "CCCC"), (5, "EEEE")]);
            var a = OpenIO(host, org);
            var b = OpenIO(host, org);
            Assert.Equal("00", Read(a, "F", org, 3, out _, phrase: FileRecordLock.WithLock));

            int pauses = 0;
            RetryDiscipline.PauseObserver.Value = _ =>
            {
                if (pauses++ > 0) return;
                Assert.Equal("00", change switch
                {
                    "rewrite" => Rewrite(a, "F", org, 3, "cccc"),
                    "delete" => Delete(a, "F", org, 3),
                    _ => Write(a, "F", org, 2, "BBBB"),
                });
                a.Unlock("F", records: true);
            };
            string status, image;
            try
            {
                status = b.ReadShared("F", previous: false, FileRecordLock.WithLock, advancingOnLock: false, ignoringLock: false,
                    FileRetryKind.Times, 2, out image);
            }
            finally { RetryDiscipline.PauseObserver.Value = null; }

            Assert.Equal("00", status);
            Assert.Equal(1, pauses);
            var (next, payload) = change switch { "rewrite" => (3, "cccc"), "delete" => (5, "EEEE"), _ => (2, "BBBB") };
            Assert.Equal(Rec(next, payload), image);

            // B has the record it was given locked, and no other.
            Assert.Equal("51", Read(a, "F", org, next, out _, phrase: FileRecordLock.WithLock));
            int other = next == 5 ? 3 : 5;
            Assert.Equal(change == "delete" ? "23" : "00", Read(a, "F", org, other, out _, phrase: FileRecordLock.WithLock));
            if (change == "write") Assert.Equal("00", Read(a, "F", org, 3, out _, phrase: FileRecordLock.WithLock));
            a.CloseAll();
            b.CloseAll();
        }
        finally { TryDelete(host); }
    }
}
