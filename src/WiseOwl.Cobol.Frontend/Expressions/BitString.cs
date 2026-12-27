// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Frontend.Expressions;

/// <summary>
/// An immutable compile-time boolean value: a string of '0'/'1' positions (ISO/IEC 1989:2023 §2023:8.8.2; the same
/// representation the runtime <c>CobolString</c>/<c>CobolBool</c> store category-boolean items in). Value equality is
/// <b>length-sensitive</b> (§2023:7.3.8.3 GR2 constant-conditional comparison + §2023:7.3.11.3 SR2 redefinition, two
/// boolean values are the same iff same length AND same bits), distinct from the runtime §2023:8.8.4.2.2 relation
/// which right-extends the shorter operand.
///
/// The fold operators are the runtime's own (<see cref="CobolBool"/>, the one §2023:8.8.2 kernel), so a <c>&gt;&gt;IF</c> or a constant
/// entry gives a boolean expression the value the running program gives it: this type is the value alone.
///
/// A compile-time (directive) boolean operand is always a concrete boolean literal, §2023:7.3.7.2 SR1 admits only
/// boolean literals, and §2023:7.3.3 SR10 bars the figurative constants (<c>ZERO</c> / <c>ALL "literal"</c>) that the
/// runtime §2023:8.8.2 admits, so there is no positionless (figurative) case here; a figurative operand is a formation
/// error the evaluator rejects (COBOL1619), never a value.
/// </summary>
public sealed class BitString : IEquatable<BitString>
{
    /// <summary>The '0'/'1' positions (empty for a zero-length value).</summary>
    public string Bits { get; }

    private BitString(string bits) => Bits = bits ?? "";

    /// <summary>A concrete boolean value of the given fixed width.</summary>
    public static BitString Of(string bits) => new(bits);

    public int Length => Bits.Length;

    /// <summary>Unary <c>B-NOT</c> (§2023:8.8.2 rule 7b, 1st): complement every position, length preserved.</summary>
    public BitString Not() => Of(CobolBool.Not(Bits));

    /// <summary>A binary boolean op (<c>'&amp;'</c> B-AND / <c>'^'</c> B-XOR / <c>'|'</c> B-OR, §2023:8.8.2 rules 9/10)
    /// combining <paramref name="left"/> and <paramref name="right"/> positionwise, the shorter right-zero-extended;
    /// result length = the larger operand; two zero-length operands ⇒ zero-length (rule 9 NOTE 2).</summary>
    public static BitString Combine(BitString left, char op, BitString right) => Of(op switch
    {
        '&' => CobolBool.And(left.Bits, right.Bits),
        '^' => CobolBool.Xor(left.Bits, right.Bits),
        _ => CobolBool.Or(left.Bits, right.Bits),
    });

    /// <summary>A boolean shift/rotate (§2023:8.8.2 GR8): <paramref name="count"/> positions, logical (zero-fill) or
    /// <paramref name="circular"/> (rotate), <paramref name="left"/> or right. Result length = this value's length.
    /// A count == 0 is identity; a logical shift by ≥ the length yields all zeros; a circular shift is periodic in
    /// the length.</summary>
    public BitString Shift(long count, bool circular, bool left) => Of((circular, left) switch
    {
        (false, true) => CobolBool.ShiftLeft(Bits, count),
        (false, false) => CobolBool.ShiftRight(Bits, count),
        (true, true) => CobolBool.ShiftLeftCircular(Bits, count),
        (true, false) => CobolBool.ShiftRightCircular(Bits, count),
    });

    /// <summary>The truth value of a boolean value used as a simple boolean condition (§2023:8.8.4.3.4 GR1, true iff the
    /// value is boolean 1). SR1 (length 1) is checked by the caller; this defensively tests position 1.</summary>
    public bool IsTrue => CobolBool.IsTrue(Bits);

    /// <summary>Boolean-RELATION equality (§2023:8.8.4.2.8 GR2): a positionwise value comparison, the shorter operand
    /// right-extended with boolean zeros; two zero-length values are equal. This is the equality a cce / EVALUATE
    /// boolean relation uses (§2023:7.3.8.3 GR2's unequal-length⇒unequal length-sensitivity is for operands that are
    /// "not numeric or boolean"): distinct from <see cref="Equals(BitString)"/>. The comparison is the run time's,
    /// <see cref="CobolString.Compare(string?, string?, char)"/> with a boolean zero as the extension character.</summary>
    public static bool EqualExtended(BitString a, BitString b) => CobolString.Compare(a.Bits, b.Bits, '0') == 0;

    // Length-sensitive value equality (§2023:7.3.11.3 SR2 redefinition, two DEFINE values are "the same" iff same
    // length AND same bits): unequal length ⇒ not equal. (A boolean RELATION uses EqualExtended instead.)
    public bool Equals(BitString? other) =>
        other is not null && string.Equals(Bits, other.Bits, StringComparison.Ordinal);
    public override bool Equals(object? obj) => Equals(obj as BitString);
    public override int GetHashCode() => Bits.GetHashCode(StringComparison.Ordinal);
    public override string ToString() => "B\"" + Bits + "\"";
}
