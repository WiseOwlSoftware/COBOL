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
/// ⛔ THE ZERO-LENGTH-ITEM ROUTE OF A MOVE, AS EMIT-TREE NODES (kb/Work PB6894): <c>MoveEmitter.EmitReceiver</c>'s run-time test of §2023:14.9.25.4 GR1, "If identifier-1 is a
/// zero-length item, it is as if literal-1 were specified as a zero-length literal". Whether the sending item is zero-length is a run-time state ("whose length at runtime is zero", §2023:8.5.4), so the
/// statement is <c>if (length == 0) { the substituted figurative's store } else { the statement's own store }</c>, the length read once, before either store.
/// <para>The length is the sending operand's current one: a group's sending value (<see cref="PlaceTree.SendingGroupValue"/>, which narrows an occurs-depending group to its
/// current extent, §2023:13.18.38.4 GR8) or an elementary item's read, each a <c>string</c>'s <c>Length</c>. The two stores are the caller's, each built by its kind's
/// family package. A READ or RETURN INTO current record (§2023:8.5.4 GR5's byte count), a sending value that is not a <c>string</c>, a place with no tree and an arm
/// that has no node keep <c>MoveEmitter</c>'s text, whole.</para>
/// </summary>
internal static class ZeroLengthItemMove
{
    private static readonly PrimitiveType IntType = new(Primitive.Int32);

    /// <summary>The statement that tests <paramref name="sender"/>'s current length and stores <paramref name="zeroArm"/>'s statement when it is zero and
    /// <paramref name="otherArm"/>'s otherwise, or false when the length or either arm has no node.</summary>
    public static bool TryBuild(EmitContext ctx, MoveClassifier.ZeroLengthSender sender, Func<EmitStmt?> zeroArm, Func<EmitStmt?> otherArm,
        [NotNullWhen(true)] out EmitStmt? statement)
    {
        statement = null;
        if (ctx.Tree is not { } tree || sender.CurrentRecord is not null) return false;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Move);
        if (Length(tree, sender.Place) is not { } length || zeroArm() is not { } zero || otherArm() is not { } other) return false;
        statement = b.If(b.Binary(BinaryOp.Equal, length, b.Constant(IntType, 0)), AsBlock(b, zero), AsBlock(b, other));
        return true;
    }

    /// <summary>The current length of the sending place, in its own positions: <c>MoveEmitter.EmitReceiver</c>'s <c>len</c> for a field.</summary>
    private static EmitExpr? Length(TreeEmission tree, Place place)
    {
        EmitExpr? value = place.Item.IsGroup
            ? PlaceTree.TryBuild(() => tree.Places.SendingGroupValue(place), out var group) ? group : null
            : tree.Places.TryRead(place, out var read) ? read : null;
        return value is { Type: PrimitiveType { Kind: Primitive.String } } ? tree.Builder.Call(RuntimeRefs.String.get_Length, value) : null;
    }

    private static Block AsBlock(EmitBuilder b, EmitStmt statement) => statement as Block ?? b.Block(statement);
}
