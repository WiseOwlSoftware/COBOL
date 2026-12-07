// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics.CodeAnalysis;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE MOVE OF A FIXED-POINT NUMBER TO AN ELEMENTARY FIXED-POINT NUMERIC RECEIVER, AS EMIT-TREE NODES (kb/Work PB6872; the plan's P1a; DESIGN-emit-tree.md section 4). The second family conversion on the PB6863
/// scaffold, after <see cref="AlphanumericMove"/>: the statement is one assignment of the receiver's stored value, <c>CobolNum.Store(sending value, its scale, receiver's profile)</c> cast to the receiver's
/// carrier (§2023:14.9.25.4 GR6d.2: a numeric sending operand takes any necessary conversion to the receiving item's representation, §2023:14.6.8.2 GR4: "the data is aligned by decimal point and is transferred to the receiving digits with zero fill or truncation on either end as required"; the unsigned receiver takes the absolute value, GR6d.2.b), built from <see cref="NumericSending"/> for the sender
/// and <see cref="PlaceTree"/> for the receiver, with the runtime call named by <c>RuntimeRefs</c>, and no hole and no text of its own.
/// <para><b>What it converts.</b> A MOVE of kind <see cref="MoveKind.Convert"/> whose receiver is an elementary numeric item of category numeric (not floating-point, not edited, not stored as an image: those take
/// <see cref="MoveEmitter.ConvertSource"/>'s float, edited and image arms, and the sender's sign of 1985 and 2002, §1985:VI.6.19.4 GR4b.1, is a store into an image) and whose sender
/// <see cref="NumericSending"/> builds. The store truncates by rule (§2023:14.6.8.2 GR4: truncation on either end), so the mode is <see cref="CobolRounding.Truncation"/>, the runtime's own default; it is stated, and the C# printer leaves it out as every emitter did.</para>
/// <para><b>Order.</b> As <see cref="AlphanumericMove"/>: §2023:14.9.25.4 GR1 identifies the sending operand before the receiving one, so when both identify at run time the stored value is evaluated into a local first.</para>
/// <para>Every other MOVE (a figurative or ALL-literal sender, a function, an alphanumeric, group, edited or float sender, an edited, float or image-stored receiver, a literal beyond 18 digits, an overlapping store, a frozen
/// identification, a place <see cref="PlaceTree"/> has no tree for) is refused here and keeps <see cref="MoveEmitter"/>'s text, so a refusal is the unconverted path and never another meaning.</para>
/// </summary>
internal static class NumericMove
{
    private static readonly PrimitiveType IntType = new(Primitive.Int32);
    private static readonly MethodRef Store = RuntimeRefs.CobolNum.Store_Int128_Int32_RefNumProfile_CobolRounding;
    private static readonly MethodRef StoreUnsigned = RuntimeRefs.CobolNum.StoreU;

    /// <summary>The statement that stores <paramref name="sender"/> into <paramref name="target"/>, or false when the MOVE is not this class or a place has no tree.</summary>
    /// <param name="senderFirst">Whether the move keeps the MOVE statement's own order of identification (<c>EmitReceiver</c>'s decision).</param>
    public static bool TryBuild(EmitContext ctx, Place target, BoundOperand sender, bool senderFirst, [NotNullWhen(true)] out EmitStmt? statement)
    {
        statement = null;
        if (ctx.Tree is not { } tree || !IsReceiver(target)) return false;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Move);
        if (!NumericSending.TryOf(tree, sender, out var sent)) return false;
        var stored = Stored(tree, sent, target);
        if (stored is null) return false;
        if (!senderFirst || !(ItemIdentification.IdentifiesAtRunTime(sender) && ItemIdentification.IdentifiesAtRunTime(target)))
            return tree.Places.TryWrite(target, stored, out statement);
        var sending = b.NewLocal("__sending", stored.Type);
        if (!tree.Places.TryWrite(target, b.Load(b.LocalAt(sending)), out var store)) return false;
        statement = b.Block(b.LocalDecl(sending, stored), store);
        return true;
    }

    /// <summary>An elementary fixed-point numeric receiving item whose store is the plain one: not floating-point, not edited, not stored as an image.</summary>
    private static bool IsReceiver(Place target) =>
        target is MemberPlace or DynTablePlace
        && target.Item is { IsGroup: false, StoreAsImage: false }
        && target.Item.OperandPic is { Category: PicCategory.Numeric, IsFloat: false };

    /// <summary>The value <paramref name="target"/> holds after the move: <c>CobolNum.Store</c> of <paramref name="sent"/> at the receiver's profile, truncating (§2023:14.6.8.2 GR4), narrowed to the
    /// receiver's carrier by the store's cast (<c>ArithmeticEmitter.Narrow</c>'s rule, which is the type the receiver's own storage has). Null when the carrier has no store cast.</summary>
    private static EmitExpr? Stored(TreeEmission tree, NumValue sent, Place target)
    {
        var b = tree.Builder;
        var profile = tree.Places.ProfileOf(target.Item);
        var truncation = b.Constant(RuntimeRefs.Types.CobolRounding, (int)CobolRounding.Truncation);
        var call = b.Call(sent.Carrier == NumXCarrier.UnsignedWide ? StoreUnsigned : Store, null, sent.Value, b.Constant(IntType, sent.Scale), profile, truncation);
        return WideIntegerRefs.Narrow(b, call, PlaceTree.ValueTypeOf(target));
    }
}
