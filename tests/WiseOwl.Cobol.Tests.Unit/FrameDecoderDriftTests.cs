// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Buffers.Binary;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Tests.Shared;
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.CSharp.Syntax;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A FRAMED RECORD IS DECODED IN ONE PLACE — RecordFraming.ReadFrame — SO EVERY READER OF A RECORD VARYING SEQUENTIAL
/// FILE OR A KEYED STORE AGREES ON WHICH RECORDS THE FILE HOLDS (kb/Work PB2754).
/// <para><b>The derivation.</b> The frame is the §2023:9.1.7.2 information "the implementor may add to the record on the
/// physical storage medium (such as record length headers)", so what a damaged frame means is the implementor's to
/// decide — but it is decided ONCE. The frame grammar (the length word, the gap tag, bit 31's extent flag, the extent
/// table, the payload) was decoded in four places, two of them through a parallel decoder over Latin-1 characters,
/// and the copies already disagreed: a torn last frame was delivered by the forward READ as one more record while the
/// record count and the backward-READ index (<c>RecordFraming.CountFrames</c>, <c>FrameIndex</c>) ended the data before it; a gap word
/// after a valid frame was a zero-length record to the index and an <see cref="OutOfMemoryException"/> to the READ;
/// a huge extent-table count allocated its table before a single byte was read.</para>
/// <para><b>So the guard is the shape, measured three ways:</b> the frame word's constant (bit 31's extent flag) is
/// spelled, and the word decoded, only by the one decoder and the one encoder; every frame reader reaches the decoder;
/// and on every damaged shape the readers stop at the same frame. (The gap tag went with the whole-store image, kb/Work
/// PB3335: a keyed store's empty slot is no entry of its tree, so no medium carries a gap any longer.)</para>
/// </summary>
public sealed class FrameDecoderDriftTests
{
    /// <summary>The members allowed to spell the frame word's constant or decode a little-endian 32-bit word: the
    /// one decoder (and the table it reads) and the one encoder.</summary>
    private static readonly HashSet<string> FrameWordHomes = new(StringComparer.Ordinal)
    {
        "ReadFrame", "ReadExtentTable", "EncodeFrameHead",
    };

    /// <summary>The OWN field decoders of the two other formats, by file and member. The paged keyed store's
    /// (docs/rearchitecture/DESIGN-runtime-library.md 2.2.1.4; kb/Work PB3331, PB3332): the page header's <c>self</c>,
    /// <c>next</c> and checksum, a POINTER's page number, and a B+ tree LEAF entry's value length and overflow reference's
    /// total length. The sequential transaction journal's (2.2.2.4; kb/Work PB3340): its record header's format word and
    /// checksum, and each unit's checksum. They are other FORMATS' fixed fields, not a frame word: a frame the paged store
    /// carries in a leaf value is decoded by <c>RecordFraming.ReadFrame</c> like every other (kb/Work PB3333), and the journal
    /// carries record images as bytes, never frames. Each home must still exist, so a moved or deleted one (PB3332 deleted the
    /// interim LEDGER and FREE payloads' two) is a red here rather than a silently widened exemption.</summary>
    private static readonly HashSet<(string File, string Member)> PageLayoutHomes =
    [
        ("PageHeader.cs", "Decode"),
        ("PageHeader.cs", "ChecksumHolds"),
        ("PagePointer.cs", "Read"),
        ("BTreeNodeCodec.cs", "Decode"),
        ("SequentialJournal.cs", "ReadRecord"),
        ("SequentialJournal.cs", "Whole"),
    ];

    /// <summary>Every member that reads frames, by file — the selector's population, so the reach test measures
    /// something only while it still finds them (feedback_measure_the_selectors_complement). A member a file declares
    /// in more than one type is named <c>Type.Method</c>.</summary>
    private static readonly (string File, string[] Methods)[] FrameReaders =
    [
        ("RecordFraming.cs", ["DecodeFrame", "CountFrames", "StreamFramingParses"]),
        ("FrameIndex.cs", ["Extend", "BuildWindow"]),
        ("RecordCodec.cs", ["VaryingRecordCodec.ReadPhysicalRecord"]),
    ];

    private static IEnumerable<(string File, string Source)> IoSources() =>
        Directory.GetFiles(TestRepo.Src("WiseOwl.Cobol.Runtime", "IO"), "*.cs", SearchOption.AllDirectories)
            .Order(StringComparer.Ordinal)
            .Select(f => (Path.GetFileName(f), File.ReadAllText(f)));

    private static IEnumerable<MethodDeclarationSyntax> Methods(string source) =>
        CSharpSyntaxTree.ParseText(source).GetRoot().DescendantNodes().OfType<MethodDeclarationSyntax>();

    [Fact]
    public void TheFrameWord_IsSpelledOnlyByTheOneDecoderAndTheOneEncoder()
    {
        var offenders = new List<string>();
        int homesSeen = 0;
        var pageHomesSeen = new HashSet<(string, string)>();
        foreach (var (file, source) in IoSources())
        {
            var root = CSharpSyntaxTree.ParseText(source).GetRoot();
            foreach (var node in root.DescendantNodes())
            {
                bool spellsWord = node is IdentifierNameSyntax { Identifier.Text: "ExtentFlag" };
                bool decodesWord = node is InvocationExpressionSyntax
                {
                    Expression: MemberAccessExpressionSyntax { Name.Identifier.Text: "ReadUInt32LittleEndian" },
                };
                if (!spellsWord && !decodesWord) continue;
                string? member = node.Ancestors().OfType<MethodDeclarationSyntax>().FirstOrDefault()?.Identifier.Text;
                if (member is not null && FrameWordHomes.Contains(member)) { homesSeen++; continue; }
                if (decodesWord && member is not null && PageLayoutHomes.Contains((file, member)))
                {
                    pageHomesSeen.Add((file, member));
                    continue;
                }
                int line = node.GetLocation().GetLineSpan().StartLinePosition.Line + 1;
                offenders.Add($"{file}:{line} ({member ?? "outside a method"}): {node}");
            }
        }

        Assert.True(homesSeen >= 4, $"The sweep found the frame word in only {homesSeen} places inside its homes — "
            + "the decoder or the encoder moved, and this test no longer measures anything.");
        Assert.True(pageHomesSeen.SetEquals(PageLayoutHomes), "A paged-store field decoder named in "
            + $"{nameof(PageLayoutHomes)} no longer decodes a 32-bit word: "
            + string.Join(", ", PageLayoutHomes.Except(pageHomesSeen)) + " — remove it from the list.");
        Assert.True(offenders.Count == 0,
            "The frame word is decoded or spelled outside RecordFraming.ReadFrame / EncodeFrameHead (kb/Work PB2754). "
            + "A second decoder is a second answer to what a gap and a torn tail are — call ReadFrame through an "
            + "IFrameMedium instead:\n  " + string.Join("\n  ", offenders));
    }

    [Fact]
    public void EveryFrameReader_ReachesTheOneDecoder()
    {
        var sources = IoSources().ToDictionary(s => s.File, s => s.Source, StringComparer.Ordinal);
        var missing = new List<string>();
        foreach (var (file, methods) in FrameReaders)
        {
            Assert.True(sources.ContainsKey(file), $"The frame reader file {file} moved; update {nameof(FrameReaders)}.");
            var declared = Methods(sources[file]).ToList();
            foreach (string name in methods)
            {
                // "Type.Method" names the override of one record form among its siblings (RecordCodec.cs, kb/Work PB2306).
                string[] parts = name.Split('.');
                var method = declared.SingleOrDefault(m => m.Identifier.Text == parts[^1]
                    && (parts.Length == 1 || m.Parent is TypeDeclarationSyntax { Identifier.Text: var type } && type == parts[0]));
                Assert.True(method is not null, $"{file} no longer declares the frame reader {name}; update {nameof(FrameReaders)}.");
                bool reaches = method!.DescendantNodes().OfType<InvocationExpressionSyntax>().Any(i => i.Expression switch
                {
                    MemberAccessExpressionSyntax m => m.Name.Identifier.Text is "ReadFrame" or "ReadStreamFrame",
                    IdentifierNameSyntax id => id.Identifier.Text is "ReadFrame" or "ReadStreamFrame",
                    _ => false,
                });
                if (!reaches) missing.Add($"{file}: {name}");
            }
        }
        Assert.True(missing.Count == 0,
            "A frame reader decodes frames without RecordFraming.ReadFrame (kb/Work PB2754):\n  " + string.Join("\n  ", missing));
    }

    // ── every reader stops at the same frame ─────────────────────────────────────────────────────────────────

    /// <summary>The ways a framed file's data can end inside a frame or hold a head this writer cannot produce.</summary>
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
        var index = new FrameIndex(stride);
        var starts = new List<long>();
        for (long ordinal = 1; index.TryStartOf(fs, ordinal, out long start); ordinal++) starts.Add(start);
        return starts;
    }

    private static readonly byte[] TwoRecords = [.. Frame("HELLO"), .. Frame("WORLD!")];

    public static TheoryData<Damage> Damages() => new(Enum.GetValues<Damage>());

    [Theory]
    [MemberData(nameof(Damages))]
    public void EveryReader_EndsTheDataAtTheSameFrame(Damage damage)
    {
        string host = FileHarness.Tmp($"pb2754-{damage}");
        try
        {
            File.WriteAllBytes(host, [.. TwoRecords, .. Damaged(damage)]);

            // The OPEN's framing check reads the first frame, which is whole.
            Assert.True(RecordFraming.StreamFramingParses(host));

            // The record count and the backward-READ index.
            using (var fs = File.OpenRead(host))
            {
                Assert.Equal(2, RecordFraming.CountFrames(fs));
                Assert.Equal([0L, 9L], IndexedStarts(fs));
            }

            // The forward READ delivers the same two records and then the end of the data.
            var c = new SequentialConnector(host, 20, lineSequential: false, varyMin: 1, varyMax: 20);
            Assert.Equal("00", c.Open(FileOpenMode.Input));
            Assert.True(c.Read(previous: false, out string first));
            Assert.Equal("HELLO", first.TrimEnd());   // the record area is 20 characters wide
            Assert.True(c.Read(previous: false, out string second));
            Assert.Equal("WORLD!", second.TrimEnd());
            Assert.False(c.Read(previous: false, out _));
            Assert.Equal("10", c.Status);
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
            // A file shorter than one length word states nothing (the torn word); every other damaged first frame is
            // the decoder's End, which the OPEN answers '39' (§2023:9.1.13.6 GR7).
            Assert.Equal(damage == Damage.TornWord, RecordFraming.StreamFramingParses(host));
            using var fs = File.OpenRead(host);
            Assert.Equal(0, RecordFraming.CountFrames(fs));
            Assert.Empty(IndexedStarts(fs));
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

    /// <summary>A stream that counts how often its length is asked — on a file handle that admits other writers
    /// (every <c>HostFile.OpenAuxiliary</c> handle) each ask is an uncached operating-environment query.</summary>
    private sealed class LengthCountingStream(byte[] bytes) : MemoryStream(bytes, writable: false)
    {
        public int LengthQueries { get; private set; }

        public override long Length { get { LengthQueries++; return base.Length; } }
    }

    /// <summary>One frame carrying a one-component extent table: the length word with bit 31, the count, one
    /// (fixed-run offset, length) pair, then the payload.</summary>
    private static byte[] TableFrame(string payload) =>
        [.. Word(0x80000000u | (uint)payload.Length), .. Word(1), .. Word(0), .. Word((uint)payload.Length),
         .. System.Text.Encoding.Latin1.GetBytes(payload)];

    [Fact]
    public void TheFrameWalk_AsksTheStreamLengthOnce_NotPerFrame()
    {
        // kb/Work PB2754 review R1-1: the decoder asked Holds(payload) and the stream medium's TakePayload asked it
        // again, and a table frame asked a third time — each a length query, so the O(file) walk of the record
        // count, REVERSED and the first READ PREVIOUS paid 2-3 queries per frame. The walk now snapshots the length.
        const int Frames = 50;
        var bytes = new List<byte>();
        for (int k = 0; k < Frames; k++) bytes.AddRange(k % 2 == 0 ? Frame($"R{k:D3}") : TableFrame($"T{k:D3}"));
        using var fs = new LengthCountingStream([.. bytes]);

        Assert.Equal(Frames, RecordFraming.CountFrames(fs));
        Assert.Equal(1, fs.LengthQueries);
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
