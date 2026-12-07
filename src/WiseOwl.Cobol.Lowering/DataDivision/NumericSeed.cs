// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics.CodeAnalysis;
using System.Globalization;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.DataDivision;

/// <summary>
/// ⛔ THE INITIAL VALUE OF AN ELEMENTARY NUMERIC FIELD HELD AS A NATIVE <c>long</c>, AS ONE EMIT-TREE NODE (kb/Work PB6882; plan r2 section 4.2 P2 step 2a, the leaves first). The node form of the
/// numeric arm of <see cref="ValueInitializer.ElementaryValueSeed"/>: no VALUE is the category's zero (§2023:13.18.63.4 GR4), a figurative VALUE is the category baseline, zero (§2023:8.3.3.6.4 GR3),
/// and a numeric literal is the unscaled value at the item's scale (§2023:13.18.63.4 GR7, the MOVE rules; a PICTURE-P item drops the assumed-zero positions). The value is the one
/// <see cref="EmitText.UnscaledAtScale"/> computes, read back as a <see cref="Constant"/> of <c>long</c>, so there is one rule for it.
/// <para>It answers null for what it does not own, and the text form stays beside it for those callers: a float, a wide (more than 18 digits) or unsigned-binary carrier, an item stored as its character image,
/// a group, a DYNAMIC LENGTH item, an item an OPTIONS INITIALIZE clause fills, a field inside a table element (the occurrence-run emitter compares texts) and a unit with no emit-tree builder.</para>
/// </summary>
internal static class NumericSeed
{
    private static readonly PrimitiveType LongType = new(Primitive.Int64);

    /// <summary>The initializer node of <paramref name="item"/> given its VALUE <paramref name="raw"/> (null: none), or false when the item is not this class.</summary>
    public static bool TryBuild(EmitContext ctx, ValueInitializer vals, DataItem item, string? raw, SeedRecipe recipe, Subscripts subs, [NotNullWhen(true)] out EmitExpr? seed)
    {
        seed = null;
        if (ctx.Tree is not { } tree || subs.Count != 0 || item.IsGroup || item.IsDynamicLength || item.StoreAsImage || item.OperandPic is not { } pic
            || pic.Category is not PicCategory.Numeric || pic.IsFloat || pic.IsUnsignedWideBinary || pic.IsUnsignedLongBinary || pic.Digits > 18) return false;
        long value = 0;
        if (raw is null)
        {
            // an OPTIONS INITIALIZE fill governs the no-VALUE background (§2023:14.6.2.3.2 action 1): its seed is the text arm's
            if (recipe is SeedRecipe.InitialState && vals.Background.Seed(item, pic) is not null) return false;
        }
        else if (raw.StartsWith('"') || vals.FigurativeFill(raw, pic) is null)
        {
            string text = EmitText.UnscaledAtScale(raw.StartsWith('"') ? CobolLiteral.Decode(raw) : raw, pic.Scale);
            if (!text.EndsWith('L') || !long.TryParse(text.AsSpan(0, text.Length - 1), NumberStyles.AllowLeadingSign, CultureInfo.InvariantCulture, out value)) return false;
        }
        var b = tree.Builder;
        using var family = b.Family(pic.Usage is Usage.Display ? EmitFamily.ZonedIntegerData : EmitFamily.BinaryPackedData);
        seed = b.Constant(LongType, value);
        return true;
    }
}
