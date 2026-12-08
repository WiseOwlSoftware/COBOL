// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Microsoft.Win32.SafeHandles;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// ⛔ ONE HOST HANDLE OF A KEYED CONNECTOR ON ITS PHYSICAL FILE, AND ALL THAT TRAVELS WITH IT (kb/Work PB6433): the stream that is
/// the connector's §2023:9.1.15 GR3 file lock (<i>"The successful opening of a file establishes a file lock for the applicable sharing
/// rules"</i>, its share mode being the only thing a .NET process can say to another run unit), the <see cref="SafeFileHandle"/> the
/// store's pages are read and written through positionally (kb/Work PB771, PB2660), the region endpoint the store mutex, the
/// record locks and the run unit's transaction's liveness byte are held through (<see cref="HostRegionLocks"/>, kb/Work PB2936), and
/// the access and share mode it was taken with. The connector's open handle (<c>KeyedConnector._storeHandle</c>) and the one a
/// CLOSE under commit control kept (<see cref="KeptFile.Handle"/>) are the same object: a re-OPEN that takes the kept handle back
/// adopts it whole, and a CLOSE keeps the open one whole, so the five facts never part. A dead-owner settle takes one of its own for
/// the length of its step (<see cref="DeadOwnerSettle.Settle"/>, kb/Work PB6431), so every keyed host handle is taken here.
/// <para>The handle is taken once (<see cref="Take"/>) and given up once (<see cref="Close"/>), each rule written here next to the
/// state it governs: the endpoint is made with the handle and disposed before it — every byte it holds unlocked while the
/// handle is still open, since a byte left to the close outlives it wherever another copy of the handle lives (kb/Work PB3549).</para>
/// </summary>
internal sealed record StoreHandle(FileStream Stream, SafeFileHandle Handle, RegionLocks Regions, FileAccess Access, FileShare Share)
{
    /// <summary>Take a handle on <paramref name="hostPath"/> in host mode <paramref name="mode"/> with <paramref name="access"/> and
    /// <paramref name="share"/> (<see cref="HostFile.OpenConnectorStore"/>), and its region endpoint, writable as far as the host
    /// granted the handle write access (kb/Work PB2758: never re-derived from the open mode). Throws what the host open throws; a
    /// refused endpoint gives the handle back before the exception leaves.</summary>
    internal static StoreHandle Take(string hostPath, FileMode mode, FileAccess access, FileShare share)
    {
        var stream = HostFile.OpenConnectorStore(hostPath, mode, access, share);
        try
        {
            var handle = stream.SafeFileHandle;
            return new StoreHandle(stream, handle, HostRegionLocks.Open(handle, hostPath, writable: stream.CanWrite), access, share);
        }
        catch
        {
            stream.Dispose();
            throw;
        }
    }

    /// <summary>⛔ Whether the statements through this handle must be SERIALIZED against another run unit's — every one of them
    /// COHERENT, inside the store mutex, starting from the file as it is now: every share mode that admits ANY other run unit's
    /// connector (<see cref="FileLockPosture.AdmitsAnotherRunUnit"/>; DESIGN-runtime-library.md 2.2.1.7 and 2.2.1.13, in
    /// docs/rearchitecture; kb/Work PB3333), since the engine writes at every statement and the INPUT reader §2023:9.1.15 GR2 admits
    /// beside a READ ONLY writer would otherwise meet a half-written path. Only SHARING WITH NO OTHER runs without the mutex.</summary>
    internal bool Coherent => FileLockPosture.AdmitsAnotherRunUnit(Share);

    /// <summary>Give the handle up: the region endpoint first, every byte it holds unlocked while the handle is still open
    /// (kb/Work PB3549), then the handle, closed whatever the endpoint's disposal throws.</summary>
    internal void Close()
    {
        try { Regions.Dispose(); }
        finally { Stream.Dispose(); }
    }
}
