// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>⛔ THE FOUR CROSSING FORMS of one operand's storage at an activation boundary, and
/// the ONE vocabulary both sides of it speak: the ACTIVATING element builds its argument carrier in this shape
/// (<c>CallEmitter.RefCarrier</c>) and the ACTIVATED element declares and adopts its formal's carrier in
/// the same one (<c>ProgramEmitter</c>'s formal loop). Two independent formulations of one
/// rule (a caller chain of predicates and a callee <c>bool isNum</c>) would leave the callee no arm for a
/// managed-reference item, so a <c>USAGE POINTER</c> formal would be declared as a space-filled
/// <c>ManagedPointer&lt;string&gt;</c> and the generated C# would not compile.
/// <para>The four are exhaustive over what storage a COBOL item can BE in this model: a native scalar field, a
/// fixed-width character image, the §2023:8.5.1.12 variable-length component carrier, and a managed slot holding a
/// reference that has no byte image (<c>SlotWindow.CarriedBySlot</c>). <c>LinkageCarrierDriftTests</c> derives
/// its population from <see cref="PicCategory"/> itself, so a category added to the model is a RED TEST rather
/// than a silent fall into the character arm.</para></summary>
internal enum CallCrossing
{
    /// <summary>The item's own native carrier cell — a fixed-point or floating-point numeric leaf
    /// (<c>ManagedPointer&lt;long|ulong|Int128|UInt128|double|float&gt;</c>; kb/Work R12).</summary>
    Native,

    /// <summary>The fixed-width CHARACTER IMAGE (<c>ManagedPointer&lt;string&gt;</c>) — alphanumeric, national,
    /// boolean, numeric-edited, a zoned-image numeric leaf, a Tier-B window, and any fixed-length group.</summary>
    Text,

    /// <summary>The §2023:8.5.1.12 variable-length group carrier (<c>ManagedPointer&lt;CobolVarGroup&gt;</c>).</summary>
    VarGroup,

    /// <summary>A MANAGED SLOT — class pointer (data / program / function) or class object-reference, whose
    /// value is a managed reference with no byte image (<c>ManagedPointer&lt;ManagedPointer|ProgramPointer|
    /// FunctionPointer|«class»?&gt;</c>).</summary>
    Managed,
}

/// <summary>The storage an item crosses an activation boundary FROM — the input <see cref="ActivationCrossing.Of(DataItem, CrossingStorage)"/>
/// reads beside the description.</summary>
internal enum CrossingStorage
{
    /// <summary>The item's own storage in its program: a native numeric is its native cell, a variable-length group whose
    /// current extent composes is its §2023:8.5.1.12 carrier (<see cref="ImageCapability.extension(DataItem).CurrentExtentImageCapable"/>).</summary>
    Own,

    /// <summary>A host entry's DETACHED storage (DESIGN-external-repository §4.3): an image-stored copy of the description,
    /// in which every fixed-point item is its character image (only a floating-point or index item keeps a native cell) and
    /// a group is variable-length exactly when its record holds §2023:8.5.1.12 components (<see cref="CellComponents"/>).</summary>
    HostImage,
}

/// <summary>The form in which a data item CROSSES an activation boundary (an INVOKE, a CALL, a host entry) — a pure
/// function of its description, read by the binder and the backend alike (it lives in the model, not the OO class table,
/// which the backend may not name).</summary>
public static class ActivationCrossing
{
    /// <summary>True when an item's own STORAGE is characters: a group (its image), an image-stored numeric, an
    /// alphanumeric or edited item (<see cref="DataItem.IsStringCarrier"/>). It is what an operand of the element at hand is
    /// read and stored as. What a METHOD's formal or returning item crosses as is
    /// <see cref="MethodCrossesAsCharacters"/>, which no storage decision reaches.</summary>
    public static bool StringCarried(DataItem item) => item.IsGroup || item.IsStringCarrier;

    /// <summary>⛔ WHETHER A METHOD'S FORMAL PARAMETER OR RETURNING ITEM CROSSES THE METHOD BOUNDARY AS CHARACTERS: a function of
    /// the item's DESCRIPTION and of nothing else, so every compilation that has the description has the answer (ISO §2023:8.13:
    /// the external repository holds the description of the parameters and the returning item). A method's C# signature is built
    /// from it once (<c>OoSignatureNodes.CrossingType</c>), and the class that defines the method, a class that overrides it or
    /// implements it, an interface that prototypes it and an element that invokes it each build the same one, whether they stand
    /// in one compilation group or in separate ones. How a method stores the item is that method's own decision
    /// (<c>StorageFormPass</c> reads its statements), so where the two differ the method converts at its boundary.
    /// <para>A fixed-point numeric item crosses as its image, because the content the activating element passes or receives may
    /// be one no numeric value represents (§2023:14.2.3 GR8, §2023:14.2.3 GR6) and a native carrier holds a value. A
    /// floating-point or index item crosses on its native carrier, which holds every content of its usage.</para></summary>
    public static bool MethodCrossesAsCharacters(DataItem item) =>
        item.IsGroup || item.Pic is { IsStringCarrier: true } || HasFixedPointImage(item);

    /// <summary>⛔ THE ONE "is this an elementary fixed-point numeric item with a pinned storage image" test (USAGE DISPLAY,
    /// NATIONAL, BINARY, COMP-5, BINARY-CHAR to BINARY-DOUBLE, PACKED-DECIMAL): the item <c>StorageFormPass</c> may store as its
    /// image, and the item a method boundary carries as one (<see cref="MethodCrossesAsCharacters"/>).</summary>
    public static bool HasFixedPointImage(DataItem item) =>
        !item.IsGroup && item.Pic is { Category: PicCategory.Numeric, IsFloat: false, HasImageByteForm: true, Usage: not Usage.Index };

    /// <summary>Whether the storage of the elementary fixed-point item <paramref name="item"/> can hold content its numeric value does not tell: characters that are no digits, or a
    /// zero with a minus sign (USAGE DISPLAY, NATIONAL and PACKED-DECIMAL). A binary item's value is its content.</summary>
    public static bool HoldsAnyCharacters(DataItem item) =>
        HasFixedPointImage(item) && item.Pic!.ByteForm is not WiseOwl.Cobol.Runtime.NumericByteForm.Binary;

    /// <summary>⛔ THE LEAF-VECTOR CROSSING FORM: a strongly-typed group with NO boundary character
    /// image — §2023:13.18.60.3 confines a subordinate object reference to a strong type declaration, so this is every
    /// strong group holding an object-reference (or class-pointer) leaf. It crosses an activation boundary as the
    /// <c>object?[]</c> of its record struct's physical fields, made by the sender's <c>AsLeaves</c> and stored by the
    /// RECEIVER's instance <c>WithLeaves</c> (both emitted by <c>RecordStructEmitter</c>; an instance store, because a
    /// dynamic-capacity table is recreated in the receiver's own description): the two sides are of the SAME type (§2023:14.8.2.2 / §2023:14.8.3.2 "both shall be of the same
    /// type", decided before any carrier is chosen), so their fields correspond one to one, while their C# record
    /// structs are distinct (every TYPE clone has its own, and two equivalent type declarations in two source elements
    /// are two types) — a field-wise copy through a neutral vector is the one carrier that works between any two of
    /// them. An object reference is copied as a reference.
    /// <para>⛔ A VARIABLE-LENGTH STRONG GROUP IS IN WHEN IT HAS NO OTHER FORM. One whose current extent
    /// composes crosses on its §2023:8.5.1.12 carrier (<see cref="ImageCapability.extension(DataItem).BoundaryImageCapable"/> excludes it here); one that
    /// holds a reference leaf has no such carrier — a pointer or object reference is no member of
    /// <c>ImageCapability.CurrentExtentComposes</c>'s law — and nothing in §2023:8.5.1.12.1 bars a strong group from being
    /// variable-length, so §2023:14.8.2.2 SR2's "both shall be of the same type" makes this vector its crossing too: a
    /// dynamic-length member rides it as its current content and a dynamic-capacity table as its current occurrences, each
    /// in its element's form, recreated in the receiver's description (§2023:14.6.9.2). Excluding the shape refused legal
    /// source (COBOL1688 on the CALL, COBOL1513 on the prototype) and staged a group MOVE of it loud.</para>
    /// It is tested BEFORE <see cref="StringCarried"/>, which is true of every group.</summary>
    public static bool LeafCarried(DataItem item) =>
        item.IsGroup && !item.BoundaryImageCapable && StrongTypeModel.IsStrongGroup(item);

    /// <summary>⛔ THE ONE CLASSIFIER OF AN ITEM'S CROSSING FORM, for every side of every boundary: a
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
    /// place is a view or a slice. The test is asked of the place's CODING, never of its shape: a cell-backed
    /// area (BASED, EXTERNAL, or one whose ADDRESS OF is taken) renders every member as a <see cref="RedefViewPlace"/>, and a
    /// managed member's view (<see cref="SlotWindow"/>) or a variable-length group's (<see cref="VarGroupWindow"/>) IS that item's storage, so it crosses as the item does. Any other view is its backing's characters. A
    /// reference-modified slice is a character run over its base, whatever carries the base: §2023:8.4.3.3.4 GR2 and GR3 operate on
    /// a numeric identifier-1 "as if it were redefined as a data item of class and category alphanumeric" (or national), so a slice of
    /// a native numeric cell crosses as characters and never as that cell's value. §2023:13.18.44.3 SR12 /
    /// SR14 bar a redefinition of a pointer or object item and §2023:8.4.3.3.3 SR1 admits reference modification only for
    /// character-class and display/national numeric operands, so a nonconforming shape keeps the character arm's loud.
    /// <para>The variable-length arm is deliberately NARROWER than "is a variable-length group": it demands
    /// <see cref="ImageCapability.extension(DataItem).CurrentExtentImageCapable"/>, so a shape outside that gate (an OCCURS DEPENDING member, an
    /// in-element runtime length) takes the ordinary arms and still stages the documented Tier-C loud.</para></summary>
    internal static CallCrossing Of(Place p) => p switch
    {
        RedefViewPlace { Coding: SlotWindow } => SlotWindow.CarriedBySlot(p.Item) ? CallCrossing.Managed : CallCrossing.Text,
        RedefViewPlace { Coding: VarGroupWindow } => p.Item.CurrentExtentImageCapable ? CallCrossing.VarGroup : CallCrossing.Text,
        RedefViewPlace => CallCrossing.Text,
        RefModPlace => CallCrossing.Text,
        _ => Of(p.Item),
    };
}
