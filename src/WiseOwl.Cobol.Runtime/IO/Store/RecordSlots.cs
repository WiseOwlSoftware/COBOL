// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;
using System.Runtime.InteropServices;

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>The records of a relative file: which there are, what each holds, and the edits a statement makes of them. A record's place is calculated (<see cref="SlotLayout"/>); which extents
/// exist, where they lie and which of their slots hold a record is in the store's prime tree (<see cref="ExtentEntry"/>), so numbers that were never written take no room, and finding the
/// next record behind a gap of any length is one step in that tree.</summary>
/// <param name="file">The store.</param>
/// <param name="content">The content the records are.</param>
/// <param name="layout">The file's layout.</param>
/// <param name="before">The slots of the same content until the store started anew from another meta.</param>
internal sealed class RecordSlots(PagedFile file, StoreContent content, SlotLayout layout, RecordSlots? before = null)
{
    private const int KeyBytes = sizeof(ulong);

    private readonly ChangedSlots _changed = new();
    /// <summary>What the statement that is being built makes of extents. It is of records, so it goes on from the slots before when the store starts anew from another meta meanwhile.</summary>
    private readonly Dictionary<long, ExtentChange> _building = before?._building ?? [];
    private uint? _seed;

    /// <summary>The entries looked up in the tree as it is, and the version of it that is: READs at random ask for a few extents again and again, and the way through the tree takes longer than the rest.</summary>
    private readonly Dictionary<long, byte[]?> _entries = [];
    private long _entriesVersion;
    private const int MostEntries = 4096;

    /// <summary>How many READs in order came one after the other.</summary>
    private int _inOrder;

    /// <summary>What a checksum of this store's slots begins from: a slot another store wrote in the same place is not one of ours.</summary>
    private uint Seed => _seed ??= LogRecord.FirstChain(file.Meta.StoreId);

    private BTree Extents => content.Tree(TreeId.Prime);

    private BTree LongFrames => content.Tree(TreeId.LongFrames);

    // ── Reads ───────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Whether record <paramref name="number"/> is there.</summary>
    public StoreStatus Holds(long number, out bool holds)
    {
        var status = Find(layout.ExtentOf(number), out var entry);
        holds = entry is not null && new ExtentEntry(entry).Holds(layout.SlotOf(number));
        return status;
    }

    /// <summary>The frame of record <paramref name="number"/>, null when there is none. <paramref name="inOrder"/>: the READ goes through the file, so the extent is worth reading whole.</summary>
    public StoreStatus Get(long number, bool inOrder, out byte[]? frame)
    {
        frame = null;
        _inOrder = inOrder ? _inOrder + 1 : 0;
        var status = Find(layout.ExtentOf(number), out var found);
        if (status != StoreStatus.Ok || found is null) return status;
        var entry = new ExtentEntry(found);
        int slot = layout.SlotOf(number);
        if (!entry.Holds(slot)) return StoreStatus.Ok;
        StoredHow how;
        ReadOnlySpan<byte> stored;
        if (_changed.TryGet(number, out var changed))
        {
            if (changed.Holds != SlotHolds.Record) return StoreStatus.PermanentError;
            how = changed.How;
            stored = changed.Stored.Span;
        }
        else if (!TryFetch(entry.First, slot, out var bytes) || !Slot.TryRead(bytes, Seed, number, entry.Birth, out how, out stored)) return StoreStatus.PermanentError;
        if (how == StoredHow.Whole)
        {
            frame = stored.ToArray();
            return StoreStatus.Ok;
        }
        status = LongFrames.TryGet(KeyOrders.RecordNumberKey((ulong)number), out frame);
        return status == StoreStatus.Ok && frame is null ? StoreStatus.PermanentError : status;
    }

    /// <summary>The bytes of a slot as the medium has them, from the page cache where that has them. A slot is written only by a checkpoint, and until this run unit has met the end of that one it is in the
    /// table of changed slots. So a page with slots that was read stays right, whoever else has the file open, until then: the store's own checkpoint puts what it wrote into the page
    /// (<see cref="PageIo.Settle"/>), and a store that goes on from another run unit's forgets these pages (<see cref="PageIo.ForgetSlots"/>). That holds for pages an extent got from one before it
    /// too: every record of the new one was written since, so its slot comes from the table, and then from the checkpoint.</summary>
    private bool TryFetch(uint first, int slot, out ReadOnlySpan<byte> bytes) =>
        file.Pages.TryReadSlot(new PageRun(first, layout.PagesPerExtent), slot * layout.SlotBytes, layout.SlotBytes, whole: _inOrder > 1, out bytes);

    /// <summary>The first record that stands in <paramref name="relation"/> to <paramref name="probe"/>, searching up for the greater relations and down for the less ones; null when there is
    /// none.</summary>
    public StoreStatus Seek(long probe, SeekRelation relation, out long? number)
    {
        number = null;
        bool forward = relation is SeekRelation.GreaterOrEqual or SeekRelation.GreaterThan;
        long from = relation switch
        {
            SeekRelation.GreaterThan when probe == long.MaxValue => 0,
            SeekRelation.GreaterThan => Math.Max(probe, 0) + 1,
            SeekRelation.GreaterOrEqual => Math.Max(probe, 1),
            SeekRelation.LessThan => probe < 1 ? 0 : probe - 1,
            _ => probe,
        };
        if (from < 1) return StoreStatus.Ok;
        if (relation == SeekRelation.Equal)
        {
            var asked = Holds(from, out bool holds);
            if (holds) number = from;
            return asked;
        }
        long extent = layout.ExtentOf(from);
        var status = Find(extent, out var entry);
        if (status != StoreStatus.Ok) return status;
        int slot = entry is null ? -1 : forward ? new ExtentEntry(entry).Next(layout.SlotOf(from)) : new ExtentEntry(entry).Previous(layout.SlotOf(from));
        if (slot < 0)
        {
            if (!forward && extent == 0) return StoreStatus.Ok;
            return Beside(forward ? extent + 1 : extent - 1, forward, out number);
        }
        number = layout.NumberOf(extent, slot);
        return StoreStatus.Ok;
    }

    /// <summary>The lowest or the highest record there is; null in an empty file.</summary>
    public StoreStatus Edge(bool last, out long? number)
    {
        return Beside(last ? long.MaxValue - 1 : 0, forward: !last, out number);
    }

    /// <summary>Extents from <c>First</c> to before <c>End</c> that have no record: a program that takes the lowest record of the file out again and again, in one transaction, asks the same ones each time.</summary>
    private (long First, long End) _gap;

    /// <summary>The first record at or behind extent <paramref name="from"/>, or the last one at or before it; null when there is none. An extent can be there for the records a transaction took out of it
    /// (<see cref="Finish"/>).</summary>
    private StoreStatus Beside(long from, bool forward, out long? number)
    {
        number = null;
        bool jumps = from >= _gap.First && from < _gap.End;
        long start = !jumps ? from : forward ? _gap.End : _gap.First - 1, found = forward ? long.MaxValue : -1;
        int passed = 0;
        if (start != found)
        {
            var status = Extents.Seek(KeyOrders.RecordNumberKey((ulong)start), forward ? SeekRelation.GreaterOrEqual : SeekRelation.LessOrEqual, out var cursor);
            for (; status == StoreStatus.Ok && cursor.HasCurrent; status = forward ? cursor.Next() : cursor.Previous(), passed++)
            {
                status = cursor.ReadValue(out var value);
                if (status != StoreStatus.Ok) return status;
                if (!IsEntry(value)) return StoreStatus.PermanentError;
                int slot = forward ? new ExtentEntry(value).Next(0) : new ExtentEntry(value).Previous(layout.SlotsPerExtent - 1);
                if (slot < 0) continue;
                found = NumberIn(cursor.Key);
                Remember(found, value);
                number = layout.NumberOf(found, slot);
                break;
            }
            if (status != StoreStatus.Ok) return status;
        }
        if (passed == 0) return StoreStatus.Ok;
        Extents.CountSearches(passed);
        _gap = forward ? (jumps ? _gap.First : from, found) : (found + 1, jumps ? _gap.End : from + 1);
        return StoreStatus.Ok;
    }

    private static long NumberIn(ReadOnlySpan<byte> key) => (long)BinaryPrimitives.ReadUInt64BigEndian(key);

    private bool IsEntry(byte[] value) => value.Length == ExtentEntry.BytesFor(layout);

    private void Remember(long extent, byte[]? entry)
    {
        if (Extents.Version != _entriesVersion || _entries.Count >= MostEntries) _entries.Clear();
        _entriesVersion = Extents.Version;
        _entries[extent] = entry;
    }

    /// <summary>The entry of <paramref name="extent"/>, null when it holds no record.</summary>
    private StoreStatus Find(long extent, out byte[]? entry)
    {
        if (Extents.Version == _entriesVersion && _entries.TryGetValue(extent, out entry)) return StoreStatus.Ok;
        var status = Extents.TryGet(KeyOrders.RecordNumberKey((ulong)extent), out entry);
        if (status == StoreStatus.Ok && entry is not null && !IsEntry(entry)) status = StoreStatus.PermanentError;
        if (status == StoreStatus.Ok) Remember(extent, entry);
        else entry = null;
        return status;
    }

    // ── The edits of a statement ────────────────────────────────────────────────────────────────────────────────

    /// <summary>What the statement that is being built makes of an extent.</summary>
    private struct ExtentChange
    {
        /// <summary>The entry as it is going to be, and whether there is one now.</summary>
        public byte[] Entry;
        public bool Exists;

        /// <summary>How many of its bits changed, and which one did last.</summary>
        public int Changes, Slot;
    }

    /// <summary>Put <paramref name="frame"/> under <paramref name="number"/>, whether a record is there or not. The statement is complete with <see cref="Finish"/>.</summary>
    public StoreStatus Put(StatementEdits edits, long number, ReadOnlySpan<byte> frame)
    {
        edits.In(content.Number);
        var status = Change(number, holds: true);
        if (status != StoreStatus.Ok) return status;
        Span<byte> key = stackalloc byte[KeyBytes];
        BinaryPrimitives.WriteUInt64BigEndian(key, (ulong)number);
        bool fits = frame.Length <= layout.Room;
        if (fits)
        {
            status = TakeLongFrame(edits, key);
            if (status != StoreStatus.Ok) return status;
        }
        else edits.Put(TreeId.LongFrames, key, frame);
        var value = edits.PutRoom(TreeId.Slots, key, 1 + (fits ? frame.Length : 0));
        value[0] = (byte)(fits ? StoredHow.Whole : StoredHow.Elsewhere);
        if (fits) frame.CopyTo(value[1..]);
        return StoreStatus.Ok;
    }

    /// <summary>Take record <paramref name="number"/> out; nothing happens when it is not there. The statement is complete with <see cref="Finish"/>.</summary>
    public StoreStatus Delete(StatementEdits edits, long number)
    {
        edits.In(content.Number);
        var status = Change(number, holds: false);
        if (status != StoreStatus.Ok) return status;
        Span<byte> key = stackalloc byte[KeyBytes];
        BinaryPrimitives.WriteUInt64BigEndian(key, (ulong)number);
        status = TakeLongFrame(edits, key);
        if (status == StoreStatus.Ok) edits.Delete(TreeId.Slots, key);
        return status;
    }

    /// <summary>The statement ends what a transaction held of record <paramref name="number"/>: when its extent is empty by now, it may go (<see cref="Finish"/>).</summary>
    public StoreStatus Touch(long number) => Change(number, holds: null);

    private StoreStatus TakeLongFrame(StatementEdits edits, ReadOnlySpan<byte> key)
    {
        if (LongFrames.IsEmpty) return StoreStatus.Ok;
        var status = LongFrames.Holds(key, out bool there);
        if (there) edits.Delete(TreeId.LongFrames, key);
        return status;
    }

    private StoreStatus Change(long number, bool? holds)
    {
        long extent = layout.ExtentOf(number);
        int slot = layout.SlotOf(number);
        ref var change = ref CollectionsMarshal.GetValueRefOrAddDefault(_building, extent, out bool known);
        if (!known)
        {
            var status = Find(extent, out var entry);
            if (status != StoreStatus.Ok)
            {
                _building.Clear();
                return status;
            }
            change = new ExtentChange { Entry = entry?.AsSpan().ToArray() ?? new byte[ExtentEntry.BytesFor(layout)], Exists = entry is not null };
        }
        if (holds is not { } now || new ExtentEntry(change.Entry).Holds(slot) == now) return StoreStatus.Ok;
        ExtentEntry.Set(change.Entry, slot, now);
        change.Changes++;
        change.Slot = slot;
        return StoreStatus.Ok;
    }

    /// <summary>Add what the statement makes of the extents: one bit where one changed, the whole entry where the extent is new or more did, and no entry where the last record went. An extent that is
    /// new gets its pages here; false when there is no room for it (<see cref="PageIo.LastRefusal"/>). It can be asked again for the same statement, from the same place in its edits.
    /// <para>An extent without a record stays while a transaction holds one that it took out of it: a ROLLBACK puts that one back, where the file may be unable to get longer and has no neighbouring pages
    /// left.</para></summary>
    public bool Finish(StatementEdits edits)
    {
        int needed = 0;
        foreach (var change in _building.Values)
            if (!change.Exists && new ExtentEntry(change.Entry).Next(0) >= 0) needed++;
        Span<uint> first = needed == 0 ? [] : needed <= 16 ? stackalloc uint[needed] : new uint[needed];
        bool room = needed == 0 || file.TryTakeExtents(layout.PagesPerExtent, first);
        int taken = 0;
        if (room)
        {
            Span<byte> key = stackalloc byte[KeyBytes];
            var built = edits.Here;
            if (_building.Count > 0) edits.In(content.Number);
            foreach (var (extent, change) in _building)
            {
                BinaryPrimitives.WriteUInt64BigEndian(key, (ulong)extent);
                var entry = new ExtentEntry(change.Entry);
                if (entry.Next(0) < 0 && change.Exists)
                {
                    if (!IsHeld(edits, extent, out bool held)) return false;
                    if (!held)
                    {
                        edits.Delete(TreeId.Prime, key);
                        continue;
                    }
                }
                if (entry.Next(0) < 0 && !change.Exists) continue;
                if (change.Exists && change.Changes == 1)
                {
                    if (entry.Holds(change.Slot)) edits.SetBit(TreeId.Prime, key, change.Slot);
                    else edits.ClearBit(TreeId.Prime, key, change.Slot);
                }
                else if (!change.Exists || change.Changes > 1)
                {
                    if (!change.Exists) BinaryPrimitives.WriteUInt32LittleEndian(change.Entry, first[taken++]);
                    edits.Put(TreeId.Prime, key, change.Entry);
                }
            }
        }
        return room;
    }

    /// <summary>Whether a transaction holds a record of <paramref name="extent"/> when the statement is done. False when the medium will not say.</summary>
    private bool IsHeld(StatementEdits edits, long extent, out bool held)
    {
        long last = layout.NumberOf(extent, layout.SlotsPerExtent - 1);
        bool IsHere(ReadOnlySpan<byte> holding) =>
            TransactionKeys.IsRecord(holding) && TransactionKeys.ContentOf(holding) == content.Number && NumberIn(TransactionKeys.IdentityIn(holding)) is var number && layout.ExtentOf(number) == extent;
        held = false;
        for (var reader = edits.Read(); reader.Next();)
            if (reader.Tree == TreeId.Holdings && !reader.IsDelete && IsHere(reader.Key)) held = true;
        if (held) return true;
        byte[] from = TransactionKeys.In(content.Number, TransactionKeys.Record(KeyOrders.RecordNumberKey((ulong)Math.Max(1, layout.NumberOf(extent, 0)))));
        var status = file.Tree(TreeId.Holdings).Seek(from, SeekRelation.GreaterOrEqual, out var cursor);
        for (; status == StoreStatus.Ok && cursor.HasCurrent && IsHere(cursor.Key); status = cursor.Next())
            if (!edits.Deletes(TreeId.Holdings, cursor.Key))
            {
                held = true;
                return true;
            }
        return status == StoreStatus.Ok || file.Pages.Refuse(status);
    }

    /// <summary>The statement is not going to be made.</summary>
    public void Forget() => _building.Clear();

    // ── What the store asks ────────────────────────────────────────────────────────────────────────────

    /// <summary>How many slots wait for a checkpoint.</summary>
    public int Changed => _changed.Count;

    /// <summary>Take the edit of slot <paramref name="key"/> that the statement <paramref name="sequence"/> made, from the statement itself or from a recovery. The bytes are copied.</summary>
    public void Apply(ulong sequence, ReadOnlySpan<byte> key, bool delete, ReadOnlySpan<byte> value)
    {
        if (delete) _changed.Set(NumberIn(key), sequence, SlotHolds.Deleted, StoredHow.Whole, default);
        else _changed.Set(NumberIn(key), sequence, SlotHolds.Record, (StoredHow)value[0], value[1..]);
    }

    /// <summary>An edit of the tree of the extents is about to be applied: say to the store which pages it takes or gives up, and give the value the tree is to have. A statement does not know the number
    /// its record in the log is going to have, so an extent it makes gets the number here: <paramref name="sequence"/>.</summary>
    public ReadOnlySpan<byte> TakeExtentEdit(scoped in StatementEdits.Reader edit, ulong sequence)
    {
        if (NumberIn(edit.Key) is var extent && extent >= _gap.First && extent < _gap.End && (edit.IsBit ? edit.Bit.Set : !edit.IsDelete && new ExtentEntry(edit.Value).Next(0) >= 0)) _gap = default;
        if (edit.IsBit)
        {
            if (Extents.Version == _entriesVersion)
            {
                if (_entries.GetValueOrDefault(NumberIn(edit.Key)) is { } known) ExtentEntry.Set(known, edit.Bit.Number, edit.Bit.Set);
                _entriesVersion++;
            }
            return edit.Value;
        }
        if (Find(NumberIn(edit.Key), out var before) != StoreStatus.Ok) throw new TornPage(PageCheck.ChecksumFails);
        uint? old = before is null ? null : new ExtentEntry(before).First, now = edit.IsDelete ? null : new ExtentEntry(edit.Value).First;
        if (old == now)
        {
            if (now is not null) Foresee(edit.Key, edit.Value.ToArray());
            return edit.Value;
        }
        if (old is { } gone)
            file.GiveUp(new PageRun(gone, layout.PagesPerExtent), new ExtentEntry(before).Birth);
        if (now is not { } taken)
        {
            Foresee(edit.Key, null);
            return edit.Value;
        }
        file.ExtentTaken(new PageRun(taken, layout.PagesPerExtent));
        var made = edit.Value.ToArray();
        ExtentEntry.SetBirth(made, sequence);
        Foresee(edit.Key, made);
        return made;
    }

    /// <summary>The tree is about to get <paramref name="entry"/> for an extent, or to lose the one it has: the entries looked up so far stay right, for that is its next version. When the tree cannot
    /// be changed, the version does not come, and they are looked up again.</summary>
    private void Foresee(ReadOnlySpan<byte> key, byte[]? entry)
    {
        Remember(NumberIn(key), entry);
        _entriesVersion++;
    }

    /// <summary>A checkpoint begins: what the slots whose newest statement is before <paramref name="before"/> are to hold, and where. Throws <see cref="TornPage"/> when the medium will not say
    /// where.</summary>
    public SlotWrites Begin(ulong before)
    {
        var changed = _changed.Before(before);
        var slots = new List<(long Offset, long Number, ulong Birth, ChangedSlot Slot)>(changed.Count);
        long extent = -1;
        (uint First, ulong Birth)? made = null;
        foreach (var (number, slot) in changed)
        {
            if (layout.ExtentOf(number) != extent)
            {
                extent = layout.ExtentOf(number);
                if (Find(extent, out var entry) != StoreStatus.Ok) throw new TornPage(PageCheck.ChecksumFails);
                made = entry is null ? null : (new ExtentEntry(entry).First, new ExtentEntry(entry).Birth);
            }
            // An extent that lost its last record has no place any more.
            if (made is { } at) slots.Add((layout.OffsetOf(at.First, layout.SlotOf(number)), number, at.Birth, slot));
        }
        slots.Sort(static (x, y) => x.Offset.CompareTo(y.Offset));
        return new SlotWrites(layout, Seed, slots);
    }

    /// <summary>The checkpoint's meta is written: the slots of <see cref="Begin"/> are what the file says.</summary>
    public void Settle(ulong before) => _changed.Settle(before);

    /// <summary>Hand every run of pages that holds slots to <paramref name="visit"/>.</summary>
    public void Reach(Action<PageRun> visit)
    {
        for (var status = Extents.First(out var cursor); ; status = cursor.Next())
        {
            if (status != StoreStatus.Ok) throw new TornPage(PageCheck.ChecksumFails);
            if (!cursor.HasCurrent) return;
            if (cursor.ReadValue(out var value) != StoreStatus.Ok || !IsEntry(value)) throw new TornPage(PageCheck.ChecksumFails);
            visit(new PageRun(new ExtentEntry(value).First, layout.PagesPerExtent));
        }
    }
}
