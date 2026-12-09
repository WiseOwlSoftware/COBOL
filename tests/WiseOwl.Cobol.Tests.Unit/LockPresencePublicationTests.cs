// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Microsoft.Win32.SafeHandles;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ AN ENDPOINT NEVER HOLDS A PUBLISHED RECORD BYTE WITHOUT ITS PRESENCE BYTE (kb/Work PB6549). Every other run unit asks the
/// presence byte first and skips the per-record question when it is not held (<see cref="PhysicalFileTable.AnotherRunUnitHoldsLocks"/>),
/// so §2023:9.1.16's <i>"While locked by a given file connector, a record is not accessible to another file connector"</i> holds
/// across run units only while the presence byte is held whenever a record byte is. The presence hold's result used to be
/// discarded: one refused hold left the endpoint's count at one, no later lock asked for the byte again, and every record lock
/// the endpoint published afterwards read as free to every other run unit.
/// </summary>
public sealed class LockPresencePublicationTests
{
    /// <summary>The host of this process, whose endpoints refuse the FIRST presence-byte hold any of them is asked for, as a host
    /// does on a full volume or with its descriptors exhausted (<see cref="RegionLockResult.Unavailable"/>).</summary>
    private sealed class RefusingFirstPresenceHost : IRegionLockHost
    {
        internal bool Refused;

        public RegionLocks Open(SafeFileHandle handle, string hostPath, bool writable) =>
            new Endpoint(HostRegionLocks.HostOfThisProcess.Open(handle, hostPath, writable), this);

        private sealed class Endpoint(RegionLocks inner, RefusingFirstPresenceHost host) : RegionLocks(inner.Writable)
        {
            internal override bool ExclusiveNeedsWritableHandle => inner.ExclusiveNeedsWritableHandle;

            internal override RegionLockResult Hold(long offset, bool exclusive, bool wait)
            {
                if (offset == HostRegionLocks.LockPresenceByte && !host.Refused)
                {
                    host.Refused = true;
                    return RegionLockResult.Unavailable;
                }
                return inner.Hold(offset, exclusive, wait);
            }

            internal override RegionLockResult HeldByAnother(long offset) => inner.HeldByAnother(offset);

            internal override void Release(long offset) => inner.Release(offset);

            public override void Dispose() => inner.Dispose();
        }
    }

    /// <summary>The host of this process, whose endpoints answer every presence-byte hold that does NOT wait
    /// <see cref="RegionLockResult.Held"/>: the answer a Windows host gives while another run unit's question
    /// (<see cref="RegionLocks.HeldByAnother"/>, an exclusive hold of an instant) has the byte. A hold that waits outlasts the
    /// question and is the host's own (review R1-1 of train 20261202T021822Z).</summary>
    private sealed class QuestionInFlightHost : IRegionLockHost
    {
        internal int NonWaitingPresenceHolds;

        public RegionLocks Open(SafeFileHandle handle, string hostPath, bool writable) =>
            new Endpoint(HostRegionLocks.HostOfThisProcess.Open(handle, hostPath, writable), this);

        private sealed class Endpoint(RegionLocks inner, QuestionInFlightHost host) : RegionLocks(inner.Writable)
        {
            internal override bool ExclusiveNeedsWritableHandle => inner.ExclusiveNeedsWritableHandle;

            internal override RegionLockResult Hold(long offset, bool exclusive, bool wait)
            {
                if (offset == HostRegionLocks.LockPresenceByte && !wait)
                {
                    host.NonWaitingPresenceHolds++;
                    return RegionLockResult.Held;
                }
                return inner.Hold(offset, exclusive, wait);
            }

            internal override RegionLockResult HeldByAnother(long offset) => inner.HeldByAnother(offset);

            internal override void Release(long offset) => inner.Release(offset);

            public override void Dispose() => inner.Dispose();
        }
    }

    private static FileRegistry Open(string host, string name)
    {
        var reg = new FileRegistry();
        reg.RegisterIndexed(name, host, recordWidth: 8, optional: false, accessMode: (int)KeyedAccess.Dynamic,
            primeKey: [new(0, 4)], varyMin: -1, varyMax: -1);
        reg.RegisterSharing(name, FileSharing.AllOther, FileLockMode.Manual, multiple: true);
        reg.OpenStatic(name, FileOpenMode.IO);
        Assert.Equal("00", reg.Status(name));
        return reg;
    }

    private static string Read(FileRegistry reg, string name, string key, FileRecordLock phrase) =>
        reg.ReadKeyedShared(name, keyIndex: -1, key + "    ", phrase, ignoringLock: false, FileRetryKind.None, 0, out _);

    /// <summary>Run unit A's first record lock meets a refused presence byte: that lock is A's table alone (the host carried
    /// neither byte). A's SECOND lock asks for the presence byte again, gets it, and publishes its record, so run unit B's
    /// READ of that record answers '51' (§2023:9.1.16: a locked record is not accessible to another file connector). B's own
    /// table is empty and its READ requests no lock, so only the presence byte tells it to ask the host about the record:
    /// before PB6549 A's second lock found the endpoint's count at one, never asked, and B read the locked record: '00'.</summary>
    [Fact]
    public void ARefusedPresenceByte_IsAskedAgain_AndTheNextLockIsSeenByAnotherRunUnit()
    {
        string host = FileHarness.Tmp("pb6549");
        try
        {
            var seed = new FileRegistry();
            seed.RegisterIndexed("S", host, recordWidth: 8, optional: false, accessMode: (int)KeyedAccess.Dynamic,
                primeKey: [new(0, 4)], varyMin: -1, varyMax: -1);
            seed.OpenStatic("S", FileOpenMode.Output);
            foreach (string record in new[] { "0001AAAA", "0002BBBB" })
                Assert.Equal("00", seed.WriteShared("S", record, -1, FileRecordLock.None, FileRetryKind.None, 0, page: null));
            seed.Close("S");

            var refusing = new RefusingFirstPresenceHost();
            FileRegistry a;
            using (HostRegionLocks.Forcing(refusing)) a = Open(host, "A");
            var b = Open(host, "B");

            Assert.Equal("00", Read(a, "A", "0001", FileRecordLock.WithLock));
            Assert.True(refusing.Refused, "the probe's refusal never fired: A's first lock asked for no presence byte");
            Assert.Equal("00", Read(a, "A", "0002", FileRecordLock.WithLock));

            Assert.Equal("51", Read(b, "B", "0002", FileRecordLock.None));
            a.CloseAll();
            Assert.Equal("00", Read(b, "B", "0002", FileRecordLock.None));
            b.CloseAll();
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>Run unit A's FIRST record lock meets another run unit's question on the presence byte. The question holds the
    /// byte for an instant, so the publication waits it out and A's record is published: run unit B's READ of it answers '51'
    /// (§2023:9.1.16). Before review R1-1 the hold did not wait, read the question as a refusal, gave the record byte back, and
    /// B read the record A had locked: '00'.</summary>
    [Fact]
    public void APresenceByteUnderAnotherRunUnitsQuestion_IsWaitedFor_AndTheLockIsSeenByAnotherRunUnit()
    {
        string host = FileHarness.Tmp("pb6549q");
        try
        {
            var seed = new FileRegistry();
            seed.RegisterIndexed("S", host, recordWidth: 8, optional: false, accessMode: (int)KeyedAccess.Dynamic,
                primeKey: [new(0, 4)], varyMin: -1, varyMax: -1);
            seed.OpenStatic("S", FileOpenMode.Output);
            Assert.Equal("00", seed.WriteShared("S", "0001AAAA", -1, FileRecordLock.None, FileRetryKind.None, 0, page: null));
            seed.Close("S");

            var questioned = new QuestionInFlightHost();
            FileRegistry a;
            using (HostRegionLocks.Forcing(questioned)) a = Open(host, "A");
            var b = Open(host, "B");

            Assert.Equal("00", Read(a, "A", "0001", FileRecordLock.WithLock));
            Assert.Equal(0, questioned.NonWaitingPresenceHolds);

            Assert.Equal("51", Read(b, "B", "0001", FileRecordLock.None));
            a.CloseAll();
            Assert.Equal("00", Read(b, "B", "0001", FileRecordLock.None));
            b.CloseAll();
        }
        finally { FileHarness.TryDelete(host); }
    }
}
