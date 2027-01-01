// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>Gives the records of a relative file of version 6, which has them in a tree under their numbers, slots (<see cref="FormatSix.Convert"/>). Read in order, an extent is complete before the next
/// begins, so it is written once and whole; what is in memory is one extent, and the part of the two new trees that has no pages yet. Nothing is written on a page the old file needs.</summary>
/// <param name="io">The file.</param>
/// <param name="records">The tree of the old file.</param>
/// <param name="made">A store with no records yet, whose trees are the new ones.</param>
/// <param name="generation">The stamp of the new pages.</param>
/// <param name="free">The pages that may be written.</param>
/// <param name="end">The first page behind the file.</param>
internal sealed class FormatSixRecords(PageIo io, BTree records, PagedFile made, ulong generation, PageSet free, ulong end)
{
    /// <summary>The new trees get pages after this many extents, or this many bytes of records that fit no slot.</summary>
    private const int MostExtents = 1024, MostBytes = 4 << 20;

    /// <summary>The file grows by this many extents at a time, so that a small file stays small.</summary>
    private const int LeastExtents = 4, MostGrowth = 64;

    private readonly SlotLayout _layout = made.Meta.Kind.Slots!.Value;
    private readonly uint _seed = LogRecord.FirstChain(made.Meta.StoreId);
    private ulong _next = end, _end = end;
    private int _extents, _staged;
    private long _bytes;

    /// <summary>The roots of the two trees, when all is written.</summary>
    public PagePointer Extents { get; private set; } = PagePointer.None;

    /// <inheritdoc cref="Extents"/>
    public PagePointer LongFrames { get; private set; } = PagePointer.None;

    /// <summary>The first page behind the file as it is now.</summary>
    public ulong End => _end;

    /// <summary>Write every record; the status of the first refusal, or <see cref="StoreStatus.PermanentError"/> for a page that does not verify.</summary>
    public StoreStatus Run()
    {
        var extent = new byte[_layout.SlotBytes * _layout.SlotsPerExtent];
        var entry = new byte[ExtentEntry.BytesFor(_layout)];
        try
        {
            for (long from = 1; ;)
            {
                io.Recycle();
                var status = records.Seek(KeyOrders.RecordNumberKey((ulong)from), SeekRelation.GreaterOrEqual, out var cursor);
                if (status != StoreStatus.Ok) return status;
                if (!cursor.HasCurrent) return Stage() ? StoreStatus.Ok : io.LastRefusal;
                long number = NumberIn(cursor.Key), at = _layout.ExtentOf(number);
                extent.AsSpan().Clear();
                entry.AsSpan().Clear();
                for (; cursor.HasCurrent && _layout.ExtentOf(number = NumberIn(cursor.Key)) == at; status = cursor.Next())
                {
                    if (status != StoreStatus.Ok || (status = cursor.ReadValue(out var frame)) != StoreStatus.Ok) return status;
                    Add(extent, entry, number, frame);
                }
                if (status != StoreStatus.Ok) return status;
                if (!TryTakeExtent(out uint first) || !io.TryWriteAt(_layout.OffsetOf(first, 0), extent)) return io.LastRefusal;
                BinaryPrimitives.WriteUInt32LittleEndian(entry, first);
                Edit(TreeId.Prime, KeyOrders.RecordNumberKey((ulong)at), entry);
                from = _layout.NumberOf(at + 1, 0);
                if (++_extents % MostExtents == 0 || _bytes > MostBytes)
                    if (!Stage()) return io.LastRefusal;
            }
        }
        catch (TornPage) { return StoreStatus.PermanentError; }
    }

    private static long NumberIn(ReadOnlySpan<byte> key) => (long)BinaryPrimitives.ReadUInt64BigEndian(key);

    private void Add(byte[] extent, byte[] entry, long number, byte[] frame)
    {
        int slot = _layout.SlotOf(number);
        var to = extent.AsSpan(slot * _layout.SlotBytes, _layout.SlotBytes);
        if (frame.Length <= _layout.Room) Slot.Write(to, _seed, number, birth: 0, SlotHolds.Record, StoredHow.Whole, frame);
        else
        {
            Edit(TreeId.LongFrames, KeyOrders.RecordNumberKey((ulong)number), frame);
            Slot.Write(to, _seed, number, birth: 0, SlotHolds.Record, StoredHow.Elsewhere, []);
            _bytes += frame.Length;
        }
        ExtentEntry.Set(entry, slot, true);
    }

    private void Edit(byte tree, byte[] key, byte[] value)
    {
        _ = made.Tree(tree).Prepare(key, value.Length);
        made.Tree(tree).Apply(delete: false, key, value);
    }

    /// <summary>An extent behind everything the file has.</summary>
    private bool TryTakeExtent(out uint first)
    {
        first = (uint)_next;
        if (_next + _layout.PagesPerExtent > _end && !TryGrow(_layout.PagesPerExtent * (ulong)Math.Clamp(_extents, LeastExtents, MostGrowth))) return false;
        _next += _layout.PagesPerExtent;
        return true;
    }

    private bool TryGrow(ulong pages)
    {
        if (_end + pages > PagedFile.FormatPages) return io.Refuse(StoreStatus.Boundary);
        if (!io.TryAllocate((long)(_end + pages) * PageHeader.PageSize)) return false;
        _end += pages;
        return true;
    }

    /// <summary>Give what changed of the two trees pages, and write them. A page an earlier call wrote and this one does not need is found free when all is done
    /// (<see cref="FormatSix.Convert"/>).</summary>
    private bool Stage()
    {
        int pages = made.Dirty - _staged;
        if (free.Count < pages)
        {
            // Behind the extents there are; the next one goes behind these.
            ulong more = (ulong)(pages - free.Count), first = _end;
            if (!TryGrow(more)) return false;
            free.Add([new PageRun((uint)first, (uint)more)]);
            if (_next < first) free.Add([new PageRun((uint)_next, (uint)(first - _next))]);
            _next = _end;
        }
        var checkpoint = new Checkpoint(generation, free, new());
        (Extents, LongFrames) = (made.Tree(TreeId.Prime).Stage(checkpoint), made.Tree(TreeId.LongFrames).Stage(checkpoint));
        if (!checkpoint.Write(io)) return false;
        checkpoint.Settle(io);
        (_staged, _bytes) = (made.Dirty, 0);
        return true;
    }
}
