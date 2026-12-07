// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// ⛔ A NUMERIC VALUE AS A TREE (kb/Work PB6872; the plan's P1a): the typed twin of <see cref="NumX"/> a converted family carries instead of C# text. <see cref="NumX"/> holds <c>Expr</c> as a
/// string and states its carrier by a set of flags the text consumers read; a <see cref="NumValue"/> holds the expression as nodes and its carrier is <see cref="Carrier"/>, whose type the
/// expression has, so a consumer cannot hand a <c>UInt128</c> to an <c>Int128</c> store: the constructor refuses it.
/// <para><b>The lanes it states today.</b> <see cref="NumXCarrier.Scaled"/> (an <c>Int128</c> unscaled value at <see cref="Scale"/>), <see cref="NumXCarrier.UnsignedWide"/> (a <c>UInt128</c> one, the full
/// container of a 16-byte unsigned COMP-5 item, kb/Work R10), and the two carriers a family adds with its first consumer (<see cref="NumXCarrier.Sdidi"/>, <c>CobolDec</c>;
/// <see cref="NumXCarrier.Binary64"/>, <c>double</c>). The exact intermediates (<see cref="NumX.Wide"/>, <see cref="NumX.Exact"/>) are settled inside <c>NumericRenderer</c> and are no carrier, so they
/// have no <see cref="NumValue"/> yet: the package that converts an arithmetic statement or a function gives each its lane.</para>
/// </summary>
internal readonly record struct NumValue
{
    /// <param name="value">The unscaled value, typed <see cref="TypeOf"/>(<paramref name="carrier"/>).</param>
    /// <param name="scale">The fraction digits of <paramref name="value"/> (a negative scale is a PICTURE-P item's).</param>
    /// <param name="carrier">The lane <paramref name="value"/> is on.</param>
    /// <param name="digits">The most decimal digits the unscaled value can have (<see cref="NumX.Digits"/>); 0 where no producer knows it.</param>
    public NumValue(EmitExpr value, int scale, NumXCarrier carrier, int digits = 0)
    {
        if (!EmitTypeText.Same(value.Type, TypeOf(carrier)))
            throw new InvalidOperationException($"a {carrier} numeric value is a {EmitTypeText.Format(TypeOf(carrier))}, not the {EmitTypeText.Format(value.Type)} it was given");
        Value = value;
        Scale = scale;
        Carrier = carrier;
        Digits = digits;
    }

    /// <summary>The unscaled value, typed <see cref="TypeOf"/>(<see cref="Carrier"/>).</summary>
    public EmitExpr Value { get; }

    /// <summary>The fraction digits of <see cref="Value"/>.</summary>
    public int Scale { get; }

    /// <summary>The lane <see cref="Value"/> is on.</summary>
    public NumXCarrier Carrier { get; }

    /// <summary>The most decimal digits the unscaled value can have, or 0 when unknown.</summary>
    public int Digits { get; }

    /// <summary>The type an expression on <paramref name="carrier"/> has: the one <see cref="EmitType"/> the lane of <see cref="NumX.Carrier"/> names.</summary>
    public static EmitType TypeOf(NumXCarrier carrier) => carrier switch
    {
        NumXCarrier.Scaled => new PrimitiveType(Primitive.Int128),
        NumXCarrier.UnsignedWide => new PrimitiveType(Primitive.UInt128),
        NumXCarrier.Sdidi => RuntimeRefs.Types.CobolDec,
        NumXCarrier.Binary64 => new PrimitiveType(Primitive.Double),
        _ => throw new InvalidOperationException($"no tree type for the {carrier} carrier"),
    };
}
