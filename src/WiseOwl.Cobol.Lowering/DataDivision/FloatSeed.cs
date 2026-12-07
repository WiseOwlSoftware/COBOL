// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics.CodeAnalysis;
using System.Globalization;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.DataDivision;

/// <summary>
/// ⛔ THE INITIAL VALUE OF AN ELEMENTARY FLOATING-POINT FIELD (COMP-1 / COMP-2 and their kin) AS ONE EMIT-TREE NODE (kb/Work PB6882; plan r2 section 4.2 P2 step 2a, the leaves first). The node form of the
/// float arms of <see cref="ValueInitializer.ElementaryValueSeed"/>: no VALUE and a figurative VALUE are the category's zero (§2023:13.18.63.4 GR4, §2023:8.3.3.6.4 GR3), and a numeric literal is
/// that literal in the carrier's type, <c>float</c> for a short item and <c>double</c> otherwise (§2023:13.18.63.4 GR7), read back as a <see cref="Constant"/> from the one
/// <see cref="ValueInitializer.RawValueAsFloat"/> spelling. It answers null for what it does not own: a decimal-float or other carrier, a quoted literal, an item stored as its character image, a group,
/// an item an OPTIONS INITIALIZE clause fills and a field inside a table element (the occurrence-run emitter compares element texts); the text form stays beside it for those.
/// </summary>
internal static class FloatSeed
{
    /// <summary>The initializer node of <paramref name="item"/> given its VALUE <paramref name="raw"/> (null: none), or false when the item is not this class.</summary>
    public static bool TryBuild(EmitContext ctx, ValueInitializer vals, DataItem item, string? raw, SeedRecipe recipe, Subscripts subs, [NotNullWhen(true)] out EmitExpr? seed)
    {
        seed = null;
        if (ctx.Tree is not { } tree || subs.Count != 0 || item.IsGroup || item.IsDynamicLength || item.StoreAsImage || item.OperandPic is not { } pic
            || pic.Category is not PicCategory.Numeric || !pic.IsFloat) return false;
        if (pic.DefaultInitializer is not ("0f" or "0d")) return false;   // a decimal-float carrier has no literal here
        bool single = pic.DefaultInitializer == "0f";
        object value = single ? (object)0f : 0d;
        if (raw is null)
        {
            // an OPTIONS INITIALIZE fill governs the no-VALUE background (§2023:14.6.2.3.2 action 1): its seed is the text arm's
            if (recipe is SeedRecipe.InitialState && vals.Background.Seed(item, pic) is not null) return false;
        }
        else if (raw.StartsWith('"') || vals.FigurativeFill(raw, pic) is null)
        {
            if (raw.StartsWith('"')) return false;
            string literal = ValueInitializer.RawValueAsFloat(raw, pic);
            string digits = literal[..^1];
            if (!double.TryParse(digits, NumberStyles.Float, CultureInfo.InvariantCulture, out double parsed)) return false;
            // the text arm spells a short item's literal for C#'s float, so the value is rounded from the decimal text itself, not through a double
            value = single ? (object)float.Parse(digits, NumberStyles.Float, CultureInfo.InvariantCulture) : parsed;
        }
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.FloatingData);
        seed = b.Constant(new PrimitiveType(single ? Primitive.Single : Primitive.Double), value);
        return true;
    }
}
