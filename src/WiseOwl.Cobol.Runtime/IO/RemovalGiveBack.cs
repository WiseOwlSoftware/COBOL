// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// ⛔ WHAT A DELETE FILE UNDER COMMIT CONTROL GAVE BACK TO REMOVE THE FILE, PUT BACK UNLESS THE REMOVAL LANDS
/// (<c>FileConnector.GiveBackForRemoval</c>; DESIGN-runtime-library.md 2.2.2.14; kb/Work PB3492, review finding R1-1). The
/// connector's kept handle goes first, for the host's probe of GR15's conflict; its Table 19 file lock goes once the capture
/// is about to run (<see cref="SuspendFileLock"/>), because a column the host publishes through a handle on the file refuses
/// the removal. Disposed before <see cref="Removed"/> — the DELETE FILE was unsuccessful anywhere before the file was removed —
/// both are taken back, so the file, and the run unit's transaction on it, stay as the CLOSE under commit control left them;
/// <see cref="Removed"/> makes the give-back final. One instance per attempt; settled exactly once.
/// </summary>
internal abstract class RemovalGiveBack(KeptFileLockSlot? slot) : IDisposable
{
    private bool _settled;

    /// <summary>The kept Table 19 file lock as the CLOSE left it, when the give-back began.</summary>
    private readonly RunUnitFileLock? _fileLock = slot?.Lock;

    /// <summary>Give the kept Table 19 file lock back too, for the removal's instant (<c>RunUnitFileLock.Suspend</c>).</summary>
    internal void SuspendFileLock() => _fileLock?.Suspend();

    /// <summary>The removal did not land: the organization takes its handle back as the CLOSE kept it.</summary>
    private protected abstract void TakeHandleBack();

    /// <summary>The removal landed: what the organization's handle carried is gone for good.</summary>
    private protected virtual void HandleLanded() { }

    /// <summary>The file was removed: the give-back is final, and <see cref="Dispose"/> puts nothing back.</summary>
    internal void Removed()
    {
        if (_settled) return;
        _settled = true;
        _fileLock?.Dispose();
        slot?.Forget(_fileLock);
        HandleLanded();
    }

    /// <summary>Put back what was given back, unless <see cref="Removed"/> made it final: the handle, then the file lock, which
    /// leaves the kept state when the host will not publish its column again.</summary>
    public void Dispose()
    {
        if (_settled) return;
        _settled = true;
        TakeHandleBack();
        if (_fileLock is not null && !_fileLock.Resume()) slot?.Forget(_fileLock);
    }
}
