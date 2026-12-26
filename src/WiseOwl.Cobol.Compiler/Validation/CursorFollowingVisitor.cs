// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Validation;

/// <summary>
/// A parse-tree visitor whose <see cref="IDiagnosticSink.Cursor"/> FOLLOWS the walk: each rule node
/// is positioned for the duration of its own visit and the enclosing node's position is restored on exit, so a
/// gate fired from any <c>VisitXxx</c> — before OR after it visits the children — names the construct it recognized.
/// The ONE mechanism for the parse-tree passes (the version-conformance ConformanceWalk, the migration-flag pass); a new
/// tree-walking validator derives from this and inherits the positioning.
/// </summary>
internal closed class CursorFollowingVisitor(IDiagnosticSink sink) : CobolParserCoreBaseVisitor<object?>
{
    /// <summary>The sink whose cursor follows the walk — the same sink the pass reports to.</summary>
    protected internal IDiagnosticSink Sink { get; } = sink;

    /// <summary>The rule node being visited now: the node a gate fired from any <c>VisitXxx</c> was recognized in (its
    /// <see cref="Sink"/> position is this node's).</summary>
    protected ParserRuleContext? Current { get; private set; }

    /// <summary>Visit the root with its own position set; every node below is positioned by <see cref="VisitChildren"/>.</summary>
    public object? VisitPositioned(ParserRuleContext root)
    {
        using var _ = Sink.At(root);
        var outer = Current;
        Current = root;
        try { return Visit(root); }
        finally { Current = outer; }
    }

    public override object? VisitChildren(IRuleNode node)
    {
        object? result = DefaultResult;
        int n = node.ChildCount;
        for (int i = 0; i < n && ShouldVisitNextChild(node, result); i++)
        {
            var child = node.GetChild(i);
            if (child is ParserRuleContext prc)
            {
                using var _ = Sink.At(prc);
                var outer = Current;
                Current = prc;
                try { result = AggregateResult(result, child.Accept(this)); }
                finally { Current = outer; }
            }
            else
                result = AggregateResult(result, child.Accept(this));
        }
        return result;
    }
}
