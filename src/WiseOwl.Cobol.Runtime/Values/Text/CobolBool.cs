// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Runtime.Values.Text;

/// <summary>
/// COBOL boolean-expression value semantics over the D-B1 '0'/'1' character representation (ISO/IEC 1989:2023
/// §2023:8.8.2 boolean expressions; §2023:8.7.2 the operators B-AND / B-OR / B-XOR / B-NOT). A boolean value is a string of
/// '0'/'1' positions (the same substrate <see cref="CobolString"/> stores category-boolean items on, D-B1), so
/// these operators combine two such strings positionwise. This is the runtime half of the boolean operators;
/// category-boolean data (MOVE / compare / VALUE) rides <see cref="CobolString"/> with the boolean-zero pad.
/// </summary>
/// <remarks>
/// <para><b>Length rules (§2023:8.8.2 GR9 / rule 10).</b> A binary operation combines its operands positionwise
/// left-to-right, "without regard to usage"; when the operands differ in length the shorter is treated as
/// extended on the right with boolean zeros, no error, no exception condition (rule 9). The result length is
/// the length of the larger operand referenced in that operation (rule 10; <see cref="Not"/> preserves its
/// operand's length). Two zero-length operands combine to a zero-length result (NOTE 2).</para>
/// <para><b>Content.</b> The operators combine per-position with the natural bit logic; a position outside
/// {'0','1'} is undefined-result territory (§2023:14.6.13.2 GR1) and is treated as boolean zero here, which is
/// what "the result of the reference is undefined" licenses while checking is off. Under checking the condition
/// is raised at the sending read instead, by <see cref="Sending"/>.</para>
/// </remarks>
[GeneratedCodeCallable]
public static class CobolBool
{
    private static char Bit(string s, int i) => i < s.Length && s[i] == '1' ? '1' : '0';

    /// <summary>The positions a subscripted reference to a boolean item of <paramref name="count"/> reads: <paramref name="bits"/>, or zeros
    /// when the reference selected no occurrence, whose read has no position (<see cref="CobolString.Window(string?, int, int)"/>). It is
    /// <see cref="NumericImage.SelectedImage"/> for a boolean item (docs/conformance D-FATAL-UNCHECKED).</summary>
    /// <param name="bits">The positions read; empty when the reference selected no occurrence.</param>
    /// <param name="count">The number of positions the item has.</param>
    [GeneratedCodeCallable]
    public static string Selected(string bits, int count) => bits.Length != 0 ? bits : new string('0', count);

    /// <summary>The checked read of a boolean sending operand (ISO §2023:14.6.13.2 GR1): "When the content of a
    /// boolean sending item is referenced during the execution of a statement and the content of that sending
    /// operand would evaluate to false in a boolean class condition, the result of the reference is undefined and
    /// an EC-DATA-INCOMPATIBLE exception condition is set to exist", with the same two exemptions rule 2 has
    /// (a class condition, and VALIDATE), realized as a raw read at those sites via the compiler's
    /// <c>SendingRef</c>. The fixed-point twin is <see cref="NumericImage.ParseImageSending"/> and the float sibling
    /// (rule 3, EC-DATA-NOT-FINITE) is <see cref="CobolFloat.Sending(double)"/>; all three are always-emitted at
    /// their chokepoint, so a directive-free run pays one bool read and is byte-behaviour-identical.
    /// <para>A zero-length operand is not incompatible even though its class condition is false (§2023:8.8.4.4.4 GR1):
    /// it has no content for the rule to call invalid, and §2023:14.6.13.2's closing paragraph says unreferenced
    /// content is not detected. Zero-length boolean operands are ordinary here (§2023:8.8.2 NOTE 2 combines two of
    /// them into a zero-length result) so raising on one would reject working programs.
    /// See <see cref="CobolClass.IsBoolean"/> for the other half of that split.</para></summary>
    /// <param name="v">The value, one character for each boolean position; null counts as empty.</param>
    [GeneratedCodeCallable]
    public static string Sending(string? v) => SendingText(v).ToString();

    /// <summary><see cref="Sending"/> of a value examined where it stands.</summary>
    /// <param name="v">The value, one character for each boolean position.</param>
    [GeneratedCodeCallable]
    public static ExaminedText SendingText(ExaminedText v)
    {
        if (RunUnit.Current.Exceptions.IsChecked(CheckedCondition.DataIncompatible) && CobolClass.HasNonBooleanPosition(v))
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.DataIncompatible,
                "the content of a boolean sending item is not valid for its data description "
                + "(ISO §2023:14.6.13.2 GR1 — it would evaluate to false in a boolean class condition)");
        return v;
    }

    /// <summary>Conjunction (ISO §2023:8.7.2 B-AND): positionwise AND, shorter operand right-zero-extended, result
    /// length = max (rules 9/10). Example (Annex A Table A.2): <c>1100 B-AND 0101 = 0100</c>.</summary>
    /// <param name="a">The first operand, one '0' or '1' for each position; null counts as empty.</param>
    /// <param name="b">The second operand, one '0' or '1' for each position; null counts as empty.</param>
    [GeneratedCodeCallable]
    public static string And(string? a, string? b) => Combine(a, b, static (x, y) => x == '1' && y == '1');

    /// <summary>Inclusive disjunction (ISO §2023:8.7.2 B-OR): positionwise OR. Example: <c>1100 B-OR 0101 = 1101</c>.</summary>
    /// <param name="a">The first operand, one '0' or '1' for each position; null counts as empty.</param>
    /// <param name="b">The second operand, one '0' or '1' for each position; null counts as empty.</param>
    [GeneratedCodeCallable]
    public static string Or(string? a, string? b) => Combine(a, b, static (x, y) => x == '1' || y == '1');

    /// <summary>Exclusive disjunction (ISO §2023:8.7.2 B-XOR): positionwise XOR. Example: <c>1100 B-XOR 0101 = 1001</c>.</summary>
    /// <param name="a">The first operand, one '0' or '1' for each position; null counts as empty.</param>
    /// <param name="b">The second operand, one '0' or '1' for each position; null counts as empty.</param>
    [GeneratedCodeCallable]
    public static string Xor(string? a, string? b) => Combine(a, b, static (x, y) => x != y);

    /// <summary>Negation (ISO §2023:8.7.2 B-NOT): flip every position, length preserved (rule 10, the operand's
    /// length). Example: <c>B-NOT 1100 = 0011</c>.</summary>
    /// <param name="a">The operand, one '0' or '1' for each position; null counts as empty.</param>
    [GeneratedCodeCallable]
    public static string Not(string? a)
    {
        a ??= "";
        var arr = new char[a.Length];
        for (int i = 0; i < a.Length; i++) arr[i] = a[i] == '1' ? '0' : '1';
        return new string(arr);
    }

    /// <summary>The truth value of a boolean value used as a condition (ISO §2023:8.8.4.3.4 GR1, a simple boolean
    /// condition is true iff the value is boolean 1). The bind guarantees a length-1 operand (SR1); a longer
    /// value defensively tests position 1.</summary>
    /// <param name="a">The operand, one '0' or '1' for each position; null counts as empty.</param>
    [GeneratedCodeCallable]
    public static bool IsTrue(string? a) => a is { Length: > 0 } && a[0] == '1';

    /// <summary>Boolean shift left (ISO §2023:8.8.2 GR8, B-SHIFT-L): each position takes its immediate successor to
    /// the right; the rightmost becomes boolean 0 and the original leftmost is discarded, repeated <paramref name="k"/>
    /// times. Result length = the operand's length (rule 9). Example (Annex A Table A.2): <c>1100 B-SHIFT-L 3 = 0000</c>.</summary>
    /// <param name="v">The value, one character for each boolean position; null counts as empty.</param>
    /// <param name="k">The number of positions to shift by.</param>
    [GeneratedCodeCallable]
    public static string ShiftLeft(string? v, long k) => Shift(v, k, circular: false, left: true);
    /// <summary>Boolean shift right (ISO §2023:8.8.2 GR8, B-SHIFT-R): each position takes its immediate successor to
    /// the left; the leftmost becomes boolean 0 and the original rightmost is discarded. <c>1100 B-SHIFT-R 3 = 0001</c>.</summary>
    /// <param name="v">The value, one character for each boolean position; null counts as empty.</param>
    /// <param name="k">The number of positions to shift by.</param>
    [GeneratedCodeCallable]
    public static string ShiftRight(string? v, long k) => Shift(v, k, circular: false, left: false);
    /// <summary>Boolean circular shift left (ISO §2023:8.8.2 GR8, B-SHIFT-LC): a left rotation, the leftmost digit
    /// wraps into the rightmost position. <c>1100 B-SHIFT-LC 3 = 0110</c>.</summary>
    /// <param name="v">The value, one character for each boolean position; null counts as empty.</param>
    /// <param name="k">The number of positions to shift by.</param>
    [GeneratedCodeCallable]
    public static string ShiftLeftCircular(string? v, long k) => Shift(v, k, circular: true, left: true);
    /// <summary>Boolean circular shift right (ISO §2023:8.8.2 GR8, B-SHIFT-RC): a right rotation, the rightmost digit
    /// wraps into the leftmost position. <c>1100 B-SHIFT-RC 3 = 1001</c>.</summary>
    /// <param name="v">The value, one character for each boolean position; null counts as empty.</param>
    /// <param name="k">The number of positions to shift by.</param>
    [GeneratedCodeCallable]
    public static string ShiftRightCircular(string? v, long k) => Shift(v, k, circular: true, left: false);

    /// <summary>The shared shift kernel (ISO §2023:8.8.2 GR8) over the D-B1 '0'/'1' substrate, "without regard for the
    /// usage of the first operand" (rule 8). A count ≤ 0 leaves the value unchanged; a logical shift by ≥ the length
    /// yields all boolean zeros; a circular shift is periodic in the length. The result length equals the operand's
    /// length (rule 9, the integer count contributes no positions).</summary>
    private static string Shift(string? v, long k, bool circular, bool left)
    {
        v ??= "";
        int n = v.Length;
        if (n == 0 || k <= 0) return v;
        if (circular) { k %= n; if (k == 0) return v; }
        else if (k >= n) return new string('0', n);
        int moved = (int)k;   // less than the length: k positions leave one end, and the other end takes them back or takes zeros
        return left
            ? string.Concat(v.AsSpan(moved), circular ? v.AsSpan(0, moved) : new string('0', moved))
            : string.Concat(circular ? v.AsSpan(n - moved) : new string('0', moved), v.AsSpan(0, n - moved));
    }

    /// <summary>Determination D-B5 (docs/conformance/3): the characters a boolean data item
    /// receives from a character sender. ISO §2023:14.6.8.6 transfers the data "after any necessary conversion, into the
    /// corresponding boolean positions of the receiving data item", §2023:3.21 makes a boolean character "the value zero
    /// or one", and no rule converts any other character: the standard leaves it to the implementor (§2023:14.6.13.2 GR1
    /// calls a later reference to such content undefined). This implementation converts each transferred character:
    /// <c>'1'</c> to boolean one and every other character (a <c>'0'</c>, a letter, a space) to boolean zero. It is
    /// the rule the boolean operators already apply to a position outside <c>{'0','1'}</c> (<see cref="Bit"/>) and
    /// the rule an ACCEPT into a boolean item applies (<c>AcceptSource.DeviceBoolean</c>), so DISPLAY of the item
    /// and the operators over it can never disagree. Content already boolean is returned as the same instance.</summary>
    /// <param name="v">The characters of the sending operand; null counts as empty.</param>
    [GeneratedCodeCallable]
    public static string FromCharacters(string? v)
    {
        if (string.IsNullOrEmpty(v)) return "";
        if (!CobolClass.HasNonBooleanPosition(v)) return v;
        return string.Create(v.Length, v, static (span, src) =>
        {
            for (int i = 0; i < span.Length; i++) span[i] = src[i] == '1' ? '1' : '0';
        });
    }

    /// <summary>The characters a COBOL-2002 MOVE sends to a boolean item, checked: "If the content of the sending operand would result
    /// in a false value in a boolean class condition, the EC-DATA-INCOMPATIBLE exception condition is set to exist"
    /// (§2002:14.8.24.3 GR4d; <c>DialectBehavior.MoveToBooleanContentUnchecked</c>). The boolean twin of
    /// <see cref="NumericText.FromAlphanumericSending"/>. A zero-length sender has no content to call invalid, as in <see cref="Sending"/>.</summary>
    /// <param name="v">The characters of the sending operand; null counts as empty.</param>
    [GeneratedCodeCallable]
    public static string MoveSending(string? v) => MoveSendingText(v).ToString();

    /// <summary><see cref="MoveSending"/> of a value examined where it stands.</summary>
    /// <param name="v">The value, one character for each boolean position.</param>
    [GeneratedCodeCallable]
    public static ExaminedText MoveSendingText(ExaminedText v)
    {
        if (RunUnit.Current.Exceptions.IsChecked(CheckedCondition.DataIncompatible) && CobolClass.HasNonBooleanPosition(v))
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.DataIncompatible,
                "the content of the sending operand of a MOVE to a boolean item is not boolean "
                + "(ISO §2002:14.8.24.3 GR4 d) — it would result in a false value in a boolean class condition)");
        return v;
    }

    /// <summary>The boolean-receiver store (ISO §2023:14.6.8.6): the sending characters converted to boolean positions
    /// (<see cref="FromCharacters"/>), then left-aligned with boolean-zero fill or right truncation, or right-aligned
    /// with zero fill on the left and left truncation under JUSTIFIED (§2023:13.18.32.4 GR1/GR2). Every store into a boolean
    /// item (a MOVE, a COMPUTE result, a VALUE, a group-image bit extent) ends here, so none can deposit a
    /// character that is not a boolean value.</summary>
    /// <param name="value">The characters to store; null counts as empty.</param>
    /// <param name="width">The number of boolean positions of the receiving item.</param>
    /// <param name="justifiedRight">Whether the receiving item has the JUSTIFIED clause.</param>
    [GeneratedCodeCallable]
    public static string Store(string? value, int width, bool justifiedRight) =>
        FromCharacters(CobolString.Store(value, width, justifiedRight, pad: '0'));

    /// <summary><see cref="Store"/> of a value examined where it stands.</summary>
    /// <param name="value">The characters to store.</param>
    /// <param name="width">The number of boolean positions of the receiving item.</param>
    /// <param name="justifiedRight">Whether the receiving item has the JUSTIFIED clause.</param>
    [GeneratedCodeCallable]
    public static string StoreText(ExaminedText value, int width, bool justifiedRight) => Store(CobolString.StoreText(value, width, justifiedRight, pad: '0'), width, justifiedRight);

    /// <summary>A binary operation against a figurative <c>ALL "bits"</c> operand (ISO §2023:8.3.3.6.4 GR2): the
    /// pattern <paramref name="bits"/> is repeated/truncated to the concrete operand's length by the one sizing
    /// (<see cref="CobolString.FigToWidth"/>, which a relation's figurative constant takes too), then combined,
    /// so the concrete side is evaluated once (never double-rendered). The result has the concrete operand's length,
    /// or the one position GR2 leaves the constant beside a zero-length operand (§2023:8.8.2 GR10, "the larger item").</summary>
    /// <param name="concrete">The operand that is not the figurative constant; null counts as empty.</param>
    /// <param name="bits">The literal of the figurative constant ALL, one '0' or '1' for each position.</param>
    [GeneratedCodeCallable]
    public static string AndAll(string? concrete, string bits) => CombineAll(concrete, bits, And);
    /// <summary><see cref="AndAll"/> for the operator B-OR.</summary>
    /// <param name="concrete">The operand that is not the figurative constant; null counts as empty.</param>
    /// <param name="bits">The literal of the figurative constant ALL, one '0' or '1' for each position.</param>
    [GeneratedCodeCallable]
    public static string OrAll(string? concrete, string bits) => CombineAll(concrete, bits, Or);
    /// <summary><see cref="AndAll"/> for the operator B-XOR.</summary>
    /// <param name="concrete">The operand that is not the figurative constant; null counts as empty.</param>
    /// <param name="bits">The literal of the figurative constant ALL, one '0' or '1' for each position.</param>
    [GeneratedCodeCallable]
    public static string XorAll(string? concrete, string bits) => CombineAll(concrete, bits, Xor);

    private static string Combine(string? a, string? b, System.Func<char, char, bool> op)
    {
        a ??= ""; b ??= "";
        int n = System.Math.Max(a.Length, b.Length);
        if (n == 0) return "";
        var arr = new char[n];
        for (int i = 0; i < n; i++) arr[i] = op(Bit(a, i), Bit(b, i)) ? '1' : '0';
        return new string(arr);
    }

    private static string CombineAll(string? concrete, string bits, System.Func<string?, string?, string> op)
    {
        concrete ??= "";
        return op(concrete, CobolString.FigToWidth(bits, concrete.Length));
    }
}
