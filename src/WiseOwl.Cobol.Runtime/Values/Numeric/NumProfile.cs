// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.Values.Numeric;

/// <summary>
/// How a numeric item's capacity (the SIZE ERROR boundary) is defined. COBOL distinguishes three
/// overflow disciplines that the USAGE alone conflates (ISO §2023:8.5.1.2 / §2023:13.18.60).
/// </summary>
[GeneratedCodeCallable]
public enum NumericTruncation
{
    /// <summary>Overflow when the stored-digit count exceeds the PICTURE digit count. DISPLAY, COMP/COMPUTATIONAL,
    /// and BINARY all truncate by digit count: <c>PIC 99 COMP</c> holds 0-99, not 0-32767.</summary>
    DigitCount = 0,
    /// <summary>Overflow when the stored-digit count exceeds the packed-decimal capacity
    /// <c>2 × byteLength − 1</c>. COMP-3 / PACKED-DECIMAL.</summary>
    PackedDecimal = 1,
    /// <summary>Overflow when the value leaves the native two's-complement range of the byte width.
    /// COMP-5 / COMPUTATIONAL-5 (and the COBOL-2002 BINARY-* usages, which lower to COMP-5):
    /// <c>PIC 9(4) COMP-5</c> holds 0-65535, <c>PIC S9(4) COMP-5</c> holds −32768-32767.</summary>
    BinaryCapacity = 2,
}

/// <summary>
/// The byte representation a numeric item's storage takes, the one fact that decides what the item occupies at
/// every byte boundary: the record/group character image, a file record, a SORT key window and the REDEFINES
/// backing. <see cref="NumericTruncation"/> cannot serve this role: it
/// is the CAPACITY discipline, and DISPLAY and BINARY share <see cref="NumericTruncation.DigitCount"/> while
/// occupying entirely different bytes.
/// <para>
/// ISO/IEC 1989:2023 §2023:13.18.60.4 leaves each of these representations to the implementor and §2023:4.2.16 obliges us
/// to document the choice (Annex A.1 items 205 and 215 make USAGE BINARY's and USAGE PACKED-DECIMAL's "computer
/// storage allocation, alignment and representation of data" REQUIRED user-documentation items). These members
/// are that documentation, and the width they imply is <c>PicInfo.StorageWidth</c>, the same width
/// <c>FUNCTION BYTE-LENGTH</c> reports (§2023:15.14.4 RV1) and the same width the item occupies in a group's
/// character image (§2023:15.50.4 RV3): one width, one representation, everywhere.
/// </para>
/// </summary>
[GeneratedCodeCallable]
public enum NumericByteForm
{
    /// <summary>No byte representation: the item never reaches a character image or a file record, so a codec
    /// that is handed one must reject it loudly rather than invent bytes. No numeric usage that emits a profile
    /// carries it (USAGE INDEX takes <see cref="Binary"/>, an 8-byte occurrence-number image): it is the value
    /// of every usage without a profile, and the guard a new usage
    /// hits until somebody decides its representation. Value 0, so an unstated byte form fails loud instead of
    /// silently claiming to be DISPLAY.</summary>
    None = 0,

    /// <summary>USAGE DISPLAY (ISO §2023:13.18.60.4 GR7, "an alphanumeric coded character set shall be used to
    /// represent a data item … aligned on a character boundary"): one byte per digit POSITION, most significant
    /// first, the implied decimal point occupying no position, the sign carried per <see cref="NumProfile.SignKind"/>
    /// (an over-punch on the first/last digit, or a separate leading/trailing <c>+</c>/<c>-</c> byte that does
    /// occupy a position, §2023:13.18.52).</summary>
    Zoned = 1,

    /// <summary>USAGE BINARY / COMPUTATIONAL / COMP-5 / BINARY-CHAR..double (ISO §2023:13.18.60.4 GR4 "a radix of 2 is
    /// used", GR6, GR12): a two's-complement integer of the unscaled value in exactly
    /// <see cref="NumProfile.StorageLength"/> bytes, most significant byte first (big-endian). The width table is
    /// pinned by digit count (1-2-4-8 bytes for 1-2 / 3-4 / 5-9 / 10-18 digits) and the fixed-width usages own
    /// their width directly (GR12). Big-endian is the implementor choice §2023:13.18.60.4 GR4 asks for; it is what
    /// IBM, Micro Focus and GnuCOBOL all write for USAGE BINARY, so a data file interchanges.</summary>
    Binary = 2,

    /// <summary>USAGE PACKED-DECIMAL / COMP-3 (ISO §2023:13.18.60.4 GR11, "a radix of 10 … each digit position shall
    /// occupy the minimum possible configuration"): binary-coded decimal, two digits per byte, most significant
    /// first, with a trailing SIGN nibble in the low half of the last byte (<c>0x0C</c> positive, <c>0x0D</c>
    /// negative, and <c>0x0F</c> for an unsigned item's implied positive). The digit count is padded with a
    /// leading zero nibble when even, giving <c>Digits / 2 + 1</c> bytes.</summary>
    Packed = 3,

    /// <summary>USAGE PACKED-DECIMAL WITH NO SIGN (ISO §2023:13.18.60.4 GR11, a COBOL-2023 addition, "the
    /// representation of the data item in the storage of the computer reserves no storage for representing any
    /// sign value"): <see cref="Packed"/> without the trailing sign nibble, so <c>ceil(Digits / 2)</c> bytes with
    /// a leading pad nibble when the digit count is odd. SR31 forbids an <c>S</c> in the picture; the value is
    /// "always considered to have a zero, or positive value".</summary>
    PackedNoSign = 4,

    /// <summary>COMP-1 / FLOAT-SHORT / FLOAT-BINARY-32: the IEEE 754 binary32 interchange FORMAT, 4 bytes
    /// (the byte-form pin that admits a float leaf to group images/records). The FORMAT
    /// and the BYTE ORDER are separate spec channels: §2023:13.18.60.4 GR14 pins FLOAT-BINARY-32 to the binary32
    /// interchange format (ISO/IEC 60559) while GR13/GR21 leave COMP-1/FLOAT-SHORT to the implementor, one
    /// form serves both. Byte order: §2023:13.18.60.4 GR19 (HIGH-ORDER-LEFT = big-endian, HIGH-ORDER-RIGHT =
    /// little-endian; for the STANDARD usages the implied phrase comes from §2023:11.9.8, whose SR1 makes the
    /// no-clause default OUR documented choice, HIGH-ORDER-LEFT, Annex A.1 item 48), carried per profile by
    /// <see cref="NumProfile.FloatLittleEndian"/>. The implementor-defined usages (COMP-1/FLOAT-SHORT) are
    /// pinned big-endian, matching <see cref="Binary"/>'s byte order so a record interchanges.</summary>
    Ieee32 = 5,

    /// <summary>COMP-2 / FLOAT-LONG / FLOAT-EXTENDED / FLOAT-BINARY-64: the IEEE 754 binary64 interchange
    /// FORMAT, 8 bytes (FLOAT-EXTENDED maps to binary64, the documented GR13 subset
    /// nesting, no .NET quad). Format pinned by §2023:13.18.60.4 GR15 for FLOAT-BINARY-64, implementor-chosen
    /// (GR13/GR21) for the rest; byte order per GR19 + §2023:11.9.8 exactly as <see cref="Ieee32"/> documents:
    /// big-endian unless <see cref="NumProfile.FloatLittleEndian"/>.</summary>
    Ieee64 = 6,
}

/// <summary>
/// Where a signed numeric item presents its sign in its DISPLAY image (ISO §2023:13.18.52 SIGN / §2023:8.5.1.2): fused onto
/// the leading or trailing digit position, or in a separate leading/trailing character position. For binary/packed
/// usages the DISPLAY image carries a leading minus only when negative.
/// <para>Which characters a fused sign uses is the orthogonal axis <see cref="NumProfile.SignEncoding"/> carries:
/// conflating the two is what would make a convention option a per-position enum explosion.</para>
/// </summary>
[GeneratedCodeCallable]
public enum NumericSign
{
    /// <summary>USAGE DISPLAY default: the sign is over-punched onto the LAST digit. Which characters the punch
    /// uses is the orthogonal axis <see cref="NumProfile.SignEncoding"/> carries: this member is
    /// the POSITION only.</summary>
    TrailingOverpunch = 0,
    /// <summary>USAGE DISPLAY, SIGN LEADING (no SEPARATE): over-punched onto the first digit.</summary>
    LeadingOverpunch = 1,
    /// <summary>USAGE DISPLAY, SIGN LEADING SEPARATE: a leading <c>+</c>/<c>-</c> character (always present).</summary>
    LeadingSeparate = 2,
    /// <summary>USAGE DISPLAY, SIGN TRAILING SEPARATE: a trailing <c>+</c>/<c>-</c> character (always present).</summary>
    TrailingSeparate = 3,
    /// <summary>Binary/packed (COMP/COMP-3/COMP-5): a leading <c>-</c> only when negative; positive/zero is bare.</summary>
    BinaryMinus = 4,
}

/// <summary>
/// The compact, runtime-facing numeric profile of a COBOL data item: just enough to scale, round and bound-check
/// a value, and to lay it out at a byte boundary. The Wise Owl COBOL compiler builds it directly from a <c>PicInfo</c>
/// (digits, scale, sign, usage→capacity discipline, usage→byte form) and threads it into every numeric store
/// so arithmetic obeys the receiver's PICTURE+USAGE (truncation / ROUNDED / SIZE ERROR) and into the record-image
/// codec so the item occupies its true bytes.
/// <para><b>Three orthogonal axes, and conflating any two is a defect:</b> <see cref="Truncation"/> is the
/// CAPACITY discipline (where SIZE ERROR bites), <see cref="ByteForm"/> is the byte representation (what the
/// item occupies in a record), and <see cref="SignKind"/> is the SIGN presentation. DISPLAY and BINARY share one
/// truncation discipline and differ entirely in representation, so reading one for the other would make the record image
/// disagree with <c>FUNCTION BYTE-LENGTH</c>.</para>
/// </summary>
[GeneratedCodeCallable]
public readonly record struct NumProfile
{
    /// <summary>Count of digit positions in the PICTURE (the '9' count; integer + fraction).</summary>
    [GeneratedCodeCallable]
    public required int Digits { get; init; }

    /// <summary>The net signed fraction scale: V-fraction digits, plus leading-P positions, minus trailing-P
    /// positions (ISO §2023:13.18.40). May be NEGATIVE: a trailing-P item (e.g. <c>99P</c>) stores digits that are
    /// multiples of 10^|scale|; leading P (e.g. <c>P(4)9</c>) puts the point left of every digit. The runtime rescales
    /// to this scale natively (a single signed scale is the one canonical representation, no separate P fields).</summary>
    [GeneratedCodeCallable]
    public required int FractionDigits { get; init; }

    /// <summary>Whether the item carries an operational sign (PIC S or a SIGN clause).</summary>
    [GeneratedCodeCallable]
    public required bool Signed { get; init; }

    /// <summary>How the sign is represented in the DISPLAY image (only consulted when <see cref="Signed"/>).</summary>
    [GeneratedCodeCallable]
    public NumericSign SignKind { get; init; }

    /// <summary>The over-punch convention this item's compiled program uses (Annex A.1 items 177 and 178,ISO §2023:13.18.52.4 GR4 / GR5 b). Consulted only for an
    /// over-punched sign (<see cref="NumericSign.TrailingOverpunch"/> / <see cref="NumericSign.LeadingOverpunch"/>)
    /// since §2023:13.18.52.4 GR6b pins the SEPARATE signs to '+'/'-' with no latitude. Orthogonal to
    /// <see cref="SignKind"/>, which is the sign's POSITION: the four combinations are all reachable.
    /// <para><see cref="SignEncoding.Ibm"/> (value 0) is the default and the documented one, so a profile
    /// that does not state it (including the runtime's own hand-built decoders, which are all unsigned) is the
    /// IBM/Micro Focus convention.</para></summary>
    [GeneratedCodeCallable]
    public SignEncoding SignEncoding { get; init; }

    /// <summary>Which capacity discipline bounds the value (the SIZE ERROR boundary).</summary>
    [GeneratedCodeCallable]
    public required NumericTruncation Truncation { get; init; }

    /// <summary>The item's byte representation: what it occupies in a record image, a file record, a SORT key
    /// window and a REDEFINES backing. <c>required</c> deliberately: it cannot be inferred from
    /// <see cref="Truncation"/> (DISPLAY and BINARY are both <see cref="NumericTruncation.DigitCount"/>), and a
    /// profile built without stating it would silently claim to be one byte per digit. Every profile the compiler
    /// emits states it; the runtime's own hand-built profiles are character-image decoders and state
    /// <see cref="NumericByteForm.Zoned"/>.</summary>
    [GeneratedCodeCallable]
    public required NumericByteForm ByteForm { get; init; }

    /// <summary>The effective FLOAT-BINARY endianness for a STANDARD binary floating-point item
    /// (<see cref="NumericByteForm.Ieee32"/>/<see cref="NumericByteForm.Ieee64"/> under USAGE
    /// FLOAT-BINARY-32/-64): <c>true</c> = HIGH-ORDER-RIGHT, the item's interchange bytes are LITTLE-endian
    /// (ISO §2023:13.18.60.4 GR19b); <c>false</c> = HIGH-ORDER-LEFT / big-endian, GR19a, and the documented
    /// implied-phrase default when no OPTIONS FLOAT-BINARY clause is specified (§2023:11.9.8.3 SR1 makes that
    /// default the implementor's REQUIRED-documented choice, Annex A.1 item 48). Always <c>false</c> for the
    /// implementor-defined float usages (COMP-1/COMP-2/FLOAT-SHORT/-long/-extended, GR13/GR21, pinned
    /// big-endian regardless of the clause, which speaks only to the standard usages, GR19c). Set at bind by
    /// <c>PicInfo.FloatItem</c>: the one place the §2023:11.9.8 implied-phrase rule is applied.</summary>
    [GeneratedCodeCallable]
    public bool FloatLittleEndian { get; init; }

    /// <summary>Is the item described with a standard floating-point usage, FLOAT-BINARY-32 or FLOAT-BINARY-64? The byte form does not tell it from
    /// FLOAT-SHORT and FLOAT-LONG, and a conversion to decimal differs (<see cref="FloatKind"/>, §2023:14.6.8.2 GR1 and GR2).</summary>
    [GeneratedCodeCallable]
    public bool StandardFloat { get; init; }

    /// <summary>Is the item of a usage native arithmetic applies to (§2002:8.8.1.3, §2014:8.8.1.3): BINARY-CHAR, BINARY-SHORT, BINARY-LONG, BINARY-DOUBLE, FLOAT-SHORT, FLOAT-LONG or
    /// FLOAT-EXTENDED? A binary item of those has no PICTURE and holds numbers of as many digits as the greatest of its container, some of which are past it; the digits of a PICTURE
    /// always fit the container they choose.</summary>
    internal bool IsNativeUsage => ByteForm is NumericByteForm.Ieee32 or NumericByteForm.Ieee64 ? !StandardFloat
        : Truncation is NumericTruncation.BinaryCapacity && StorageLength <= 8 && Pow10.AsWide(Digits) - 1 > (Int128.One << (8 * StorageLength - (Signed ? 1 : 0))) - 1;

    /// <summary>What the content of an item of this floating-point description is where it converts to decimal.</summary>
    internal FloatKind FloatKind => StandardFloat ? FloatKind.Standard : ByteForm is NumericByteForm.Ieee32 ? FloatKind.Short : FloatKind.Long;

    /// <summary>Storage width in bytes: used for <see cref="NumericTruncation.PackedDecimal"/> capacity
    /// (2n−1 digits) and <see cref="NumericTruncation.BinaryCapacity"/> two's-complement range, and it is the
    /// exact width <see cref="NumericByteForm.Binary"/> / <see cref="NumericByteForm.Packed"/> /
    /// <see cref="NumericByteForm.PackedNoSign"/> lay out. Zero for <see cref="NumericByteForm.Zoned"/>,
    /// whose width is <see cref="Digits"/> plus a separate-sign position (the digit run is its own byte form).</summary>
    [GeneratedCodeCallable]
    public int StorageLength { get; init; }

    /// <summary>The signed fractional scale a value is rescaled/rounded to when stored into this item: the net
    /// <see cref="FractionDigits"/> (V fraction + leading P − trailing P). May be negative; <see cref="CobolNum.Rescale"/>
    /// handles a negative scale natively.</summary>
    public int FractionScale => FractionDigits;

    /// <summary>True when this item's byte image can hold a value the signed <see cref="Int128"/> decode lane cannot
    /// represent: an UNSIGNED 16-byte radix-2 image, whose [0, 2^128) container range (the item
    /// owns its full container) reaches past <see cref="Int128.MaxValue"/>. <see cref="NumericImage.ParseImage"/> returns such a value
    /// reinterpreted (bit-identical but NEGATIVE at or above 2^127) so a reader that orders decoded values (a
    /// SORT/MERGE key column) must take the <see cref="NumericImage.ParseImageU128"/> lane instead. The
    /// runtime twin of the compiler's <c>PicInfo.IsUnsignedWideBinary</c>, stated over the image rather than the
    /// carrier: a narrower unsigned binary image fits Int128 whole, and a signed one is ordered by its sign.</summary>
    public bool ImageExceedsInt128 => ByteForm == NumericByteForm.Binary && !Signed && StorageLength >= 16;

    /// <summary>The run-time statement of "the same PICTURE, SIGN and USAGE" for two numeric items:
    /// §2023:14.8.3.3 requires a RETURNING receiver to have "the same … PICTURE, SIGN, and USAGE clauses" as the sender and
    /// §2023:14.8.2.3.2 rule 2 the same for a BY REFERENCE formal; it is what a dynamic Format-1 CALL can compare, since
    /// the two sides are compiled apart and the compile-time check (<c>PictureClauseIdentity</c>, over
    /// <c>PicInfo</c>) has nothing to read. The profile states exactly those three: the digit positions and the
    /// fraction (the PICTURE), the operational sign and where it sits (the SIGN, consulted only when signed) and the
    /// capacity discipline, the byte form and a FLOAT-BINARY item's endianness (the USAGE). The over-punch convention is a property of the compiled
    /// PROGRAM, not of the item (<see cref="SignEncoding"/>), so it is not a clause and is not compared.</summary>
    /// <param name="other">The description of the other item.</param>
    public bool ConformsTo(in NumProfile other) =>
        Digits == other.Digits && FractionDigits == other.FractionDigits
        && Signed == other.Signed && (!Signed || SignKind == other.SignKind)
        && Truncation == other.Truncation && ByteForm == other.ByteForm && FloatLittleEndian == other.FloatLittleEndian;
}
