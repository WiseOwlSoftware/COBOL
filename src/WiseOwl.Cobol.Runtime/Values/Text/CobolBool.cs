// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// COBOL boolean-expression value semantics over the D-B1 '0'/'1' character representation (ISO/IEC 1989:2023
/// §2023:8.8.2 boolean expressions; §2023:8.7.2 the operators B-AND / B-OR / B-XOR / B-NOT). A boolean value IS a string of
/// '0'/'1' positions (the same substrate <see cref="CobolString"/> stores category-boolean items on, D-B1), so
/// these operators combine two such strings positionwise. This is the runtime half of Phase-4 track (a)
/// increment 2 (the boolean OPERATORS leg); category-boolean DATA (MOVE / compare / VALUE) rides
/// <see cref="CobolString"/> with the boolean-zero pad.
/// </summary>
/// <remarks>
/// <para><b>Length rules (§2023:8.8.2 GR9 / rule 10).</b> A binary operation combines its operands positionwise
/// left-to-right, "without regard to usage"; when the operands differ in length the shorter is treated as
/// extended on the RIGHT with boolean zeros — no error, no exception condition (rule 9). The result length is
/// the length of the LARGER operand referenced in that operation (rule 10; <see cref="Not"/> preserves its
/// operand's length). Two zero-length operands combine to a zero-length result (NOTE 2).</para>
/// <para><b>Content.</b> The operators combine per-position with the natural bit logic; a position outside
/// {'0','1'} is undefined-result territory (§2023:14.6.13.2 GR1) and is treated as boolean zero here — which is
/// what "the result of the reference is undefined" licenses while checking is OFF. Under checking the condition
/// is raised at the SENDING READ instead, by <see cref="Sending"/>.</para>
/// </remarks>
[GeneratedCodeCallable]
public static class CobolBool
{
    private static char Bit(string s, int i) => i < s.Length && s[i] == '1' ? '1' : '0';

    /// <summary>The positions a subscripted reference to a boolean item of <paramref name="count"/> reads: <paramref name="bits"/>, or zeros
    /// when the reference selected no occurrence, whose read has no position (<see cref="CobolString.Window"/>). It is
    /// <see cref="CobolNum.SelectedImage"/> for a boolean item (docs/conformance D-FATAL-UNCHECKED).</summary>
    [GeneratedCodeCallable]
    public static string Selected(string bits, int count) => bits.Length != 0 ? bits : new string('0', count);

    /// <summary>The checked read of a BOOLEAN SENDING operand (ISO §2023:14.6.13.2 GR1): "When the content of a
    /// boolean sending item is referenced during the execution of a statement and the content of that sending
    /// operand would evaluate to false in a boolean class condition, the result of the reference is undefined and
    /// an EC-DATA-INCOMPATIBLE exception condition is set to exist" — with the same TWO exemptions rule 2 has
    /// (a class condition, and VALIDATE), realized as a raw read at those sites via the compiler's
    /// <c>SendingRef</c>. The fixed-point twin is <see cref="CobolNum.ParseImageSending"/> and the float sibling
    /// (rule 3, EC-DATA-NOT-FINITE) is <see cref="CobolFloat.Sending(double)"/>; all three are always-emitted at
    /// their chokepoint, so a directive-free run pays one bool read and is byte-behaviour-identical.
    /// <para>A ZERO-LENGTH operand is NOT incompatible even though its class condition is false (§2023:8.8.4.4.4 GR1):
    /// it has no content for the rule to call invalid, and §2023:14.6.13.2's closing paragraph says unreferenced
    /// content is not detected. Zero-length boolean operands are ordinary here — §2023:8.8.2 NOTE 2 combines two of
    /// them into a zero-length result — so raising on one would reject working programs.
    /// See <see cref="CobolClass.IsBoolean"/> for the other half of that split.</para></summary>
    [GeneratedCodeCallable]
    public static string Sending(string? v)
    {
        if (ExceptionState.DataIncompatibleChecking && CobolClass.HasNonBooleanPosition(v))
            ExceptionState.DataIncompatibleError(
                "the content of a boolean sending item is not valid for its data description "
                + "(ISO §2023:14.6.13.2 GR1 — it would evaluate to false in a boolean class condition)");
        return v ?? "";
    }

    /// <summary>Conjunction (ISO §2023:8.7.2 B-AND): positionwise AND, shorter operand right-zero-extended, result
    /// length = max (rules 9/10). Example (Annex A Table A.2): <c>1100 B-AND 0101 = 0100</c>.</summary>
    [GeneratedCodeCallable]
    public static string And(string? a, string? b) => Combine(a, b, static (x, y) => x == '1' && y == '1');

    /// <summary>Inclusive disjunction (ISO §2023:8.7.2 B-OR): positionwise OR. Example: <c>1100 B-OR 0101 = 1101</c>.</summary>
    [GeneratedCodeCallable]
    public static string Or(string? a, string? b) => Combine(a, b, static (x, y) => x == '1' || y == '1');

    /// <summary>Exclusive disjunction (ISO §2023:8.7.2 B-XOR): positionwise XOR. Example: <c>1100 B-XOR 0101 = 1001</c>.</summary>
    [GeneratedCodeCallable]
    public static string Xor(string? a, string? b) => Combine(a, b, static (x, y) => x != y);

    /// <summary>Negation (ISO §2023:8.7.2 B-NOT): flip every position, length preserved (rule 10 — the operand's
    /// length). Example: <c>B-NOT 1100 = 0011</c>.</summary>
    [GeneratedCodeCallable]
    public static string Not(string? a)
    {
        a ??= "";
        var arr = new char[a.Length];
        for (int i = 0; i < a.Length; i++) arr[i] = a[i] == '1' ? '0' : '1';
        return new string(arr);
    }

    /// <summary>Equality of two boolean values (ISO §2023:8.8.4.2.2 Format 2 / §2023:8.8.4.2.8): a positionwise VALUE
    /// comparison, usage-independent, the shorter operand right-extended with boolean zeros; two zero-length
    /// operands are EQUAL. (Boolean relations are equality-only — no ordering is defined for class boolean.)</summary>
    [GeneratedCodeCallable]
    public static bool Equal(string? a, string? b)
    {
        a ??= ""; b ??= "";
        int n = System.Math.Max(a.Length, b.Length);
        for (int i = 0; i < n; i++)
            if (Bit(a, i) != Bit(b, i)) return false;
        return true;
    }

    /// <summary>The truth value of a boolean value used as a condition (ISO §2023:8.8.4.3.4 GR1 — a simple boolean
    /// condition is true iff the value is boolean 1). The bind guarantees a length-1 operand (SR1); a longer
    /// value defensively tests position 1.</summary>
    [GeneratedCodeCallable]
    public static bool IsTrue(string? a) => a is { Length: > 0 } && a[0] == '1';

    /// <summary>Boolean SHIFT LEFT (ISO §2023:8.8.2 GR8, B-SHIFT-L): each position takes its immediate successor to
    /// the right; the rightmost becomes boolean 0 and the original leftmost is discarded — repeated <paramref name="k"/>
    /// times. Result length = the operand's length (rule 9). Example (Annex A Table A.2): <c>1100 B-SHIFT-L 3 = 0000</c>.</summary>
    [GeneratedCodeCallable]
    public static string ShiftLeft(string? v, long k) => Shift(v, k, circular: false, left: true);
    /// <summary>Boolean SHIFT RIGHT (ISO §2023:8.8.2 GR8, B-SHIFT-R): each position takes its immediate successor to
    /// the left; the leftmost becomes boolean 0 and the original rightmost is discarded. <c>1100 B-SHIFT-R 3 = 0001</c>.</summary>
    [GeneratedCodeCallable]
    public static string ShiftRight(string? v, long k) => Shift(v, k, circular: false, left: false);
    /// <summary>Boolean CIRCULAR SHIFT LEFT (ISO §2023:8.8.2 GR8, B-SHIFT-LC): a left rotation — the leftmost digit
    /// wraps into the rightmost position. <c>1100 B-SHIFT-LC 3 = 0110</c>.</summary>
    [GeneratedCodeCallable]
    public static string ShiftLeftCircular(string? v, long k) => Shift(v, k, circular: true, left: true);
    /// <summary>Boolean CIRCULAR SHIFT RIGHT (ISO §2023:8.8.2 GR8, B-SHIFT-RC): a right rotation — the rightmost digit
    /// wraps into the leftmost position. <c>1100 B-SHIFT-RC 3 = 1001</c>.</summary>
    [GeneratedCodeCallable]
    public static string ShiftRightCircular(string? v, long k) => Shift(v, k, circular: true, left: false);

    /// <summary>The shared shift kernel (ISO §2023:8.8.2 GR8) over the D-B1 '0'/'1' substrate, "without regard for the
    /// usage of the first operand" (rule 8). A count ≤ 0 leaves the value unchanged; a logical shift by ≥ the length
    /// yields all boolean zeros; a circular shift is periodic in the length. The result length equals the operand's
    /// length (rule 9 — the integer count contributes no positions).</summary>
    private static string Shift(string? v, long k, bool circular, bool left)
    {
        v ??= "";
        int n = v.Length;
        if (n == 0 || k <= 0) return v;
        if (circular) { k %= n; if (k == 0) return v; }
        else if (k >= n) return new string('0', n);
        var edit = new ImageEdit(v);   // the one copy-on-write edit
        var arr = edit.Buffer;
        for (long it = 0; it < k; it++)
        {
            if (left)
            {
                char first = arr[0];
                for (int i = 0; i < n - 1; i++) arr[i] = arr[i + 1];
                arr[n - 1] = circular ? first : '0';
            }
            else
            {
                char last = arr[n - 1];
                for (int i = n - 1; i > 0; i--) arr[i] = arr[i - 1];
                arr[0] = circular ? last : '0';
            }
        }
        return edit.ToImage();
    }

    /// <summary>⚖ DETERMINATION D-B5 (docs/CONFORMANCE.md §3) — the characters a boolean data item
    /// RECEIVES from a character sender. ISO §2023:14.6.8.6 transfers the data "after any necessary conversion, into the
    /// corresponding boolean positions of the receiving data item", §2023:3.21 makes a boolean character "the value zero
    /// or one", and no rule converts any other character: the standard leaves it to the implementor (§2023:14.6.13.2 GR1)
    /// calls a later reference to such content undefined). This implementation converts EACH transferred character:
    /// <c>'1'</c> to boolean one and every other character (a <c>'0'</c>, a letter, a space) to boolean zero. It is
    /// the rule the boolean OPERATORS already apply to a position outside <c>{'0','1'}</c> (<see cref="Bit"/>) and
    /// the rule an ACCEPT into a boolean item applies (<c>AcceptSource.DeviceBoolean</c>), so DISPLAY of the item
    /// and the operators over it can never disagree. Content already boolean is returned as the same instance.</summary>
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
    /// <see cref="CobolNum.FromAlphanumericSending"/>. A zero-length sender has no content to call invalid, as in <see cref="Sending"/>.</summary>
    [GeneratedCodeCallable]
    public static string MoveSending(string? v)
    {
        if (ExceptionState.DataIncompatibleChecking && CobolClass.HasNonBooleanPosition(v))
            ExceptionState.DataIncompatibleError(
                "the content of the sending operand of a MOVE to a boolean item is not boolean "
                + "(ISO §2002:14.8.24.3 GR4 d) — it would result in a false value in a boolean class condition)");
        return v ?? "";
    }

    /// <summary>THE boolean-receiver store (ISO §2023:14.6.8.6): the sending characters converted to boolean positions
    /// (<see cref="FromCharacters"/>), then left-aligned with boolean-zero fill or right truncation, or right-aligned
    /// with zero fill on the left and left truncation under JUSTIFIED (§2023:13.18.32.4 GR1/GR2). Every store into a boolean
    /// item — a MOVE, a COMPUTE result, a VALUE, a group-image bit extent — ends here, so none can deposit a
    /// character that is not a boolean value.</summary>
    [GeneratedCodeCallable]
    public static string Store(string? value, int width, bool justifiedRight) =>
        FromCharacters(CobolString.Store(value, width, justifiedRight, pad: '0'));

    /// <summary>Resize a boolean value to <paramref name="width"/> positions (ISO §2023:14.9.8.4 GR3 / §2023:14.6.8.6): the
    /// value is left-aligned, right-zero-filled when shorter, right-truncated when longer — the boolean store
    /// discipline for a COMPUTE Format-2 receiver.</summary>
    public static string Resize(string? v, int width)
    {
        v ??= "";
        if (width <= 0) return "";
        if (v.Length == width) return v;
        return v.Length > width ? v[..width] : v.PadRight(width, '0');
    }

    /// <summary>A binary operation against a figurative <c>ALL "bits"</c> operand (ISO §2023:8.3.3.6.4 GR2): the
    /// pattern <paramref name="bits"/> is repeated/truncated to the concrete operand's length, then combined —
    /// so the concrete side is evaluated ONCE (never double-rendered). The result length is the concrete
    /// operand's length (the ALL side is positionless, rule 10).</summary>
    [GeneratedCodeCallable]
    public static string AndAll(string? concrete, string bits) => CombineAll(concrete, bits, And);
    [GeneratedCodeCallable]
    public static string OrAll(string? concrete, string bits) => CombineAll(concrete, bits, Or);
    [GeneratedCodeCallable]
    public static string XorAll(string? concrete, string bits) => CombineAll(concrete, bits, Xor);

    /// <summary>Equality against a figurative <c>ALL "bits"</c> operand: the pattern materializes to the
    /// concrete operand's length (§2023:8.3.3.6.4 GR2) before the §2023:8.8.4.2.8 compare.</summary>
    public static bool EqualAll(string? concrete, string bits) =>
        Equal(concrete, Fill(bits, (concrete ?? "").Length));

    // ── The ITEM-WIDTH-carrying value (ISO §2023:14.9.8.4 GR3) ─────────────────────────────────────
    // "The number of boolean positions in the value resulting from the evaluation of boolean-expression-1 is the
    // number of boolean positions in the largest boolean item referenced in the expression." The largest ITEM is
    // a RUN-TIME quantity whenever an item's length is: a reference-modified operand B(1:N) or B(K:) is the
    // §2023:8.4.3.3.4 GR5 unique data item of the slice's positions, and a function-identifier references a temporary
    // data item (§2023:8.4.3.2.4 GR1) — BOOLEAN-OF-INTEGER's is argument-2 positions long, whatever argument-2 is.
    // So the width is carried BESIDE the bits through the same operators, and every operand's width is the
    // length of the value it actually produced: one evaluation per operand, no static guess, and a new kind of
    // run-time-length operand is counted without anyone having to teach a width table about it.

    /// <summary>A boolean ITEM operand (a data item, a reference-modified slice, or a function's temporary item):
    /// it contributes its own positions to the GR3 width.</summary>
    [GeneratedCodeCallable]
    public static CobolBoolSized Item(string? v) { v ??= ""; return new CobolBoolSized(v, v.Length); }

    /// <summary>A boolean LITERAL (or a positionless figurative) operand: its positions take part in the value
    /// (§2023:8.8.2 GR10) but it is not an ITEM, so it contributes nothing to the GR3 width.</summary>
    [GeneratedCodeCallable]
    public static CobolBoolSized Literal(string? v) => new(v ?? "", 0);

    [GeneratedCodeCallable]
    public static CobolBoolSized And(CobolBoolSized a, CobolBoolSized b) => new(And(a.Bits, b.Bits), System.Math.Max(a.ItemWidth, b.ItemWidth));
    [GeneratedCodeCallable]
    public static CobolBoolSized Or(CobolBoolSized a, CobolBoolSized b) => new(Or(a.Bits, b.Bits), System.Math.Max(a.ItemWidth, b.ItemWidth));
    [GeneratedCodeCallable]
    public static CobolBoolSized Xor(CobolBoolSized a, CobolBoolSized b) => new(Xor(a.Bits, b.Bits), System.Math.Max(a.ItemWidth, b.ItemWidth));
    [GeneratedCodeCallable]
    public static CobolBoolSized AndAll(CobolBoolSized concrete, string bits) => new(AndAll(concrete.Bits, bits), concrete.ItemWidth);
    [GeneratedCodeCallable]
    public static CobolBoolSized OrAll(CobolBoolSized concrete, string bits) => new(OrAll(concrete.Bits, bits), concrete.ItemWidth);
    [GeneratedCodeCallable]
    public static CobolBoolSized XorAll(CobolBoolSized concrete, string bits) => new(XorAll(concrete.Bits, bits), concrete.ItemWidth);
    [GeneratedCodeCallable]
    public static CobolBoolSized Not(CobolBoolSized a) => new(Not(a.Bits), a.ItemWidth);
    [GeneratedCodeCallable]
    public static CobolBoolSized ShiftLeft(CobolBoolSized v, long k) => new(ShiftLeft(v.Bits, k), v.ItemWidth);
    [GeneratedCodeCallable]
    public static CobolBoolSized ShiftRight(CobolBoolSized v, long k) => new(ShiftRight(v.Bits, k), v.ItemWidth);
    [GeneratedCodeCallable]
    public static CobolBoolSized ShiftLeftCircular(CobolBoolSized v, long k) => new(ShiftLeftCircular(v.Bits, k), v.ItemWidth);
    [GeneratedCodeCallable]
    public static CobolBoolSized ShiftRightCircular(CobolBoolSized v, long k) => new(ShiftRightCircular(v.Bits, k), v.ItemWidth);

    /// <summary>The §2023:14.9.8.4 GR3 value: the bits resized (<see cref="Resize"/>) to the largest ITEM referenced.
    /// An expression that references no item (literals / figuratives only) has no item width and keeps its own
    /// length — the receiver's store then fits it.</summary>
    [GeneratedCodeCallable]
    public static string ToItemWidth(CobolBoolSized v) => v.ItemWidth > 0 ? Resize(v.Bits, v.ItemWidth) : v.Bits;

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
        return op(concrete, Fill(bits, concrete.Length));
    }

    /// <summary>The figurative <c>ALL "bits"</c> pattern repeated (and truncated) to <paramref name="width"/>
    /// positions (ISO §2023:8.3.3.6.4 GR2). An empty pattern yields boolean zeros.</summary>
    private static string Fill(string bits, int width)
    {
        if (width <= 0) return "";
        if (bits.Length == 0) return new string('0', width);
        var sb = new System.Text.StringBuilder(width);
        while (sb.Length < width) sb.Append(bits);
        return sb.ToString()[..width];
    }
}

/// <summary>A boolean value paired with the positions of the largest boolean ITEM its expression referenced — the
/// carrier of ISO §2023:14.9.8.4 GR3's result width through the <see cref="CobolBool"/> operators. The
/// width rides BESIDE the bits because it is a run-time quantity whenever an operand's length is (a
/// reference-modified slice, a boolean function's temporary item); <see cref="CobolBool.ToItemWidth"/> applies it.</summary>
/// <param name="Bits">The '0'/'1' value (D-B1), with §2023:8.8.2 rules 9/10's lengths.</param>
/// <param name="ItemWidth">The largest ITEM's positions; 0 when only literals / figuratives were referenced.</param>
public readonly record struct CobolBoolSized(string Bits, int ItemWidth);
