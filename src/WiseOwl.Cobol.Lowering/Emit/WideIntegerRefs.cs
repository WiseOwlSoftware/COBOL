// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// ⛔ THE BCL MEMBERS OF <c>Int128</c> AND <c>UInt128</c> THE NUMERIC LANES CALL (kb/Work PB6872; DESIGN-emit-tree.md section 6, "Operators and conversions"): their conversion operators and <c>Parse</c>. The tree states no numeric conversion to or
/// from <c>Int128</c> or <c>UInt128</c> as a primitive one: each is a <see cref="ConversionKind.UserDefined"/> conversion that names the operator method of the BCL type, as <c>Occurrence</c> and
/// <c>long</c> convert through theirs. The runtime catalogue (<c>RuntimeRefs</c>) holds only the runtime's own members, so the BCL operators the scaled lane uses are named here, once, and
/// <c>NumericMoveTests.EveryWideIntegerRef_NamesAMemberTheBclDeclares</c> holds each equal to the member reflection finds on the type.
/// <para>A value enters the scaled lane (<see cref="NumXCarrier.Scaled"/>, an <c>Int128</c>) by <see cref="Widen"/>, the type's own <c>implicit operator</c> for every integral type of 64 bits or
/// less, and leaves it by <see cref="Narrow"/>, the explicit conversion of the store's cast (<c>ArithmeticEmitter.Narrow</c>'s <c>(long)</c>, <c>(ulong)</c>, <c>unchecked((UInt128))</c>).</para>
/// </summary>
internal static class WideIntegerRefs
{
    private static readonly PrimitiveType StringType = new(Primitive.String);

    private static readonly PrimitiveType Int128 = new(Primitive.Int128);
    private static readonly PrimitiveType UInt128 = new(Primitive.UInt128);

    /// <summary>The integral primitives <c>Int128</c> declares an implicit conversion from.</summary>
    private static readonly Primitive[] WidenedFrom =
        [Primitive.SByte, Primitive.Byte, Primitive.Int16, Primitive.UInt16, Primitive.Int32, Primitive.UInt32, Primitive.Int64, Primitive.UInt64];

    /// <summary>The primitives an <c>Int128</c> converts to by an explicit operator the store's cast uses.</summary>
    private static readonly Primitive[] NarrowedTo = [Primitive.Int64, Primitive.UInt64];

    /// <summary><c>Int128.Parse(string)</c>: the literal of 19 to 38 digits, which C# has no literal form for.</summary>
    public static MethodRef ParseInt128 { get; } = new(Int128, "Parse", [StringType], Int128, true, 0);

    /// <summary><c>UInt128.Parse(string)</c>: the literal past <c>Int128</c> (a compiler-made unsigned-wide bound).</summary>
    public static MethodRef ParseUInt128 { get; } = new(UInt128, "Parse", [StringType], UInt128, true, 0);

    /// <summary>Every member this class names: the drift test's input.</summary>
    public static IEnumerable<MethodRef> All()
    {
        yield return ParseInt128;
        yield return ParseUInt128;
        foreach (var from in WidenedFrom) yield return ImplicitFrom(from);
        foreach (var to in NarrowedTo) yield return ExplicitTo(new PrimitiveType(to));
        yield return ExplicitTo(UInt128);
    }

    private static MethodRef ImplicitFrom(Primitive from) =>
        new(Int128, "op_Implicit", [new PrimitiveType(from)], Int128, true, 0, MethodRole.Operator, [], false);

    private static MethodRef ExplicitTo(EmitType to) =>
        new(Int128, "op_Explicit", [Int128], to, true, 0, MethodRole.Operator, [], false);

    /// <summary><paramref name="value"/> as an <c>Int128</c> on the scaled lane: itself when it is one, else the implicit widening of its integral type. Null when the type is no integral
    /// primitive of 64 bits or less.</summary>
    public static EmitExpr? Widen(EmitBuilder b, EmitExpr value) => value.Type switch
    {
        PrimitiveType { Kind: Primitive.Int128 } => value,
        PrimitiveType { Kind: var kind } when Array.IndexOf(WidenedFrom, kind) >= 0 =>
            b.Convert(value, Int128, ConversionKind.UserDefined, false, ImplicitFrom(kind)),
        _ => null,
    };

    /// <summary>The scaled lane's <c>Int128</c> <paramref name="value"/> as the carrier <paramref name="to"/> the receiver is stored as: itself for <c>Int128</c>, else the store's cast. Null when the
    /// carrier has no store cast.</summary>
    public static EmitExpr? Narrow(EmitBuilder b, EmitExpr value, EmitType to) => to switch
    {
        PrimitiveType { Kind: Primitive.Int128 } => value,
        PrimitiveType { Kind: Primitive.UInt128 } => b.Convert(value, UInt128, ConversionKind.UserDefined, false, ExplicitTo(UInt128)),
        PrimitiveType { Kind: var kind } when Array.IndexOf(NarrowedTo, kind) >= 0 =>
            b.Convert(value, to, ConversionKind.UserDefined, false, ExplicitTo(to)),
        _ => null,
    };
}
