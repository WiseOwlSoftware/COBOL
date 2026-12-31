// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>How a store comes to be:
/// the creation of an empty store, with its undo, and the OPEN of an existing one, with its adoption rule and, through a
/// writable handle, its fence. Each answers the <see cref="PagedFile"/> it made; <see cref="PagedFile.Create"/> and
/// <see cref="PagedFile.Open"/> are the store's entries for them.</summary>
internal static class StoreOpening
{
    /// <summary><c>OPEN OUTPUT</c>'s creation (§2023:14.9.27.4 GR18, <i>"After the creation of the file, the file contains no
    /// records"</i>), a promotion of the empty store with one durable write that decides it:
    /// the three meta pages are read (kept to undo a refusal) and the empty store's generation N is placed above every
    /// stamp the previous store can have issued (the same bound the OPEN's fence uses); the empty meta at N is written into the slot that
    /// does not hold the previous store's committed meta and synced (the commit point) then page 2 (synced too over a file longer
    /// than the meta pages), the other slot (in a file of no bytes: page 2, synced, then the slots), the one truncation to three pages, and a sync. A death before the commit write was handed over leaves the previous file;
    /// after it, the empty store. A refusal is §2023:14.9.27.4 GR25's unsuccessful OPEN, <i>"the file is not affected"</i>: the
    /// pages written so far get their previous bytes back and the file its previous length IN BYTES, a previous file need
    /// not be a whole number of pages (a format-5 whole store, any foreign file), then one more sync ('30').
    /// <para><paramref name="replaced"/> Says whether the file is still the previous one, whatever the status:
    /// false only when nothing was written or every page written got its previous bytes back and the
    /// length its previous value (the undo's own sync refused leaves those bytes what every reader reads, the medium's state
    /// unknown as at every refused sync); true when the creation landed ('00', <paramref name="store"/> the created store), when
    /// the final sync after the truncation was refused (nothing left to undo, '30'), and when the medium refused the UNDO too,
    /// then the file is neither the previous store nor certainly the created one ('30'; the next OPEN's adoption rule decides
    /// what it adopts: the empty store at N while the commit slot holds it). A caller that keeps state over the previous store (a CLOSE under
    /// commit control's, <c>KeyedConnector.Recreate</c>) ends it exactly when this is true.</para></summary>
    public static StoreStatus Create(IPageMedium medium, StoreKind kind, bool coherent, IKeyOrder holdingsOrder,
        out PagedFile? store, out bool replaced, int cachePages)
    {
        if (!kind.Fits)
            throw new ArgumentException("the key descriptors exceed the meta page; the OPEN refuses the declaration first", nameof(kind));
        store = null;
        replaced = false;
        var io = new PageIo(medium, cachePages);
        var creator = new PagedFile(io, writable: true, coherent, holdingsOrder, MetaPage.Empty(kind));
        if (!io.TryLength(out long length)) return StoreStatus.PermanentError;
        var before = new byte[MetaPage.MetaPages][];
        var previous = new MetaPage?[MetaPage.MetaPages];
        for (uint p = 0; p < MetaPage.MetaPages; p++)
        {
            before[p] = new byte[PageHeader.PageSize];
            if (!io.TryReadRaw(p, before[p])) return StoreStatus.PermanentError;
            previous[p] = MetaPage.Decode(before[p], p);
        }
        ulong n = previous.OfType<MetaPage>()
            .Select(m => Math.Max(m.Generation + PagedFile.GenerationCeiling + 1, m.StampMint + 1)).DefaultIfEmpty(0ul).Max();
        var meta = MetaPage.Empty(kind) with { Generation = n, CommittedGeneration = n, StampMint = n };
        uint target = MetaPage.Committed(previous[MetaPage.SlotA], previous[MetaPage.SlotB]) is { Slot: MetaPage.SlotA }
            ? MetaPage.SlotB : MetaPage.SlotA;
        var written = new List<uint>((int)MetaPage.MetaPages);
        uint other = target == MetaPage.SlotA ? MetaPage.SlotB : MetaPage.SlotA;
        // In a file of no bytes page 2 is the first write, and the commit point: the file has the length of a store at once, and
        // two blank slots before an empty page 2 are what no file cut short holds, so an interrupted creation is still the empty store
        // (MetaSlots) where a file cut short is '30'.
        uint[] order = length == 0 ? [MetaPage.WorkSlot, target, other] : [target, MetaPage.WorkSlot, other];
        foreach (uint p in order)
        {
            if (!io.TryWrite(p, meta.Encode(p))) return UndoCreation(io, written, before, length, out replaced);
            written.Add(p);
            // The commit point; and over a file that holds more than the meta pages, page 2 before the other slot: an interruption
            // then leaves at most one meta page unreadable, which is what tells it from damage (MetaSlots).
            bool settles = p == order[0] || p == MetaPage.WorkSlot && length > MetaPage.MetaPages * (long)PageHeader.PageSize;
            if (settles && !io.TrySync()) return UndoCreation(io, written, before, length, out replaced);
        }
        if (!io.TrySetLength(MetaPage.MetaPages * (long)PageHeader.PageSize))
            return UndoCreation(io, written, before, length, out replaced);
        // Past the truncation the file is the created store, durable or not: nothing is left to undo, so a refused final sync
        // answers '30' with the file replaced (the medium's state unknown).
        replaced = true;
        if (!io.TrySync()) return StoreStatus.PermanentError;
        creator.Meta = meta;
        creator.Mints.LastSeen = n;
        creator.Mints.See(meta);
        creator.Adoption = new Adoption(WorkSlotClass.Descendant, WorkAdopted: true, Fenced: false);
        store = creator;
        return StoreStatus.Ok;
    }

    /// <summary>A refused creation (§2023:14.9.27.4 GR25, <i>"the file is not affected"</i>): every meta page it wrote that held
    /// previous bytes gets them back, newest first (a page the previous file held only part of too, its tail read as
    /// zeros and cut off again) then a file shorter than three pages its previous <paramref name="length"/> in BYTES, and
    /// one sync; '30' whatever the medium then does. A refused write does not stop the undo: the pages after it still go
    /// back, so the commit slot is the previous file's again wherever the medium lets it be. <paramref name="replaced"/> is
    /// true when any of it was refused: the file is then not the previous one (<see cref="Create"/>).</summary>
    private static StoreStatus UndoCreation(PageIo io, List<uint> written, byte[][] before, long length, out bool replaced)
    {
        replaced = false;
        for (int i = written.Count - 1; i >= 0; i--)
            if ((long)written[i] * PageHeader.PageSize < length && !io.TryWrite(written[i], before[written[i]]))
                replaced = true;
        if (written.Count > 0 && length < MetaPage.MetaPages * (long)PageHeader.PageSize && !io.TrySetLength(length))
            replaced = true;
        if (written.Count > 0) io.TrySync();
        return StoreStatus.PermanentError;
    }

    /// <summary>OPEN an existing store: the adoption rule, run by the caller under the store mutex, and through
    /// a writable handle its fence. Pages 0, 1 and 2 are read and validated; the committed meta C is the valid committed
    /// slot with the higher generation G, or page 2 standing in for a newer slot that is lost (<see cref="MetaSlots.Basis"/>;
    /// '30' when the three pages name no state, nothing written); the work slot is a DESCENDANT
    /// (base G), the promotion source (base below G, generation G) or foreign; a DESCENDANT whose every <c>fresh</c> page
    /// verifies is adopted, anything else gives C. A writable store then promotes the adopted meta at
    /// F = G + 4 097, or one above the highest claim seen if that is greater (above every stamp a history based on G can have
    /// issued), with its retirement, which also reclaims
    /// a rejected DESCENDANT's readable ledger; an INPUT store adopts in memory and writes nothing.
    /// <para>A store of the other family is not adopted: <paramref name="messageStore"/>
    /// says which family the caller opens (the message control system's <c>M</c> store, or a keyed file's <c>R</c> or <c>I</c>
    /// one), and a committed slot of the other is '30' with nothing written, so a keyed file someone put at <c>mcs.store</c> is
    /// refused rather than misread, and a message store is never adopted by a keyed connector.</para></summary>
    public static StoreStatus Open(IPageMedium medium, bool writable, bool coherent, IKeyOrder holdingsOrder, out PagedFile? store,
        int cachePages, bool messageStore)
    {
        store = null;
        var io = new PageIo(medium, cachePages);
        var pages = new byte[MetaPage.MetaPages][];
        for (uint p = 0; p < MetaPage.MetaPages; p++)
        {
            pages[p] = new byte[PageHeader.PageSize];
            if (!io.TryReadRaw(p, pages[p])) return StoreStatus.PermanentError;
        }
        // The adoption rule's first step, naming the committed meta (MetaSlots): a store whose newest committed slot is lost is opened from page 2, never from the older slot,
        // and one with two of its three meta pages unreadable is '30'.
        var slots = MetaSlots.Of(pages);
        var work = slots.Work;
        if (slots.Basis(io.HoldsWorkAbove, out bool workStandsIn) is not { } committed) return StoreStatus.PermanentError;
        if (committed.Kind.IsMessage != messageStore) return StoreStatus.PermanentError;
        var opened = new PagedFile(io, writable, coherent, holdingsOrder, committed);
        ulong g = workStandsIn ? committed.CommittedGeneration : committed.Generation;
        var workClass = work is null || work.Kind.Conflicts(committed.Kind) ? WorkSlotClass.Foreign
            : work.CommittedGeneration == g ? WorkSlotClass.Descendant
            : work.CommittedGeneration < g && work.Generation == g ? WorkSlotClass.PromotionSource
            : WorkSlotClass.Foreign;

        var adopted = committed;
        Ledger? adoptedLedger = null;
        RejectedDescendant? rejected = null;
        if (workClass == WorkSlotClass.Descendant)
        {
            // A refused read is no verdict on the work slot (only what fails to verify is rejected): '30', nothing written.
            var load = LoadOf(Ledger.Load(opened, work!.LedgerRoot, out var ledger));
            if (load == Load.Loaded) load = FreshPagesVerify(io, ledger!);
            // Page 2 standing in for a lost slot has no other state to fall back on: the older slot is an older store.
            if (load == Load.Refused || workStandsIn && load != Load.Loaded) return StoreStatus.PermanentError;
            if (load == Load.Loaded) (adopted, adoptedLedger) = (work, ledger);
            else rejected = new RejectedDescendant(ledger);
        }
        if (adoptedLedger is null && Ledger.Load(opened, adopted.LedgerRoot, out adoptedLedger) != PageCheck.Whole)
            return StoreStatus.PermanentError;
        opened.SetState(adopted, adoptedLedger!);
        opened.Mints.LastSeen = work?.Generation ?? 0;
        opened.Mints.See(committed);
        if (work is not null) opened.Mints.See(work);
        bool workAdopted = ReferenceEquals(adopted, work);
        ulong landed = !workAdopted || !workStandsIn && work!.RepeatsTheCommitOf(committed) ? committed.Committing : 0;
        if (writable)
        {
            ulong fence = Math.Max(g + PagedFile.GenerationCeiling + 1, opened.Mints.Stamp + 1);
            if (opened.Promotion.PromoteAt(adopted, landed, fence, rejected) != StoreStatus.Ok) return StoreStatus.PermanentError;
        }
        opened.Adoption = new Adoption(workClass, workAdopted, Fenced: writable) { Landed = landed };
        store = opened;
        return StoreStatus.Ok;
    }

    /// <summary>What reading a meta's ledger tree or verifying its <c>fresh</c> pages found: whole; a page that did not
    /// verify or a body that did not decode (damaged: the adoption rule rejects it); or a read the medium refused, no verdict on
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

    /// <summary>The check before a DESCENDANT is adopted: every <c>fresh</c> page of its ledger verifies against the ledger's generation,
    /// <see cref="Load.Damaged"/> at the first that does not, <see cref="Load.Refused"/> at a read the medium refused.</summary>
    private static Load FreshPagesVerify(PageIo io, Ledger ledger)
    {
        var page = new byte[PageHeader.PageSize];
        foreach (var (p, entry) in ledger.Entries)
            if (entry.State == LedgerState.Fresh && io.Read(new PagePointer(p, entry.Generation), page) is var check
                && check != PageCheck.Whole)
                return LoadOf(check);
        return Load.Loaded;
    }
}
