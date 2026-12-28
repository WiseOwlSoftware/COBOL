// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// <see cref="BoundedRecordLocks"/>: a record locked by one file connector is not accessible to another "in the same or a different run unit" (ISO §2023:9.1.16),
/// however many records a transaction has locked and whatever their keys, and the host that walks its locks at each request never has more than a constant number of
/// them to walk. Over the lock files on every machine, and over the host of this process where it is such a host (Linux).
/// </summary>
[Trait("Host", "ReFS")]
public sealed class BoundedRecordLocksTests
{
    public static TheoryData<RegionHostKind> Hosts()
    {
        var hosts = new TheoryData<RegionHostKind> { RegionHostKind.LockFiles };
        if (HostRegionLocks.HostOfThisProcess.HoldCost != HoldCost.Independent) hosts.Add(RegionHostKind.OfThisProcess);
        return hosts;
    }

    /// <summary>One physical file and the endpoints open on it.</summary>
    private sealed class Site(RegionHostKind kind) : IDisposable
    {
        private readonly List<IDisposable> _owned = [];

        internal string Directory { get; } = ScratchDirectory.Create("bounded-");

        internal string File => Path.Combine(Directory, "data.dat");

        internal string LockDirectory => SidecarLockFiles.LockDirectoryOf(File);

        internal BoundedRecordLocks Endpoint() => Endpoint(out _);

        internal BoundedRecordLocks Endpoint(out RegionLocks host)
        {
            var stream = HostStream.Open(File, FileMode.OpenOrCreate, FileAccess.ReadWrite, FileShare.ReadWrite, bufferSize: 1, FileOptions.None);
            _owned.Add(stream);
            host = (kind == RegionHostKind.LockFiles ? SidecarRegionLocks.Host : HostRegionLocks.HostOfThisProcess).Open(stream.SafeFileHandle, File, writable: true);
            var bounded = new BoundedRecordLocks(host, File, adjacentAreOne: kind == RegionHostKind.OfThisProcess);
            _owned.Add(bounded);
            return bounded;
        }

        internal string[] Logs() => System.IO.Directory.Exists(LockDirectory) ? System.IO.Directory.GetFiles(LockDirectory, "locks-*") : [];

        public void Dispose()
        {
            for (int i = _owned.Count - 1; i >= 0; i--) _owned[i].Dispose();
            ScratchDirectory.Remove(Directory);
        }
    }

    /// <summary>The byte of the <paramref name="n"/>-th record: keys that end in a letter, whose bytes lie apart.</summary>
    private static long Record(int n) => HostRegionLocks.RecordLockByte("K" + n.ToString("D6", CultureInfo.InvariantCulture) + "z");

    /// <summary>The guard of the time: at n and at 4n locked records the host holds the same bounded number of entries, and an asker that asks a question after
    /// every lock reads each entry of the log once. Every record is refused to the asker, every other is free, and the last release leaves no file.</summary>
    [Theory]
    [MemberData(nameof(Hosts))]
    public void ManyLocks_AreAConstantNumberOfHostEntries_AndEachIsReadOnce(RegionHostKind kind)
    {
        using var site = new Site(kind);
        foreach (int records in (int[])[600, 2_400])
        {
            var holder = site.Endpoint();
            var asker = site.Endpoint();
            int read = 0;
            BoundedRecordLocks.EntriesRead.Value = n => read += n;
            try
            {
                for (int n = 0; n < records; n++)
                {
                    Assert.Equal(RegionLockResult.Ok, holder.Hold(Record(n), exclusive: true, wait: false));
                    Assert.True(holder.HostEntries <= BoundedRecordLocks.MostHostHolds);
                    Assert.Equal(RegionLockResult.Held, asker.HeldByAnother(Record(n)));
                }
                Assert.Equal(records - BoundedRecordLocks.MostHostHolds, read);
                for (int n = 0; n < records; n += 50)
                {
                    Assert.Equal(RegionLockResult.Held, asker.Hold(Record(n), exclusive: true, wait: false));
                    Assert.Equal(RegionLockResult.Ok, asker.HeldByAnother(Record(records + n)));
                    Assert.Equal(RegionLockResult.Ok, holder.Hold(Record(n), exclusive: true, wait: false));   // its own lock, again
                }
                Assert.Equal(records - BoundedRecordLocks.MostHostHolds, read);

                holder.Release(Record(records - 1));
                Assert.Equal(RegionLockResult.Ok, asker.Hold(Record(records - 1), exclusive: true, wait: false));
                Assert.Equal(RegionLockResult.Held, holder.Hold(Record(records - 1), exclusive: true, wait: false));   // refused by the host's hold, through the log
                Assert.Equal(2, site.Logs().Length);
                for (int n = 0; n < records - 1; n++) holder.Release(Record(n));
                Assert.Empty(site.Logs());
                for (int n = 0; n < records - 1; n += 50) Assert.Equal(RegionLockResult.Ok, asker.HeldByAnother(Record(n)));
                Assert.Equal(RegionLockResult.Held, holder.HeldByAnother(Record(records - 1)));
            }
            finally { BoundedRecordLocks.EntriesRead.Value = null; }
            holder.Dispose();
            asker.Dispose();
        }
    }

    /// <summary>Two endpoints that both have a log exclude each other from what is in it, in both directions, and one that closes gives everything back.</summary>
    [Theory]
    [MemberData(nameof(Hosts))]
    public void TwoLogs_ExcludeEachOther(RegionHostKind kind)
    {
        using var site = new Site(kind);
        var a = site.Endpoint();
        var b = site.Endpoint();
        for (int n = 0; n < 400; n++) Assert.Equal(RegionLockResult.Ok, a.Hold(Record(n), exclusive: true, wait: false));
        for (int n = 400; n < 800; n++) Assert.Equal(RegionLockResult.Ok, b.Hold(Record(n), exclusive: true, wait: false));
        Assert.Equal(4, site.Logs().Length);
        foreach (int n in (int[])[0, 399]) Assert.Equal(RegionLockResult.Held, b.Hold(Record(n), exclusive: true, wait: false));
        foreach (int n in (int[])[400, 799]) Assert.Equal(RegionLockResult.Held, a.Hold(Record(n), exclusive: true, wait: false));
        a.Dispose();
        foreach (int n in (int[])[0, 399]) Assert.Equal(RegionLockResult.Ok, b.Hold(Record(n), exclusive: true, wait: false));
        b.Dispose();
        Assert.Empty(site.Logs());
    }

    /// <summary>The locks in the log of a run unit that was killed are nobody's, and its files go: found by an asker while another log is in force, and by the next
    /// endpoint that opens the file.</summary>
    [Theory]
    [MemberData(nameof(Hosts))]
    public void TheLogOfAKilledRunUnit_HoldsNothing(RegionHostKind kind)
    {
        using var site = new Site(kind);
        var live = site.Endpoint();
        for (int n = 0; n < 300; n++) Assert.Equal(RegionLockResult.Ok, live.Hold(Record(n), exclusive: true, wait: false));
        var asker = site.Endpoint();
        Leave();
        Assert.Equal(RegionLockResult.Ok, asker.HeldByAnother(Record(1_000)));
        Assert.Equal(RegionLockResult.Held, asker.HeldByAnother(Record(299)));
        Assert.Equal(2, site.Logs().Length);
        live.Dispose();
        Leave();
        site.Endpoint();
        Assert.Empty(site.Logs());

        // What a killed run unit leaves: a holder nothing holds open, and its entries.
        void Leave()
        {
            Directory.CreateDirectory(site.LockDirectory);
            string dead = Path.Combine(site.LockDirectory, "locks-" + Guid.NewGuid().ToString("N"));
            File.WriteAllBytes(dead + ".log", BitConverter.GetBytes(Record(1_000)));
            File.WriteAllText(dead + ".live", "");
        }
    }

    /// <summary>A log that is announced and cannot be found (the file was reached by the name of another directory) refuses every record: never a silent grant.</summary>
    [Theory]
    [MemberData(nameof(Hosts))]
    public void ALogThatCannotBeFound_RefusesTheRecord(RegionHostKind kind)
    {
        using var site = new Site(kind);
        var asker = site.Endpoint();
        site.Endpoint(out var elsewhere);
        Assert.Equal(RegionLockResult.Ok, elsewhere.Hold(HostRegionLocks.LockLogByte, exclusive: false, wait: false));
        Assert.Equal(RegionLockResult.Held, asker.HeldByAnother(Record(1)));
        Assert.Equal(RegionLockResult.Held, asker.Hold(Record(1), exclusive: true, wait: false));
        elsewhere.Release(HostRegionLocks.LockLogByte);
        Assert.Equal(RegionLockResult.Ok, asker.Hold(Record(1), exclusive: true, wait: false));
    }
}
