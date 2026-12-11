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
/// converts it where the tree says, with the conversion stated. <see cref="NumX"/> stays the text the unconverted numeric families compose: the SDIDI, binary64,
/// unsigned-wide and exact-intermediate carriers have no tree form until the arithmetic families convert.
/// </summary>
/// <param name="Unscaled">The unscaled integer, typed <c>long</c> or <c>Int128</c>.</param>
/// <param name="Scale">The number of fraction digits <paramref name="Unscaled"/> carries (negative for a PICTURE P scaled integer).</param>
internal readonly record struct NumValue(EmitExpr Unscaled, int Scale)
{
    private static readonly PrimitiveType Wide = new(Primitive.Int128);

    /// <summary>⛔ THE ONE WIDENING OF A NATIVE INTEGER CARRIER TO THE <c>Int128</c> A RUNTIME PARAMETER TAKES: a <c>long</c> or <c>ulong</c> through <c>Int128</c>'s implicit
    /// operator, written explicit as an argument (B2: an argument is no typed target), an <c>Int128</c> as it is; null for any other type (a <c>UInt128</c>, a float, a
    /// <c>decimal</c>), which the caller refuses. The DISPLAY, MOVE and SET families ask it for a carrier they pass to an <c>Int128</c> parameter.</summary>
    public static EmitExpr? Widened(EmitBuilder b, EmitExpr value) => value.Type switch
    {
        PrimitiveType { Kind: Primitive.Int128 } => value,
        PrimitiveType { Kind: Primitive.Int64 } => b.Convert(value, Wide, ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Implicit_Int64),
        PrimitiveType { Kind: Primitive.UInt64 } => b.Convert(value, Wide, ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Implicit_UInt64),
        _ => null,
    };

    /// <summary>Whether a value's carrier is an unsigned 16-byte binary item's <c>UInt128</c>, the unsigned-wide lane (<see cref="NumXCarrier.UnsignedWide"/>), which
    /// <see cref="Widened"/> refuses: each consumer takes it on that lane's own member (<c>CobolNum.StoreU</c>, <c>CobolNum.RescaleStoreCapU</c>, <c>CobolNum.Widen</c>,
    /// a <c>UInt128</c> overload).</summary>
    public static bool IsUnsignedWide(EmitExpr value) => value.Type is PrimitiveType { Kind: Primitive.UInt128 };

    /// <summary>⛔ THE ONE CROSSING DECODE AS NODES, <see cref="NumericRenderer.CarrierOfImage"/>'s twin: the native carrier of the elementary numeric <paramref name="item"/>
    /// decoded from its storage image <paramref name="image"/> through the item's own profile, a copy of the content and never an arithmetic read. A fixed-point carrier is
    /// <c>CobolNum.StoreImage(image, profile, default(carrier))</c>, the overload of the carrier's own type (<see cref="NumericMove.NativeCarrier"/>); a floating-point one is
    /// <c>CobolNum.ParseImageSingle</c> or <c>ParseImageFloat</c> on its own binary32 or binary64 lane. Null, and the caller keeps its text, for an item stored as its image
    /// (it has no native carrier), a carrier of no stated type and a profile the unit's class chain does not declare.</summary>
    public static EmitExpr? CarrierOfImage(EmitBuilder b, PlaceTree places, EmitExpr image, DataItem item)
    {
        if (item is not { IsGroup: false, StoreAsImage: false, Pic: { Category: PicCategory.Numeric } pic } || !places.TryProfile(item, out var profile)) return null;
        // a floating-point carrier's explicit cast, which rounds the decoded value to the carrier's precision (conv.r4 or conv.r8, as C# emits for the text's identity cast)
        if (pic.IsFloat)
            return b.Convert(b.Call(pic.IsSingle ? RuntimeRefs.CobolNum.ParseImageSingle : RuntimeRefs.CobolNum.ParseImageFloat, null, image, profile),
                CarrierTypes.Of(item.Carrier), ConversionKind.Identity);
        if (NumericMove.NativeCarrier(item) is not { } carrier) return null;
        var store = carrier.Kind switch
        {
            Primitive.Int64 => RuntimeRefs.CobolNum.StoreImage_String_RefNumProfile_Int64,
            Primitive.Int128 => RuntimeRefs.CobolNum.StoreImage_String_RefNumProfile_Int128,
            Primitive.UInt64 => RuntimeRefs.CobolNum.StoreImage_String_RefNumProfile_UInt64,
            Primitive.UInt128 => RuntimeRefs.CobolNum.StoreImage_String_RefNumProfile_UInt128,
            _ => null,
        };
        return store is null ? null : b.Call(store, null, image, profile, b.Default(carrier));
    }

    /// <summary>⛔ THE TREE'S ONE WINDOWED NUMERIC READER, the twin of <see cref="NumericRenderer.WindowedNum"/>'s fixed-point lanes: the value of an elementary
    /// fixed-point numeric item stored as its character image (<see cref="DataItem.StoreAsImage"/>), its image decoded through the item's own profile at its picture's
    /// scale. An unsigned 16-byte binary item decodes onto its <c>UInt128</c> lane (<c>CobolNum.ParseImageU128</c>), every other onto the signed <c>Int128</c> one
    /// (<c>CobolNum.ParseImage</c>); where <paramref name="sending"/> is not exempt from §2023:14.6.13.2 GR2 ("the content of that sending operand would evaluate to false in
    /// a numeric class condition"), the decode is the checked one (<c>ParseImageSending</c>, <c>ParseImageU128Sending</c>). Null, and the caller keeps its text, for a
    /// floating-point item (its IEEE window bytes), a place <see cref="PlaceTree"/> builds no read for (a window or a view, kb/Work PB6878) and a profile the unit's class
    /// chain does not declare.</summary>
    public static NumValue? OfImage(EmitBuilder b, PlaceTree places, Place p, SendingRef sending)
    {
        if (p is not (MemberPlace or DynTablePlace)
            || p.Item is not { IsGroup: false, StoreAsImage: true, Pic: { Category: PicCategory.Numeric, IsFloat: false } pic }
            || !places.TryRead(p, out var image) || image.Type is not PrimitiveType { Kind: Primitive.String }
            || !places.TryProfile(p.Item, out var profile)) return null;
        bool check = sending.FixedPointChecked();
        var decode = pic.IsUnsignedWideBinary
            ? check ? RuntimeRefs.CobolNum.ParseImageU128Sending : RuntimeRefs.CobolNum.ParseImageU128
            : check ? RuntimeRefs.CobolNum.ParseImageSending : RuntimeRefs.CobolNum.ParseImage;
        return new NumValue(b.Call(decode, null, image, profile), pic.Scale);
    }
}
