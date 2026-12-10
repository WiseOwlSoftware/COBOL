// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics.CodeAnalysis;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE MOVE OF A FIXED-POINT NUMERIC VALUE TO AN ELEMENTARY NUMERIC RECEIVER WITH A NATIVE CARRIER, AS EMIT-TREE NODES (kb/Work PB6872; the plan's P1a; DESIGN-emit-tree.md
/// section 4). The statement is one assignment of <c>CobolNum.Store(unscaled, scale, profile, Truncation)</c>: a numeric sender's value (§2023:14.9.25.4 GR6d.2) aligned by
/// decimal point with zero fill or truncation on either end, as GR6d's closing paragraph sends to 14.6.8 (§2023:14.6.8.2 GR4), narrowed to the receiver's carrier
/// (<see cref="ArithmeticEmitter.NarrowingOf"/>), built from <see cref="PlaceTree"/> for every place and <c>RuntimeRefs</c> for every member, with no hole and no text of its
/// own. It is <c>MoveEmitter.ConvertSource</c>'s numeric arm for these operands, as nodes.
/// <para><b>What it converts.</b> A receiver that is an elementary numeric data item of a fixed-point picture held in a native carrier (<c>long</c> up to 18 digits,
/// <c>Int128</c> past them, <c>ulong</c> for an unsigned 8-byte binary item; not floating-point, not stored as its character image, not an unsigned 16-byte binary item),
/// and a sender that is a numeric data item of the same kind, a fixed-point numeric literal, or a fill that sends a number (§2023:14.9.25.4 GR6d.3.b: a digit-only <c>ALL literal</c>
/// or a figurative constant whose character is a digit; <c>MoveEmitter.FillNumber</c> decides it once for both paths), the figurative constant ZERO, or an alphanumeric or
/// national literal or elementary item held in its own carrier, read as an unsigned integer (§2023:14.9.25.4 GR6d.3; kb/Work PB6886). Also GR6c's same-usage copy between two
/// floating-point items held in their native carriers (<see cref="SameUsageFloat"/>), and a numeric-edited receiver edited by its fixed-point mask (<see cref="Edited"/>) from a
/// fixed-point literal, ZERO or a native fixed-point item (kb/Work PB6886). Every other numeric MOVE keeps <see cref="MoveEmitter"/>'s text, and kb/Work PB6886
/// states why for each shape: a refusal is the unconverted path and never another meaning.</para>
/// <para><b>Order.</b> §2023:14.9.25.4 GR1 identifies the sending operand before the receiving one; when both identify at run time the stored value is evaluated into a
/// local first, as <see cref="PlaceIdentification.SenderFirst"/> writes it, and otherwise the order is unobservable.</para>
/// </summary>
internal static class NumericMove
{
    private static readonly PrimitiveType Long = new(Primitive.Int64);
    private static readonly PrimitiveType Wide = new(Primitive.Int128);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly MethodRef Store = RuntimeRefs.CobolNum.Store_Int128_Int32_RefNumProfile_CobolRounding;
    private static readonly MethodRef DigitMagnitude = RuntimeRefs.CobolNum.DigitMagnitude_String;
    private static readonly PrimitiveType ULong = new(Primitive.UInt64);
    private static readonly PrimitiveType Text = new(Primitive.String);
    private static readonly MethodRef ParseWide = RuntimeRefs.Int128.Parse;
    private static readonly MethodRef FromAlphanumericSending = RuntimeRefs.CobolNum.FromAlphanumericSending;
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly MethodRef EditFormat = RuntimeRefs.CobolEdit.Format;

    /// <summary>The positions of <c>CobolEdit.Format</c>'s <c>currency</c> and <c>edits</c> parameters (value, valueScale, picture, blankWhenZero, currency, commaMode, edits,
    /// currencyString).</summary>
    private const int EditCurrencyParameter = 4, EditRulesParameter = 6;

    /// <summary>The statement that stores <paramref name="sender"/> into <paramref name="target"/>, or false when the MOVE is not this class or a place has no tree.</summary>
    /// <param name="senderFirst">Whether the move keeps the MOVE statement's own order of identification (<c>EmitReceiver</c>'s decision).</param>
    public static bool TryBuild(EmitContext ctx, Place target, BoundOperand sender, bool senderFirst, [NotNullWhen(true)] out EmitStmt? statement)
    {
        statement = null;
        if (ctx.Tree is not { } tree) return false;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Move);
        if (SameUsageFloat(target, sender) is var (from, floatCarrier))
        {
            if (!tree.Places.TryRead(from, out var content) || content.Type is not PrimitiveType { Kind: var kind } || kind != floatCarrier.Kind) return false;
            statement = PlaceIdentification.SenderFirst(b, senderFirst, sender, target, content, floatCarrier,
                v => tree.Places.TryWrite(target, v, out var store) ? store : null);
            return statement is not null;
        }
        if (FloatReceiverCarrier(target) is { } floatReceiver)
        {
            if (FixedPointSender(ctx, b, tree.Places, sender, target.Item) is not { } fixedPoint || FloatOf(b, fixedPoint, sender, floatReceiver) is not { } converted) return false;
            statement = PlaceIdentification.SenderFirst(b, senderFirst, sender, target, converted, floatReceiver,
                v => tree.Places.TryWrite(target, v, out var store) ? store : null);
            return statement is not null;
        }
        if (IsMaskEditedReceiver(target))
        {
            if (FixedPointSender(ctx, b, tree.Places, sender, target.Item) is not { } edited) return false;
            statement = PlaceIdentification.SenderFirst(b, senderFirst, sender, target, Edited(b, edited, target.Item), Text,
                v => tree.Places.TryWrite(target, v, out var store) ? store : null);
            return statement is not null;
        }
        if (ReceiverCarrier(target) is not { } carrier) return false;
        if (Sent(ctx, b, tree.Places, sender, target.Item) is not { } value || !tree.Places.TryProfile(target.Item, out var profile)) return false;
        statement = PlaceIdentification.SenderFirst(b, senderFirst, sender, target, Stored(b, value, profile, carrier), carrier,
            v => tree.Places.TryWrite(target, v, out var store) ? store : null);
        return statement is not null;
    }

    /// <summary>⛔ §2023:14.9.25.4 GR6c's SAME-USAGE COPY: "When the receiving data item is described with the same usage specification as the sending operand, the data in
    /// the sending operand is transferred to the receiving data item without change". Between two floating-point items of one usage held in their native carriers
    /// (<c>float</c> or <c>double</c>), the receiver takes the sender's content on its own carrier, with no widening that would quiet a signaling NaN
    /// (<c>MoveEmitter.ConvertSource</c>'s same-usage arm, <c>NumericRenderer.FloatCarrierRead</c> of a native item). The sender's place and the carrier, or null: an
    /// item stored as its image (an endianness re-encoding, a window) and a read the §2023:14.6.13.2 GR3 rule would check keep the text.</summary>
    private static (Place From, PrimitiveType Carrier)? SameUsageFloat(Place target, BoundOperand sender) =>
        target is MemberPlace or DynTablePlace
        && target.Item is { IsGroup: false, StoreAsImage: false, Pic: { IsFloat: true } receiving }
        && sender is BoundFieldOperand { Place: MemberPlace or DynTablePlace } field
        && field.Place.Item is { IsGroup: false, StoreAsImage: false, Pic: { IsFloat: true } sending }
        && sending.Usage == receiving.Usage
        && !SendingRef.SameUsageMove.FloatChecked(sending)
        && CarrierTypes.Of(target.Item.Carrier) is PrimitiveType { Kind: Primitive.Single or Primitive.Double } carrier
            ? (field.Place, carrier)
            : null;

    /// <summary>The carrier of a floating-point receiver held in its native carrier (<c>float</c> or <c>double</c>), which <c>MoveEmitter.ConvertSource</c>'s floating-point
    /// arm stores into from a fixed-point sender (<see cref="FloatOf"/>); null for any other receiver, and for one stored as its image (its IEEE window bytes,
    /// <c>NumericRenderer.StorageFormOf</c>).</summary>
    private static PrimitiveType? FloatReceiverCarrier(Place target) =>
        target is MemberPlace or DynTablePlace
        && target.Item is { IsGroup: false, StoreAsImage: false, Pic.IsFloat: true }
        && CarrierTypes.Of(target.Item.Carrier) is PrimitiveType { Kind: Primitive.Single or Primitive.Double } carrier
            ? carrier
            : null;

    /// <summary>⛔ A FIXED-POINT VALUE STORED INTO A FLOATING-POINT RECEIVER (§2023:14.9.25.4 GR6d: the sending operand's algebraic value transferred into the receiving
    /// item as §2023:14.6.8 defines; and §2023:14.9.25.4 GR6d.4 for a receiver "described with a standard floating-point usage"), <c>MoveEmitter.ConvertSource</c>'s floating-point arm for a
    /// fixed-point sender, as nodes. A binary64 receiver takes the value through
    /// <c>NumericRenderer.Real</c>'s scaled arm: an integer (scale 0) carrier converted by C#'s numeric conversion of a <c>long</c> or <c>ulong</c>, or by
    /// <c>Int128</c>'s explicit operator to <c>double</c>, and otherwise
    /// <c>CobolFloat.ScaledToDouble(unscaled, scale)</c>, the correctly rounded conversion (kb/Work PB115). A binary32 receiver takes it in ONE rounding,
    /// <c>CobolFloat.ScaledToSingle</c>, never a binary64 narrowed (kb/Work PB1110), checked by <c>CobolFloat.StoreScaledSingleChecked</c>, whose infinite result is
    /// GR6d.4.a's EC-DATA-OVERFLOW. No fixed-point value exceeds binary64, so the binary64 store is unchecked, as the text's is. Null, and the text kept, for a literal past
    /// 18 digits (the text renders it on the wide lane, <c>NumericRenderer.LiteralNum</c>).</summary>
    private static EmitExpr? FloatOf(EmitBuilder b, NumValue value, BoundOperand sender, PrimitiveType carrier)
    {
        if (sender is BoundNumericLiteral && value.Unscaled.Type is not PrimitiveType { Kind: Primitive.Int64 }) return null;
        if (carrier.Kind == Primitive.Single)
            return NumValue.Widened(b, value.Unscaled) is { } wide
                ? b.Call(RuntimeRefs.CobolFloat.StoreScaledSingleChecked, null, b.Call(RuntimeRefs.CobolFloat.ScaledToSingle, null, wide, b.Constant(Int, value.Scale)))
                : null;
        EmitExpr? real = value.Scale == 0
            ? value.Unscaled.Type switch
            {
                PrimitiveType { Kind: Primitive.Int64 or Primitive.UInt64 } => b.Convert(value.Unscaled, carrier, ConversionKind.NumericWiden),
                PrimitiveType { Kind: Primitive.Int128 } => b.Convert(value.Unscaled, carrier, ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Explicit_Int128_Returns_Double),
                _ => null,
            }
            : NumValue.Widened(b, value.Unscaled) is { } unscaled ? b.Call(RuntimeRefs.CobolFloat.ScaledToDouble, null, unscaled, b.Constant(Int, value.Scale)) : null;
        // The text casts the value to the receiver's type, `(double)(…)`, and C# keeps an explicit cast of a binary64 value as a precision narrowing (conv.r8), so the
        // tree states the same explicit identity conversion.
        return real is null ? null : b.Convert(real, carrier, ConversionKind.Identity);
    }

    /// <summary>A numeric-edited receiver edited by its fixed-point mask (<c>RuntimeApi.EditFormatFor</c>'s <c>CobolEdit.Format</c> arm): an elementary item held in its own string
    /// field, not floating-point edited (<c>FormatFloatStore</c>), not LOCALE edited (<c>CobolLocaleEdit</c>), and with no PICTURE EDITING rules (their
    /// <c>EditRule[]</c> argument has no node form yet, kb/Work PB6886).</summary>
    private static bool IsMaskEditedReceiver(Place target) =>
        target is MemberPlace or DynTablePlace
        && target.Item is { IsGroup: false, StoreAsImage: false, IsDynamicLength: false, IsAnyLength: false,
            Pic: { Category: PicCategory.NumericEdited, IsFloatEdited: false, LocaleEdit: null, EditMask: not null } pic }
        && pic.EditingRules is null or { Count: 0 };

    /// <summary>The sending value a mask-edited receiver edits (§2023:14.9.25.4 GR6) and a floating-point receiver converts (GR6d.4), the scaled value
    /// <c>NumericRenderer.AsNum</c> gives <c>MoveEmitter.ConvertSource</c>'s numeric-edited and floating-point arms: <see cref="Sent"/>'s value of a fixed-point numeric literal,
    /// the figurative constant ZERO, or a fixed-point numeric item held in its native carrier. Null for every other sender: a fill that sends a number (the text's
    /// <c>MoveEmitter.AllLiteralNumber</c> digits), an alphanumeric sender (the text's character move or <c>AlnumNum</c>), a computed or floating-point value, an edited or
    /// image-stored item, and a place with no tree.</summary>
    private static NumValue? FixedPointSender(EmitContext ctx, EmitBuilder b, PlaceTree places, BoundOperand sender, DataItem target) =>
        sender is BoundNumericLiteral or BoundFigurative { Kind: 'Z' }
            or BoundFieldOperand { Place: MemberPlace or DynTablePlace, Place.Item.Pic.Category: PicCategory.Numeric }
        && MoveEmitter.FillNumber(ctx, sender, target) is null
            ? Sent(ctx, b, places, sender, target)
            : null;

    /// <summary>⛔ THE FIXED-POINT MASK EDIT OF A MOVE (§2023:14.9.25.4 GR6, "along with any editing specified for, or de-editing implied by, the receiving data item"):
    /// <c>CobolEdit.Format</c> of the sender's unscaled value at its own scale, whose "further alignment, zero fill or truncation, and transfer of digits take place as described
    /// in … 13.18.40" (§2023:14.6.8.2 GR5), with the receiver's editing configuration as the typed facts the text writes as <c>ArithmeticEmitter.BwzFlag</c> and
    /// <c>EmitContext.EditCfg</c>: BLANK WHEN ZERO (§2023:13.18.8.4 GR1), DECIMAL-POINT IS COMMA (§2023:12.3.7.4 GR14) and the item's currency string (§2023:12.3.7.4 GR13).
    /// The currency symbol takes the parameter's default, as the text leaves it to C#.</summary>
    private static EmitExpr Edited(EmitBuilder b, NumValue value, DataItem target)
    {
        var pic = target.Pic!;
        var unscaled = NumValue.Widened(b, value.Unscaled) ?? value.Unscaled;
        return b.Call(EditFormat, null, unscaled, b.Constant(Int, value.Scale), b.Constant(Text, pic.EditMask!), b.Constant(Bool, target.BlankWhenZero),
            DefaultOf(b, EditFormat, EditCurrencyParameter), b.Constant(Bool, pic.DecimalPointIsComma), b.Constant(EditFormat.ParameterTypes[EditRulesParameter], null),
            b.Constant(Text, pic.CurrencyString));
    }

    /// <summary>The default the method <paramref name="method"/> declares for its parameter at <paramref name="position"/>, as a constant of that parameter's type.</summary>
    private static EmitExpr DefaultOf(EmitBuilder b, MethodRef method, int position) =>
        b.Constant(method.ParameterTypes[position], method.Defaults.Single(d => d.Position == position).Value);

    /// <summary>The carrier of a receiver of the class, or null (<see cref="NativeCarrier"/>).</summary>
    private static PrimitiveType? ReceiverCarrier(Place target) => target is MemberPlace or DynTablePlace ? NativeCarrier(target.Item) : null;

    /// <summary>⛔ THE ONE membership rule of the class, for the receiver and the sender alike: the carrier of an elementary numeric item of a fixed-point picture
    /// whose value is its native carrier, or null. The carrier is <see cref="ArithmeticEmitter.NarrowingOf"/>'s (<c>long</c>, <c>Int128</c> or <c>ulong</c>), the rule the
    /// store's text narrows by, and it must be the binder's (<see cref="CarrierTypes"/>). A floating-point item, an item stored as its character image (a Tier-B window,
    /// a whole-group alias, a 1985 or 2002 sign holder that keeps the sender's sign), a LOCALE-edited item and an unsigned 16-byte binary item (its <c>unchecked</c>
    /// <c>UInt128</c> reinterpretation) are not.</summary>
    private static PrimitiveType? NativeCarrier(DataItem item)
    {
        if (item is not { IsGroup: false, StoreAsImage: false, Pic: { Category: PicCategory.Numeric, IsFloat: false, LocaleEdit: null } pic }) return null;
        PrimitiveType? carrier = ArithmeticEmitter.NarrowingOf(pic) switch
        {
            StoreNarrowing.Long => Long,
            StoreNarrowing.Wide => Wide,
            StoreNarrowing.UnsignedLong => ULong,
            _ => null,
        };
        return carrier is not null && CarrierTypes.Of(item.Carrier) is PrimitiveType { Kind: var kind } && kind == carrier.Kind ? carrier : null;
    }

    /// <summary>The sending value, <c>NumericRenderer.AsNum</c>'s scaled value (or <c>MoveEmitter.FillNumber</c>'s, which the text asks first) as nodes; null for a sender of
    /// no other class or a place with no tree.</summary>
    private static NumValue? Sent(EmitContext ctx, EmitBuilder b, PlaceTree places, BoundOperand sender, DataItem target)
    {
        if (MoveEmitter.FillNumber(ctx, sender, target) is var (digits, scale))
            return new NumValue(digits.Length <= ArithmeticEmitter.LongDigits ? b.Constant(Long, long.Parse(digits, System.Globalization.CultureInfo.InvariantCulture))
                : b.Call(DigitMagnitude, null, b.Constant(Text, digits)), scale);
        switch (sender)
        {
            case BoundNumericLiteral literal:
                return Literal(b, literal.Text);
            case BoundFigurative { Kind: 'Z' }:   // ZERO in a numeric context is the value zero (NumericRenderer's figurative arm)
                return new NumValue(b.Constant(Long, 0L), 0);
            case BoundFieldOperand { Place: MemberPlace or DynTablePlace } field when NativeCarrier(field.Place.Item) is not null:
                return places.TryRead(field.Place, out var read) ? new NumValue(read, field.Place.Item.Pic!.Scale) : null;
            case BoundStringLiteral { Category: PicCategory.Alphanumeric or PicCategory.National } text:
                return AsUnsignedInteger(b, b.Constant(Text, text.Value));
            case BoundFieldOperand { Place: MemberPlace or DynTablePlace } field
                when field.Place.Item is { IsGroup: false, StoreAsImage: false, Pic.Category: PicCategory.Alphanumeric or PicCategory.National }:
                return places.TryRead(field.Place, out var characters) && characters.Type is PrimitiveType { Kind: Primitive.String }
                    ? AsUnsignedInteger(b, characters)
                    : null;
            default:
                return null;
        }
    }

    /// <summary>An alphanumeric or national sender's characters "treated as if it were an unsigned integer of category numeric" over its rightmost 31 positions, checked for
    /// a MOVE's sending operand (§2023:14.9.25.4 GR6d.3, GR6d.1's EC-DATA-INCOMPATIBLE): <c>CobolNum.FromAlphanumericSending</c> at scale 0, <c>NumericRenderer.AlnumNum</c>'s
    /// value under <c>SendingRef.MoveToNumeric</c>, as nodes.</summary>
    private static NumValue AsUnsignedInteger(EmitBuilder b, EmitExpr characters) =>
        new(b.Call(FromAlphanumericSending, null, characters), 0);

    /// <summary>A fixed-point literal's unscaled value and scale, <c>EmitText.UnscaledLit</c>'s pair, carried as <c>EmitText.IntLiteralCore</c> decides: a <c>long</c>
    /// constant, or <c>Int128.Parse</c> of its digits past 18; null for a floating-point literal (its exact value is the SDIDI's, <c>NumericRenderer.LiteralNum</c>) and
    /// for a magnitude past <c>Int128</c> (the unsigned-wide lane, which only a compiler-synthesized literal reaches).</summary>
    internal static NumValue? Literal(EmitBuilder b, string text)
    {
        if (NumericLiteral.IsFloatingPointForm(text) && NumericLiteral.TryParseExact(text, out _, out _)) return null;
        if (!NumericLiteral.TryUnscaledParts(text, out string digits, out int scale)) return null;
        return EmitText.IntLiteralCore(digits).Carrier switch
        {
            "long" => new NumValue(b.Constant(Long, long.Parse(digits, System.Globalization.CultureInfo.InvariantCulture)), scale),
            "Int128" => new NumValue(b.Call(ParseWide, null, b.Constant(Text, digits)), scale),
            _ => null,
        };
    }

    /// <summary>The value the receiver stores: <c>CobolNum.Store</c> aligns the sender's unscaled value at the receiver's scale, truncating on either end
    /// (§2023:14.6.8.2 GR4), and keeps the receiver's digits; a <c>long</c> or <c>ulong</c> carrier takes the result through <c>Int128</c>'s explicit narrowing, exact since
    /// the stored value fits the receiver's digits. A sender's <c>long</c> or <c>ulong</c> enters the <c>Int128</c> parameter through <c>Int128</c>'s implicit widening, written
    /// explicit as an argument (B2).</summary>
    private static EmitExpr Stored(EmitBuilder b, NumValue value, EmitExpr profile, PrimitiveType carrier)
    {
        var unscaled = NumValue.Widened(b, value.Unscaled) ?? value.Unscaled;
        var store = b.Call(Store, null, unscaled, b.Constant(Int, value.Scale), profile,
            b.Constant(RuntimeRefs.Types.CobolRounding, (int)CobolRounding.Truncation));
        return carrier.Kind switch
        {
            Primitive.Int64 => b.Convert(store, Long, ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Explicit_Int128_Returns_Int64),
            Primitive.UInt64 => b.Convert(store, ULong, ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Explicit_Int128_Returns_UInt64),
            _ => store,
        };
    }
}
