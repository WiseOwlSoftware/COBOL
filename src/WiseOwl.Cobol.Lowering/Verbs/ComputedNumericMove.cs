// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics.CodeAnalysis;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// The MOVE of a computed numeric sender (an arithmetic expression, a numeric function's value) into a fixed-point numeric receiver, as emit-tree nodes
/// (<see cref="ElementaryMoveConverter.Convert"/>'s numeric arm for a sender <see cref="NumericMove"/> has no data-item or literal form of). The sending value is the number
/// <see cref="NumericRenderer.AsNum"/> renders as a node, on whichever carrier it evaluates (the scaled lane, the unsigned-wide lane, the standard decimal item, binary64), an
/// exact wide intermediate transferred at the receiver's scale without the size check a MOVE never makes (<see cref="NumericRenderer.TransferWide"/>, §2023:14.6.8.2 GR4); the
/// store is <see cref="NumericRenderer.StoreNode"/>, which aligns the value at the receiver's scale with truncation (§2023:14.9.25.4 GR6d.3, §2023:14.6.8.2 GR4) and keeps the
/// receiver's digits, narrowed to the receiver's carrier or encoded as its character image as <see cref="NumericMove.Stored"/> does.
/// <para><b>What it refuses.</b> A receiver that keeps the sending operand's sign into a negative zero (§2023:14.9.25.4 GR6d.2.a,
/// <see cref="SendersSignStore.KeepsSendersSign"/>: a sign-holding character image under a numeric function's value), a receiver that is no native or image-held fixed-point
/// item, and a place with no tree.</para>
/// </summary>
internal static class ComputedNumericMove
{
    /// <summary>The statement that stores the computed <paramref name="sender"/> into <paramref name="target"/>, or false when the MOVE is not this class.</summary>
    /// <param name="ctx">The unit being emitted.</param>
    /// <param name="num">The renderer that computes the sender.</param>
    /// <param name="target">The receiving item.</param>
    /// <param name="sender">The sending operand; only a computed one is of this class.</param>
    /// <param name="senderFirst">Whether the move keeps the MOVE statement's own order of identification (<c>EmitReceiver</c>'s decision).</param>
    /// <param name="statement">The store, null when the answer is false.</param>
    public static bool TryBuild(EmitContext ctx, NumericRenderer num, Place target, BoundOperand sender, bool senderFirst, [NotNullWhen(true)] out EmitStmt? statement)
    {
        statement = null;
        if (ctx.Tree is not { } tree || sender is not BoundComputedOperand) return false;
        if (NumericMove.StoreCarrier(target, out _) is not { } carrier || !tree.Places.TryProfile(target.Item, out var profile)) return false;
        if (SendersSignStore.KeepsSendersSign(sender, target.Item)) return false;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Move);
        int scale = target.Item.OperandPic!.ReceiverScale();
        var value = NumericRenderer.TransferWide(num.AsNum(sender, ReceiverContext.SendingTo(target.Item.Pic), SendingRef.MoveToNumeric, keepWide: true),
            scale, CobolRounding.Truncation, checkedTransfer: false, target.Item.OperandPic!.IsUnsignedWideBinary, target.Item.OperandPic!.NativeBinaryBits);
        var form = tree.Places.CarrierForm(target, NumValue.Narrowed(b, NumericRenderer.StoreNode(value, scale, profile), carrier));
        statement = PlaceIdentification.SenderFirst(b, senderFirst, sender, target, form, form.Type,
            v => tree.Places.TryWrite(target, v, out var store) ? store : null);
        return statement is not null;
    }
}
