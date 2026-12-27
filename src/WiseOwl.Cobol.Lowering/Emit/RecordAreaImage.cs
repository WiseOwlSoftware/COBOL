// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>How much of an OCCURS DEPENDING group an operation uses of its record area: the one vocabulary of the callers of
/// <see cref="RecordAreaImage.Expr"/>. <see cref="Sending"/> is §1985:VI.5.8.4 GR3's sending reading (and
/// §2023:13.18.38.4 GR8): the part the DEPENDING item's value at the start of the operation specifies.
/// <see cref="Receiving"/> is the area the operation fills: the part so specified when the DEPENDING item lies outside the
/// group (GR3a), the group's maximum length when it lies inside (GR3b - "If the group is a receiving item, the maximum length of
/// the group will be used"), as a group store stores it. <see cref="Whole"/> is the area's whole storage,
/// for an operation whose length a rule of its own fixes (a READ ... INTO sender, §1985:VII.3.8.4 GR12).</summary>
internal enum AreaUse { Sending, Receiving, Whole }

/// <summary>The record-area channel: the image a
/// file, sort, messaging, communication or debug statement sends of a record area, the extent table that travels beside it, the
/// medium image a DYNAMIC LENGTH STRUCTURE lays out, and the current record a READ / RETURN ... INTO sends. Its rules are the file
/// section's (§2023:13.18.43.4 GR16, docs/conformance D-FRA and D-DL3), read by the input-output, sort, messaging,
/// communication and debug emitters; the operand character text a MOVE, a relation, STRING or INSPECT reads is
/// the operand's, and the storage codec every image here is built from is <see cref="StorageImage"/>'s.</summary>
internal static class RecordAreaImage
{
    private static bool UsesWholeTable(this AreaUse use, OdoGroupPlace o) => use switch
    {
        AreaUse.Whole => true,
        AreaUse.Receiving => !PlaceFacts.UsesCurrentExtent(o, AccessDir.Receiving),
        _ => false,
    };

    /// <summary>The record-area image: what a WRITE / REWRITE / RELEASE sends to a connector and what a
    /// READ / RETURN distributes back. It IS the item's storage image (<see cref="PlaceTree.StorageImage"/>), because a file record
    /// is the record area's storage: ISO §2023:14.9.30.4 GR14/GR15 state the short/long-record rules over "the number
    /// of BYTES in the record" and §2023:9.1.6 records the record size as a fixed file attribute in bytes. These sites
    /// must not send the operand's character image, which agrees with storage for every leaf shape
    /// except the ones whose carrier is not their bytes: a NATIONAL record area would write one byte per position
    /// (`01 L-REC PIC N(5).` holding N"AB" would write `41 42` where D-N1's representation is
    /// `00 41 00 42`), and a USAGE BIT one would write its '0'/'1' carrier into a ceil(n/8)-byte record. A GROUP record
    /// takes the same string either way, which is why the elementary half is easy to miss.
    /// <para>An out-of-line record (<c>RecordLayout.IsOutOfLineRecord</c>, determination D-FRA)
    /// has no character window, so its record image is stated by the determination rather than read from one: a
    /// VARIABLE-LENGTH GROUP sends its contiguous image at its current extent (ISO §2023:8.5.1.11.2, the
    /// <c>CurrentImage()</c> composer; §2023:13.18.43.4 GR13c sizes it), a dynamic-length record its content at its
    /// current length (§2023:8.5.1.10.4, a sending operand "is treated as a fixed-length data item whose length is
    /// the dynamic-length elementary item's current length"; the storage arm below already renders exactly that),
    /// and a POINTER or MESSAGE-TAG record its 8-position token (A.1 items 212/216 - the file carries the token and READ decodes it back);
    /// an object-reference record the zero-length image - it has no character image (A.1 item 210), so there is nothing of it for a file to carry.
    /// <paramref name="transfer"/> asks for the one-way current-extent image of a variable-length group holding a message tag, the SEND's.
    /// <paramref name="use"/> is how much of an OCCURS DEPENDING group the operation uses (<see cref="AreaUse"/>).</para>
    /// <para>The image is a node of the file input-output family. It is the sending twin of the store primitive <c>SequentialIoEmitter.ImageInto</c>. A use's whole table is a character-window record's: an
    /// out-of-line variable-length group has no window, so its image is its current composition whatever the use (D-FRA). An elementary pointer or message-tag record sends its
    /// 8-position token, as one inside a group does (DOC-A.1-212, DOC-A.1-216); an object-reference record has no image (and no file section holds one, §2023:13.18.57.3 SR8). A
    /// record with a pointer or message-tag leaf sends the leaf's token: the group's image, which READ and RETURN decode back through <c>FromImage</c>
    /// (<see cref="PlaceTree.WriteRecordAreaImage"/>).</para></summary>
    public static EmitExpr Expr(TreeEmission tree, Place record, bool transfer = false, AreaUse use = AreaUse.Sending)
    {
        using var family = tree.Builder.Family(EmitFamily.FileInputOutput);
        return Node(tree, record, transfer, use);
    }

    private static EmitExpr Node(TreeEmission tree, Place record, bool transfer, AreaUse use) =>
        record is OdoGroupPlace o && use.UsesWholeTable(o) && !IsVarGroupRecord(record)
            ? Node(tree, o.Inner, transfer, use)
        : IsVarGroupRecord(record)
            ? tree.Places.CurrentImage(record, transfer || HoldsTokens(record), "record-area image of")
        : record.Item.IsElementary && SlotWindow.CarriedBySlot(record.Item)
            ? SlotWindow.CarriesTokenImage(record.Item) ? TokenImage(tree.Builder, record.Item, tree.Places.Read(record)) : tree.Builder.Constant(new PrimitiveType(Primitive.String), "")
        : tree.Places.StorageImage(record, transfer: transfer || (!record.ImageCapable && record.RecordImageCapable), "record-area image of");

    /// <summary>The 8-position token of a pointer or message-tag value (DOC-A.1-212, DOC-A.1-216): <c>MessageTagImage.Of</c> of a tag, <c>PointerImage.Of</c> of a pointer of
    /// its kind.</summary>
    private static EmitExpr TokenImage(EmitBuilder b, DataItem slot, EmitExpr value) => b.Call(slot.Pic!.Category switch
    {
        PicCategory.MessageTag => RuntimeRefs.MessageTagImage.Of,
        PicCategory.Pointer => RuntimeRefs.PointerImage.Of_ManagedPointer,
        PicCategory.ProgramPointer => RuntimeRefs.PointerImage.Of_ProgramPointer,
        PicCategory.FunctionPointer => RuntimeRefs.PointerImage.Of_FunctionPointer,
        _ => throw new InvalidOperationException($"'{slot.CobolName}' is slot-carried with no token image"),
    }, null, value);

    /// <summary>The extent table of a variable-length group record, which travels beside its contiguous image, as a node of the file input-output family
    /// (<see cref="PlaceTree.CurrentExtents"/>), or null when the record has none to send.</summary>
    public static EmitExpr? ExtentsExpr(TreeEmission tree, Place record, bool transfer = false)
    {
        if (!IsVarGroupRecord(record)) return null;
        using var family = tree.Builder.Family(EmitFamily.FileInputOutput);
        return tree.Places.CurrentExtents(record, transfer || HoldsTokens(record));
    }

    /// <summary>The image a record is sent as, a node: the record the file (or the sort store) holds, which is
    /// <see cref="Expr"/> (the procedural, contiguous view, §2023:8.5.1.11.2) except where a DYNAMIC LENGTH
    /// STRUCTURE lays a member out (ISO §2023:12.3.7.4 GR18, GR19; docs/conformance/3 D-DL3): each
    /// structured member then carries its length field and delimiter around its data in the medium image
    /// (<c>CobolContiguousLayout.MediumImage</c>). Every emitter that hands a record to a connector or the sort store
    /// (WRITE, REWRITE, RELEASE, and the keyed READ / START / DELETE whose key is read out of the same image) asks
    /// this, never <see cref="Expr"/>, and the READ / RETURN landing
    /// (<c>ReadEmitter.OutOfLineInto</c>) is its exact inverse. A record with no structured member answers
    /// <see cref="Expr"/>'s node (<see cref="RecordLayout.CarriesStructure"/> is the gate). The
    /// READ INTO sender (<see cref="OperandCharacters.CurrentRecord"/>) is a procedural operation and keeps the contiguous view.
    /// <para><paramref name="use"/> is how much of an OCCURS DEPENDING record the image spans (<see cref="AreaUse"/>): a
    /// record-name-1 sends the part its DEPENDING item specifies; the record AREA, which a statement sends for the bytes past a
    /// shorter record-name-1 or reads a key out of, is <see cref="AreaUse.Whole"/>.</para>
    /// <para><see cref="Expr"/> for a record no DYNAMIC LENGTH STRUCTURE lays out; a structured variable-length group's members framed
    /// through its layout (<c>RecordExtents.MediumImage</c> over its current extents); a structured elementary record framed by its structure (ISO §2023:12.3.7.4 GR18 length
    /// field, data, GR19 delimiter: <c>CobolDynStructure.FrameWith</c>).</para></summary>
    public static EmitExpr SendImageExpr(TreeEmission tree, Place record, AreaUse use = AreaUse.Sending)
    {
        var image = Expr(tree, record, use: use);
        if (!RecordLayout.CarriesStructure(record.Item)) return image;
        using var family = tree.Builder.Family(EmitFamily.FileInputOutput);
        var b = tree.Builder;
        return IsVarGroupRecord(record)
            ? b.Call(RuntimeRefs.RecordExtents.MediumImage, tree.Places.CurrentExtents(record, HoldsTokens(record)), image)
            : b.Call(RuntimeRefs.CobolDynStructure.FrameWith, null, b.Constant(new PrimitiveType(Primitive.Int32), RecordLayout.StructureOf(record.Item)!.Code), image);
    }

    /// <summary>The extent table that travels beside <see cref="SendImageExpr"/>, or null when the record sends none: a variable-length group record's current extents
    /// (<see cref="PlaceTree.CurrentExtents"/>), described for the medium image (<c>RecordExtents.Medium</c>) where a DYNAMIC LENGTH STRUCTURE lays a member out.</summary>
    public static EmitExpr? SendExtentsExpr(TreeEmission tree, Place record)
    {
        if (ExtentsExpr(tree, record) is not { } extents) return null;
        if (!RecordLayout.CarriesStructure(record.Item)) return extents;
        using var family = tree.Builder.Family(EmitFamily.FileInputOutput);
        return tree.Builder.Call(RuntimeRefs.RecordExtents.Medium, extents);
    }

    /// <summary>The record as a file or the sort store takes it, a <c>TransferRecord</c>: <see cref="SendImageExpr"/> with <see cref="SendExtentsExpr"/>. The one builder of a record a
    /// statement sends, so none is sent without its division.</summary>
    public static EmitExpr SentExpr(TreeEmission tree, Place record, AreaUse use = AreaUse.Sending)
    {
        var image = SendImageExpr(tree, record, use);
        return SendExtentsExpr(tree, record) is { } extents ? tree.Builder.New(RuntimeRefs.TransferRecord.New, image, extents) : Undivided(tree.Builder, image);
    }

    /// <summary>A record with no items of varying length: <c>TransferRecord.Undivided(image)</c>.</summary>
    public static EmitExpr Undivided(EmitBuilder b, EmitExpr image) => b.Call(RuntimeRefs.TransferRecord.Undivided, null, image);

    /// <summary>The characters of a <c>TransferRecord</c>.</summary>
    public static EmitExpr ImageOf(EmitBuilder b, EmitExpr record) => b.Call(RuntimeRefs.TransferRecord.get_Image, Receiver(b, record));

    /// <summary>The extent table of a <c>TransferRecord</c>, or null at run time.</summary>
    public static EmitExpr ExtentsOf(EmitBuilder b, EmitExpr record) => b.Call(RuntimeRefs.TransferRecord.get_Extents, Receiver(b, record));

    private static EmitExpr Receiver(EmitBuilder b, EmitExpr record) =>
        b.AddressOf(record is Load { Place: LocalPlace local } ? local : b.ValueAt(record), EmitRefKind.In);

    /// <summary>Whether the variable-length group <paramref name="record"/> has an image a file can hold only because its pointers and message tags are in it as tokens
    /// (<see cref="ImageCapability.extension(DataItem).CurrentExtentRecordImageCapable"/>).</summary>
    private static bool HoldsTokens(Place record) => !record.Item.CurrentExtentImageCapable && record.Item.CurrentExtentRecordImageCapable;

    /// <summary>Is <paramref name="record"/> a variable-length GROUP record: the one arm of
    /// <see cref="Expr"/> and <see cref="ExtentsExpr"/> whose image is a contiguous composition.</summary>
    private static bool IsVarGroupRecord(Place record) =>
        record.Item.IsGroup && RecordLayout.IsVariableLengthRecord(record.Item);
}
