// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE TEXT DOORS OF INITIALIZE (<see cref="EmitFamilies.Doors"/>; DESIGN-emit-tree.md section 5): the places, counts and positions of a unit that stands in no program class (an
/// object-oriented method has no <see cref="PlaceTree"/>) and of the place shapes <see cref="PlaceTree"/> builds nothing for, as the text <see cref="PlaceRenderer"/> and
/// <see cref="PositionRenderer"/> write for them. It belongs to no family and dies with the places' conversion at the switchover.
/// </summary>
internal static class InitializeDoors
{
    private static readonly PrimitiveType Long = new(Primitive.Int64);

    /// <summary>The store of <paramref name="value"/> into <paramref name="target"/>: the node <see cref="PlaceTree"/> builds, or the text store for a place it builds none for.</summary>
    public static ImmutableArray<EmitStmt> Store(EmitContext ctx, EmitBuilder b, Place target, EmitExpr value)
    {
        if (ctx.Tree is { } tree && tree.Places.TryWrite(target, value, out var store)) return [store];
        return StatementDoor.Capture(ctx.Writer, b, () => ctx.Writer.Line(PlaceRenderer.Write(target, EmitHole.Text(value))));
    }

    /// <summary>The value of <paramref name="source"/>, typed as its item's carrier.</summary>
    public static EmitExpr Read(EmitContext ctx, EmitBuilder b, Place source) =>
        ctx.Tree is { } tree && tree.Places.TryRead(source, out var read) ? read : b.Text(PlaceRenderer.Read(source), CarrierTypes.Of(source.Item.Carrier));

    /// <summary>The number of occurrences <paramref name="count"/> names, a <c>long</c>.</summary>
    public static EmitExpr Count(EmitContext ctx, EmitBuilder b, AllCount count) =>
        ctx.Tree is { } tree && PlaceTree.TryBuild(() => tree.Places.OccurrenceCount(count), out var node) ? node : b.Text(PlaceRenderer.OccurrenceCount(count), Long);

    /// <summary>The occurrence number <paramref name="position"/> names, a <c>long</c>.</summary>
    public static EmitExpr Position(EmitContext ctx, EmitBuilder b, Position position) =>
        ctx.Tree is { } tree && PlaceTree.TryBuild(() => tree.Places.LongPositionOf(position), out var node) ? node : b.Text(PositionRenderer.Render(position), Long);
}
