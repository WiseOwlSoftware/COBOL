// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Lowering.Verbs;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// ⛔ A SCALED NUMERIC VALUE AS EMIT-TREE NODES (kb/Work PB6872; DESIGN-emit-tree.md section 4): the tree twin of <see cref="NumX"/>'s scaled carrier
/// (<see cref="NumXCarrier.Scaled"/>), the value <paramref name="Unscaled"/> holds being <c>Unscaled × 10^-Scale</c>. Its carrier is the node's own type
/// (<c>long</c> or <c>Int128</c>, from <c>CarrierTypes</c> for a data item and the literal's magnitude for a constant), never a printer's spelling, so a consumer
/// converts it where the tree says, with the conversion stated. The SDIDI, binary64, unsigned-wide and exact-intermediate carriers are <see cref="NumX"/>'s.
/// </summary>
/// <param name="Unscaled">The unscaled integer, typed <c>long</c> or <c>Int128</c>.</param>
/// <param name="Scale">The number of fraction digits <paramref name="Unscaled"/> carries (negative for a PICTURE P scaled integer).</param>
internal readonly record struct NumValue(EmitExpr Unscaled, int Scale)
{
    private static readonly PrimitiveType Wide = new(Primitive.Int128);
    private static readonly PrimitiveType Long = new(Primitive.Int64);
    private static readonly PrimitiveType ULong = new(Primitive.UInt64);
    private static readonly PrimitiveType UWide = new(Primitive.UInt128);

    /// <summary>⛔ THE ONE WIDENING OF A NATIVE INTEGER CARRIER TO THE <c>Int128</c> A RUNTIME PARAMETER TAKES: an <c>int</c> (a runtime count, a record length), a <c>long</c> or <c>ulong</c> through <c>Int128</c>'s implicit
    /// operator, an <c>Occurrence</c> (a count <c>PlaceTree.CountRead</c> reads through its profile) through its own, written explicit as an argument (B2: an argument is no typed target), an <c>Int128</c> as it is; null for any other type (a <c>UInt128</c>, a float, a
    /// <c>decimal</c>), which the caller refuses. The DISPLAY, MOVE and SET families ask it for a carrier they pass to an <c>Int128</c> parameter.</summary>
    public static EmitExpr? Widened(EmitBuilder b, EmitExpr value) => value.Type switch
    {
        PrimitiveType { Kind: Primitive.Int128 } => value,
        PrimitiveType { Kind: Primitive.Int32 } => b.Convert(value, Wide, ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Implicit_Int32),
        PrimitiveType { Kind: Primitive.Int64 } => b.Convert(value, Wide, ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Implicit_Int64),
        PrimitiveType { Kind: Primitive.UInt64 } => b.Convert(value, Wide, ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Implicit_UInt64),
        _ when EmitTypeText.Same(value.Type, RuntimeRefs.Types.Occurrence) => b.Convert(value, Wide, ConversionKind.UserDefined, false, RuntimeRefs.Occurrence.op_Implicit_Occurrence_Returns_Int128),
        _ => null,
    };

    /// <summary>The node a local that holds <paramref name="value"/> is given, total over the carriers: a float value is a double, a scaled one an <c>Int128</c> (the
    /// unsigned-wide one a <c>UInt128</c>).</summary>
    public static EmitExpr Held(EmitBuilder b, NumX value) =>
        value.Wide || value.Exact || value.Dec || value.Real || value.U ? value.Node : Widened(b, value.Node) ?? value.Node;

    /// <summary>The most digits a fixed-point value held in a native <c>long</c> has: <see cref="NarrowedCarrier"/>'s bound, and the bound of a fill's <c>long</c>
    /// constant (<c>ElementaryMoveConverter.AllLiteralNumber</c>, <c>NumericMove</c>).</summary>
    public const int LongDigits = 18;

    /// <summary>⛔ THE ONE RULE FOR THE CARRIER THE <c>Int128</c> A STORE RETURNS REACHES (kb/Work PB6872): an unsigned 16-byte binary item's <c>UInt128</c>, an unsigned 8-byte
    /// binary item's <c>ulong</c>, a signed item of more than <see cref="LongDigits"/> digits keeps the <c>Int128</c>, every other fixed-point item a <c>long</c>. Keyed on the
    /// carrier, never the digit count alone, and it must be the binder's (<see cref="CarrierTypes"/>, <see cref="NumericMove.NativeCarrier"/>).</summary>
    public static PrimitiveType NarrowedCarrier(PicInfo pic) => pic switch
    {
        { IsUnsignedWideBinary: true } => UWide,
        { IsUnsignedLongBinary: true } => ULong,
        { Digits: > LongDigits } => Wide,
        _ => Long,
    };

    /// <summary>⛔ THE ONE NARROWING OF THE <c>Int128</c> A STORE RETURNS TO A RECEIVER'S CARRIER <paramref name="carrier"/>: a <c>long</c> or <c>ulong</c> through <c>Int128</c>'s
    /// explicit operator, exact since the stored value fits the receiver's digits; a <c>UInt128</c> through <c>Int128</c>'s explicit operator to <c>UInt128</c>, the reinterpretation
    /// of the container's bits (<c>FixedPointStore.WrapBinary</c>'s 16-byte contract, kb/Work R10); an <c>Int128</c> as it is.</summary>
    public static EmitExpr Narrowed(EmitBuilder b, EmitExpr store, PrimitiveType carrier) =>
        carrier.Kind switch
        {
            Primitive.Int64 => b.Convert(store, Long, ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Explicit_Int128_Returns_Int64),
            Primitive.UInt64 => b.Convert(store, ULong, ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Explicit_Int128_Returns_UInt64),
            Primitive.UInt128 => b.Convert(store, UWide, ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Explicit_Int128_Returns_UInt128),
            _ => store,
        };

    /// <summary>A value for the native carrier of the numeric <paramref name="item"/>: the <c>Int128</c> a store returns narrowed to a fixed-point item's carrier
    /// (<see cref="Narrowed"/> to <see cref="NarrowedCarrier"/>), every other value (a carrier already, a float) as it is.</summary>
    public static EmitExpr OnCarrier(EmitBuilder b, EmitExpr value, DataItem item) =>
        value.Type is PrimitiveType { Kind: Primitive.Int128 } && item.Pic is { Category: PicCategory.Numeric, IsFloat: false } pic ? Narrowed(b, value, NarrowedCarrier(pic)) : value;

    /// <summary>Whether a value's carrier is an unsigned 16-byte binary item's <c>UInt128</c>, the unsigned-wide lane (<see cref="NumXCarrier.UnsignedWide"/>), which
    /// <see cref="Widened"/> refuses: each consumer takes it on that lane's own member (<c>FixedPointStore.StoreU</c>, <c>CobolNum.RescaleStoreCapU</c>, <c>CobolNum.Widen</c>,
    /// a <c>UInt128</c> overload).</summary>
    public static bool IsUnsignedWide(EmitExpr value) => value.Type is PrimitiveType { Kind: Primitive.UInt128 };

    /// <summary>⛔ THE ONE CROSSING DECODE AS NODES, <see cref="NumericRenderer.CarrierOfImage"/>'s twin: the native carrier of the elementary numeric <paramref name="item"/>
    /// decoded from its storage image <paramref name="image"/> through the item's own profile, a copy of the content and never an arithmetic read. A fixed-point carrier is
    /// <c>NumericImage.StoreImage(image, profile, default(carrier))</c>, the overload of the carrier's own type (<see cref="NumericMove.NativeCarrier"/>); a floating-point one is
    /// <c>NumericImage.ParseImageSingle</c> or <c>ParseImageFloat</c> on its own binary32 or binary64 lane. Null, and the caller keeps its text, for an item stored as its image
    /// (it has no native carrier), a carrier of no stated type and a profile the unit's class chain does not declare.</summary>
    public static EmitExpr? CarrierOfImage(EmitBuilder b, PlaceTree places, EmitExpr image, DataItem item)
    {
        if (item is not { IsGroup: false, StoreAsImage: false, Pic: { Category: PicCategory.Numeric } pic } || !places.TryProfile(item, out var profile)) return null;
        if (pic.IsFloat) return places.FloatOfImage(image, item);
        return NumericMove.NativeCarrier(item) is null ? null : CarrierOfImage(b, image, item, profile);
    }

    /// <summary>⛔ THE ONE DECODE OF A FIXED-POINT NUMERIC ITEM'S STORAGE IMAGE TO ITS NATIVE CARRIER, for every caller (the tree's, and the text's <see cref="NumericRenderer.CarrierOfImage"/>):
    /// <c>NumericImage.StoreImage(image, profile, default(carrier))</c>, the overload of the carrier's own type. A floating-point item decodes through <c>NumericImage.ParseImageSingle</c> or
    /// <c>ParseImageFloat</c> on its own binary32 or binary64 lane. Null for an item with no native carrier.</summary>
    public static EmitExpr CarrierOfImage(EmitBuilder b, EmitExpr image, DataItem item, EmitExpr profile)
    {
        var carrier = CarrierTypes.Of(item.Pic!.Carrier);
        if (item.Pic.IsFloat)
            return b.Convert(b.Call(item.Pic.IsSingle ? RuntimeRefs.NumericImage.ParseImageSingle : RuntimeRefs.NumericImage.ParseImageFloat, null, image, profile), carrier, ConversionKind.Identity);
        var store = carrier switch
        {
            PrimitiveType { Kind: Primitive.Int64 } => RuntimeRefs.NumericImage.StoreImage_String_RefNumProfile_Int64,
            PrimitiveType { Kind: Primitive.Int128 } => RuntimeRefs.NumericImage.StoreImage_String_RefNumProfile_Int128,
            PrimitiveType { Kind: Primitive.UInt64 } => RuntimeRefs.NumericImage.StoreImage_String_RefNumProfile_UInt64,
            PrimitiveType { Kind: Primitive.UInt128 } => RuntimeRefs.NumericImage.StoreImage_String_RefNumProfile_UInt128,
            PrimitiveType { Kind: Primitive.String } => RuntimeRefs.NumericImage.StoreImage_String_RefNumProfile_String,
            _ => throw new InvalidOperationException($"item '{item.CobolName}' decodes its image onto a {EmitTypeText.Format(carrier)}, which no NumericImage.StoreImage overload takes"),
        };
        return b.Call(store, null, image, profile, b.Default(carrier));
    }

    /// <summary>⛔ THE ONE DECODE OF A DISPLAY IMAGE TO A NATIVE NUMERIC CARRIER: <c>ZonedImage.StoreDisplay(display, profile, current)</c>, the overload of <paramref name="current"/>'s
    /// type, which keeps the positions the image leaves unset from the current value (a report's CONTROL restore, a universal method's zoned formal).</summary>
    public static EmitExpr CarrierOfDisplay(EmitBuilder b, EmitExpr display, EmitExpr profile, EmitExpr current)
    {
        var store = current.Type switch
        {
            PrimitiveType { Kind: Primitive.Int64 } => RuntimeRefs.ZonedImage.StoreDisplay_String_RefNumProfile_Int64,
            PrimitiveType { Kind: Primitive.Int128 } => RuntimeRefs.ZonedImage.StoreDisplay_String_RefNumProfile_Int128,
            PrimitiveType { Kind: Primitive.UInt64 } => RuntimeRefs.ZonedImage.StoreDisplay_String_RefNumProfile_UInt64,
            PrimitiveType { Kind: Primitive.UInt128 } => RuntimeRefs.ZonedImage.StoreDisplay_String_RefNumProfile_UInt128,
            _ => throw new InvalidOperationException($"a numeric carrier of {EmitTypeText.Format(current.Type)} has no ZonedImage.StoreDisplay overload"),
        };
        return b.Call(store, null, display, profile, current);
    }

    /// <summary>⛔ THE ONE ENCODING OF A NUMERIC ITEM'S CARRIER AS ITS STORAGE IMAGE: a floating-point item's IEEE bytes (<c>NumericImage.FormatImageSingle</c> / <c>FormatImageFloat</c>), a
    /// fixed-point item's <c>NumericImage.FormatImage</c> of the overload C# chooses for the carrier (a <c>long</c> through <c>Int128</c>'s implicit widening, a <c>ulong</c> or <c>UInt128</c> its own).</summary>
    public static EmitExpr ImageOfCarrier(EmitBuilder b, EmitExpr value, DataItem item, EmitExpr profile)
    {
        if (!item.Pic!.IsFloat) return ImageOfNarrowed(b, value, profile);
        return item.Pic.IsSingle
            ? b.Call(RuntimeRefs.NumericImage.FormatImageSingle, null, b.Convert(value, new PrimitiveType(Primitive.Single), value.Type is PrimitiveType { Kind: Primitive.Single } ? ConversionKind.Identity : ConversionKind.NumericNarrowUnchecked), profile)   // the text's (float)(…) cast: conv.r4
            : b.Call(RuntimeRefs.NumericImage.FormatImageFloat, null, value.Type is PrimitiveType { Kind: Primitive.Double } ? value : b.Convert(value, new PrimitiveType(Primitive.Double), ConversionKind.NumericWiden), profile);
    }

    /// <summary>A narrowed fixed-point store's <c>NumericImage.FormatImage</c> (the overload of the carrier's own type; a <c>long</c> widens to <c>Int128</c>).</summary>
    public static EmitExpr ImageOfNarrowed(EmitBuilder b, EmitExpr narrowed, EmitExpr profile) =>
        narrowed.Type switch
        {
            PrimitiveType { Kind: Primitive.UInt64 } => b.Call(RuntimeRefs.NumericImage.FormatImage_UInt64_RefNumProfile, null, narrowed, profile),
            PrimitiveType { Kind: Primitive.UInt128 } => b.Call(RuntimeRefs.NumericImage.FormatImage_UInt128_RefNumProfile, null, narrowed, profile),
            PrimitiveType { Kind: Primitive.String } => b.Call(RuntimeRefs.NumericImage.FormatImage_String_RefNumProfile, null, narrowed, profile),
            _ => b.Call(RuntimeRefs.NumericImage.FormatImage_Int128_RefNumProfile, null, Widened(b, narrowed) ?? narrowed, profile),
        };

    /// <summary>⛔ THE TREE'S ONE WINDOWED NUMERIC READER, the twin of <see cref="NumericRenderer.WindowedNode"/>'s fixed-point lanes: the value of an elementary
    /// fixed-point numeric item stored as its character image (<see cref="DataItem.StoreAsImage"/>), its image decoded through the item's own profile at its picture's
    /// scale. An unsigned 16-byte binary item decodes onto its <c>UInt128</c> lane (<c>NumericImage.ParseImageU128</c>), every other onto the signed <c>Int128</c> one
    /// (<c>NumericImage.ParseImage</c>); where <paramref name="sending"/> is not exempt from §2023:14.6.13.2 GR2 ("the content of that sending operand would evaluate to false in
    /// a numeric class condition"), the decode is the checked one (<c>ParseImageSending</c>, <c>ParseImageU128Sending</c>). An index data item, which is no numeric sending item, always takes the unchecked one. Null, and the caller keeps its text, for a
    /// floating-point item (its IEEE window bytes, <see cref="NumericRenderer.WindowedNode"/>'s floating-point lane), a place no windowed reader decodes (<see cref="IsImagePlace"/>: a coded window, a byte view)
    /// and a profile the unit's class chain does not declare.</summary>
    public static NumValue? OfImage(EmitBuilder b, PlaceTree places, Place p, SendingRef sending)
    {
        if (!IsImagePlace(p)
            || p.Item is not { IsGroup: false, StoreAsImage: true, Pic: { Category: PicCategory.Numeric, IsFloat: false } pic }
            || !places.TryRead(p, out var image) || image.Type is not PrimitiveType { Kind: Primitive.String }
            || !places.TryProfile(p.Item, out var profile)) return null;
        return Decoded(b, image, p.Item, profile, sending);
    }

    /// <summary>The carrier of the function result whose image <paramref name="image"/> reads (<see cref="FormalCarrier.Result"/>), or null: <paramref name="item"/> is no such
    /// result, or its image was read before and is held in a local.</summary>
    public static EmitExpr? ResultCarrier(EmitExpr image, DataItem item) =>
        item.ResidentCarrier is FormalCarrier.Result && image is Call { Receiver: { } carrier } ? carrier : null;

    /// <summary>The decode of <see cref="OfImage"/> over an image already read: <paramref name="image"/>, a string, decoded through <paramref name="profile"/> at
    /// <paramref name="item"/>'s scale. The image of a function's result is not made for it: the runtime's <c>FunctionResult</c> gives the same decode of what its carrier holds
    /// (<see cref="ResultCarrier"/>). An unsigned 16-byte binary item has its container's range, so every content of it is numeric and a GO TO … DEPENDING selector needs no lane of its
    /// own there (§2023:8.8.4.4.4 GR3 n) 1. c.). The store into a sign holder that keeps its sender's sign decodes its sender's captured image here (<c>NumericMove.SendersSignStored</c>).</summary>
    public static NumValue Decoded(EmitBuilder b, EmitExpr image, DataItem item, EmitExpr profile, SendingRef sending)
    {
        var pic = item.Pic!;
        bool check = sending.FixedPointChecked(pic);
        if (ResultCarrier(image, item) is { } carrier)
            return new NumValue(b.Call(sending.IncompatibleSelectsNothing() ? RuntimeRefs.FunctionResult.ParseSelector
                : check ? RuntimeRefs.FunctionResult.ParseSending : RuntimeRefs.FunctionResult.Parse, null, carrier, profile), pic.Scale);
        var decode = pic.IsUnsignedWideBinary
            ? check ? RuntimeRefs.NumericImage.ParseImageU128Sending : RuntimeRefs.NumericImage.ParseImageU128
            : sending.IncompatibleSelectsNothing() ? RuntimeRefs.NumericImage.ParseImageSelector
            : check ? RuntimeRefs.NumericImage.ParseImageSending : RuntimeRefs.NumericImage.ParseImage;
        return new NumValue(b.Call(decode, null, image, profile), pic.Scale);
    }

    /// <summary>The places of an item stored as its image that the windowed readers decode (<c>NumericRenderer.ReadOf</c>'s windowed arm reads each through
    /// <c>PlaceTree.Read</c>): the item itself, a dynamic table's element, and an identity-coded window over a class's backing (a REDEFINES view, a cell window;
    /// <see cref="PlaceFacts.HoldsNumericImage"/>), whose read is the window's characters. A coded window and a byte view keep the text.</summary>
    public static bool IsImagePlace(Place p) => p is MemberPlace or DynTablePlace or RedefViewPlace { Coding: null };

    // ── the de-editing of a numeric-edited sender (§2023:14.9.25.4 GR6d.1), the one rule of the MOVE's sender and the arithmetic operand ──

    private static readonly PrimitiveType Text = new(Primitive.String);
    private static readonly PrimitiveType Flag = new(Primitive.Boolean);
    private const int DeEditCurrencyParameter = 2;

    /// <summary>⛔ THE DE-EDITING OF A FIXED-POINT NUMERIC-EDITED ITEM'S IMAGE TO ITS VALUE AT THE MASK'S SCALE (§2023:14.9.25.4 GR6d.1; the runtime holds the §2023:14.6.13.2 GR4
    /// test): <c>CobolEdit.DeEdit</c> with the item's mask, DECIMAL-POINT IS COMMA (§2023:12.3.7.4 GR14), PICTURE EDITING rules, currency string and BLANK WHEN ZERO as typed
    /// constants, or <c>CobolLocaleEdit.DeEdit</c> under a LOCALE picture's locale (§2023:13.18.40.5 GR11). The MOVE's sender (<c>NumericMove</c>) and the arithmetic operand
    /// (<see cref="NumericRenderer.FieldNum"/>) take it here; the scale is the picture's (<see cref="PicInfo.ReceiverScale"/>, a locale picture's own).</summary>
    public static EmitExpr DeEdited(EmitBuilder b, EmitExpr image, DataItem item)
    {
        var pic = item.Pic!;
        if (pic.LocaleEdit is { } locale)
            return b.Call(RuntimeRefs.CobolLocaleEdit.DeEdit, null, image, b.Constant(Text, locale.Picture), b.Constant(Text, locale.Locale.Tag), b.Constant(Flag, item.BlankWhenZero));
        var deEdit = RuntimeRefs.CobolEdit.DeEdit;
        return b.Call(deEdit, null, image, b.Constant(Text, pic.EditMask!), b.Constant(deEdit.ParameterTypes[DeEditCurrencyParameter], deEdit.Defaults.Single(d => d.Position == DeEditCurrencyParameter).Value),
            b.Constant(Flag, pic.DecimalPointIsComma), NumericMove.EditRules(b, pic), b.Constant(Text, pic.CurrencyString), b.Constant(Flag, item.BlankWhenZero));
    }

    /// <summary>⛔ THE DE-EDITING OF A FLOATING-POINT NUMERIC-EDITED ITEM'S IMAGE TO ITS EXACT VALUE (§2023:14.9.25.4 GR6d.1): <c>CobolEdit.DeEditFloat</c>, a <c>CobolDec</c>, with the
    /// item's mask, DECIMAL-POINT IS COMMA, PICTURE EDITING rules and BLANK WHEN ZERO; its picture holds no currency symbol (§2023:13.18.40.6 Table 10).</summary>
    public static EmitExpr DeEditedFloat(EmitBuilder b, EmitExpr image, DataItem item)
    {
        var pic = item.Pic!;
        return b.Call(RuntimeRefs.CobolEdit.DeEditFloat, null, image, b.Constant(Text, pic.EditMask!), b.Constant(Flag, pic.DecimalPointIsComma), NumericMove.EditRules(b, pic),
            b.Constant(Flag, item.BlankWhenZero));
    }

    /// <summary>The de-editing of any numeric-edited item's image to its exact value, a <c>CobolDec</c>: <see cref="DeEditedFloat"/>'s, or <see cref="DeEdited"/>'s at the
    /// picture's scale.</summary>
    public static EmitExpr DeEditedExact(EmitBuilder b, EmitExpr image, DataItem item)
    {
        var pic = item.Pic!;
        return pic.IsFloatEdited ? DeEditedFloat(b, image, item)
            : b.Call(RuntimeRefs.CobolDec.From, null, DeEdited(b, image, item), b.Constant(new PrimitiveType(Primitive.Int32), DeEditedScale(pic)));
    }

    /// <summary>The scale of <see cref="DeEdited"/>'s value: a LOCALE picture's own, a mask's <see cref="PicInfo.ReceiverScale"/>.</summary>
    public static int DeEditedScale(PicInfo pic) => pic.LocaleEdit is not null ? pic.Scale : pic.ReceiverScale();
}
