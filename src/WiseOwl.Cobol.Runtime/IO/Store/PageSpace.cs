// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>The pages of a store that nobody uses, by what may be done with them: <b>free</b>, which the next checkpoint may write; <b>waiting</b>, which the newest checkpoint gave up and the meta before it
/// still needs; <b>given up</b> since the newest checkpoint; and <b>spare</b>, extents that are made and hold no record. Every other page the store counts is in use: a tree's, a list's, an extent's or the
/// log's.
/// <para>A page is in one of these states and no more, because there is one way into each: a page leaves the state it has before it gets another (<see cref="Leave"/>). That holds in a recovery too, where
/// the log speaks of a time when the store was further than the meta it starts from: what a checkpoint made free whose meta is lost, a record of the log puts in use, while the older meta says that it
/// waits.</para></summary>
internal sealed class PageSpace
{
    private PageSet _free = new(), _waiting = new();

    /// <summary>The sets a checkpoint works with, kept for the next one, because new ones of thousands of entries bring on full collections: what becomes <see cref="_free"/>, what becomes
    /// <see cref="_waiting"/>, and what its meta lists as free.</summary>
    private PageSet _nextFree = new(), _nextWaiting = new();
    private readonly PageSet _listed = new();

    private readonly HashSet<uint> _given = [];
    private readonly List<PageRun> _spare = [];

    /// <summary>The runs of pages behind those counted that the log told of: they have a state already, and are not free when they are counted.</summary>
    private readonly List<PageRun> _ahead = [];

    /// <summary>The pages counted: those of the newest meta, and what the file was seen to have since.</summary>
    public ulong Count { get; private set; }

    /// <summary>How many pages a checkpoint may write now.</summary>
    public long Free => _free.Count;

    /// <summary>How many runs the free pages are, and how many the waiting ones.</summary>
    public int Runs => _free.Runs + _waiting.Runs;

    /// <summary>At most how many runs the pages are that were given up since the last checkpoint.</summary>
    public int RunsGiven { get; private set; }

    /// <summary>The pages that two checkpoints make free, but for those of one on its way.</summary>
    public long ComingBack => _waiting.Count + _given.Count + _spare.Sum(static run => (long)run.Pages);

    /// <summary>The spare extents, in the order the statements get them.</summary>
    public IReadOnlyList<PageRun> Spare => _spare;

    /// <summary>The waiting pages.</summary>
    public PageSet Waiting => _waiting;

    /// <summary>Begin as a meta says: <paramref name="count"/> pages, of which these are free and these wait.</summary>
    public void Start(ulong count, PageSet free, PageSet waiting)
    {
        free.Remove(waiting.Ascending);
        (Count, _free, _waiting, RunsGiven) = (count, free, waiting, 0);
        _given.Clear();
        _spare.Clear();
        _ahead.Clear();
    }

    /// <summary>The pages of <paramref name="run"/> are in use, whatever they were.</summary>
    public void Use(PageRun run) => Leave(run);

    /// <summary>The pages of <paramref name="run"/>, which were in use, are not any more, and a meta can lead to them.</summary>
    public void GiveUp(PageRun run)
    {
        Leave(run);
        for (uint i = 0; i < run.Pages; i++) _given.Add(run.First + i);
        RunsGiven++;
    }

    /// <summary>The extent <paramref name="run"/> has no record, and no meta leads to it. The <paramref name="next"/> statement that needs an extent gets it, or it is the last of the spare ones.</summary>
    public void MakeSpare(PageRun run, bool next = false)
    {
        Leave(run);
        if (next) _spare.Insert(0, run);
        else _spare.Add(run);
    }

    /// <summary>The pages of <paramref name="runs"/> are free.</summary>
    public void MakeFree(IEnumerable<PageRun> runs)
    {
        var all = runs.ToArray();
        foreach (var run in all) Leave(run);
        _free.Add(all);
    }

    /// <summary>The spare extents are free, but for the first <paramref name="kept"/> of <paramref name="pages"/> pages.</summary>
    public void FreeSpares(int kept = 0, uint pages = 0) => MakeFree(_spare.Except(_spare.Where(run => run.Pages == pages).Take(kept)));

    /// <summary>Up to <paramref name="count"/> pieces of <paramref name="pages"/> neighbouring free pages become spare extents.</summary>
    public void SpareFree(int count, uint pages)
    {
        foreach (uint first in Take(count, pages)) _spare.Add(new PageRun(first, pages));
    }

    /// <summary>The first page of each of up to <paramref name="count"/> pieces of <paramref name="pages"/> neighbouring free pages, which are in use from now on.</summary>
    public List<uint> Take(int count, uint pages)
    {
        var first = new List<uint>();
        if (count > 0) _free.TakePieces(count, pages, first);
        return first;
    }

    /// <summary>The file has <paramref name="pages"/> pages: those not counted so far are free, but for the ones of <paramref name="inUse"/> and those the log told of.</summary>
    public void Grow(ulong pages, IEnumerable<PageRun> inUse)
    {
        _free.AddBetween(Count, pages, inUse.Concat(_ahead));
        _ahead.RemoveAll(run => run.End <= pages);   // one that ends behind them is met again
        Count = pages;
    }

    /// <summary>Whether the log told of pages behind those counted, so that new ones are not to be made there.</summary>
    public bool IsBehindTheLog => _ahead.Count > 0;

    /// <summary>The file got longer by <paramref name="extents"/> extents of <paramref name="pages"/> pages, which are spare.</summary>
    public void GrowBySpares(int extents, uint pages)
    {
        for (; extents > 0; extents--, Count += pages) _spare.Add(new PageRun((uint)Count, pages));
    }

    /// <summary>What a checkpoint gives up: the pages given up so far, and <paramref name="lists"/>, which are in use. The set is the checkpoint's until it has ended, or the next one is begun.</summary>
    public PageSet Given(IEnumerable<uint> lists)
    {
        _nextWaiting.Clear();
        _nextWaiting.Add(_given.Concat(lists).Select(static page => new PageRun(page, 1)));
        return _nextWaiting;
    }

    /// <summary>A copy of the free pages, for a checkpoint to take what it writes from. It is the checkpoint's until it is written, or the next one is begun.</summary>
    public PageSet CopyOfFree() => _free.CopyTo(_nextFree);

    /// <summary>What is free when a checkpoint has ended that leaves <paramref name="free"/> and gives back <paramref name="dropped"/>: what its meta lists. It is another set than <paramref name="free"/>.</summary>
    public PageSet FreeAtTheEnd(PageSet free, IEnumerable<PageRun> dropped)
    {
        var listed = free.CopyTo(_listed);
        listed.Add(_waiting.Ascending);
        listed.Add(dropped);
        return listed;
    }

    /// <summary>A checkpoint is written: <paramref name="free"/> is what it left of the free pages, and what was given up is the checkpoint's until it has ended (<see cref="End"/>).</summary>
    public void Begin(PageSet free)
    {
        (_free, _nextFree) = (free, _free);
        _given.Clear();
        RunsGiven = 0;
    }

    /// <summary>The checkpoint's meta is written: what waited is free, and <paramref name="given"/> waits.</summary>
    public void End(PageSet given)
    {
        _free.Add(_waiting.Ascending);
        (_waiting, _nextWaiting) = (given, _waiting);
    }

    /// <summary>Every page that is not in use, and its state (what the tests ask).</summary>
    internal IEnumerable<(PageRun Run, string State)> States() =>
        _free.Ascending.Select(static run => (run, "free")).Concat(_waiting.Ascending.Select(static run => (run, "wait"))).Concat(_spare.Select(static run => (run, "spare extent")))
            .Concat(_given.Select(static page => (new PageRun(page, 1), "given up")));

    /// <summary>Take the pages of <paramref name="run"/> out of the state they have. What is left of a spare extent is given up: it is no extent any more.</summary>
    private void Leave(PageRun run)
    {
        if (run.End > Count) _ahead.Add(run);
        if (_free.Has(run)) _free.Remove([run]);
        if (_waiting.Has(run)) _waiting.Remove([run]);
        if (_given.Count > 0)
            for (uint i = 0; i < run.Pages; i++) _given.Remove(run.First + i);
        for (int i = _spare.Count - 1; i >= 0; i--)
        {
            var spare = _spare[i];
            if (spare.First >= run.End || run.First >= spare.End) continue;
            _spare.RemoveAt(i);
            if (spare == run) continue;
            for (uint page = spare.First; page < spare.End; page++)
                if (page < run.First || page >= run.End) _given.Add(page);
            RunsGiven += 2;
        }
    }
}
