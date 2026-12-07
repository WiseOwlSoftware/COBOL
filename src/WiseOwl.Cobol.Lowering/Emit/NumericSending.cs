// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// ⛔ THE TREE TWIN OF <see cref="NumericRenderer"/>'S SENDING READ OF A NUMBER (kb/Work PB6872; DESIGN-emit-tree.md section 4): the <see cref="NumValue"/> a fixed-point numeric DATA ITEM or a fixed-point
/// numeric LITERAL sends, built from <see cref="PlaceTree"/> and the tree's operator references, never from text. It is <c>NumericRenderer.FieldNumCore</c>'s native arms and <c>LiteralNum</c>'s integer arm,
/// stated as nodes; the PB2116 oracle (<c>compare_oracle.py --conversion</c>) holds the Roslyn IL of every program equal to the text's, so the two cannot disagree while the arithmetic and
/// condition renderers still read <see cref="NumX"/>.
/// <para><b>What it builds.</b> A numeric item (category numeric, fixed-point) held in its own native carrier: a <c>long</c>, <c>Int128</c> or <c>ulong</c> on the
/// <see cref="NumXCarrier.Scaled"/> lane (a <c>ulong</c> is lifted to <c>Int128</c> at this one site, as the text lifts it, so that nothing downstream mixes <c>ulong</c> with <c>long</c>), a <c>UInt128</c> on the
/// <see cref="NumXCarrier.UnsignedWide"/> lane (kb/Work R10); and an integer or decimal literal (or ZERO), whose unscaled value is its digits at the scale the literal states (§2023:8.3.3.3.2): a <c>long</c> up to 18 digits, <c>Int128.Parse</c> beyond.</para>
/// <para><b>What it refuses, and who builds it.</b> Each refusal is the unconverted path (the text <see cref="NumericRenderer"/> writes) and never another meaning: a floating-point item or
/// literal (the binary64 lane and the SDIDI: the package that converts a float or standard-decimal consumer states <see cref="NumXCarrier.Binary64"/> and <see cref="NumXCarrier.Sdidi"/> values), a numeric-edited
/// or locale-edited item (de-editing, §2023:14.9.25.4 GR5), an item stored as its character image (the windowed reader, kb/Work PB186), an alphanumeric, national or group sender (the
/// character decode, §2023:14.9.25.4 GR6d), a figurative constant other than ZERO, a
/// function, an expression, and a place <see cref="PlaceTree"/> states no tree for (kb/Work PB6878).</para>
/// </summary>
internal static class NumericSending
{
    private static readonly PrimitiveType Long = new(Primitive.Int64);

    /// <summary>The value <paramref name="sender"/> sends as a number, or false when the shape has no tree (see the class remarks).</summary>
    public static bool TryOf(TreeEmission tree, BoundOperand sender, out NumValue value)
    {
        NumValue? sent = sender switch
        {
            BoundNumericLiteral literal => OfLiteral(tree.Builder, literal.Text),
            // ZERO sent to a numeric receiver is the integer 0 (§2023:8.3.3.6.3 SR1a: where the literal is restricted to a numeric literal, the only figurative constant permitted is ZERO), as NumericRenderer.Visit(BoundFigurative) reads it.
            BoundFigurative { Kind: 'Z' } => OfLiteral(tree.Builder, "0"),
            BoundFieldOperand { Place: MemberPlace or DynTablePlace } field => OfItem(tree, field.Place),
            _ => null,
        };
        value = sent.GetValueOrDefault();
        return sent.HasValue;
    }

    /// <summary>The unscaled value of the fixed-point literal <paramref name="text"/> at the scale it states: a <c>long</c> constant widened to the scaled lane while it has at most 18 digits, <c>Int128.Parse</c> of
    /// its digits up to <c>Int128</c>'s range, and <c>UInt128.Parse</c> beyond it on the unsigned-wide lane: <see cref="EmitText.IntLiteralCore"/>'s one decision, stated as nodes.</summary>
    private static NumValue? OfLiteral(EmitBuilder b, string text)
    {
        if (NumericLiteral.IsFloatingPointForm(text) || !NumericLiteral.TryUnscaledParts(text, out string digits, out int scale)) return null;
        int bound = NumericLiteral.UnscaledDigitBound(digits);
        var (_, unsigned, carrier) = EmitText.IntLiteralCore(digits);
        if (carrier == "long")
        {
            var widened = WideIntegerRefs.Widen(b, b.Constant(Long, long.Parse(digits, System.Globalization.CultureInfo.InvariantCulture)));
            return widened is null ? null : new NumValue(widened, scale, NumXCarrier.Scaled, bound);
        }
        var parse = unsigned ? WideIntegerRefs.ParseUInt128 : WideIntegerRefs.ParseInt128;
        return new NumValue(b.Call(parse, null, b.Constant(new PrimitiveType(Primitive.String), digits)), scale,
            unsigned ? NumXCarrier.UnsignedWide : NumXCarrier.Scaled, bound);
    }

    private static NumValue? OfItem(TreeEmission tree, Place place)
    {
        var item = place.Item;
        if (item is not { IsGroup: false, StoreAsImage: false, FunctionValueSeparator: null }
            || item.Pic is not { Category: PicCategory.Numeric, IsFloat: false, LocaleEdit: null } pic
            || !tree.Places.TryRead(place, out var read))
            return null;
        // The unsigned 16-byte container keeps its full range on its own lane; every other carrier is an integral type of 64 bits or less, or an Int128, that the scaled lane takes (a ulong lifted to an Int128).
        if (pic.IsUnsignedWideBinary)
            return EmitTypeText.Is(read.Type, Primitive.UInt128) ? new NumValue(read, pic.Scale, NumXCarrier.UnsignedWide, pic.UnscaledDigitBound) : null;
        var widened = WideIntegerRefs.Widen(tree.Builder, read);
        return widened is null ? null : new NumValue(widened, pic.Scale, NumXCarrier.Scaled, pic.UnscaledDigitBound);
    }
}
