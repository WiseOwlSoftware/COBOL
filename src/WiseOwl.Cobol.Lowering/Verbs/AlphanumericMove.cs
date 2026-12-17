// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics.CodeAnalysis;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE MOVE OF AN ELEMENTARY ALPHANUMERIC OR NATIONAL SENDER TO AN ELEMENTARY ALPHANUMERIC OR NATIONAL RECEIVER, AS EMIT-TREE NODES (kb/Work PB6871, PB6894; the plan's P1a-3; DESIGN-emit-tree.md section 4).
/// The first family conversion of the PB6838 pilot: the statement is one assignment of <c>CobolString.Store(sending characters, width[, justified])</c>
/// (§2023:14.9.25.4 GR6: "When an alphanumeric, alphanumeric-edited, national, or national-edited data item is a receiving operand, alignment and any necessary space
/// filling shall take place as defined in 14.6.8", right-justified for a JUSTIFIED receiver, §2023:13.18.32.4 GR2), built from
/// <see cref="PlaceTree"/> for every place and <c>RuntimeRefs</c> for the runtime call, with no hole and no text of its own.
/// <para><b>What it converts.</b> An elementary receiver of category alphanumeric or national that is not edited, a national group receiving as its as-if elementary item
/// (§2023:13.18.29.4 GR2b), and a sender that is an elementary alphanumeric or national data item, a literal, an <c>ALL literal</c> or a figurative constant, each with the
/// character image <see cref="OperandText.AsString"/> gives it. A reference-modified receiver takes the slice's own store (<see cref="TryBuildSlice"/>), and a DYNAMIC LENGTH
/// or ANY LENGTH receiver its run-time width's (<see cref="TryBuildRunTimeWidth"/>). Every other MOVE (an ordinary group, a numeric or edited or boolean receiver, a decorated place, an overlapping store, a frozen identification, a place <see cref="PlaceTree"/> has no tree for) is refused here and keeps
/// <see cref="MoveEmitter"/>'s text, so a refusal is the unconverted path and never another meaning.</para>
/// <para><b>Order.</b> §2023:14.9.25.4 GR1 identifies the sending operand before the receiving one; when both identify at run time the sending value is evaluated
/// into a local first (<see cref="PlaceIdentification.SenderFirst"/>'s rule, stated here as a block of a local and a store), and otherwise the order is unobservable.</para>
/// </summary>
internal static class AlphanumericMove
{
    private static readonly PrimitiveType StringType = new(Primitive.String);
    private static readonly PrimitiveType CharType = new(Primitive.Char);
    private static readonly PrimitiveType IntType = new(Primitive.Int32);
    private static readonly PrimitiveType BoolType = new(Primitive.Boolean);
    private static readonly CtorRef StringOfFill = new(StringType, [CharType, IntType]);
    private static readonly MethodRef Store = RuntimeRefs.CobolString.Store;

    /// <summary>The statement that stores <paramref name="sender"/> into <paramref name="target"/>, or false when the MOVE is not this class or a place has no tree.</summary>
    /// <param name="senderFirst">Whether the move keeps the MOVE statement's own order of identification (<c>EmitReceiver</c>'s decision).</param>
    public static bool TryBuild(EmitContext ctx, Place target, BoundOperand sender, bool senderFirst, [NotNullWhen(true)] out EmitStmt? statement)
    {
        statement = null;
        if (ctx.Tree is not { } tree || !IsSender(sender)) return false;
        if (target is RefModPlace slice) return TryBuildSlice(tree, slice, sender, senderFirst, out statement);
        if (IsRunTimeWidthReceiver(target)) return TryBuildRunTimeWidth(tree, target, sender, senderFirst, out statement);
        if (!IsReceiver(target)) return false;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Move);
        var value = Sent(ctx, b, tree.Places, sender, target.Item);
        if (value is null) return false;
        statement = PlaceIdentification.SenderFirst(b, senderFirst, sender, target, value, StringType,
            v => tree.Places.TryWrite(target, v, out var store) ? store : null);
        return statement is not null;
    }

    /// <summary>The store of <paramref name="sender"/> into the reference-modified receiver <paramref name="slice"/>, §2023:8.4.3.3.4 GR6's unique data item of a run-time length
    /// (<c>MoveEmitter.SliceStore</c>): a figurative constant's fill character and an <c>ALL literal</c>'s literal fill every position of the slice (§2023:8.3.3.6.4 GR2), the
    /// fill character read from the slice's class (§2023:14.9.25.4 GR7); every other sender's characters are stored unfitted, because the slice's own store is the
    /// §2023:14.6.8 alignment of its run-time length (<see cref="PlaceTree.Write"/>'s splice). False when a place has no tree.</summary>
    private static bool TryBuildSlice(TreeEmission tree, RefModPlace slice, BoundOperand sender, bool senderFirst, [NotNullWhen(true)] out EmitStmt? statement)
    {
        statement = null;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Move);
        switch (sender)
        {
            case BoundFigurative f:
                return PlaceTree.TryBuild(() => tree.Places.WriteFill(slice, b.Constant(StringType, MoveClassifier.FillFor(f, slice).ToString())), out statement);
            case BoundAllLiteral all:
                return PlaceTree.TryBuild(() => tree.Places.WriteFill(slice, b.Constant(StringType, all.Literal)), out statement);
            case BoundStringLiteral or BoundNumericLiteral:
                statement = PlaceIdentification.SenderFirst(b, senderFirst, sender, slice, b.Constant(StringType, LiteralCharacters(sender)), StringType,
                    v => tree.Places.TryWrite(slice, v, out var store) ? store : null);
                return statement is not null;
            case BoundFieldOperand field when tree.Places.TryRead(field.Place, out var read) && read.Type is PrimitiveType { Kind: Primitive.String }:
                statement = PlaceIdentification.SenderFirst(b, senderFirst, sender, slice, read, StringType, v => tree.Places.TryWrite(slice, v, out var store) ? store : null);
                return statement is not null;
            default:
                return false;
        }
    }

    /// <summary>The store of <paramref name="sender"/> into a dynamic-length or ANY LENGTH receiver (<c>ElementaryMoveConverter.ConvertSource</c>'s two arms of a run-time width):
    /// a dynamic-length receiver takes the sending characters whole as its new content (§2023:14.9.25.4 GR8; §2023:8.5.1.10.4: "the new value becomes the content of the
    /// item"), <see cref="ReceivingStore.DynamicCharacters"/>; an ANY LENGTH receiver is n repetitions of its picture symbol, n its carrier's current length
    /// (§2023:13.18.2.4 GR1b), so the characters are fitted to that length (§2023:14.9.25.4 GR6) and a figurative constant or an <c>ALL literal</c> fills it
    /// (§2023:8.3.3.6.4 GR2). A figurative constant into a dynamic-length item is one character and an <c>ALL literal</c> its literal (§2023:8.3.3.6.4 GR3b, GR3c). The
    /// stored value, width read included, is the sending value GR1 evaluates first, as the text's is. False when a place has no tree.</summary>
    private static bool TryBuildRunTimeWidth(TreeEmission tree, Place target, BoundOperand sender, bool senderFirst, [NotNullWhen(true)] out EmitStmt? statement)
    {
        statement = null;
        var b = tree.Builder;
        var places = tree.Places;
        using var family = b.Family(EmitFamily.Move);
        var item = target.Item;
        EmitExpr? characters = sender switch
        {
            BoundStringLiteral or BoundNumericLiteral => b.Constant(StringType, LiteralCharacters(sender)),
            BoundFieldOperand field when places.TryRead(field.Place, out var read) && read.Type is PrimitiveType { Kind: Primitive.String } => read,
            _ => null,
        };
        EmitExpr? value = null;
        if (item.IsDynamicLength)
        {
            // §2023:8.3.3.6.4 GR2 repeats a figurative constant only for a FIXED-length data item; for a dynamic-length one its length is GR3's: one character for a
            // figurative other than ALL literal (GR3b), the literal's own length for ALL literal (GR3c). The fill character is the receiver's context's (GR1): a
            // national receiver's HIGH-VALUE and LOW-VALUE are the national sequence's (GR6, GR7), as a fixed-length one's are.
            characters ??= sender switch
            {
                BoundAllLiteral all => b.Constant(StringType, all.Literal),
                BoundFigurative f => b.New(StringOfFill, b.Constant(CharType, MoveClassifier.FillFor(f, item)), b.Constant(IntType, 1)),
                _ => null,
            };
            if (characters is not null) value = ReceivingStore.DynamicCharacters(b, item, characters);
        }
        else if (PlaceTree.TryBuild(() => ReceivingStore.AnyLengthWidth(b, places, target), out var width))
        {
            // an ALL literal repeated to the carrier's current length and fitted to it (§2023:8.3.3.6.4 GR2; §2023:13.18.2.4 GR1b), each length read where the text reads it
            value = sender switch
            {
                BoundFigurative f => b.New(StringOfFill, b.Constant(CharType, MoveClassifier.FillFor(f, item)), width),
                BoundAllLiteral all => Fit(b, b.Call(RuntimeRefs.CobolString.Repeat, null, b.Constant(StringType, all.Literal), width),
                    ReceivingStore.AnyLengthWidth(b, places, target), justified: false),
                _ => characters is not null ? Fit(b, characters, width, item.Justified) : null,
            };
        }
        if (value is null) return false;
        statement = PlaceIdentification.SenderFirst(b, senderFirst, sender, target, value, StringType, v => places.TryWrite(target, v, out var store) ? store : null);
        return statement is not null;
    }

    /// <summary>An elementary alphanumeric or national receiving item, not edited and not stored as its image, whose width is a run-time value: a dynamic-length item
    /// (§2023:8.5.1.10) or an ANY LENGTH one (§2023:13.18.2). <see cref="TryBuildRunTimeWidth"/> stores it.</summary>
    private static bool IsRunTimeWidthReceiver(Place target) =>
        target is MemberPlace or DynTablePlace
        && target.Item is { IsGroup: false, StoreAsImage: false } item && (item.IsDynamicLength || item.IsAnyLength)
        && item.OperandPic is { Category: PicCategory.Alphanumeric or PicCategory.National, IsCharacterEdited: false };

    /// <summary>An elementary alphanumeric or national receiving item of a fixed width whose store is the plain fit (<c>ReceivingStore.Characters</c>' fixed-width arm, the one
    /// store of both categories): no editing, no dynamic or ANY LENGTH, no stored image. A national group receives as the elementary national item of its as-if PICTURE N(m)
    /// (§2023:13.18.29.4 GR2b), its value stored through <see cref="PlaceTree.Write"/>'s <c>FromNat</c> (kb/Work PB6894).</summary>
    private static bool IsReceiver(Place target) =>
        target is MemberPlace or DynTablePlace or RedefViewPlace { Coding: null }
        && target.Item is { IsDynamicLength: false, IsAnyLength: false, StoreAsImage: false } item
        && (!item.IsGroup || item.IsAsIfElementary)
        && item.OperandPic is { Category: PicCategory.Alphanumeric or PicCategory.National, IsCharacterEdited: false };

    /// <summary>A literal, an <c>ALL literal</c>, a figurative constant, or an elementary alphanumeric or national item held in its own string field (its characters are its
    /// read, <c>OperandText.FieldAsString</c>'s arm for both categories). A dynamic-length item "used as a sending operand … is treated as a fixed-length data item whose
    /// length is the dynamic-length elementary item's current length" (§2023:8.5.1.10.4), the length of its string field, so it is fitted as a fixed one is. A
    /// reference-modified slice is "an elementary data item without the JUSTIFIED clause" (§2023:8.4.3.3.4 GR6) whose read is its characters, a numeric identifier-1's
    /// bytes included (<c>OperandText.FieldAsString</c>'s slice arm).</summary>
    private static bool IsSender(BoundOperand sender) => sender switch
    {
        BoundStringLiteral or BoundNumericLiteral or BoundAllLiteral or BoundFigurative => true,
        BoundFieldOperand f => HoldsItsCharacters(f.Place) || f.Place is RefModPlace,
        _ => false,
    };

    /// <summary>An elementary alphanumeric or national item held in its own string field, whose read is its characters (<c>OperandText.FieldAsString</c>'s arm for both
    /// categories): the sending field of this class, and the identifier whose content names a unit for <see cref="SetNodes"/>.</summary>
    internal static bool HoldsItsCharacters(Place p) =>
        p is MemberPlace or DynTablePlace
        && p.Item is { IsGroup: false, IsAnyLength: false, StoreAsImage: false, FunctionValueSeparator: null }
        && p.Item.Pic is { Category: PicCategory.Alphanumeric or PicCategory.National };

    /// <summary>The characters a literal sender delivers to a character receiver: a nonnumeric literal's content, a numeric literal's digits as written WITHOUT its sign, "if the
    /// sending operand is described as being signed numeric, the operational sign is not moved" (§2023:14.9.25.4 GR6a).</summary>
    private static string LiteralCharacters(BoundOperand literal) => literal switch
    {
        BoundStringLiteral s => s.Value,
        BoundNumericLiteral n => NumericLiteralCharacters(n),
        _ => throw new ArgumentException("not a literal sender", nameof(literal)),
    };

    private static string NumericLiteralCharacters(BoundNumericLiteral n) => n.Image is ['+' or '-', .. var digits] ? digits : n.Image;

    /// <summary>The value stored into <paramref name="target"/>, <c>ElementaryMoveConverter.ConvertSource</c>'s expression for <paramref name="sender"/> as nodes. A figurative constant and an
    /// <c>ALL literal</c> are the whole-width fill (§2023:8.3.3.6.4 GR2: repeated "until the size of the resultant string is greater than or equal to the number of character
    /// positions in the associated data item"), the figurative's fill character being the receiver's character context's (§2023:14.9.25.4 GR7 Table 17): they are
    /// stored as they stand. Every other sender is its characters fitted to the receiver's width by the runtime's store (§2023:14.9.25.4 GR6), justified on the right when the
    /// receiver is JUSTIFIED (§2023:13.18.32.4 GR1 and GR2). Null when a field has no tree.</summary>
    private static EmitExpr? Sent(EmitContext ctx, EmitBuilder b, PlaceTree places, BoundOperand sender, DataItem target)
    {
        int width = target.OperandPic!.Length;
        switch (sender)
        {
            case BoundAllLiteral all:
                return b.Constant(StringType, EmitText.RepeatToWidth(all.Literal, width));
            case BoundFigurative f:
                return b.New(StringOfFill, b.Constant(CharType, MoveClassifier.FillFor(f, target)), b.Constant(IntType, width));
            case BoundStringLiteral s:
                return Fit(b, b.Constant(StringType, s.Value), width, target.Justified);
            case BoundNumericLiteral n:
                return Fit(b, b.Constant(StringType, NumericLiteralCharacters(n)), width, target.Justified);
            case BoundFieldOperand field:
                return places.TryRead(field.Place, out var read) && read.Type is PrimitiveType { Kind: Primitive.String } ? Fit(b, read, width, target.Justified) : null;
            default:
                return null;
        }
    }

    /// <summary>⛔ THE ONE NODE OF THE ALPHANUMERIC FIT (§2023:14.9.25.4 GR6; §2023:13.18.32.4 GR2): <c>CobolString.Store</c> of <paramref name="characters"/> to
    /// <paramref name="width"/> positions, right-justified when <paramref name="justified"/>. A group move is "treated exactly as if it were an alphanumeric to alphanumeric
    /// elementary move" (§2023:14.9.25.4 GR4), so <see cref="GroupMove"/> fits its image through this one too.</summary>
    internal static EmitExpr Fit(EmitBuilder b, EmitExpr characters, int width, bool justified) => Fit(b, characters, b.Constant(IntType, width), justified);

    /// <summary><see cref="Fit(EmitBuilder, EmitExpr, int, bool)"/> to a <paramref name="width"/> known only at execution (an <c>int</c>): an ANY LENGTH receiver's carrier length
    /// (§2023:13.18.2.4 GR1b) or a reference-modified receiver's bytes (§2023:8.4.3.3.4 GR6).</summary>
    internal static EmitExpr Fit(EmitBuilder b, EmitExpr characters, EmitExpr width, bool justified) =>
        b.Call(Store, null, characters, width, b.Constant(BoolType, justified), b.Constant(CharType, ' '));
}
