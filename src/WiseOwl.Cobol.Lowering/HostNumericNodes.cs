// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// A fixed-point item at a host entry's boundary, as nodes: a host value landed under the item's
/// profile and written as its record image, and that image decoded into the host value. An elementary formal
/// (<see cref="HostEntryEmitter"/>) and a published record's member (<see cref="PublishedRecordEmitter"/>) cross by the same rule.
/// </summary>
internal static class HostNumericNodes
{
    /// <summary><c>HostLanding.Land(value, in profile, parameter, member)</c> (<see cref="HostLanding"/>): the overload of the value's host type, the one C# binds.</summary>
    internal static EmitExpr Land(EmitBuilder b, EmitExpr value, EmitExpr profile, EmitExpr parameter, EmitExpr member) =>
        b.Call(value.Type switch
        {
            PrimitiveType { Kind: Primitive.Int64 } => RuntimeRefs.HostLanding.Land_Int64_RefNumProfile_String_String,
            PrimitiveType { Kind: Primitive.Int128 } => RuntimeRefs.HostLanding.Land_Int128_RefNumProfile_String_String,
            PrimitiveType { Kind: Primitive.UInt128 } => RuntimeRefs.HostLanding.Land_UInt128_RefNumProfile_String_String,
            PrimitiveType { Kind: Primitive.Decimal } => RuntimeRefs.HostLanding.Land_Decimal_RefNumProfile_String_String,
            var t when EmitTypeText.Same(t, RuntimeRefs.Types.CobolDec) => RuntimeRefs.HostLanding.Land_CobolDec_RefNumProfile_String_String,
            var t => throw new InvalidOperationException($"HostNumericNodes.Land: no landing of a {EmitTypeText.Format(t)} host value"),   // partial function: the host value types the landing rows cover
        }, null, value, profile, parameter, member);

    /// <summary>An unsigned 16-byte binary item's landed value is its container's bits (<c>HostLanding.Land</c>), read as the unsigned value it is
    /// (<see cref="NumericImage.FormatImage(UInt128, in NumProfile)"/>): the landed <c>Int128</c> converted to <c>UInt128</c>.</summary>
    internal static EmitExpr Unsigned16(EmitBuilder b, PicInfo pic, EmitExpr landed) =>
        IsUnsigned16(pic) ? b.Convert(landed, new PrimitiveType(Primitive.UInt128), ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Explicit_Int128_Returns_UInt128) : landed;

    /// <summary><c>NumericImage.FormatImage(number, in profile)</c> of an <c>Int128</c> or, for an unsigned 16-byte item, a <c>UInt128</c> (<see cref="Unsigned16(EmitBuilder, PicInfo, EmitExpr)"/>).</summary>
    internal static EmitExpr FormatImage(EmitBuilder b, EmitExpr number, EmitExpr profile) =>
        b.Call(EmitTypeText.Is(number.Type, Primitive.UInt128) ? RuntimeRefs.NumericImage.FormatImage_UInt128_RefNumProfile : RuntimeRefs.NumericImage.FormatImage_Int128_RefNumProfile,
            null, number, profile);

    /// <summary>The one numeric decode of a fixed-point item's record image into its host type, an elementary formal's storage and a published record's member alike:
    /// <see cref="HostLanding.TryDecode"/>'s validity rule (the first refusal kept in <paramref name="failure"/>, the target unchanged and
    /// <paramref name="onFail"/> run), then the host type's exact conversion:
    /// <c>{ Int128 __hu; if (HostLanding.TryDecode(image, in profile, name, ref failure, out __hu)) assign(convert); else onFail }</c>.</summary>
    internal static EmitStmt NumericDecode(EmitBuilder b, HostType type, PicInfo pic, EmitExpr image, EmitExpr profile, Func<EmitExpr> name, Func<EmitExpr, EmitStmt> assign,
        EmitPlace failure, EmitStmt? onFail)
    {
        var int128 = new PrimitiveType(Primitive.Int128);
        var hu = b.NewLocal("__hu", int128);
        EmitExpr Hu() => b.Load(b.LocalAt(hu));
        var scale = b.Constant(new PrimitiveType(Primitive.Int32), pic.Scale);
        var tryDecode = b.Call(RuntimeRefs.HostLanding.TryDecode, null, image, profile, name(), b.AddressOf(failure), b.AddressOf(b.LocalAt(hu), EmitRefKind.Out));
        Block? otherwise = onFail is null ? null : b.Block(onFail);
        if (type.Kind is HostTypeKind.Dec && IsUnsigned16(pic))
        {
            var hd = b.NewLocal("__hd", RuntimeRefs.Types.CobolDec);
            return b.Block(b.LocalDecl(hu), b.LocalDecl(hd),
                b.If(b.Logical(LogicalOp.AndAlso, tryDecode, b.Call(RuntimeRefs.HostLanding.TryDec, null, Unsigned16(b, pic, Hu()), scale, name(), b.AddressOf(failure),
                    b.AddressOf(b.LocalAt(hd), EmitRefKind.Out))), b.Block(assign(b.Load(b.LocalAt(hd)))), otherwise));
        }
        EmitExpr convert = type.Kind switch
        {
            HostTypeKind.Integer => type.Carrier?.Kind switch
            {
                CarrierKind.UInt128 => b.Convert(Hu(), new PrimitiveType(Primitive.UInt128), ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Explicit_Int128_Returns_UInt128),
                CarrierKind.Int128 => b.Call(RuntimeRefs.HostLanding.Integer, null, Hu(), scale),
                _ => b.Convert(b.Call(RuntimeRefs.HostLanding.Integer, null, Hu(), scale), new PrimitiveType(Primitive.Int64), ConversionKind.UserDefined, false,
                    RuntimeRefs.Int128.op_Explicit_Int128_Returns_Int64),
            },
            HostTypeKind.Decimal => b.Call(RuntimeRefs.HostLanding.Decimal, null, Hu(), scale),
            HostTypeKind.Dec => b.Call(RuntimeRefs.HostLanding.Dec, null, Hu(), scale),
            _ => throw new InvalidOperationException($"HostNumericNodes.NumericDecode: {type.Kind} is not a fixed-point row"),   // partial function: the fixed-point host type rows only
        };
        return b.Block(b.LocalDecl(hu), b.If(tryDecode, b.Block(assign(convert)), otherwise));
    }

    private static bool IsUnsigned16(PicInfo pic) =>
        pic is { Truncation: NumericTruncation.BinaryCapacity, Signed: false, StorageWidth: 16 };
}
