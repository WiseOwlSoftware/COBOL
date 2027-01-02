// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.

using System.Runtime.ExceptionServices;
using System.Runtime.InteropServices;

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>The PAGE I/O of one store: the
/// <see cref="IPageMedium"/>, the page cache, the counters a witness reads, and the one mapping of every refusal of the medium
/// to a status. <see cref="PagedFile"/> owns one and every engine of the store reads and writes through it; nothing else of
/// the store touches the medium.</summary>
internal sealed class PageIo(IPageMedium medium, StoreMemory memory)
{
    private readonly PageCache _cache = new(memory);
    private long _reads, _writes, _syncs, _logWrites, _logBytes, _logReads, _growths, _writeCalls, _decodes, _searches;

    /// <summary>What the last refused write answers at a changing statement: the boundary when the host said the file
    /// cannot grow further, else '30'.</summary>
    public StoreStatus LastRefusal { get; private set; } = StoreStatus.PermanentError;

    /// <summary>The page I/O performed so far.</summary>
    public IoCounters Counters => new(_reads, _writes, _syncs, _logWrites, _logBytes, _logReads, _growths, _writeCalls, _decodes, _searches);

    /// <summary>A refusal of the medium: what every operation of the store answers as '30' (or the boundary) rather than
    /// letting it escape.</summary>
    public static bool IsRefusal(Exception e) => e is IOException or UnauthorizedAccessException;

    /// <summary>The medium's length in bytes into <paramref name="length"/>; false when the medium refused to say.</summary>
    public bool TryLength(out long length)
    {
        try
        {
            length = medium.Length;
            return true;
        }
        catch (Exception e) when (IsRefusal(e))
        {
            length = 0;
            return false;
        }
    }

    /// <summary>Set the medium's length in bytes; false when the medium refused.</summary>
    public bool TrySetLength(long length)
    {
        try
        {
            medium.SetLength(length);
            return true;
        }
        catch (Exception e) when (IsRefusal(e)) { return false; }
    }

    /// <summary>Read page <paramref name="page"/> as the medium holds it, unverified and around the cache; false when the
    /// medium refused.</summary>
    public bool TryReadRaw(uint page, Span<byte> into)
    {
        if (_onTheirWay is { } pages && pages.TryGive(page, into)) return true;
        try
        {
            medium.Read(page, into);
            _reads++;
            return true;
        }
        catch (Exception e) when (IsRefusal(e)) { return false; }
    }

    /// <summary>Write page <paramref name="page"/>, a meta; false when the medium refused, <see cref="LastRefusal"/> then saying how.</summary>
    public bool TryWrite(uint page, byte[] bytes)
    {
        try
        {
            medium.Write(page, bytes);
            _writes++;
            _writeCalls++;
            return true;
        }
        catch (Exception e) when (IsRefusal(e)) { return Refuse(e); }
    }

    /// <summary>Say that a changing statement is refused with <paramref name="status"/> (<see cref="LastRefusal"/>); false.</summary>
    public bool Refuse(StoreStatus status)
    {
        LastRefusal = status;
        return false;
    }

    private bool Refuse(Exception e) => Refuse(e is MediumSizeLimitException ? StoreStatus.Boundary : StoreStatus.PermanentError);

    /// <summary>Read a stretch of the statement log; false when the medium refused.</summary>
    public bool TryReadAt(long offset, Span<byte> into)
    {
        try
        {
            medium.ReadAt(offset, into);
            _logReads++;
            return true;
        }
        catch (Exception e) when (IsRefusal(e)) { return Refuse(e); }
    }

    /// <summary>Write a stretch of the statement log; false when the medium refused.</summary>
    public bool TryWriteAt(long offset, ReadOnlySpan<byte> bytes)
    {
        try
        {
            medium.WriteAt(offset, bytes);
            _logWrites++;
            _logBytes += bytes.Length;
            return true;
        }
        catch (Exception e) when (IsRefusal(e)) { return Refuse(e); }
    }

    /// <summary>Make the file <paramref name="length"/> bytes long with room for all of them; false when the medium refused.</summary>
    public bool TryAllocate(long length)
    {
        try
        {
            medium.Allocate(length);
            _growths++;
            return true;
        }
        catch (Exception e) when (IsRefusal(e)) { return Refuse(e); }
    }

    /// <summary>A view of a segment of the log, or null where it is written instead: <see cref="IPageMedium.Map"/>.</summary>
    public ILogView? Map(long offset, int length, int? storedFrom) => medium.Map(offset, length, storedFrom);

    /// <summary>Count <paramref name="bytes"/> stored through a view.</summary>
    public void CountStored(int bytes) => _logBytes += bytes;

    /// <summary>Read the meta pages and how long the file is, with one read; false when the medium refused.</summary>
    public bool TryReadMetas(out MetaSlots slots)
    {
        slots = null!;
        if (!TryLength(out long length)) return false;
        var pages = new byte[MetaSlots.PagesRead * PageHeader.PageSize];
        try
        {
            medium.ReadAt(0, pages);
            _reads++;
        }
        catch (Exception e) when (IsRefusal(e)) { return Refuse(e); }
        slots = MetaSlots.Of(pages, length);
        return true;
    }

    /// <summary>Write <paramref name="pages"/>, neighbours from <paramref name="first"/> on, with one call; false when the medium refused.</summary>
    public bool TryWriteRun(uint first, IReadOnlyList<byte[]> pages)
    {
        try
        {
            medium.WriteRun(first, pages);
            _writes += pages.Count;
            _writeCalls++;
            return true;
        }
        catch (Exception e) when (IsRefusal(e)) { return Refuse(e); }
    }

    /// <summary>Write the pages of a checkpoint; false when the medium refused.</summary>
    public bool TryWrite(CheckpointPages pages)
    {
        try
        {
            pages.Write(medium);
            Count(pages);
            return true;
        }
        catch (Exception e) when (IsRefusal(e)) { return Refuse(e); }
    }

    private void Count(CheckpointPages pages)
    {
        _writes += pages.Count;
        _writeCalls += pages.Calls;
    }

    /// <summary>The pages of the checkpoint that waits for its sync, which are written beside the statements (<see cref="BeginSync"/>).</summary>
    private CheckpointPages? _onTheirWay;

    /// <summary>Whether the medium does not have all pages of that checkpoint. Once the sync has its answer that says that the medium refused one, and that they can be written again.</summary>
    public bool ArePagesOnTheirWay => _onTheirWay is { AreWritten: false };

    /// <summary>The checkpoint is over: nothing asks for its pages here any more.</summary>
    public void ForgetPagesOnTheirWay()
    {
        _onTheirWay = null;
        _cache.LetGoOfWritten();
    }

    /// <summary>Hold <paramref name="page"/>, which a checkpoint of this store wrote, in the cache, as the node <paramref name="node"/> when it is one.</summary>
    public void Keep(uint number, byte[] page, BTreeNode? node) => _cache.PutChanged(number, page).Node = node;

    /// <inheritdoc cref="PageCache.Forget"/>
    public void Forget(uint page) => _cache.Forget(page);

    /// <summary>A checkpoint is due when more nodes than this are changed: 8 MiB of them, or a quarter of a smaller memory. Where the changed nodes of all stores are more than the memory, half of what
    /// this store has is enough.</summary>
    public int ChangedForCheckpoint
    {
        get
        {
            int due = Math.Min(2048, memory.Limit / 4);
            return memory.IsOver ? Math.Min(due, _cache.Capacity / 2) : due;
        }
    }

    /// <summary>With more changed nodes than this a statement waits for the checkpoint that is on its way: 16 MiB of them, or three quarters of a smaller memory. A checkpoint writes the changed nodes to
    /// free pages, and the pages they were on are free after the next one, so a file has at most three times as many pages beside its trees, whatever its size. Where the changed nodes of all stores are
    /// more than the memory the statement waits sooner, but not before it has <see cref="WorthAWait"/>: when many files are open at a small limit the pages each store keeps are more than it, and every
    /// statement would wait for the medium.</summary>
    public int ChangedForWaiting => memory.IsOver ? WorthAWait : Math.Max(WorthAWait, Math.Min(4096, memory.Limit / 4 * 3));

    /// <summary>A store may have 1 MiB of changed nodes, whatever the others have.</summary>
    private const int WorthAWait = 256;

    /// <inheritdoc cref="PageCache.HoldChanged"/>
    public void HoldChanged(int nodes) => _cache.HoldChanged(nodes);

    /// <inheritdoc cref="PageCache.Close"/>
    public void CloseCache() => _cache.Close();

    /// <summary>Make the file's name durable (<see cref="IPageMedium.SyncName"/>); false when the host refused.</summary>
    public bool TrySyncName()
    {
        try
        {
            medium.SyncName();
            return true;
        }
        catch (Exception e) when (IsRefusal(e)) { return Refuse(e); }
    }

    /// <summary>Sync the medium; false when it refused.</summary>
    public bool TrySync()
    {
        try
        {
            medium.Sync();
            _syncs++;
            return true;
        }
        catch (Exception e) when (IsRefusal(e)) { return false; }
    }

    /// <summary>Write the slots of a checkpoint; false when the medium refused one.</summary>
    public bool TryWrite(IReadOnlyList<SlotWrites> slots)
    {
        try
        {
            foreach (var of in slots) of.Write(medium);
            return true;
        }
        catch (Exception e) when (IsRefusal(e)) { return false; }
    }

    /// <summary>Begin a sync of the medium and go on (<see cref="IPageMedium.BeginSync"/>), and before it, where the waiting is done, write <paramref name="pages"/>, flush the views of the log and write <paramref name="slots"/>. The slots
    /// that the records of the log since the last checkpoint changed are written by the next one, which has to find these records on the medium. The answer is false when any of it was refused.</summary>
    public Task<bool> BeginSync(CheckpointPages pages, IReadOnlyList<SlotWrites> slots, IReadOnlyList<ILogView> views)
    {
        _syncs++;
        _onTheirWay = pages;
        Count(pages);
        Task sync;
        try { sync = medium.BeginSync(() => Write(pages, slots, views)); }
        catch (Exception e) when (IsRefusal(e)) { return Task.FromResult(false); }
        // On the thread that answers, so that the answer is there when the host has given it.
        return sync.ContinueWith(static answered =>
        {
            if (answered.Exception?.InnerException is not { } refusal) return true;
            if (IsRefusal(refusal)) return false;
            ExceptionDispatchInfo.Throw(refusal);
            return false;
        }, CancellationToken.None, TaskContinuationOptions.ExecuteSynchronously, TaskScheduler.Default);
    }

    /// <summary>Do once more what <see cref="BeginSync"/> did when a page was refused, and wait for it; false when the medium refused again.</summary>
    public bool TryWriteAgain(CheckpointPages pages, IReadOnlyList<SlotWrites> slots, IReadOnlyList<ILogView> views)
    {
        try { Write(pages, slots, views); }
        catch (Exception e) when (IsRefusal(e)) { return Refuse(e); }
        Count(pages);
        return TrySync();
    }

    private void Write(CheckpointPages pages, IReadOnlyList<SlotWrites> slots, IReadOnlyList<ILogView> views)
    {
        pages.Write(medium);
        if (slots.Count == 0) return;
        foreach (var view in views) view.Flush();
        foreach (var of in slots) of.Write(medium);
    }

    /// <summary>Read a page through a stamped pointer: <see cref="PageCheck.Whole"/> only when its checksum
    /// holds, its <c>self</c> is the page read and its generation is the stamp; a statement answers anything else as
    /// '30'.
    /// <para>A page the cache holds under the pointer's own <c>self</c> and generation is served from it (verified when
    /// it entered); anything else is read from the medium, and a page that checks whole enters the cache.</para></summary>
    public PageCheck Read(PagePointer pointer, Span<byte> page)
    {
        if (pointer.IsNone) throw new ArgumentException("no page", nameof(pointer));
        if (Cached(pointer) is { } cached)
        {
            cached.Bytes.CopyTo(page);
            return PageCheck.Whole;
        }
        if (!TryReadRaw(pointer.Page, page)) return PageCheck.Unreadable;
        var check = PageHeader.Check(page, pointer.Page, pointer.Generation);
        if (check == PageCheck.Whole) KeepCopy(pointer.Page, page[..PageHeader.PageSize]);
        return check;
    }

    private void KeepCopy(uint number, ReadOnlySpan<byte> page)
    {
        byte[] copy = _cache.TakeArray();
        page.CopyTo(copy);
        _cache.Put(number, copy);
    }

    /// <summary>The cache, for its arrays (<see cref="PageCache.TakeArray()"/>).</summary>
    public PageCache Arrays => _cache;

    /// <inheritdoc cref="PageCache.Recycle"/>
    public void Recycle() => _cache.Recycle(_onTheirWay);

    /// <summary>What <see cref="Read"/> answers for a page read once, around the cache.</summary>
    public PageCheck ReadAround(PagePointer pointer, Span<byte> page) =>
        TryReadRaw(pointer.Page, page) ? PageHeader.Check(page, pointer.Page, pointer.Generation) : PageCheck.Unreadable;

    /// <summary>Read a tree node through a stamped pointer: what <see cref="Read"/> would
    /// answer, and on <see cref="PageCheck.Whole"/> the node the page decodes to (<see cref="BTreeNode.Decode"/>; null
    /// for a body that is not a node: damage). The node is decoded once per cached page and generation and served from the
    /// page cache after that, so a walk over cached pages allocates nothing; it carries <paramref name="pointer"/> as its
    /// page and is never changed (an edit copies it, <see cref="BTreeNode"/>).</summary>
    public PageCheck ReadNode(PagePointer pointer, out BTreeNode? node)
    {
        if (pointer.IsNone) throw new ArgumentException("no page", nameof(pointer));
        if (Cached(pointer) is { } cached)
        {
            node = cached.Node ??= Decode(cached.Bytes, pointer);
            return PageCheck.Whole;
        }
        node = null;
        byte[] page = _cache.TakeArray();
        if (!TryReadRaw(pointer.Page, page)) return PageCheck.Unreadable;
        var check = PageHeader.Check(page, pointer.Page, pointer.Generation);
        if (check != PageCheck.Whole) return check;
        node = _cache.Put(pointer.Page, page).Node = Decode(page, pointer);
        return check;
    }

    private BTreeNode? Decode(byte[] page, PagePointer pointer)
    {
        _decodes++;
        return BTreeNode.Decode(page, pointer);
    }

    /// <summary>Count the searches of <paramref name="nodes"/> nodes for a key.</summary>
    public void CountSearches(int nodes) => _searches += nodes;

    /// <summary>The cached page <paramref name="pointer"/> stamps: held under its own <c>self</c> and generation (verified
    /// when it entered), or null.</summary>
    private CachedPage? Cached(PagePointer pointer) =>
        _cache.Get(pointer.Page) is { HoldsSlots: false } cached && PageHeader.Decode(cached.Bytes) is var head
            && head.Self == pointer.Page && head.Generation == pointer.Generation ? cached : null;

    // ── The pages with slots ───────────────────────────────────────────────────────────────────────

    /// <summary>Where the pages of one slot are read together, and where a slot is put together that lies on more than one.</summary>
    private byte[]? _run, _slot;

    /// <summary>The <paramref name="length"/> bytes from byte <paramref name="at"/> of <paramref name="extent"/> on, from the cache where it has their pages. What it has not is read with one call: with
    /// <paramref name="whole"/>, and where READs come to the extent again and again (<see cref="PaysWhole"/>), all of the extent; where the cache has no room for that, the pages of these bytes if they were
    /// asked for not long ago (<see cref="PageCache.IsReturning"/>); and otherwise these bytes alone. They can be
    /// read until the next operation on the store. False when the medium refused.</summary>
    public bool TryReadSlot(PageRun extent, int at, int length, bool whole, out ReadOnlySpan<byte> bytes)
    {
        bytes = default;
        uint page = extent.First + (uint)(at / PageHeader.PageSize), last = extent.First + (uint)((at + length - 1) / PageHeader.PageSize);
        int within = at % PageHeader.PageSize;
        if (_cache.Get(page) is { HoldsSlots: true } held && last < held.End)
        {
            bytes = held.Bytes.AsSpan((int)(page - held.Page) * PageHeader.PageSize + within, length);
            return true;
        }
        bool hasRoom = false;
        if (whole || PaysWhole(extent, length, out hasRoom) && hasRoom)
        {
            if (ReadTogether(extent) is not { } all) return false;
            bytes = all.AsSpan(at, length);
            return true;
        }
        var on = SlotsOn(page);
        if (_slot is null || _slot.Length < length) _slot = new byte[length];
        if (hasRoom || (on.IsEmpty && !_cache.IsReturning(page)) | (page != last && SlotsOn(last).IsEmpty && !_cache.IsReturning(last)))
        {
            try { medium.ReadAt((long)extent.First * PageHeader.PageSize + at, _slot.AsSpan(0, length)); }
            catch (Exception e) when (IsRefusal(e)) { return false; }
            _reads++;
            bytes = _slot.AsSpan(0, length);
            return true;
        }
        if (on.IsEmpty) on = ReadSlots(page, last);
        if (on.IsEmpty) return false;
        for (int done = 0; ; within = 0)
        {
            int part = Math.Min(length - done, PageHeader.PageSize - within);
            on.Slice(within, part).CopyTo(_slot.AsSpan(done));
            done += part;
            if (page == last) break;
            page++;
            on = SlotsOn(page);
            if (on.IsEmpty) on = ReadSlots(page, last);
            if (on.IsEmpty) return false;
        }
        bytes = _slot.AsSpan(0, length);
        return true;
    }

    /// <summary>Read the pages of <paramref name="run"/> with one call and keep them as one entry; their bytes, null when the medium refused. The medium reads into the array that is kept: most of what an
    /// extent costs is the first touch of that memory, and a copy from another place costs as much as the read.</summary>
    private byte[]? ReadTogether(PageRun run)
    {
        byte[] bytes = _cache.TakeArray((int)run.Pages);
        try { medium.ReadAt((long)run.First * PageHeader.PageSize, bytes); }
        catch (Exception e) when (IsRefusal(e)) { return null; }
        _reads++;
        _cache.Put(run.First, bytes, holdsSlots: true);
        return bytes;
    }

    /// <summary>How often the medium was asked for a slot of an extent, by the extent's first page; forgotten when they are many.</summary>
    private readonly Dictionary<uint, int> _asked = [];
    private const int MostAsked = 1 << 16;

    /// <summary>The slots that are read one by one before their extent is read whole. To have an extent here takes about as long as to read thirty slots, most of it for the memory of its pages and not for the
    /// host: a few READs in a large file are so no dearer than the slots they read, and a program that goes on reading has lost little.</summary>
    internal const int SlotsBeforeWhole = 8;

    /// <summary>Whether so many READs came to <paramref name="extent"/> that it pays to have all of it here, each for <paramref name="length"/> bytes, and whether the cache has room for it that nobody uses.</summary>
    private bool PaysWhole(PageRun extent, int length, out bool hasRoom)
    {
        if (_asked.Count >= MostAsked) _asked.Clear();
        ref int asked = ref CollectionsMarshal.GetValueRefOrAddDefault(_asked, extent.First, out _);
        bool pays = ++asked > SlotsBeforeWhole || (long)asked * length >= extent.Pages * PageHeader.PageSize;
        hasRoom = _cache.HasRoomFor((int)extent.Pages);
        return pays;
    }

    /// <summary>The bytes of <paramref name="page"/> when its slots are here; none when they are not.</summary>
    private Span<byte> SlotsOn(uint page) =>
        _cache.Get(page) is { HoldsSlots: true } cached ? cached.Bytes.AsSpan((int)(page - cached.Page) * PageHeader.PageSize, PageHeader.PageSize) : default;

    /// <summary>Read the pages <paramref name="wanted"/> to <paramref name="last"/>, which one slot lies on, with one call and keep each by itself, for the slots beside it lie on some of them too; the bytes of
    /// <paramref name="wanted"/>, none when the medium refused.</summary>
    private Span<byte> ReadSlots(uint wanted, uint last)
    {
        var run = new PageRun(wanted, last - wanted + 1);
        if (run.Pages == 1) return ReadTogether(run);
        int length = (int)run.Pages * PageHeader.PageSize;
        if (_run is null || _run.Length < length) _run = new byte[length];
        var read = _run.AsSpan(0, length);
        try { medium.ReadAt((long)run.First * PageHeader.PageSize, read); }
        catch (Exception e) when (IsRefusal(e)) { return default; }
        _reads++;
        byte[]? found = null;
        for (uint page = run.First; page < run.End; page++, read = read[PageHeader.PageSize..])
        {
            if (page != wanted && !SlotsOn(page).IsEmpty) continue;
            byte[] bytes = _cache.TakeArray();
            read[..PageHeader.PageSize].CopyTo(bytes);
            _cache.Put(page, bytes, holdsSlots: true);
            if (page == wanted) found = bytes;
        }
        return found;
    }

    /// <summary>The medium has <paramref name="slots"/> now: so have the pages that are here.</summary>
    public void Settle(SlotWrites slots) => slots.CopyTo(SlotsOn);

    /// <inheritdoc cref="PageCache.ForgetSlots"/>
    public void ForgetSlots() => _cache.ForgetSlots();

    /// <summary>Forget every cached page: the cold-cache seam of the performance witnesses.</summary>
    public void DropCache() => _cache.Clear();

    /// <summary>Have the page cache keep at least <paramref name="pages"/> pages: the input-output areas of a
    /// connector attached with a RESERVE clause (§2023:12.4.5.14.3 GR1).</summary>
    public void ReserveCache(int pages) => _cache.Reserve(pages);
}
