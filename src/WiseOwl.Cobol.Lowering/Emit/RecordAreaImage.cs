// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>⛔ HOW MUCH OF AN OCCURS DEPENDING GROUP AN OPERATION USES OF ITS RECORD AREA - the one vocabulary of the callers of
/// <see cref="RecordAreaImage.Of"/>. <see cref="Sending"/> is §1985:VI.5.8.4 GR3's sending reading (and
/// §2023:13.18.38.4 GR8): the part the DEPENDING item's value at the start of the operation specifies.
/// <see cref="Receiving"/> is the area the operation FILLS: the part so specified when the DEPENDING item lies outside the
/// group (GR3a), the group's maximum length when it lies inside (GR3b - "If the group is a receiving item, the maximum length of
/// the group will be used"), as <c>PlaceRenderer.WriteGroupImage</c> stores it. <see cref="Whole"/> is the area's whole storage,
/// for an operation whose length a rule of its own fixes (a READ ... INTO sender, §1985:VII.3.8.4 GR12).</summary>
internal enum AreaUse { Sending, Receiving, Whole }

/// <summary>⛔ THE RECORD-AREA CHANNEL (docs/rearchitecture/DESIGN-architecture-review.md §8.3): the image a
/// file, sort, messaging, communication or debug statement sends of a record area, the extent table that travels beside it, the
/// medium image a DYNAMIC LENGTH STRUCTURE lays out, and the current record a READ / RETURN ... INTO sends. Its rules are the file
/// section's (§2023:13.18.43.4 GR16, docs/CONFORMANCE.md D-FRA and D-DL3), read by the input-output, sort, messaging,
/// communication and debug emitters; the operand character text a MOVE, a relation, STRING or INSPECT reads is
/// <see cref="OperandText"/>'s, and the storage codec every image here is built from is <see cref="StorageImage"/>'s.</summary>
internal static class RecordAreaImage
{
    private static bool UsesWholeTable(this AreaUse use, OdoGroupPlace o) => use switch
    {
        AreaUse.Whole => true,
        AreaUse.Receiving => !PlaceFacts.UsesCurrentExtent(o, AccessDir.Receiving),
        _ => false,
    };

    /// <summary>⛔ THE RECORD-AREA IMAGE — what a WRITE / REWRITE / RELEASE sends to a connector and what a
    /// READ / RETURN distributes back. It IS <see cref="StorageImage.Of"/>, because a file record
    /// is the record area's STORAGE: ISO §2023:14.9.30.4 GR14/GR15 state the short/long-record rules over "the number
    /// of BYTES in the record" and §2023:9.1.6 records the record size as a fixed file attribute in bytes. These sites
    /// must not send <see cref="OperandText.AsString"/> — the OPERAND text — which agrees with storage for every leaf shape
    /// except the ones whose carrier is not their bytes: a NATIONAL record area would write one byte per position
    /// (`01 L-REC PIC N(5).` holding N"AB" would write `41 42` where D-N1's representation is
    /// `00 41 00 42`), and a USAGE BIT one would write its '0'/'1' carrier into a ceil(n/8)-byte record. A GROUP record
    /// takes the same string either way, which is why the elementary half is easy to miss.
    /// <para>⛔ AN OUT-OF-LINE RECORD (<c>RecordLayout.IsOutOfLineRecord</c> — determination D-FRA)
    /// has no character window, so its record image is stated by the determination rather than read from one: a
    /// VARIABLE-LENGTH GROUP sends its contiguous image at its current extent (ISO §2023:8.5.1.11.2 — the
    /// <c>CurrentImage()</c> composer; §2023:13.18.43.4 GR13c sizes it), a DYNAMIC-LENGTH record its content at its
    /// current length (§2023:8.5.1.10.4 — a sending operand "is treated as a fixed-length data item whose length is
    /// the dynamic-length elementary item's current length"; the storage arm below already renders exactly that),
    /// and a POINTER or MESSAGE-TAG record its 8-position TOKEN (A.1 items 212/216 - the file carries the token and READ decodes it back);
    /// an object-reference record the zero-length image - it has no character image (A.1 item 210), so there is nothing of it for a file to carry.
    /// <paramref name="transfer"/> asks for the one-way current-extent image of a variable-length group holding a message tag, the SEND's.
    /// <paramref name="use"/> is how much of an OCCURS DEPENDING group the operation uses (<see cref="AreaUse"/>).</para>
    /// <para>The image is a node of the file input-output family (kb/Work PB6977; DESIGN-emit-tree.md section 9). It is the sending twin of the store primitive <c>SequentialIoEmitter.ImageInto</c>. A use's whole table is a CHARACTER-WINDOW record's: an
    /// out-of-line variable-length group has no window, so its image is its current composition whatever the use (D-FRA). An ELEMENTARY pointer or message-tag record sends its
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
            ? tree.Places.CurrentImage(record, transfer, "record-area image of")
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
        _ => throw new InvalidOperationException($"'{slot.CobolName}' is slot-carried with no token image (kb/Work PB4838)"),
    }, null, value);

    /// <summary>The extent table of a variable-length group record, which travels beside its contiguous image, as a node of the file input-output family
    /// (<see cref="PlaceTree.CurrentExtents"/>), or null when the record has none to send.</summary>
    public static EmitExpr? ExtentsExpr(TreeEmission tree, Place record, bool transfer = false)
    {
        if (!IsVarGroupRecord(record)) return null;
        using var family = tree.Builder.Family(EmitFamily.FileInputOutput);
        return tree.Places.CurrentExtents(record, transfer);
    }

    /// <summary>⛔ THE IMAGE A RECORD IS SENT AS, A NODE — the record the FILE (or the sort store) holds, which is
    /// <see cref="Expr"/> (the procedural, contiguous view, §2023:8.5.1.11.2) except where a DYNAMIC LENGTH
    /// STRUCTURE lays a member out (ISO §2023:12.3.7.4 GR18, GR19; docs/CONFORMANCE.md §3 D-DL3): each
    /// structured member then carries its length field and delimiter around its data in the MEDIUM image
    /// (<c>CobolContiguousLayout.MediumImage</c>). Every emitter that hands a record to a connector or the sort store —
    /// WRITE, REWRITE, RELEASE, and the keyed READ / START / DELETE whose key is read out of the same image — asks
    /// THIS, never <see cref="Expr"/>, and the READ / RETURN landing
    /// (<c>ReadEmitter.EmitOutOfLineInto</c>) is its exact inverse. A record with no structured member answers
    /// <see cref="Expr"/> and renders as before (<see cref="RecordLayout.CarriesStructure"/> is the gate). The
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
            ? b.Call(RuntimeRefs.RecordExtents.MediumImage, tree.Places.CurrentExtents(record, transfer: false), image)
            : b.Call(RuntimeRefs.CobolDynStructure.FrameWith, null, b.Constant(new PrimitiveType(Primitive.Int32), RecordLayout.StructureOf(record.Item)!.Code), image);
    }

    /// <summary>⛔ THE EXTENT TABLE THAT TRAVELS BESIDE <see cref="SendImageExpr"/>, or null when the record sends none: a variable-length group record's current extents
    /// (<see cref="PlaceTree.CurrentExtents"/>), described for the MEDIUM image (<c>RecordExtents.Medium</c>) where a DYNAMIC LENGTH STRUCTURE lays a member out.</summary>
    public static EmitExpr? SendExtentsExpr(TreeEmission tree, Place record)
    {
        if (ExtentsExpr(tree, record) is not { } extents) return null;
        if (!RecordLayout.CarriesStructure(record.Item)) return extents;
        using var family = tree.Builder.Family(EmitFamily.FileInputOutput);
        return tree.Builder.Call(RuntimeRefs.RecordExtents.Medium, extents);
    }

    /// <summary>Is <paramref name="record"/> a variable-length GROUP record — the one arm of
    /// <see cref="Expr"/> and <see cref="ExtentsExpr"/> whose image is a contiguous composition.</summary>
    private static bool IsVarGroupRecord(Place record) =>
        record.Item.IsGroup && RecordLayout.IsVariableLengthRecord(record.Item);

    /// <summary>§2023:13.18.43.4 GR16's two arms, rendered — "the number of bytes in the current record that
    /// participate as the sending operands in the implicit MOVE statement": GR16 a) "If data-name-1 is specified,
    /// by the content of the data item referenced by data-name-1" (the SAME expression GR13 a) renders for
    /// RELEASE/REWRITE/WRITE — <c>SequentialIoEmitter.VaryingLength</c>; one rule text, one renderer), and
    /// GR16 b) "If data-name-1 is not specified, by the value that would have been moved into the data item
    /// referenced by data-name-1 had data-name-1 been specified" — GR15's just-read length, which the runtime
    /// already holds per connector (a READ) or per sort store (a RETURN).</summary>
    public static string CurrentRecordLength(BoundCurrentRecord n) =>
        n.Depending is { } dep
            ? RuntimeApi.HostInt32(PlaceRenderer.CountRead(dep))
            : $"(int){(n.File.IsSortMerge
                ? RuntimeApi.SortLastReturnedLength(EmitText.FileKeyExpr(n.File))
                : RuntimeApi.FileLastReadLength(EmitText.FileKeyExpr(n.File)))}";
}
