// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using Xunit.Abstractions;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>
/// ⛔ WHAT A STATEMENT COSTS THE HOST, COUNTED (docs/rearchitecture/DESIGN-runtime-library.md 2.2.1.11), through the RELATIVE and INDEXED connectors, on files of N and of 4N records,
/// loaded in ascending and in random order, under <c>NO OTHER</c> and under <c>ALL OTHER</c>. The expected values are the design's, and the general
/// rules' statuses, never what the engine happens to do:
/// <list type="bullet">
///   <item>(a) A CHANGING STATEMENT writes its record into the log and nothing else: no page, no sync, whatever the size of the file. Now and then it makes a checkpoint, which
///   writes every page that changed since the last one ONCE, and syncs once.</item>
///   <item>(b) OPEN READS THE HEADER: after a CLOSE, an OPEN reads the metas, the lists and the log's end, whatever N, and writes and syncs nothing, for INPUT and for I-O; after a process
///   death (no CLOSE) it reads the records behind the last checkpoint and the pages they change, and the dead run unit's completed
///   statements are in the file. A relative file has its records in slots, which are written by the checkpoint after the one that proved them in the log, so its OPEN reads that part of
///   the log as well: at most what one checkpoint is made for (<see cref="SlotLogReads"/>), whatever N.</item>
///   <item>(c) RANDOM READ IS O(log n): 1 000 random READs by the prime key on the 4N store, the page cache dropped before
///   each, read exactly the path (d); by the unique alternate key, its tree's path and the
///   prime tree's, + 1 when the prefix seek of a (key value, release ordinal) composite crosses into the next leaf.</item>
///   <item>(d) A READ THAT NOBODY CAN INTERFERE WITH ASKS THE HOST NOTHING: an INPUT connector that admits no other writer (<c>NO OTHER</c>, <c>READ ONLY</c>) READs, STARTs and
///   READs NEXT over pages it has without a call. Where a writer is admitted each statement asks the log whether one wrote.</item>
///   <item>The READ NEXT walk: the walk reads
///   each page of the tree once, and the READ that meets the end answers '10' (ISO §2023:14.9.30.4 GR24a), the AT END
///   condition) within the same bound; along the alternate key WITH DUPLICATES each READ answers '02' exactly when the
///   next record carries the same key value (§2023:14.9.30.4 GR27a).</item>
///   <item>The exception paths cost no more than the success and write NOTHING when they change nothing: a WRITE refused
///   '22' — the prime key or a unique alternate key a record holds (§2023:14.9.51.4 GR42 b) and c); GR33 a) for RELATIVE) — and
///   §2023:14.9.51.4 GR15's <i>"the write operation does not take place"</i>; a READ and a DELETE refused '23' (§2023:9.1.13.5 GR3)
///   a)); a WRITE the medium refuses answers '30' (§2023:9.1.13.6 GR1), and after the CLOSE the next run unit's WRITE is within
///   its row and the refused record is not in the file; the permanent error then answers every later statement on the
///   connector (§2023:9.1.13.1) — WRITE, READ, READ NEXT, START, REWRITE and DELETE, one case each in both sharing modes —
///   asking the host NOTHING (docs/CONFORMANCE.md DOC-A.1-105: such a
///   statement <i>"does not touch the physical file"</i>), and outranks another run unit's lock; a READ that
///   meets another run unit's record lock answers '51' (§2023:9.1.13.8 GR1) writing nothing, a RETRY repeats only that bounded
///   statement (§2023:14.7.9.3 GR1), and a RETRY whose wait sees the lock released succeeds (§2023:14.7.9.3 GR4).</item>
/// </list>
/// </summary>
public abstract class KeyedStorePerformanceWitnessTests
{
    public enum Shape { Relative, Indexed, IndexedTwoAlternates }

    public enum Order { Ascending, Random }

    /// <summary>The smaller load. A leaf holds about 90 of these records and an internal page about 185 children, so N
    /// fills a prime tree of depth 2 and 4N one of depth 3: the depth growth the linearity witness allows is exercised (the
    /// case asserts it).</summary>
    private protected const int N = 5_000;

    private protected const int RecordBytes = 24;

    /// <summary>What a statement's entry reads of the log where another writer is admitted, in reads of the host: the header of its segment and its end.</summary>
    private protected const int EntryReads = 2;

    /// <summary>What a changing statement writes, in writes of the host: its record, and when the segment is full the header of the next one and the record that leads there.</summary>
    private protected const int StatementWrites = 3;

    /// <summary>What an OPEN after a CLOSE reads, in pages and reads of the log: the metas, the two lists of free pages, and the log's end.</summary>
    private protected const int OpenReads = 12;

    /// <summary>What an OPEN of a relative file reads of the log for its slots at most: the 8 MiB after which a checkpoint is due, 64 KiB at a time.</summary>
    private protected const int SlotLogReads = 128;

    /// <summary>The pages of a checkpoint beside the changed ones: the meta and the lists.</summary>
    private protected const int CheckpointPages = 8;

    /// <summary>One physical file: its host path (the connectors' handles and locks), its pages, its shape, the order its
    /// records are loaded in, and the alternate key values WITH DUPLICATES it already holds (a WRITE that adds one answers
    /// '02', §2023:9.1.13.2 GR2).</summary>
    private protected sealed class Cell(Shape shape, Order order, FileSharing sharing) : IDisposable
    {
        public readonly string Host = FileHarness.Tmp($"pb3336-{shape}-{order}-{sharing}");
        public readonly PageArrayMedium Pages = new();
        public readonly Shape Shape = shape;
        public readonly FileSharing Sharing = sharing;
        public bool Coherent => Sharing != FileSharing.NoOther;

        /// <summary>What an OPEN after a CLOSE reads at most.</summary>
        public int OpenReads => KeyedStorePerformanceWitnessTests.OpenReads + (Shape == Shape.Relative ? SlotLogReads : 0);

        public int AlternateKeys => Shape == Shape.IndexedTwoAlternates ? 2 : 0;
        private readonly HashSet<int> _duplicated = [];

        /// <summary>The record numbers 1..4N in load order.</summary>
        public readonly int[] Keys = LoadOrder(order);

        private static int[] LoadOrder(Order order)
        {
            var keys = Enumerable.Range(1, 4 * N).ToArray();
            if (order == Order.Random) new Random(3336).Shuffle(keys);
            return keys;
        }

        /// <summary>The status a successful WRITE of record n answers: '02' when the alternate key WITH DUPLICATES of
        /// record n duplicates one the file holds (§2023:9.1.13.2 GR2, "a duplicate key is detected"), '00' otherwise.</summary>
        public string Written(int n) => AlternateKeys > 0 && !_duplicated.Add(n % 97) ? "02" : "00";

        private void Register(FileRegistry reg, string name, FileSharing sharing)
        {
            if (Shape == Shape.Relative)
                reg.Registration.RegisterRelative(name, Host, RecordBytes, optional: false, accessMode: FileAccessMode.Dynamic,
                    relativeKeyDigits: 8, varyMin: -1, varyMax: -1);
            else
            {
                reg.Registration.RegisterIndexed(name, Host, RecordBytes, optional: false, accessMode: FileAccessMode.Dynamic,
                    primeKey: [new(0, 8)], varyMin: -1, varyMax: -1);
                if (Shape == Shape.IndexedTwoAlternates)
                {
                    reg.Registration.AddAlternateKey(name, [new(8, 8)], duplicates: true);
                    reg.Registration.AddAlternateKey(name, [new(16, 8)], duplicates: false);
                }
            }
            reg.Sharing.RegisterSharing(name, sharing, FileLockMode.Manual, multiple: false);
        }

        /// <summary>A new run unit with one connector on the file, opened in <paramref name="mode"/> over its own view of
        /// the pages.</summary>
        public (FileRegistry Reg, PageArrayMedium.View View) Open(string name, FileOpenMode mode, bool commit = false, FileSharing? sharing = null)
        {
            var reg = new FileRegistry();
            Register(reg, name, sharing ?? Sharing);
            if (commit) reg.Transactions.RegisterCommitControl(name);
            PageArrayMedium.View? view = null;
            PageMediumObserver.Value = _ => view = Pages.Open();
            try { reg.OpenStatic(name, mode); }
            finally { PageMediumObserver.Value = null; }
            Assert.Equal("00", reg.Status(name));
            return (reg, view!);
        }

        /// <summary>Load the records <c>Keys[from..to)</c> through a new run unit's <c>OPEN OUTPUT</c> (from 0) or
        /// <c>OPEN I-O</c>, and CLOSE it.</summary>
        public void Load(int from, int to)
        {
            var (reg, _) = Open("L", from == 0 ? FileOpenMode.Output : FileOpenMode.IO);
            for (int i = from; i < to; i++) Assert.Equal(Written(Keys[i]), Write(reg, "L", this, Keys[i]));
            reg.Close("L");
            Assert.Equal("00", reg.Status("L"));
        }

        public void Dispose()
        {
            FileHarness.TryDelete(Host);
        }
    }

    /// <summary>Record n: its prime key (the relative record number's digits for RELATIVE), an alternate key shared by
    /// every 97th record (WITH DUPLICATES), and a unique alternate key.</summary>
    private protected static string Rec(int n) => $"{n:D8}{n % 97:D8}{99_999_999 - n:D8}";

    private protected static string Write(FileRegistry reg, string name, Cell cell, int n, string? image = null)
    {
        if (cell.Shape == Shape.Relative) reg.SetRelativeKey(name, n);
        return reg.WriteShared(name, TransferRecord.Undivided(image ?? Rec(n)), -1, FileRecordLock.None, FileRetryKind.None, 0, page: null);
    }

    /// <summary>A READ by key: the prime key (key 0), or alternate key <paramref name="key"/> (1-based, in declaration
    /// order).</summary>
    private protected static string Read(FileRegistry reg, string name, Cell cell, int n, out string image, int key = 0,
        FileRecordLock phrase = FileRecordLock.None, FileRetryKind retry = FileRetryKind.None, long retryAmount = 0)
    {
        if (cell.Shape == Shape.Relative) reg.SetRelativeKey(name, n);
        return reg.ReadKeyedShared(name, key - 1, TransferRecord.Undivided(Rec(n)), phrase, ignoringLock: false, retry, retryAmount, out image);
    }

    private protected static string ReadNext(FileRegistry reg, string name, out string image) =>
        reg.ReadShared(name, previous: false, FileRecordLock.None, advancingOnLock: false, ignoringLock: false,
            FileRetryKind.None, 0, out image);

    private protected static string Delete(FileRegistry reg, string name, Cell cell, int n, FileRetryKind retry = FileRetryKind.None,
        long retryAmount = 0)
    {
        if (cell.Shape == Shape.Relative) reg.SetRelativeKey(name, n);
        return reg.DeleteShared(name, TransferRecord.Undivided(Rec(n)), retry, retryAmount);
    }

    private protected static string Rewrite(FileRegistry reg, string name, Cell cell, int n, string? image = null)
    {
        if (cell.Shape == Shape.Relative) reg.SetRelativeKey(name, n);
        return reg.RewriteShared(name, TransferRecord.Undivided(image ?? Rec(n)), -1, FileRecordLock.None, FileRetryKind.None, 0);
    }

    private protected static PagedFile Store(FileRegistry reg, string name) =>
        reg.PagedStoreOf(name) ?? throw new InvalidOperationException($"'{name}' is attached to no paged store");

    /// <summary>The roots of the file's record trees: the prime tree, then one per alternate key.</summary>
    private protected static IEnumerable<PagePointer> Roots(MetaPage meta) => [meta.PrimeRoot, .. meta.AlternateRoots];

    /// <summary>The depth of the tree at <paramref name="root"/>: the pages on its leftmost path (every leaf of a B+ tree
    /// lies at one depth, 2.2.1.4).</summary>
    private protected static int Depth(PagedFile store, PagePointer root)
    {
        var page = new byte[PageHeader.PageSize];
        int depth = 0;
        for (var at = root; !at.IsNone;)
        {
            Assert.Equal(PageCheck.Whole, store.Read(at, page));
            depth++;
            if (PageHeader.Decode(page).Kind == PageKind.Leaf) break;
            at = PagePointer.Read(page.AsSpan(PageHeader.Bytes));
        }
        return depth;
    }

    /// <summary>The pages on the way from the root to a leaf of each tree, the prime one first, as the trees stand: what waits for a checkpoint counts.</summary>
    private protected static int[] Depths(PagedFile store) =>
        [.. Enumerable.Range(0, 1 + store.Meta.AlternateRoots.Count).Select(i => Depth(store.Tree(i == 0 ? TreeId.Prime : TreeId.Alternate(i - 1))))];

    private static int Depth(BTree tree)
    {
        if (tree.IsEmpty) return 0;
        int depth = 1;
        for (var node = tree.Load(tree.ViewRoot); !node.IsLeaf; node = tree.Load(node.Child(0))) depth++;
        return depth;
    }

    /// <summary>Every page of the tree at <paramref name="root"/> (2.2.1.4's internal-page layout: the leftmost child, then
    /// each separator key with the child to its right).</summary>
    private protected static HashSet<uint> TreePages(PagedFile store, PagePointer root)
    {
        var page = new byte[PageHeader.PageSize];
        var pages = new HashSet<uint>();
        var level = root.IsNone ? [] : new List<PagePointer> { root };
        while (level.Count > 0)
        {
            var next = new List<PagePointer>();
            foreach (var p in level)
            {
                pages.Add(p.Page);
                Assert.Equal(PageCheck.Whole, store.Read(p, page));
                var h = PageHeader.Decode(page);
                if (h.Kind == PageKind.Leaf) continue;
                var body = page.AsSpan(PageHeader.Bytes);
                next.Add(PagePointer.Read(body));
                int at = PagePointer.Bytes;
                for (int i = 0; i < h.Entries; i++)
                {
                    at += 2 + BinaryPrimitives.ReadUInt16LittleEndian(body[at..]);
                    next.Add(PagePointer.Read(body[at..]));
                    at += PagePointer.Bytes;
                }
            }
            level = next;
        }
        return pages;
    }

    private protected static IoCounters Since(PagedFile store, IoCounters before)
    {
        var now = store.Counters;
        return new(now.PagesRead - before.PagesRead, now.PagesWritten - before.PagesWritten, now.Syncs - before.Syncs, now.LogWrites - before.LogWrites,
            now.LogBytes - before.LogBytes, now.LogReads - before.LogReads, now.Growths - before.Growths, now.WriteCalls - before.WriteCalls);
    }

    /// <summary>A statement changed nothing in the file.</summary>
    private protected static void AssertNothingWritten(IoCounters cost)
    {
        Assert.Equal(0, cost.PagesWritten);
        Assert.Equal(0, cost.LogWrites);
        Assert.Equal(0, cost.Syncs);
    }

    /// <summary>A changing statement's row: its record, no page and no sync.</summary>
    private protected static void AssertOneRecord(IoCounters cost)
    {
        Assert.Equal(0, cost.PagesWritten);
        Assert.Equal(0, cost.Syncs);
        Assert.InRange(cost.LogWrites, 1, StatementWrites);
    }
}

/// <summary>
/// THE LOAD, OPEN AND RANDOM-READ WITNESS (2.2.1.11 (a) to (c)): a load of N
/// and then 4N records, an OPEN that reads the header whatever N, and 1 000 random READs that each read one path. It is
/// the family's costliest case, so each (file shape, sharing mode) is a class of
/// its own and the classes run in parallel; the other witnesses are <see cref="KeyedStoreStatementWitnessTests"/>.
/// </summary>
/// <param name="shape">The file shape.</param>
/// <param name="sharing">The sharing mode this class witnesses.</param>
/// <param name="output">The test output.</param>
public abstract class KeyedStoreLoadWitnessTests(KeyedStorePerformanceWitnessTests.Shape shape, FileSharing sharing,
    ITestOutputHelper output) : KeyedStorePerformanceWitnessTests
{
    /// <summary>The key orders of the load (the sharing mode is the class's).</summary>
    public static TheoryData<Order> Orders() => [.. Enum.GetValues<Order>()];

    /// <summary>One load phase through the connector <paramref name="name"/>: WRITE the records <c>Keys[from..to)</c>, asserting every statement against its row. A statement that makes a
    /// checkpoint writes the pages that were changed, each once, and no others: the store counts them as the statements change them.</summary>
    private void Load(FileRegistry reg, string name, Cell cell, int from, int to)
    {
        var store = Store(reg, name);
        int checkpoints = 0;
        long mostWritten = 0, records = 0;
        for (int i = from; i < to; i++)
        {
            var before = store.Counters;
            int dirty = store.Dirty;
            Assert.Equal(cell.Written(cell.Keys[i]), Write(reg, name, cell, cell.Keys[i]));
            var cost = Since(store, before);
            records += cost.LogBytes;
            if (cost.Syncs == 0)
            {
                AssertOneRecord(cost);
                continue;
            }
            checkpoints++;
            mostWritten = Math.Max(mostWritten, cost.PagesWritten);
            Assert.Equal(1, cost.Syncs);
            Assert.InRange(cost.PagesWritten, 1, dirty + 2 * (cell.AlternateKeys + 1) * Depths(store).Max() + CheckpointPages);
        }
        output.WriteLine($"{cell.Shape}/{cell.Sharing}: records {from + 1}..{to}: {records / (to - from)} bytes of log a record, {checkpoints} checkpoints of at most {mostWritten} pages, {store.Dirty} pages wait, depths [{string.Join(",", Depths(store))}]");
        Assert.InRange(checkpoints, 0, 1 + (to - from) / 1_000);
    }

    /// <summary>The OPEN row (2.2.1.11) after a CLOSE: it reads the header and writes nothing, for INPUT and for I-O, and a CLOSE of a file nobody changed is as quiet. Answers what
    /// the INPUT OPEN read.</summary>
    private long OpenAfterClose(Cell cell, string tag)
    {
        long read = 0;
        foreach (var mode in new[] { FileOpenMode.IO, FileOpenMode.Input })
        {
            var (reg, _) = cell.Open("O", mode);
            var store = Store(reg, "O");
            var open = store.Counters;
            output.WriteLine($"OPEN {mode} after a CLOSE at {tag}: {open}");
            read = open.PagesRead + open.LogReads;
            Assert.InRange(read, 1, cell.OpenReads);
            AssertNothingWritten(open);
            reg.Close("O");
            Assert.Equal("00", reg.Status("O"));
            AssertNothingWritten(store.Counters);
        }
        return read;
    }

    [Theory]
    [MemberData(nameof(Orders))]
    public void A_write_is_one_record_an_open_reads_the_header_and_a_random_read_reads_one_path(Order order)
    {
        using var cell = new Cell(shape, order, sharing);

        // (a) The load of N through OPEN OUTPUT, then of 4N through OPEN I-O.
        var (loader, _) = cell.Open("L", FileOpenMode.Output);
        Load(loader, "L", cell, 0, N);
        int[] depthsAtN = Depths(Store(loader, "L"));
        loader.Close("L");
        Assert.Equal("00", loader.Status("L"));

        // (b) at N.
        long openReadsAtN = OpenAfterClose(cell, "N");

        (loader, _) = cell.Open("L", FileOpenMode.IO);
        Load(loader, "L", cell, N, 4 * N);
        int[] depthsAt4N = Depths(Store(loader, "L"));
        var closing = Store(loader, "L");
        var beforeClose = closing.Counters;
        loader.Close("L");
        Assert.Equal("00", loader.Status("L"));
        Assert.Equal(1, Since(closing, beforeClose).Syncs);
        if (shape != Shape.Relative) Assert.Equal(depthsAtN[0] + 1, depthsAt4N[0]);   // the sizes straddle the prime tree's root split
        Assert.All(depthsAt4N.Zip(depthsAtN), d => Assert.InRange(d.First - d.Second, 0, 1));

        // (b) at 4N: the same bound, whatever N.
        long openReadsAt4N = OpenAfterClose(cell, "4N");
        if (shape != Shape.Relative) Assert.InRange(openReadsAt4N, 1, openReadsAtN + 2);

        // (c) 1 000 random READs by key on the 4N store, each with the cache cold.
        var (reader, _) = cell.Open("R", FileOpenMode.Input);
        var store = Store(reader, "R");
        int entry = cell.Coherent ? EntryReads : 0;
        int[] depths = Depths(store);
        var random = new Random(1000);
        for (int i = 0; i < 1_000; i++)
        {
            int n = random.Next(1, 4 * N + 1);
            store.DropCache();
            var before = store.Counters;
            Assert.Equal("00", Read(reader, "R", cell, n, out string image));
            Assert.Equal(Rec(n), image);
            var cost = Since(store, before);
            // A relative record is one read of its slot, and none while it waits for its checkpoint; the way through the table of the extents is known when the last READ was in the same one.
            Assert.InRange(cost.PagesRead, shape == Shape.Relative ? 0 : depths[0], depths[0] + (shape == Shape.Relative ? 1 : 0));
            Assert.InRange(cost.LogReads, 0, entry);
            AssertNothingWritten(cost);
        }
        // By the unique alternate key: its own tree's path, then the prime tree's (the record lives in the prime tree). The
        // alternate tree holds (key value, release ordinal) composites (2.2.1.3), so the seek for a key value is a prefix
        // seek, which lands past the last entry of a leaf when the value's entry begins the next leaf: one more page then.
        if (cell.AlternateKeys > 0)
        {
            int crossed = 0;
            for (int i = 0; i < 1_000; i++)
            {
                int n = random.Next(1, 4 * N + 1);
                store.DropCache();
                var before = store.Counters;
                Assert.Equal("00", Read(reader, "R", cell, n, out string image, key: 2));
                Assert.Equal(Rec(n), image);
                var cost = Since(store, before);
                Assert.InRange(cost.PagesRead, depths[2] + depths[0], depths[2] + depths[0] + 1);
                if (cost.PagesRead > depths[2] + depths[0]) crossed++;
                AssertNothingWritten(cost);
            }
            output.WriteLine($"{shape}/{order}/{sharing}: {crossed} of 1 000 READs by the unique alternate key crossed a leaf");
            Assert.InRange(crossed, 0, 100);   // only the values that begin a leaf: a few in a hundred
        }
        reader.Close("R");
        Assert.Equal("00", reader.Status("R"));
    }
}

/// <summary>
/// THE STATEMENT WITNESSES (2.2.1.11 (c) to (e), the exception paths, the process death, the replayed permanent error, the
/// transaction costs and the lock answers) on one file shape; the load witness is
/// <see cref="KeyedStoreLoadWitnessTests"/>. Each file shape is one derived class.
/// </summary>
/// <param name="shape">The file shape.</param>
/// <param name="output">The test output.</param>
public abstract class KeyedStoreStatementWitnessTests(KeyedStorePerformanceWitnessTests.Shape shape, ITestOutputHelper output)
    : KeyedStorePerformanceWitnessTests
{
    /// <summary>The cells of one file shape (each shape is its own class, so the three run in parallel).</summary>
    public static TheoryData<Order, FileSharing> Cells()
    {
        var data = new TheoryData<Order, FileSharing>();
        foreach (var order in Enum.GetValues<Order>())
            foreach (var sharing in new[] { FileSharing.NoOther, FileSharing.AllOther })
                data.Add(order, sharing);
        return data;
    }

    [Theory]
    [MemberData(nameof(Cells))]
    public void A_read_next_walk_reads_each_page_once_and_the_end_answers_ten(Order order, FileSharing sharing)
    {
        using var cell = new Cell(shape, order, sharing);
        cell.Load(0, N);

        var (reader, _) = cell.Open("R", FileOpenMode.Input);
        var store = Store(reader, "R");
        int entry = cell.Coherent ? EntryReads : 0;
        int[] depths = Depths(store);
        int treePages = TreePages(store, store.Meta.PrimeRoot).Count;
        store.DropCache();
        var walkFrom = store.Counters;
        int[] held = [.. cell.Keys[..N].Order()];   // ascending key order, whatever the load order
        int seen = 0;
        string status;
        while (true)
        {
            var before = store.Counters;
            status = ReadNext(reader, "R", out string image);
            var cost = Since(store, before);
            Assert.InRange(cost.PagesRead, 0, 1 + depths[0]);
            Assert.InRange(cost.LogReads, 0, entry);
            AssertNothingWritten(cost);
            if (status != "00") break;
            Assert.Equal(Rec(held[seen++]), image);
        }
        Assert.Equal("10", status);   // the AT END condition: the AT END phrase's branch is taken, NOT AT END's is not
        Assert.Equal(N, seen);
        var walk = Since(store, walkFrom);
        output.WriteLine($"{shape}/{order}/{sharing}: READ NEXT walk of {N} records read {walk.PagesRead} pages; the tree has {treePages}");
        Assert.Equal(treePages, walk.PagesRead);

        // Along the alternate key WITH DUPLICATES: its tree's walk and one prime lookup per record; '02' exactly when the
        // next record in that key's order carries the same value (§2023:14.9.30.4 GR27a).
        if (cell.AlternateKeys > 0)
        {
            Assert.Equal("00", reader.StartIndexed("R", 0, ">=", TransferRecord.Undivided(Rec(97)), StartKeyLength.OfWidth(8)));
            store.DropCache();
            var walked = new List<(string Status, string Image)>();
            for (int i = 0; i < 2_000; i++)
            {
                var before = store.Counters;
                walked.Add((ReadNext(reader, "R", out string image), image));
                var cost = Since(store, before);
                Assert.InRange(cost.PagesRead, 0, 1 + depths[1] + depths[0]);
                AssertNothingWritten(cost);
            }
            for (int i = 0; i + 1 < walked.Count; i++)
                Assert.Equal(walked[i].Image[8..16] == walked[i + 1].Image[8..16] ? "02" : "00", walked[i].Status);
        }
        reader.Close("R");
        Assert.Equal("00", reader.Status("R"));
    }

    /// <summary>⛔ A READ, a START and a READ NEXT of an INPUT connector over pages in memory ask the host NOTHING when its sharing admits no writer (§2023:9.1.15 GR1 and GR2: <c>NO OTHER</c>
    /// and <c>READ ONLY</c>): nobody can have changed the file since. Where a writer is admitted (<c>ALL OTHER</c>) each asks the log, and reads no page.</summary>
    [Theory]
    [InlineData(FileSharing.NoOther)]
    [InlineData(FileSharing.ReadOnly)]
    [InlineData(FileSharing.AllOther)]
    public void An_input_statement_over_cached_pages_asks_the_host_nothing_when_no_writer_is_admitted(FileSharing admitted)
    {
        using var cell = new Cell(shape, Order.Ascending, FileSharing.NoOther);
        cell.Load(0, 2_000);
        var (reader, _) = cell.Open("R", FileOpenMode.Input, sharing: admitted);
        var store = Store(reader, "R");
        for (int pass = 0; pass < 2; pass++)
        {
            var before = store.Counters;
            int statements = 0;
            foreach (int n in new[] { 1, 700, 1_999, 2_000, 350 })
            {
                Assert.Equal("00", Read(reader, "R", cell, n, out string image));
                Assert.Equal(Rec(n), image);
                Assert.Equal("23", Read(reader, "R", cell, 9_000, out _));
                Assert.Equal("00", cell.Shape == Shape.Relative ? reader.StartRelative("R", ">=", n)
                    : reader.StartIndexed("R", -1, ">=", TransferRecord.Undivided(Rec(n)), StartKeyLength.OfWidth(8)));
                Assert.Equal("00", ReadNext(reader, "R", out image));
                Assert.Equal(Rec(n), image);
                statements += 4;
            }
            var cost = Since(store, before);
            output.WriteLine($"{shape}/{admitted}, pass {pass}: {statements} statements, {cost}");
            AssertNothingWritten(cost);
            if (pass == 0) continue;   // the pages are read
            Assert.Equal(0, cost.PagesRead);
            if (admitted == FileSharing.AllOther) Assert.InRange(cost.LogReads, statements, statements * EntryReads);
            else Assert.Equal(0, cost.Calls);
        }
        reader.Close("R");
        Assert.Equal("00", reader.Status("R"));
    }

    [Theory]
    [MemberData(nameof(Cells))]
    public void An_exception_path_costs_no_more_than_the_success_and_writes_nothing_when_it_changes_nothing(Order order,
        FileSharing sharing)
    {
        using var cell = new Cell(shape, order, sharing);
        cell.Load(0, N);
        var (writer, view) = cell.Open("W", FileOpenMode.IO);
        var store = Store(writer, "W");
        int depth = Depths(store).Max();
        int readBound = (cell.AlternateKeys + 1) * depth;

        // A WRITE of a record whose key the file holds: '22', the INVALID KEY branch, and nothing written.
        var before = store.Counters;
        Assert.Equal("22", Write(writer, "W", cell, cell.Keys[7]));
        var cost = Since(store, before);
        AssertNothingWritten(cost);
        Assert.InRange(cost.PagesRead, 0, readBound);
        if (cell.AlternateKeys > 0)
        {
            // A new prime key whose UNIQUE alternate key another record holds: '22' too, and still nothing written.
            int n = 4 * N + 1;
            string clash = $"{n:D8}{n % 97:D8}{99_999_999 - cell.Keys[7]:D8}";
            before = store.Counters;
            Assert.Equal("22", Write(writer, "W", cell, n, clash));
            cost = Since(store, before);
            AssertNothingWritten(cost);
            Assert.InRange(cost.PagesRead, 0, readBound);
        }

        // A READ and a DELETE of a record the file does not hold: '23', the INVALID KEY branch, nothing written.
        int absent = 4 * N + 2;
        store.DropCache();
        before = store.Counters;
        Assert.Equal("23", Read(writer, "W", cell, absent, out _));
        cost = Since(store, before);
        AssertNothingWritten(cost);
        Assert.Equal(Depths(store)[0], cost.PagesRead);
        before = store.Counters;
        Assert.Equal("23", Delete(writer, "W", cell, absent));
        cost = Since(store, before);
        AssertNothingWritten(cost);

        // A WRITE the medium refuses at its record: '30' (§2023:9.1.13.6 GR1); the CLOSE ends the permanent error
        // (DOC-A.1-105's technique). Its replay on every verb is A_replayed_permanent_error_touches_nothing.
        view.RefuseWrite = _ => new IOException("the medium is full");
        Assert.Equal("30", Write(writer, "W", cell, cell.Keys[N]));
        view.RefuseWrite = null;
        writer.Close("W");
        Assert.Equal("00", writer.Status("W"));

        // The next run unit's WRITE is within its row, and the file holds its record and not the refused one.
        (writer, _) = cell.Open("W", FileOpenMode.IO);
        store = Store(writer, "W");
        before = store.Counters;
        Assert.Equal(cell.Written(cell.Keys[N + 1]), Write(writer, "W", cell, cell.Keys[N + 1]));
        cost = Since(store, before);
        output.WriteLine($"{shape}/{order}/{sharing}: the WRITE after the refusal: {cost}");
        AssertOneRecord(cost);
        writer.Close("W");
        Assert.Equal("00", writer.Status("W"));
        var (reader, _) = cell.Open("R", FileOpenMode.Input);
        Assert.Equal("00", Read(reader, "R", cell, cell.Keys[N + 1], out string kept));
        Assert.Equal(Rec(cell.Keys[N + 1]), kept);
        Assert.Equal("23", Read(reader, "R", cell, cell.Keys[N], out _));
        reader.Close("R");
    }

    /// <summary>An OPEN after a process death reads the header, the dead run unit's records, and the pages they change: never the file. It writes nothing, for INPUT and for I-O, and every
    /// completed statement is there.</summary>
    [Theory]
    [MemberData(nameof(Cells))]
    public void An_open_after_a_process_death_replays_the_log_and_keeps_the_completed_statements(
        Order order, FileSharing sharing)
    {
        using var cell = new Cell(shape, order, sharing);
        cell.Load(0, N);

        // A run unit WRITEs 100 records and dies: no CLOSE reaches the file (its handle and locks go with it).
        const int completed = 100;
        var (dying, view) = cell.Open("D", FileOpenMode.IO);
        for (int i = N; i < N + completed; i++) Assert.Equal(cell.Written(cell.Keys[i]), Write(dying, "D", cell, cell.Keys[i]));
        view.Die();
        dying.Close("D");

        foreach (var mode in new[] { FileOpenMode.Input, FileOpenMode.IO, FileOpenMode.Input })
        {
            var (reader, _) = cell.Open("R", mode);
            var store = Store(reader, "R");
            var open = store.Counters;
            int touched = completed * (cell.AlternateKeys + 1) * 2 + 2 * Depths(store).Sum();
            output.WriteLine($"{shape}/{order}/{sharing}: OPEN {mode} after a death: {open}; the statements touch at most {touched} pages");
            Assert.InRange(open.PagesRead, 3, OpenReads + touched);
            Assert.InRange(open.LogReads, 1, cell.OpenReads);
            AssertNothingWritten(open);
            foreach (int i in new[] { N, N + 1, N + completed / 2, N + completed - 1 })
            {
                Assert.Equal("00", Read(reader, "R", cell, cell.Keys[i], out string image));
                Assert.Equal(Rec(cell.Keys[i]), image);
            }
            reader.Close("R");
            Assert.Equal("00", reader.Status("R"));
        }
    }

    /// <summary>The statements a replayed permanent error is witnessed on, one case each.</summary>
    public enum Verb { Write, Read, ReadNext, Start, Rewrite, Delete }

    /// <summary>Each verb in each sharing mode: under <c>NO OTHER</c> no statement enters the store, under <c>ALL OTHER</c>
    /// every other statement is a coherent entry under the store mutex (2.2.1.7), and the replay is answered before it.</summary>
    public static TheoryData<FileSharing, Verb> ReplayCells()
    {
        var data = new TheoryData<FileSharing, Verb>();
        foreach (var sharing in new[] { FileSharing.NoOther, FileSharing.AllOther })
            foreach (var verb in Enum.GetValues<Verb>())
                data.Add(sharing, verb);
        return data;
    }

    /// <summary>⛔ A REPLAYED PERMANENT ERROR TOUCHES NOTHING. After a WRITE the medium refuses ('30', §2023:9.1.13.6 GR1),
    /// §2023:9.1.13.1 keeps the condition <i>"in effect for all subsequent input-output operations on the file"</i>, and the
    /// technique this processor provides (docs/CONFORMANCE.md DOC-A.1-105) says such a statement <i>"does not touch the
    /// physical file, it sets the same I-O status again"</i>: the verb answers '30', with the page cache cold, reading,
    /// writing and syncing nothing — not the coherent entry's log, so it takes no store mutex either
    /// (<c>KeyedConnector.BeginStatement</c>; 2.2.1.11's unsuccessful row) — and the file is as it was: the CLOSE ends the
    /// condition, the record the verb named is unchanged, and the refused record is absent.</summary>
    [Theory]
    [MemberData(nameof(ReplayCells))]
    public void A_replayed_permanent_error_touches_nothing(FileSharing sharing, Verb verb)
    {
        const int Held = 200;
        using var cell = new Cell(shape, Order.Ascending, sharing);
        cell.Load(0, Held);
        var (writer, view) = cell.Open("W", FileOpenMode.IO);
        var store = Store(writer, "W");
        view.RefuseWrite = _ => new IOException("the medium is full");
        Assert.Equal("30", Write(writer, "W", cell, cell.Keys[Held]));
        view.RefuseWrite = null;

        int named = cell.Keys[3];
        store.DropCache();
        var before = store.Counters;
        string status = verb switch
        {
            Verb.Write => Write(writer, "W", cell, cell.Keys[Held + 1]),
            Verb.Read => Read(writer, "W", cell, named, out _),
            Verb.ReadNext => ReadNext(writer, "W", out _),
            Verb.Start => cell.Shape == Shape.Relative
                ? writer.StartRelative("W", ">=", named)
                : writer.StartIndexed("W", -1, ">=", TransferRecord.Undivided(Rec(named)), StartKeyLength.OfWidth(8)),
            Verb.Rewrite => Rewrite(writer, "W", cell, named),
            Verb.Delete => Delete(writer, "W", cell, named),
            _ => throw new ArgumentOutOfRangeException(nameof(verb)),
        };
        Assert.Equal("30", status);
        Assert.Equal("30", writer.Status("W"));
        Assert.Equal(new IoCounters(0, 0, 0), Since(store, before));
        writer.Close("W");
        Assert.Equal("00", writer.Status("W"));

        var (reader, _) = cell.Open("R", FileOpenMode.Input);
        Assert.Equal("00", Read(reader, "R", cell, named, out string image));
        Assert.Equal(Rec(named), image);
        Assert.Equal("23", Read(reader, "R", cell, cell.Keys[Held], out _));
        Assert.Equal("23", Read(reader, "R", cell, cell.Keys[Held + 1], out _));
        reader.Close("R");
        Assert.Equal("00", reader.Status("R"));
    }

    /// <summary>Record n with its alternate key WITH DUPLICATES moved (the prime and the unique key kept): a REWRITE that
    /// changes the record's bytes and, under two alternate keys, one alternate tree.</summary>
    private static string Changed(int n) => $"{n:D8}{(n + 1) % 97:D8}{99_999_999 - n:D8}";

    /// <summary>⛔ WITNESS (e) OF 2.2.1.11: A TRANSACTION COSTS ITS OWN RECORDS ONLY. Run unit A under commit
    /// control REWRITEs m records of the loaded file and B, beside it, REWRITEs others. A's ROLLBACK is a record of the log for several of its changes, with no page and no sync,
    /// and leaves every record of B's byte-identical (§2023:14.9.36.4 GR3, the run unit's OWN changes). A's COMMIT after m more
    /// changes is such records and one sync, and reads no page it has.</summary>
    [Fact]
    public void A_transaction_costs_its_own_records_only()
    {
        const int M = 40;
        using var cell = new Cell(shape, Order.Random, FileSharing.AllOther);
        cell.Load(0, N);
        var (a, _) = cell.Open("A", FileOpenMode.IO, commit: true);
        var (b, _) = cell.Open("B", FileOpenMode.IO);
        Assert.Null(a.Transactions.Commit());   // the file is open at the COMMIT, so the ROLLBACK leaves it open (§2023:14.9.36.4 GR3)
        int[] ours = cell.Keys[100..(100 + M)], theirs = cell.Keys[200..220];
        // A REWRITE whose alternate key WITH DUPLICATES meets another record's value answers '02' (§2023:9.1.13.2 GR2).
        foreach (int n in theirs) Assert.Matches("^0[02]$", Rewrite(b, "B", cell, n, Changed(n)));
        foreach (int n in ours) Assert.Matches("^0[02]$", Rewrite(a, "A", cell, n, Changed(n)));

        var store = Store(a, "A");
        var before = store.Counters;
        Assert.Null(a.Transactions.Rollback());
        var cost = Since(store, before);
        output.WriteLine($"{shape}: ROLLBACK of {M} records: {cost}");
        Assert.Equal((0, 0), (cost.PagesWritten, cost.Syncs));
        Assert.InRange(cost.LogWrites, 1, M / 2);
        Assert.Equal(0, cost.PagesRead);
        foreach (int n in ours)
        {
            Assert.Equal("00", Read(b, "B", cell, n, out string image));
            Assert.Equal(Rec(n), image);
        }
        foreach (int n in theirs)
        {
            Assert.Equal("00", Read(b, "B", cell, n, out string image));
            Assert.Equal(Changed(n), image);
        }

        foreach (int n in ours) Assert.Matches("^0[02]$", Rewrite(a, "A", cell, n, Changed(n)));
        before = store.Counters;
        Assert.Null(a.Transactions.Commit());
        cost = Since(store, before);
        output.WriteLine($"{shape}: COMMIT of {M} records: {cost}");
        Assert.Equal(1, cost.Syncs);
        Assert.Equal(0, cost.PagesWritten);
        Assert.Equal(0, cost.PagesRead);
        Assert.InRange(cost.LogWrites, 1, M / 2);
        a.Close("A");
        b.Close("B");
        Assert.Equal("00", a.Status("A"));
        Assert.Equal("00", b.Status("B"));
    }

    [Fact]
    public void A_read_that_meets_another_run_units_lock_answers_fifty_one_and_a_retry_repeats_only_the_bounded_statement()
    {
        using var cell = new Cell(shape, Order.Random, FileSharing.AllOther);
        cell.Load(0, N);

        var (a, _) = cell.Open("A", FileOpenMode.IO);
        var (b, bView) = cell.Open("B", FileOpenMode.IO);
        int n = cell.Keys[123];
        Assert.Equal("00", Read(a, "A", cell, n, out _, phrase: FileRecordLock.WithLock));
        var store = Store(b, "B");
        int bound = Depths(store)[0];

        store.DropCache();
        var before = store.Counters;
        Assert.Equal("51", Read(b, "B", cell, n, out _));
        var cost = Since(store, before);
        Assert.InRange(cost.PagesRead, 0, bound);
        AssertNothingWritten(cost);

        var pauses = new List<TimeSpan>();
        RetryDiscipline.PauseObserver.Value = pauses.Add;
        try
        {
            // RETRY 3 TIMES: three more attempts after the first, each the same bounded statement, then '51'.
            before = store.Counters;
            Assert.Equal("51", Read(b, "B", cell, n, out _, retry: FileRetryKind.Times, retryAmount: 3));
            cost = Since(store, before);
            Assert.Equal(3, pauses.Count);
            Assert.InRange(cost.PagesRead, 0, 4 * bound);
            AssertNothingWritten(cost);

            // The lock is released during the second wait: the next attempt reads the record.
            pauses.Clear();
            RetryDiscipline.PauseObserver.Value = t =>
            {
                pauses.Add(t);
                if (pauses.Count == 2) a.Unlock("A", records: true);
            };
            Assert.Equal("00", Read(b, "B", cell, n, out string image, retry: FileRetryKind.Times, retryAmount: 3));
            Assert.Equal(Rec(n), image);
            Assert.Equal(2, pauses.Count);

            // A permanent error in effect OUTRANKS the lock (§2023:9.1.13.1; DOC-A.1-105, "The condition outranks every other
            // status the later statement would have taken"): with A holding n again, B's medium refuses a WRITE ('30'), and
            // B's READ and DELETE of n then answer '30', not '51' — no RETRY pause, no page read.
            b.Unlock("B", records: true);
            Assert.Equal("00", Read(a, "A", cell, n, out _, phrase: FileRecordLock.WithLock));
            bView.RefuseWrite = _ => new IOException("the medium is full");
            Assert.Equal("30", Write(b, "B", cell, cell.Keys[N]));
            bView.RefuseWrite = null;
            pauses.Clear();
            RetryDiscipline.PauseObserver.Value = pauses.Add;
            before = store.Counters;
            Assert.Equal("30", Read(b, "B", cell, n, out _, retry: FileRetryKind.Times, retryAmount: 3));
            Assert.Equal("30", Delete(b, "B", cell, n, retry: FileRetryKind.Times, retryAmount: 3));
            Assert.Empty(pauses);
            Assert.Equal(new IoCounters(0, 0, 0), Since(store, before));
        }
        finally { RetryDiscipline.PauseObserver.Value = null; }
        b.Close("B");
        a.Close("A");
        Assert.Equal("00", a.Status("A"));
        Assert.Equal("00", b.Status("B"));
    }
}

/// <summary>2.2.1.11's witnesses on a RELATIVE file (one tree keyed by the relative record number).</summary>
public sealed class RelativeStorePerformanceWitnessTests(ITestOutputHelper output)
    : KeyedStoreStatementWitnessTests(Shape.Relative, output);

/// <summary>2.2.1.11's witnesses on an INDEXED file with no alternate key.</summary>
public sealed class IndexedStorePerformanceWitnessTests(ITestOutputHelper output)
    : KeyedStoreStatementWitnessTests(Shape.Indexed, output);

/// <summary>2.2.1.11's witnesses on an INDEXED file with two alternate keys, one WITH DUPLICATES and one unique.</summary>
public sealed class IndexedTwoAlternatesStorePerformanceWitnessTests(ITestOutputHelper output)
    : KeyedStoreStatementWitnessTests(Shape.IndexedTwoAlternates, output);

/// <summary>The load witness on Relative files under <c>NoOther</c>.</summary>
public sealed class RelativeStoreLoadNoOtherWitnessTests(ITestOutputHelper output)
    : KeyedStoreLoadWitnessTests(KeyedStorePerformanceWitnessTests.Shape.Relative, FileSharing.NoOther, output);

/// <summary>The load witness on Relative files under <c>AllOther</c>.</summary>
public sealed class RelativeStoreLoadAllOtherWitnessTests(ITestOutputHelper output)
    : KeyedStoreLoadWitnessTests(KeyedStorePerformanceWitnessTests.Shape.Relative, FileSharing.AllOther, output);

/// <summary>The load witness on Indexed files under <c>NoOther</c>.</summary>
public sealed class IndexedStoreLoadNoOtherWitnessTests(ITestOutputHelper output)
    : KeyedStoreLoadWitnessTests(KeyedStorePerformanceWitnessTests.Shape.Indexed, FileSharing.NoOther, output);

/// <summary>The load witness on Indexed files under <c>AllOther</c>.</summary>
public sealed class IndexedStoreLoadAllOtherWitnessTests(ITestOutputHelper output)
    : KeyedStoreLoadWitnessTests(KeyedStorePerformanceWitnessTests.Shape.Indexed, FileSharing.AllOther, output);

/// <summary>The load witness on IndexedTwoAlternates files under <c>NoOther</c>.</summary>
public sealed class IndexedTwoAlternatesStoreLoadNoOtherWitnessTests(ITestOutputHelper output)
    : KeyedStoreLoadWitnessTests(KeyedStorePerformanceWitnessTests.Shape.IndexedTwoAlternates, FileSharing.NoOther, output);

/// <summary>The load witness on IndexedTwoAlternates files under <c>AllOther</c>.</summary>
public sealed class IndexedTwoAlternatesStoreLoadAllOtherWitnessTests(ITestOutputHelper output)
    : KeyedStoreLoadWitnessTests(KeyedStorePerformanceWitnessTests.Shape.IndexedTwoAlternates, FileSharing.AllOther, output);
