// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Lowering.Verbs;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// ⛔ AN OPERAND'S CHARACTERS AS A NODE, FOR THE CHARACTER-POSITION STATEMENTS (STRING, UNSTRING, INSPECT; <c>OperandText.AsString</c>'s arms as nodes, DESIGN-emit-tree.md section 4).
/// STRING (§2023:14.9.43.4 GR3a), UNSTRING (§2023:14.9.48.4 GR11) and INSPECT (§2023:14.9.22.4 GR4) operate on character positions, never on converted values: a literal is its characters,
/// a figurative constant one occurrence of its fill character (the alphanumeric or national program collating sequence, §2023:8.3.3.6.4 GR6, by <c>category</c>), a data item its
/// stored image (a numeric item its sign-carrying DISPLAY image, or with <c>deSign</c> its unsigned magnitude digits, §2023:14.9.25.4 GR6a), a group its value
/// (<see cref="DisplayNodes.Group"/>). The shapes <see cref="PlaceTree"/> and the runtime catalogue do not state yet (a function's value, a counter register, a computed operand, a
/// P-scaled item, a window, an item stored as its image, the current record, a boolean expression) enter through <see cref="CharacterOperandDoors"/>, which dies with the unconverted
/// renderers that write them.
/// </summary>
internal sealed class CharacterOperands(EmitContext ctx, NumericRenderer num)
{
    private static readonly PrimitiveType Text = new(Primitive.String);
    private static readonly PrimitiveType Char = new(Primitive.Char);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly CtorRef StringOfFill = new(Text, [Char, Int]);

    /// <summary>The builder of the unit's tree, or the shared one for a unit with none (an object-oriented unit: its operands then enter as text).</summary>
    public EmitBuilder Builder => ctx.Tree?.Builder ?? NumXText.SharedBuilder;

    /// <summary>The characters of <paramref name="op"/> (<c>OperandText.AsString</c>), the figurative in <paramref name="category"/>'s collating sequence.</summary>
    public EmitExpr Of(BoundOperand op, bool deSign = false, PicCategory? category = null) =>
        Build(op, deSign, category) ?? CharacterOperandDoors.AsString(Builder, num, op, deSign, category);

    /// <summary>The characters of an INSPECT operand (<c>OperandText.AsItemCharacters</c>): <see cref="Of"/>, with the P scaling positions of a numeric item cut.</summary>
    public EmitExpr OfItem(BoundOperand op, bool deSign, PicCategory? category = null) =>
        op is BoundFieldOperand { Place: var p and not RefModPlace } && p.Item.Pic is { Category: PicCategory.Numeric, IsFloat: false, HasPScaling: true }
            ? CharacterOperandDoors.AsItemCharacters(Builder, num, op, deSign, category)
            : Of(op, deSign, category);

    private EmitExpr? Build(BoundOperand op, bool deSign, PicCategory? category)
    {
        if (ctx.Tree is not { } tree) return null;
        var b = tree.Builder;
        return op switch
        {
            BoundStringLiteral s => b.Constant(Text, s.Value),
            BoundNumericLiteral n => b.Constant(Text, deSign && n.Image is [('+' or '-'), ..] ? n.Image[1..] : n.Image),
            BoundAllLiteral all => b.Constant(Text, all.Literal),
            BoundFigurative f => b.New(StringOfFill, b.Constant(Char, MoveClassifier.FillFor(f, category ?? PicCategory.Alphanumeric)), b.Constant(Int, 1)),
            BoundFieldOperand { Place: RefModPlace slice } => tree.Places.TryRead(slice, out var part) && part.Type is PrimitiveType { Kind: Primitive.String } ? part : null,
            BoundFieldOperand { Place: MemberPlace or DynTablePlace or OdoGroupPlace, Place.Item.IsGroup: true } group => DisplayNodes.Group(tree.Places, group.Place, "whole-group image of"),
            BoundFieldOperand { Place: MemberPlace or DynTablePlace } field => Item(b, tree.Places, field.Place, deSign),
            _ => null,
        };
    }

    /// <summary>An elementary item's characters: <see cref="DisplayNodes.Item"/>'s, except that a fixed-point item whose sign the consumer drops is its unsigned magnitude digits
    /// (<c>CobolNum.FormatUnsignedDisplay</c>, §2023:14.9.25.4 GR6a); null for a P-scaled item (its zeros are laid by the text renderer).</summary>
    private static EmitExpr? Item(EmitBuilder b, PlaceTree places, Place place, bool deSign)
    {
        if (!deSign || place.Item is not { IsGroup: false, StoreAsImage: false, FunctionValueSeparator: null, Pic: { Category: PicCategory.Numeric, IsFloat: false } pic })
            return DisplayNodes.Item(b, places, place, NumericDisplayForm.Digits, comma: false);
        if (pic.HasPScaling || !places.TryRead(place, out var read)) return null;
        if (pic.IsUnsignedWideBinary)
            return read.Type is PrimitiveType { Kind: Primitive.UInt128 } ? b.Call(RuntimeRefs.CobolNum.FormatUnsignedDisplayU, null, read, b.Constant(Int, pic.Digits)) : null;
        return NumValue.Widened(b, read) is { } unscaled ? b.Call(RuntimeRefs.CobolNum.FormatUnsignedDisplay, null, unscaled, b.Constant(Int, pic.Digits)) : null;
    }
}
