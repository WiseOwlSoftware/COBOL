// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Store;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>Where a relative record lies, what its slot says, which slots of an extent hold a record, and what waits in memory for a checkpoint.</summary>
public class SlotLayoutTests
{
    /// <summary>A slot is its head of 28 bytes, the frame's length word and the longest record, on a multiple of 8; an extent is at most 64 KiB, and one bit a slot leaves its entry inside a leaf.</summary>
    [Theory]
    [InlineData(1, 40, 1638, 16)]
    [InlineData(80, 112, 585, 16)]
    [InlineData(96, 128, 512, 16)]
    [InlineData(4096, 4128, 15, 16)]
    [InlineData(65504, 65536, 1, 16)]
    [InlineData(65505, 65536, 1, 16)]
    [InlineData(int.MaxValue, 65536, 1, 16)]
    [InlineData(40000, 40032, 1, 10)]
    public void The_longest_record_decides_the_slot_and_the_extent(int longest, int slotBytes, int slots, uint pages)
    {
        var layout = SlotLayout.For(longest);
        Assert.Equal((slotBytes, slots, pages), (layout.SlotBytes, layout.SlotsPerExtent, layout.PagesPerExtent));
        Assert.True(layout.IsValid);
        Assert.InRange(ExtentEntry.BytesFor(layout), 13, BTree.MaxInlineValueBytes);
    }

    /// <summary>Every number has one place, and the places of the numbers of an extent follow one another without a gap.</summary>
    [Fact]
    public void A_number_has_one_place()
    {
        var layout = SlotLayout.For(96);
        foreach (long number in (long[])[1, 2, 512, 513, 1024, 1025, 2_147_483_647, 4_000_000_000_000])
        {
            Assert.Equal(number, layout.NumberOf(layout.ExtentOf(number), layout.SlotOf(number)));
            Assert.InRange(layout.SlotOf(number), 0, layout.SlotsPerExtent - 1);
        }
        Assert.Equal((0L, 0), (layout.ExtentOf(1), layout.SlotOf(1)));
        Assert.Equal((0L, 511), (layout.ExtentOf(512), layout.SlotOf(512)));
        Assert.Equal((1L, 0), (layout.ExtentOf(513), layout.SlotOf(513)));
        Assert.Equal(7 * 4096 + 3 * 128, layout.OffsetOf(7, 3));
    }

    [Fact]
    public void A_slot_gives_back_what_was_written_and_nothing_else()
    {
        var slot = new byte[64];
        Array.Fill(slot, (byte)0xEE);
        Slot.Write(slot, seed: 7, number: 42, birth: 9, SlotHolds.Record, StoredHow.Whole, "ABCDE"u8);
        Assert.True(Slot.TryRead(slot, 7, 42, 9, out var how, out var stored));
        Assert.Equal(StoredHow.Whole, how);
        Assert.Equal("ABCDE"u8.ToArray(), stored.ToArray());
        Assert.False(slot.AsSpan(33).ContainsAnyExcept((byte)0));   // nothing of what stood there before
        Assert.False(Slot.TryRead(slot, 7, 43, 9, out _, out _));      // another record's slot
        Assert.False(Slot.TryRead(slot, 8, 42, 9, out _, out _));   // another store's slot
        Assert.False(Slot.TryRead(slot, 7, 42, 10, out _, out _));  // the slot of an extent that was in these pages before
        for (int bit = 0; bit < 33 * 8; bit++)
        {
            slot[bit >> 3] ^= (byte)(1 << (bit & 7));
            Assert.False(Slot.TryRead(slot, 7, 42, 9, out _, out _), $"bit {bit}");
            slot[bit >> 3] ^= (byte)(1 << (bit & 7));
        }
        Slot.Write(slot, 7, 42, 9, SlotHolds.Deleted, StoredHow.Whole, []);
        Assert.False(Slot.TryRead(slot, 7, 42, 9, out _, out _));
        Assert.False(Slot.TryRead(new byte[64], 0, 0, 0, out _, out _));   // zeros are never a record
    }

    /// <summary>A slot torn at any byte, with the bytes of the write before it behind the tear, is no record unless the tear changed nothing.</summary>
    [Fact]
    public void A_torn_slot_is_no_record()
    {
        byte[] before = new byte[64], after = new byte[64];
        Slot.Write(before, 7, 42, 9, SlotHolds.Record, StoredHow.Whole, "aaaaaaaaaaaaaaaaaaaa"u8);
        Slot.Write(after, 7, 42, 9, SlotHolds.Record, StoredHow.Whole, "bbbbbbbbbbbb"u8);
        for (int at = 1; at < 64; at++)
        {
            byte[] torn = [.. after[..at], .. before[at..]];
            if (Slot.TryRead(torn, 7, 42, 9, out _, out var stored))
                Assert.True(stored.SequenceEqual("bbbbbbbbbbbb"u8) || stored.SequenceEqual("aaaaaaaaaaaaaaaaaaaa"u8), $"torn at {at}");
        }
    }

    /// <summary>The searches of an entry give what a walk over its slots gives, for every slot of entries of every density.</summary>
    [Fact]
    public void The_searches_of_an_entry_are_those_of_a_walk()
    {
        var random = new Random(3);
        foreach (int longest in (int[])[1, 60, 100, 9000, 70000])
        {
            var layout = SlotLayout.For(longest);
            foreach (double density in (double[])[0.001, 0.02, 0.5, 1])
            {
                var value = ExtentEntry.New(layout, 77, layout.SlotsPerExtent - 1);
                var holds = new bool[layout.SlotsPerExtent];
                holds[^1] = true;
                for (int s = 0; s < holds.Length; s++)
                    if (random.NextDouble() < density) ExtentEntry.Set(value, s, holds[s] = true);
                    else if (random.Next(4) == 0) ExtentEntry.Set(value, s, holds[s] = false);
                var entry = new ExtentEntry(value);
                Assert.Equal((77u, 0ul), (entry.First, entry.Birth));
                for (int s = 0; s < holds.Length; s++)
                {
                    Assert.Equal(holds[s], entry.Holds(s));
                    Assert.Equal(Array.IndexOf(holds, true, s), entry.Next(s));
                    Assert.Equal(Array.LastIndexOf(holds, true, s), entry.Previous(s));
                }
                Assert.Equal(-1, entry.Next(holds.Length));
                Assert.Equal(-1, entry.Previous(-1));
            }
        }
    }

    /// <summary>The newest statement counts; a checkpoint settles what is before its place in the log and leaves what came later, and the memory of what it settled serves again.</summary>
    [Fact]
    public void A_checkpoint_settles_what_is_before_its_place_in_the_log()
    {
        var changed = new ChangedSlots();
        var record = new byte[1000];
        ulong sequence = 1;
        for (int n = 1; n <= 2000; n++) changed.Set(n, sequence++, SlotHolds.Record, StoredHow.Whole, Fill(record, n));
        ulong place = sequence;
        for (int n = 1; n <= 500; n++) changed.Set(n, sequence++, SlotHolds.Record, StoredHow.Whole, Fill(record, n + 100));
        changed.Set(501, sequence++, SlotHolds.Deleted, StoredHow.Whole, []);

        var before = changed.Before(place);
        Assert.Equal(Enumerable.Range(502, 1499).Select(static n => (long)n), before.Select(static s => s.Key));
        changed.Settle(place);
        Assert.Equal(501, changed.Count);
        Assert.False(changed.TryGet(502, out _));
        Assert.True(changed.TryGet(501, out var deleted) && deleted.Holds == SlotHolds.Deleted);
        for (int n = 1; n <= 500; n++)
        {
            Assert.True(changed.TryGet(n, out var slot));
            Assert.True(slot.Stored.Span.SequenceEqual(Fill(record, n + 100)));
        }

        long bytes = 0;
        for (int round = 0; round < 50; round++)
        {
            place = sequence;
            for (int n = 1; n <= 2000; n++) changed.Set(n, sequence++, SlotHolds.Record, StoredHow.Whole, Fill(record, n));
            changed.Settle(place);
            if (round == 5) bytes = changed.Bytes;
        }
        Assert.Equal(bytes, changed.Bytes);
        changed.Settle(sequence);
        Assert.Equal(0, changed.Count);

        static byte[] Fill(byte[] record, int value)
        {
            Array.Fill(record, (byte)value);
            return record;
        }
    }

    /// <summary>A checkpoint hands neighbours over with one call, of an extent's size at most, and each slot arrives at its place.</summary>
    [Fact]
    public void Neighbours_are_written_with_one_call()
    {
        var layout = SlotLayout.For(96);
        var medium = new MemoryPageMedium();
        var handle = medium.Open("A");
        handle.Allocate(64 * PageHeader.PageSize);
        int before = handle.LogWritesPerformed;
        var slots = new List<(long, long, ulong, ChangedSlot)>();
        foreach (int slot in (int[])[0, 1, 2, 9, 511]) slots.Add((layout.OffsetOf(8, slot), slot + 1, 9, new ChangedSlot(1, SlotHolds.Record, StoredHow.Whole, new byte[] { (byte)slot })));
        new SlotWrites(layout, 5, slots).Write(handle);
        Assert.Equal(3, handle.LogWritesPerformed - before);
        var bytes = new byte[layout.SlotBytes];
        foreach (int slot in (int[])[0, 1, 2, 9, 511])
        {
            handle.ReadAt(layout.OffsetOf(8, slot), bytes);
            Assert.True(Slot.TryRead(bytes, 5, slot + 1, 9, out _, out var stored) && stored.SequenceEqual([(byte)slot]));
        }
        handle.ReadAt(layout.OffsetOf(8, 3), bytes);
        Assert.False(bytes.AsSpan().ContainsAnyExcept((byte)0));
    }
}
