// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE ZERO-LENGTH-ITEM ROUTE OF A MOVE (kb/Work PB6894): <c>MoveEmitter.EmitReceiver</c>'s run-time test of §2023:14.9.25.4 GR1, "If identifier-1 is a zero-length item, it
/// is as if literal-1 were specified as a zero-length literal". Whether the sending item is zero-length is a run-time state ("whose length at runtime is zero", §2023:8.5.4),
/// so the statement is <c>if (length == 0) { the substituted figurative's store } else { the statement's own store }</c>, the length read once, before either store.
/// <para>The length is the sending operand's current one: a READ or RETURN INTO record's byte count (§2023:8.5.4 GR5, §2023:13.18.43.4 GR16), a group's sending value
/// (<see cref="PlaceTree.SendingGroupValue"/>, which narrows an occurs-depending group to its current extent, §2023:13.18.38.4 GR8) or an elementary item's read, each a
/// <c>string</c>'s <c>Length</c>. The two stores are the caller's, each built by its kind's family package.</para>
/// </summary>
internal static class ZeroLengthItemMove
{
    private static readonly PrimitiveType IntType = new(Primitive.Int32);

    /// <summary>The statement that tests <paramref name="sender"/>'s current length and stores <paramref name="zeroArm"/>'s statement when it is zero and
    /// <paramref name="otherArm"/>'s otherwise; the length is built first, then the zero arm, then the other.</summary>
    public static EmitStmt Build(EmitContext ctx, OperandCharacters chars, MoveClassifier.ZeroLengthSender sender, Func<EmitStmt> zeroArm, Func<EmitStmt> otherArm)
    {
        var tree = ctx.RequiredTree("ZeroLengthItemMove");
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Move);
        var length = sender.CurrentRecord is { } record ? chars.CurrentRecordLength(record) : Length(tree, sender.Place);
        var zero = zeroArm();
        var other = otherArm();
        return b.If(b.Binary(BinaryOp.Equal, length, b.Constant(IntType, 0)), AsBlock(b, zero), AsBlock(b, other));
    }

    /// <summary>The current length of the sending place, in its own positions: a group's sending value's or an elementary item's read's <c>Length</c>.</summary>
    private static EmitExpr Length(TreeEmission tree, Place place)
    {
        var value = place.Item.IsGroup ? tree.Places.SendingGroupValue(place, "zero-length-item test of") : tree.Places.Read(place);
        return value is { Type: PrimitiveType { Kind: Primitive.String } } ? tree.Builder.Call(RuntimeRefs.String.get_Length, value)
            : throw new InvalidOperationException($"the zero-length-item test of '{place.Item.CobolName}', whose sending value is a {EmitTypeText.Format(value.Type)}: "
                + "a zero-length item (§2023:8.5.4) is a dynamic-length item, an occurs-depending group or a record, whose value is its characters");
    }

    private static Block AsBlock(EmitBuilder b, EmitStmt statement) => statement as Block ?? b.Block(statement);
}
