// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// ⛔ THE ONE OPERATOR TABLE OF THE EMIT TREE (kb/Work PB6848; DESIGN-emit-tree.md §6): which primitive operands a <see cref="Unary"/> or <see cref="Binary"/> takes and the
/// type it yields. <see cref="Unary.Type"/>, <see cref="Binary.Type"/> and <see cref="EmitTreeChecker"/> all read it, so a node's type and its check cannot disagree.
/// <para>The table is the part of numeric promotion on which C# (ECMA-334 clause 12.4.7, unary and binary numeric promotion) and the CLI (ECMA-335 Partition III §1.5, the
/// operand-type tables: <c>bool</c>, <c>char</c> and the integers narrower than 32 bits are <c>int32</c> on the evaluation stack) give the same answer:</para>
/// <list type="bullet">
/// <item><c>sbyte</c>, <c>byte</c>, <c>short</c>, <c>ushort</c> and <c>char</c> promote to <c>int</c>; <c>int</c>, <c>uint</c>, <c>long</c>, <c>ulong</c>, <c>float</c> and
/// <c>double</c> stay what they are. So <c>byte + byte</c> is an <c>int</c>, and storing it into a <c>byte</c> needs an explicit narrowing <see cref="Conversion"/>.</item>
/// <item>The two operands of a binary operator promote to ONE type, which is the result (a comparison yields <c>bool</c>). A pair that C# would widen further
/// (<c>int + long</c>, <c>int + uint</c>, <c>byte + uint</c>) is refused: the CLI has no such operand pair, so the lowering states the widening as a
/// <see cref="Conversion"/>.</item>
/// <item>Negation takes a promoted <c>int</c>, <c>long</c>, <c>float</c> or <c>double</c>. <c>-uint</c> is refused although C# yields a <c>long</c> for it: the CLI's
/// <c>neg</c> leaves an <c>int32</c>, so the two disagree, and the lowering widens to <c>long</c> with a <see cref="Conversion"/> first. <c>-ulong</c> is an error in C#.</item>
/// <item>Bitwise complement and the bitwise and shift operators take the promoted integers; <c>&amp;</c>, <c>|</c>, <c>^</c>, <c>==</c> and <c>!=</c> also take two
/// <c>bool</c>s. A shift's count promotes to <c>int</c>.</item>
/// <item>Only <c>+</c>, <c>-</c> and <c>*</c> of the integers have a checked form (<c>add.ovf</c>, <c>sub.ovf</c>, <c>mul.ovf</c> take no float, ECMA-335 III.3.2).</item>
/// </list>
/// <c>Int128</c>, <c>UInt128</c>, <c>decimal</c> and <c>string</c> take no operator node: their operators are calls of their operator methods.
/// </summary>
public static class EmitOperators
{
    /// <summary>The type <paramref name="p"/> computes in as an operand (unary numeric promotion), or null when it takes no arithmetic, bitwise or comparison operator.</summary>
    public static Primitive? Promoted(Primitive p) => p switch
    {
        Primitive.SByte or Primitive.Byte or Primitive.Int16 or Primitive.UInt16 or Primitive.Char or Primitive.Int32 => Primitive.Int32,
        Primitive.UInt32 or Primitive.Int64 or Primitive.UInt64 or Primitive.Single or Primitive.Double => p,
        _ => null,
    };

    /// <summary>Whether a promoted type is an integer.</summary>
    private static bool IsInteger(Primitive p) => p is Primitive.Int32 or Primitive.UInt32 or Primitive.Int64 or Primitive.UInt64;

    /// <summary>The type <paramref name="op"/> of <paramref name="operand"/> yields, or null when the tree has no such operator.</summary>
    public static Primitive? UnaryResult(UnaryOp op, Primitive operand) => op switch
    {
        UnaryOp.Not => operand == Primitive.Boolean ? Primitive.Boolean : null,
        UnaryOp.Negate => Promoted(operand) is Primitive.Int32 or Primitive.Int64 or Primitive.Single or Primitive.Double ? Promoted(operand) : null,
        UnaryOp.BitwiseNot => Promoted(operand) is { } p && IsInteger(p) ? p : null,
        _ => null,
    };

    /// <summary>The type <paramref name="op"/> of <paramref name="left"/> and <paramref name="right"/> yields, or null when the tree has no such operator. A checked
    /// operator is the same table with <see cref="HasCheckedForm"/>.</summary>
    public static Primitive? BinaryResult(BinaryOp op, Primitive left, Primitive right)
    {
        if (op.IsShift())
            return Promoted(left) is { } shifted && IsInteger(shifted) && Promoted(right) == Primitive.Int32 ? shifted : null;
        if (left == Primitive.Boolean || right == Primitive.Boolean)
            return left == right && op is BinaryOp.And or BinaryOp.Or or BinaryOp.Xor or BinaryOp.Equal or BinaryOp.NotEqual ? Primitive.Boolean : null;
        if (Promoted(left) is not { } l || Promoted(right) != l) return null;
        if (op.IsComparison()) return Primitive.Boolean;
        if (op is BinaryOp.And or BinaryOp.Or or BinaryOp.Xor) return IsInteger(l) ? l : null;
        return l;
    }

    /// <summary>Whether a <see cref="ConversionKind"/> numeric conversion may take or yield <paramref name="p"/>: the CLI's own numeric types, which <c>conv.*</c> converts.
    /// <c>decimal</c>, <c>Int128</c> and <c>UInt128</c> convert through their operator methods, a <see cref="ConversionKind.UserDefined"/> conversion.</summary>
    public static bool IsConvertibleNumeric(Primitive p) => Promoted(p) is not null;

    /// <summary>Whether <paramref name="from"/> → <paramref name="to"/> is an implicit numeric conversion (ECMA-334 clause 10.2.3), the only pairs a
    /// <see cref="ConversionKind.NumericWiden"/> states; every other numeric pair is a narrowing, checked or not.</summary>
    public static bool IsWidening(Primitive from, Primitive to) => from switch
    {
        Primitive.SByte => to is Primitive.Int16 or Primitive.Int32 or Primitive.Int64 or Primitive.Single or Primitive.Double,
        Primitive.Byte => to is Primitive.Int16 or Primitive.UInt16 or Primitive.Int32 or Primitive.UInt32 or Primitive.Int64 or Primitive.UInt64 or Primitive.Single or Primitive.Double,
        Primitive.Int16 => to is Primitive.Int32 or Primitive.Int64 or Primitive.Single or Primitive.Double,
        Primitive.UInt16 or Primitive.Char => to is Primitive.Int32 or Primitive.UInt32 or Primitive.Int64 or Primitive.UInt64 or Primitive.Single or Primitive.Double
            || (from == Primitive.Char && to == Primitive.UInt16),
        Primitive.Int32 => to is Primitive.Int64 or Primitive.Single or Primitive.Double,
        Primitive.UInt32 => to is Primitive.Int64 or Primitive.UInt64 or Primitive.Single or Primitive.Double,
        Primitive.Int64 or Primitive.UInt64 => to is Primitive.Single or Primitive.Double,
        Primitive.Single => to == Primitive.Double,
        _ => false,
    };

    /// <summary>Whether <paramref name="op"/> on operands of <paramref name="left"/> (already admitted by <see cref="BinaryResult"/>) has an overflow-checking form.</summary>
    public static bool HasCheckedForm(BinaryOp op, Primitive left) =>
        op is BinaryOp.Add or BinaryOp.Subtract or BinaryOp.Multiply && Promoted(left) is { } p && IsInteger(p);
}
