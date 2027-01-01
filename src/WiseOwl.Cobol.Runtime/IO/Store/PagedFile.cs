// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;
using WiseOwl.Cobol.Runtime.IO.Host;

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
internal sealed class PagedFile : ILogPages
{
    /// <summary>The format's capacity: 32-bit page numbers address 2^32 pages of 4 096 bytes.
    /// A statement for which the file would have to grow past it answers <see cref="StoreStatus.Boundary"/>.</summary>
    public const ulong FormatPages = 1ul << 32;

    /// <summary>The log between two checkpoints is at least and at most this long, and a quarter of the file in between: what an OPEN after a kill has to apply, against how often a
    /// loading program waits for the medium.</summary>
    private const long LeastLogBytes = 4L << 20, MostLogBytes = 16L << 20;

    /// <summary>How long the log gets while a checkpoint is on its way, in what makes one due. What makes the next one due is there when the host answers, and a statement waits before there is more:
    /// the log's segments are in the file and mapped.</summary>
    private const int MostLogCaps = 2;

    /// <summary>How many pages a file grows by: half of what it has, between these.</summary>
    private const ulong LeastGrowth = 12, MostGrowth = 256;

    private readonly StatementLog _log;
    private BTree? _transactions, _undo, _holdings;

    /// <summary>The order of <see cref="_holdings"/>.</summary>
    private IKeyOrder? _holdingsOrder;
    private readonly DroppedTrees _dropped;

    /// <summary>The pages a checkpoint may write now, the ones the last checkpoint gave up, and the ones given up since it.</summary>
    private PageSet _free = new();
    private PageSet _wait = new();

    /// <summary>What a checkpoint works with, kept for the next one (<see cref="CheckpointPages"/>): its pages, the sets that take the place of <see cref="_free"/> and <see cref="_wait"/>, and the one
    /// it writes into the meta's list.</summary>
    private readonly CheckpointPages _checkpointPages = new();
    private readonly PageSet _freeListed = new();
    private PageSet _spareFree = new(), _spareWait = new();
    private readonly List<uint> _given = [];
    private readonly List<PageRun> _givenRuns = [];

    /// <summary>The records everybody works with.</summary>
    public StoreContent Current { get; private set; } = null!;

    /// <summary>The content a transaction is going to give the store at its COMMIT; null when none does.</summary>
    public StoreContent? New { get; private set; }

    /// <summary>The number of the next content.</summary>
    public uint ContentMint { get; private set; } = 1;

    /// <summary>The orders of the trees of the content that this run unit began, when they are not those of the store.</summary>
    private (uint Content, StoreOrders Orders)? _ordersOfNew;

    /// <summary>The slots of the records of every content.</summary>
    private IEnumerable<RecordSlots> Slots => new[] { Current.Slots, New?.Slots }.OfType<RecordSlots>();

    /// <summary>The extents nobody uses. A run unit that made one keeps it from the free pages: the checkpoints would write pages there.</summary>
    private readonly List<PageRun> _spare = [];

    /// <summary>The extents the log told of that lie behind the pages this store counts, so that it does not count them as free.</summary>
    private readonly List<PageRun> _takenAhead = [];

    /// <summary>The number of the log's first record that the newest checkpoint begun, by whichever run unit, does not know. An extent that a record from there on made is in no meta.</summary>
    private ulong _unknownFrom;

    /// <summary>How many slots the statements since the last checkpoint began have changed, and how many extents they have taken and not given up again.</summary>
    private int _slotEdits, _extentsTaken;

    /// <summary>A checkpoint is due after this many changed slots, or this many bytes of log: a run unit has them in memory, and the next OPEN reads them.</summary>
    private const int DueSlots = 32768, DueSlotLogBytes = 8 << 20;

    /// <summary>The most pages of dropped trees that one checkpoint reads.</summary>
    private const int MostDroppedReads = 1024;

    /// <summary>The fewest extents made for the statements that go on while the host writes the file to its disk.</summary>
    private const int LeastSpare = 4;

    /// <summary>The pages of the newest meta's two lists.</summary>
    private readonly List<PagePointer> _lists = [];

    private uint _nextSlot;
    private ulong _pageCount;
    private int _dirty
    {
        get;
        set
        {
            field = value;
            Pages.HoldChanged(value);
        }
    }

    /// <summary>Whether a CLOSE has something to make durable: this run unit changed the file since the last checkpoint, or created it, or its OPEN found records behind the
    /// meta, which their run unit did not wait for.</summary>
    private bool _changed;

    /// <summary>Whether the next wait for the medium is for the file's name too: this store was created in a file that held none.</summary>
    private bool _nameOwed;

    /// <summary>A sync of the log was announced and has no answer in it.</summary>
    private bool _syncUnanswered;

    /// <summary>A checkpoint of another run unit was announced, and this store does not stand on its meta.</summary>
    private bool _checkpointUnanswered;

    /// <summary>The log from behind the last announced sync of it, and from behind the last one that was answered well: what is before that is on the medium.</summary>
    private LogState? _announced, _proven;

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
        _log = new StatementLog(io, this);
        _dropped = new DroppedTrees(this);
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

    /// <summary>The tree <paramref name="id"/> (<see cref="TreeId"/>) as the last statement left it: one of the transactions, or one of the current content.</summary>
    public BTree Tree(byte id) => TreeOfTransactions(id) ?? Current.Tree(id);

    /// <summary>Whether the store has the tree <paramref name="id"/> and knows its order.</summary>
    public bool HasTree(byte id) => (TreeOfTransactions(id) ?? Current.Find(id)) is not null;

    private BTree? TreeOfTransactions(byte id) => id switch
    {
        TreeId.Transactions => _transactions,
        TreeId.Undo => _undo,
        TreeId.Holdings => _holdings,
        _ => null,
    };

    /// <summary>The content with <paramref name="number"/>; null when the store has it no more.</summary>
    public StoreContent? ContentOf(uint number) => number == Current.Number ? Current : number == New?.Number ? New : null;

    /// <summary>Learn from <paramref name="orders"/> the orders of the trees whose order nobody has said yet: a connector that declares more keys than the one before it.</summary>
    internal void Learn(StoreOrders orders)
    {
        if (orders.Alternates.Count <= Orders.Alternates.Count) return;
        Orders = Orders with { Alternates = [.. Orders.Alternates, .. orders.Alternates.Skip(Orders.Alternates.Count)] };
        Current.Learn(Orders);
        if (_ordersOfNew is null) New?.Learn(Orders);
    }

    /// <summary>Whether the store in the file behind <paramref name="medium"/> has a content, the current one or one that a transaction is going to give it, whose attributes <paramref name="attributes"/> do not
    /// contradict. The meta says what the current one was when it was written; who changes that meanwhile says so in the log.</summary>
    internal static bool HasContentOf(IPageMedium medium, FixedFileAttributes attributes, bool areKeysValidated) =>
        Open(medium, writable: false, coherent: false, StoreOrders.Unknown, out var store) == StoreStatus.Ok
        && new[] { store!.Current, store.New }.Any(content => content is not null && !content.Kind.RequireAttributes().Conflicts(attributes, areKeysValidated));

    /// <summary>Whether the current content of the store in the file behind <paramref name="medium"/> contradicts <paramref name="attributes"/> and the log has changes of it that its trees have not. Who knows
    /// only the keys of <paramref name="attributes"/> cannot bring those in, so he can make no checkpoint beside them (<see cref="KnowsAll"/>). The keys of a relative file are known to everybody.</summary>
    internal static bool IsLeftBehindFor(IPageMedium medium, FixedFileAttributes attributes, bool areKeysValidated) =>
        Open(medium, writable: false, coherent: false, StoreOrders.Unknown, out var store) == StoreStatus.Ok
        && store!.Current is { IsBehind: true, Kind.Slots: null } current && current.Kind.RequireAttributes().Conflicts(attributes, areKeysValidated);

    /// <summary>Whether the store in the file behind <paramref name="medium"/> has never had a record that everybody could see, and no transaction has committed a content: then only a transaction that did
    /// not end can have created the file. A file with no store in it has none; one that cannot be read may have.</summary>
    internal static bool HasNoRecords(IPageMedium medium)
    {
        if (TryAskWhetherNeverMade(medium, out bool never) && never) return true;
        return Open(medium, writable: false, coherent: false, StoreOrders.Unknown, out var store) == StoreStatus.Ok && store!.Current is { Number: StoreContent.First, IsUntouched: true };
    }

    // ── Creation (§2023:14.9.27.4 GR18) ──────────────────────────────────────────────────────────────────────────

    /// <summary><c>OPEN OUTPUT</c>'s creation (§2023:14.9.27.4 GR18, <i>"After the creation of the file, the file contains no records"</i>).
    /// <para>In a file of no bytes the metas are written with one call and nobody waits: a creation that a power failure undid in part is a file in which nothing was
    /// promised (<see cref="MetaSlots.WasNeverMade"/>).</para>
    /// <para>Over another file the new store's meta goes beside the previous store's, numbered above it, and is durable before anything the previous store needs is written over. A
    /// death before leaves the previous file, a death after it the new one. A refusal before is §2023:14.9.27.4 GR25's unsuccessful OPEN, <i>"the file is not affected"</i>: the page
    /// gets its previous bytes back and the file its previous length.</para></summary>
    public static StoreStatus Create(IPageMedium medium, StoreKind kind, bool coherent, StoreOrders orders, out PagedFile? store,
        StoreMemory? memory = null)
    {
        if (!kind.Fits)
            throw new ArgumentException("the key descriptors exceed the meta page; the OPEN refuses the declaration first", nameof(kind));
        store = null;
        var io = new PageIo(medium, memory ?? StoreMemory.OfProcess);
        var made = new PagedFile(io, writable: true, coherent, orders);
        if (!io.TryReadMetas(out var before)) return StoreStatus.PermanentError;
        var segment = new LogSegment(MetaPage.MetaPages, StatementLog.FirstPages);
        var storeId = Guid.NewGuid();
        made._log.Create(segment, storeId);
        uint slot = before.Newest is null ? MetaPage.SlotA : before.OtherSlot;
        var none = PagePointer.None;
        var meta = new MetaPage(kind, storeId, before.Highest + 1, segment.End, 0, 1, none, none, none, none, none, none,
            made._log.StateFrom(segment, []), Enumerable.Repeat(none, kind.AlternateKeyCount).ToArray(),
            kind.Slots is null ? null : new SlotState(made._log.Position, made._log.Lead, []));
        long bytes = (long)segment.End * PageHeader.PageSize;
        if (before.WasNeverMade)
        {
            // What a power failure left of a store that was never synced goes: its pages would be nobody's, and its log would be read as this one's first segment.
            if (before.Length > 0 && !io.TrySetLength(0)) return StoreStatus.PermanentError;
            if (!io.TryAllocate(bytes) || !io.TryWriteRun(0, [meta.Encode(MetaPage.SlotA), new byte[PageHeader.PageSize]]))
            {
                io.TrySetLength(before.Length);
                return StoreStatus.PermanentError;
            }
        }
        else
        {
            // At no moment does the new meta count pages the file has not. The log's pages keep what the previous file had there: no record of it follows from the new store's number.
            if (!io.TryAllocate(bytes)) return StoreStatus.PermanentError;
            if (!io.TryWrite(slot, meta.Encode(slot)) || !io.TrySync())
            {
                // Whether the page arrived or not, the previous bytes go back.
                io.TryWrite(slot, before.Page(slot).ToArray());
                if (before.Length < bytes) io.TrySetLength(before.Length);
                io.TrySync();
                return StoreStatus.PermanentError;
            }
            // The meta of the previous store is below the new one's number; its pages go with the length.
            if (!io.TrySetLength(bytes)) return StoreStatus.PermanentError;
            // For the run units that share the file, which look at it at every statement. Refused, they look at the metas too, and the next OPEN writes it.
            made._log.WriteHeader();
        }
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
        TakeTrees(meta, null);
    }

    /// <summary>The trees and contents are what <paramref name="meta"/> says, and <paramref name="begun"/> is the one its page of a new content says.</summary>
    private void TakeTrees(MetaPage meta, ContentState? begun)
    {
        Meta = meta;
        (ReleaseMint, TransactionMint, ContentMint) = (meta.ReleaseMint, Math.Max(1, meta.TransactionMint), meta.ContentMint);
        if (_transactions is null) _transactions = new BTree(this, KeyOrders.Ordinal, meta.TransactionsRoot);
        else _transactions.Adopt(meta.TransactionsRoot);
        StoreContent Planted(StoreContent? now, ContentState state)
        {
            // A relative file that was read in the older format has its records in a tree, and in slots since another OPEN gave it the form of today.
            if (now?.Number != state.Number || now.Kind.Slots != state.Kind.Slots) return new StoreContent(this, state, OrdersOf(state));
            now.Adopt(state);
            return now;
        }
        Current = Planted(ContentIn(meta.Content), meta.Current);
        New = begun is null ? null : Planted(New, begun);
        PlantHoldings(meta.UndoRoot, meta.HoldingsRoot);
        _dirty = _slotEdits = _extentsTaken = 0;
        _spare.Clear();
        _takenAhead.Clear();
        if (meta.Slots is not { } slots) return;
        uint pages = meta.Kind.Slots?.PagesPerExtent ?? 0;
        _spare.AddRange(slots.SpareExtents.Select(first => new PageRun(first, pages)));
    }

    /// <summary>The trees of what transactions hold begin at these roots, in the order that the keys of the current content say.</summary>
    private void PlantHoldings(PagePointer undo, PagePointer holdings)
    {
        var order = (Current.Orders ?? Orders).Holdings;
        if (_undo is null || _holdings is null || !ReferenceEquals(order, _holdingsOrder))
            (_undo, _holdings, _holdingsOrder) = (new BTree(this, new UndoKeyOrder(order), undo), new BTree(this, order, holdings), order);
        else
        {
            _undo.Adopt(undo);
            _holdings.Adopt(holdings);
        }
    }

    /// <summary>What is in memory of the content with <paramref name="number"/>; null for nothing.</summary>
    private StoreContent? ContentIn(uint number) => Current?.Number == number ? Current : New?.Number == number ? New : null;

    /// <summary>The orders of the trees of <paramref name="state"/>; null when nobody in reach knows them: the program describes another file than this content is. Then it is there to be replaced, or to be
    /// dropped for one that the program describes.</summary>
    private StoreOrders? OrdersOf(ContentState state)
    {
        if (_ordersOfNew is { } own && own.Content == state.Number) return own.Orders;
        if (Orders.AreOf(state.Kind)) return Orders;
        // Record numbers have one order, whatever else the program says of the file.
        return state.Kind.Slots is not null && !Orders.AreUnknown ? StoreOrders.RecordNumbers : null;
    }

    /// <summary>A store that has the trees <paramref name="meta"/> names and no log: a file of a format that has none, read as it is.</summary>
    internal static PagedFile Over(PageIo io, StoreOrders orders, MetaPage meta)
    {
        var file = new PagedFile(io, writable: false, coherent: false, orders) { _pageCount = meta.PageCount };
        file.TakeTrees(meta, null);
        return file;
    }

    /// <summary>Whether no store was ever made in the file behind <paramref name="medium"/> (<see cref="MetaSlots.WasNeverMade"/>); false when the medium would not say.</summary>
    public static bool TryAskWhetherNeverMade(IPageMedium medium, out bool never)
    {
        never = false;
        if (!new PageIo(medium, StoreMemory.OfProcess).TryReadMetas(out var slots)) return false;
        never = slots.WasNeverMade;
        return true;
    }

    // ── OPEN and recovery ───────────────────────────────────────────────────────────────────────────────────────

    /// <summary>OPEN the store that is there. The caller holds the store mutex. Nothing is written but by a writable OPEN of a file of an older format, which gets the form
    /// of today (<see cref="FormatSix"/>), and the header of a segment a power failure took. <paramref name="messageStore"/> says which family the caller opens (the message control system's store, or a keyed file's), and
    /// a store of the other is '30', so a keyed file someone put at <c>mcs.store</c> is refused rather than misread.</summary>
    public static StoreStatus Open(IPageMedium medium, bool writable, bool coherent, StoreOrders orders, out PagedFile? store,
        StoreMemory? memory = null, bool messageStore = false)
    {
        store = null;
        var io = new PageIo(medium, memory ?? StoreMemory.OfProcess);
        if (!io.TryReadMetas(out var slots)) return StoreStatus.PermanentError;
        if (slots.Kind is not { } kind || kind.IsMessage != messageStore) return StoreStatus.PermanentError;
        if (slots.Newest is null)
        {
            if (orders.TransactionsAlone) return StoreStatus.PermanentError;   // version 6 knows no prepared transaction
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
        opened._changed = opened._applied || opened.IsInDoubt;   // it owes the checkpoint of what it found in the log
        if (status == StoreStatus.Ok && writable) status = opened.BecomeWriter();
        if (status == StoreStatus.Ok) store = opened;
        return status;
    }

    /// <summary>The store has a handle to write through from here on. A file of the older format, which a connector that only reads has open, gets the form of today, as at an OPEN of its own, and this store
    /// goes on in it.</summary>
    internal StoreStatus BecomeWriter()
    {
        if (_log.IsNowhere)
        {
            if (!Pages.TryReadMetas(out var slots)) return StoreStatus.PermanentError;
            var status = slots.Newest is null ? FormatSix.Convert(Pages, slots, Orders) : StoreStatus.Ok;
            if (status == StoreStatus.Ok) status = StartFromNewer(out _);
            if (status != StoreStatus.Ok) return status;
        }
        Writable = true;
        return _log.MendHeader() ? StoreStatus.Ok : StoreStatus.PermanentError;
    }

    /// <summary>Give back what uses the handle, before it goes: the views of the log, and a sync that is on its way.</summary>
    internal void ReleaseViews()
    {
        SyncOwed();
        _pending?.Answer.Wait();
        _log.ReleaseViews();
    }

    /// <summary>The last handle to write through is about to go: the records are where a reader finds them.</summary>
    internal void BecomeReader()
    {
        Writable = false;
        ReleaseViews();
    }

    /// <summary>Start from the newest meta of <paramref name="slots"/>, dropping whatever is in memory, and apply the records behind it.</summary>
    private StoreStatus Start(MetaSlots slots)
    {
        var meta = slots.Newest!;
        _nextSlot = slots.OtherSlot;
        StandOnMeta();
        _unknownFrom = meta.Log.Start.Next;
        _pending = null;
        if (_wroteAhead) Pages.DropCache();
        else Pages.ForgetSlots();
        _wroteAhead = false;
        _given.Clear();
        _givenRuns.Clear();
        _lists.Clear();
        _free = new PageSet();
        _wait = new PageSet();
        if (FreeList.Read(Pages, meta.FreeList, _free, _lists) != PageCheck.Whole || FreeList.Read(Pages, meta.PendingList, _wait, _lists) != PageCheck.Whole)
            return StoreStatus.PermanentError;
        _dropped.Clear();
        ContentState? begun = null;
        if (!meta.NewContent.IsNone)
        {
            begun = ContentPage.Read(Pages, meta.NewContent);
            if (begun is null) return StoreStatus.PermanentError;
            _lists.Add(meta.NewContent);
        }
        if (_dropped.Read(meta.Dropped, _lists) != PageCheck.Whole) return StoreStatus.PermanentError;
        TakeTrees(meta, begun);
        _pageCount = meta.PageCount;
        _applied = false;
        if (meta.Slots is not { } behind || Orders.TransactionsAlone) _log.Start(meta.Log.Segments, meta.Log.Held, meta.Log.Start, meta.Log.Lead);
        else if (!TakeSlots(meta.Log, behind)) return StoreStatus.PermanentError;
        var status = CatchUp(sharing: false);
        if (status != StoreStatus.Ok || !ReferenceEquals(Meta, meta)) return status;   // a checkpoint met on the way was started from
        // The lists say what is free of the pages the meta knew. The file may have more: none of them is anybody's but the log's, whose segments are known now.
        return SeeGrowth() ? StoreStatus.Ok : StoreStatus.PermanentError;
    }

    /// <summary>Take from the log what the slots may not have: the records from <paramref name="slots"/> on to the start of <paramref name="log"/>, whose trees and whose place on the medium the meta
    /// has proven. Only their edits of slots count. False when they are not all there.</summary>
    private bool TakeSlots(LogState log, SlotState slots)
    {
        // The segments behind that of the first record are found again by the records that lead to them.
        _log.Start(log.Segments, slots.From.Segment + 1, slots.From, slots.Lead);
        while (_log.Position.Next < log.Start.Next)
        {
            if (!_log.TryNext(out var kind, out var payload, out _)) return false;
            if (kind != LogKind.Statement) continue;
            var edits = new StatementEdits.Reader(payload);
            while (edits.Next())
            {
                if (edits.Change != ContentChange.None || edits.Tree != TreeId.Slots || ContentOf(edits.Content) is not { } content) continue;
                if (content.Slots is { } of) of.Apply(_log.Position.Next - 1, edits.Key, edits.IsDelete, edits.Value);
                else if (!content.PassOver()) return false;
            }
            if (edits.IsUnknown) return false;
        }
        if (_log.Position != log.Start || _log.Held != log.Held) return false;
        _log.CountFromHere();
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
                    Pages.Recycle();
                    if (!Apply(payload, _log.Position.Next - 1))
                    {
                        // Who slept while others made checkpoints meets records of a time before them, and the pages those records are for have been used again. The newest meta knows better.
                        bool startedNewer = false;
                        var answer = sharing ? StartFromNewer(out startedNewer) : StoreStatus.Ok;
                        if (answer == StoreStatus.Ok && !startedNewer) Lose();
                        return startedNewer ? answer : StoreStatus.PermanentError;
                    }
                    _applied = true;
                    break;
                case LogKind.Syncing:
                    if (_syncUnanswered) _pending?.LossMet = true;
                    (_announced, _syncUnanswered) = (LogHere(), true);
                    break;
                case LogKind.Synced:
                    (_proven, _syncUnanswered) = (_announced, false);
                    break;
                case LogKind.CheckpointSyncing:
                    (_checkpointUnanswered, _unknownFrom) = (true, _log.Position.Next);
                    // What is spare here can be free for the run unit whose checkpoint it is, and have a page of it.
                    _free.Add(_spare);
                    _spare.Clear();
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
    /// (<see cref="IsStatementInDoubt"/>). The caller decided on the trees as they stand that the edits are right, and holds the store mutex.
    /// <para>The edits get what the statement makes of a relative file's extents here (<see cref="RecordSlots.Finish"/>).</para>
    /// <para>While a transaction is open a statement leaves as much room as it takes, so that the transaction can be ended where the file cannot get longer; one that ends it (<paramref name="ends"/>) has
    /// that room.</para></summary>
    public StoreStatus Execute(StatementEdits edits, out bool done, bool ends = false)
    {
        done = false;
        if (!Writable) throw new InvalidOperationException("an INPUT store changes nothing");
        if (IsLost) return StoreStatus.PermanentError;
        Pages.Recycle();
        _promised = 0;
        if (edits.Count == 0)
        {
            done = true;
            return StoreStatus.Ok;
        }
        if (TakeAnswer() != StoreStatus.Ok) return StoreStatus.PermanentError;
        LacksRoom = false;
        bool isReady = MakeReady(edits, leaves: !ends && (edits.DrawnTransaction != 0 || !Tree(TreeId.Transactions).IsEmpty));
        ForgetSlots();
        if (!isReady) return IsLost ? StoreStatus.PermanentError : Pages.LastRefusal;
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
        if (!Apply(edits.Payload, _log.Position.Next - 1))
        {
            Lose();
            return StoreStatus.PermanentError;
        }
        return KeepUp();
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
            while (edits.Next())
            {
                if (edits.Change != ContentChange.None || edits.Tree == TreeId.Slots) continue;
                var tree = TreeOfTransactions(edits.Tree) ?? ContentOf(edits.Content)?.Tree(edits.Tree) ?? throw new InvalidOperationException("the store has no such content");
                pages += tree.Prepare(edits.Key, edits.IsDelete ? 0 : edits.Value.Length);
            }
            return true;
        }
        catch (TornPage) { return Pages.Refuse(StoreStatus.PermanentError); }
    }

    /// <summary>Whether the last statement was refused before it was begun, because there was no room for it: one that changes less can have its room.</summary>
    public bool LacksRoom { get; private set; }

    /// <summary>Begin a statement anew: no edit of a slot, and no extent that is promised to it.</summary>
    internal void ForgetSlots()
    {
        _promised = 0;
        Current.Slots?.Forget();
        New?.Slots?.Forget();
    }

    /// <summary>Make the statement complete and sure of its room: the extents of its records, its place in the log, and the pages it can add to the next checkpoint. Where the log has no segment to go on in,
    /// or the file cannot get longer, a checkpoint or two give back what the log and the trees gave up. After each the statement gets its extents again, for a checkpoint makes the spare ones free.</summary>
    private bool MakeReady(StatementEdits edits, bool leaves)
    {
        var built = edits.Here;
        var (current, begun) = (Current, New);
        for (int checkpoints = 0; ; checkpoints++)
        {
            edits.ReturnTo(built);
            _promised = 0;
            var log = LogRoom.Refused;
            int more = 0;
            if (Current.Slots?.Finish(edits) != false && New?.Slots?.Finish(edits) != false)
            {
                edits.SetHead(ReleaseMint + (ulong)edits.Ordinals, Math.Max(TransactionMint, edits.DrawnTransaction + 1), Current.Number);
                if (!Foresee(edits.Payload, out int pages)) return false;
                log = _log.Reserve(edits.Payload.Length, takesFree: checkpoints > 0 || !CanGetBack(1));
                // Beside the pages of the trees, those the log can need to go on for the statement and for two checkpoints.
                more = pages + edits.Payload.Length / PageHeader.PageSize + 4;
                if (leaves) more *= 2;
                if (log == LogRoom.Ready && HaveRoom(more)) return true;
            }
            if (_log.IsInDoubt) Lose();
            if (IsLost) return false;
            LacksRoom = true;
            // A statement that leaves room wants to find more than it needs: else the next one would make checkpoints again, and each one after it.
            if (checkpoints == 2 || log != LogRoom.NeedsCheckpoint && !CanGetBack(leaves ? more + more / 2 : more)) return log == LogRoom.NeedsCheckpoint && Pages.Refuse(StoreStatus.PermanentError);
            var refusal = Pages.LastRefusal;
            if (MakeCheckpoint(keepsSpares: log == LogRoom.NeedsCheckpoint) != StoreStatus.Ok) return log != LogRoom.NeedsCheckpoint && Pages.Refuse(refusal);
            // The edits are of the contents they were decided on.
            if (!ReferenceEquals(current, Current) || !ReferenceEquals(begun, New)) return Pages.Refuse(StoreStatus.PermanentError);
        }
    }

    /// <summary>Whether two checkpoints make pages free, and enough of them for <paramref name="more"/>: those the trees gave up since the meta on the medium, and the spare extents.</summary>
    private bool CanGetBack(int more)
    {
        if (_dropped.Pages > 0) return true;
        long back = _wait.Count + _given.Count + (_pending?.Given.Count ?? 0);
        foreach (var run in _givenRuns.Concat(_spare)) back += run.Pages;
        return back > 0 && _free.Count + back >= PagesOfCheckpoint + more;
    }

    /// <inheritdoc/>
    long ILogPages.LogCap => LogCap;

    /// <inheritdoc/>
    uint? ILogPages.TakeFree(uint pages)
    {
        if (_checkpointUnanswered) return null;   // as for an extent: another run unit's checkpoint can have pages there
        var first = new List<uint>();
        _free.TakePieces(1, pages, first);
        return first.Count == 0 ? null : first[0];
    }

    /// <inheritdoc/>
    void ILogPages.GiveBack(LogSegment segment) => _free.Add([new PageRun(segment.First, segment.Pages)]);

    /// <inheritdoc/>
    void ILogPages.Entered(LogSegment segment)
    {
        _free.Remove([new PageRun(segment.First, segment.Pages)]);
    }

    /// <summary>Make sure that a checkpoint made now, with <paramref name="more"/> pages more than there are to write, finds a free page for each: the file grows when it does not
    /// (rule 5), and by more than is missing when statements are to follow (<paramref name="ahead"/>). False when the medium refused, or the format has no more pages.</summary>
    private bool HaveRoom(int more, bool ahead = true)
    {
        long needed = PagesOfCheckpoint + more;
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

    /// <summary>The pages that a checkpoint made now writes: the changed nodes, and beside them the lists and the page of a new content.</summary>
    private long PagesOfCheckpoint =>
        (long)_dirty + _dropped.Pages + 2 + FreeList.PagesFor(_given.Count + _givenRuns.Count + _lists.Count + 1) + FreeList.PagesFor(_free.Runs + _wait.Runs + StatementLog.MaxSegments);

    /// <summary>Count the pages behind the last one known as free, but for the log's: another run unit made the file longer, or this one. False when the medium will not say how
    /// long the file is.</summary>
    private bool SeeGrowth()
    {
        if (!Pages.TryLength(out long length)) return Pages.Refuse(StoreStatus.PermanentError);
        ulong pages = (ulong)(length / PageHeader.PageSize);
        if (pages <= _pageCount) return true;
        _free.AddBetween(_pageCount, pages, _log.Segments.Select(static s => new PageRun(s.First, s.Pages)).Concat(_takenAhead));
        _takenAhead.Clear();
        _pageCount = pages;
        return true;
    }

    /// <summary>Make sure the record of a sync fits the log. A log with no segment to go on in gets some back from two checkpoints.</summary>
    private bool HaveLogOfSync()
    {
        for (int checkpoints = 0; ; checkpoints++)
        {
            var room = _log.Reserve(0, takesFree: true);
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
    /// has, and the number of its record. False when a page the edits need cannot be read, or a record is of a form this build does not know: what is in memory is of no use then.</summary>
    private bool Apply(ReadOnlySpan<byte> payload, ulong sequence)
    {
        var edits = new StatementEdits.Reader(payload);
        try
        {
            while (edits.Next())
            {
                if (edits.Change != ContentChange.None)
                {
                    if (!ChangeContent(edits.Change, edits.Content, edits.Value)) return false;
                    continue;
                }
                if (Orders.TransactionsAlone && edits.Tree != TreeId.Transactions) continue;
                var tree = TreeOfTransactions(edits.Tree);
                var value = edits.Value;
                // What transactions hold is in the order of the current content's keys.
                if (tree is not null && edits.Tree != TreeId.Transactions && Current.Orders is null && Current.PassOver()) continue;
                if (tree is null)
                {
                    if (ContentOf(edits.Content) is not { } content) return false;
                    if (edits.Tree == TreeId.Slots && content.Slots is { } slots)
                    {
                        slots.Apply(sequence, edits.Key, edits.IsDelete, edits.Value);
                        _slotEdits++;
                        continue;
                    }
                    tree = content.Find(edits.Tree);
                    if (tree is null)
                    {
                        if (!content.PassOver()) return false;
                        continue;
                    }
                    if (edits.Tree == TreeId.Prime && content.Slots is { } extents) value = extents.TakeExtentEdit(edits, sequence);
                }
                if (edits.IsBit) tree.ChangeBit(edits.Key, edits.Bit.Number, edits.Bit.Set);
                else tree.Apply(edits.IsDelete, edits.Key, value);
            }
        }
        catch (TornPage) { return false; }
        if (edits.IsUnknown) return false;
        (ReleaseMint, TransactionMint) = (edits.ReleaseMint, Math.Max(1, edits.TransactionMint));
        return true;
    }

    /// <summary>Begin, take or drop <paramref name="content"/>: no page is read for it, however many records there are. False for a change that cannot follow what the store has.</summary>
    private bool ChangeContent(ContentChange change, uint content, ReadOnlySpan<byte> value)
    {
        if (change == ContentChange.Begin)
        {
            if (New is not null || ContentPage.Decode(value) is not { } begun || begun.Number != content) return false;
            New = new StoreContent(this, begun, OrdersOf(begun));
            ContentMint = Math.Max(ContentMint, content + 1);
            return true;
        }
        if (New is not { } made || made.Number != content) return false;
        var gone = change == ContentChange.Take ? Current : made;
        gone.LeaveTo(_dropped);
        if (change == ContentChange.Take)
        {
            Current = made;
            made.BecomeCurrent(_dropped);
            if (gone.Kind.Conflicts(made.Kind))
            {
                // Nobody else has the file open (§2023:14.9.27.4 GR10), so what transactions hold is of the content that is gone, under keys whose order went with it.
                Orders = _ordersOfNew?.Orders ?? Orders;
                _dropped.Take(_transactions!, 0);
                _dropped.Take(_undo!, 0);
                _dropped.Take(_holdings!, 0);
                PlantHoldings(PagePointer.None, PagePointer.None);
            }
        }
        (New, _ordersOfNew) = (null, null);
        return true;
    }

    /// <summary>The content that the statement <paramref name="edits"/> begins: empty, of <paramref name="kind"/>, its trees in <paramref name="orders"/>. It is <see cref="New"/> when the statement is done, and
    /// there is none before.</summary>
    public ContentState Begin(StatementEdits edits, StoreKind kind, StoreOrders orders, bool isOnlyOne)
    {
        var begun = ContentState.Empty(ContentMint, kind) with { IsOnlyOne = isOnlyOne };
        _ordersOfNew = kind.Conflicts(Current.Kind) ? (begun.Number, orders) : null;
        edits.Begin(begun);
        return begun;
    }

    private bool Lose()
    {
        IsLost = true;
        if (Coherent)
        {
            // The others need the turn, and nothing of the checkpoint may be written after it is given back.
            (_owed, _pending) = (null, null);
            Turn?.GiveBack();
        }
        if (_pending is not { Answer.IsCompleted: false }) _log.ReleaseViews();   // else the CLOSE does: the thread that waits for the host can be flushing them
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

    // ── Extents ──────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The first pages of as many extents of <paramref name="pages"/> pages as <paramref name="first"/> has room for: spare ones, then new ones at the end of the file. They are the statement's when
    /// its record says so (<see cref="ExtentTaken"/>), and spare until then. Inside the store mutex; false when the medium refused.</summary>
    internal bool TryTakeExtents(uint pages, Span<uint> first)
    {
        // What is free is nobody's: another run unit writes the pages of its checkpoint and its record of the sync inside one hold of the mutex, so whoever comes later has met the record.
        int needed = _promised + first.Length, met = 0;
        if (Spare(pages) < needed && !_checkpointUnanswered) TakeFreeExtents(needed - Spare(pages), pages);
        if (Spare(pages) < needed && !MakeExtents(needed - Spare(pages), pages)) return false;
        foreach (var run in _spare)
            if (run.Pages == pages && met++ >= _promised && met <= needed) first[met - 1 - _promised] = run.First;
        _promised = needed;
        return true;
    }

    /// <summary>How many spare extents have <paramref name="pages"/> pages. The two contents of a store can have extents of different sizes.</summary>
    private int Spare(uint pages)
    {
        int spare = 0;
        foreach (var run in _spare)
            if (run.Pages == pages) spare++;
        return spare;
    }

    private void TakeFreeExtents(int extents, uint pages)
    {
        if (extents <= 0) return;
        var first = new List<uint>();
        _free.TakePieces(extents, pages, first);
        foreach (uint page in first) _spare.Add(new PageRun(page, pages));
    }

    /// <summary>How many spare extents the statement that is being built has: it can change two contents, which have extents of one size then.</summary>
    private int _promised;

    private bool MakeExtents(int extents, uint pages)
    {
        if (extents <= 0) return true;
        if (!SeeGrowth()) return false;
        ulong end = _pageCount + (ulong)extents * pages;
        if (end > FormatPages) return Pages.Refuse(StoreStatus.Boundary);
        if (!Pages.TryAllocate((long)end * PageHeader.PageSize)) return false;
        // The medium is asked, not believed.
        if (!Pages.TryLength(out long length) || length < (long)end * PageHeader.PageSize) return Pages.Refuse(StoreStatus.PermanentError);
        for (; _pageCount < end; _pageCount += pages) _spare.Add(new PageRun((uint)_pageCount, pages));
        return true;
    }

    /// <summary>A record of the log takes the extent <paramref name="run"/>, whoever wrote it: it is not spare any more, and not free.</summary>
    internal void ExtentTaken(PageRun run)
    {
        _extentsTaken++;
        if (_spare.Remove(run)) return;
        // After a death the pages this store knows can end before the extent or within it: the rest of it is found with the growth. It can be free all the same, when the log made it an extent before.
        _free.Remove([run]);
        if (run.End > _pageCount) _takenAhead.Add(run);
    }

    /// <summary>The table of the extents does not lead to <paramref name="run"/> any more, which the log's record <paramref name="birth"/> made an extent. A meta on the medium may, or the checkpoint on its
    /// way. When none does, nobody has written there, and the next record that needs an extent gets this one: a program that fills and empties a file again and again stays in one place.</summary>
    internal void GiveUp(PageRun run, ulong birth)
    {
        if (birth < _unknownFrom)
        {
            _givenRuns.Add(run);
            return;
        }
        _spare.Insert(0, run);
        _extentsTaken--;
    }

    // ── Durability ──────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Make every statement answered so far, and everything it rests on, durable: one wait. After a refusal the store is lost.</summary>
    public StoreStatus Sync()
    {
        if (IsLost) return StoreStatus.PermanentError;
        var status = FinishCheckpoint();
        if (status != StoreStatus.Ok) return status;
        if (!HaveLogOfSync() || !Announce(LogKind.Syncing)) return StoreStatus.PermanentError;
        var announced = LogHere();
        if (!Wait()) return AfterRefusedSync();
        (_proven, _syncUnanswered) = (announced, false);
        // Refused, the next run unit writes once more what is there already.
        if (!_log.Append(LogKind.Synced, []) && _log.IsInDoubt) Lose();
        return StoreStatus.Ok;
    }

    /// <summary>One wait for the medium: everything written and stored so far, by whoever has the file open, and the name of a file that was created. In doubt what this
    /// store stands on is written again first, the meta and the log behind it: the host may have dropped it when it refused a sync, and says that it is written.</summary>
    private bool Wait()
    {
        uint slot = MetaPage.SlotA + MetaPage.SlotB - _nextSlot;
        if (IsInDoubt && !(Pages.TryWrite(slot, Meta.Encode(slot)) && _log.WriteAgain(_proven ?? Meta.Log))) return false;
        if (!_log.Sync() || _nameOwed && !Pages.TrySyncName()) return false;
        _nameOwed = false;
        return true;
    }

    /// <summary>Whether the host may have lost what this store stands on: a sync of another run unit has no good answer in the log.</summary>
    private bool IsInDoubt => _syncUnanswered || _checkpointUnanswered;

    /// <summary>The log from the position on.</summary>
    private LogState LogHere() => _log.StateFrom(_log.Segments[_log.Position.Segment], []);

    /// <summary>The store stands on another meta, whose sync was answered well: what was met of syncs before it says nothing any more.</summary>
    private void StandOnMeta() => (_syncUnanswered, _checkpointUnanswered, _announced, _proven) = (false, false, null, null);

    /// <summary>Say in the log that a sync begins, before it does; false when the host refused the record.</summary>
    private bool Announce(LogKind kind)
    {
        if (_log.Append(kind, [])) return true;
        if (_log.IsInDoubt) Lose();
        return false;
    }

    private StoreStatus AfterRefusedSync()
    {
        // Who opens the file next finds the record of the sync with no answer behind it.
        Lose();
        return StoreStatus.PermanentError;
    }

    /// <inheritdoc cref="ILogPages.LogCap"/>
    internal long LogCap => Math.Clamp((long)_pageCount * PageHeader.PageSize / 4, LeastLogBytes, Current.Slots is null && New?.Slots is null ? MostLogBytes : DueSlotLogBytes);

    /// <summary>Whether what is in memory is all of the store: the orders of all its trees are known, or those that are not had no statement.</summary>
    private bool KnowsAll => !Orders.TransactionsAlone && !Current.IsBehind && New is not { IsBehind: true };

    private bool IsCheckpointDue => KnowsAll && (_dirty > Pages.ChangedForCheckpoint || _log.BytesSinceStart - (_pending?.LogBytes ?? 0) > LogCap
        || _slotEdits > DueSlots);

    /// <summary>What is in memory or in the log is so much that a statement waits for a checkpoint that is on its way.</summary>
    private bool IsFull => _dirty > Pages.ChangedForWaiting || _log.BytesSinceStart > MostLogCaps * LogCap || _slotEdits > MostLogCaps * DueSlots;

    /// <summary>A CLOSE of the file: what this run unit changed since the last checkpoint is made durable by one, with one wait. A file it did not change is left as it is.
    /// The views of the log are given back, whatever the answer: one of them keeps the file open. The log makes another at its next record.</summary>
    public StoreStatus Close()
    {
        if (!_changed && _pending is null)
        {
            // It promises nothing, so it asks for nothing: what other run units wrote is theirs to make durable.
            ReleaseViews();
            return StoreStatus.Ok;
        }
        var status = IsLost ? StoreStatus.PermanentError : Enter();
        if (status == StoreStatus.Ok) status = FinishCheckpoint();
        if (status == StoreStatus.Ok && _changed) status = MakeCheckpoint();
        ReleaseViews();
        return status;
    }

    /// <summary>A checkpoint whose pages are with the host: <paramref name="Meta"/> is written when the host has them for good (<paramref name="Answer"/>). Until then the meta before it and the log from
    /// that one's start are the truth, so the pages and segments they need are nobody's: <paramref name="Given"/>, which only the meta before needs from then on, <paramref name="Dropped"/>,
    /// and those that wait. <paramref name="LogBytes"/>: how much log it saves a recovery.</summary>
    private sealed record PendingCheckpoint(MetaPage Meta, PageSet Given, List<LogSegment> Dropped, long LogBytes, IReadOnlyList<SlotWrites> Slots, Task<bool> Answer)
    {
        /// <summary>Other run units change the store between the beginning and the end.</summary>
        public bool OthersGoOn { get; init; }

        /// <summary>Meanwhile another run unit's sync was refused: it can have taken pages of the checkpoint, which this one's sync then says are written.</summary>
        public bool LossMet { get; set; }

        /// <summary>Its pages.</summary>
        public required CheckpointPages Pages { get; init; }
    }

    /// <summary>The checkpoint on its way; there is one at most.</summary>
    private PendingCheckpoint? _pending;

    /// <summary>Pages of a checkpoint were written that has no meta yet. When it never gets one, another run unit's checkpoint has the same number and may take the same pages, so nothing of this one may
    /// stay in the cache.</summary>
    private bool _wroteAhead;

    /// <summary>The sync the checkpoint on its way waits for, when it is this run unit that has to wait, outside the store mutex (<see cref="SyncOwed"/>), and where its answer goes.</summary>
    private (Func<bool> Sync, TaskCompletionSource<bool> Answer)? _owed;

    /// <summary>The turn to make a checkpoint of a store others change too; null when they all make theirs inside the store mutex from beginning to end.</summary>
    internal CheckpointTurn? Turn { get; set; }

    /// <summary>Whether a checkpoint was begun that the statement has to wait for, when it has left the store mutex.</summary>
    internal bool OwesSync => _owed is not null;

    /// <summary>Wait for the medium on behalf of the checkpoint on its way, outside the store mutex or in it. What it answers comes to light in <see cref="FinishCheckpoint"/>.</summary>
    internal void SyncOwed()
    {
        if (_owed is not { } owed) return;
        _owed = null;
        bool written = false;
        try { written = owed.Sync(); }
        finally { owed.Answer.SetResult(written); }
    }

    /// <summary>Finish the checkpoint this run unit waited for outside the store mutex, inside it again. One that cannot be finished is given up with the store: the trees stand on its pages, which are
    /// free for everybody else.</summary>
    internal StoreStatus EndOwedCheckpoint()
    {
        var status = Enter();
        if (status == StoreStatus.Ok) return FinishCheckpoint();
        Lose();
        return status;
    }

    /// <summary>Whether the log has hardly a segment left and another run unit makes the checkpoint that frees some.</summary>
    internal bool NeedsCheckpointOfAnother => Coherent && _log.IsNearlyFull && _pending is null && Turn is { IsAnothers: true };

    /// <summary>Whether a checkpoint waits for the host.</summary>
    internal bool IsCheckpointPending => _pending is not null;

    /// <summary>Make a checkpoint and wait for it. Without <paramref name="keepsSpares"/>, because the file cannot get longer, the spare extents become free pages.</summary>
    internal StoreStatus MakeCheckpoint(bool keepsSpares = true)
    {
        var status = FinishCheckpoint();
        if (status == StoreStatus.Ok) status = BeginCheckpoint(wait: true, keepsSpares);
        return status == StoreStatus.Ok ? FinishCheckpoint() : status;
    }

    /// <summary>What a statement does for the checkpoints before it changes anything: one that has its answer is finished, and a refusal is this statement's.</summary>
    private StoreStatus TakeAnswer() => _pending is { Answer.IsCompleted: true } ? FinishCheckpoint() : StoreStatus.Ok;

    /// <summary>What a statement does for the checkpoints when it is done: it begins the one that is due, and waits only when one before it is still on its way and there is no more room for changes.</summary>
    private StoreStatus KeepUp()
    {
        if (!IsCheckpointDue || _pending is { Answer.IsCompleted: false } && !IsFull) return StoreStatus.Ok;
        var status = FinishCheckpoint();
        if (status == StoreStatus.Ok) status = BeginCheckpoint(wait: false);
        return status == StoreStatus.Ok ? TakeAnswer() : status;
    }

    /// <summary>Begin a checkpoint: the changed nodes to free pages, the lists, and a sync on its way. The trees are on the new pages from here on. What the last checkpoint gave up, and the segments of
    /// the log before its start, are given back in the new meta: only the meta it is written over needed them. When the host refuses a page the nodes stay changed and the pages free, and the
    /// next statement tries again; what the log has stays.
    /// <para>The new meta is written behind the sync and is not durable before the next one. A CLOSE promises all the same (<paramref name="wait"/>), for its sync has the log as well: without the new meta
    /// a recovery takes the one before and that log. A checkpoint between statements promises nothing, so its sync is for the pages alone and the log's views are flushed by whoever promises
    /// next: a CLOSE makes a checkpoint of its own. One that has more to do than to wait waits here.</para>
    /// <para>In a store others change too, one run unit makes a checkpoint at a time (<see cref="Turn"/>), and waits for it itself, outside the mutex: were it left for the next statement, a program that waits for
    /// its user would keep everybody from making one. While another's is on its way a CLOSE keeps its promise by a sync of the log.</para></summary>
    private StoreStatus BeginCheckpoint(bool wait, bool keepsSpares = true)
    {
        if (IsLost) return StoreStatus.PermanentError;
        // What nobody here can write into the trees stays in the log, which the sync makes as durable.
        if (!KnowsAll) return wait ? Sync() : StoreStatus.Ok;
        bool turn = Coherent && Turn is not null;
        if (turn)
            switch (Turn!.Take())
            {
                case RegionLockResult.Held: return wait ? Sync() : StoreStatus.Ok;
                case RegionLockResult.Unavailable: turn = false; break;
            }
        // The others can use a spare segment or a spare extent that this checkpoint would give up.
        wait |= Coherent && (!turn || _log.IsNearlyFull || _spare.Count > SlotState.MostSpare);
        var status = WriteCheckpoint(wait, keepsSpares);
        if (_pending is null) Turn?.GiveBack();
        return status;
    }

    private StoreStatus WriteCheckpoint(bool wait, bool keepsSpares)
    {
        if (IsLost || !Pages.TryReadMetas(out var slots)) return StoreStatus.PermanentError;
        if (slots.Newest is { } newer && newer.Generation > Meta.Generation)
        {
            // A run unit died between its meta and its record of it, or a meta that was refused arrived: the pages this store has for free may be in it.
            var started = Start(slots);
            if (started != StoreStatus.Ok) return started;
        }
        // A statement found the room before it was done; what a recovery applied did not.
        // The log's record of the sync has its place before that: a segment made for it later would be behind the back of the free list.
        wait |= IsInDoubt || _nameOwed;
        if (_log.Reserve(0, takesFree: true) != LogRoom.Ready) return StoreStatus.PermanentError;
        if (!wait) _log.MakeNextReady();
        if (!SeeGrowth()) return StoreStatus.PermanentError;
        // Windows holds up whoever makes the file longer while it writes the file to its disk. So there is room now for every node the statements can change before one waits for the sync, for the lists of
        // the pages they free and for the statement that passes the limit; in a small file for half as many as it has pages. They can do without: it is no error when there is no room for that.
        int changes = Pages.ChangedForWaiting;
        if (!wait) _ = HaveRoom((int)Math.Min(_pageCount / 2, (ulong)(changes + changes / 32 + 32)), ahead: false);
        // The meta names spare extents of one size, those of the content the statements go on in.
        uint extentPages = Current.Kind.Slots?.PagesPerExtent ?? 0;
        if (extentPages > 0)
        {
            // The extents that were emptied come back here, as every page does that no meta needs any more, so records that move through the numbers do not make the file longer.
            int spares = keepsSpares ? Math.Clamp(_extentsTaken, LeastSpare, SlotState.MostSpare) : 0;
            TakeFreeExtents((int)Math.Min(spares - Spare(extentPages), (_free.Count - PagesOfCheckpoint) / extentPages), extentPages);
            if (!wait) _ = MakeExtents(spares - Spare(extentPages), extentPages);
        }
        if (!HaveRoom(0, ahead: false))
        {
            // The spare extents are pages as well. Where others go on meanwhile they can take one of them.
            if (!wait || _spare.Count == 0) return StoreStatus.PermanentError;
            _free.Add(_spare);
            _spare.Clear();
            if (!HaveRoom(0, ahead: false)) return StoreStatus.PermanentError;
        }
        // As much of the dropped trees as the lists have free pages for: a full medium does not keep a checkpoint from being made.
        _dropped.Work(MostDroppedReads, (_free.Count - FreeList.PagesFor(_given.Count + _givenRuns.Count) - _dirty - 64L) * FreeList.RunsPerPage / 2);
        if (!HaveRoom(0, ahead: false)) return StoreStatus.PermanentError;
        // The slots of the records the meta has proven, at their places of now. Those of the records behind it wait for the next checkpoint.
        var changed = new List<SlotWrites>();
        try
        {
            foreach (var of in Slots) changed.Add(of.Begin(Meta.Log.Start.Next));
        }
        catch (TornPage) { return StoreStatus.PermanentError; }
        var kept = _spare.Where(run => run.Pages == extentPages).Take(keepsSpares ? SlotState.MostSpare : 0).ToList();
        _free.Add(_spare.Except(kept));
        _spare.Clear();
        _spare.AddRange(kept);
        var given = _spareWait;
        given.Clear();
        given.Add(_given);
        given.Add(_givenRuns);
        given.Add(_lists.ConvertAll(static page => page.Page));
        _checkpointPages.Clear();   // of one that was given up
        var checkpoint = new Checkpoint(Math.Max(slots.Highest, Math.Max(Meta.Generation, _highestMet)) + 1, _free.CopyTo(_spareFree), _checkpointPages);
        var meta = Meta.With(Current.Stage(checkpoint)) with
        {
            Generation = checkpoint.Generation,
            ReleaseMint = ReleaseMint,
            TransactionMint = TransactionMint,
            PageCount = _pageCount,
            ContentMint = ContentMint,
            TransactionsRoot = Tree(TreeId.Transactions).Stage(checkpoint),
            UndoRoot = Tree(TreeId.Undo).Stage(checkpoint),
            HoldingsRoot = Tree(TreeId.Holdings).Stage(checkpoint),
        };

        var dropped = new List<LogSegment>();
        var log = _log.StateFrom(Meta.OldestSegment, dropped);
        // Once this checkpoint's sync is answered the slots have what its meta before it had proven.
        var from = Meta.Log.Start with { Segment = Meta.Log.Start.Segment - (Meta.Slots?.From ?? Meta.Log.Start).Segment };
        meta = meta with { Slots = changed.Count == 0 ? null : new SlotState(from, Meta.Log.Lead, [.. _spare.Select(static run => run.First)]) };
        var lists = new List<PagePointer>();
        meta = meta with { NewContent = New is { } begun ? ContentPage.Write(checkpoint, begun.Stage(checkpoint)) : PagePointer.None, Dropped = _dropped.Write(checkpoint, lists) };
        if (!meta.NewContent.IsNone) lists.Add(meta.NewContent);
        var pending = FreeList.Write(checkpoint, FreeList.PagesFor(given.Runs), () => given, lists);
        PageSet free = checkpoint.Free;
        var freeList = FreeList.Write(checkpoint, FreeList.PagesFor(checkpoint.Free.Runs + _wait.Runs + dropped.Count), () =>
        {
            free = checkpoint.Free.CopyTo(_freeListed);
            free.Add(_wait.Ascending);
            free.Add(dropped.Select(static segment => new PageRun(segment.First, segment.Pages)));
            return free;
        }, lists);
        meta = meta with { FreeList = freeList, PendingList = pending, Log = log };

        _wroteAhead = true;
        // Where there are others the pages are written before the record, in the same hold of the mutex: whoever meets the record takes none of the free pages. A store that is alone knows
        // which ones they are, and they are written beside the statements, by the thread that waits for the medium.
        bool beside = !wait && !Coherent;
        checkpoint.Pages.Close();
        if (!beside && !Pages.TryWrite(checkpoint.Pages) || !Announce(LogKind.CheckpointSyncing)) return StoreStatus.PermanentError;
        meta = meta with { Log = log with { Start = _log.StateFrom(log.Segments[0], []).Start } };   // behind the record: what follows it is not in these pages
        _unknownFrom = meta.Log.Start.Next;
        checkpoint.Settle(Pages);
        (_free, _spareFree) = (checkpoint.Free, _free);
        _given.Clear();
        _givenRuns.Clear();
        _lists.Clear();
        _lists.AddRange(lists);
        _log.LetGo(dropped);
        _proven = null;   // it counts the segments as they were
        (_dirty, _changed) = (0, !wait);
        _slotEdits = _extentsTaken = 0;
        if (!wait && Coherent)
        {
            var answer = new TaskCompletionSource<bool>();
            _owed = (() => Pages.TryWrite(changed) && _log.Sync(), answer);
            _pending = new PendingCheckpoint(meta, given, dropped, _log.BytesSinceStart, changed, answer.Task) { OthersGoOn = true, Pages = checkpoint.Pages };
            return StoreStatus.Ok;
        }
        _pending = new PendingCheckpoint(meta, given, dropped, _log.BytesSinceStart, changed,
            wait ? Task.FromResult(Pages.TryWrite(changed) && Wait()) : Pages.BeginSync(checkpoint.Pages, changed, _log.Views)) { Pages = checkpoint.Pages };
        return StoreStatus.Ok;
    }

    /// <summary>Finish the checkpoint that is on its way, waiting for the host when it has not answered: the meta into the slot of the older one. After a refused sync there is no meta: the one before
    /// and its log stay the truth, and the store is given up, for the trees are on pages the host may have lost.</summary>
    internal StoreStatus FinishCheckpoint()
    {
        if (_pending is null) return StoreStatus.Ok;
        SyncOwed();
        var status = EndCheckpoint(_pending);
        if (_pending is null) Turn?.GiveBack();
        return status;
    }

    private StoreStatus EndCheckpoint(PendingCheckpoint pending)
    {
        _pending = null;
        bool isWritten = pending.Answer.GetAwaiter().GetResult();
        // A page was refused, so there was no sync: nothing the medium had is in doubt, and the pages are all here. Once more, and the statement waits.
        if (!isWritten && Pages.ArePagesOnTheirWay) isWritten = Pages.TryWriteAgain(pending.Pages, pending.Slots, _log.Views);
        if (!isWritten)
        {
            _changed = true;
            if (!Pages.ArePagesOnTheirWay) return AfterRefusedSync();
            _pending = pending;   // the next statement tries again
            return StoreStatus.PermanentError;
        }
        if (pending.OthersGoOn && (pending.LossMet || _syncUnanswered))
        {
            // Nothing that was promised is gone, it is in the log: the next checkpoint writes all of it again.
            var status = Pages.TryReadMetas(out var slots) && slots.Newest is not null ? Start(slots) : StoreStatus.PermanentError;
            _changed = true;
            if (status != StoreStatus.Ok) Lose();
            return status;
        }
        if (!Pages.TryWrite(_nextSlot, pending.Meta.Encode(_nextSlot)))
        {
            // Others would wait for this run unit's turn to end, and its next statement may never come. Should the meta have arrived they go on from it.
            if (Coherent) return AfterRefusedSync();
            // The next statement writes the same bytes again. It can have arrived, and other bytes could tear it.
            (_pending, _changed) = (pending, true);
            return StoreStatus.PermanentError;
        }
        Pages.ForgetPagesOnTheirWay();
        pending.Pages.Clear();
        Meta = pending.Meta;
        _wroteAhead = false;
        StandOnMeta();
        if (Meta.Slots is { } proven)
        {
            foreach (var of in pending.Slots) Pages.Settle(of);
            foreach (var of in Slots) of.Settle(proven.From.Next);
        }
        _nextSlot = MetaPage.SlotA + MetaPage.SlotB - _nextSlot;
        _free.Add(_wait.Ascending);
        _free.Add(pending.Dropped.Select(static segment => new PageRun(segment.First, segment.Pages)));
        (_wait, _spareWait) = (pending.Given, _wait);
        _log.Take(pending.Meta.Log, pending.Dropped, pending.LogBytes);
        if (Coherent)
        {
            // The run units that share the file learn of it. When the record does not arrive they find the meta before their own checkpoint.
            Span<byte> number = stackalloc byte[sizeof(ulong)];
            BinaryPrimitives.WriteUInt64LittleEndian(number, Meta.Generation);
            _log.Append(LogKind.Checkpoint, number);
        }
        return StoreStatus.Ok;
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
        _transactions?.DropClean();
        _undo?.DropClean();
        _holdings?.DropClean();
        Current.DropClean();
        New?.DropClean();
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
        foreach (var page in _lists) Claim(page.Page, "list");
        foreach (var segment in _log.Segments)
            for (uint i = 0; i < segment.Pages; i++) Claim(segment.First + i, "log");
        void ClaimRun(PageRun run, string owner)
        {
            for (uint i = 0; i < run.Pages; i++) Claim(run.First + i, owner);
        }
        foreach (var tree in new[] { _transactions, _undo, _holdings }) tree?.Reach(page => Claim(page.Page, "tree"));
        Current.Reach(page => Claim(page.Page, "tree"), run => ClaimRun(run, "extent"));
        New?.Reach(page => Claim(page.Page, "tree"), run => ClaimRun(run, "extent"));
        _dropped.Reach(page => Claim(page.Page, "dropped"), run => ClaimRun(run, "dropped"));
        foreach (var run in _spare) ClaimRun(run, "spare extent");
        foreach (var run in _givenRuns) ClaimRun(run, "given up");
        foreach (var (set, owner) in new[] { (_free, "free"), (_wait, "wait") })
            foreach (var run in set.Ascending)
                for (uint i = 0; i < run.Pages; i++) Claim(run.First + i, owner);
        foreach (uint page in _given) Claim(page, "given up");
        if (_pending is { } pending)
        {
            foreach (var run in pending.Given.Ascending)
                for (uint i = 0; i < run.Pages; i++) Claim(run.First + i, "given up");
            foreach (var segment in pending.Dropped.Where(d => !_log.Segments.Contains(d)))
                for (uint i = 0; i < segment.Pages; i++) Claim(segment.First + i, "log");
        }
        return pages;
    }

    /// <summary>The changed nodes and waiting overflow pages the store counts.</summary>
    internal int Dirty => _dirty;
}
