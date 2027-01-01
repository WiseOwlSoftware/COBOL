// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;
using System.Text;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Sharing;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// A program that is ended in the middle of a WRITE leaves a part of a record at the end of a sequential file. Whoever adds records there makes the last record whole first: a block is filled up, a line
/// is ended, and of a record with a length word, behind which none could be found, the part is cut off. The records added are the successors of the last one (§2023:14.9.51.4 GR18), and every one that
/// was answered is read again, whatever byte the part ends at. A damaged length with records behind it is no such part, and nothing is cut off there.
/// </summary>
public sealed class UnfinishedRecordTests
{
    public enum Form { Fixed, Line, Varying, VaryingWithTable }

    /// <summary>The program that adds a record, and when the other one dies.</summary>
    public enum Writer { OpensAfterwards, WritesAfterwards, IsCoveredAndOpensAfterwards, IsCoveredAndWritesAfterwards, IsCoveredAndCommitsAfterwards }

    private const int Widest = 20;

    private static readonly string[] Texts = ["FIRST.....", "SECOND....", "THIRD.....", "FOURTH....", "FIFTH....."];

    private static FileRegistry RunUnit(string host, Form form, bool isCovered, FileSharing sharing = FileSharing.AllOther, params string[] names) =>
        Register(new FileRegistry(), host, form, isCovered, sharing, names);

    private static FileRegistry Register(FileRegistry registry, string host, Form form, bool isCovered, FileSharing sharing, string[] names)
    {
        foreach (string name in names.Length == 0 ? ["F"] : names)
        {
            bool isFramed = form is Form.Varying or Form.VaryingWithTable;
            registry.Registration.Register(name, host, isFramed ? Widest : Texts[0].Length, lineSequential: form is Form.Line, optional: false, varyMin: isFramed ? 1 : -1, varyMax: isFramed ? Widest : -1, edition: 2023);
            registry.Sharing.RegisterSharing(name, sharing, FileLockMode.Manual, multiple: false);
            if (isCovered) registry.Transactions.RegisterCommitControl(name);
        }
        return registry;
    }

    private static string Open(FileRegistry registry, FileOpenMode mode, string name = "F")
    {
        registry.OpenStatic(name, mode);
        return registry.Status(name);
    }

    private static string Write(FileRegistry registry, string text, Form form, string name = "F") =>
        registry.WriteShared(name, TransferRecord.Undivided(text), form is Form.Fixed ? -1 : text.Length, FileRecordLock.None, FileRetryKind.None, 0, page: null);

    /// <summary>The records as the runtime writes them.</summary>
    private static byte[] Written(Form form, params string[] texts)
    {
        string host = FileHarness.Tmp($"written-{form}-{texts.Length}");
        try
        {
            var registry = RunUnit(host, form, isCovered: false);
            Assert.Equal("00", Open(registry, FileOpenMode.Output));
            foreach (string text in texts) Assert.Equal("00", Write(registry, text, form));
            registry.CloseAll();
            return CompilationInputs.ReadShared(host);
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>The record that the program which dies is writing.</summary>
    private static byte[] Last(Form form)
    {
        if (form is not Form.VaryingWithTable) return Written(form, "LOST......");
        byte[] frame = new byte[16 + 10];
        BinaryPrimitives.WriteUInt32LittleEndian(frame, 0x8000000A);
        BinaryPrimitives.WriteUInt32LittleEndian(frame.AsSpan(4), 1);
        BinaryPrimitives.WriteUInt32LittleEndian(frame.AsSpan(12), 6);
        "LOST......"u8.CopyTo(frame.AsSpan(16));
        return frame;
    }

    private static void Die(string host, ReadOnlySpan<byte> part)
    {
        using var file = new FileStream(host, FileMode.Open, FileAccess.Write, FileShare.ReadWrite);
        file.Seek(0, SeekOrigin.End);
        file.Write(part);
    }

    /// <summary>What stands behind the whole records once the next writer has come: <paramref name="part"/> of a record with what makes it whole, or nothing.</summary>
    private static byte[] Ended(Form form, ReadOnlySpan<byte> part) => form switch
    {
        Form.Fixed => [.. part, .. new byte[Texts[0].Length - part.Length]],
        Form.Line => part[^1] == '\r' ? [.. part, (byte)'\n'] : [.. part, .. Written(form, "")],
        _ => [],
    };

    public static TheoryData<Form, Writer, int> Cases()
    {
        var cases = new TheoryData<Form, Writer, int>();
        foreach (var form in Enum.GetValues<Form>())
            foreach (var writer in Enum.GetValues<Writer>())
                foreach (int before in new[] { 0, 2 })
                    if (form is not Form.Fixed || writer is not (Writer.OpensAfterwards or Writer.IsCoveredAndOpensAfterwards))   // '39': the next but one
                        if (before > 0 || form is Form.Fixed or Form.Line) cases.Add(form, writer, before);   // of the others: No_byte_is_cut_off_a_file_without_a_whole_record
        return cases;
    }

    [Theory]
    [MemberData(nameof(Cases))]
    public void A_record_that_is_added_behind_an_unfinished_one_is_found(Form form, Writer writer, int before) => ForEachPart(form, before, (host, whole, part) =>
    {
        bool isCovered = writer is not (Writer.OpensAfterwards or Writer.WritesAfterwards);
        var registry = RunUnit(host, form, isCovered);
        if (writer is Writer.OpensAfterwards or Writer.IsCoveredAndOpensAfterwards) Die(host, part);
        Assert.Equal("00", Open(registry, FileOpenMode.Extend));
        if (writer is Writer.WritesAfterwards or Writer.IsCoveredAndWritesAfterwards) Die(host, part);
        Assert.Equal("00", Write(registry, "ADDED.....", form));
        if (writer is Writer.IsCoveredAndCommitsAfterwards) Die(host, part);
        if (isCovered) Assert.Null(registry.Transactions.Commit());
        Assert.Equal("00", Write(registry, "BEHIND....", form));
        registry.CloseAll();
        if (isCovered) Assert.Null(registry.Transactions.Commit());
        Assert.Equal([.. whole, .. Ended(form, part), .. Written(form, "ADDED.....", "BEHIND....")], CompilationInputs.ReadShared(host));
    });

    /// <summary>A few bytes of any file look like the beginning of a record with a length word. Without a whole record before them nothing shows that the file has such records, so nothing is cut off and
    /// nothing is added: OPEN EXTEND finds a length that the file does not hold ('39', §2023:14.9.27.4 GR10), or not even a length ('30'), and a WRITE or COMMIT of a program that had opened the file while
    /// it was empty is '30' (§2023:9.1.13.6 GR1).</summary>
    [Theory]
    [InlineData(Form.Varying, Writer.OpensAfterwards)]
    [InlineData(Form.Varying, Writer.WritesAfterwards)]
    [InlineData(Form.Varying, Writer.IsCoveredAndOpensAfterwards)]
    [InlineData(Form.Varying, Writer.IsCoveredAndWritesAfterwards)]
    [InlineData(Form.Varying, Writer.IsCoveredAndCommitsAfterwards)]
    [InlineData(Form.VaryingWithTable, Writer.OpensAfterwards)]
    [InlineData(Form.VaryingWithTable, Writer.WritesAfterwards)]
    public void No_byte_is_cut_off_a_file_without_a_whole_record(Form form, Writer writer) => ForEachPart(form, 0, (host, _, part) =>
    {
        bool isCovered = writer is not (Writer.OpensAfterwards or Writer.WritesAfterwards);
        if (writer is Writer.OpensAfterwards or Writer.IsCoveredAndOpensAfterwards)
        {
            Die(host, part);
            var late = RunUnit(host, form, isCovered, FileSharing.NoOther);   // nobody else can be writing, so a reader's wait is not made
            Assert.Equal(part.Length < 4 ? "30" : "39", Open(late, FileOpenMode.Extend));
            late.CloseAll();
        }
        else
        {
            var registry = RunUnit(host, form, isCovered);
            bool hasALog = writer is Writer.IsCoveredAndCommitsAfterwards;   // which says that the file was empty at the last COMMIT
            Assert.Equal("00", Open(registry, hasALog ? FileOpenMode.Output : FileOpenMode.Extend));
            if (hasALog) Assert.Null(registry.Transactions.Commit());
            Die(host, part);
            Assert.Equal(isCovered ? "00" : "30", Write(registry, "ADDED.....", form));
            if (isCovered) Assert.NotNull(registry.Transactions.Commit());
            registry.CloseAll();
        }
        Assert.Equal(part, CompilationInputs.ReadShared(host));
    });

    /// <summary>A tool that no lock of this runtime keeps away is in the middle of a copy. What it has written so far is not cut off: when the copy is complete in time, the record goes behind
    /// it.</summary>
    [Theory]
    [InlineData(Form.Varying, Writer.OpensAfterwards)]
    [InlineData(Form.Varying, Writer.WritesAfterwards)]
    [InlineData(Form.Varying, Writer.IsCoveredAndOpensAfterwards)]
    [InlineData(Form.Varying, Writer.IsCoveredAndWritesAfterwards)]
    [InlineData(Form.VaryingWithTable, Writer.OpensAfterwards)]
    public void What_another_tool_completes_is_not_cut_off(Form form, Writer writer) => ForEachPart(form, 2, (host, whole, part) =>
    {
        byte[] all = [.. Last(form), .. Written(form, Texts[3])];
        int pauses = 0;
        EndOfTheRecords.Pause.Value = _ =>
        {
            if (++pauses == 5) Die(host, all.AsSpan(part.Length));
        };
        string added = Add(host, form, writer, part, out _);
        Assert.Equal("00", added);
        Assert.Equal(5, pauses);
        Assert.Equal([.. whole, .. all, .. Written(form, "ADDED.....")], CompilationInputs.ReadShared(host));
    });

    /// <summary>The tool is not done in time. No record is added, and the file is as the tool left it. When it has stood still the next program cuts.</summary>
    [Theory]
    [InlineData(Writer.OpensAfterwards)]
    [InlineData(Writer.WritesAfterwards)]
    [InlineData(Writer.IsCoveredAndOpensAfterwards)]
    [InlineData(Writer.IsCoveredAndWritesAfterwards)]
    public void Nothing_is_added_to_a_file_that_another_tool_goes_on_writing(Writer writer) => InAFile(host =>
    {
        byte[] whole = Written(Form.Varying, Texts[..2]), last = Last(Form.Varying);
        File.WriteAllBytes(host, whole);
        int there = 1;
        EndOfTheRecords.Pause.Value = _ => Die(host, last.AsSpan(there++, 1));
        Assert.Equal("30", Add(host, Form.Varying, writer, last[..1], out var registry));
        Assert.InRange(there, 2, last.Length - 1);
        Assert.Equal([.. whole, .. last[..there]], CompilationInputs.ReadShared(host));

        int waited = 0;
        EndOfTheRecords.Pause.Value = wait => waited += wait;
        registry.Transactions.Rollback();   // the end of the run unit would commit; it can open the file again, and that is an OPEN too
        registry.CloseAll();
        var next = RunUnit(host, Form.Varying, isCovered: false);
        Assert.Equal("00", Open(next, FileOpenMode.Extend));
        Assert.Equal(2047, waited);
        Assert.Equal("00", Write(next, "ADDED.....", Form.Varying));
        next.CloseAll();
        Assert.Equal(2047, waited);   // nothing is waited for where nothing is to be cut
        Assert.Equal([.. whole, .. Written(Form.Varying, "ADDED.....")], CompilationInputs.ReadShared(host));
    });

    /// <summary>A program adds a record to a file that ends in <paramref name="part"/>; returns the first I-O status that is not '00', '30' for a COMMIT that is refused.</summary>
    private static string Add(string host, Form form, Writer writer, byte[] part, out FileRegistry registry)
    {
        bool isCovered = writer is Writer.IsCoveredAndOpensAfterwards or Writer.IsCoveredAndWritesAfterwards;
        registry = RunUnit(host, form, isCovered);
        if (writer is Writer.OpensAfterwards or Writer.IsCoveredAndOpensAfterwards) Die(host, part);
        if (Open(registry, FileOpenMode.Extend) is not "00" and var refused) return refused;
        if (writer is Writer.WritesAfterwards or Writer.IsCoveredAndWritesAfterwards) Die(host, part);
        if (Write(registry, "ADDED.....", form) is not "00" and var unwritten) return unwritten;
        if (isCovered && registry.Transactions.Commit() is not null) return "30";
        registry.CloseAll();
        return "00";
    }

    /// <summary>The same for a program that lets no other one write the file: the OPEN EXTEND makes the last record whole, or the first WRITE ends the line.</summary>
    [Theory]
    [InlineData(Form.Line, FileSharing.NoOther)]
    [InlineData(Form.Varying, FileSharing.NoOther)]
    [InlineData(Form.Varying, FileSharing.ReadOnly)]
    [InlineData(Form.VaryingWithTable, FileSharing.NoOther)]
    public void A_program_alone_finds_its_record_behind_an_unfinished_one(Form form, FileSharing sharing) => ForEachPart(form, 2, (host, whole, part) =>
    {
        Die(host, part);
        var registry = RunUnit(host, form, isCovered: false, sharing);
        Assert.Equal("00", Open(registry, FileOpenMode.Extend));
        Assert.Equal("00", Write(registry, "ADDED.....", form));
        registry.CloseAll();
        Assert.Equal([.. whole, .. Ended(form, part), .. Written(form, "ADDED.....")], CompilationInputs.ReadShared(host));
    });

    /// <summary>A file that is no whole number of blocks can have been written with another description, so an OPEN EXTEND is refused and changes nothing (DOC-A.1-129).</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void An_open_extend_of_blocks_that_ends_in_a_part_of_one_is_refused(bool isCovered) => ForEachPart(Form.Fixed, 2, (host, whole, part) =>
    {
        Die(host, part);
        Assert.Equal("39", Open(RunUnit(host, Form.Fixed, isCovered), FileOpenMode.Extend));
        Assert.Equal([.. whole, .. part], CompilationInputs.ReadShared(host));
    });

    /// <summary>A READ finds the end of the file before a part of a record with a length word (§2023:9.1.13.4 GR1, "no next or prior logical record exists in the physical file"), and so does a
    /// START.</summary>
    [Theory]
    [InlineData(Form.Varying, FileOpenMode.Input, 2)]
    [InlineData(Form.Varying, FileOpenMode.IO, 2)]
    [InlineData(Form.Varying, FileOpenMode.Input, 0)]
    [InlineData(Form.VaryingWithTable, FileOpenMode.Input, 2)]
    public void A_read_ends_before_an_unfinished_record(Form form, FileOpenMode mode, int before) => ForEachPart(form, before, (host, _, part) =>
    {
        Die(host, part);
        var registry = RunUnit(host, form, isCovered: false);
        Assert.Equal("00", Open(registry, mode));
        for (int i = 0; i < before; i++) Assert.Equal(Texts[i], Read(registry));
        Assert.Equal("10", Read(registry));
        if (before > 0)
        {
            Assert.Equal("00", registry.StartFirstLast("F", last: true));
            Assert.Equal(Texts[before - 1], Read(registry));
        }
        registry.CloseAll();
    });

    /// <summary>The record that the next READ gives, or the I-O status where it gives none.</summary>
    private static string Read(FileRegistry registry, string name = "F") => FileHarness.ReadNext(registry, name, out string image) is "00" ? image.TrimEnd(' ', '\0') : registry.Status(name);

    /// <summary>A run unit reads the records that its transaction has added behind an unfinished one, before the COMMIT and, going on from where it was, after the COMMIT or the ROLLBACK. Another
    /// program adds one meanwhile or does not.</summary>
    [Theory]
    [InlineData(Form.Fixed, false, false)]
    [InlineData(Form.Fixed, true, false)]
    [InlineData(Form.Fixed, false, true)]
    [InlineData(Form.Line, false, false)]
    [InlineData(Form.Line, true, false)]
    [InlineData(Form.Line, false, true)]
    [InlineData(Form.Varying, false, false)]
    [InlineData(Form.Varying, true, false)]
    [InlineData(Form.Varying, false, true)]
    [InlineData(Form.VaryingWithTable, true, false)]
    public void A_transaction_reads_what_it_adds_behind_an_unfinished_record(Form form, bool hasAnother, bool rollsBack) => ForEachPart(form, 2, (host, whole, part) =>
    {
        var registry = RunUnit(host, form, isCovered: true, FileSharing.AllOther, "R", "W");
        var another = RunUnit(host, form, isCovered: false);
        Assert.Equal("00", Open(registry, FileOpenMode.IO, "R"));
        Assert.Equal("00", Open(registry, FileOpenMode.Extend, "W"));
        Assert.Null(registry.Transactions.Commit());   // a ROLLBACK leaves the files open
        if (hasAnother) Assert.Equal("00", Open(another, FileOpenMode.Extend));
        Die(host, part);
        Assert.Equal("00", Write(registry, "ADDED.....", form, "W"));
        Assert.Equal("FIRST.....", Read(registry, "R"));
        Assert.Equal("SECOND....", Read(registry, "R"));
        if (form is Form.Fixed or Form.Line) Assert.Equal(Encoding.Latin1.GetString(part).TrimEnd('\r', '\n'), Read(registry, "R").TrimEnd('\r'));
        Assert.Equal("ADDED.....", Read(registry, "R"));
        if (hasAnother) Assert.Equal("00", Write(another, "ANOTHER...", form));
        Assert.Null(rollsBack ? registry.Transactions.Rollback() : registry.Transactions.Commit());
        Assert.Equal("00", Write(registry, "BEHIND....", form, "W"));
        Assert.Equal("BEHIND....", Read(registry, "R"));
        Assert.Equal("10", Read(registry, "R"));
        registry.CloseAll();
        another.CloseAll();
        Assert.Null(registry.Transactions.Commit());
        string[] added = rollsBack ? ["BEHIND...."] : hasAnother ? ["ANOTHER...", "ADDED.....", "BEHIND...."] : ["ADDED.....", "BEHIND...."];
        Assert.Equal([.. whole, .. Ended(form, part), .. Written(form, added)], CompilationInputs.ReadShared(host));
    });

    /// <summary>A transaction replaces the content of a file that ends in an unfinished record: nothing of the old content is taken for a record of another program.</summary>
    [Fact]
    public void New_content_does_not_begin_with_an_unfinished_record_of_the_old() => ForEachPart(Form.Varying, 2, (host, _, part) =>
    {
        Die(host, part);
        var registry = RunUnit(host, Form.Varying, isCovered: true);
        Assert.Equal("00", Open(registry, FileOpenMode.Output));
        Assert.Equal("00", Write(registry, "ADDED.....", Form.Varying));
        registry.CloseAll();
        Assert.Null(registry.Transactions.Commit());
        Assert.Equal(Written(Form.Varying, "ADDED....."), CompilationInputs.ReadShared(host));
    });

    /// <summary>The power fails at each operation of a COMMIT whose record is shorter than the unfinished one that it takes the place of. What was cut off does not come back behind it.</summary>
    [Theory]
    [InlineData(FaultHostMedium.Fault.Power, 0)]
    [InlineData(FaultHostMedium.Fault.PowerKeepingData, 0)]
    [InlineData(FaultHostMedium.Fault.PowerKeepingSome, 1)]
    [InlineData(FaultHostMedium.Fault.PowerKeepingSome, 2)]
    [InlineData(FaultHostMedium.Fault.Die, 0)]
    public void A_power_failure_does_not_bring_the_unfinished_record_back(object fault, int seed)
    {
        bool hasFired = true;
        for (int at = 1; hasFired; at++)
            InAFile(host =>
            {
                File.WriteAllBytes(host, [.. Written(Form.Varying, Texts[0]), .. Last(Form.Varying)[..^1]]);
                var medium = new FaultHostMedium((FaultHostMedium.Fault)fault, at) { Seed = seed };
                var registry = Register(new FileRegistry { Medium = medium }, host, Form.Varying, isCovered: true, FileSharing.AllOther, []);
                bool isAnswered = false;
                try
                {
                    Assert.Equal("00", Open(registry, FileOpenMode.Extend));
                    Assert.Equal("00", Write(registry, "B", Form.Varying));
                    isAnswered = registry.Transactions.Commit() is null;
                    Assert.Equal("00", Write(registry, "C", Form.Varying));
                    registry.CloseAll();
                }
                catch (FaultHostMedium.Death) { }
                hasFired = medium.Fired;
                var next = RunUnit(host, Form.Varying, isCovered: false);
                Assert.Equal("00", Open(next, FileOpenMode.Input));
                var records = new List<string>();
                for (string record; (record = Read(next)).Length != 2; ) records.Add(record);
                Assert.Equal("10", next.Status("F"));
                next.CloseAll();
                Assert.Equal([Texts[0], .. new[] { "B", "C" }.Take(Math.Max(records.Count - 1, isAnswered ? 1 : 0))], records);
            });
    }

    /// <summary>A program dies in its COMMIT, and another one while it adds a record behind that. Whoever finishes the COMMIT puts its records where they are found, for each operation of it and a part
    /// of each length, and when the machine has failed too.</summary>
    [Theory]
    [InlineData(Form.Varying, FaultHostMedium.Fault.Die)]
    [InlineData(Form.VaryingWithTable, FaultHostMedium.Fault.Die)]
    [InlineData(Form.Varying, FaultHostMedium.Fault.Power)]
    [InlineData(Form.VaryingWithTable, FaultHostMedium.Fault.PowerKeepingData)]
    public void A_commit_that_is_finished_behind_an_unfinished_record_is_found(Form form, object fault)
    {
        byte[] last = Last(form);
        int finished = 0;
        foreach (int length in new[] { 1, 3, 4, 5, 8, 11, last.Length - 1 })
        {
            bool hasFired = true;
            for (int at = 1; hasFired; at++)
                InAFile(host =>
                {
                    File.WriteAllBytes(host, Written(form, Texts[0]));
                    var medium = new FaultHostMedium((FaultHostMedium.Fault)fault, at);
                    var registry = Register(new FileRegistry { Medium = medium }, host, form, isCovered: true, FileSharing.AllOther, []);
                    bool isAnswered = false;
                    try
                    {
                        Assert.Equal("00", Open(registry, FileOpenMode.Extend));
                        foreach (string text in Texts[1..3]) Assert.Equal("00", Write(registry, text, form));
                        isAnswered = registry.Transactions.Commit() is null;
                        registry.CloseAll();
                    }
                    catch (FaultHostMedium.Death) { }
                    hasFired = medium.Fired;
                    Die(host, last.AsSpan(0, length));
                    var next = RunUnit(host, form, isCovered: true);
                    Assert.Equal("00", Open(next, FileOpenMode.Extend));
                    Assert.Equal("00", Write(next, Texts[3], form));
                    Assert.Null(next.Transactions.Commit());
                    next.CloseAll();
                    bool isDecided = new FileInfo(host).Length > Written(form, Texts[0], Texts[3]).Length;
                    Assert.True(isDecided || !isAnswered, $"operation {at}, {length} bytes: the answered COMMIT is gone");
                    byte[] wanted = isDecided ? Written(form, Texts[..4]) : Written(form, Texts[0], Texts[3]);
                    Assert.Equal($"operation {at}, {length} bytes: {Convert.ToHexString(wanted)}", $"operation {at}, {length} bytes: {Convert.ToHexString(CompilationInputs.ReadShared(host))}");
                    if (isDecided && !isAnswered) finished++;
                });
        }
        Assert.NotEqual(0, finished);
    }

    /// <summary>A damaged length word with whole records behind it is the permanent error of the READ that meets it (§2023:9.1.13.6 GR1) and of an OPEN EXTEND, and the file stays as it is: for each
    /// of its bytes, every value.</summary>
    [Theory]
    [InlineData(0)]
    [InlineData(1)]
    [InlineData(2)]
    [InlineData(3)]
    public void A_damaged_length_with_records_behind_it_is_no_unfinished_record(int which) => InAFile(host =>
    {
        byte[] whole = Written(Form.Varying, Texts);
        int frame = whole.Length / Texts.Length, found = 0;
        for (int at = which * frame; at < (which * frame) + 4; at++)
            for (int value = 0; value < 256; value++)
            {
                byte[] bytes = [.. whole];
                bytes[at] = (byte)value;
                if (bytes[at] == whole[at]) continue;
                int records = Walk(bytes, out int stops);
                if (stops == bytes.Length || stops >= (Texts.Length - 1) * frame) continue;   // it leads to the end, or into the last record, and no whole one is behind it
                found++;
                File.WriteAllBytes(host, bytes);
                var registry = RunUnit(host, Form.Varying, isCovered: false, FileSharing.NoOther);   // nobody else can be writing, so nothing is waited for
                Assert.Equal(records == 0 ? "39" : "30", Open(registry, FileOpenMode.Extend));
                if (records > 0)
                {
                    Assert.Equal("00", Open(registry, FileOpenMode.Input));
                    for (int i = 0; i < records; i++) Assert.True(FileHarness.ReadNext(registry, "F", out _) is "00" or "04");
                    Assert.Equal("30", FileHarness.ReadNext(registry, "F", out _));
                    registry.CloseAll();
                }
                Assert.Equal(bytes, CompilationInputs.ReadShared(host));
            }
        Assert.True(found > 500, $"{found} damaged files say too little");
    });

    /// <summary>How many frames there are from the start of <paramref name="bytes"/>, and where the first thing stands that is none.</summary>
    private static int Walk(byte[] bytes, out int stops)
    {
        int count = 0;
        for (stops = 0; stops + 4 <= bytes.Length; count++)
        {
            uint word = BinaryPrimitives.ReadUInt32LittleEndian(bytes.AsSpan(stops));
            long end = stops + 4 + (long)word;
            if (word > int.MaxValue || end > bytes.Length) return count;   // no table either: its count would be text
            stops = (int)end;
        }
        return count;
    }

    private static void InAFile(Action<string> test)
    {
        string directory = ScratchDirectory.Create("unfinished-");
        EndOfTheRecords.Pause.Value = static _ => { };
        try { test(Path.Combine(directory, "f.dat")); }
        finally { ScratchDirectory.Remove(directory); }
    }

    /// <summary><paramref name="test"/> over a file of <paramref name="before"/> records for each part that there can be of one more.</summary>
    private static void ForEachPart(Form form, int before, Action<string, byte[], byte[]> test)
    {
        byte[] whole = before == 0 ? [] : Written(form, Texts[..before]), last = Last(form);
        for (int length = 1; length < last.Length; length++)
            InAFile(host =>
            {
                File.WriteAllBytes(host, whole);
                try { test(host, whole, last[..length]); }
                catch (Exception e) { throw new InvalidOperationException($"with {length} of {last.Length} bytes: {e.Message}", e); }
            });
    }
}
