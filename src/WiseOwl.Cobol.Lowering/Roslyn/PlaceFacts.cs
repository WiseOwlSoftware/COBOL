// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Lowering.Roslyn;

/// <summary>
/// THE FACTS OF A PLACE THAT ARE NO RENDERING (kb/Work PB7251; DESIGN-emit-tree.md section 4): the questions a place's readers and writers ask of its storage form - whether a store
/// is recorded on its cell, which omitted-argument guard its root is reached through, whether a numeric place holds its image, whether a group lives in a storage cell or is a
/// variable-length operand, how an occurs-depending group's extent is used. <see cref="PlaceTree"/>, the converted families and the text callers of <c>PlaceRenderer</c> all ask
/// them here, so the answer is one rule whichever builds the access.
/// </summary>
internal static class PlaceFacts
{
    /// <summary>Whether a store through the view <paramref name="v"/> is recorded on its cell (the text's <c>PlaceRenderer.Received</c> block, <c>PlaceTree.Received</c>): a view of a class located by a data-address
    /// pointer whose description holds a table of a fixed or DEPENDING occurrence count. The one rule; <c>PlaceTree</c>'s window store asks it too.</summary>
    internal static bool RecordsReceipt(RedefViewPlace v) =>
        v is { Cell.Segments: [RootSegment, ..], ViewItem.Root: { Class.BasedPointerField: not null } root }
        && DataItem.DescendantsOf(root).Any(static d => d.Occurs is not null && !d.IsDynamicTable);

    /// <summary>The *-ARG-OMITTED guard on the root <paramref name="place"/>'s storage is reached through, or
    /// null when the place is no part of a formal parameter that the compilation group can check. Asked of the finished
    /// place's own access paths, so a subitem, a subscripted element and a redefinition view of a formal answer as the
    /// formal does (§2023:14.9.4.4 GR12 raises at any reference "to" the parameter).</summary>
    /// <para>⛔ ONE ARM PER Place KIND, NO DISCARD (DESIGN-architecture-review §8.5 wave 2): a new kind is a
    /// compile error here, never a dropped guard.</para>
    internal static OmittedFormalGuard? RootGuard(Place place) => place switch
    {
        TableAllPlace or NumericImagePlace or NationalBytesPlace or GroupImagePlace or BitImagePlace or NatImagePlace
            or RefModPlace or OdoGroupPlace => RootGuard(((PlaceDecorator)place).Inner),
        MemberPlace m => RootGuardOf(m.Path),
        DynTablePlace t => RootGuardOf(t.Path),
        RedefViewPlace v => RootGuardOf(v.Backing),
        // A level-66 alias reaches the formal through its leaves, all items of one record, so the first guarded leaf answers.
        RenamesPlace n => n.Leaves.Select(RootGuard).FirstOrDefault(g => g is not null),
        // The special registers and the report counters are no part of a formal parameter.
        CapacityRegisterPlace or ReportSumCounterPlace or ReportPageCounterPlace or DebugRegisterPlace or ExceptionObjectPlace => null,
    };

    private static OmittedFormalGuard? RootGuardOf(AccessPath path) => path.Segments is [RootSegment root, ..] ? root.Guard : null;

    /// <summary>⛔ THE ONE SPELLING OF A ROOT MEMBER'S STORAGE, unguarded: the member's name (a containing program's member
    /// is the contained class's own by its bridge, ISO §2023:13.18.27.4 GR2). The path renderer's root and the
    /// statement-local hoist of a cell root (<c>ItemIdentification.Freeze</c>) both read it, so the two cannot reach
    /// different storage.</summary>
    internal static string RootStorage(RootFieldSegment root) => root.MemberClrName;

    /// <summary>Whether <paramref name="group"/> lives in a storage cell: a Tier-B class with no record struct, whose leaf vector
    /// <see cref="PlaceTree.GroupLeaves"/> and <see cref="PlaceTree.WriteGroupLeaves"/> compose member by member. The one test, asked by the text and by <c>GroupMove</c> (kb/Work PB6873).</summary>
    internal static bool IsCellBacked(Place group) => PlaceCursor.Over(group) is ViewCursor;

    /// <summary>True when a numeric place's storage is its character or byte IMAGE rather than a native carrier: an image-stored
    /// leaf (<see cref="DataItem.StoreAsImage"/>), an identity-coded window over a class's backing (a Tier-B REDEFINES view, a
    /// cell window), or a numeric item viewed as its storage bytes (<see cref="NumericImagePlace"/>). The one answer the carrier
    /// store (<c>PlaceRenderer.WriteCarrier</c>, <c>ArithmeticEmitter</c>), the in-place MOVE stores and the activation boundary's image channel (<c>CallEmitter.IsImageCarriedNumeric</c>)
    /// read.</summary>
    internal static bool HoldsNumericImage(Place p) =>
        p is RedefViewPlace { Coding: null } or NumericImagePlace || p.Item.StoreAsImage;

    /// <summary>True when <paramref name="p"/> is the variable-length group operand whose one-way character image is <c>PlaceRenderer.VarGroupOperandImage</c>'s current-extent image:
    /// the one test its text and <c>PlaceTree.CurrentImage</c>'s callers ask.</summary>
    internal static bool IsVarGroupOperand(Place p) =>
        p is { Item.IsGroup: true, ImageCapable: false, Item.CurrentExtentTransferImageCapable: true }
            && (p is not RedefViewPlace || p is RedefViewPlace { Coding: VarGroupWindow });

    /// <summary>⛔ THE §2023:13.18.38.4 GR8 DIRECTION LAW, written once: an occurs-depending group
    /// operand uses only its CURRENT-count part when it is SENDING (GR8a and GR8b agree) or when data-name-1 lies
    /// OUTSIDE it (GR8a, either direction); only a depending-INSIDE group as a RECEIVING operand takes the maximum
    /// length (GR8b's second sentence). Every channel reader — image, bit, national, text and tree — asks THIS, so the two
    /// directions cannot drift apart per channel again.</summary>
    internal static bool UsesCurrentExtent(OdoGroupPlace o, AccessDir dir) =>
        dir == AccessDir.Sending || !o.DependingInside;

    /// <summary>True for an elementary DYNAMIC-LENGTH item described in the LINKAGE SECTION — whose storage the
    /// activating element owns and wrote through its own DYNAMIC LENGTH clause (ISO §2023:14.2.3 GR8), so a sending read
    /// asks §2023:14.6.13.2 GR5's agreement. A dynamic-length item cannot be BASED (§2023:13.18.5.3 SR2)
    /// or redefined (§2023:13.18.44.3 SR17), so a LINKAGE one is a formal parameter's storage; the cell-backed twin is
    /// the <c>DynSlotWindow</c> read arm.</summary>
    internal static bool ReadsForeignDynamicLength(DataItem item) =>
        item is { IsDynamicLength: true, IsGroup: false, Section: EntrySection.Linkage };
}
