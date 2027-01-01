// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;
using System.Text;

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>What <see cref="MetaPage.Describes"/> found in a physical file opened through a RELATIVE or INDEXED
/// description, or tested by a sequential one (§2023:14.9.27.4 GR10).</summary>
internal enum StoreFormat
{
    /// <summary>The file holds no bytes (or the host would not let this process read them). It records no
    /// records and therefore no attribute, so it can misread nothing and contradicts nothing: the one
    /// tolerated shape that is not a §2023:14.9.27.4 GR10 conflict.</summary>
    Empty,

    /// <summary>A paged store with a meta page that validates; its <see cref="FixedFileAttributes"/> are the physical
    /// file's §2023:9.1.6 fixed file attributes.</summary>
    Described,

    /// <summary>Bytes that are not a paged store this build understands: a file some other tool wrote, a plain
    /// sequential file opened through a keyed description, or a store of an earlier format (the whole-store image of
    /// format 5 included, which this build does not read). It is not a store this processor can interpret,
    /// so GR10's answer is '39': loud, where reading it would be a silent misread.</summary>
    Foreign,

    /// <summary>A paged store one of whose meta pages
    /// carries the format's magic but whose meta pages name no state (<see cref="MetaSlots"/>): the store's own format,
    /// damaged beyond what it can repair. It is not a fixed-attribute conflict ('39'); the OPEN answers it with §2023:9.1.13.6 GR1's
    /// '30'.</summary>
    Damaged,

    /// <summary>A paged store of the message control system (<see cref="StoreKind.Message"/>): the engine's own format, so a
    /// sequential OPEN I-O or EXTEND must not write into it, and no file of §2023:9.1.6's organizations, so a keyed OPEN of it is
    /// GR10's conflict ('39') and it records no <see cref="FixedFileAttributes"/>.</summary>
    Message,
}

/// <summary>Where the statement log goes on from a checkpoint, and the segments it has: the held ones in the order of the log, then the spare ones.
/// <paramref name="Lead"/> is what the header of the segment of <paramref name="Start"/> says led to it.</summary>
internal sealed record LogState(IReadOnlyList<LogSegment> Segments, int Held, LogPosition Start, uint Lead)
{
    /// <summary>The log of a store that has none.</summary>
    public static LogState None { get; } = new([], 0, default, 0);
}

/// <summary>What the meta of a store with slots says beside the rest. A slot is written by the checkpoint after the one that proved its record in the log, so the log has two places: from
/// <paramref name="From"/> on its records are needed for the slots, from <see cref="LogState.Start"/> on for the trees. In the first part only edits of slots count.</summary>
/// <param name="From">Where the records begin that the slots do not have for certain; its segment is one of <see cref="LogState.Segments"/>.</param>
/// <param name="Lead">What the header of the segment of <paramref name="From"/> says led to it.</param>
/// <param name="SpareExtents">The first pages of extents nobody uses.</param>
internal sealed record SlotState(LogPosition From, uint Lead, IReadOnlyList<uint> SpareExtents)
{
    /// <summary>The most spare extents a meta names.</summary>
    public const int MostSpare = 256;
}

/// <summary>A meta page of a store: what one checkpoint left. Pages 0 and 1 are written in turn, each after a sync of everything it leads to. One encoder (<see cref="Encode"/>)
/// and one decoder (<see cref="Decode"/>); <see cref="Describes"/> is the §2023:14.9.27.4 GR10 read of the attributes the file records.
/// <para>The layout after the 32-byte page header: the magic <c>CBNFSTR</c> and the format version, the store's <see cref="StoreKind"/> (the organization byte
/// <c>R</c>, <c>I</c> or <c>M</c>, then a file's §2023:9.1.6 attributes: record type, minimum and maximum record size, key count; the message store writes <c>F</c>, 0, 0
/// and 0 there), the fields of the record in their order, the statement log's state with room for <see cref="StatementLog.MaxSegments"/> segments, and from
/// <see cref="KeysOffset"/> each key's descriptor (<see cref="WriteKeyDescriptor"/>, the one key codec), an alternate key's descriptor followed by the POINTER to its
/// tree. A relative file has no keys; there its slots are described: the bytes of a slot (4) and the slots of an extent (4), then the spare extents.</para></summary>
/// <param name="Kind">What the store is.</param>
/// <param name="StoreId">The store's own number, drawn at its creation: pages and records of another store in the same place are not this one's.</param>
/// <param name="Generation">The number of the checkpoint: one more than the last one's.</param>
/// <param name="PageCount">The pages the file had: a page behind them is free unless the log has it.</param>
/// <param name="ReleaseMint">The next release ordinal (§2023:14.9.51.4 GR40).</param>
/// <param name="TransactionMint">The next transaction id.</param>
/// <param name="PrimeRoot">The root of the prime tree.</param>
/// <param name="TransactionsRoot">The root of the TRANSACTIONS tree.</param>
/// <param name="UndoRoot">The root of the UNDO tree.</param>
/// <param name="HoldingsRoot">The root of the HOLDINGS tree.</param>
/// <param name="FreeList">The pages that may be written, as a chain (<see cref="FreeList"/>).</param>
/// <param name="PendingList">The pages it gave up, which the meta before it needs, as a chain.</param>
/// <param name="Log">The statement log behind the checkpoint.</param>
/// <param name="AlternateRoots">The roots of the alternate trees.</param>
/// <param name="Slots">What it says of the slots; null when the store has none.</param>
/// <param name="LongFrames">The root of the tree of the records that fit no slot.</param>
/// <param name="Content">The number of the content whose kind and roots it has (<see cref="StoreContent"/>).</param>
/// <param name="ContentMint">The next content's number.</param>
/// <param name="NewContent">The page of the content that a transaction is going to give the store (<see cref="ContentPage"/>); none when there is none.</param>
/// <param name="Dropped">The list of the dropped trees (<see cref="DroppedTrees"/>).</param>
internal sealed record MetaPage(
    StoreKind Kind,
    Guid StoreId,
    ulong Generation,
    ulong PageCount,
    ulong ReleaseMint,
    ulong TransactionMint,
    PagePointer PrimeRoot,
    PagePointer TransactionsRoot,
    PagePointer UndoRoot,
    PagePointer HoldingsRoot,
    PagePointer FreeList,
    PagePointer PendingList,
    LogState Log,
    IReadOnlyList<PagePointer> AlternateRoots,
    SlotState? Slots = null,
    PagePointer LongFrames = default,
    uint Content = StoreContent.First,
    uint ContentMint = StoreContent.First + 1,
    PagePointer NewContent = default,
    PagePointer Dropped = default)
{
    /// <summary>The current content.</summary>
    public ContentState Current => new(Content, Kind, PrimeRoot, AlternateRoots, LongFrames, PagePointer.None);

    /// <summary>This meta with <paramref name="content"/> as the current one.</summary>
    public MetaPage With(ContentState content) => this with
    {
        Content = content.Number, Kind = content.Kind, PrimeRoot = content.Prime, AlternateRoots = content.Alternates, LongFrames = content.LongFrames,
    };

    /// <summary>The segment the oldest record is in that a store standing on this meta needs.</summary>
    public LogSegment OldestSegment => Log.Segments[(Slots?.From ?? Log.Start).Segment];

    /// <summary>The first slot.</summary>
    public const uint SlotA = 0;

    /// <summary>The second slot.</summary>
    public const uint SlotB = 1;

    /// <summary>The meta pages: the first page behind them can be any other.</summary>
    public const uint MetaPages = 2;

    /// <summary>The paged format's version, the byte after the magic. Versions 1 to 5 belong to a whole-store image format
    /// (its magic at offset 0, where a paged store has its page header), which this build does not read. Version 6 is read, and converted by the first OPEN that may write
    /// (<see cref="FormatSix"/>). No released build wrote version 7.</summary>
    public const byte FormatVersion = 8;

    /// <summary>The most segments a key descriptor may declare: the decoder's bound on a count it reads before trusting
    /// it. A key's segments are data-name-2 operands of one clause, each at least one byte of a record, so no declarable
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
    private const int StoreIdOffset = 60;
    private const int PageCountOffset = 76;
    private const int ReleaseMintOffset = 84;
    private const int TransactionMintOffset = 92;
    private const int PrimeRootOffset = 100;
    private const int TransactionsRootOffset = 112;
    private const int UndoRootOffset = 124;
    private const int HoldingsRootOffset = 136;
    private const int FreeListOffset = 148;
    private const int PendingListOffset = 160;
    private const int SegmentCountOffset = 172;
    private const int HeldOffset = 173;
    private const int StartSegmentOffset = 174;
    private const int IsOnlyOneOffset = 175;   // of a content's own page (ContentPage) alone
    private const int StartOffset = 176;
    private const int NextSequenceOffset = 180;
    private const int ChainOffset = 188;
    private const int LeadOffset = 192;
    private const int LongFramesOffset = 196;
    private const int ContentOffset = 208;
    private const int ContentMintOffset = 212;
    private const int NewContentOffset = 216;
    private const int DroppedOffset = 228;
    private const int FromSegmentOffset = 240;   // 0xFF: no slots
    private const int SpareCountOffset = 242;
    private const int FromOffset = 244;
    private const int FromNextOffset = 248;
    private const int FromChainOffset = 256;
    private const int FromLeadOffset = 260;
    private const int SinceOffset = 264;   // of a content's own page (ContentPage) alone
    private const int SegmentsOffset = 276;
    private const int SegmentBytes = 8;

    /// <summary>Where the per-key descriptors begin.</summary>
    public const int KeysOffset = SegmentsOffset + StatementLog.MaxSegments * SegmentBytes;

    /// <summary>Whether the attributes' key descriptors fit the meta page. A declaration past the page's capacity is
    /// refused at the OPEN with '39' (DOC-A.1-129).</summary>
    public static bool Fits(FixedFileAttributes attributes) =>
        KeyBytes(attributes) <= PageHeader.PageSize - KeysOffset && StoreKind.AlternateKeysOf(attributes) <= TreeId.MaxAlternates;

    /// <summary>The page this meta is written as at slot <paramref name="self"/>, sealed.</summary>
    public byte[] Encode(uint self)
    {
        var page = new byte[PageHeader.PageSize];
        new PageHeader(PageKind.Meta, 0, 0, Generation, self, 0).Encode(page);
        var s = page.AsSpan();
        Magic.CopyTo(s[MagicOffset..]);
        s[MagicOffset + Magic.Length] = FormatVersion;
        WriteContent(page, Current);
        BinaryPrimitives.WriteUInt64LittleEndian(s[GenerationOffset..], Generation);
        StoreId.TryWriteBytes(s[StoreIdOffset..]);
        BinaryPrimitives.WriteUInt64LittleEndian(s[PageCountOffset..], PageCount);
        BinaryPrimitives.WriteUInt64LittleEndian(s[ReleaseMintOffset..], ReleaseMint);
        BinaryPrimitives.WriteUInt64LittleEndian(s[TransactionMintOffset..], TransactionMint);
        TransactionsRoot.Write(s[TransactionsRootOffset..]);
        UndoRoot.Write(s[UndoRootOffset..]);
        HoldingsRoot.Write(s[HoldingsRootOffset..]);
        FreeList.Write(s[FreeListOffset..]);
        PendingList.Write(s[PendingListOffset..]);
        BinaryPrimitives.WriteUInt32LittleEndian(s[ContentMintOffset..], ContentMint);
        NewContent.Write(s[NewContentOffset..]);
        Dropped.Write(s[DroppedOffset..]);
        s[SegmentCountOffset] = checked((byte)Log.Segments.Count);
        s[HeldOffset] = checked((byte)Log.Held);
        s[StartSegmentOffset] = checked((byte)Log.Start.Segment);
        BinaryPrimitives.WriteInt32LittleEndian(s[StartOffset..], Log.Start.Offset);
        BinaryPrimitives.WriteUInt64LittleEndian(s[NextSequenceOffset..], Log.Start.Next);
        BinaryPrimitives.WriteUInt32LittleEndian(s[ChainOffset..], Log.Start.Chain);
        BinaryPrimitives.WriteUInt32LittleEndian(s[LeadOffset..], Log.Lead);
        for (int i = 0; i < Log.Segments.Count; i++)
        {
            BinaryPrimitives.WriteUInt32LittleEndian(s[(SegmentsOffset + i * SegmentBytes)..], Log.Segments[i].First);
            BinaryPrimitives.WriteUInt32LittleEndian(s[(SegmentsOffset + i * SegmentBytes + 4)..], Log.Segments[i].Pages);
        }
        s[FromSegmentOffset] = NoSlots;
        if (Slots is { } slots) WriteSlots(s, slots, Kind.Slots is not null);
        PageHeader.Seal(page);
        return page;
    }

    private const byte NoSlots = 0xFF;

    /// <summary>Put what <paramref name="content"/> is, and where its trees begin, into <paramref name="page"/>, which has nothing there yet.</summary>
    internal static void WriteContent(byte[] page, ContentState content)
    {
        if (!content.Kind.Fits)
            throw new InvalidOperationException("the key descriptors exceed the meta page; MetaPage.Fits refuses the OPEN first");
        if (content.Alternates.Count != content.Kind.AlternateKeyCount)
            throw new InvalidOperationException("one alternate root per alternate key");
        var s = page.AsSpan();
        var attributes = content.Kind.File;
        s[OrganizationOffset] = attributes is null ? MessageOrganization
            : attributes.Organization == FixedFileAttributes.Indexed ? IndexedOrganization : RelativeOrganization;
        s[RecordTypeOffset] = attributes?.Varying == true ? (byte)'V' : (byte)'F';
        BinaryPrimitives.WriteInt32LittleEndian(s[MinimumOffset..], attributes?.MinRecordSize ?? 0);
        BinaryPrimitives.WriteInt32LittleEndian(s[MaximumOffset..], attributes?.MaxRecordSize ?? 0);
        BinaryPrimitives.WriteUInt16LittleEndian(s[KeyCountOffset..], (ushort)(attributes?.Keys.Count ?? 0));
        content.Prime.Write(s[PrimeRootOffset..]);
        content.LongFrames.Write(s[LongFramesOffset..]);
        content.Since.Write(s[SinceOffset..]);
        s[IsOnlyOneOffset] = content.IsOnlyOne ? (byte)1 : (byte)0;
        BinaryPrimitives.WriteUInt32LittleEndian(s[ContentOffset..], content.Number);
        if (content.Kind.Slots is { } layout)
        {
            BinaryPrimitives.WriteInt32LittleEndian(s[KeysOffset..], layout.SlotBytes);
            BinaryPrimitives.WriteInt32LittleEndian(s[(KeysOffset + SlotsPerExtentOffset)..], layout.SlotsPerExtent);
        }
        using var keys = new MemoryStream(page, KeysOffset, PageHeader.PageSize - KeysOffset, writable: true);
        Span<byte> pointer = stackalloc byte[PagePointer.Bytes];
        for (int k = 0; k < (attributes?.Keys.Count ?? 0); k++)
        {
            WriteKeyDescriptor(keys, attributes!.Keys[k]);
            if (k == 0) continue;
            content.Alternates[k - 1].Write(pointer);
            keys.Write(pointer);
        }
    }

    /// <summary>The content <see cref="WriteContent"/> put into <paramref name="page"/>; null for a layout no build writes.</summary>
    internal static ContentState? ReadContent(ReadOnlySpan<byte> page)
    {
        if (DecodeKind(page, KeysOffset, out var alternates) is not { } kind) return null;
        if (kind.File?.Organization == FixedFileAttributes.Relative)
        {
            var layout = new SlotLayout(BinaryPrimitives.ReadInt32LittleEndian(page[KeysOffset..]), BinaryPrimitives.ReadInt32LittleEndian(page[(KeysOffset + SlotsPerExtentOffset)..]));
            // No bytes of a slot: the records are in the prime tree.
            if (layout.SlotBytes != 0)
            {
                if (!layout.IsValid) return null;
                kind = kind with { Slots = layout };
            }
        }
        return new ContentState(BinaryPrimitives.ReadUInt32LittleEndian(page[ContentOffset..]), kind, PagePointer.Read(page[PrimeRootOffset..]), alternates, PagePointer.Read(page[LongFramesOffset..]),
            PagePointer.Read(page[SinceOffset..])) { IsOnlyOne = page[IsOnlyOneOffset] != 0 };
    }

    /// <summary>The meta <paramref name="page"/> holds as slot <paramref name="self"/>, or null when it does not
    /// validate (its checksum, its kind, its <c>self</c>, the magic and version, and a layout this build
    /// writes): a torn, foreign or never-written slot.</summary>
    public static MetaPage? Decode(ReadOnlySpan<byte> page, uint self)
    {
        if (page.Length < PageHeader.PageSize || !PageHeader.ChecksumHolds(page)) return null;
        var header = PageHeader.Decode(page);
        if (header.Kind != PageKind.Meta || header.Self != self || VersionOf(page) != FormatVersion) return null;
        if (ReadContent(page) is not { } content) return null;
        int segments = page[SegmentCountOffset], held = page[HeldOffset], start = page[StartSegmentOffset];
        if (segments is 0 or > StatementLog.MaxSegments || held == 0 || held > segments || start >= held) return null;
        var table = new LogSegment[segments];
        for (int i = 0; i < segments; i++)
            table[i] = new LogSegment(BinaryPrimitives.ReadUInt32LittleEndian(page[(SegmentsOffset + i * SegmentBytes)..]),
                BinaryPrimitives.ReadUInt32LittleEndian(page[(SegmentsOffset + i * SegmentBytes + 4)..]));
        if (!TryReadSlots(page, held, content.Kind.Slots is not null, out var slots)) return null;
        return new MetaPage(
            content.Kind,
            StoreId: new Guid(page.Slice(StoreIdOffset, 16)),
            Generation: BinaryPrimitives.ReadUInt64LittleEndian(page[GenerationOffset..]),
            PageCount: BinaryPrimitives.ReadUInt64LittleEndian(page[PageCountOffset..]),
            ReleaseMint: BinaryPrimitives.ReadUInt64LittleEndian(page[ReleaseMintOffset..]),
            TransactionMint: BinaryPrimitives.ReadUInt64LittleEndian(page[TransactionMintOffset..]),
            PrimeRoot: content.Prime,
            TransactionsRoot: PagePointer.Read(page[TransactionsRootOffset..]),
            UndoRoot: PagePointer.Read(page[UndoRootOffset..]),
            HoldingsRoot: PagePointer.Read(page[HoldingsRootOffset..]),
            FreeList: PagePointer.Read(page[FreeListOffset..]),
            PendingList: PagePointer.Read(page[PendingListOffset..]),
            Log: new LogState(table, held, new LogPosition(start, BinaryPrimitives.ReadInt32LittleEndian(page[StartOffset..]),
                BinaryPrimitives.ReadUInt64LittleEndian(page[NextSequenceOffset..]), BinaryPrimitives.ReadUInt32LittleEndian(page[ChainOffset..])),
                BinaryPrimitives.ReadUInt32LittleEndian(page[LeadOffset..])),
            AlternateRoots: content.Alternates,
            Slots: slots,
            LongFrames: content.LongFrames,
            Content: content.Number,
            ContentMint: BinaryPrimitives.ReadUInt32LittleEndian(page[ContentMintOffset..]),
            NewContent: PagePointer.Read(page[NewContentOffset..]),
            Dropped: PagePointer.Read(page[DroppedOffset..]));
    }

    private const int SlotsPerExtentOffset = 4, SparesOffset = 8;

    /// <summary>Put <paramref name="slots"/> into <paramref name="page"/>. The spare extents are where a file that has none has its keys (<paramref name="hasRoom"/>).</summary>
    private static void WriteSlots(Span<byte> page, SlotState slots, bool hasRoom)
    {
        if (!hasRoom && slots.SpareExtents.Count > 0) throw new InvalidOperationException("only the meta of a relative file has room for spare extents");
        page[FromSegmentOffset] = checked((byte)slots.From.Segment);
        BinaryPrimitives.WriteUInt16LittleEndian(page[SpareCountOffset..], checked((ushort)slots.SpareExtents.Count));
        BinaryPrimitives.WriteInt32LittleEndian(page[FromOffset..], slots.From.Offset);
        BinaryPrimitives.WriteUInt64LittleEndian(page[FromNextOffset..], slots.From.Next);
        BinaryPrimitives.WriteUInt32LittleEndian(page[FromChainOffset..], slots.From.Chain);
        BinaryPrimitives.WriteUInt32LittleEndian(page[FromLeadOffset..], slots.Lead);
        for (int i = 0; i < slots.SpareExtents.Count; i++) BinaryPrimitives.WriteUInt32LittleEndian(page[(KeysOffset + SparesOffset + i * sizeof(uint))..], slots.SpareExtents[i]);
    }

    private static bool TryReadSlots(ReadOnlySpan<byte> page, int held, bool hasRoom, out SlotState? slots)
    {
        slots = null;
        int segment = page[FromSegmentOffset], spares = BinaryPrimitives.ReadUInt16LittleEndian(page[SpareCountOffset..]);
        if (segment == NoSlots) return !hasRoom;
        if (segment >= held || spares > (hasRoom ? SlotState.MostSpare : 0)) return false;
        var spare = new uint[spares];
        for (int i = 0; i < spares; i++) spare[i] = BinaryPrimitives.ReadUInt32LittleEndian(page[(KeysOffset + SparesOffset + i * sizeof(uint))..]);
        slots = new SlotState(new LogPosition(segment, BinaryPrimitives.ReadInt32LittleEndian(page[FromOffset..]), BinaryPrimitives.ReadUInt64LittleEndian(page[FromNextOffset..]),
            BinaryPrimitives.ReadUInt32LittleEndian(page[FromChainOffset..])), BinaryPrimitives.ReadUInt32LittleEndian(page[FromLeadOffset..]), spare);
        return true;
    }

    /// <summary>What the store of <paramref name="page"/> is, and the roots of its alternate trees: the part of the layout every version of the paged format has at the same
    /// place, with the descriptors at <paramref name="keysOffset"/>. Null for a layout no build writes.</summary>
    internal static StoreKind? DecodeKind(ReadOnlySpan<byte> page, int keysOffset, out List<PagePointer> alternates)
    {
        alternates = [];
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
        // The message store records no file attributes: an M slot whose record type,
        // sizes or key count say otherwise is a slot no build wrote.
        if (message) return page[RecordTypeOffset] != (byte)'F' || min != 0 || max != 0 || keyCount != 0 ? null : StoreKind.Message;
        var keys = new List<FixedFileAttributes.KeyDescriptor>(keyCount);
        using var stream = new MemoryStream(page[keysOffset..PageHeader.PageSize].ToArray(), writable: false);
        var pointer = new byte[PagePointer.Bytes];
        for (int k = 0; k < keyCount; k++)
        {
            if (ReadKeyDescriptor(stream) is not { } key) return null;
            keys.Add(key);
            if (k == 0) continue;
            if (stream.Read(pointer, 0, pointer.Length) != pointer.Length) return null;
            alternates.Add(PagePointer.Read(pointer));
        }
        return StoreKind.Of(new FixedFileAttributes(organization, page[RecordTypeOffset] == (byte)'V', min, max, keys));
    }

    /// <summary>The version of the paged format <paramref name="page"/> says it is of, whether or not it validates; 0 when it does not carry the magic.</summary>
    public static byte VersionOf(ReadOnlySpan<byte> page) =>
        page.Length > MagicOffset + Magic.Length && page.Slice(MagicOffset, Magic.Length).SequenceEqual(Magic) ? page[MagicOffset + Magic.Length] : (byte)0;

    /// <summary>The §2023:9.1.6 fixed file attributes the paged store read through <paramref name="fs"/> records: the read half
    /// of §2023:14.9.27.4 GR10 (<i>"The implementor defines which of the fixed-file attributes are validated during the execution
    /// of the OPEN statement"</i>). It reads the meta pages and takes the kind of the newest
    /// (<see cref="MetaSlots"/>); a file with no store in it is <see cref="StoreFormat.Empty"/>, one whose meta pages carry this
    /// format's magic but name no state is <see cref="StoreFormat.Damaged"/> (the OPEN's '30'), a message store is
    /// <see cref="StoreFormat.Message"/>, and anything else is <see cref="StoreFormat.Foreign"/> ('39'): a whole-store file of
    /// format 5 included. The caller opened the stream and answers its own I/O failures (<c>FileConnector.StoreFormatAt</c>):
    /// the page layer names no host.</summary>
    public static StoreFormat Describes(Stream fs, out FixedFileAttributes? attributes)
    {
        attributes = null;
        if (fs.Length == 0) return StoreFormat.Empty;
        var pages = new byte[MetaSlots.PagesRead * PageHeader.PageSize];
        fs.Position = 0;
        fs.ReadAtLeast(pages, pages.Length, throwOnEndOfStream: false);
        var slots = MetaSlots.Of(pages, fs.Length);
        if (slots.WasNeverMade) return StoreFormat.Empty;
        if (slots.Kind is not { } kind) return slots.IsPaged ? StoreFormat.Damaged : StoreFormat.Foreign;
        // The message store is no file of §2023:9.1.6's organizations: a keyed OPEN of it is GR10's conflict ('39') and
        // a sequential I-O or EXTEND OPEN of it is the same conflict, never a misread.
        if (kind.IsMessage) return StoreFormat.Message;
        attributes = kind.RequireAttributes();
        return StoreFormat.Described;
    }

    /// <summary>The bytes the key descriptors (and the alternate roots) of <paramref name="attributes"/> occupy, measured
    /// with the one key encoder so the capacity test cannot drift from the layout.</summary>
    private static long KeyBytes(FixedFileAttributes attributes)
    {
        using var measure = new MemoryStream();
        foreach (var key in attributes.Keys) WriteKeyDescriptor(measure, key);
        return measure.Length + (long)PagePointer.Bytes * StoreKind.AlternateKeysOf(attributes);
    }

    // ── The one key codec: a key's §2023:9.1.6 fixed attributes ──────────────────────────────────────────────────────

    /// <summary>Write one key's descriptor: its segment count and (offset, length) windows, its DUPLICATES flag, its
    /// SUPPRESS WHEN value and its collation fingerprint. The one encoder of a key's §2023:9.1.6 fixed attributes (a
    /// SOURCE-phrase key is a SEQUENCE of byte windows, the concatenation of its data-name-2 operands, §2023:12.4.5.12.4 GR2
    /// and GR3). <see cref="ReadKeyDescriptor"/> is its inverse.</summary>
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
        // It is written as its exact UTF-16 code units. The meta page records what the
        // program declared, and §2023:12.4.5.3's OPEN comparison asks it back, so the encoding must be lossless over
        // the whole repertoire (UTF-16, both the alphanumeric and the national literal). Latin-1 would turn "€€" into
        // "??", and the program could not reopen the file it had just written ('39'). An Encoding would also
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
    /// its UTF-16 code units, each little-endian: the exact <see cref="string"/>, lone surrogates included.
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
