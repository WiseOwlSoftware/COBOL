// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Sharing;

namespace WiseOwl.Cobol.Runtime.IO.Host;

/// <summary>
/// A connector's endpoint on the host's region locks: the one primitive by which a run unit tells another run unit
/// about a record lock (ISO §2023:9.1.16) or claims a keyed store for the length of one statement.
/// A region is one "byte" of the map in <see cref="HostRegionLocks"/>; the endpoint says "hold byte N" (exclusively, or
/// shared, waiting or not), "does anybody ELSE hold byte N" and "give byte N back", and gives everything it holds back
/// when it is disposed. The policy that uses it (which bytes, when) is <see cref="KeyedConnector"/>'s (the store
/// mutex) and <see cref="RecordLockTable"/>'s (record locks).
/// <para><b>One endpoint per connector handle, made by the host of the process</b> (<see cref="IRegionLockHost"/>,
/// <see cref="HostRegionLocks.HostOfThisProcess"/>): <see cref="HandleRegionLocks"/> where the lock is a property of the
/// connector's own open handle (Windows <c>LockFileEx</c>, Linux open-file-description locks), and
/// <see cref="SidecarRegionLocks"/> where the kernel has neither (macOS and the other Unixes) and the lock is a file per
/// holder beside the physical file. Two endpoints conflict with each other exactly as two processes do, whichever host
/// made them, so two run units in one process behave as two processes.</para>
/// </summary>
internal abstract class RegionLocks(bool writable) : IDisposable
{
    /// <summary>Whether the connector's handle is open for writing, so it can hold an exclusive lock on a host that
    /// needs one (<see cref="ExclusiveNeedsWritableHandle"/>).</summary>
    internal bool Writable { get; } = writable;

    /// <summary>Whether an exclusive hold needs a handle open for writing. Linux refuses one through a read-only
    /// descriptor (<c>EBADF</c>), so a reader there holds shared and tests. Windows' <c>LockFileEx</c> takes an exclusive
    /// lock through any handle with read or write access, and its locks are per handle, so a shared hold there cannot be
    /// tested through the same handle: the test's exclusive request meets the handle's own hold and answers
    /// <see cref="RegionLockResult.Held"/> with nobody else holding the byte. A Windows reader therefore holds exclusively
    /// and never tests (testing through its own handle would refuse every READ WITH LOCK through an <c>OPEN INPUT</c>
    /// connector, and its lock would never be set). A lock file has no such limit.</summary>
    internal abstract bool ExclusiveNeedsWritableHandle { get; }

    /// <summary>Can this endpoint publish an exclusive hold at all (<see cref="Writable"/>, or a host that does not
    /// need it)?</summary>
    internal bool CanHoldExclusive => Writable || !ExclusiveNeedsWritableHandle;

    /// <summary>Hold <paramref name="offset"/> (exclusively, or shared when <paramref name="exclusive"/> is false)
    /// waiting for a conflicting holder to give it back when <paramref name="wait"/>; otherwise a conflicting holder
    /// answers <see cref="RegionLockResult.Held"/> at once. A shared hold exists because Linux refuses an exclusive lock
    /// through a descriptor that is not open for writing: a reader holds the store mutex shared (it never changes the
    /// store), which every exclusive request and every <see cref="HeldByAnother"/> test still sees. Holds do not stack: a
    /// byte this endpoint already holds at least as strongly is Ok at once, and one <see cref="Release"/> gives it back.</summary>
    internal abstract RegionLockResult Hold(long offset, bool exclusive, bool wait);

    /// <summary>Does a holder other than this endpoint hold <paramref name="offset"/>, in any mode? Nothing is kept.
    /// Never asked about a byte this endpoint itself holds on a per-handle host: on Linux the answer would be "free"
    /// and on Windows "held", and the caller (<see cref="RecordLockTable"/>) knows its own locks exactly.</summary>
    internal abstract RegionLockResult HeldByAnother(long offset);

    /// <summary>Give back <paramref name="offset"/>. Giving back a byte this endpoint does not hold is a no-op.</summary>
    internal abstract void Release(long offset);

    /// <summary>Give back everything this endpoint holds, explicitly, never left to the close of the handle, which the
    /// endpoint's owner closes only after this. Idempotent. The connector's handle is not the endpoint's
    /// to close.</summary>
    public abstract void Dispose();
}
