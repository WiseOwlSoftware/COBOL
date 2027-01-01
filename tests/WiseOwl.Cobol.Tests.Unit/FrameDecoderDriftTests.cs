// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Sharing;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A FRAMED RECORD IS DECODED IN ONE PLACE — RecordFraming.ReadFrame — SO EVERY READER OF A RECORD VARYING SEQUENTIAL
/// FILE OR A KEYED STORE AGREES ON WHICH RECORDS THE FILE HOLDS.
/// <para><b>The derivation.</b> The frame is the §2023:9.1.7.2 information "the implementor may add to the record on the
/// physical storage medium (such as record length headers)", so what a damaged frame means is the implementor's to
/// decide — but it is decided ONCE. The frame grammar (the length word, the gap tag, bit 31's extent flag, the extent
/// table, the payload) was decoded in four places, two of them through a parallel decoder over Latin-1 characters,
/// and the copies already disagreed: a torn last frame was delivered by the forward READ as one more record while the
/// record count and the backward-READ index (<c>RecordFraming.CountFrames</c>, <c>FrameIndex</c>) ended the data before it; a gap word
/// after a valid frame was a zero-length record to the index and an <see cref="OutOfMemoryException"/> to the READ;
/// a huge extent-table count allocated its table before a single byte was read.</para>
/// <para><b>So the guard is the agreement:</b> on every damaged shape the readers stop at the same frame. (No medium carries a gap tag: a keyed store's empty
/// slot is no entry of its tree.)</para>
/// </summary>
public sealed class FrameDecoderDriftTests
{
    // ── every reader stops at the same frame ─────────────────────────────────────────────────────────────────

    /// <summary>The ways a framed file's data can end inside a frame, which a writer that dies leaves (the first three), or hold a head that no writer produces.</summary>
    public enum Damage
    {
        /// <summary>A length word naming more payload than the file holds.</summary>
        TornPayload,

        /// <summary>A length word cut short.</summary>
        TornWord,

        /// <summary>An extent table whose components the file ends inside.</summary>
        TornTable,

        /// <summary>The word 0xFFFFFFFF — the deleted whole-store format's gap tag, which no writer writes — followed by
        /// a valid frame: bit 31 and a payload no file holds.</summary>
        GapWord,

        /// <summary>An extent-table count no file can hold.</summary>
        HugeTableCount,

        /// <summary>A length word of nearly 2^31 bytes (not the gap tag).</summary>
        HugePayload,

        /// <summary>A table component of negative length.</summary>
        NegativeComponent,
    }

    /// <summary>Whether a writer that died can have left it: then the data ends before it, and else the file is damaged.</summary>
    private static bool IsUnfinished(Damage damage) => damage is Damage.TornPayload or Damage.TornWord or Damage.TornTable;

    private static readonly RecordForm Form = new(RecordFormKind.Framed, 20) { Smallest = 1 };

    private static byte[] Word(uint w)
    {
        var b = new byte[4];
        BinaryPrimitives.WriteUInt32LittleEndian(b, w);
        return b;
    }

    private static byte[] Frame(string payload) => [.. Word((uint)payload.Length), .. System.Text.Encoding.Latin1.GetBytes(payload)];

    private static byte[] Damaged(Damage damage) => damage switch
    {
        Damage.TornPayload => [.. Word(10), .. "PART"u8],
        Damage.TornWord => [0x05, 0x00],
        Damage.TornTable => [.. Word(0x80000003), .. Word(2), .. Word(0), .. Word(1)],
        Damage.GapWord => [.. Word(0xFFFFFFFF), .. Frame("AFTER")],
        Damage.HugeTableCount => [.. Word(0x80000003), .. Word(0x7FFFFFF0), .. "ABC"u8],
        Damage.HugePayload => [.. Word(0x7FFFFFF0), .. "ABC"u8],
        Damage.NegativeComponent => [.. Word(0x80000003), .. Word(1), .. Word(0), .. Word(0xFFFFFFFF), .. "ABC"u8],
        _ => throw new ArgumentOutOfRangeException(nameof(damage)),
    };

    /// <summary>Every frame start the backward-READ index answers, in order (ordinal 1 first), until it reports no
    /// such record.</summary>
    internal static List<long> IndexedStarts(Stream fs, int stride = FrameIndex.DefaultStride)
    {
        var index = new FrameIndex(stride, Form);
        var starts = new List<long>();
        for (long ordinal = 1; index.TryStartOf(fs, ordinal, out long start); ordinal++) starts.Add(start);
        return starts;
    }

    private static readonly byte[] TwoRecords = [.. Frame("HELLO"), .. Frame("WORLD!")];

    public static TheoryData<Damage> Damages() => new(Enum.GetValues<Damage>());

    [Theory]
    [MemberData(nameof(Damages))]
    public void EveryReader_StopsAfterTheSameRecords(Damage damage)
    {
        string host = FileHarness.Tmp($"pb2754-{damage}");
        try
        {
            File.WriteAllBytes(host, [.. TwoRecords, .. Damaged(damage)]);

            // The OPEN's framing check reads the first frame, which is whole.
            Assert.True(RecordFraming.StreamFramingParses(host, Form));

            // The record count and the backward-READ index.
            using (var fs = File.OpenRead(host))
            {
                Assert.Equal(2, RecordFraming.CountFrames(fs, 0, TwoRecords.Length));
                var index = new FrameIndex(form: Form);
                if (IsUnfinished(damage)) Assert.Equal(2, RecordFraming.CountFrames(fs, form: Form));
                else Assert.Throws<TornRecordException>(() => RecordFraming.CountFrames(fs, form: Form));
                Assert.True(index.TryStartOf(fs, 1, out long firstStart) && firstStart == 0);
                Assert.True(index.TryStartOf(fs, 2, out long secondStart) && secondStart == 9);
                if (IsUnfinished(damage)) Assert.False(index.TryStartOf(fs, 3, out _));
                else Assert.Throws<TornRecordException>(() => index.TryStartOf(fs, 3, out _));
            }

            // The records of an OPEN EXTEND follow the last one of the file (§2023:14.9.51.4 GR18). A damaged file has none.
            Assert.Equal(IsUnfinished(damage) ? (TwoRecords.Length, new FileInfo(host).Length) : null, RecordFraming.EndOfTheRecords(host, Form));

            // The forward READ delivers the same two records, and then the end of the file (§2023:9.1.13.4 GR1: '10' where "no
            // next or prior logical record exists in the physical file") or the permanent error.
            var c = new SequentialConnector(host, 20, lineSequential: false, varyMin: 1, varyMax: 20);
            Assert.Equal("00", c.Open(FileOpenMode.Input));
            Assert.True(c.Read(previous: false, out string first));
            Assert.Equal("HELLO", first.TrimEnd());   // the record area is 20 characters wide
            Assert.True(c.Read(previous: false, out string second));
            Assert.Equal("WORLD!", second.TrimEnd());
            Assert.False(c.Read(previous: false, out _));
            Assert.Equal(IsUnfinished(damage) ? "10" : "30", c.Status);
            Assert.Equal("00", c.Close());
        }
        finally { FileHarness.TryDelete(host); }
    }

    [Theory]
    [MemberData(nameof(Damages))]
    public void ADamagedFirstFrame_IsNotAFramedFile(Damage damage)
    {
        string host = FileHarness.Tmp($"pb2754-first-{damage}");
        try
        {
            File.WriteAllBytes(host, Damaged(damage));
            // A file whose first writer died in its first record has none; any other first frame is no frame, which the OPEN answers '39' (§2023:9.1.13.6 GR7).
            Assert.Equal(IsUnfinished(damage), RecordFraming.StreamFramingParses(host, Form));
            using var fs = File.OpenRead(host);
            if (IsUnfinished(damage))
            {
                Assert.Equal(0, RecordFraming.CountFrames(fs, form: Form));
                Assert.Empty(IndexedStarts(fs));
                return;
            }
            Assert.Throws<TornRecordException>(() => RecordFraming.CountFrames(fs, form: Form));
            Assert.Throws<TornRecordException>(() => IndexedStarts(fs));
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>A keyed store engine's leaf value is exactly one frame (<see cref="RecordFraming.DecodeFrame"/>, the one
    /// decoder): a whole frame decodes; every damaged shape, and a whole frame with a byte after it, is not a value this
    /// writer produces — null, which the reader answers as the torn page it is ('30', §2023:9.1.13.6 GR1).</summary>
    [Theory]
    [MemberData(nameof(Damages))]
    public void ALeafValue_IsExactlyOneFrame(Damage damage)
    {
        Assert.Equal("HELLO", RecordFraming.DecodeFrame(Frame("HELLO"), ordinalSlots: 0, codeSet: null)?.Image);
        Assert.Null(RecordFraming.DecodeFrame([.. Frame("HELLO"), 0x00], ordinalSlots: 0, codeSet: null));
        Assert.Null(RecordFraming.DecodeFrame(Damaged(damage), ordinalSlots: 0, codeSet: null));
    }

    [Fact]
    public void TheFrameWalk_ReadsTheFileAsItStoodWhenTheWalkBegan()
    {
        // The snapshot's other face: bytes appended after the walk began lie past its end, so the walk ends where
        // the file ended when it started, as it does at an append still in progress.
        using var fs = new MemoryStream();
        fs.Write(Frame("HELLO"));
        fs.Position = 0;
        var walk = new RecordFraming.StreamMedium(fs);
        long at = fs.Position;
        fs.Seek(0, SeekOrigin.End);
        fs.Write(Frame("LATER"));
        fs.Position = at;

        Assert.True(RecordFraming.ReadStreamFrame(ref walk, out FrameHead first));
        Assert.Equal(5, first.PayloadLength);
        Assert.False(RecordFraming.ReadStreamFrame(ref walk, out _));
        Assert.Equal(9, fs.Position);   // the appended frame's head was not read
    }
}
