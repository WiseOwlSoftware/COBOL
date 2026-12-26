// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;


/// <summary>⛔ THE STATIC LENGTHS OF A BOOLEAN VALUE, asked of the bound expression: the length of the result (ISO §2023:8.8.2 rules 9 and 10), the
/// most positions an argument can have, and whether every referenced item has length 1 (§2023:8.8.4.3.3 SR1).</summary>
internal static class BooleanLengths
{
    // ⚠ TWO STATIC LENGTH QUESTIONS RIDE THIS NODE SHAPE, AND THEY ARE TWO DIFFERENT RULES — do not fold them. The length a value HAS is
    // that of the run-time string (BooleanRenderer.Node), in COMPUTE as elsewhere (§2023:14.9.8.4 GR3).
    // BoolResultLength is §2023:8.8.2 rules 9/10's RESULT length, which counts a literal's own positions (§2023:14.9.13.3
    // SR6's "results in one boolean character" turns on it). BoolExprAllLengthOne is §2023:8.8.4.3.3 SR1's "shall
    // reference only boolean items of length 1", a property of EVERY referenced item rather than of the result.
    // Both read an operand's length through ONE reader, StaticBoolRefLength.

    /// <summary>The static width of a boolean-result function reference — BOOLEAN-OF-INTEGER's argument-2 (§2023:15.13.4
    /// r1 "a boolean item of length argument-2") when it is a numeric literal; null when the length is a runtime
    /// value (the §2023:8.8.4.3.3 SR1 length-1 test and the §2023:14.9.13.3 SR6 test then fail OPEN — no false rejection).</summary>
    internal static int? StaticBoolCallWidth(BoundBoolCall c) =>
        c.Call.Sig.Id == IntrinsicFunction.BooleanOfInteger && c.Call.Args.Count == 2
        && c.Call.Args[1] is BoundNumericLiteral { Text: { } t }
        // THE ONE integer-literal reader: an int.TryParse read an 11-digit length as "runtime" and
        // the length-1 tests failed open; saturated, it is a static width that is not 1.
        && HostIntegers.TryHostValue(t, out int w) ? w : null;

    /// <summary>The COMPILE-TIME length of a boolean item operand, or null when it is a run-time quantity. A
    /// reference-modified operand is the §2023:8.4.3.3.4 GR5 unique data item of the SLICE's positions
    /// (<see cref="RefModPlace.StaticLength"/>) — never its inner item's full length, which is what the deleted
    /// <c>RefModLen</c> substituted for an unknown slice (`IF B(1:N)` over a PIC 1(8) item would be
    /// rejected by SR1 as an 8-position operand). OperandPic — a bit group's as-if 1(m).</summary>
    internal static int? StaticBoolRefLength(BoundBoolRef r) =>
        r.Place is RefModPlace rm ? rm.StaticLength(rm.StaticInnerPositions) : r.Place.Item.OperandPic?.Length;

    /// <summary>The most boolean positions a boolean argument can have when it is read, or null when its description bounds none (an ANY LENGTH
    /// or dynamic-length item, a function whose length is a run-time value). A position is one bit of the value whatever the usage, so
    /// this is no count of storage characters (<see cref="DataItemLayout.extension(DataItem).ImageWidth"/> packs a usage-bit item eight to a character).</summary>
    internal static int? GreatestPositions(BoundOperand boolean) => boolean switch
    {
        BoundStringLiteral literal => literal.Value.Length,
        BoundBoolOperand { Expr: var expression } => BoolResultLength(expression),
        BoundComputedOperand { Expr: BoundIntrinsicCall call } => StaticBoolCallWidth(new BoundBoolCall(call)),
        BoundFieldOperand { Place: RefModPlace slice } => slice.StaticLength(slice.StaticInnerPositions) ?? slice.StaticInnerPositions,
        BoundFieldOperand { Place.Item: { IsAnyLength: true } or { IsDynamicLength: true } } => null,
        BoundFieldOperand { Place.Item.OperandPic: { Category: PicCategory.Boolean } pic } => pic.Length,
        _ => null,
    };

    /// <summary>SR1 check: every ITEM and LITERAL in the boolean expression has length 1 (§2023:8.8.4.3.3 SR1). ALL
    /// figuratives are positionless (they materialize to length 1 against a length-1 sibling) — they pass.</summary>
    internal static bool BoolExprAllLengthOne(BoundBoolExpr e) => e switch
    {
        BoundBoolLiteral l => l.Bits.Length == 1,
        // A run-time-length slice fails OPEN, exactly as a run-time-length function result does below: SR1 is a
        // syntax rule and its length is unknowable at compile time.
        BoundBoolRef r => StaticBoolRefLength(r) is { } len ? len == 1 : r.Place is RefModPlace,
        BoundBoolBinary b => BoolExprAllLengthOne(b.Left) && BoolExprAllLengthOne(b.Right),
        BoundBoolNot n => BoolExprAllLengthOne(n.Operand),
        BoundBoolShift s => BoolExprAllLengthOne(s.Operand),   // shift preserves length (rule 9)
        BoundBoolCall c => (StaticBoolCallWidth(c) ?? 1) == 1,   // a runtime-length result fails open
        BoundBoolAll => true,   // positionless — materializes to the sibling's length
        _ => true,              // error nodes already reported
    };

    /// <summary>ISO §2023:8.8.2 rules 9 and 10 — the number of boolean positions the RESULT of a boolean expression
    /// occupies: r10 "a boolean value whose length shall be the number of boolean positions of the larger item
    /// referenced in that operation", r9 the shift's "the number of boolean positions of the first item
    /// referenced". <see langword="null"/> when the length is POSITIONLESS (figurative ZERO / <c>ALL B"…"</c>,
    /// which materialize to the sibling's length — §2023:8.3.3.6.4 GR4) or is not statically known (a boolean
    /// function whose length argument is a run-time value).
    /// <para>This is the length §2023:14.9.13.3 SR6 turns on ("a boolean expression that results in one boolean
    /// character"): a boolean literal counts with its own length (<c>EVALUATE TRUE WHEN B"1"</c> vs <c>WHEN B"01"</c> differ on it, and the difference is a Table-15
    /// verdict).</para></summary>
    internal static int? BoolResultLength(BoundBoolExpr e) => e switch
    {
        BoundBoolLiteral l => l.Bits.Length,
        BoundBoolRef r => StaticBoolRefLength(r),              // null for a run-time-length slice
        BoundBoolNot n => BoolResultLength(n.Operand),
        BoundBoolShift s => BoolResultLength(s.Operand),      // r9 — the FIRST item's positions
        BoundBoolBinary b => LargerOf(BoolResultLength(b.Left), BoolResultLength(b.Right)),   // r10
        BoundBoolCall c => StaticBoolCallWidth(c),
        BoundBoolAll => null,                                  // positionless (§2023:8.3.3.6.4 GR4)
        _ => null,                                             // error nodes already reported
    };

    /// <summary>r10's "the larger item referenced" with a positionless operand contributing nothing.</summary>
    internal static int? LargerOf(int? a, int? b) => a is null ? b : b is null ? a : System.Math.Max(a.Value, b.Value);
}
