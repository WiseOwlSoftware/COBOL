// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Roslyn;

/// <summary>The variable-length group of a cell-backed class (an EXTERNAL record, a BASED record over a cell) as its §2023:8.5.1.12 COMPONENT CARRIER: its dynamic-length items
/// and dynamic-capacity tables live in the cell's component slots (<see cref="VarGroupWindow"/>), apart from the fixed run, and the carrier holds every component apart,
/// so a group moved whole through it is the group that was read (the contiguous image, §2023:8.5.1.11.2, cannot be cut back into components unambiguously).</summary>
internal sealed partial class PlaceTree
{
    /// <summary>⛔ THE CARRIER OF A CELL-BACKED VARIABLE-LENGTH GROUP AT ITS MAXIMUM EXTENT, as a whole-group move reads it: <c>PlaceRenderer.VarGroupBoundaryImage</c>'s cell arm,
    /// <c>StorageCell.VarGroupAt</c> over the window, an OCCURS DEPENDING table the group holds at its maximum (§2023:14.8.2.2, "the maximum length is used"). A group of any
    /// other storage, and one that holds such a table with no current-extent image (the Tier-C island), refuses.</summary>
    public EmitExpr CellVarGroupCarrier(Place group)
    {
        var (view, window, count) = CellGroup(group);
        var at = RuntimeRefs.StorageCell.VarGroupAt;
        return _b.Call(at, Value(Walk(window.Cell, AccessDir.Sending)), Int32Of(view.Offset), _b.Constant(Int, view.Width), Int32Of(window.DynBase),
            CellLayoutNodes.Span(_b, window.DynFixedAt), CellLayoutNodes.Span(_b, window.DynTable), CellLayoutNodes.OdoTail(_b, window.Odo), _b.Constant(Int, count),
            CellLayoutNodes.AnyShape(window.DynElem) ? CellLayoutNodes.Shapes(_b, window.DynElem) : _b.Omitted(at, 7), _b.Omitted(at, 8));
    }

    /// <summary>The store of a component carrier into a cell-backed variable-length group as its STORAGE: <c>PlaceRenderer.WriteVarGroupImage</c>'s cell arm with
    /// <c>formalStorage</c>, <c>StorageCell.StoreVarGroupAt</c> over the window, the whole OCCURS DEPENDING table stored, and each dynamic-length member keeping the carrier's whole
    /// content (the storage the carrier was read from, not a store through a receiving description, §2023:8.5.1.10.4).</summary>
    public EmitStmt WriteCellVarGroupStorage(Place group, EmitExpr carrier)
    {
        var (view, window, _) = CellGroup(group);
        var store = RuntimeRefs.StorageCell.StoreVarGroupAt;
        return _b.Do(_b.Call(store, Value(Walk(window.Cell, AccessDir.Receiving)), Int32Of(view.Offset), _b.Constant(Int, view.Width), Int32Of(window.DynBase),
            CellLayoutNodes.Span(_b, window.DynFixedAt), CellLayoutNodes.Span(_b, window.DynMax), CellLayoutNodes.Span(_b, window.DynStructure), CellLayoutNodes.Span(_b, window.DynTable),
            CellLayoutNodes.OdoTail(_b, window.Odo), _b.Constant(Int, window.Odo.Max), carrier,
            CellLayoutNodes.AnyShape(window.DynElem) ? CellLayoutNodes.Shapes(_b, window.DynElem) : _b.Omitted(store, 10), _b.Constant(new PrimitiveType(Primitive.Boolean), true)));
    }

    /// <summary>The cell window of <paramref name="group"/>, an occurs-depending wrapper peeled, and the count of the OCCURS DEPENDING table it holds at its maximum (zero for a
    /// group that holds none, which the helpers then ignore): <c>PlaceRenderer.ComposeVarGroup</c>'s cell arm for the boundary use.</summary>
    private (RedefViewPlace View, VarGroupWindow Window, int Count) CellGroup(Place group)
    {
        var (inner, count) = group is OdoGroupPlace o ? (o.Inner, o.MaxOccurs)
            : DataItem.OdoTableBeneath(group.Item) is { } table ? (group, RecordLayout.Occurrences(table)) : (group, 0);
        if (inner.Undecorated is not RedefViewPlace { Coding: VarGroupWindow window } view)
            throw Unbuilt($"the component carrier of a {inner.Undecorated.GetType().Name}, which is no cell window of a variable-length group");
        bool holdsTable = group is OdoGroupPlace || DataItem.OdoTableBeneath(group.Item) is not null;
        if (holdsTable && !view.Item.CurrentExtentImageCapable)
            throw Unbuilt("the component carrier of a cell-backed group that holds an OCCURS DEPENDING table and has no current-extent image (the Tier-C island)");
        return (view, window, count);
    }
}
