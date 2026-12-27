// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ ONLY WHOLE RECORDS LEAVE A SEQUENTIAL CONNECTOR'S INPUT-OUTPUT AREAS, and they leave at the points the determination names
/// (docs/conformance/7/DOC-A.1-164.md): a run unit that dies at any point leaves a file whose last record is whole, a refused WRITE
/// leaves no part of its record, and the records that wait go out when the run unit waits or opens a file. Beside them the other end
/// of the rule: an OPEN EXTEND of a file that does not end after a whole record is refused, or ends its last line first.
/// </summary>
public sealed class WholeRecordWriterTests
{
    /// <summary>The three shapes of a sequential file: fixed-length records, length-framed records, text lines.</summary>
    public enum Shape { Fixed, Varying, Line }

    private const int Widest = 9000;

    private static void Register(FileRegistry reg, string name, string host, Shape shape, FileSharing? sharing = null)
    {
        reg.Registration.Register(name, host, shape == Shape.Fixed ? 700 : Widest, lineSequential: shape == Shape.Line, optional: false,
            varyMin: shape == Shape.Varying ? 1 : -1, varyMax: shape == Shape.Varying ? Widest : -1, edition: 2023);
        if (sharing is { } s) reg.Sharing.RegisterSharing(name, s, FileLockMode.Manual, multiple: false);
    }

    private static string Open(FileRegistry reg, string name, FileOpenMode mode)
    {
        reg.Open(name, mode, reg.HostPathOf(name), assignDynamic: false, page: null);
        return reg.Status(name);
    }

    private static string Write(FileRegistry reg, string name, string image, Shape shape) =>
        reg.WriteShared(name, TransferRecord.Undivided(image), shape == Shape.Fixed ? -1 : image.Length, FileRecordLock.None, FileRetryKind.None, 0, page: null);

    /// <summary>Records of seeded sizes: mostly far below an area (4,096 bytes), some larger than one.</summary>
    private static List<string> Records(Shape shape, int seed, int count)
    {
        var random = new Random(seed);
        var records = new List<string>();
        for (int i = 0; i < count; i++)
        {
            int length = shape == Shape.Fixed ? 700 : random.Next(8) == 0 ? random.Next(4000, Widest + 1) : random.Next(1, 900);
            records.Add(new string((char)('A' + i % 26), length));
        }
        return records;
    }

    /// <summary>The bytes the file holds after each whole record.</summary>
    private static List<long> Boundaries(Shape shape, IEnumerable<string> records)
    {
        var ends = new List<long> { 0 };
        foreach (string record in records)
            ends.Add(ends[^1] + record.Length + shape switch { Shape.Varying => 4, Shape.Line => Environment.NewLine.Length, _ => 0 });
        return ends;
    }

    public static TheoryData<Shape, int> Seeds()
    {
        var data = new TheoryData<Shape, int>();
        foreach (var shape in Enum.GetValues<Shape>())
            for (int seed = 1; seed <= 4; seed++) data.Add(shape, seed);
        return data;
    }

    /// <summary>The run unit dies at each write the host is given, in turn: the file ends after a whole record, and every record
    /// before it is there.</summary>
    [Theory]
    [MemberData(nameof(Seeds))]
    public void ADeathAtAnyWrite_LeavesWholeRecords(Shape shape, int seed)
    {
        var records = Records(shape, seed, 60);
        var ends = Boundaries(shape, records);
        string host = FileHarness.Tmp($"whole-{shape}-{seed}");
        try
        {
            for (int at = 2; ; at++)   // operation 1 creates the file
            {
                var medium = new FaultHostMedium(FaultHostMedium.Fault.Die, at);
                var reg = new FileRegistry { Medium = medium };
                Register(reg, "W", host, shape);
                try
                {
                    Assert.Equal("00", Open(reg, "W", FileOpenMode.Output));
                    foreach (string record in records) Assert.Equal("00", Write(reg, "W", record, shape));
                    reg.Close("W");
                }
                catch (FaultHostMedium.Death) { }
                Assert.Contains(new FileInfo(host).Length, ends);
                File.Delete(host);
                if (medium.Fired) continue;
                Assert.True(at > 8, "the writer handed the host too few writes for the case to mean anything");
                break;
            }
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>The run unit's own view of the same rule: after every WRITE the file ends at a record boundary.</summary>
    [Theory]
    [MemberData(nameof(Seeds))]
    public void AfterEveryWrite_TheFileEndsAfterAWholeRecord(Shape shape, int seed)
    {
        var records = Records(shape, seed + 100, 60);
        var ends = Boundaries(shape, records);
        string host = FileHarness.Tmp($"after-{shape}-{seed}");
        try
        {
            var reg = new FileRegistry();
            Register(reg, "W", host, shape);
            Assert.Equal("00", Open(reg, "W", FileOpenMode.Output));
            for (int i = 0; i < records.Count; i++)
            {
                Assert.Equal("00", Write(reg, "W", records[i], shape));
                long length = new FileInfo(host).Length;
                Assert.Contains(length, ends.Take(i + 2));
                Assert.True(ends[i + 1] - length < 4096, "a record as large as the area does not wait in it");
            }
            reg.Close("W");
            Assert.Equal(ends[^1], new FileInfo(host).Length);
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>§2023:14.9.51.4 GR12 releases the record of a SUCCESSFUL WRITE: a WRITE the host refuses ('30', in effect until the CLOSE,
    /// §2023:9.1.13.1) leaves no part of its record, and the records that were promised before it are in the file after the CLOSE, whose
    /// write the host takes.</summary>
    [Theory]
    [InlineData(Shape.Fixed)]
    [InlineData(Shape.Varying)]
    [InlineData(Shape.Line)]
    public void ARefusedWrite_KeepsTheRecordsBeforeIt_AndNoneOfItsOwn(Shape shape)
    {
        string host = FileHarness.Tmp($"refused-{shape}");
        try
        {
            var medium = new FaultHostMedium(FaultHostMedium.Fault.Refuse, 2);   // the first write
            var reg = new FileRegistry { Medium = medium };
            Register(reg, "W", host, shape);
            Assert.Equal("00", Open(reg, "W", FileOpenMode.Output));
            var kept = new List<string>();
            for (int i = 0; i < 12; i++)
            {
                string record = new((char)('A' + i), 700);
                if (Write(reg, "W", record, shape) == "00") kept.Add(record);
            }
            reg.Close("W");
            Assert.True(medium.Fired);
            Assert.Equal(5, kept.Count);   // the sixth fills the area of 4,096 bytes
            Assert.Equal(kept, ReadAll(host, shape));
        }
        finally { FileHarness.TryDelete(host); }
    }

    private static List<string> ReadAll(string host, Shape shape)
    {
        var reg = new FileRegistry();
        Register(reg, "R", host, shape);
        Assert.Equal("00", Open(reg, "R", FileOpenMode.Input));
        var records = new List<string>();
        while (FileHarness.ReadNext(reg, "R", out string image) == "00") records.Add(image.TrimEnd());
        Assert.Equal("10", reg.Status("R"));
        reg.Close("R");
        return records;
    }

    // ── The points at which waiting records go out ──────────────────────────────────────────────────────────────

    /// <summary>Another connector's OPEN and a CONTINUE AFTER: each sends the record that waits in the
    /// areas (an ACCEPT and the ends of a run unit are <c>WaitingRecordsHostTests</c>, in processes of their own).</summary>
    [Theory]
    [InlineData("open")]
    [InlineData("continue")]
    public void AWaitingRecord_GoesOutBeforeTheRunUnitWaitsOrOpensAFile(string point)
    {
        string host = FileHarness.Tmp($"wait-{point}"), other = FileHarness.Tmp($"wait-other-{point}");
        try
        {
            RunUnit.Run(_ =>
            {
                var reg = RunUnit.Current.Files;
                Register(reg, "W", host, Shape.Fixed);
                Register(reg, "O", other, Shape.Fixed);
                Assert.Equal("00", Open(reg, "W", FileOpenMode.Output));
                Assert.Equal("00", Write(reg, "W", new string('A', 700), Shape.Fixed));
                Assert.Equal(0, new FileInfo(host).Length);
                switch (point)
                {
                    case "open": Assert.Equal("00", Open(reg, "O", FileOpenMode.Output)); break;
                    case "continue":
                        CobolTiming.SuspensionObserver.Value = _ => Assert.Equal(700, new FileInfo(host).Length);
                        try { CobolTiming.ContinueAfter(1.0, FloatKind.Long, false); }
                        finally { CobolTiming.SuspensionObserver.Value = null; }
                        break;
                }
                Assert.Equal(700, new FileInfo(host).Length);
                Assert.Equal("00", Write(reg, "W", new string('B', 700), Shape.Fixed));
                reg.Close("W");
            });
            Assert.Equal([new string('A', 700), new string('B', 700)], ReadAll(host, Shape.Fixed));
        }
        finally { FileHarness.TryDelete(host); FileHarness.TryDelete(other); }
    }

    // ── OPEN EXTEND of a file that does not end after a whole record ────────────────────────────────────────────

    /// <summary>§2023:14.9.51.4 GR18: the first record written under EXTEND is the successor of the last record in the file. A file that
    /// ends in part of a record has none to succeed, so the OPEN is unsuccessful and the file keeps its bytes. A size that is no multiple of the
    /// fixed record length contradicts the described length: '39' (§2023:9.1.13.6 GR7). A RECORD VARYING file whose framing agrees with the
    /// description is damaged: '30' (GR1), as its READ answers.</summary>
    [Theory]
    [InlineData(Shape.Fixed, "39")]
    [InlineData(Shape.Varying, "30")]
    public void Extend_OfAFileThatEndsInsideARecord_IsUnsuccessful(Shape shape, string status)
    {
        string host = FileHarness.Tmp($"fraction-{shape}");
        try
        {
            var reg = new FileRegistry();
            Register(reg, "W", host, shape);
            Assert.Equal("00", Open(reg, "W", FileOpenMode.Output));
            for (int i = 0; i < 3; i++) Assert.Equal("00", Write(reg, "W", new string((char)('A' + i), 700), shape));
            reg.Close("W");
            byte[] whole = File.ReadAllBytes(host);
            foreach (int cut in new[] { 1, 3, 699 })
            {
                File.WriteAllBytes(host, whole[..^cut]);
                Assert.Equal(status, Open(reg, "W", FileOpenMode.Extend));
                Assert.Equal(whole[..^cut], File.ReadAllBytes(host));
            }
            File.WriteAllBytes(host, whole);
            Assert.Equal("00", Open(reg, "W", FileOpenMode.Extend));
            Assert.Equal("00", Write(reg, "W", new string('D', 700), shape));
            reg.Close("W");
            Assert.Equal(4, ReadAll(host, shape).Count);
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>What the records of <see cref="TheEndOfAVaryingFile_IsFoundWhateverTheRecordsHold"/> are made of: bytes that no length word looks like, and bytes
    /// that all look like one.</summary>
    public enum Payload { Text, Zeros, SmallNumbers, Random, Frames }

    /// <summary>A RECORD VARYING file longer than the tail an OPEN EXTEND reads: whatever the records hold, the file ends inside a record exactly when it was
    /// cut anywhere but after a whole one, at each of the last bytes in turn (§2023:14.9.51.4 GR18's "last record in the physical file").</summary>
    [Theory]
    [InlineData(Payload.Text)]
    [InlineData(Payload.Zeros)]
    [InlineData(Payload.SmallNumbers)]
    [InlineData(Payload.Random)]
    [InlineData(Payload.Frames)]
    public void TheEndOfAVaryingFile_IsFoundWhateverTheRecordsHold(Payload payload)
    {
        const int largest = 300;
        string host = FileHarness.Tmp($"tail-{payload}");
        try
        {
            var random = new Random(20261224);
            var ends = new HashSet<long> { 0 };
            using var bytes = new MemoryStream();
            while (bytes.Length < 150_000)
            {
                var record = new byte[random.Next(1, largest + 1)];
                for (int i = 0; i < record.Length; i++)
                    record[i] = payload switch
                    {
                        Payload.Text => (byte)('A' + i % 26),
                        Payload.Zeros => 0,
                        Payload.SmallNumbers => (byte)(i % 4 == 0 ? random.Next(256) : 0),
                        Payload.Random => (byte)random.Next(256),
                        _ => (byte)(i % 5 == 0 ? 1 : 0),   // whole frames of one byte
                    };
                bytes.Write(BitConverter.GetBytes(record.Length));
                bytes.Write(record);
                ends.Add(bytes.Length);
            }
            byte[] whole = bytes.ToArray();
            File.WriteAllBytes(host, whole);
            using var file = File.OpenHandle(host, FileMode.Open, FileAccess.ReadWrite, FileShare.ReadWrite);
            for (int length = whole.Length; length > whole.Length - 700; length--)
            {
                RandomAccess.SetLength(file, length);
                Assert.True(!ends.Contains(length) == RecordFraming.EndsInsideAFrame(host, largest), $"{length} of {whole.Length} bytes");
            }
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>The OPEN EXTEND of a large RECORD VARYING file asks about its end alone (the cost is the tail's): a length damaged in the middle does not
    /// refuse it, the record added is there, and the READ that meets the damage is the permanent error (§2023:9.1.13.6 GR1).</summary>
    [Fact]
    public void Extend_OfALargeVaryingFile_LooksAtItsEnd_AndTheReadMeetsTheDamageInTheMiddle()
    {
        string host = FileHarness.Tmp("middle");
        try
        {
            var reg = new FileRegistry();
            Register(reg, "W", host, Shape.Varying);
            Assert.Equal("00", Open(reg, "W", FileOpenMode.Output));
            for (int i = 0; i < 200; i++) Assert.Equal("00", Write(reg, "W", new string('A', 700), Shape.Varying));
            reg.Close("W");
            using (var file = File.OpenHandle(host, FileMode.Open, FileAccess.ReadWrite))
                RandomAccess.Write(file, [0xFF, 0xFF, 0xFF, 0x7E], 50 * 704);
            Assert.Equal("00", Open(reg, "W", FileOpenMode.Extend));
            Assert.Equal("00", Write(reg, "W", new string('B', 700), Shape.Varying));
            reg.Close("W");
            Assert.Equal("00", reg.Status("W"));
            Assert.Equal(201 * 704, new FileInfo(host).Length);
            Assert.Equal("00", Open(reg, "W", FileOpenMode.Input));
            for (int i = 0; i < 50; i++) Assert.Equal("00", FileHarness.ReadNext(reg, "W", out _));
            Assert.Equal("30", FileHarness.ReadNext(reg, "W", out _));
            reg.Close("W");
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>§2023:9.1.7.2: the characters after the last delimiter are a record. The first WRITE under EXTEND ends it, in every
    /// sharing mode; an EXTEND that writes nothing leaves the file as it was.</summary>
    [Theory]
    [InlineData(null)]
    [InlineData(FileSharing.ReadOnly)]
    [InlineData(FileSharing.AllOther)]
    public void Extend_EndsTheLastLine_BeforeTheFirstRecord(FileSharing? sharing)
    {
        string host = FileHarness.Tmp($"open-line-{sharing}");
        try
        {
            File.WriteAllText(host, "ONE\nTWO", Encoding.Latin1);
            var reg = new FileRegistry();
            Register(reg, "W", host, Shape.Line, sharing);
            Assert.Equal("00", Open(reg, "W", FileOpenMode.Extend));
            reg.Close("W");
            Assert.Equal("ONE\nTWO", File.ReadAllText(host));

            Assert.Equal("00", Open(reg, "W", FileOpenMode.Extend));
            Assert.Equal("00", Write(reg, "W", "THREE", Shape.Line));
            Assert.Equal("00", Write(reg, "W", "FOUR", Shape.Line));
            reg.Close("W");
            Assert.Equal(["ONE", "TWO", "THREE", "FOUR"], File.ReadAllLines(host));

            Assert.Equal("00", Open(reg, "W", FileOpenMode.Extend));
            Assert.Equal("00", Write(reg, "W", "FIVE", Shape.Line));
            reg.Close("W");
            Assert.Equal(["ONE", "TWO", "THREE", "FOUR", "FIVE"], File.ReadAllLines(host));
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>A ROLLBACK takes the added delimiter away with the record it was written for, so the next WRITE ends the line again.</summary>
    [Fact]
    public void ARollback_LeavesTheLastLineOpen_AndTheNextWriteEndsIt()
    {
        string host = FileHarness.Tmp("open-line-rollback");
        try
        {
            File.WriteAllText(host, "ONE\nTWO", Encoding.Latin1);
            var reg = new FileRegistry();
            Register(reg, "W", host, Shape.Line);
            reg.Transactions.RegisterCommitControl("W");
            Assert.Equal("00", Open(reg, "W", FileOpenMode.Extend));
            Assert.Null(reg.Transactions.Commit());
            Assert.Equal("00", Write(reg, "W", "THREE", Shape.Line));
            Assert.Null(reg.Transactions.Rollback());
            Assert.Equal(7, new FileInfo(host).Length);
            Assert.Equal("00", Write(reg, "W", "FOUR", Shape.Line));
            reg.Close("W");
            Assert.Null(reg.Transactions.Commit());
            Assert.Equal(["ONE", "TWO", "FOUR"], File.ReadAllLines(host));
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>A symbolic link names the physical file at its end (§2023:14.9.51.4 GR18 speaks of that file's last record): the length that decides
    /// whether the file ends in a fraction is the file's, not the link's.</summary>
    [Theory]
    [InlineData(1400, "00")]
    [InlineData(1409, "39")]
    public void AnExtendThroughASymbolicLink_MeasuresTheFileItNames(int length, string status)
    {
        string host = FileHarness.Tmp("linked"), link = host + ".link";
        try
        {
            File.WriteAllBytes(host, new byte[length]);
            File.CreateSymbolicLink(link, host);
            var reg = new FileRegistry();
            Register(reg, "W", link, Shape.Fixed);
            Assert.Equal(status, Open(reg, "W", FileOpenMode.Extend));
            if (status != "00") return;
            Assert.Equal("00", Write(reg, "W", new string('A', 700), Shape.Fixed));
            reg.Close("W");
            Assert.Equal(2100, new FileInfo(host).Length);
        }
        finally { FileHarness.TryDelete(link); FileHarness.TryDelete(host); }
    }

    // ── A record that is not whole, on every statement that reads ───────────────────────────────────────────────

    /// <summary>§2023:9.1.13.4 GR1 gives '10' where "no next or prior logical record exists"; bytes that begin a record and do not finish it
    /// are the permanent error, '30' (§2023:9.1.13.6 GR1), for a READ in INPUT and I-O and for a START LAST.</summary>
    [Theory]
    [InlineData(FileOpenMode.Input, 5)]
    [InlineData(FileOpenMode.IO, 5)]
    [InlineData(FileOpenMode.Input, 702)]   // two bytes of the length word are left
    public void ARecordThatIsNotWhole_IsThePermanentError(FileOpenMode mode, int cut)
    {
        string host = FileHarness.Tmp($"torn-{mode}-{cut}");
        try
        {
            var reg = new FileRegistry();
            Register(reg, "V", host, Shape.Varying);
            Assert.Equal("00", Open(reg, "V", FileOpenMode.Output));
            for (int i = 0; i < 3; i++) Assert.Equal("00", Write(reg, "V", new string((char)('A' + i), 700), Shape.Varying));
            reg.Close("V");
            File.WriteAllBytes(host, File.ReadAllBytes(host)[..^cut]);

            Assert.Equal("00", Open(reg, "V", mode));
            Assert.Equal("00", FileHarness.ReadNext(reg, "V", out _));
            Assert.Equal("00", FileHarness.ReadNext(reg, "V", out string second));
            Assert.Equal(new string('B', 700), second.TrimEnd());
            Assert.Equal("30", FileHarness.ReadNext(reg, "V", out _));
            reg.Close("V");
            Assert.Equal("00", Open(reg, "V", mode));
            Assert.Equal("30", reg.StartFirstLast("V", last: true));
            reg.Close("V");
            Assert.Equal("00", reg.Status("V"));
        }
        finally { FileHarness.TryDelete(host); }
    }
}
