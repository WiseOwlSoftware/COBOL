// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>The census of one lowered module (<see cref="EmitCensus.Of"/>).</summary>
/// <param name="Families">The number of nodes per origin family, in <see cref="EmitFamily"/> order; a family with no node is absent. <see cref="EmitFamily.None"/> appears when a
/// node names it: the checker and <see cref="Admission"/> decline it.</param>
public sealed record EmitTreeCensus(ImmutableSortedDictionary<EmitFamily, int> Families)
{
    /// <summary>The families that built at least one node, in <see cref="EmitFamily"/> order (the census's <c>families_used</c>).</summary>
    public IEnumerable<EmitFamily> FamiliesUsed => Families.Keys;
}

/// <summary>
/// THE CENSUS OF A LOWERED MODULE (kb/Work PB6861; the Cecil parity plan's section 4.1 W1-5, section 2.5): which families built the nodes of the tree that would be printed, and how
/// many each built. It is the walk <see cref="Admission"/> decides from (<see cref="EmitAttribution"/>, which reads each node's own <see cref="EmitNode.Origin"/>), never a pre-scan
/// of the bound tree, so the families reported are the families the printer would meet. The backend writes <c>FamiliesUsed</c> beside a compile, which
/// the architecture oracle's observation reads.
/// </summary>
public static class EmitCensus
{
    /// <summary>The census of <paramref name="module"/>: every node <see cref="EmitAttribution.Walk"/> attributes, by its origin family.</summary>
    public static EmitTreeCensus Of(EmitModule module)
    {
        var families = new SortedDictionary<EmitFamily, int>();
        EmitAttribution.Walk(module, node =>
        {
            families[node.Family] = families.GetValueOrDefault(node.Family) + 1;
            return true;
        });
        return new(families.ToImmutableSortedDictionary());
    }
}
