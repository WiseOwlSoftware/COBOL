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
/// many of the nodes are still raw text. It is the same walk <see cref="Admission"/> makes (the shape walk reads each node's own <see cref="EmitNode.Origin"/>), never a pre-scan
/// of the bound tree, so the families reported are the families the printer would meet. <c>scripts/arch/cil_census.py</c> reads it through the architecture oracle's
/// <c>cil-census</c> verb.
/// </summary>
public static class EmitCensus
{
    /// <summary>The census of <paramref name="module"/>.</summary>
    public static EmitTreeCensus Of(EmitModule module)
    {
        ArgumentNullException.ThrowIfNull(module);
        var walker = new Walker();
        foreach (EmitUnit unit in module.Units)
            EmitShape.Describe(unit.Body, walker);
        EmitShape.Describe(module.Declaration, walker);
        return walker.Result();
    }

    private sealed class Walker : IEmitShapeSink
    {
        private sealed class Frame(string kind)
        {
            public readonly string Kind = kind;
            public EmitFamily Family;
            public bool IsNode;
            public string? Site;
        }

        private readonly Stack<Frame> _stack = new();
        private readonly SortedDictionary<EmitFamily, FamilyNodeCount> _families = [];
        private readonly SortedDictionary<string, int> _sites = new(StringComparer.Ordinal);

        public EmitTreeCensus Result() =>
            new(_families.ToImmutableSortedDictionary(), _sites.ToImmutableSortedDictionary(StringComparer.Ordinal));

        public void Begin(string kind) => _stack.Push(new Frame(kind));

        public void End()
        {
            Frame frame = _stack.Pop();
            if (!frame.IsNode) return;   // a type or a member reference states no origin: it is no node of a family
            bool raw = frame.Kind is nameof(UnconvertedStatements) or nameof(UnconvertedExpr) or nameof(UnconvertedMembers);
            _families.TryGetValue(frame.Family, out FamilyNodeCount count);
            _families[frame.Family] = new FamilyNodeCount(count.Nodes + 1, count.RawNodes + (raw ? 1 : 0));
            if (raw)
            {
                string site = frame.Site ?? "(no site)";
                _sites[site] = _sites.GetValueOrDefault(site) + 1;
            }
        }

        public void Scalar(string name, object? value)
        {
            if (_stack.Count == 0) return;
            Frame top = _stack.Peek();
            switch (name, value)
            {
                case ("Origin", EmitFamily origin): top.Family = origin; top.IsNode = true; break;
                case ("Site", string site) when top.Kind is nameof(UnconvertedStatements) or nameof(UnconvertedExpr) or nameof(UnconvertedMembers): top.Site = site; break;
            }
        }

        public void Child(string name, object? node)
        {
            if (node is not null) EmitShape.Describe(node, this);
        }

        public void BeginList(string name, int count) { }

        public void EndList() { }

        public void Item(object? node) => Child("", node);

        /// <summary>A recording's converted nodes (<see cref="RecordedOperation.Node"/>, the statements, and <see cref="RecordedOperation.Holes"/>, the expressions of a recorded line;
        /// kb/Work PB6863) are walked where the recording stands, as <see cref="EmitTreeChecker"/> checks them: a family that converts a statement is census-visible
        /// (kb/Work PB6861 review R3-1), and a recording's text is still its one raw node.</summary>
        public void ScalarItem(object? value)
        {
            if (value is not RecordedOperation op) return;
            if (op.Node is not null) EmitShape.Describe(op.Node, this);
            if (!op.Holes.IsDefaultOrEmpty)
                foreach (EmitNode hole in op.Holes) EmitShape.Describe(hole, this);
        }
    }
}
