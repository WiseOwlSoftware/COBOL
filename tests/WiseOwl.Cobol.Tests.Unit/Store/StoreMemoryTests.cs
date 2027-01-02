// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Runtime.CompilerServices;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.IO.Store;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>
/// The memory that the caches of all open stores share: a cache grows only when that saves reads, all of them together stay within the limit, the store that is idle gives way to the one that is read,
/// and nothing of it changes what a store answers (the limit is the implementor's; the floor is §2023:12.4.5.14.3 GR1's).
/// </summary>
public sealed class StoreMemoryTests
{
    private static readonly Func<bool> Plenty = static () => false;

    private const long MiB = 1L << 20;

    [Theory]
    [InlineData(null, 64L << 30, 256 * MiB)]      // the smaller of 256 MiB
    [InlineData("  ", 2L << 30, 256 * MiB)]
    [InlineData(null, 1L << 30, 128 * MiB)]       // and an eighth of what the process may have
    [InlineData(null, 512 * MiB, 64 * MiB)]
    [InlineData(null, 0L, 256 * MiB)]             // a host that does not say
    [InlineData("16M", 64L << 30, 16 * MiB)]
    [InlineData(" 2g ", 1L << 30, 2048 * MiB)]    // what the user asks for, he gets
    [InlineData("20000000", 1L << 30, 20_000_000L)]
    [InlineData("1", 1L << 30, MiB)]
    public void The_limit_is_the_variables_or_an_eighth_of_the_memory_up_to_256_MiB(string? value, long available, long expected) =>
        Assert.Equal(expected, StoreMemory.LimitFrom(value, available));

    [Theory]
    [InlineData("much")]
    [InlineData("-1")]
    [InlineData("16MB")]
    [InlineData("M")]
    public void A_limit_that_cannot_be_read_stops_the_run(string value)
    {
        var stop = Assert.Throws<CobolImplementorFatalException>(() => StoreMemory.LimitFrom(value, 1L << 30));
        Assert.Contains($"{StoreMemory.Variable}='{value}' is not a byte count with an optional K, M or G suffix", stop.Message, StringComparison.Ordinal);
    }

    /// <summary>One page is read: from the cache, or from the medium into it. Whether the cache had it.</summary>
    private static bool Read(PageCache cache, uint page)
    {
        cache.Recycle();
        if (cache.Get(page) is not null) return true;
        cache.Put(page, cache.TakeArray());
        return false;
    }

    private static int Misses(PageCache cache, IEnumerable<uint> pages) => pages.Count(page => !Read(cache, page));

    private static IEnumerable<uint> AtRandom(int pages, int times, int seed = 1)
    {
        var random = new Random(seed);
        for (int i = 0; i < times; i++) yield return (uint)random.Next(pages);
    }

    private static IEnumerable<uint> InOrder(int pages) => Enumerable.Range(0, pages).Select(page => (uint)page);

    [Fact]
    public void A_pass_over_a_large_file_leaves_the_cache_small_and_keys_all_over_it_make_it_hold_the_file()
    {
        var memory = new StoreMemory(50_000, Plenty);
        var cache = new PageCache(memory);
        Misses(cache, InOrder(200));
        Assert.InRange(memory.Used, 200, 256);   // no more than it has read
        Misses(cache, InOrder(200_000));
        Assert.Equal(PageCache.StartPages, memory.Used);
        Misses(cache, AtRandom(10_000, 60_000));
        Assert.InRange(memory.Used, 9_000, 10_000 + StoreMemory.Step);
        Assert.InRange(Misses(cache, AtRandom(10_000, 10_000, seed: 2)), 0, 1_000);
        Assert.Equal(memory.Used, cache.Capacity);
    }

    /// <summary>A file larger than the memory, read from one end to the other again and again, has no page in the cache whatever its size: it does not get the memory for nothing.</summary>
    [Fact]
    public void Passes_over_a_file_larger_than_the_memory_do_not_take_the_memory()
    {
        var memory = new StoreMemory(3_000, Plenty);
        var cache = new PageCache(memory);
        for (int pass = 0; pass < 5; pass++) Misses(cache, InOrder(10_000));
        Assert.Equal(PageCache.StartPages, memory.Used);
    }

    [Fact]
    public void Under_memory_pressure_a_cache_keeps_what_every_store_may_have_and_grows_when_the_pressure_is_gone()
    {
        bool isScarce = true;
        var memory = new StoreMemory(50_000, () => isScarce);
        var cache = new PageCache(memory);
        Misses(cache, AtRandom(5_000, 50_000));
        Assert.Equal(PageCache.StartPages, memory.Used);
        isScarce = false;
        Misses(cache, AtRandom(5_000, 50_000));
        Assert.InRange(memory.Used, 4_500, 5_000 + StoreMemory.Step);
    }

    [Fact]
    public void At_the_limit_the_idle_store_gives_way_and_a_busy_one_does_not_take_from_a_busier_one()
    {
        var memory = new StoreMemory(3_000, Plenty);
        PageCache idle = new(memory), busy = new(memory);
        Misses(idle, AtRandom(2_500, 30_000));
        Assert.InRange(memory.Used, 2_400, 3_000);
        Misses(busy, AtRandom(2_500, 30_000));
        Assert.Equal(memory.Used, idle.Capacity + busy.Capacity);
        Assert.InRange(memory.Used, 2_400, 3_000);
        Assert.InRange(busy.Capacity, 2_400, 3_000);
        Assert.InRange(idle.Capacity, 0, 600);
        // Both read now: neither has all, and what they have is the limit.
        foreach (uint page in AtRandom(2_500, 60_000)) { Read(idle, page); Read(busy, page); }
        Assert.InRange(memory.Used, 2_900, 3_000);
        Assert.InRange(idle.Capacity, 1_000, 2_000);
        Assert.InRange(busy.Capacity, 1_000, 2_000);
    }

    [Fact]
    public void A_hundred_stores_stay_within_the_limit_and_each_keeps_the_pages_of_a_path()
    {
        var memory = new StoreMemory(4_000, Plenty);
        var caches = Enumerable.Range(0, 100).Select(_ => new PageCache(memory)).ToList();
        for (int round = 0; round < 3; round++)
            foreach (var cache in caches)
            {
                Misses(cache, AtRandom(1_000, 1_500, round));
                Assert.InRange(memory.Used, 0, 4_000);
            }
        Assert.Equal(memory.Used, caches.Sum(cache => cache.Capacity));
        foreach (var cache in caches)
        {
            Misses(cache, InOrder(16));
            Assert.Equal(0, Misses(cache, InOrder(16)));
        }
    }

    [Fact]
    public void A_closed_store_and_one_that_nobody_has_any_more_give_their_pages_back()
    {
        var memory = new StoreMemory(2_000, Plenty);
        var closed = new PageCache(memory);
        Misses(closed, InOrder(1_000));
        Assert.InRange(memory.Used, 1_000, 1_024);
        closed.Close();
        Assert.Equal(0, memory.Used);
        Misses(closed, InOrder(10));   // and it can begin again
        closed.Close();
        ReadAndForget(memory);
        GC.Collect();
        GC.WaitForPendingFinalizers();
        GC.Collect();
        var next = new PageCache(memory);
        Misses(next, AtRandom(1_900, 30_000));
        Assert.Equal(next.Capacity, memory.Used);
        Assert.InRange(next.Capacity, 1_700, 2_000);

        [MethodImpl(MethodImplOptions.NoInlining)]
        static void ReadAndForget(StoreMemory memory)
        {
            for (int i = 0; i < 2; i++) Misses(new PageCache(memory), InOrder(1_000));
        }
    }

    [Fact]
    public void Changed_nodes_count_as_pages_and_when_they_are_more_than_the_memory_a_checkpoint_is_due_earlier()
    {
        var memory = new StoreMemory(1_000, Plenty);
        PageCache reads = new(memory), writes = new(memory);
        Misses(reads, InOrder(900));
        for (int nodes = 1; nodes <= 900; nodes++) writes.HoldChanged(nodes);
        Assert.False(memory.IsOver);
        Assert.InRange(reads.Capacity, 16, 100);   // the pages went, for the nodes cannot
        for (int nodes = 901; nodes <= 1_200; nodes++) writes.HoldChanged(nodes);
        Assert.True(memory.IsOver);
        Assert.Equal(memory.Used, reads.Capacity + writes.Capacity);
        writes.HoldChanged(0);
        Assert.False(memory.IsOver);
        Assert.Equal(memory.Used, reads.Capacity + writes.Capacity);
    }

    /// <summary>Nodes that are changed take the room of pages, whether or not another page is read.</summary>
    [Fact]
    public void Pages_leave_for_changed_nodes()
    {
        var cache = new PageCache(new StoreMemory(1_000, Plenty));
        Misses(cache, InOrder(1_000));
        for (int nodes = 1; nodes <= 600; nodes++) cache.HoldChanged(nodes);
        Assert.Equal(400, InOrder(1_000).Count(page => cache.Get(page) is not null));
    }

    /// <summary>A checkpoint makes a page of each changed node: nothing else has to leave for it.</summary>
    [Fact]
    public void The_pages_of_a_checkpoint_take_the_room_of_the_nodes_they_were()
    {
        var memory = new StoreMemory(1_000, Plenty);
        var cache = new PageCache(memory);
        Misses(cache, InOrder(1_000));
        for (uint node = 0; node < 600; node++)
        {
            cache.Forget(node);
            cache.HoldChanged((int)node + 1);
        }
        for (uint node = 0; node < 600; node++) cache.PutChanged(2_000 + node, cache.TakeArray());
        cache.HoldChanged(0);
        Assert.Equal(0, Misses(cache, InOrder(1_000).Select(page => page < 600 ? 2_000 + page : page)));
    }

    /// <summary>A checkpoint writes what changed since the last one while a statement or the next OPEN waits, so a memory that grows must not make it longer; of a small memory it takes a part, and 1 MiB may always be changed.</summary>
    [Theory]
    [InlineData(65_536, 2_048, 4_096)]
    [InlineData(16_384, 2_048, 4_096)]
    [InlineData(4_096, 1_024, 3_072)]
    [InlineData(12, 3, 256)]
    public void The_changes_a_store_may_have_are_bounded_whatever_the_memory(int memory, int due, int waiting)
    {
        var io = new PageIo(new MemoryPageMedium().Open("A"), new StoreMemory(memory));
        Assert.Equal((due, waiting), (io.ChangedForCheckpoint, io.ChangedForWaiting));
    }

    /// <summary>A program that loads a file in any order, closes it and opens the next has as many arrays of pages as the memory has pages, and not as many as it read or wrote.</summary>
    [Fact]
    public void The_arrays_of_pages_are_as_many_as_the_memory_has_pages()
    {
        const int pages = 200, records = 20_000;
        var memory = new StoreMemory(pages, Plenty);
        long statements = 0;
        for (int file = 0; file < 4; file++)
        {
            var medium = new MemoryPageMedium();
            Assert.Equal(StoreStatus.Ok, PagedFile.Create(medium.Open("A"), StoreKind.Of(StoreKit.Relative), coherent: false, StoreKit.Orders, out var store, memory));
            foreach (int key in Enumerable.Range(0, records).OrderBy(i => (i * 7_919L) % 20_011))
            {
                Assert.Equal(StoreStatus.Ok, StoreKit.Put(store!, key, "the text of record " + key));
                statements++;
            }
            Assert.Equal(StoreStatus.Ok, store!.Close());
            store.Pages.CloseCache();
        }
        // Each file had changed nodes beyond the memory for a while, when its host had not answered, and their arrays were too many then.
        Assert.InRange(memory.ArraysMade, pages / 2, 4 * 2 * pages);
        Assert.Equal(4 * records, statements);
    }

    /// <summary>The arrays that wait are of two lengths, and together they are never more than the memory: one that is made takes the place of those of the other length.</summary>
    [Fact]
    public void Arrays_that_wait_are_within_the_limit_whatever_their_length()
    {
        var memory = new StoreMemory(32, Plenty);
        byte[][] pages = [.. Enumerable.Range(0, 32).Select(_ => memory.TakeArray())];
        foreach (byte[] array in pages) memory.GiveArray(array);
        Assert.Equal(32, memory.ArraysMade);
        byte[] extent = memory.TakeArray(16);   // for 16 of them
        Assert.Equal(33, memory.ArraysMade);
        for (int i = 0; i < 16; i++) Assert.Contains(memory.TakeArray(), pages);
        Assert.Equal(33, memory.ArraysMade);
        memory.TakeArray();
        Assert.Equal(34, memory.ArraysMade);
        memory.GiveArray(extent);
        Assert.Same(extent, memory.TakeArray(16));
    }

    /// <summary>What a file has beside its records is set by the changes between two checkpoints, whatever the size of the file: the pages a checkpoint writes, those it replaces and those the one before it
    /// replaced, as many as may be changed when a statement waits; what the file grows by at once; and the log.</summary>
    [Theory]
    [InlineData(20_000)]
    [InlineData(80_000)]
    public void The_free_pages_of_a_file_do_not_grow_with_it(int records)
    {
        var memory = new StoreMemory(300, Plenty);
        var medium = new MemoryPageMedium();
        Assert.Equal(StoreStatus.Ok, PagedFile.Create(medium.Open("A"), StoreKind.Of(StoreKit.Relative), coherent: false, StoreKit.Orders, out var store, memory));
        int step = 7_919;
        for (int i = 0; i < records; i++) Assert.Equal(StoreStatus.Ok, StoreKit.Put(store!, (int)((long)i * step % records), "the text of a record"));
        Assert.Equal(StoreStatus.Ok, store!.Close());
        var owners = store.Account().Values.CountBy(static owner => owner).ToDictionary();
        int beside = owners.GetValueOrDefault("free") + owners.GetValueOrDefault("wait") + owners.GetValueOrDefault("given up");
        Assert.InRange(beside, 0, 3 * store.Pages.ChangedForWaiting + 512);
        Assert.True(owners["tree"] > records / 100, $"{owners["tree"]} pages in the trees");
    }

    /// <summary>A RESERVE clause's areas stay (§2023:12.4.5.14.3 GR1), whoever wants the memory.</summary>
    [Fact]
    public void The_areas_of_a_RESERVE_clause_are_not_given_to_others()
    {
        var memory = new StoreMemory(1_000, Plenty);
        PageCache reserved = new(memory), other = new(memory);
        reserved.Reserve(200);
        Misses(reserved, InOrder(200));
        Misses(other, AtRandom(2_000, 20_000));
        Assert.Equal(0, Misses(reserved, InOrder(200)));
    }

    /// <summary>Stores of several run units in one process, each on its own thread, take the pages from one another while they are read and changed: each answers what it holds, and the count is right.</summary>
    [Theory]
    [InlineData(1, 40)]
    [InlineData(2, 200)]
    [InlineData(3, 1_000)]
    public void Stores_on_several_threads_share_a_small_memory_and_answer_what_they_hold(int seed, int pages)
    {
        var memory = new StoreMemory(pages, Plenty);
        var failures = new System.Collections.Concurrent.ConcurrentQueue<Exception>();
        var threads = Enumerable.Range(0, 4).Select(number => new Thread(() =>
        {
            try { ChangeAndRead(memory, 100 * seed + number); }
            catch (Exception e) { failures.Enqueue(e); }
        })).ToList();
        foreach (var thread in threads) thread.Start();
        foreach (var thread in threads) thread.Join();
        Assert.Empty(failures);
        Assert.Equal(0, memory.Used);
    }

    private static void ChangeAndRead(StoreMemory memory, int seed)
    {
        var random = new Random(seed);
        var handle = new MemoryPageMedium().Open("A");
        Assert.Equal(StoreStatus.Ok, PagedFile.Create(handle, StoreKind.Of(StoreKit.Relative), coherent: false, StoreKit.Orders, out var store, memory));
        var model = new SortedDictionary<int, string>();
        for (int i = 0; i < 6_000; i++)
        {
            int key = random.Next(4_000);
            string value = $"{key}:{i}".PadRight(200, '.');
            Assert.Equal(StoreStatus.Ok, StoreKit.Put(store!, key, value));
            model[key] = value;
            if (i % 1_500 == 1_499) Assert.Equal(model.Select(pair => (pair.Key, pair.Value)), StoreKit.ReadAll(store!)!.Select(pair => (pair.Key, pair.Value)));
        }
        Assert.Equal(StoreStatus.Ok, store!.Close());
        store.Pages.CloseCache();
    }
}
