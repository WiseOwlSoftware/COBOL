// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>What one statement has changed in the <see cref="Ledger"/> and has not put into the ledger's tree yet: the last entry set for each
/// page, in the order the pages were first set, which is the order they go into the tree.</summary>
internal sealed class LedgerChanges
{
    /// <summary>One page's new entry.</summary>
    internal readonly record struct Change(uint Page, LedgerEntry Entry);

    private const int Unused = 0;

    private Change[] _changes = new Change[16];

    /// <summary>A hash table over <see cref="_changes"/>, with room for twice as many: the place of a page's change plus one, or <see cref="Unused"/>.</summary>
    private int[] _places = new int[32];

    /// <summary>How many pages were set.</summary>
    public int Count { get; private set; }

    /// <summary>The change <paramref name="index"/>, in the order the pages were first set.</summary>
    public Change this[int index] => _changes[index];

    /// <summary>Record <paramref name="entry"/> for <paramref name="page"/>.</summary>
    public void Set(uint page, LedgerEntry entry)
    {
        int slot = SlotOf(page);
        if (_places[slot] != Unused)
        {
            _changes[_places[slot] - 1] = new Change(page, entry);
            return;
        }
        _changes[Count++] = new Change(page, entry);
        _places[slot] = Count;
        if (Count == _changes.Length) Grow();
    }

    /// <summary>The entry set for <paramref name="page"/>, if one was.</summary>
    public bool TryGet(uint page, out LedgerEntry entry)
    {
        int place = _places[SlotOf(page)];
        entry = place == Unused ? default : _changes[place - 1].Entry;
        return place != Unused;
    }

    /// <summary>Forget every change.</summary>
    public void Clear()
    {
        Count = 0;
        Array.Clear(_places);
    }

    /// <summary>Where <paramref name="page"/>'s change is, or the free slot it would take. The table is never more than half full.</summary>
    private int SlotOf(uint page)
    {
        int mask = _places.Length - 1, slot = (int)(page * 0x9E37_79B1u >> 7) & mask;
        while (_places[slot] != Unused && _changes[_places[slot] - 1].Page != page) slot = (slot + 1) & mask;
        return slot;
    }

    private void Grow()
    {
        Array.Resize(ref _changes, 2 * Count);
        _places = new int[4 * Count];
        for (int i = 0; i < Count; i++) _places[SlotOf(_changes[i].Page)] = i + 1;
    }
}
