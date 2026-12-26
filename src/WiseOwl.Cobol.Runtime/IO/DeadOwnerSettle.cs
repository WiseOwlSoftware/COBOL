// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Store;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// ⛔ THE DEAD-OWNER STEP OF A KEYED CONNECTOR THAT HAS NO WRITABLE HANDLE (DESIGN-runtime-library.md 2.2.1.10, "The dead owner's
/// rollback is every reader's too"). §2023:9.1.18.5: <i>"When a run unit terminates abnormally, all file changes made
/// since the previous commit or, if none, the beginning of the run unit are rolled back for all files for which there are
/// active APPLY COMMIT clauses."</i> — and only <i>"In both cases all file and record locks are then released"</i>. A dead
/// owner's locks are gone with its handles, so no run unit may observe the file between the death and the rollback: the
/// uncommitted change is not in the file once the locks are not. A writable connector rolls the owner back at its OPEN and at
/// every statement's entry (<c>KeyedConnector.Enter</c>, <see cref="KeyedStore.RollBackDeadOwners"/>); an INPUT connector's
/// handle is read-only and its entry holds the mutex shared (Linux refuses an exclusive lock through a read-only descriptor),
/// so it settles through a handle of its own, opened for the purpose and closed with the settle — the keyed counterpart of
/// <see cref="SequentialJournal.AuxiliaryData"/> (2.2.2.7), which a sequential reader's OPEN already used. WHEN the connector
/// settles — at its OPEN (<c>KeyedConnector.SettleDeadOwnersOfTheOpen</c>) and at a statement's entry (<c>KeyedConnector.Enter</c>)
/// — is the connector's; this type is the settle itself.
/// </summary>
internal static class DeadOwnerSettle
{
    /// <summary>⛔ ROLL BACK EVERY DEAD OWNER'S TRANSACTION THROUGH A WRITABLE HANDLE OPENED FOR THE PURPOSE (§2023:9.1.18.5; 2.2.1.10): a
    /// <see cref="StoreHandle"/> on <paramref name="hostPath"/> sharing with every other run unit as the sharing modes that admit
    /// another run unit's writer do (<see cref="FileLockPosture.ForSettling"/>), and a scratch store of the connector's organization
    /// (<paramref name="newStore"/>, made after the handle and held by no table and no connector) adopted through it as every
    /// writable OPEN adopts (2.2.1.6 R6 and its fence), with <paramref name="cachePages"/> as its page cache's floor, under the
    /// exclusive store mutex taken through it; its dead-owner step runs with the connector's <paramref name="declared"/>
    /// attributes, <paramref name="holdingsOrder"/> and trees (<paramref name="restoring"/>), and its promotion lands (the store's
    /// CLOSE, 2.2.1.6 R5) so that a reader's next adoption of the committed state finds no dead transaction either. The run
    /// unit's own store is not touched: its next coherent entry reads page 2 and adopts what the settle wrote. The handle is
    /// given up with the settle (<see cref="StoreHandle.Close"/>). A host that refuses it (the file is read-only to this process,
    /// or a handle with an incompatible share mode is open) throws what an OPEN's host open throws, for the caller's status. The
    /// mutex wait is the mutex's: a live writer's statement is one step and ends.</summary>
    /// <exception cref="IOException">The host refused the handle, or the medium refused a page of the settle.</exception>
    internal static void Settle(string hostPath, Func<KeyedStore> newStore, int cachePages, FixedFileAttributes declared,
        IKeyOrder holdingsOrder, RestoringTreesFactory restoring)
    {
        var settling = StoreHandle.Take(hostPath, FileMode.Open, FileAccess.ReadWrite, FileLockPosture.ForSettling);
        StoreStatus status;
        try
        {
            var regions = settling.Regions;
            var scratch = newStore();
            scratch.AttachHandle(settling.Handle, writable: true, cachePages);
            status = HostRegionLocks.InStoreMutex(regions, () =>
            {
                var settled = scratch.Open(writable: true, coherent: true, declared, holdingsOrder);
                if (settled == StoreStatus.Ok) settled = scratch.RollBackDeadOwners(regions, restoring);
                if (settled == StoreStatus.Ok && scratch.File is { Writable: true } file) settled = file.Close();
                return settled;
            });
        }
        finally
        {
            settling.Close();
        }
        if (status != StoreStatus.Ok) throw new IOException($"the medium refused the rollback of a dead run unit's transaction in '{hostPath}' (I-O status 30)");
    }
}
