// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>A node of a <see cref="BTree"/> in memory: an internal node's keys and children, or a leaf's keys and slots, in
/// the shape <see cref="BTreeNodeCodec"/> writes to and reads from a page body.
/// <para>A node that carries a page is never changed again. A node read from a page or flushed carries that page; an edit
/// copies it (<see cref="Clone"/>, the edit engine's <c>Own</c>) and changes the copy, which has no page until the flush writes
/// it (<see cref="Dirty"/>). So one decoded node can serve every walk that reads its page and generation (the page cache's
/// decoded form), and its key and value arrays stay inside the store: a read hands its caller a copy (<see cref="BTree.TryGet(ReadOnlySpan{byte}, out byte[])"/>,
/// <see cref="BTreeCursor.Key"/>, <see cref="BTreeCursor.ReadValue"/>).</para></summary>
internal sealed class BTreeNode(bool leaf)
{
    public bool IsLeaf { get; } = leaf;

    public List<byte[]> Keys { get; } = [];

    public List<BTreeSlot> Slots { get; } = [];

    public List<BTreeChild> Children { get; } = [];

    /// <summary>The page this node was read from or flushed to; <see cref="PagePointer.None"/> while the edit owns it.</summary>
    public PagePointer Page;

    /// <summary>The tree's high-water marks when this node is the root; zeros on every other node.</summary>
    public TreeMarks Marks;

    /// <summary>Whether the pending edit created or copied this node (it has no page yet, and only the edit changes it).</summary>
    public bool Dirty => Page.IsNone;

    /// <summary>The bytes the node's entries take in a page body (<see cref="BTreeNodeCodec"/>'s layout).</summary>
    public int Bytes
    {
        get
        {
            int bytes = IsLeaf ? 0 : PagePointer.Bytes;
            for (int i = 0; i < Keys.Count; i++)
                bytes += IsLeaf ? BTreeNodeCodec.LeafEntryBytes(Keys[i], Slots[i]) : BTreeNodeCodec.InternalEntryOverheadBytes + Keys[i].Length;
            return bytes;
        }
    }

    /// <summary>A copy the edit may change: the same keys, slots and children (whose arrays are never changed in place).</summary>
    public BTreeNode Clone()
    {
        var copy = new BTreeNode(IsLeaf) { Marks = Marks };
        copy.Keys.AddRange(Keys);
        copy.Slots.AddRange(Slots);
        copy.Children.AddRange(Children);
        return copy;
    }
}
