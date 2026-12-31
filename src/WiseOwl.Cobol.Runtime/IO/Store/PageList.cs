// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>Page numbers in ascending order, each once.</summary>
internal sealed class PageList
{
    private uint[] _pages;
    private int _count;

    /// <summary>An empty list.</summary>
    public PageList() => _pages = [];

    private PageList(uint[] pages) => (_pages, _count) = (pages, pages.Length);

    /// <summary>The pages, ascending.</summary>
    public ReadOnlySpan<uint> Pages => _pages.AsSpan(0, _count);

    /// <summary>A list of its own with the same pages.</summary>
    public PageList Copy() => new(Pages.ToArray());

    /// <summary>Add <paramref name="page"/>, if it is not listed.</summary>
    public void Add(uint page)
    {
        int at = Find(page);
        if (at < _count && _pages[at] == page) return;
        if (_count == _pages.Length) Array.Resize(ref _pages, Math.Max(16, 2 * _count));
        _pages.AsSpan(at, _count - at).CopyTo(_pages.AsSpan(at + 1));
        _pages[at] = page;
        _count++;
    }

    /// <summary>Take <paramref name="page"/> out, if it is listed.</summary>
    public void Remove(uint page)
    {
        int at = Find(page);
        if (at == _count || _pages[at] != page) return;
        _count--;
        _pages.AsSpan(at + 1, _count - at).CopyTo(_pages.AsSpan(at));
    }

    /// <summary>The number of pages below <paramref name="page"/>.</summary>
    private int Find(uint page)
    {
        int low = 0, high = _count;
        while (low < high)
        {
            int middle = (low + high) >>> 1;
            if (_pages[middle] < page) low = middle + 1;
            else high = middle;
        }
        return low;
    }
}
