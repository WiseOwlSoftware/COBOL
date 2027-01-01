// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>Neighbouring pages: <paramref name="Pages"/> of them from <paramref name="First"/> on.</summary>
internal readonly record struct PageRun(uint First, uint Pages)
{
    /// <summary>The first page behind the run.</summary>
    public ulong End => (ulong)First + Pages;
}

/// <summary>A set of page numbers, held as runs: a file that never lost a record has one run of free pages however long it is. Taking the lowest page and
/// adding a run above all others cost nothing that grows with the set; adding anything else sorts it once.</summary>
internal sealed class PageSet
{
    /// <summary>The runs, the highest first, so that the lowest page is taken from the end. No two of them touch.</summary>
    private readonly List<PageRun> _runs = [];

    /// <summary>How many pages the set has.</summary>
    public long Count { get; private set; }

    /// <summary>How many runs it takes to say which.</summary>
    public int Runs => _runs.Count;

    /// <summary>The run that has <paramref name="index"/> runs below it.</summary>
    public PageRun this[int index] => _runs[_runs.Count - 1 - index];

    /// <summary>The runs, the lowest first.</summary>
    public IEnumerable<PageRun> Ascending
    {
        get { for (int i = _runs.Count - 1; i >= 0; i--) yield return _runs[i]; }
    }

    /// <summary>Whether a page of <paramref name="run"/> is in the set.</summary>
    public bool Has(PageRun run)
    {
        int low = 0, high = _runs.Count;   // the first run that begins before the end of this one: no run behind it in the list reaches further
        while (low < high)
        {
            int middle = (low + high) / 2;
            if (_runs[middle].First < run.End) high = middle;
            else low = middle + 1;
        }
        return low < _runs.Count && _runs[low].End > run.First;
    }

    /// <summary>Take the lowest page out.</summary>
    public uint TakeLowest()
    {
        var lowest = _runs[^1];
        if (lowest.Pages == 1) _runs.RemoveAt(_runs.Count - 1);
        else _runs[^1] = new PageRun(lowest.First + 1, lowest.Pages - 1);
        Count--;
        return lowest.First;
    }

    /// <summary>Take up to <paramref name="count"/> pieces of <paramref name="pages"/> neighbouring pages out, the lowest there are, and append the first page of each to <paramref name="first"/>.</summary>
    public void TakePieces(int count, uint pages, List<uint> first)
    {
        for (int i = _runs.Count - 1; i >= 0 && count > 0; i--)
        {
            var run = _runs[i];
            uint pieces = Math.Min((uint)count, run.Pages / pages), taken = pieces * pages;
            if (pieces == 0) continue;
            for (uint p = 0; p < pieces; p++) first.Add(run.First + p * pages);
            if (taken == run.Pages) _runs.RemoveAt(i);
            else _runs[i] = new PageRun(run.First + taken, run.Pages - taken);
            Count -= taken;
            count -= (int)pieces;
        }
    }

    /// <summary>Add the pages of <paramref name="runs"/>, none of which is in the set.</summary>
    public void Add(IEnumerable<PageRun> runs)
    {
        int before = _runs.Count;
        foreach (var run in runs)
        {
            if (run.Pages == 0) continue;
            _runs.Add(run);
            Count += run.Pages;
        }
        if (_runs.Count == before) return;
        _runs.Sort(static (x, y) => y.First.CompareTo(x.First));
        int kept = 0;
        for (int i = 1; i < _runs.Count; i++)
        {
            var (above, below) = (_runs[kept], _runs[i]);
            if (below.End > above.First) throw new InvalidOperationException($"page {above.First} is in the set twice");
            if (below.End == above.First) _runs[kept] = new PageRun(below.First, below.Pages + above.Pages);
            else _runs[++kept] = below;
        }
        _runs.RemoveRange(kept + 1, _runs.Count - kept - 1);
    }

    /// <summary>Add <paramref name="pages"/>, none of which is in the set.</summary>
    public void Add(List<uint> pages)
    {
        if (pages.Count > 0) Add(pages.Select(static page => new PageRun(page, 1)));
    }

    /// <summary>Add the pages from <paramref name="first"/> to before <paramref name="end"/> that are in none of <paramref name="taken"/>.</summary>
    public void AddBetween(ulong first, ulong end, IEnumerable<PageRun> taken)
    {
        var runs = new List<PageRun>();
        foreach (var segment in taken.Where(s => s.End > first && s.First < end).OrderBy(s => s.First))
        {
            if (segment.First > first) runs.Add(new PageRun((uint)first, (uint)(segment.First - first)));
            first = Math.Max(first, segment.End);
        }
        if (end > first) runs.Add(new PageRun((uint)first, (uint)(end - first)));
        Add(runs);
    }

    /// <summary>Take <paramref name="pages"/> out, those of them that are in the set.</summary>
    public void Remove(IEnumerable<PageRun> pages)
    {
        var gone = pages.OrderBy(run => run.First).ToArray();
        if (gone.Length == 0) return;
        var left = new List<PageRun>(_runs.Count + gone.Length);
        int g = 0;
        foreach (var run in Ascending)
        {
            ulong from = run.First;
            while (g < gone.Length && gone[g].End <= from) g++;
            for (int k = g; k < gone.Length && gone[k].First < run.End; k++)
            {
                if (gone[k].First > from) left.Add(new PageRun((uint)from, (uint)(gone[k].First - from)));
                from = Math.Max(from, gone[k].End);
            }
            if (run.End > from) left.Add(new PageRun((uint)from, (uint)(run.End - from)));
        }
        Clear();
        Add(left);
    }

    /// <summary>No page.</summary>
    public void Clear()
    {
        _runs.Clear();
        Count = 0;
    }

    /// <summary>A set of the same pages.</summary>
    public PageSet Copy() => CopyTo(new PageSet());

    /// <summary><paramref name="copy"/>, which is this set from now on.</summary>
    public PageSet CopyTo(PageSet copy)
    {
        copy._runs.Clear();
        copy._runs.AddRange(_runs);
        copy.Count = Count;
        return copy;
    }
}
