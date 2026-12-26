// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>⛔ THE ENCLOSING OCCURRENCE A SEARCH'S WHEN PHRASE NAMES (ISO §2023:14.9.37.4 GR1: "The
/// subscript that is used to determine the occurrence of each superordinate table to search is specified by the user
/// in the WHEN phrases"). The WHEN condition binds through a resolver constructed over this reading
/// (<see cref="ReferenceResolver.Naming"/>), and <see cref="Named"/> is then the
/// subscripts of the enclosing tables that its FIRST committed reference to <paramref name="table"/> (or to an item
/// within it) wrote, outermost first, or null when it references none. The positions are taken from the one
/// committing subscript reading (<see cref="SubscriptBinder.ReadSubscripts"/>), never read a second time: a subscript that
/// activates a function would activate twice, and a probe (<c>Probing</c>) offers nothing for the same reason.
/// <para>A dynamic-capacity table's scan bound is one occurrence's current capacity (§2023:8.5.1.9.1), where a fixed or
/// occurs-depending table has one bound for every occurrence of the enclosing tables; and the whole table SEARCH references
/// is that occurrence's for every nested table. When a condition references the table at two occurrences,
/// the first reference in source order names it.</para>
/// <para>⛔ A SUBSCRIPT THAT BEARS A FUNCTION CARRIES ITS PRE-OPS WITH IT. Such a subscript is lowered to a D18
/// temp whose store (and the activation feeding it) the WHEN condition's per-evaluation wrapper runs INSIDE the
/// condition, but the scan bound is read BEFORE the first condition evaluation — so the positions alone name a
/// temp nobody has stored yet (a NullReferenceException on the first probe; on a repeated statement the previous
/// execution's value, silently the wrong occurrence). The occurrence's pre-ops are therefore kept too
/// (<see cref="EnclosingOccurrence.PreOps"/>) and the SEARCH runs them once ahead of the scan to determine the
/// occurrence it bounds (§2023:14.9.37.4 GR1); the WHEN condition still evaluates its own copy each time it is tried.
/// An OBJECT-PROPERTY subscript is the same shape on the OTHER pending list (<c>ProcedureBindState.PropertyOps</c>,
/// which the per-evaluation wrapper drains alongside the pre-ops), so its pending GET is kept as well
/// (<see cref="EnclosingOccurrence.PropertyOps"/>).</para></summary>
internal sealed class EnclosingOccurrenceReading(DataItem table)
{
    /// <summary>The occurrence the first committed reference names, or null when none does.</summary>
    public EnclosingOccurrence? Named { get; private set; }

    /// <summary>A committed subscript reading of <paramref name="item"/>: the first one that is <c>table</c> or lies
    /// within it, fully subscripted (a reference the arity screen refused never reaches here), keeps the leading
    /// positions that belong to the tables ENCLOSING <c>table</c>.</summary>
    public void Offer(DataItem item, IReadOnlyList<Position> indexExprs, ReadOnlySpan<BoundStatement> preOps,
        ReadOnlySpan<OoPendingPropertyOp> propertyOps)
    {
        if (Named is not null) return;
        for (DataItem? n = item; n is not null; n = n.Parent)
        {
            if (!ReferenceEquals(n, table)) continue;
            Named = new([.. indexExprs.Take(table.SubscriptArity - 1)], [.. preOps], [.. propertyOps]);
            return;
        }
    }
}
