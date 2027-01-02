// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;
using WiseOwl.Cobol.Runtime.IO.Store;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>The records of a relative file in slots at calculated places (<see cref="RecordSlots"/>), on the store itself: held against the same records in a B+ tree and in a sorted
/// dictionary, over long gaps, and over a medium on which the process dies, the power fails, the host refuses, or a slot is damaged.</summary>
public sealed class RecordSlotsTests
{
    private const int Longest = 100;

    private static readonly StoreOrders Orders = StoreOrders.RecordNumbers;

    private static StoreKind Kind(int longest = Longest) => StoreKind.ToCreate(new FixedFileAttributes(FixedFileAttributes.Relative, true, 1, longest, []));

    private static PagedFile Created(MemoryPageMedium.Handle handle, int longest = Longest, int cachePages = 4096)
    {
        Assert.Equal(StoreStatus.Ok, PagedFile.Create(handle, Kind(longest), coherent: false, Orders, out var store, new(cachePages)));
        return store!;
    }

    private static PagedFile Opened(MemoryPageMedium.Handle handle, bool writable = true, int cachePages = 4096)
    {
        Assert.Equal(StoreStatus.Ok, PagedFile.Open(handle, writable, coherent: false, Orders, out var store, new(cachePages)));
        return store!;
    }

    private static StoreStatus Change(PagedFile store, params (long Number, byte[]? Frame)[] records)
    {
        if (store.Enter() is var entered and not StoreStatus.Ok) return entered;
        var edits = new StatementEdits().Clear();
        Slots(store).Forget();
        foreach (var (number, frame) in records)
        {
            var status = frame is null ? Slots(store).Delete(edits, number) : Slots(store).Put(edits, number, frame);
            if (status != StoreStatus.Ok) return status;
        }
        return store.Execute(edits, out _);
    }

    private static RecordSlots Slots(PagedFile store) => store.Current.Slots!;

    private static byte[]? Get(PagedFile store, long number)
    {
        Assert.Equal(StoreStatus.Ok, Slots(store).Get(number, inOrder: false, out var frame));
        return frame;
    }

    private static byte[] Frame(Random random, int most = Longest + 4)
    {
        var frame = new byte[random.Next(1, most + 1)];
        random.NextBytes(frame);
        return frame;
    }

    /// <summary>Every record, by a walk through the file in order.</summary>
    private static SortedDictionary<long, byte[]> All(PagedFile store)
    {
        var all = new SortedDictionary<long, byte[]>();
        for (long at = 0; ; )
        {
            Assert.Equal(StoreStatus.Ok, Slots(store).Seek(at, SeekRelation.GreaterThan, out var found));
            if (found is not { } number) return all;
            Assert.Equal(StoreStatus.Ok, Slots(store).Get(number, inOrder: true, out var frame));
            all.Add(at = number, frame!);
        }
    }

    private static string Show(SortedDictionary<long, byte[]> records) => string.Concat(records.Select(static r => $"{r.Key}={Convert.ToHexString(r.Value)};"));

    /// <summary>The same random statements on the slots, on a tree under the record numbers and on a dictionary: every answer is the same, through checkpoints, CLOSE and OPEN and the death of the process.
    /// The numbers are dense in some places, scattered in others, and one frame in twenty is longer than a slot.</summary>
    [Theory]
    [InlineData(1, 100)]
    [InlineData(2, 100)]
    [InlineData(3, 1)]
    [InlineData(4, 3000)]
    [InlineData(5, 30000)]
    public void Slots_answer_as_a_tree_does(int seed, int longest)
    {
        var random = new Random(seed);
        MemoryPageMedium slotMedium = new(), treeMedium = new();
        var slots = Created(slotMedium.Open("S"), longest);
        Assert.Equal(StoreStatus.Ok, PagedFile.Create(treeMedium.Open("T"), StoreKind.Of(StoreKit.Relative), coherent: false, Orders, out var tree));
        var model = new SortedDictionary<long, byte[]>();
        int statements = longest > 1000 ? 1500 : 6000;
        for (int i = 0; i < statements; i++)
        {
            long number = random.Next(10) switch
            {
                < 5 => random.Next(1, 400),
                < 7 => random.Next(1, 5000),
                < 9 => 1 + random.Next(40) * 50_000_000L,
                _ => random.NextInt64(1, int.MaxValue),
            };
            if (random.Next(2) == 0 && model.Count > 0) number = model.Keys.ElementAt(random.Next(model.Count));
            byte[] key = KeyOrders.RecordNumberKey((ulong)number);
            switch (random.Next(12))
            {
                case < 5:
                    var frame = Frame(random, random.Next(20) == 0 ? 2 * longest + 60 : longest + 4);
                    model[number] = frame;
                    Assert.Equal(StoreStatus.Ok, Change(slots, (number, frame)));
                    Assert.Equal(StoreStatus.Ok, StoreKit.Execute(tree!, edits => edits.Put(TreeId.Prime, key, frame)));
                    break;
                case < 8:
                    model.Remove(number);
                    Assert.Equal(StoreStatus.Ok, Change(slots, (number, null)));
                    Assert.Equal(StoreStatus.Ok, StoreKit.Execute(tree!, edits => edits.Delete(TreeId.Prime, key)));
                    break;
                case 8 when random.Next(20) == 0:
                    Assert.Equal(StoreStatus.Ok, slots.MakeCheckpoint());
                    slots.Account();
                    break;
                case 9 when random.Next(20) == 0:
                    if (random.Next(2) == 0) Assert.Equal(StoreStatus.Ok, slots.Close());   // else the process dies
                    slots = Opened(slotMedium.Open("S"));
                    slots.Account();
                    break;
            }
            Assert.Equal(StoreStatus.Ok, tree!.Tree(TreeId.Prime).TryGet(key, out var inTree));
            Assert.Equal(inTree, Get(slots, number));
            Assert.Equal(model.GetValueOrDefault(number), inTree);
            foreach (var relation in Enum.GetValues<SeekRelation>())
            {
                Assert.Equal(StoreStatus.Ok, tree.Tree(TreeId.Prime).Seek(key, relation, out var cursor));
                Assert.Equal(StoreStatus.Ok, Slots(slots).Seek(number, relation, out var found));
                Assert.Equal(cursor.HasCurrent ? (long)BinaryPrimitives.ReadUInt64BigEndian(cursor.Key) : null, found);
            }
            Assert.Equal(StoreStatus.Ok, Slots(slots).Edge(last: true, out var last));
            Assert.Equal(StoreStatus.Ok, Slots(slots).Edge(last: false, out var first));
            Assert.Equal((model.Count == 0 ? null : (long?)model.Keys.First(), model.Count == 0 ? null : (long?)model.Keys.Last()), (first, last));
        }
        Assert.Equal(Show(model), Show(All(slots)));
        Assert.Equal(StoreStatus.Ok, slots.Close());
        Assert.Equal(Show(model), Show(All(Opened(slotMedium.Open("I"), writable: false))));
    }

    /// <summary>One statement that changes many records, as a ROLLBACK's does: extents appear, vanish and change in it together.</summary>
    [Fact]
    public void One_statement_can_change_many_records()
    {
        var random = new Random(9);
        var medium = new MemoryPageMedium();
        var store = Created(medium.Open("A"));
        var model = new SortedDictionary<long, byte[]>();
        for (int round = 0; round < 60; round++)
        {
            var records = new (long, byte[]?)[random.Next(1, 60)];
            for (int i = 0; i < records.Length; i++)
            {
                long number = random.Next(3) == 0 ? random.Next(1, 40) : 1 + random.Next(60) * 700L;
                records[i] = (number, random.Next(2) == 0 ? null : Frame(random));
                if (records[i].Item2 is { } frame) model[number] = frame;
                else model.Remove(number);
            }
            Assert.Equal(StoreStatus.Ok, Change(store, records));
            Assert.Equal(Show(model), Show(All(store)));
            store.Account();
            if (round % 7 == 0) Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint());
        }
        Assert.Equal(Show(model), Show(All(Opened(medium.Open("B")))));
    }

    /// <summary>Two records with 90 million numbers between them: a small file, and the way from one to the other and to the end of the file costs the same few reads of the medium as with no gap.</summary>
    [Fact]
    public void A_gap_takes_no_room_and_no_time()
    {
        var medium = new MemoryPageMedium();
        var store = Created(medium.Open("A"));
        foreach (long number in (long[])[1, 90_000_000, int.MaxValue]) Assert.Equal(StoreStatus.Ok, Change(store, (number, [(byte)number])));
        Assert.Equal(StoreStatus.Ok, store.Close());
        Assert.InRange(medium.Length, 1, 400 * 1024);

        var handle = medium.Open("B");
        var reader = Opened(handle, writable: false);
        int before = handle.ReadsPerformed;
        foreach (var (probe, relation, expected) in ((long, SeekRelation, long?)[])
            [(1, SeekRelation.GreaterThan, 90_000_000), (89_999_999, SeekRelation.LessThan, 1), (90_000_000, SeekRelation.LessThan, 1), (90_000_001, SeekRelation.GreaterOrEqual, int.MaxValue),
             (int.MaxValue, SeekRelation.GreaterThan, null), (1, SeekRelation.LessThan, null), (0, SeekRelation.LessOrEqual, null), (-5, SeekRelation.GreaterThan, 1),
             (long.MaxValue, SeekRelation.LessOrEqual, int.MaxValue), (long.MaxValue, SeekRelation.GreaterThan, null), (2, SeekRelation.Equal, null), (1, SeekRelation.Equal, 1)])
        {
            Assert.Equal(StoreStatus.Ok, Slots(reader).Seek(probe, relation, out var found));
            Assert.Equal(expected, found);
        }
        Assert.Equal(StoreStatus.Ok, Slots(reader).Edge(last: true, out var last));
        Assert.Equal(int.MaxValue, last);
        Assert.InRange(handle.ReadsPerformed - before, 0, 3);
        Assert.Equal([1, 90_000_000, int.MaxValue], All(reader).Keys);
    }

    /// <summary>How many slots wait for a checkpoint.</summary>
    private static int Waiting(PagedFile store) => ((RecordSlots)store.Current.Slots!).Changed;

    /// <summary>A statement makes one record of the log and touches no slot; a checkpoint writes the slots, neighbours together.</summary>
    [Fact]
    public void A_statement_writes_the_log_and_a_checkpoint_the_slots()
    {
        var medium = new MemoryPageMedium();
        var handle = medium.Open("A");
        var store = Created(handle);
        for (int n = 1; n <= 600; n++) Assert.Equal(StoreStatus.Ok, Change(store, (n, [1, 2, 3])));
        Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint());   // it proves the log; the slots are the next one's
        Assert.Equal(600, Waiting(store));
        int before = handle.LogWritesPerformed;
        for (int n = 1; n <= 10; n++) Assert.Equal(StoreStatus.Ok, Change(store, (n, [4])));
        Assert.Equal(10, handle.LogWritesPerformed - before);
        Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint());
        Assert.Equal(10, Waiting(store));                  // proven when that checkpoint began: all but the ten
        Assert.InRange(handle.LogWritesPerformed - before, 12, 16);
        Assert.Equal([4], Get(store, 10)!);
        Assert.Equal([1, 2, 3], Get(store, 11)!);
        Assert.Equal([1, 2, 3], Get(store, 600)!);
    }

    /// <summary>Two run units share a file and change it in turn, and each keeps pages with slots in memory, many or hardly any. Every READ of either, at random or in order, answers what the last statement
    /// left, whoever made it, through the checkpoints of both and while extents lose their last record and others get their pages.</summary>
    [Theory]
    [InlineData(1, 4096)]
    [InlineData(2, 4096)]
    [InlineData(3, 24)]
    [InlineData(4, 24)]
    public void Pages_in_memory_never_answer_for_the_past(int seed, int cachePages)
    {
        var random = new Random(seed);
        var medium = new MemoryPageMedium();
        Assert.Equal(StoreStatus.Ok, PagedFile.Create(medium.Open("A"), Kind(), coherent: true, Orders, out var made, new(cachePages)));
        Assert.Equal(StoreStatus.Ok, PagedFile.Open(medium.Open("B"), writable: true, coherent: true, Orders, out var other, new(cachePages)));
        PagedFile[] stores = [made!, other!];
        var model = new SortedDictionary<long, byte[]>();
        int perExtent = Kind().Slots!.Value.SlotsPerExtent;
        for (int i = 0; i < 8000; i++)
        {
            var store = stores[random.Next(2)];
            long extent = random.Next(12), number = extent * perExtent + random.Next(1, 40);
            switch (random.Next(40))
            {
                case < 12:
                    Assert.Equal(StoreStatus.Ok, Change(store, (number, model[number] = Frame(random))));
                    break;
                case 12:
                    var gone = model.Keys.Where(n => (n - 1) / perExtent == extent).ToArray();
                    foreach (long n in gone) model.Remove(n);
                    Assert.Equal(StoreStatus.Ok, Change(store, [.. gone.Select(static n => (n, (byte[]?)null))]));
                    break;
                case 13 when random.Next(3) == 0:
                    Assert.Equal(StoreStatus.Ok, store.Enter());
                    Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint());
                    break;
                case 14:
                    Assert.Equal(StoreStatus.Ok, store.Enter());
                    Assert.Equal(Show(model), Show(All(store)));
                    break;
                default:
                    Assert.Equal(StoreStatus.Ok, store.Enter());
                    Assert.Equal(model.GetValueOrDefault(number), Get(store, number));
                    break;
            }
        }
        foreach (var store in stores) Assert.Equal(StoreStatus.Ok, store.Close());
        Assert.Equal(Show(model), Show(All(Opened(medium.Open("C")))));
    }

    /// <summary>A record whose page is in memory is read without the host, also when a checkpoint of this run unit has written it or its neighbour since.</summary>
    [Fact]
    public void A_record_in_memory_is_read_without_the_host()
    {
        var medium = new MemoryPageMedium();
        var store = Created(medium.Open("A"));
        for (int n = 1; n <= 3000; n++) Assert.Equal(StoreStatus.Ok, Change(store, (n, BitConverter.GetBytes(n))));
        for (int i = 0; i < 2; i++) Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint());
        Assert.Equal(StoreStatus.Ok, store.Close());
        var handle = medium.Open("B");
        store = Opened(handle);
        Assert.Equal(0, Waiting(store));   // every READ asks for a slot
        for (int n = 1; n <= 3000; n++) Assert.Equal(BitConverter.GetBytes(n), Get(store, n));
        int before = handle.ReadsPerformed;
        for (int n = 1; n <= 3000; n++) Assert.Equal(BitConverter.GetBytes(n), Get(store, n));
        Assert.Equal(0, handle.ReadsPerformed - before);

        for (int n = 7; n <= 3000; n += 10) Assert.Equal(StoreStatus.Ok, Change(store, (n, BitConverter.GetBytes(-n))));
        for (int i = 0; i < 2; i++) Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint());
        Assert.Equal(0, Waiting(store));
        before = handle.ReadsPerformed;
        for (int n = 1; n <= 3000; n++) Assert.Equal(BitConverter.GetBytes(n % 10 == 7 ? -n : n), Get(store, n));
        Assert.Equal(0, handle.ReadsPerformed - before);
    }

    /// <summary>READs at random over a file that is larger than the memory: no READ costs more than one call of the host, and the pages with slots stay within the memory with all the others.</summary>
    [Fact]
    public void A_file_larger_than_the_memory_costs_one_read_a_record()
    {
        var medium = new MemoryPageMedium();
        var store = Created(medium.Open("A"));
        int records = 60 * Kind().Slots!.Value.SlotsPerExtent;
        for (int n = 1; n <= records; n += 500) Assert.Equal(StoreStatus.Ok, Change(store, [.. Enumerable.Range(n, Math.Min(500, records - n + 1)).Select(static r => ((long)r, (byte[]?)BitConverter.GetBytes(r)))]));
        Assert.Equal(StoreStatus.Ok, store.Close());
        var handle = medium.Open("B");
        var memory = new StoreMemory(200, static () => false);
        Assert.Equal(StoreStatus.Ok, PagedFile.Open(handle, writable: false, coherent: false, Orders, out var read, memory));
        store = read!;
        var random = new Random(5);
        for (int i = 0; i < 20_000; i++)
        {
            int n = random.Next(1, records + 1), before = handle.ReadsPerformed;
            Assert.Equal(StoreStatus.Ok, Slots(store).Holds(n, out _));   // the way through the table of the extents
            int found = handle.ReadsPerformed;
            Assert.Equal(BitConverter.GetBytes(n), Get(store, n));
            Assert.InRange(handle.ReadsPerformed - found, 0, 1);
            Assert.InRange(memory.Used, 0, memory.Limit);
            Assert.InRange(found - before, 0, 2);
        }
    }

    /// <summary>READs at random read one slot each until so many came to an extent that all of it is read, with one call; after that the host is not asked for it again. A few READs in a large file cost the
    /// bytes of their slots, and READs all over a file that fits the memory cost a few calls an extent, however many records there are.</summary>
    [Fact]
    public void An_extent_is_read_whole_when_READs_keep_coming_to_it()
    {
        var medium = new MemoryPageMedium();
        var store = Created(medium.Open("A"));
        var layout = Kind().Slots!.Value;
        int extents = 40, records = extents * layout.SlotsPerExtent;
        for (int n = 1; n <= records; n += 500) Assert.Equal(StoreStatus.Ok, Change(store, [.. Enumerable.Range(n, Math.Min(500, records - n + 1)).Select(static r => ((long)r, (byte[]?)BitConverter.GetBytes(r)))]));
        for (int i = 0; i < 2; i++) Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint());
        Assert.Equal(StoreStatus.Ok, store.Close());
        var handle = medium.Open("B");
        store = Opened(handle);
        Assert.Equal(0, Waiting(store));
        (int Calls, long Bytes) Cost(int extent, int slot)
        {
            long n = layout.NumberOf(extent, slot);
            Assert.Equal(StoreStatus.Ok, Slots(store).Holds(n, out _));   // the way through the table of the extents
            (int calls, long bytes) = (handle.ReadsPerformed, handle.BytesRead);
            Assert.Equal(BitConverter.GetBytes((int)n), Get(store, n));
            return (handle.ReadsPerformed - calls, handle.BytesRead - bytes);
        }
        var random = new Random(7);
        for (int i = 0; i < PageIo.SlotsBeforeWhole; i++)
            for (int extent = 0; extent < extents; extent++) Assert.Equal((1, layout.SlotBytes), Cost(extent, random.Next(layout.SlotsPerExtent)));
        for (int extent = 0; extent < extents; extent++) Assert.Equal((1, layout.PagesPerExtent * PageHeader.PageSize), Cost(extent, random.Next(layout.SlotsPerExtent)));
        for (int i = 0; i < 2000; i++) Assert.Equal((0, 0), Cost(random.Next(extents), random.Next(layout.SlotsPerExtent)));
    }

    /// <summary>An extent that is read whole is in one array, which the medium read into. Every record of it is found there afterwards, those that lie on two pages too, and so is what a checkpoint writes over
    /// them; no READ makes another array, and the host is not asked.</summary>
    [Fact]
    public void An_extent_that_is_read_whole_has_one_array()
    {
        var medium = new MemoryPageMedium();
        var store = Created(medium.Open("A"));
        var layout = Kind().Slots!.Value;
        int slots = layout.SlotsPerExtent;
        Assert.NotEqual(0, PageHeader.PageSize % layout.SlotBytes);   // some slots lie on two pages
        for (int n = 1; n <= slots; n++) Assert.Equal(StoreStatus.Ok, Change(store, (n, BitConverter.GetBytes(n))));
        for (int i = 0; i < 2; i++) Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint());
        Assert.Equal(StoreStatus.Ok, store.Close());

        var handle = medium.Open("B");
        var memory = new StoreMemory(4096, static () => false);
        Assert.Equal(StoreStatus.Ok, PagedFile.Open(handle, writable: true, coherent: false, Orders, out var opened, memory));
        store = opened!;
        for (int i = 0; i < PageIo.SlotsBeforeWhole; i++) Assert.Equal(BitConverter.GetBytes(1), Get(store, 1));
        int made = memory.ArraysMade, calls = handle.ReadsPerformed;
        for (int n = 1; n <= slots; n++) Assert.Equal(BitConverter.GetBytes(n), Get(store, n));
        Assert.Equal((1, 1), (memory.ArraysMade - made, handle.ReadsPerformed - calls));

        for (int n = 1; n <= slots; n += 3) Assert.Equal(StoreStatus.Ok, Change(store, (n, BitConverter.GetBytes(-n))));
        for (int i = 0; i < 2; i++) Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint());
        Assert.Equal(0, Waiting(store));
        calls = handle.ReadsPerformed;
        for (int n = 1; n <= slots; n++) Assert.Equal(BitConverter.GetBytes(n % 3 == 1 ? -n : n), Get(store, n));
        Assert.Equal(0, handle.ReadsPerformed - calls);
    }

    /// <summary>READ NEXT through a file that is larger than the memory, again and again: the arrays of the extents go round, and the pages stay within the memory.</summary>
    [Fact]
    public void Passes_over_a_file_larger_than_the_memory_use_the_same_arrays()
    {
        const int pages = 200;
        var medium = new MemoryPageMedium();
        var store = Created(medium.Open("A"));
        var layout = Kind().Slots!.Value;
        int records = 60 * layout.SlotsPerExtent;
        for (int n = 1; n <= records; n += 500) Assert.Equal(StoreStatus.Ok, Change(store, [.. Enumerable.Range(n, Math.Min(500, records - n + 1)).Select(static r => ((long)r, (byte[]?)BitConverter.GetBytes(r)))]));
        Assert.Equal(StoreStatus.Ok, store.Close());
        var memory = new StoreMemory(pages, static () => false);
        Assert.Equal(StoreStatus.Ok, PagedFile.Open(medium.Open("B"), writable: false, coherent: false, Orders, out var read, memory));
        store = read!;
        int made = 0;
        for (int pass = 0; pass < 4; pass++)
        {
            for (int n = 1; n <= records; n++)
            {
                store.Pages.Recycle();   // a statement begins
                Assert.Equal(StoreStatus.Ok, Slots(store).Get(n, inOrder: true, out var frame));
                Assert.Equal(BitConverter.GetBytes(n), frame);
                Assert.InRange(memory.Used, 0, memory.Limit);
            }
            if (pass == 0) made = memory.ArraysMade;
        }
        Assert.InRange(memory.ArraysMade - made, 0, (int)(pages / layout.PagesPerExtent));
    }

    /// <summary>What a store remembers of its extents is what they are after any statement: records that come and go in many extents, each asked for between the changes of the others.</summary>
    [Fact]
    public void An_extent_is_known_as_the_last_statement_left_it()
    {
        var medium = new MemoryPageMedium();
        var store = Created(medium.Open("A"));
        var layout = Kind().Slots!.Value;
        var random = new Random(11);
        var model = new HashSet<long>();
        for (int i = 0; i < 4000; i++)
        {
            long n = layout.NumberOf(random.Next(6), random.Next(3));
            bool there = model.Contains(n);
            Assert.Equal(StoreStatus.Ok, Change(store, (n, there ? null : [(byte)n])));
            if (there) model.Remove(n);
            else model.Add(n);
            if (random.Next(200) == 0) Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint());
            long asked = layout.NumberOf(random.Next(6), random.Next(3));
            Assert.Equal(model.Contains(asked) ? [(byte)asked] : null, Get(store, asked));
        }
        Assert.Equal(model.Order(), All(store).Keys);
    }

    /// <summary>A damaged slot is '30', whichever bit it is, for the READ of that record alone; the others stand.</summary>
    [Fact]
    public void A_damaged_slot_is_never_a_record()
    {
        var medium = new MemoryPageMedium();
        var store = Created(medium.Open("A"));
        for (int n = 1; n <= 40; n++) Assert.Equal(StoreStatus.Ok, Change(store, (n, [(byte)n, 7, 7, 7])));
        Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint());
        Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint());
        Assert.Equal(0, Waiting(store));
        var kind = Kind().Slots!.Value;
        uint first = 0;
        store.Current.Slots!.Reach(run => first = run.First);
        var contents = medium.Contents();
        foreach (int at in (int[])[0, 9, 17, 20, 21, 25, 28, 31])
        {
            var damaged = (byte[])contents.Clone();
            damaged[kind.OffsetOf(first, 6) + at] ^= 0x10;
            var read = Opened(MemoryPageMedium.Holding(damaged).Open("R"));
            Assert.Equal(StoreStatus.PermanentError, Slots(read).Get(7, inOrder: false, out var frame));
            Assert.Null(frame);
            Assert.Equal([8, 7, 7, 7], Get(read, 8)!);
            Assert.Equal(StoreStatus.Ok, Change(read, (7, [9])));   // a REWRITE makes the slot whole again
            Assert.Equal([9], Get(read, 7)!);
        }
    }

    /// <summary>An extent has the number of the log record that made it, and an extent made again a later one. The run unit that made it, one that applies the log's records, one that opens the file after a
    /// death and one that finds it in the pages all say the same.</summary>
    [Fact]
    public void An_extent_has_the_number_of_the_record_that_made_it()
    {
        var medium = new MemoryPageMedium();
        var store = Created(medium.Open("A"));
        ulong Birth(PagedFile of)
        {
            Assert.Equal(StoreStatus.Ok, of.Tree(TreeId.Prime).TryGet(KeyOrders.RecordNumberKey(0), out var entry));
            return new ExtentEntry(entry).Birth;
        }
        ulong first = store.Position.Next;
        Assert.Equal(StoreStatus.Ok, Change(store, (1, [1])));
        Assert.Equal(StoreStatus.Ok, Change(store, (2, [2]), (3, [3])));   // the whole entry is in this record: the birth stays
        Assert.Equal(first, Birth(store));
        Assert.Equal(first, Birth(Opened(MemoryPageMedium.Holding(medium.Contents()).Open("dead"))));

        ulong second = store.Position.Next + 1;
        Assert.Equal(StoreStatus.Ok, Change(store, (1, null), (2, null), (3, null)));
        Assert.Equal(StoreStatus.Ok, Change(store, (4, [4])));
        Assert.Equal(second, Birth(store));
        Assert.Equal(second, Birth(Opened(MemoryPageMedium.Holding(medium.Contents()).Open("dead"))));
        Assert.Equal(StoreStatus.Ok, store.Close());
        var reader = Opened(medium.Open("B"), writable: false);
        Assert.Equal(second, Birth(reader));
        Assert.Equal([4], Get(reader, 4)!);
    }

    /// <summary>A slot that is whole, with the right number and check, but of an extent that lay in these pages before, is '30' and never the record.</summary>
    [Fact]
    public void A_slot_of_an_older_extent_is_never_a_record()
    {
        var medium = new MemoryPageMedium();
        var store = Created(medium.Open("A"));
        for (int n = 1; n <= 3; n++) Assert.Equal(StoreStatus.Ok, Change(store, (n, [(byte)n])));
        for (int n = 0; n < 2; n++) Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint());
        Assert.Equal(0, Waiting(store));
        var layout = Kind().Slots!.Value;
        uint first = 0;
        store.Current.Slots!.Reach(run => first = run.First);
        Assert.Equal(StoreStatus.Ok, store.Tree(TreeId.Prime).TryGet(KeyOrders.RecordNumberKey(0), out var entry));
        ulong birth = new ExtentEntry(entry).Birth;
        foreach (var (age, expected) in ((ulong, StoreStatus)[])[(0, StoreStatus.Ok), (1, StoreStatus.PermanentError)])
        {
            var contents = medium.Contents();
            Slot.Write(contents.AsSpan((int)layout.OffsetOf(first, 1), layout.SlotBytes), LogRecord.FirstChain(store.Meta.StoreId), 2, birth - age, SlotHolds.Record, StoredHow.Whole, [77]);
            var read = Opened(MemoryPageMedium.Holding(contents).Open("R"));
            Assert.Equal(expected, Slots(read).Get(2, inOrder: false, out var frame));
            Assert.Equal(expected == StoreStatus.Ok ? [77] : null, frame);
            Assert.Equal([3], Get(read, 3)!);
        }
    }

    /// <summary>A file that is used as a queue: a record is added at the end of the numbers and the oldest one is deleted, so extents are emptied all the time. The new ones get the pages of those, and the
    /// file is hardly longer after many of them than after few: by less than it grows by at once, when the pages of the checkpoints leave no run long enough free. No slot of an extent that lay there before is taken for a record.</summary>
    [Theory]
    [InlineData(1)]
    [InlineData(100)]
    [InlineData(5000)]
    public void Records_that_move_through_the_numbers_do_not_make_the_file_longer(int step)
    {
        var medium = new MemoryPageMedium();
        var store = Created(medium.Open("A"));
        int statements = Math.Max(2000, 200 * Kind().Slots!.Value.SlotsPerExtent / step);
        long length = 0;
        for (int n = 1; n <= statements; n++)
        {
            Assert.Equal(StoreStatus.Ok, Change(store, ((long)n * step, BitConverter.GetBytes(n))));
            if (n > 50) Assert.Equal(StoreStatus.Ok, Change(store, ((long)(n - 50) * step, null)));
            if (n % 100 == 0) Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint());
            if (n == statements / 4) length = medium.Length;
        }
        Assert.InRange(medium.Length, length, length + 256 * PageHeader.PageSize);
        store.Account();
        Assert.Equal(StoreStatus.Ok, store.Close());
        var left = All(Opened(medium.Open("B")));
        Assert.Equal(Enumerable.Range(statements - 49, 50).Select(n => (long)n * step), left.Keys);
        Assert.Equal(Enumerable.Range(statements - 49, 50), left.Values.Select(static f => BitConverter.ToInt32(f)));
    }

    /// <summary>A file that is filled and emptied again and again between two checkpoints: an extent that was made since the last one is in no meta, so the next record that needs an extent gets it. The file has
    /// room for the extents of the records, those that the two checkpoints before had, and the spare ones. With <paramref name="others"/> a second run unit takes turns, and each has to know of the other's extents
    /// what it knows of its own.</summary>
    [Theory]
    [InlineData(1, 1, false)]
    [InlineData(1, 1, true)]
    [InlineData(1000, 1, false)]
    [InlineData(1000, 7, true)]
    public void A_file_that_is_emptied_again_and_again_stays_as_long_as_it_is(int numbers, int live, bool others)
    {
        var medium = new MemoryPageMedium();
        PagedFile Coherent(string unit)
        {
            Assert.Equal(StoreStatus.Ok, PagedFile.Open(medium.Open(unit), writable: true, coherent: others, Orders, out var store, new(4096)));
            return store!;
        }
        Assert.Equal(StoreStatus.Ok, Created(medium.Open("0")).Close());
        PagedFile[] stores = others ? [Coherent("A"), Coherent("B")] : [Coherent("A")];
        var there = new Queue<long>();
        for (int n = 1; n <= 20_000; n++)
        {
            long number = 1 + (long)n * 7919 % numbers * 100_000;   // each in an extent of its own
            if (!there.Contains(number))
            {
                Assert.Equal(StoreStatus.Ok, Change(stores[n % stores.Length], (number, BitConverter.GetBytes(number))));
                there.Enqueue(number);
            }
            if (there.Count >= live) Assert.Equal(StoreStatus.Ok, Change(stores[(n + 1) % stores.Length], (there.Dequeue(), null)));
        }
        foreach (var store in stores) Assert.Equal(StoreStatus.Ok, store.Enter());
        Assert.InRange(Extents(stores[0]), 1, 4 * live + 4);
        foreach (var store in stores) Assert.Equal(StoreStatus.Ok, store.Close());
        Assert.Equal(there.Order(), All(Opened(medium.Open("C"))).Keys);
    }

    /// <summary>How many extents the file has pages for: those with records, the spare ones, and those that wait for a checkpoint or two.</summary>
    private static int Extents(PagedFile store) =>
        store.Account().Values.Count(static whose => whose is "extent" or "spare extent" or "given up" or "wait") / (int)store.Current.Kind.Slots!.Value.PagesPerExtent;

    /// <summary>A window of records moves through the numbers between two checkpoints: the file has room for the window, not for every extent that it was in.</summary>
    [Fact]
    public void A_window_of_records_has_the_room_of_the_window()
    {
        const int Window = 120, Longest = 1930;
        var medium = new MemoryPageMedium();
        var store = Created(medium.Open("A"), Longest);
        int slots = Kind(Longest).Slots!.Value.SlotsPerExtent;
        var random = new Random(5);
        for (int n = 1; n <= 30_000; n++)
        {
            Assert.Equal(StoreStatus.Ok, Change(store, (n, new byte[random.Next(30, Longest)])));
            if (n > Window) Assert.Equal(StoreStatus.Ok, Change(store, (n - Window, null)));
        }
        Assert.InRange(Extents(store), 1, 4 * (Window / slots + 2));
        Assert.Equal(StoreStatus.Ok, store.Close());
        Assert.Equal(Enumerable.Range(30_001 - Window, Window).Select(static n => (long)n), All(Opened(medium.Open("B"))).Keys);
    }

    /// <summary>What became of the medium after the statements ended: the process died and the host has everything, or the power failed and of what no sync had made durable that many of a hundred writes are left.</summary>
    private const int ProcessDied = -1;

    /// <summary>Which records the statements write and delete: any, the next one and the oldest one, or one that is deleted again at once, so that the file is empty after every second statement.</summary>
    public enum Places { Anywhere, Onwards, Emptied }

    /// <summary>The process dies at any operation of the medium: every statement answered before is there, and every record can be read. The power fails there: the file is the state after some completed
    /// statement, and at least that of the last CLOSE. With a cache of one page a checkpoint begins with nearly every statement that adds or takes a record; <paramref name="held"/>: the host answers its
    /// sync some statements later. <paramref name="places"/>: where the records are, which says how often extents are emptied and made again in the same pages.</summary>
    [Theory]
    [InlineData(11, false, false, false, Places.Anywhere)]
    [InlineData(12, false, true, true, Places.Anywhere)]
    [InlineData(13, true, false, true, Places.Anywhere)]
    [InlineData(14, true, true, false, Places.Anywhere)]
    [InlineData(15, false, false, true, Places.Onwards)]
    [InlineData(16, true, true, false, Places.Onwards)]
    [InlineData(17, false, true, false, Places.Emptied)]
    [InlineData(18, true, true, true, Places.Emptied)]
    [InlineData(19, false, false, false, Places.Emptied)]
    public void A_death_and_a_power_failure_at_every_operation(int seed, bool maps, bool held, bool diesAfter, Places places)
    {
        foreach (int fate in (int[])[ProcessDied, 0, 50, 100])
            for (int at = 1; Dies(seed, maps, held, places, diesAfter ? MemoryPageMedium.Fault.DeathAfter : MemoryPageMedium.Fault.Death, at, fate); at++) { }
    }

    /// <summary>Run the statements up to operation <paramref name="at"/> and judge what is left; false when they ended before it.</summary>
    private static bool Dies(int seed, bool maps, bool held, Places places, MemoryPageMedium.Fault fault, int at, int fate)
    {
        string where = $"seed {seed}, operation {at}, fate {fate}";
        var random = new Random(seed);
        var medium = new MemoryPageMedium();
        var handle = medium.Open("A");
        handle.Maps = maps;
        var store = Created(handle, cachePages: 1);
        Assert.Equal(StoreStatus.Ok, store.Close());
        store = Opened(handle, cachePages: 1);
        var model = new SortedDictionary<long, byte[]>();
        var states = new List<string> { "" };
        int promised = 0;
        bool died = false;
        try
        {
            handle.FaultAtOperation(at, fault);
            handle.HoldSyncs = held;
            for (int i = 0; i < 60; i++)
            {
                long number = random.Next(3) == 0 ? 1 + random.Next(4) * 1000 : random.Next(1, 25);
                byte[]? frame = random.Next(4) == 0 ? null : Frame(random, i % 10 == 0 ? 200 : 60);
                if (places == Places.Onwards)
                {
                    number = i % 2 == 0 || model.Count < 2 ? 1 + i / 4 * 700L + random.Next(3) : model.First().Key;
                    frame = i % 2 == 0 || model.Count < 2 ? Frame(random, 60) : null;
                }
                if (places == Places.Emptied) (number, frame) = (1 + i / 2 % 3 * 700L, i % 2 == 0 ? Frame(random, 60) : null);
                if (frame is null) model.Remove(number);
                else model[number] = frame;
                states.Add(Show(model));
                Assert.Equal(StoreStatus.Ok, Change(store, (number, frame)));
                if (i % 4 == 3 && handle.IsHoldingSync) handle.Answer();
                if (i % 23 != 22) continue;
                if (handle.IsHoldingSync) handle.Answer();
                Assert.Equal(StoreStatus.Ok, store.Close());
                promised = states.Count - 1;
                store = Opened(handle, cachePages: 1);
            }
        }
        catch (SimulatedDeath) { died = true; }
        if (fate != ProcessDied)
        {
            var survivors = new Random(at * 3 + fate);
            medium.PowerLoss(_ => survivors.Next(100) < fate);
        }
        var next = Opened(medium.Open("next"));
        string left = Show(All(next));
        if (fate == ProcessDied) Assert.True(left == states[^1] || died && left == states[^2], where);
        else Assert.True(states.Skip(promised).Contains(left), where);
        next.Account();
        Assert.Equal(StoreStatus.Ok, Change(next, (3, [1])));
        Assert.Equal(StoreStatus.Ok, next.Close());
        return died;
    }
}
