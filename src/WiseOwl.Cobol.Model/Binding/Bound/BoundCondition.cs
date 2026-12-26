// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

// ── Conditions ─────────────────────────────────────────────────────────────────────────────────────────────────

/// <summary>A bound condition: a side-effect-free predicate tree.</summary>
[BoundNode]
public closed record BoundCondition;

/// <summary>A relational comparison <c>left op right</c>: <paramref name="Op"/> is the relation (ISO §2023:8.8.4.2.2), never a
/// backend's spelling of it; the emitter spells it.</summary>
public sealed record BoundRelational(BoundOperand Left, RelationalOperator Op, BoundOperand Right) : BoundCondition
{
    /// <summary>The left operand is a selection subject, which has its value before the selection object is evaluated: "at the beginning of the execution of the EVALUATE
    /// statement" (§2023:14.9.13.4 GR3). The operands of any other relation are evaluated before the operators of both.</summary>
    public bool LeftIsSubject { get; init; }
}

/// <summary>The combination a <see cref="BoundLogical"/> makes of its operands: the logical operators AND, OR and XOR of a
/// complex condition ("The logical operators are the words AND, NOT, OR, EXCLUSIVE-OR, and XOR", ISO §2023:8.7.6; NOT is
/// <see cref="BoundNot"/>), and the exclusive OR the EVALUATE desugar also uses. The bound tree carries the operation, never a
/// backend's operator text.</summary>
public enum LogicalOperator
{
    And,
    Or,
    Xor,
}

/// <summary>A logical combination (<see cref="LogicalOperator"/>) of sub-conditions; an <see cref="LogicalOperator.And"/> of no
/// operands is true.</summary>
public sealed record BoundLogical(LogicalOperator Op, IReadOnlyList<BoundCondition> Operands) : BoundCondition;

/// <summary>Logical negation.</summary>
public sealed record BoundNot(BoundCondition Operand) : BoundCondition;

/// <summary>A simple boolean condition (ISO §2023:8.8.4.3): a boolean expression of length 1 used as a condition,
/// true iff its value is boolean 1 (GR1). Negation composes via <see cref="BoundNot"/>.</summary>
public sealed record BoundBooleanCondition(BoundBoolExpr Expr) : BoundCondition;

/// <summary>A level-88 condition-name membership test over its (already-resolved) conditional variable place.</summary>
public sealed record BoundCondition88(Place Parent, Condition88 Condition, bool CheckRangeInvalid = false) : BoundCondition, IBoundImplicitOperands
{
    /// <summary>The relation of the conditional variable to a single value of the condition-name. A condition-name condition is
    /// equality (§2023:8.8.4.5.3); SEARCH ALL asks on which side of the value a key lies (<see cref="SearchKeyTest.Relate"/>).</summary>
    public RelationalOperator Relation { get; init; } = RelationalOperator.Equal;

    /// <summary>A condition-name reference names the condition-name, not its conditional variable, which the test reads on the statement's
    /// behalf (X3.23-1985 USE FOR DEBUGGING general rule 5: "explicitly references").</summary>
    public IEnumerable<object> ImplicitOperands => [Parent];
}

/// <summary>An alphanumeric/national THRU-range membership test (the EVALUATE WHEN <c>lo THRU hi</c> form, and the
/// carrier for EC-RANGE-INVALID checking): <c>Left</c> is within [<c>Lo</c>, <c>Hi</c>] in the effective collating
/// sequence. When <paramref name="CheckInvalid"/> and <c>lo</c> collates after <c>hi</c> (§2023:14.7.8 GR2) the nonfatal
/// EC-RANGE-INVALID is set and the range is treated as empty: realized by the runtime <c>CobolString.ThruMember</c>
/// (the empty behaviour is already emergent from the inclusive-bound test, so only the EC-set is added).
/// <para><paramref name="Collation"/> is the collating sequence alphabet-name-1 of the range's <c>IN</c> phrase names (its carrier's
/// identity, <see cref="RangeCollationId"/>), or null when the phrase is absent. §2023:14.7.8 GR2 makes it the ordering outright ("the collating sequence used for range
/// evaluation is the collating sequence defined by that alphabet") so it overrides the implementor default, which
/// for this compiler is the PROGRAM COLLATING SEQUENCE: a range under <c>IN STANDARD-1</c> collates natively even
/// inside a program whose PCS reorders the alphabet. The identity of the carrier the one resolver made rides here
/// (<c>SpecialNamesBinder.TryResolveRangeAlphabet</c>), so the renderer looks no alphabet-name up.</para>
/// <para>A RANGE WITH an <c>IN</c> phrase always binds to this node, checked or not, because the alternative
/// lowering (a pair of <c>BoundRelational</c>s) has nowhere to put a per-range collating sequence: a relation's
/// sequence is derived from its operands' categories, which is exactly the rule the IN phrase overrides. The
/// unchecked rendering of this node is the same inclusive <c>Compare</c> pair that lowering produced.</para>
/// <para><paramref name="HighSteps"/> are what evaluating <c>Hi</c> activates, run when the pair's second relation is reached
/// (§2023:14.9.13.4 GR4a.5's AND, §2023:8.8.4.13 GR1 and GR2); null when it activates nothing, and under
/// <paramref name="CheckInvalid"/>, whose question is asked of both ends.</para></summary>
public sealed record BoundRangeMembership(BoundOperand Left, BoundOperand Lo, BoundOperand Hi, bool CheckInvalid,
    RangeCollationId? Collation = null, IReadOnlyList<BoundStatement>? HighSteps = null) : BoundCondition;

/// <summary>A sign condition: <paramref name="Expr"/> IS [NOT] {POSITIVE | NEGATIVE | ZERO}. <paramref
/// name="Format2Float"/> marks the ISO §2023:8.8.4.7 Format 2 form, a bare (unparenthesized) standard
/// floating-point data-name, which tests the IEEE sign BIT (§2023:8.8.4.7.4 GR2: +0.0 IS POSITIVE, −0.0 IS
/// NEGATIVE) rather than the Format-1 algebraic value.</summary>
public sealed record BoundSignCondition(BoundExpr Expr, char Kind, bool Negated, bool Format2Float = false) : BoundCondition;   // Kind: P/N/Z

/// <summary>The §2023:8.8.4.8 omitted-argument condition (program, function and method forms):
/// <c>data-name-1 IS [NOT] OMITTED</c> over a formal parameter of this source element, rendered from the
/// formal's <see cref="OmittedProbe"/>, the one presence fact (a program/function formal's null carrier, a
/// method formal's presence parameter) that GR1c's transitive forwarding reads too.</summary>
public sealed record BoundOmittedCondition(OmittedProbe Probe, bool Negated) : BoundCondition;

/// <summary>A class condition: <paramref name="Operand"/> IS [NOT] {NUMERIC | ALPHABETIC | ALPHABETIC-UPPER |
/// ALPHABETIC-LOWER, BOOLEAN} (ISO §2023:8.8.4.4). <paramref name="ClassKind"/> is one of
/// <see cref="WiseOwl.Cobol.Compiler.Binding.Bound.Rules.ClassConditionModel"/>'s kind constants (N, A, U, L, B) which is also the tag
/// its §2023:8.8.4.4.3 operand rules are keyed on. The class-name and alphabet-name alternatives have their own
/// bound nodes (<see cref="BoundUserClassCondition"/>, <see cref="BoundCodedSetClassCondition"/>).</summary>
public sealed record BoundClassCondition(BoundOperand Operand, char ClassKind, bool Negated) : BoundCondition;

/// <summary>A user-defined class condition (ISO §2023:8.8.4.4 with a SPECIAL-NAMES class-name, §2023:12.3.7): true when
/// the operand consists entirely of <paramref name="Members"/> (the clause's literals expanded at bind time).</summary>
public sealed record BoundUserClassCondition(BoundOperand Operand, string Members, bool Negated) : BoundCondition;

/// <summary>A class condition whose class is an alphabet-name (ISO §2023:8.8.4.4.4 GR3a): true when
/// the operand's content consists entirely of characters in the coded character set the alphabet identifies
/// (§2023:12.3.7.4 GR7 Table 6, never a LOCALE alphabet, §2023:8.8.4.4.3 SR2). <paramref name="Kind"/> is the runtime
/// membership test (<c>CobolClass.CodedSetKind</c>): Ascii for STANDARD-1/2 (the 128 ISO/IEC 646 IRV characters);
/// ScalarValues for UCS-4 / UTF-8 (every character except an unpaired surrogate); AllNative for NATIVE / UTF-16 /
/// a literal-phrase alphabet (GR7 k4 puts every native character in the set, so the test is true for any content;
/// this is deliberate, because the character set is total even though the collating sequence is remapped).</summary>
public sealed record BoundCodedSetClassCondition(BoundOperand Operand, string Kind, bool Negated) : BoundCondition;

/// <summary>Stage one of a VALIDATE statement for an item whose PICTURE asks something of single character positions: an edited item, and an
/// alphanumeric one with an 'A' or a '9' among its symbols (<c>PIC A9XX</c>, §2023:13.18.40.4 GR14 NOTE 1) (ISO §2023:14.9.50.4 GR6 a: "checked for compatibility with the PICTURE, SIGN,
/// and USAGE clauses"): true when the content of <paramref name="Operand"/> is one its PICTURE admits. §2023:13.18.40.4 GR15 says what each symbol's character position "will be checked to contain" (an insertion symbol its
/// character, 'A' an alphabetic character, '9' a digit, a suppression or floating symbol what editing leaves there), which for a numeric-edited
/// picture is the content being a possible result of editing (the test §2023:14.6.13.2 GR4 makes of a de-editing sender); a format-2 picture is
/// checked under the locale current at the check (GR19). <paramref name="Positions"/> is the character-string whose symbols are asked one position
/// at a time, for the categories without zero suppression and floating insertion; null for a numeric-edited item. No COBOL condition spells it: the VALIDATE binder alone binds it.</summary>
public sealed record BoundPictureConformance(BoundFieldOperand Operand, string? Positions) : BoundCondition;

/// <summary>A condition the binder could not resolve: the backend emits a loud runtime guard.</summary>
public sealed record BoundConditionError : BoundCondition, IBoundErrorNode<BoundConditionError>
{
    /// <summary>The failure this node carries (<see cref="BoundFailure"/>).</summary>
    public BoundFailure Failure { get; }

    /// <summary>What could not be bound: the text of the run-time guard.</summary>
    public string Feature => Failure.Feature;

    private BoundConditionError(BoundFailure failure) { Failure = failure; }

    static BoundConditionError IBoundErrorNode<BoundConditionError>.Of(BoundFailure failure) => new(failure);

    /// <summary>The condition channel's ledger names the condition form under its own descriptor (COBOL2319,
    /// <c>UnreportedConditionRefusal</c>): a program that compiles contains no condition error node.</summary>
    static Editions.Diagnostics.DiagnosticDescriptor IBoundErrorNode<BoundConditionError>.RefusalLedger =>
        Editions.Diagnostics.DiagnosticCatalog.UnreportedConditionRefusal;

    static string IBoundErrorNode<BoundConditionError>.RefusalNote(string feature) => $"the condition form {feature}";
}

/// <summary>A condition carrying the user-defined-function <paramref name="Activations"/> its
/// <paramref name="Inner"/> predicate consumes, for a conditionally or repeatedly evaluated window: each
/// activation runs once per evaluation of this condition, a function-identifier "references a temporary data
/// item whose value is determined when the function is referenced at runtime" (ISO §2023:8.4.3.2.4 GR1) and its
/// arguments are evaluated "at the beginning of the evaluation of the function-identifier" (§2023:8.4.3.2.4 GR6a), and
/// functions in conditions are evaluated "if and when the conditions containing them are evaluated"
/// (§2023:8.8.4.13 GR2). The binder attaches the statement-pending activations here instead of the once-per-statement
/// hoist at every such window: a PERFORM UNTIL / VARYING UNTIL condition (re-evaluated per iteration, §2023:14.9.28),
/// a SEARCH / SEARCH ALL WHEN condition (per pass, §2023:14.9.37), an EVALUATE selection-object term (per WHEN
/// consideration, §2023:14.9.13), and a non-first AND/OR combined-condition operand (§2023:8.8.4.13 GR1 short-circuit).
/// The renderer emits an immediately-invoked <c>Func&lt;bool&gt;</c> so the activations execute exactly when the
/// C# condition text evaluates, including inside loop headers and short-circuited <c>&amp;&amp;</c>/<c>||</c>
/// chains. This is the one deliberate exception to the "side-effect-free predicate tree" contract above; the
/// activations are the same lowering the hoist uses (one mechanism).
/// <para><paramref name="Activations"/> is <see cref="BoundStatement"/>, not <see cref="BoundCallProgram"/>,
/// because the statement-pending list it drains from carries both pre-op kinds (see
/// <c>ProcedureBindState.PendingPreOps</c>): a user-function activation, and the §2023:15.4 temporary store of a
/// subscript that contains a function. The window rule is identical for both (§2023:8.8.4.13 GR2 governs "functions",
/// not one spelling of them), so both use the same machinery.</para></summary>
public sealed record BoundUdfEvaluated(IReadOnlyList<BoundStatement> Activations, BoundCondition Inner)
    : BoundCondition;
