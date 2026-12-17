// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE TEXT DOORS OF THE MESSAGING, COMMUNICATION AND TRANSACTION STATEMENTS (<see cref="EmitFamilies.Doors"/>; DESIGN-emit-tree.md section 5): a read or a store that only an
/// unconverted renderer (<see cref="PlaceRenderer"/>'s window and leaf-vector writers, <c>RuntimeApi</c>'s standard-data layout) writes, taking the statement's nodes as holes
/// and returning text or the run of statements the text recorded. It belongs to no family and dies with those renderers at the switchover.
/// </summary>
internal static class MessagingDoors
{
    private static readonly PrimitiveType Text = new(Primitive.String);

    /// <summary>The group <paramref name="text"/>'s storage image in standard data format (<c>CobolStandardData.Image</c>, §1985:IV.4.3.4).</summary>
    public static EmitExpr StandardDataImage(EmitBuilder b, EmitExpr text, IReadOnlyList<ItemLength.StandardPart> layout) =>
        b.Text(RuntimeApi.StandardDataImage(EmitHole.Text(text), layout), Text);

    /// <summary>The elementary item's DISPLAY image <paramref name="text"/> in standard data format characters (<c>CobolStandardData.Characters</c>).</summary>
    public static EmitExpr StandardDataCharacters(EmitBuilder b, EmitExpr text, string profile) =>
        b.Text(RuntimeApi.StandardDataCharacters(EmitHole.Text(text), profile), Text);

    /// <summary>A C# condition an unconverted emitter wrote as text (the answer of <c>SequentialIoEmitter.EmitForeignFileIoCheck</c>).</summary>
    public static EmitExpr Condition(EmitBuilder b, string text) => b.Text(text, new PrimitiveType(Primitive.Boolean));

    private static readonly ArrayType Leaves = new(new PrimitiveType(Primitive.Object));

    /// <summary>The value at <paramref name="place"/>: <see cref="PlaceTree"/>'s read, or the text <see cref="PlaceRenderer.Read"/> keeps for a place the tree states none for.</summary>
    public static EmitExpr Read(TreeEmission tree, Place place)
    {
        var b = tree.Builder;
        using var scope = b.Family(EmitFamily.PlaceAccess);
        return tree.Places.TryRead(place, out var node) ? node : b.Text(PlaceRenderer.Read(place), tree.Places.StoredType(place));
    }

    /// <summary>The store of <paramref name="value"/> into <paramref name="place"/>: <see cref="PlaceTree"/>'s statement, or the text <see cref="PlaceRenderer.Write"/> keeps.</summary>
    public static ImmutableArray<EmitStmt> Write(CodeWriter w, TreeEmission tree, Place place, EmitExpr value)
    {
        var b = tree.Builder;
        using (b.Family(EmitFamily.PlaceAccess))
            if (tree.Places.TryWrite(place, value, out var node)) return [node];
        return StatementDoor.Capture(w, b, () => w.Line(PlaceRenderer.Write(place, EmitHole.Text(value))));
    }

    /// <summary>The leaf vector of the group <paramref name="group"/> (<see cref="PlaceRenderer.GroupLeaves"/>).</summary>
    public static EmitExpr GroupLeaves(TreeEmission tree, Place group) => tree.Builder.Text(PlaceRenderer.GroupLeaves(group), Leaves);

    /// <summary>The leaf vector of a group whose image was just written, tags decoded (<see cref="PlaceRenderer.ImagedGroupLeaves"/>).</summary>
    public static EmitExpr ImagedGroupLeaves(EmitBuilder b, Place group) => b.Text(PlaceRenderer.ImagedGroupLeaves(group), Leaves);

    /// <summary>The store of the leaf vector <paramref name="leaves"/> into the group <paramref name="group"/> (<see cref="PlaceRenderer.WriteGroupLeaves"/>).</summary>
    public static ImmutableArray<EmitStmt> WriteGroupLeaves(CodeWriter w, TreeEmission tree, Place group, EmitExpr leaves) =>
        StatementDoor.Capture(w, tree.Builder, () => w.Line(PlaceRenderer.WriteGroupLeaves(group, EmitHole.Text(leaves))));

    /// <summary>The character image of <paramref name="place"/>'s storage (<see cref="StorageImage.Of"/>), the tree's where it builds.</summary>
    public static EmitExpr StorageImage(TreeEmission tree, Place place, string context, bool transfer)
    {
        var b = tree.Builder;
        using var scope = b.Family(EmitFamily.FileInputOutput);
        return PlaceTree.TryBuild(() => tree.Places.StorageImage(place, transfer), out var image)
            ? image
            : b.Text(Emit.StorageImage.Of(place, context, transfer), Text);
    }

    /// <summary>The extent table beside a transferred record image (<see cref="RecordAreaImage.Extents"/>), or null when the record has none.</summary>
    public static EmitExpr? Extents(EmitBuilder b, Place record) =>
        RecordAreaImage.Extents(record, transfer: true) is { } text ? b.Text(text, RuntimeRefs.Types.RecordExtents) : null;

    /// <summary>The interval of CONTINUE AFTER and RECEIVE ... WITH WAIT as the <c>long</c> the runtime takes (<see cref="StatementEmitter.IntervalCall"/>).</summary>
    public static EmitExpr Interval(EmitBuilder b, NumX seconds) => b.Text(StatementEmitter.IntervalCall(seconds), new PrimitiveType(Primitive.Int64));

    /// <summary><c>if (nullable is { } designation) { body }</c> over a <c>Nullable&lt;T&gt;</c> value: the tree states no pattern test of a value type (<c>EmitBodyChecker</c> holds a property
    /// pattern to a reference), so the compiler's own lowering of the test stays the text it was until the tree and the IL printers state it.</summary>
    public static ImmutableArray<EmitStmt> WhenPresent(CodeWriter w, EmitBuilder b, EmitExpr nullable, Local designation, ImmutableArray<EmitStmt> body) =>
        StatementDoor.Capture(w, b, () =>
        {
            using (w.Block($"if ({EmitHole.Text(nullable)} is {{ }} {designation.Name})"))
                foreach (var statement in body) w.Node(statement);
        });

    /// <summary>The name of a local an unconverted emitter declared, as an <c>int</c> read.</summary>
    public static EmitExpr Number(EmitBuilder b, string local) => b.Text(local, new PrimitiveType(Primitive.Int32));
}
