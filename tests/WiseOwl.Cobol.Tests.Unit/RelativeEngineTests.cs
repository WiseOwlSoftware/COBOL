// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Tests.Unit.Store;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE RELATIVE ORGANIZATION ON THE KEYED STORE ENGINE, THROUGH ITS CONNECTOR (docs/rearchitecture/DESIGN-runtime-library.md
/// section 2.2.1). The page layer's and the tree's own cases run over an in-memory medium; these
/// run the SAME rows through <see cref="RelativeConnector"/> and <see cref="FileRegistry"/> over a real file, with the
/// fault injected under the connector's own handle (<see cref="PageMediumObserver"/>):
/// <list type="bullet">
///   <item>2.2.1.16, "A changing statement (coherent)" and "(NO OTHER)", and "A promotion (CLOSE)": a process death after
///   EVERY write of a WRITE, a REWRITE, a DELETE and a CLOSE. The bar: the next OPEN reads the file as the last COMPLETED
///   statement left it, never torn — the statement whose page 2 landed is in it, the one whose did not is not.</item>
///   <item>2.2.1.16, "Every statement REFUSED part-way": a host refusal at every write of each statement — the statement's
///   '30' (§2023:9.1.13.6 GR1), §2023:9.1.13.1's permanent error replayed by the same connector, the CLOSE ending it
///   (DOC-A.1-105), the next OPEN reading the previous statement's file, and another run unit's next statement
///   succeeding.</item>
///   <item>2.2.1.17: two run units' statements in every sharing mode but NO OTHER (the coherence condition,
///   <see cref="HostFile.AdmitsAnotherRunUnit"/>), a death or refusal of one ∥ the other's next statement, a
///   statement ∥ a writable or an INPUT OPEN, and a sequential reader whose tree another run unit splits.</item>
/// </list>
/// Every expected value is the design's bar or a general rule's, never what the engine happens to do.
/// </summary>
[Trait("Host", "ReFS")]
public sealed class RelativeEngineTests
{
    /// <summary>The two records every case starts from: 0001AAAA and 0002BBBB.</summary>
    private static readonly string[] Seeded = ["AAAA", "BBBB"];

    /// <summary>Every record of the file, read by the next run unit's OPEN INPUT and READ NEXT loop.</summary>
    private static List<string> Records(string host)
    {
        var reader = new FileRegistry();
        FileHarness.Register(reader, "R", host, FileOrg.Relative, sharing: null);
        reader.OpenStatic("R", FileOpenMode.Input);
        Assert.Equal("00", reader.Status("R"));
        var all = new List<string>();
        string status;
        while ((status = FileHarness.ReadNext(reader, "R", out string image)) == "00") all.Add(image);
        Assert.Equal("10", status);   // §2023:14.9.30.4 GR24's at end, never '30': the file is not torn
        reader.Close("R");
        return all;
    }

    public enum Change { Write, Rewrite, Delete }

    private static string Run(FileRegistry reg, Change change) => change switch
    {
        Change.Write => FileHarness.Write(reg, "A", FileOrg.Relative, 3, "CCCC"),
        Change.Rewrite => FileHarness.Rewrite(reg, "A", FileOrg.Relative, 2, "ZZZZ"),
        _ => FileHarness.Delete(reg, "A", FileOrg.Relative, 1),
    };

    private static readonly string[] Before = ["0001AAAA", "0002BBBB"];

    private static string[] After(Change change) => change switch
    {
        Change.Write => ["0001AAAA", "0002BBBB", "0003CCCC"],
        Change.Rewrite => ["0001AAAA", "0002ZZZZ"],
        _ => ["0002BBBB"],
    };

    public static TheoryData<Change, FileSharing> Statements()
    {
        var data = new TheoryData<Change, FileSharing>();
        foreach (var change in Enum.GetValues<Change>())
            foreach (var sharing in new[] { FileSharing.AllOther, FileSharing.ReadOnly, FileSharing.NoOther })
                data.Add(change, sharing);
        return data;
    }

    /// <summary>The writes one statement hands over, measured on a run that does not die.</summary>
    private static int WritesOf(Change change, FileSharing sharing, out int closeWrites)
    {
        string host = FileHarness.Tmp("measure");
        try
        {
            FileHarness.Seed(host, FileOrg.Relative, Seeded);
            DyingPageMedium? medium = null;
            PageMediumObserver.Value = inner => medium = new DyingPageMedium(inner);
            var a = new FileRegistry();
            try
            {
                FileHarness.Register(a, "A", host, FileOrg.Relative, sharing);
                a.OpenStatic("A", FileOpenMode.IO);
            }
            finally { PageMediumObserver.Value = null; }
            int before = medium!.Writes;
            Assert.Equal("00", Run(a, change));
            int statement = medium.Writes - before;
            a.Close("A");
            closeWrites = medium.Writes - before - statement;
            return statement;
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>2.2.1.16's crash points of a changing statement and of the CLOSE's checkpoint, through the connector: a death
    /// after each write <c>i</c> of the statement leaves the previous statement's file until the statement's LAST write —
    /// its record of the log — lands, and the statement's file from then on; a death at any write of the CLOSE that follows keeps the
    /// statement (the log has it). For a coherent connector a second run unit B, open beside the dying A,
    /// then runs its own WRITE: it succeeds ('00'), A's unfinished change
    /// stays invisible, and B's record is in the file beside A's completed ones (2.2.1.17, "A's statement dies mid-way").</summary>
    [Theory]
    [MemberData(nameof(Statements))]
    public void A_death_after_every_write_leaves_the_last_completed_statement(Change change, FileSharing sharing)
    {
        using var forced = RegionHostSeam.Use(RegionHostKind.OfThisProcess);
        int writes = WritesOf(change, sharing, out int closeWrites);
        Assert.InRange(writes, 1, 3);                        // its record, and the way into the log's next segment
        for (int i = 0; i <= writes + closeWrites; i++)
        {
            string host = FileHarness.Tmp($"die-{change}-{sharing}-{i}");
            try
            {
                FileHarness.Seed(host, FileOrg.Relative, Seeded);
                DyingPageMedium? medium = null;
                PageMediumObserver.Value = inner => medium = new DyingPageMedium(inner);
                var a = new FileRegistry();
                try
                {
                    FileHarness.Register(a, "A", host, FileOrg.Relative, sharing);
                    a.OpenStatic("A", FileOpenMode.IO);
                    Assert.Equal("00", a.Status("A"));
                }
                finally { PageMediumObserver.Value = null; }
                FileRegistry? b = null;
                if (sharing != FileSharing.NoOther)
                {
                    b = new FileRegistry();
                    FileHarness.Register(b, "B", host, FileOrg.Relative, FileSharing.AllOther);
                    b.OpenStatic("B", sharing == FileSharing.ReadOnly ? FileOpenMode.Input : FileOpenMode.IO);
                    Assert.Equal("00", b.Status("B"));
                }
                medium!.DieAfter = medium.Writes + i;
                Run(a, change);   // what the dying run unit is told is not asked: it is dead from write i on
                a.Close("A");     // its handle and its locks go with it; none of its writes after the death land
                bool completed = i >= writes;
                var expected = (completed ? After(change) : Before).ToList();
                if (b is not null)
                {
                    if (sharing == FileSharing.AllOther)
                    {
                        Assert.Equal("00", FileHarness.Write(b, "B", FileOrg.Relative, 5, "EEEE"));
                        expected.Add("0005EEEE");
                    }
                    else
                    {
                        // The INPUT reader beside a READ ONLY writer follows the log and reads the completed file.
                        Assert.Equal(completed && change == Change.Delete ? "23" : "00", FileHarness.Read(b, "B", FileOrg.Relative, 1, out _));
                    }
                    b.Close("B");
                    Assert.Equal("00", b.Status("B"));
                }
                Assert.Equal(expected, Records(host));
            }
            finally
            {
                PageMediumObserver.Value = null;
                FileHarness.TryDelete(host);
            }
        }
    }

    /// <summary>2.2.1.16's refused statements: a host refusal of write <c>i</c> of a changing statement answers THAT
    /// statement '30' (§2023:9.1.13.6 GR1: <i>"A permanent error exists and no further information is available"</i>), the same
    /// connector's next statement replays it and touches nothing (§2023:9.1.13.1: <i>"The permanent error condition remains in
    /// effect for all subsequent input-output operations on the file"</i>), its CLOSE ends it ('00', DOC-A.1-105), and the
    /// next OPEN reads the previous statement's file. Another run unit's next statement succeeds (2.2.1.17, "A's
    /// statement is refused mid-way").</summary>
    [Theory]
    [MemberData(nameof(Statements))]
    public void A_refusal_at_every_write_is_the_statements_30_and_leaves_the_previous_statement(Change change, FileSharing sharing)
    {
        using var forced = RegionHostSeam.Use(RegionHostKind.OfThisProcess);
        int writes = WritesOf(change, sharing, out _);
        for (int i = 0; i < writes; i++)
        {
            string host = FileHarness.Tmp($"refuse-{change}-{sharing}-{i}");
            int refuseAt = int.MaxValue, seen = 0;
            try
            {
                FileHarness.Seed(host, FileOrg.Relative, Seeded);
                PageMediumObserver.Value = inner => new RefusingPageMedium(inner,
                    write: _ => seen++ == refuseAt ? new IOException("refused by the host") : null);
                var a = new FileRegistry();
                try
                {
                    FileHarness.Register(a, "A", host, FileOrg.Relative, sharing);
                    a.OpenStatic("A", FileOpenMode.IO);
                    Assert.Equal("00", a.Status("A"));
                }
                finally { PageMediumObserver.Value = null; }
                refuseAt = seen + i;
                Assert.Equal("30", Run(a, change));
                Assert.Equal("30", FileHarness.Write(a, "A", FileOrg.Relative, 7, "GGGG"));                   // replayed, nothing touched
                Assert.Equal("30", FileHarness.Read(a, "A", FileOrg.Relative, 2, out string image));
                Assert.Equal("", image.Trim());
                if (sharing == FileSharing.AllOther)
                {
                    var b = new FileRegistry();
                    FileHarness.Register(b, "B", host, FileOrg.Relative, FileSharing.AllOther);
                    b.OpenStatic("B", FileOpenMode.IO);
                    Assert.Equal("00", FileHarness.Write(b, "B", FileOrg.Relative, 5, "EEEE"));
                    b.Close("B");
                    Assert.Equal("00", b.Status("B"));
                }
                a.Close("A");
                Assert.Equal("00", a.Status("A"));
                var expected = Before.ToList();
                if (sharing == FileSharing.AllOther) expected.Add("0005EEEE");
                Assert.Equal(expected, Records(host));
            }
            finally
            {
                PageMediumObserver.Value = null;
                FileHarness.TryDelete(host);
            }
        }
    }

    /// <summary>2.2.1.17, "A's statement ∥ B's statement", in the modes that admit another run unit: each run unit's record
    /// statement starts from the file as the other's last statement left it — B reads A's WRITE, A reads B's REWRITE,
    /// A's READ NEXT skips B's DELETE, and the invalid key conditions are the file's: '22' for a record the other wrote,
    /// '23' for one the other deleted. A writable OPEN and an INPUT OPEN beside a writer (2.2.1.17, "A's statement ∥ B's
    /// writable OPEN / INPUT OPEN") read the writer's completed statements, and the writer, after the other's fence, reads
    /// the other's.</summary>
    [Fact]
    public void Two_run_units_see_each_others_statements_at_every_statement()
    {
        using var forced = RegionHostSeam.Use(RegionHostKind.OfThisProcess);
        string host = FileHarness.Tmp("pair");
        try
        {
            FileHarness.Seed(host, FileOrg.Relative, Seeded);
            var a = new FileRegistry();
            FileHarness.Register(a, "A", host, FileOrg.Relative, FileSharing.AllOther);
            a.OpenStatic("A", FileOpenMode.IO);
            Assert.Equal("00", FileHarness.Write(a, "A", FileOrg.Relative, 3, "CCCC"));
            var b = new FileRegistry();                       // a writable OPEN after A's statement: adopts and fences it
            FileHarness.Register(b, "B", host, FileOrg.Relative, FileSharing.AllOther);
            b.OpenStatic("B", FileOpenMode.IO);
            Assert.Equal("00", FileHarness.Read(b, "B", FileOrg.Relative, 3, out string image));
            Assert.Equal("0003CCCC", image);
            Assert.Equal("22", FileHarness.Write(b, "B", FileOrg.Relative, 3, "XXXX"));      // §2023:14.9.51.4 GR33a: the record A wrote exists
            Assert.Equal("00", FileHarness.Rewrite(b, "B", FileOrg.Relative, 3, "DDDD"));
            Assert.Equal("00", FileHarness.Delete(b, "B", FileOrg.Relative, 1));
            Assert.Equal("00", FileHarness.Read(a, "A", FileOrg.Relative, 3, out image)); // A's entry adopts B's page 2 after B's fence
            Assert.Equal("0003DDDD", image);
            Assert.Equal("23", FileHarness.Read(a, "A", FileOrg.Relative, 1, out _));      // §2023:9.1.13.5 3) a): B deleted it
            Assert.Equal("23", FileHarness.Delete(a, "A", FileOrg.Relative, 1));
            var c = new FileRegistry();                       // an INPUT OPEN beside two writers
            FileHarness.Register(c, "C", host, FileOrg.Relative, FileSharing.AllOther, access: FileAccessMode.Sequential);
            c.OpenStatic("C", FileOpenMode.Input);
            var seen = new List<string>();
            while (FileHarness.ReadNext(c, "C", out string next) == "00")
            {
                seen.Add(next);
                if (seen.Count == 1) Assert.Equal("00", FileHarness.Write(a, "A", FileOrg.Relative, 9, "IIII"));   // released past C's position
            }
            Assert.Equal(["0002BBBB", "0003DDDD", "0009IIII"], seen);
            c.Close("C");
            a.Close("A");
            b.Close("B");
            Assert.Equal(["0002BBBB", "0003DDDD", "0009IIII"], Records(host));
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>⛔ THE REGRESSION PINNED HERE (2.2.1.7; 2.2.1.14): a <c>SHARING WITH READ ONLY</c> writer beside the
    /// <c>INPUT SHARING WITH ALL OTHER</c> reader Table 19 admits (§2023:9.1.15 GR2): <i>"restricts concurrent access to a physical
    /// file through file connectors other than this one, to input mode"</i>). The engine writes at every statement, so the
    /// writer runs under the store mutex (<see cref="HostFile.AdmitsAnotherRunUnit"/>) and every READ NEXT of the
    /// reader, running concurrently on another thread, answers '00' or '10' — never '30', the half-written path. Counted,
    /// not timed: the writer releases a fixed number of records and the reader reads until it has seen them all.</summary>
    [Fact]
    public async Task A_read_only_writer_and_an_input_reader_in_another_run_unit_never_meet_a_half_written_path()
    {
        using var forced = RegionHostSeam.Use(RegionHostKind.OfThisProcess);
        const int Records = 600;   // past one leaf and one internal level of 26-byte entries: splits and reused pages
        string host = FileHarness.Tmp("r2-6");
        try
        {
            FileHarness.Seed(host, FileOrg.Relative, Seeded);
            var writer = new FileRegistry();
            FileHarness.Register(writer, "W", host, FileOrg.Relative, FileSharing.ReadOnly);
            writer.OpenStatic("W", FileOpenMode.IO);
            Assert.Equal("00", writer.Status("W"));
            var reader = new FileRegistry();
            FileHarness.Register(reader, "R", host, FileOrg.Relative, FileSharing.AllOther, access: FileAccessMode.Dynamic);
            reader.OpenStatic("R", FileOpenMode.Input);
            Assert.Equal("00", reader.Status("R"));
            var writes = Task.Run(() =>
            {
                for (int n = 3; n < 3 + Records; n++)
                    Assert.Equal("00", FileHarness.Write(writer, "W", FileOrg.Relative, n, "WWWW"));
            });
            var statuses = new HashSet<string>();
            int highest = 0;
            while (highest < 2 + Records)
            {
                // The next record past the last one seen: none yet is the invalid key ('23', §2023:14.9.41.4 GR9c), and the
                // reader asks again — the writer is still releasing.
                string started = reader.StartRelative("R", ">", highest);
                Assert.True(started is "00" or "23", $"START answered '{started}' beside the READ ONLY writer");
                if (writes.IsFaulted) break;
                if (started == "23") continue;
                string status = FileHarness.ReadNext(reader, "R", out string image);
                statuses.Add(status);
                Assert.True(status is "00" or "10", $"READ NEXT answered '{status}' beside the READ ONLY writer");
                if (status == "00") highest = int.Parse(image[..4], System.Globalization.CultureInfo.InvariantCulture);
                if (writes.IsFaulted) break;
            }
            await writes;
            reader.Close("R");
            writer.Close("W");
            Assert.Contains("00", statuses);
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>The row of 2.2.1.12's tree cases: a READ NEXT that steps across leaves ANOTHER run unit's inserts split
    /// between its reads selects, every time, §2023:14.9.30.4 GR21c's <i>"first existing record in the physical file whose
    /// relative key number is greater than the file position indicator"</i> — in the tree as it is NOW — so the reader sees
    /// every record, its own sequence and the other run unit's, in ascending order; at the edge, AT END ('10').</summary>
    [Fact]
    public void A_sequential_reader_continues_through_a_tree_another_run_unit_splits()
    {
        using var forced = RegionHostSeam.Use(RegionHostKind.OfThisProcess);
        string host = FileHarness.Tmp("split");
        try
        {
            var seed = new FileRegistry();
            FileHarness.Register(seed, "S", host, FileOrg.Relative, sharing: null);
            seed.OpenStatic("S", FileOpenMode.Output);
            for (int n = 1; n < 800; n += 2) Assert.Equal("00", FileHarness.Write(seed, "S", FileOrg.Relative, n, "ODD "));
            seed.Close("S");
            var reader = new FileRegistry();
            FileHarness.Register(reader, "R", host, FileOrg.Relative, FileSharing.AllOther, access: FileAccessMode.Sequential);
            reader.OpenStatic("R", FileOpenMode.Input);
            var writer = new FileRegistry();
            FileHarness.Register(writer, "W", host, FileOrg.Relative, FileSharing.AllOther);
            writer.OpenStatic("W", FileOpenMode.IO);
            var seen = new List<int>();
            string status;
            while ((status = FileHarness.ReadNext(reader, "R", out string image)) == "00")
            {
                int n = int.Parse(image[..4], System.Globalization.CultureInfo.InvariantCulture);
                seen.Add(n);
                if (n % 2 == 1) Assert.Equal("00", FileHarness.Write(writer, "W", FileOrg.Relative, n + 1, "EVEN"));   // just past the reader's position
            }
            Assert.Equal("10", status);
            Assert.Equal(Enumerable.Range(1, 800), seen);
            Assert.Equal("46", FileHarness.ReadNext(reader, "R", out _));   // §2023:9.1.13.7 6) b): "The preceding READ statement ... was unsuccessful"
            reader.Close("R");
            writer.Close("W");
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>A relative file round-trips through CLOSE and OPEN with gaps (a record in the billions takes one extent),
    /// RECORD VARYING frames at their exact lengths (§2023:13.18.43.4 GR13/GR15), an extent table (D-FRA (v)), and
    /// a CODE-SET (§2023:13.18.13.4 GR6: the payload in the file's character set on the medium, the native one in the record
    /// area; the framing never converted, 2.2.1.5).</summary>
    [Fact]
    public void A_relative_store_round_trips_gaps_varying_frames_extent_tables_and_a_code_set()
    {
        string host = FileHarness.Tmp("roundtrip");
        try
        {
            Encoding.RegisterProvider(CodePagesEncodingProvider.Instance);
            var ebcdic = new CodeSetConversion(Encoding.GetEncoding(37).GetChars([.. Enumerable.Range(0, 256).Select(b => (byte)b)]));
            var extents = new WiseOwl.Cobol.Runtime.Values.RecordExtents([0, 3], [3, 2]);
            var w = new RelativeConnector(host, 10, FileAccessMode.Random, 10, varyMin: 1, varyMax: 10) { CodeSet = ebcdic };
            Assert.Equal("00", w.Open(FileOpenMode.Output));
            (long Key, string Image, WiseOwl.Cobol.Runtime.Values.RecordExtents? Extents)[] records =
                [(2, "AB", null), (9, "ABCDEFGHIJ", null), (2_000_000_000, "KLMNOPQR", extents)];
            foreach (var (key, image, ext) in records)
            {
                w.SetPendingKey(key);
                Assert.Equal("00", w.Write(image, image.Length, ext));
            }
            Assert.Equal("00", w.Close());
            byte[] file = File.ReadAllBytes(host);
            Assert.True(file.Length <= (2 * 16 + 18) * PageHeader.PageSize, $"{file.Length} bytes for three records in two extents");
            Assert.True(Contains(file, [0xC1, 0xC2, 0xC3, 0xC4]), "the payload is in the CODE-SET (CCSID 37 'ABCD')");
            Assert.False(Contains(file, "ABCDEFGHIJ"u8.ToArray()), "no native image of the record reaches the medium");

            var r = new RelativeConnector(host, 10, FileAccessMode.Random, 10, varyMin: 1, varyMax: 10) { CodeSet = ebcdic };
            Assert.Equal("00", r.Open(FileOpenMode.Input));
            foreach (var (key, image, ext) in records)
            {
                r.SetPendingKey(key);
                Assert.Equal("00", r.ReadRandom(out string got));
                Assert.Equal(image, got[..image.Length]);
                Assert.Equal(image.Length, r.Area.LastReadLength);
                Assert.Equal(ext?.Lengths, r.Area.Current.Extents?.Lengths);
            }
            r.SetPendingKey(5);
            Assert.Equal("23", r.ReadRandom(out _));                // a gap: §2023:9.1.13.5 3) a)
            Assert.Equal("00", r.Close());
        }
        finally { FileHarness.TryDelete(host); }
    }

    private static bool Contains(byte[] haystack, byte[] needle) =>
        haystack.AsSpan().IndexOf(needle) >= 0;

    /// <summary>⛔ ISO §2023:13.18.43.4 GR2 — <i>"The size of records on physical storage media may be different due to control
    /// information required by the operating environment"</i> — and the calculation docs/CONFORMANCE.md DOC-A.1-146 (d) states
    /// for it (Annex A.1 item 146, required + documented): a relative file is a whole number of 4,096-byte pages; an 80-byte record is in a slot of 28 + (4 + 80) = 112 bytes, a
    /// multiple of 8; the slots of 585 neighbouring record numbers are one extent of 65,536 bytes, which is there when one of them is.</summary>
    [Fact]
    public void A_relative_records_size_on_the_medium_is_the_documented_slot_in_a_file_of_whole_pages()
    {
        string host = FileHarness.Tmp("recsize");
        try
        {
            var w = new RelativeConnector(host, 80, FileAccessMode.Random, 4);
            void Write(int key)
            {
                w.SetPendingKey(key);
                Assert.Equal("00", w.Write(new string('R', 80), 80, null));
            }
            Assert.Equal("00", w.Open(FileOpenMode.Output));
            Write(1);
            Assert.Equal("00", w.Close());
            long one = new FileInfo(host).Length;
            Assert.Equal("00", w.Open(FileOpenMode.IO));
            for (int key = 2; key <= 585; key++) Write(key);
            Assert.Equal("00", w.Close());
            Assert.Equal("00", w.Open(FileOpenMode.IO));
            Write(586);
            Assert.Equal("00", w.Close());     // the slots of the records before have their places now

            byte[] file = File.ReadAllBytes(host);
            Assert.Equal(0, one % PageHeader.PageSize);
            Assert.Equal(0, file.Length % PageHeader.PageSize);
            int first = SlotOf(file, 1);
            Assert.Equal(0, first % PageHeader.PageSize);
            for (int key = 2; key <= 585; key++) Assert.Equal(first + (key - 1) * 112, SlotOf(file, key));
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>Where the slot of record <paramref name="number"/> is: its number, and behind the birth of its extent the length of its frame. The log has the same record in another form.</summary>
    private static int SlotOf(byte[] file, long number, int frame = 84)
    {
        byte[] stored = [.. BitConverter.GetBytes(frame), (byte)SlotHolds.Record];
        for (int at = 0; at + SlotLayout.HeadBytes <= file.Length; at += 8)
            if (BitConverter.ToInt64(file, at) == number && file.AsSpan(at + 16).StartsWith(stored)) return at;
        return -1;
    }

    /// <summary>A record at the highest number there is and one at 90 million cost what two records anywhere cost: their extents. The way through the gaps is a step each, in either direction, and the file
    /// is read again as it was written. No time is asserted; the reads of the host are, in <see cref="Store.RecordSlotsTests"/>.</summary>
    [Fact]
    public void A_record_at_a_very_high_number_takes_one_extent_of_the_disk()
    {
        string host = FileHarness.Tmp("high");
        try
        {
            var c = new RelativeConnector(host, 100, FileAccessMode.Dynamic, 10);
            Assert.Equal("00", c.Open(FileOpenMode.Output));
            long[] numbers = [1, 90_000_000, RelativeConnector.HighestRelativeRecordNumber];
            foreach (long number in numbers)
            {
                c.SetPendingKey(number);
                Assert.Equal("00", c.Write(number.ToString("D100", System.Globalization.CultureInfo.InvariantCulture)));
            }
            Assert.Equal("00", c.Close());
            Assert.InRange(new FileInfo(host).Length, 3 * 65_536, 3 * 65_536 + 24 * PageHeader.PageSize);
            Assert.Equal("00", c.Open(FileOpenMode.IO));
            foreach (long number in numbers)
            {
                Assert.Equal("00", c.ReadNext(out string image));
                Assert.Equal(number, long.Parse(image, System.Globalization.CultureInfo.InvariantCulture));
            }
            Assert.Equal("10", c.ReadNext(out _));
            Assert.Equal("00", c.Close());
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>A record longer than the largest slot of 64 KiB is as good as any other: a REWRITE makes it short and long again (§2023:14.9.35.4 GR18: the number of bytes <i>"may differ from the number of bytes in the
    /// record being replaced"</i>), a DELETE takes it out, and a record above the file's maximum is '44' (§2023:9.1.13.7 GR4a) and changes nothing.</summary>
    [Fact]
    public void A_record_longer_than_a_slot_is_written_rewritten_and_deleted()
    {
        const int Most = 200_000;
        string host = FileHarness.Tmp("long");
        try
        {
            var c = new RelativeConnector(host, Most, FileAccessMode.Random, 6, varyMin: 1, varyMax: Most);
            var model = new SortedDictionary<int, string>();
            var random = new Random(7);
            Assert.Equal("00", c.Open(FileOpenMode.Output));
            Assert.Equal("00", c.Close());
            for (int run = 0; run < 6; run++)
            {
                Assert.Equal("00", c.Open(FileOpenMode.IO));
                for (int i = 0; i < 12; i++)
                {
                    int number = random.Next(1, 9);
                    string text = new((char)('A' + random.Next(26)), random.Next(3) == 0 ? random.Next(1, 100) : random.Next(65_000, Most + 1));
                    c.SetPendingKey(number);
                    if (random.Next(4) == 0) Assert.Equal(model.Remove(number) ? "00" : "23", c.Delete());
                    else if (model.ContainsKey(number)) { Assert.Equal("00", c.Rewrite(text, text.Length)); model[number] = text; }
                    else { Assert.Equal("00", c.Write(text, text.Length)); model[number] = text; }
                    Assert.Equal("44", c.Write(new string('Z', Most + 1), Most + 1));
                }
                Assert.Equal("00", c.Close());
                Assert.Equal("00", c.Open(FileOpenMode.Input));
                for (int number = 1; number < 9; number++)
                {
                    c.SetPendingKey(number);
                    Assert.Equal(model.TryGetValue(number, out string? expected) ? "00" : "23", c.ReadRandom(out string image));
                    if (expected is not null) Assert.Equal(expected, image[..c.Area.LastReadLength]);
                }
                Assert.Equal("00", c.Close());
            }
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>A file of the whole-store format (version 5, its magic at offset 0, kb/Work PB1099) is not a paged store:
    /// the RELATIVE OPEN answers §2023:14.9.27.4 GR10's '39' and leaves the file as it was (GR25), exactly as a format-3 file
    /// does (2.2.1.3 decision 1: there is no reader of the whole-store format).</summary>
    [Fact]
    public void A_whole_store_file_is_a_fixed_attribute_conflict_39()
    {
        string host = FileHarness.Tmp("format5");
        try
        {
            File.WriteAllBytes(host, WholeStoreFile.Bytes('R', 5, "0001AAAA"));
            byte[] before = File.ReadAllBytes(host);
            var c = new RelativeConnector(host, 8, FileAccessMode.Random, 4);
            Assert.Equal("39", c.Open(FileOpenMode.IO));
            Assert.Equal(before, File.ReadAllBytes(host));
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>The rows of 2.2.1.12's tree cases through the connector: a WRITE of a present record number is
    /// declined ('22', §2023:14.9.51.4 GR33a) and an absent one released ('00'); a READ, REWRITE and DELETE of a key the tree
    /// does not hold answer '23' (§2023:9.1.13.5 3) a)); and a record statement that meets a DAMAGED slot answers '30'
    /// (§2023:9.1.13.6 GR1, 2.2.1.6 R3) with the file unchanged and §2023:9.1.13.1's permanent error in effect until the CLOSE.</summary>
    [Fact]
    public void Present_and_absent_keys_and_a_damaged_slot_answer_the_general_rules_statuses()
    {
        string host = FileHarness.Tmp("keys");
        try
        {
            var c = new RelativeConnector(host, 8, FileAccessMode.Random, 4);
            Assert.Equal("00", c.Open(FileOpenMode.Output));
            c.SetPendingKey(4);
            Assert.Equal("00", c.Write("0004DDDD"));
            Assert.Equal("22", c.Write("0004XXXX"));
            Assert.Equal("00", c.Close());
            Assert.Equal("00", c.Open(FileOpenMode.IO));
            c.SetPendingKey(6);
            Assert.Equal("23", c.ReadRandom(out _));
            Assert.Equal("23", c.Rewrite("0006FFFF"));
            Assert.Equal("23", c.Delete());
            Assert.Equal("00", c.Close());

            // The next run unit that changes the file writes the record into its slot, which is damaged then. The log has the record in another form, without the slot's head.
            Assert.Equal("00", c.Open(FileOpenMode.IO));
            c.SetPendingKey(9);
            Assert.Equal("00", c.Write("0009NNNN"));
            Assert.Equal("00", c.Close());
            var t = new RelativeConnector(host, 8, FileAccessMode.Random, 4);
            byte[] file = File.ReadAllBytes(host);
            int at = SlotOf(file, 4, frame: 12);
            Assert.Equal("0004DDDD"u8.ToArray(), file[(at + 32)..(at + 40)]);
            file[at + 30] ^= 0xFF;
            File.WriteAllBytes(host, file);
            Assert.Equal("00", t.Open(FileOpenMode.IO));
            t.SetPendingKey(4);
            Assert.Equal("30", t.ReadRandom(out _));
            Assert.Equal("30", t.Write("0004XXXX"));                  // replayed
            Assert.Equal("00", t.Close());                             // the CLOSE ends it (DOC-A.1-105)
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>A READ asks whether its record is locked (§2023:14.9.30.4 GR9) before it makes the record available. Both are about the one record, which is read from the file once, whatever lock the READ sets.</summary>
    [Theory]
    [InlineData(FileLockMode.Manual, FileRecordLock.None)]
    [InlineData(FileLockMode.Manual, FileRecordLock.WithLock)]
    [InlineData(FileLockMode.Automatic, FileRecordLock.None)]
    public void A_random_READ_asks_the_file_once_for_its_record(FileLockMode lockMode, FileRecordLock phrase)
    {
        string host = FileHarness.Tmp("once");
        try
        {
            FileHarness.SeedRecords(host, FileOrg.Relative, 40);
            FileHarness.PutInSlots(host);
            var reg = new FileRegistry();
            FileHarness.Register(reg, "A", host, FileOrg.Relative, FileSharing.AllOther, lockMode);
            reg.OpenStatic("A", FileOpenMode.IO);
            Assert.Equal("00", FileHarness.Read(reg, "A", FileOrg.Relative, 40, out _, phrase));   // the way to the extent is known from here on
            var store = reg.PagedStoreOf("A")!;
            for (int n = 1; n < PageIo.SlotsBeforeWhole; n++)
            {
                long before = store.Counters.PagesRead;
                Assert.Equal("00", FileHarness.Read(reg, "A", FileOrg.Relative, n, out string image, phrase));
                Assert.Equal(FileHarness.Rec(n, "AAAA"), image);
                Assert.Equal(1, store.Counters.PagesRead - before);
            }
            reg.Close("A");
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>A READ that waits for the lock of another run unit attempts the whole operation again after the wait (§2023:14.7.9.3 GR1), so it gives the record as that run unit left it, and '23' when it is deleted
    /// (§2023:9.1.13.5 3) a)).</summary>
    [Theory]
    [InlineData(false, "00", "0002ZZZZ")]
    [InlineData(true, "23", "")]
    public void A_READ_that_waited_gives_the_record_as_the_other_run_unit_left_it(bool deletes, string expected, string record)
    {
        using var forced = RegionHostSeam.Use(RegionHostKind.OfThisProcess);
        string host = FileHarness.Tmp("waited");
        try
        {
            FileHarness.Seed(host, FileOrg.Relative, Seeded);
            FileHarness.PutInSlots(host);
            FileRegistry a = new(), b = new();
            foreach (var (reg, name) in ((FileRegistry, string)[])[(a, "A"), (b, "B")])
            {
                FileHarness.Register(reg, name, host, FileOrg.Relative, FileSharing.AllOther);
                reg.OpenStatic(name, FileOpenMode.IO);
            }
            Assert.Equal("00", FileHarness.Read(b, "B", FileOrg.Relative, 2, out string image, FileRecordLock.WithLock));
            Assert.Equal("0002BBBB", image);
            int pauses = 0;
            RetryDiscipline.PauseObserver.Value = _ =>
            {
                if (pauses++ > 0) return;
                Assert.Equal("00", deletes ? FileHarness.Delete(b, "B", FileOrg.Relative, 2) : FileHarness.Rewrite(b, "B", FileOrg.Relative, 2, "ZZZZ"));
                b.Unlock("B", records: true);
            };
            try { Assert.Equal(expected, FileHarness.Read(a, "A", FileOrg.Relative, 2, out image, FileRecordLock.WithLock, retry: FileRetryKind.Times, amount: 5)); }
            finally { RetryDiscipline.PauseObserver.Value = null; }
            Assert.InRange(pauses, 1, 5);
            if (expected == "00") Assert.Equal(record, image);
            a.Close("A");
            b.Close("B");
        }
        finally { FileHarness.TryDelete(host); }
    }

    // ── 2.2.1.16's OPEN and CLOSE rows through the connector ───────────────────────────────────

    public static TheoryData<FileSharing> Sharings() => [FileSharing.AllOther, FileSharing.ReadOnly, FileSharing.NoOther];

    /// <summary>2.2.1.16's refused table, "A promotion (CLOSE ...)" before and after the slot write, through the connector:
    /// a host refusal of EVERY write and sync of the CLOSE that follows a completed WRITE answers the CLOSE '30' (§2023:9.1.13.6
    /// item 1: <i>"A permanent error exists and no further information is available concerning the input-output
    /// operation"</i>) and leaves the connector closed — its next OPEN succeeds — and the WRITE's record is in the file,
    /// since the log has it. Under ALL OTHER, another run unit open beside it runs its next statement
    /// ('00'), which makes what is owed durable at its CLOSE.</summary>
    [Theory]
    [MemberData(nameof(Sharings))]
    public void A_refusal_at_every_write_and_sync_of_the_CLOSE_is_30_and_keeps_the_completed_statement(FileSharing sharing)
    {
        using var forced = RegionHostSeam.Use(RegionHostKind.OfThisProcess);
        int closeOps = CloseOperationsAfterAWrite(sharing);
        Assert.True(closeOps >= 3, $"a checkpoint writes its pages, syncs and writes its meta ({closeOps})");
        // Where another run unit can have the file open, the last write tells it of the checkpoint, which is made by then: refused, the CLOSE is successful.
        bool tells = sharing != FileSharing.NoOther;
        for (int k = 0; k < closeOps; k++)
        {
            string host = FileHarness.Tmp($"refuse-close-{sharing}-{k}");
            int refuseAt = int.MaxValue, seen = 0;
            try
            {
                FileHarness.Seed(host, FileOrg.Relative, Seeded);
                PageMediumObserver.Value = inner => RefusingPageMedium.AtOperation(inner, () => refuseAt, () => seen++, () => seen);
                var a = new FileRegistry();
                try
                {
                    FileHarness.Register(a, "A", host, FileOrg.Relative, sharing);
                    a.OpenStatic("A", FileOpenMode.IO);
                    Assert.Equal("00", a.Status("A"));
                }
                finally { PageMediumObserver.Value = null; }
                FileRegistry? b = null;
                if (sharing == FileSharing.AllOther)
                {
                    b = new FileRegistry();
                    FileHarness.Register(b, "B", host, FileOrg.Relative, FileSharing.AllOther);
                    b.OpenStatic("B", FileOpenMode.IO);
                    Assert.Equal("00", b.Status("B"));
                }
                Assert.Equal("00", FileHarness.Write(a, "A", FileOrg.Relative, 3, "CCCC"));
                refuseAt = seen + k;
                a.Close("A");
                Assert.Equal(tells && k == closeOps - 1 ? "00" : "30", a.Status("A"));
                refuseAt = int.MaxValue;
                var expected = After(Change.Write).ToList();
                if (b is not null)
                {
                    Assert.Equal("00", FileHarness.Write(b, "B", FileOrg.Relative, 5, "EEEE"));
                    expected.Add("0005EEEE");
                    b.Close("B");
                    Assert.Equal("00", b.Status("B"));
                }
                a.OpenStatic("A", FileOpenMode.IO);                  // the CLOSE left the connector closed
                Assert.Equal("00", a.Status("A"));
                Assert.Equal("00", FileHarness.Read(a, "A", FileOrg.Relative, 3, out string image));
                Assert.Equal("0003CCCC", image);
                a.Close("A");
                Assert.Equal("00", a.Status("A"));
                Assert.Equal(expected, Records(host));
            }
            finally
            {
                PageMediumObserver.Value = null;
                FileHarness.TryDelete(host);
            }
        }
    }

    /// <summary>The writes and syncs of a CLOSE after one completed WRITE, measured on a run that is not refused.</summary>
    private static int CloseOperationsAfterAWrite(FileSharing sharing)
    {
        string host = FileHarness.Tmp("measure-close");
        try
        {
            FileHarness.Seed(host, FileOrg.Relative, Seeded);
            int seen = 0;
            PageMediumObserver.Value = inner => RefusingPageMedium.AtOperation(inner, () => -1, () => seen++, () => seen);
            var a = new FileRegistry();
            try
            {
                FileHarness.Register(a, "A", host, FileOrg.Relative, sharing);
                a.OpenStatic("A", FileOpenMode.IO);
            }
            finally { PageMediumObserver.Value = null; }
            Assert.Equal("00", FileHarness.Write(a, "A", FileOrg.Relative, 3, "CCCC"));
            int before = seen;
            a.Close("A");
            Assert.Equal("00", a.Status("A"));
            return seen - before;
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>The writes and syncs an OPEN hands over, measured on a run that is not refused: the fence of an
    /// <c>OPEN I-O</c> of the seeded file, or an <c>OPEN OUTPUT</c>'s creation over it.</summary>
    private static int OpenOperations(FileOpenMode mode, FileSharing sharing)
    {
        string host = FileHarness.Tmp("measure-open");
        try
        {
            FileHarness.Seed(host, FileOrg.Relative, Seeded);
            int seen = 0;
            PageMediumObserver.Value = inner => RefusingPageMedium.AtOperation(inner, () => -1, () => seen++, () => seen);
            var a = new FileRegistry();
            try
            {
                FileHarness.Register(a, "A", host, FileOrg.Relative, sharing, access: FileHarness.AccessFor(mode));   // §2023:14.9.27.3 SR2
                FileHarness.Open(a, "A", mode);
                Assert.Equal("00", a.Status("A"));
            }
            finally { PageMediumObserver.Value = null; }
            int opened = seen;
            a.Close("A");
            return opened;
        }
        finally { FileHarness.TryDelete(host); }
    }

    public static TheoryData<FileOpenMode, FileSharing> Opens()
    {
        var data = new TheoryData<FileOpenMode, FileSharing>();
        foreach (var mode in new[] { FileOpenMode.IO, FileOpenMode.Extend, FileOpenMode.Output })
            foreach (var sharing in new[] { FileSharing.AllOther, FileSharing.NoOther })
                data.Add(mode, sharing);
        return data;
    }

    /// <summary>The records the next OPEN reads after an OPEN of the seeded file that a process death cut short: the fence
    /// of an <c>OPEN I-O</c> or <c>OPEN EXTEND</c> changes no record (2.2.1.16, "The fence"), so the seeded records; an
    /// <c>OPEN OUTPUT</c> whose creation's commit write — its FIRST write, the empty meta into the slot not holding the
    /// previous committed meta (PagedFile.Create) — was handed over holds none (2.2.1.16's creation rows: §2023:14.9.27.4
    /// GR18's file <i>"contains no records"</i>), and one that died before it left the seeded store.</summary>
    private static string[] AfterAnUnfinishedOpen(FileOpenMode mode, bool committed) =>
        mode == FileOpenMode.Output && committed ? [] : Before;

    /// <summary>2.2.1.16's refused table, "The fence (R6 step 4), at any point" and the two <c>OPEN OUTPUT</c> rows (at any
    /// write or sync but the last sync; at its last sync), through the connector: a host refusal of EVERY write and sync
    /// of the OPEN answers the OPEN '30' (§2023:9.1.13.6
    /// item 1) and leaves the connector closed (<see cref="FileConnector.AbandonOpen"/> detaches the store and gives the
    /// handle back), so the SAME connector's next OPEN succeeds and reads the file; another run unit's OPEN succeeds too.
    /// Neither reads a record the unfinished OPEN invented or misses one it could not have removed.</summary>
    [Theory]
    [MemberData(nameof(Opens))]
    public void A_refusal_at_every_write_and_sync_of_the_OPEN_is_30_and_leaves_the_connector_closed(FileOpenMode mode, FileSharing sharing)
    {
        using var forced = RegionHostSeam.Use(RegionHostKind.OfThisProcess);
        int openOps = OpenOperations(mode, sharing);
        Assert.True(mode == FileOpenMode.Output ? openOps >= 2 : openOps == 0, $"a creation over a file writes its meta and syncs, and an OPEN of a file that was closed writes nothing ({openOps})");
        for (int k = 0; k < openOps - 1; k++)   // the last write is for other run units only: the OPEN does without it
        {
            string host = FileHarness.Tmp($"refuse-open-{mode}-{sharing}-{k}");
            int refuseAt = k, seen = 0;
            try
            {
                FileHarness.Seed(host, FileOrg.Relative, Seeded);
                var a = new FileRegistry();
                PageMediumObserver.Value = inner => RefusingPageMedium.AtOperation(inner, () => refuseAt, () => seen++, () => seen);
                try
                {
                    FileHarness.Register(a, "A", host, FileOrg.Relative, sharing, access: FileHarness.AccessFor(mode));   // §2023:14.9.27.3 SR2
                    FileHarness.Open(a, "A", mode);
                    Assert.Equal("30", a.Status("A"));
                }
                finally { PageMediumObserver.Value = null; }
                // §2023:14.9.27.4 GR25's unsuccessful OPEN, "the file is not affected": a refusal of the new store's meta or of the sync behind it gives the file its previous
                // bytes back (PagedFile.Create), so the seeded records survive.
                List<string> expected = [.. Before];
                if (sharing == FileSharing.AllOther)
                {
                    var b = new FileRegistry();
                    FileHarness.Register(b, "B", host, FileOrg.Relative, FileSharing.AllOther);
                    b.OpenStatic("B", FileOpenMode.IO);
                    Assert.Equal("00", b.Status("B"));
                    Assert.Equal("00", FileHarness.Write(b, "B", FileOrg.Relative, 5, "EEEE"));
                    expected.Add("0005EEEE");
                    b.Close("B");
                    Assert.Equal("00", b.Status("B"));
                }
                a.OpenStatic("A", FileOpenMode.IO);                  // the refused OPEN left the connector closed
                Assert.Equal("00", a.Status("A"));
                a.Close("A");
                Assert.Equal("00", a.Status("A"));
                Assert.Equal(expected, Records(host));
            }
            finally
            {
                PageMediumObserver.Value = null;
                FileHarness.TryDelete(host);
            }
        }
    }

    /// <summary>2.2.1.16's crash points of an OPEN through the connector: a process death after EVERY write of the fence
    /// of an <c>OPEN I-O</c> or <c>OPEN EXTEND</c>, or of an <c>OPEN OUTPUT</c>'s creation, leaves a file the next run
    /// unit's OPEN adopts ('00'), with the records the table's rows name: the seeded ones after a fence (it changes no
    /// record), none after a creation whose commit write was handed over, and the seeded ones after a creation that died
    /// before it.</summary>
    [Theory]
    [MemberData(nameof(Opens))]
    public void A_death_after_every_write_of_the_OPEN_leaves_a_file_the_next_OPEN_adopts(FileOpenMode mode, FileSharing sharing)
    {
        using var forced = RegionHostSeam.Use(RegionHostKind.OfThisProcess);
        int openOps = OpenOperations(mode, sharing);
        for (int i = 0; i <= openOps; i++)
        {
            string host = FileHarness.Tmp($"die-open-{mode}-{sharing}-{i}");
            try
            {
                FileHarness.Seed(host, FileOrg.Relative, Seeded);
                var a = new FileRegistry();
                int dieAfter = i;
                PageMediumObserver.Value = inner => new DyingPageMedium(inner) { DieAfter = dieAfter };
                try
                {
                    FileHarness.Register(a, "A", host, FileOrg.Relative, sharing, access: FileHarness.AccessFor(mode));   // §2023:14.9.27.3 SR2
                    FileHarness.Open(a, "A", mode);   // what the dying run unit is told is not asked
                }
                finally { PageMediumObserver.Value = null; }
                a.CloseIfOpen("A");           // its handle goes with it; none of its writes after the death land
                // A creation that died at write 0 never handed over its commit write; from write 1 on it had.
                Assert.Equal(AfterAnUnfinishedOpen(mode, committed: i > 0), Records(host));
            }
            finally
            {
                PageMediumObserver.Value = null;
                FileHarness.TryDelete(host);
            }
        }
    }

    /// <summary>⛔ A CLOSE THAT ANSWERS '30' HAS NOT TAKEN A RECORD BACK. Run unit X holds the file open twice, INPUT and I-O; run unit Y's CLOSE is refused at the meta its
    /// checkpoint ends with. Y's WRITE was completed ('00') and stands in the file's log: X's INPUT connector reads it and writes nothing, X's I-O connector reads it, and
    /// X's own CLOSE makes it durable with everything else.</summary>
    [Fact]
    public void A_close_whose_checkpoint_is_refused_leaves_its_records_to_every_other_connector()
    {
        using var forced = RegionHostSeam.Use(RegionHostKind.OfThisProcess);
        string host = FileHarness.Tmp("r1-2");
        try
        {
            FileHarness.Seed(host, FileOrg.Relative, Seeded);
            int xWrites = 0;
            var x = new FileRegistry();
            PageMediumObserver.Value = inner => new RefusingPageMedium(inner, write: _ => { xWrites++; return null; });
            try
            {
                FileHarness.Register(x, "XI", host, FileOrg.Relative, FileSharing.AllOther, access: FileAccessMode.Random);
                x.OpenStatic("XI", FileOpenMode.Input);
                Assert.Equal("00", x.Status("XI"));
                FileHarness.Register(x, "XO", host, FileOrg.Relative, FileSharing.AllOther);
                x.OpenStatic("XO", FileOpenMode.IO);
                Assert.Equal("00", x.Status("XO"));
            }
            finally { PageMediumObserver.Value = null; }

            bool refuseMeta = false;
            var y = new FileRegistry();
            PageMediumObserver.Value = inner => new RefusingPageMedium(inner,
                write: page => refuseMeta && page < MetaPage.MetaPages ? new IOException("refused by the host") : null);
            try
            {
                FileHarness.Register(y, "Y", host, FileOrg.Relative, FileSharing.AllOther);
                y.OpenStatic("Y", FileOpenMode.IO);
                Assert.Equal("00", y.Status("Y"));
            }
            finally { PageMediumObserver.Value = null; }
            Assert.Equal("00", FileHarness.Write(y, "Y", FileOrg.Relative, 3, "CCCC"));
            // The CLOSE's checkpoint: its pages, the sync, and the meta, which is refused.
            refuseMeta = true;
            y.Close("Y");
            Assert.Equal("30", y.Status("Y"));

            int before = xWrites;
            Assert.Equal("00", FileHarness.Read(x, "XI", FileOrg.Relative, 3, out string image));
            Assert.Equal("0003CCCC", image);
            Assert.Equal(before, xWrites);   // an INPUT connector writes nothing

            Assert.Equal("00", FileHarness.Read(x, "XO", FileOrg.Relative, 3, out image));
            Assert.Equal("0003CCCC", image);
            Assert.Equal(before, xWrites);                        // a READ writes nothing
            x.Close("XI");
            x.Close("XO");
            Assert.Equal("00", x.Status("XO"));
            Assert.Equal(After(Change.Write), Records(host));
        }
        finally
        {
            PageMediumObserver.Value = null;
            FileHarness.TryDelete(host);
        }
    }

    /// <summary>The last changes of a file closed in order are in its log alone, until the next checkpoint writes their slots. When those bytes are damaged the OPEN says so, '30' (§2023:9.1.13.6 GR1):
    /// without them nobody can tell which records are not as they were written.</summary>
    [Fact]
    public void Damage_in_the_log_that_alone_has_a_record_is_the_30_of_the_OPEN()
    {
        string host = FileHarness.Tmp("log-needed");
        try
        {
            FileHarness.SeedRecords(host, FileOrg.Relative, 3000);
            FileHarness.TearPagesCarrying(host, "0004AAAA"u8);
            foreach (var mode in new[] { FileOpenMode.Input, FileOpenMode.IO })
                Assert.Equal("30", new RelativeConnector(host, 8, FileAccessMode.Dynamic, relativeKeyDigits: 4).Open(mode));
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>When the slots have the records, nothing needs that part of the log: damage there is no error, and every record is read.</summary>
    [Fact]
    public void Damage_in_a_part_of_the_log_that_nothing_needs_is_no_error()
    {
        string host = FileHarness.Tmp("log-not-needed");
        try
        {
            FileHarness.SeedRecords(host, FileOrg.Relative, 3000);
            var extents = FileHarness.PutInSlots(host);
            FileHarness.TearPagesCarrying(host, "0004AAAA"u8, page => !extents.Any(extent => extent.First <= page && page < extent.End));
            foreach (var mode in new[] { FileOpenMode.Input, FileOpenMode.IO })
            {
                var file = new RelativeConnector(host, 8, FileAccessMode.Dynamic, relativeKeyDigits: 4);
                Assert.Equal("00", file.Open(mode));
                for (int n = 1; n <= 3000; n++)
                {
                    Assert.Equal("00", file.ReadNext(out string image));
                    Assert.Equal(FileHarness.Rec(n, "AAAA"), image);
                }
                Assert.Equal("10", file.ReadNext(out _));
                Assert.Equal("00", file.Close());
            }
        }
        finally { FileHarness.TryDelete(host); }
    }
}
