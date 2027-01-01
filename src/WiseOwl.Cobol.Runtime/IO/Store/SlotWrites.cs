// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers;

namespace WiseOwl.Cobol.Runtime.IO.Store;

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
