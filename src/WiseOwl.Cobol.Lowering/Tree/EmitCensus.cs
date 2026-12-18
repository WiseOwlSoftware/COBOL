// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>What one family contributed to a module: how many nodes name it as their <see cref="EmitNode.Origin"/>, and how many of those are raw text
/// (<see cref="UnconvertedStatements"/>, <see cref="UnconvertedExpr"/>).</summary>
/// <param name="Nodes">Every node of the family, raw ones included.</param>
/// <param name="RawNodes">The raw-text nodes among them.</param>
public readonly record struct FamilyNodeCount(int Nodes, int RawNodes);

/// <summary>The census of one lowered module (<see cref="EmitCensus.Of"/>).</summary>
/// <param name="Families">The count per origin family, in <see cref="EmitFamily"/> order; a family with no node is absent. <see cref="EmitFamily.None"/> and
/// <see cref="EmitFamily.Unconverted"/> appear when a node names them: they are what the checker and <see cref="Admission"/> decline.</param>
/// <param name="RawSites">For each raw-text emitter that recorded a node, how many nodes it recorded: the dynamic count the plan's section 2.5 reports every night, so the hatch's
/// shrinking is visible per member.</param>
public sealed record EmitTreeCensus(ImmutableSortedDictionary<EmitFamily, FamilyNodeCount> Families, ImmutableSortedDictionary<string, int> RawSites)
{
    /// <summary>The families that built at least one node, in <see cref="EmitFamily"/> order (the census's <c>families_used</c>).</summary>
    public IEnumerable<EmitFamily> FamiliesUsed => Families.Keys;

    /// <summary>Every raw-text node of the module.</summary>
    public int RawNodes => Families.Values.Sum(static c => c.RawNodes);
}

/// <summary>
/// THE CENSUS OF A LOWERED MODULE (kb/Work PB6861; the Cecil parity plan's section 4.1 W1-5, section 2.5): which families built the nodes of the tree that would be printed, and how
/// many of the nodes are still raw text. It is the walk <see cref="Admission"/> decides from (<see cref="EmitAttribution"/>, which reads each node's own <see cref="EmitNode.Origin"/>), never a pre-scan
/// of the bound tree, so the families reported are the families the printer would meet. The backend writes <c>FamiliesUsed</c> beside a compile, which
/// the architecture oracle's observation reads.
/// </summary>
public static class EmitCensus
{
    /// <summary>The census of <paramref name="module"/>: every node <see cref="EmitAttribution.Walk"/> attributes, by its origin family, a recording's converted nodes among them (a
    /// family that converts a statement is census-visible, kb/Work PB6861, and a recording's text is still its one raw node).</summary>
    public static EmitTreeCensus Of(EmitModule module)
    {
        var families = new SortedDictionary<EmitFamily, FamilyNodeCount>();
        var sites = new SortedDictionary<string, int>(StringComparer.Ordinal);
        EmitAttribution.Walk(module, node =>
        {
            families.TryGetValue(node.Family, out FamilyNodeCount count);
            families[node.Family] = new FamilyNodeCount(count.Nodes + 1, count.RawNodes + (node.Raw ? 1 : 0));
            if (node.Raw)
            {
                string site = node.Site ?? "(no site)";
                sites[site] = sites.GetValueOrDefault(site) + 1;
            }
            return true;
        });
        return new(families.ToImmutableSortedDictionary(), sites.ToImmutableSortedDictionary(StringComparer.Ordinal));
    }
}
