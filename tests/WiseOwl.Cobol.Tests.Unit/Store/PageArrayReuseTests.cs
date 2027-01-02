// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Store;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>The arrays of the pages that leave the cache are used for other pages (<see cref="PageCache"/>). One that is used again while somebody still reads it is a wrong record with a good status, so
/// a store whose cache holds a handful of pages is compared with a sorted model through everything that keeps a node or a page: cursors that stay for hundreds of operations, changes, checkpoints on their
/// way, long values, caches that are dropped. A Debug build overwrites an array when it is given back.</summary>
public sealed class PageArrayReuseTests
{
    private const int Keys = 1_500;

    [Theory]
    [InlineData(1, 4)]
    [InlineData(2, 5)]
    [InlineData(3, 8)]
    [InlineData(4, 16)]
    public void A_store_with_a_cache_of_a_few_pages_answers_what_a_sorted_model_answers(int seed, int cachePages)
    {
        var random = new Random(seed);
        var medium = new MemoryPageMedium();
        var handle = medium.Open("A");
        Assert.Equal(StoreStatus.Ok, PagedFile.Create(handle, StoreKind.Of(StoreKit.Relative), coherent: false, StoreKit.Orders, out var made, new(cachePages)));
        Assert.Equal(StoreStatus.Ok, made!.Close());
        var store = Opened();
        var model = new SortedDictionary<int, byte[]>();
        for (int i = 0; i < 600; i++) Put(random.Next(Keys));

        var kept = new List<(BTreeCursor Cursor, int Key)>();
        for (int round = 0; round < 40; round++)
        {
            // Reads alone: the cursors stay where they are while the cache turns over many times.
            kept.Clear();
            for (int i = 0; i < 150; i++)
            {
                int which = random.Next(6);
                if (which < kept.Count)
                {
                    var (stays, stood) = kept[which];
                    Check(stays, stood);
                    bool forward = random.Next(2) == 0;
                    int? next = forward ? model.Keys.Where(k => k > stood).Select(k => (int?)k).FirstOrDefault() : model.Keys.Where(k => k < stood).Select(k => (int?)k).LastOrDefault();
                    Assert.Equal(StoreStatus.Ok, forward ? stays.Next() : stays.Previous());
                    Check(stays, next);
                    if (next is { } on) kept[which] = (stays, on);
                    else kept.RemoveAt(which);
                    continue;
                }
                int probe = random.Next(Keys);
                Assert.Equal(StoreStatus.Ok, StoreKit.Prime(store).Seek(StoreKit.Key(probe), SeekRelation.GreaterOrEqual, out var cursor));
                int? expected = model.Keys.Where(k => k >= probe).Select(k => (int?)k).FirstOrDefault();
                Check(cursor, expected);
                if (expected is { } at && kept.Count < 5) kept.Add((cursor, at));
                if (random.Next(60) == 0) store.DropCache();
            }
            // Changes and reads, with checkpoints whose answer comes late.
            for (int i = 0; i < 150; i++)
            {
                int id = random.Next(Keys);
                switch (random.Next(8))
                {
                    case 0:
                        if (model.Remove(id)) Assert.Equal(StoreStatus.Ok, StoreKit.Delete(store, id));
                        break;
                    case 1 or 2 or 3: Put(id); break;
                    case 4 when random.Next(10) == 0:
                        Answer();
                        handle.HoldSyncs = random.Next(3) > 0;
                        break;
                    default:
                        Assert.Equal(StoreStatus.Ok, StoreKit.Prime(store).Seek(StoreKit.Key(id), SeekRelation.LessOrEqual, out var cursor));
                        Check(cursor, model.Keys.Where(k => k <= id).Select(k => (int?)k).LastOrDefault());
                        break;
                }
            }
            if (round % 7 != 0) continue;
            Reopen();
            AssertWhole();
        }
        Reopen();
        AssertWhole();
        store.Account();

        void Answer()
        {
            if (handle.IsHoldingSync) handle.Answer();
        }

        void Reopen()
        {
            handle.HoldSyncs = false;
            Answer();
            Assert.Equal(StoreStatus.Ok, store.Close());
            store = Opened();
        }

        PagedFile Opened()
        {
            Assert.Equal(StoreStatus.Ok, PagedFile.Open(handle, writable: true, coherent: false, StoreKit.Orders, out var opened, new(cachePages)));
            return opened!;
        }

        void Put(int id)
        {
            string text = $"{id}:{new string((char)('a' + random.Next(26)), random.Next(300))}";
            int blobPages = random.Next(40) == 0 ? 3 : 0;
            if (store.Dirty > cachePages) Answer();   // a statement that has no more room waits for the host, and the test has one thread
            Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, id, text, blobPages));
            model[id] = StoreKit.Value(text, blobPages);
        }

        void Check(BTreeCursor cursor, int? key)
        {
            Assert.Equal(key is not null, cursor.HasCurrent);
            if (key is not { } id) return;
            Assert.Equal(StoreKit.Key(id), cursor.Key);
            Assert.Equal(StoreStatus.Ok, cursor.ReadValue(out var value));
            Assert.Equal(model[id], value);
        }

        void AssertWhole()
        {
            Assert.Equal(StoreStatus.Ok, StoreKit.Prime(store).First(out var cursor));
            foreach (int id in model.Keys)
            {
                Check(cursor, id);
                Assert.Equal(StoreStatus.Ok, cursor.Next());
            }
            Assert.False(cursor.HasCurrent);
        }
    }

    /// <summary>READ of a record, a walk through the file, REWRITE of that record: the tree keeps the path of its last search by a key, and the pages of that path are long gone.</summary>
    [Fact]
    public void A_record_is_changed_after_a_walk_that_took_the_pages_of_its_path_out_of_the_cache()
    {
        var handle = new MemoryPageMedium().Open("A");
        Assert.Equal(StoreStatus.Ok, PagedFile.Create(handle, StoreKind.Of(StoreKit.Relative), coherent: false, StoreKit.Orders, out var made, new(4)));
        var store = made!;
        for (int i = 0; i < 2_000; i++) Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, i, $"record {i}"));
        Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint());
        for (int id = 100; id < 2_000; id += 300)
        {
            Assert.Equal(StoreStatus.Ok, StoreKit.Prime(store).TryGet(StoreKit.Key(id), out _, out var found));
            Assert.Equal(StoreKit.Value($"record {id}", 0), found);
            Assert.Equal(StoreStatus.Ok, StoreKit.Prime(store).First(out var cursor));
            for (; cursor.HasCurrent; Assert.Equal(StoreStatus.Ok, cursor.Next())) { }
            Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, id, $"changed {id}"));
            Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint());
        }
        var all = StoreKit.ReadAll(store)!;
        Assert.Equal(2_000, all.Count);
        Assert.All(all, pair => Assert.StartsWith(pair.Key % 300 == 100 ? $"changed {pair.Key}" : $"record {pair.Key}", pair.Value, StringComparison.Ordinal));
        store.Account();
    }

    /// <summary>An array is one page's at a time: what is handed out is on no page of the cache, nor on one that left it in the operation under way, and is not handed out twice. And they do come back:
    /// ten thousand pages through a cache of eight take a few arrays more than it holds.</summary>
    [Fact]
    public void An_array_is_handed_out_only_when_no_page_has_it_and_the_same_few_go_round()
    {
        var cache = new PageCache(new StoreMemory(8));
        var random = new Random(1);
        var all = new HashSet<byte[]>(ReferenceEqualityComparer.Instance);
        var inUse = new HashSet<byte[]>(ReferenceEqualityComparer.Instance);
        for (int i = 0; i < 10_000; i++)
        {
            if (i % 5 == 0)
            {
                cache.Recycle();
                inUse.Clear();
                for (uint page = 0; page < 40; page++)
                    if (cache.Get(page) is { } entry) inUse.Add(entry.Bytes);
            }
            byte[] array = cache.TakeArray();
            Assert.True(inUse.Add(array), "an array that a page of this operation has");
            all.Add(array);
            cache.Put((uint)random.Next(40), array);
            if (random.Next(4) == 0) cache.Forget((uint)random.Next(40));
        }
        Assert.InRange(all.Count, 8, 8 + 2 * 5);
    }

    /// <summary>Cursors pass over many more pages than the memory has, steps and seeks and changes between them: the arrays are as many as were in use at one time, and not one for every page read. Each
    /// array that is made beside one that is thrown away makes the process larger until the next full collection.</summary>
    [Fact]
    public void Cursors_that_pass_over_a_store_leave_no_array_behind()
    {
        const int pages = 64, records = 6_000;
        var memory = new StoreMemory(pages, static () => false);
        Assert.Equal(StoreStatus.Ok, PagedFile.Create(new MemoryPageMedium().Open("A"), StoreKind.Of(StoreKit.Relative), coherent: false, StoreKit.Orders, out var store, memory));
        for (int i = 0; i < records; i++) Assert.Equal(StoreStatus.Ok, StoreKit.Put(store!, i, new string('x', 200)));
        Assert.Equal(StoreStatus.Ok, store!.MakeCheckpoint());
        int made = memory.ArraysMade;
        long before = store.Counters.PagesRead;
        var random = new Random(1);
        for (int i = 0; i < 4_000; i++)
        {
            Assert.Equal(StoreStatus.Ok, StoreKit.Prime(store).Seek(StoreKit.Key(random.Next(records - 40)), SeekRelation.GreaterOrEqual, out var cursor));
            for (int step = 0; step < 30; step++) Assert.Equal(StoreStatus.Ok, cursor.Next());
            Assert.True(cursor.HasCurrent);
        }
        Assert.True(store.Counters.PagesRead - before > 20 * pages, $"{store.Counters.PagesRead - before} pages read");
        Assert.InRange(memory.ArraysMade - made, 0, pages);
    }

    /// <summary>Pages that were read together are one entry: each is found in it, and when one of their numbers is another page's, none of them is there any more.</summary>
    [Fact]
    public void Pages_that_came_together_go_together()
    {
        var cache = new PageCache(new StoreMemory(64));
        var extent = cache.Put(10, cache.TakeArray(16), holdsSlots: true);
        for (uint page = 10; page < 26; page++) Assert.Same(extent, cache.Get(page));
        Assert.Null(cache.Get(9));
        Assert.Null(cache.Get(26));

        var tree = cache.Put(13, cache.TakeArray());
        for (uint page = 10; page < 26; page++) Assert.Same(page == 13 ? tree : null, cache.Get(page));

        cache.Put(20, cache.TakeArray(4), holdsSlots: true);
        extent = cache.Put(10, cache.TakeArray(16), holdsSlots: true);   // over both of them
        for (uint page = 10; page < 26; page++) Assert.Same(extent, cache.Get(page));

        cache.Put(40, cache.TakeArray());
        cache.ForgetSlots();
        for (uint page = 10; page < 26; page++) Assert.Null(cache.Get(page));
        Assert.NotNull(cache.Get(40));

        cache.Put(10, cache.TakeArray(16), holdsSlots: true);
        cache.Forget(25);
        for (uint page = 10; page < 26; page++) Assert.Null(cache.Get(page));
    }

    /// <summary>Extents beside single pages in a memory that is too small for both: what is in the cache is what was put there last, and the pages are never more than the memory has.</summary>
    [Theory]
    [InlineData(1)]
    [InlineData(2)]
    public void Extents_and_pages_share_a_small_memory(int seed)
    {
        var random = new Random(seed);
        var memory = new StoreMemory(80, static () => false);
        var cache = new PageCache(memory);
        var model = new Dictionary<uint, byte>();
        int found = 0;
        for (int i = 0; i < 20_000; i++)
        {
            cache.Recycle();
            uint page = (uint)random.Next(12) * 16;
            if (random.Next(3) > 0)
            {
                page += (uint)random.Next(16);
                if (cache.Get(page) is not { } entry) continue;
                found++;
                Assert.Equal(model[page], entry.Bytes[(int)(page - entry.Page) * PageHeader.PageSize]);
                continue;
            }
            int pages = random.Next(2) == 0 ? 16 : 1;
            if (pages == 1) page += (uint)random.Next(16);
            byte[] bytes = cache.TakeArray(pages);
            Assert.Equal(pages * PageHeader.PageSize, bytes.Length);
            Array.Fill(bytes, (byte)i);
            cache.Put(page, bytes, holdsSlots: true);
            for (uint each = page; each < page + pages; each++) model[each] = (byte)i;
            Assert.InRange(memory.Used, 0, memory.Limit);
            Assert.InRange(Enumerable.Range(0, 12 * 16).Count(n => cache.Get((uint)n) is not null), pages, memory.Limit);
        }
        Assert.True(found > 1_000, $"{found} found");
    }

    /// <summary>A node somebody holds keeps its bytes when its page leaves the cache, and one nobody holds has none afterwards: a late reader fails and reads no other page.</summary>
    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public void A_held_node_keeps_its_bytes_and_another_has_none(bool held)
    {
        var (medium, _, store) = StoreKit.NewStore(coherent: false);
        for (int i = 0; i < 300; i++) Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, i, "record"));
        Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint());
        var root = store.Meta.PrimeRoot;
        byte[] bytes = medium.Snapshot(root.Page), before = [.. bytes];
        var node = BTreeNode.Decode(bytes, root)!;
        if (held) node.Hold();
        var cache = new PageCache(new StoreMemory(1));
        cache.Put(root.Page, bytes).Node = node;
        cache.Put(root.Page + 1, new byte[PageHeader.PageSize]);
        Assert.False(node.IsGone);   // the operation under way can still read it
        cache.Recycle();
        Assert.Equal(!held, node.IsGone);
        Assert.Equal(!held, ReferenceEquals(bytes, cache.TakeArray()));
        if (held) Assert.Equal(before, bytes);
    }
}
