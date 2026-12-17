// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// ⛔ A DATA ITEM'S CHARACTERS AS A NODE (DESIGN-emit-tree.md section 4): the field arm of <see cref="OperandCharacters"/>, which needs the unit's tree and nothing of the numeric
/// renderer, so a reader that holds only a place (a static boundary read) builds it from <see cref="TreeEmission"/> alone. A numeric item is its DISPLAY digit image (§2023:14.9.25.4
/// GR6), de-signed where the sign is dropped (GR6a), its P positions laid as zeros (§2023:13.18.40.4 GR14); a floating-point item <c>CobolFloat.Display</c> of its value; a boolean
/// item its checked image (§2023:14.6.13.2 GR1); an alphanumeric, edited or national item its storage; a group its value.
/// </summary>
internal sealed class FieldCharacters(TreeEmission tree)
{
    private static readonly PrimitiveType Text = new(Primitive.String);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);

    private EmitBuilder B => tree.Builder;
    private PlaceTree Places => tree.Places;

    /// <summary>A data item's characters (<see cref="OperandCharacters.AsString"/>'s field arm); with <paramref name="deviceComma"/> set, DISPLAY's decimal device form of a fixed-point item.</summary>
    public EmitExpr Of(Place p, bool deSign, SendingRef sending, bool? deviceComma)
    {
        using var own = B.Family(EmitFamily.PlaceAccess);
        var places = Places;
        // A reference-modified result is an elementary alphanumeric item whatever the underlying item's category (§2023:8.4.3.3.4 GR6): its read is the character slice.
        if (p is RefModPlace) return places.Read(p);
        // A REDEFINES view whose read is its character window (RedefViewPlace.ReadsCharacterImage: not a slot window, whose read is a managed reference): a non-zoned byte form
        // decodes and re-renders, a signed zoned view de-signs its magnitude digits, and every other window passes on verbatim.
        if (p is RedefViewPlace { ReadsCharacterImage: true }) return Windowed(p, deSign, sending, deviceComma);
        // A group's characters are its value, through THE ONE group value reader (§2023:13.18.29.4; §2023:13.18.38.4 GR8).
        if (p.Item.IsGroup) return places.SendingGroupValue(p);
        var b = B;
        // ⛔ THE §2023:15.4 TEMPORARY OF A NUMERIC FUNCTION'S RETURNED VALUE IS TEXT IN THE FUNCTION'S OWN FORM (DOC-A.1-92), exactly as the un-materialized call renders, its
        // separator the materializing unit's.
        if (p.Item is { FunctionValueSeparator: { } separator, Pic: { Category: PicCategory.Numeric, IsFloat: false } fvp })
            return b.Call(RuntimeRefs.CobolNum.FormatFunctionText, null, Wide(places.Read(p)), b.Constant(Int, fvp.Scale), b.Constant(Bool, deSign), b.Constant(Bool, separator == ','));
        if (p.Item.StoreAsImage) return Windowed(p, deSign, sending, deviceComma);
        var read = places.Read(p);
        return p.Item.Pic switch
        {
            // A UInt128-carrier item (kb/Work R10) renders through the U-named lane, picked by name.
            { IsUnsignedWideBinary: true } pic => deSign
                ? PExpand(b.Call(RuntimeRefs.CobolNum.FormatUnsignedDisplayU, null, read, b.Constant(Int, pic.Digits)), pic)
                : NumericText(read, p.Item, deviceComma, unsignedWide: true),
            // §2023:14.9.25.4 GR6a: the de-signed magnitude digits; FormatDisplay already yields them for an unsigned item.
            { Category: PicCategory.Numeric, IsFloat: false } pic => deSign
                ? PExpand(UnsignedDigits(read, pic.Digits), pic)
                : NumericText(read, p.Item, deviceComma, unsignedWide: false),
            // A floating-point item shows CobolFloat.Display of its value (§2023:14.9.11.4 GR1), its read checked by CobolFloat.Sending unless the context is exempt (§2023:14.6.13.2 GR3).
            { Category: PicCategory.Numeric } fpic => FloatDisplay(sending.FloatChecked(fpic) ? FloatSending(read) : read),
            // ⛔ A boolean item's content is checked (§2023:14.6.13.2 GR1), the string half of the boolean chokepoint pair.
            { Category: PicCategory.Boolean } => Verbatim(p, read, sending),
            // An alphanumeric, numeric-edited or national item is its own storage; none is a subject of §2023:14.6.13.2.
            { Category: PicCategory.Alphanumeric or PicCategory.NumericEdited or PicCategory.National } => read,
            // ⛔ NO FALL-THROUGH: a data-pointer, program-pointer, function-pointer or object reference has no character image (§2023:8.5.2.1 Table 2), and every statement that
            // asks for one is refused at bind. Reaching here is a missing syntax-rule screen, and a wrong answer is worse than a crash.
            _ => throw new InvalidOperationException(
                $"no character image for category {p.Item.Pic?.Category.ToString() ?? "(none)"} on '{p.Item.CobolName ?? "FILLER"}' — a class pointer/object operand must be refused at bind "
                + "(ISO §2023:8.5.2.1 Table 2); reaching the sending-image renderer is a missing syntax-rule screen"),
        };
    }

    /// <summary>The characters of an item whose stored image is its value (a REDEFINES view's window, an item stored as its image): ⛔ BYTES ARE NOT TEXT (V59) — a window of a
    /// binary, packed or floating-point byte form decodes through THE ONE windowed reader (<see cref="NumericRenderer.WindowedNode"/>, a <see cref="WindowedRead.Content"/> read)
    /// and re-renders its DISPLAY image; a signed zoned item de-signs its magnitude digits where the sign is dropped (§2023:14.9.25.4 GR6a); every other window passes on verbatim,
    /// which preserves the incompatible content a group MOVE may deposit (a decode-and-reformat round trip would turn it into zeros).</summary>
    private EmitExpr Windowed(Place p, bool deSign, SendingRef sending, bool? deviceComma)
    {
        var places = Places;
        var b = B;
        var image = places.Read(p);
        if (p.Item.Pic is { Category: PicCategory.Numeric } pic && pic.ByteForm is not (NumericByteForm.Zoned or NumericByteForm.None))
        {
            NumX x = NumericRenderer.WindowedNode(image, p.Item, pic, sending, WindowedRead.Content, places.Profile(p.Item));
            // deSign is moot for a floating-point window: it has no PICTURE and no operational sign (GR6a speaks of an item "described as being signed numeric").
            if (x.Real) return FloatDisplay(x.Node);
            return deSign
                ? PExpand(x.U ? b.Call(RuntimeRefs.CobolNum.FormatUnsignedDisplayU, null, x.Node, b.Constant(Int, pic.Digits)) : UnsignedDigits(x.Node, pic.Digits), pic)
                : NumericText(x.Node, p.Item, deviceComma, unsignedWide: x.U);
        }
        if (deSign && p.Item.Pic is { Category: PicCategory.Numeric, Signed: true } signed)
            return PExpand(b.Call(sending.FixedPointChecked() ? RuntimeRefs.CobolNum.DeSignImageSending : RuntimeRefs.CobolNum.DeSignImage, null,
                image, places.Profile(p.Item), b.Constant(Int, signed.Digits)), signed);
        var verbatim = Verbatim(p, image, sending);
        if (deviceComma is { } comma && p.Item.Pic is { Category: PicCategory.Numeric, IsFloat: false })
            verbatim = b.Call(RuntimeRefs.CobolNum.DisplayDecimal_String_RefNumProfile_Boolean, null, verbatim, places.Profile(p.Item), b.Constant(Bool, comma));
        // The sending image that drops the sign lays the P scaling zeros every other numeric arm lays (§2023:14.9.25.4 GR6a).
        return deSign && p.Item.Pic is { Category: PicCategory.Numeric, HasPScaling: true } scaled ? PExpand(verbatim, scaled) : verbatim;
    }

    /// <summary>⛔ THE VERBATIM CHARACTER READ of a place whose stored image is its value, checked by §2023:14.6.13.2 for the item's category: a numeric window by rule 2
    /// (<c>CobolNum.SendingImage</c>, the window passed on verbatim), a boolean item by rule 1 (<c>CobolBool.Sending</c>); an alphanumeric, numeric-edited or national item is no
    /// subject of the clause and reads raw. An exempt context (<see cref="SendingRefRules.FixedPointChecked"/>) reads raw.</summary>
    private EmitExpr Verbatim(Place p, EmitExpr read, SendingRef sending) =>
        !sending.FixedPointChecked() ? read
        : p.Item.Pic?.Category switch
        {
            PicCategory.Numeric => B.Call(RuntimeRefs.CobolNum.SendingImage, null, read, Places.Profile(p.Item)),
            PicCategory.Boolean => B.Call(RuntimeRefs.CobolBool.Sending, null, read),
            _ => read,
        };

    /// <summary>⛔ THE ONE PLACE A FIXED-POINT NUMERIC ITEM'S VALUE BECOMES CHARACTERS FOR A READER, in its consumer's form: the digit image <c>CobolNum.FormatDisplay</c> writes (MOVE's,
    /// a comparison's, every character use §2023:14.9.25.4 GR6 fixes), or with <paramref name="deviceComma"/> set DISPLAY's decimal device form (<c>CobolNum.DisplayDecimal</c>).
    /// <paramref name="value"/> is a native carrier read, or (device form only) the item's character image; a <c>long</c> or <c>ulong</c> carrier enters the <c>Int128</c> parameter
    /// through <c>Int128</c>'s implicit operator, written explicit (B2).</summary>
    private EmitExpr NumericText(EmitExpr value, DataItem item, bool? deviceComma, bool unsignedWide)
    {
        var b = B;
        var profile = Places.Profile(item);
        if (unsignedWide)
            return deviceComma is { } c
                ? b.Call(RuntimeRefs.CobolNum.DisplayDecimalU, null, value, profile, b.Constant(Bool, c))
                : b.Call(RuntimeRefs.CobolNum.FormatDisplayU, null, value, profile);
        return deviceComma is { } comma
            ? b.Call(RuntimeRefs.CobolNum.DisplayDecimal_Int128_RefNumProfile_Boolean, null, Wide(value), profile, b.Constant(Bool, comma))
            : b.Call(RuntimeRefs.CobolNum.FormatDisplay_Int128_RefNumProfile, null, Wide(value), profile);
    }

    /// <summary>An unsigned integer's magnitude digits zero-filled to <paramref name="digits"/> (<c>CobolNum.FormatUnsignedDisplay</c>).</summary>
    public EmitExpr UnsignedDigits(EmitExpr value, int digits) =>
        B.Call(RuntimeRefs.CobolNum.FormatUnsignedDisplay, null, Wide(value), B.Constant(Int, digits));

    /// <summary>The sending image of a numeric item whose PICTURE has P scaling positions: the Ps are zeros counted in the sending size (§2023:13.18.40.4 GR14 symbol P), appended for a
    /// trailing P and prepended for a leading one.</summary>
    private EmitExpr PExpand(EmitExpr digits, PicInfo pic)
    {
        var b = B;
        if (pic.TrailingPScaling > 0) return b.Concat([digits, b.Constant(Text, new string('0', pic.TrailingPScaling))]);
        if (pic.LeadingPScaling > 0) return b.Concat([b.Constant(Text, new string('0', pic.LeadingPScaling)), digits]);
        return digits;
    }

    /// <summary><c>CobolFloat.Display</c> of a binary32 or binary64 value, by its carrier.</summary>
    public EmitExpr FloatDisplay(EmitExpr value) =>
        B.Call(value.Type is PrimitiveType { Kind: Primitive.Single } ? RuntimeRefs.CobolFloat.Display_Single : RuntimeRefs.CobolFloat.Display_Double, null, value);

    /// <summary><c>CobolFloat.Sending</c> of a binary32 or binary64 read (§2023:14.6.13.2 GR3: EC-DATA-NOT-FINITE).</summary>
    private EmitExpr FloatSending(EmitExpr value) =>
        B.Call(value.Type is PrimitiveType { Kind: Primitive.Single } ? RuntimeRefs.CobolFloat.Sending_Single : RuntimeRefs.CobolFloat.Sending_Double, null, value);

    /// <summary>An integer value as the <c>Int128</c> a runtime parameter takes (<see cref="NumValue.Widened"/>), unchanged when it is one already.</summary>
    public EmitExpr Wide(EmitExpr value) => NumValue.Widened(B, value) ?? value;
}
