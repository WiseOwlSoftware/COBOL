// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>The state of a page the ledger lists.</summary>
internal enum LedgerState : byte
{
    /// <summary>Allocated since the committed generation and referenced by the work tree.</summary>
    Fresh = 1,

    /// <summary>Allocated since the committed generation and unreferenced: reusable by any later statement
    /// than the one that released it.</summary>
    Released = 2,

    /// <summary>A committed page released since the committed generation: QUARANTINED until the promotion that makes
    /// its freeing durable, because the committed slot still references it.</summary>
    Freed = 3,
}

/// <summary>One page's ledger entry: the generation of its last write and its state.</summary>
internal readonly record struct LedgerEntry(ulong Generation, LedgerState State);

/// <summary>The generation ledger: every page allocated since the committed generation (the work meta's
/// base), with the generation of its last write and its <see cref="LedgerState"/>, plus the committed pages released
/// since (<see cref="LedgerState.Freed"/>), held as a <see cref="ResidentTree"/> of the engine (page number, 4 bytes
/// big-endian → generation (8) and state (1)), path-copied by every statement like every tree, its root in the work meta.
/// <para><b>It does not list its own pages</b>: they are verified through their stamped pointers when it is read. So the
/// pages its own write takes and supersedes change what it holds, and <see cref="Write"/> settles that before it writes a
/// page: the pages it supersedes are <c>released</c> (they were allocated since the base), a reserved page it takes for
/// itself leaves the list, and a reserved FREE page nobody took is <c>released</c>, never lost, repeated until nothing
/// moves, with the tree's rebalancing off so that its page count only grows and the settling ends. A tree rewrites
/// only the changed paths, where a plain chain of pages would rewrite the whole list at every statement.</para>
/// <para><b>A statement never copies the list.</b> The tree is the list, and a statement's ledger (<see cref="Fork"/>) shares its nodes. What the
/// statement changes is held beside it until <see cref="Write"/> puts it into the tree, and the <c>released</c> pages, which every
/// statement takes its first pages from, are held in order beside both. So a statement costs what it changes, however many pages the
/// ledger lists.</para></summary>
internal sealed class Ledger
{
    private const int ValueBytes = sizeof(ulong) + 1;

    private readonly ResidentTree _tree;
    private readonly PageList _released;
    private readonly LedgerChanges _changes = new();

    /// <summary>An empty ledger over <paramref name="file"/>: a new store's, and the one a retirement starts from.</summary>
    public Ledger(PagedFile file) : this(ResidentTree.Empty(file, KeyOrders.Ordinal), new PageList(), 0)
    {
    }

    private Ledger(ResidentTree tree, PageList released, int count)
    {
        _tree = tree;
        _released = released;
        Count = count;
    }

    /// <summary>The entries, by page.</summary>
    public IReadOnlyDictionary<uint, LedgerEntry> Entries
    {
        get
        {
            var entries = new SortedDictionary<uint, LedgerEntry>();
            foreach (var leaf in _tree.Leaves())
                for (int i = 0; i < leaf.Count; i++) entries[KeyOrders.PageOf(leaf.Key(i))] = Decode(leaf.Slot(i).Inline);
            for (int i = 0; i < _changes.Count; i++) entries[_changes[i].Page] = _changes[i].Entry;
            return entries;
        }
    }

    /// <summary>The number of pages listed when the ledger was last written or loaded (the checkpoint promotion compares it with
    /// <see cref="PagedFile.LedgerCheckpoint"/>).</summary>
    public int Count { get; private set; }

    /// <summary>The ledger tree's own pages as its last write (or load) left them: referenced by the meta that names its
    /// root, so they are not written while referenced and, after a promotion, are quarantined until the next one.</summary>
    public List<PagePointer> OwnPages => _tree.Pages();

    /// <summary>The pages in state <paramref name="state"/>, ascending.</summary>
    public IEnumerable<uint> Pages(LedgerState state) =>
        Entries.Where(e => e.Value.State == state).Select(e => e.Key);

    /// <summary>The <c>released</c> pages, ascending: the first a statement takes.</summary>
    public ReadOnlySpan<uint> Released => _released.Pages;

    /// <summary>Record <paramref name="page"/>.</summary>
    public void Set(uint page, ulong generation, LedgerState state)
    {
        var entry = new LedgerEntry(generation, state);
        _changes.Set(page, entry);
        NoteState(page, state);
    }

    private void NoteState(uint page, LedgerState state)
    {
        if (state == LedgerState.Released) _released.Add(page);
        else _released.Remove(page);
    }

    /// <summary>The entry of <paramref name="page"/>, if listed.</summary>
    public bool TryGet(uint page, out LedgerEntry entry)
    {
        if (_changes.TryGet(page, out entry)) return true;
        Span<byte> key = stackalloc byte[sizeof(uint)];
        BinaryPrimitives.WriteUInt32BigEndian(key, page);
        if (_tree.Holding(key, out int at) is not { } leaf) return false;
        entry = Decode(leaf.Slot(at).Inline);
        return true;
    }

    /// <summary>A ledger a statement works on, so a refused statement leaves the store's ledger as it was (the tree's
    /// nodes are shared and copied on change).</summary>
    public Ledger Fork() => new(_tree.Fork(), _released.Copy(), Count);

    /// <summary>An upper bound of the pages <see cref="Write"/> takes when the statement reserves
    /// <paramref name="reservedPages"/> pages (each a ledger change at most twice: written or left over, and its
    /// settling) and stops referencing <paramref name="releases"/> pages (each one change: <c>released</c> or
    /// <c>freed</c>, a dropped overflow chain of thousands of pages is thousands of entries): every page of
    /// the tree copied and one split per copied node; for the entries the write adds, one new leaf per hundred (a split
    /// leaf keeps more than a hundred 19-byte entries) and above them one new internal node per hundred children (an
    /// internal entry is at most 18 bytes), level by level, each level able to raise a new root.</summary>
    public int WriteBound(int reservedPages, int releases)
    {
        int own = _tree.PageCount;
        int inserts = _changes.Count + 2 * reservedPages + releases + own;
        int bound = 2 * own + 2;
        for (int added = inserts / 100 + 1; added > 0; added /= 100) bound += added + 1;
        return bound;
    }

    /// <summary>Read the ledger tree at <paramref name="root"/>, every page verified through its stamp:
    /// <see cref="PageCheck.Whole"/>; <see cref="PageCheck.Unreadable"/> when the medium refused a read (no verdict on
    /// the page); the failed check of a torn page, and <see cref="PageCheck.ChecksumFails"/> for a body that is not a
    /// ledger's (the OPEN's adoption rule tells a refusal from damage).</summary>
    public static PageCheck Load(PagedFile file, PagePointer root, out Ledger? ledger)
    {
        ledger = null;
        if (ResidentTree.Load(file, KeyOrders.Ordinal, root, out var tree) is var check && check != PageCheck.Whole) return check;
        var released = new PageList();
        int count = 0;
        foreach (var leaf in tree!.Leaves())
            for (int i = 0; i < leaf.Count; i++, count++)
            {
                if (leaf.Key(i).Length != sizeof(uint) || leaf.Slot(i) is not { IsInline: true, Inline.Length: ValueBytes } value) return PageCheck.ChecksumFails;
                var state = Decode(value.Inline).State;
                if (state is not (LedgerState.Fresh or LedgerState.Released or LedgerState.Freed)) return PageCheck.ChecksumFails;
                if (state == LedgerState.Released) released.Add(KeyOrders.PageOf(leaf.Key(i)));
            }
        ledger = new Ledger(tree, released, count);
        return PageCheck.Whole;
    }

    /// <summary>Write the ledger last among statement <paramref name="statement"/>'s pages (nothing is allocated while
    /// it is being written, every page it takes is the next of the reservation), path-copied from the tree the previous
    /// statement wrote, and settled first (the type's remarks); the new root.</summary>
    internal StoreStatus Write(PageStatement statement, out PagePointer root)
    {
        root = PagePointer.None;
        for (int i = 0; i < _changes.Count; i++) Put(_changes[i].Page, _changes[i].Entry);
        _changes.Clear();
        var reservation = statement.Reservation;
        int start = reservation.Position, taken = start, superseded = 0;
        _tree.Rebalancing = false;
        try
        {
            bool moved;
            do
            {
                moved = false;
                for (; superseded < _tree.Superseded.Count; superseded++)
                {
                    var page = _tree.Superseded[superseded];
                    Record(page.Page, new LedgerEntry(page.Generation, LedgerState.Released));
                    moved = true;
                }
                for (int need = start + _tree.PagesToWrite; taken < need; taken++)
                {
                    if (taken == reservation.Count)
                        throw new InvalidOperationException("the ledger needs more pages than its statement reserved");
                    moved |= Forget(reservation[taken].Page);
                }
                for (int i = taken; i < reservation.Count; i++)
                    if (reservation[i].Origin == PageOrigin.Free && !TryGet(reservation[i].Page, out _))
                    {
                        Record(reservation[i].Page, new LedgerEntry(0, LedgerState.Released));
                        moved = true;
                    }
            }
            while (moved);
        }
        finally
        {
            _tree.Rebalancing = true;
        }
        if (_tree.Flush(new OwnPageSink(statement), out root) != StoreStatus.Ok) return StoreStatus.PermanentError;
        if (reservation.Position != taken)
            throw new InvalidOperationException("the ledger wrote another number of pages than it settled on");
        return StoreStatus.Ok;
    }

    /// <summary>Put an entry whose state the ledger has noted into the tree.</summary>
    private void Put(uint page, LedgerEntry entry)
    {
        Span<byte> key = stackalloc byte[sizeof(uint)], value = stackalloc byte[ValueBytes];
        BinaryPrimitives.WriteUInt32BigEndian(key, page);
        BinaryPrimitives.WriteUInt64LittleEndian(value, entry.Generation);
        value[sizeof(ulong)] = (byte)entry.State;
        if (_tree.Set(key, value)) Count++;
    }

    private void Record(uint page, LedgerEntry entry)
    {
        NoteState(page, entry.State);
        Put(page, entry);
    }

    private bool Forget(uint page)
    {
        Span<byte> key = stackalloc byte[sizeof(uint)];
        BinaryPrimitives.WriteUInt32BigEndian(key, page);
        if (!_tree.Remove(key)) return false;
        _released.Remove(page);
        Count--;
        return true;
    }

    private static LedgerEntry Decode(ReadOnlySpan<byte> value) =>
        new(BinaryPrimitives.ReadUInt64LittleEndian(value), (LedgerState)value[sizeof(ulong)]);

    /// <summary>The ledger's own pages: written from the reservation and not listed; the pages its tree supersedes
    /// were settled as <c>released</c> before the write, so a release here records nothing.</summary>
    private sealed class OwnPageSink(PageStatement statement) : IPageSink
    {
        public PagePointer Write(PageKind kind, byte[] page, byte flags, ushort entries, uint next, TreeMarks marks) =>
            statement.WriteUnlisted(kind, page, flags, entries, next, marks);

        public void Release(PagePointer page)
        {
        }
    }
}
