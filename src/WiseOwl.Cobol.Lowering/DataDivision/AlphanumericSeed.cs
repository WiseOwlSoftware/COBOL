// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics.CodeAnalysis;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.DataDivision;

/// <summary>
/// ⛔ THE INITIAL VALUE OF AN ELEMENTARY ALPHANUMERIC FIELD, AS EMIT-TREE NODES (kb/Work PB6882; plan r2 section 4.2 P2 step 2a, the leaves first). The node form of the arms of
/// <see cref="ValueInitializer.InitializerFrom"/> an alphanumeric item reaches: no VALUE is the category's spaces (§2023:13.18.63.4 GR4's category default, <c>new string(' ', n)</c>), a figurative
/// VALUE fills the item (§2023:8.3.3.6.4 GR3), an <c>ALL literal</c> repeats to the item's width (GR2), and any other literal is stored by the MOVE rules (§2023:13.18.63.4 GR7,
/// <c>CobolString.Store</c>). Each is a node built with <see cref="EmitBuilder"/> and the runtime's <c>RuntimeRefs</c>, a literal a <see cref="Constant"/> and never text.
/// <para>It is asked where a field's initializer is written (<see cref="FieldInitializer"/>) and answers null for what it does not own: a group, a DYNAMIC LENGTH, image-stored or
/// locale-edited item, an item an OPTIONS INITIALIZE clause fills, a unit that has no emit-tree builder, and a field inside a table element, whose initializer texts the occurrence-run
/// emitter compares for equality (a node is not text, so a table's elements keep the text until that emitter is converted). The text form stays beside it for those callers.</para>
/// </summary>
internal static class AlphanumericSeed
{
    private static readonly PrimitiveType StringType = new(Primitive.String);
    private static readonly PrimitiveType CharType = new(Primitive.Char);
    private static readonly PrimitiveType IntType = new(Primitive.Int32);
    private static readonly PrimitiveType BoolType = new(Primitive.Boolean);
    private static readonly CtorRef StringOfFill = new(StringType, [CharType, IntType]);

    /// <summary>The initializer node of <paramref name="item"/> given its VALUE <paramref name="raw"/> (null: none), or false when the item is not this class.</summary>
    public static bool TryBuild(EmitContext ctx, ValueInitializer vals, DataItem item, string? raw, SeedRecipe recipe, Subscripts subs, [NotNullWhen(true)] out EmitExpr? seed)
    {
        seed = null;
        if (ctx.Tree is not { } tree || subs.Count != 0 || item.IsGroup || item.IsDynamicLength || item.StoreAsImage || item.OperandPic is not { } pic
            || pic.Category is not PicCategory.Alphanumeric || pic.LocaleEdit is not null) return false;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.AlphanumericData);
        if (raw is null)
        {
            // an OPTIONS INITIALIZE fill governs the no-VALUE background (§2023:14.6.2.3.2 action 1): its seed is the text arm's
            if (recipe is SeedRecipe.InitialState && vals.Background.Seed(item, pic) is not null) return false;
            seed = Spaces(b, pic.Length);
            return true;
        }
        if (vals.FigurativeFill(raw, pic) is { } fill)
        {
            seed = b.New(StringOfFill, b.Constant(CharType, fill), b.Constant(IntType, pic.Length));
            return true;
        }
        if (ValueInitializer.AllLiteralValue(raw, pic) is { } all)
        {
            seed = b.Constant(StringType, all);
            return true;
        }
        seed = b.Call(RuntimeRefs.CobolString.Store, null, b.Constant(StringType, CobolLiteral.Decode(raw)), b.Constant(IntType, pic.Length), b.Constant(BoolType, false), b.Constant(CharType, ' '));
        return true;
    }

    private static EmitExpr Spaces(EmitBuilder b, int width) => b.New(StringOfFill, b.Constant(CharType, ' '), b.Constant(IntType, width));
}
