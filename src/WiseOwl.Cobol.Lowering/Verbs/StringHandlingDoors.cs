// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE TEXT DOORS OF THE CHARACTER-POSITION STATEMENTS (<see cref="EmitFamilies.Doors"/>; DESIGN-emit-tree.md section 5): a store or a read that only an unconverted renderer
/// (<see cref="PlaceRenderer"/>'s group value writer, a place <see cref="PlaceTree"/> states no tree for, <see cref="ReceivingStore"/>'s character stores) writes, taking the
/// statement's nodes as holes and returning text. It belongs to no family and dies with those renderers at the switchover.
/// </summary>
internal static class StringHandlingDoors
{
    private static readonly PrimitiveType Text = new(Primitive.String);

    /// <summary>The store of the character <paramref name="image"/> into <paramref name="p"/>, as <see cref="PlaceRenderer.Write"/> writes it.</summary>
    public static void Write(CodeWriter w, Place p, EmitExpr image) => w.Line(PlaceRenderer.Write(p, EmitHole.Text(image)));

    /// <summary>The store of <paramref name="image"/> into the group <paramref name="p"/> by its value channel (<see cref="PlaceRenderer.WriteGroupValue"/>).</summary>
    public static void WriteGroupValue(CodeWriter w, Place p, EmitExpr image, string context, AccessDir direction) =>
        w.Line(PlaceRenderer.WriteGroupValue(p, EmitHole.Text(image), context, direction));

    /// <summary>The image <paramref name="image"/> re-signed with the sign <paramref name="p"/> holds (<c>CobolNum.RetainSign</c>), for a place the tree builds no read of.</summary>
    public static EmitExpr RetainSign(EmitBuilder b, Place p, EmitExpr image) =>
        b.Text(RuntimeApi.NumRetainSign(EmitHole.Text(image), PlaceRenderer.Read(p), p.Item.ProfileName), Text);

    /// <summary>The receiving character image of an occurs-depending group (<see cref="PlaceRenderer.ReceivingGroupValue"/>).</summary>
    public static EmitExpr ReceivingGroupValue(EmitBuilder b, Place group) => b.Text(PlaceRenderer.ReceivingGroupValue(group), Text);

    /// <summary>The examination size of an UNSTRING receiving area (<see cref="ReceivingStore.ExaminationSize"/>): a digit count is a constant, any other size its text.</summary>
    public static EmitExpr ExaminationSize(EmitBuilder b, Place target) =>
        ReceivingStore.ExaminationSize(target) is var size && int.TryParse(size, out int digits) ? b.Constant(new PrimitiveType(Primitive.Int32), digits)
            : b.Text(size, new PrimitiveType(Primitive.Int32));
}
