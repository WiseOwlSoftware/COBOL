// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Microsoft.Win32.SafeHandles;
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>The production <see cref="IPageMedium"/>: positional reads and writes of one page per call through the
/// connector's own handle (<see cref="RandomAccess"/>), so the store travels through the §2023:9.1.15 file lock and no second
/// handle is ever taken. It owns nothing: the connector opened
/// the handle and closes it.</summary>
internal sealed class HandlePageMedium(SafeFileHandle handle) : IPageMedium
{
    /// <inheritdoc/>
    public long Length => RandomAccess.GetLength(handle);

    /// <inheritdoc/>
    public void Read(uint page, Span<byte> destination)
    {
        var buffer = destination[..PageHeader.PageSize];
        int read = 0;
        while (read < buffer.Length)
        {
            int n = RandomAccess.Read(handle, buffer[read..], Offset(page) + read);
            if (n == 0) break;
            read += n;
        }
        // A page past the end of the medium (or the tail of a short one) reads as zeros, which no checksum accepts.
        buffer[read..].Clear();
    }

    /// <inheritdoc/>
    /// <remarks>The host's "the file cannot grow further" is the medium contract's <see cref="MediumSizeLimitException"/>
    /// (asked of <see cref="HostFaultClassifier.IsFileSizeLimit"/>, the one place the host's codes are read); every other refusal
    /// travels as the host raised it.</remarks>
    public void Write(uint page, ReadOnlySpan<byte> source)
    {
        try
        {
            try { RandomAccess.Write(handle, source[..PageHeader.PageSize], Offset(page)); }
            catch (Exception e) when (HostFaultClassifier.IsRefusalOfAnotherType(e)) { throw HostFaultClassifier.AsIOException(e); }
        }
        catch (IOException e) when (Refusal(e, new RefusedWrite(handle, Offset(page) + PageHeader.PageSize)) is MediumSizeLimitException limit) { throw limit; }
    }

    /// <summary>What this medium hands the page layer for the host's refusal <paramref name="host"/> of a page write: the
    /// contract's <see cref="MediumSizeLimitException"/> when the host said the file cannot grow further
    /// (<see cref="HostFaultClassifier.IsFileSizeLimit"/>), else the refusal as the host raised it. A fault-injecting test medium
    /// above this one raises a host code through it, so the code is read in this one place.</summary>
    internal static IOException Refusal(IOException host, RefusedWrite? write = null) =>
        HostFaultClassifier.IsFileSizeLimit(host, write) ? new MediumSizeLimitException(host.Message, host) : host;

    /// <inheritdoc/>
    public void Sync() => RandomAccess.FlushToDisk(handle);

    /// <inheritdoc/>
    public void SetLength(long bytes)
    {
        try { RandomAccess.SetLength(handle, bytes); }
        catch (Exception e) when (HostFaultClassifier.IsRefusalOfAnotherType(e)) { throw HostFaultClassifier.AsIOException(e); }
    }

    private static long Offset(uint page) => (long)page * PageHeader.PageSize;
}
