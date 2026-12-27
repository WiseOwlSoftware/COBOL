// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Lowering.Verbs;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Lowering;

using static WiseOwl.Cobol.Lowering.ProgramClassRefs;

/// <summary>
/// The ambient checking flags have one save and restore discipline. Enablement belongs to the source text of the executing statement (§2023:7.3.25.4 GR6), and the run-time bits of
/// <c>CheckingFlags</c> are how a raise site deep in the runtime learns it. So every change to them is a scope with a saved value, never a set/reset pair: a statement guard saves, sets its own
/// flags, and restores (<see cref="GateScope"/>); and wherever control reaches other source statements while a guard's flags stand, those statements start from all-off
/// (<see cref="CheckingBaseline"/>): a nested statement list, a procedure range run by a PERFORM / SORT / MERGE (<c>StatementEmitter.EmitProcedureRange</c>), a USE procedure or F3 handler
/// (<c>__RunUse</c>), a method body (<see cref="MethodEmitter"/>), and a CALL / function activation (the runtime's <c>ProgramTable.CallProgram</c>). The emitter tracks statically whether any
/// guard's flags are standing (<see cref="EcState.FlagsStanding"/>), so a statement list that no flag guard encloses (every paragraph, every EC-free program) emits nothing at all.
/// <para>A caller that nests statements inside a scope hands them in as the body the scope lowers, and the scope returns them as the nodes of its <c>try</c>.</para>
/// </summary>
internal sealed class CheckingScopeEmitter(EmitContext ctx, EcState ecState)
{
    private static readonly PrimitiveType UInt64 = new(Primitive.UInt64);

    private EmitBuilder B => ctx.NodeBuilder;

    /// <summary>The flag scope of one statement guard around <paramref name="body"/>: save the ambient checking state, set the flags this statement's own line enables, lower the body, and
    /// return it as the <c>try</c> whose <c>finally</c> restores the saved state. An empty checking is no scope (the conditions the operands throw, EC-PROGRAM-NOT-FOUND and the EC-SIZE family, set
    /// nothing): the body's statements come back as they are. The scope restores the saved value rather than clearing the flag, which would assume it had been off: a guarded statement
    /// executed while an enclosing statement's guard stands would clear that statement's enable, and a later raise site of the enclosing statement would read "not enabled"
    /// (§2023:14.6.13.1.1: "if checking for an exception condition is not enabled, the exception condition will not be raised"; the converse holds for an enabled one).</summary>
    /// <param name="checking">What the statement sets.</param>
    /// <param name="body">Lowers the guarded statements.</param>
    internal ImmutableArray<EmitStmt> GateScope(StatementChecking checking, Func<ImmutableArray<EmitStmt>> body)
    {
        if (checking.IsEmpty) return body();
        var b = B;
        var opening = ImmutableArray.CreateBuilder<EmitStmt>();
        Local saved, engine;
        using (b.Family(EmitFamily.ExceptionMachinery))
        {
            // The conditions are one operand, however many the line enables (EC-ALL enables some twenty at a statement).
            engine = b.NewLocal(ctx.Names.Next(NameStems.CheckingEngine), RuntimeRefs.Types.ExceptionEngine);
            EmitExpr Engine() => b.Load(b.LocalAt(engine));
            opening.Add(b.LocalDecl(engine, RunUnitNodes.Exceptions(b)));
            saved = b.NewLocal(ctx.Names.Next(NameStems.SavedChecking), RuntimeRefs.Types.CheckingFlags);
            var (low, high) = CheckingFlags.Encode(checking.Conditions);
            opening.Add(b.Commented(b.LocalDecl(saved, b.Call(RuntimeRefs.ExceptionEngine.BeginChecking, Engine(), b.Constant(UInt64, low), b.Constant(UInt64, high))),
                "this statement's checking scope (§2023:7.3.25.4 GR6)"));
            if (checking.EndsAtIdentification) opening.Add(b.Do(b.Call(RuntimeRefs.ExceptionEngine.IdentificationEndsStatement.Setter!, Engine(), b.Constant(Bool, true))));
            if (checking.GoesOnAfterNonfatal) opening.Add(b.Do(b.Call(RuntimeRefs.ExceptionEngine.NonfatalGoesOnChecking.Setter!, Engine(), b.Constant(Bool, true))));
            if (checking.Clauses is { } clauses) opening.Add(b.Do(b.Call(RuntimeRefs.ExceptionEngine.ClauseChecking.Setter!, Engine(), b.Constant(Str, clauses.Encoded))));
        }
        bool standing = ecState.FlagsStanding;
        ecState.FlagsStanding = true;
        return [.. opening, Restoring(saved, engine, standing, body())];
    }

    /// <summary>The engine call(s) of a statement whose implicit arithmetic is compiled outside every statement, inside the checking scope that carries the statement's
    /// EC-SIZE enablement to that code at run time: a GENERATE or TERMINATE, whose report compose runs the implicit COMPUTE of each printable item
    /// (<c>ReportClauseEmitter.UnderPresentingChecking</c>), and an ACCEPT screen, whose record's store runs the COMPUTE of each numeric field's transfer
    /// (<c>ScreenSectionEmitter</c>; §2023:14.9.1.4 GR22). One run-time bit for each size condition the statement's line enables (<see cref="EcState.SizeCheckRows"/>);
    /// the compile-time question is <see cref="EcState.EnabledChecks"/>, asked once here. The scope is the one save/set/restore every statement guard opens
    /// (<see cref="GateScope"/>), so a procedure the engine runs meanwhile starts from its own baseline and the flags stand again afterwards. A statement whose line
    /// enables none of them emits the bare calls.</summary>
    internal ImmutableArray<EmitStmt> SizeCheckingScope(Func<ImmutableArray<EmitStmt>> calls)
    {
        var enabled = ecState.EnabledChecks;
        return enabled == SizeChecks.None ? calls() : GateScope(new StatementChecking([.. EcState.SizeCheckRows.Where(row => (enabled & row.Bit) != 0).Select(row => row.Gate)]), calls);
    }

    /// <summary><paramref name="condition"/> as an operand of <c>ExceptionEngine.IsChecked</c> and <c>RaiseIfEnabled</c>.</summary>
    internal static EmitExpr Condition(EmitBuilder b, CheckedCondition condition) => b.Constant(RuntimeRefs.Types.CheckedCondition, (int)condition);

    /// <summary><c>ExceptionEngine.RaiseIfEnabled(condition, detail)</c>: the raise of a condition a rule states for the generated code itself.</summary>
    internal static EmitExpr RaiseIfEnabled(EmitBuilder b, CheckedCondition condition, EmitExpr detail) =>
        b.Call(RuntimeRefs.ExceptionEngine.RaiseIfEnabled, RunUnitNodes.Exceptions(b), Condition(b, condition), detail);

    /// <summary>A checking scope at the baseline (every flag off) around <paramref name="body"/>, code that runs other source statements, but only when a statement guard's flags are
    /// statically standing here; otherwise the run-time state already is the baseline and the body's statements come back as they are. §2023:7.3.25.4 GR5/GR6 make each statement's
    /// enablement its own; §2023:14.9.28.4 GR14's implicit PUSH ALL + TURN OFF ALL around imp-2..imp-5 is one instance of this scope, not a separate mechanism.</summary>
    internal ImmutableArray<EmitStmt> CheckingBaseline(Func<ImmutableArray<EmitStmt>> body)
    {
        if (!ecState.FlagsStanding) return body();
        var b = B;
        Local saved;
        EmitStmt push;
        using (b.Family(EmitFamily.ExceptionMachinery))
        {
            saved = b.NewLocal(ctx.Names.Next(NameStems.SavedChecking), RuntimeRefs.Types.CheckingFlags);
            push = b.Commented(PushedBaseline(b, saved), "other source statements: checking baseline (§2023:7.3.25.4 GR5/GR6)");
        }
        ecState.FlagsStanding = false;
        return [push, Restoring(saved, engine: null, savedStanding: true, body())];
    }

    /// <summary>The close of a checking scope (<see cref="GateScope"/>, <see cref="CheckingBaseline"/>): the scope's statements as a <c>try</c> whose <c>finally</c> is the one
    /// restore, and the static standing of the flags put back as it was before the scope opened. <paramref name="engine"/> is the engine the scope holds, or null when it holds none.
    /// Statements that are one guard, a <c>try</c> with catches alone, take the restore as its <c>finally</c>: a <c>try</c> around it would do the same.</summary>
    private Try Restoring(Local saved, Local? engine, bool savedStanding, ImmutableArray<EmitStmt> statements)
    {
        var b = B;
        using var family = b.Family(EmitFamily.ExceptionMachinery);
        var restore = b.Block(RestoredChecking(b, saved, engine));
        var scope = statements is [Try { Finally: null } guard] ? b.Try(guard.Body, guard.Catches, restore) : b.Try(b.Block(statements), [], restore);
        ecState.FlagsStanding = savedStanding;
        return scope;
    }

    /// <summary>The opening of a checking baseline (§2023:7.3.25.4 GR6: other source text starts from every flag off): <paramref name="saved"/> declared to the flags
    /// <c>ExceptionEngine.PushAllCheckingOff</c> saves as it turns them off. <see cref="CheckingBaseline"/>, a USE procedure's invoker (<c>DispatchEmitter</c>) and a method's
    /// activation (<c>MethodEmitter</c>) open theirs here, and each closes it with <see cref="RestoredChecking"/>.</summary>
    internal static EmitStmt PushedBaseline(EmitBuilder b, Local saved) => b.LocalDecl(saved, b.Call(RuntimeRefs.ExceptionEngine.PushAllCheckingOff, RunUnitNodes.Exceptions(b)));

    /// <summary>The close of a checking baseline <see cref="PushedBaseline"/> opened: <c>ExceptionEngine.RestoreChecking(saved)</c>.</summary>
    internal static EmitStmt RestoredChecking(EmitBuilder b, Local saved, Local? engine = null) => b.Do(b.Call(RuntimeRefs.ExceptionEngine.RestoreChecking,
        engine is null ? RunUnitNodes.Exceptions(b) : b.Load(b.LocalAt(engine)), b.Load(b.LocalAt(saved))));

    /// <summary>The EC region of a nested source statement list (an IF branch, an inline-PERFORM body, an ON SIZE ERROR / AT END / INVALID KEY phrase, a SEARCH or EVALUATE arm,
    /// imperative-statement-1 or the FINALLY phrase of an exception-checking PERFORM) around <paramref name="body"/>, which lowers the list. <see cref="EcState.Info"/> is the region of the
    /// one statement being emitted (§2023:7.3.25.4 GR6 keys enablement on the statement's own source line), and every member of such a list is a statement of its own that went through
    /// <c>StatementBinder.BindStatement</c> and therefore carries its own <see cref="BoundEcChecked"/>, or carries none, because nothing is enabled at its line. Leaving the enclosing
    /// statement's region ambient would make "none" read as the enclosing region, so the region is cleared while the body lowers and put back after it.
    /// <para>§2023:14.9.28.4 GR14 puts imperative-statement-5 inside the implicit <c>PUSH ALL</c> + <c>TURN OFF ALL</c> window: the binder's GR14 floor binds the FINALLY body with EC-ALL off, and an
    /// ADD inside it would still emit the EC-SIZE guard were the region left ambient, because that guard is decided at emit time from this ambient region. The boundary is here, at the one
    /// funnel every nested source statement list is lowered through, so every emit-time-gated family sees the region of the statement it guards.</para>
    /// <para>A desugar's <c>BoundSequence</c> / <c>BoundImplicitSeries</c> steps are not such a list: they are parts of one source statement, lowered through <c>EmitStatement</c> directly, and they must
    /// keep the region their statement's wrapper opened. The same boundary holds for the run-time flags: the list stands in a <see cref="CheckingBaseline"/> scope, so a nested statement that
    /// enables nothing does not inherit the enclosing statement's standing flags (§2023:7.3.25.4 GR5).</para></summary>
    public Lowered NestedStatements(Func<Lowered> body)
    {
        bool transfers = false;
        var statements = CheckingBaseline(() =>
        {
            var (saved, stores) = (ecState.Info, ecState.StatusStores);
            (ecState.Info, ecState.StatusStores) = (null, null);
            try
            {
                var lowered = body();
                transfers = lowered.Transfers;
                return lowered.Statements;
            }
            finally { (ecState.Info, ecState.StatusStores) = (saved, stores); }
        });
        return new Lowered(statements, transfers);
    }
}
