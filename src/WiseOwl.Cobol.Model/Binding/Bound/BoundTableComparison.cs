// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

/// <summary>⛔ THE COMPARISON OF TWO CORRESPONDING TABLES WHOSE CAPACITIES ARE RUN-TIME VALUES, ISO §2023:14.6.9.3: "the first element of the first
/// table, if any, is compared with the first element of the other table. If they are unequal, the comparison terminates. Otherwise, the next elements
/// are compared, continuing until either inequality is detected or the last element of the table with the smallest current capacity has been compared.
/// If the two tables do not have the same current capacity, comparison continues by comparing each successive remaining element of the larger table
/// with spaces."
/// <para>For <paramref name="Var"/> = 1, 2, … to the larger of the two current capacities, the step that applies to the occurrence is asked:
/// <paramref name="Both"/> while both tables have it, <paramref name="LeftOnly"/> or <paramref name="RightOnly"/> past the smaller one. The condition
/// is true at the first occurrence whose <see cref="TableComparisonStep.Decides"/> holds and false at the first whose
/// <see cref="TableComparisonStep.Continues"/> does not. When no occurrence ends it, it is true for the equality of the tables (no step has a
/// <see cref="TableComparisonStep.Decides"/>) and false for an order.</para></summary>
/// <param name="Var">The occurrence counter, by its identity; the places of every step name it.</param>
/// <param name="LeftCount">The left table's current capacity (§2023:14.6.9.1), read when the condition is evaluated; null when the left side has no
/// table, the right one lying in an element that is itself compared with spaces.</param>
/// <param name="RightCount">The right table's current capacity; null when the right side has no table.</param>
/// <param name="Both">The step of an occurrence both tables have; null when one side has no table.</param>
/// <param name="LeftOnly">The step of a remaining element of the left table, compared with spaces; null with <paramref name="LeftCount"/>.</param>
/// <param name="RightOnly">The step of a remaining element of the right table, compared with spaces; null with <paramref name="RightCount"/>.</param>
public sealed record BoundTableComparison(MethodLocal Var, AllCount? LeftCount, AllCount? RightCount, TableComparisonStep? Both,
    TableComparisonStep? LeftOnly, TableComparisonStep? RightOnly) : BoundCondition
{
    /// <summary>The node asks for an order of the tables, not for their equality.</summary>
    public bool Orders => (LeftOnly ?? RightOnly)?.Decides is not null;

    /// <summary>The node with <paramref name="rewrite"/> applied to every condition of its steps.</summary>
    public BoundTableComparison Rewritten(Func<BoundCondition, BoundCondition> rewrite)
    {
        return this with { Both = Step(Both), LeftOnly = Step(LeftOnly), RightOnly = Step(RightOnly) };
        TableComparisonStep? Step(TableComparisonStep? s) => s is null ? null : new(s.Decides is { } d ? rewrite(d) : null, rewrite(s.Continues));
    }

    /// <summary>Every condition of the steps.</summary>
    public IEnumerable<BoundCondition> Conditions()
    {
        foreach (var step in (TableComparisonStep?[])[Both, LeftOnly, RightOnly])
        {
            if (step is null) continue;
            if (step.Decides is { } decides) yield return decides;
            yield return step.Continues;
        }
    }
}

/// <summary>What one occurrence contributes to a <see cref="BoundTableComparison"/>.</summary>
/// <param name="Decides">The occurrence's elements are in the order asked for, which makes the condition true; null when the equality of the tables is
/// asked.</param>
/// <param name="Continues">The occurrence's elements are equal, so the next occurrence is compared.</param>
public sealed record TableComparisonStep(BoundCondition? Decides, BoundCondition Continues);
