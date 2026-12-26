// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.DataDescription;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

/// <summary>
/// ⛔ THE PROCEDURE PHASE OF A CLAUSE OPERAND'S RUN-TIME SUBSCRIPTS. A COBOL-2002 data-name-n is a user-defined word "including
/// qualification and subscription if needed" (§2002:5.1.3), and a subscript is any arithmetic expression (§2002:8.4.1.2.1). Where the
/// clause identifies its operand at run time (FILE STATUS and RELATIVE KEY when a statement references them, §2002:14.5.4; a LINAGE operand at
/// each page; a CONTROL at each control break; an OCCURS DEPENDING ON object at each reference to its table), the subscript is evaluated
/// then, and that is no statement the subscript was written in.
/// <para>The data phase reads each such subscript (<c>DataNameOccurrences.ResolveClauseOccurrence</c>), which screens it and lets the clause's own
/// rules ask its arity. It cannot finish two forms: one the direct walk cannot read (a function, a division, a power, which bind
/// through the ONE expression binder into the §2023:15.4 temporary, <see cref="StatementSite"/>), and one that reads an item whose
/// record a later data-phase pass moved into a storage cell (a BY REFERENCE argument, an ADDRESS OF target, a BASED record). Both need
/// the statement site (<see cref="StatementSite"/>); so every run-time occurrence is read here again, by the ONE subscript reader, with that
/// site as its materializer, before any statement or place reads it.</para>
/// <para>Each occurrence is read inside its own window (<see cref="OperandEvaluationWindow.DrainPerEvaluation"/>, the report CODE
/// clause's precedent), and the steps it drained — the temporary's store and any activation it needs — are kept beside the position
/// that reads the temporary (<see cref="PositionEvaluated"/>), so they run each time the clause evaluates the position, as
/// operand evaluations of the statement that does (§2023:14.9.33.4 GR2 a)). That statement takes its activation site at three
/// chokepoints: an input-output statement's file operand (<c>FileOperandResolution.ResolveFile</c>), a GENERATE or TERMINATE
/// (<c>ReportWriterBinder.Presenting</c>), and a reference to an item under or over such an occurs-depending table
/// (<see cref="ReferenceResolver"/>).</para>
/// </summary>
internal sealed class ClauseOccurrenceBinder(BinderContext ctx, StatementBindContext host)
{
    /// <summary>Read every clause-operand occurrence the data phase registered (the type's remarks), and record the items an evaluated
    /// occurs-depending count reaches (<see cref="DataNameOccurrences.EvaluatedOdoItems"/>). Asked once, as the unit's procedure phase begins.</summary>
    internal void BindClauseOccurrences()
    {
        var data = ctx.Data;
        var global = GlobalClauseOccurrences.Of(data.State.Files.Declared, data.State.Forest.Roots).ToHashSet<ClauseOccurrence>(ReferenceEqualityComparer.Instance);
        foreach (var pending in data.DataNameOccurrences.TakeRunTimeOccurrences())
        {
            using var at = data.Edition.At(pending.At);
            // the operand names what the element that writes the clause sees (§2023:11.7.4 GR5), whichever unit's phase reads it
            using var scope = data.EnterScopeOf(pending.Table ?? pending.Item);
            using var evaluations = data.Procedure.OperandEvaluations.Enter(default);
            var temporaries = new List<DataItem>();
            using var owner = data.Procedure.TemporaryOwner.Enter(temporaries);
            var mark = host.Window.Mark;
            var failure = ctx.Refs.Subscripts.ReadSubscripts(pending.Written, pending.Item, SubscriptBinder.SubscriptGroupOf(pending.Written),
                out var positions);
            var steps = host.Window.DrainPerEvaluation(mark);
            if (failure is null)
            {
                var evaluated = Evaluated(positions, steps, temporaries);
                pending.Occurrence.Rebind(pending.Occurrence.ReadByProcedurePhase && global.Contains(pending.Occurrence) ? ByMember(evaluated) : evaluated);
            }
            else
            {
                if (failure.Outcome == RefOutcome.Deferred) data.DataNameOccurrences.ReportClauseSubscriptNeedsTemporary(pending.Face, pending.Written);
                pending.Occurrence.Recover();
            }
            if (pending.Occurrence is not { IsPending: false, Evaluates: true }) continue;
            if (pending.Table is { } table) MarkEvaluatedOdo(table);
            // a GENERATE or TERMINATE of the report runs the steps (ReportWriterBinder.Presenting)
            if (pending.Report is { } report) report.EvaluatesOperandSteps = true;
        }
    }

    /// <summary>⛔ EACH STEP GOES WITH THE POSITION IT COMPUTES. The subscripts are read in written order, and a position the direct walk
    /// cannot read is, as a whole, the read of its own §2023:15.4 temporary (<see cref="StatementSite"/>), whose store is the LAST
    /// step that position registered (an inner function's temporary and any activation precede it). So the steps split after each store
    /// into a temporary one of <paramref name="positions"/> reads, and each run belongs to that position: a clause that reads its positions
    /// in any order still runs every position's steps exactly when it reads it. A step after the last such store has no position, which
    /// no subscript produces, and is a compiler defect.</summary>
    private static IReadOnlyList<Position> Evaluated(IReadOnlyList<Position> positions, List<BoundStatement>? steps, IReadOnlyList<DataItem> temporaries)
    {
        if (steps is null) return positions;
        var result = positions.ToArray();
        var run = new List<BoundStatement>();
        foreach (var step in steps)
        {
            run.Add(step);
            if (step is not BoundPositionValue { Temp.Item: var temp }) continue;
            int reader = Array.FindIndex(result, p => ReadOf(p) is PositionItemRead read && ReferenceEquals(read.Item, temp));
            if (reader < 0) continue;   // an inner temporary: an argument of the position's own expression
            result[reader] = new PositionEvaluated(run, ReadOf(result[reader]), temporaries);
            run = [];
        }
        if (run.Count > 0)
            throw new InvalidOperationException($"a clause operand's subscript left {run.Count} operand-evaluation step(s) that compute none of its positions");
        return result;

        static Position ReadOf(Position position) => position is PositionLiteralExpression literals ? literals.Value : position;
    }

    /// <summary>The positions of an occurrence a contained program reads (<see cref="GlobalClauseOccurrences"/>): every one that is no constant
    /// is evaluated by a member of this program's class, one with no steps too, because the storage it reads (an item of a record held in
    /// a storage cell) is this program's.</summary>
    private static IReadOnlyList<Position> ByMember(IReadOnlyList<Position> positions) =>
        [.. positions.Select(p => p is PositionEvaluated || p.Int32Literal is not null ? p : new PositionEvaluated([], p, []))];

    /// <summary>The occurs-depending <paramref name="table"/>, its ancestors and its descendants (<see cref="DataNameOccurrences.EvaluatedOdoItems"/>).</summary>
    private void MarkEvaluatedOdo(DataItem table)
    {
        var set = ctx.Data.DataNameOccurrences.EvaluatedOdoItems;
        for (var n = table.Parent; n is not null; n = n.Parent) set.Add(n);
        var stack = new Stack<DataItem>([table]);
        while (stack.TryPop(out var n))
        {
            set.Add(n);
            foreach (var child in n.Children) stack.Push(child);
        }
    }
}
