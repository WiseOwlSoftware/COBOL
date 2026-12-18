// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>One node of a module and the family it is attributed to (<see cref="EmitAttribution.Walk"/>).</summary>
/// <param name="Family">The family that built the node (<see cref="EmitNode.Origin"/>).</param>
/// <param name="Kind">The node's kind.</param>
/// <param name="Span">The COBOL statement the node lies in, or null outside every <see cref="StatementScope"/>.</param>
public sealed record AttributedNode(EmitFamily Family, string Kind, StatementSpan? Span);

/// <summary>
/// ⛔ THE ONE ATTRIBUTION WALK OF A MODULE (kb/Work PB6855, PB6861): every node of the tree that would be printed, with the family its own <see cref="EmitNode.Origin"/> names,
/// read through the generated description of each kind's state (<see cref="EmitShape"/>), never a pre-scan of the bound tree. <see cref="Admission"/> decides from it whether the
/// IL emitter takes the module, and <see cref="EmitCensus"/> counts it, so the two cannot disagree on which nodes the tree holds.
/// <para>The units are walked first, then the module's declaration.</para>
/// </summary>
public static class EmitAttribution
{
    /// <summary>Walk <paramref name="module"/>, handing each node to <paramref name="node"/> when the walk leaves it (its children first) and each module type a node names to
    /// <paramref name="type"/> with the statement it lies in; the walk stops once <paramref name="node"/> returns false.</summary>
    public static void Walk(EmitModule module, Func<AttributedNode, bool> node, Action<ModuleType, StatementSpan?>? type = null)
    {
        ArgumentNullException.ThrowIfNull(module);
        var walker = new Walker(node, type);
        foreach (EmitUnit unit in module.Units)
            walker.Child("", unit.Body);
        walker.Child("", module.Declaration);
    }

    private sealed class Walker(Func<AttributedNode, bool> visit, Action<ModuleType, StatementSpan?>? onType) : IEmitShapeSink
    {
        private sealed class Frame(string kind, StatementSpan? span)
        {
            public readonly string Kind = kind;
            public StatementSpan? Span = span;
            public EmitFamily Family;
            public bool IsNode;
        }

        private readonly Stack<Frame> _stack = new();
        private bool _stopped;

        public void Begin(string kind) => _stack.Push(new Frame(kind, _stack.Count > 0 ? _stack.Peek().Span : null));

        public void End()
        {
            Frame frame = _stack.Pop();
            if (_stopped || !frame.IsNode) return;   // a type or a member reference states no origin: it is no node of a family
            if (!visit(new AttributedNode(frame.Family, frame.Kind, frame.Span))) _stopped = true;
        }

        public void Scalar(string name, object? value)
        {
            if (_stack.Count == 0) return;
            Frame top = _stack.Peek();
            switch (name, value)
            {
                case ("Origin", EmitFamily origin): top.Family = origin; top.IsNode = true; break;
                case ("Span", StatementSpan span): top.Span = span; break;
            }
        }

        public void Child(string name, object? node)
        {
            if (node is null || _stopped) return;
            if (node is ModuleType type) onType?.Invoke(type, _stack.Count > 0 ? _stack.Peek().Span : null);
            EmitShape.Describe(node, this);
        }

        public void BeginList(string name, int count) { }

        public void EndList() { }

        public void Item(object? node) => Child("", node);

        public void ScalarItem(object? value) { }
    }
}
