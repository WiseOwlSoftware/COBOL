// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>What a page-layer operation answered: success, or §2023:9.1.13.6 GR1's '30' (<i>"A permanent error exists and
/// no further information is available concerning the input-output operation"</i>).</summary>
internal enum StoreStatus
{
    /// <summary>The operation completed.</summary>
    Ok,

    /// <summary>The medium refused a write, a read or a sync, a page read through a stamped pointer was torn, or the
    /// store is damaged beyond repair (both committed slots): '30'.</summary>
    PermanentError,

    /// <summary>A changing statement would take the store past its BOUNDARY (2.2.1.9): its reservation would grow the
    /// file past the format's 2^32 pages, or the host refused one of its writes because the file cannot grow further
    /// (<see cref="MediumSizeLimitException"/>). Nothing the statement did is reachable (R1) and the file is unchanged.
    /// The page layer does not know the statement; the connector answers by it: a WRITE or REWRITE as §2023:9.1.13.5 GR4's
    /// '24' with the invalid key condition (§2023:9.1.14), a DELETE as §2023:9.1.13.6 GR1's '30' with NO invalid key condition
    /// (item 4 is an attempt to write; §2023:14.9.10.4 GR3/GR4 give a DELETE that condition only for a record the file does
    /// not contain). Only
    /// <see cref="PagedFile.Begin"/> and a statement's completion answer it: an OPEN, a CLOSE and a promotion have no
    /// '24' and answer <see cref="PermanentError"/>.</summary>
    Boundary,
}

/// <summary>How the adoption rule classified the WORK slot at OPEN (2.2.1.6 R6 step 2).</summary>
internal enum WorkSlotClass
{
    /// <summary>W validates and its base is the committed generation: the last completed statement of the history.</summary>
    Descendant,

    /// <summary>W validates, its base is below the committed generation and its generation equals it: the promotion
    /// landed and its retirement did not.</summary>
    PromotionSource,

    /// <summary>Anything else: torn, superseded by a fence, or damaged.</summary>
    Foreign,
}

/// <summary>What the OPEN's adoption rule decided (2.2.1.6 R6): the work slot's class, whether the work slot was
/// adopted (a verified DESCENDANT) or the committed meta, and whether the OPEN fenced.</summary>
internal readonly record struct Adoption(WorkSlotClass WorkSlot, bool WorkAdopted, bool Fenced);

/// <summary>The page I/O a store performed (2.2.1.11): pages read, pages written, syncs. Cumulative; a witness takes
/// the difference across a statement.</summary>
internal readonly record struct IoCounters(long PagesRead, long PagesWritten, long Syncs);

/// <summary>⛔ THE PAGE LAYER OF THE KEYED STORE ENGINE (docs/rearchitecture/DESIGN-runtime-library.md §2.2.1.4-2.2.1.7,
/// kb/Work PB3331): pages over an <see cref="IPageMedium"/>, the three meta slots, stamped pointers, the generation
/// ledger, the reservation, the CLAIM, promotion into the alternate committed slot with its retirement, the restart of a
/// promotion from its PROMOTING flag, and the OPEN's adoption rule with its fence. Every rule of 2.2.1.6 (R1-R6) is
/// enforced here and nowhere else; the trees of kb/Work PB3332 and the connectors of PB3333/PB3334 are its callers.
/// <para>A store is one run unit's view of one physical file. Two run units are two stores over one medium; the caller
/// serializes them with the store mutex (2.2.1.7) — a COHERENT store (every sharing mode but NO OTHER) runs every
/// statement and its OPEN inside it, and reads page 2 at each statement's entry.</para>
/// <para>⛔ EVERY GENERATION IS CLAIMED BEFORE ANYTHING CARRIES IT (2.2.1.6 R3's corollary): the store keeps the highest
/// generation it has claimed or seen (<c>_stampMint</c>, with the two other mints), the next claim is one above it and
/// above page 2's generation, and a coherent store writes the claim to page 2 before its first page write. A promotion
/// promotes the work meta AT A FRESH CLAIM P — the fence at P = G + 4 097 — so every claim of the history a base P begins
/// lies in (P, P + <see cref="GenerationCeiling"/>] (R2), whatever was refused or died before it.</para></summary>
internal sealed class PagedFile
{
    /// <summary>R2's GENERATION CEILING, a format constant: every claim of a history whose base is B lies in
    /// (B, B + <see cref="GenerationCeiling"/>]; a statement whose claim would pass it promotes first.</summary>
    public const ulong GenerationCeiling = 4096;

    /// <summary>R5's ledger checkpoint: a ledger past this many pages promotes at the next statement.</summary>
    public const int LedgerCheckpoint = 1024;

    /// <summary>The format's capacity: 32-bit page numbers address 2^32 pages of 4 096 bytes (2.2.1.3 decision 6,
    /// 2.2.1.9). A statement whose reservation would grow the file past it answers <see cref="StoreStatus.Boundary"/>.</summary>
    public const ulong FormatPages = 1ul << 32;

    private readonly IPageMedium _medium;
    private readonly bool _writable;
    private readonly bool _coherent;

    private MetaPage _meta;
    private Ledger _ledger;

    /// <summary>Page 2's generation as this store last saw or wrote it (2.2.1.7).</summary>
    private ulong _lastSeen;

    /// <summary>The highest generation claimed or seen — the own last claim and page 2's <c>stamp mint</c> alike.</summary>
    private ulong _stampMint;

    private ulong _releaseMint;
    private ulong _transactionMint;

    /// <summary>This store's own promotion was refused part-way, so page 2 may carry PROMOTING (a NO OTHER store reads
    /// page 2 at its next entry only for this).</summary>
    private bool _promotionPending;

    private PageStatement? _active;
    private readonly PageCache _cache;

    /// <summary>This store completed a statement since its last promotion (its OPEN's fence included): a CLOSE owes a
    /// promotion only then.</summary>
    private bool _changedSincePromotion;
    private long _reads, _writes, _syncs;
    private int _cacheEpoch;
    private Adoption _adoption;

    private PagedFile(IPageMedium medium, bool writable, bool coherent, IKeyOrder holdingsOrder, MetaPage meta, int cachePages)
    {
        _cache = new PageCache(cachePages);
        _medium = medium;
        _writable = writable;
        _coherent = coherent;
        HoldingsOrder = holdingsOrder;
        _meta = meta;
        _ledger = new Ledger(this);
    }

    /// <summary>⛔ THE ORDER OF THE UNDO AND HOLDINGS TREES (<see cref="HoldingsKeyOrder"/>; kb/Work PB3485): the file's own
    /// key orders, handed in by whoever opens it, because this layer retires a transaction — the OPEN's fence, the restart
    /// rule, a COMMIT's retirement — with no connector in reach, and a tree is read by the order it was built under.</summary>
    public IKeyOrder HoldingsOrder { get; }

    /// <summary>The meta the store holds: the adopted meta, or page 2 from the moment its generation changes.</summary>
    public MetaPage Meta => _meta;

    /// <summary>The ledger the store holds.</summary>
    public IReadOnlyDictionary<uint, LedgerEntry> LedgerEntries => _ledger.Entries;

    /// <summary>Every page of the FREE tree the store's meta names, read by a walk of the tree (an audit; no statement
    /// reads more of the FREE tree than the batch its reservation takes, R2).</summary>
    public IReadOnlyCollection<uint> FreePages
    {
        get
        {
            var pages = new SortedSet<uint>();
            var free = new PagedTree(this, KeyOrders.Ordinal, _meta.FreeRoot);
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
    public ulong LastClaim => _stampMint;

    /// <summary>The release ordinal (§2023:14.9.51.4 GR40) the next statement that mints one takes: the higher of the meta's
    /// <c>release mint</c> and what this store has claimed (<see cref="Begin"/> advances it by the statement's
    /// <c>ordinals</c>, before its first page write, and it never decreases: an ordinal a refused or dead statement drew
    /// is never issued again, 2.2.1.3 decision 4).</summary>
    public ulong ReleaseMint => Math.Max(_releaseMint, _meta.ReleaseMint);

    /// <summary>The lowest transaction id a first change under commit control may DRAW (2.2.1.10, finding R4-2): the
    /// higher of the meta's <c>transaction mint</c> and what this store has claimed, never 0 (<c>committing</c> 0 means
    /// "no COMMIT"). The draw takes the id's liveness byte and skips a held one; <see cref="Begin"/> claims it.</summary>
    public ulong TransactionMint => Math.Max(1, Math.Max(_transactionMint, _meta.TransactionMint));

    /// <summary>The page I/O performed so far.</summary>
    public IoCounters Counters => new(_reads, _writes, _syncs);

    /// <summary>One more each time the store adopted page 2 from another run unit and dropped its page cache.</summary>
    public int CacheEpoch => _cacheEpoch;

    /// <summary>What the OPEN's adoption rule decided.</summary>
    public Adoption Adoption => _adoption;

    // ── Creation and OPEN ───────────────────────────────────────────────────────────────────────────────────────

    /// <summary><c>OPEN OUTPUT</c>'s creation (§2023:14.9.27.4 GR18, <i>"After the creation of the file, the file contains no
    /// records"</i>), a promotion of the EMPTY store with ONE durable write that decides it (2.2.1.16's creation rows):
    /// the three meta pages are read (kept to undo a refusal) and the empty store's generation N is placed above every
    /// stamp the previous store can have issued (the fence's bound, R2); the empty meta at N is written into the slot that
    /// does NOT hold the previous store's committed meta and SYNCED — the commit point — then page 2, the other slot, the
    /// one TRUNCATION to three pages, and a sync. A death before the commit write was handed over leaves the previous file;
    /// after it, the empty store. A REFUSAL is §2023:14.9.27.4 GR25's unsuccessful OPEN, <i>"the file is not affected"</i>: the
    /// pages written so far get their previous bytes back and the file its previous length IN BYTES — a previous file need
    /// not be a whole number of pages (a format-5 whole store, any foreign file) — then one more sync ('30').
    /// <para>⛔ <paramref name="replaced"/> SAYS WHETHER THE FILE IS STILL THE PREVIOUS ONE, whatever the status (kb/Work PB3493,
    /// review finding R1-1): false only when nothing was written or every page written got its previous bytes back and the
    /// length its previous value (the undo's own sync refused leaves those bytes what every reader reads, the medium's state
    /// unknown as at every refused sync); true when the creation landed ('00', <paramref name="store"/> the created store), when
    /// the final sync after the truncation was refused (nothing left to undo, '30'), and when the medium refused the UNDO too —
    /// then the file is neither the previous store nor certainly the created one ('30'; R6 decides what the next OPEN adopts:
    /// the empty store at N while the commit slot holds it). A caller that keeps state over the previous store (a CLOSE under
    /// commit control's, <c>KeyedConnector.Recreate</c>) ends it exactly when this is true.</para></summary>
    public static StoreStatus Create(IPageMedium medium, StoreKind kind, bool coherent, IKeyOrder holdingsOrder,
        out PagedFile? store, out bool replaced, int cachePages = PageCache.DefaultPages)
    {
        if (!kind.Fits)
            throw new ArgumentException("the key descriptors exceed the meta page; the OPEN refuses the declaration first", nameof(kind));
        store = null;
        replaced = false;
        var creator = new PagedFile(medium, writable: true, coherent, holdingsOrder, MetaPage.Empty(kind), cachePages);
        long length;
        try { length = medium.Length; }
        catch (Exception e) when (IsRefusal(e)) { return StoreStatus.PermanentError; }
        var before = new byte[MetaPage.MetaPages][];
        var previous = new MetaPage?[MetaPage.MetaPages];
        for (uint p = 0; p < MetaPage.MetaPages; p++)
        {
            before[p] = new byte[PageHeader.PageSize];
            if (!creator.TryReadRaw(p, before[p])) return StoreStatus.PermanentError;
            previous[p] = MetaPage.Decode(before[p], p);
        }
        ulong n = previous.OfType<MetaPage>()
            .Select(m => Math.Max(m.Generation + GenerationCeiling + 1, m.StampMint + 1)).DefaultIfEmpty(0ul).Max();
        var meta = MetaPage.Empty(kind) with { Generation = n, CommittedGeneration = n, StampMint = n };
        uint target = MetaPage.Committed(previous[MetaPage.SlotA], previous[MetaPage.SlotB]) is { Slot: MetaPage.SlotA }
            ? MetaPage.SlotB : MetaPage.SlotA;
        var written = new List<uint>((int)MetaPage.MetaPages);
        foreach (uint p in new[] { target, MetaPage.WorkSlot, target == MetaPage.SlotA ? MetaPage.SlotB : MetaPage.SlotA })
        {
            if (!creator.TryWrite(p, meta.Encode(p))) return creator.UndoCreation(written, before, length, out replaced);
            written.Add(p);
            if (p == target && !creator.TrySync()) return creator.UndoCreation(written, before, length, out replaced);
        }
        try { medium.SetLength(MetaPage.MetaPages * (long)PageHeader.PageSize); }
        catch (Exception e) when (IsRefusal(e)) { return creator.UndoCreation(written, before, length, out replaced); }
        // ⛔ PAST THE TRUNCATION THE FILE IS THE CREATED STORE, durable or not: nothing is left to undo, so a refused final sync
        // answers '30' with the file replaced (the medium's state unknown, 2.2.1.16's last-sync row).
        replaced = true;
        if (!creator.TrySync()) return StoreStatus.PermanentError;
        creator._meta = meta;
        creator._lastSeen = n;
        creator.SeeMints(meta);
        creator._adoption = new Adoption(WorkSlotClass.Descendant, WorkAdopted: true, Fenced: false);
        store = creator;
        return StoreStatus.Ok;
    }

    /// <summary>A refused creation (§2023:14.9.27.4 GR25, <i>"the file is not affected"</i>): EVERY meta page it wrote that held
    /// previous bytes gets them back, newest first — a page the previous file held only PART of too, its tail read as
    /// zeros and cut off again — then a file shorter than three pages its previous <paramref name="length"/> in BYTES, and
    /// one sync; '30' whatever the medium then does. A refused write does not stop the undo: the pages after it still go
    /// back, so the commit slot is the previous file's again wherever the medium lets it be. <paramref name="replaced"/> is
    /// true when any of it was refused — the file is then not the previous one (<see cref="Create"/>).</summary>
    private StoreStatus UndoCreation(List<uint> written, byte[][] before, long length, out bool replaced)
    {
        replaced = false;
        for (int i = written.Count - 1; i >= 0; i--)
            if ((long)written[i] * PageHeader.PageSize < length && !TryWrite(written[i], before[written[i]]))
                replaced = true;
        if (written.Count > 0 && length < MetaPage.MetaPages * (long)PageHeader.PageSize)
        {
            try { _medium.SetLength(length); }
            catch (Exception e) when (IsRefusal(e)) { replaced = true; }
        }
        if (written.Count > 0) TrySync();
        return StoreStatus.PermanentError;
    }

    /// <summary>OPEN an existing store: 2.2.1.6 R6's ADOPTION RULE, run by the caller under the store mutex, and through
    /// a writable handle its FENCE. Pages 0, 1 and 2 are read and validated; the COMMITTED meta C is the valid committed
    /// slot with the higher generation G ('30' when neither validates, nothing written); the WORK slot is a DESCENDANT
    /// (base G), the PROMOTION SOURCE (base below G, generation G) or FOREIGN; a DESCENDANT whose every <c>fresh</c> page
    /// verifies is adopted, anything else gives C. A writable store then promotes the adopted meta at
    /// F = G + 4 097 (above every stamp a history based on G can have issued, R2) with its retirement, which also reclaims
    /// a rejected DESCENDANT's readable ledger; an INPUT store adopts in memory and writes nothing.
    /// <para>⛔ A STORE OF THE OTHER FAMILY IS NOT ADOPTED (DESIGN-communication-facility.md §8): <paramref name="messageStore"/>
    /// says which family the caller opens (the message control system's <c>M</c> store, or a keyed file's <c>R</c> or <c>I</c>
    /// one), and a committed slot of the other is '30' with nothing written, so a keyed file someone put at <c>mcs.store</c> is
    /// refused rather than misread, and a message store is never adopted by a keyed connector.</para></summary>
    public static StoreStatus Open(IPageMedium medium, bool writable, bool coherent, IKeyOrder holdingsOrder, out PagedFile? store,
        int cachePages = PageCache.DefaultPages, bool messageStore = false)
    {
        store = null;
        var pages = new byte[MetaPage.MetaPages][];
        for (uint p = 0; p < MetaPage.MetaPages; p++)
        {
            pages[p] = new byte[PageHeader.PageSize];
            try { medium.Read(p, pages[p]); }
            catch (Exception e) when (IsRefusal(e)) { return StoreStatus.PermanentError; }
        }
        var work = MetaPage.Decode(pages[MetaPage.WorkSlot], MetaPage.WorkSlot);
        if (MetaPage.Committed(MetaPage.Decode(pages[MetaPage.SlotA], MetaPage.SlotA),
                MetaPage.Decode(pages[MetaPage.SlotB], MetaPage.SlotB)) is not { Meta: var committed })
            return StoreStatus.PermanentError;
        if (committed.Kind.IsMessage != messageStore) return StoreStatus.PermanentError;
        var opened = new PagedFile(medium, writable, coherent, holdingsOrder, committed, cachePages) { _reads = MetaPage.MetaPages };
        ulong g = committed.Generation;
        var workClass = work is null || work.Kind.Conflicts(committed.Kind) ? WorkSlotClass.Foreign
            : work.CommittedGeneration == g ? WorkSlotClass.Descendant
            : work.CommittedGeneration < g && work.Generation == g ? WorkSlotClass.PromotionSource
            : WorkSlotClass.Foreign;

        var adopted = committed;
        Ledger? adoptedLedger = null;
        Rejected? rejected = null;
        if (workClass == WorkSlotClass.Descendant)
        {
            // A REFUSED read is no verdict on the work slot (R6 step 3 rejects what fails to VERIFY): '30', nothing written.
            var load = LoadOf(Ledger.Load(opened, work!.LedgerRoot, out var ledger));
            if (load == Load.Loaded) load = opened.FreshPagesVerify(ledger!);
            if (load == Load.Refused) return StoreStatus.PermanentError;
            if (load == Load.Loaded) (adopted, adoptedLedger) = (work, ledger);
            else rejected = new Rejected(ledger);
        }
        if (adoptedLedger is null && Ledger.Load(opened, adopted.LedgerRoot, out adoptedLedger) != PageCheck.Whole)
            return StoreStatus.PermanentError;
        opened.SetState(adopted, adoptedLedger!);
        opened._lastSeen = work?.Generation ?? 0;
        opened.SeeMints(committed);
        if (work is not null) opened.SeeMints(work);
        bool workAdopted = ReferenceEquals(adopted, work);
        if (writable)
        {
            ulong fence = Math.Max(g + GenerationCeiling + 1, opened._stampMint + 1);
            ulong committing = workAdopted ? 0 : committed.Committing;
            if (opened.PromoteAt(adopted, committing, fence, rejected) != StoreStatus.Ok) return StoreStatus.PermanentError;
        }
        opened._adoption = new Adoption(workClass, workAdopted, Fenced: writable);
        store = opened;
        return StoreStatus.Ok;
    }

    /// <summary>A DESCENDANT the adoption rule rejected: its ledger when readable (its <c>fresh</c> and <c>released</c>
    /// pages and its own pages were never committed, and the fence's retirement returns them to the FREE tree).</summary>
    private sealed record Rejected(Ledger? Ledger);

    // ── The statement's entry ───────────────────────────────────────────────────────────────────────────────────

    /// <summary>A statement's COHERENT ENTRY (2.2.1.7), the whole of a READ's: page 2 is read — ONE page — and compared
    /// with what the store last saw there. A changed <c>generation</c> is another run unit's completed statement,
    /// retirement or fence: the store ADOPTS page 2 (its roots, its ledger) and drops its page cache. A writer also takes
    /// page 2's mints (a <c>stamp mint</c> above the generation is a dead or refused attempt: the next claim goes above
    /// it, nothing is dropped) and resolves a PROMOTING flag first (R5's restart rule). A NO OTHER store has nobody to
    /// adopt from and reads page 2 only to resolve its own refused promotion.
    /// <para>⛔ ONLY AN EXCLUSIVE ENTRY WRITES. <paramref name="exclusive"/> is whether the caller's hold on the store mutex
    /// excludes every other run unit (or none can exist). A writable store entered by its run unit's INPUT connector — the
    /// store a writable sibling opened, entered under that reader's SHARED hold, because a read-only handle cannot take an
    /// exclusive lock (2.2.1.7) — adopts page 2 as a writer does (the ledger and the mints are reads) but leaves a
    /// PROMOTING flag to the next exclusive entry or the CLOSE (<see cref="_promotionPending"/>): two run units' readers
    /// each resolving it under shared holds would claim from the same mints and write the same slot and page 2
    /// interleaved, breaking R1. The tree page 2 names is a completed statement's either way, so the reader reads it.</para></summary>
    public StoreStatus Enter(bool exclusive = true)
    {
        if (!_coherent && !_promotionPending) return StoreStatus.Ok;
        var page = new byte[PageHeader.PageSize];
        if (!TryReadRaw(MetaPage.WorkSlot, page)) return StoreStatus.PermanentError;
        var work = MetaPage.Decode(page, MetaPage.WorkSlot);
        // A torn page 2 under a live store: a READER's entry — a read-only store's, or the shared entry of an INPUT
        // connector into the writable store its sibling opened — keeps the tree it holds (nothing it can follow moved; the
        // statement writes nothing), so its READ answers as any other run unit's reader would; an exclusive entry of a
        // writable store cannot know what another run unit completed before it writes, so it answers '30' (§2023:9.1.13.6
        // item 1; 2.2.1.7).
        if (work is null) return _writable && exclusive ? StoreStatus.PermanentError : StoreStatus.Ok;
        if (work.Generation != _lastSeen)
        {
            // A reader adopts the roots; only a writer allocates, so only a writer reads the ledger (2.2.1.7).
            if (!_writable) _meta = work;
            else if (Ledger.Load(this, work.LedgerRoot, out var ledger) != PageCheck.Whole) return StoreStatus.PermanentError;
            else SetState(work, ledger!);
            _lastSeen = work.Generation;
            DropCache();
        }
        if (!_writable) return StoreStatus.Ok;
        SeeMints(work);
        if (!work.Promoting)
        {
            _promotionPending = false;
            return StoreStatus.Ok;
        }
        if (!exclusive)
        {
            _promotionPending = true;
            return StoreStatus.Ok;
        }
        return ResolvePromotion(work);
    }

    /// <summary>R5's RESTART RULE, for a PROMOTING flag left by a dead or a refused promoter: both slots are read. A slot
    /// naming page 2's generation means the promotion LANDED — its syncs run again and its retirement runs, claiming above
    /// the dead one's claim (or, were that claim to pass the ceiling, the promotion runs again); no slot names it and
    /// <c>committing</c> is 0 — the promotion runs again from its claim; no slot names it and <c>committing</c> is a
    /// transaction — a COMMIT that did not land, UNWOUND: page 2 rewritten with the flag clear and <c>committing</c> 0,
    /// nothing else written (the transaction stands as an ordinary active one, kb/Work PB3337).</summary>
    private StoreStatus ResolvePromotion(MetaPage work)
    {
        if (!TryReadSlots(out var a, out var b)) return StoreStatus.PermanentError;
        bool landed = a?.Generation == work.Generation || b?.Generation == work.Generation;
        if (landed)
        {
            if (!TrySync()) return StoreStatus.PermanentError;
            if (NextClaim() > work.Generation + GenerationCeiling)
                return PromoteAt(work with { Promoting = false }, work.Committing, Claim(), null);
            ulong claim = Claim();
            var reclaimed = WithMints(work);
            if (!TryWrite(MetaPage.WorkSlot, reclaimed.Encode(MetaPage.WorkSlot))) return StoreStatus.PermanentError;
            return Retire(work, claim, null);
        }
        if (work.Committing == 0) return PromoteAt(work with { Promoting = false }, 0, Claim(), null);
        var unwound = WithMints(work with { Promoting = false, Committing = 0 });
        if (!TryWrite(MetaPage.WorkSlot, unwound.Encode(MetaPage.WorkSlot))) return StoreStatus.PermanentError;
        _meta = unwound;
        _promotionPending = false;
        return StoreStatus.Ok;
    }

    // ── A changing statement ────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Begin a statement that CHANGES the file, of <paramref name="bound"/>: the tree pages its edits will flush
    /// and the pages those edits stopped referencing (<see cref="StatementBound.Of"/> reads both from the trees), minting
    /// <paramref name="ordinals"/> release ordinals and, when <paramref name="drawnTransaction"/> is not 0, claiming the
    /// transaction id a first change under commit control DREW by taking its liveness byte (<c>transaction mint</c> :=
    /// at least the id + 1, 2.2.1.10, finding R4-2: an id is claimed before anything carries it). Its entry
    /// (<see cref="Enter"/>, unless the caller already ran it for this statement — <paramref name="entered"/> — to read the
    /// trees its edits change); the ceiling and the ledger checkpoint (a promotion first, R2 and R5: it moves no data
    /// tree's root); its RESERVATION — the ledger's <c>released</c> pages, then one batch of the lowest FREE-tree pages,
    /// then growth, sized to the statement's pages plus the FREE-tree and LEDGER pages it rewrites (the ledger's own
    /// sized by every page the statement writes, releases or leaves over), so nothing is allocated once the ledger is
    /// being written (R2); and its CLAIM — in memory, and for a coherent store on page 2 with the roots, base and
    /// generation unchanged, before its first page write (2.2.1.7). The reservation is taken BEFORE the claim: one that
    /// would grow the file past the format's 2^32 pages is the BOUNDARY (2.2.1.9), and a torn FREE-tree page '30', both
    /// answered with nothing claimed or written.</summary>
    public StoreStatus Begin(StatementBound bound, out PageStatement? statement, int ordinals = 0, ulong drawnTransaction = 0, bool entered = false)
    {
        statement = null;
        if (!_writable) throw new InvalidOperationException("an INPUT store changes nothing");
        if (_active is not null) throw new InvalidOperationException("one statement at a time");
        if (!entered && Enter() != StoreStatus.Ok) return StoreStatus.PermanentError;
        if ((NextClaim() > _meta.CommittedGeneration + GenerationCeiling || _ledger.Count > LedgerCheckpoint)
            && PromoteAt(_meta, 0, Claim(), null) != StoreStatus.Ok)
            return StoreStatus.PermanentError;
        var ledger = _ledger.Clone();
        var free = new PagedTree(this, KeyOrders.Ordinal, _meta.FreeRoot);
        if (Reserve(bound, ledger, free, _meta.PageCount, BoundaryAt.Reservation, out var reservation) is var reserved && reserved != StoreStatus.Ok)
            return reserved;
        ulong claim = Claim();
        _releaseMint = Math.Max(_releaseMint, _meta.ReleaseMint) + (ulong)ordinals;
        _transactionMint = Math.Max(Math.Max(_transactionMint, _meta.TransactionMint), drawnTransaction == 0 ? 0 : drawnTransaction + 1);
        if (_coherent && !TryWrite(MetaPage.WorkSlot, WithMints(_meta).Encode(MetaPage.WorkSlot)))
            return _lastRefusal;
        _active = statement = new PageStatement(this, claim, ledger, free, reservation, _meta);
        return StoreStatus.Ok;
    }

    /// <summary>Complete <paramref name="s"/>: the FREE tree and then the LEDGER are written from the reservation, and
    /// page 2 LAST, with the claim as its generation (2.2.1.6 R1-R3). A refusal anywhere leaves page 2 naming the previous
    /// statement's tree, untouched (R1), and the store's memory as it was but for the claim, which stays raised (finding
    /// R4-3).</summary>
    internal StoreStatus Complete(PageStatement s)
    {
        End(s);
        if (s.Refused) return s.Refusal;
        if (!WriteBookkeeping(s, out var freeRoot, out var ledgerRoot)) return s.Refused ? s.Refusal : StoreStatus.PermanentError;
        var completed = WithMints(s.Meta with
        {
            Generation = s.Generation,
            FreeRoot = freeRoot,
            LedgerRoot = ledgerRoot,
            PageCount = Math.Max(s.Meta.PageCount, s.Reservation.GrownTo),
            Promoting = false,
        });
        if (!TryWrite(MetaPage.WorkSlot, completed.Encode(MetaPage.WorkSlot))) return _lastRefusal;
        SetState(completed, s.Ledger);
        _lastSeen = completed.Generation;
        _changedSincePromotion = true;
        return StoreStatus.Ok;
    }

    /// <summary>End <paramref name="s"/> without completing it.</summary>
    internal void End(PageStatement s)
    {
        if (!ReferenceEquals(_active, s)) throw new InvalidOperationException("not the active statement");
        _active = null;
    }

    /// <summary>Write one page of a statement: <see cref="StoreStatus.Ok"/>, or the refusal the medium answered.</summary>
    internal StoreStatus WritePage(uint page, byte[] bytes) => TryWrite(page, bytes) ? StoreStatus.Ok : _lastRefusal;

    // ── Reads ───────────────────────────────────────────────────────────────────────────────────────────────────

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

    /// <summary>⛔ Read a TREE NODE through a stamped pointer (2.2.1.6 R3; kb/Work PB6551): what <see cref="Read"/> would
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

    /// <summary>The pages the cache holds at most.</summary>
    public int CacheCapacity => _cache.Capacity;

    /// <summary>Whether the store was opened through a writable handle (it fenced, and it may change the file).</summary>
    public bool Writable => _writable;

    // ── Promotion ───────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>A CHECKPOINT promotion (2.2.1.6 R5), after the statement's entry.</summary>
    public StoreStatus Promote()
    {
        if (!_writable) throw new InvalidOperationException("an INPUT store promotes nothing");
        if (Enter() != StoreStatus.Ok) return StoreStatus.PermanentError;
        return PromoteAt(_meta, 0, Claim(), null);
    }

    /// <summary>CLOSE: through a writable handle a promotion, then one more sync, so a closed file's OPEN verifies the
    /// retirement's few pages and nothing else (R5); through an INPUT handle nothing. A store that completed no statement
    /// since its last promotion (its OPEN's fence, or an earlier CLOSE of the run unit's) owes none: page 2 is already
    /// the retirement of that promotion, and the sync alone makes it durable — so a connector that changed nothing never
    /// fails its CLOSE over a page 2 another run unit left torn (kb/Work PB3333; §2023:9.1.13.1's permanent error of the
    /// statement that met it is that statement's, DOC-A.1-105).</summary>
    public StoreStatus Close()
    {
        if (!_writable) return StoreStatus.Ok;
        if ((_changedSincePromotion || _promotionPending) && Promote() != StoreStatus.Ok) return StoreStatus.PermanentError;
        return TrySync() ? StoreStatus.Ok : StoreStatus.PermanentError;
    }

    /// <summary>R5's PROMOTION of <paramref name="state"/> at the claimed generation <paramref name="p"/>: the CLAIM (page
    /// 2 := the state at generation P with PROMOTING set, <c>committing</c> and <c>stamp mint</c> = the retirement's
    /// claim P + 1) → sync → both committed slots read and the state written, with <c>committed generation</c> = P, into
    /// the slot that does NOT hold the committed meta (decided from the slots as they are now, never from memory) → sync
    /// → the RETIREMENT. For the fence, <paramref name="state"/> is the adopted meta and P = F.</summary>
    private StoreStatus PromoteAt(MetaPage state, ulong committing, ulong p, Rejected? rejected) =>
        PromoteAt(state, committing, p, rejected, reverse: null, out _);

    /// <summary><see cref="PromoteAt(MetaPage, ulong, ulong, Rejected?)"/>, telling a COMMIT's promotion
    /// (<paramref name="committing"/> not 0) which of 2.2.1.10's three regions it ended in. ⛔ THE COMMIT IS DECIDED BY
    /// THE SLOT WRITE AND ANSWERED ONLY BY THE SYNC AFTER IT (finding R5-1): refused before the slot write, the
    /// transaction is intact (<see cref="CommitOutcome.Refused"/>); sync 2 landed, committed whatever becomes of the
    /// retirement (<see cref="CommitOutcome.Committed"/>); sync 2 REFUSED — the operating environment holds the slot, the
    /// medium may or may not — and the COMMIT REVERSES before it gives the mutex back: its retirement run as the
    /// rollback of the transaction through <paramref name="reverse"/> (page 2 a DESCENDANT of the COMMIT's slot holding the
    /// records as at the previous COMMIT, the entry and its holdings gone), then an ordinary promotion of that page 2
    /// (<see cref="CommitOutcome.Reversed"/>, or <see cref="CommitOutcome.Unacknowledged"/> when the reversal is refused
    /// too). Inside the hold no other entry sees the unacknowledged slot, so nobody completes a COMMIT its owner is told
    /// failed.</summary>
    private StoreStatus PromoteAt(MetaPage state, ulong committing, ulong p, Rejected? rejected, RestoringTreesFactory? reverse,
        out CommitOutcome outcome)
    {
        outcome = CommitOutcome.Refused;
        _stampMint = Math.Max(_stampMint, p);
        ulong retirement = Claim();
        var claim = WithMints(state with { Generation = p, Promoting = true, Committing = committing });
        _promotionPending = true;
        if (!TryWrite(MetaPage.WorkSlot, claim.Encode(MetaPage.WorkSlot))) return StoreStatus.PermanentError;
        _lastSeen = p;
        if (!TrySync()) return StoreStatus.PermanentError;
        if (!TryReadSlots(out var a, out var b)) return StoreStatus.PermanentError;
        uint target = MetaPage.Committed(a, b) is { Slot: MetaPage.SlotA } ? MetaPage.SlotB : MetaPage.SlotA;
        var slot = claim with { Promoting = false, CommittedGeneration = p };
        if (!TryWrite(target, slot.Encode(target))) return StoreStatus.PermanentError;
        if (!TrySync())
        {
            if (committing == 0 || reverse is null) return StoreStatus.PermanentError;
            // Region 3: the reversal, under the mutex this promotion has held since its claim.
            _reversalLanded = Retire(claim, Claim(), null, reverse) == StoreStatus.Ok;
            outcome = _reversalLanded && PromoteAt(_meta, 0, Claim(), null) == StoreStatus.Ok
                ? CommitOutcome.Reversed : CommitOutcome.Unacknowledged;
            return StoreStatus.PermanentError;
        }
        outcome = CommitOutcome.Committed;
        var retired = Retire(claim, retirement, rejected);
        if (retired == StoreStatus.Ok) _changedSincePromotion = false;
        return committing == 0 ? retired : StoreStatus.Ok;
    }

    // ── COMMIT and the UNACKNOWLEDGED file (2.2.1.10) ──────────────────────────────────────────────────────────────

    /// <summary>⛔ COMMIT transaction <paramref name="id"/> on this file (§2023:14.9.7.4 GR3: <i>"The execution of the COMMIT
    /// statement permanently applies any changes made to the files specified in all the active APPLY COMMIT clauses and
    /// releases all record locks associated with those files."</i>; DESIGN-runtime-library.md 2.2.1.10): after the
    /// statement's entry, a PROMOTION (R5) whose claim carries <c>committing</c> = the id into the committed slot — the one
    /// durable write that decides it — and whose RETIREMENT removes the transaction's entry and every holding one walk of
    /// its UNDO tree lists, and releases the UNDO pages (<see cref="Retire"/>). The answer is the region the promotion ended
    /// in (<see cref="PromoteAt(MetaPage, ulong, ulong, Rejected?, RestoringTreesFactory?, out CommitOutcome)"/>);
    /// <paramref name="reverse"/> is how a refused sync 2 reverses.</summary>
    public CommitOutcome Commit(ulong id, RestoringTreesFactory reverse)
    {
        if (!_writable) throw new InvalidOperationException("an INPUT store commits nothing");
        if (Enter() != StoreStatus.Ok) return CommitOutcome.Refused;
        PromoteAt(_meta, id, Claim(), null, reverse, out var outcome);
        return outcome;
    }

    /// <summary>⛔ THE ROLLBACK OF A FILE MARKED UNACKNOWLEDGED (2.2.1.10 region 3; the UNACKNOWLEDGED row of 2.2.1.15): the
    /// COMMIT's slot may be the committed meta the operating environment holds, which the fence would FINISH, so this
    /// ROLLBACK reads page 2 under the mutex instead of entering (an entry would complete the landed COMMIT) — the
    /// reversal again if page 2 still carries transaction <paramref name="id"/> under the PROMOTING flag, then a promotion
    /// of page 2 as it stands (harmless when repeated) — and answers by that promotion's sync: <see cref="StoreStatus.Ok"/>
    /// settles the medium on the rollback (the caller clears the mark). Page 2 without the flag, with the entry gone and no
    /// reversal of this run unit's behind it, is another connector's completion of the landed COMMIT, and the answer is
    /// '30': the medium decides its durability.</summary>
    public StoreStatus RollBackUnacknowledged(ulong id, RestoringTreesFactory reverse)
    {
        bool reversed = _reversalLanded;
        var page = new byte[PageHeader.PageSize];
        if (!TryReadRaw(MetaPage.WorkSlot, page) || MetaPage.Decode(page, MetaPage.WorkSlot) is not { } work)
            return StoreStatus.PermanentError;
        if (Ledger.Load(this, work.LedgerRoot, out var ledger) != PageCheck.Whole) return StoreStatus.PermanentError;
        SetState(work, ledger!);
        _lastSeen = work.Generation;
        SeeMints(work);
        DropCache();
        if (work.Promoting && work.Committing == id)
        {
            if (Retire(work, Claim(), null, reverse) != StoreStatus.Ok) return StoreStatus.PermanentError;
            _reversalLanded = true;
        }
        else if (!reversed) return StoreStatus.PermanentError;
        return PromoteAt(_meta with { Promoting = false }, 0, Claim(), null);
    }

    /// <summary>A COMMIT's reversal statement landed (2.2.1.10 region 3): the transaction it reversed is gone from page 2
    /// by this run unit's own doing, so a later ROLLBACK of the marked file needs only the promotion.</summary>
    private bool _reversalLanded;

    /// <summary>The RETIREMENT statement (2.2.1.6 R5; finding R2-1, R3-2): an ordinary statement at
    /// <paramref name="claim"/> on the base <paramref name="promoted"/>'s generation. The promoted ledger's
    /// <c>released</c> and <c>freed</c> pages are inserted into the FREE tree (path-copied: the FREE-tree pages it
    /// replaces are committed pages, so they are <c>freed</c> in the new ledger), its <c>fresh</c> entries are dropped
    /// (committed pages now), and the promoted ledger's own pages — referenced by the committed slot until the next
    /// promotion — are <c>freed</c> in the new ledger (R4); at a fence after a rejection, the rejected history's
    /// never-committed pages join the FREE tree too (a page the committed FREE tree already holds is held once). A page
    /// past the promoted state's page count never enters the FREE tree: it is reached by nothing and the next growth
    /// reuses it.</summary>
    /// <para>⛔ A COMMIT'S RETIREMENT RETIRES ITS TRANSACTION (2.2.1.10; kb/Work PB3337): when <paramref name="promoted"/>
    /// carries <c>committing</c> = t, the same statement walks t's UNDO tree once and removes t's entry and every holding
    /// the walk lists, R and V alike, and releases the UNDO pages (<see cref="TransactionRetirement"/>) — the restart
    /// rule's completion of a landed COMMIT and R6's fence over a PROMOTION SOURCE included, since both retire through
    /// here. With <paramref name="reverse"/> it is the COMMIT's REVERSAL instead (region 3): the walk re-applies every
    /// before-image of t through the organization's trees, so page 2 holds the records as at the previous COMMIT.</para></summary>
    private StoreStatus Retire(MetaPage promoted, ulong claim, Rejected? rejected, RestoringTreesFactory? reverse = null)
    {
        if (Ledger.Load(this, promoted.LedgerRoot, out var old) != PageCheck.Whole) return StoreStatus.PermanentError;
        IRestoringTrees? restoring = null;
        TransactionRetirement? retirement = null;
        if (promoted.Committing != 0)
        {
            restoring = reverse?.Invoke(this, promoted);
            if (TransactionRetirement.Of(this, promoted, promoted.Committing, restoring is null ? null : restoring.Restore,
                    out retirement) != StoreStatus.Ok)
            {
                foreach (var (tree, _) in restoring?.Edited ?? []) tree.Discard();
                return StoreStatus.PermanentError;
            }
        }
        var transactionTrees = new List<BTree>();
        foreach (var (tree, _) in restoring?.Edited ?? []) transactionTrees.Add(tree);
        if (retirement is not null) transactionTrees.AddRange(retirement.Trees);
        var ownPages = old!.OwnPages;
        var own = ownPages.Select(p => p.Page).ToHashSet();
        var moved = new SortedSet<uint>(old.Pages(LedgerState.Released));
        moved.UnionWith(old.Pages(LedgerState.Freed));
        if (rejected?.Ledger is { } abandoned)
        {
            moved.UnionWith(abandoned.Pages(LedgerState.Fresh));
            moved.UnionWith(abandoned.Pages(LedgerState.Released));
            moved.UnionWith(abandoned.OwnPages.Select(p => p.Page));
        }
        moved.RemoveWhere(p => p < MetaPage.MetaPages || p >= promoted.PageCount || own.Contains(p));
        var ledger = new Ledger(this);
        foreach (var p in ownPages) ledger.Set(p.Page, p.Generation, LedgerState.Freed);
        var free = new PagedTree(this, KeyOrders.Ordinal, promoted.FreeRoot);
        foreach (uint p in moved)
            if (free.Put(KeyOrders.PageKey(p), []) != StoreStatus.Ok) return StoreStatus.PermanentError;
        // A promotion has no '24', and its claim is already taken: it is refused ('30') only if it WRITES a page past the
        // format's last, never for the bound its reservation is sized to (kb/Work PB3396).
        if (Reserve(StatementBound.Of([.. transactionTrees]), ledger, free, promoted.PageCount, BoundaryAt.Take,
                out var reservation) != StoreStatus.Ok)
        {
            foreach (var tree in transactionTrees) tree.Discard();
            return StoreStatus.PermanentError;
        }
        var s = new PageStatement(this, claim, ledger, free, reservation, promoted);
        if (restoring is not null && FlushRestored(restoring, s) != StoreStatus.Ok
            || retirement is not null && retirement.Flush(s) != StoreStatus.Ok)
        {
            foreach (var tree in transactionTrees) tree.Discard();
            return StoreStatus.PermanentError;
        }
        if (!WriteBookkeeping(s, out var freeRoot, out var ledgerRoot)) return StoreStatus.PermanentError;
        var retired = WithMints(s.Meta with
        {
            Generation = claim,
            CommittedGeneration = promoted.Generation,
            Promoting = false,
            // The retirement clears `committing`, in the statement that removed the transaction it names (above).
            Committing = 0,
            FreeRoot = freeRoot,
            LedgerRoot = ledgerRoot,
            PageCount = Math.Max(promoted.PageCount, s.Reservation.GrownTo),
        });
        if (!TryWrite(MetaPage.WorkSlot, retired.Encode(MetaPage.WorkSlot))) return StoreStatus.PermanentError;
        SetState(retired, ledger);
        _lastSeen = retired.Generation;
        _promotionPending = false;
        return StoreStatus.Ok;
    }

    /// <summary>Flush the data trees a rollback restored through <paramref name="s"/> and set their meta roots.</summary>
    internal static StoreStatus FlushRestored(IRestoringTrees restoring, PageStatement s)
    {
        foreach (var (tree, root) in restoring.Edited)
        {
            if (tree.Flush(s, out var pointer) is var flushed && flushed != StoreStatus.Ok) return flushed;
            if (root == IRestoringTrees.PrimeRoot) s.SetPrimeRoot(pointer);
            else s.SetAlternateRoot(root, pointer);
        }
        return StoreStatus.Ok;
    }

    // ── The bookkeeping pages: the FREE tree and the LEDGER, written last from the reservation ──────────────────────

    /// <summary>Write statement <paramref name="s"/>'s FREE tree, when its reservation took FREE pages or a retirement
    /// moved pages into it (path-copied: its new pages are listed <c>fresh</c>, the pages it replaces <c>released</c> or
    /// <c>freed</c> by the ledger's rule), and then its LEDGER, settled and written LAST (R2). Nothing is allocated here:
    /// every page is the next of the reservation.</summary>
    private static bool WriteBookkeeping(PageStatement s, out PagePointer freeRoot, out PagePointer ledgerRoot)
    {
        freeRoot = s.Meta.FreeRoot;
        ledgerRoot = PagePointer.None;
        if (s.FreeTree.HasPendingChanges && s.FreeTree.Flush(s, out freeRoot) != StoreStatus.Ok) return false;
        return s.Ledger.Write(s, out ledgerRoot) == StoreStatus.Ok && !s.Refused;
    }

    /// <summary>A page the work tree stops referencing: <c>released</c> when it was allocated since the base (the ledger
    /// lists it <c>fresh</c>), <c>freed</c> when it is a committed page (R2, R4).</summary>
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

    /// <summary>R2's RESERVATION for a statement of <paramref name="bound"/>: the <c>released</c> pages of
    /// <paramref name="ledger"/> (reusable by a statement later than the one that released them), then one batch of the
    /// lowest pages of the FREE tree <paramref name="free"/> (deleted from it in memory: its pending edit is the
    /// statement's FREE-tree change), then growth from <paramref name="pageCount"/>. The size is settled with the pages
    /// the FREE tree's edit and the ledger's write will take — the ledger's sized by every change the statement makes to
    /// it: each page reserved, each page the statement's trees and the FREE tree's edit stop referencing ('30' for a torn
    /// FREE-tree page). The reservation is the BOUND (an upper bound: the pages a statement really takes are fewer), and
    /// where growth would pass the format's 2^32 pages <paramref name="boundaryAt"/> says which of the two things the
    /// BOUNDARY (2.2.1.9) is: <see cref="BoundaryAt.Reservation"/>, a changing statement's, answered here with nothing
    /// claimed or written, or <see cref="BoundaryAt.Take"/>, a retirement's, whose reservation lists the pages past the
    /// format's last as <see cref="PageOrigin.Beyond"/> and is refused only if the retirement writes one of them.</summary>
    private static StoreStatus Reserve(StatementBound bound, Ledger ledger, BTree free, ulong pageCount, BoundaryAt boundaryAt,
        out Reservation reservation)
    {
        reservation = null!;
        var released = ledger.Pages(LedgerState.Released).ToList();
        var fromFree = new List<uint>();
        bool exhausted = false;
        int need = 0;
        while (true)
        {
            int next = bound.Pages + free.PagesToWrite + ledger.WriteBound(need, bound.Releases + free.Superseded.Count);
            if (next <= need) break;
            need = next;
            int wanted = need - Math.Min(released.Count, need);
            if (!exhausted && fromFree.Count < wanted && TakeLowest(free, wanted - fromFree.Count, fromFree, ref exhausted) != StoreStatus.Ok)
                return StoreStatus.PermanentError;
        }
        var reserved = new List<(uint Page, PageOrigin Origin)>(need);
        foreach (uint p in released.Take(need)) reserved.Add((p, PageOrigin.Released));
        foreach (uint p in fromFree.Take(need - reserved.Count)) reserved.Add((p, PageOrigin.Free));
        if (boundaryAt == BoundaryAt.Reservation && pageCount + (ulong)(need - reserved.Count) > FormatPages) return StoreStatus.Boundary;
        for (ulong p = pageCount; reserved.Count < need; p++)
            reserved.Add(p < FormatPages ? ((uint)p, PageOrigin.Growth) : (Reservation.BeyondPage, PageOrigin.Beyond));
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

    // ── Verifying and holding a meta's structures ───────────────────────────────────────────────────────────────

    /// <summary>What reading a meta's LEDGER tree or verifying its <c>fresh</c> pages found: whole; a page that did not
    /// verify or a body that did not decode (DAMAGED: R6 step 3 rejects it); or a read the medium REFUSED — no verdict on
    /// the page at all, so its OPEN answers '30' and decides nothing from it.</summary>
    private enum Load
    {
        Loaded,
        Damaged,
        Refused,
    }

    private static Load LoadOf(PageCheck check) => check switch
    {
        PageCheck.Whole => Load.Loaded,
        PageCheck.Unreadable => Load.Refused,
        _ => Load.Damaged,
    };

    /// <summary>R6 step 3: every <c>fresh</c> page of a DESCENDANT's ledger verifies against the ledger's generation —
    /// <see cref="Load.Damaged"/> at the first that does not, <see cref="Load.Refused"/> at a read the medium refused.</summary>
    private Load FreshPagesVerify(Ledger ledger)
    {
        var page = new byte[PageHeader.PageSize];
        foreach (var (p, entry) in ledger.Entries)
            if (entry.State == LedgerState.Fresh && Read(new PagePointer(p, entry.Generation), page) is var check
                && check != PageCheck.Whole)
                return LoadOf(check);
        return Load.Loaded;
    }

    private void SetState(MetaPage meta, Ledger ledger)
    {
        _meta = meta;
        _ledger = ledger;
    }

    private bool TryReadSlots(out MetaPage? a, out MetaPage? b)
    {
        a = b = null;
        var page = new byte[PageHeader.PageSize];
        if (!TryReadRaw(MetaPage.SlotA, page)) return false;
        a = MetaPage.Decode(page, MetaPage.SlotA);
        if (!TryReadRaw(MetaPage.SlotB, page)) return false;
        b = MetaPage.Decode(page, MetaPage.SlotB);
        return true;
    }

    // ── The mints ───────────────────────────────────────────────────────────────────────────────────────────────

    private void SeeMints(MetaPage m)
    {
        _stampMint = Math.Max(_stampMint, Math.Max(m.StampMint, m.Generation));
        _releaseMint = Math.Max(_releaseMint, m.ReleaseMint);
        _transactionMint = Math.Max(_transactionMint, m.TransactionMint);
    }

    /// <summary>The next claim: one above the highest of the generation last seen, page 2's mint as last read and this
    /// store's own last claim (2.2.1.7).</summary>
    private ulong NextClaim() => Math.Max(_lastSeen, _stampMint) + 1;

    private ulong Claim() => _stampMint = NextClaim();

    /// <summary><paramref name="m"/> carrying the store's mints: every page 2 the store writes is written from its
    /// memory, so no mint on page 2 ever decreases.</summary>
    private MetaPage WithMints(MetaPage m) => m with
    {
        StampMint = Math.Max(m.StampMint, _stampMint),
        ReleaseMint = Math.Max(m.ReleaseMint, _releaseMint),
        TransactionMint = Math.Max(m.TransactionMint, _transactionMint),
    };

    // ── The medium, every refusal answered ──────────────────────────────────────────────────────────────────────

    private static bool IsRefusal(Exception e) => e is IOException or UnauthorizedAccessException;

    /// <summary>What the last refused write answers at a changing statement: the boundary when the host said the file
    /// cannot grow further (2.2.1.9), else '30'.</summary>
    private StoreStatus _lastRefusal = StoreStatus.PermanentError;

    private bool TryReadRaw(uint page, Span<byte> into)
    {
        try
        {
            _medium.Read(page, into);
            _reads++;
            return true;
        }
        catch (Exception e) when (IsRefusal(e)) { return false; }
    }

    private bool TryWrite(uint page, byte[] bytes)
    {
        try
        {
            _medium.Write(page, bytes);
            _writes++;
            if (page >= MetaPage.MetaPages) _cache.Put(page, bytes);   // a page this store wrote is the page it reads
            return true;
        }
        catch (Exception e) when (IsRefusal(e))
        {
            _lastRefusal = e is MediumSizeLimitException ? StoreStatus.Boundary : StoreStatus.PermanentError;
            return false;
        }
    }

    private bool TrySync()
    {
        try
        {
            _medium.Sync();
            _syncs++;
            return true;
        }
        catch (Exception e) when (IsRefusal(e)) { return false; }
    }
}

/// <summary>When a reservation meets the format's last page (2.2.1.9): the changing statement's BOUNDARY is at its
/// reservation, before its claim, and a retirement (a promotion, an OPEN's fence: no '24', its claim already taken) is
/// refused only at the page it writes past the end (<see cref="PageOrigin.Beyond"/>).</summary>
internal enum BoundaryAt
{
    /// <summary>The reservation is refused when its bound passes the format's last page.</summary>
    Reservation,

    /// <summary>The reservation lists the pages past the format's last as <see cref="PageOrigin.Beyond"/>.</summary>
    Take,
}

/// <summary>Where a reserved page came from (R2's order).</summary>
internal enum PageOrigin
{
    /// <summary>A <c>released</c> page of the ledger.</summary>
    Released,

    /// <summary>A page of the FREE set.</summary>
    Free,

    /// <summary>A page at or past the page count: the file grows.</summary>
    Growth,

    /// <summary>A page the format has no number for (past its 2^32 pages; <see cref="BoundaryAt.Take"/>): the bound's
    /// slack beyond the last page. It is never written: taking it is the boundary (<see cref="Reservation.TryTake"/>).</summary>
    Beyond,
}

/// <summary>A statement's RESERVATION (R2): its pages, taken in order; what is left at the end is recorded, never lost.</summary>
internal sealed class Reservation(List<(uint Page, PageOrigin Origin)> pages, ulong pageCount)
{
    private int _next;

    /// <summary>How many reserved pages have been taken.</summary>
    public int Position => _next;

    /// <summary>The number a <see cref="PageOrigin.Beyond"/> entry carries: page 0 is a meta page, which no reservation
    /// ever lists, and the ledger never lists it either.</summary>
    public const uint BeyondPage = 0;

    /// <summary>Take the next reserved page into <paramref name="page"/>: false (taking nothing) when it is a
    /// <see cref="PageOrigin.Beyond"/> one — the retirement writes past the format's last page; a statement past its
    /// reservation is a caller defect.</summary>
    public bool TryTake(out uint page)
    {
        if (_next >= pages.Count) throw new InvalidOperationException("the statement wrote more pages than it reserved");
        var (number, origin) = pages[_next];
        page = number;
        if (origin == PageOrigin.Beyond) return false;
        _next++;
        return true;
    }

    /// <summary>The pages not taken yet, in the order they will be taken.</summary>
    public List<(uint Page, PageOrigin Origin)> Remaining() => pages.GetRange(_next, pages.Count - _next);

    /// <summary>The page count after the pages taken so far: one past the highest grown page used.</summary>
    public ulong GrownTo => pages.Take(_next).Where(p => p.Origin == PageOrigin.Growth)
        .Select(p => (ulong)p.Page + 1).DefaultIfEmpty(pageCount).Max();
}

/// <summary>What a changing statement's reservation is sized to (2.2.1.6 R2): <see cref="Pages"/>, the pages it writes
/// itself, and <see cref="Releases"/>, the pages it stops referencing — each a change to the LEDGER (<c>released</c> or
/// <c>freed</c>, R2, R4), so a statement that drops a long overflow chain needs ledger pages for every page of it.</summary>
internal readonly record struct StatementBound(int Pages, int Releases)
{
    /// <summary>The bound of the pending edits of <paramref name="trees"/>: every page their flushes will write and every
    /// page their edits superseded (both known before the statement begins, <see cref="BTree"/>).</summary>
    public static StatementBound Of(params ReadOnlySpan<BTree> trees)
    {
        int pages = 0, releases = 0;
        foreach (var tree in trees)
        {
            pages += tree.PagesToWrite;
            releases += tree.Superseded.Count;
        }
        return new StatementBound(pages, releases);
    }
}

/// <summary>One statement that changes the file (2.2.1.6): it writes its pages from its reservation, stamped with its
/// claimed generation, releases the pages its trees stop referencing, sets its roots, and completes with page 2 LAST.
/// A refused write makes every later write a no-op and the completion answer that refusal ('30', or the boundary when the
/// host said the file cannot grow further); nothing the statement did is reachable (R1). It is the
/// <see cref="IPageSink"/> its trees flush through.</summary>
internal sealed class PageStatement : IPageSink
{
    private readonly PagedFile _store;
    private MetaPage _meta;

    internal PageStatement(PagedFile store, ulong generation, Ledger ledger, BTree freeTree, Reservation reservation, MetaPage meta)
    {
        _store = store;
        Generation = generation;
        Ledger = ledger;
        FreeTree = freeTree;
        Reservation = reservation;
        _meta = meta;
    }

    /// <summary>The statement's claimed generation: the stamp of every page it writes.</summary>
    public ulong Generation { get; }

    /// <summary>Whether the medium refused one of the statement's writes.</summary>
    public bool Refused => Refusal != StoreStatus.Ok;

    /// <summary>What the first refused write answered (<see cref="StoreStatus.Ok"/> while none was).</summary>
    public StoreStatus Refusal { get; private set; } = StoreStatus.Ok;

    internal Ledger Ledger { get; }

    /// <summary>The FREE tree, with the reservation's batch deleted from it (a pending edit the completion flushes).</summary>
    internal BTree FreeTree { get; }

    internal Reservation Reservation { get; }

    internal MetaPage Meta => _meta;

    /// <summary>Write a new page from the reservation, stamped with the statement's generation and listed <c>fresh</c>;
    /// the POINTER to it (none once the statement has been refused). A body longer than <see cref="PageHeader.BodyBytes"/>
    /// is the caller's defect and is refused loudly, never cut to fit.</summary>
    public PagePointer Write(PageKind kind, ReadOnlySpan<byte> body, byte flags = 0, ushort entries = 0, uint next = 0,
        TreeMarks marks = default) =>
        Write(kind, body, flags, entries, next, marks, listed: true);

    /// <summary>Write one of the LEDGER's own pages, which the ledger never lists (R2).</summary>
    internal PagePointer WriteUnlisted(PageKind kind, ReadOnlySpan<byte> body, byte flags, ushort entries, uint next, TreeMarks marks) =>
        Write(kind, body, flags, entries, next, marks, listed: false);

    private PagePointer Write(PageKind kind, ReadOnlySpan<byte> body, byte flags, ushort entries, uint next, TreeMarks marks, bool listed)
    {
        if (body.Length > PageHeader.BodyBytes)
            throw new ArgumentException($"a page body holds {PageHeader.BodyBytes} bytes, not {body.Length}", nameof(body));
        if (Refused) return PagePointer.None;
        if (!Reservation.TryTake(out uint page))
        {
            Refusal = StoreStatus.Boundary;   // the retirement's last page is past the format's (2.2.1.9)
            return PagePointer.None;
        }
        var bytes = new byte[PageHeader.PageSize];
        new PageHeader(kind, flags, entries, Generation, page, next, marks).Encode(bytes);
        body.CopyTo(bytes.AsSpan(PageHeader.Bytes));
        PageHeader.Seal(bytes);
        if (_store.WritePage(page, bytes) is var written && written != StoreStatus.Ok)
        {
            Refusal = written;
            return PagePointer.None;
        }
        if (listed) Ledger.Set(page, Generation, LedgerState.Fresh);
        return new PagePointer(page, Generation);
    }

    /// <summary>A page the work tree no longer references (R2: <c>released</c> or <c>freed</c>).</summary>
    public void Release(PagePointer pointer)
    {
        if (!Refused) PagedFile.Supersede(Ledger, pointer);
    }

    /// <summary>The prime (relative: record-number) tree's new root.</summary>
    public void SetPrimeRoot(PagePointer root) => _meta = _meta with { PrimeRoot = root };

    /// <summary>Alternate key <paramref name="alternate"/>'s tree's new root.</summary>
    public void SetAlternateRoot(int alternate, PagePointer root)
    {
        var roots = _meta.AlternateRoots.ToArray();
        roots[alternate] = root;
        _meta = _meta with { AlternateRoots = roots };
    }

    /// <summary>The TRANSACTIONS tree's new root (2.2.1.10).</summary>
    public void SetTransactionsRoot(PagePointer root) => _meta = _meta with { TransactionsRoot = root };

    /// <summary>The HOLDINGS tree's new root (2.2.1.10).</summary>
    public void SetHoldingsRoot(PagePointer root) => _meta = _meta with { HoldingsRoot = root };

    /// <summary>Write the statement's bookkeeping pages and page 2, last.</summary>
    public StoreStatus Complete() => _store.Complete(this);

    /// <summary>End the statement without completing it (its caller met a torn read): page 2 still names the previous
    /// statement, and the claim stays raised.</summary>
    public void Abandon() => _store.End(this);
}
