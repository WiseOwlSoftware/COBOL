// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE TEXT DOORS OF THE POINTER, CALL, CANCEL AND ACTIVATION FAMILIES (<see cref="EmitFamilies.Doors"/>; DESIGN-emit-tree.md section 5): a read, a store or a character image that
/// only an unconverted renderer (<see cref="PlaceRenderer"/> for a place <see cref="PlaceTree"/> builds no tree for, <see cref="OperandText"/>'s image of an item stored as its image)
/// writes, taking the families' nodes as holes and returning text or the run of statements the text recorded. The tree's nodes carry the calling family, as the statement that
/// reads or stores is that family's; the door itself belongs to no family and dies with those renderers at the switchover.
/// </summary>
internal static class InterProgramDoors
{
    private static readonly PrimitiveType StringType = new(Primitive.String);

    /// <summary>The value at <paramref name="place"/>: <see cref="PlaceTree"/>'s read, or the text <see cref="PlaceRenderer.Read"/> keeps for a place the tree states none for.</summary>
    public static EmitExpr Read(TreeEmission tree, Place place)
    {
        var b = tree.Builder;
        return tree.Places.TryRead(place, out var node) ? node : b.Text(PlaceRenderer.Read(place), tree.Places.StoredType(place));
    }

    /// <summary>The store of <paramref name="value"/> into <paramref name="place"/>: <see cref="PlaceTree"/>'s statement, or the text <see cref="PlaceRenderer.Write"/> keeps.</summary>
    public static ImmutableArray<EmitStmt> Write(CodeWriter w, TreeEmission tree, Place place, EmitExpr value)
    {
        var b = tree.Builder;
        if (tree.Places.TryWrite(place, value, out var node)) return [node];
        return StatementDoor.Capture(w, b, () => w.Line(PlaceRenderer.Write(place, EmitHole.Text(value))));
    }

    /// <summary><see cref="Write"/> as one statement: the tree's store, or the block of the statements the text recorded.</summary>
    public static EmitStmt WriteOne(CodeWriter w, TreeEmission tree, Place place, EmitExpr value)
    {
        var statements = Write(w, tree, place, value);
        return statements is [var one] ? one : tree.Builder.Block(statements);
    }

    /// <summary>A BASED item's data-address pointer <paramref name="field"/>: <see cref="PlaceTree.PointerFieldPlace"/>'s read, or the field's name as text where the tree builds none
    /// (a contained program's GLOBAL based item, whose pointer its container declares; a linkage formal's carrier).</summary>
    public static EmitExpr PointerField(TreeEmission tree, string field)
    {
        var b = tree.Builder;
        return PlaceTree.TryBuild(() => tree.Places.PointerFieldPlace(field), out var place) ? b.Load(place) : b.Text(field, RuntimeRefs.Types.ManagedPointer);
    }

    /// <summary>The store of <paramref name="value"/> into the data-address pointer <paramref name="field"/>: the tree's, or the text assignment where the tree builds no place for it
    /// (<see cref="PointerField"/>).</summary>
    public static EmitStmt StorePointerField(CodeWriter w, TreeEmission tree, string field, EmitExpr value)
    {
        var b = tree.Builder;
        if (PlaceTree.TryBuild(() => tree.Places.PointerFieldPlace(field), out var place)) return b.Do(b.Store(place, value));
        var statements = StatementDoor.Capture(w, b, () => w.Line($"{field} = {EmitHole.Text(value)};"));
        return statements is [var one] ? one : b.Block(statements);
    }

    /// <summary>The characters of an item that names a unit (§2023:8.4.3.12.4 GR1 a, §2023:8.4.3.13.4 GR1 a) where <see cref="PlaceTree"/> builds none: <see cref="OperandText.FieldImage"/>.</summary>
    public static EmitExpr FieldImage(EmitBuilder b, Place name) => b.Text(OperandText.FieldImage(name), StringType);

    /// <summary>A value another family still renders as C# text (a MOVE's record, a group move's sender, a boolean value, an activated element's formal carrier), as a hole
    /// of <paramref name="type"/> in the activation's tree.</summary>
    public static EmitExpr Text(EmitBuilder b, string text, EmitType type) => b.Text(text, type);

    /// <summary>A statement another family still renders as C# text, as the nodes the activation's tree holds.</summary>
    public static EmitStmt TextStatement(CodeWriter w, EmitBuilder b, string line)
    {
        var statements = StatementDoor.Capture(w, b, () => w.Line(line));
        return statements is [var one] ? one : b.Block(statements);
    }

    /// <summary>A writer of the C# text lines another family renders (an identification fragment the place tree does not build, the omitted-RETURNING raise).</summary>
    public static Action<string> Line(CodeWriter w) => w.Line;

    /// <summary>The carrier of a formal of the activated element the activation forwards (§2023:8.8.4.8.4 GR1c): the formal's field, which the activated element's
    /// declaration (<c>ActivatedFormalEmitter</c>) names in text.</summary>
    public static EmitExpr FormalCarrier(EmitBuilder b, string carrierField) => b.Text(carrierField, RuntimeRefs.Types.ManagedPointer);
}
