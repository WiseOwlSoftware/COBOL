// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>The page layer of the keyed store engine:
/// pages over an <see cref="IPageMedium"/>, the three meta slots, stamped pointers, the generation
/// ledger, the reservation, the claim, promotion into the alternate committed slot with its retirement, the restart of a
/// promotion from its PROMOTING flag, and the OPEN's adoption rule with its fence. The store's crash-consistency rules are
/// enforced in this type and its owned engines and nowhere else; the trees and the connectors
/// are its callers. The rules: a page that either committed slot's tree or page 2's tree references is never written over;
/// every page allocated since the committed generation is listed in the ledger with its state; every pointer is stamped with
/// the generation of the write it names and a read through it verifies the page; a freed committed page is not reused before
/// the promotion that makes its freeing durable; a promotion copies page 2 into the alternate committed slot between two
/// syncs and can be restarted; and an OPEN adopts page 2's state only when every page it changed verifies.
/// <para>One facade, four engines: the store keeps its state (the meta,
/// the ledger, the active statement) and the changing statement, its reservation (<see cref="Reserve"/>), its claim
/// (<see cref="Begin"/>) and its completion with the bookkeeping pages (<see cref="Complete"/>), and owns
/// <see cref="PageIo"/> (the medium, the cache, the counters, every refusal), <see cref="StoreMints"/> (the generation last
/// seen and the three mints), <see cref="StorePromotion"/> (the coherent entry, the promotion and its retirement, COMMIT and
/// the UNACKNOWLEDGED rollback) and <see cref="StoreOpening"/> (creation and the OPEN's adoption rule). The store's callers
/// reach every operation through this type.</para>
/// <para>A store is one run unit's view of one physical file. Two run units are two stores over one medium; the caller
/// serializes them with the store mutex, a coherent store (every sharing mode but NO OTHER) runs every
/// statement and its OPEN inside it, and reads page 2 at each statement's entry.</para>
/// <para>Every generation is claimed before anything carries it, so no page is ever written twice with the same
/// generation: the store keeps the highest generation it has claimed or seen (<see cref="StoreMints.Stamp"/>, with the two
/// other mints), the next claim is one above it and above page 2's generation, and a coherent store writes the claim to
/// page 2 before its first page write. A promotion promotes the work meta at a fresh claim P (the OPEN's fence takes
/// P = G + 4 097 over the committed generation G, or higher if a claim already seen requires it) so every claim of the
/// history a base P begins lies in (P, P + <see cref="GenerationCeiling"/>], whatever was refused or died before it.</para></summary>
internal sealed class PagedFile
{
    /// <summary>The generation ceiling, a format constant: every claim of a history whose base is B lies in
    /// (B, B + <see cref="GenerationCeiling"/>]; a statement whose claim would pass it promotes first.</summary>
    public const ulong GenerationCeiling = 4096;

    /// <summary>The ledger checkpoint: a ledger past this many pages promotes at the next statement.</summary>
    public const int LedgerCheckpoint = 1024;

    /// <summary>The format's capacity: 32-bit page numbers address 2^32 pages of 4 096 bytes.
    /// A statement whose reservation would grow the file past it answers <see cref="StoreStatus.Boundary"/>.</summary>
    public const ulong FormatPages = 1ul << 32;

    private readonly bool _writable;
    private readonly bool _coherent;
    private Ledger _ledger;
    private PageStatement? _active;

    /// <summary>A store over <paramref name="io"/> holding <paramref name="meta"/> (<see cref="StoreOpening"/> makes every
    /// one).</summary>
    internal PagedFile(PageIo io, bool writable, bool coherent, IKeyOrder holdingsOrder, MetaPage meta)
    {
        Pages = io;
        _writable = writable;
        _coherent = coherent;
        HoldingsOrder = holdingsOrder;
        Meta = meta;
        _ledger = new Ledger(this);
        Promotion = new StorePromotion(this);
    }

    /// <summary>The store's page I/O.</summary>
    internal PageIo Pages { get; }

    /// <summary>The store's mints and the generation it last saw.</summary>
    internal StoreMints Mints { get; } = new();

    /// <summary>The store's cross-run-unit protocol: its entry, promotion, COMMIT and UNACKNOWLEDGED rollback.</summary>
    internal StorePromotion Promotion { get; }

    /// <summary>Whether the store is coherent (every sharing mode but NO OTHER): its every statement reads page 2 at entry.</summary>
    internal bool Coherent => _coherent;

    /// <summary>The order of the UNDO and HOLDINGS trees (<see cref="HoldingsKeyOrder"/>): the file's own
    /// key orders, handed in by whoever opens it, because this layer retires a transaction (the OPEN's fence, the restart
    /// rule, a COMMIT's retirement) with no connector in reach, and a tree is read by the order it was built under.</summary>
    public IKeyOrder HoldingsOrder { get; }

    /// <summary>The meta the store holds: the adopted meta, or page 2 from the moment its generation changes.</summary>
    public MetaPage Meta { get; internal set; }

    /// <summary>The ledger the store holds.</summary>
    public IReadOnlyDictionary<uint, LedgerEntry> LedgerEntries => _ledger.Entries;

    /// <summary>Every page of the FREE tree the store's meta names, read by a walk of the tree (an audit; no statement
    /// reads more of the FREE tree than the batch its reservation takes).</summary>
    public IReadOnlyCollection<uint> FreePages
    {
        get
        {
            var pages = new SortedSet<uint>();
            var free = new PagedTree(this, KeyOrders.Ordinal, Meta.FreeRoot);
            if (free.First(out var cursor) != StoreStatus.Ok) throw new IOException("the FREE tree reads torn");
            while (cursor.HasCurrent)
            {
                pages.Add(KeyOrders.PageOf(cursor.Key));
                if (cursor.Next() != StoreStatus.Ok) throw new IOException("the FREE tree reads torn");
            }
            return pages;
        }
    }

    /// <summary>The highest generation this store has claimed (or seen claimed).</summary>
    public ulong LastClaim => Mints.Stamp;

    /// <summary>The release ordinal (§2023:14.9.51.4 GR40) the next statement that mints one takes: the higher of the meta's
    /// <c>release mint</c> and what this store has claimed (<see cref="Begin"/> advances it by the statement's
    /// <c>ordinals</c>, before its first page write, and it never decreases: an ordinal a refused or dead statement drew
    /// is never issued again).</summary>
    public ulong ReleaseMint => Math.Max(Mints.Release, Meta.ReleaseMint);

    /// <summary>The lowest transaction id a first change under commit control may draw: the
    /// higher of the meta's <c>transaction mint</c> and what this store has claimed, never 0 (<c>committing</c> 0 means
    /// "no COMMIT"). The draw takes the id's liveness byte and skips a held one; <see cref="Begin"/> claims it.</summary>
    public ulong TransactionMint => Math.Max(1, Math.Max(Mints.Transaction, Meta.TransactionMint));

    /// <summary>The page I/O performed so far.</summary>
    public IoCounters Counters => Pages.Counters;

    /// <summary>One more each time the store adopted page 2 from another run unit and dropped its page cache.</summary>
    public int CacheEpoch => Pages.CacheEpoch;

    /// <summary>What the OPEN's adoption rule decided.</summary>
    public Adoption Adoption { get; internal set; }

    /// <summary>Whether the store was opened through a writable handle (it fenced, and it may change the file).</summary>
    public bool Writable => _writable;

    // ── Creation and OPEN (StoreOpening) ────────────────────────────────────────────────────────────────────────

    /// <inheritdoc cref="StoreOpening.Create"/>
    public static StoreStatus Create(IPageMedium medium, StoreKind kind, bool coherent, IKeyOrder holdingsOrder,
        out PagedFile? store, out bool replaced, int cachePages = PageCache.DefaultPages) =>
        StoreOpening.Create(medium, kind, coherent, holdingsOrder, out store, out replaced, cachePages);

    /// <inheritdoc cref="StoreOpening.Open"/>
    public static StoreStatus Open(IPageMedium medium, bool writable, bool coherent, IKeyOrder holdingsOrder, out PagedFile? store,
        int cachePages = PageCache.DefaultPages, bool messageStore = false) =>
        StoreOpening.Open(medium, writable, coherent, holdingsOrder, out store, cachePages, messageStore);

    // ── The statement's entry, promotion, COMMIT (StorePromotion) ───────────────────────────────────────────────

    /// <inheritdoc cref="StorePromotion.Enter"/>
    public StoreStatus Enter(bool exclusive = true) => Promotion.Enter(exclusive);

    /// <inheritdoc cref="StorePromotion.Promote"/>
    public StoreStatus Promote() => Promotion.Promote();

    /// <inheritdoc cref="StorePromotion.Close"/>
    public StoreStatus Close() => Promotion.Close();

    /// <inheritdoc cref="StorePromotion.Commit"/>
    public CommitOutcome Commit(ulong id, RestoringTreesFactory reverse) => Promotion.Commit(id, reverse);

    /// <inheritdoc cref="StorePromotion.Prepare"/>
    public StoreStatus Prepare(ulong id, PreparedCommit commit) => Promotion.Prepare(id, commit);

    /// <summary>The COMMIT over several files that transaction <paramref name="id"/> is prepared for; null for an open transaction and for one
    /// that is gone. '30' for an entry this build cannot read.</summary>
    public StoreStatus PreparedFor(ulong id, out PreparedCommit? commit)
    {
        commit = null;
        if (Meta.TransactionsRoot.IsNone) return StoreStatus.Ok;
        var status = new PagedTree(this, KeyOrders.Ordinal, Meta.TransactionsRoot).TryGet(TransactionKeys.Transaction(id), out var entry);
        if (status != StoreStatus.Ok || entry is null) return status;
        return TransactionKeys.TryReadPrepared(entry, out commit) ? StoreStatus.Ok : StoreStatus.PermanentError;
    }

    /// <inheritdoc cref="StorePromotion.CommitDecided"/>
    public StoreStatus CommitDecided(ulong id) => Promotion.CommitDecided(id);

    /// <inheritdoc cref="StorePromotion.RollBackUnacknowledged"/>
    public StoreStatus RollBackUnacknowledged(ulong id, RestoringTreesFactory reverse) => Promotion.RollBackUnacknowledged(id, reverse);

    // ── A changing statement ────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Begin a statement that changes the file, of <paramref name="bound"/>: the tree pages its edits will flush
    /// and the pages those edits stopped referencing (<see cref="StatementBound.Of"/> reads both from the trees), minting
    /// <paramref name="ordinals"/> release ordinals and, when <paramref name="drawnTransaction"/> is not 0, claiming the
    /// transaction id a first change under commit control drew by taking its liveness byte (<c>transaction mint</c> :=
    /// at least the id + 1: an id is claimed before anything carries it). In order: its entry
    /// (<see cref="Enter"/>, unless the caller already ran it for this statement, <paramref name="entered"/>, to read the
    /// trees its edits change); the ceiling and the ledger checkpoint (a promotion first: it moves no data
    /// tree's root); its reservation, the ledger's <c>released</c> pages, then one batch of the lowest FREE-tree pages,
    /// then growth, sized to the statement's pages plus the FREE-tree and ledger pages it rewrites (the ledger's own
    /// sized by every page the statement writes, releases or leaves over), so nothing is allocated once the ledger is
    /// being written; and its claim, in memory, and for a coherent store on page 2 with the roots, base and
    /// generation unchanged, before its first page write. The reservation is taken before the claim: one that
    /// would grow the file past the format's 2^32 pages is the boundary, and a torn FREE-tree page '30', both
    /// answered with nothing claimed or written.</summary>
    public StoreStatus Begin(StatementBound bound, out PageStatement? statement, int ordinals = 0, ulong drawnTransaction = 0, bool entered = false)
    {
        statement = null;
        if (!_writable) throw new InvalidOperationException("an INPUT store changes nothing");
        if (_active is not null) throw new InvalidOperationException("one statement at a time");
        if (!entered && Enter() != StoreStatus.Ok) return StoreStatus.PermanentError;
        if ((Mints.NextClaim() > Meta.CommittedGeneration + GenerationCeiling || _ledger.Count > LedgerCheckpoint)
            && Promotion.PromoteAt(Meta, 0, Mints.Claim(), null) != StoreStatus.Ok)
            return StoreStatus.PermanentError;
        var ledger = _ledger.Fork();
        var free = new PagedTree(this, KeyOrders.Ordinal, Meta.FreeRoot);
        if (Reserve(bound, ledger, free, Meta.PageCount, BoundaryAt.Reservation, out var reservation) is var reserved && reserved != StoreStatus.Ok)
            return reserved;
        ulong claim = Mints.Claim();
        Mints.Draw(Meta, ordinals, drawnTransaction);
        if (_coherent && !Pages.TryWriteWork(Mints.With(Meta)))
            return Pages.LastRefusal;
        _active = statement = new PageStatement(this, claim, ledger, free, reservation, Meta);
        return StoreStatus.Ok;
    }

    /// <summary>Complete <paramref name="s"/>: the FREE tree and then the ledger are written from the reservation, and
    /// page 2 last, with the claim as its generation. A refusal anywhere leaves page 2 naming the previous
    /// statement's tree, untouched, and the store's memory as it was but for the claim, which stays raised.</summary>
    internal StoreStatus Complete(PageStatement s)
    {
        End(s);
        if (s.Refused) return s.Refusal;
        if (!WriteBookkeeping(s, out var freeRoot, out var ledgerRoot)) return s.Refused ? s.Refusal : StoreStatus.PermanentError;
        var completed = Mints.With(s.Meta with
        {
            Generation = s.Generation,
            FreeRoot = freeRoot,
            LedgerRoot = ledgerRoot,
            PageCount = Math.Max(s.Meta.PageCount, s.Reservation.GrownTo),
            Promoting = false,
        });
        if (!Pages.TryWriteWork(completed)) return Pages.LastRefusal;
        SetState(completed, s.Ledger);
        Mints.LastSeen = completed.Generation;
        Promotion.NoteStatementCompleted();
        return StoreStatus.Ok;
    }

    /// <summary>End <paramref name="s"/> without completing it.</summary>
    internal void End(PageStatement s)
    {
        if (!ReferenceEquals(_active, s)) throw new InvalidOperationException("not the active statement");
        _active = null;
    }

    /// <summary>Write one page of a statement: <see cref="StoreStatus.Ok"/>, or the refusal the medium answered.</summary>
    internal StoreStatus WritePage(uint page, byte[] bytes) => Pages.TryWrite(page, bytes) ? StoreStatus.Ok : Pages.LastRefusal;

    // ── Reads (PageIo) ──────────────────────────────────────────────────────────────────────────────────────────

    /// <inheritdoc cref="PageIo.Read"/>
    public PageCheck Read(PagePointer pointer, Span<byte> page) => Pages.Read(pointer, page);

    /// <inheritdoc cref="PageIo.ReadNode"/>
    public PageCheck ReadNode(PagePointer pointer, out BTreeNode? node) => Pages.ReadNode(pointer, out node);

    /// <inheritdoc cref="PageIo.DropCache"/>
    public void DropCache() => Pages.DropCache();

    /// <inheritdoc cref="PageIo.ReserveCache"/>
    public void ReserveCache(int pages) => Pages.ReserveCache(pages);

    // ── The bookkeeping pages: the FREE tree and the ledger, written last from the reservation ──────────────────────

    /// <summary>Write statement <paramref name="s"/>'s FREE tree, when its reservation took FREE pages or a retirement
    /// moved pages into it (path-copied: its new pages are listed <c>fresh</c>, the pages it replaces <c>released</c> or
    /// <c>freed</c> by the ledger's rule), and then its ledger, settled and written last. Nothing is allocated here:
    /// every page is the next of the reservation.</summary>
    internal static bool WriteBookkeeping(PageStatement s, out PagePointer freeRoot, out PagePointer ledgerRoot)
    {
        freeRoot = s.Meta.FreeRoot;
        ledgerRoot = PagePointer.None;
        if (s.FreeTree.HasPendingChanges && s.FreeTree.Flush(s, out freeRoot) != StoreStatus.Ok) return false;
        return s.Ledger.Write(s, out ledgerRoot) == StoreStatus.Ok && !s.Refused;
    }

    /// <summary>A page the work tree stops referencing: <c>released</c> when it was allocated since the base (the ledger
    /// lists it <c>fresh</c>), <c>freed</c> when it is a committed page.</summary>
    internal static void Supersede(Ledger ledger, PagePointer page)
    {
        if (ledger.TryGet(page.Page, out var entry))
        {
            if (entry.State != LedgerState.Fresh)
                throw new InvalidOperationException($"page {page.Page} released twice");
            ledger.Set(page.Page, entry.Generation, LedgerState.Released);
        }
        else
            ledger.Set(page.Page, page.Generation, LedgerState.Freed);
    }

    /// <summary>The reservation for a statement of <paramref name="bound"/>: the <c>released</c> pages of
    /// <paramref name="ledger"/> (reusable by a statement later than the one that released them), then one batch of the
    /// lowest pages of the FREE tree <paramref name="free"/> (deleted from it in memory: its pending edit is the
    /// statement's FREE-tree change), then growth from <paramref name="pageCount"/>. The size is settled with the pages
    /// the FREE tree's edit and the ledger's write will take, the ledger's sized by every change the statement makes to
    /// it: each page reserved, each page the statement's trees and the FREE tree's edit stop referencing ('30' for a torn
    /// FREE-tree page). The reservation is the bound (an upper bound: the pages a statement really takes are fewer), and
    /// where growth would pass the format's 2^32 pages <paramref name="boundaryAt"/> says which of the two things the
    /// boundary is: <see cref="BoundaryAt.Reservation"/>, a changing statement's, answered here with nothing
    /// claimed or written, or <see cref="BoundaryAt.Take"/>, a retirement's, whose reservation lists the pages past the
    /// format's last as <see cref="PageOrigin.Beyond"/> and is refused only if the retirement writes one of them.</summary>
    internal static StoreStatus Reserve(StatementBound bound, Ledger ledger, BTree free, ulong pageCount, BoundaryAt boundaryAt,
        out Reservation reservation)
    {
        reservation = null!;
        var released = ledger.Released;
        var fromFree = new List<uint>();
        bool exhausted = false;
        int need = 0;
        while (true)
        {
            int next = bound.Pages + free.PagesToWrite + ledger.WriteBound(need, bound.Releases + free.Superseded.Count);
            if (next <= need) break;
            need = next;
            int wanted = need - Math.Min(released.Length, need);
            if (!exhausted && fromFree.Count < wanted && TakeLowest(free, wanted - fromFree.Count, fromFree, ref exhausted) != StoreStatus.Ok)
                return StoreStatus.PermanentError;
        }
        var reserved = new ReservedPage[need];
        int at = 0;
        for (; at < need && at < released.Length; at++) reserved[at] = new(released[at], PageOrigin.Released);
        for (int i = 0; at < need && i < fromFree.Count; i++, at++) reserved[at] = new(fromFree[i], PageOrigin.Free);
        if (boundaryAt == BoundaryAt.Reservation && pageCount + (ulong)(need - at) > FormatPages) return StoreStatus.Boundary;
        for (ulong p = pageCount; at < need; p++, at++)
            reserved[at] = p < FormatPages ? new((uint)p, PageOrigin.Growth) : new(Reservation.BeyondPage, PageOrigin.Beyond);
        reservation = new Reservation(reserved, pageCount);
        return StoreStatus.Ok;
    }

    /// <summary>The <paramref name="count"/> lowest pages of the FREE tree (fewer, and <paramref name="exhausted"/>, when
    /// it holds fewer), deleted from it in memory.</summary>
    private static StoreStatus TakeLowest(BTree free, int count, List<uint> into, ref bool exhausted)
    {
        if (free.First(out var cursor) != StoreStatus.Ok) return StoreStatus.PermanentError;
        var keys = new List<byte[]>(count);
        while (cursor.HasCurrent && keys.Count < count)
        {
            keys.Add(cursor.Key);
            if (cursor.Next() != StoreStatus.Ok) return StoreStatus.PermanentError;
        }
        exhausted |= keys.Count < count;
        foreach (var key in keys)
        {
            if (free.Delete(key, out _) != StoreStatus.Ok) return StoreStatus.PermanentError;
            into.Add(KeyOrders.PageOf(key));
        }
        return StoreStatus.Ok;
    }

    /// <summary>Hold <paramref name="meta"/> and <paramref name="ledger"/>: an adopted, completed or retired state.</summary>
    internal void SetState(MetaPage meta, Ledger ledger)
    {
        Meta = meta;
        _ledger = ledger;
    }
}
