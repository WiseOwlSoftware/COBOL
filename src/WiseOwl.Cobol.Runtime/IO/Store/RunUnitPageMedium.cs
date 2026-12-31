// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Microsoft.Win32.SafeHandles;

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>One run unit's PAGE I/O on one physical file:
/// the handles of every connector of the run unit attached to the file's store, each
/// the connector's own §2023:9.1.15 file lock (no second handle is ever taken), and the page I/O of the store
/// goes through one of them positionally (<see cref="HandlePageMedium"/>). A writable handle is used whenever one is
/// attached, so a store whose connectors are a reader and a writer writes through the writer's; every handle of a run
/// unit names the same physical file, so which one carries a read changes nothing a page can show.
/// <para>A connector attaches its handle when its OPEN attaches it to the store and detaches it when its CLOSE (or a
/// failed OPEN) detaches it, so the medium never uses a handle its connector has given back.</para></summary>
internal sealed class RunUnitPageMedium : IPageMedium
{
    private readonly List<(SafeFileHandle Handle, bool Writable)> _handles = [];
    private HandlePageMedium? _through;
    private bool _othersToo;

    /// <summary>Another run unit may have the file open from here on (<see cref="HandlePageMedium.Map"/>): said before the store is opened.</summary>
    public void LetOthersIn()
    {
        if (_othersToo) return;
        _othersToo = true;
        Choose();
    }

    /// <summary>Whether a writable handle is attached.</summary>
    public bool HasWritable => _handles.Any(h => h.Writable);

    /// <summary>Whether any handle is attached.</summary>
    public bool HasHandle => _handles.Count > 0;

    /// <summary>Whether <paramref name="handle"/> is attached.</summary>
    public bool Holds(SafeFileHandle handle) => _handles.FindIndex(h => ReferenceEquals(h.Handle, handle)) >= 0;

    /// <summary>Attach a connector's handle.</summary>
    public void Attach(SafeFileHandle handle, bool writable)
    {
        _handles.Add((handle, writable));
        Choose();
    }

    /// <summary>Detach a connector's handle (a handle never attached is ignored).</summary>
    public void Detach(SafeFileHandle handle)
    {
        int at = _handles.FindIndex(h => ReferenceEquals(h.Handle, handle));
        if (at < 0) return;
        _handles.RemoveAt(at);
        Choose();
    }

    private void Choose()
    {
        var chosen = _handles.FindIndex(h => h.Writable) is var w and >= 0 ? _handles[w] : _handles.FirstOrDefault();
        _through = chosen.Handle is { } handle ? new HandlePageMedium(handle, _othersToo) : null;
    }

    private HandlePageMedium Through =>
        _through ?? throw new InvalidOperationException("no connector of the run unit holds the physical file open");

    /// <inheritdoc/>
    public long Length => Through.Length;

    /// <inheritdoc/>
    public void Read(uint page, Span<byte> destination) => Through.Read(page, destination);

    /// <inheritdoc/>
    public void Write(uint page, ReadOnlySpan<byte> source) => Through.Write(page, source);

    /// <inheritdoc/>
    public void WriteRun(uint first, IReadOnlyList<byte[]> pages) => Through.WriteRun(first, pages);

    /// <inheritdoc/>
    public void ReadAt(long offset, Span<byte> destination) => Through.ReadAt(offset, destination);

    /// <inheritdoc/>
    public void WriteAt(long offset, ReadOnlySpan<byte> source) => Through.WriteAt(offset, source);

    /// <inheritdoc/>
    public void Allocate(long length) => Through.Allocate(length);

    /// <inheritdoc/>
    /// <remarks>A view keeps the open file it was made through: the store gives it back before the connector detaches its handle
    /// (<c>KeyedStore.DetachHandle</c>), so that the file lock goes with the handle and the file can be replaced.</remarks>
    public ILogView? Map(long offset, int length, int? storedFrom) => Through.Map(offset, length, storedFrom);

    /// <inheritdoc/>
    public void Sync() => Through.Sync();

    /// <inheritdoc/>
    public Task BeginSync(Action? before) => Through.BeginSync(before);

    /// <inheritdoc/>
    public void SyncName() => Through.SyncName();

    /// <inheritdoc/>
    public void SetLength(long bytes) => Through.SetLength(bytes);
}
