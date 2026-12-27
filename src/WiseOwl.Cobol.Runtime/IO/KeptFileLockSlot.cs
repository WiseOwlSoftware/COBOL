// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Sharing;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// The Table 19 run-unit file lock a CLOSE under COMMIT control kept, and the one protocol over it.
/// §2023:14.9.7.4 GR4 (<i>"For files specified in active APPLY COMMIT clauses that have been closed and not reopened prior to
/// the COMMIT statement, the file locks are released"</i>) so until that COMMIT (or the ROLLBACK, or the run unit's end) the
/// lock stands with the closed connector's kept state. Every organization that keeps state at its CLOSE holds its lock here
/// (the sequential connector beside its kept handle, the keyed connector in its <see cref="KeptFile"/>), and every step of the
/// lock's life is written once: a re-OPEN takes it over (<see cref="TakeOver"/>) and an unsuccessful one puts it back
/// (<see cref="TryRestore"/>); a DELETE FILE suspends it for the removal and resumes it, or ends it once the removal lands
/// (<see cref="KeptHandleGiveBack"/>); the COMMIT, the ROLLBACK and the run unit's end release it (<see cref="Release"/>).
/// <para>A slot is one object for the life of the kept state, shared by every copy of the <see cref="KeptFile"/> record that
/// carries it, so a change made through one copy is the change every holder sees.</para>
/// </summary>
internal sealed class KeptFileLockSlot(RunUnitFileLock? kept = null)
{
    /// <summary>The kept lock, or null: the host publishes none, a re-OPEN took it over, or it ended.</summary>
    internal RunUnitFileLock? Lock { get; private set; } = kept;

    /// <summary>The CLOSE keeps <paramref name="kept"/> (<c>FileConnector.KeepRunUnitFileLock</c>).</summary>
    internal void Keep(RunUnitFileLock? kept) => Lock = kept;

    /// <summary>A re-OPEN replaced the kept lock by its own (<c>RunUnitFileLock.Amend</c>): the connector holds it now.</summary>
    internal void TakeOver() => Lock = null;

    /// <summary>The re-OPEN that took the lock over was unsuccessful: the lock goes back on the column the CLOSE kept
    /// (<see cref="RunUnitFileLock.Revert"/>) and into this slot, the file being left as it was (§2023:14.9.27.4 GR25). False when
    /// the host will not publish the column again; the caller then ends the lock.</summary>
    internal bool TryRestore(RunUnitFileLock held)
    {
        if (!held.Revert()) return false;
        Lock = held;
        return true;
    }

    /// <summary>After this call the slot does not hold <paramref name="ended"/>: a DELETE FILE's removal landed, or the host would not publish
    /// the column again after it (<see cref="KeptHandleGiveBack"/>). A lock the slot came to hold meanwhile stays.</summary>
    internal void Forget(RunUnitFileLock? ended)
    {
        if (ended is not null && ReferenceEquals(Lock, ended)) Lock = null;
    }

    /// <summary>The kept lock is released (the COMMIT, the ROLLBACK, the run unit's end, or a re-OPEN that carried the kept state
    /// over): disposed, and the slot empty.</summary>
    internal void Release()
    {
        var ending = Lock;
        Lock = null;
        ending?.Dispose();
    }
}
