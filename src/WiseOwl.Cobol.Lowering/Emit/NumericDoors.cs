// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// ⛔ THE TEXT DOORS OF THE NUMERIC RENDERER (DESIGN-emit-tree.md section 7): the few values the renderer reads from emitters that are not converted yet (a place's read, a
/// position's rendering, a report counter, a local's name, a file's connector key) enter its nodes here as text typed by what the value is. Each door is one line over the owner's
/// text API and dies with it: the numeric renderer's own members name none of this file's text, so the family is Converted and the door is the owner's to close (the place
/// files' conversion replaces <see cref="PlaceRead"/> by <see cref="PlaceTree.TryRead"/>, the report writer's <see cref="ReportCounter"/>, and so on).
/// </summary>
internal static class NumericDoors
{
    private static readonly PrimitiveType Long = new(Primitive.Int64);
    private static readonly PrimitiveType Str = new(Primitive.String);
    private static readonly ByRefType ProfileType = new(RuntimeRefs.Types.NumProfile, EmitRefKind.In);

    /// <summary><paramref name="text"/> as an expression of <paramref name="type"/>.</summary>
    public static EmitExpr Text(string text, EmitType type)
    {
        var b = NumXText.SharedBuilder;
        using (b.Family(EmitFamily.NumericExpressions))
            return b.Text(text, type);
    }

    /// <summary>A place's read, of the type its item's carrier has (<paramref name="type"/> for a place whose read is not its carrier's: a windowed item's image string).</summary>
    public static EmitExpr PlaceRead(Place p, EmitType? type = null) => Text(PlaceRenderer.Read(p), type ?? CarrierTypes.Of(p.Item.Carrier));

    /// <summary>A place's read, a string (an image, a reference-modified slice, an alphanumeric item's characters).</summary>
    public static EmitExpr PlaceImage(Place p) => Text(PlaceRenderer.Read(p), Str);

    /// <summary>The current count of an OCCURS DEPENDING subject, the <c>Occurrence</c> a table extent reads.</summary>
    public static EmitExpr OdoCount(Place depending) => Text(PlaceRenderer.CountRead(depending), RuntimeRefs.Types.Occurrence);

    /// <summary>The group item's image a numeric use of it decodes (<see cref="PlaceRenderer.VarGroupOperandImage"/>), or null for a fixed-length one.</summary>
    public static EmitExpr? VarGroupImage(Place p) => PlaceRenderer.VarGroupOperandImage(p, "numeric use of group item") is { } image ? Text(image, Str) : null;

    /// <summary>The group item's image a numeric use of it decodes (<see cref="PlaceRenderer.SendingGroupValue"/>).</summary>
    public static EmitExpr GroupImage(Place p) => Text(PlaceRenderer.SendingGroupValue(p, "numeric use of group item", transfer: true), Str);

    /// <summary>The numeric profile named <paramref name="name"/> (<c>_P_n</c>), passed by <c>in</c> reference.</summary>
    public static EmitExpr Profile(string name) =>
        // a profile written as a bare hole of the profile VALUE (a profile another file builds in place, an object initializer) is no by-reference argument: it goes as the text
        // of an in argument, which C# allows for a value
        EmitHole.TryExpression(name, out var node) && node.Type is not ByRefType ? Text($"({name})", ProfileType) : Text(name, ProfileType);

    /// <summary>The numeric profile of <paramref name="item"/>: the tree's own reference where the unit has one, else its name.</summary>
    public static EmitExpr Profile(EmitContext? ctx, DataItem item) =>
        ctx?.Tree is { } tree && tree.Places.TryProfile(item, out var profile) ? profile : Profile(item.ProfileName);

    /// <summary>An index's 1-based occurrence number, the index field.</summary>
    public static EmitExpr Index(EmitContext ctx, string field)
    {
        if (ctx.Tree is not { } tree) return Text(field, Long);
        using var scope = tree.Builder.Family(EmitFamily.NumericExpressions);
        return tree.Builder.Load(tree.Places.IndexCellPlace(field));
    }

    /// <summary>A report's LINE-COUNTER or PAGE-COUNTER.</summary>
    public static EmitExpr ReportCounter(int reportIndex, int depth, bool isPage) => Text(RuntimeApi.ReportCounterRead(reportIndex, depth, isPage), Long);

    /// <summary>A report VARYING counter's compose-local integer.</summary>
    public static EmitExpr Local(string name, EmitType type) => Text(name, type);

    /// <summary>A position's value (§2023:8.4.3.3.4), a long.</summary>
    public static EmitExpr Position(EmitContext ctx, Position p)
    {
        if (ctx.Tree is { } tree)
        {
            using var scope = tree.Builder.Family(EmitFamily.NumericExpressions);
            if (PlaceTree.TryBuild(() => tree.Places.LongPositionOf(p), out var node)) return node;
        }
        return Text(PositionRenderer.Render(p), Long);
    }

    /// <summary>The connector key of a file (<see cref="EmitText.FileKeyExpr"/>).</summary>
    public static EmitExpr FileKey(FileModel f) => Text(EmitText.FileKeyExpr(f), Str);

    /// <summary>A based entry's pointer test, <c>(p is null || p.IsNull)</c>, over the address text.</summary>
    public static EmitExpr PointerIsNull(string address) => Text(RuntimeApi.PtrIsNull(address), new PrimitiveType(Primitive.Boolean));

    /// <summary>The characters of the current record area an alphanumeric read decodes.</summary>
    public static EmitExpr CurrentRecord(BoundCurrentRecord n) => Text(RecordAreaImage.CurrentRecord(n), Str);

    /// <summary>The characters of an operand an alphanumeric read decodes (<see cref="OperandText.AsString"/>).</summary>
    public static EmitExpr OperandString(BoundOperand operand, NumericRenderer num) => Text(OperandText.AsString(operand, num), Str);
}
