// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>The PAGE I/O of one store: the
/// <see cref="IPageMedium"/>, the page cache, the counters a witness reads, and the one mapping of every refusal of the medium
/// to a status. <see cref="PagedFile"/> owns one and every engine of the store reads and writes through it; nothing else of
/// the store touches the medium.</summary>
internal sealed class PageIo(IPageMedium medium, int cachePages)
{
    private readonly PageCache _cache = new(cachePages);
    private long _reads, _writes, _syncs, _logWrites, _logBytes, _logReads, _growths;
    private int _cacheEpoch;

    /// <summary>What the last refused write answers at a changing statement: the boundary when the host said the file
    /// cannot grow further, else '30'.</summary>
    public StoreStatus LastRefusal { get; private set; } = StoreStatus.PermanentError;

    /// <summary>The page I/O performed so far.</summary>
    public IoCounters Counters => new(_reads, _writes, _syncs, _logWrites, _logBytes, _logReads, _growths);

    /// <summary>One more each time the store adopted page 2 from another run unit and dropped its page cache.</summary>
    public int CacheEpoch => _cacheEpoch;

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
        try
        {
            medium.Read(page, into);
            _reads++;
            return true;
        }
        catch (Exception e) when (IsRefusal(e)) { return false; }
    }

    /// <summary>Write page <paramref name="page"/>; false when the medium refused, <see cref="LastRefusal"/> then saying how.
    /// A page past the meta pages this store wrote is the page it reads, so it enters the cache.</summary>
    public bool TryWrite(uint page, byte[] bytes)
    {
        try
        {
            medium.Write(page, bytes);
            _writes++;
            if (page >= MetaPage.MetaPages) _cache.Put(page, bytes);   // a page this store wrote is the page it reads
            return true;
        }
        catch (Exception e) when (IsRefusal(e))
        {
            LastRefusal = e is MediumSizeLimitException ? StoreStatus.Boundary : StoreStatus.PermanentError;
            return false;
        }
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
    public ILogView? Map(long offset, int length, int from) => medium.Map(offset, length, from);

    /// <summary>Count <paramref name="bytes"/> stored through a view.</summary>
    public void CountStored(int bytes) => _logBytes += bytes;

    /// <summary>Page 2 as this store last read or wrote it, and what it says. Another run unit may have written it since, so it is only what the bytes
    /// of the next read are compared with (<see cref="TryReadWork"/>).</summary>
    private byte[] _workPage = [];
    private MetaPage? _work;

    /// <summary>The page the next read of page 2 is made into.</summary>
    private byte[] _workBuffer = new byte[PageHeader.PageSize];

    /// <summary>Read page 2 from the medium into <paramref name="work"/> (null: it does not validate); false when the medium refused. Page 2 is read at
    /// every statement's entry and is mostly what this store wrote there last. The bytes that are the same say the same, so they are not decoded again.</summary>
    public bool TryReadWork(out MetaPage? work)
    {
        work = null;
        if (!TryReadRaw(MetaPage.WorkSlot, _workBuffer)) return false;
        if (!_workBuffer.AsSpan().SequenceEqual(_workPage))
        {
            _work = MetaPage.Decode(_workBuffer, MetaPage.WorkSlot);
            (_workPage, _workBuffer) = (_workBuffer, new byte[PageHeader.PageSize]);
        }
        work = _work;
        return true;
    }

    /// <summary>Write <paramref name="work"/> as page 2; false when the medium refused (<see cref="TryWrite"/>).</summary>
    public bool TryWriteWork(MetaPage work)
    {
        var page = work.Encode(MetaPage.WorkSlot);
        if (!TryWrite(MetaPage.WorkSlot, page)) return false;
        (_workPage, _work) = (page, work);
        return true;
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
        if (check == PageCheck.Whole) _cache.Put(pointer.Page, page[..PageHeader.PageSize].ToArray());
        return check;
    }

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
            node = cached.Node ??= BTreeNode.Decode(cached.Bytes, pointer);
            return PageCheck.Whole;
        }
        node = null;
        var page = new byte[PageHeader.PageSize];
        if (!TryReadRaw(pointer.Page, page)) return PageCheck.Unreadable;
        var check = PageHeader.Check(page, pointer.Page, pointer.Generation);
        if (check != PageCheck.Whole) return check;
        node = _cache.Put(pointer.Page, page).Node = BTreeNode.Decode(page, pointer);
        return check;
    }

    /// <summary>The cached page <paramref name="pointer"/> stamps: held under its own <c>self</c> and generation (verified
    /// when it entered), or null.</summary>
    private CachedPage? Cached(PagePointer pointer) =>
        _cache.Get(pointer.Page) is { } cached && PageHeader.Decode(cached.Bytes) is var head
            && head.Self == pointer.Page && head.Generation == pointer.Generation ? cached : null;

    /// <summary>Forget every cached page (when page 2 is adopted from another run unit; also the cold-cache
    /// seam of the performance witnesses).</summary>
    public void DropCache()
    {
        _cache.Clear();
        _cacheEpoch++;
    }

    /// <summary>Raise the page cache's capacity to at least <paramref name="pages"/>: the input-output areas of a
    /// connector attached with a RESERVE clause (§2023:12.4.5.14.3 GR1).</summary>
    public void ReserveCache(int pages) => _cache.Reserve(pages);

    /// <summary><see cref="MetaSlots.HoldsWorkAbove"/> of this medium; true when it refuses to say how long it is.</summary>
    public bool HoldsWorkAbove(ulong generation) =>
        !TryLength(out long length) || MetaSlots.HoldsWorkAbove(generation, length, TryReadRaw);

    /// <summary>Read both committed meta slots (decoded; null for a slot that does not validate); false when the medium
    /// refused a read.</summary>
    public bool TryReadSlots(out MetaPage? a, out MetaPage? b)
    {
        a = b = null;
        var page = new byte[PageHeader.PageSize];
        if (!TryReadRaw(MetaPage.SlotA, page)) return false;
        a = MetaPage.Decode(page, MetaPage.SlotA);
        if (!TryReadRaw(MetaPage.SlotB, page)) return false;
        b = MetaPage.Decode(page, MetaPage.SlotB);
        return true;
    }
}
