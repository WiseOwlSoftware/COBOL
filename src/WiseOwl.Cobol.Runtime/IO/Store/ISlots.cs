// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers;

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>What a store keeps beside its trees: records in slots that are written in place (<see cref="SlotLayout"/>).
/// <para><b>A slot is written only by a checkpoint, and only from a record of the log that a meta has proven to be on the medium; the log keeps that record until a later meta proves the slot.</b> So a
/// power failure never leaves a slot ahead of the log, and one it tore is written again before anybody reads it.</para>
/// <para>Made new each time the store starts from a meta.</para></summary>
internal interface ISlots
{
    /// <summary>Take the edit of slot <paramref name="key"/> that the statement <paramref name="sequence"/> made, from the statement itself or from a recovery. The bytes are copied.</summary>
    void Apply(ulong sequence, ReadOnlySpan<byte> key, bool delete, ReadOnlySpan<byte> value);

    /// <summary>An edit of the tree of the extents is about to be applied: say to the store which pages it takes or gives up, and give the value the tree is to have. A statement does not know the number
    /// its record in the log is going to have, so an extent it makes gets the number here: <paramref name="sequence"/>.</summary>
    ReadOnlySpan<byte> TakeExtentEdit(scoped in StatementEdits.Reader edit, ulong sequence);

    /// <summary>A checkpoint begins: what the slots whose newest statement is before <paramref name="before"/> are to hold, and where. Throws <see cref="TornPage"/> when the medium will not say
    /// where.</summary>
    SlotWrites Begin(ulong before);

    /// <summary>The checkpoint's meta is written: the slots of <see cref="Begin"/> are what the file says.</summary>
    void Settle(ulong before);

    /// <summary>Every run of pages that holds slots.</summary>
    void Reach(Action<PageRun> visit);
}

/// <summary>The slots a checkpoint writes, by their place. Written on the thread that waits for the medium: nobody reads these slots meanwhile, for every run unit has them in memory.</summary>
/// <param name="layout">The layout of the file.</param>
/// <param name="seed">What the checksums begin from.</param>
/// <param name="slots">Each slot's place in the file, its record's number, the log record that made its extent, and what it is to hold, by place.</param>
internal sealed class SlotWrites(SlotLayout layout, uint seed, List<(long Offset, long Number, ulong Birth, ChangedSlot Slot)> slots)
{
    /// <summary>How many slots there are.</summary>
    public int Count => slots.Count;

    /// <summary>Hand them to <paramref name="medium"/>, neighbours with one call. What the medium refuses is thrown.</summary>
    public void Write(IPageMedium medium)
    {
        if (slots.Count == 0) return;
        var together = ArrayPool<byte>.Shared.Rent(SlotLayout.LargestExtent);
        try
        {
            for (int i = 0; i < slots.Count;)
            {
                long from = slots[i].Offset;
                int bytes = 0;
                for (; i < slots.Count && slots[i].Offset == from + bytes && bytes + layout.SlotBytes <= SlotLayout.LargestExtent; i++, bytes += layout.SlotBytes)
                {
                    var (_, number, birth, slot) = slots[i];
                    Slot.Write(together.AsSpan(bytes, layout.SlotBytes), seed, number, birth, slot.Holds, slot.How, slot.Stored.Span);
                }
                medium.WriteAt(from, together.AsSpan(0, bytes));
            }
        }
        finally { ArrayPool<byte>.Shared.Return(together); }
    }
}
