// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>Whose turn it is to make a checkpoint of a store that several run units change. One makes it at a time, from its first page to its meta, because each writes to pages the metas say are free. The
/// store mutex does not do for that: the others go on while the one waits for the disk. Taken and given back inside the mutex; a run unit that dies gives it back.</summary>
internal sealed class CheckpointTurn
{
    private RegionLocks? _through, _holder;

    /// <summary>The run unit enters the store through <paramref name="regions"/>, of a handle that may write, or through none.</summary>
    public void GoThrough(RegionLocks? regions)
    {
        if (_holder is null) _through = regions is { Writable: true } ? regions : null;
    }

    /// <summary>Take the turn if nobody has it. <see cref="RegionLockResult.Held"/>: another run unit makes a checkpoint, or this one is not in a place to make one.
    /// <see cref="RegionLockResult.Unavailable"/>: the host has no locks here, for anybody.</summary>
    public RegionLockResult Take()
    {
        if (_holder is not null) return RegionLockResult.Ok;
        if (_through is null) return RegionLockResult.Held;
        var taken = _through.Hold(HostRegionLocks.CheckpointByte, exclusive: true, wait: false);
        if (taken == RegionLockResult.Ok) _holder = _through;
        return taken;
    }

    /// <summary>Whether another run unit has the turn.</summary>
    public bool IsAnothers => _holder is null && _through?.HeldByAnother(HostRegionLocks.CheckpointByte) == RegionLockResult.Held;

    /// <summary>The checkpoint is made, or given up.</summary>
    public void GiveBack()
    {
        _holder?.Release(HostRegionLocks.CheckpointByte);
        _holder = null;
    }
}
