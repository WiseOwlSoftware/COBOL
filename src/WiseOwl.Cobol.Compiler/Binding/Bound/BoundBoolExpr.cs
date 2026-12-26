// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

// ── Boolean expressions (ISO §2023:8.8.2; Phase-4 track (a) increment 2) — a SEPARATE value channel from the numeric
//    BoundExpr and the DISPLAY/MOVE BoundOperand: a boolean value IS a '0'/'1' string (D-B1), combined by the
//    B-AND/B-OR/B-XOR/B-NOT operators. It never enters the numeric channel (NumericRenderer) or the string
//    channel (OperandCharacters) — the emitter routes it through BooleanRenderer over the runtime CobolBool. ─────────

/// <summary>A bound boolean expression (DESIGN §11 / ISO §2023:8.8.2).</summary>
[BoundNode]
public closed record BoundBoolExpr
{
    /// <summary>Where the source writes it (<see cref="WrittenPositions"/>); unset for a node the compiler made.</summary>
    public WrittenAt WrittenAt { get; init; }
}

/// <summary>A boolean literal <c>B"1010"</c>, decoded to its '0'/'1' bit string.</summary>
public sealed record BoundBoolLiteral(string Bits) : BoundBoolExpr;

/// <summary>A reference to a category-boolean data item (including a static ref-mod of one).</summary>
public sealed record BoundBoolRef(Place Place) : BoundBoolExpr;

/// <summary>A BOOLEAN-result function reference as a boolean-expression operand (ISO §2023:8.8.2 — "an identifier
/// referencing a boolean data item": §2023:8.4.3.1.2 makes a function-identifier an identifier and §2023:8.4.3.2.4 GR1 a
/// reference to a temporary data item, whose class/category is the function's type — §2023:15.13.1 BOOLEAN-OF-INTEGER).
/// Renders as the call's '0'/'1' string image through the ONE string channel.</summary>
public sealed record BoundBoolCall(BoundIntrinsicCall Call) : BoundBoolExpr;

/// <summary>A figurative constant as a boolean operand, <c>ZERO</c> (<c>[ALL] ZERO</c>, §2023:8.3.3.6.2 Format 1) or the Format 6 <c>ALL B"…"</c>, where another
/// operand gives it a length (ISO §2023:8.3.3.6.4 GR2): the sibling in a binary operation, the other side of a relation. The operand of a B-NOT or of a shift has the
/// length of its own rule and is a <see cref="BoundBoolLiteral"/> (<c>BooleanExpressionBinder.AtOwnLength</c>).
/// <para><paramref name="IsAllLiteral"/> is true for the Format 6 ALL literal, the operand §2023:8.8.2 rules 4 and 5 and §2023:14.9.8.3 SR3 restrict. ZERO is
/// a DISJOINT §2023:8.8.2 alternative (its ALL is Format 1's optional word, §2023:8.3.3.6.3 SR2 excludes figuratives from Format 6).</para></summary>
public sealed record BoundBoolAll(string Bits, bool IsAllLiteral = false) : BoundBoolExpr;

/// <summary>A binary boolean operation (<paramref name="Op"/> ∈ <c>'&amp;'</c> B-AND / <c>'|'</c> B-OR /
/// <c>'^'</c> B-XOR), positionwise with rule-9 right-zero-extension and rule-10 result length (§2023:8.8.2).</summary>
public sealed record BoundBoolBinary(BoundBoolExpr Left, char Op, BoundBoolExpr Right) : BoundBoolExpr;

/// <summary>Boolean negation (B-NOT) — length preserved (ISO §2023:8.8.2 GR10).</summary>
public sealed record BoundBoolNot(BoundBoolExpr Operand) : BoundBoolExpr;

/// <summary>The four boolean shift operators (ISO §2023:8.8.2, COBOL-2023): logical (fill boolean 0) or circular
/// (rotate), left or right.</summary>
public enum BoolShiftKind { Left, Right, LeftCircular, RightCircular }

/// <summary>A boolean shift/rotate (ISO §2023:8.8.2 GR8, COBOL-2023): shift <paramref name="Operand"/> by the
/// integer <paramref name="Count"/>. The result length equals the operand's length (rule 9 — the count contributes
/// no positions). NOTE the rule-7b context-sensitive precedence (a shift inheriting a preceding B-OR/B-XOR's
/// precedence) is a documented refinement — the grammar binds the shift tighter than B-AND (the unmixed default
/// case, which the Annex A Table A.2 oracle exercises).</summary>
public sealed record BoundBoolShift(BoundBoolExpr Operand, BoolShiftKind Kind, BoundExpr Count) : BoundBoolExpr;

/// <summary>A boolean expression the binder could not give a meaning to — the backend emits a loud runtime guard (§1.4).
/// ⛔ THE WRONG USE IS UNREPRESENTABLE: the constructor is private, and the node is obtainable
/// only as a <see cref="Refused"/> (the SOURCE is wrong and the site reported the rule — the one statement funnel
/// fails the compile with COBOL2362 if the statement drew no error) or as a <see cref="Carry"/> of a failure already
/// on the ledger from another value channel, which keeps its <see cref="IsUnbuilt"/> mark (an unbuilt shape is WiseOwl
/// COBOL's gap, announced by that funnel as COBOL1756). Either way it can never compile SILENTLY into a
/// run-time abort, which is what a STRING sending ALL literal (§2023:14.9.43.3 SR2) did before.</summary>
public sealed record BoundBoolError : BoundBoolExpr, IBoundErrorNode<BoundBoolError>
{
    /// <summary>The failure this node carries (<see cref="BoundFailure"/>).</summary>
    public BoundFailure Failure { get; }

    /// <summary>What could not be bound — the text of the run-time guard.</summary>
    public string Feature => Failure.Feature;

    /// <summary>True for a shape WiseOwl COBOL has not built; false for a refusal of the source.</summary>
    public bool IsUnbuilt => Failure.IsUnbuilt;

    private BoundBoolError(BoundFailure failure) { Failure = failure; }

    static BoundBoolError IBoundErrorNode<BoundBoolError>.Of(BoundFailure failure) => new(failure);
}
