// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.IO.MemoryMappedFiles;
using Microsoft.Win32.SafeHandles;
using WiseOwl.Cobol.Runtime.Interop;
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>The production <see cref="ILogView"/>: a shared mapping of a stretch of the file, which holds none of the locks of the connector's handle (<see cref="LinuxHostHandle.OpenForMapping"/>).</summary>
internal sealed class SharedLogView : ILogView
{
    private readonly MemoryMappedViewAccessor _view;
    private readonly ulong _start;
    private volatile bool _stored;

    private SharedLogView(MemoryMappedViewAccessor view) => (_view, _start) = (view, (ulong)view.PointerOffset);

    /// <summary>A view of <paramref name="length"/> bytes of <paramref name="file"/> at <paramref name="offset"/>, to store through or to look through only (<paramref name="access"/>); null when the host makes none.</summary>
    public static SharedLogView? Of(SafeFileHandle file, long offset, int length, MemoryMappedFileAccess access)
    {
        try
        {
            using var own = HostAbi.IsLinux64 ? LinuxHostHandle.OpenForMapping(file, writable: access is not MemoryMappedFileAccess.Read) : null;
            if (own is null && HostAbi.IsLinux64) return null;
            using var mapping = MemoryMappedFile.CreateFromFile(own ?? file, null, 0, access, HandleInheritability.None, leaveOpen: true);
            return new SharedLogView(mapping.CreateViewAccessor(offset, length, access));
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { return null; }
    }

    /// <inheritdoc/>
    public void Write(int at, ReadOnlySpan<byte> source)
    {
        _view.SafeMemoryMappedViewHandle.WriteSpan(_start + (ulong)at, source);
        _stored = true;
    }

    /// <inheritdoc/>
    public void Read(int at, Span<byte> destination) => _view.SafeMemoryMappedViewHandle.ReadSpan(_start + (ulong)at, destination);

    /// <inheritdoc/>
    /// <remarks>Windows writes a file's cached pages at its flush but not what views changed, which <c>FlushViewOfFile</c> hands over. Linux keeps one copy of
    /// both, and its <c>msync</c> would be a second wait for the disk. A checkpoint flushes on the thread that waits for the disk while statements store records here: the mark goes before the flush, so
    /// that one stored meanwhile has its own.</remarks>
    public void Flush()
    {
        if (!_stored) return;
        _stored = false;
        Interlocked.MemoryBarrier();
        try { if (OperatingSystem.IsWindows()) _view.Flush(); }
        catch
        {
            _stored = true;
            throw;
        }
    }

    /// <inheritdoc/>
    /// <remarks>The handle of the view, not the accessor: an accessor flushes when it goes, which waits for the disk on Linux.</remarks>
    public void Dispose() => _view.SafeMemoryMappedViewHandle.Dispose();
}
