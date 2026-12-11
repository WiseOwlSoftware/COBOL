// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// ⛔ A SCALED NUMERIC VALUE AS EMIT-TREE NODES (kb/Work PB6872; DESIGN-emit-tree.md section 4): the tree twin of <see cref="NumX"/>'s scaled carrier
/// (<see cref="NumXCarrier.Scaled"/>), the value <paramref name="Unscaled"/> holds being <c>Unscaled × 10^-Scale</c>. Its carrier is the node's own type
/// (<c>long</c> or <c>Int128</c>, from <c>CarrierTypes</c> for a data item and the literal's magnitude for a constant), never a printer's spelling, so a consumer
/// converts it where the tree says, with the conversion stated. <see cref="NumX"/> stays the text the unconverted numeric families compose: the SDIDI, binary64,
/// unsigned-wide and exact-intermediate carriers have no tree form until the arithmetic families convert.
/// </summary>
/// <param name="Unscaled">The unscaled integer, typed <c>long</c> or <c>Int128</c>.</param>
/// <param name="Scale">The number of fraction digits <paramref name="Unscaled"/> carries (negative for a PICTURE P scaled integer).</param>
internal readonly record struct NumValue(EmitExpr Unscaled, int Scale)
{
    private static readonly PrimitiveType Wide = new(Primitive.Int128);

    /// <summary>⛔ THE ONE WIDENING OF A NATIVE INTEGER CARRIER TO THE <c>Int128</c> A RUNTIME PARAMETER TAKES: a <c>long</c> or <c>ulong</c> through <c>Int128</c>'s implicit
    /// operator, written explicit as an argument (B2: an argument is no typed target), an <c>Int128</c> as it is; null for any other type (a <c>UInt128</c>, a float, a
    /// <c>decimal</c>), which the caller refuses. The DISPLAY, MOVE and SET families ask it for a carrier they pass to an <c>Int128</c> parameter.</summary>
    public static EmitExpr? Widened(EmitBuilder b, EmitExpr value) => value.Type switch
    {
        PrimitiveType { Kind: Primitive.Int128 } => value,
        PrimitiveType { Kind: Primitive.Int64 } => b.Convert(value, Wide, ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Implicit_Int64),
        PrimitiveType { Kind: Primitive.UInt64 } => b.Convert(value, Wide, ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Implicit_UInt64),
        _ => null,
    };

    /// <summary>Whether a value's carrier is an unsigned 16-byte binary item's <c>UInt128</c>, the unsigned-wide lane (<see cref="NumXCarrier.UnsignedWide"/>), which
    /// <see cref="Widened"/> refuses: each consumer takes it on that lane's own member (<c>CobolNum.StoreU</c>, <c>CobolNum.RescaleStoreCapU</c>, <c>CobolNum.Widen</c>,
    /// a <c>UInt128</c> overload).</summary>
    public static bool IsUnsignedWide(EmitExpr value) => value.Type is PrimitiveType { Kind: Primitive.UInt128 };
}
