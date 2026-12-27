// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Values;
using static WiseOwl.Cobol.Lowering.Roslyn.PlaceFacts;

namespace WiseOwl.Cobol.Lowering.Roslyn;

/// <summary>
/// A variable-length group's images and carriers, as nodes: the contiguous image at the current extent (§2023:8.5.1.11.2), the
/// extent table that travels beside a record image (docs/conformance D-FRA (v)), the §2023:8.5.1.12 component carrier of a statement operand and of an activation boundary,
/// and the stores that distribute a carrier or a contiguous record back. Each reads the one composition decision (<see cref="PlaceFacts.ComposeVarGroup"/>) and builds its three
/// arms: a cell-backed class's window composes through its cell's helpers (<c>StorageCell.ContiguousAt</c>, <c>VarGroupAt</c>, <c>StoreVarGroupAt</c>, <c>ContiguousExtentsAt</c>,
/// <c>StoreContiguousAt</c>), a record struct through its generated methods (<see cref="RecordStructMembers"/>), and a group neither composes is the Tier-C island, a value or a
/// statement that fails loud naming the item and the operation (<see cref="ImagelessGroup.Reason(DataItem, string)"/>).
/// </summary>
internal sealed partial class PlaceTree
{
    private static readonly PrimitiveType Text = new(Primitive.String);

    /// <summary>A variable-length group operand's §2023:8.5.1.12 carrier at its current extent: a statement's operand (a MOVE's sender, a comparison), an OCCURS DEPENDING table
    /// it holds contributing its current count (§2023:13.18.38.4 GR8), and a LINKAGE dynamic-length member asked to agree with its clause (§2023:14.6.13.2 GR5, the struct's
    /// <c>__agree</c>). <paramref name="context"/> names the operation in the Tier-C island's message.</summary>
    public EmitExpr VarGroupImage(Place group, string context = "variable-length group image of") => VarGroupCarrier(group, context, VarGroupUse.Operand, agree: true, byReference: false);

    /// <summary>A variable-length group argument passed by content or by value: a sending operand, whose OCCURS DEPENDING table is at its current count (§2023:14.8.2.2 "the length
    /// of the argument is determined by the rules of the OCCURS clause for a sending data item"), stated on the carrier where the image does not tell it.</summary>
    public EmitExpr VarGroupContentImage(Place group, string context) =>
        VarGroupCarrier(group, context, VarGroupUse.Operand, agree: false, byReference: false) is var carrier && VariableLengthCompatibility.GroupAtoms(group.Item) is { } shape
            ? Counted(group, shape, carrier) : carrier;

    /// <summary>A variable-length group's carrier at an activation boundary (a BY REFERENCE argument, a LINKAGE formal's copy-out, a RETURNING item): an OCCURS DEPENDING table it
    /// holds crosses at its maximum ("the maximum length is used", §2023:14.8.2.2), as a fixed-length group crosses through its image. <paramref name="byReference"/> asks for the
    /// carrier a BY REFERENCE crossing reads and stores back over, the argument's storage a formal occupies (§2023:14.2.3 GR8), which states the element each of its dynamic-capacity
    /// tables creates; every other crossing takes a value.</summary>
    public EmitExpr VarGroupBoundaryImage(Place group, string context = "activation-boundary image of", bool byReference = false) =>
        VarGroupCarrier(group, context, VarGroupUse.Boundary, agree: false, byReference);

    private EmitExpr VarGroupCarrier(Place group, string context, VarGroupUse use, bool agree, bool byReference) =>
        ComposeVarGroup(group, use) switch
        {
            // the cell's window holds the OCCURS DEPENDING table at its maximum as the trailing storage of its run (SR22); the count cuts the carrier's run to the extent
            VarGroupComposition.Cell { View: var v, Window: var g, Count: var count } => _b.Call(RuntimeRefs.StorageCell.VarGroupAt, Value(Walk(g.Cell, AccessDir.Sending)),
                Int32Of(v.Offset), _b.Constant(Int, v.Width), Int32Of(g.DynBase), CellLayoutNodes.Span(_b, g.DynFixedAt), CellLayoutNodes.Span(_b, g.DynTable), CellLayoutNodes.OdoTail(_b, g.Odo), CellCount(count), CellLayoutNodes.Shapes(_b, g.DynElem),
                _b.Constant(Bool, byReference)),
            VarGroupComposition.Loud { Item: var item } => Loud(RuntimeRefs.Types.CobolVarGroup, ImagelessGroup.Reason(item, context)),
            // a statement's read asks a LINKAGE dynamic-length member to agree with its clause (agree); the boundary's own copy-out references nothing
            VarGroupComposition.Struct { Inner: var inner, Odo: var odo } => Selected(inner, StructCall(inner, AccessDir.Sending, t => RecordStructMembers.AsVarImage(t, odo is not OdoCount.NoTable),
                [.. StructCount(odo), _b.Constant(Bool, agree), _b.Constant(Bool, byReference)])),
        };

    /// <summary>A variable-length group's contiguous image at its current extent (§2023:8.5.1.11.2: "a variable-length data item behaves in all respects as though it were in
    /// fact contiguous with its neighbors whenever a procedural operation is applied to a group containing it"), the generated <c>CurrentImage</c> or the cell's composition of it.
    /// A record sent to a file and read back asks the carrier's capability (<see cref="ImageCapability.extension(DataItem).CurrentExtentImageCapable"/>); a one-way <paramref name="transfer"/> (DISPLAY,
    /// FUNCTION LENGTH, a MOVE's sender) asks <see cref="ImageCapability.extension(DataItem).CurrentExtentTransferImageCapable"/>, which also admits a class pointer or object leaf. <paramref name="context"/>
    /// names the operation in the Tier-C island's message.</summary>
    public EmitExpr CurrentImage(Place group, bool transfer, string context) =>
        ComposeVarGroup(group, transfer ? VarGroupUse.TransferImage : VarGroupUse.Image) switch
        {
            VarGroupComposition.Cell { View: var v, Window: var g, Count: var count } => CellContiguous(v, g, CellCount(count), transfer),
            VarGroupComposition.Loud { Item: var item } => Loud(Text, ImagelessGroup.Reason(item, context)),
            VarGroupComposition.Struct { Inner: var inner, Odo: var odo } =>
                Selected(inner, StructCall(inner, AccessDir.Sending, t => RecordStructMembers.CurrentImage(t, odo is not OdoCount.NoTable), [.. StructCount(odo)])),
        };

    /// <summary>The contiguous image of a cell-backed variable-length group view, <c>StorageCell.ContiguousAt</c>, behind the same capability a declared group's composer is gated on:
    /// a table whose element holds a component of its own has a run-time multiplicity of components the element cell's fixed run does not carry, so it is the named Tier-C island,
    /// never a shortened image.</summary>
    private EmitExpr CellContiguous(RedefViewPlace v, VarGroupWindow g, EmitExpr count, bool transfer) =>
        (transfer ? v.Item.CurrentExtentTransferImageCapable : v.Item.CurrentExtentImageCapable)
            ? _b.Call(RuntimeRefs.StorageCell.ContiguousAt, Value(Walk(g.Cell, AccessDir.Sending)), Int32Of(v.Offset), _b.Constant(Int, v.Width), Int32Of(g.DynBase),
                CellLayoutNodes.Span(_b, g.DynFixedAt), CellLayoutNodes.Span(_b, g.DynTable), CellLayoutNodes.OdoTail(_b, g.Odo), count, CellLayoutNodes.Shapes(_b, g.DynElem))
            : Loud(Text, ImagelessGroup.Reason(v.Item, "variable-length group image of"));

    /// <summary>The extent table that travels beside <see cref="CurrentImage"/> (docs/conformance D-FRA (v)): where each variable-length component of the group ends in that
    /// image, the generated <c>CurrentExtents</c> or the cell's <c>ContiguousExtentsAt</c>, arm for arm the image's twin over the same use, so a record is never sent with a table
    /// computed from another shape than its image; a group whose image is the Tier-C island sends none (null: the statement is already loud).</summary>
    public EmitExpr CurrentExtents(Place group, bool transfer) =>
        ComposeVarGroup(group, transfer ? VarGroupUse.TransferImage : VarGroupUse.Image) switch
        {
            VarGroupComposition.Cell { View: var v, Window: var g, Count: var count } => _b.Call(RuntimeRefs.StorageCell.ContiguousExtentsAt, Value(Walk(g.Cell, AccessDir.Sending)),
                _b.Constant(Int, v.Width), Int32Of(g.DynBase), CellLayoutNodes.Span(_b, g.DynFixedAt), CellLayoutNodes.Span(_b, g.DynMax), CellLayoutNodes.Span(_b, g.DynStructure), CellLayoutNodes.Span(_b, g.DynTable), CellLayoutNodes.OdoTail(_b, g.Odo), CellCount(count), CellLayoutNodes.Shapes(_b, g.DynElem)),
            VarGroupComposition.Loud => _b.Constant(RuntimeRefs.Types.RecordExtents, null),
            VarGroupComposition.Struct { Inner: var inner, Odo: var odo } =>
                StructCall(inner, AccessDir.Sending, t => RecordStructMembers.CurrentExtents(t, odo is not OdoCount.NoTable), [.. StructCount(odo)]),
        };

    /// <summary>The layout object of a variable-length record (<c>CobolContiguousLayout</c>): the record struct's <c>__Contiguous</c> (DataDivision/GroupVarMembers), or the
    /// one its cell's window states. The one layout that decomposes the record also locates a key a variable-length member precedes and gives the fixed form its places, so they
    /// cannot disagree. The indexed key registrations, the SORT/MERGE key and the SORT/MERGE transfers read it.</summary>
    public EmitExpr ContiguousLayout(Place record)
    {
        var (inner, _) = PeelOdo(record, maximum: false);
        if (inner.Undecorated is RedefViewPlace { Coding: VarGroupWindow g } v)
            return _b.Call(RuntimeRefs.StorageCell.LayoutOf, null, _b.Constant(Int, v.Width), CellLayoutNodes.Span(_b, g.DynFixedAt), CellLayoutNodes.Span(_b, g.DynMax),
                CellLayoutNodes.Span(_b, g.DynStructure), CellLayoutNodes.Span(_b, g.DynTable), CellLayoutNodes.OdoTail(_b, g.Odo));
        var value = Read(record);
        if (value.Type is not ModuleType structType)
            throw new InvalidOperationException($"the record '{record.Item.CobolName}' a layout is read from is a {EmitTypeText.Format(value.Type)}, not a variable-length record struct");
        return _b.Call(RecordStructMembers.ContiguousLayout(structType), value);
    }

    /// <summary>The store of a §2023:8.5.1.12 carrier into a variable-length group, distributing its fixed run and its variable-length components into the group's own members:
    /// the activation boundary's copy-in and copy-out, a record read back, and a statement's receiving operand (§2023:14.9.25.4 GR9). <paramref name="receivingOperand"/> marks
    /// the last: an OCCURS DEPENDING table whose data-name-1 lies outside the group is then used only to its current count (§2023:13.18.38.4 GR8a), every other store takes the
    /// whole table. <paramref name="formalStorage"/> marks a LINKAGE formal's copy-in, which keeps each dynamic-length member's whole content (§2023:14.2.3 GR8: the formal occupies
    /// the argument's storage; a read through its description then agrees with its own LIMIT, §2023:14.6.13.2 GR5); every other store truncates (§2023:8.5.1.10.4).</summary>
    public EmitStmt WriteVarGroupImage(Place group, EmitExpr carrier, string context, bool formalStorage = false, bool receivingOperand = false) =>
        AfterValue(group, carrier, held =>
        {
            var store = WriteVarGroupImageAt(group, held, context, formalStorage,
                receivingOperand && group is OdoGroupPlace o && UsesCurrentExtent(o, AccessDir.Receiving) ? CurrentCount(o) : null);
            return receivingOperand && group is OdoGroupPlace received ? Tested(received, store) : store;
        });

    private EmitStmt WriteVarGroupImageAt(Place group, EmitExpr carrier, string context, bool formalStorage, EmitExpr? count) => group switch
    {
        OdoGroupPlace o => WriteVarGroupImageAt(o.Inner, carrier, context, formalStorage, count),
        // a formal's copy-in keeps each dynamic-length member's whole content here too (a variable-length group formal's fresh area is a cell)
        RedefViewPlace { Coding: VarGroupWindow g } v => _b.Do(_b.Call(RuntimeRefs.StorageCell.StoreVarGroupAt, Value(Walk(g.Cell, AccessDir.Receiving)), Int32Of(v.Offset),
            _b.Constant(Int, v.Width), Int32Of(g.DynBase), CellLayoutNodes.Span(_b, g.DynFixedAt), CellLayoutNodes.Span(_b, g.DynMax), CellLayoutNodes.Span(_b, g.DynStructure), CellLayoutNodes.Span(_b, g.DynTable), CellLayoutNodes.OdoTail(_b, g.Odo),
            count ?? _b.Constant(Int, g.Odo.Max), carrier, CellLayoutNodes.Shapes(_b, g.DynElem), _b.Constant(Bool, formalStorage))),
        _ when !group.Item.CurrentExtentImageCapable => LoudStatement(ImagelessGroup.Reason(group.Item, context)),
        _ => _b.Do(GroupTargetCall(group, t => RecordStructMembers.FromVarImage(t, RecordTree.HasOdoBeneath(group.Item)),
            RecordTree.HasOdoBeneath(group.Item) ? [carrier, _b.Constant(Bool, formalStorage), count ?? _b.Constant(Int, int.MaxValue)] : [carrier, _b.Constant(Bool, formalStorage)])),
    };


    /// <summary>A record read into a variable-length record, decomposed (determination D-FRA): the generated <c>FromContiguousImage</c> or the cell's <c>StoreContiguousAt</c>, by the
    /// record's own <paramref name="extents"/> when they describe it (D-FRA (v)) and by the take step otherwise. <paramref name="fixedForm"/> marks a record of a file of fixed-length
    /// records (D-FRA (vi)): each member takes its maximum width and drops the space padding.
    /// <para>An OCCURS DEPENDING table of VARIABLE-LENGTH elements (D-FRA (viii)): the record's length cannot say how many occurrences it holds. The record states it when its
    /// extent table travelled with it and for the fixed form (the store answers true); otherwise data-name-1 is the count source: the record is decomposed at data-name-1's value
    /// (clamped to the table's bounds, its value at the start of the statement when it lies outside the record, §2023:13.18.38.4 GR8a), and when data-name-1 does not read back the
    /// count it was decomposed at (a variable-length member before it was cut short), the smallest count that does read back is taken (the take step's rule of giving the excess to
    /// the earlier member, D-FRA (ii)), else the first count again. "Reads back" compares data-name-1's own value, never the clamped count.</para></summary>
    public EmitStmt WriteVarGroupContiguous(Place group, EmitExpr record, EmitExpr extents, string context, bool fixedForm = false)
    {
        var composition = ComposeVarGroup(group, VarGroupUse.Store);
        if (composition is VarGroupComposition.Loud { Item: var loud }) return LoudStatement(ImagelessGroup.Reason(loud, context));
        if (group is not OdoGroupPlace odo || !RecordTree.HasOdoTableOfVariableLengthElements(odo.Inner.Item))
            return _b.Do(ContiguousStore(composition, record, extents, fixedForm, count: null));
        // the first decomposition answers whether the record stated its own count; when it did not, data-name-1 is decomposed for, then searched
        var at = _b.NewLocal("__odoAt", Int);
        var first = _b.NewLocal("__odoFirst", Int);
        var found = _b.NewLabel(_names.Next(NameStems.OdoFound));   // one label per search: a body may land several records
        var noExtents = _b.Constant(RuntimeRefs.Types.RecordExtents, null);
        EmitExpr At() => _b.Load(_b.LocalAt(at));
        EmitStmt StoreAt(Local count) => _b.Do(ContiguousStore(composition, record, noExtents, fixedForm, _b.Load(_b.LocalAt(count))));
        EmitExpr ReadsBack(BinaryOp op) => _b.Binary(op, ToLong(CountRead(odo.Depending)), _b.Convert(At(), Long, ConversionKind.NumericWiden));
        return _b.If(_b.Unary(UnaryOp.Not, ContiguousStore(composition, record, extents, fixedForm, count: null)), _b.Block(
            _b.LocalDecl(at, CurrentCount(odo)),
            StoreAt(at),
            _b.If(ReadsBack(BinaryOp.NotEqual), _b.Block(
                _b.LocalDecl(first, At()),
                _b.Do(_b.Store(_b.LocalAt(at), _b.Constant(Int, odo.MinOccurs))),
                // a loop over the variable declared before it: the search ends at the first count data-name-1 reads back (a goto to the label after the loop)
                _b.While(_b.Binary(BinaryOp.LessOrEqual, At(), _b.Constant(Int, odo.MaxOccurs)),
                    _b.Block(StoreAt(at), _b.If(ReadsBack(BinaryOp.Equal), _b.Block(_b.Goto(found))), _b.Do(_b.PostIncrement(at)))),
                _b.Label(found),
                _b.If(_b.Binary(BinaryOp.Greater, At(), _b.Constant(Int, odo.MaxOccurs)), _b.Block(StoreAt(first)))))));
    }

    /// <summary>The one store of a contiguous record into a composed variable-length group, which answers whether the record stated its own OCCURS DEPENDING count: the cell's
    /// <c>StoreContiguousAt</c> (a window holding the table takes it at the count the record holds) or the struct's <c>FromContiguousImage</c>, called on the receiving accessor of a
    /// dynamic-table element (§2023:8.5.1.9.3). <paramref name="count"/> is the count to decompose a table of variable-length elements at when the record did not state it.</summary>
    private EmitExpr ContiguousStore(VarGroupComposition composition, EmitExpr record, EmitExpr extents, bool fixedForm, EmitExpr? count) => composition switch
    {
        VarGroupComposition.Cell { View: var v, Window: var g } => _b.Call(RuntimeRefs.StorageCell.StoreContiguousAt, Value(Walk(g.Cell, AccessDir.Receiving)), Int32Of(v.Offset),
            _b.Constant(Int, v.Width), Int32Of(g.DynBase), CellLayoutNodes.Span(_b, g.DynFixedAt), CellLayoutNodes.Span(_b, g.DynMax), CellLayoutNodes.Span(_b, g.DynStructure), CellLayoutNodes.Span(_b, g.DynTable), CellLayoutNodes.OdoTail(_b, g.Odo), record, extents,
            _b.Constant(Bool, fixedForm), count ?? _b.Constant(Int, int.MaxValue)),
        VarGroupComposition.Struct { Inner: var inner } => GroupTargetCall(inner, RecordStructMembers.FromContiguousImage,
            [record, extents, _b.Constant(Bool, fixedForm), count ?? _b.Constant(Int, int.MaxValue)]),
        _ => throw new InvalidOperationException($"a contiguous record stored into a {composition.GetType().Name} composition (the Tier-C island is refused before the store)"),
    };

    /// <summary>The §2023:8.5.1.12 carrier of a group operand that meets a VARIABLE-LENGTH group, in its own shape, for every statement that takes a compatible pair component by
    /// component: the §2023:14.9.25.4 GR9 MOVE's sending operand and both operands of the §2023:8.8.4.2.17 comparison. A variable-length group is its own composer
    /// (<see cref="VarGroupImage"/>); a fixed-length group is its record image with no components. <c>Shape</c> is the operand's own §2023:8.5.1.12 atoms
    /// (<see cref="VariableLengthCompatibility.GroupAtoms"/>), over which the pair's correspondence is decided. Null when this implementation cannot compose the operand (the caller
    /// states its named Tier-C island): a variable-length group whose current extent does not compose, a fixed-length group with no character image, or a group with no atoms.</summary>
    public (EmitExpr Carrier, GroupAtom[] Shape)? VarGroupOperand(Place group, string variableContext, string fixedContext = "whole-group image of")
    {
        if (VariableLengthCompatibility.GroupAtoms(group.Item) is not { } shape) return null;
        if (VariableLengthCompatibility.IsVariableLength(group.Item))
            return group.Item.CurrentExtentImageCapable ? (Counted(group, shape, VarGroupImage(group, variableContext)), shape) : null;
        return group.ImageCapable
            ? (FixedGroupCarrier(group, shape, SendingGroupImage(group, transfer: false, fixedContext)), shape)
            : null;
    }

    /// <summary>The carrier of a fixed-length group in its own shape: its record image <paramref name="image"/> at the current extent, no component, and the occurrences in use
    /// where the image does not tell them (<see cref="OccurrencesInUse"/>).</summary>
    public EmitExpr FixedGroupCarrier(Place group, GroupAtom[] shape, EmitExpr image) =>
        Counted(group, shape, _b.New(RuntimeRefs.CobolVarGroup.New, image, _b.Call(new MethodInstance(RuntimeRefs.Array.Empty, [RuntimeRefs.Types.VarComponent]), null)));

    private EmitExpr Counted(Place group, GroupAtom[] shape, EmitExpr carrier) =>
        OccurrencesInUse(group, shape) is { } count ? _b.Call(RuntimeRefs.CobolVarGroup.WithOccurrences, carrier, count) : carrier;

    /// <summary>The value of the DEPENDING operand of a group whose table packs its occurrences into shared bytes, because the length of the group's image does not tell how many
    /// are in use (§2023:14.6.9.1, §2023:8.5.1.12.3); null for every other group. A statement's operand states it on its carrier, a CALL's BY CONTENT argument on
    /// <c>CobolArg.Occurrences</c>.</summary>
    public EmitExpr? OccurrencesInUse(Place group, GroupAtom[] shape) =>
        group is OdoGroupPlace odo && Array.Exists(shape, static a => a is { Packed: true, Kind: GroupAtomKind.OdoTable }) ? CurrentCount(odo) : null;

    /// <summary>A §2023:8.5.1.12 carrier of shape <paramref name="from"/> seen in shape <paramref name="to"/>: the carrier itself when it is one of the other shape as it stands, else
    /// <c>VarGroupConversion.Reshape</c> over the two shapes' atom tables.</summary>
    public EmitExpr VarGroupInShape(EmitExpr carrier, GroupAtom[] from, GroupAtom[] to, GroupAtomTable atoms) =>
        GroupCompatibility.CarriedAlike(from, to) ? carrier : _b.Call(RuntimeRefs.VarGroupConversion.Reshape, null, carrier, atoms.RefNode(_b, from), atoms.RefNode(_b, to));

    /// <summary>An occurs-depending group's current occurrence count (§2023:13.18.38.4 GR8): <c>CobolTable.OdoExtent</c> of data-name-1 clamped to the table's bounds (GR7), the count a
    /// variable-length group's generated methods and its cell's helpers take.</summary>
    private EmitExpr CurrentCount(OdoGroupPlace odo) => _b.Call(RuntimeRefs.CobolTable.OdoExtent, null, ToOccurrence(CountRead(odo.Depending)),
        _b.Constant(Int, odo.MinOccurs), _b.Constant(Int, odo.MaxOccurs), _b.Constant(Int, 0), _b.Constant(Int, 1));

    /// <summary>The count argument a record struct's composing method takes: none when the group holds no table, else the count.</summary>
    private ImmutableArray<EmitExpr> StructCount(OdoCount odo) => odo switch
    {
        OdoCount.NoTable => [],
        _ => [CountOf(odo)],
    };

    /// <summary>The count argument of a cell's group helpers: the composition's count, or zero for a group without the table (the helpers ignore it then).</summary>
    private EmitExpr CellCount(OdoCount? count) => count is null ? _b.Constant(Int, 0) : CountOf(count);

    private EmitExpr CountOf(OdoCount count) => count switch
    {
        OdoCount.Current c => CurrentCount(c.Odo),
        OdoCount.Maximum m => _b.Constant(Int, m.Occurs),
        OdoCount.NoTable => throw new InvalidOperationException("a group that holds no OCCURS DEPENDING table has no count to pass"),
    };

    /// <summary>A call of the record struct's member <paramref name="member"/> on the group place <paramref name="group"/> in direction <paramref name="dir"/> (a member or a
    /// dynamic-table element; any other place has no record struct).</summary>
    private Call StructCall(Place group, AccessDir dir, Func<ModuleType, MethodRef> member, ImmutableArray<EmitExpr> args) => group switch
    {
        MemberPlace m => StructCall(m.Path, dir, member, [.. args]),
        DynTablePlace d => StructCall(d.Path, dir, member, [.. args]),
        _ => throw new InvalidOperationException($"a record struct's member called on a {group.GetType().Name}, which holds no record struct"),
    };

    /// <summary>The one receiver of a group-level store (a generated <c>FromImage</c>, <c>FromVarImage</c>, <c>FromContiguousImage</c>, <c>FromBits</c>, <c>FromNat</c>): a group that is
    /// an element of a dynamic-capacity table is reached through the receiving accessor (§2023:8.5.1.9.3: a receiving reference past the current capacity creates the element), every
    /// other group through its place.</summary>
    private Call GroupTargetCall(Place group, Func<ModuleType, MethodRef> member, ImmutableArray<EmitExpr> args) =>
        StructCall(group, group is DynTablePlace ? AccessDir.Receiving : AccessDir.Sending, member, args);

    /// <summary>The value of type <paramref name="type"/> that fails loud when it is reached (<see cref="NumNodes.Loud"/>, <c>NotImplemented.Value&lt;T&gt;</c>):
    /// the Tier-C island.</summary>
    private EmitExpr Loud(EmitType type, string reason) => new NumNodes(_b).Loud(type, reason);

    /// <summary>The statement that fails loud when it is reached (<see cref="EmitText.LoudStmt(EmitBuilder, string)"/>): the Tier-C island of a store.</summary>
    private EmitStmt LoudStatement(string reason) => EmitText.LoudStmt(_b, reason);
}
