// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics.CodeAnalysis;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE MOVE OF AN ELEMENTARY ALPHANUMERIC SENDER TO AN ELEMENTARY ALPHANUMERIC RECEIVER, AS EMIT-TREE NODES (kb/Work PB6871; the plan's P1a-3; DESIGN-emit-tree.md section 4).
/// The first family conversion of the PB6838 pilot: the statement is one assignment of <c>CobolString.Store(sending characters, width[, justified])</c>
/// (§2023:14.9.25.4 GR6: "When an alphanumeric, alphanumeric-edited, national, or national-edited data item is a receiving operand, alignment and any necessary space
/// filling shall take place as defined in 14.6.8", right-justified for a JUSTIFIED receiver, §2023:13.18.32.4 GR2), built from
/// <see cref="PlaceTree"/> for every place and <c>RuntimeRefs</c> for the runtime call, with no hole and no text of its own.
/// <para><b>What it converts.</b> An elementary receiver of category alphanumeric that is not edited, not DYNAMIC LENGTH and not ANY LENGTH (those take
/// <see cref="ReceivingStore.Characters"/>'s other arms), and a sender that is an elementary alphanumeric data item, a literal, an <c>ALL literal</c> or a figurative
/// constant, each with the character image <see cref="OperandText.AsString"/> gives it. Every other MOVE (a group, a reference-modified place, a numeric or edited or
/// national or boolean receiver, a decorated place, an overlapping store, a frozen identification, a place <see cref="PlaceTree"/> has no tree for) is refused here and keeps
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
        if (ctx.Tree is not { } tree || !IsReceiver(target) || !IsSender(sender)) return false;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Move);
        var value = Sent(ctx, b, tree.Places, sender, target.Item);
        if (value is null) return false;
        if (!senderFirst || !(ItemIdentification.IdentifiesAtRunTime(sender) && ItemIdentification.IdentifiesAtRunTime(target)))
            return tree.Places.TryWrite(target, value, out statement);
        var sending = b.NewLocal("__sending", StringType);
        if (!tree.Places.TryWrite(target, b.Load(b.LocalAt(sending)), out var store)) return false;
        statement = b.Block(b.LocalDecl(sending, value), store);
        return true;
    }

    /// <summary>An elementary alphanumeric receiving item of a fixed width whose store is the plain fit: no editing, no dynamic or ANY LENGTH, no stored image.</summary>
    private static bool IsReceiver(Place target) =>
        target is MemberPlace or DynTablePlace
        && target.Item is { IsGroup: false, IsDynamicLength: false, IsAnyLength: false, StoreAsImage: false }
        && target.Item.OperandPic is { Category: PicCategory.Alphanumeric, IsCharacterEdited: false };

    private static bool IsSender(BoundOperand sender) => sender switch
    {
        BoundStringLiteral or BoundAllLiteral or BoundFigurative => true,
        BoundFieldOperand { Place: MemberPlace or DynTablePlace } f =>
            f.Place.Item is { IsGroup: false, IsDynamicLength: false, IsAnyLength: false, StoreAsImage: false, FunctionValueSeparator: null }
            && f.Place.Item.Pic is { Category: PicCategory.Alphanumeric },
        _ => false,
    };

    /// <summary>The value stored into <paramref name="target"/>, <c>MoveEmitter.ConvertSource</c>'s expression for <paramref name="sender"/> as nodes. A figurative constant and an
    /// <c>ALL literal</c> are the whole-width fill (§2023:8.3.3.6.4 GR2: repeated "until the size of the resultant string is greater than or equal to the number of character
    /// positions in the associated data item"), the figurative's fill character being the receiver's character context's (§2023:14.9.25.4 GR7 Table 17; kb/Work PB442): they are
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
                var context = IntrinsicArgumentRules.CharacterContext(IntrinsicArgumentRules.ClassOfItem(target));
                char fill = FigurativeConstants.FillChar(f.Kind, ctx.Data.Configuration.Collating, context, ctx.Data.Configuration.NationalCollating);
                return b.New(StringOfFill, b.Constant(CharType, fill), b.Constant(IntType, width));
            case BoundStringLiteral s:
                return Fit(b, b.Constant(StringType, s.Value), target);
            case BoundFieldOperand field:
                return places.TryRead(field.Place, out var read) ? Fit(b, read, target) : null;
            default:
                return null;
        }
    }

    private static EmitExpr Fit(EmitBuilder b, EmitExpr characters, DataItem target) =>
        b.Call(Store, null, characters, b.Constant(IntType, target.OperandPic!.Length), b.Constant(BoolType, target.Justified), b.Constant(CharType, ' '));
}
