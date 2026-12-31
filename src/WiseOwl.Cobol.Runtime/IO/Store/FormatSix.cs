// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>Version 6 of the paged format, which has no log: two committed meta slots and a work slot that names the state after every statement. Its tree pages are the ones of
/// today, so an OPEN INPUT reads such a file as it is, and the first OPEN that may write gives it the form of today in place (<see cref="Convert"/>). Nothing here
/// writes that version.</summary>
internal static class FormatSix
{
    /// <summary>The version, the byte after the magic.</summary>
    public const byte Version = 6;

    /// <summary>The page of the work slot, and the number of meta pages.</summary>
    private const uint WorkSlot = 2, MetaPages = 3;

    /// <summary>Above every number a page of this version can have over its committed meta's: a claim lies within 4 096 of it, and a fence as far again.</summary>
    private const ulong AboveEveryStamp = 1ul << 20;

    private const int GenerationOffset = 52;
    private const int ReleaseMintOffset = 60;
    private const int PageCountOffset = 68;
    private const int TransactionMintOffset = 76;
    private const int PrimeRootOffset = 84;
    private const int TransactionsRootOffset = 120;
    private const int CommittedGenerationOffset = 132;
    private const int KeysOffset = 169;

    /// <summary>What a meta page of version 6 says, as far as it is still of use.</summary>
    private sealed record Meta(StoreKind Kind, ulong Generation, ulong Committed, ulong PageCount, ulong ReleaseMint, ulong TransactionMint, PagePointer PrimeRoot,
        PagePointer TransactionsRoot, IReadOnlyList<PagePointer> AlternateRoots)
    {
        /// <summary>Whether both lead to the same records.</summary>
        public bool HasTreesOf(Meta other) =>
            PrimeRoot == other.PrimeRoot && TransactionsRoot == other.TransactionsRoot && AlternateRoots.SequenceEqual(other.AlternateRoots);
    }

    private static Meta? Decode(ReadOnlySpan<byte> page, uint self)
    {
        if (MetaPage.VersionOf(page) != Version || !PageHeader.ChecksumHolds(page)) return null;
        var header = PageHeader.Decode(page);
        if (header.Kind != PageKind.Meta || header.Self != self || MetaPage.DecodeKind(page, KeysOffset, out var alternates) is not { } kind) return null;
        return new Meta(kind,
            BinaryPrimitives.ReadUInt64LittleEndian(page[GenerationOffset..]),
            BinaryPrimitives.ReadUInt64LittleEndian(page[CommittedGenerationOffset..]),
            BinaryPrimitives.ReadUInt64LittleEndian(page[PageCountOffset..]),
            BinaryPrimitives.ReadUInt64LittleEndian(page[ReleaseMintOffset..]),
            BinaryPrimitives.ReadUInt64LittleEndian(page[TransactionMintOffset..]),
            PagePointer.Read(page[PrimeRootOffset..]),
            PagePointer.Read(page[TransactionsRootOffset..]),
            alternates);
    }

    private static Meta? Committed(MetaSlots slots, out uint slot)
    {
        var (a, b) = (Decode(slots.Page(MetaPage.SlotA), MetaPage.SlotA), Decode(slots.Page(MetaPage.SlotB), MetaPage.SlotB));
        slot = a is null || b is not null && b.Generation > a.Generation ? MetaPage.SlotB : MetaPage.SlotA;
        return slot == MetaPage.SlotA ? a : b;
    }

    /// <summary>What the store is; null when the file has no meta of this version.</summary>
    public static StoreKind? KindOf(MetaSlots slots) =>
        (Committed(slots, out _) ?? Decode(slots.Page(WorkSlot), WorkSlot))?.Kind;

    /// <summary>The state of the file: the work slot's when it is of the newest committed meta, or a newer one that is lost, and every page it leads to verifies; else the committed
    /// one's, unless the work slot is unreadable and there are pages later than the committed meta: then records were answered that nothing names any more.</summary>
    private static StoreStatus StateOf(PageIo io, MetaSlots slots, StoreOrders orders, out Meta? state)
    {
        state = null;
        var committed = Committed(slots, out _);
        var work = Decode(slots.Page(WorkSlot), WorkSlot);
        if (work is not null && (committed is null || work.Committed >= committed.Generation) && (committed is null || !work.HasTreesOf(committed)))
        {
            if (Verifies(io, slots, orders, work)) state = work;
            else if (committed is null || work.Committed > committed.Generation) return StoreStatus.PermanentError;
        }
        state ??= committed;
        if (state is null) return StoreStatus.PermanentError;
        if (work is null && HoldsPageAbove(io, slots.Length, state.Generation + 1)) return StoreStatus.PermanentError;
        return state.TransactionsRoot.IsNone ? StoreStatus.Ok : StoreStatus.UnfinishedTransaction;
    }

    private static bool Verifies(PageIo io, MetaSlots slots, StoreOrders orders, Meta state)
    {
        try
        {
            Reach(io, slots, orders, state, static _ => { });
            return true;
        }
        catch (TornPage) { return false; }
    }

    private static void Reach(PageIo io, MetaSlots slots, StoreOrders orders, Meta state, Action<PagePointer> visit)
    {
        var file = PagedFile.Over(io, orders, AsToday(slots, state));
        file.Tree(TreeId.Prime).Reach(visit);
        // The pages of a tree are found without its order.
        foreach (var root in state.AlternateRoots) new BTree(file, KeyOrders.Ordinal, root).Reach(visit);
    }

    private static bool HoldsPageAbove(PageIo io, long length, ulong generation)
    {
        var page = new byte[PageHeader.PageSize];
        for (uint p = MetaPages; (long)p * PageHeader.PageSize < length; p++)
        {
            if (!io.TryReadRaw(p, page)) return true;
            if (!page.AsSpan().ContainsAnyExcept((byte)0)) continue;
            if (!PageHeader.ChecksumHolds(page) || PageHeader.Decode(page) is var header && (header.Self != p || header.Generation > generation)) return true;
        }
        return false;
    }

    /// <summary><paramref name="state"/> as a meta of today: numbered 0, with no log.</summary>
    private static MetaPage AsToday(MetaSlots slots, Meta state) => new(state.Kind, Guid.Empty, 0, (ulong)(slots.Length / PageHeader.PageSize), state.ReleaseMint,
        state.TransactionMint, state.PrimeRoot, PagePointer.None, PagePointer.None, PagePointer.None, PagePointer.None, PagePointer.None, PagePointer.None,
        LogState.None, state.AlternateRoots);

    /// <summary>The file's state as a meta of today, for an OPEN that writes nothing. <see cref="StoreStatus.UnfinishedTransaction"/> when a transaction is open in it: its before-images are in
    /// a form no build of today reads.</summary>
    public static StoreStatus Read(PageIo io, MetaSlots slots, StoreOrders orders, out MetaPage? meta)
    {
        var status = StateOf(io, slots, orders, out var state);
        meta = status == StoreStatus.Ok ? AsToday(slots, state!) : null;
        return status;
    }

    /// <summary>Give the file the form of today, in place. The records of an indexed file stay on their pages; those of a relative file get slots (<see cref="FormatSixRecords"/>), beside the pages of the
    /// old tree. An interruption at any point leaves the file one of version 6 or one of today: nothing is written on a page the old state needs before the new meta is durable.
    /// Whoever writes last counts: a meta of today is taken before any of version 6.</summary>
    public static StoreStatus Convert(PageIo io, MetaSlots slots, StoreOrders orders)
    {
        var status = StateOf(io, slots, orders, out var state);
        if (status != StoreStatus.Ok) return status;
        if (!TryMendWorkSlot(io, slots)) return StoreStatus.PermanentError;
        var used = new List<PageRun>();
        try { Reach(io, slots, orders, state!, page => used.Add(new PageRun(page.Page, 1))); }
        catch (TornPage) { return StoreStatus.PermanentError; }

        // The pages the trees are not on are free, but for the work slot, which is the newest state until the new meta stands: it is given up like a page of a tree.
        ulong end = (ulong)((slots.Length + PageHeader.PageSize - 1) / PageHeader.PageSize);
        var given = new PageSet();
        given.Add([new PageRun(WorkSlot, 1)]);
        ulong generation = Math.Max(state!.Generation, state.Committed) + AboveEveryStamp;
        var made = AsToday(slots, state) with { StoreId = Guid.NewGuid(), Generation = generation };
        if (state.Kind.File is { Organization: FixedFileAttributes.Relative } attributes)
        {
            made = made with { Kind = StoreKind.ToCreate(attributes), PrimeRoot = PagePointer.None, Slots = new SlotState(PagePointer.None, default, 0, []) };
            var records = new FormatSixRecords(io, PagedFile.Over(io, orders, AsToday(slots, state)).Tree(TreeId.Prime), PagedFile.Over(io, orders, made), generation, Free(end, used), end);
            status = records.Run();
            if (status != StoreStatus.Ok) return status;
            made = made with { PrimeRoot = records.Extents, Slots = made.Slots! with { LongFrames = records.LongFrames } };
            end = records.End;
            given.Add(used);
            var file = PagedFile.Over(io, orders, made);
            try
            {
                foreach (byte tree in (byte[])[TreeId.Prime, TreeId.LongFrames]) file.Tree(tree).Reach(page => used.Add(new PageRun(page.Page, 1)));
                file.Slots!.Reach(used.Add);
            }
            catch (TornPage) { return StoreStatus.PermanentError; }
        }

        var free = Free(end, used);
        int pendingPages = FreeList.PagesFor(given.Runs), listPages = FreeList.PagesFor(free.Runs + 1) + 1;
        ulong first = end + (ulong)(pendingPages + listPages), before = end;
        end = first + StatementLog.FirstPages;
        if (end > PagedFile.FormatPages) return StoreStatus.PermanentError;
        if (!io.TryAllocate((long)end * PageHeader.PageSize)) return io.LastRefusal;
        free.AddBetween(before, first, []);
        var checkpoint = new Checkpoint(generation, free);
        var pages = new List<PagePointer>();
        var pending = FreeList.Write(checkpoint, pendingPages, () => given, pages);
        var list = FreeList.Write(checkpoint, listPages, () => free.Copy(), pages);
        var log = new StatementLog(io);
        var segment = new LogSegment((uint)first, StatementLog.FirstPages);
        log.Create(segment, made.StoreId);
        if (!checkpoint.Write(io)) return StoreStatus.PermanentError;
        made = made with { PageCount = end, FreeList = list, PendingList = pending, Log = log.StateFrom(segment, []) };
        if (made.Slots is { } of) made = made with { Slots = of with { From = made.Log.Start, Lead = made.Log.Lead } };
        _ = Committed(slots, out uint keeps);
        uint other = MetaPage.SlotA + MetaPage.SlotB - keeps;
        // The new meta beside the old one, and durable before a checkpoint writes over anything the old one needs.
        if (!io.TrySync() || !io.TryWrite(other, made.Encode(other)) || !io.TrySync()) return StoreStatus.PermanentError;
        return StoreStatus.Ok;
    }

    /// <summary>The pages before <paramref name="end"/> that are neither a meta's nor in <paramref name="used"/>.</summary>
    private static PageSet Free(ulong end, List<PageRun> used)
    {
        var free = new PageSet();
        free.AddBetween(MetaPages, end, []);
        free.Remove(used);
        return free;
    }

    /// <summary>A work slot that cannot be read says that records may be lost, and <see cref="StateOf"/> asks every page of the file whether they are. The pages a conversion writes would answer that they
    /// are, when it is interrupted. So once the question is answered well, the slot gets the committed state, before anything else is written. False when the medium refused.</summary>
    private static bool TryMendWorkSlot(PageIo io, MetaSlots slots)
    {
        if (Decode(slots.Page(WorkSlot), WorkSlot) is not null || Committed(slots, out uint committed) is not { } state) return true;
        byte[] page = slots.Page(committed).ToArray();
        (PageHeader.Decode(page) with { Self = WorkSlot }).Encode(page);
        BinaryPrimitives.WriteUInt64LittleEndian(page.AsSpan(CommittedGenerationOffset), state.Generation);
        PageHeader.Seal(page);
        return io.TryWrite(WorkSlot, page) && io.TrySync();
    }
}
