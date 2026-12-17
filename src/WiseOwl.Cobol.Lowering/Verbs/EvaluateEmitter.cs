// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>The EVALUATE verb emitter (P7 Step 9c — a real collaborator over the per-unit
/// <see cref="EmitContext"/>, extracted from the CSharpEmitter partial of the same name).</summary>
internal sealed class EvaluateEmitter(EmitContext ctx, ConditionRenderer cond, IStatementSink statements, DebugTriggerEmitter debug, DispatchState dispatch)
{
    /// <summary>EVALUATE → a chained <c>if / else if / else</c> (ISO §2023:14.9.13.4 GR1–3: the WHEN arms are tested in source order, the FIRST true arm's statements run, WHEN OTHER is
    /// the else tail; no arm matching = no statements). The matches were composed at bind time (DESIGN §5.3 — no dispatch tables, readable generated C#): each arm's phrases are OR-ed
    /// in source order, as short-circuit tests.</summary>
    public void Emit(BoundEvaluate ev)
    {
        var b = dispatch.Builder;
        using var family = b.Family(EmitFamily.IfAndEvaluate);
        // A WHEN phrase is evaluated only when every earlier one was false: a debugging section that depends on an operand written in it runs only
        // when the phrase was reached (X3.23-1985 USE FOR DEBUGGING general rules 5 and 6; DebugTriggerPlanner.PlanPhrases).
        var phrases = debug.TakePhraseFlags();
        int phrase = 0;
        var tests = new List<EmitExpr>();
        var thens = new List<Block>();
        foreach (var arm in ev.Whens)
        {
            // The arm's phrases are OR-ed in source order, each marked evaluated inside its own condition, so one an earlier phrase
            // short-circuited stays unmarked (BoundEvaluate.PhraseOperands numbers the phrases across the statement).
            var terms = arm.Matches.Select(m => ControlFlowDoors.Condition(b, phrases.Mark(phrase++, cond.Render(m)))).ToList();
            tests.Add(terms.Aggregate((left, right) => b.Logical(LogicalOp.OrElse, left, right)));
            thens.Add(StatementNodes.List(ctx, b, statements, arm.Statements, out _));
        }
        // ⛔ THE "ONLY WHEN OTHER" ARM IS NOW UNREACHABLE FROM SOURCE, AND IT IS NOT WHERE THE BUG WAS. §2023:14.9.13.2's outer `{ … } …` group is unbracketed, so an EVALUATE has at least
        // one WHEN phrase with its imperative-statement-1 and the grammar enforces it — `Whens` cannot be empty for any statement the parser produces. The arm stays because an else with no
        // if is no statement, and it is CORRECT rather than merely tolerated: a skipped selection subject (a compile-time COBOL1639 and two fatal exception conditions) would come from the
        // BINDER's lazy subject slot, not from this shortcut, and GR3's evaluation is a bind-time PRE-op ahead of the whole chain (EvaluateBinder.Bind).
        Block? other = ev.Other is { } o ? StatementNodes.List(ctx, b, statements, o, out _) : null;
        if (tests.Count == 0)
        {
            if (other is not null) StatementNodes.Put(ctx, other.Statements);
            return;
        }
        If chain = b.If(tests[^1], thens[^1], other);
        for (int k = tests.Count - 2; k >= 0; k--) chain = b.If(tests[k], thens[k], b.Block(chain));
        StatementNodes.Put(ctx, [chain]);
    }
}
