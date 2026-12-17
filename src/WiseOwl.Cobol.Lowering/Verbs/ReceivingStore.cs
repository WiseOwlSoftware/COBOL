// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE ELEMENTARY CHARACTER RECEIVING STORE — the ONE place the MOVE rules' store of a character string into an
/// elementary alphanumeric or national receiving operand is decided, for every verb that transfers "according to
/// the rules for the MOVE statement".
/// <para>Two arms, and the second is why this class exists. A fixed-length receiver takes the string
/// left-justified, space-filled or truncated on the right to its width (a JUSTIFIED one right-justified —
/// §2023:14.9.25.4 GR6c). A DYNAMIC-LENGTH receiver takes it WHOLE: §2023:14.9.25.4 GR8 routes every MOVE into one through
/// §2023:8.5.1.10.4 — "If a dynamic-length elementary item is a receiving operand and is not reference-modified, the
/// new value becomes the content of the item. The new length of the dynamic-length elementary item is determined
/// by the length of new content" and "If the maximum length is reached, the value is truncated on the right as
/// necessary." A dynamic-length item's PICTURE is ONE symbol (§2023:13.18.19.3 SR1), so a store that fits the string to
/// the PICTURE's width writes exactly one character — which is what UNSTRING and ACCEPT did, because each carried
/// its own private copy of the fixed-length arm and only <see cref="MoveEmitter"/> knew the dynamic one.</para>
/// <para>A REFERENCE-MODIFIED dynamic-length item is §2023:8.5.1.10.4's other case — "treated as a fixed-length data
/// item whose length is the dynamic-length elementary item's current length" — and never reaches here: every
/// caller routes a <c>RefModPlace</c> through <c>PlaceRenderer.Write</c>'s splice first.</para>
/// <para>No emitter under <c>WiseOwl.Cobol.Lowering/Verbs</c> builds either store
/// itself, so the next MOVE-rules verb inherits the dynamic arm instead of re-deriving the fixed one.</para>
/// </summary>
internal static class ReceivingStore
{
    /// <summary>The store expression for <paramref name="sendingChars"/> (a C# string expression holding the
    /// sending operand's characters) into the elementary alphanumeric / national <paramref name="target"/>.
    /// <paramref name="width"/> is the fixed-length receiver's width expression (its PICTURE length, or an
    /// ANY LENGTH receiver's runtime length); a dynamic-length receiver has no width and ignores it.</summary>
    public static string Characters(DataItem target, string sendingChars, string width) =>
        target.IsDynamicLength
            ? RuntimeApi.DynStore(sendingChars, target.DynMaxSize.ToString())
            // ⛔ A BOOLEAN receiver is never stored through here: the area a GR4 group move fits is decoded and converted
            // to boolean positions by StorageCharacters (D-B5), and an elementary character
            // MOVE takes ElementaryMoveConverter.CharacterStore's StrStoreBoolean. The fit here pads with spaces and the
            // conversion makes every space a boolean zero, which is the §2023:14.6.8.6 zero fill.
            : RuntimeApi.StrStoreAligned(sendingChars, width, target.Justified);

    /// <summary>Whether <paramref name="item"/>'s storage AREA (the bytes a GR4 group move fits, <see cref="StorageBytes"/>)
    /// IS its characters — the pass-through arm of <see cref="DecodedStorage"/>, which decodes a NATIONAL item's UTF-16BE
    /// pairs and a USAGE BIT item's packed bits and takes every other string-backed item's bytes as they are. The ONE
    /// spelling of that test, asked by <see cref="SliceStorageArea"/>; <see cref="DecodedStorage"/>' decoding arms are
    /// its complement.</summary>
    private static bool AreaHoldsCharacters(DataItem item) =>
        item.OperandPic is not { Usage: Usage.National or Usage.Bit };

    /// <summary>⚖ DETERMINATION D-DL2 (docs/CONFORMANCE.md §3) — the SIZE of a dynamic-length
    /// RECEIVING operand, wherever a statement's rules are written over "the number of character positions in"
    /// the receiver rather than over a MOVE (STRING §2023:14.9.43.4 GR6/GR8, UNSTRING §2023:14.9.48.4 GR11b, ACCEPT format 1
    /// §2023:14.9.1.4 GR3/GR4), is its MAXIMUM size (§2023:8.5.1.10.1). §2023:8.5.1.10.4 fixes a dynamic-length item's size only
    /// as a SENDING operand or a reference-modified one (its current length); as a receiver §2023:8.5.1.10.1 says the
    /// number of character positions "may vary during program execution", and the current length would make an
    /// empty item unwritable by STRING — every character an overflow (measured before this fix).</summary>
    public static int DynamicReceivingSize(DataItem target) => target.DynMaxSize;

    /// <summary>The width of an ANY LENGTH receiving operand — its CARRIER's current length, because ISO §2023:13.18.2.4
    /// GR1 b) makes n "the length of the corresponding argument or returning item of the activating runtime
    /// element", never the one symbol its PICTURE spells. The ONE spelling, read by the
    /// MOVE store (<c>MoveEmitter</c>) and by <see cref="ExaminationSize"/>, so the size a statement examines and
    /// the size it stores cannot disagree about the same receiver.</summary>
    public static string AnyLengthWidth(Place target) => $"{PlaceRenderer.Read(target)}.Length";

    /// <summary>⛔ THE ELEMENTARY STORAGE-AREA STORE — the receiving inverse of
    /// <see cref="Emit.StorageImage.Of"/>, arm for arm. Every transfer that deposits
    /// an item's STORAGE bytes into an elementary receiving area without converting the representation asks it:
    /// a GROUP MOVE into an elementary receiver (ISO §2023:14.9.25.4 GR4 — "there is no conversion of data from one
    /// form of internal representation to another") and a READ / RETURN that makes the record available in an
    /// ELEMENTARY record area (§2023:14.9.30.4 GR13c; §2023:14.9.34.4 GR3). <paramref name="area"/> is the receiving
    /// area's bytes, already fitted by the caller's own rule (a MOVE's alphanumeric fill, a READ's GR15 record
    /// fill); <paramref name="positions"/> is the receiver's position count in its own units. The receiver's
    /// representation is DECODED FROM the bytes: a NATIONAL item's UTF-16BE pairs through the ONE inverse
    /// <c>NationalImage.ReadWindow</c> (D-N1), a USAGE BIT item's packed bits through <c>CobolBits.Unpack</c>, and
    /// a NATIVE numeric carrier (zoned, radix-2, BCD, IEEE — any byte form, including the national-form numeric
    /// of §2023:13.18.60.3 SR12, whose decoded characters are its zoned digit run) through
    /// <see cref="Emit.NumericRenderer.CarrierOfImage"/>, the ONE crossing decode. Every string-backed shape —
    /// alphanumeric [edited], numeric-edited, a StoreAsImage numeric, a Tier-B view or a numeric image place
    /// (whose Write IS the decode) — stores the characters as they are; a BOOLEAN item (display or national) converts
    /// the decoded characters to boolean positions first (D-B5, <see cref="StorageCharacters"/>).
    /// <para>The MOVE and READ arms share it, so neither mis-decodes: a BINARY / PACKED receiver is not read
    /// with the ZONED parser (<c>StoreDisplay</c>, which would read the bytes 00 07 moved into <c>PIC 9(4) COMP</c> as 0),
    /// a float receiver takes a float store (no CS1503), and an elementary numeric record is decoded here
    /// rather than by a national / character-only shape (CS0029).</para></summary>
    public static string StorageArea(Place target, string area, string positions) =>
        WriteDecoded(target, StorageCharacters(target.Item, area, positions));

    /// <summary>⛔ THE VERBATIM STORAGE-IMAGE STORE — <see cref="StorageArea"/> for an area that is another description of
    /// storage the item shares, so the item takes the image's decoded characters EXACTLY and no boolean conversion
    /// is applied. D-B5 converts every STORE of characters into a boolean item; a
    /// record area shared with other records (§2023:13.18.33.4 GR3: every level-1 entry of the file implicitly redefines the
    /// same area; §2023:12.4.6.4.4 GR2: so does a SAME RECORD AREA peer's) holds the record's BYTES for all of them, and
    /// converting the widest record's characters would overwrite what the others read; an APPLY COMMIT restore
    /// (§2023:14.9.36.4 GR3) returns the item to the image saved at the last COMMIT, which a REDEFINES view may hold as
    /// any characters. Such content reaches the boolean item through another description of its storage and is
    /// undefined (§2023:14.6.13.2 GR1). A USAGE BIT or numeric item decodes exactly as <see cref="StorageArea"/> does: only the
    /// boolean conversion differs.</summary>
    public static string VerbatimStorageArea(Place target, string area, string positions) =>
        WriteDecoded(target, DecodedStorage(target.Item, area, positions));

    /// <summary>The write half both storage-area stores share: a NATIVE numeric carrier takes its decoded characters
    /// through <c>NumericRenderer.CarrierOfImage</c>, every other shape stores them as they are.</summary>
    private static string WriteDecoded(Place target, string chars)
    {
        return PlaceRenderer.Write(target, IsNativeNumeric(target) ? Emit.NumericRenderer.CarrierOfImage(chars, target.Item) : chars);
    }

    /// <summary>The STORAGE-AREA store into a REFERENCE-MODIFIED receiver — <see cref="StorageArea"/> for §2023:8.4.3.3.4
    /// GR6's unique data item, whose length is a run-time value. A group MOVE into it is still GR4's:
    /// "there is no conversion of data from one form of internal representation to another", so the slice's
    /// STORAGE takes the sending bytes and its characters are decoded from them exactly as a whole receiver of the
    /// same usage decodes its own (a NATIONAL slice's UTF-16BE pairs, a USAGE BIT slice's packed bits — design D-N8).
    /// The area is fitted to the slice's bytes with no JUSTIFIED (GR6: "an elementary data item without the
    /// JUSTIFIED clause"); a character-positioned slice's bytes ARE its characters, so the splice's own §2023:14.6.8
    /// alignment fits them. The position count is floored at zero so an out-of-range length reaches the splice,
    /// which raises EC-BOUND-REF-MOD, instead of failing in the decode first.</summary>
    public static string SliceStorageArea(RefModPlace slice, string area)
    {
        var item = slice.Item;
        if (AreaHoldsCharacters(item)) return PlaceRenderer.Write(slice, area);
        string positions = $"global::System.Math.Max(0, {PlaceRenderer.SliceLength(slice)})";
        // DecodedStorage, not StorageCharacters: the splice (PlaceRenderer.Write) converts a boolean slice's characters
        // itself, for every store into it, so converting here too would do the same work twice (D-B5).
        return PlaceRenderer.Write(slice,
            DecodedStorage(item, RuntimeApi.StrStoreAligned(area, StorageBytes(item, positions), false), positions));
    }

    /// <summary>The BYTES <paramref name="positions"/> positions of <paramref name="item"/>'s usage occupy — a C# int
    /// expression: two per national position (D-N1), one per eight bit positions (§2023:8.5.1.6.3), one per character
    /// position otherwise. The receiving width a GR4 group move fits its area to, wherever the position count is a
    /// run-time value (an ANY LENGTH receiver, a reference-modified one).
    /// <para>⛔ Every storage reader in this class asks the item's OPERAND picture (<see cref="DataItem.OperandPic"/>),
    /// never its raw <c>Pic</c>: ISO §2023:14.9.25.4 GR4, "Bit group items and national group
    /// items are treated as elementary items in the MOVE statement", and a GROUP-USAGE NATIONAL / BIT group's usage
    /// lives only on its as-if picture (§2023:13.18.29.4 GR1b/GR2b, D20). Raw <c>Pic</c> is null for one, so a group
    /// moved into a national group (whole or reference-modified) would take the sending bytes as its characters.</para></summary>
    public static string StorageBytes(DataItem item, string positions) => item.OperandPic switch
    {
        { Usage: Usage.National } => $"({positions} * {RuntimeApi.BytesPerNational})",
        { Usage: Usage.Bit } => $"(({positions} + {BitLayout.BitsPerCharacter - 1}) / {BitLayout.BitsPerCharacter})",
        _ => positions,
    };

    /// <summary>The receiver's position count in its OWN units for <see cref="StorageArea"/> — national character
    /// positions (<see cref="NationalWindow.WindowPositionsOf"/>, a national group's as-if N(m) included), boolean BIT
    /// positions (the operand PICTURE length, a bit group's as-if 1(m) included), else its
    /// character positions; an ANY LENGTH receiver's comes from its carrier at run time (§2023:13.18.2.4 GR1b).</summary>
    public static string StoragePositions(Place target) =>
        target.Item.IsAnyLength ? AnyLengthWidth(target) : $"{StoragePositions(target.Item)}";

    /// <summary>The position count of a FIXED-length item in its own units — <see cref="StoragePositions(Place)"/> for an
    /// item that is not ANY LENGTH, whose count its description alone fixes.</summary>
    public static int StoragePositions(DataItem item) =>
        item.OperandPic is { Usage: Usage.Bit } bitPic ? bitPic.Length : NationalWindow.WindowPositionsOf(item) ?? item.ImageWidth;

    /// <summary>The CHARACTERS of an elementary item whose storage holds the bytes <paramref name="area"/> — the decode
    /// half of <see cref="StorageArea"/> for every carrier that is not a native numeric cell: the representation decode
    /// of <see cref="DecodedStorage"/>, and for a BOOLEAN item the conversion of those decoded characters to boolean
    /// positions ('1' to one, every other character to zero — determination D-B5). Asked by
    /// <see cref="StorageArea"/> and by <c>MovedRecordBuilder.GroupRecord</c>, whose receiving record exists only as a value,
    /// so a group move decodes its receiver one way whether the receiver is a place or a record, and a
    /// READ or RETURN into an elementary record area that no other description shares (§2023:14.9.30.4 GR13c); §2023:14.9.34.4
    /// GR3; <see cref="FileModel.AreaHasOneDescription"/>) rides the same store. A shared area (an EXTERNAL file's
    /// run-unit area too, §2023:13.18.22.4 GR4b) and an APPLY COMMIT restore
    /// take <see cref="VerbatimStorageArea"/> instead.
    /// <para>⛔ THE CONVERSION IS OF THE DECODED CHARACTERS, never of the bytes. §2023:14.9.25.4 GR4 has "no conversion of data
    /// from one form of internal representation to another", so the receiving AREA takes the sender's bytes unchanged (a
    /// national item's UTF-16BE pairs, a display item's characters); what the item then HOLDS is characters, and a
    /// boolean item holding a character other than '0' or '1' is content §2023:14.6.13.2 GR1 leaves undefined. D-B5 normalizes
    /// that content at every store, so a group move into <c>PIC 1(4) USAGE NATIONAL</c> agrees with the same move into
    /// its reference-modified slice and with a display boolean. Converting the raw bytes before
    /// decoding is wrong (<c>N"101"</c> would become three CJK characters). A USAGE BIT item is
    /// exempt: every bit pattern is a valid boolean value, so its decode is already '0' and '1'.</para></summary>
    public static string StorageCharacters(DataItem item, string area, string positions)
    {
        string chars = DecodedStorage(item, area, positions);
        return item.OperandPic is { Category: PicCategory.Boolean, Usage: not Usage.Bit }
            ? RuntimeApi.BoolFromCharacters(chars)
            : chars;
    }

    /// <summary>The REPRESENTATION decode of an elementary item's storage <paramref name="area"/>, before any boolean
    /// conversion: a NATIONAL item's UTF-16BE pairs through <c>NationalImage.ReadWindow</c> (D-N1), a USAGE BIT item's
    /// packed bits through <c>CobolBits.Unpack</c>, every other string-backed item the bytes as they are (the
    /// <see cref="AreaHoldsCharacters"/> pass-through).</summary>
    private static string DecodedStorage(DataItem item, string area, string positions) => item.OperandPic switch
    {
        { Usage: Usage.National } => RuntimeApi.NatReadWindow(area, "0", positions),
        { Usage: Usage.Bit } => RuntimeApi.BitsUnpack(area, positions),
        _ => area,
    };

    // ── the storage-area store as emit-tree nodes (kb/Work PB6894, PB6999; DESIGN-emit-tree.md section 4) ──────────────────────────────────────────

    /// <summary>An elementary receiver of fixed width whose characters are decoded from its storage area with no numeric carrier: the string-backed arms of
    /// <see cref="StorageArea"/> and <see cref="VerbatimStorageArea"/> that <see cref="StorageCharacters(EmitBuilder, DataItem, EmitExpr, bool)"/> states as nodes. Alphanumeric,
    /// alphanumeric-edited, numeric-edited, national or boolean, of usage display, national or bit. Not dynamic-length or ANY LENGTH (§2023:8.5.1.10.4's whole content and the
    /// carrier's run-time width: <see cref="DynamicContent"/>, <see cref="AnyLengthStorageArea"/>), not numeric (<see cref="IsStorageArea"/>'s other arm). A group MOVE into an
    /// elementary item and a READ into an elementary record area ask it.</summary>
    internal static bool IsCharacterArea(Place target) =>
        target.ImageCapable
        && target.Item is { IsGroup: false, IsDynamicLength: false, IsAnyLength: false, StoreAsImage: false } item
        && item.OperandPic is { Category: PicCategory.Alphanumeric or PicCategory.NumericEdited or PicCategory.National or PicCategory.Boolean };

    /// <summary>An elementary receiver of fixed width whose storage area <see cref="StorageArea(EmitBuilder, PlaceTree, Place, EmitExpr, bool)"/> stores as nodes: every
    /// <see cref="IsCharacterArea"/> receiver, and a numeric one (§2023:14.9.25.4 GR4 and §2023:14.9.30.4 GR13c take its storage unconverted), held as its image or decoded into
    /// its native carrier. Not dynamic-length or ANY LENGTH (<see cref="DynamicContent"/>, <see cref="AnyLengthStorageArea"/>).</summary>
    internal static bool IsStorageArea(Place target) =>
        IsCharacterArea(target)
        || target.ImageCapable && target.Item is { IsGroup: false, IsDynamicLength: false, IsAnyLength: false, Pic.Category: PicCategory.Numeric };

    /// <summary><see cref="StorageArea(Place, string, string)"/> (<paramref name="booleanPositions"/> true) and <see cref="VerbatimStorageArea"/> (false) as nodes, for a receiver
    /// <see cref="IsStorageArea"/> admits: the characters the item holds once its storage holds <paramref name="area"/>
    /// (<see cref="StorageCharacters(EmitBuilder, DataItem, EmitExpr, bool)"/>), stored as they are, or for a native numeric carrier decoded from them through
    /// <see cref="Emit.NumValue.CarrierOfImage"/>, the one crossing decode (<see cref="WriteDecoded"/>'s two arms). Null when a place, a profile or a carrier has no tree.</summary>
    internal static EmitStmt? StorageArea(EmitBuilder b, PlaceTree places, Place target, EmitExpr area, bool booleanPositions)
    {
        var item = target.Item;
        var chars = StorageCharacters(b, item, area, booleanPositions);
        if (IsNativeNumeric(target))
            return Emit.NumValue.CarrierOfImage(b, places, chars, item) is { } carrier && places.TryWrite(target, carrier, out var decoded) ? decoded : null;
        return places.TryWrite(target, chars, out var store) ? store : null;
    }

    /// <summary>Whether <paramref name="target"/>'s value is a native numeric carrier its storage image decodes into: <see cref="WriteDecoded"/>'s test, asked by both of its
    /// forms.</summary>
    private static bool IsNativeNumeric(Place target) =>
        target.Item is { Pic.Category: PicCategory.Numeric, StoreAsImage: false } && target is not RedefViewPlace and not NumericImagePlace;

    /// <summary><see cref="StorageCharacters(DataItem, string, string)"/> (<paramref name="booleanPositions"/> true) and <see cref="DecodedStorage"/> (false) as nodes: the
    /// characters an item of <paramref name="item"/>'s usage holds once its storage holds <paramref name="area"/> (§2023:14.9.25.4 GR4: the area takes the bytes unconverted, the
    /// item's representation is decoded from them): a national item's UTF-16BE pairs through <c>NationalImage.ReadWindow</c> (D-N1), a usage-bit item's packed bits through
    /// <c>CobolBits.Unpack</c>, any other the bytes as they are; and, for a store of characters into the item's own storage, a boolean item that is not usage bit converts those
    /// characters to boolean positions (<c>CobolBool.FromCharacters</c>, determination D-B5). A store of bytes other descriptions share (<see cref="VerbatimStorageArea"/>) passes
    /// <paramref name="booleanPositions"/> false. The position count is <see cref="StoragePositions(DataItem)"/>: <see cref="IsCharacterArea"/> admits no ANY LENGTH item.</summary>
    internal static EmitExpr StorageCharacters(EmitBuilder b, DataItem item, EmitExpr area, bool booleanPositions) =>
        StorageCharacters(b, item, area, () => b.Constant(NodeInt, StoragePositions(item)), booleanPositions);

    /// <summary><see cref="StorageCharacters(EmitBuilder, DataItem, EmitExpr, bool)"/> over a position count <paramref name="positions"/> builds, an <c>int</c> (one fresh
    /// node each time it is asked): a receiver whose count is a run-time value, an ANY LENGTH item's carrier length or a slice's length.</summary>
    private static EmitExpr StorageCharacters(EmitBuilder b, DataItem item, EmitExpr area, Func<EmitExpr> positions, bool booleanPositions)
    {
        var decoded = item.OperandPic switch
        {
            { Usage: Usage.National } => b.Call(RuntimeRefs.NationalImage.ReadWindow, null, area, b.Constant(NodeInt, 0), positions()),
            { Usage: Usage.Bit } => b.Call(RuntimeRefs.CobolBits.Unpack, null, area, positions()),
            _ => area,
        };
        return booleanPositions && item.OperandPic is { Category: PicCategory.Boolean, Usage: not Usage.Bit } ? b.Call(RuntimeRefs.CobolBool.FromCharacters, null, decoded) : decoded;
    }

    /// <summary>The bytes a FIXED-length item's own positions (<see cref="StoragePositions(DataItem)"/>) occupy, an <c>int</c>: the width its storage area is fitted to.</summary>
    internal static EmitExpr StorageBytes(EmitBuilder b, DataItem item) => StorageBytes(b, item, b.Constant(NodeInt, StoragePositions(item)));

    /// <summary><see cref="StorageBytes(DataItem, string)"/> as nodes: the bytes <paramref name="positions"/> positions of <paramref name="item"/>'s usage occupy, an <c>int</c>.</summary>
    private static EmitExpr StorageBytes(EmitBuilder b, DataItem item, EmitExpr positions) => item.OperandPic switch
    {
        { Usage: Usage.National } => b.Binary(BinaryOp.Multiply, positions, b.Constant(NodeInt, RuntimeApi.BytesPerNational)),
        { Usage: Usage.Bit } => b.Binary(BinaryOp.Divide, b.Binary(BinaryOp.Add, positions, b.Constant(NodeInt, BitLayout.BitsPerCharacter - 1)),
            b.Constant(NodeInt, BitLayout.BitsPerCharacter)),
        _ => positions,
    };

    /// <summary><see cref="StorageArea(Place, string, string)"/> into an ANY LENGTH receiver, as nodes (<c>MoveEmitter.EmitGroupToElementaryMove</c>'s ANY LENGTH arm): the
    /// sending image fitted, right-justified for a JUSTIFIED receiver, to the bytes the receiver's positions occupy, its characters decoded from that area over the same
    /// positions, both the carrier's current length (<see cref="AnyLengthWidth"/>, §2023:13.18.2.4 GR1b). An ANY LENGTH item is of class alphanumeric, national or boolean
    /// (§2023:13.18.2.3 SR1), never numeric, so its characters are stored as they are. Null when the receiver has no tree.</summary>
    internal static EmitStmt? AnyLengthStorageArea(EmitBuilder b, PlaceTree places, Place target, EmitExpr image)
    {
        var item = target.Item;
        if (!item.IsAnyLength || item.OperandPic is not { Category: not PicCategory.Numeric } || !places.TryRead(target, out _)) return null;
        EmitExpr Width() => AnyLengthWidth(b, places, target);
        var area = AlphanumericMove.Fit(b, image, StorageBytes(b, item, Width()), item.Justified);
        return places.TryWrite(target, StorageCharacters(b, item, area, Width, booleanPositions: true), out var store) ? store : null;
    }

    /// <summary>The store of a storage image that is a DYNAMIC-LENGTH receiver's whole new content, as nodes (<c>MoveEmitter.EmitGroupToElementaryMove</c>'s dynamic-length arm):
    /// <see cref="ContentCharacters"/>' decode (a national item's UTF-16BE pairs, <c>NationalImage.FromStorage</c>, design D-N8) stored by <see cref="Characters"/>'
    /// dynamic-length arm, <c>CobolDynString.Store</c> at the item's maximum (§2023:8.5.1.10.4: "the new value becomes the content of the item"; "If the maximum length is
    /// reached, the value is truncated on the right as necessary"). Null when the receiver has no tree.</summary>
    internal static EmitStmt? DynamicContent(EmitBuilder b, PlaceTree places, Place target, EmitExpr image)
    {
        var item = target.Item;
        if (!item.IsDynamicLength) return null;
        var content = item.OperandPic is { Usage: Usage.National } ? b.Call(RuntimeRefs.NationalImage.FromStorage, null, image) : image;
        return places.TryWrite(target, DynamicCharacters(b, item, content), out var store) ? store : null;
    }

    /// <summary><see cref="Characters"/>' dynamic-length arm as nodes: <paramref name="characters"/> become the whole new content of the dynamic-length <paramref name="target"/>,
    /// truncated on the right at its maximum (§2023:8.5.1.10.4: "If the maximum length is reached, the value is truncated on the right as necessary"), <c>CobolDynString.Store</c>.</summary>
    internal static EmitExpr DynamicCharacters(EmitBuilder b, DataItem target, EmitExpr characters) =>
        b.Call(RuntimeRefs.CobolDynString.Store, null, characters, b.Constant(NodeInt, target.DynMaxSize));

    /// <summary><see cref="AnyLengthWidth(Place)"/> as nodes: the <c>Length</c> of the ANY LENGTH <paramref name="target"/>'s read, its carrier's current length
    /// (§2023:13.18.2.4 GR1b). Throws <see cref="UnbuiltPlaceException"/> when the place has no tree.</summary>
    internal static EmitExpr AnyLengthWidth(EmitBuilder b, PlaceTree places, Place target) => b.Call(RuntimeRefs.String.get_Length, places.Read(target));

    private static readonly PrimitiveType NodeInt = new(Primitive.Int32);

    /// <summary><see cref="SliceStorageArea(RefModPlace, string)"/> as nodes: a slice whose storage area holds its characters (<see cref="AreaHoldsCharacters"/>) takes the area's
    /// bytes unfitted, because the slice's own store (<see cref="PlaceTree.Write"/>'s splice, §2023:14.6.8's alignment over the slice's run-time length, a boolean slice's
    /// positions converted there) fits them (§2023:8.4.3.3.4 GR6: "an elementary data item without the JUSTIFIED clause"). A national or usage-bit slice decodes its pairs or bits
    /// from the area fitted to the bytes its positions occupy, the positions being the slice's run-time length floored at zero (<see cref="PlaceTree.SlicePositions"/>), and the
    /// splice converts a boolean slice's characters itself. Null when a place has no tree.</summary>
    internal static EmitStmt? SliceStorageArea(EmitBuilder b, PlaceTree places, RefModPlace slice, EmitExpr area)
    {
        var item = slice.Item;
        if (AreaHoldsCharacters(item)) return places.TryWrite(slice, area, out var store) ? store : null;
        if (!PlaceTree.TryBuild(() => places.SlicePositions(slice), out _)) return null;
        EmitExpr Positions() => b.Call(RuntimeRefs.Math.Max_Int32_Int32, null, b.Constant(NodeInt, 0), places.SlicePositions(slice));
        var fitted = AlphanumericMove.Fit(b, area, StorageBytes(b, item, Positions()), justified: false);
        return places.TryWrite(slice, StorageCharacters(b, item, fitted, Positions, booleanPositions: false), out var decoded) ? decoded : null;
    }

    /// <summary>The CHARACTERS a DYNAMIC-LENGTH item takes from a storage image that is its whole new content — the
    /// decode half of <see cref="StorageArea"/> for the receiver with no position count of its own (§2023:8.5.1.10.4: "The
    /// new length of the dynamic-length elementary item is determined by the length of new content"). A national
    /// item's content is the image's UTF-16BE pairs, an odd tail completed with the alphanumeric space (design D-N8:
    /// a GROUP sender into <c>PIC N DYNAMIC LENGTH</c> must not take the group's bytes as its
    /// characters, which would make three bytes three national positions and <c>LENGTH</c> say 6); an alphanumeric item's
    /// is the bytes as they are (§2023:8.5.1.10.1: a dynamic-length item is alphanumeric or national). Asked by the GR4
    /// group MOVE and by the READ of an elementary dynamic-length record, so the two transfers decode alike.</summary>
    public static string ContentCharacters(DataItem item, string image) => item.OperandPic switch
    {
        { Usage: Usage.National } => RuntimeApi.NatFromStorage(image),
        _ => image,
    };

    /// <summary><see cref="CharacterPositions(Place)"/> as nodes, an <c>int</c>: a reference-modified receiver's slice, the length of its read, a group's character
    /// positions, a dynamic-length item's maximum, an ANY LENGTH item's carrier length and an elementary item's text positions. Null for an occurs-depending group whose data-name-1
    /// lies outside it (its current extent, <c>PlaceRenderer.CurrentPositionsExpr</c>), which has no tree yet; throws <see cref="PlaceTree.UnbuiltPlaceException"/> for a place without one.</summary>
    internal static EmitExpr? CharacterPositions(EmitBuilder b, PlaceTree places, Place target) => target switch
    {
        RefModPlace => b.Call(RuntimeRefs.String.get_Length, places.Read(target)),
        OdoGroupPlace odo when PlaceFacts.UsesCurrentExtent(odo, AccessDir.Receiving) => null,
        _ when target.Item.IsGroup => b.Constant(NodeInt, target.Item.AsIfPic?.Length ?? target.Item.ImageWidth),
        _ when target.Item.IsDynamicLength => b.Constant(NodeInt, DynamicReceivingSize(target.Item)),
        _ when target.Item.IsAnyLength => AnyLengthWidth(b, places, target),
        _ => b.Constant(NodeInt, target.Item.Pic is { } pic ? DataItem.DisplayTextWidthOf(pic) : 0),
    };

    /// <summary>The SIZE of a receiving operand in CHARACTER POSITIONS at execution — a C# int expression, because an
    /// ANY LENGTH receiver's size is its carrier's (ISO §2023:13.18.2.4 GR1b), "n is the length of the corresponding
    /// argument or returning item of the activating runtime element") and so is not known to the binder. It is the
    /// ONE answer to "how big is the receiver" for every statement whose rules are written over the receiver's size
    /// rather than over a MOVE — ACCEPT format 1 (§2023:14.9.1.4 GR3/GR4: "the same size as the receiving data item"),
    /// and UNSTRING's examined size (<see cref="ExaminationSize"/>, which is this less a separate sign's position).
    /// ⛔ ACCEPT sizes its device window from the size at execution, never the DECLARED width, so an ANY LENGTH receiver — whose PICTURE
    /// is one symbol (§2023:13.18.2.3 SR1) — does not take just ONE character of the record whatever argument it is bound to.
    /// UNSTRING's examined size is sized the same way.
    /// <list type="bullet">
    /// <item>a reference-modified receiver — §2023:8.4.3.3.4 GR6's unique data item, the evaluated slice's length;</item>
    /// <item>an occurs-depending group whose data-name-1 lies outside it — its CURRENT extent in characters
    ///   (<see cref="PlaceRenderer.CurrentPositionsExpr"/>: characters, national or bit positions by channel,
    ///   §2023:13.18.38.4 GR8a);</item>
    /// <item>any other group — its character positions (a bit / national group's as-if positions, D20);</item>
    /// <item>a dynamic-length item — <see cref="DynamicReceivingSize"/> (DETERMINATION D-DL2);</item>
    /// <item>an ANY LENGTH item — <see cref="AnyLengthWidth"/>;</item>
    /// <item>otherwise the elementary item's text positions, <see cref="DataItem.DisplayTextWidthOf"/> (a numeric
    ///   item's digits plus a SEPARATE sign's position).</item>
    /// </list></summary>
    public static string CharacterPositions(Place target) => target switch
    {
        RefModPlace => $"{PlaceRenderer.Read(target)}.Length",
        // §2023:13.18.38.4 GR8a (§1985:VI.5.8.4 GR3a): an occurs-depending group whose data-name-1 lies OUTSIDE it is used only
        // to its CURRENT extent, so "the size of the current receiving area" (UNSTRING GR11b) is that extent, the one
        // PlaceRenderer.CurrentPositionsExpr measures, in the positions of the group's own channel (character, national
        // or bit, as the store is read and written); data-name-1 inside takes the maximum (GR8b).
        OdoGroupPlace odo when PlaceFacts.UsesCurrentExtent(odo, AccessDir.Receiving) => PlaceRenderer.CurrentPositionsExpr(odo),
        _ when target.Item.IsGroup => $"{target.Item.AsIfPic?.Length ?? target.Item.ImageWidth}",
        _ when target.Item.IsDynamicLength => $"{DynamicReceivingSize(target.Item)}",
        _ when target.Item.IsAnyLength => AnyLengthWidth(target),
        _ => $"{(target.Item.Pic is { } pic ? DataItem.DisplayTextWidthOf(pic) : 0)}",
    };

    /// <summary>ISO §2023:14.9.48.4 GR11b — UNSTRING without a governing delimiter: "the number of characters examined
    /// is equal to the size of the current receiving area. However, if the sign of the receiving item is defined
    /// as occupying a separate character position, the number of characters examined is one less than the size of
    /// the current receiving area. Size is defined as number of character positions." A C# int expression, because
    /// the size is the receiver's AT EXECUTION (not a binder integer, which would be one character for an ANY
    /// LENGTH receiver and could not follow a reference-modified one):
    /// <list type="bullet">
    /// <item>a numeric item (never reference-modified, dynamic-length or ANY LENGTH here — §2023:13.18.2.3 SR1 and
    ///   §2023:8.5.1.10.1 admit neither for a numeric item) — its DIGIT positions: a SEPARATE sign is GR11 b)'s "one
    ///   less", an over-punched one occupies no position (SR4 bars the symbol P);</item>
    /// <item>otherwise the receiver's <see cref="CharacterPositions"/> — the ONE size reader.</item>
    /// </list></summary>
    public static string ExaminationSize(Place target) => target switch
    {
        not RefModPlace when target.Item is { IsGroup: false, Pic: { Category: PicCategory.Numeric } pic } => $"{pic.Digits}",
        _ => CharacterPositions(target),
    };
}
