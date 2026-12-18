// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>One node of a module and the family it is attributed to (<see cref="EmitAttribution.Walk"/>).</summary>
/// <param name="Family">The family that built the node (<see cref="EmitNode.Origin"/>).</param>
/// <param name="Kind">The node's kind.</param>
/// <param name="Span">The COBOL statement the node lies in, or null outside every <see cref="StatementScope"/>.</param>
public readonly record struct AttributedNode(EmitFamily Family, string Kind, StatementSpan? Span);

/// <summary>
/// ⛔ THE ONE ATTRIBUTION WALK OF A MODULE (kb/Work PB6855, PB6861): every node of the tree that would be printed, with the family its own <see cref="EmitNode.Origin"/> names,
/// read through the generated description of each kind's state (<see cref="EmitShape"/>), never a pre-scan of the bound tree. <see cref="Admission"/> decides from it whether the
/// IL emitter takes the module, and <see cref="EmitCensus"/> counts it, so the two cannot disagree on which nodes the tree holds.
/// <para>The units are walked first, then the module's declaration.</para>
/// </summary>
public static class EmitAttribution
{
    /// <summary>Walk <paramref name="module"/>, handing each node to <paramref name="node"/> when the walk leaves it (its children first); the walk stops once
    /// <paramref name="node"/> returns false.</summary>
    public static void Walk(EmitModule module, Func<AttributedNode, bool> node)
    {
        ArgumentNullException.ThrowIfNull(module);
        var walker = new Walker(node);
        foreach (EmitUnit unit in module.Units)
            walker.Child("", unit.Body);
        walker.Child("", module.Declaration);
    }

    private sealed class Walker(Func<AttributedNode, bool> visit) : IEmitShapeSink
    {
        /// <summary>One node being described: its kind, the statement it lies in, and the family its origin names.</summary>
        private readonly record struct Frame(string Kind, EmitFamily Family, StatementSpan? Span);

        private readonly List<Frame> _stack = [];
        private EmitNode? _entering;
        private bool _stopped;

        /// <summary>The walk reads a node's origin and statement from the node itself (<see cref="Child"/>), so it is handed no scalar.</summary>
        public bool DescribesScalars => false;

        public void Begin(string kind)
        {
            EmitNode node = _entering!;
            StatementSpan? outer = _stack.Count > 0 ? _stack[^1].Span : null;
            _stack.Add(new Frame(kind, node.Origin, node is StatementScope scope ? scope.Span : outer));
        }

        public void End()
        {
            Frame frame = _stack[^1];
            _stack.RemoveAt(_stack.Count - 1);
            if (_stopped) return;
            if (!visit(new AttributedNode(frame.Family, frame.Kind, frame.Span))) _stopped = true;
        }

        public void Scalar(string name, object? value) { }

        /// <summary>A child node is described; an <see cref="EmitValue"/> (a type, a member reference, a local, a label) is not: it states no origin, so it is no
        /// node of a family, and it holds only values and scalars, so no node lies under it. A program's tree holds a type under nearly every expression, and
        /// describing each cost more than the nodes did (kb/Work PB7254).</summary>
        public void Child(string name, object? node)
        {
            if (node is not EmitNode n || _stopped) return;
            _entering = n;
            EmitShape.Describe(n, this);
        }

        public void BeginList(string name, int count) { }

        public void EndList() { }

        public void Item(object? node) => Child("", node);

        public void ScalarItem(object? value) { }
    }
}
