// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Store;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>A REAL medium (a connector's handle, through <c>PageMediumObserver</c>) whose run unit DIES after a
/// named write: every write handed over before the death is on the medium, in order, and nothing after it is — what a
/// process death leaves (docs/rearchitecture/DESIGN-runtime-library.md §2.2.1.12: <i>"a process death keeps every write
/// handed to the operating environment, in order"</i>). The connector above it runs on in the test process, but none of
/// its later writes or syncs reach the file, so the file is exactly what the death left; the next run unit's OPEN reads
/// it through its own medium.</summary>
internal sealed class DyingPageMedium(IPageMedium inner) : IPageMedium
{
    /// <summary>The writes handed over so far (the dead run unit's dropped ones excluded).</summary>
    public int Writes { get; private set; }

    /// <summary>The syncs handed over so far — a statement that synced ran a promotion (2.2.1.6 R5).</summary>
    public int Syncs { get; private set; }

    /// <summary>The run unit dies once this many writes have been handed over (never, by default).</summary>
    public int DieAfter { get; set; } = int.MaxValue;

    /// <summary>Whether the run unit is dead.</summary>
    public bool Dead => Writes >= DieAfter;

    public long Length => inner.Length;

    public void Read(uint page, Span<byte> destination) => inner.Read(page, destination);

    public void Write(uint page, ReadOnlySpan<byte> source)
    {
        if (Dead) return;
        inner.Write(page, source);
        Writes++;
    }

    public void WriteRun(uint first, IReadOnlyList<byte[]> pages) => PageWiseMedium.WriteRun(this, first, pages);

    public void ReadAt(long offset, Span<byte> destination) => PageWiseMedium.ReadAt(this, offset, destination);

    public void WriteAt(long offset, ReadOnlySpan<byte> source) => PageWiseMedium.WriteAt(this, offset, source);

    public void Allocate(long length) => Inner(() => inner.Allocate(length));

    /// <summary>None: the log is written, so that this medium sees every record.</summary>
    public ILogView? Map(long offset, int length, int? storedFrom) => null;

    private void Inner(Action operation)
    {
        if (!Dead) operation();
    }

    public void Sync()
    {
        if (Dead) return;
        inner.Sync();
        Syncs++;
    }

    public void SetLength(long bytes)
    {
        if (!Dead) inner.SetLength(bytes);
    }
}
