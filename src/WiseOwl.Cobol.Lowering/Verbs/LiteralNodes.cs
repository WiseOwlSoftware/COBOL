// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>The two sides of the literal question (<see cref="LiteralCapacity.Truncates"/>) as nodes.</summary>
internal static class LiteralNodes
{
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Text = new(Primitive.String);
    private static readonly PrimitiveType Flag = new(Primitive.Boolean);

    public static EmitExpr Shape(EmitBuilder b, LiteralShape s) =>
        b.New(RuntimeRefs.LiteralShape.New, b.Constant(Int, s.Length), b.Constant(Flag, s.National), Optional(b, s.Digits), b.Constant(Int, s.Low), b.Constant(Flag, s.Negative));

    public static EmitExpr Capacity(EmitBuilder b, LiteralCapacity c) =>
        b.New(RuntimeRefs.LiteralCapacity.New, b.Constant(Int, c.Positions), b.Constant(Flag, c.AlphanumericGroup), b.Constant(Int, c.Digits), b.Constant(Int, c.Scale),
            b.Constant(Int, c.SignificantDigits), Optional(b, c.Least), Optional(b, c.Greatest));

    private static EmitExpr Optional(EmitBuilder b, string? text) => b.Constant(text is null ? new NullableType(Text) : Text, text);
}
