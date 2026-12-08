// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>⛔ THE FOUR CROSSING FORMS of one operand's storage at an activation boundary (kb/Work PB663), and
/// the ONE vocabulary both sides of it speak: the ACTIVATING element builds its argument carrier in this shape
/// (<c>CallEmitter.RefCarrier</c>) and the ACTIVATED element declares and adopts its formal's carrier in
/// the same one (<c>ProgramEmitter</c>'s formal loop). They used to be two independent formulations of one
/// rule — a caller chain of three predicates and a callee <c>bool isNum</c> — and the callee's had no arm for a
/// managed-reference item at all, so a <c>USAGE POINTER</c> formal was declared as a space-filled
/// <c>ManagedPointer&lt;string&gt;</c> and the generated C# did not compile.
/// <para>The four are exhaustive over what storage a COBOL item can BE in this model: a native scalar field, a
/// fixed-width character image, the §2023:8.5.1.12 variable-length component carrier, and a managed slot holding a
/// reference that has no byte image (<c>SlotWindow.CarriedBySlot</c>). <c>LinkageCarrierDriftTests</c> derives
/// its population from <see cref="PicCategory"/> itself, so a category added to the model is a RED TEST rather
/// than a silent fall into the character arm.</para></summary>
internal enum CallCrossing
{
    /// <summary>The item's own native carrier cell — a fixed-point or floating-point numeric leaf
    /// (<c>ManagedPointer&lt;long|ulong|Int128|UInt128|double|float&gt;</c>; kb/Work R12 + PB238).</summary>
    Native,

    /// <summary>The fixed-width CHARACTER IMAGE (<c>ManagedPointer&lt;string&gt;</c>) — alphanumeric, national,
    /// boolean, numeric-edited, a zoned-image numeric leaf, a Tier-B window, and any fixed-length group.</summary>
    Text,

    /// <summary>The §2023:8.5.1.12 variable-length group carrier (<c>ManagedPointer&lt;CobolVarGroup&gt;</c>;
    /// kb/Work PB204).</summary>
    VarGroup,

    /// <summary>A MANAGED SLOT — class pointer (data / program / function) or class object-reference, whose
    /// value is a managed reference with no byte image (<c>ManagedPointer&lt;ManagedPointer|ProgramPointer|
    /// FunctionPointer|«class»?&gt;</c>; kb/Work PB663 + PB231).</summary>
    Managed,
}

/// <summary>The storage an item crosses an activation boundary FROM — the input <see cref="ActivationCrossing.Of(DataItem, CrossingStorage)"/>
/// reads beside the description (kb/Work PB6288).</summary>
internal enum CrossingStorage
{
    /// <summary>The item's own storage in its program: a native numeric is its native cell, a variable-length group whose
    /// current extent composes is its §2023:8.5.1.12 carrier (<see cref="DataItem.CurrentExtentImageCapable"/>).</summary>
    Own,

    /// <summary>A host entry's DETACHED storage (DESIGN-external-repository §4.3): an image-stored copy of the description,
    /// in which every fixed-point item is its character image (only a floating-point or index item keeps a native cell) and
    /// a group is variable-length exactly when its record holds §2023:8.5.1.12 components (<see cref="CellComponents"/>).</summary>
    HostImage,
}

/// <summary>The form in which a data item CROSSES an activation boundary (an INVOKE, a CALL, a host entry) — a pure
/// function of its description, read by the binder and the backend alike (kb/Work PB2403: it left the OO class table,
/// which the backend may not name).</summary>
public static class ActivationCrossing
{
    /// <summary>True when an item CROSSES the INVOKE boundary as a character string: groups (image crossing),
    /// image-stored numerics, alphanumeric / numeric-edited items. Native numerics and object references cross
    /// typed. The §2023:14.8.2 strict-conformance bind rules guarantee both sides agree on the crossing form's
    /// WIDTH/description — which is what keeps the marshaling free of cross-class numeric profiles.
    /// (THE one definition: the binder's storage-form harmonize and the emitter's signature and marshaling
    /// renders both consult it; model data since kb/Work PB2403, so the backend reads it without the class table.)
    /// A leaf crosses as characters exactly when it is string-carried — the ONE carrier decision
    /// (<see cref="DataItem.IsStringCarrier"/>, kb/Work PB3255) — and a group adds its image crossing.</summary>
    public static bool StringCarried(DataItem item) => item.IsGroup || item.IsStringCarrier;

    /// <summary>⛔ THE LEAF-VECTOR CROSSING FORM (kb/Work PB1116): a strongly-typed group with NO boundary character
    /// image — §2023:13.18.60.3 confines a subordinate object reference to a strong type declaration, so this is every
    /// strong group holding an object-reference (or class-pointer) leaf. It crosses an activation boundary as the
    /// <c>object?[]</c> of its record struct's physical fields, made by the sender's <c>AsLeaves</c> and stored by the
    /// RECEIVER's instance <c>WithLeaves</c> (both emitted by <c>RecordStructEmitter</c>; an instance store, because a
    /// dynamic-capacity table is recreated in the receiver's own description): the two sides are of the SAME type (§2023:14.8.2.2 / §2023:14.8.3.2 "both shall be of the same
    /// type", decided before any carrier is chosen), so their fields correspond one to one, while their C# record
    /// structs are distinct (every TYPE clone has its own, and two equivalent type declarations in two source elements
    /// are two types) — a field-wise copy through a neutral vector is the one carrier that works between any two of
    /// them. An object reference is copied as a reference.
    /// <para>⛔ A VARIABLE-LENGTH STRONG GROUP IS IN WHEN IT HAS NO OTHER FORM (kb/Work PB3139). One whose current extent
    /// composes crosses on its §2023:8.5.1.12 carrier (<see cref="DataItem.BoundaryImageCapable"/> excludes it here); one that
    /// holds a reference leaf has no such carrier — a pointer or object reference is no member of
    /// <c>DataItem.CurrentExtentComposes</c>'s law — and nothing in §2023:8.5.1.12.1 bars a strong group from being
    /// variable-length, so §2023:14.8.2.2 SR2's "both shall be of the same type" makes this vector its crossing too: a
    /// dynamic-length member rides it as its current content and a dynamic-capacity table as its current occurrences, each
    /// in its element's form, recreated in the receiver's description (§2023:14.6.9.2). Excluding the shape refused legal
    /// source (COBOL1688 on the CALL, COBOL1513 on the prototype) and staged a group MOVE of it loud.</para>
    /// It is tested BEFORE <see cref="StringCarried"/>, which is true of every group.</summary>
    public static bool LeafCarried(DataItem item) =>
        item.IsGroup && !item.BoundaryImageCapable && StrongTypeModel.IsStrongGroup(item);

    /// <summary>⛔ THE ONE CLASSIFIER OF AN ITEM'S CROSSING FORM (kb/Work PB663, PB6288), for every side of every boundary: a
    /// CALL or INVOKE argument (<see cref="Of(Place)"/>), a carrier-resident LINKAGE formal (its own storage, which has no
    /// <see cref="Place"/>) and a host entry's detached storage (<see cref="CrossingStorage.HostImage"/>). Managed first, as a
    /// pointer item is neither a group nor a character shape; VarGroup before Text because <see cref="StringCarried"/> is
    /// true of every group.</summary>
    internal static CallCrossing Of(DataItem item, CrossingStorage storage = CrossingStorage.Own) => storage switch
    {
        _ when SlotWindow.CarriedBySlot(item) => CallCrossing.Managed,
        CrossingStorage.Own => item.CurrentExtentImageCapable ? CallCrossing.VarGroup
            : StringCarried(item) ? CallCrossing.Text
            : CallCrossing.Native,
        CrossingStorage.HostImage => item.IsGroup ? CellComponents.PerOccurrence(item) > 0 ? CallCrossing.VarGroup : CallCrossing.Text
            : item.Pic is { Category: PicCategory.Numeric } pic && (pic.IsFloat || pic.Usage is Usage.Index) ? CallCrossing.Native
            : CallCrossing.Text,
        _ => throw new System.Diagnostics.UnreachableException($"crossing storage {storage}"),
    };

    /// <summary>The crossing form of an operand PLACE: its item's (<see cref="Of(DataItem, CrossingStorage)"/>) unless the
    /// place is a view or a slice. The test is asked of the place's CODING, never of its shape (kb/Work PB1632): a cell-backed
    /// area (BASED, EXTERNAL, or one whose ADDRESS OF is taken) renders every member as a <see cref="RedefViewPlace"/>, and a
    /// managed member's view (<see cref="SlotWindow"/>) or a variable-length group's (<see cref="VarGroupWindow"/>; kb/Work
    /// PB1026) IS that item's storage, so it crosses as the item does. Any other view is its backing's characters. A
    /// reference-modified slice is a character run over its base, never a slot or a component carrier: §2023:13.18.44.3 SR12 /
    /// SR14 bar a redefinition of a pointer or object item and §2023:8.4.3.3.3 SR1 admits reference modification only for
    /// character-class and display/national numeric operands, so a nonconforming shape keeps the character arm's loud.
    /// <para>The variable-length arm is deliberately NARROWER than "is a variable-length group": it demands
    /// <see cref="DataItem.CurrentExtentImageCapable"/>, so a shape outside that gate (an OCCURS DEPENDING member, an
    /// in-element runtime length) takes the ordinary arms and still stages the documented Tier-C loud (kb/Work PB204).</para></summary>
    internal static CallCrossing Of(Place p) => p switch
    {
        RedefViewPlace { Coding: SlotWindow } => SlotWindow.CarriedBySlot(p.Item) ? CallCrossing.Managed : CallCrossing.Text,
        RedefViewPlace { Coding: VarGroupWindow } => p.Item.CurrentExtentImageCapable ? CallCrossing.VarGroup : CallCrossing.Text,
        RedefViewPlace => CallCrossing.Text,
        RefModPlace => StringCarried(p.Item) ? CallCrossing.Text : CallCrossing.Native,
        _ => Of(p.Item),
    };
}
