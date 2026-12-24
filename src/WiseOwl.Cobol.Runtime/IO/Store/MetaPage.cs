// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Buffers.Binary;
using System.Text;

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>What <see cref="MetaPage.Describes"/> found in a physical file opened through a RELATIVE or INDEXED
/// description, or tested by a sequential one (§2023:14.9.27.4 GR10).</summary>
internal enum StoreFormat
{
    /// <summary>The file holds no bytes (or the host would not let this process read them). It records no
    /// records and therefore no attribute, so it can misread nothing and contradicts nothing — the ONE
    /// tolerated shape that is not a §2023:14.9.27.4 GR10 conflict.</summary>
    Empty,

    /// <summary>A paged store whose committed meta validates; its <see cref="FixedFileAttributes"/> are the physical
    /// file's §2023:9.1.6 fixed file attributes.</summary>
    Described,

    /// <summary>Bytes that are not a paged store this build understands — a file some other tool wrote, a plain
    /// sequential file opened through a keyed description, or a store of an earlier format (the whole-store image of
    /// format 5 included; no reader of it is kept, 2.2.1.3 decision 1). It is not a store this processor can interpret,
    /// so GR10's answer is '39': LOUD, where reading it would be a silent misread.</summary>
    Foreign,

    /// <summary>A paged store (docs/rearchitecture/DESIGN-runtime-library.md §2.2.1.4) one of whose three meta pages
    /// carries this format's magic but whose meta pages name no state (<see cref="MetaSlots.Basis"/>): the store's own format,
    /// damaged beyond what it can repair. It is not a fixed-attribute conflict ('39'); the adoption rule answers it with §2023:9.1.13.6 GR1's
    /// '30' (2.2.1.6 R6 step 1).</summary>
    Damaged,

    /// <summary>A paged store of the message control system (<see cref="StoreKind.Message"/>): the engine's own format, so a
    /// sequential OPEN I-O or EXTEND must not write into it, and no file of §2023:9.1.6's organizations, so a keyed OPEN of it is
    /// GR10's conflict ('39') and it records no <see cref="FixedFileAttributes"/>.</summary>
    Message,
}

/// <summary>A META page of the paged keyed store (docs/rearchitecture/DESIGN-runtime-library.md §2.2.1.4): pages 0 and 1
/// are the two COMMITTED slots, written alternately by promotions, and page 2 is the WORK slot, written by every
/// statement that changes the file (2.2.1.6, 2.2.1.15). One encoder (<see cref="Encode"/>) and one decoder
/// (<see cref="Decode"/>); <see cref="Describes"/> is the §2023:14.9.27.4 GR10 read of the attributes the file records.
/// <para>The layout after the 32-byte page header: the magic <c>CBNFSTR</c> and the format version, the store's
/// <see cref="StoreKind"/> (the organization byte <c>R</c>, <c>I</c> or <c>M</c>, then a file's §2023:9.1.6 attributes: record
/// type, minimum and maximum record size, key count; the message store writes <c>F</c>, 0, 0 and 0 there), the coherence
/// <see cref="Generation"/>, the three mints, the page count, the five root POINTERS, the base
/// (<see cref="CommittedGeneration"/>), the flags byte whose bit 0 is <see cref="Promoting"/>,
/// <see cref="Committing"/>, and from offset 169 each key's descriptor (<see cref="WriteKeyDescriptor"/>, the ONE key
/// codec), an alternate key's descriptor followed by the POINTER to its tree.</para></summary>
internal sealed record MetaPage(
    StoreKind Kind,
    ulong Generation,
    ulong ReleaseMint,
    ulong PageCount,
    ulong TransactionMint,
    PagePointer PrimeRoot,
    PagePointer FreeRoot,
    PagePointer LedgerRoot,
    PagePointer TransactionsRoot,
    ulong CommittedGeneration,
    ulong StampMint,
    bool Promoting,
    ulong Committing,
    PagePointer HoldingsRoot,
    IReadOnlyList<PagePointer> AlternateRoots)
{
    /// <summary>The first COMMITTED slot.</summary>
    public const uint SlotA = 0;

    /// <summary>The second COMMITTED slot.</summary>
    public const uint SlotB = 1;

    /// <summary>The WORK slot.</summary>
    public const uint WorkSlot = 2;

    /// <summary>The pages a newly created store holds: the three meta pages.</summary>
    public const uint MetaPages = 3;

    /// <summary>The paged format's version, the byte after the magic. Versions 1 to 5 were the WHOLE-STORE image's
    /// header (its magic at offset 0, where a paged store has its page header; deleted with its codec),
    /// so the paged format takes 6 and a whole-store file is <see cref="StoreFormat.Foreign"/>: no reader of the old
    /// format is kept (2.2.1.3 decision 1).</summary>
    public const byte FormatVersion = 6;

    /// <summary>The most segments a key descriptor may declare: the decoder's bound on a count it reads before trusting
    /// it. A key's segments are data-name-2 operands of ONE clause, each at least one byte of a record, so no declarable
    /// key comes near it; a larger count is a descriptor this build did not write.</summary>
    private const int MaxKeySegments = 4096;

    private static ReadOnlySpan<byte> Magic => "CBNFSTR"u8;

    private const int MagicOffset = 32;
    private const byte RelativeOrganization = (byte)'R';
    private const byte IndexedOrganization = (byte)'I';
    private const byte MessageOrganization = (byte)'M';
    private const int OrganizationOffset = 40;
    private const int RecordTypeOffset = 41;
    private const int MinimumOffset = 42;
    private const int MaximumOffset = 46;
    private const int KeyCountOffset = 50;
    private const int GenerationOffset = 52;
    private const int ReleaseMintOffset = 60;
    private const int PageCountOffset = 68;
    private const int TransactionMintOffset = 76;
    private const int PrimeRootOffset = 84;
    private const int FreeRootOffset = 96;
    private const int LedgerRootOffset = 108;
    private const int TransactionsRootOffset = 120;
    private const int CommittedGenerationOffset = 132;
    private const int StampMintOffset = 140;
    private const int FlagsOffset = 148;
    private const int CommittingOffset = 149;
    private const int HoldingsRootOffset = 157;

    /// <summary>Where the per-key descriptors begin.</summary>
    public const int KeysOffset = 169;

    /// <summary>The flags byte's PROMOTING bit (2.2.1.6 R5).</summary>
    private const byte PromotingFlag = 0x01;

    /// <summary>The empty store's meta for <paramref name="kind"/> — what creation writes to all three slots
    /// (§2023:14.9.27.4 GR18: <i>"After the creation of the file, the file contains no records"</i>).</summary>
    public static MetaPage Empty(StoreKind kind) => new(
        kind, Generation: 0, ReleaseMint: 0, PageCount: MetaPages, TransactionMint: 0,
        PagePointer.None, PagePointer.None, PagePointer.None, PagePointer.None,
        CommittedGeneration: 0, StampMint: 0, Promoting: false, Committing: 0, PagePointer.None,
        Enumerable.Repeat(PagePointer.None, kind.AlternateKeyCount).ToArray());

    /// <summary>Whether this is the meta of a store no statement has changed since its creation: no tree, and no page past the
    /// meta pages.</summary>
    public bool IsEmptyStore => PageCount == MetaPages && PrimeRoot.IsNone && FreeRoot.IsNone && LedgerRoot.IsNone
        && TransactionsRoot.IsNone && HoldingsRoot.IsNone && AlternateRoots.All(root => root.IsNone);

    /// <summary>Whether the attributes' key descriptors fit the meta page. A declaration past the page's capacity is
    /// refused at the OPEN with '39' (2.2.1.4; DOC-A.1-129).</summary>
    public static bool Fits(FixedFileAttributes attributes) => KeyBytes(attributes) <= PageHeader.PageSize - KeysOffset;

    /// <summary>The page this meta is written as at slot <paramref name="self"/>, sealed.</summary>
    public byte[] Encode(uint self)
    {
        if (!Kind.Fits)
            throw new InvalidOperationException("the key descriptors exceed the meta page; MetaPage.Fits refuses the OPEN first");
        if (AlternateRoots.Count != Kind.AlternateKeyCount)
            throw new InvalidOperationException("one alternate root per alternate key");
        var page = new byte[PageHeader.PageSize];
        new PageHeader(PageKind.Meta, 0, 0, Generation, self, 0).Encode(page);
        var s = page.AsSpan();
        Magic.CopyTo(s[MagicOffset..]);
        s[MagicOffset + Magic.Length] = FormatVersion;
        var attributes = Kind.File;
        s[OrganizationOffset] = attributes is null ? MessageOrganization
            : attributes.Organization == FixedFileAttributes.Indexed ? IndexedOrganization : RelativeOrganization;
        s[RecordTypeOffset] = attributes?.Varying == true ? (byte)'V' : (byte)'F';
        BinaryPrimitives.WriteInt32LittleEndian(s[MinimumOffset..], attributes?.MinRecordSize ?? 0);
        BinaryPrimitives.WriteInt32LittleEndian(s[MaximumOffset..], attributes?.MaxRecordSize ?? 0);
        BinaryPrimitives.WriteUInt16LittleEndian(s[KeyCountOffset..], (ushort)(attributes?.Keys.Count ?? 0));
        BinaryPrimitives.WriteUInt64LittleEndian(s[GenerationOffset..], Generation);
        BinaryPrimitives.WriteUInt64LittleEndian(s[ReleaseMintOffset..], ReleaseMint);
        BinaryPrimitives.WriteUInt64LittleEndian(s[PageCountOffset..], PageCount);
        BinaryPrimitives.WriteUInt64LittleEndian(s[TransactionMintOffset..], TransactionMint);
        PrimeRoot.Write(s[PrimeRootOffset..]);
        FreeRoot.Write(s[FreeRootOffset..]);
        LedgerRoot.Write(s[LedgerRootOffset..]);
        TransactionsRoot.Write(s[TransactionsRootOffset..]);
        BinaryPrimitives.WriteUInt64LittleEndian(s[CommittedGenerationOffset..], CommittedGeneration);
        BinaryPrimitives.WriteUInt64LittleEndian(s[StampMintOffset..], StampMint);
        s[FlagsOffset] = Promoting ? PromotingFlag : (byte)0;
        BinaryPrimitives.WriteUInt64LittleEndian(s[CommittingOffset..], Committing);
        HoldingsRoot.Write(s[HoldingsRootOffset..]);
        using (var keys = new MemoryStream(page, KeysOffset, PageHeader.PageSize - KeysOffset, writable: true))
        {
            Span<byte> pointer = stackalloc byte[PagePointer.Bytes];
            for (int k = 0; k < (attributes?.Keys.Count ?? 0); k++)
            {
                WriteKeyDescriptor(keys, attributes!.Keys[k]);
                if (k == 0) continue;
                AlternateRoots[k - 1].Write(pointer);
                keys.Write(pointer);
            }
        }
        PageHeader.Seal(page);
        return page;
    }

    /// <summary>The meta <paramref name="page"/> holds as slot <paramref name="self"/>, or null when it does not
    /// VALIDATE (2.2.1.6 R6: its checksum, its kind, its <c>self</c>, the magic and version, and a layout this build
    /// writes) — a torn, foreign or never-written slot.</summary>
    public static MetaPage? Decode(ReadOnlySpan<byte> page, uint self)
    {
        if (page.Length < PageHeader.PageSize || !PageHeader.ChecksumHolds(page)) return null;
        var header = PageHeader.Decode(page);
        if (header.Kind != PageKind.Meta || header.Self != self || !CarriesMagic(page)) return null;
        string organization = page[OrganizationOffset] switch
        {
            RelativeOrganization => FixedFileAttributes.Relative,
            IndexedOrganization => FixedFileAttributes.Indexed,
            _ => "",
        };
        bool message = page[OrganizationOffset] == MessageOrganization;
        if (organization.Length == 0 && !message || page[RecordTypeOffset] is not ((byte)'F' or (byte)'V')) return null;
        int min = BinaryPrimitives.ReadInt32LittleEndian(page[MinimumOffset..]);
        int max = BinaryPrimitives.ReadInt32LittleEndian(page[MaximumOffset..]);
        if (min < 0 || max < 0) return null;
        int keyCount = BinaryPrimitives.ReadUInt16LittleEndian(page[KeyCountOffset..]);
        // The message store records no file attributes (DESIGN-communication-facility.md §8): an M slot whose record type,
        // sizes or key count say otherwise is a slot this build did not write.
        if (message && (page[RecordTypeOffset] != (byte)'F' || min != 0 || max != 0 || keyCount != 0)) return null;
        if (page[FlagsOffset] is not (0 or PromotingFlag)) return null;
        var keys = new List<FixedFileAttributes.KeyDescriptor>(keyCount);
        var alternates = new List<PagePointer>(Math.Max(0, keyCount - 1));
        using (var stream = new MemoryStream(page[KeysOffset..PageHeader.PageSize].ToArray(), writable: false))
        {
            var pointer = new byte[PagePointer.Bytes];
            for (int k = 0; k < keyCount; k++)
            {
                if (ReadKeyDescriptor(stream) is not { } key) return null;
                keys.Add(key);
                if (k == 0) continue;
                if (stream.Read(pointer, 0, pointer.Length) != pointer.Length) return null;
                alternates.Add(PagePointer.Read(pointer));
            }
        }
        return new MetaPage(
            message ? StoreKind.Message
                : StoreKind.Of(new FixedFileAttributes(organization, page[RecordTypeOffset] == (byte)'V', min, max, keys)),
            Generation: BinaryPrimitives.ReadUInt64LittleEndian(page[GenerationOffset..]),
            ReleaseMint: BinaryPrimitives.ReadUInt64LittleEndian(page[ReleaseMintOffset..]),
            PageCount: BinaryPrimitives.ReadUInt64LittleEndian(page[PageCountOffset..]),
            TransactionMint: BinaryPrimitives.ReadUInt64LittleEndian(page[TransactionMintOffset..]),
            PrimeRoot: PagePointer.Read(page[PrimeRootOffset..]),
            FreeRoot: PagePointer.Read(page[FreeRootOffset..]),
            LedgerRoot: PagePointer.Read(page[LedgerRootOffset..]),
            TransactionsRoot: PagePointer.Read(page[TransactionsRootOffset..]),
            CommittedGeneration: BinaryPrimitives.ReadUInt64LittleEndian(page[CommittedGenerationOffset..]),
            StampMint: BinaryPrimitives.ReadUInt64LittleEndian(page[StampMintOffset..]),
            Promoting: page[FlagsOffset] == PromotingFlag,
            Committing: BinaryPrimitives.ReadUInt64LittleEndian(page[CommittingOffset..]),
            HoldingsRoot: PagePointer.Read(page[HoldingsRootOffset..]),
            AlternateRoots: alternates);
    }

    /// <summary>Whether <paramref name="page"/> carries this format's magic and version at the meta offset, whether or
    /// not it validates: the test that tells a DAMAGED paged store from a foreign file.</summary>
    public static bool CarriesMagic(ReadOnlySpan<byte> page) =>
        page.Length >= MagicOffset + Magic.Length + 1
        && page.Slice(MagicOffset, Magic.Length).SequenceEqual(Magic)
        && page[MagicOffset + Magic.Length] == FormatVersion;

    /// <summary>The COMMITTED meta among the decoded slots <paramref name="a"/> (page 0) and <paramref name="b"/>
    /// (page 1): the valid slot with the higher generation (2.2.1.6 R6 step 1), page 0 on a tie (creation writes both
    /// at generation 0); null when neither validates.</summary>
    public static (MetaPage Meta, uint Slot)? Committed(MetaPage? a, MetaPage? b) => (a, b) switch
    {
        (null, null) => null,
        ({ } x, null) => (x, SlotA),
        (null, { } y) => (y, SlotB),
        ({ } x, { } y) => y.Generation > x.Generation ? (y, SlotB) : (x, SlotA),
    };

    /// <summary>The §2023:9.1.6 fixed file attributes the paged store read through <paramref name="fs"/> records — the read half
    /// of §2023:14.9.27.4 GR10 (<i>"The implementor defines which of the fixed-file attributes are validated during the execution
    /// of the OPEN statement"</i>). It reads the three meta pages and takes the state the adoption rule takes
    /// (<see cref="MetaSlots.Basis"/>); a file with no bytes is <see cref="StoreFormat.Empty"/>, one whose meta pages carry this
    /// format's magic but name no state is <see cref="StoreFormat.Damaged"/> (the adoption rule's '30'), a committed message store is
    /// <see cref="StoreFormat.Message"/>, and anything else is <see cref="StoreFormat.Foreign"/> ('39') — a whole-store file of
    /// format 5 included. The caller opened the stream and answers its own I/O failures (<c>FileConnector.StoreFormatAt</c>):
    /// the page layer names no host.</summary>
    public static StoreFormat Describes(Stream fs, out FixedFileAttributes? attributes)
    {
        attributes = null;
        if (fs.Length == 0) return StoreFormat.Empty;
        var pages = new byte[MetaPages][];
        for (uint p = 0; p < MetaPages; p++)
        {
            pages[p] = new byte[PageHeader.PageSize];
            fs.Position = (long)p * PageHeader.PageSize;
            fs.ReadAtLeast(pages[p], PageHeader.PageSize, throwOnEndOfStream: false);
        }
        if (MetaSlots.Of(pages).Basis(() => HoldsStorePages(fs), out _) is { } state)
        {
            // The message store is no file of §2023:9.1.6's organizations: a keyed OPEN of it is GR10's conflict ('39') and
            // a sequential I-O or EXTEND OPEN of it is the same conflict, never a misread (DESIGN-communication-facility.md §8).
            if (state.Kind.IsMessage) return StoreFormat.Message;
            attributes = state.Kind.RequireAttributes();
            return StoreFormat.Described;
        }
        return pages.Any(p => CarriesMagic(p)) ? StoreFormat.Damaged : StoreFormat.Foreign;
    }

    /// <summary>Whether any whole page of <paramref name="fs"/> past the meta pages is a store page (<see cref="MetaSlots.IsStorePage"/>).</summary>
    private static bool HoldsStorePages(Stream fs)
    {
        var page = new byte[PageHeader.PageSize];
        fs.Position = MetaPages * (long)PageHeader.PageSize;
        for (uint p = MetaPages; fs.ReadAtLeast(page, page.Length, throwOnEndOfStream: false) == page.Length; p++)
            if (MetaSlots.IsStorePage(page, p)) return true;
        return false;
    }

    /// <summary>The bytes the key descriptors (and the alternate roots) of <paramref name="attributes"/> occupy, measured
    /// with the one key encoder so the capacity test cannot drift from the layout.</summary>
    private static long KeyBytes(FixedFileAttributes attributes)
    {
        using var measure = new MemoryStream();
        foreach (var key in attributes.Keys) WriteKeyDescriptor(measure, key);
        return measure.Length + (long)PagePointer.Bytes * StoreKind.AlternateKeysOf(attributes);
    }

    // ── The ONE key codec: a key's §2023:9.1.6 fixed attributes ──────────────────────────────────────────────────────

    /// <summary>Write one key's descriptor — its segment count and (offset, length) windows, its DUPLICATES flag, its
    /// SUPPRESS WHEN value and its collation fingerprint. The ONE encoder of a key's §2023:9.1.6 fixed attributes (a
    /// SOURCE-phrase key is a SEQUENCE of byte windows, the concatenation of its data-name-2 operands, §2023:12.4.5.12.4 GR2
    /// and GR3, kb/Work PB1099). <see cref="ReadKeyDescriptor"/> is its inverse.</summary>
    internal static void WriteKeyDescriptor(Stream fs, FixedFileAttributes.KeyDescriptor k)
    {
        Span<byte> word = stackalloc byte[4];
        BinaryPrimitives.WriteInt32LittleEndian(word, k.Segments.Count);
        fs.Write(word);
        foreach (var s in k.Segments)
        {
            BinaryPrimitives.WriteInt32LittleEndian(word, s.Offset);
            fs.Write(word);
            BinaryPrimitives.WriteInt32LittleEndian(word, s.Length);
            fs.Write(word);
        }
        fs.WriteByte(k.Duplicates ? (byte)1 : (byte)0);
        // §2023:12.4.5.6.4 GR6 admits ANY figurative-constant or literal SUPPRESS WHEN value, so it is written
        // with an explicit length rather than a delimiter: a value carrying a NUL or a line ending is legal.
        // ⛔ It is written as its exact UTF-16 CODE UNITS. The meta page records what the
        // program DECLARED, and §2023:12.4.5.3's OPEN comparison asks it back, so the encoding must be lossless over
        // the whole repertoire (UTF-16 — the alphanumeric AND national literal both). Latin-1 turned "€€" into
        // "??", and the program could never reopen the file it had just written ('39'). An Encoding would also
        // be lossy: it replaces a lone surrogate (a legal NX"D800" national literal) with U+FFFD.
        WriteCodeUnits(fs, k.Suppress);
        byte[] collation = Encoding.ASCII.GetBytes(k.Collation);
        fs.WriteByte((byte)collation.Length);
        fs.Write(collation, 0, collation.Length);
    }

    /// <summary>The inverse of <see cref="WriteKeyDescriptor"/> from the stream's current position; null when the bytes
    /// end inside the descriptor or are not one this build writes.</summary>
    internal static FixedFileAttributes.KeyDescriptor? ReadKeyDescriptor(Stream fs)
    {
        var word = new byte[4];
        if (!FillExactly(fs, word)) return null;
        int segmentCount = BinaryPrimitives.ReadInt32LittleEndian(word);
        if (segmentCount < 1 || segmentCount > MaxKeySegments) return null;
        var segments = new KeySegment[segmentCount];
        for (int s = 0; s < segmentCount; s++)
        {
            if (!FillExactly(fs, word)) return null;
            int off = BinaryPrimitives.ReadInt32LittleEndian(word);
            if (!FillExactly(fs, word)) return null;
            segments[s] = new KeySegment(off, BinaryPrimitives.ReadInt32LittleEndian(word));
        }
        int dup = fs.ReadByte();
        if (dup < 0) return null;
        if (!ReadCodeUnits(fs, out string? suppress)) return null;
        int collLen = fs.ReadByte();
        if (collLen < 0) return null;
        var coll = new byte[collLen];
        if (!FillExactly(fs, coll)) return null;
        return new FixedFileAttributes.KeyDescriptor(segments, dup != 0, suppress, Encoding.ASCII.GetString(coll));
    }

    /// <summary>Write an optional string as a little-endian Int32 code-unit count biased by one (0 = absent), then
    /// its UTF-16 code units, each little-endian — the exact <see cref="string"/>, lone surrogates included.
    /// <see cref="ReadCodeUnits"/> is its inverse.</summary>
    private static void WriteCodeUnits(Stream fs, string? s)
    {
        var buf = new byte[4 + 2 * (s?.Length ?? 0)];
        BinaryPrimitives.WriteInt32LittleEndian(buf, s is null ? 0 : s.Length + 1);
        for (int i = 0; i < (s?.Length ?? 0); i++)
            BinaryPrimitives.WriteUInt16LittleEndian(buf.AsSpan(4 + 2 * i), s![i]);
        fs.Write(buf, 0, buf.Length);
    }

    /// <summary>The inverse of <see cref="WriteCodeUnits"/>; false when the stream ends inside the value or the
    /// count is not one a meta page can hold.</summary>
    private static bool ReadCodeUnits(Stream fs, out string? s)
    {
        s = null;
        var word = new byte[4];
        if (!FillExactly(fs, word)) return false;
        int biased = BinaryPrimitives.ReadInt32LittleEndian(word);
        if (biased == 0) return true;
        if (biased < 0 || biased - 1 > PageHeader.PageSize / 2) return false;
        var buf = new byte[2 * (biased - 1)];
        if (!FillExactly(fs, buf)) return false;
        var chars = new char[biased - 1];
        for (int i = 0; i < chars.Length; i++) chars[i] = (char)BinaryPrimitives.ReadUInt16LittleEndian(buf.AsSpan(2 * i));
        s = new string(chars);
        return true;
    }

    private static bool FillExactly(Stream s, Span<byte> buf) =>
        s.ReadAtLeast(buf, buf.Length, throwOnEndOfStream: false) == buf.Length;
}
