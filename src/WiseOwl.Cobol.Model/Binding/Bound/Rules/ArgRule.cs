// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

/// <summary>One argument position's requirement: the §15.x.3 rule for that ordinal, with the clause it was read
/// from. <paramref name="Class"/> is the member <see cref="IntrinsicArgumentRules.Admissible"/> resolves.</summary>
/// <param name="Class">The classes the position admits.</param>
/// <param name="Clause">The §15.x.3 rule that states them, which a violation cites.</param>
/// <param name="NoZeroLengthClause">
/// The clause reference for "argument-N shall not be a zero-length literal" when this position carries that
/// rule, else null. Six §15 clauses state it: §2023:15.59.3 AR3 (MAX), §2023:15.63.3 AR3 (MIN), §2023:15.66.3
/// r3 (NATIONAL-OF), §2023:15.71.3 AR2 (ORD-MAX), §2023:15.72.3 AR2 (ORD-MIN) and §2023:15.85.3 AR4 (STANDARD-COMPARE, on
/// argument-1 and argument-2). Declaring it here, beside the position's class rule, makes each a table entry
/// instead of a separate copy of the check.
/// <para>
/// It is a separate clause reference and not a <c>bool</c>, because it is a different rule number from the
/// position's class rule: MAX's class rule is §2023:15.59.3 <b>r1</b> and its zero-length
/// rule is <b>r3</b>. A boolean would make the diagnostic cite r1 for an r3 violation: a citation whose text is
/// real but which points at the wrong rule.
/// </para>
/// <para>
/// It rides the position, not the function, because the clauses genuinely differ in reach: MAX/MIN/ORD-MAX/
/// ORD-MIN print <c>FUNCTION MAX ( { argument-1 } … )</c>, so "argument-1" is the whole variadic list and the
/// prohibition covers every argument (it lands on the schema's <see cref="ArgSchema.Tail"/>); NATIONAL-OF's
/// argument-1 is one ordinal of two; STANDARD-COMPARE names two ordinals and not its third.
/// </para>
/// </param>
public readonly record struct ArgRule(ArgClass Class, string Clause, string? NoZeroLengthClause = null)
{
    /// <summary>The position's predicates beyond its class kind: each is a rule of a different
    /// shape than "shall be of class X" that the §15.x.3 argument rules state and a class column structurally
    /// could not carry (a minimum or exact width in character positions, an operand-SHAPE restriction, the
    /// strongly-typed-group exclusion) each with the clause it was read from. Empty for the ordinary row.
    /// This list is the general form; <see cref="NoZeroLengthClause"/> is the one rule of the same shape that has
    /// a field of its own.</summary>
    public ArgPredicate[] Predicates { get; init; } = [];
}
