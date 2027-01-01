// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Microsoft.Win32.SafeHandles;
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// The linux host of <see cref="RunUnitFileLock"/>: each column is one byte of the physical file,
/// published as a shared open-file-description lock through a read-only descriptor of its own
/// (<see cref="OfdRegionLocks"/>), at <c>2^62 +</c> the column's <see cref="RunUnitFileLock.WireNumber"/>. Publishing
/// first and then asking <c>F_OFD_GETLK</c> (which never reports a lock the asking description holds itself) is what
/// makes two simultaneous OPENs unable to pass each other without a mutex, and the lock dies with its descriptor, so a
/// run unit that is killed releases it.
/// </summary>
internal sealed class OfdColumnLockHost : ColumnLockProtocol
{
    internal static readonly OfdColumnLockHost Instance = new();

    private static readonly int ColumnCount = Enum.GetValues<ExistingSharingColumn>().Length;

    /// <summary>The byte a column is published on. A WIRE VALUE (see <see cref="RunUnitFileLock.WireNumber"/>).</summary>
    private static long ByteOf(ExistingSharingColumn column) => HostRegionLocks.RegionBase + RunUnitFileLock.WireNumber(column);

    /// <summary>A request through a description of its own, or through a superseded hold's: <c>F_OFD_GETLK</c> never reports a
    /// lock the asking description holds itself, so the test already leaves the old column out, and the new one is published
    /// beside it before the old is given back. <c>owesWrites</c> is not published: the share mode of this host is one advisory
    /// <c>flock</c> that no writable handle refuses a reader of (<see cref="HostFile.ShareModesAreMandatory"/>), so no share
    /// mode yields.</summary>
    private protected override ColumnRequest? Begin(string hostPath, ExistingSharingColumn own, IDisposable? supersedes,
        out RunUnitFileLock.Outcome failure)
    {
        failure = RunUnitFileLock.Outcome.Unavailable;
        var previous = supersedes is Held { Region: not null } live ? live : null;
        var region = previous?.Region ?? OfdRegionLocks.Open(hostPath);
        return region is null ? null : new Request(region, previous);
    }

    /// <summary>One request's bytes on <paramref name="region"/>: the column it publishes, beside <paramref name="previous"/>'s.</summary>
    private sealed class Request(SafeFileHandle region, Held? previous) : ColumnRequest
    {
        private ExistingSharingColumn _own;

        public override ColumnPublication Publish(ExistingSharingColumn own, bool owesWrites)
        {
            _own = own;
            return OfdRegionLocks.Hold(region, ByteOf(own), exclusive: false, wait: false) switch
            {
                RegionLockResult.Held => ColumnPublication.Conflict,   // someone holds our byte exclusively: not our protocol, not ours to override
                RegionLockResult.Unavailable => ColumnPublication.Unavailable,
                _ => ColumnPublication.Published,
            };
        }

        public override RegionLockResult OthersHold(IReadOnlyList<ExistingSharingColumn> refused)
        {
            foreach (var column in refused)
                if (OfdRegionLocks.HeldByAnother(region, ByteOf(column)) is var found && found != RegionLockResult.Ok) return found;
            return RegionLockResult.Ok;
        }

        public override IDisposable Keep()
        {
            if (previous is null) return new Held(region, _own);
            if (previous.Own != _own) OfdRegionLocks.Release(region, ByteOf(previous.Own), 1);
            previous.Own = _own;
            return previous;
        }

        /// <summary>A superseded description stays as it was: only the byte this request added is given back.</summary>
        public override void Abandon()
        {
            if (previous is null) Give(region);
            else if (previous.Own != _own) OfdRegionLocks.Release(region, ByteOf(_own), 1);
        }
    }

    /// <summary>Unlock every protocol byte, THEN close the description (see <see cref="OfdRegionLocks.Release"/>).</summary>
    private static void Give(SafeFileHandle region)
    {
        OfdRegionLocks.Release(region, HostRegionLocks.RegionBase, ColumnCount);
        region.Dispose();
    }

    /// <summary>The published column: disposing it unlocks every protocol byte, then closes the description (<see cref="Give"/>).
    /// Idempotent.</summary>
    private sealed class Held(SafeFileHandle region, ExistingSharingColumn own) : IHoldOnTheFile
    {
        private SafeFileHandle? _region = region;

        /// <summary>The description, or null once given back.</summary>
        internal SafeFileHandle? Region => _region;

        /// <inheritdoc/>
        public SafeFileHandle? File => _region;

        /// <summary>The column published on it now; a superseding request moves it.</summary>
        internal ExistingSharingColumn Own { get; set; } = own;

        public void Dispose()
        {
            if (_region is { } held) Give(held);
            _region = null;
        }
    }
}
