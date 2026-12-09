// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// ⛔ WHAT THE RUN UNIT KNOWS ABOUT THE CROSS-RUN-UNIT MUTEX OF ONE KEYED STORE (kb/Work PB2660; ISO §2023:9.1.15, <i>"Multiple
/// paths of access may exist in the same runtime element, contained elements, separate runtime elements within the same run
/// unit, or runtime elements in different run units"</i>): how many of its statements are inside it, and through which endpoint
/// it is held. One per <see cref="KeyedStore"/> (<see cref="KeyedStore.Statement"/>), so every connector of the run unit on the
/// physical file shares it: a run unit is one thread of control, so a nested entry re-enters rather than deadlocking against
/// itself. This type owns the count and the hold and nothing else; what a coherent entry reads and settles once it holds the
/// mutex is the connector's statement entry (<c>KeyedConnector.Enter</c>; DESIGN-runtime-library.md 2.2.1.7; kb/Work PB6431,
/// PB6432).
/// </summary>
internal sealed class StoreStatementMutex
{
    /// <summary>How many statements of this run unit are inside the store's cross-run-unit mutex.</summary>
    private int _depth;

    /// <summary>The endpoint holding the mutex while <see cref="_depth"/> is non-zero — null when no statement is inside it, or
    /// when the host cannot carry the lock.</summary>
    private RegionLocks? _holder;

    /// <summary>Whether a statement of this run unit is inside the mutex.</summary>
    internal bool Inside => _depth > 0;

    /// <summary>Whether the mutex is held through an endpoint (the host carries the lock).</summary>
    internal bool Held => _holder is not null;

    /// <summary>Count one more statement inside; true when it is the OUTERMOST, which must take the mutex (<see cref="Hold"/>).</summary>
    internal bool EnterOutermost() => _depth++ == 0;

    /// <summary>Take the mutex through <paramref name="regions"/> (<see cref="HostRegionLocks.HoldStoreMutex"/>), waiting for another
    /// run unit's statement to finish; a host that cannot carry the lock leaves it unheld (DOC-A.1-75).</summary>
    internal void Hold(RegionLocks regions) =>
        _holder = HostRegionLocks.HoldStoreMutex(regions) == RegionLockResult.Ok ? regions : null;

    /// <summary>Let go of the mutex, the statement count unchanged.</summary>
    internal void LetGo()
    {
        _holder?.Release(HostRegionLocks.StoreMutexByte);
        _holder = null;
    }

    /// <summary>Leave the statement; the outermost leave gives the mutex back.</summary>
    internal void Leave()
    {
        if (--_depth > 0) return;
        _depth = 0;
        LetGo();
    }

    /// <summary>Leave the mutex for a wait however deep the statement is (<c>KeyedConnector.WaitOutsideStatement</c>), returning
    /// the depth <see cref="Resume"/> restores once the statement has entered again.</summary>
    internal int Suspend()
    {
        int depth = _depth;
        _depth = 1;
        Leave();
        return depth;
    }

    /// <summary>Restore the depth <see cref="Suspend"/> returned, the statement entered again.</summary>
    internal void Resume(int depth) => _depth = depth;
}
