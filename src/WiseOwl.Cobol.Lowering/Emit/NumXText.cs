// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// ⛔ THE TEXT DOOR OF A NUMERIC VALUE (DESIGN-emit-tree.md section 7): a value an unconverted producer wrote as C# text (<see cref="IntrinsicRenderer"/>'s results, a statement's snapshot
/// name) enters a <see cref="NumX"/> as an <see cref="UnconvertedExpr"/> typed by the carrier its flags name, and a <see cref="NumX"/> leaves for an unconverted consumer as a hole
/// (<see cref="NumX.Expr"/>). Both directions are the migration hatch of the numeric families: this file is deleted at the switchover with the consumers that need it, and no
/// Converted member of the numeric renderer names it.
/// </summary>
internal static class NumXText
{
    [ThreadStatic] private static EmitBuilder? s_builder;

    private static EmitBuilder Builder => s_builder ??= new EmitBuilder();

    /// <summary>The carrier a text of the flags' lane is declared as: the scaled lane is declared <c>long</c> (a consumer widens it through <c>Int128</c>'s operator, which C# reads as the cast
    /// it was, whatever integer the text is), the SDIDI <c>CobolDec</c>, binary64 <c>double</c>, the unsigned-wide lane <c>UInt128</c>, the wide and exact intermediates their own types.</summary>
    internal static EmitType CarrierType(bool dec, bool real, bool u, bool wide, bool exact) =>
        exact ? RuntimeRefs.Types.CobolExact
        : wide ? RuntimeRefs.Types.CobolWide
        : u ? new PrimitiveType(Primitive.UInt128)
        : dec ? RuntimeRefs.Types.CobolDec
        : real ? new PrimitiveType(Primitive.Double)
        : new PrimitiveType(Primitive.Int64);

    /// <summary>The text <paramref name="text"/> as a node of the carrier the flags name.</summary>
    public static EmitExpr Wrap(string text, bool dec, bool real, bool u, bool wide, bool exact)
    {
        var b = Builder;
        using (b.Family(EmitFamily.IntrinsicFunctions))
            return b.Text(text, CarrierType(dec, real, u, wide, exact));
    }

    /// <summary>The text of a <c>CobolDecWithPrecision</c> value as a node.</summary>
    public static EmitExpr WrapWithPrecision(string text)
    {
        var b = Builder;
        using (b.Family(EmitFamily.IntrinsicFunctions))
            return b.Text(text, RuntimeRefs.Types.CobolDecWithPrecision);
    }

    /// <summary>The builder an unconverted caller's numeric rendering shares when its unit has no emit tree (an object-oriented unit, an interface): its nodes live only as holes of the text
    /// the caller prints.</summary>
    internal static EmitBuilder SharedBuilder => Builder;
}
