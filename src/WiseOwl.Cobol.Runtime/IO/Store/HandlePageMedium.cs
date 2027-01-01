// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.IO.MemoryMappedFiles;
using Microsoft.Win32.SafeHandles;
using System.Buffers;
using WiseOwl.Cobol.Runtime.Interop;
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>The production <see cref="IPageMedium"/>: positional reads and writes through the
/// connector's own handle (<see cref="RandomAccess"/>), so the store travels through the §2023:9.1.15 file lock and no second
/// handle is ever taken. It owns nothing: the connector opened
/// the handle and closes it.</summary>
/// <param name="handle">The connector's handle.</param>
/// <param name="othersToo">Whether another run unit may have the file open.</param>
internal sealed class HandlePageMedium(SafeFileHandle handle, bool othersToo = false) : IPageMedium
{
    /// <summary>What the next sync has to make durable, where writing it out first is worth something and safe: on Linux, and on Windows in a file held alone.</summary>
    private readonly PageWriteOut? _unsynced =
        HostAbi.IsLinux64 || OperatingSystem.IsWindows() && !othersToo && HostSpace.WritesThroughMapping(handle) != HostSpace.MappedWrites.Unsafe ? new() : null;

    /// <summary>A seam for tests (<see cref="PageWriteOut.RefusalOf"/>).</summary>
    internal PageWriteOut? WriteOut => _unsynced;

    /// <inheritdoc/>
    public long Length => RandomAccess.GetLength(handle);

    /// <inheritdoc/>
    public void Read(uint page, Span<byte> destination) => ReadAt(Offset(page), destination[..PageHeader.PageSize]);

    /// <inheritdoc/>
    public void ReadAt(long offset, Span<byte> destination)
    {
        int read = 0;
        while (read < destination.Length)
        {
            int n = RandomAccess.Read(handle, destination[read..], offset + read);
            if (n == 0) break;
            read += n;
        }
        // Bytes past the end of the medium read as zeros, which no checksum accepts.
        destination[read..].Clear();
    }

    /// <inheritdoc/>
    public void Write(uint page, ReadOnlySpan<byte> source) => WriteAt(Offset(page), source[..PageHeader.PageSize]);

    /// <inheritdoc/>
    /// <remarks>The host's "the file cannot grow further" is the medium contract's <see cref="MediumSizeLimitException"/>
    /// (asked of <see cref="HostFaultClassifier.IsFileSizeLimit"/>, the one place the host's codes are read); every other refusal
    /// travels as the host raised it.</remarks>
    public void WriteAt(long offset, ReadOnlySpan<byte> source)
    {
        try
        {
            try { RandomAccess.Write(handle, source, offset); }
            catch (Exception e) when (HostFaultClassifier.IsRefusalOfAnotherType(e)) { throw HostFaultClassifier.AsIOException(e); }
        }
        catch (IOException e) when (Refusal(e, new RefusedWrite(handle, offset + source.Length)) is MediumSizeLimitException limit) { throw limit; }
        _unsynced?.Wrote(offset, source.Length);
    }

    /// <summary>The most pages one call of the host writes.</summary>
    private const int PagesPerWrite = 64;

    /// <inheritdoc/>
    /// <remarks>Copied together first: a copy of a page costs a tenth of a call of the host, and Windows has no gathered write for a file it caches.</remarks>
    public void WriteRun(uint first, IReadOnlyList<byte[]> pages)
    {
        if (pages.Count == 1)
        {
            Write(first, pages[0]);
            return;
        }
        var together = ArrayPool<byte>.Shared.Rent(Math.Min(PagesPerWrite, pages.Count) * PageHeader.PageSize);
        try
        {
            for (int i = 0; i < pages.Count;)
            {
                int start = i, bytes = 0;
                for (; i < pages.Count && i - start < PagesPerWrite; i++, bytes += PageHeader.PageSize)
                    pages[i].AsSpan(0, PageHeader.PageSize).CopyTo(together.AsSpan(bytes));
                WriteAt(Offset(first) + (long)start * PageHeader.PageSize, together.AsSpan(0, bytes));
            }
        }
        finally { ArrayPool<byte>.Shared.Return(together); }
    }

    /// <inheritdoc/>
    public void Allocate(long length)
    {
        try
        {
            try { HostSpace.Allocate(handle, length); }
            catch (Exception e) when (HostFaultClassifier.IsRefusalOfAnotherType(e)) { throw HostFaultClassifier.AsIOException(e); }
        }
        catch (IOException e) when (Refusal(e, new RefusedWrite(handle, length)) is MediumSizeLimitException limit) { throw limit; }
    }

    /// <summary>The setting that has every statement log written with calls of the host, whatever disk it is on.</summary>
    internal const string LogFormVariable = "WISEOWL_COBOL_STORE_LOG";

    private HostSpace.MappedWrites? _mapped;

    /// <inheritdoc/>
    /// <remarks>The one place the form is chosen. On Windows nothing says that <c>FlushFileBuffers</c> writes what another process stored through a view of its own, nor that a view shows what another
    /// process wrote with a call; so the log of a file others may have open is written and read with calls there, and only a file held alone is mapped. When the disk is too full to give the file blocks of its own, the log is written: a write answers a full disk with a
    /// status.</remarks>
    public ILogView? Map(long offset, int length, int? storedFrom)
    {
        _mapped ??= string.Equals(Environment.GetEnvironmentVariable(LogFormVariable), "WRITTEN", StringComparison.OrdinalIgnoreCase)
            || othersToo && OperatingSystem.IsWindows()
            ? HostSpace.MappedWrites.Unsafe : HostSpace.WritesThroughMapping(handle);
        if (_mapped == HostSpace.MappedWrites.SafeOnceWritten && storedFrom is { } from && from < length)
            try
            {
                var bytes = new byte[length - from];
                ReadAt(offset + from, bytes);
                WriteAt(offset + from, bytes);
            }
            catch (IOException) { _mapped = HostSpace.MappedWrites.Unsafe; }
        return _mapped == HostSpace.MappedWrites.Unsafe ? null : SharedLogView.Of(handle, offset, length, storedFrom is null ? MemoryMappedFileAccess.Read : MemoryMappedFileAccess.ReadWrite);
    }

    /// <summary>What this medium hands the page layer for the host's refusal <paramref name="host"/> of a page write: the
    /// contract's <see cref="MediumSizeLimitException"/> when the host said the file cannot grow further
    /// (<see cref="HostFaultClassifier.IsFileSizeLimit"/>), else the refusal as the host raised it. A fault-injecting test medium
    /// above this one raises a host code through it, so the code is read in this one place.</summary>
    internal static IOException Refusal(IOException host, RefusedWrite? write = null) =>
        HostFaultClassifier.IsFileSizeLimit(host, write) ? new MediumSizeLimitException(host.Message, host) : host;

    /// <inheritdoc/>
    public void Sync()
    {
        _unsynced?.Run(handle);
        HostSpace.Sync(handle);
    }

    /// <inheritdoc/>
    /// <remarks>A thread of its own: the wait for a disk is long, and the program's own work can need every thread of the pool.</remarks>
    public Task BeginSync(Action? before) => Task.Factory.StartNew(() =>
    {
        before?.Invoke();
        Sync();
    }, CancellationToken.None, TaskCreationOptions.LongRunning, TaskScheduler.Default);

    /// <inheritdoc/>
    public void SyncName() => HostSpace.SyncName(handle);

    /// <inheritdoc/>
    public void SetLength(long bytes)
    {
        try { RandomAccess.SetLength(handle, bytes); }
        catch (Exception e) when (HostFaultClassifier.IsRefusalOfAnotherType(e)) { throw HostFaultClassifier.AsIOException(e); }
    }

    private static long Offset(uint page) => (long)page * PageHeader.PageSize;
}
