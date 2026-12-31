// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>The page cache of one store: the
/// most recently used pages of the physical file, each as the bytes a stamped read verified or a checkpoint of this store
/// wrote, evicted least recently used first. It is the run unit's one cache for the file (every connector of the run
/// unit reads through the one <see cref="PagedFile"/>). A node that was changed since the last checkpoint has no page and is not in it: its tree holds it.
/// <para>A cached page is still read through its stamped pointer: a hit counts only when the cached page's
/// <c>self</c> and <c>generation</c> are the pointer's, so a page reused since it was cached, by this run unit or another, is read from the medium
/// again. The checksum is not recomputed on a hit: the bytes were verified when they entered.</para>
/// <para>A cached tree page keeps its decoded node. A tree walk asks for the node, not the bytes
/// (<see cref="PagedFile.ReadNode"/>): the first read of a page decodes it once into <see cref="CachedPage.Node"/>, and every
/// later read through the same stamp is served that node, with no page buffer and no key array allocated. The node is the
/// page's at its generation and is never changed (<see cref="BTreeNode"/>: an edit copies it), so it leaves with its bytes,
/// replaced when the page is written again and evicted with it.</para>
/// <para>Its capacity is §2023:12.4.5.14.3 GR1's floor, <i>"If the RESERVE clause is specified, the number of input-output
/// areas allocated is equal to the value of integer-1"</i>, at least one page per input-output area of the attached
/// connectors, and never below <see cref="DefaultPages"/>, the run unit's default. A checkpoint is due when half as many nodes as this are changed, so it also says how much a run unit
/// holds that has no page.</para>
/// <para><b>Arrays are used again.</b> A page's array lives as long as the cache holds the page, long enough to be moved by a garbage collection and moved again, and a store that is larger than the
/// cache needs one at every miss and at every first change of a node. An array has one owner, its cached page. When that page leaves the cache the array waits (<see cref="_left"/>), because the
/// operation under way can still read it; <see cref="Recycle"/>, at the start of the next operation, takes it from the node that was on it and hands it out again (<see cref="TakeArray"/>). So
/// a node has its bytes or none, and never those of another page. What outlives an operation is not on an array that comes back: a node a cursor stands on and the root of a tree are held
/// (<see cref="BTreeNode.Hold"/>), and the path of a tree's last search is walked again when one of its nodes is gone.</para></summary>
internal sealed class PageCache
{
    /// <summary>The run unit's default capacity, in pages: 4 096 pages of 4 096 bytes, 16 MiB.</summary>
    public const int DefaultPages = 4096;

    private readonly Dictionary<uint, CachedPage> _byPage = [];

    /// <summary>The pages that left the cache since the last <see cref="Recycle"/>, and the arrays nobody has.</summary>
    private readonly List<CachedPage> _left = [];
    private readonly Stack<byte[]> _arrays = [];

    /// <summary>The most and the least recently used page.</summary>
    private CachedPage? _newest, _oldest;

    /// <summary>A cache of <paramref name="capacity"/> pages.</summary>
    public PageCache(int capacity = DefaultPages) => Capacity = capacity;

    /// <summary>The pages the cache holds at most.</summary>
    public int Capacity { get; private set; }

    /// <summary>Raise the capacity to at least <paramref name="pages"/> (a connector attached with a larger RESERVE).</summary>
    public void Reserve(int pages) => Capacity = Math.Max(Capacity, pages);

    /// <summary>The cached page <paramref name="page"/>, made the most recently used; null when not cached.</summary>
    public CachedPage? Get(uint page)
    {
        if (!_byPage.TryGetValue(page, out var entry)) return null;
        if (!ReferenceEquals(entry, _newest))
        {
            Unlink(entry);
            LinkNewest(entry);
        }
        return entry;
    }

    /// <summary>Hold <paramref name="bytes"/> (owned by the cache from now on) as page <paramref name="page"/>, with no
    /// decoded node yet; the entry.</summary>
    public CachedPage Put(uint page, byte[] bytes)
    {
        if (_byPage.TryGetValue(page, out var replaced)) Leave(replaced);
        var entry = new CachedPage(page, bytes);
        LinkNewest(entry);
        _byPage[page] = entry;
        while (_byPage.Count > Capacity)
        {
            var oldest = _oldest!;
            Leave(oldest);
            _byPage.Remove(oldest.Page);
        }
        return entry;
    }

    /// <summary>Forget <paramref name="page"/>, which no tree leads to any more: it would take the place of one that is read.</summary>
    public void Forget(uint page)
    {
        if (_byPage.Remove(page, out var entry)) Leave(entry);
    }

    private void Leave(CachedPage entry)
    {
        Unlink(entry);
        _left.Add(entry);
    }

    /// <summary>An array for a whole page, whatever is in it.</summary>
    public byte[] TakeArray() => _arrays.TryPop(out byte[]? array) ? array : new byte[PageHeader.PageSize];

    /// <summary>An operation on the store begins, so nothing reads the pages that left the cache in those before it: their arrays are free, but for the ones of nodes that are held.</summary>
    public void Recycle()
    {
        if (_left.Count == 0) return;
        foreach (var entry in _left)
            if (_arrays.Count < Capacity && entry.GiveArray() is { } array)
            {
#if DEBUG
                Array.Fill(array, (byte)0xDB);   // a late reader finds no record
#endif
                _arrays.Push(array);
            }
        _left.Clear();
    }

    private void LinkNewest(CachedPage entry)
    {
        (entry.Newer, entry.Older) = (null, _newest);
        if (_newest is { } next) next.Newer = entry;
        else _oldest = entry;
        _newest = entry;
    }

    private void Unlink(CachedPage entry)
    {
        if (entry.Newer is { } newer) newer.Older = entry.Older;
        else _newest = entry.Older;
        if (entry.Older is { } older) older.Newer = entry.Newer;
        else _oldest = entry.Newer;
    }

    /// <summary>Forget every page (a witness asks for a cold cache).</summary>
    public void Clear()
    {
        _byPage.Clear();
        _left.Clear();
        _newest = _oldest = null;
    }
}

/// <summary>One page of a <see cref="PageCache"/>: the bytes a stamped read verified or a checkpoint of the store wrote, and
/// (for a tree page a walk has read) the node they decode to (<see cref="BTreeNode.Decode"/>), made at the first such
/// read and never changed.</summary>
internal sealed class CachedPage(uint page, byte[] bytes)
{
    /// <summary>The page number.</summary>
    public uint Page { get; } = page;

    /// <summary>The whole page as verified or written.</summary>
    public byte[] Bytes { get; private set; } = bytes;

    /// <summary>The page's array, which neither this nor its node has from now on; null when the node is held.</summary>
    public byte[]? GiveArray()
    {
        if (Node is { } node && !node.TryLetGo()) return null;
        byte[] array = Bytes;
        Bytes = null!;
        return array;
    }

    /// <summary>The page used next after this one, and the one used last before it (<see cref="PageCache"/>'s order of recency).</summary>
    public CachedPage? Newer { get; set; }

    /// <inheritdoc cref="Newer"/>
    public CachedPage? Older { get; set; }

    /// <summary>The tree node the bytes decode to, once a walk has asked (<see cref="PagedFile.ReadNode"/>).</summary>
    public BTreeNode? Node { get; set; }
}
