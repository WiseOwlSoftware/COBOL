// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>⛔ THE PAGE I/O OF ONE STORE (docs/rearchitecture/DESIGN-runtime-library.md 2.2.1.11): the
/// <see cref="IPageMedium"/>, the page cache, the counters a witness reads, and the one mapping of every refusal of the medium
/// to a status. <see cref="PagedFile"/> owns one and every engine of the store reads and writes through it; nothing else of
/// the store touches the medium.</summary>
internal sealed class PageIo(IPageMedium medium, int cachePages)
{
    private readonly PageCache _cache = new(cachePages);
    private long _reads, _writes, _syncs;
    private int _cacheEpoch;

    /// <summary>What the last refused write answers at a changing statement: the boundary when the host said the file
    /// cannot grow further (2.2.1.9), else '30'.</summary>
    public StoreStatus LastRefusal { get; private set; } = StoreStatus.PermanentError;

    /// <summary>The page I/O performed so far.</summary>
    public IoCounters Counters => new(_reads, _writes, _syncs);

    /// <summary>One more each time the store adopted page 2 from another run unit and dropped its page cache.</summary>
    public int CacheEpoch => _cacheEpoch;

    /// <summary>The pages the cache holds at most.</summary>
    public int CacheCapacity => _cache.Capacity;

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

    /// <summary>Read a page through a stamped pointer (2.2.1.6 R3): <see cref="PageCheck.Whole"/> only when its checksum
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

    /// <summary>⛔ Read a TREE NODE through a stamped pointer (2.2.1.6 R3): what <see cref="Read"/> would
    /// answer, and on <see cref="PageCheck.Whole"/> the node the page decodes to (<see cref="BTreeNodeCodec.Decode"/>; null
    /// for a body that is not a node: damage). The node is decoded once per cached page and generation and served from the
    /// page cache after that, so a walk over cached pages allocates nothing; it carries <paramref name="pointer"/> as its
    /// page and is never changed (an edit copies it, <see cref="BTreeNode"/>).</summary>
    public PageCheck ReadNode(PagePointer pointer, out BTreeNode? node)
    {
        if (pointer.IsNone) throw new ArgumentException("no page", nameof(pointer));
        if (Cached(pointer) is { } cached)
        {
            node = cached.Node ??= BTreeNodeCodec.Decode(cached.Bytes, pointer);
            return PageCheck.Whole;
        }
        node = null;
        var page = new byte[PageHeader.PageSize];
        if (!TryReadRaw(pointer.Page, page)) return PageCheck.Unreadable;
        var check = PageHeader.Check(page, pointer.Page, pointer.Generation);
        if (check != PageCheck.Whole) return check;
        node = _cache.Put(pointer.Page, page).Node = BTreeNodeCodec.Decode(page, pointer);
        return check;
    }

    /// <summary>The cached page <paramref name="pointer"/> stamps: held under its own <c>self</c> and generation (verified
    /// when it entered), or null.</summary>
    private CachedPage? Cached(PagePointer pointer) =>
        _cache.Get(pointer.Page) is { } cached && PageHeader.Decode(cached.Bytes) is var head
            && head.Self == pointer.Page && head.Generation == pointer.Generation ? cached : null;

    /// <summary>Forget every cached page (2.2.1.7's drop when page 2 is adopted from another run unit; the cold-cache
    /// seam of 2.2.1.11's witnesses).</summary>
    public void DropCache()
    {
        _cache.Clear();
        _cacheEpoch++;
    }

    /// <summary>Raise the page cache's capacity to at least <paramref name="pages"/> — the input-output areas of a
    /// connector attached with a RESERVE clause (§2023:12.4.5.14.3 GR1, 2.2.1.13).</summary>
    public void ReserveCache(int pages) => _cache.Reserve(pages);

    /// <summary>Whether the medium holds a store page past the meta pages (<see cref="MetaSlots.IsStorePage"/>); true when the
    /// medium refuses to say, so a refusal never passes for an empty file. Asked only of a store two of whose three meta pages
    /// are unreadable, so the walk of the file is never a sound store's cost.</summary>
    public bool MayHoldStorePages()
    {
        if (!TryLength(out long length)) return true;
        var page = new byte[PageHeader.PageSize];
        for (uint p = MetaPage.MetaPages; (p + 1L) * PageHeader.PageSize <= length; p++)
            if (!TryReadRaw(p, page) || MetaSlots.IsStorePage(page, p)) return true;
        return false;
    }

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
