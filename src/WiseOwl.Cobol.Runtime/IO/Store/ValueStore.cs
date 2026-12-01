// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>THE VALUES OF A TREE'S LEAVES (docs/rearchitecture/DESIGN-runtime-library.md 2.2.1.4): a value is inline in its leaf
/// when it is at most <see cref="BTree.MaxInlineValueBytes"/> and its whole entry fits <see cref="BTree.MaxLeafEntryBytes"/>,
/// otherwise an <see cref="OverflowChain"/> on the medium, which a change keeps PENDING in memory until the flush writes it
/// (<see cref="BTreeSlot.Pending"/>). Every read of a chain goes through <paramref name="file"/>'s stamped reads (2.2.1.6 R3), and
/// a chain that does not verify throws <see cref="TornPage"/>.</summary>
internal sealed class ValueStore(PagedFile file)
{
    /// <summary>The stamped page read a chain walk takes (<see cref="OverflowChain"/>'s read).</summary>
    private readonly Func<PagePointer, byte[], PageCheck> _read = (pointer, page) => file.Read(pointer, page);

    /// <summary>The slot a change writes for <paramref name="value"/> under <paramref name="key"/>: inline, or pending.</summary>
    public static BTreeSlot Make(ReadOnlySpan<byte> key, ReadOnlySpan<byte> value)
    {
        if (value.Length <= BTree.MaxInlineValueBytes && BTreeNodeCodec.LeafEntryHeaderBytes + key.Length + value.Length <= BTree.MaxLeafEntryBytes)
            return new BTreeSlot(value.ToArray(), PagePointer.None, (uint)value.Length, null);
        return new BTreeSlot(null, PagePointer.None, (uint)value.Length, value.ToArray());
    }

    /// <summary>The value of <paramref name="slot"/>, its overflow chain read and verified when it has one.</summary>
    public byte[] Read(BTreeSlot slot)
    {
        if ((slot.Inline ?? slot.Pending) is { } ready) return ready;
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

    /// <summary>A pending value written as its chain through <paramref name="sink"/> (once nothing before it was
    /// <paramref name="refused"/>, which a refused write sets); any other slot as it is.</summary>
    public static BTreeSlot Write(BTreeSlot slot, IPageSink sink, ref bool refused)
    {
        if (slot.Pending is not { } value) return slot;
        var head = refused ? PagePointer.None : OverflowChain.Write(sink, value);
        refused |= head.IsNone;
        return new BTreeSlot(null, head, (uint)value.Length, null);
    }

    /// <summary>The pages the flush writes for <paramref name="slot"/>: a pending value's chain.</summary>
    public static int PagesToWrite(BTreeSlot slot) => slot.Pending is { } value ? OverflowChain.PagesFor(value.Length) : 0;
}
