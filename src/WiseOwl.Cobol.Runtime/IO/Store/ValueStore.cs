// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>The values of a tree's leaves: a value is inline in its leaf
/// when it is at most <see cref="BTree.MaxInlineValueBytes"/> and its whole entry fits <see cref="BTree.MaxLeafEntryBytes"/>,
/// otherwise an <see cref="OverflowChain"/> on the medium, which a change keeps pending in memory until a checkpoint writes it
/// (<see cref="BTreeSlot.Pending"/>). Every read of a chain goes through <paramref name="file"/>'s stamped reads, and
/// a chain that does not verify throws <see cref="TornPage"/>.</summary>
internal sealed class ValueStore(PagedFile file)
{
    /// <summary>The stamped page read a chain walk takes (<see cref="OverflowChain"/>'s read).</summary>
    private readonly Func<PagePointer, byte[], PageCheck> _read = (pointer, page) => file.Read(pointer, page);

    /// <summary>Whether a value of <paramref name="valueBytes"/> bytes under a key of <paramref name="keyBytes"/> is inline in its leaf.</summary>
    public static bool IsInline(int keyBytes, int valueBytes) =>
        valueBytes <= BTree.MaxInlineValueBytes && BTreeNode.LeafEntryHeaderBytes + keyBytes + valueBytes <= BTree.MaxLeafEntryBytes;

    /// <summary>The value of <paramref name="slot"/> in an array of the caller's own, its overflow chain read and verified when it has one.</summary>
    public byte[] Read(BTreeSlot slot)
    {
        if (slot.IsInline) return slot.Inline.ToArray();
        if (slot.Pending is { } held) return [.. held];
        var check = OverflowChain.Read(slot.Head, slot.Total, _read, out var value);
        return check == PageCheck.Whole ? value : throw new TornPage(check);
    }

    /// <summary>The chain last read by <see cref="Prepare"/>.</summary>
    private readonly List<PagePointer> _chain = [];
    private PagePointer _chainHead;

    /// <summary>Find the pages of the chain of <paramref name="slot"/>, which an edit is about to give up.</summary>
    public void Prepare(BTreeSlot slot)
    {
        if (slot.IsInline || slot.Pending is not null || slot.Head == _chainHead) return;
        _chain.Clear();
        _chainHead = PagePointer.None;
        var check = OverflowChain.Pages(slot.Head, slot.Total, _read, _chain);
        if (check != PageCheck.Whole) throw new TornPage(check);
        _chainHead = slot.Head;
    }

    /// <summary>Give the pages of the chain of <paramref name="slot"/> up: a change replaced or deleted the value.</summary>
    public void GiveUp(BTreeSlot slot)
    {
        Prepare(slot);
        foreach (var page in _chain) file.GiveUp(page);
        _chainHead = PagePointer.None;
    }

    /// <summary>Hand the pages of the chain of <paramref name="slot"/> to <paramref name="visit"/>.</summary>
    public void Reach(BTreeSlot slot, Action<PagePointer> visit)
    {
        Prepare(slot);
        foreach (var page in _chain) visit(page);
    }

    /// <summary>Hand every value of <paramref name="leaf"/> that waits for its chain to <paramref name="checkpoint"/>.</summary>
    public static void Stage(BTreeNode leaf, Checkpoint checkpoint)
    {
        for (int i = 0; leaf.HasPending && i < leaf.Count; i++)
            if (leaf.Slot(i).Pending is { } value) leaf.SetOverflow(i, OverflowChain.Write(checkpoint, value));
    }
}
