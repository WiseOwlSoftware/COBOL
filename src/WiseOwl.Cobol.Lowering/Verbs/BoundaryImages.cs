// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE ONE READ AND THE ONE STORE OF A PLACE AT THE ACTIVATION BOUNDARY (ISO §2023:14.2.3 GR8 and GR9): the image a BY REFERENCE argument's storage is, the content a sending operand
/// has, the copy an activation returns and the store of a result, with the checked view of an occurrence that may not exist. CALL, INVOKE, an activated element's formals and a
/// report's CONTROL items read and store through it.
/// </summary>
internal sealed class BoundaryImages(EmitContext ctx, NumericRenderer num)
{
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly PrimitiveType Int = new(Primitive.Int32);

    private TreeEmission Tree => ctx.RequiredTree("an activation");

    private EmitBuilder B => Tree.Builder;

    /// <summary>⛔ THE STRING IMAGE A PLACE CONTRIBUTES ACROSS THE ACTIVATION BOUNDARY: a reference-modified operand's slice (an elementary alphanumeric item over the slice,
    /// §2023:8.4.3.3.4 GR6, never the group arm), a bit or national group's ELEMENTARY value (§2023:14.8.2.1 NOTE: "A bit group or national group is treated as an elementary
    /// item"), a group's FULL storage image — not its operand value, and not an occurs-depending group's current extent: a BY REFERENCE formal "occupies the same storage area as
    /// the argument" (§2023:14.2.3 GR8) — an image-carried numeric leaf's storage bytes (GR9 moves the argument "without conversion"), and otherwise the item's operand text.
    /// <see cref="BoundaryStore"/> is its mirror, arm for arm.
    /// <para>⛔ A CROSSING BY REFERENCE REFERENCES NO CONTENT. An identifier is a sending operand of the CALL only where BY REFERENCE is neither specified nor implied (§2023:14.9.4.3
    /// SR4), so <paramref name="sending"/> checks nothing here (§2023:14.6.13.2 GR1) and content that is not valid reaches the formal as it stands: the activated element's class
    /// condition is what tells it. <see cref="ContentImage"/> passes the ordinary reference.</para></summary>
    public EmitExpr BoundaryImage(Place p, SendingRef sending = SendingRef.NotReferenced)
    {
        var tree = Tree;
        var b = tree.Builder;
        var places = tree.Places;
        if (p is RefModPlace slice) return new OperandCharacters(num).FieldImage(slice, sending: sending);
        if (BoundaryFacts.IsAsIfGroupCrossing(p)) return places.SendingGroupValue(BoundaryFacts.FullAllocation(p));
        if (p.Item.IsGroup) return places.GroupImage(p, transfer: false);
        if (BoundaryFacts.IsImageCarriedNumeric(p)) return tree.Places.Read(p);
        return new OperandCharacters(num).FieldImage(p, sending: sending);
    }

    /// <summary>⛔ THE BY CONTENT READ of a character-image argument — <see cref="BoundaryImage"/>, except that an OCCURS DEPENDING group sends only its current extent
    /// (§2023:14.8.2.2: "For an occurs-depending group item passed by content, the length of the argument is determined by the rules of the OCCURS clause for a sending data item").</summary>
    public EmitExpr ContentImage(Place p)
    {
        if (p is not OdoGroupPlace) return BoundaryImage(p, SendingRef.Normal);
        return Tree.Places.SendingGroupValue(p);
    }

    /// <summary>⛔ A BOUNDARY COPY of a character image into its storage — the write half of a BY REFERENCE argument's view and a formal's copy-in: <see cref="BoundaryStore"/>,
    /// except that a GROUP of a cell-backed class takes the image as the copy it is, which records no receiving reference (a group's write half is a whole-image copy at the
    /// return, whichever occurrences the activated element stored into).</summary>
    public EmitStmt BoundaryCopy(Place p, EmitExpr value) =>
        p.Item.IsGroup && BoundaryFacts.FullAllocation(p) is RedefViewPlace v
            ? Tree.Places.WriteGroupCopy(v, value)
            : BoundaryStore(p, value);

    /// <summary>⛔ THE BOUNDARY WRITE HALF (the mirror of <see cref="BoundaryImage"/> arm for arm): a reference-modified operand splices
    /// its slice back, a bit or national group distributes its elementary value, a group its FULL image, and an image-carried numeric leaf stores the text as it stands, fitted
    /// to its character positions (content in, content out: §2023:14.2.3 GR8, §2023:14.6.5).</summary>
    public EmitStmt BoundaryStore(Place p, EmitExpr value)
    {
        var tree = Tree;
        var b = tree.Builder;
        if (p is RefModPlace) return tree.Places.Write(p, value);
        if (BoundaryFacts.IsAsIfGroupCrossing(p)) return tree.Places.Write(BoundaryFacts.FullAllocation(p), value);
        if (p.Item.IsGroup && p is not RedefViewPlace)
            return tree.Places.WriteFullGroupImage(p, value);
        if (BoundaryFacts.IsImageCarriedNumeric(p))
            return tree.Places.Write(p, b.Call(RuntimeRefs.CobolString.Store, null, value, b.Constant(Int, p.Item.ImageWidth), b.Constant(Bool, false), b.Constant(new PrimitiveType(Primitive.Char), ' ')));
        return tree.Places.Write(p, value);
    }

    /// <summary>The carrier <paramref name="view"/> of the BY REFERENCE argument <paramref name="p"/>, a CALL's or an INVOKE's: the view itself, and where a subscript can
    /// select no occurrence (<see cref="PlaceTree.SelectionOf"/>) <c>CobolArgAdapt.Selected</c>, which then gives the formal parameter an area of its own that holds the empty value
    /// (D-FATAL-UNCHECKED). A character argument's is spaces, <paramref name="width"/> of them or the item's own number; a number, a boolean item, a pointer and a
    /// variable-length group are whole as the view reads them.</summary>
    public EmitExpr Selected(Place p, EmitType carrier, EmitExpr view, int? width = null)
    {
        if (Tree.Places.SelectionOf(p) is not { } position) return view;
        var b = B;
        int positions = EmitTypeText.Is(carrier, Primitive.String) ? EmptyPositions(p, width) : 0;
        return positions == 0 ? b.Call(new MethodInstance(RuntimeRefs.CobolArgAdapt.Selected_Int64_ManagedPointer_T, [carrier]), null, position, view)
            : b.Call(RuntimeRefs.CobolArgAdapt.Selected_Int64_ManagedPointer_String_Int32, null, position, view, b.Constant(Int, positions));
    }

    /// <summary>The characters <paramref name="image"/> of a BY CONTENT argument as the record the activating element allocates for it (§2023:14.2.3 GR9): at the item's own
    /// number of positions, which an occurrence out of range does not have, so its record is spaces.</summary>
    public EmitExpr WholeContent(Place p, EmitExpr image)
    {
        if (!PlaceTree.CanSelectNone(p)) return image;
        int positions = EmptyPositions(p, p.Item.IsGroup && !p.Item.IsAsIfElementary ? BoundaryFacts.BoundaryImageWidth(p.Item) : null);
        return positions == 0 ? image
            : B.Call(RuntimeRefs.CobolString.Store, null, image, B.Constant(Int, positions), B.Constant(Bool, false), B.Constant(new PrimitiveType(Primitive.Char), ' '));
    }

    /// <summary>How many spaces stand for the empty value of <paramref name="p"/> as an argument, <paramref name="width"/> when it is stated; zero where the value read is
    /// whole already (a number, a boolean item) or the item states no number of positions.</summary>
    private static int EmptyPositions(Place p, int? width) =>
        width ?? (p is RefModPlace || p.Item.IsDynamicLength || p.Item.IsAnyLength ? 0
            : p.Item.OperandPic is { Category: PicCategory.Numeric or PicCategory.Boolean } ? 0
            : p.Item.IsAsIfElementary ? p.Item.AsIfPic!.Length
            : p.Item.Pic is { } pic ? p.Item.ByteWidth / Math.Max(1, pic.BytesPerPosition) : 0);
}
