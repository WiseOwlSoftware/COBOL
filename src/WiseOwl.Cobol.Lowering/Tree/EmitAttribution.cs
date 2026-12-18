// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>One node of a module and the family it is attributed to (<see cref="EmitAttribution.Walk"/>).</summary>
/// <param name="Family">The family that built the node (<see cref="EmitNode.Origin"/>).</param>
/// <param name="Kind">The node's kind.</param>
/// <param name="Raw">Whether the node is raw C# text (<see cref="UnconvertedStatements"/>, <see cref="UnconvertedExpr"/>, <see cref="UnconvertedMembers"/>).</param>
/// <param name="Site">For a raw-text node, the emitter member that recorded it.</param>
/// <param name="Span">The COBOL statement the node lies in, or null outside every <see cref="StatementScope"/>; for a raw-text node, the statement it records as text when it
/// records one.</param>
/// <param name="RecordedFamily">For a raw-text node that records a statement as text, the construct family of that statement; null otherwise.</param>
public sealed record AttributedNode(EmitFamily Family, string Kind, bool Raw, string? Site, StatementSpan? Span, EmitFamily? RecordedFamily);

/// <summary>
/// ⛔ THE ONE ATTRIBUTION WALK OF A MODULE (kb/Work PB6855, PB6861): every node of the tree that would be printed, with the family its own <see cref="EmitNode.Origin"/> names,
/// read through the generated description of each kind's state (<see cref="EmitShape"/>), never a pre-scan of the bound tree. <see cref="Admission"/> decides from it whether the
/// IL printer takes the module, and <see cref="EmitCensus"/> counts it, so the two cannot disagree on which nodes the tree holds.
/// <para>The units are walked first, then the module's declaration. A recording's converted nodes (<see cref="RecordedOperation.Node"/>, a statement, and
/// <see cref="RecordedOperation.Holes"/>, the expressions of a recorded line; kb/Work PB6863) are nodes of the tree where the recording stands: the C# printer prints them there
/// and <see cref="EmitTreeChecker"/> checks them there, so they are attributed there, inside the recording's statement, and a family that converts a statement inside a recording
/// is attributed as it is anywhere else. The recording's own text is its one raw node.</para>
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
            public readonly bool Raw = kind is nameof(UnconvertedStatements) or nameof(UnconvertedExpr) or nameof(UnconvertedMembers);
            public StatementSpan? Span = span;
            public EmitFamily Family;
            public bool IsNode;
            public string? Site;
            /// <summary>A raw-text node's recording: the statements open where the walk stands in it, innermost last (<see cref="ScalarItem"/>).</summary>
            public Stack<(StatementSpan Span, EmitFamily Family)>? OpenStatements;
            public EmitFamily? RecordedFamily;
        }

        private readonly Stack<Frame> _stack = new();
        private bool _stopped;

        public void Begin(string kind) => _stack.Push(new Frame(kind, _stack.Count > 0 ? _stack.Peek().Span : null));

        public void End()
        {
            Frame frame = _stack.Pop();
            if (_stopped || !frame.IsNode) return;   // a type or a member reference states no origin: it is no node of a family
            if (!visit(new AttributedNode(frame.Family, frame.Kind, frame.Raw, frame.Site, frame.Span, frame.RecordedFamily))) _stopped = true;
        }

        public void Scalar(string name, object? value)
        {
            if (_stack.Count == 0) return;
            Frame top = _stack.Peek();
            switch (name, value)
            {
                case ("Origin", EmitFamily origin): top.Family = origin; top.IsNode = true; break;
                case ("Site", string site) when top.Raw: top.Site = site; break;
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

        /// <summary>A raw-text node's recorded operation. A statement it opens or closes moves its open statements, and its first line of text locates it: its span becomes the
        /// innermost statement open there, so a reason names the statement still written as text and not the member that opened the run (a sentence's run holds statements
        /// recorded as nodes too). A converted node the operation carries is walked here, inside the recording.</summary>
        public void ScalarItem(object? value)
        {
            if (value is not RecordedOperation op || _stack.Count == 0) return;
            Frame top = _stack.Peek();
            if (top.Raw && top.RecordedFamily is null)
                switch (op.Kind)
                {
                    case RecordedKind.BeginStatement when op.Span is { } span:
                        (top.OpenStatements ??= new()).Push((span, op.Family));
                        break;
                    case RecordedKind.EndStatement when top.OpenStatements is { Count: > 0 } open:
                        open.Pop();
                        break;
                    case RecordedKind.Line when top.OpenStatements is { Count: > 0 } open:
                        (top.Span, EmitFamily family) = open.Peek();
                        top.RecordedFamily = family;
                        break;
                }
            Child("", op.Node);
            if (!op.Holes.IsDefaultOrEmpty)
                foreach (EmitNode hole in op.Holes) Child("", hole);
        }
    }
}
