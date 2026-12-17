// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics.CodeAnalysis;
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
    /// <para>⛔ THE IMAGE IS A NODE WHEREVER <see cref="PlaceTree"/> BUILDS THE RECORD'S PLACE (kb/Work PB6999; DESIGN-emit-tree.md section 4): with the unit's
    /// <paramref name="tree"/>, <see cref="TryNode"/>'s expression, carried in the caller's text as a hole (<see cref="EmitHole.Text"/>); else, and for a unit with no program
    /// class (<paramref name="tree"/> null), the text <see cref="Text"/> renders.</para></summary>
    public static string Of(TreeEmission? tree, Place record, bool transfer = false, AreaUse use = AreaUse.Sending) =>
        tree is not null && TryNode(tree, record, transfer, use, out var image) ? EmitHole.Text(image) : Text(record, transfer, use);

    /// <summary>⛔ THE RECORD-AREA IMAGE AS A NODE (kb/Work PB6999): <see cref="Of"/>'s arms, arm for arm, as nodes of the file input-output family, or false when a place they
    /// reach has no tree (<see cref="PlaceTree.UnbuiltPlaceException"/>): a REDEFINES view's window, a level-66 alias, a variable-length group composed in a storage cell, a
    /// pointer or message-tag record's token, a native numeric record and a group with no image are the text's. A member that converts takes this; one that composes text
    /// takes <see cref="Of"/>.</summary>
    public static bool TryNode(TreeEmission tree, Place record, bool transfer, AreaUse use, [NotNullWhen(true)] out EmitExpr? image)
    {
        using var family = tree.Builder.Family(EmitFamily.FileInputOutput);
        return PlaceTree.TryBuild(() => Node(tree, record, transfer, use), out image);
    }

    /// <summary>⛔ THE RECORD-AREA IMAGE AS AN OPERAND OF A CONVERTED MEMBER (kb/Work PB6977; DESIGN-emit-tree.md section 9): <see cref="TryNode"/>'s expression wherever
    /// <see cref="PlaceTree"/> builds the record's place, else <see cref="Text"/>'s through the hatch's expression door, the one place a converted member's record-area image
    /// still becomes text. It is the sending twin of the store primitive <c>SequentialIoEmitter.ImageInto</c>, which owns the receiving door the same way, so a member
    /// that converts states neither door itself.</summary>
    public static EmitExpr Expr(TreeEmission tree, Place record, bool transfer = false, AreaUse use = AreaUse.Sending) =>
        TryNode(tree, record, transfer, use, out var image) ? image : tree.Builder.Text(Text(record, transfer, use), new PrimitiveType(Primitive.String));

    private static EmitExpr Node(TreeEmission tree, Place record, bool transfer, AreaUse use) =>
        record is OdoGroupPlace o && use.UsesWholeTable(o) && !IsVarGroupRecord(record)
            ? Node(tree, o.Inner, transfer, use)
        : IsVarGroupRecord(record)
            ? tree.Places.CurrentImage(record, transfer)
        : record.Item.IsElementary && SlotWindow.CarriedBySlot(record.Item)
            ? SlotWindow.CarriesTokenImage(record.Item)
                ? throw new PlaceTree.UnbuiltPlaceException("the token image of a pointer or message-tag record (the overload its carrier's type selects)")
                : tree.Builder.Constant(new PrimitiveType(Primitive.String), "")
        : tree.Places.StorageImage(record, transfer: transfer || (!record.ImageCapable && record.RecordImageCapable));

    /// <summary>The text of <see cref="Of"/>, for a place <see cref="TryNode"/> refuses and a unit with no program class.</summary>
    private static string Text(Place record, bool transfer, AreaUse use) =>
        // A use's whole table is a CHARACTER-WINDOW record's: an out-of-line variable-length group has no window, so its image
        // is its current composition whatever the use (D-FRA, the arm below).
        record is OdoGroupPlace o && use.UsesWholeTable(o) && !IsVarGroupRecord(record)
            ? Text(o.Inner, transfer, use)
        : IsVarGroupRecord(record)
            ? PlaceRenderer.VarGroupCurrentImage(record, "record-area image of", transfer)
        // An ELEMENTARY pointer or message-tag record sends its 8-position token, as one inside a group does;
        // an object-reference record has no image (and no file section holds one, §2023:13.18.57.3 SR8).
        : record.Item.IsElementary && SlotWindow.CarriedBySlot(record.Item)
            ? SlotWindow.CarriesTokenImage(record.Item) ? RuntimeApi.SlotImageOf(record.Item, PlaceRenderer.Read(record)) : "\"\""
        // A record with a pointer or message-tag leaf sends the leaf's 8-position TOKEN: the group's AsImage, which
        // READ / RETURN decode back through FromImage (PlaceRenderer.WriteRecordAreaImage).
        : StorageImage.Of(record, "record-area image of", transfer: transfer || (!record.ImageCapable && record.RecordImageCapable));

    /// <summary>⛔ THE EXTENT TABLE that travels beside <see cref="Of"/> (docs/CONFORMANCE.md §3
    /// determination D-FRA (v)), or null when the record has none to send. A VARIABLE-LENGTH GROUP
    /// record's image is its contiguous composition (§2023:8.5.1.11.2), which carries no marker of where a dynamic member
    /// ends, so it is sent with the table that says so (<see cref="PlaceRenderer.VarGroupCurrentExtents"/>); every
    /// other record — a character-window record, a dynamic-length elementary record (its image IS its one
    /// component), a pointer record — has nothing to describe. Decided by the SAME predicate as the image's own
    /// arm, so an image and its table can never come from different shapes. Every emitter that hands a record-area
    /// image to the runtime (WRITE, REWRITE, RELEASE, and the keyed READ / START / DELETE whose key the record's
    /// members may precede) passes this beside it.</summary>
    public static string? Extents(Place record, bool transfer = false) =>
        IsVarGroupRecord(record) ? PlaceRenderer.VarGroupCurrentExtents(record, transfer) : null;

    /// <summary>⛔ THE IMAGE A RECORD IS SENT AS — the record the FILE (or the sort store) holds, which is
    /// <see cref="Of"/> (the procedural, contiguous view, §2023:8.5.1.11.2) except where a DYNAMIC LENGTH
    /// STRUCTURE lays a member out (ISO §2023:12.3.7.4 GR18, GR19; docs/CONFORMANCE.md §3 D-DL3): each
    /// structured member then carries its length field and delimiter around its data in the MEDIUM image
    /// (<c>CobolContiguousLayout.MediumImage</c>). Every emitter that hands a record to a connector or the sort store —
    /// WRITE, REWRITE, RELEASE, and the keyed READ / START / DELETE whose key is read out of the same image — asks
    /// THIS, never <see cref="Of"/>, and the READ / RETURN landing
    /// (<c>ReadEmitter.EmitOutOfLineInto</c>) is its exact inverse. A record with no structured member answers
    /// <see cref="Of"/> and renders as before (<see cref="RecordLayout.CarriesStructure"/> is the gate). The
    /// READ INTO sender (<see cref="CurrentRecord"/>) is a procedural operation and keeps the contiguous view.
    /// <para><paramref name="use"/> is how much of an OCCURS DEPENDING record the image spans (<see cref="AreaUse"/>): a
    /// record-name-1 sends the part its DEPENDING item specifies; the record AREA, which a statement sends for the bytes past a
    /// shorter record-name-1 or reads a key out of, is <see cref="AreaUse.Whole"/>.</para></summary>
    public static string SendImage(TreeEmission? tree, Place record, AreaUse use = AreaUse.Sending) =>
        !RecordLayout.CarriesStructure(record.Item) ? Of(tree, record, use: use)
        : IsVarGroupRecord(record)
            ? $"{PlaceRenderer.VarGroupCurrentExtents(record)}.MediumImage({Of(tree, record, use: use)})"
            : RuntimeApi.DynStructureFrame(RecordLayout.StructureOf(record.Item)!.Code, Of(tree, record, use: use));

    /// <summary>The extent table that travels beside <see cref="SendImage"/> — <see cref="Extents"/>,
    /// widened to describe the MEDIUM image where a DYNAMIC LENGTH STRUCTURE lays a member out. A
    /// structured dynamic-length elementary record sends none: its image is its one component and the structure
    /// itself says where its data ends.</summary>
    public static string? SendExtents(Place record) =>
        RecordLayout.CarriesStructure(record.Item) && IsVarGroupRecord(record)
            ? $"{Extents(record)}.Medium()"
            : Extents(record);

    /// <summary>⛔ <see cref="SendImage"/> AS AN OPERAND OF A CONVERTED MEMBER: <see cref="Expr"/> for a record no DYNAMIC LENGTH STRUCTURE lays out, else
    /// <see cref="SendImage"/>'s text through the hatch's expression door (the structured medium image has no tree yet), the door <see cref="Expr"/> is.</summary>
    public static EmitExpr SendImageExpr(TreeEmission tree, Place record, AreaUse use = AreaUse.Sending) =>
        !RecordLayout.CarriesStructure(record.Item) ? Expr(tree, record, use: use) : tree.Builder.Text(SendImage(tree, record, use), new PrimitiveType(Primitive.String));

    /// <summary>⛔ <see cref="SendExtents"/> AS AN OPERAND OF A CONVERTED MEMBER, or null when the record sends none: the extent table of a variable-length group record,
    /// composed by the text renderers (<see cref="PlaceRenderer.VarGroupCurrentExtents"/>), through the hatch's expression door.</summary>
    public static EmitExpr? SendExtentsExpr(TreeEmission tree, Place record) =>
        SendExtents(record) is { } extents ? tree.Builder.Text(extents, new NullableType(RuntimeRefs.Types.RecordExtents)) : null;

    /// <summary>Is <paramref name="record"/> a variable-length GROUP record — the one arm of
    /// <see cref="Of"/> and <see cref="Extents"/> whose image is a contiguous composition.</summary>
    private static bool IsVarGroupRecord(Place record) =>
        record.Item.IsGroup && RecordLayout.IsVariableLengthRecord(record.Item);

    /// <summary>THE CURRENT RECORD's character image — the sending operand of a <c>READ … INTO</c> /
    /// <c>RETURN … INTO</c> implicit MOVE (ISO §2023:14.9.30.4 GR4b / §2023:14.9.34.4 GR5b: the record area's image
    /// (through THE ONE record-area channel above) sliced to the §2023:13.18.43.4 GR16 byte count. The slice starts at
    /// position 1 because the record occupies the leading positions of the area; the area's remaining positions
    /// are padding, and sending them would send positions that are not part of the record. The area is read WHOLE (<see cref="AreaUse.Whole"/>): the positions that
    /// participate are fixed by §1985:VII.3.8.4 GR12 alone, so an OCCURS DEPENDING item of the area's first record description
    /// does not cut the sender short.
    /// <para>ZERO IS A LEGAL LENGTH here and must not raise EC-BOUND-REF-MOD: GR16's closing sentence is "If the
    /// number of bytes determined as above is zero, the record is a zero-length item", and §2023:14.9.25.4 GR1/GR2
    /// then space-fill the receiver — which is exactly what a zero-length window moves. It is an image WINDOW
    /// (<see cref="RuntimeApi.StrWindow"/>), not a reference modification the program wrote, so no range
    /// violation exists to raise.</para>
    /// <para>⛔ WHERE THE RECORD CLAUSE SIZES THE RECORD LARGER THAN EVERY DESCRIPTION
    /// (<see cref="FileModel.RecordClauseExceedsDescriptions"/>) the record area holds only the
    /// description-wide leading part of the record, so the image is the CONNECTOR's current record, which the READ made
    /// available at its own length (<c>CobolFile.CurrentRecord</c>; the sort store's returned image for a RETURN): the
    /// record §2023:13.18.43.4 GR6/GR7 sizes and GR16 counts.</para></summary>
    public static string CurrentRecord(BoundCurrentRecord n) =>
        RuntimeApi.StrWindow(
            n.File.RecordClauseExceedsDescriptions
                ? n.File.IsSortMerge ? RuntimeApi.SortLastReturnedImage(EmitText.FileKeyExpr(n.File))
                                     : RuntimeApi.FileCurrentRecord(EmitText.FileKeyExpr(n.File))
                : Of(null, n.Area, use: AreaUse.Whole),
            "1", CurrentRecordLength(n));

    /// <summary>§2023:13.18.43.4 GR16's two arms, rendered — "the number of bytes in the current record that
    /// participate as the sending operands in the implicit MOVE statement": GR16 a) "If data-name-1 is specified,
    /// by the content of the data item referenced by data-name-1" (the SAME expression GR13 a) renders for
    /// RELEASE/REWRITE/WRITE — <c>SequentialIoEmitter.VaryingLengthArg</c>; one rule text, one renderer), and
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
