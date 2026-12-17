// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE TEXT DOOR OF THE REPORT SECTION (<see cref="EmitFamilies.Doors"/>; DESIGN-emit-tree.md section 5): the producers the report compose and construction
/// (<see cref="ReportSectionEmitter"/>) take a value from that still answer C# text — the ONE elementary MOVE conversion and the group sender's image
/// (<see cref="ElementaryMoveConverter"/>) and a float item's same-usage read (<see cref="NumericRenderer.FloatCarrierRead"/>) — each brought into the tree as the node
/// of its text. It belongs to no family, and each adapter dies when its producer answers a node (the switchover at the latest).
/// </summary>
internal static class ReportWriterDoors
{
    private static readonly PrimitiveType Str = new(Primitive.String);

    /// <summary><see cref="ElementaryMoveConverter.ConvertSource"/> of <paramref name="source"/> into the printable item <paramref name="item"/>, with the transfer's
    /// rounding and raising form (§2023:13.18.53.4 GR1/GR2, §2023:13.18.54.4 GR4).</summary>
    public static EmitExpr ConvertSource(EmitBuilder b, ElementaryMoveConverter converter, BoundOperand source, DataItem item, CobolRounding rounding, bool raiseOnSizeError) =>
        b.Text(converter.ConvertSource(source, item, rounding: rounding, raiseOnSizeError: raiseOnSizeError), Str);

    /// <summary><see cref="ElementaryMoveConverter.GroupSenderImage"/>: the image a group sender gives the printable item <paramref name="item"/> (§2023:14.9.25.4 GR4).</summary>
    public static EmitExpr GroupSenderImage(EmitBuilder b, ElementaryMoveConverter converter, BoundOperand source, DataItem item) =>
        b.Text(converter.GroupSenderImage(source, item), Str);

    /// <summary>A floating-point CONTROL item's content on its own carrier, <c>float</c> or <c>double</c> (<see cref="NumericRenderer.FloatCarrierRead"/>, the same-usage
    /// MOVE read: no widening quiets a signaling NaN, §2023:14.9.25.4 GR6c).</summary>
    public static EmitExpr FloatCarrierRead(EmitBuilder b, Place place, bool single) =>
        b.Text(NumericRenderer.FloatCarrierRead(place, SendingRef.SameUsageMove), new PrimitiveType(single ? Primitive.Single : Primitive.Double));
}
