// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// The steps that evaluate a statement's operands before the statement reads them, and the arguments of the functions and methods they activate: what the run time is told of the arguments
/// (<see cref="ArgumentConditions"/>), and that a RESUME among the steps unwinds to the statement's landing (<see cref="DispatchState.InOperandEvaluation"/>).
/// </summary>
internal sealed class OperandEvaluationEmitter(EmitContext ctx, EcState ecState, DispatchState dispatch)
{
    /// <summary>The statements that stand after the activation of an element: a condition from here on is no condition of the element's arguments. For a CALL or an INVOKE it is none of
    /// the statement's operands either, so it does not end the statement (<see cref="IdentificationRule.NothingActivated"/>); for a function or a method in an operand the evaluation of
    /// its arguments closes (<see cref="Step"/>).</summary>
    public ImmutableArray<EmitStmt> ElementReturned()
    {
        if (dispatch.ArgumentsBegun is { } outer)
        {
            dispatch.ArgumentsBegun = null;
            return [new ArgumentConditions(ctx, ecState).End(outer)];
        }
        var b = ctx.NodeBuilder;
        return ecState.Active && !dispatch.InOperandEvaluation && ecState.Info is { Identification: IdentificationRule.NothingActivated }
            ? [b.Do(b.Call(RuntimeRefs.ExceptionEngine.IdentificationEndsStatement.Setter!, RunUnitNodes.Exceptions(b), b.Constant(ProgramClassRefs.Bool, false)))]
            : [];
    }

    /// <summary>One operand-evaluation step, lowered by <paramref name="lower"/>, with what the run time needs to know of the arguments it evaluates (<see cref="ArgumentConditions"/>):
    /// the step is itself part of an argument (<see cref="BoundStatement.ArgumentEvaluation"/>), or it activates a function or a method and evaluates that element's arguments first,
    /// until <see cref="ElementReturned"/>.</summary>
    public Lowered Step(BoundStatement step, Func<Lowered> lower)
    {
        var conditions = new ArgumentConditions(ctx, ecState);
        if (step.ArgumentEvaluation) ecState.ArgumentEvaluations++;
        var part = step.ArgumentEvaluation ? conditions.Begin() : null;
        var own = step is IProfiledStatement ? conditions.Begin() : null;
        var enclosing = dispatch.ArgumentsBegun;
        dispatch.ArgumentsBegun = own?.Outer;
        var lowered = lower();
        var unreturned = dispatch.ArgumentsBegun;
        dispatch.ArgumentsBegun = enclosing;
        if (part is null && own is null) return lowered;
        return lowered with
        {
            Statements =
            [
                .. part is { } p ? [p.Begin] : (EmitStmt[])[], .. own is { } o ? [o.Begin] : (EmitStmt[])[], .. lowered.Statements,
                .. unreturned is { } u ? [conditions.End(u)] : (EmitStmt[])[], .. part is { } q ? [conditions.End(q.Outer)] : (EmitStmt[])[],
            ],
        };
    }

    /// <summary><paramref name="build"/>'s statements as an operand-evaluation step of the statement being lowered: a RESUME among them unwinds to the statement's landing
    /// (<see cref="DispatchState.ResumeLandingNode"/>).</summary>
    public ImmutableArray<EmitStmt> Within(Func<ImmutableArray<EmitStmt>> build)
    {
        bool saved = dispatch.EnterOperandEvaluation();
        try { return build(); }
        finally { dispatch.ExitOperandEvaluation(saved); }
    }
}
