// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;
using System.Text;
using WiseOwl.Cobol.Runtime.IO.Store;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>The store's test caller and its AUDITOR.
/// <para>The caller writes records into the store's prime tree, under the ordinal order and keyed by the record id (4 bytes big-endian), one statement per record the way every
/// connector does: the entry, the edits, <see cref="PagedFile.Execute"/>. A record's value is its text (UTF-8, after a 2-byte
/// length); a record of <c>blobPages</c> k &gt; 0 pads its value to k overflow pages' payload.</para>
/// <para>The auditor walks a meta's trees from the RAW medium with its own decoder of the INTERNAL, LEAF and
/// OVERFLOW layouts, never through the engine.</para></summary>
internal static class StoreKit
{
    /// <summary><see cref="MetaPage.Describes"/> of the physical file at <paramref name="host"/>, read beside any run unit that
    /// holds it open (the page layer reads the stream its caller opens).</summary>
    public static StoreFormat DescribesAt(string host, out FixedFileAttributes? attributes)
    {
        using var stream = new FileStream(host, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete);
        return MetaPage.Describes(stream, out attributes);
    }

    /// <summary>A RELATIVE file's attributes (no keys).</summary>
    public static FixedFileAttributes Relative { get; } = new(FixedFileAttributes.Relative, false, 80, 80, []);

    /// <summary>The orders of the test caller's trees.</summary>
    public static StoreOrders Orders => StoreOrders.RecordNumbers;

    /// <summary>An INDEXED file with a prime key and one alternate key WITH DUPLICATES.</summary>
    public static FixedFileAttributes TwoKeyIndexed { get; } = new(FixedFileAttributes.Indexed, true, 10, 120,
    [
        new([new KeySegment(0, 8)], Duplicates: false, Suppress: null, Collation: ""),
        new([new KeySegment(8, 12)], Duplicates: true, Suppress: "*", Collation: ""),
    ]);

    /// <summary>A store that holds <paramref name="records"/> (each "id=text", a blob of three pages for the first) and was
    /// CLOSEd, over a fresh medium: the PREVIOUS file an <c>OPEN OUTPUT</c> recreates.</summary>
    public static MemoryPageMedium ClosedStore(params string[] records)
    {
        var (medium, _, store) = NewStore();
        for (int i = 0; i < records.Length; i++)
        {
            var (id, text) = (int.Parse(records[i].Split('=')[0]), records[i].Split('=')[1]);
            Assert.Equal(StoreStatus.Ok, Put(store, id, text, blobPages: i == 0 ? 3 : 0));
        }
        Assert.Equal(StoreStatus.Ok, store.Close());
        return medium;
    }

    /// <summary>The orders of a store whose prime tree has the order <paramref name="prime"/>.</summary>
    public static StoreOrders Under(IKeyOrder prime) => new(prime, [], HoldingsKeyOrder.RecordNumbers);

    /// <summary>A fresh medium holding a new empty relative store, created through <paramref name="unit"/>.</summary>
    public static (MemoryPageMedium Medium, MemoryPageMedium.Handle Handle, PagedFile Store) NewStore(bool coherent = true, string unit = "A", StoreOrders? orders = null)
    {
        var medium = new MemoryPageMedium();
        var handle = medium.Open(unit);
        Assert.Equal(StoreStatus.Ok, PagedFile.Create(handle, StoreKind.Of(Relative), coherent, orders ?? Orders, out var store, out _));
        return (medium, handle, store!);
    }

    /// <summary>Open the store on <paramref name="medium"/> through a new handle for <paramref name="unit"/>.</summary>
    public static (MemoryPageMedium.Handle Handle, StoreStatus Status, PagedFile? Store) OpenAs(MemoryPageMedium medium, string unit,
        bool writable = true, bool coherent = true, StoreOrders? orders = null)
    {
        var handle = medium.Open(unit);
        var status = PagedFile.Open(handle, writable, coherent, orders ?? Orders, out var store);
        return (handle, status, store);
    }

    // ── The test caller's statements ────────────────────────────────────────────────────────────────────────────

    /// <summary>WRITE or REWRITE record <paramref name="id"/> as <paramref name="text"/>, its value padded to
    /// <paramref name="blobPages"/> overflow pages: one statement.</summary>
    public static StoreStatus Put(PagedFile store, int id, string text, int blobPages = 0) =>
        Execute(store, edits => edits.Put(TreeId.Prime, Key(id), Value(text, blobPages)));

    /// <summary>Put <paramref name="key"/> → <paramref name="value"/> into the prime tree: one statement.</summary>
    public static StoreStatus PutOne(PagedFile store, byte[] key, byte[] value) =>
        Execute(store, edits => edits.Put(TreeId.Prime, key, value));

    /// <summary>DELETE record <paramref name="id"/>: one statement.</summary>
    public static StoreStatus Delete(PagedFile store, int id) => Execute(store, edits => edits.Delete(TreeId.Prime, Key(id)));

    /// <summary>One statement: the entry, and <paramref name="edits"/>.</summary>
    public static StoreStatus Execute(PagedFile store, Action<StatementEdits> edits)
    {
        if (store.Enter() is var entered and not StoreStatus.Ok) return entered;
        var statement = new StatementEdits();
        edits(statement.Clear());
        return store.Execute(statement, out _);
    }

    /// <summary>Every record the store's tree holds, read through stamped pointers; null when a page is torn ('30').</summary>
    public static SortedDictionary<int, string>? ReadAll(PagedFile store)
    {
        var records = new SortedDictionary<int, string>();
        if (Prime(store).First(out var cursor) != StoreStatus.Ok) return null;
        while (cursor.HasCurrent)
        {
            if (cursor.ReadValue(out var value) != StoreStatus.Ok) return null;
            records[(int)KeyOrders.PageOf(cursor.Key)] = Text(value);
            if (cursor.Next() != StoreStatus.Ok) return null;
        }
        return records;
    }

    /// <summary>The records as a "id=text;" string, or "TORN".</summary>
    public static string Show(PagedFile store) =>
        ReadAll(store) is { } r ? string.Concat(r.Select(kv => $"{kv.Key}={kv.Value};")) : "TORN";

    /// <summary>The store's prime tree.</summary>
    public static BTree Prime(PagedFile store) => store.Tree(TreeId.Prime);

    /// <summary>The marks of <paramref name="tree"/>'s root, as the edits so far left them.</summary>
    public static TreeMarks Marks(BTree tree) => tree.IsEmpty ? default : tree.Load(tree.ViewRoot).Marks;

    /// <summary>The key of record <paramref name="id"/>.</summary>
    public static byte[] Key(int id) => KeyOrders.PageKey((uint)id);

    /// <summary>The value of a record of <paramref name="text"/> padded to <paramref name="blobPages"/> overflow pages.</summary>
    public static byte[] Value(string text, int blobPages)
    {
        var utf8 = Encoding.UTF8.GetBytes(text);
        var value = new byte[blobPages == 0 ? 2 + utf8.Length : blobPages * OverflowChain.PayloadBytes];
        BinaryPrimitives.WriteUInt16LittleEndian(value, (ushort)utf8.Length);
        utf8.CopyTo(value, 2);
        return value;
    }

    private static string Text(byte[] value) =>
        Encoding.UTF8.GetString(value, 2, BinaryPrimitives.ReadUInt16LittleEndian(value));

    // ── The auditor ─────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The meta in <paramref name="slot"/> as the medium stood just after write <paramref name="seq"/>; null when none verifies there.</summary>
    public static MetaPage? MetaAt(MemoryPageMedium medium, uint slot, long seq) => MetaPage.Decode(medium.SnapshotAt(slot, seq), slot);

    /// <summary>Every page <paramref name="meta"/> leads to but the log's: its trees with their overflow chains, its two lists and its head facts; whether all of them verify in
    /// <paramref name="whole"/>.</summary>
    public static HashSet<uint> Reached(MemoryPageMedium medium, MetaPage meta, long seq, out bool whole)
    {
        var pages = new HashSet<uint>();
        whole = true;
        foreach (var root in (PagePointer[])[meta.PrimeRoot, .. meta.AlternateRoots, meta.TransactionsRoot, meta.UndoRoot, meta.HoldingsRoot])
            whole &= WalkTree(medium, root, seq, pages, null);
        whole &= WalkChain(medium, meta.FreeList, seq, pages) & WalkChain(medium, meta.PendingList, seq, pages);
        if (!meta.HeadFacts.IsNone) whole &= Verified(medium, meta.HeadFacts, seq) is not null && pages.Add(meta.HeadFacts.Page);
        return pages;
    }

    /// <summary>The rule a checkpoint may never break, over every write the medium received after write <paramref name="fromSeq"/>: a page that a meta standing in a slot at that moment
    /// leads to is not written, and a page of the log that such a meta may lead through is only added to (the records behind its start stay what they were).</summary>
    public static void AssertNoNeededPageWritten(MemoryPageMedium medium, long fromSeq = 0)
    {
        for (int i = 0; i < medium.Writes.Count; i++)
        {
            var w = medium.Writes[i];
            if (w.Seq <= fromSeq || w.Page < MetaPage.MetaPages || w.Unit is "poke" or "previous") continue;
            for (uint slot = 0; slot < MetaPage.MetaPages; slot++)
            {
                if (MetaAt(medium, slot, w.Seq - 1) is not { } meta) continue;
                var needed = Reached(medium, meta, w.Seq - 1, out bool whole);
                Assert.True(whole, $"before write #{w.Seq} the meta of generation {meta.Generation} leads to a page that does not verify");
                Assert.False(needed.Contains(w.Page), $"write #{w.Seq} by {w.Unit} writes page {w.Page}, which the meta of generation {meta.Generation} leads to");
            }
        }
    }

    /// <summary>Walk the tree at <paramref name="root"/> by 2.2.1.4's layouts — INTERNAL: the leftmost child POINTER, then
    /// per key {key length (2), key, child POINTER}; LEAF: per entry {key length (2), value length (4; bit 31: an
    /// OVERFLOW reference of a head POINTER and a total length), key, value} — adding every verified page, the overflow
    /// chains' included, to <paramref name="into"/> and handing each leaf entry to <paramref name="entry"/> (an overflow
    /// value as null); false when a page did not verify.</summary>
    private static bool WalkTree(MemoryPageMedium medium, PagePointer root, long seq, HashSet<uint> into, Action<byte[], byte[]?>? entry)
    {
        if (root.IsNone) return true;
        if (ReadNode(medium, root, seq) is not { } node) return false;
        into.Add(root.Page);
        bool whole = true;
        if (node.Kind == PageKind.Internal)
        {
            foreach (var child in node.Children) whole &= WalkTree(medium, child, seq, into, entry);
            return whole;
        }
        for (int i = 0; i < node.Keys.Count; i++)
        {
            var value = node.Values[i];
            if (value.Inline is null) whole &= WalkChain(medium, value.Head, seq, into);
            entry?.Invoke(node.Keys[i], value.Inline);
        }
        return whole;
    }

    /// <summary>A B+ tree node as the auditor decodes it from the raw medium: INTERNAL — the leftmost child
    /// POINTER, then per key {key length (2), key, child POINTER}; LEAF — per entry {key length (2), value length (4; bit
    /// 31: an OVERFLOW reference of a head POINTER and a total length), key, value}. <see cref="UsedBytes"/> is the
    /// body's used length.</summary>
    internal sealed record RawNode(uint Page, PageKind Kind, List<byte[]> Keys, List<PagePointer> Children, List<RawValue> Values, int UsedBytes,
        TreeMarks Marks);

    /// <summary>A leaf value as the auditor decodes it: inline bytes, or an overflow chain's head and total length.</summary>
    internal readonly record struct RawValue(byte[]? Inline, PagePointer Head, uint Total);

    /// <summary>The node <paramref name="pointer"/> names, decoded from the medium as it stood after write
    /// <paramref name="seq"/> (the latest when -1); null when the page does not verify against the stamp.</summary>
    public static RawNode? ReadNode(MemoryPageMedium medium, PagePointer pointer, long seq = -1)
    {
        var page = Verified(medium, pointer, seq < 0 ? medium.LastSeq : seq);
        if (page is null) return null;
        var h = PageHeader.Decode(page);
        Assert.True(h.Kind is PageKind.Internal or PageKind.Leaf, $"page {pointer.Page} is a {h.Kind} page, not a tree node");
        Assert.InRange(h.Next, 0u, h.Kind == PageKind.Leaf ? h.Entries : 0u);   // no sibling pointers: a leaf says where its run of rising keys goes on
        var body = page.AsSpan(PageHeader.Bytes);
        var node = new RawNode(pointer.Page, h.Kind, [], [], [], 0, h.Marks);
        int at = 0;
        if (h.Kind == PageKind.Internal)
        {
            node.Children.Add(PagePointer.Read(body));
            at = PagePointer.Bytes;
        }
        for (int i = 0; i < h.Entries; i++)
        {
            int keyLength = BinaryPrimitives.ReadUInt16LittleEndian(body[at..]);
            if (h.Kind == PageKind.Internal)
            {
                node.Keys.Add(body.Slice(at + 2, keyLength).ToArray());
                at += 2 + keyLength;
                node.Children.Add(PagePointer.Read(body[at..]));
                at += PagePointer.Bytes;
                continue;
            }
            uint word = BinaryPrimitives.ReadUInt32LittleEndian(body[(at + 2)..]);
            at += 6;
            node.Keys.Add(body.Slice(at, keyLength).ToArray());
            at += keyLength;
            int stored = (int)(word & 0x7FFF_FFFF);
            if ((word & 0x8000_0000) != 0)
            {
                Assert.Equal(16, stored);
                node.Values.Add(new RawValue(null, PagePointer.Read(body[at..]), BinaryPrimitives.ReadUInt32LittleEndian(body[(at + 12)..])));
            }
            else node.Values.Add(new RawValue(body.Slice(at, stored).ToArray(), PagePointer.None, (uint)stored));
            at += stored;
        }
        return node with { UsedBytes = at };
    }

    private static bool WalkChain(MemoryPageMedium medium, PagePointer head, long seq, HashSet<uint> into)
    {
        var at = head;
        while (!at.IsNone)
        {
            if (Verified(medium, at, seq) is not { } page) return false;
            into.Add(at.Page);
            var h = PageHeader.Decode(page);
            at = (h.Flags & 1) != 0 ? PagePointer.None
                : new PagePointer(h.Next, BinaryPrimitives.ReadUInt64LittleEndian(page.AsSpan(PageHeader.Bytes)));
        }
        return true;
    }

    private static byte[]? Verified(MemoryPageMedium medium, PagePointer pointer, long seq)
    {
        if (pointer.IsNone) return null;
        var page = medium.SnapshotAt(pointer.Page, seq);
        return PageHeader.Check(page, pointer.Page, pointer.Generation) == PageCheck.Whole ? page : null;
    }
}
