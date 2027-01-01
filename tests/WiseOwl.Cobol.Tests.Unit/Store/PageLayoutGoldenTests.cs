// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;
using System.Text;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Tests.Shared;
using Microsoft.Win32.SafeHandles;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>
/// ⛔ THE PAGED STORE'S BYTES ARE THE LAYOUT OF docs/rearchitecture/DESIGN-runtime-library.md §2.2.1.4, AND EVERY PAGE
/// IS VERIFIED BY ITS CHECKSUM, ITS SELF AND ITS STAMP (2.2.1.6 R3). The expected bytes below are read
/// off the design's PAGE and META tables, offset by offset, never off the encoder: an empty relative store and an empty
/// two-key indexed store (a meta page, a page of zeros and the log's first segment), the checksum detecting one flipped bit anywhere in every page kind,
/// <c>self</c> catching a page read from the wrong offset and the stamp catching an older version of a page.
/// </summary>
public sealed class PageLayoutGoldenTests
{
    /// <summary>The CRC-32C check value of the nine ASCII digits — the standard test vector of the Castagnoli polynomial
    /// (RFC 3720 §B.4's polynomial; the "check" value 0xE3069283 of the CRC catalogue).</summary>
    [Fact]
    public void Crc32C_of_the_check_string_is_the_catalogued_value() =>
        Assert.Equal(0xE3069283u, PageHeader.Crc32C("123456789"u8));

    /// <summary>The pages of an empty store: the first meta, the second slot with nothing in it, and the log's first segment.</summary>
    private const int EmptyStorePages = 6;

    private static byte[] AssertEmptyStore(MemoryPageMedium medium)
    {
        Assert.Equal(EmptyStorePages * (long)PageHeader.PageSize, medium.Length);
        Assert.True(medium.Snapshot(1).AsSpan().IndexOfAnyExcept((byte)0) < 0, "the second slot has no meta yet");
        var page = medium.Snapshot(0);
        AssertHeader(page, PageKind.Meta, self: 0, generation: 1);
        return page;
    }

    [Fact]
    public void An_empty_relative_store_has_the_design_layout()
    {
        var page = AssertEmptyStore(StoreKit.NewStore().Medium);
        AssertMetaFixedPart(page, organization: 'R', recordType: 'F', min: 80, max: 80, keys: 0);
        Assert.True(page.AsSpan(MetaPage.KeysOffset).IndexOfAnyExcept((byte)0) < 0, "no key descriptor and nothing after it");
    }

    [Fact]
    public void An_empty_two_key_indexed_store_records_both_descriptors_and_the_alternate_root()
    {
        var medium = new MemoryPageMedium();
        Assert.Equal(StoreStatus.Ok, PagedFile.Create(medium.Open("A"), StoreKind.Of(StoreKit.TwoKeyIndexed), coherent: true, StoreOrders.RecordNumbers, out _, out _));
        var page = AssertEmptyStore(medium);
        AssertMetaFixedPart(page, organization: 'I', recordType: 'V', min: 10, max: 120, keys: 2);
        // From the end of the log's table: the prime key's descriptor (the whole-store header's encoding), then the alternate key's
        // descriptor followed by the POINTER to its tree (empty: 12 zero bytes).
        var expected = new MemoryStream();
        MetaPage.WriteKeyDescriptor(expected, StoreKit.TwoKeyIndexed.Keys[0]);
        MetaPage.WriteKeyDescriptor(expected, StoreKit.TwoKeyIndexed.Keys[1]);
        expected.Write(new byte[PagePointer.Bytes]);
        var keys = expected.ToArray();
        // The descriptor bytes themselves, read off the encoding: segment count 1, offset 0, length 8, no duplicates,
        // no SUPPRESS value (biased count 0), an empty collation fingerprint.
        Assert.Equal(new byte[] { 1, 0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, keys[..18]);
        Assert.Equal(keys, page.AsSpan(MetaPage.KeysOffset, keys.Length).ToArray());
        Assert.True(page.AsSpan(MetaPage.KeysOffset + keys.Length).IndexOfAnyExcept((byte)0) < 0);
        var decoded = MetaPage.Decode(page, 0)!;
        Assert.Equal(StoreKit.TwoKeyIndexed.Keys.Count, decoded.Kind.RequireAttributes().Keys.Count);
        Assert.False(decoded.Kind.RequireAttributes().Conflicts(StoreKit.TwoKeyIndexed));
        Assert.Equal([PagePointer.None], decoded.AlternateRoots);
    }

    /// <summary>A meta with every field set comes back from its page as it was: 16 segments, six roots and lists, and the log's place.</summary>
    [Fact]
    public void A_meta_page_gives_back_every_field_it_was_written_with()
    {
        var segments = Enumerable.Range(0, StatementLog.MaxSegments).Select(i => new LogSegment((uint)(100 * i + 7), (uint)(4 << i))).ToArray();
        PagePointer At(uint n) => new(n, n * 1_000_003ul);
        var meta = new MetaPage(StoreKind.Of(StoreKit.TwoKeyIndexed), Guid.Parse("00112233-4455-6677-8899-aabbccddeeff"), Generation: 1ul << 40, PageCount: 0xFFFF_FFFF,
            ReleaseMint: 1ul << 50, TransactionMint: 77, At(11), At(12), At(13), At(14), At(15), At(16),
            new LogState(segments, Held: 3, new LogPosition(Segment: 2, Offset: 48, Next: 1ul << 33, Chain: 0xDEADBEEF), Lead: 0x12345678), [At(18)],
            Content: 19, ContentMint: 21, NewContent: At(22), Dropped: At(23));
        var back = MetaPage.Decode(meta.Encode(1), 1)!;
        Assert.Equal(segments, back.Log.Segments);
        Assert.Equal(meta.AlternateRoots, back.AlternateRoots);
        Assert.False(back.Kind.RequireAttributes().Conflicts(StoreKit.TwoKeyIndexed));
        Assert.Equal(meta with { Kind = back.Kind, AlternateRoots = back.AlternateRoots, Log = back.Log }, back);
        Assert.Equal((meta.Log.Held, meta.Log.Start, meta.Log.Lead), (back.Log.Held, back.Log.Start, back.Log.Lead));
        Assert.Null(MetaPage.Decode(meta.Encode(1), 0));
    }

    /// <summary>The checksum covers every byte but its own four, so ONE flipped bit anywhere else in a page of any kind
    /// fails it — the kind, flags and entry-count bytes included (the correction to 2.2.1.4's "bytes 8..4095").</summary>
    [Theory]
    [InlineData(nameof(PageKind.Meta))]
    [InlineData(nameof(PageKind.Internal))]
    [InlineData(nameof(PageKind.Leaf))]
    [InlineData(nameof(PageKind.Overflow))]
    [InlineData(nameof(PageKind.Free))]
    public void The_checksum_detects_a_single_flipped_bit_anywhere_in_every_page_kind(string kindName)
    {
        var page = new byte[PageHeader.PageSize];
        var kind = Enum.Parse<PageKind>(kindName);
        new PageHeader(kind, 1, 7, 42, 9, 11).Encode(page);
        for (int i = PageHeader.Bytes; i < page.Length; i++) page[i] = (byte)(i * 31);
        PageHeader.Seal(page);
        Assert.Equal(PageCheck.Whole, PageHeader.Check(page, 9, 42));
        for (int bit = 0; bit < page.Length * 8; bit++)
        {
            if (bit / 8 is >= 4 and < 8) continue;   // the checksum field itself
            page[bit / 8] ^= (byte)(1 << (bit % 8));
            Assert.False(PageHeader.ChecksumHolds(page), $"bit {bit} flipped and the checksum still held");
            page[bit / 8] ^= (byte)(1 << (bit % 8));
        }
    }

    [Fact]
    public void Self_catches_a_page_read_from_the_wrong_offset_and_the_stamp_catches_an_older_version()
    {
        var page = new byte[PageHeader.PageSize];
        new PageHeader(PageKind.Leaf, 0, 0, Generation: 5, Self: 12, Next: 0).Encode(page);
        PageHeader.Seal(page);
        Assert.Equal(PageCheck.Whole, PageHeader.Check(page, 12, 5));
        Assert.Equal(PageCheck.WrongSelf, PageHeader.Check(page, 13, 5));
        Assert.Equal(PageCheck.StaleGeneration, PageHeader.Check(page, 12, 6));
        Assert.Equal(PageCheck.ChecksumFails, PageHeader.Check(new byte[PageHeader.PageSize], 12, 5));
    }

    [Fact]
    public void The_meta_page_refuses_a_key_declaration_past_its_capacity()
    {
        var wide = new FixedFileAttributes.KeyDescriptor([new KeySegment(0, 8)], false, new string('x', 1000), "");
        Assert.True(MetaPage.Fits(new FixedFileAttributes(FixedFileAttributes.Indexed, false, 8, 8, [wide])));
        Assert.False(MetaPage.Fits(new FixedFileAttributes(FixedFileAttributes.Indexed, false, 8, 8, [wide, wide])));
    }

    /// <summary><c>MetaPage.Describes</c>, the §2023:14.9.27.4 GR10 read: Empty, Described, Foreign (a whole-store file of format
    /// 5, whose magic sits at offset 0) and Damaged (this format's magic, no valid meta: '30').</summary>
    [Fact]
    public void Describes_tells_empty_described_foreign_and_damaged_files_apart()
    {
        string path = FileHarness.Tmp("pb3331-describes");
        try
        {
            File.WriteAllBytes(path, []);
            Assert.Equal(StoreFormat.Empty, StoreKit.DescribesAt(path, out _));

            var whole = new byte[64];
            "CBNFSTR"u8.CopyTo(whole);
            whole[7] = 5;
            File.WriteAllBytes(path, whole);
            Assert.Equal(StoreFormat.Foreign, StoreKit.DescribesAt(path, out _));

            using (var handle = File.OpenHandle(path, FileMode.Create, FileAccess.ReadWrite))
                Assert.Equal(StoreStatus.Ok, PagedFile.Create(new HandlePageMedium(handle), StoreKind.Of(StoreKit.TwoKeyIndexed), true, StoreOrders.RecordNumbers, out _, out _));
            Assert.Equal(StoreFormat.Described, StoreKit.DescribesAt(path, out var recorded));
            Assert.False(recorded!.Conflicts(StoreKit.TwoKeyIndexed));

            using (var fs = new FileStream(path, FileMode.Open, FileAccess.ReadWrite))
            {
                fs.Position = 100;
                fs.WriteByte(0xEE);   // page 0 torn
                fs.Position = PageHeader.PageSize + 100;
                fs.WriteByte(0xEE);   // page 1 torn
            }
            Assert.Equal(StoreFormat.Damaged, StoreKit.DescribesAt(path, out _));
        }
        finally
        {
            FileHarness.TryDelete(path);
        }
    }

    /// <summary>The production medium: a store created, written, closed and reopened over a real file through
    /// <see cref="HandlePageMedium"/>, then both metas torn — the OPEN answers '30' (2.2.1.6 R6 step 1).</summary>
    [Fact]
    public void A_store_round_trips_over_a_real_file_and_both_slots_torn_answers_30()
    {
        string path = FileHarness.Tmp("pb3331-handle");
        try
        {
            using (SafeFileHandle handle = File.OpenHandle(path, FileMode.Create, FileAccess.ReadWrite))
            {
                Assert.Equal(StoreStatus.Ok, PagedFile.Create(new HandlePageMedium(handle), StoreKind.Of(StoreKit.Relative), true, StoreOrders.RecordNumbers, out var store, out _));
                Assert.Equal(StoreStatus.Ok, StoreKit.Put(store!, 1, "one"));
                Assert.Equal(StoreStatus.Ok, StoreKit.Put(store!, 2, "two", blobPages: 3));
                Assert.Equal(StoreStatus.Ok, store!.Close());
            }
            using (SafeFileHandle handle = File.OpenHandle(path, FileMode.Open, FileAccess.ReadWrite))
            {
                Assert.Equal(StoreStatus.Ok, PagedFile.Open(new HandlePageMedium(handle), writable: true, coherent: true, StoreOrders.RecordNumbers, out var store));
                Assert.Equal("1=one;2=two;", StoreKit.Show(store!));
                Assert.Equal(StoreStatus.Ok, store!.Close());
            }
            using (var fs = new FileStream(path, FileMode.Open, FileAccess.ReadWrite))
            {
                fs.Position = 200;
                fs.WriteByte(0x5A);
                fs.Position = PageHeader.PageSize + 200;
                fs.WriteByte(0x5A);
            }
            long length = new FileInfo(path).Length;
            using (SafeFileHandle handle = File.OpenHandle(path, FileMode.Open, FileAccess.ReadWrite))
                Assert.Equal(StoreStatus.PermanentError, PagedFile.Open(new HandlePageMedium(handle), true, true, StoreOrders.RecordNumbers, out _));
            Assert.Equal(length, new FileInfo(path).Length);
        }
        finally
        {
            FileHarness.TryDelete(path);
        }
    }

    private static void AssertHeader(byte[] page, PageKind kind, uint self, ulong generation)
    {
        Assert.Equal((byte)kind, page[0]);                                                  // 0  kind
        Assert.Equal(generation, BinaryPrimitives.ReadUInt64LittleEndian(page.AsSpan(8)));   // 8  generation
        Assert.Equal(self, BinaryPrimitives.ReadUInt32LittleEndian(page.AsSpan(16)));         // 16 self
        Assert.Equal(0u, BinaryPrimitives.ReadUInt32LittleEndian(page.AsSpan(20)));           // 20 next (M: 0)
        Assert.True(page.AsSpan(24, 8).IndexOfAnyExcept((byte)0) < 0);                        // 24 reserved
        Assert.Equal(PageHeader.Checksum(page), BinaryPrimitives.ReadUInt32LittleEndian(page.AsSpan(4)));   // 4 checksum
    }

    private static void AssertMetaFixedPart(byte[] page, char organization, char recordType, int min, int max, int keys)
    {
        Assert.Equal("CBNFSTR", Encoding.ASCII.GetString(page, 32, 7));                      // 32 magic
        Assert.Equal(MetaPage.FormatVersion, page[39]);                                      //    + version
        Assert.Equal((byte)organization, page[40]);
        Assert.Equal((byte)recordType, page[41]);
        Assert.Equal(min, BinaryPrimitives.ReadInt32LittleEndian(page.AsSpan(42)));
        Assert.Equal(max, BinaryPrimitives.ReadInt32LittleEndian(page.AsSpan(46)));
        Assert.Equal(keys, BinaryPrimitives.ReadUInt16LittleEndian(page.AsSpan(50)));
        Assert.Equal(1ul, BinaryPrimitives.ReadUInt64LittleEndian(page.AsSpan(52)));          // generation
        Assert.True(page.AsSpan(60, 16).IndexOfAnyExcept((byte)0) >= 0);                      // the store's id
        Assert.Equal((ulong)EmptyStorePages, BinaryPrimitives.ReadUInt64LittleEndian(page.AsSpan(76)));   // page count
        Assert.Equal(0ul, BinaryPrimitives.ReadUInt64LittleEndian(page.AsSpan(84)));          // release mint
        Assert.Equal(1ul, BinaryPrimitives.ReadUInt64LittleEndian(page.AsSpan(92)));          // transaction mint
        Assert.True(page.AsSpan(100, 6 * PagePointer.Bytes).IndexOfAnyExcept((byte)0) < 0);   // the four roots, the two lists
        Assert.Equal(1, page[172]);                                                           // log segments
        Assert.Equal(1, page[173]);                                                           //    held
        Assert.Equal(0, page[174]);                                                           //    where the log starts: segment,
        Assert.Equal(StatementLog.SegmentHeaderBytes, BinaryPrimitives.ReadInt32LittleEndian(page.AsSpan(176)));   // offset
        Assert.True(page.AsSpan(196, PagePointer.Bytes).IndexOfAnyExcept((byte)0) < 0);       // the tree of the frames that fit no slot
        Assert.Equal(1u, BinaryPrimitives.ReadUInt32LittleEndian(page.AsSpan(208)));          // the content's number,
        Assert.Equal(2u, BinaryPrimitives.ReadUInt32LittleEndian(page.AsSpan(212)));          //    the next one's
        Assert.True(page.AsSpan(216, 2 * PagePointer.Bytes).IndexOfAnyExcept((byte)0) < 0);   // no new content, no dropped tree
        Assert.Equal(0xFF, page[240]);                                                        // no slots
        Assert.True(page.AsSpan(241, 35).IndexOfAnyExcept((byte)0) < 0);                      //    and nothing of them
        Assert.Equal(2u, BinaryPrimitives.ReadUInt32LittleEndian(page.AsSpan(276)));          // the first segment's first page
        Assert.Equal(StatementLog.FirstPages, BinaryPrimitives.ReadUInt32LittleEndian(page.AsSpan(280)));   //    and its pages
        Assert.True(page.AsSpan(284, 15 * 8).IndexOfAnyExcept((byte)0) < 0);                  //    no other
    }

    /// <summary>The PRODUCTION medium's length is the file's length in BYTES: over a 5 000-byte file — a
    /// format-5 whole store, not a whole number of pages — <see cref="HandlePageMedium.Length"/> is 5 000, a read of the
    /// partly held page serves its bytes then zeros, and <see cref="HandlePageMedium.SetLength"/> after a write past the
    /// end gives the file back exactly its 5 000 bytes — what a refused creation's undo relies on (§2023:14.9.27.4 GR25,
    /// <i>"the file is not affected"</i>). A creation over the same file then leaves the empty store.</summary>
    [Fact]
    public void The_host_medium_keeps_a_previous_files_length_to_the_byte()
    {
        string path = FileHarness.Tmp("pb3331-length");
        try
        {
            var previous = Enumerable.Range(0, 5_000).Select(i => (byte)(i * 7 + 3)).ToArray();
            "CBNFSTR"u8.CopyTo(previous);
            previous[7] = 5;
            File.WriteAllBytes(path, previous);
            using (var handle = File.OpenHandle(path, FileMode.Open, FileAccess.ReadWrite))
            {
                var medium = new HandlePageMedium(handle);
                Assert.Equal(5_000, medium.Length);
                var page = new byte[PageHeader.PageSize];
                medium.Read(1, page);
                Assert.True(previous.AsSpan(PageHeader.PageSize).SequenceEqual(page.AsSpan(0, 5_000 - PageHeader.PageSize)));
                Assert.True(page.AsSpan(5_000 - PageHeader.PageSize).IndexOfAnyExcept((byte)0) < 0);
                medium.Write(2, new byte[PageHeader.PageSize]);
                Assert.Equal(3L * PageHeader.PageSize, medium.Length);
                medium.SetLength(5_000);
            }
            Assert.Equal(previous, File.ReadAllBytes(path));
            using (var handle = File.OpenHandle(path, FileMode.Open, FileAccess.ReadWrite))
                Assert.Equal(StoreStatus.Ok, PagedFile.Create(new HandlePageMedium(handle), StoreKind.Of(StoreKit.Relative), true, StoreOrders.RecordNumbers, out _, out _));
            Assert.Equal((long)EmptyStorePages * PageHeader.PageSize, new FileInfo(path).Length);
            Assert.Equal(StoreFormat.Described, StoreKit.DescribesAt(path, out _));
        }
        finally
        {
            FileHarness.TryDelete(path);
        }
    }
}
