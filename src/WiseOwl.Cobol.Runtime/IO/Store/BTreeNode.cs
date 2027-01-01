// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>A node of a <see cref="BTree"/> in memory: the page it is on the medium, with a table of where each entry starts.
/// The one place the layout of a tree page's body is written and read, and the sizes it gives an entry, which the edit engine's
/// split and underflow arithmetic (<see cref="Bytes"/>) and <see cref="ValueStore"/>'s inline-or-overflow choice read.
/// <para>Internal: the leftmost child POINTER, then per key {key length (2), key, child POINTER}. Leaf: per entry
/// {key length (2), value length (4), key, value}; a value length with bit 31 set is an overflow reference of
/// <see cref="OverflowReferenceBytes"/> bytes: the chain's head POINTER and the value's total length. The entries are packed
/// and the bytes after the last are zero.</para>
/// <para><b>An entry is never taken out of the page.</b> A read of a page finds where the entries start and copies nothing, an
/// edit moves the bytes after the entry it changes, and a checkpoint adds the header: the first change of a node since
/// a checkpoint costs a copy of one page, and not an array for every key and value in it.</para>
/// <para>A node that carries a page is never changed again. A node read from a page or written by a checkpoint carries that page; an edit
/// copies it (<see cref="Clone"/>, the edit engine's <c>Own</c>) and changes the copy, which has no page until the next checkpoint
/// is made (<see cref="Dirty"/>). So one node can serve every walk that reads its page and generation (the page cache's
/// decoded form), and its bytes stay inside the store: a read hands its caller a copy (<see cref="BTree.TryGet(ReadOnlySpan{byte}, out byte[])"/>,
/// <see cref="BTreeCursor.Key"/>, <see cref="BTreeCursor.ReadValue"/>).</para></summary>
internal sealed class BTreeNode
{
    /// <summary>A leaf entry's fixed part: its key length (2) and value length (4).</summary>
    public const int LeafEntryHeaderBytes = 2 + 4;

    /// <summary>An internal entry's fixed part: its key length (2) and child POINTER.</summary>
    public const int InternalEntryOverheadBytes = 2 + PagePointer.Bytes;

    /// <summary>An overflow value's reference in its leaf: the chain's head POINTER and the total length (4).</summary>
    public const int OverflowReferenceBytes = PagePointer.Bytes + 4;

    private const uint OverflowBit = 0x8000_0000;

    /// <summary>The page: room for the header, then the entries. Longer than a page only while an edit has put more into the
    /// node than a page holds, which the split that follows takes out again.</summary>
    private byte[] _page;

    /// <summary>Where a node that edits change gets its arrays, and where it leaves the ones it has no use for; null for a node read from a page, which nobody changes.</summary>
    private readonly PageCache? _arrays;

    /// <summary>Where each entry starts in <see cref="_page"/>, and at <see cref="Count"/> where the entries end.</summary>
    private int[] _starts;

    /// <summary>An internal node's children that are in memory, by child; null while none is.</summary>
    private BTreeNode?[]? _nodes;

    /// <summary>A leaf's values that wait for their overflow chain, by entry; null while there is none.</summary>
    private byte[]?[]? _pending;

    /// <summary>A node with no entry, which the edit owns.</summary>
    public BTreeNode(bool leaf, PageCache arrays)
    {
        IsLeaf = leaf;
        _arrays = arrays;
        _page = arrays.TakeArray();
        _page.AsSpan().Clear();
        _starts = new int[8];
        _starts[0] = FirstEntry;
    }

    private BTreeNode(bool leaf, byte[] page, int[] starts, int count, PageCache? arrays)
    {
        IsLeaf = leaf;
        _arrays = arrays;
        _page = page;
        _starts = starts;
        Count = count;
    }

    public bool IsLeaf { get; }

    /// <summary>How many keys the node has.</summary>
    public int Count { get; private set; }

    /// <summary>How many children an internal node has.</summary>
    public int ChildCount => Count + 1;

    /// <summary>The page this node was read from or a checkpoint wrote it to; <see cref="PagePointer.None"/> while edits own it.</summary>
    public PagePointer Page { get; private set; }

    /// <summary>The tree's high-water marks when this node is the root; zeros on every other node.</summary>
    public TreeMarks Marks;

    /// <summary>A leaf's entry behind the one that was put into it last, where the next key of a run of rising keys goes; 0 when nothing says. It is in the leaf's page, so a run is known
    /// however many others go on beside it (an alternate key WITH DUPLICATES has one for every value) and however long ago its leaf was in memory.</summary>
    public int RunGoesTo { get; private set; }

    /// <summary>Whether a value below the node may be an overflow chain. A page that says no leads to leaves which lead to nothing (<see cref="DroppedTrees"/>); one that says yes may have had such a value
    /// once.</summary>
    public bool LeadsToChains { get; private set; }

    private const byte ChainsFlag = 1;

    /// <summary>The flags of the page a checkpoint writes. Its children have been written.</summary>
    public byte FlagsToWrite()
    {
        if (IsLeaf)
        {
            // Whoever puts such a value in says so (WriteValue), so only a yes can be out of date.
            bool mayHave = LeadsToChains;
            LeadsToChains = false;
            for (int i = 0; mayHave && !LeadsToChains && i < Count; i++) LeadsToChains = !Slot(i).IsInline;
        }
        else
            for (int i = 0; !LeadsToChains && _nodes is not null && i < ChildCount; i++) LeadsToChains = _nodes[i] is { LeadsToChains: true };
        return LeadsToChains ? ChainsFlag : (byte)0;
    }

    private bool _held;

    /// <summary>Somebody keeps the node beyond the operation that read it: its array is not used for another page (<see cref="PageCache"/>).</summary>
    public void Hold() => _held = true;

    /// <summary>Whether the node's page left the cache and its array was given to another page: nothing can be read in it.</summary>
    public bool IsGone => _page is null;

    /// <summary>Part from the array the page is on; false for a node that is held, or has changed and is on no page.</summary>
    public bool TryLetGo()
    {
        if (_held || Dirty) return false;
        _page = null!;
        return true;
    }

    /// <summary>Whether an edit made or copied this node since the last checkpoint: it has no page, and edits change it in place.</summary>
    public bool Dirty => Page.IsNone;

    /// <summary>The bytes the node's entries take in a page body.</summary>
    public int Bytes => End - PageHeader.Bytes;

    private int FirstEntry => IsLeaf ? PageHeader.Bytes : PageHeader.Bytes + PagePointer.Bytes;

    private int End => _starts[Count];

    // ── Reads ───────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The key of entry <paramref name="index"/>, in the page.</summary>
    public ReadOnlySpan<byte> Key(int index)
    {
        int start = _starts[index];
        return _page.AsSpan(start + (IsLeaf ? LeafEntryHeaderBytes : 2), KeyLength(start));
    }

    /// <summary>The bytes entry <paramref name="index"/> takes in the page body.</summary>
    public int EntryBytes(int index) => _starts[index + 1] - _starts[index];

    /// <summary>The value of leaf entry <paramref name="index"/>.</summary>
    public BTreeSlot Slot(int index)
    {
        int at = ValueAt(index);
        uint word = BinaryPrimitives.ReadUInt32LittleEndian(_page.AsSpan(_starts[index] + 2));
        return (word & OverflowBit) == 0
            ? new BTreeSlot(_page.AsSpan(at, (int)word))
            : new BTreeSlot(PagePointer.Read(_page.AsSpan(at)), BinaryPrimitives.ReadUInt32LittleEndian(_page.AsSpan(at + PagePointer.Bytes)),
                _pending?[index]);
    }

    /// <summary>Child <paramref name="index"/> of an internal node.</summary>
    public BTreeChild Child(int index) => new(PagePointer.Read(_page.AsSpan(PointerAt(index))), _nodes?[index]);

    private int KeyLength(int start) => BinaryPrimitives.ReadUInt16LittleEndian(_page.AsSpan(start));

    private int ValueAt(int index) => _starts[index] + LeafEntryHeaderBytes + KeyLength(_starts[index]);

    /// <summary>A child's POINTER ends where the entry after it starts: the leftmost is before the first entry, and every other
    /// is the end of the entry of the key to its left.</summary>
    private int PointerAt(int child) => _starts[child] - PagePointer.Bytes;

    /// <summary>The node on <paramref name="page"/>, a whole page that verified through <paramref name="pointer"/> and that
    /// nobody changes from now on, the node carrying that page; <c>null</c> for a body that is not a node of
    /// its kind (a page whose checksum holds over content no encoder wrote: damage).</summary>
    public static BTreeNode? Decode(byte[] page, PagePointer pointer)
    {
        var header = PageHeader.Decode(page);
        if (header.Kind is not (PageKind.Leaf or PageKind.Internal)) return null;
        bool leaf = header.Kind == PageKind.Leaf;
        var starts = new int[header.Entries + 1];
        var node = new BTreeNode(leaf, page, starts, header.Entries, arrays: null) 
        {
            Marks = header.Marks, Page = pointer, RunGoesTo = leaf && header.Next <= header.Entries ? (int)header.Next : 0, LeadsToChains = (header.Flags & ChainsFlag) != 0,
        };
        int at = starts[0] = node.FirstEntry;
        for (int i = 0; i < header.Entries; i++)
        {
            if (at + LeafEntryHeaderBytes > PageHeader.PageSize) return null;
            int keyLength = node.KeyLength(at);
            if (keyLength > BTree.MaxStoredKeyBytes) return null;
            if (leaf)
            {
                uint word = BinaryPrimitives.ReadUInt32LittleEndian(page.AsSpan(at + 2));
                int stored = (int)(word & ~OverflowBit);
                if ((word & OverflowBit) != 0 && stored != OverflowReferenceBytes || stored > PageHeader.PageSize) return null;
                at += LeafEntryHeaderBytes + keyLength + stored;
            }
            else at += InternalEntryOverheadBytes + keyLength;
            if (at > PageHeader.PageSize) return null;
            starts[i + 1] = at;
        }
        return node;
    }

    // ── Changes, each to a node the edit owns ───────────────────────────────────────────────────────────────────

    /// <summary>A copy the edit may change, in an array of <paramref name="arrays"/>.</summary>
    public BTreeNode Clone(PageCache arrays)
    {
        byte[] page = arrays.TakeArray();
        _page.CopyTo(page, 0);
        var starts = new int[Count + 3];   // room for the entry the copy is made for, and for a split of the child below it
        Array.Copy(_starts, starts, Count + 1);
        return new BTreeNode(IsLeaf, page, starts, Count, arrays)
        {
            Marks = Marks, RunGoesTo = RunGoesTo, LeadsToChains = LeadsToChains, _nodes = (BTreeNode?[]?)_nodes?.Clone(), _pending = (byte[]?[]?)_pending?.Clone(),
        };
    }

    /// <summary>Add <paramref name="key"/> with <paramref name="value"/> as leaf entry <paramref name="index"/>.</summary>
    public void InsertEntry(int index, ReadOnlySpan<byte> key, ReadOnlySpan<byte> value)
    {
        bool isInline = ValueStore.IsInline(key.Length, value.Length);
        Resize(index, 0, 1, LeafEntryHeaderBytes + key.Length + (isInline ? value.Length : OverflowReferenceBytes));
        BinaryPrimitives.WriteUInt16LittleEndian(_page.AsSpan(_starts[index]), (ushort)key.Length);
        key.CopyTo(_page.AsSpan(_starts[index] + LeafEntryHeaderBytes));
        WriteValue(index, value, isInline);
        RunGoesTo = index + 1;
    }

    /// <summary>Give leaf entry <paramref name="index"/> the value <paramref name="value"/>. The entry keeps the key it is stored under;
    /// <paramref name="key"/>, the spelling the change was asked with, is equal to it in the tree's order.</summary>
    public void ReplaceValue(int index, ReadOnlySpan<byte> key, ReadOnlySpan<byte> value)
    {
        bool isInline = ValueStore.IsInline(key.Length, value.Length);
        Resize(index, 1, 1, LeafEntryHeaderBytes + KeyLength(_starts[index]) + (isInline ? value.Length : OverflowReferenceBytes));
        WriteValue(index, value, isInline);
    }

    /// <summary>Set or clear a bit of leaf entry <paramref name="index"/>'s value, an <see cref="ExtentEntry"/>; false when the value does not have it.</summary>
    public bool TryChangeBit(int index, int bit, bool set)
    {
        var slot = Slot(index);
        if (!slot.IsInline || (uint)bit >= 8L * (slot.Inline.Length - ExtentEntry.BitsOffset)) return false;
        ExtentEntry.Set(_page.AsSpan(ValueAt(index), slot.Inline.Length), bit, set);
        return true;
    }

    private void WriteValue(int index, ReadOnlySpan<byte> value, bool isInline)
    {
        int at = ValueAt(index);
        BinaryPrimitives.WriteUInt32LittleEndian(_page.AsSpan(_starts[index] + 2), isInline ? (uint)value.Length : OverflowBit | OverflowReferenceBytes);
        if (isInline) value.CopyTo(_page.AsSpan(at));
        else
        {
            LeadsToChains = true;
            PagePointer.None.Write(_page.AsSpan(at));
            BinaryPrimitives.WriteUInt32LittleEndian(_page.AsSpan(at + PagePointer.Bytes), (uint)value.Length);
        }
        if (isInline && _pending is null) return;
        (_pending ??= new byte[]?[_starts.Length])[index] = isInline ? null : value.ToArray();
    }

    /// <summary>Remove leaf entry <paramref name="index"/>.</summary>
    public void RemoveEntry(int index)
    {
        Resize(index, 1, 0, 0);
        if (index < RunGoesTo) RunGoesTo--;
    }

    /// <summary>Whether a value of the leaf waits for its overflow chain.</summary>
    public bool HasPending => _pending is not null;

    /// <summary>The chain a checkpoint makes for the pending value of leaf entry <paramref name="index"/> starts at <paramref name="head"/>. The value is still pending until the
    /// checkpoint is made.</summary>
    public void SetOverflow(int index, PagePointer head) => head.Write(_page.AsSpan(ValueAt(index)));

    /// <summary>The page a checkpoint gives child <paramref name="index"/>, which is still in memory until the checkpoint is made.</summary>
    public void SetPointer(int index, PagePointer page) => page.Write(_page.AsSpan(PointerAt(index)));

    /// <summary>Whether a child of the internal node is in memory.</summary>
    public bool HasNodes => _nodes is not null;

    /// <summary>Make <paramref name="child"/> child <paramref name="index"/>.</summary>
    public void SetChild(int index, BTreeChild child)
    {
        child.Pointer.Write(_page.AsSpan(PointerAt(index)));
        if (child.Node is not null || _nodes is not null) (_nodes ??= new BTreeNode?[_starts.Length])[index] = child.Node;
    }

    /// <summary>Add <paramref name="separator"/> as key <paramref name="index"/>, with <paramref name="right"/> the child to its right.</summary>
    public void InsertSeparator(int index, ReadOnlySpan<byte> separator, BTreeNode right) => WriteSeparator(index, 0, separator, right);

    /// <summary>Make <paramref name="separator"/> key <paramref name="index"/>, with <paramref name="right"/> the child to its right.</summary>
    public void ReplaceSeparator(int index, ReadOnlySpan<byte> separator, BTreeNode right) => WriteSeparator(index, 1, separator, right);

    private void WriteSeparator(int index, int replaced, ReadOnlySpan<byte> separator, BTreeNode right)
    {
        Resize(index, replaced, 1, InternalEntryOverheadBytes + separator.Length);
        BinaryPrimitives.WriteUInt16LittleEndian(_page.AsSpan(_starts[index]), (ushort)separator.Length);
        separator.CopyTo(_page.AsSpan(_starts[index] + 2));
        SetChild(index + 1, new BTreeChild(PagePointer.None, right));
    }

    /// <summary>Remove key <paramref name="index"/> and the child to its right.</summary>
    public void RemoveSeparator(int index) => Resize(index, 1, 0, 0);

    /// <summary>Make room for a change at entry <paramref name="index"/>: <paramref name="removed"/> entries (0 or 1) become
    /// <paramref name="added"/> (0 or 1) of <paramref name="length"/> bytes. The bytes that follow move, an entry that stays keeps its
    /// first bytes, and what the node knows of a child or a value beside the page moves with its entry.</summary>
    private void Resize(int index, int removed, int added, int length)
    {
        int end = End, start = _starts[index], after = start + (removed == 0 ? 0 : EntryBytes(index)), delta = start + length - after;
        if (end + delta > _page.Length) Widen(end, end + delta);
        _page.AsSpan(after, end - after).CopyTo(_page.AsSpan(after + delta));
        if (delta < 0) _page.AsSpan(end + delta, -delta).Clear();
        if (Count + added - removed >= _starts.Length) Array.Resize(ref _starts, 2 * _starts.Length);
        _starts.AsSpan(index + removed, Count + 1 - index - removed).CopyTo(_starts.AsSpan(index + added));
        Count += added - removed;
        for (int i = index + added; i <= Count; i++) _starts[i] += delta;
        if (added == removed) return;
        if (IsLeaf) Shift(ref _pending, index, removed, added, Count);
        else Shift(ref _nodes, index + 1, removed, added, ChildCount);
    }

    /// <summary>An edit puts <paramref name="needed"/> bytes into the node, more than a page holds: go on in a wide array, until the split.</summary>
    private void Widen(int end, int needed)
    {
        byte[] wide = _arrays!.TakeWide(needed);
        _page.AsSpan(0, end).CopyTo(wide);
        wide.AsSpan(end).Clear();
        _arrays.GiveArray(_page);
        _page = wide;
    }

    /// <summary>The first <paramref name="end"/> bytes are the node, and a page holds them: go on in an array of that size.</summary>
    private void Narrow(int end)
    {
        byte[] page = _arrays!.TakeArray();
        _page.AsSpan(0, end).CopyTo(page);
        page.AsSpan(end).Clear();
        _arrays.GiveArray(_page);
        _page = page;
    }

    /// <summary>Move what <paramref name="beside"/> holds at and after <paramref name="index"/> with the entries; <paramref name="count"/> is
    /// how many it holds then.</summary>
    private void Shift<T>(ref T?[]? beside, int index, int removed, int added, int count) where T : class
    {
        if (beside is null) return;
        if (beside.Length < _starts.Length) Array.Resize(ref beside, _starts.Length);
        Array.Copy(beside, index + removed, beside, index + added, count - index - added);
        beside[added == 0 ? count : index] = null;
    }

    /// <summary>Split the node after its first <paramref name="kept"/> entries, which it keeps: the right part, and the
    /// key between the two. A leaf's separator is the right part's first key; an internal node gives up the key after the
    /// ones it keeps.</summary>
    public BTreeNode SplitAfter(int kept, out byte[] separator)
    {
        separator = Key(kept).ToArray();
        int first = IsLeaf ? kept : kept + 1, from = IsLeaf ? _starts[first] : PointerAt(first), count = Count - first;
        int end = PageHeader.Bytes + End - from;
        byte[] page = end <= PageHeader.PageSize ? _arrays!.TakeArray() : new byte[end];
        page.AsSpan(0, PageHeader.Bytes).Clear();
        _page.AsSpan(from, End - from).CopyTo(page.AsSpan(PageHeader.Bytes));
        page.AsSpan(end).Clear();
        var starts = new int[count + 3];
        for (int i = 0; i <= count; i++) starts[i] = _starts[first + i] - from + PageHeader.Bytes;
        var right = new BTreeNode(IsLeaf, page, starts, count, _arrays) { RunGoesTo = Math.Max(0, RunGoesTo - kept), LeadsToChains = LeadsToChains };
        if (RunGoesTo > kept) RunGoesTo = 0;
        if (_pending is not null) right._pending = Part(_pending, first, count, starts.Length);
        if (_nodes is not null) right._nodes = Part(_nodes, first, count + 1, starts.Length);
        Truncate(kept);
        return right;
    }

    private static T?[] Part<T>(T?[] beside, int from, int count, int room) where T : class
    {
        var part = new T?[room];
        Array.Copy(beside, from, part, 0, count);
        return part;
    }

    private void Truncate(int kept)
    {
        int end = _starts[kept];
        if (_page.Length > PageHeader.PageSize && end <= PageHeader.PageSize) Narrow(end);
        else _page.AsSpan(end).Clear();
        if (_pending is not null) Array.Clear(_pending, kept, _pending.Length - kept);
        if (_nodes is not null) Array.Clear(_nodes, kept + 1, _nodes.Length - kept - 1);
        Count = kept;
    }

    /// <summary>Add every entry of <paramref name="right"/>, the sibling to the right, after the node's own; between two internal nodes
    /// with <paramref name="separator"/>, the key that parted them.</summary>
    public void Absorb(ReadOnlySpan<byte> separator, BTreeNode right)
    {
        int end = End, own = Count + (IsLeaf ? 0 : 1), body = end + (IsLeaf ? 0 : 2 + separator.Length), total = body + right.Bytes;
        if (total > _page.Length) Widen(end, total);
        if (!IsLeaf)
        {
            BinaryPrimitives.WriteUInt16LittleEndian(_page.AsSpan(end), (ushort)separator.Length);
            separator.CopyTo(_page.AsSpan(end + 2));
        }
        right._page.AsSpan(PageHeader.Bytes, right.Bytes).CopyTo(_page.AsSpan(body));
        Count = own + right.Count;
        LeadsToChains |= right.LeadsToChains;
        if (Count >= _starts.Length) Array.Resize(ref _starts, Count + 3);
        for (int i = 0; i <= right.Count; i++) _starts[own + i] = right._starts[i] - PageHeader.Bytes + body;
        if (IsLeaf) Join(ref _pending, own, right._pending, right.Count);
        else Join(ref _nodes, own, right._nodes, right.ChildCount);
    }

    private void Join<T>(ref T?[]? beside, int own, T?[]? right, int count) where T : class
    {
        if (beside is null && right is null) return;
        if (beside is null || beside.Length < _starts.Length) Array.Resize(ref beside, _starts.Length);
        if (right is not null) Array.Copy(right, 0, beside, own, count);
    }

    /// <summary>The page a checkpoint writes, everything in place but the header.</summary>
    public byte[] PageToWrite()
    {
        if (End > PageHeader.PageSize) throw new InvalidOperationException($"a page body holds {PageHeader.BodyBytes} bytes, not {Bytes}");
        if (_page.Length > PageHeader.PageSize) Narrow(End);
        return _page;
    }

    /// <summary>The checkpoint that wrote this node to <paramref name="page"/> is made: the node is that page from now on and is not changed again. Its children and its values
    /// are read from their pages.</summary>
    public void Settle(PagePointer page)
    {
        Page = page;
        (_nodes, _pending) = (null, null);
    }
}
