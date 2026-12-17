// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE TEXT DOOR OF SEARCH'S INDEX AND TABLE (<see cref="EmitFamilies.Doors"/>; DESIGN-emit-tree.md section 5): a unit that stands in no program class (an object-oriented
/// method) has no <see cref="PlaceTree"/>, so the search index, the occurs-depending count and the dynamic table are named by the text <see cref="PlaceRenderer"/> writes for them.
/// It belongs to no family and dies with the object-oriented units' tree at the switchover.
/// </summary>
internal static class SearchDoors
{
    private static readonly PrimitiveType Long = new(Primitive.Int64);

    /// <summary>The index cell <paramref name="name"/> as a <c>long</c> read.</summary>
    public static EmitExpr Cell(EmitBuilder b, string name) => b.Text(name, Long);

    /// <summary>The store of <paramref name="value"/> into the index cell <paramref name="name"/>.</summary>
    public static EmitStmt Assign(EmitContext ctx, EmitBuilder b, string name, EmitExpr value) =>
        StatementDoor.Capture(ctx.Writer, b, () => ctx.Writer.Line($"{name} = {EmitHole.Text(value)};")).Single();

    /// <summary>The count an OCCURS DEPENDING ON item holds (<see cref="PlaceRenderer.CountRead"/>).</summary>
    public static EmitExpr Count(EmitBuilder b, Place depending) => b.Text(PlaceRenderer.CountRead(depending), Long);

    /// <summary>A dynamic table's bracket as text: the declaration of its local and <c>EnterSearch</c>, the <c>Capacity</c> read, and <c>ExitSearch</c>.</summary>
    public static (ImmutableArray<EmitStmt> Enter, Func<EmitExpr> Capacity, ImmutableArray<EmitStmt> Exit) DynamicTable(EmitContext ctx, EmitBuilder b, AccessPath table, int id)
    {
        string local = $"__searchTbl{id}";
        var enter = StatementDoor.Capture(ctx.Writer, b, () =>
        {
            ctx.Writer.Line($"var {local} = {PlaceRenderer.RenderPath(table, AccessDir.Sending)};");
            ctx.Writer.Line($"{local}.EnterSearch();");
        });
        var exit = StatementDoor.Capture(ctx.Writer, b, () => ctx.Writer.Line($"{local}.ExitSearch();"));
        return (enter, () => b.Text($"{local}.Capacity", Long), exit);
    }
}
