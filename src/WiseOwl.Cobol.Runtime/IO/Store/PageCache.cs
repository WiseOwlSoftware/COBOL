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
/// <para>The pages with the slots of a relative file are here too, and count as the others do. They have no stamp, so they are told from the pages with one (<see cref="CachedPage.HoldsSlots"/>), and
/// <see cref="RecordSlots"/> says how long one is right. An extent that is read whole is one entry, in one array: the medium reads into it, nothing is copied, and the pages come and go together.</para>
/// <para>A cached tree page keeps its decoded node. A tree walk asks for the node, not the bytes
/// (<see cref="PagedFile.ReadNode"/>): the first read of a page decodes it once into <see cref="CachedPage.Node"/>, and every
/// later read through the same stamp is served that node, with no page buffer and no key array allocated. The node is the
/// page's at its generation and is never changed (<see cref="BTreeNode"/>: an edit copies it), so it leaves with its bytes,
/// replaced when the page is written again and evicted with it.</para>
/// <para><b>Its size.</b> It has pages from the memory all stores of the process share (<see cref="StoreMemory"/>). It starts with room for <see cref="StartPages"/>, taken as pages are read, and grows
/// beyond only when that saves reads: when a page is read again that left not long ago (<see cref="_gone"/>). One pass over a large file so leaves the cache small, and keys all over it make it grow
/// until the pages in use fit. The nodes that are changed and on no page count as its pages. Its floor is §2023:12.4.5.14.3 GR1's, <i>"If the RESERVE clause is specified, the number of input-output
/// areas allocated is equal to the value of integer-1"</i>, at least one page per input-output area of the attached connectors.</para>
/// <para>Another store's thread can take pages away (<see cref="GiveUp"/>), so the pages and their order are read and changed under a lock. The arrays of pages taken away so are not used again: an
/// operation of this store can be reading them.</para>
/// <para><b>Arrays are used again.</b> A page's array lives as long as the cache holds the page, long enough to be moved by a garbage collection and moved again, and a store that is larger than the
/// cache needs one at every miss and at every first change of a node. An array has one owner, its cached page. When that page leaves the cache the array waits (<see cref="_left"/>), because the
/// operation under way can still read it; <see cref="Recycle"/>, at the start of the next operation, takes it from the node that was on it and hands it out again (<see cref="TakeArray()"/>); what this cache does not need soon goes to the memory, for any store (<see cref="StoreMemory.GiveArray"/>). So
/// a node has its bytes or none, and never those of another page. The root of a tree outlives the operations and is held
/// (<see cref="BTreeNode.Hold"/>). Nothing else is: the path of a tree's last search, or of a cursor, is walked again when one of its nodes is gone. A node that is held never gives its array
/// back, so a cursor that held what it passes would leave an array behind at every page that leaves the cache.</para></summary>
internal sealed class PageCache
{
    /// <summary>The pages a cache may have without having shown that it needs them: 4 MiB.</summary>
    public const int StartPages = 1024;

    /// <summary>The pages a store keeps when all the memory is wanted elsewhere: a path of each of its trees.</summary>
    private const int FloorPages = 16;

    private readonly StoreMemory _memory;
    private readonly Lock _gate = new();

    /// <summary>The entry each page is in. An entry of several pages is here under each of them, so the count is that of the pages.</summary>
    private readonly Dictionary<uint, CachedPage> _byPage = [];

    /// <summary>The numbers of the pages that left last, and of those that left before them: as many as the memory has pages, for one that left longer ago would not be here with all of it either.</summary>
    private HashSet<uint> _gone = [], _goneBefore = [];

    /// <summary>The pages that left the cache since the last <see cref="Recycle"/>, and the arrays nobody has.</summary>
    private readonly List<CachedPage> _left = [];

    /// <summary>Of those, the pages a checkpoint is still writing: their arrays are free when it has.</summary>
    private readonly List<CachedPage> _leftUnwritten = [];
    private readonly Stack<byte[]> _arrays = [];

    /// <summary>The arrays that nodes left while they were edited since the last <see cref="Recycle"/>, and one that is longer than a page.</summary>
    private readonly List<byte[]> _leftArrays = [];
    private byte[]? _wide;

    /// <summary>The most and the least recently used page.</summary>
    private CachedPage? _newest, _oldest;

    private int _floor, _changed;

    /// <summary>How many pages more would have saved reads, by the pages that came back; and how many pages are put before the memory is asked again after a no.</summary>
    private int _missed, _waits;

    /// <summary>A cache in <paramref name="memory"/>.</summary>
    public PageCache(StoreMemory memory) => (_memory, _floor) = (memory, Math.Min(FloorPages, memory.Limit));

    /// <summary>What the cache has of the memory; null while it has nothing.</summary>
    internal StoreMemory.Share? Share { get; set; }

    /// <summary>The pages and changed nodes the cache has room for.</summary>
    public int Capacity { get; private set; }

    /// <summary>Keep at least <paramref name="pages"/> pages (a connector attached with a larger RESERVE).</summary>
    public void Reserve(int pages) => _floor = Math.Max(_floor, pages);

    /// <summary>The store has <paramref name="nodes"/> changed nodes, which are in memory and on no page.</summary>
    public void HoldChanged(int nodes)
    {
        bool isFewer = nodes < _changed;
        _changed = nodes;
        MakeRoom();
        if (isFewer && _memory.IsOver && Share is { } share && Math.Min(Capacity - Needed, _memory.Used - _memory.Limit) is > 0 and int spare)
        {
            lock (_gate)
            {
                Capacity -= spare;
                Shrink(mine: true);
            }
            _memory.TakeBack(share, spare);
        }
    }

    /// <summary>What the cache cannot do without: the changed nodes, and its floor.</summary>
    private int Needed => Math.Min(_byPage.Count, _floor) + _changed;

    /// <summary>The cached page <paramref name="page"/>, among the most recently used from now on; null when not cached.</summary>
    public CachedPage? Get(uint page)
    {
        lock (_gate)
        {
            if (!_byPage.TryGetValue(page, out var entry)) return null;
            // Near enough to the newest: to move it there reads and writes the entries beside it, which the processor has not at hand.
            long now = _memory.Now;
            if (now - entry.UsedAt <= Capacity / 8) return entry;
            entry.UsedAt = now;
            if (!ReferenceEquals(entry, _newest))
            {
                Unlink(entry);
                LinkNewest(entry);
            }
            return entry;
        }
    }

    /// <summary>Hold <paramref name="bytes"/> (owned by the cache from now on) as page <paramref name="page"/> and, when they are more than one, the pages after it, with no
    /// decoded node yet; the entry.</summary>
    public CachedPage Put(uint page, byte[] bytes, bool holdsSlots = false)
    {
        var entry = new CachedPage(page, bytes) { HoldsSlots = holdsSlots };
        entry.UsedAt = _memory.Tick(entry.Pages);
        lock (_gate)
        {
            for (uint each = page; each < entry.End; each++)
            {
                if (_byPage.TryGetValue(each, out var replaced)) Leave(replaced, mine: true);
                else if (_gone.Remove(each) || _goneBefore.Remove(each)) _missed += 8;
                _byPage.Add(each, entry);
            }
            LinkNewest(entry);
        }
        MakeRoom();
        return entry;
    }

    /// <summary>The cache has more pages and changed nodes than room: it gets more room where it needs that, and otherwise pages leave.</summary>
    private void MakeRoom()
    {
        if (_byPage.Count + _changed <= Capacity) return;
        if (Needed > Capacity || _waits == 0 && (Capacity < StartPages + _changed || _missed >= StoreMemory.Step)) Grow();
        else if (_waits > 0) _waits--;
        lock (_gate) Shrink(mine: true);
    }

    /// <summary>Hold <paramref name="bytes"/> as <see cref="Put"/> does: the page a changed node was written to, which is one or the other and is counted once.</summary>
    public CachedPage PutChanged(uint page, byte[] bytes)
    {
        _changed = Math.Max(0, _changed - 1);
        return Put(page, bytes);
    }

    /// <summary>Ask the memory for more pages.</summary>
    private void Grow()
    {
        int got = _memory.Grow(this, Needed - Capacity, starts: Capacity < StartPages);
        lock (_gate) Capacity += got;
        if (got == 0) _waits = StoreMemory.Step;
        _missed = 0;
    }

    /// <summary>The pages beyond the room leave, the one used longest ago first. Not <paramref name="mine"/>: another store wants the room, and this one may be in an operation.</summary>
    private void Shrink(bool mine)
    {
        int room = Math.Max(_floor, Capacity - _changed);
        while (_byPage.Count > room)
        {
            var oldest = _oldest!;
            Leave(oldest, mine);
            for (uint page = oldest.Page; page < oldest.End; page++) RememberGone(page);
        }
    }

    private void RememberGone(uint page)
    {
        if (_gone.Count > _memory.Limit / 2)
        {
            (_gone, _goneBefore) = (_goneBefore, _gone);
            _gone.Clear();
        }
        _gone.Add(page);
    }

    /// <summary>Whether <paramref name="page"/>, of which a statement needs a small part, was asked for not long ago, so that it pays to put another out for it. A page asked for once would be gone itself
    /// before it is wanted again, and a whole page takes the host several times as long as a slot. A no is remembered, so the next time is not the first.</summary>
    public bool IsReturning(uint page)
    {
        lock (_gate)
        {
            if (_gone.Contains(page) || _goneBefore.Contains(page)) return true;
            RememberGone(page);
            return false;
        }
    }

    /// <summary>Whether <paramref name="pages"/> pages more find room without putting another out: what is free here, or what the memory has that no store uses.</summary>
    public bool HasRoomFor(int pages)
    {
        if (_byPage.Count + _changed + pages <= Capacity) return true;
        if (_waits > 0 || !_memory.HasUnused(StoreMemory.Step)) return false;
        Grow();
        return _byPage.Count + _changed + pages <= Capacity;
    }

    /// <summary>When the page that would leave next was used last; before every other when the cache has room it does not use, never when it has nothing to give.</summary>
    internal long OldestUse
    {
        get
        {
            lock (_gate) return Capacity <= Needed ? long.MaxValue : _byPage.Count + _changed < Capacity ? -1 : _oldest!.UsedAt;
        }
    }

    /// <summary>Another store wants <paramref name="pages"/> pages; how many this one gives.</summary>
    internal int GiveUp(int pages)
    {
        lock (_gate)
        {
            int given = Math.Clamp(Capacity - Needed, 0, pages);
            Capacity -= given;
            Shrink(mine: false);
            return given;
        }
    }

    /// <summary>The store is closed: its pages go, and the others can have the room.</summary>
    public void Close()
    {
        lock (_gate)
        {
            for (var entry = _newest; entry is not null; entry = entry.Older) _left.Add(entry);
            _byPage.Clear();
            _newest = _oldest = null;
            Capacity = 0;
        }
        if (Share is { } share) _memory.Leave(share);
        Share = null;
        Recycle();   // whoever closes the store has waited for the medium
        while (_arrays.TryPop(out byte[]? array)) _memory.GiveArray(array);
    }

    /// <summary>Forget <paramref name="page"/>, which no tree leads to any more: it would take the place of one that is read.</summary>
    public void Forget(uint page)
    {
        lock (_gate)
            if (_byPage.TryGetValue(page, out var entry)) Leave(entry, mine: true);
    }

    /// <summary>Forget the pages with slots, all of them.</summary>
    public void ForgetSlots()
    {
        lock (_gate)
            for (var entry = _newest; entry is not null;)
            {
                var older = entry.Older;
                if (entry.HoldsSlots) Leave(entry, mine: true);
                entry = older;
            }
    }

    /// <summary>An entry goes, with all its pages.</summary>
    private void Leave(CachedPage entry, bool mine)
    {
        Unlink(entry);
        for (uint page = entry.Page; page < entry.End; page++) _byPage.Remove(page);
        if (mine) _left.Add(entry);
    }

    /// <summary>An array for a whole page, whatever is in it.</summary>
    public byte[] TakeArray() => _arrays.TryPop(out byte[]? array) ? array : _memory.TakeArray();

    /// <summary>An array for <paramref name="pages"/> whole pages that are read together and held as one, whatever is in it.</summary>
    public byte[] TakeArray(int pages) => pages == 1 ? TakeArray() : _memory.TakeArray(pages);

    /// <summary>An array for a node that an edit made longer than a page, of <paramref name="length"/> bytes or more, whatever is in it.</summary>
    public byte[] TakeWide(int length)
    {
        byte[]? wide = _wide;
        _wide = null;
        return wide is not null && wide.Length >= length ? wide : new byte[Math.Max(length, 2 * PageHeader.PageSize)];
    }

    /// <summary>A node that is being edited goes on in another array than <paramref name="array"/>. The operation under way can still read it.</summary>
    public void GiveArray(byte[] array) => _leftArrays.Add(array);

    /// <summary>An operation on the store begins, so nothing reads the pages that left the cache in those before it: their arrays are free, but for the ones of nodes that are held, and of
    /// pages that <paramref name="beingWritten"/> holds.</summary>
    public void Recycle(CheckpointPages? beingWritten = null)
    {
        if (_leftUnwritten.Count > 0 && beingWritten is not { AreWritten: false }) LetGoOfWritten();
        if (_left.Count == 0 && _leftArrays.Count == 0) return;
        foreach (var entry in _left)
            if (beingWritten is not null && beingWritten.Holds(entry.Page)) _leftUnwritten.Add(entry);
            else if (entry.GiveArray() is { } array) Keep(array, entry.Pages);
        _left.Clear();
        foreach (byte[] array in _leftArrays) Keep(array, pages: 1);
        _leftArrays.Clear();
    }

    /// <summary>A checkpoint has written its pages: those that left the cache meanwhile are as the others that did. Its end says so as well, for the statements can have run while it wrote and waited from then on,
    /// and the next one they find is another.</summary>
    public void LetGoOfWritten()
    {
        _left.AddRange(_leftUnwritten);
        _leftUnwritten.Clear();
    }

    /// <summary>Nobody reads <paramref name="array"/> any more, which was made for <paramref name="pages"/> pages.</summary>
    private void Keep(byte[] array, int pages)
    {
#if DEBUG
        Array.Fill(array, (byte)0xDB);   // a late reader finds no record
#endif
        if (pages > 1) _memory.GiveArray(array);
        else if (array.Length != PageHeader.PageSize) _wide = array;
        else if (_arrays.Count < StoreMemory.Step) _arrays.Push(array);
        else _memory.GiveArray(array);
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
        lock (_gate)
        {
            _byPage.Clear();
            _newest = _oldest = null;
        }
        _left.Clear();
        _leftUnwritten.Clear();
    }
}

/// <summary>One page of a <see cref="PageCache"/>: the bytes a stamped read verified or a checkpoint of the store wrote, and
/// (for a tree page a walk has read) the node they decode to (<see cref="BTreeNode.Decode"/>), made at the first such
/// read and never changed. Or all pages of an extent of slots, which were read together.</summary>
internal sealed class CachedPage(uint page, byte[] bytes)
{
    /// <summary>The page number, the first one of several.</summary>
    public uint Page { get; } = page;

    /// <summary>How many pages it is.</summary>
    public int Pages { get; } = bytes.Length / PageHeader.PageSize;

    /// <summary>The page after the last.</summary>
    public uint End => Page + (uint)Pages;

    /// <summary>The whole page as verified or written, and those after it.</summary>
    public byte[] Bytes { get; private set; } = bytes;

    /// <summary>The page's array, which neither this nor its node has from now on; null when the node is held.</summary>
    public byte[]? GiveArray()
    {
        if (Node is { } node && !node.TryLetGo()) return null;
        byte[] array = Bytes;
        Bytes = null!;
        return array;
    }

    /// <summary>Whether it is a page of an extent of slots, which has no stamp of its own.</summary>
    public bool HoldsSlots { get; init; }

    /// <summary>When the page was used last (<see cref="StoreMemory.Now"/>).</summary>
    public long UsedAt { get; set; }

    /// <summary>The page used next after this one, and the one used last before it (<see cref="PageCache"/>'s order of recency).</summary>
    public CachedPage? Newer { get; set; }

    /// <inheritdoc cref="Newer"/>
    public CachedPage? Older { get; set; }

    /// <summary>The tree node the bytes decode to, once a walk has asked (<see cref="PagedFile.ReadNode"/>).</summary>
    public BTreeNode? Node { get; set; }
}
