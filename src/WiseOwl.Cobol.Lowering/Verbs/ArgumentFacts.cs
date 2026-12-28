// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Values.Text;
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// What an argument or a receiver states beside its value (ISO §2023:14.2.3 GR8, §2023:14.8.2, §2023:8.8.4.8.4 GR1c): the storage area it occupies, its numeric profile and its image's
/// atoms, its description at run time, and whether the formal it forwards was omitted.
/// </summary>
internal sealed class ArgumentFacts(EmitContext ctx)
{
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Long = new(Primitive.Int64);

    private TreeEmission Tree => ctx.RequiredTree("an activation");

    private EmitBuilder B => Tree.Builder;

    /// <summary>The area of a BY REFERENCE argument for any kind of activation: a whole formal of the current source element passes on the area it occupies
    /// (<see cref="ElementEmissionScope.WholeFormalArea"/>, §2023:14.2.3 GR8), a carrier-resident program formal its kept argument area, a carrier-resident BY REFERENCE method
    /// formal its area parameter (<see cref="PlaceTree.MethodParameter"/>), an area formal its own data-address pointer when that is a <c>CellPointer</c> (<c>as</c>: a pointer
    /// to no cell is no area), and any other operand its own cell area (<see cref="AreaNode"/>); null when it has none.</summary>
    public EmitExpr? ArgumentAreaNode(Place p)
    {
        var stated = StatedArea(p);
        // a formal of varying length that came without an area, and an ANY LENGTH RETURNING item, occupy the area of their own record (§2023:14.2.3 GR9)
        if (Tree.Places.VaryingArea(p, stated) is not { } own) return stated;
        // one whose own argument was omitted has no record, and it is referenced here only "as an argument", which raises nothing (§2023:14.9.4.4 GR12)
        return ctx.Element.WholeFormalProbe(p) is { } probe ? B.Conditional(Omitted(probe), B.Constant(RuntimeRefs.Types.CellPointer, null), own) : own;
    }

    /// <summary><see cref="ArgumentAreaNode"/> of an argument. A whole formal of varying length whose own argument was omitted has no area: the area of its record is reached through the
    /// formal, and a reference "as an argument" raises nothing (ISO §2023:14.9.4.4 GR12, §2023:14.9.23.4 GR10), so whether it was omitted is asked first.</summary>
    public EmitExpr? PassedArea(Place p)
    {
        var stated = StatedArea(p);
        if (Tree.Places.VaryingArea(p, stated) is not { } varying) return stated;
        return ctx.Element.WholeFormalProbe(p) is { } probe ? B.Conditional(Omitted(probe), B.Constant(RuntimeRefs.Types.CellPointer, null), varying) : varying;
    }

    private EmitExpr? StatedArea(Place p) => ctx.Element.WholeFormalArea(p) switch
    {
        null => AreaNode(p),
        FormalArea.None => null,
        FormalArea.AreaParameter area => Tree.Places.MethodParameter(area.Formal.AreaParam),
        FormalArea.KeptArea kept => B.Load(Tree.Places.ArgumentAreaPlace(kept.Field)),
        FormalArea.AreaPointer pointer => B.Convert(B.Load(Tree.Places.PointerFieldPlace(pointer.Field)), RuntimeRefs.Types.CellPointer, ConversionKind.TryReference),
        var other => throw new InvalidOperationException($"a whole formal's area of kind {other.GetType().Name}"),
    };

    /// <summary>The storage area of a by reference argument: the <c>CellPointer</c> of the cell area it occupies, or null when its storage is not a cell. ISO §2023:14.2.3
    /// GR8: "If the argument is passed by reference, the activated runtime element operates as if the formal parameter occupies the same storage area as the argument."
    /// An argument whose class lives in a <c>StorageCell</c> (a group a CALL claims, <c>PtrBindBasedAndAddressablesPass</c>; an EXTERNAL, BASED or ADDRESS-OF-taken record;
    /// an area formal passed on) states the cell and the offset it begins at, the pair <c>ADDRESS OF</c> takes (<see cref="PtrEmitter.AddressOf"/>), and an area formal is
    /// laid over exactly those positions. A reference-modified operand is "a subset of the data item referenced by identifier-1" (§2023:8.4.3.3.4 GR5) beginning at its
    /// leftmost position: the inner view's offset displaced by the one-based start less one. A CALL states it as the <c>CobolArg</c>'s <c>Area</c> and an INVOKE passes it as
    /// the method formal's area parameter; a whole formal of the current source element answers through <see cref="ArgumentAreaNode"/>.
    /// <para>A slice whose length is a run-time value states its evaluated extent (docs/conformance D-RM1 a)). §2023:14.8.2.2 SR1 was proved on its maximum extent, so
    /// the evaluated slice can be shorter than a group formal, and a formal laid over identifier-1 would then read and write the positions past the slice. The area still
    /// states the slice (GR8: a second argument over the same positions sees the formal's stores), and its <c>Extent</c> (<see cref="PlaceTree.SlicePositions"/>) lets the
    /// boundary (<c>CobolArgAdapt.Area</c>) make the formal a view of a shorter slice, whose positions past the slice read as spaces and take no store.</para>
    /// <para>A whole based item states its own width as the extent: the storage at its address may be shorter (§2023:13.18.5.4 GR4 asks only for a valid address), and a formal
    /// laid over it then ends the run unit where it leaves the storage, as the item itself does, in place of a detached copy.</para>
    /// <para>A bit item has an area too: its window is stated in BIT positions of the cell (<c>BitWindow.Offset</c>), and §2023:14.9.4.3 SR6 ("identifier-2 shall be
    /// described such that it is aligned on a byte boundary") makes a BY REFERENCE bit item's first bit a whole number of characters into the cell, so its area begins at that
    /// bit offset over the bits a character holds, the unit the activated element's bit-group area formal windows its bits in. Only an identity-coded view's start is a
    /// character offset a reference-modified slice can be displaced by.</para>
    /// <para>A VARIABLE-LENGTH GROUP's area also begins at a component: its dynamic-length items and dynamic-capacity tables are slots of the cell numbered from the group's
    /// first component ordinal (<c>VarGroupWindow.DynBase</c>), so the area states that ordinal and the group's §2023:8.5.1.12 atoms, and a formal of the same storage numbers
    /// its own components from there. A group whose atoms cannot be stated (one the binder already refused) states no area: no description could be shown to share its storage,
    /// so the formal holds a copy. A variable-length group cannot be reference-modified (§2023:8.4.3.3.3 SR1), so no area states both a component base and an extent.</para></summary>
    public EmitExpr? AreaNode(Place p)
    {
        var b = B;
        var places = Tree.Places;
        EmitExpr? start = null, extent = null;
        EmitExpr LongOf(long value) => b.Constant(Long, value);
        if (p is RefModPlace rm)
        {
            if (rm.Inner.Item is { IsDynamicLength: true }) return ArgumentAreaNode(rm.Inner) is { } content ? places.DynamicSliceArea(rm, content) : null;
            if (PlaceFacts.Window(rm.Inner) is null) return ArgumentAreaNode(rm.Inner) is { } formalArea ? places.FormalSliceArea(rm, formalArea) : null;
            if (rm.StaticLength(rm.StaticInnerPositions) is null) extent = places.SlicePositions(rm);
            start = b.Binary(BinaryOp.Subtract, places.LongPositionOf(rm.Start), LongOf(1));
            p = rm.Inner;
        }
        if (PlaceFacts.Window(BoundaryFacts.FullAllocation(p)) is not { Cell: { } cell } view || start is not null && view.Coding is not (null or NationalWindow or BitWindow)) return null;
        // a slice starts and ends at positions of its item, which are bytes, UTF-16 pairs of them, or bits of them (§2023:14.9.4.3 SR6: at a byte boundary)
        int bytes = view.Coding is NationalWindow ? NationalImage.BytesPerNational : 1;
        if (start is not null && bytes > 1) start = b.Binary(BinaryOp.Multiply, start, LongOf(bytes));
        var at = places.LongPositionOf(view.Bit is { } bits ? bits.Offset : view.Offset);
        if (start is not null) at = b.Binary(BinaryOp.Add, at, start);
        var offset = view.Bit is null ? at : b.Binary(BinaryOp.Divide, at, LongOf(BitLayout.BitsPerCharacter));
        if (extent is not null && bytes > 1) extent = b.Binary(BinaryOp.Multiply, extent, b.Constant(Int, bytes));
        if (extent is not null && view.Bit is not null)
            extent = b.Binary(BinaryOp.Divide, b.Binary(BinaryOp.Add, extent, b.Constant(Int, BitLayout.BitsPerCharacter - 1)), b.Constant(Int, BitLayout.BitsPerCharacter));
        var area = b.New(RuntimeRefs.CellPointer.New_StorageCell_Int64, places.PathValue(cell, AccessDir.Sending), offset);
        if (view.Coding is VarGroupWindow g)
        {
            if (view.DescribedItem is not { } group || VariableLengthCompatibility.GroupAtoms(group) is not { } atoms) return null;
            return b.ObjectInit(area,
                b.PropertyInit(RuntimeRefs.CellPointer.DynBase, places.Int32Of(g.DynBase)),
                b.PropertyInit(RuntimeRefs.CellPointer.Shape, ctx.Atoms.RefNode(b, atoms)));
        }
        // a dynamic-length elementary item has no character position either: its content is the component its window names
        if (view.Coding is DynSlotWindow d)
        {
            return b.ObjectInit(area, b.PropertyInit(RuntimeRefs.CellPointer.DynBase, places.Int32Of(d.Ordinal)), b.PropertyInit(RuntimeRefs.CellPointer.Component, b.Constant(new PrimitiveType(Primitive.Boolean), true)));
        }
        bool whole = start is null && extent is null;
        // the description of a based item may be wider than the storage at its address, so the cell's end does not say what the argument occupies: its own width does
        if (extent is null && start is null && view.ViewItem.Root.IsBased) extent = b.Constant(Int, view.Width);
        // a group with a table states its atoms: a formal's table may be of another kind than the one it lies over (§2023:8.5.1.12.3)
        var shape = whole ? BoundaryAtomsNode(p) : null;
        var ends = extent is null ? null : b.PropertyInit(RuntimeRefs.CellPointer.Extent, b.New(RuntimeRefs.Nullable_1.New.On(Int), extent));
        return (ends, shape) switch
        {
            (null, null) => area,
            (null, { } atoms) => b.ObjectInit(area, b.PropertyInit(RuntimeRefs.CellPointer.Shape, atoms)),
            ({ } end, null) => b.ObjectInit(area, end),
            ({ } end, { } atoms) => b.ObjectInit(area, end, b.PropertyInit(RuntimeRefs.CellPointer.Shape, atoms)),
        };
    }

    /// <summary>The description a place's storage carries across the activation boundary, as the <c>CobolArg</c>'s profile and atoms: an elementary NUMERIC item's whole
    /// <c>NumProfile</c> (<see cref="BoundaryFacts.BoundaryProfileNode"/>) and a GROUP's §2023:8.5.1.12 atoms when it has a table or a variable-length member (<see cref="BoundaryAtomsNode"/>).
    /// One renderer for the argument and the RETURNING item.</summary>
    public (EmitExpr? Profile, EmitExpr? Atoms) PlaceDescription(Place p) =>
        (BoundaryFacts.BoundaryProfileNode(p.DescribedItem, ctx.SignEncoding), BoundaryAtomsNode(p));

    /// <summary>The §2023:8.5.1.12 atoms of a group place that has a table or a variable-length member (<c>CobolArg.Atoms</c>), or null when it has neither (its one
    /// §2023:8.5.1.12 fact is then its length, which the runtime reads off the carrier). A redefinition or cell view of a group is that group's storage and states its atoms
    /// like any other; a reference-modified view denotes no item, and a bit or national group crosses as its elementary value, which has no image layout.</summary>
    public EmitExpr? BoundaryAtomsNode(Place p) =>
        p.DescribedItem is { IsAsIfElementary: false } item && VariableLengthCompatibility.GroupAtoms(item) is { } atoms && VariableLengthCompatibility.HasTableOrVariable(atoms)
            ? ctx.Atoms.RefNode(B, atoms)
            : null;

    /// <summary>The description of an argument or a RETURNING item compared at run time (a CALL located by name, a universal INVOKE): <paramref name="description"/> as the
    /// binder built it, and for one whose length is a run-time value at the length it has now (<see cref="RunTimeLength"/>), which §2023:14.8.2.2 rule 1 and §2023:14.8.3.2 compare
    /// with the activated element's item. The binder's own measure of such an item is the most it can have (<see cref="ActivationDescription.PositionsAreMaximum"/>).</summary>
    /// <param name="operand">The item, or null for an argument that is a value.</param>
    /// <param name="description">The item's description as the binder built it.</param>
    public EmitExpr DescribedItem(Place? operand, ActivationDescription description)
    {
        var built = ctx.Resolution.Description(B, description);
        return operand is not null && RunTimeLength(operand) is { } length
            ? B.CloneWith(built, B.PropertyInit(RuntimeRefs.ActivationDescription.Positions, length),
                B.PropertyInit(RuntimeRefs.ActivationDescription.PositionsAreMaximum, B.Constant(new PrimitiveType(Primitive.Boolean), false)))
            : built;
    }

    /// <summary>The number of positions of an operand whose length is a run-time value, as it is now: the evaluated length of a reference-modified one (§2023:8.4.3.3.4 GR5c), the
    /// current length of a DYNAMIC LENGTH item (§2023:8.5.1.10.1) and the length of the argument an ANY LENGTH item stands for (§2023:13.18.2.4 GR1). Null for an operand whose
    /// description states its length. A formal whose own argument was omitted has none to state, and the comparison does not reach it.</summary>
    public EmitExpr? RunTimeLength(Place operand)
    {
        if (operand is RefModPlace slice) return Tree.Places.SlicePositions(slice);
        if (operand.DescribedItem is not { } item || RefModPlace.MaximumPositions(item) is null) return null;
        var length = Tree.Places.VaryingPositions(operand);
        return ctx.Element.WholeFormalProbe(operand) is { } probe ? B.Conditional(Omitted(probe), B.Constant(new PrimitiveType(Primitive.Int32), 0), length) : length;
    }

    /// <summary><paramref name="built"/> cloned with its storage <paramref name="length"/>
    /// (unless unstated) and its <paramref name="description"/> (the <c>ActivationDescription</c> node, or null): a CALL's argument and the .NET host entry's.</summary>
    public static EmitExpr Described(EmitBuilder b, EmitExpr built, EmitExpr? length, EmitExpr? description)
    {
        var facts = ImmutableArray.CreateBuilder<PropertyInit>(2);
        if (length is not null) facts.Add(b.PropertyInit(RuntimeRefs.CobolArg.Length, length));
        if (description is not null) facts.Add(b.PropertyInit(RuntimeRefs.CobolArg.Description, description));
        return facts.Count == 0 ? built : b.CloneWith(built, facts.ToImmutable());
    }

    /// <summary>A length known at compile time as <see cref="Described(EmitBuilder, EmitExpr, EmitExpr?, EmitExpr?)"/> takes it: null when it is unstated.</summary>
    public static EmitExpr? StatedLength(EmitBuilder b, int length) => length == CobolArg.Unstated ? null : b.Constant(new PrimitiveType(Primitive.Int32), length);

    /// <summary>The one presence fact as a node (§2023:8.8.4.8.4 GR1): true when the formal's argument was omitted. A program's formal is tested for its null carrier; a method's
    /// reads its presence parameter, the one the method being built declared (<see cref="PlaceTree.MethodPresence"/>).</summary>
    public EmitExpr Omitted(OmittedProbe probe) => ActivatedFormalEmitter.Omitted(B, Tree, ctx.Element, probe);

    /// <summary>The carrier local of <paramref name="p"/> when it is a whole carrier-resident BY REFERENCE formal of the method being emitted (<c>OoFormal.Carrier</c>), else null:
    /// the formal's storage is its argument's (§2023:14.2.3 GR8), so a forward passes the carrier on rather than an accessor over it.</summary>
    public Local? ResidentMethodFormal(Place p) =>
        ctx.Element.WholeFormalArea(p) is FormalArea.AreaParameter { Formal: var formal } && Tree.Places.TryLocal(formal.Carrier, out var local) ? local : null;
}
