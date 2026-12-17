// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE DEBUGGING FAMILY'S DOORS, DELETED AT THE SWITCHOVER (kb/Work PB7251; <see cref="EmitFamilies.Doors"/>): the operands of a debugging fire that a producer outside the
/// family still states as C# text, entering the fire's node as the unconverted expression of the type the text has. Each is a shape no <see cref="PlaceTree"/> builds yet: a report
/// counter register's storage image, a native numeric or whole-table item's image, and a position <see cref="PlaceTree"/> refuses. They belong to no family, so the converted
/// <see cref="DebugTriggerEmitter"/> holds no raw text.
/// </summary>
internal static class DebugDoors
{
    private static readonly PrimitiveType Str = new(Primitive.String);
    private static readonly PrimitiveType Long = new(Primitive.Int64);

    /// <summary>The line writer an identification of a place no tree builds falls back to (<see cref="PlaceIdentification.Declare"/>): the statement as text.</summary>
    public static Action<string> Line(EmitContext ctx) => text => ctx.Writer.Line(text);

    /// <summary>A report counter register's storage image (<see cref="StorageImage.OfCounterRegister"/>).</summary>
    public static EmitExpr CounterImage(EmitContext ctx, BoundComputedOperand register, NumericRenderer num) =>
        ctx.NodeBuilder.Text(StorageImage.OfCounterRegister(register, num), Str);

    /// <summary>The storage image of an item <c>GroupMove.FieldImage</c> builds no node for (<see cref="StorageImage.Of"/>).</summary>
    public static EmitExpr ItemImage(EmitContext ctx, Place item) =>
        ctx.NodeBuilder.Text(StorageImage.Of(item, "the DEBUG-CONTENTS of"), Str);

    /// <summary>The storage images of every current occurrence of a whole table, in storage order (<c>CobolTable.AllImage</c>, each level's range read as the walk enters it).</summary>
    public static EmitExpr WholeTableImage(EmitContext ctx, TableAllPlace whole)
    {
        string element = StorageImage.Of(whole.Element.Undecorated, "the DEBUG-CONTENTS of");
        return ctx.NodeBuilder.Text(RuntimeApi.TableAllImage(PlaceRenderer.AllCountLambdas(whole), $"{LocalNames.Of(whole.Indices.Local)} => {element}"), Str);
    }

    /// <summary>The <c>long</c> a position computes, for a position <see cref="PlaceTree.PositionOf"/> refuses (<see cref="PositionRenderer.Render"/>).</summary>
    public static EmitExpr Position(EmitContext ctx, Position position) => ctx.NodeBuilder.Text(PositionRenderer.Render(position), Long);

    /// <summary><paramref name="condition"/>, a condition a text producer (SEARCH) still writes, with the assignment that records phrase <paramref name="index"/> as evaluated in front of it
    /// (<see cref="DebugTriggerEmitter.PhraseFlags.Mark"/>'s text twin).</summary>
    public static string MarkText(DebugTriggerEmitter.PhraseFlags flags, int index, string condition) =>
        flags.FlagOf(index) is { } flag ? $"({flag.Name} = true) && ({condition})" : condition;

    /// <summary>The sections owed before a transfer as the statements of one text line, each a hole of its node, for a RESUME landing a text caller still spells
    /// (<see cref="DispatchState.ResumeTransfer"/>); empty when nothing is owed.</summary>
    public static string OwedText(DebugTriggerEmitter debug) => string.Join(" ", debug.OwedStatements().Select(EmitHole.Text));
}
