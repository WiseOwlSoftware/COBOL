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
        if (pic.IsFloat) return places.FloatOfImage(image, item);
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
    /// floating-point item (its IEEE window bytes, <see cref="RealOfImage"/>), a place no windowed reader decodes (<see cref="IsImagePlace"/>: a coded window, a byte view)
    /// and a profile the unit's class chain does not declare.</summary>
    public static NumValue? OfImage(EmitBuilder b, PlaceTree places, Place p, SendingRef sending)
    {
        if (!IsImagePlace(p)
            || p.Item is not { IsGroup: false, StoreAsImage: true, Pic: { Category: PicCategory.Numeric, IsFloat: false } pic }
            || !places.TryRead(p, out var image) || image.Type is not PrimitiveType { Kind: Primitive.String }
            || !places.TryProfile(p.Item, out var profile)) return null;
        return Decoded(b, image, pic, profile, sending);
    }

    /// <summary>The decode of <see cref="OfImage"/> over an image already read: <paramref name="image"/>, a string, decoded through <paramref name="profile"/> at
    /// <paramref name="pic"/>'s scale. The 1985 and 2002 sign holder's store decodes its sender's captured image here (<c>NumericMove.SendersSignStored</c>).</summary>
    public static NumValue Decoded(EmitBuilder b, EmitExpr image, PicInfo pic, EmitExpr profile, SendingRef sending)
    {
        bool check = sending.FixedPointChecked();
        var decode = pic.IsUnsignedWideBinary
            ? check ? RuntimeRefs.CobolNum.ParseImageU128Sending : RuntimeRefs.CobolNum.ParseImageU128
            : check ? RuntimeRefs.CobolNum.ParseImageSending : RuntimeRefs.CobolNum.ParseImage;
        return new NumValue(b.Call(decode, null, image, profile), pic.Scale);
    }

    /// <summary>The places of an item stored as its image that the windowed readers decode (<c>NumericRenderer.FieldNumCore</c>'s windowed arm reads each through
    /// <c>PlaceRenderer.Read</c>): the item itself, a dynamic table's element, and an identity-coded window over a class's backing (a REDEFINES view, a cell window;
    /// <see cref="PlaceRenderer.HoldsNumericImage"/>), whose read is the window's characters. A coded window and a byte view keep the text.</summary>
    public static bool IsImagePlace(Place p) => p is MemberPlace or DynTablePlace or RedefViewPlace { Coding: null };

    /// <summary>⛔ THE BINARY64 VALUE OF A FLOATING-POINT ITEM STORED AS ITS IMAGE, as nodes: <see cref="NumericRenderer.WindowedNum"/>'s floating-point lane of an arithmetic
    /// read (<see cref="WindowedRead.Arithmetic"/>), the item's IEEE window bytes decoded through its own profile onto binary64 (<c>CobolNum.ParseImageFloat</c>), checked by
    /// <c>CobolFloat.Sending</c> where <paramref name="sending"/>'s context checks a standard floating-point usage (§2023:14.6.13.2 GR3), and whether the item holds an
    /// approximation. The twin of <see cref="NumericMove.FloatRead"/> for an item with no native carrier. Null for any other place and for a place
    /// <see cref="PlaceTree"/> builds no read for.</summary>
    public static (EmitExpr Value, bool Approximate)? RealOfImage(EmitBuilder b, PlaceTree places, Place p, SendingRef sending)
    {
        if (!IsImagePlace(p)
            || p.Item is not { IsGroup: false, StoreAsImage: true, Pic: { Category: PicCategory.Numeric, IsFloat: true } pic } item
            || !places.TryRead(p, out var image) || image.Type is not PrimitiveType { Kind: Primitive.String }
            || !places.TryProfile(item, out var profile)) return null;
        var real = b.Call(RuntimeRefs.CobolNum.ParseImageFloat, null, image, profile);
        return (sending.FloatChecked(pic) ? b.Call(RuntimeRefs.CobolFloat.Sending_Double, null, real) : real, item.HoldsApproximation);
    }
}
