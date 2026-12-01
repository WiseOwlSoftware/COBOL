// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Buffers.Binary;

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>⛔ THE PAGE CODEC OF A TREE NODE (docs/rearchitecture/DESIGN-runtime-library.md 2.2.1.4's INTERNAL and LEAF
/// bodies): the one place a <see cref="BTreeNode"/> becomes a page body and a page body a node, and the sizes the layout gives
/// an entry, which the edit engine's split and underflow arithmetic (<see cref="BTreeNode.Bytes"/>) and
/// <see cref="ValueStore"/>'s inline-or-overflow choice read.
/// <para>INTERNAL: the leftmost child POINTER, then per key {key length (2), key, child POINTER}. LEAF: per entry
/// {key length (2), value length (4), key, value}; a value length with bit 31 set is an OVERFLOW REFERENCE of
/// <see cref="OverflowReferenceBytes"/> bytes: the chain's head POINTER and the value's total length.</para></summary>
internal static class BTreeNodeCodec
{
    /// <summary>A leaf entry's fixed part: its key length (2) and value length (4).</summary>
    public const int LeafEntryHeaderBytes = 2 + 4;

    /// <summary>An internal entry's fixed part: its key length (2) and child POINTER.</summary>
    public const int InternalEntryOverheadBytes = 2 + PagePointer.Bytes;

    /// <summary>An overflow value's reference in its leaf: the chain's head POINTER and the total length (4).</summary>
    public const int OverflowReferenceBytes = PagePointer.Bytes + 4;

    private const uint OverflowBit = 0x8000_0000;

    /// <summary>The bytes a leaf entry of <paramref name="key"/> and <paramref name="slot"/> takes in a page body.</summary>
    public static int LeafEntryBytes(byte[] key, BTreeSlot slot) => LeafEntryHeaderBytes + key.Length + slot.StoredBytes;

    /// <summary>The page body of <paramref name="node"/>, which the flush has given every overflow value its chain.</summary>
    public static byte[] Encode(BTreeNode node)
    {
        var body = new byte[PageHeader.BodyBytes];
        var span = body.AsSpan();
        int at = 0;
        if (!node.IsLeaf)
        {
            node.Children[0].Pointer.Write(span);
            at = PagePointer.Bytes;
        }
        for (int i = 0; i < node.Keys.Count; i++)
        {
            var key = node.Keys[i];
            BinaryPrimitives.WriteUInt16LittleEndian(span[at..], (ushort)key.Length);
            at += 2;
            if (node.IsLeaf)
            {
                var slot = node.Slots[i];
                BinaryPrimitives.WriteUInt32LittleEndian(span[at..],
                    slot.Inline is { } inline ? (uint)inline.Length : OverflowBit | OverflowReferenceBytes);
                at += 4;
                key.CopyTo(span[at..]);
                at += key.Length;
                if (slot.Inline is { } bytes) bytes.CopyTo(span[at..]);
                else
                {
                    slot.Head.Write(span[at..]);
                    BinaryPrimitives.WriteUInt32LittleEndian(span[(at + PagePointer.Bytes)..], slot.Total);
                }
                at += slot.StoredBytes;
            }
            else
            {
                key.CopyTo(span[at..]);
                at += key.Length;
                node.Children[i + 1].Pointer.Write(span[at..]);
                at += PagePointer.Bytes;
            }
        }
        return body;
    }

    /// <summary>The inverse of <see cref="Encode"/> over <paramref name="page"/>, a whole page that verified through
    /// <paramref name="pointer"/> (2.2.1.6 R3), the node carrying that page; <c>null</c> for a body that is not a node of
    /// its kind (a page whose checksum holds over content no encoder wrote: damage).</summary>
    public static BTreeNode? Decode(ReadOnlySpan<byte> page, PagePointer pointer)
    {
        var header = PageHeader.Decode(page);
        if (header.Kind is not (PageKind.Leaf or PageKind.Internal)) return null;
        var body = page[PageHeader.Bytes..];
        var node = new BTreeNode(header.Kind == PageKind.Leaf) { Marks = header.Marks, Page = pointer };
        int at = 0;
        if (!node.IsLeaf)
        {
            node.Children.Add(new BTreeChild(PagePointer.Read(body), null));
            at = PagePointer.Bytes;
        }
        for (int i = 0; i < header.Entries; i++)
        {
            if (at + LeafEntryHeaderBytes > body.Length) return null;
            int keyLength = BinaryPrimitives.ReadUInt16LittleEndian(body[at..]);
            at += 2;
            if (keyLength > BTree.MaxKeyBytes) return null;
            if (node.IsLeaf)
            {
                uint word = BinaryPrimitives.ReadUInt32LittleEndian(body[at..]);
                at += 4;
                bool overflow = (word & OverflowBit) != 0;
                int stored = (int)(word & ~OverflowBit);
                if ((overflow && stored != OverflowReferenceBytes) || at + keyLength + stored > body.Length) return null;
                node.Keys.Add(body.Slice(at, keyLength).ToArray());
                at += keyLength;
                node.Slots.Add(overflow
                    ? new BTreeSlot(null, PagePointer.Read(body[at..]), BinaryPrimitives.ReadUInt32LittleEndian(body[(at + PagePointer.Bytes)..]), null)
                    : new BTreeSlot(body.Slice(at, stored).ToArray(), PagePointer.None, (uint)stored, null));
                at += stored;
            }
            else
            {
                if (at + keyLength + PagePointer.Bytes > body.Length) return null;
                node.Keys.Add(body.Slice(at, keyLength).ToArray());
                at += keyLength;
                node.Children.Add(new BTreeChild(PagePointer.Read(body[at..]), null));
                at += PagePointer.Bytes;
            }
        }
        return node;
    }
}
