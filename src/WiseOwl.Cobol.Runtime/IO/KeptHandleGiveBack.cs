// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// ⛔ THE HANDLE A CLOSE UNDER COMMIT CONTROL KEPT, GIVEN BACK FOR A HOST QUESTION ITS OWN SHARE MODE WOULD REFUSE, AND PUT BACK
/// UNLESS THE QUESTION'S ANSWER LETS IT GO (kb/Work PB6525; DESIGN-runtime-library.md 2.2.2.14; kb/Work PB3483, PB3492, review
/// finding R1-1). The kept handle is the connector's own (§2023:9.1.13.9 GR1e speaks of a file <i>"currently open by another file connector"</i>; §2023:14.9.10.4
/// GR15 of a file <i>"locked by another file connector"</i>), yet its share mode refuses the host's probe of another handle, and a
/// Windows handle not opened for deletion blocks a removal. Two questions give it back, both asked by <see cref="FileConnector"/> in
/// one place for every organization that keeps a handle: the OPEN OUTPUT's probe for another handle
/// (<c>FileConnector.HeldByAnotherHandle</c>), which takes it back at once when another handle does hold the file
/// (<see cref="TakeBackAfterTheProbe"/>) and otherwise leaves it to the OPEN in progress; and a DELETE FILE's removal
/// (<c>FileConnector.GiveBackForRemoval</c>), whose Table 19 file lock goes too once the capture is about to run
/// (<see cref="SuspendFileLock"/>), because a column the host publishes through a handle on the file refuses the removal. Disposed
/// before <see cref="Removed"/> — the DELETE FILE was unsuccessful anywhere before the file was removed — both are taken back, so the
/// file, and the run unit's transaction on it, stay as the CLOSE under commit control left them; <see cref="Removed"/> makes the
/// give-back final. One instance per attempt; settled exactly once.
/// <para>The organization says only how ITS kept handle goes and comes back (<see cref="GiveHandleBack"/>,
/// <see cref="TakeHandleBack"/>) and what ends with a removal (<see cref="HandleLanded"/>); the order and the file-lock half are here.</para>
/// </summary>
internal abstract class KeptHandleGiveBack(KeptFileLockSlot? slot) : IDisposable
{
    private bool _settled;

    /// <summary>The kept Table 19 file lock as the CLOSE left it, when the give-back began.</summary>
    private readonly RunUnitFileLock? _fileLock = slot?.Lock;

    /// <summary>The organization gives its kept handle back, if it holds one. <paramref name="forTheOpen"/>: the OPEN in progress
    /// asks, and an unsuccessful end of that OPEN takes the handle again (the keyed connector's give-back to its OPEN, its share
    /// swap's own rule); otherwise the give-back is this object's to settle. Throws what the host's release throws.</summary>
    internal abstract void GiveHandleBack(bool forTheOpen);

    /// <summary>The handle is wanted back: the organization takes it again as the CLOSE kept it.</summary>
    private protected abstract void TakeHandleBack();

    /// <summary>The removal landed: what the organization's handle carried is gone for good.</summary>
    private protected virtual void HandleLanded() { }

    /// <summary>Give the kept Table 19 file lock back too, for the removal's instant (<c>RunUnitFileLock.Suspend</c>).</summary>
    internal void SuspendFileLock() => _fileLock?.Suspend();

    /// <summary>The probe found another handle on the file: the kept handle is taken back before the OPEN answers its conflict
    /// (§2023:14.9.27.4 GR25), the file lock never having left.</summary>
    internal void TakeBackAfterTheProbe()
    {
        if (_settled) return;
        _settled = true;
        TakeHandleBack();
    }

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
