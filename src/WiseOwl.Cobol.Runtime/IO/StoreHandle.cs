// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Microsoft.Win32.SafeHandles;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Sharing;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// One host handle of a keyed connector on its physical file, and all that travels with it: the stream that is
/// the connector's §2023:9.1.15 GR3 file lock (<i>"The successful opening of a file establishes a file lock for the applicable sharing
/// rules"</i>, its share mode being the only thing a .NET process can say to another run unit), the <see cref="SafeFileHandle"/> the
/// store's pages are read and written through positionally, the region endpoint the store mutex, the
/// record locks and the run unit's transaction's liveness byte are held through (<see cref="HostRegionLocks"/>), and
/// the access and share mode it was taken with. The connector's open handle (<c>KeyedConnector._storeHandle</c>) and the one a
/// CLOSE under commit control kept (<see cref="KeptFile.Handle"/>) are the same object: a re-OPEN that takes the kept handle back
/// adopts it whole, and a CLOSE keeps the open one whole, so the five facts never part. A dead-owner settle takes one of its own for
/// the length of its step (<see cref="DeadOwnerSettle.Settle"/>), so every keyed host handle is taken here.
/// <para>The handle is taken once (<see cref="Take"/>) and given up once (<see cref="Close"/>), each rule written here next to the
/// state it governs: the endpoint is made with the handle and disposed before it, every byte it holds unlocked while the
/// handle is still open, since a byte left to the close outlives it wherever another copy of the handle lives.</para>
/// </summary>
internal sealed record StoreHandle(FileStream Stream, SafeFileHandle Handle, RegionLocks Regions, FileAccess Access, FileShare Share, string Path)
{
    /// <summary>The store is the new content that the run unit's transaction gives the physical file (<see cref="FileChanges.NewContentPath"/>), which nobody outside the run unit opens.</summary>
    internal bool IsNewContent { get; private init; }

    /// <summary>Take a handle on <paramref name="hostPath"/> in host mode <paramref name="mode"/> with <paramref name="access"/> and
    /// <paramref name="share"/> (<see cref="HostFile.OpenConnectorStore"/>), and its region endpoint, writable as far as the host
    /// granted the handle write access (never re-derived from the open mode). Throws what the host open throws; a
    /// refused endpoint gives the handle back before the exception leaves.</summary>
    internal static StoreHandle Take(string hostPath, FileMode mode, FileAccess access, FileShare share, bool isNewContent = false)
    {
        var stream = HostFile.OpenConnectorStore(hostPath, mode, access, share);
        try
        {
            var handle = stream.SafeFileHandle;
            return new StoreHandle(stream, handle, HostRegionLocks.Open(handle, hostPath, writable: stream.CanWrite), access, share, hostPath) { IsNewContent = isNewContent };
        }
        catch
        {
            stream.Dispose();
            throw;
        }
    }

    /// <summary>Whether what is done through this handle with the file as a whole, an OPEN, a CLOSE, a COMMIT, is done under the store mutex: every share mode that admits any other run unit's
    /// connector (<see cref="HostFile.AdmitsAnotherRunUnit"/>).</summary>
    internal bool Coherent => !IsNewContent && HostFile.AdmitsAnotherRunUnit(Share);

    /// <summary>Whether a statement through this handle runs under the store mutex and begins with what other run units wrote. One that may change the file does whenever another run unit can have it
    /// open (<see cref="Coherent"/>): the INPUT reader §2023:9.1.15 GR2 admits beside a READ ONLY writer would otherwise meet half a statement. One that only reads
    /// does when another run unit can write (<see cref="HostFile.AdmitsAnotherWriter"/>): a file nobody writes is as the OPEN found it.</summary>
    internal bool EntersStatements => Regions.Writable ? Coherent : HostFile.AdmitsAnotherWriter(Share);

    /// <summary>Give the handle up: the region endpoint first, every byte it holds unlocked while the handle is still open,
    /// then the handle, closed whatever the endpoint's disposal throws.</summary>
    internal void Close()
    {
        try { Regions.Dispose(); }
        finally { Stream.Dispose(); }
    }
}
