// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>A keyed store: B+ trees in pages of a file, and in the same file a log of the statements that changed them since the last checkpoint. The rules, enforced here and
/// nowhere else:
/// <list type="number">
/// <item><b>A statement is one log record</b> (<see cref="Execute"/>). It is complete when its record is whole in the log; nothing else of it reaches the host.</item>
/// <item><b>The trees live in memory between checkpoints.</b> A changed node has no page until a checkpoint gives it one.</item>
/// <item><b>A checkpoint never writes a page that a meta on the medium may still need</b>, nor a segment of the log that one may still need. It writes the changed nodes to free
/// pages, then one meta page. What a checkpoint gave up is written again only after the checkpoint that follows it: until then the meta before it may be what an OPEN starts
/// from.</item>
/// <item><b>A checkpoint waits for the medium once</b>, between its pages and its meta. Its own meta is durable with the next wait: a power failure that takes it leaves the meta before it,
/// whose log leads to the same state.</item>
/// <item><b>An OPEN starts from the newest meta that verifies and applies the records behind it</b>, in order, up to the first that is not whole
/// (<see cref="CatchUp"/>). The code that applies a record there is the one that applied it at the statement (<see cref="Apply"/>).</item>
/// <item><b>Space is taken before the statement</b> (<see cref="HaveRoom"/>), never at a checkpoint. A full disk is that statement's status.</item>
/// <item><b>After a sync that was refused the store is not used again</b> until it is opened again: the host may have dropped what it did not write.</item>
/// </list>
/// <para><b>Run units that share the file</b> are several stores over one medium, each statement inside the store mutex. Whoever enters applies the
/// records others wrote (<see cref="Enter"/>), and starts from their meta where one made a checkpoint.</para></summary>
internal sealed class PagedFile
{
    /// <summary>The format's capacity: 32-bit page numbers address 2^32 pages of 4 096 bytes.
    /// A statement for which the file would have to grow past it answers <see cref="StoreStatus.Boundary"/>.</summary>
    public const ulong FormatPages = 1ul << 32;

    /// <summary>The log between two checkpoints is at least and at most this long, and a quarter of the file in between: what an OPEN after a kill has to apply, against how often a
    /// loading program waits for the medium.</summary>
    private const long LeastLogBytes = 4L << 20, MostLogBytes = 64L << 20;

    /// <summary>How many pages a file grows by: half of what it has, between these.</summary>
    private const ulong LeastGrowth = 12, MostGrowth = 256;

    private readonly StatementLog _log;
    private readonly BTree?[] _trees = new BTree?[TreeId.Count];

    /// <summary>The pages a checkpoint may write now, the ones the last checkpoint gave up, and the ones given up since it.</summary>
    private PageSet _free = new();
    private PageSet _wait = new();
    private readonly List<uint> _given = [];

    /// <summary>The pages of the newest meta's two lists.</summary>
    private readonly List<PagePointer> _lists = [];

    private uint _nextSlot;
    private ulong _pageCount;
    private int _dirty;

    /// <summary>The head facts as they stand, encoded (empty: none), and whether they changed since the last checkpoint.</summary>
    private byte[] _facts = [];
    private bool _factsChanged;

    /// <summary>Whether a CLOSE has something to make durable: this run unit changed the file since the last checkpoint, or created it, or its OPEN found records behind the
    /// meta, which their run unit did not wait for.</summary>
    private bool _changed;

    /// <summary>Whether the next wait for the medium is for the file's name too: this store was created in a file that held none.</summary>
    private bool _nameOwed;

    /// <summary>Whether the log says that a sync was refused since the newest meta: the host may show pages it will not keep.</summary>
    private bool _doubted;

    /// <summary>Whether the log behind the newest meta has changed anything: a record that tells of a checkpoint does not.</summary>
    private bool _applied;

    /// <summary>The highest checkpoint the log told of. Its meta may be damaged since; its number is not given again, because a run unit can still have its pages.</summary>
    private ulong _highestMet;

    private PagedFile(PageIo io, bool writable, bool coherent, StoreOrders orders)
    {
        Pages = io;
        Writable = writable;
        Coherent = coherent;
        Orders = orders;
        _log = new StatementLog(io);
    }

    /// <summary>The store's page I/O.</summary>
    internal PageIo Pages { get; }

    /// <summary>The orders of the trees.</summary>
    internal StoreOrders Orders { get; private set; }

    /// <summary>Whether another run unit may have the file open: each statement of one that may change it runs inside the store mutex and begins with <see cref="Enter"/>.</summary>
    internal bool Coherent { get; set; }

    /// <summary>Whether the store has a handle it may write through.</summary>
    public bool Writable { get; internal set; }

    /// <summary>Whether a sync was refused, or the memory of the store cannot be trusted: every operation answers '30' until the file is opened again.</summary>
    public bool IsLost { get; private set; }

    /// <summary>The meta the store last started from or wrote.</summary>
    public MetaPage Meta { get; private set; } = null!;

    /// <summary>The next release ordinal (§2023:14.9.51.4 GR40).</summary>
    public ulong ReleaseMint { get; private set; }

    /// <summary>The lowest transaction id nobody drew, never 0.</summary>
    public ulong TransactionMint { get; private set; } = 1;

    /// <summary>The operations of the host performed so far.</summary>
    public IoCounters Counters => Pages.Counters;

    /// <summary>The place of the log behind the last statement: two stores that are at the same place of one file hold the same records.</summary>
    internal LogPosition Position => _log.Position;

    /// <summary>The tree <paramref name="id"/> (<see cref="TreeId"/>) as the last statement left it.</summary>
    public BTree Tree(byte id) => _trees[id] ?? throw new InvalidOperationException($"the store has no tree {id}, or nobody said its order");

    /// <summary>Whether the store has the tree <paramref name="id"/> and knows its order.</summary>
    public bool HasTree(byte id) => _trees[id] is not null;

    /// <summary>Learn from <paramref name="orders"/> the orders of the trees whose order nobody has said yet: a connector that declares more keys than the one before it.</summary>
    internal void Learn(StoreOrders orders)
    {
        if (orders.Alternates.Count <= Orders.Alternates.Count) return;
        Orders = Orders with { Alternates = [.. Orders.Alternates, .. orders.Alternates.Skip(Orders.Alternates.Count)] };
        for (int i = 0; i < Meta.AlternateRoots.Count; i++)
            if (_trees[TreeId.Alternate(i)] is null) Plant(TreeId.Alternate(i), AlternateOrder(i), Meta.AlternateRoots[i]);
    }

    /// <summary>The order of alternate tree <paramref name="i"/>: the connector's; or the native one, where the file says so for the key and the prime key's order shows that the file has no CODE-SET;
    /// else nobody knows it.</summary>
    private IKeyOrder? AlternateOrder(int i) =>
        i < Orders.Alternates.Count ? Orders.Alternates[i]
            : ReferenceEquals(Orders.Prime, KeyOrders.Ordinal) && Meta.Kind.RequireAttributes().Keys[i + 1].Collation == FixedFileAttributes.NativeFingerprint
                ? new CompositeKeyOrder(KeyOrders.Ordinal) : null;

    private void Plant(byte id, IKeyOrder? order, PagePointer root)
    {
        if (_trees[id] is { } tree) tree.Adopt(root);
        else if (order is not null) _trees[id] = new BTree(this, order, root);
    }

    // ── Creation (§2023:14.9.27.4 GR18) ──────────────────────────────────────────────────────────────────────────

    /// <summary><c>OPEN OUTPUT</c>'s creation (§2023:14.9.27.4 GR18, <i>"After the creation of the file, the file contains no records"</i>).
    /// <para>In a file of no bytes the metas are written with one call and nobody waits: a creation that a power failure undid in part is a file in which nothing was
    /// promised (<see cref="MetaSlots.WasNeverMade"/>).</para>
    /// <para>Over another file the new store's meta goes beside the previous store's, numbered above it, and is durable before anything the previous store needs is written over. A
    /// death before leaves the previous file, a death after it the new one. A refusal before is §2023:14.9.27.4 GR25's unsuccessful OPEN, <i>"the file is not affected"</i>: the page
    /// gets its previous bytes back and the file its previous length.</para>
    /// <para><paramref name="replaced"/> says whether the file is another one than before, whatever the status.</para></summary>
    public static StoreStatus Create(IPageMedium medium, StoreKind kind, bool coherent, StoreOrders orders, out PagedFile? store, out bool replaced,
        int cachePages = PageCache.DefaultPages)
    {
        if (!kind.Fits)
            throw new ArgumentException("the key descriptors exceed the meta page; the OPEN refuses the declaration first", nameof(kind));
        store = null;
        replaced = false;
        var io = new PageIo(medium, cachePages);
        var made = new PagedFile(io, writable: true, coherent, orders);
        if (!io.TryReadMetas(out var before)) return StoreStatus.PermanentError;
        var segment = new LogSegment(MetaPage.MetaPages, StatementLog.FirstPages);
        var storeId = Guid.NewGuid();
        made._log.Create(segment, storeId);
        uint slot = before.Newest is null ? MetaPage.SlotA : before.OtherSlot;
        var none = PagePointer.None;
        var meta = new MetaPage(kind, storeId, before.Highest + 1, segment.End, 0, 1, none, none, none, none, none, none, none,
            made._log.StateFrom(segment, []), Enumerable.Repeat(none, kind.AlternateKeyCount).ToArray());
        long bytes = (long)segment.End * PageHeader.PageSize;
        if (before.WasNeverMade)
        {
            // What a power failure left of a store that was never synced goes: its pages would be nobody's, and its log would be read as this one's first segment.
            if (before.Length > 0 && !io.TrySetLength(0)) return StoreStatus.PermanentError;
            if (!io.TryAllocate(bytes) || !io.TryWriteRun(0, [meta.Encode(MetaPage.SlotA), new byte[PageHeader.PageSize]]))
            {
                replaced = !io.TrySetLength(before.Length);
                return StoreStatus.PermanentError;
            }
        }
        else
        {
            // At no moment does the new meta count pages the file has not. The log's pages keep what the previous file had there: no record of it follows from the new store's number.
            if (!io.TryAllocate(bytes)) return StoreStatus.PermanentError;
            if (!io.TryWrite(slot, meta.Encode(slot)) || !io.TrySync())
            {
                // Whether the page arrived or not, the previous bytes go back. Refused too, the file is another one only if the page is there.
                replaced = !io.TryWrite(slot, before.Page(slot).ToArray()) && !(io.TryReadMetas(out var after) && after.Page(slot).SequenceEqual(before.Page(slot)))
                    || before.Length < bytes && !io.TrySetLength(before.Length);
                io.TrySync();
                return StoreStatus.PermanentError;
            }
            replaced = true;
            // The meta of the previous store is below the new one's number; its pages go with the length.
            if (!io.TrySetLength(bytes)) return StoreStatus.PermanentError;
            // For the run units that share the file, which look at it at every statement. Refused, they look at the metas too, and the next OPEN writes it.
            made._log.WriteHeader();
        }
        replaced = true;
        made.StandOn(meta, slot);
        (made._changed, made._nameOwed) = (true, before.WasNeverMade);
        store = made;
        return StoreStatus.Ok;
    }

    /// <summary>Start at <paramref name="meta"/>, which this store wrote into <paramref name="slot"/> and which has no page and no record behind it.</summary>
    private void StandOn(MetaPage meta, uint slot)
    {
        _nextSlot = MetaPage.SlotA + MetaPage.SlotB - slot;
        _pageCount = meta.PageCount;
        TakeTrees(meta);
    }

    private void TakeTrees(MetaPage meta)
    {
        Meta = meta;
        (ReleaseMint, TransactionMint) = (meta.ReleaseMint, Math.Max(1, meta.TransactionMint));
        Plant(TreeId.Prime, Orders.Prime, meta.PrimeRoot);
        for (int i = 0; i < meta.AlternateRoots.Count; i++) Plant(TreeId.Alternate(i), AlternateOrder(i), meta.AlternateRoots[i]);
        Plant(TreeId.Transactions, KeyOrders.Ordinal, meta.TransactionsRoot);
        Plant(TreeId.Undo, new UndoKeyOrder(Orders.Holdings), meta.UndoRoot);
        Plant(TreeId.Holdings, Orders.Holdings, meta.HoldingsRoot);
        _dirty = 0;
    }

    /// <summary>A store that has the trees <paramref name="meta"/> names and no log: a file of a format that has none, read as it is.</summary>
    internal static PagedFile Over(PageIo io, StoreOrders orders, MetaPage meta)
    {
        var file = new PagedFile(io, writable: false, coherent: false, orders) { _pageCount = meta.PageCount };
        file.TakeTrees(meta);
        return file;
    }

    /// <summary>Whether no store was ever made in the file behind <paramref name="medium"/> (<see cref="MetaSlots.WasNeverMade"/>); false when the medium would not say.</summary>
    public static bool TryAskWhetherNeverMade(IPageMedium medium, out bool never)
    {
        never = false;
        if (!new PageIo(medium, 1).TryReadMetas(out var slots)) return false;
        never = slots.WasNeverMade;
        return true;
    }

    // ── OPEN and recovery ───────────────────────────────────────────────────────────────────────────────────────

    /// <summary>OPEN the store that is there. The caller holds the store mutex. Nothing is written but by a writable OPEN of a file of an older format, which gets the form
    /// of today (<see cref="FormatSix"/>), and the header of a segment a power failure took. <paramref name="messageStore"/> says which family the caller opens (the message control system's store, or a keyed file's), and
    /// a store of the other is '30', so a keyed file someone put at <c>mcs.store</c> is refused rather than misread.</summary>
    public static StoreStatus Open(IPageMedium medium, bool writable, bool coherent, StoreOrders orders, out PagedFile? store,
        int cachePages = PageCache.DefaultPages, bool messageStore = false)
    {
        store = null;
        var io = new PageIo(medium, cachePages);
        if (!io.TryReadMetas(out var slots)) return StoreStatus.PermanentError;
        if (slots.Kind is not { } kind || kind.IsMessage != messageStore) return StoreStatus.PermanentError;
        if (slots.Newest is null)
        {
            if (!writable)
            {
                var read = FormatSix.Read(io, slots, orders, out var meta);
                if (read != StoreStatus.Ok) return read;
                store = Over(io, orders, meta!);
                store.Coherent = coherent;
                return StoreStatus.Ok;
            }
            var converted = FormatSix.Convert(io, slots, orders);
            if (converted != StoreStatus.Ok) return converted;
            if (!io.TryReadMetas(out slots) || slots.Newest is null) return StoreStatus.PermanentError;
        }
        var opened = new PagedFile(io, writable, coherent, orders);
        var status = opened.Start(slots);
        opened._changed = opened._applied;   // it owes the checkpoint of what it found in the log
        if (status == StoreStatus.Ok && writable) status = opened.BecomeWriter();
        if (status == StoreStatus.Ok) store = opened;
        return status;
    }

    /// <summary>The store has a handle to write through from here on.</summary>
    internal StoreStatus BecomeWriter()
    {
        Writable = true;
        return _log.IsNowhere || _log.MendHeader() ? StoreStatus.Ok : StoreStatus.PermanentError;
    }

    /// <summary>Give the views of the log back, before the handle they were made through goes.</summary>
    internal void ReleaseViews() => _log.ReleaseViews();

    /// <summary>The last handle to write through is about to go: the records are where a reader finds them.</summary>
    internal void BecomeReader()
    {
        Writable = false;
        _log.ReleaseViews();
    }

    /// <summary>Start from the newest meta of <paramref name="slots"/>, dropping whatever is in memory, and apply the records behind it.</summary>
    private StoreStatus Start(MetaSlots slots)
    {
        var meta = slots.Newest!;
        _nextSlot = slots.OtherSlot;
        _doubted = false;
        _given.Clear();
        _lists.Clear();
        _free = new PageSet();
        _wait = new PageSet();
        if (FreeList.Read(Pages, meta.FreeList, _free, _lists) != PageCheck.Whole || FreeList.Read(Pages, meta.PendingList, _wait, _lists) != PageCheck.Whole)
            return StoreStatus.PermanentError;
        TakeTrees(meta);
        _facts = [];
        _factsChanged = false;
        if (!meta.HeadFacts.IsNone && !ReadFacts(meta.HeadFacts)) return StoreStatus.PermanentError;
        _log.Start(meta.Log.Segments, meta.Log.Held, meta.Log.Start, meta.Log.Lead);
        _pageCount = meta.PageCount;
        _applied = false;
        var status = CatchUp(sharing: false);
        if (status != StoreStatus.Ok || !ReferenceEquals(Meta, meta)) return status;   // a checkpoint met on the way was started from
        // The lists say what is free of the pages the meta knew. The file may have more: none of them is anybody's but the log's, whose segments are known now.
        return SeeGrowth() ? StoreStatus.Ok : StoreStatus.PermanentError;
    }

    private bool ReadFacts(PagePointer at)
    {
        var page = new byte[PageHeader.PageSize];
        if (Pages.ReadAround(at, page) != PageCheck.Whole || PageHeader.Decode(page) is not { Kind: PageKind.Free } header) return false;
        _facts = page.AsSpan(PageHeader.Bytes, header.Entries).ToArray();
        return true;
    }

    /// <summary>Apply the records behind the position, whoever wrote them, up to the first that is not whole. <paramref name="sharing"/>: others have been at work since this store stood there.</summary>
    private StoreStatus CatchUp(bool sharing)
    {
        LogEnd end;
        while (_log.TryNext(out var kind, out var payload, out end))
            switch (kind)
            {
                case LogKind.Statement:
                    if (!Apply(payload)) return StoreStatus.PermanentError;
                    _applied = true;
                    break;
                case LogKind.HeadFacts:
                    TakeFacts(payload);
                    _applied = true;
                    break;
                case LogKind.Doubt:
                    _doubted = _applied = true;
                    break;
                case LogKind.Checkpoint when BinaryPrimitives.ReadUInt64LittleEndian(payload) is var made && made > Meta.Generation:
                    _highestMet = Math.Max(_highestMet, made);
                    var status = StartFromNewer(out bool started);
                    if (status != StoreStatus.Ok || started) return status;
                    break;
            }
        return end switch
        {
            LogEnd.Refused => StoreStatus.PermanentError,
            LogEnd.SegmentGone when sharing => StartFromNewer(out _),
            _ => StoreStatus.Ok,
        };
    }

    /// <summary>Start from the metas as an OPEN does, when they have a checkpoint this store did not start from: what it knows of the file is of a time before. The newest there is, not
    /// one a record names: that can be written over since, or be lost. With no newer one the store stands where the log ends. No meta at all is no answer.</summary>
    private StoreStatus StartFromNewer(out bool started)
    {
        started = false;
        if (!Pages.TryReadMetas(out var slots)) return StoreStatus.PermanentError;
        if (slots.Newest is not { } newest) return _log.IsNowhere ? StoreStatus.Ok : StoreStatus.PermanentError;
        if (newest.Generation <= Meta.Generation) return StoreStatus.Ok;
        started = true;
        return Start(slots);
    }

    // ── A statement ─────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>What a statement does before it looks at a tree, inside the store mutex: the records other run units wrote are applied. Nothing in a store nobody shares.</summary>
    public StoreStatus Enter()
    {
        if (IsLost) return StoreStatus.PermanentError;
        if (!Coherent) return StoreStatus.Ok;
        _log.ForgetAhead();
        bool stands = false;
        if (!_log.IsNowhere && !_log.TryAskItsSegment(out stands)) return StoreStatus.PermanentError;
        if (!stands)
        {
            var status = StartFromNewer(out bool started);
            if (status != StoreStatus.Ok || started || _log.IsNowhere) return status;
        }
        return CatchUp(sharing: true);
    }

    /// <summary>Do the statement <paramref name="edits"/>: space for it, its record in the log, then its edits applied to the trees. <paramref name="done"/>: it is complete and survives the
    /// death of the process; that can come with '30', when the checkpoint behind it was refused. Not done: nothing of it was, or the store is lost and cannot say
    /// (<see cref="IsStatementInDoubt"/>). The caller decided on the trees as they stand that the edits are right, and holds the store mutex.</summary>
    public StoreStatus Execute(StatementEdits edits, out bool done)
    {
        done = false;
        if (!Writable) throw new InvalidOperationException("an INPUT store changes nothing");
        if (IsLost) return StoreStatus.PermanentError;
        if (edits.Count == 0)
        {
            done = true;
            return StoreStatus.Ok;
        }
        edits.SetMints(ReleaseMint + (ulong)edits.Ordinals, Math.Max(TransactionMint, edits.DrawnTransaction + 1));
        if (!Foresee(edits.Payload, out int pages) || !HaveRoom(pages) || !HaveLog(edits.Payload.Length))
            return IsLost ? StoreStatus.PermanentError : Pages.LastRefusal;
        if (!_log.Append(edits))
        {
            if (_log.IsInDoubt)
            {
                IsStatementInDoubt = true;
                Lose();
            }
            return Pages.LastRefusal;
        }
        done = _changed = true;
        if (!Apply(edits.Payload)) return StoreStatus.PermanentError;
        return IsCheckpointDue ? MakeCheckpoint() : StoreStatus.Ok;
    }

    /// <summary>Whether the store is lost because the host refused a statement's record and would not say whether it arrived. Who opens the file again finds it behind
    /// <see cref="Position"/>, or does not.</summary>
    public bool IsStatementInDoubt { get; private set; }

    /// <summary>Read what the edits need while the statement can still be refused, and say how many pages they can add to the next checkpoint.</summary>
    private bool Foresee(ReadOnlySpan<byte> payload, out int pages)
    {
        pages = 0;
        var edits = new StatementEdits.Reader(payload);
        try
        {
            while (edits.Next()) pages += Tree(edits.Tree).Prepare(edits.Key, edits.IsDelete ? 0 : edits.Value.Length);
            return true;
        }
        catch (TornPage) { return Pages.Refuse(StoreStatus.PermanentError); }
    }

    /// <summary>Make sure that a checkpoint made now, with <paramref name="more"/> pages more than there are to write, finds a free page for each: the file grows when it does not
    /// (rule 5), and by more than is missing when statements are to follow (<paramref name="ahead"/>). False when the medium refused, or the format has no more pages.</summary>
    private bool HaveRoom(int more, bool ahead = true)
    {
        // Beside the nodes: the two lists and the head facts.
        long needed = (long)_dirty + more + FreeList.PagesFor(_given.Count + _lists.Count + 1) + FreeList.PagesFor(_free.Runs + _wait.Runs + StatementLog.MaxSegments) + 1;
        if (_free.Count >= needed) return true;
        // Never at a number in memory: another run unit may have made the file longer.
        if (!SeeGrowth()) return false;
        if (_free.Count >= needed) return true;
        ulong missing = (ulong)(needed - _free.Count);
        if (_pageCount + missing > FormatPages) return Pages.Refuse(StoreStatus.Boundary);
        ulong step = ahead ? Math.Min(Math.Max(missing, Math.Clamp(_pageCount / 2, LeastGrowth, MostGrowth)), FormatPages - _pageCount) : missing;
        if (!Pages.TryAllocate((long)(_pageCount + step) * PageHeader.PageSize) && (step == missing || !Pages.TryAllocate((long)(_pageCount + missing) * PageHeader.PageSize)))
            return false;
        // The medium is asked, not believed: a page nobody made room for is not written.
        return SeeGrowth() && (_free.Count >= needed || Pages.Refuse(StoreStatus.PermanentError));
    }

    /// <summary>Count the pages behind the last one known as free, but for the log's: another run unit made the file longer, or this one. False when the medium will not say how
    /// long the file is.</summary>
    private bool SeeGrowth()
    {
        if (!Pages.TryLength(out long length)) return Pages.Refuse(StoreStatus.PermanentError);
        ulong pages = (ulong)(length / PageHeader.PageSize);
        if (pages <= _pageCount) return true;
        _free.AddBetween(_pageCount, pages, _log.Segments);
        _pageCount = pages;
        return true;
    }

    /// <summary>Make sure the record of <paramref name="payload"/> bytes fits the log. A log with no segment to go on in gets some back from two checkpoints.</summary>
    private bool HaveLog(int payload)
    {
        for (int checkpoints = 0; ; checkpoints++)
        {
            var room = _log.Reserve(payload);
            if (room == LogRoom.Ready) return true;
            if (room == LogRoom.Refused || checkpoints == 2)
            {
                if (_log.IsInDoubt) Lose();
                return room == LogRoom.Refused ? false : Pages.Refuse(StoreStatus.PermanentError);
            }
            if (MakeCheckpoint() != StoreStatus.Ok) return false;
        }
    }

    /// <summary>Apply the edits of a statement that is in the log. The one place the trees change: <see cref="Execute"/> and <see cref="CatchUp"/> both come here with the bytes the log
    /// has. False when a page the edits need cannot be read, or a record is of a form this build does not know: the memory is of no use then.</summary>
    private bool Apply(ReadOnlySpan<byte> payload)
    {
        var edits = new StatementEdits.Reader(payload);
        try
        {
            while (edits.Next())
            {
                if (_trees[edits.Tree] is not { } tree) return Lose();
                tree.Apply(edits.IsDelete, edits.Key, edits.Value);
            }
        }
        catch (TornPage) { return Lose(); }
        if (edits.IsUnknown) return Lose();
        (ReleaseMint, TransactionMint) = (edits.ReleaseMint, Math.Max(1, edits.TransactionMint));
        return true;
    }

    private bool Lose()
    {
        IsLost = true;
        _log.ReleaseViews();
        return Pages.Refuse(StoreStatus.PermanentError);
    }

    /// <summary>A tree has <paramref name="pages"/> more pages to write at the next checkpoint.</summary>
    internal void CountDirty(int pages) => _dirty += pages;

    /// <summary>The trees are not on <paramref name="page"/> any more. A meta on the medium may be: it is written again after the second checkpoint from here.</summary>
    internal void GiveUp(PagePointer page)
    {
        _given.Add(page.Page);
        Pages.Forget(page.Page);
    }

    // ── Head facts ──────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>What the file's head says beside its records, encoded; empty when it says nothing.</summary>
    internal ReadOnlySpan<byte> HeadFacts => _facts;

    /// <summary>Make <paramref name="facts"/> what the file's head says: one record of the log, as a statement is.</summary>
    internal StoreStatus SetHeadFacts(ReadOnlySpan<byte> facts)
    {
        if (IsLost) return StoreStatus.PermanentError;
        if (!HaveRoom(1) || !HaveLog(facts.Length)) return IsLost ? StoreStatus.PermanentError : Pages.LastRefusal;
        if (!_log.Append(LogKind.HeadFacts, facts))
        {
            if (_log.IsInDoubt) Lose();
            return Pages.LastRefusal;
        }
        TakeFacts(facts);
        _changed = true;
        return StoreStatus.Ok;
    }

    private void TakeFacts(ReadOnlySpan<byte> facts)
    {
        _facts = facts.ToArray();
        _factsChanged = true;
    }

    // ── Durability ──────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Make every statement answered so far, and everything it rests on, durable: one wait. After a refusal the store is lost.</summary>
    public StoreStatus Sync()
    {
        if (IsLost) return StoreStatus.PermanentError;
        return Wait() ? StoreStatus.Ok : AfterRefusedSync();
    }

    /// <summary>One wait for the medium: everything written and stored so far, by whoever has the file open, and the name of a file that was created. In doubt what this
    /// store stands on is written again first, the meta and the log behind it: the host may have dropped it when it refused a sync, and says that it is written.</summary>
    private bool Wait()
    {
        uint slot = MetaPage.SlotA + MetaPage.SlotB - _nextSlot;
        if (_doubted && !(Pages.TryWrite(slot, Meta.Encode(slot)) && _log.WriteAgain(Meta.Log))) return false;
        if (!_log.Sync() || _nameOwed && !Pages.TrySyncName()) return false;
        (_nameOwed, _doubted) = (false, false);
        return true;
    }

    private StoreStatus AfterRefusedSync()
    {
        // Who opens the file next has to know that the host may show what it will not keep.
        if (!_log.IsInDoubt) _log.Append(LogKind.Doubt, []);
        Lose();
        return StoreStatus.PermanentError;
    }

    private long LogCap => Math.Clamp((long)_pageCount * PageHeader.PageSize / 4, LeastLogBytes, MostLogBytes);

    private bool IsCheckpointDue => 2 * _dirty > Pages.CachePages || _log.BytesSinceStart > LogCap;

    /// <summary>A CLOSE of the file: what this run unit changed since the last checkpoint is made durable by one, with one wait. A file it did not change is left as it is.
    /// The views of the log are given back, whatever the answer: one of them keeps the file open. The log makes another at its next record.</summary>
    public StoreStatus Close()
    {
        var status = IsLost ? StoreStatus.PermanentError : Enter();
        if (status == StoreStatus.Ok && _changed) status = MakeCheckpoint();
        _log.ReleaseViews();
        return status;
    }

    /// <summary>Make a checkpoint: the changed nodes to free pages, the lists, a wait, and the meta into the slot of the older one. What the last checkpoint gave up, and the segments of the log
    /// before its start, are given back in the new meta: only the meta it is written over needed them. What the host refuses leaves the nodes changed and the pages free, and the next statement
    /// tries again; what the log has stays.</summary>
    internal StoreStatus MakeCheckpoint()
    {
        if (IsLost || !Pages.TryReadMetas(out var slots)) return StoreStatus.PermanentError;
        if (slots.Newest is { } newer && newer.Generation > Meta.Generation)
        {
            // A run unit died between its meta and its record of it, or a meta that was refused arrived: the pages this store has for free may be in it.
            var started = Start(slots);
            if (started != StoreStatus.Ok) return started;
        }
        // A statement found the room before it was done; what a recovery applied did not.
        if (!HaveRoom(0, ahead: false)) return StoreStatus.PermanentError;
        var given = new PageSet();
        given.Add(_given);
        given.Add(_lists.ConvertAll(static page => page.Page));
        if (_factsChanged && !Meta.HeadFacts.IsNone) given.Add([new PageRun(Meta.HeadFacts.Page, 1)]);
        var checkpoint = new Checkpoint(Math.Max(slots.Highest, Math.Max(Meta.Generation, _highestMet)) + 1, _free.Copy());
        var meta = Meta with
        {
            Generation = checkpoint.Generation,
            ReleaseMint = ReleaseMint,
            TransactionMint = TransactionMint,
            PageCount = _pageCount,
            PrimeRoot = Tree(TreeId.Prime).Stage(checkpoint),
            AlternateRoots = [.. Meta.AlternateRoots.Select((root, i) => _trees[TreeId.Alternate(i)]?.Stage(checkpoint) ?? root)],
            TransactionsRoot = Tree(TreeId.Transactions).Stage(checkpoint),
            UndoRoot = Tree(TreeId.Undo).Stage(checkpoint),
            HoldingsRoot = Tree(TreeId.Holdings).Stage(checkpoint),
            HeadFacts = _factsChanged ? StageFacts(checkpoint) : Meta.HeadFacts,
        };

        var dropped = new List<LogSegment>();
        var log = _log.StateFrom(Meta.Log.Segments[Meta.Log.Start.Segment], dropped);
        var lists = new List<PagePointer>();
        var pending = FreeList.Write(checkpoint, FreeList.PagesFor(given.Runs), () => given, lists);
        PageSet free = checkpoint.Free;
        var freeList = FreeList.Write(checkpoint, FreeList.PagesFor(checkpoint.Free.Runs + _wait.Runs + dropped.Count), () =>
        {
            free = checkpoint.Free.Copy();
            free.Add(_wait.Ascending);
            free.Add(dropped.Select(static segment => new PageRun(segment.First, segment.Pages)));
            return free;
        }, lists);
        meta = meta with { FreeList = freeList, PendingList = pending, Log = log };

        if (!checkpoint.Write(Pages)) return StoreStatus.PermanentError;
        if (!Wait()) return AfterRefusedSync();
        if (!Pages.TryWrite(_nextSlot, meta.Encode(_nextSlot))) return StoreStatus.PermanentError;

        // Everything changes here, after the meta is written, and not before.
        checkpoint.Settle(Pages);
        Meta = meta;
        _nextSlot = MetaPage.SlotA + MetaPage.SlotB - _nextSlot;
        (_free, _wait) = (free, given);
        _given.Clear();
        _lists.Clear();
        _lists.AddRange(lists);
        _log.Take(log);
        (_dirty, _changed, _factsChanged) = (0, false, false);
        if (Coherent)
        {
            // The run units that share the file learn of it. When the record does not arrive they find the meta before their own checkpoint.
            Span<byte> number = stackalloc byte[sizeof(ulong)];
            BinaryPrimitives.WriteUInt64LittleEndian(number, meta.Generation);
            _log.Append(LogKind.Checkpoint, number);
        }
        return StoreStatus.Ok;
    }

    private PagePointer StageFacts(Checkpoint checkpoint)
    {
        if (_facts.Length == 0) return PagePointer.None;
        var page = new byte[PageHeader.PageSize];
        _facts.CopyTo(page.AsSpan(PageHeader.Bytes));
        return checkpoint.Add(page, PageKind.Free, 0, (ushort)_facts.Length, 0);
    }

    // ── Reads (PageIo) ──────────────────────────────────────────────────────────────────────────────────────────

    /// <inheritdoc cref="PageIo.Read"/>
    public PageCheck Read(PagePointer pointer, Span<byte> page) => Pages.Read(pointer, page);

    /// <inheritdoc cref="PageIo.ReadNode"/>
    public PageCheck ReadNode(PagePointer pointer, out BTreeNode? node) => Pages.ReadNode(pointer, out node);

    /// <summary>Forget every page as it was read: the next statement reads what it needs from the medium. What waits for a checkpoint stays.</summary>
    public void DropCache()
    {
        Pages.DropCache();
        foreach (var tree in _trees) tree?.DropClean();
    }

    /// <inheritdoc cref="PageIo.ReserveCache"/>
    public void ReserveCache(int pages) => Pages.ReserveCache(pages);

    // ── What the tests ask ──────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Every page of the file and whose it is: the trees', the lists', the log's, free, or waiting for a checkpoint. Throws when two claim one page.</summary>
    internal IReadOnlyDictionary<uint, string> Account()
    {
        var pages = new SortedDictionary<uint, string>();
        void Claim(uint page, string owner)
        {
            if (!pages.TryAdd(page, owner)) throw new InvalidOperationException($"page {page} is '{pages[page]}' and '{owner}'");
        }
        for (uint slot = 0; slot < MetaPage.MetaPages; slot++) Claim(slot, "meta");
        for (int id = 0; id < _trees.Length; id++) _trees[id]?.Reach(page => Claim(page.Page, "tree"));
        foreach (var page in _lists) Claim(page.Page, "list");
        if (!Meta.HeadFacts.IsNone) Claim(Meta.HeadFacts.Page, "facts");
        foreach (var segment in _log.Segments)
            for (uint i = 0; i < segment.Pages; i++) Claim(segment.First + i, "log");
        foreach (var (set, owner) in new[] { (_free, "free"), (_wait, "wait") })
            foreach (var run in set.Ascending)
                for (uint i = 0; i < run.Pages; i++) Claim(run.First + i, owner);
        foreach (uint page in _given) Claim(page, "given up");
        return pages;
    }

    /// <summary>The changed nodes and waiting overflow pages the store counts.</summary>
    internal int Dirty => _dirty;
}
