// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Runtime.Values;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// The record area of one file connector: the record description's measures (the area's width, the RECORD IS VARYING bounds of ISO
/// §2023:13.18.43.4 GR9/GR10, the maximum size the descriptions specify), its category (§2023:14.9.30.4 GR15's national
/// area) and its DEPENDING phrase, the CURRENT RECORD a READ made available, and the one shaping of a record image to the
/// area: the fit and the all-spaces area a READ hands back, the trim a line-oriented WRITE sheds, and the stored image a
/// WRITE or REWRITE keeps. Every organization's connector owns one (<see cref="FileConnector.Area"/>).
/// <para>It holds no medium and sets no I-O status: a record the area refuses (<see cref="Stored"/> null, a length
/// <see cref="RecordLengthConflicts"/> names) is the connector's to report, and the connector
/// holds no record-area field of its own.</para>
/// </summary>
internal sealed class RecordArea
{
    internal RecordArea(int width, int varyMin, int varyMax)
    {
        Width = width < 1 ? 1 : width;
        VaryMin = varyMin;
        VaryMax = varyMax;
    }

    /// <summary>The record area's width in character positions (at least one).</summary>
    public int Width { get; }

    /// <summary>The RECORD IS VARYING minimum (ISO §2023:13.18.43.4 GR9/GR10); −1 for fixed-length records.</summary>
    public int VaryMin { get; }

    /// <summary>The RECORD IS VARYING maximum (ISO §2023:13.18.43.4 GR9/GR10); −1 for fixed-length records.</summary>
    public int VaryMax { get; }

    /// <summary>True when the FD declares RECORD IS VARYING (the store then length-frames records).</summary>
    public bool IsVarying => VaryMin >= 0;

    /// <summary>The maximum size of a record of the file, when it exceeds the record area's character width:
    /// ISO §2023:14.9.30.4 GR14/GR15's truncation bound ("the record is truncated on the right to the maximum size").
    /// Zero (the default) means <see cref="Width"/>, which is the bound for every file whose records all have a
    /// character window. Two files reach past it, both registered from <c>FileModel.RecordReadBound</c>: a file with a
    /// variable-length record (D-FRA), whose descriptions' maximum exceeds the character width, and a
    /// file whose Format 2 RECORD clause's integer-3 exceeds every record description (GR15's
    /// "maximum size specified by the record description entries" is read as the record sizes the RECORD clause
    /// gives them, §2023:13.18.43.4 GR2 and GR7);
    /// such a record's positions past <see cref="Width"/> are kept by <see cref="WithAreaTail"/>. Set once, at
    /// registration.</summary>
    public int RecordMax { get; internal set; }

    /// <summary>GR14/GR15's "maximum size specified by the record description entries".</summary>
    public int MaxRecordSize => RecordMax > Width ? RecordMax : Width;

    /// <summary>§2023:14.9.30.4 GR15's record-area category: true when the record area is "specified implicitly or
    /// explicitly as national", set by the emitter right after registration for exactly those files.
    /// It decides which SPACE the short-record pad below uses, and nothing else. It is a property of the
    /// FD's record description, not of the physical file, so it is declared once per connector rather than
    /// re-derived per read.</summary>
    public bool National { get; internal set; }

    /// <summary>The FD's RECORD clause carries a DEPENDING phrase: set by the emitter right after registration for
    /// exactly those files, the <see cref="National"/> pattern. §2023:14.9.51.4 GR21 strips a
    /// line sequential record's trailing spaces only for a file description "not containing a RECORD clause with the
    /// DEPENDING phrase"; GR22 says such a record is transferred at data-name-1's length, spaces included. So an
    /// area with this property never trims (<see cref="TrimRecordEnd"/>).</summary>
    public bool LengthFromDepending { get; internal set; }

    /// <summary>The one test of a READ's RECORD length conflict, for every organization: true when the
    /// <paramref name="length"/> of the record just read lies outside the minimum and maximum record size of this connector's
    /// description, the RECORD IS VARYING bounds (<see cref="VaryMin"/>, <see cref="VaryMax"/>), else the record area's width
    /// and the largest the description's records reach (<see cref="MaxRecordSize"/>). §1985:VIII.4.5.4 GR16 and §1985:IX.4.5.4 GR18:
    /// "the READ statement is successful and an I-O status is set indicating a record length conflict has occurred", which
    /// §1985:IX.1.3.4 GRL2.1 and §1985:VIII.1.3.4 GRL2.1 give as '04'; the same condition is §2023:14.9.30.4 GR14 and GR15
    /// (<see cref="FileStatusCode.RecordLengthShortLong"/>). The size is the reading connector's own (the fixed file attribute
    /// §1985:II.2.1 names, "the minimum and maximum logical record size") and docs/conformance DOC-A.1-129 holds that the
    /// relative and indexed OPEN validates it against the physical file's meta; the READ asks it too because a ZERO-BYTE
    /// file has no meta to validate against (<see cref="StoreFormat.Empty"/>), so a record another connector writes
    /// later can be outside it.</summary>
    public bool RecordLengthConflicts(int length) =>
        IsVarying ? length < VaryMin || length > VaryMax : length < Width || length > MaxRecordSize;

    // ── The current record (ISO §2023:13.18.43.4 GR15/GR16) ─────────────────────────────────────────────────────────

    /// <summary>The length of the record the most recent READ delivered to the record area (ISO §2023:13.18.43.4 GR15; the
    /// RECORD VARYING DEPENDING item receives it after a READ): the physical record's length, except that a record longer
    /// than the RECORD IS VARYING maximum is delivered truncated to that maximum (§1985:VIII.4.5.4 GR16), so
    /// after such a READ it is <see cref="VaryMax"/>. A rule about the
    /// record that is read, the size of the record a REWRITE replaces (§2023:14.9.35.4 GR16), the size SORT and MERGE test,
    /// asks <see cref="RecordReadLength"/>, never this.</summary>
    public int LastReadLength => CurrentRecord.Length;

    /// <summary>"the number of bytes in the record that is read" (§2023:14.9.30.4 GR14, GR15; §2014:14.9.29.3 GR14, §2002:14.8.29.3 GR13), before
    /// the READ truncates it: greater than <see cref="LastReadLength"/> only when the record is longer than the maximum size. It is
    /// "the size of the record read" that an implicit release tests against the sort-merge file's largest and smallest record
    /// (§2023:14.9.40.4 GR12 b), §2023:14.9.24.4 GR7 b)). Written only through <see cref="NoteRecordRead"/>.</summary>
    public int RecordReadLength { get; private set; }

    /// <summary>The CURRENT RECORD: the record the most recent successful READ made available, at its own
    /// length (never fitted to the record area): §2023:13.18.43.4 GR16's "number of bytes in the current record". A record longer
    /// than the RECORD IS VARYING maximum is the current record truncated to that maximum (§2023:14.9.30.4 GR14).
    /// The record area's character image is this record fitted to <see cref="Width"/>; an out-of-line
    /// record of the area (a dynamic-length record or a variable-length group, docs/conformance/7
    /// determination D-FRA) has no window over that image and receives this instead, so its
    /// dynamic members are not truncated to the character area nor padded with the area's filler.</summary>
    public string CurrentRecord { get; private set; } = "";

    /// <summary>The extent table the current record was sent with (determination D-FRA (v)),
    /// where each variable-length component of the variable-length group that wrote it ended, or null when the
    /// record carries none (it was written through a record with no variable-length components, or the
    /// organization frames no table, a LINE SEQUENTIAL line, a fixed-length block). An out-of-line
    /// variable-length group record decomposes <see cref="CurrentRecord"/> by it. Written only through
    /// <see cref="NoteRecordRead"/>, beside the record it describes.</summary>
    public RecordExtents? CurrentRecordExtents { get; private set; }

    /// <summary>The one writer of <see cref="CurrentRecord"/> and <see cref="RecordReadLength"/>: every
    /// organization's successful READ reports the record it made available here.</summary>
    /// <param name="record">The record, not yet truncated to the RECORD IS VARYING maximum.</param>
    /// <param name="extents">The extent table it was sent with, or null.</param>
    /// <param name="readLength">The number of bytes in the record that is read, when <paramref name="record"/> is already
    /// the part of it this READ delivers (a line longer than the maximum size); null when it is the whole record.</param>
    public void NoteRecordRead(string record, RecordExtents? extents, int? readLength = null)
    {
        RecordReadLength = readLength ?? record.Length;
        // A record longer than the RECORD IS VARYING maximum is delivered truncated on the right to it (§1985:VIII.4.5.4 GR16,
        // §1985:IX.4.5.4 GR18, §1985:VII.4.4.4 GR13), so "the number of character positions in the record just read" that the
        // DEPENDING ON item indicates (§1985:VII.3.8.4 GR11) is the delivered record's, never above the maximum.
        bool truncated = IsVarying && record.Length > VaryMax;
        CurrentRecord = truncated ? record[..VaryMax] : record;
        CurrentRecordExtents = truncated ? null : extents;   // the table describes the record it was sent with (Framed)
    }

    // ── Record-area shaping ──────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Pad/truncate to the record width: the record-AREA image a READ makes available (a shorter
    /// varying record space-fills the area; the length it was delivered at is <see cref="LastReadLength"/>, the length
    /// of the record that was read is <see cref="RecordReadLength"/>).
    /// <para>A national record area pads with the national space (ISO §2023:14.9.30.4 GR15, "If the record-area
    /// associated with file-name-1 is specified implicitly or explicitly as national, a trailing space is defined
    /// to be the national space character"). This channel carries one CHARACTER per BYTE, and a
    /// national space is the two bytes 0x00 0x20 (§2023:13.18.60.4 GR8 leaves the size to the implementor, D-N1 pins
    /// two, UTF-16BE), so the pad is written as the pair, aligned to the AREA's own even byte boundary: the
    /// national positions of the area start at even offsets, and an odd short read leaves a half position whose
    /// content §2023:14.9.30.4 GR14/GR15 do not define. Padding the bytes with 0x20 instead would manufacture
    /// U+2020 characters: the identical trap <c>NationalImage.StoreWindow</c> documents on the write side.</para></summary>
    public string Fit(string s) => FitRecord(s, Width, National);

    /// <summary>The one RECORD fit: the alphanumeric fill (§2023:14.9.30.4 GR15: "a trailing space
    /// is defined to be the alphanumeric space character"), or GR15's national one, both
    /// <see cref="RecordFill.Fit"/>, which the SORT/MERGE transfers' own short-record fill shares.
    /// Every site that pads a record image to a declared span routes through it, so the two fills cannot diverge.
    /// Truncation is identical in both (GR15's over-length arm truncates "on the right to the maximum size", in bytes).
    /// <para><paramref name="national"/> says which category the rule being applied keys on, and each caller names
    /// it: the READ side and a record area at rest are the AREA's category (<see cref="National"/>, GR15,
    /// "the record-area associated with file-name-1"), while a WRITE or REWRITE is keyed on record-name-1
    /// (§2023:14.9.51.4 GR22, §2023:14.9.35.4 GR17c), its own category, which an FD with both a national and an alphanumeric
    /// record description does not share with the area.</para></summary>
    public static string FitRecord(string s, int width, bool national) => RecordFill.Fit(s, width, national);

    /// <summary>The RECORD AREA in its all-spaces state, what an unsuccessful READ hands back in place of a
    /// record (§2023:14.9.30.4 GR18: its content is then undefined, and the connector offers spaces). It is
    /// <see cref="FitRecord"/> of the empty image, so a national record area holds national spaces and never
    /// U+2020 positions a byte-level <c>new string(' ', n)</c> manufactures (the sibling of the key
    /// pad in <see cref="IndexedConnector"/>): one pad, one trim, keyed on the area's category.
    /// <para>Built once per category and kept: a string is immutable and the width is fixed for the
    /// area's life, so every READ that hands back the blank area (and every READ that starts from it) shares
    /// one instance instead of allocating a record-sized string per statement.</para></summary>
    public string BlankRecordArea()
    {
        bool national = National;
        if (_blankRecordArea is null || _blankRecordAreaNational != national)
        {
            _blankRecordArea = FitRecord("", Width, national);
            _blankRecordAreaNational = national;
        }
        return _blankRecordArea;
    }

    /// <summary>The kept <see cref="BlankRecordArea"/> and the area category it was built for.</summary>
    private string? _blankRecordArea;
    private bool _blankRecordAreaNational;

    /// <summary>The one trailing-space TRIM of a record image on the way out to a line-oriented stream: the
    /// inverse of <see cref="FitRecord"/>'s pad, and it has to shed the same space. A national
    /// record area's trailing space is the national space, the two bytes 0x00 0x20 (§2023:14.9.30.4 GR15;
    /// §2023:13.18.60.4 GR8 / D-N1), so it sheds in pairs from the area's own even byte boundary: a plain
    /// <c>TrimEnd</c> would remove only the 0x20 of the last pair and stop at its 0x00, leaving an odd-length
    /// record with half a national position on disk (`01 L-REC PIC N(5).` holding N"AB" would write nine
    /// bytes, `00 41 00 42 00 20 00 20 00`).
    /// <para><paramref name="national"/> is the category of the record being written, §2023:14.9.51.4 GR21: "If
    /// record-name-1 is specified implicitly or explicitly as alphanumeric, a space is defined to be the alphanumeric
    /// space character. If record-name-1 is specified implicitly or explicitly as national, a space is defined to be
    /// the national space character", and not the area's category: an FD that carries a national record
    /// description AND an alphanumeric one writes each with its own space.</para></summary>
    /// <param name="image">The record to write.</param>
    /// <param name="national">Whether the record is of class national.</param>
    /// <param name="alphanumericSpace">The alphanumeric space character of <paramref name="image"/>: the native one, except for a record already in the
    /// coded character set of a CODE-SET clause (<see cref="RecordFormat.MediumSpace"/>).</param>
    public string TrimRecordEnd(string image, bool national, char alphanumericSpace = ' ')
    {
        // §2023:14.9.51.4 GR22: a DEPENDING-phrase file keeps the record at data-name-1's length, GR21's strip does not apply.
        if (LengthFromDepending) return image;
        // GR21's "spaces" are the alphanumeric SPACE CHARACTER only: <c>TrimEnd</c> would strip every Unicode White_Space
        // character too, so a trailing U+00A0 (a member of the line sequential character set, DOC-A.1-115) would vanish.
        if (!national) return image.TrimEnd(alphanumericSpace);
        int n = image.Length & ~1;                                  // whole national positions only
        while (n >= 2 && image[n - 2] == '\0' && image[n - 1] == ' ') n -= 2;
        return image[..n];
    }

    /// <summary>A RECORD sent to a file of fixed-length records, in the FIXED form those records have (determination
    /// D-FRA (vi)). The sending side of a WRITE / REWRITE hands every connector the same thing: a
    /// variable-length group record's contiguous image with the extent table of its layout. A connector of
    /// VARIABLE-length records frames both (D-FRA (v)); a FIXED connector cannot, because §2023:13.18.43.4 GR6 and §2023:9.1.6
    /// make its records one size and its record type and size fixed attributes that a second program describing
    /// the file with a plain <c>PIC X(n)</c> shares, so it carries the record in the one shape every record of the
    /// file has (<see cref="CobolContiguousLayout.ToFixedForm"/>), and the table, which described the contiguous
    /// image, is spent: it is returned null, so nothing downstream frames or keys by it. Asked at the two places a
    /// program's record area enters a connector: the registry's governed WRITE and REWRITE entries, above the
    /// organizations, and <c>IndexedConnector.AreaKey</c> for a key a statement reads from the record area. A record
    /// with no table (a character-window record, a dynamic-length elementary record) comes back as it is (its
    /// <see cref="Fit"/> already is its fixed form) and so does any record sent to a file of variable-length
    /// records.</summary>
    public (string Image, RecordExtents? Extents) FixedForm(string image, RecordExtents? extents) =>
        !IsVarying && extents?.Layout is { } layout && layout.ToFixedForm(image, extents) is var form
        && !ReferenceEquals(form, image) ? (form, null) : (image, extents);

    /// <summary>The RECORD AREA past the program's storage: the record a REWRITE replaces,
    /// at the length the statement names, with its positions past the sent <paramref name="image"/> taken from
    /// <see cref="CurrentRecord"/>. §2023:13.18.43.4 GR2 makes the RECORD clause the size of the records in the record area,
    /// and §2023:13.18.43.3 SR4 lets every record description be narrower than integer-3, so a record the READ delivered whole up to
    /// integer-3 (<see cref="RecordMax"/>) occupies positions of the record area that no record description, and so no
    /// storage of the program, covers: the connector holds them as the current record's tail, and a REWRITE of a
    /// DEPENDING length past the description writes them back as they were read, never as the space fill
    /// <see cref="FitRecord"/> gives positions the record area does not hold. Only past the area's own
    /// <see cref="Width"/> (positions inside it are the program's, and the image carries them) and only for a record
    /// sent with no extent table (an out-of-line record's table describes the image it was sent as).</summary>
    public string WithAreaTail(string image, int length, RecordExtents? extents) =>
        extents is null && length > image.Length && image.Length >= Width && CurrentRecord.Length > image.Length
            ? image + CurrentRecord[image.Length..Math.Min(length, CurrentRecord.Length)]
            : image;

    /// <summary>Is <paramref name="bytes"/> outside the sizes the RECORD clause of a file of variable-length records allows
    /// (§2023:13.18.43.4 GR14, GR19)? A file of fixed-length records has no range: every record is integer-1 bytes (GR6).</summary>
    public bool OutsideRange(int bytes) => IsVarying && (bytes < VaryMin || bytes > VaryMax);

    /// <summary>The stored image of a record being written: a varying record keeps exactly its declared length
    /// (ISO §2023:13.18.43.4 GR13, truncate/pad the area image to it); a fixed record fills the record width. Returns
    /// null (→ '44') when a varying length violates the declared bounds (GR14 / §2023:14.9.35.4 GR20).</summary>
    public string? Stored(string image, int length)
    {
        if (!IsVarying) return Fit(image);
        int len = length >= 0 ? length : image.Length;
        if (OutsideRange(len)) return null;
        return image.Length == len ? image : image.Length > len ? image[..len] : FitRecord(image, len, National);   // the one pad
    }

    /// <summary>A record about to be stored, with the extent table it was sent with (determination D-FRA (v))
    /// when <paramref name="stored"/> is still the image that table describes. A record
    /// <see cref="Stored"/> truncated or padded (a RECORD VARYING DEPENDING length, a fixed-length record width)
    /// is not the image the variable-length group composed, so it is stored without one: a table that
    /// misdescribed it would place a key, or split the record, at characters that are not there.</summary>
    public static StoredFrame Framed(string stored, string image, RecordExtents? extents) =>
        new(stored, stored.Length == image.Length ? extents : null);
}
