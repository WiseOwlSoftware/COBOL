// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Roslyn;

/// <summary>
/// THE STORE THROUGH A LEVEL-66 RENAMES ALIAS, AS NODES: <c>PlaceRenderer.Write</c>'s RENAMES arm. The alias is "an alphanumeric group item" over the record's storage
/// (§2023:13.18.45.4 GR2), so a store through it is the alphanumeric store of the value at the span's width, its slices then distributed into the leaves it spans left
/// to right. There is no second storage: a write through the alias shows through every renamed item, and a write through a renamed item shows through the alias.
/// </summary>
internal sealed partial class PlaceTree
{
    /// <summary>The store of <paramref name="rhs"/> into <paramref name="alias"/>: a one-leaf alias is its leaf's store; otherwise the value is stored at the span's width into a block
    /// local and each leaf takes its slice. Every leaf is already its cell's storage image or a byte slice of it (<c>PlaceBuilder.SpanLeafPlace</c>), so each slice is stored as it
    /// stands.</summary>
    private EmitStmt WriteRenames(RenamesPlace alias, EmitExpr rhs)
    {
        if (alias.Leaves.Count == 1) return Write(alias.Leaves[0], rhs);
        var text = new PrimitiveType(Primitive.String);
        var span = _b.NewLocal("__ren", text);
        var store = RuntimeRefs.CobolString.Store;
        var statements = new List<EmitStmt> { _b.LocalDecl(span, _b.Call(store, null, rhs, _b.Constant(Int, alias.Widths.Sum()), _b.Omitted(store, 2), _b.Omitted(store, 3))) };
        int offset = 0;
        for (int i = 0; i < alias.Leaves.Count; i++)
        {
            int width = alias.Widths[i];   // a partial part's width is its slice, not the item's
            statements.Add(Write(alias.Leaves[i], _b.Call(RuntimeRefs.String.Substring_Int32_Int32, _b.Load(_b.LocalAt(span)), _b.Constant(Int, offset), _b.Constant(Int, width))));
            offset = RecordLayout.Advance(offset, width);
        }
        return _b.Block([.. statements]);
    }
}
