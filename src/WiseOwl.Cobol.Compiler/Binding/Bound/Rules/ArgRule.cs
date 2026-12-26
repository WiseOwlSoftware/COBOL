// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

/// <summary>One argument POSITION's requirement — the §15.x.3 rule for that ordinal, with the clause it was read
/// from. <paramref name="Class"/> is the member <see cref="IntrinsicArgumentRules.Admissible"/> resolves.</summary>
/// <param name="NoZeroLengthClause">
/// The clause reference for "argument-N shall not be a zero-length literal" when this position carries that
/// rule, else null SIX §15 clauses state it — §2023:15.59.3 AR3 (MAX), §2023:15.63.3 AR3 (MIN), §2023:15.66.3
/// r3 (NATIONAL-OF), §2023:15.71.3 AR2 (ORD-MAX), §2023:15.72.3 AR2 (ORD-MIN) and §2023:15.85.3 AR4 (STANDARD-COMPARE, on
/// argument-1 AND argument-2) — and exactly ONE was enforced, hand-written inside <c>CheckRepertoireArgs</c> for
/// NATIONAL-OF alone. Declaring it HERE, beside the position's class rule, makes the seventh clause a one-line
/// table edit instead of a seventh copy of the check (<c>feedback_one_rule_one_place</c>, CLAUDE.md rule 5).
/// <para>
/// ⛔ IT IS A SEPARATE CLAUSE REFERENCE AND NOT A <c>bool</c>, because it is a DIFFERENT RULE NUMBER from the
/// position's class rule in every one of the six: MAX's class rule is §2023:15.59.3 <b>r1</b> and its zero-length
/// rule is <b>r3</b>. A boolean would have made the diagnostic cite r1 for an r3 violation — a citation that
/// passes <c>cite.py --check</c> (the text is real) while pointing at the wrong rule, which is the precise
/// failure mode CLAUDE.md rule 1 exists for.
/// </para>
/// <para>
/// ⚠ It rides the POSITION, not the function, because the clauses genuinely differ in reach: MAX/MIN/ORD-MAX/
/// ORD-MIN print <c>FUNCTION MAX ( { argument-1 } … )</c>, so "argument-1" IS the whole variadic list and the
/// prohibition covers every argument (it lands on the schema's <see cref="ArgSchema.Tail"/>); NATIONAL-OF's
/// argument-1 is one ordinal of two; STANDARD-COMPARE names two ordinals and not its third.
/// </para>
/// </param>
public readonly record struct ArgRule(ArgClass Class, string Clause, string? NoZeroLengthClause = null)
{
    /// <summary>The position's predicates BEYOND its class kind: each is a rule of a different
    /// SHAPE than "shall be of class X" that the §15.x.3 argument rules state and a class column structurally
    /// could not carry — a minimum or exact WIDTH in character positions, an operand-SHAPE restriction, the
    /// strongly-typed-group exclusion — each with the clause it was read from. Empty for the ordinary row.
    /// <see cref="NoZeroLengthClause"/> predates the list and stays as it is; a second boolean-with-clause
    /// would have been the second copy of the same idea, so the list is the general form and the older field
    /// the one instance that was already written down.</summary>
    public ArgPredicate[] Predicates { get; init; } = [];
}
