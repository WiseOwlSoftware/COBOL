// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>The pages of a checkpoint, from when they are made until the medium has them. In a store nobody else changes they are written on the thread that waits for the medium, and the store goes on
/// meanwhile: it reads a page that is still on its way here (<see cref="TryGive"/>), and the page's array is not used for another page before (<see cref="Holds"/>). No statement changes a page
/// of a checkpoint: an edit copies the node. Only the checksum is put in late, by whoever writes the page or reads a copy of it.
/// <para>A store keeps one of these for all its checkpoints (<see cref="Clear"/>): thousands of pages make a list that the garbage collector treats as a large object, and a few of those bring on a
/// collection of everything in memory.</para></summary>
internal sealed class CheckpointPages
{
    /// <summary>A page: its bytes, whole but for the checksum, the node on it when there is one, and whether the cache takes it.</summary>
    public readonly record struct Entry(uint Page, byte[] Bytes, BTreeNode? Node, bool Cached);

    private readonly List<Entry> _pages = [];
    private volatile bool _areWritten;

    /// <summary>Add a page.</summary>
    public void Add(Entry page) => _pages.Add(page);

    /// <summary>The pages.</summary>
    public IReadOnlyList<Entry> All => _pages;

    /// <summary>None, for the next checkpoint. Nobody writes them any more.</summary>
    public void Clear()
    {
        _pages.Clear();
        (_areWritten, Calls) = (false, 0);
    }

    /// <summary>There are no more: they are put in the order of their numbers.</summary>
    public void Close()
    {
        _pages.Sort(static (x, y) => x.Page.CompareTo(y.Page));
        Calls = _pages.Count == 0 ? 0 : 1;
        for (int i = 1; i < _pages.Count; i++)
            if (_pages[i].Page != _pages[i - 1].Page + 1) Calls++;
    }

    /// <summary>How many pages there are.</summary>
    public int Count => _pages.Count;

    /// <summary>The calls it takes to write them: one for each run of neighbours.</summary>
    public int Calls { get; private set; }

    /// <summary>Whether the medium took all of them.</summary>
    public bool AreWritten => _areWritten;

    /// <summary>Hand them to <paramref name="medium"/>, neighbours with one call. What the medium refuses is thrown, and then they can be written again.</summary>
    public void Write(IPageMedium medium)
    {
        var run = new List<byte[]>();
        for (int i = 0; i < _pages.Count; i++)
        {
            PageHeader.Seal(_pages[i].Bytes);
            run.Add(_pages[i].Bytes);
            if (i + 1 < _pages.Count && _pages[i + 1].Page == _pages[i].Page + 1) continue;
            medium.WriteRun(_pages[i].Page + 1 - (uint)run.Count, run);
            run.Clear();
        }
        _areWritten = true;
    }

    /// <summary>Whether <paramref name="page"/> is one of them and not written yet: nothing else may be put into its array.</summary>
    public bool Holds(uint page) => !_areWritten && Find(page) is not null;

    /// <summary>Copy <paramref name="page"/> into <paramref name="into"/> when it is one of them and the medium does not have all of them yet.</summary>
    public bool TryGive(uint page, Span<byte> into)
    {
        if (_areWritten || Find(page) is not { } bytes) return false;
        bytes.AsSpan(0, PageHeader.PageSize).CopyTo(into);
        PageHeader.Seal(into);
        return true;
    }

    private byte[]? Find(uint page)
    {
        int low = 0, high = _pages.Count - 1;
        while (low <= high)
        {
            int middle = (low + high) >>> 1;
            uint at = _pages[middle].Page;
            if (at == page) return _pages[middle].Bytes;
            if (at < page) low = middle + 1;
            else high = middle - 1;
        }
        return null;
    }
}
