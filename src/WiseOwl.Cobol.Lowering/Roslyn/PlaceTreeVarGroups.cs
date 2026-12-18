// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;
using static WiseOwl.Cobol.Lowering.Roslyn.PlaceFacts;

namespace WiseOwl.Cobol.Lowering.Roslyn;

/// <summary>
/// ⛔ A VARIABLE-LENGTH GROUP'S IMAGES AND CARRIERS, AS NODES (kb/Work PB7251; DESIGN-emit-tree.md section 4): the contiguous image at the current extent (§2023:8.5.1.11.2), the
/// extent table that travels beside a record image (docs/CONFORMANCE.md D-FRA (v)), the §2023:8.5.1.12 component carrier of a statement operand and of an activation boundary,
/// and the stores that distribute a carrier or a contiguous record back. Each reads the one composition decision (<see cref="PlaceFacts.ComposeVarGroup"/>) and builds its three
/// arms: a cell-backed class's window composes through its cell's helpers (<c>StorageCell.ContiguousAt</c>, <c>VarGroupAt</c>, <c>StoreVarGroupAt</c>, <c>ContiguousExtentsAt</c>,
/// <c>StoreContiguousAt</c>), a record struct through its generated methods (<see cref="RecordStructMembers"/>), and a group neither composes is the Tier-C island, a value or a
/// statement that fails loud naming the item and the operation (<see cref="TierCIsland.Reason"/>).
/// </summary>
internal sealed partial class PlaceTree
{
    private static readonly PrimitiveType Text = new(Primitive.String);

    /// <summary>⛔ A VARIABLE-LENGTH GROUP OPERAND'S §2023:8.5.1.12 CARRIER AT ITS CURRENT EXTENT: a statement's operand (a MOVE's sender, a comparison), an OCCURS DEPENDING table
    /// it holds contributing its CURRENT count (§2023:13.18.38.4 GR8), and a LINKAGE dynamic-length member asked to agree with its clause (§2023:14.6.13.2 GR5, the struct's
    /// <c>__agree</c>). <paramref name="context"/> names the operation in the Tier-C island's message.</summary>
    public EmitExpr VarGroupImage(Place group, string context = "variable-length group image of") => VarGroupCarrier(group, context, maximum: false, byReference: false);

    /// <summary>⛔ A VARIABLE-LENGTH GROUP'S CARRIER AT AN ACTIVATION BOUNDARY (a CALL or INVOKE argument, a LINKAGE formal's copy-out, a RETURNING item): an OCCURS DEPENDING table it
    /// holds crosses at its MAXIMUM ("the maximum length is used", §2023:14.8.2.2), as a fixed-length group crosses through its image. <paramref name="byReference"/> asks for the
    /// carrier a BY REFERENCE crossing reads and stores back over, the argument's storage a formal occupies (§2023:14.2.3 GR8), which states the element each of its dynamic-capacity
    /// tables creates; every other crossing takes a value.</summary>
    public EmitExpr VarGroupBoundaryImage(Place group, string context = "activation-boundary image of", bool byReference = false) =>
        VarGroupCarrier(group, context, maximum: true, byReference);

    private EmitExpr VarGroupCarrier(Place group, string context, bool maximum, bool byReference) =>
        ComposeVarGroup(group, maximum ? VarGroupUse.Boundary : VarGroupUse.Operand) switch
        {
            // the cell's window holds the OCCURS DEPENDING table at its maximum as the trailing storage of its run (SR22); the count cuts the carrier's run to the extent
            VarGroupComposition.Cell { View: var v, Window: var g, Count: var count } => _b.Call(RuntimeRefs.StorageCell.VarGroupAt, Value(Walk(g.Cell, AccessDir.Sending)),
                Int32Of(v.Offset), _b.Constant(Int, v.Width), Int32Of(g.DynBase), Ints(g.DynFixedAt), Ints(g.DynTable), OdoTailOf(g.Odo), CellCount(count), Shapes(g.DynElem),
                _b.Constant(Bool, byReference)),
            VarGroupComposition.Loud { Item: var item } => Loud(RuntimeRefs.Types.CobolVarGroup, TierCIsland.Reason(item, context)),
            // a statement's read asks a LINKAGE dynamic-length member to agree with its clause; the boundary's own copy-out references nothing
            VarGroupComposition.Struct { Inner: var inner, Odo: var odo } => StructCall(inner, AccessDir.Sending, t => RecordStructMembers.AsVarImage(t, odo is not OdoCount.NoTable),
                [.. StructCount(odo), _b.Constant(Bool, !maximum), _b.Constant(Bool, byReference)]),
        };

    /// <summary>⛔ A VARIABLE-LENGTH GROUP'S CONTIGUOUS IMAGE AT ITS CURRENT EXTENT (§2023:8.5.1.11.2: "a variable-length data item behaves in all respects as though it were in
    /// fact contiguous with its neighbors whenever a procedural operation is applied to a group containing it"), the generated <c>CurrentImage</c> or the cell's composition of it.
    /// A record sent to a file and read back asks the carrier's capability (<see cref="DataItem.CurrentExtentImageCapable"/>); a one-way <paramref name="transfer"/> (DISPLAY,
    /// FUNCTION LENGTH, a MOVE's sender) asks <see cref="DataItem.CurrentExtentTransferImageCapable"/>, which also admits a class pointer or object leaf. <paramref name="context"/>
    /// names the operation in the Tier-C island's message.</summary>
    public EmitExpr CurrentImage(Place group, bool transfer, string context) =>
        ComposeVarGroup(group, transfer ? VarGroupUse.TransferImage : VarGroupUse.Image) switch
        {
            VarGroupComposition.Cell { View: var v, Window: var g, Count: var count } => CellContiguous(v, g, CellCount(count), transfer),
            VarGroupComposition.Loud { Item: var item } => Loud(Text, TierCIsland.Reason(item, context)),
            VarGroupComposition.Struct { Inner: var inner, Odo: var odo } =>
                StructCall(inner, AccessDir.Sending, t => RecordStructMembers.CurrentImage(t, odo is not OdoCount.NoTable), [.. StructCount(odo)]),
        };

    /// <summary>The contiguous image of a cell-backed variable-length group view, <c>StorageCell.ContiguousAt</c>, behind the same capability a declared group's composer is gated on:
    /// a table whose element holds a component of its own has a run-time multiplicity of components the element cell's fixed run does not carry, so it is the named Tier-C island,
    /// never a shortened image.</summary>
    private EmitExpr CellContiguous(RedefViewPlace v, VarGroupWindow g, EmitExpr count, bool transfer) =>
        (transfer ? v.Item.CurrentExtentTransferImageCapable : v.Item.CurrentExtentImageCapable)
            ? _b.Call(RuntimeRefs.StorageCell.ContiguousAt, Value(Walk(g.Cell, AccessDir.Sending)), Int32Of(v.Offset), _b.Constant(Int, v.Width), Int32Of(g.DynBase),
                Ints(g.DynFixedAt), Ints(g.DynTable), OdoTailOf(g.Odo), count, Shapes(g.DynElem))
            : Loud(Text, TierCIsland.Reason(v.Item, "variable-length group image of"));

    /// <summary>⛔ THE EXTENT TABLE THAT TRAVELS BESIDE <see cref="CurrentImage"/> (docs/CONFORMANCE.md D-FRA (v)): where each variable-length component of the group ends in that
    /// image, the generated <c>CurrentExtents</c> or the cell's <c>ContiguousExtentsAt</c>, arm for arm the image's twin over the same use, so a record is never sent with a table
    /// computed from another shape than its image; a group whose image is the Tier-C island sends none (null: the statement is already loud).</summary>
    public EmitExpr CurrentExtents(Place group, bool transfer) =>
        ComposeVarGroup(group, transfer ? VarGroupUse.TransferImage : VarGroupUse.Image) switch
        {
            VarGroupComposition.Cell { View: var v, Window: var g, Count: var count } => _b.Call(RuntimeRefs.StorageCell.ContiguousExtentsAt, Value(Walk(g.Cell, AccessDir.Sending)),
                _b.Constant(Int, v.Width), Int32Of(g.DynBase), Ints(g.DynFixedAt), Ints(g.DynMax), Ints(g.DynStructure), Ints(g.DynTable), OdoTailOf(g.Odo), CellCount(count)),
            VarGroupComposition.Loud => _b.Constant(RuntimeRefs.Types.RecordExtents, null),
            VarGroupComposition.Struct { Inner: var inner, Odo: var odo } =>
                StructCall(inner, AccessDir.Sending, t => RecordStructMembers.CurrentExtents(t, odo is not OdoCount.NoTable), [.. StructCount(odo)]),
        };

    /// <summary>⛔ THE STORE OF A §2023:8.5.1.12 CARRIER INTO A VARIABLE-LENGTH GROUP, distributing its fixed run and its variable-length components into the group's own members:
    /// the activation boundary's copy-in and copy-out, a record read back, and a statement's receiving operand (§2023:14.9.25.4 GR9). <paramref name="receivingOperand"/> marks
    /// the last: an OCCURS DEPENDING table whose data-name-1 lies outside the group is then used only to its current count (§2023:13.18.38.4 GR8a), every other store takes the
    /// whole table. <paramref name="formalStorage"/> marks a LINKAGE formal's copy-in, which keeps each dynamic-length member's whole content (§2023:14.2.3 GR8: the formal occupies
    /// the argument's storage; a read through its description then agrees with its own LIMIT, §2023:14.6.13.2 GR5); every other store truncates (§2023:8.5.1.10.4).</summary>
    public EmitStmt WriteVarGroupImage(Place group, EmitExpr carrier, string context, bool formalStorage = false, bool receivingOperand = false) =>
        WriteVarGroupImageAt(group, carrier, context, formalStorage,
            receivingOperand && group is OdoGroupPlace o && UsesCurrentExtent(o, AccessDir.Receiving) ? CurrentCount(o) : null);

    private EmitStmt WriteVarGroupImageAt(Place group, EmitExpr carrier, string context, bool formalStorage, EmitExpr? count) => group switch
    {
        OdoGroupPlace o => WriteVarGroupImageAt(o.Inner, carrier, context, formalStorage, count),
        // a formal's copy-in keeps each dynamic-length member's whole content here too (a variable-length group formal's fresh area is a cell)
        RedefViewPlace { Coding: VarGroupWindow g } v => _b.Do(_b.Call(RuntimeRefs.StorageCell.StoreVarGroupAt, Value(Walk(g.Cell, AccessDir.Receiving)), Int32Of(v.Offset),
            _b.Constant(Int, v.Width), Int32Of(g.DynBase), Ints(g.DynFixedAt), Ints(g.DynMax), Ints(g.DynStructure), Ints(g.DynTable), OdoTailOf(g.Odo),
            count ?? _b.Constant(Int, g.Odo.Max), carrier, Shapes(g.DynElem), _b.Constant(Bool, formalStorage))),
        _ when !group.Item.CurrentExtentImageCapable => LoudStatement(TierCIsland.Reason(group.Item, context)),
        _ => _b.Do(GroupTargetCall(group, t => RecordStructMembers.FromVarImage(t, DataItem.HasOdoBeneath(group.Item)),
            DataItem.HasOdoBeneath(group.Item) ? [carrier, _b.Constant(Bool, formalStorage), count ?? _b.Constant(Int, int.MaxValue)] : [carrier, _b.Constant(Bool, formalStorage)])),
    };

    private int _odoSearches;   // the count of data-name-1 searches built, which names each one's label

    /// <summary>⛔ A RECORD READ INTO A VARIABLE-LENGTH RECORD, DECOMPOSED (determination D-FRA): the generated <c>FromContiguousImage</c> or the cell's <c>StoreContiguousAt</c>, by the
    /// record's own <paramref name="extents"/> when they describe it (D-FRA (v)) and by the take step otherwise. <paramref name="fixedForm"/> marks a record of a file of FIXED-LENGTH
    /// records (D-FRA (vi)): each member takes its maximum width and drops the space padding.
    /// <para>⛔ AN OCCURS DEPENDING TABLE OF VARIABLE-LENGTH ELEMENTS (D-FRA (viii)): the record's length cannot say how many occurrences it holds. The record states it when its
    /// extent table travelled with it and for the fixed form (the store answers true); otherwise data-name-1 is the count source: the record is decomposed at data-name-1's value
    /// (clamped to the table's bounds, its value at the start of the statement when it lies outside the record, §2023:13.18.38.4 GR8a), and when data-name-1 does not read back the
    /// count it was decomposed at (a variable-length member before it was cut short), the SMALLEST count that does read back is taken (the take step's rule of giving the excess to
    /// the earlier member, D-FRA (ii)), else the first count again. "Reads back" compares data-name-1's own value, never the clamped count.</para></summary>
    public EmitStmt WriteVarGroupContiguous(Place group, EmitExpr record, EmitExpr extents, string context, bool fixedForm = false)
    {
        var composition = ComposeVarGroup(group, VarGroupUse.Store);
        if (composition is VarGroupComposition.Loud { Item: var loud }) return LoudStatement(TierCIsland.Reason(loud, context));
        if (group is not OdoGroupPlace odo || !DataItem.HasOdoTableOfVariableLengthElements(odo.Inner.Item))
            return _b.Do(ContiguousStore(composition, record, extents, fixedForm, count: null));
        // the first decomposition answers whether the record stated its own count; when it did not, data-name-1 is decomposed for, then searched
        var at = _b.NewLocal("__odoAt", Int);
        var first = _b.NewLocal("__odoFirst", Int);
        var found = _b.NewLabel($"__odoFound{_odoSearches++}");   // one label per search: a body may land several records (B8)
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
                // C#'s for over a variable declared before it: the search ends at the first count data-name-1 reads back (the label after the loop)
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
            _b.Constant(Int, v.Width), Int32Of(g.DynBase), Ints(g.DynFixedAt), Ints(g.DynMax), Ints(g.DynStructure), Ints(g.DynTable), OdoTailOf(g.Odo), record, extents,
            _b.Constant(Bool, fixedForm), count ?? _b.Constant(Int, int.MaxValue)),
        VarGroupComposition.Struct { Inner: var inner } => GroupTargetCall(inner, RecordStructMembers.FromContiguousImage,
            [record, extents, _b.Constant(Bool, fixedForm), count ?? _b.Constant(Int, int.MaxValue)]),
        _ => throw new InvalidOperationException($"a contiguous record stored into a {composition.GetType().Name} composition (the Tier-C island is refused before the store)"),
    };

    /// <summary>⛔ THE §2023:8.5.1.12 CARRIER OF A GROUP OPERAND THAT MEETS A VARIABLE-LENGTH GROUP, IN ITS OWN SHAPE, for every statement that takes a compatible pair component by
    /// component: the §2023:14.9.25.4 GR9 MOVE's sending operand and both operands of the §2023:8.8.4.2.17 comparison. A variable-length group is its own composer
    /// (<see cref="VarGroupImage"/>); a FIXED-length group is its record image with no components. <c>Shape</c> is the operand's own §2023:8.5.1.12 atoms
    /// (<see cref="VariableLengthCompatibility.GroupAtoms"/>), over which the pair's correspondence is decided. Null when this implementation cannot compose the operand (the caller
    /// states its named Tier-C island): a variable-length group whose current extent does not compose, a fixed-length group with no character image, or a group with no atoms.</summary>
    public (EmitExpr Carrier, GroupAtom[] Shape)? VarGroupOperand(Place group, string variableContext, string fixedContext = "whole-group image of")
    {
        if (VariableLengthCompatibility.GroupAtoms(group.Item) is not { } shape) return null;
        if (VariableLengthCompatibility.IsVariableLength(group.Item))
            return group.Item.CurrentExtentImageCapable ? (VarGroupImage(group, variableContext), shape) : null;
        return group.ImageCapable
            ? (_b.New(RuntimeRefs.CobolVarGroup.New, SendingGroupImage(group, transfer: false, fixedContext), _b.Call(new MethodInstance(RuntimeRefs.Array.Empty, [RuntimeRefs.Types.VarComponent]), null)), shape)
            : null;
    }

    /// <summary>A §2023:8.5.1.12 carrier of shape <paramref name="from"/> seen in shape <paramref name="to"/>: the carrier itself when the shapes are the same, else
    /// <c>VarGroupConversion.Reshape</c> over the two shapes' atom tables.</summary>
    public EmitExpr VarGroupInShape(EmitExpr carrier, GroupAtom[] from, GroupAtom[] to, GroupAtomTable atoms) =>
        GroupCompatibility.SameShape(from, to) ? carrier : _b.Call(RuntimeRefs.VarGroupConversion.Reshape, null, carrier, atoms.RefNode(_b, from), atoms.RefNode(_b, to));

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

    /// <summary>⛔ THE ONE RECEIVER OF A GROUP-LEVEL STORE (a generated <c>FromImage</c>, <c>FromVarImage</c>, <c>FromContiguousImage</c>, <c>FromBits</c>, <c>FromNat</c>): a group that is
    /// an element of a dynamic-capacity table is reached through the RECEIVING accessor (§2023:8.5.1.9.3: a receiving reference past the current capacity creates the element), every
    /// other group through its place.</summary>
    private Call GroupTargetCall(Place group, Func<ModuleType, MethodRef> member, ImmutableArray<EmitExpr> args) =>
        StructCall(group, group is DynTablePlace ? AccessDir.Receiving : AccessDir.Sending, member, args);

    /// <summary>The OCCURS DEPENDING table a group holds as its trailing storage, as the runtime's <c>OdoTail</c>, or <c>default</c> for a group that holds none.</summary>
    private EmitExpr OdoTailOf(OdoTail odo) => odo.Max <= 0
        ? _b.Default(RuntimeRefs.Types.OdoTail)
        : _b.New(RuntimeRefs.OdoTail.New, _b.Constant(Int, odo.Elem), _b.Constant(Int, odo.Max), _b.Constant(Int, odo.Comps), _b.Constant(Int, odo.Lead),
            _b.Constant(Int, odo.PositionsPerCharacter), _b.Constant(Int, odo.Trailing));

    /// <summary>A layout argument of the cell's group helpers, the read-only span of the integers (constant data: no allocation at the call).</summary>
    private EmitExpr Ints(IEnumerable<int> values) => _b.SpanInit(Int, [.. values.Select(v => (EmitExpr)_b.Constant(Int, v))]);

    /// <summary>The element shapes of the components that are dynamic-capacity tables of variable-length elements (<c>CellGroupShape?[]</c>), or null when no component has one.</summary>
    private EmitExpr Shapes(IReadOnlyList<CellGroupShape?>? shapes) =>
        shapes is null || shapes.All(static s => s is null) ? _b.Constant(new ArrayType(RuntimeRefs.Types.CellGroupShape), null)
        : _b.ArrayInit(RuntimeRefs.Types.CellGroupShape, [.. shapes.Select(Shape)]);

    private EmitExpr Shape(CellGroupShape? s) => s is null ? _b.Constant(RuntimeRefs.Types.CellGroupShape, null)
        : _b.New(RuntimeRefs.CellGroupShape.New, _b.Constant(Int, s.Width), IntArray(s.DynFixedAt), IntArray(s.DynTable), IntArray(s.DynMax), IntArray(s.DynLayout), Shapes(s.Elems));

    /// <summary>An <c>int[]</c> of constants: a collection expression <c>[]</c> of none is <c>Array.Empty&lt;int&gt;()</c>, as C# compiles it.</summary>
    private EmitExpr IntArray(int[] values) => values.Length == 0
        ? _b.Call(new MethodInstance(RuntimeRefs.Array.Empty, [Int]), null)
        : _b.ArrayInit(Int, [.. values.Select(v => (EmitExpr)_b.Constant(Int, v))]);

    /// <summary>The value of type <paramref name="type"/> that fails loud when it is reached (<c>NotImplemented.Value&lt;T&gt;</c>; DESIGN §1.4): the Tier-C island.</summary>
    private EmitExpr Loud(EmitType type, string reason) => _b.Call(new MethodInstance(RuntimeRefs.NotImplemented.Value, [type]), null, _b.Constant(Text, reason));

    /// <summary>The statement that fails loud when it is reached (<c>NotImplemented.Run</c>): the Tier-C island of a store.</summary>
    private EmitStmt LoudStatement(string reason) => _b.Do(_b.Call(RuntimeRefs.NotImplemented.Run, null, _b.Constant(Text, reason)));
}
