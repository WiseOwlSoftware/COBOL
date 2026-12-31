// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;
using System.Text;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Runtime.Values.Text;
using Xunit;
using Xunit.Abstractions;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>
/// ⛔ THE TREE STORE KEEPS ITS RECORDS RIGHT (docs/rearchitecture/DESIGN-runtime-library.md §2.2.1.4 and 2.2.1.11): a page
/// served at an older version under a stamped pointer is refused as torn at the read (R3), and so is an old or torn overflow
/// page; a cursor goes on from its key after another run unit's changes, or after an edit, and agrees with a
/// sorted model; the pages of a dropped record of thousands of overflow pages are free again;
/// and the key orders, a START under a locale sequence and the key limit follow their rules.
/// </summary>
[Collection("process-globals")]
public sealed class BTreeShapeTests(ITestOutputHelper output)
{
    [Fact]
    public void A_page_served_at_an_older_version_under_a_stamped_pointer_is_refused_as_torn_at_the_read()
    {
        var (medium, _, store) = StoreKit.NewStore(coherent: false);
        for (long record = 1; record <= 400; record++)
        {
            Assert.Equal(StoreStatus.Ok, StoreKit.PutOne(store, KeyOrders.RecordNumberKey((ulong)(record % 250 + 1)), Frame(record)));
            if (record % 20 == 0) Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint());
        }
        var root = store.Meta.PrimeRoot;
        while (medium.Writes.Count(w => w.Page == root.Page) < 2)
        {
            Assert.Equal(StoreStatus.Ok, StoreKit.PutOne(store, KeyOrders.RecordNumberKey(1), Frame(medium.LastSeq)));
            Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint());
            root = store.Meta.PrimeRoot;
        }
        Assert.Equal(PageKind.Internal, StoreKit.ReadNode(medium, root)!.Kind);
        medium.ServeOlder(root.Page);
        store.DropCache();   // the store's page cache (2.2.1.13) holds the page as this store wrote it; the medium's version is what a COLD read meets
        var tree = StoreKit.Prime(store);
        Assert.Equal(StoreStatus.PermanentError, tree.TryGet(KeyOrders.RecordNumberKey(1), out _));
        Assert.Equal(StoreStatus.PermanentError, tree.First(out var cursor));
        Assert.False(cursor.HasCurrent);
        Assert.Equal(StoreStatus.PermanentError, tree.Seek(KeyOrders.RecordNumberKey(9), SeekRelation.GreaterOrEqual, out _));
        // A statement that meets the stale page changes nothing: its record is not in the log.
        long before = medium.LastSeq;
        Assert.Equal(StoreStatus.PermanentError, StoreKit.PutOne(store, KeyOrders.RecordNumberKey(7), Frame(7)));
        Assert.Equal(before, medium.LastSeq);
        Assert.Null(StoreKit.ReadAll(store));
    }

    [Fact]
    public void An_overflow_page_served_old_or_torn_fails_the_read_of_its_value_and_its_deletion()
    {
        var (medium, _, store) = StoreKit.NewStore(coherent: false);
        PagePointer head;
        int version = 0;
        do
        {
            Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, 2, $"version {++version}", blobPages: 2));
            Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint());
            head = StoreKit.ReadNode(medium, store.Meta.PrimeRoot)!.Values[0].Head;
        }
        while (medium.Writes.Count(w => w.Page == head.Page) < 2);   // until the pages of a version before it are used again
        medium.ServeOlder(head.Page);
        store.DropCache();   // the store's page cache (2.2.1.13) holds the page as this store wrote it; the medium's version is what a COLD read meets
        Assert.Equal(StoreStatus.Ok, StoreKit.Prime(store).First(out var cursor));
        Assert.Equal(StoreStatus.PermanentError, cursor.ReadValue(out _));
        long before = medium.LastSeq;
        Assert.Equal(StoreStatus.PermanentError, StoreKit.Delete(store, 2));
        Assert.Equal(before, medium.LastSeq);
        Assert.Equal(StoreStatus.Ok, StoreKit.Prime(store).Holds(StoreKit.Key(2), out bool there));
        Assert.True(there, "a refused DELETE leaves the record's entry");
    }

    /// <summary>A read hands its caller arrays of the caller's own: a caller that changes the key or the value it was given changes
    /// nothing a later read of the cached node answers.</summary>
    [Fact]
    public void A_key_or_value_a_read_returned_is_not_the_cached_nodes()
    {
        var (_, _, store) = StoreKit.NewStore(coherent: false);
        Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, 1, "first"));
        var tree = StoreKit.Prime(store);
        byte[] key = StoreKit.Key(1);
        Assert.Equal(StoreStatus.Ok, tree.TryGet(key, out byte[]? storedKey, out byte[]? value));
        byte[] expected = [.. value!];
        Array.Clear(storedKey!);
        Array.Clear(value!);
        Assert.Equal(StoreStatus.Ok, tree.First(out var cursor));
        Assert.Equal(key, cursor.Key);
        Array.Clear(cursor.Key);
        Assert.Equal(key, cursor.Key);
        Assert.Equal(StoreStatus.Ok, cursor.ReadValue(out value));
        Assert.Equal(expected, value);
        Array.Clear(value);
        Assert.Equal(StoreStatus.Ok, StoreKit.Prime(store).TryGet(key, out value));
        Assert.Equal(expected, value);
    }

    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void A_cursor_steps_on_from_its_key_through_the_changes_of_another_run_unit(bool checkpoints)
    {
        var (medium, _, store) = StoreKit.NewStore();
        for (int id = 10; id <= 2000; id += 10) Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, id, $"a{id}"));
        Assert.Equal(StoreStatus.Ok, store.Close());
        var (_, sa, a) = StoreKit.OpenAs(medium, "A");
        var (_, sb, b) = StoreKit.OpenAs(medium, "B");
        Assert.Equal(StoreStatus.Ok, sa);
        Assert.Equal(StoreStatus.Ok, sb);
        Assert.Equal(StoreStatus.Ok, a!.Enter());
        var tree = StoreKit.Prime(a);
        Assert.Equal(StoreStatus.Ok, tree.Seek(StoreKit.Key(500), SeekRelation.Equal, out var cursor));
        Assert.True(cursor.HasCurrent);
        // B's statements change the tree around A's position; its checkpoints put the pages elsewhere and use the ones they left again.
        Assert.Equal(StoreStatus.Ok, StoreKit.Put(b!, 505, "b505"));
        Assert.Equal(StoreStatus.Ok, StoreKit.Delete(b!, 510));
        for (int id = 3000; id < 3040; id++)
        {
            Assert.Equal(StoreStatus.Ok, StoreKit.Put(b!, id, $"b{id}"));
            if (checkpoints && id % 10 == 0) Assert.Equal(StoreStatus.Ok, b!.MakeCheckpoint());
        }
        Assert.Equal(StoreStatus.Ok, a.Enter());
        Assert.Equal(StoreStatus.Ok, cursor.Next());
        Assert.Equal(StoreKit.Key(505), cursor.Key);
        Assert.Equal(StoreStatus.Ok, cursor.Next());
        Assert.Equal(StoreKit.Key(520), cursor.Key);
        Assert.Equal(StoreStatus.Ok, cursor.Previous());
        Assert.Equal(StoreKit.Key(505), cursor.Key);
        StoreKit.AssertNoNeededPageWritten(medium);
    }

    [Fact]
    public void A_cursor_stepped_after_an_edit_of_the_node_it_stands_on_goes_on_from_its_key()
    {
        // An edit of a leaf that is only in memory changes it IN PLACE and leaves the root the same, so a
        // cursor that compares roots steps through the shifted lists: the entry twice, or one skipped.
        var (_, _, store) = StoreKit.NewStore(coherent: false);
        var tree = StoreKit.Prime(store);
        foreach (int id in new[] { 1, 2, 3 }) Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, id, $"v{id}"));
        Assert.Equal(StoreStatus.Ok, tree.Seek(StoreKit.Key(1), SeekRelation.Equal, out var cursor));
        Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, 0, "v0"));
        Assert.Equal(StoreStatus.Ok, cursor.Next());
        Assert.Equal(StoreKit.Key(2), cursor.Key);                    // not 1 again
        Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, 4, "v4"));
        Assert.Equal(StoreStatus.Ok, StoreKit.Delete(store, 1));
        Assert.Equal(StoreStatus.Ok, cursor.Next());
        Assert.Equal(StoreKit.Key(3), cursor.Key);                    // not 4: 3 is not skipped
        Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, 3, "w3"));
        Assert.Equal(StoreStatus.Ok, cursor.ReadValue(out var value));
        Assert.Equal(StoreKit.Value("w3", 0), value);                 // the current key's value as the edit left it
        Assert.Equal(StoreStatus.Ok, StoreKit.Delete(store, 3));
        Assert.Throws<InvalidOperationException>(() => cursor.ReadValue(out _));   // a deleted current entry: the caller's defect
        Assert.Equal(StoreStatus.Ok, cursor.Previous());
        Assert.Equal(StoreKit.Key(2), cursor.Key);
    }

    [Theory]
    [InlineData(3401, true)]
    [InlineData(3402, false)]
    public void A_cursor_stepped_between_edits_and_checkpoints_agrees_with_a_sorted_model(int seed, bool forward)
    {
        var (medium, _, store) = StoreKit.NewStore(coherent: false);
        var tree = StoreKit.Prime(store);
        var model = new SortedDictionary<int, string>();
        for (int id = 10; id <= 12000; id += 10)
        {
            Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, id, $"v{id}"));
            model[id] = $"v{id}";
        }
        Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint());
        Assert.True(Levels(medium, store).Count >= 2, "a tree of two levels or more");
        var random = new Random(seed);
        Assert.Equal(StoreStatus.Ok, forward ? tree.First(out var cursor) : tree.Last(out cursor));
        int steps = 0;
        while (cursor.HasCurrent)
        {
            int current = (int)KeyOrders.PageOf(cursor.Key);
            Assert.True(model.ContainsKey(current), $"step {steps}: the cursor is on {current}, which the model does not hold");
            for (int edits = random.Next(4); edits > 0; edits--)
            {
                int key = random.Next(1, 12100);
                switch (random.Next(3))
                {
                    case 0:
                        Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, key, $"p{key}"));
                        model[key] = $"p{key}";
                        break;
                    case 1 when model.Count > 0:
                        int victim = random.Next(5) == 0 ? current : model.Keys.ElementAt(random.Next(model.Count));
                        Assert.Equal(StoreStatus.Ok, StoreKit.Delete(store, victim));
                        model.Remove(victim);
                        break;
                    default:
                        if (!model.ContainsKey(current)) break;
                        Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, current, $"r{current}"));
                        model[current] = $"r{current}";
                        break;
                }
            }
            if (model.TryGetValue(current, out var text))
            {
                Assert.Equal(StoreStatus.Ok, cursor.ReadValue(out var value));
                Assert.Equal(StoreKit.Value(text, 0), value);
            }
            if (++steps % 97 == 0) Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint());   // a checkpoint between steps
            int? expected = forward ? model.Keys.Where(k => k > current).Cast<int?>().FirstOrDefault()
                : model.Keys.Where(k => k < current).Cast<int?>().LastOrDefault();
            Assert.Equal(StoreStatus.Ok, forward ? cursor.Next() : cursor.Previous());
            Assert.True(expected is null ? !cursor.HasCurrent : cursor.HasCurrent && cursor.Key.SequenceEqual(StoreKit.Key(expected.Value)),
                $"step {steps} from {current}: expected {expected?.ToString() ?? "none"}, got {(cursor.HasCurrent ? KeyOrders.PageOf(cursor.Key) : "none")}");
        }
        Assert.True(steps > 1000, $"{steps} steps");
    }

    /// <summary>The record is legal (2.2.1.4: the host's record size); its pages, and a log record longer than the log's segments usually are, come and go with it.</summary>
    [Theory]
    [InlineData(1000)]   // about 4 MB
    [InlineData(2069)]   // 8 MiB
    public void The_pages_of_a_dropped_record_of_thousands_of_overflow_pages_are_free_again(int blobPages)
    {
        var (medium, _, store) = StoreKit.NewStore();
        Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, 1, "big", blobPages));
        Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, 2, "small"));
        Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, 3, "big3", blobPages));
        Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint());
        Assert.Equal(StoreStatus.Ok, StoreKit.Delete(store, 1));
        Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, 3, "short"));   // a REWRITE to a short value: the same path
        Assert.Equal("2=small;3=short;", StoreKit.Show(store));
        // A record dropped before a checkpoint wrote it: nothing of it but its log records was ever in the file.
        Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, 4, "big4", blobPages));
        Assert.Equal(StoreStatus.Ok, StoreKit.Delete(store, 4));
        Assert.Equal(StoreStatus.Ok, store.Close());
        var (_, status, opened) = StoreKit.OpenAs(medium, "B");
        Assert.Equal(StoreStatus.Ok, status);
        Assert.Equal("2=small;3=short;", StoreKit.Show(opened!));
        int free = opened!.Account().Count(p => p.Value is "free" or "wait");
        Assert.True(free >= 2 * blobPages, $"{free} pages are free");
    }

    [Fact]
    public void The_key_orders_compare_as_their_rules_state()
    {
        // ORDINAL: unsigned bytes, a shorter key below a longer one it begins; prefixes compare their leading positions.
        Assert.True(KeyOrders.Ordinal.Compare([0x01], [0xFF]) < 0);
        Assert.True(KeyOrders.Ordinal.Compare([0x41], [0x41, 0x00]) < 0);
        Assert.Equal(0, KeyOrders.Ordinal.ComparePrefix([0x41, 0x42, 0x43], [0x41, 0x42]));
        // NUMERIC: a relative record number big-endian, so byte order is numeric order.
        Assert.True(KeyOrders.Ordinal.Compare(KeyOrders.RecordNumberKey(255), KeyOrders.RecordNumberKey(256)) < 0);
        // WEIGHTED: the declared alphabet "ZYX…A" (§2023:12.3.7.4 GR7) reverses the letters' order.
        var reversed = new WeightedKeyOrder(null, BTreeModelTests.ReversedAlphabet(), 2);
        Assert.True(reversed.Compare("ZZ"u8, "AA"u8) < 0);
        Assert.True(reversed.ComparePrefix("ZA"u8, "Z"u8) == 0);
        Assert.True(reversed.ComparePrefix("ZA"u8, "Y"u8) < 0);
        // WEIGHTED with a CODE-SET and no COLLATING SEQUENCE: the bytes decoded, then the native order (§2023:12.4.5.7.4 GR4).
        var codeSet = new CodeSetConversion(Enumerable.Range(0, 256).Select(u => (char)(255 - u)).ToArray());
        var decoded = new WeightedKeyOrder(codeSet, null, 2);
        Assert.True(decoded.Compare([0x01], [0x02]) > 0);
        // COMPOSITE: the key part's order, then the release ordinal; a prefix compares the key part only.
        var composite = new CompositeKeyOrder(KeyOrders.Ordinal);
        Assert.True(composite.Compare(CompositeKeyOrder.Compose("AB"u8, 9), CompositeKeyOrder.Compose("AC"u8, 1)) < 0);
        Assert.True(composite.Compare(CompositeKeyOrder.Compose("AB"u8, 1), CompositeKeyOrder.Compose("AB"u8, 2)) < 0);
        Assert.Equal(0, composite.ComparePrefix(CompositeKeyOrder.Compose("ABC"u8, 7), "AB"u8));
        // PREFIX NARROWING: every order that compares position by position (§2023:8.8.4.2.7 GR1) narrows a prefix of every
        // length; a LOCALE-BASED sequence (§2023:8.8.4.2.11) only a prefix as long as the key, which §2023:14.9.41.4 GR17c then
        // truncates nothing of, and a composite key over one the same.
        Assert.True(KeyOrders.Ordinal.PrefixNarrows(1));
        Assert.True(reversed.PrefixNarrows(1));
        Assert.True(decoded.PrefixNarrows(1));
        Assert.True(composite.PrefixNarrows(1));
        var locale = new WeightedKeyOrder(null, new LocaleCollation("root"), 2);
        Assert.False(locale.PrefixNarrows(1));
        Assert.True(locale.PrefixNarrows(2));
        Assert.False(new CompositeKeyOrder(locale).PrefixNarrows(1));
        Assert.True(new CompositeKeyOrder(locale).PrefixNarrows(2));
        // Why: "áa" is below "ab" (primary a,a < a,b), while its one-character prefix "á" is above "ab"'s "a" (secondary).
        Assert.True(locale.Compare(Latin1("áa"), Latin1("ab")) < 0);
        Assert.True(locale.ComparePrefix(Latin1("áa"), Latin1("á")) == 0);
        Assert.True(locale.ComparePrefix(Latin1("ab"), Latin1("á")) < 0);
        // A whole-length prefix is the order itself: nothing is truncated.
        Assert.Equal(Math.Sign(locale.Compare(Latin1("ab"), Latin1("áa"))), Math.Sign(locale.ComparePrefix(Latin1("ab"), Latin1("áa"))));
        // A key or prefix longer than the key's length is the caller's defect (GR14 bounds a START's length by the key's),
        // refused for every weighted order, positional or not.
        Assert.Throws<ArgumentException>(() => locale.Compare(Latin1("abc"), Latin1("ab")));
        Assert.Throws<ArgumentException>(() => locale.ComparePrefix(Latin1("ab"), Latin1("abc")));
        Assert.Throws<ArgumentException>(() => reversed.Compare("ZZ"u8, "ZZZ"u8));
    }

    /// <summary>⛔ A START'S PARTIAL KEY UNDER A LOCALE-BASED SEQUENCE IS THE SEQUENTIAL SEARCH §2023:14.9.41.4 GR17 STATES
    ///: <i>"the file is searched sequentially"</i> for EQUAL and the GREATER relations, <i>"in reverse
    /// order"</i> for the LESS ones, each stored key truncated to the partial key's length. Under the root locale the keys
    /// order "áa" &lt; "ab" &lt; "ác" &lt; "ad" while their one-character prefixes are á, a, á, a, so the qualifying entries
    /// are not one run of the key order and a binary search answered "ác" for NOT LESS THAN "á" (GR17 c) takes "áa") and
    /// "ab" for LESS THAN "á" (GR17 d) takes "ad").</summary>
    [Fact]
    public void A_START_prefix_under_a_locale_sequence_is_the_sequential_search_of_GR17()
    {
        var order = new WeightedKeyOrder(null, new LocaleCollation("root"), 2);
        var (medium, _, store) = StoreKit.NewStore(orders: StoreKit.Under(order));
        foreach (var key in new[] { "ad", "áa", "ác", "ab" }) Assert.Equal(StoreStatus.Ok, StoreKit.PutOne(store, Latin1(key), Latin1(key)));
        var read = StoreKit.Prime(store);
        Assert.Equal(StoreStatus.Ok, read.First(out var walk));
        var inOrder = new List<string>();
        for (; walk.HasCurrent; Assert.Equal(StoreStatus.Ok, walk.Next())) inOrder.Add(Encoding.Latin1.GetString(walk.Key));
        Assert.Equal(new[] { "áa", "ab", "ác", "ad" }, inOrder);

        string? Start(string prefix, SeekRelation relation)
        {
            Assert.Equal(StoreStatus.Ok, read.Seek(Latin1(prefix), relation, out var cursor, prefix: true));
            return cursor.HasCurrent ? Encoding.Latin1.GetString(cursor.Key) : null;
        }
        Assert.Equal("áa", Start("á", SeekRelation.GreaterOrEqual));
        Assert.Equal("áa", Start("á", SeekRelation.Equal));
        Assert.Null(Start("á", SeekRelation.GreaterThan));          // no prefix is above "á": the invalid key condition
        Assert.Equal("ad", Start("á", SeekRelation.LessThan));
        Assert.Equal("ad", Start("á", SeekRelation.LessOrEqual));
        Assert.Equal("ab", Start("a", SeekRelation.Equal));
        Assert.Equal("áa", Start("a", SeekRelation.GreaterThan));
        Assert.Equal("ad", Start("a", SeekRelation.LessOrEqual));
        Assert.Null(Start("a", SeekRelation.LessThan));
        // The cursor a search leaves steps on in key order, like any other (READ NEXT after the START).
        Assert.Equal(StoreStatus.Ok, read.Seek(Latin1("á"), SeekRelation.GreaterOrEqual, out var after, prefix: true));
        Assert.Equal(StoreStatus.Ok, after.Next());
        Assert.Equal("ab", Encoding.Latin1.GetString(after.Key));
        // A key longer than the record key is refused at the edit that would store it, before it can reach a START.
        long before = medium.LastSeq;
        Assert.Throws<ArgumentException>(() => { StoreKit.PutOne(store, Latin1("abc"), Latin1("abc")); });
        Assert.Equal(before, medium.LastSeq);
    }

    private static byte[] Latin1(string text) => Encoding.Latin1.GetBytes(text);

    [Fact]
    public void A_key_past_the_limit_is_the_callers_defect_and_a_long_key_with_a_long_value_overflows()
    {
        var (_, _, store) = StoreKit.NewStore(coherent: false);
        Assert.Throws<ArgumentException>(() => { StoreKit.PutOne(store, new byte[BTree.MaxStoredKeyBytes + 1], []); });
        // A 1 016-byte key with a 1 016-byte value: inline by the value's limit, but the entry would pass half a page.
        Assert.Equal(StoreStatus.Ok, StoreKit.PutOne(store, new byte[BTree.MaxKeyBytes], new byte[BTree.MaxInlineValueBytes]));
        Assert.Equal(1 + 1, store.Dirty);   // the leaf and one overflow page
        Assert.Equal(StoreStatus.Ok, StoreKit.PutOne(store, [0x01], new byte[BTree.MaxInlineValueBytes]));
        Assert.Equal(1 + 1, store.Dirty);   // a short key's 1 016-byte value is inline
    }

    /// <summary>The frame of relative record <paramref name="record"/> in these tests.</summary>
    /// <summary>Runs of rising keys fill the leaves they leave behind, wherever they are in the tree and however many go on beside each other: an alternate key WITH DUPLICATES has a run for every value,
    /// its release ordinals, and a load meets the values in any order. Every page is dropped from memory now and then, so what a leaf knows of its run is what its page says.</summary>
    [Theory]
    [InlineData(1)]
    [InlineData(40)]
    public void Runs_of_rising_keys_side_by_side_fill_their_leaves(int runs)
    {
        const int others = 200;
        int records = 40_000 + 3_000 * runs;   // the leaf each run goes on in is part empty, whatever the rule: they are few beside the leaves left behind
        var (medium, _, store) = StoreKit.NewStore();
        byte[] Key(int run, long at)
        {
            byte[] key = new byte[10];
            BinaryPrimitives.WriteUInt16BigEndian(key, (ushort)run);
            BinaryPrimitives.WriteInt64BigEndian(key.AsSpan(2), at);
            return key;
        }
        for (int run = 0; run <= runs; run++)
            for (int i = 0; i < others / runs; i++) Assert.Equal(StoreStatus.Ok, StoreKit.PutOne(store, Key(run, (long)i - others), []));   // so no run is at the end of the tree
        var random = new Random(7);
        for (int i = 0; i < records; i++)
        {
            Assert.Equal(StoreStatus.Ok, StoreKit.PutOne(store, Key(random.Next(runs), i), []));
            if (i % 700 != 699) continue;
            Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint());
            store.DropCache();
        }
        Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint());
        int leaves = 0;
        long bytes = 0;
        foreach (uint page in StoreKit.Reached(medium, store.Meta, long.MaxValue, out _))
            if (BTreeNode.Decode(medium.Snapshot(page), new PagePointer(page, 1)) is { IsLeaf: true } leaf)
            {
                leaves++;
                bytes += leaf.Bytes;
            }
        double fill = (double)bytes / leaves / PageHeader.BodyBytes;
        output.WriteLine($"{runs} runs: {leaves} leaves, {fill:P0} full");
        Assert.InRange(fill, 0.85, 1);
    }

    private static byte[] Frame(long record) => KeyOrders.RecordNumberKey((ulong)record * 7);

    /// <summary>The prime tree's node count per level, root first, read from the raw medium.</summary>
    private static List<int> Levels(MemoryPageMedium medium, PagedFile store)
    {
        var levels = new List<int>();
        var level = new List<PagePointer>();
        if (!store.Meta.PrimeRoot.IsNone) level.Add(store.Meta.PrimeRoot);
        while (level.Count > 0)
        {
            levels.Add(level.Count);
            var next = new List<PagePointer>();
            foreach (var p in level)
            {
                var node = StoreKit.ReadNode(medium, p)!;
                if (node.Kind == PageKind.Internal) next.AddRange(node.Children);
            }
            level = next;
        }
        return levels;
    }
}
