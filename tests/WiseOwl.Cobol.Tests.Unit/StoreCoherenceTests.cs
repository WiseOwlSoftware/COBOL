// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Tests.Unit.Store;
using Xunit;
using static WiseOwl.Cobol.Tests.Shared.FileHarness;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ COHERENCE ACROSS RUN UNITS AT PAGE GRANULARITY, THROUGH THE CONNECTORS (DESIGN-runtime-library.md 2.2.1.7, in
/// docs/rearchitecture). Within a run unit every connector over a physical file attaches to ONE store
/// (<see cref="StoreTable"/>), so a sibling's change is visible at once; across run units the FILE is the truth, and a
/// coherent statement learns of another run unit's change by reading the statement log where it stopped the last time, and applies the records it finds there to the trees it has. ISO §2023:9.1.15 GR3, <i>"The sharing
/// with all other mode allows concurrent access to a physical file through other file connectors specifying input, I-O, or
/// extend mode"</i>; §2023:9.1.15 GR2, <i>"restricts concurrent access to a physical file through file connectors other than this
/// one, to input mode"</i>. Every case runs both organizations, and every expected value is the design text's or a general
/// rule's, never what the engine happens to do:
/// <list type="bullet">
///   <item>2.2.1.17, "the connectors' coherence": a sibling's change seen at its next statement, and another run unit's, with no page read but the log's: never the file.</item>
///   <item>Every page an OPEN and a CLOSE read is read under the store mutex: also when the run unit's last writable connector
///   closes beside a reader, on the machine's region host and on the lock-file host.</item>
///   <item>A run unit that dies after a completed WRITE leaves it to every other one, and a damaged meta page takes nothing from anybody.</item>
///   <item>The quadratic case: two run units loading one file through <c>SHARING WITH ALL OTHER</c>, every statement
///   meeting the other's change, write a bounded page count per statement however large the file grows.</item>
/// </list>
/// </summary>
[Trait("Host", "ReFS")]
public sealed class StoreCoherenceTests
{
    /// <summary>Run <paramref name="open"/> with every store it makes over a <see cref="RefusingPageMedium"/>, and return the
    /// last one made (the run unit's medium on the file).</summary>
    private static RefusingPageMedium Observed(Action open, Func<uint, Exception?>? write = null, Func<uint, Exception?>? read = null,
        Func<Exception?>? sync = null)
    {
        RefusingPageMedium? medium = null;
        PageMediumObserver.Value = inner => medium = new RefusingPageMedium(inner, write, sync, read);
        try { open(); }
        finally { PageMediumObserver.Value = null; }
        return medium!;
    }

    public static TheoryData<FileOrg> Orgs() => new() { FileOrg.Relative, FileOrg.Indexed };

    /// <summary>The most pages a statement's entry reads: the header of the log's segment, and the log where this run unit stopped.</summary>
    private const int EntryPages = 4;

    /// <summary>2.2.1.17's row for the connectors' coherence. A has two connectors on the file (A1 I-O, A2 INPUT), B one
    /// (I-O), and Q an INPUT one, every one <c>SHARING WITH ALL OTHER</c>. A1's WRITE is visible to A2's next READ, which reads the log's end and
    /// nothing else — the run unit's one store holds the trees and the pages. B's REWRITE is a record of the log: A and Q apply it to the pages they have, which stay in memory, so their
    /// READ costs what a READ costs when nothing moved. However large the file, never the file.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void A_siblings_change_and_another_run_units_are_seen_at_the_next_statement_and_read_the_log_alone(FileOrg org)
    {
        string host = Tmp($"adopt-{org}");
        try
        {
            const int records = 9000;    // a tree several levels deep, a hundred pages and more
            SeedRecords(host, org, records);
            long filePages = new FileInfo(host).Length / PageHeader.PageSize;

            // The COLD cost of one READ by key: a fresh run unit's first statement after its OPEN.
            var cold = new FileRegistry();
            Register(cold, "C", host, org);
            var coldMedium = Observed(() => cold.OpenStatic("C", FileOpenMode.Input));
            int beforeCold = coldMedium.Reads;
            Assert.Equal("00", Read(cold, "C", org, 2, out _));
            int coldRead = coldMedium.Reads - beforeCold;
            cold.Close("C");
            Assert.True(filePages > 10 * coldRead, $"the file ({filePages} pages) dwarfs one READ's {coldRead}");

            var a = new FileRegistry();
            var b = new FileRegistry();
            Register(a, "A1", host, org);
            Register(a, "A2", host, org);
            Register(b, "B", host, org);
            var aMedium = Observed(() => a.OpenStatic("A1", FileOpenMode.IO));
            a.OpenStatic("A2", FileOpenMode.Input);
            b.OpenStatic("B", FileOpenMode.IO);
            var q = new FileRegistry();
            Register(q, "Q", host, org);
            var qMedium = Observed(() => q.OpenStatic("Q", FileOpenMode.Input));
            Assert.Equal("00", a.Status("A1"));
            Assert.Equal("00", a.Status("A2"));
            Assert.Equal("00", b.Status("B"));
            Assert.Equal("00", q.Status("Q"));
            Assert.Equal("00", Read(a, "A2", org, 2, out _));   // warms the path
            Assert.Equal("00", Read(q, "Q", org, 2, out _));

            // A sibling's change: visible at once, read through the one store.
            Assert.Equal("00", Rewrite(a, "A1", org, 2, "SIBL"));
            int before = aMedium.Reads;
            Assert.Equal("00", Read(a, "A2", org, 2, out string sibling));
            Assert.Equal(Rec(2, "SIBL"), sibling);
            Assert.InRange(aMedium.Reads - before, 1, EntryPages);

            // Another run unit's change: applied at the next coherent entry to the pages in memory.
            Assert.Equal("00", Rewrite(b, "B", org, 2, "OTHR"));
            before = aMedium.Reads;
            Assert.Equal("00", Read(a, "A2", org, 2, out string adopted));
            Assert.Equal(Rec(2, "OTHR"), adopted);
            Assert.InRange(aMedium.Reads - before, 1, EntryPages);
            int qBefore = qMedium.Reads;
            Assert.Equal("00", Read(q, "Q", org, 2, out string inQ));
            Assert.Equal(Rec(2, "OTHR"), inQ);
            Assert.InRange(qMedium.Reads - qBefore, 1, EntryPages);

            // Nothing moved since.
            before = aMedium.Reads;
            Assert.Equal("00", Read(a, "A2", org, 2, out _));
            Assert.InRange(aMedium.Reads - before, 1, EntryPages);

            b.Close("B");
            q.Close("Q");
            a.Close("A2");
            a.Close("A1");
            Assert.Equal("00", a.Status("A1"));
            Assert.Equal("00", b.Status("B"));
        }
        finally { TryDelete(host); }
    }

    /// <summary>The quadratic case: two run units loading ONE file through <c>SHARING WITH ALL OTHER</c>, their
    /// WRITEs interleaved so every statement meets the other's change. Each statement applies the other's record and writes its own, which is on one page of the log or on two, and now and
    /// then the header of the log's next segment, whatever the file's size: the last hundred statements cost
    /// what the hundred after the first thousand did. A statement that makes a checkpoint is told apart by its sync. Every record of both run units is in the file.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void Two_run_units_loading_one_file_write_a_bounded_page_count_per_statement(FileOrg org)
    {
        string host = Tmp($"load-{org}");
        try
        {
            var a = new FileRegistry();
            var b = new FileRegistry();
            Register(a, "A", host, org);
            Register(b, "B", host, org);
            DyingPageMedium? aMedium = null, bMedium = null;
            PageMediumObserver.Value = inner => aMedium = new DyingPageMedium(inner);
            try { a.OpenStatic("A", FileOpenMode.Output); }
            finally { PageMediumObserver.Value = null; }
            Assert.Equal("00", a.Status("A"));
            a.Close("A");
            PageMediumObserver.Value = inner => aMedium = new DyingPageMedium(inner);
            try { a.OpenStatic("A", FileOpenMode.IO); }
            finally { PageMediumObserver.Value = null; }
            PageMediumObserver.Value = inner => bMedium = new DyingPageMedium(inner);
            try { b.OpenStatic("B", FileOpenMode.IO); }
            finally { PageMediumObserver.Value = null; }
            Assert.Equal("00", a.Status("A"));
            Assert.Equal("00", b.Status("B"));

            var writes = new List<int>();
            for (int n = 1; n <= 2000; n++)
            {
                var (reg, name, medium) = n % 2 == 1 ? (a, "A", aMedium!) : (b, "B", bMedium!);
                int before = medium.Writes, synced = medium.Syncs;
                Assert.Equal("00", Write(reg, name, org, n, "LOAD"));
                if (medium.Syncs == synced) writes.Add(medium.Writes - before);
            }
            const int bound = 2 + 1;
            Assert.True(writes.Count > 1500, $"{writes.Count} statements made no checkpoint");
            Assert.True(writes.Max() <= bound, $"a WRITE wrote {writes.Max()} pages (bound {bound})");
            Assert.True(writes[^100..].Average() <= writes[1000..1100].Average() + 1, "the per-statement cost grew with the file");

            b.Close("B");
            a.Close("A");
            Assert.Equal("00", a.Status("A"));
            Assert.Equal("00", b.Status("B"));
            var check = new FileRegistry();
            Register(check, "R", host, org, sharing: null);
            check.OpenStatic("R", FileOpenMode.Input);
            foreach (int n in new[] { 1, 2, 999, 1000, 1999, 2000 })
            {
                Assert.Equal("00", Read(check, "R", org, n, out string image));
                Assert.Equal(Rec(n, "LOAD"), image);
            }
            check.Close("R");
        }
        finally
        {
            PageMediumObserver.Value = null;
            TryDelete(host);
        }
    }

    public static TheoryData<FileOrg, RegionHostKind> OrgsAndHosts()
    {
        var data = new TheoryData<FileOrg, RegionHostKind>();
        foreach (var org in FileHarness.KeyedOrgs)
            foreach (var host in Enum.GetValues<RegionHostKind>())
                data.Add(org, host);
        return data;
    }

    /// <summary>Every page is read under the store mutex (2.2.1.7): those of a coherent OPEN, and those of the CLOSE of A's last writable connector (A1), whose
    /// INPUT sibling (A2) stays, as another run unit asking the host sees it. A2 then reads the file as A1 left it.</summary>
    [Theory]
    [MemberData(nameof(OrgsAndHosts))]
    public void Every_page_an_open_and_a_writers_close_read_is_read_under_the_store_mutex(FileOrg org, RegionHostKind regionHost)
    {
        using var forced = RegionHostSeam.Use(regionHost);
        string host = Tmp($"detach-{org}");
        try
        {
            SeedRecords(host, org, 2);
            var a = new FileRegistry();
            Register(a, "A1", host, org);
            Register(a, "A2", host, org);
            bool watching = false;
            var unheld = new List<uint>();
            int watched = 0;
            Exception? Probe(uint page)
            {
                if (!watching) return null;
                watched++;
                if (!MutexHeld(host, writable: true)) unheld.Add(page);
                return null;
            }
            watching = true;
            Observed(() => a.OpenStatic("A1", FileOpenMode.IO), read: Probe);
            a.OpenStatic("A2", FileOpenMode.Input);
            watching = false;
            Assert.Equal("00", a.Status("A1"));
            Assert.Equal("00", Write(a, "A1", org, 3, "CCCC"));

            watching = true;
            a.Close("A1");
            watching = false;
            Assert.Equal("00", a.Status("A1"));
            Assert.True(watched > 0, "the CLOSE reads pages");
            Assert.True(unheld.Count == 0, "pages read outside the store mutex: " + string.Join(", ", unheld));

            Assert.Equal("00", Read(a, "A2", org, 3, out string image));
            Assert.Equal(Rec(3, "CCCC"), image);
            a.Close("A2");
        }
        finally { TryDelete(host); }
    }

    /// <summary>Flip one byte of the newest meta page of <paramref name="host"/>, or of both, so its checksum fails.</summary>
    private static void DamageMeta(string host, bool both)
    {
        using var fs = new FileStream(host, FileMode.Open, FileAccess.ReadWrite, FileShare.ReadWrite);
        var pages = new byte[MetaSlots.PagesRead * PageHeader.PageSize];
        fs.ReadExactly(pages);
        uint newest = MetaSlots.Of(pages, fs.Length).NewestSlot;
        for (uint slot = 0; slot < MetaPage.MetaPages; slot++)
        {
            if (!both && slot != newest) continue;
            fs.Position = slot * (long)PageHeader.PageSize + PageHeader.Bytes + 40;
            int b = fs.ReadByte();
            fs.Position--;
            fs.WriteByte((byte)(b ^ 0xFF));
        }
    }

    /// <summary>A run unit that completed a WRITE and died before its CLOSE, and the newest meta page is then damaged: the older one leads through the log to every record, the
    /// dead run unit's too, for every mode of OPEN. With both damaged nothing says what of the file is whole: §2023:9.1.13.6 GR1's '30', and the file is left alone. OPEN OUTPUT
    /// creates the file anew.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void A_file_with_one_damaged_meta_page_has_every_answered_record_and_with_two_is_30(FileOrg org)
    {
        foreach (bool both in new[] { false, true })
            foreach (var mode in new[] { FileOpenMode.Input, FileOpenMode.IO, FileOpenMode.Output })
            {
                string host = Tmp($"damaged-{org}-{both}-{mode}");
                try
                {
                    SeedRecords(host, org, 2);
                    DieOverTheFile(host, org, writes: true);
                    DamageMeta(host, both);
                    byte[] left = File.ReadAllBytes(host);
                    var r = new FileRegistry();
                    Register(r, "R", host, org);
                    r.OpenStatic("R", mode);
                    bool opens = !both || mode is FileOpenMode.Output;
                    Assert.Equal(opens ? "00" : "30", r.Status("R"));
                    if (!opens)
                    {
                        Assert.Equal(left, File.ReadAllBytes(host));
                        continue;
                    }
                    if (mode is not FileOpenMode.Output)
                    {
                        Assert.Equal("00", Read(r, "R", org, 3, out string image));
                        Assert.Equal(Rec(3, "CCCC"), image);
                    }
                    r.Close("R");
                    Assert.Equal("00", r.Status("R"));
                }
                finally { TryDelete(host); }
            }
    }

    /// <summary>An <c>INPUT SHARING WITH ALL OTHER</c> reader R of a file whose last writer D died, its newest meta page damaged since: R reads what the file has, statement after
    /// statement. Then E opens I-O in another run unit and WRITEs record 4: R's next statement finds it, and still does after E's CLOSE has written a new meta.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void An_input_reader_of_a_crashed_file_follows_the_next_writer(FileOrg org)
    {
        string host = Tmp($"crashed-{org}");
        try
        {
            SeedRecords(host, org, 2);
            DieOverTheFile(host, org, writes: false);
            DamageMeta(host, both: false);

            var r = new FileRegistry();
            Register(r, "R", host, org);
            r.OpenStatic("R", FileOpenMode.Input);
            Assert.Equal("00", r.Status("R"));
            for (int pass = 0; pass < 2; pass++)
            {
                Assert.Equal("00", Read(r, "R", org, 1, out string one));
                Assert.Equal(Rec(1, "AAAA"), one);
                Assert.Equal("23", Read(r, "R", org, 3, out _));   // no one wrote it
            }

            var e = new FileRegistry();
            Register(e, "E", host, org);
            e.OpenStatic("E", FileOpenMode.IO);
            Assert.Equal("00", e.Status("E"));
            Assert.Equal("00", Write(e, "E", org, 4, "DDDD"));
            for (int pass = 0; pass < 2; pass++)
            {
                Assert.Equal("00", Read(r, "R", org, 4, out string four));
                Assert.Equal(Rec(4, "DDDD"), four);
                Assert.Equal("23", Read(r, "R", org, 3, out _));
                Assert.Equal("00", Read(r, "R", org, 2, out string two));
                Assert.Equal(Rec(2, "AAAA"), two);
                if (pass > 0) continue;
                e.Close("E");
                Assert.Equal("00", e.Status("E"));
            }
            r.Close("R");
            Assert.Equal("00", r.Status("R"));
        }
        finally { TryDelete(host); }
    }

    /// <summary>Another run unit, D, over <paramref name="host"/>: it opens I-O, completes a WRITE of record 3 when it
    /// <paramref name="writes"/>, and dies before its CLOSE.</summary>
    private static void DieOverTheFile(string host, FileOrg org, bool writes)
    {
        var d = new FileRegistry();
        Register(d, "D", host, org);
        DyingPageMedium? dying = null;
        PageMediumObserver.Value = inner => dying = new DyingPageMedium(inner);
        try { d.OpenStatic("D", FileOpenMode.IO); }
        finally { PageMediumObserver.Value = null; }
        Assert.Equal("00", d.Status("D"));
        if (writes) Assert.Equal("00", Write(d, "D", org, 3, "CCCC"));
        dying!.DieAfter = dying.Writes;   // the process dies here: nothing it hands over afterwards lands
        d.Close("D");                     // gives the dead run unit's handle back (the operating environment would)
    }

    /// <summary>A live store needs no meta page. Run unit A has A1 I-O and A2
    /// INPUT open on the file, both <c>SHARING WITH ALL OTHER</c>; D completes a WRITE and
    /// dies, and both meta pages are damaged. A2 and A1 read D's record from the log and A2 writes nothing; A1's CLOSE makes a checkpoint, and the file is whole again: its number is
    /// above every one there was, so the pages it writes are nobody's old ones.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void A_live_store_goes_on_over_damaged_meta_pages_and_its_close_makes_them_whole(FileOrg org)
    {
        string host = Tmp($"torn-sibling-{org}");
        try
        {
            SeedRecords(host, org, 2);
            var a = new FileRegistry();
            Register(a, "A1", host, org);
            Register(a, "A2", host, org);
            var aMedium = Observed(() => a.OpenStatic("A1", FileOpenMode.IO));
            a.OpenStatic("A2", FileOpenMode.Input);
            Assert.Equal("00", a.Status("A1"));
            Assert.Equal("00", a.Status("A2"));
            DieOverTheFile(host, org, writes: true);
            ulong generation = a.PagedStoreOf("A1")!.Meta.Generation;
            DamageMeta(host, both: true);

            int before = aMedium.Writes;
            Assert.Equal("00", Read(a, "A2", org, 3, out string three));
            Assert.Equal(Rec(3, "CCCC"), three);
            Assert.Equal(before, aMedium.Writes);                     // a reader's entry writes nothing
            Assert.Equal("00", Write(a, "A1", org, 4, "DDDD"));
            a.Close("A2");
            a.Close("A1");
            Assert.Equal("00", a.Status("A2"));
            Assert.Equal("00", a.Status("A1"));
            var r = new FileRegistry();
            Register(r, "R", host, org);
            r.OpenStatic("R", FileOpenMode.Input);
            Assert.Equal("00", r.Status("R"));
            Assert.True(r.PagedStoreOf("R")!.Meta.Generation > generation);
            foreach (var (n, tail) in new[] { (1, "AAAA"), (2, "AAAA"), (3, "CCCC"), (4, "DDDD") })
            {
                Assert.Equal("00", Read(r, "R", org, n, out string image));
                Assert.Equal(Rec(n, tail), image);
            }
            r.Close("R");
        }
        finally { TryDelete(host); }
    }

    /// <summary>A log the medium REFUSES to read is '30' to a reader's entry too (2.2.1.16's refused READ row: <i>"a
    /// refused read is no verdict on the page"</i>; §2023:9.1.13.6 GR1), through the
    /// fault-injecting medium of 2.2.1.12. A2, the INPUT connector beside the writable sibling A1, READs while the host
    /// refuses the log: '30', and the permanent error remains in effect for A2's next READ after the medium recovers
    /// (§2023:9.1.13.1). A1's file connector met none: its READ and WRITE answer '00', and the next run unit reads the
    /// record A1 wrote.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void An_input_readers_entry_beside_its_writable_sibling_answers_30_to_a_refused_read_of_the_log(FileOrg org)
    {
        string host = Tmp($"refused-entry-{org}");
        try
        {
            SeedRecords(host, org, 2);
            var a = new FileRegistry();
            Register(a, "A1", host, org);
            Register(a, "A2", host, org);
            bool refusing = false;
            int refused = 0;
            Observed(() => a.OpenStatic("A1", FileOpenMode.IO), read: page =>
            {
                if (!refusing || page < MetaPage.MetaPages) return null;
                refused++;
                return new IOException("refused by the host (test)");
            });
            a.OpenStatic("A2", FileOpenMode.Input);
            Assert.Equal("00", a.Status("A2"));

            refusing = true;
            Assert.Equal("30", Read(a, "A2", org, 1, out _));
            refusing = false;
            Assert.True(refused > 0, "the reader's entry read the log, and the host refused it");
            Assert.Equal("30", Read(a, "A2", org, 2, out _));        // §2023:9.1.13.1: in effect, nothing touched

            Assert.Equal("00", Read(a, "A1", org, 1, out string one));
            Assert.Equal(Rec(1, "AAAA"), one);
            Assert.Equal("00", Write(a, "A1", org, 3, "CCCC"));
            a.Close("A2");
            a.Close("A1");
            Assert.Equal("00", a.Status("A1"));

            var r = new FileRegistry();
            Register(r, "R", host, org, sharing: null);
            r.OpenStatic("R", FileOpenMode.Input);
            Assert.Equal("00", Read(r, "R", org, 3, out string three));
            Assert.Equal(Rec(3, "CCCC"), three);
            r.Close("R");
        }
        finally { TryDelete(host); }
    }

    /// <summary>The reader's re-adoption at the writer's CLOSE, REFUSED (2.2.1.16's re-adoption
    /// row). A1 (I-O) closes while its INPUT sibling A2 stays, and the host refuses the reads of the re-adoption (2.2.1.7:
    /// pages 0 to 2): the CLOSE answers '30' (§2023:9.1.13.6 GR1) and A1 is closed; A2 keeps reading the trees the store
    /// holds. The store's writable state has no fence behind it: D then dies over the file, no statement completed, and tears page 2,
    /// and A3's <c>OPEN I-O</c> in the same run unit must FENCE (2.2.1.6 R6: the torn page 2 is FOREIGN, the committed
    /// meta C is adopted) rather than take the store as a live writable one: its WRITE answers '00' and A2 reads A3's record after it.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void A_refused_re_adoption_at_the_writers_close_is_30_and_the_next_writable_open_fences(FileOrg org)
    {
        string host = Tmp($"refused-readopt-{org}");
        try
        {
            SeedRecords(host, org, 2);
            var a = new FileRegistry();
            Register(a, "A1", host, org);
            Register(a, "A2", host, org);
            Register(a, "A3", host, org);
            bool refusing = false;
            int refused = 0;
            var aMedium = Observed(() => a.OpenStatic("A1", FileOpenMode.IO), read: _ =>
            {
                if (!refusing) return null;
                refused++;
                return new IOException("refused by the host (test)");
            });
            a.OpenStatic("A2", FileOpenMode.Input);
            Assert.Equal("00", a.Status("A1"));
            Assert.Equal("00", a.Status("A2"));

            int writes = aMedium.Writes;
            refusing = true;
            a.Close("A1");                   // no statement since its OPEN's fence: the CLOSE only syncs, then re-adopts
            refusing = false;
            Assert.Equal("30", a.Status("A1"));
            Assert.True(refused > 0, "the re-adoption read pages, and the host refused them");
            Assert.Equal(writes, aMedium.Writes);   // no promotion ran: the '30' is the re-adoption's
            Assert.Equal("00", Read(a, "A2", org, 1, out string one));
            Assert.Equal(Rec(1, "AAAA"), one);

            DieOverTheFile(host, org, writes: false);
            Assert.Equal("00", Read(a, "A2", org, 2, out string two));   // a reader keeps its tree over the torn page 2
            Assert.Equal(Rec(2, "AAAA"), two);

            a.OpenStatic("A3", FileOpenMode.IO);
            Assert.Equal("00", a.Status("A3"));
            Assert.True(aMedium.Writes > writes, "A3's OPEN fenced the file");
            Assert.Equal("00", Write(a, "A3", org, 4, "DDDD"));
            Assert.Equal("23", Read(a, "A3", org, 3, out _));   // no one wrote it
            Assert.Equal("00", Read(a, "A2", org, 4, out string four));
            Assert.Equal(Rec(4, "DDDD"), four);

            a.Close("A3");
            a.Close("A2");
            Assert.Equal("00", a.Status("A3"));
            Assert.Equal("00", a.Status("A2"));
        }
        finally { TryDelete(host); }
    }
}
