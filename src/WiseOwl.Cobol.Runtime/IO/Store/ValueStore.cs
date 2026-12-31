// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>The values of a tree's leaves: a value is inline in its leaf
/// when it is at most <see cref="BTree.MaxInlineValueBytes"/> and its whole entry fits <see cref="BTree.MaxLeafEntryBytes"/>,
/// otherwise an <see cref="OverflowChain"/> on the medium, which a change keeps pending in memory until the flush writes it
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

    /// <summary>The pages of an overflow value a change replaces or deletes, added to <paramref name="superseded"/> (read to
    /// be found); nothing for an inline or pending value.</summary>
    public void Supersede(BTreeSlot slot, List<PagePointer> superseded)
    {
        if (slot.Head.IsNone) return;
        var pages = new List<PagePointer>();
        var check = OverflowChain.Pages(slot.Head, slot.Total, _read, pages);
        if (check != PageCheck.Whole) throw new TornPage(check);
        superseded.AddRange(pages);
    }

    /// <summary>Every pending value of <paramref name="leaf"/> written as its chain through <paramref name="sink"/>, until a write is
    /// <paramref name="refused"/>.</summary>
    public static void WritePending(BTreeNode leaf, IPageSink sink, ref bool refused)
    {
        if (!leaf.HasPending) return;
        for (int i = 0; i < leaf.Count && !refused; i++)
        {
            if (leaf.Slot(i).Pending is not { } value) continue;
            var head = OverflowChain.Write(sink, value);
            refused = head.IsNone;
            leaf.SetOverflow(i, head);
        }
    }

    /// <summary>The pages the flush writes for the pending values of <paramref name="leaf"/>.</summary>
    public static int PagesToWrite(BTreeNode leaf)
    {
        int pages = 0;
        for (int i = 0; leaf.HasPending && i < leaf.Count; i++)
            if (leaf.Slot(i).Pending is { } value) pages += OverflowChain.PagesFor(value.Length);
        return pages;
    }
}
