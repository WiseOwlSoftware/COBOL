// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// ⛔ THE TEXT DOOR OF A CHARACTER OPERAND (<see cref="EmitFamilies.Doors"/>): the characters of an operand shape <see cref="CharacterOperands"/> builds no node for, as the text
/// <see cref="OperandText"/> still writes it, entering the tree through <see cref="EmitBuilder.Text"/>. It belongs to no family, and dies with the unconverted renderers behind it
/// (intrinsic functions, the windowed and image-stored places, the counter registers).
/// </summary>
internal static class CharacterOperandDoors
{
    private static readonly PrimitiveType Text = new(Primitive.String);

    /// <summary><see cref="OperandText.AsString"/> of <paramref name="op"/>, as an expression of <c>string</c>.</summary>
    public static EmitExpr AsString(EmitBuilder b, NumericRenderer num, BoundOperand op, bool deSign, PicCategory? category)
    {
        using var family = b.Family(EmitFamily.StringHandling);
        return b.Text(OperandText.AsString(op, num, deSign, characterCategory: category), Text);
    }

    /// <summary><see cref="OperandText.AsItemCharacters"/> of <paramref name="op"/>, as an expression of <c>string</c>.</summary>
    public static EmitExpr AsItemCharacters(EmitBuilder b, NumericRenderer num, BoundOperand op, bool deSign, PicCategory? category)
    {
        using var family = b.Family(EmitFamily.StringHandling);
        return b.Text(OperandText.AsItemCharacters(op, num, deSign, category), Text);
    }
}
