// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// ⛔ THE TEXT TWINS OF THE CONDITION RENDERER (not a listed source of <c>ConvertedFamilySources.txt</c>): the statement emitters that still compose C# (IF, EVALUATE, PERFORM UNTIL, SEARCH,
/// VALIDATE, the report writer) take a condition as one hole of its node (<see cref="EmitHole.Text"/>), so they print the C# the node prints. Each twin dies with its last text caller, at the switchover.
/// </summary>
internal sealed partial class ConditionRenderer
{
    /// <summary>The condition as a C# boolean expression (<see cref="Node"/>'s text).</summary>
    public string Render(BoundCondition c)
    {
        bool outer = _asText;
        _asText = true;
        try { return EmitHole.Text(Node(c)); }
        finally { _asText = outer; }
    }

    /// <summary>True while a text caller's condition is built: a per-evaluation window then takes the captured text of its steps, which a node cannot hold inside a text.</summary>
    private bool _asText;

    /// <summary>The per-evaluation window (<see cref="Visit(BoundUdfEvaluated)"/>) for a text caller: <c>new Func&lt;bool&gt;(() =&gt; { steps; return inner; })()</c> with the steps' captured text.</summary>
    private EmitExpr TextWindow(BoundUdfEvaluated n) =>
        ConditionDoors.BoolText($"new Func<bool>(() => {{\n{StepsText(n.Activations)}return {Render(n.Inner)}; }})()");

    /// <summary>A per-evaluation window's operand-evaluation steps as C# statement text, in order, through the ONE statement emitter captured as text: the window of
    /// <see cref="Visit(BoundUdfEvaluated)"/> builds the same steps as nodes, and every report-section clause operand the report emitter evaluates in a compose, a sum addition,
    /// a VARYING setting or a CODE read takes them here — one capture, never a second. The text keeps its line breaks: a trailing <c>//</c> comment in it would otherwise swallow
    /// what follows.</summary>
    internal string StepsText(IEnumerable<BoundStatement> steps) => string.Concat(steps.Select(PreOpText));

    private string PreOpText(BoundStatement s) => ctx.Writer.CaptureText(() => statements.EmitStatement(s));
}
