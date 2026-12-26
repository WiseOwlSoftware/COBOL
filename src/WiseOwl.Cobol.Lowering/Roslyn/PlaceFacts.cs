// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Lowering.Roslyn;

/// <summary>
/// THE FACTS OF A PLACE THAT ARE NO RENDERING (kb/Work PB7251; DESIGN-emit-tree.md section 4): the questions a place's readers and writers ask of its storage form - whether a store
/// is recorded on its cell, which omitted-argument guard its root is reached through, whether a numeric place holds its image, whether a group lives in a storage cell or is a
/// variable-length operand, how an occurs-depending group's extent is used. <see cref="PlaceTree"/> and the families that build an access all ask
/// them here, so the answer is one rule whichever builds it.
/// </summary>
internal static class PlaceFacts
{
    /// <summary>Whether a store through the view <paramref name="v"/> is recorded on its cell (<c>PlaceTree.Received</c>): a view of a class located by a data-address
    /// pointer whose description holds a table of a fixed or DEPENDING occurrence count. The one rule; <c>PlaceTree</c>'s window store asks it too.</summary>
    internal static bool RecordsReceipt(RedefViewPlace v) =>
        v is { Cell.Segments: [RootSegment, ..], ViewItem.Root: { Class.BasedPointerField: not null } root }
        && RecordTree.DescendantsOf(root).Any(static d => d.Occurs is not null && !d.IsDynamicTable);

    /// <summary>The *-ARG-OMITTED guard on the root <paramref name="place"/>'s storage is reached through, or
    /// null when the place is no part of a formal parameter that the compilation group can check. Asked of the finished
    /// place's own access paths, so a subitem, a subscripted element and a redefinition view of a formal answer as the
    /// formal does (§2023:14.9.4.4 GR12 raises at any reference "to" the parameter).</summary>
    internal static OmittedFormalGuard? RootGuard(Place place) => StoragePath(place)?.Segments is [RootSegment root, ..] ? root.Guard : null;

    /// <summary>The access path of the storage <paramref name="place"/> lies in: the item's own path, or its view's backing. Null for a special register or a report counter,
    /// which no path of a record reaches.</summary>
    /// <remarks>⛔ ONE ARM PER Place KIND, NO DISCARD (DESIGN-architecture-review §8.5 wave 2): a new kind is a compile error here.</remarks>
    private static AccessPath? StoragePath(Place place) => place switch
    {
        TableAllPlace or NumericImagePlace or NationalBytesPlace or GroupImagePlace or BitImagePlace or NatImagePlace
            or RefModPlace or OdoGroupPlace => StoragePath(((PlaceDecorator)place).Inner),
        MemberPlace m => m.Path,
        DynTablePlace t => t.Path,
        RedefViewPlace v => v.Backing,
        // The leaves of a level-66 alias are items of one record, none subject to an OCCURS clause (§2023:13.18.45.3 SR3), so any of them states the record's root.
        RenamesPlace n => n.Leaves.Select(StoragePath).FirstOrDefault(p => p is not null),
        CapacityRegisterPlace or ReportSumCounterPlace or ReportPageCounterPlace or DebugRegisterPlace or ExceptionObjectPlace => null,
    };

    /// <summary>The path of the innermost dynamic-capacity table element <paramref name="place"/> is or lies in, ending at that element's <see cref="DynTableSegment"/>, or null
    /// when it is part of no dynamic-capacity table.</summary>
    internal static AccessPath? DynamicElement(Place place)
    {
        if (StoragePath(place) is not { } path) return null;
        for (int i = path.Segments.Count - 1; i >= 0; i--)
            if (path.Segments[i] is DynTableSegment) return new AccessPath([.. path.Segments.Take(i + 1)]);
        return null;
    }

    /// <summary>Whether locating <paramref name="occurrence"/>, one occurrence of a table (<c>PlaceTree.Located</c>), can set an exception
    /// condition: a based item whose address may be NULL (§2023:13.18.5.4 GR3), an omitted formal parameter, or a subscript that may be out of
    /// range (§2023:8.4.2.3.4 GR2), which every one but the constant 1 may be.</summary>
    internal static bool LocatingCanRaise(Place occurrence) =>
        occurrence.Item.Root.IsBased || RootGuard(occurrence) is not null || occurrence switch
        {
            MemberPlace m => m.Path.Segments.Any(MayBeOutOfRange),
            RedefViewPlace v => v.Offset.Int32Literal is null || v.Backing.Segments.Any(MayBeOutOfRange),
            _ => true,
        };

    private static bool MayBeOutOfRange(AccessSegment step) => step is DynTableSegment or FixedTableSegment { OneBasedIndex.Int32Literal: not 1 };

    /// <summary>⛔ THE ONE SPELLING OF A ROOT MEMBER'S STORAGE, unguarded: the member's name (a containing program's member
    /// is the contained class's own by its bridge, ISO §2023:13.18.27.4 GR2). The path renderer's root and the
    /// statement-local hoist of a cell root (<c>ItemIdentification.Freeze</c>) both read it, so the two cannot reach
    /// different storage.</summary>
    internal static string RootStorage(RootFieldSegment root) => root.MemberClrName;

    /// <summary>Whether <paramref name="group"/> lives in a storage cell: a Tier-B class with no record struct, whose leaf vector
    /// <see cref="PlaceTree.GroupLeaves"/> and <see cref="PlaceTree.WriteGroupLeaves"/> compose member by member. The one test, asked by <c>PlaceTree</c> and by <c>GroupMove</c> (kb/Work PB6873).</summary>
    internal static bool IsCellBacked(Place group) => PlaceCursor.Over(group) is ViewCursor;

    /// <summary>True when a numeric place's storage is its character or byte IMAGE rather than a native carrier: an image-stored
    /// leaf (<see cref="DataItem.StoreAsImage"/>), an identity-coded window over a class's backing (a Tier-B REDEFINES view, a
    /// cell window), or a numeric item viewed as its storage bytes (<see cref="NumericImagePlace"/>). The one answer the carrier
    /// store (<c>PlaceTree.WriteCarrier</c>, <c>ArithmeticEmitter</c>), the in-place MOVE stores and the activation boundary's image channel (<c>CallEmitter.IsImageCarriedNumeric</c>)
    /// read.</summary>
    internal static bool HoldsNumericImage(Place p) =>
        p is RedefViewPlace { Coding: null } or NumericImagePlace || p.Item.StoreAsImage;

    /// <summary>True when <paramref name="p"/> is the variable-length group operand whose one-way character image is its current-extent image:
    /// the one test <c>PlaceTree.CurrentImage</c>'s callers ask.</summary>
    internal static bool IsVarGroupOperand(Place p) =>
        p is { Item.IsGroup: true, ImageCapable: false, Item.CurrentExtentTransferImageCapable: true }
            && (p is not RedefViewPlace || p is RedefViewPlace { Coding: VarGroupWindow });

    /// <summary>⛔ THE §2023:13.18.38.4 GR8 DIRECTION LAW, written once: an occurs-depending group
    /// operand uses only its CURRENT-count part when it is SENDING (GR8a and GR8b agree) or when data-name-1 lies
    /// OUTSIDE it (GR8a, either direction); only a depending-INSIDE group as a RECEIVING operand takes the maximum
    /// length (GR8b's second sentence). Every channel reader — image, bit and national — asks THIS, so the two
    /// directions cannot drift apart per channel again.</summary>
    internal static bool UsesCurrentExtent(OdoGroupPlace o, AccessDir dir) =>
        dir == AccessDir.Sending || !o.DependingInside;

    /// <summary>What a variable-length group operand is composed for (<see cref="ComposeVarGroup"/>): the statement operand's carrier at its current extent, the activation
    /// boundary's carrier at its maximum (§2023:14.8.2.2), the record image (and its extent table) that is read back, the one-way transfer image, and the record store that
    /// decomposes a record read back.</summary>
    internal enum VarGroupUse { Operand, Boundary, Image, TransferImage, Store }

    /// <summary>The OCCURS DEPENDING count a variable-length group's composing method or cell helper takes: none when the group holds no such table, the CURRENT count of the
    /// operand's occurs-depending wrapper (§2023:13.18.38.4 GR7's clamped value, GR8), or the table's MAXIMUM, which an activation boundary carries ("the maximum length is used",
    /// §2023:14.8.2.2).</summary>
    internal closed record OdoCount
    {
        /// <summary>The group holds no OCCURS DEPENDING table.</summary>
        public sealed record NoTable : OdoCount;

        /// <summary>The current count data-name-1 of <paramref name="Odo"/> names, clamped to the table's bounds.</summary>
        public sealed record Current(OdoGroupPlace Odo) : OdoCount;

        /// <summary>The table's maximum occurrence count.</summary>
        public sealed record Maximum(int Occurs) : OdoCount;
    }

    /// <summary>How a variable-length group operand is composed (<see cref="ComposeVarGroup"/>): from its CELL's window, with the count the cell's helpers take (null for zero:
    /// the group holds no table, or a store, which takes its count from the record); by its record struct's generated method, with the count that method takes; or not at all
    /// (the Tier-C island, naming the item).</summary>
    internal closed record VarGroupComposition
    {
        public sealed record Cell(RedefViewPlace View, VarGroupWindow Window, OdoCount? Count) : VarGroupComposition;
        public sealed record Struct(Place Inner, OdoCount Odo) : VarGroupComposition;
        public sealed record Loud(DataItem Item) : VarGroupComposition;
    }

    /// <summary>⛔ THE ONE DECISION OF WHICH STORAGE SHAPE COMPOSES A VARIABLE-LENGTH GROUP OPERAND: peel the occurs-depending wrapper (<see cref="PeelOdo"/>), then a
    /// cell-backed window composes when its count is known (or the group holds no table) and the current-extent composer admits it (the window cuts its fixed run, so the table
    /// has to be its trailing storage, §2023:13.18.38.3 SR22), else the Tier-C island when the count has no source, the window did not compose or the struct lacks the method,
    /// else the struct's method. The image, its extent table, the carriers and the record store all read it, so a record is never sent with a table computed from another shape
    /// than its image.</summary>
    internal static VarGroupComposition ComposeVarGroup(Place group, VarGroupUse use)
    {
        var (inner, odo) = PeelOdo(group, maximum: use == VarGroupUse.Boundary);
        bool countKnown = use == VarGroupUse.Store || odo is not null;
        bool holdsNoTable = use != VarGroupUse.Store && odo is OdoCount.NoTable;
        return inner.Undecorated switch
        {
            RedefViewPlace { Coding: VarGroupWindow g } v when holdsNoTable || (countKnown && Composes(v.Item, use, window: true)) =>
                new VarGroupComposition.Cell(v, g, odo is OdoCount.NoTable ? null : odo),
            _ when !countKnown || inner.Undecorated is RedefViewPlace { Coding: VarGroupWindow } || !Composes(inner.Item, use, window: false) =>
                new VarGroupComposition.Loud(inner.Item),
            _ => new VarGroupComposition.Struct(inner, odo ?? new OdoCount.NoTable()),
        };
    }

    /// <summary>The operand's storage place with the occurs-depending wrapper peeled, and the count its current-extent methods take: none when the group holds no such table, the
    /// wrapper's count (current, or the maximum at a boundary), and null when the group holds the table but nothing names its count (a LINKAGE formal's own root, a method's root
    /// group: the maximum is a fact of the declaration, so a boundary needs no data-name-1, while a current count has no source, the Tier-C island and never a guessed extent).</summary>
    private static (Place Inner, OdoCount? Count) PeelOdo(Place group, bool maximum) =>
        group is OdoGroupPlace o ? (o.Inner, maximum ? new OdoCount.Maximum(o.MaxOccurs) : new OdoCount.Current(o))
        : RecordTree.OdoTableBeneath(group.Item) is { } table ? (group, maximum ? new OdoCount.Maximum(RecordLayout.Occurrences(table)) : null)
        : (group, new OdoCount.NoTable());

    /// <summary>The capability a use asks of the group: the one-way transfer admits a class pointer/object leaf (<see cref="ImageCapability.extension(DataItem).CurrentExtentTransferImageCapable"/>); a
    /// record read back through the struct may also hold a message-tag leaf its <c>FromContiguousImage</c> decodes, which a cell's slots never hold; every other use asks
    /// <see cref="ImageCapability.extension(DataItem).CurrentExtentImageCapable"/>.</summary>
    private static bool Composes(DataItem item, VarGroupUse use, bool window) =>
        use == VarGroupUse.TransferImage ? item.CurrentExtentTransferImageCapable
        : use == VarGroupUse.Store ? item.CurrentExtentImageCapable || (!window && item.CurrentExtentMessageImageCapable)
        : item.CurrentExtentImageCapable;

    /// <summary>True for an elementary DYNAMIC-LENGTH item described in the LINKAGE SECTION — whose storage the
    /// activating element owns and wrote through its own DYNAMIC LENGTH clause (ISO §2023:14.2.3 GR8), so a sending read
    /// asks §2023:14.6.13.2 GR5's agreement. A dynamic-length item cannot be BASED (§2023:13.18.5.3 SR2)
    /// or redefined (§2023:13.18.44.3 SR17), so a LINKAGE one is a formal parameter's storage; the cell-backed twin is
    /// the <c>DynSlotWindow</c> read arm.</summary>
    internal static bool ReadsForeignDynamicLength(DataItem item) =>
        item is { IsDynamicLength: true, IsGroup: false, Section: EntrySection.Linkage };

    /// <summary>An elementary alphanumeric or national item held in its own string field, whose read is its characters (<c>FieldCharacters.Of</c>'s arm for both categories): the
    /// identifier whose content names a unit (<c>PtrEmitter.UnitName</c>, §2023:8.4.3.12.4 GR1).</summary>
    internal static bool HoldsItsCharacters(Place p) =>
        p is MemberPlace or DynTablePlace
        && p.Item is { IsGroup: false, IsAnyLength: false, StoreAsImage: false }
        && p.Item.Pic is { Category: PicCategory.Alphanumeric or PicCategory.National };
}
