// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>What the newest statement about a slot left in it.</summary>
/// <param name="Sequence">The number of the statement's record in the log.</param>
/// <param name="Holds"><see cref="SlotHolds.Record"/> or <see cref="SlotHolds.Deleted"/>.</param>
/// <param name="How">How the record is stored.</param>
/// <param name="Stored">The stored bytes: nobody changes them any more.</param>
internal readonly record struct ChangedSlot(ulong Sequence, SlotHolds Holds, StoredHow How, ReadOnlyMemory<byte> Stored);

/// <summary>The slots of a relative file that a statement changed and that the medium is not known to have yet: what a READ takes before it looks at the slot. The log has the same, so every run unit that
/// has the file open builds the same table from it, and an OPEN does too.
/// <para>The bytes are copied here one after the other into blocks of memory, in the order of the log. A checkpoint settles what is before one place of the log, so whole blocks become empty and
/// serve again.</para></summary>
internal sealed class ChangedSlots
{
    private const int BlockBytes = 1 << 18, SpareBlocks = 32;

    private sealed class Block(int bytes)
    {
        public readonly byte[] Bytes = new byte[bytes];
        public int Used;
        public ulong Last;
    }

    private readonly Dictionary<long, ChangedSlot> _slots = [];
    private readonly Queue<Block> _blocks = [];
    private readonly Stack<Block> _spare = [];
    private Block? _filling;

    /// <summary>How many slots it has.</summary>
    public int Count => _slots.Count;

    /// <summary>The bytes of memory it holds.</summary>
    internal long Bytes => _blocks.Sum(static b => (long)b.Bytes.Length) + _spare.Sum(static b => (long)b.Bytes.Length);

    /// <summary>What a statement left of record <paramref name="number"/>; false when the slot in the file is the newest.</summary>
    public bool TryGet(long number, out ChangedSlot slot) => _slots.TryGetValue(number, out slot);

    /// <summary>The statement <paramref name="sequence"/> put <paramref name="stored"/> into the slot of record <paramref name="number"/>, or deleted it.</summary>
    public void Set(long number, ulong sequence, SlotHolds holds, StoredHow how, ReadOnlySpan<byte> stored) => _slots[number] = new ChangedSlot(sequence, holds, how, Keep(sequence, stored));

    private ReadOnlyMemory<byte> Keep(ulong sequence, ReadOnlySpan<byte> stored)
    {
        if (stored.IsEmpty) return default;
        if (_filling is null || _filling.Bytes.Length - _filling.Used < stored.Length)
        {
            _filling = stored.Length <= BlockBytes && _spare.TryPop(out var spare) ? spare : new Block(Math.Max(BlockBytes, stored.Length));
            _blocks.Enqueue(_filling);
        }
        var kept = _filling.Bytes.AsMemory(_filling.Used, stored.Length);
        stored.CopyTo(kept.Span);
        _filling.Used += stored.Length;
        _filling.Last = sequence;
        return kept;
    }

    /// <summary>The slots whose newest statement is before <paramref name="before"/>, in the order of the record numbers.</summary>
    public List<KeyValuePair<long, ChangedSlot>> Before(ulong before)
    {
        var slots = new List<KeyValuePair<long, ChangedSlot>>(_slots.Count);
        foreach (var slot in _slots)
            if (slot.Value.Sequence < before) slots.Add(slot);
        slots.Sort(static (x, y) => x.Key.CompareTo(y.Key));
        return slots;
    }

    /// <summary>What <see cref="Before"/> gave for <paramref name="before"/> is in the slots, and the medium is known to have it.</summary>
    public void Settle(ulong before)
    {
        foreach (var (number, slot) in _slots)
            if (slot.Sequence < before) _slots.Remove(number);
        while (_blocks.TryPeek(out var block) && block.Last < before)
        {
            _blocks.Dequeue();
            if (ReferenceEquals(block, _filling)) _filling = null;
            block.Used = 0;
            if (block.Bytes.Length == BlockBytes && _spare.Count < SpareBlocks) _spare.Push(block);
        }
    }

    /// <summary>Nothing changed. The blocks go and do not serve again: a checkpoint that was given up can still be reading them.</summary>
    public void Clear()
    {
        _slots.Clear();
        _blocks.Clear();
        _filling = null;
    }
}
