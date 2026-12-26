// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

using Core = CobolParserCore;

/// <summary>
/// ⛔ THE ONE FUNNEL EVERY STATEMENT PASSES THROUGH, nested ones included (<see cref="BindStatement"/>): the dispatch to the verb's binder,
/// and around it every rule asked of a statement whatever its verb is.
/// </summary>
internal sealed class StatementBinder(BinderContext ctx, StatementBindContext host)
{
    /// <summary>Bind one statement, then apply the compile-time TurnState fold (<see cref="EcNameSetBinder.EcWrap"/>):
    /// a statement under enabled EC checking wraps in <see cref="BoundEcChecked"/>; checking-off binds the bare
    /// node — the zero-scaffolding gate (ISO §2023:7.3.25.4 GR1 default OFF; deep-dive D10).</summary>
    internal BoundStatement BindStatement(Core.StatementContext s)
    {
        // The diagnostic cursor: every diagnostic reported while THIS statement binds — its own
        // verb binder, its operands, its conditions — carries the statement's source position; a nested statement
        // positions its own and restores this one on exit.
        using var _ = ctx.Edition.At(s);
        // Object-property references (D-P2) and user-function activations (M2-UDF-1): mark-on-entry /
        // drain-own-suffix — a reference resolved while THIS statement bound (including in its condition)
        // belongs to THIS statement's wrap; one resolved inside a nested statement was already drained by
        // that statement's own BindStatement. The UDF wrap is the INNER sequence (function activations are
        // always pre-ops, §2023:8.4.3.2.3 SR1), so a property argument's GET — a pre-op of the OUTER property
        // wrap — still runs before the activation that consumes its temp.
        var marks = host.Window.Mark;
        // The receivers this statement identifies as it stores them: mark-on-entry / drain-own-suffix like the
        // two pending queues, so a nested statement's receivers are its own.
        int identificationMark = ctx.Data.Procedure.ReceiverIdentifications.Mark();
        // The symbol table's occurrences this statement's names record (DESIGN-listing.md section 6.7.1, "Store kind"): its MARK in
        // the table's append order, classified below once the statement is bound; a nested statement classifies its own first.
        var occurrenceMark = ctx.Data.OccurrenceMark;
        // The operand-activation scope: THIS statement's line is the one whose §2023:7.3.25 profile an
        // operand activation carries, and THIS statement counts only the activations it drains itself — both are
        // saved around a nested statement's bind and restored after it.
        int? savedLine = StatementLine;
        StatementLine = s.Start.Line;
        // What checking can be enabled for at THIS statement: a group that can enable nothing has nothing to narrow.
        using var reach = ctx.Data.State.UnitChecking.Reach == default ? (Scoped<CheckingReach>.RestoreScope?)null
            : ctx.Data.Procedure.StatementReach.Push(ctx.EcState.Turn.ReachAt(s.Start.Line));
        var evaluations = ctx.Data.Procedure.OperandEvaluations.Enter(default);
        int errorMark = ctx.Edition.ErrorsRecorded, refusalMark = ctx.Edition.RefusalMark;
        int unbuiltMark = ctx.Edition.UnbuiltMark;
        int deferredMark = ctx.Edition.ExpansionDeferredMark;
        int controlStoreMark = _controlStoreReports;
        // ISO §2023:13.4.6.3 SR4 — asked HERE, of every statement, because this is the one funnel every statement
        // passes through: the screen asks whether the statement is an input-output statement of the edition, so a
        // new operand position in any of them is screened without a verb binder remembering to ask.
        ctx.Validation.ScreenSortMergeRecordReferences(s, ctx.Refs);
        // ⛔ BELOW THE MESSAGE-TAG INTRODUCTION A STATEMENT NAMING A GATED TAG IS THE GATE'S, WHATEVER ITS VERB: asked
        // HERE, once, because this is the one funnel every statement passes through, so no verb binder has to remember to stay quiet beside COBOL0900.
        // ⛔ THE ARITHMETIC IN FORCE FOR THE STATEMENT, decided HERE, once, before it binds (BinderContext.NativeArithmeticOperation).
        bool? nativeOperation = ctx.NativeArithmeticOperation(s);
        using var arithmetic = nativeOperation is { } native ? ctx.Data.Procedure.NativeArithmeticOperation.Push(native) : (Scoped<bool>.RestoreScope?)null;
        var core = host.MessageTags.NamesGatedMessageTag(s) ? new BoundNop() : BindStatementCore(s);   // no-op: the tag's entry draws COBOL0900 in this compilation
        // The statement's position goes onto the node: the cursor is this statement's here, and the
        // conformance pass — which has no parse tree — positions its bound-arm diagnostics from it. A node the verb
        // binder returned from a nested statement keeps that statement's own.
        if (!core.At.IsSet) core.At = ctx.Edition.Cursor;
        if (core.DebugLine == 0 && ctx.Table.DebugsUseProcedure) core.DebugLine = ctx.SourceLine(s);   // §1985:XV.3.2.4 GR21 a
        // ISO §2023:14.9.14.3 SR1, §2023:14.9.17.3 SR2, §2023:14.9.42.3 SR1 — the three rules stated over a
        // statement SEQUENCE (a bare EXIT alone in its paragraph; a Format 1 GO TO and a STOP RUN last in their
        // consecutive sequence of imperative statements), asked HERE because this is the one funnel every statement passes through and the position is a
        // function of the parse tree alone. The verb has bound as usual, so its own operand errors still report.
        if (PlacementRules.RefusedOutOfSequence(ctx, s)) core = BoundRejected.Reported(ctx.Edition);
        // ISO §2023:14.9.49.3 SR11 — asked HERE, of every statement bound in a USE BEFORE REPORTING
        // procedure, because this is the one funnel every statement passes through. A nested statement binds (and
        // is asked) first, at its own position; the enclosing statement is asked only when none of its nested
        // statements already reported, so one store is one diagnostic.
        if (ctx.Enclosing.InBeforeReportingProcedure && _controlStoreReports == controlStoreMark
            && host.Rw.CheckControlDataStores(core))
            _controlStoreReports++;
        // ISO §2023:13.7.3 SR5 and §2023:13.18.15.3 SR2 — asked HERE, of every statement, because an operand a statement stores into
        // without writing it (a conditional variable, a FILE STATUS item) passes no verb binder's receiving resolution.
        host.Receiving.ScreenImplicitStores(core);
        // §1985:XIII.3.20.3 SR5, the USE half: asked HERE for the same reason, of the references each statement
        // of a USE BEFORE REPORTING procedure writes itself.
        if (ctx.Enclosing.InBeforeReportingProcedure) host.Rw.CheckControlDataReferences(core);
        // X3.23-1985 USE FOR DEBUGGING syntax rule 11 — asked HERE, of every statement, because this is the one funnel and
        // BoundReferences reads the statement's OWN references (a nested statement is asked at its own position).
        if (!InDebuggingSection && ctx.Table.HasDebugRegisters && ReferencesDebugItem(core, marks.PreOps, identificationMark))
            ctx.Edition.Error(DiagnosticCatalog.DebugItemOutsideDebuggingSection, NameTables.DebugRegisterNames.OutsideDebuggingSectionMessage);
        // The USAGE rules that list where an index data item, a data-pointer and a program-pointer may be referenced
        // explicitly (§2023:13.18.60.3 SR8-SR10): asked HERE, of every name the statement writes, so no verb binder has
        // to remember to ask (ExplicitReferenceRules).
        // A statement bound to nothing is a gated one, whose gate is the whole answer.
        if (ctx.Edition.ErrorsRecorded == errorMark && core is not BoundNop)
            ExplicitReferenceRules.Screen(s, ctx.Data);
        bool drewError = ctx.Edition.ErrorsRecorded != errorMark;
        // ⛔ A STATEMENT AN EXPANSION OWNS: a site of this statement met a question only an expansion of
        // the parameterized definition being bound as itself can answer (EditionContext.NoteExpansionDeferred). Its own
        // operands' rules were asked and reported as usual; what the verb binder built over the deferred part is not a
        // refusal and not a gap, so neither ledger check below speaks for it. What it built is KEPT inside the deferral: the statements nested in it — an IF's branches under a condition read through a formal — are
        // the same in every expansion, so the edition pass walks them in the skeleton as in any class.
        string? deferred = ctx.Edition.TakeExpansionDeferredSince(deferredMark);
        if (deferred is not null && core is not BoundDeferredToExpansion) core = new BoundDeferredToExpansion(deferred, core);
        // ⛔ THE REFUSAL LEDGER'S CHECK. A refusal node — a BoundRejected, or a refused operand or
        // condition — says the SOURCE is wrong and that its site reported why. If this statement bound one and
        // drew no error, the site lied, and the node would compile clean and abort the run unit when reached: fail
        // the compile instead. The factories' own backstop only sees "no error ANYWHERE", which an unrelated
        // earlier error satisfies; this is the per-statement answer. TAKEN, like the two ledgers beside it: a nested
        // statement already answered for its own refusals, so they are never this statement's.
        if (ctx.Edition.TakeRefusalsSince(refusalMark) && !drewError && deferred is null)
            ctx.Edition.Error(DiagnosticCatalog.UnreportedRefusal,
                EditionContext.UnreportedRefusalMessage($"a {s.Start.Text.ToUpperInvariant()} statement"));
        // An UNBUILT operand is the operand-level BoundUnsupported: announced (below) unless the statement drew an
        // error, and always taken off the ledger here so an enclosing statement does not answer for it again.
        string? unbuiltOperand = ctx.Edition.TakeUnbuiltSince(unbuiltMark);
        // ⛔ THE DEFERRAL ANNOUNCES ITSELF. `BoundUnsupported` was the carrier for three
        // incompatible jobs — a feature WiseOwl COBOL has not built, an ill-formed OPERAND, and an illegal
        // PLACEMENT — and the emitter rendered all three as the same run-time `NotImplemented.Run(...)`. The two
        // user-error jobs have moved to bind-time diagnostics at their own sites; what is left here is job ONE,
        // and it is reported so it can never again be invisible: before this, a program carrying an
        // unimplemented statement on a path the flow skipped compiled clean, ran to normal completion and said
        // NOTHING, at any stage, ever.
        // ⛔ THIS IS THE INVARIANT, AND IT IS HERE BECAUSE HERE IS THE ONLY PLACE IT CANNOT BE FORGOTTEN. Every
        // statement the grammar accepted funnels through this method, which already positions the diagnostic
        // cursor, so a NEW `BoundUnsupported` written anywhere in any verb binder inherits the
        // report by construction — never a per-site habit, which produces an asymmetry
        // (two of START's five refusals carry a diagnostic and three do not). A WARNING, not an
        // error: the gap is the COMPILER's, so it must not fail a compile the standard gives a meaning to —
        // §1.4's staged-loud posture is unchanged, it merely stopped being silent.
        // ⛔ AND ONLY FOR A STATEMENT NOTHING REFUSED. A site that knows the SOURCE is wrong builds
        // a BoundRejected, which reported its own error; but an operand the resolver returned null for is the one
        // case a site cannot classify — the null is either REPORTED (an undefined name, a subscript on a
        // non-table item) or a shape the resolver has not built — and the error count since this statement began
        // is what tells the two apart. A statement whose bind already drew an error is a refused statement: the
        // compile fails anyway, and announcing a gap in WiseOwl COBOL on top of it (`INSPECT A(1) …` on a non-table
        // item would draw COBOL2096 AND "not implemented") sends the user after the wrong party.
        if (!drewError && deferred is null && (core is BoundUnsupported { Feature: var f } ? f : unbuiltOperand) is { } gap)
        {
            ctx.Edition.Warning(DiagnosticCatalog.StatementNotImplemented,
                $"{gap} — not implemented; reaching this statement aborts the run unit "
                + "(DESIGN §1.4)");
            // ⛔ AND THE STATEMENT IS THE DEFERRAL, so what the warning says is what runs. An unbuilt OPERAND leaves an
            // error node inside the verb's bound node, and a verb emitter has no character image, place or value for it:
            // lowering the verb crashed the compiler (kb/Work PB7370, INSPECT … FOR ALL LINAGE-COUNTER). The statement
            // is replaced HERE, once, by the statement-level deferral the emitter renders as the run-time refusal, so no
            // verb emitter has to know about unbuilt operands.
            if (core is not BoundUnsupported)
                core = new BoundUnsupported(gap) { At = core.At, DebugLine = core.DebugLine };
        }
        // ⛔ THROUGH Rewrap, NOT AROUND: a multi-operand CLOSE/FREE/INITIALIZE/INITIATE/OPEN/TERMINATE/VALIDATE
        // binds to a BoundImplicitSeries — N separate statements per the seven identically-worded general rules
        // (ISO §2023:14.9.20.4 GR3 and siblings) — and EcWrap distributes the checked wrapper over its members to give
        // each one the statement site a RESUME … NEXT STATEMENT resumes AFTER. A desugar wrap that enclosed the
        // series in a BoundSequence would hide it from EcWrap and silently restore the lost-resume defect for every
        // such statement carrying a function-identifier or an object-property reference; Rewrap therefore lands
        // the hoist on the FIRST implicit statement and leaves the series outermost. An operand of an implicit statement
        // of its own (an identifier-1 of INITIALIZE, FREE or VALIDATE) is not among what is left here: ImplicitStatement
        // gave that implicit statement its steps. A non-series statement goes through untouched.
        core = BoundImplicitSeries.Rewrap(core, n => WithOperandSteps(n, marks, identificationMark));
        StatementLine = savedLine;
        evaluations.Dispose();
        // ⛔ THE ONE PLACE A STATEMENT BECOMES A DEBUG TRIGGER (X3.23-1985 USE FOR DEBUGGING general rules 5-8;
        // docs/CONTROL_FLOW_DESIGN.md D20), because this is the funnel every statement passes through, nested ones included — rule 7
        // makes each imperative verb a statement of its own, so each plans for itself. OUTSIDE the EC wrapper: a debugging section
        // is no part of the statement's checked scope. No node when no target is referenced, so a program without one binds as before.
        var bound = host.EcNames.EcWrap(s, core);
        if (!InDebuggingSection && ctx.Table.DebugTargets is { Count: > 0 } debugTargets
            && DebugTriggerPlanner.Plan(core, debugTargets) is { Count: > 0 } planned)
        {
            // The references the fires describe are identified once, when the statement begins (§1985:IV.4.3.8): the binder's identification point, ahead of everything the node encloses.
            var (fires, identify, identifications) = DebugTriggerIdentification.Identify(ctx.Data, planned);
            bound = new BoundDebugTriggered(bound, fires, ctx.SourceLine(s)) { At = core.At, Identify = identify, Identifications = identifications };
        }
        // DESIGN-listing.md section 6.9: the outermost node is the one the backend meets first, so it carries where the statement is written.
        // A node the verb binder returned from a nested statement keeps that statement's own.
        bound.Span ??= SpanOf(s);
        bound.NativeArithmeticOperation ??= nativeOperation;
        // ⛔ THE ONE CLASSIFICATION OF A STATEMENT'S OCCURRENCES (DESIGN-listing.md section 6.7.1): each occurrence its names recorded
        // since the mark is this statement's, read or at the store position its linked place stands at.
        ctx.Data.ClassifyOccurrences(occurrenceMark, core.At, s.Start, bound);
        return bound;
    }

    /// <summary>Where statement <paramref name="s"/> is written in the file the user edits
    /// (<see cref="StatementSpan"/>): its first token's position, the position after that token and the position after its last token's
    /// last character, each through the one resultant-to-physical mapping. Null for a statement of a skeleton read from the repository (no file of this compilation holds it).
    /// A last token in another file than the first (or before it) ends the span where it begins.</summary>
    private StatementSpan? SpanOf(Core.StatementContext s)
    {
        var at = WiseOwl.Cobol.Frontend.Common.ExpansionToken.CursorOf(s.Start);   // the statement's own first token, as this funnel's cursor
        if (!at.IsSet || at.Region is { IsRepositoryText: true }) return null;
        var stopToken = s.Stop is { } stop && stop.TokenIndex >= s.Start.TokenIndex ? stop : s.Start;
        var last = WiseOwl.Cobol.Frontend.Common.ExpansionToken.CursorOf(stopToken);
        return StatementSpan.Of(ctx.Edition.LocationOf(at.Line, at.Column),
            ctx.Edition.LocationOf(at.Line, at.Column + Math.Max(s.Start.Text?.Length ?? 1, 1) - 1),
            ctx.Edition.LocationOf(last.Line, last.Column + Math.Max(stopToken.Text?.Length ?? 1, 1) - 1));
    }

    /// <summary>Whether <paramref name="statement"/> itself references the DEBUG-ITEM register or a member, whole, reference-modified or as a
    /// subscript or window position (<see cref="BoundReferences"/>: a place or a position that reads the register's item).
    /// ⛔ ITS OPERAND-EVALUATION PRE-OPS ARE ITS OWN REFERENCES: a subscript or reference-modifier position that is not a
    /// storage item's (DEBUG-SUB-1 has none: the register is the runtime's) is evaluated into a temporary by a pre-op still pending on
    /// <c>PendingPreOps</c> from <paramref name="preOpMark"/>, and the node reads only the temporary, so the walk asks those pre-ops too.
    /// A nested statement drained its own before this one is asked.</summary>
    private bool ReferencesDebugItem(BoundStatement statement, int preOpMark, int identificationMark)
    {
        if (BoundReferences.Of(statement).Places.Any(place => ctx.Table.IsDebugRegister(place.NamedItem))) return true;
        foreach (var preOp in ctx.Data.Procedure.PendingPreOps.Since(preOpMark))
            if (BoundReferences.Of(preOp).Places.Any(place => ctx.Table.IsDebugRegister(place.NamedItem))) return true;
        // A receiver's identification is the same evaluation, taken off the pre-op queue to run at the receiver's store.
        foreach (var identification in ctx.Data.Procedure.ReceiverIdentifications.Since(identificationMark))
            foreach (var step in identification.Open)
                if (BoundReferences.Of(step).Places.Any(place => ctx.Table.IsDebugRegister(place.NamedItem))) return true;
        return false;
    }

    /// <summary><paramref name="core"/> with the operand-evaluation steps registered past <paramref name="marks"/> and the receivers' identifications
    /// past <paramref name="identificationMark"/>: the identification brackets innermost (the emitter opens each at its receiver's store), then the
    /// hoisted pre-ops, then the object-property accessors. When a step activates something the whole is a <see cref="BoundActivationSite"/>: the
    /// statement an operand activation was specified in is where a RESUME AT NEXT STATEMENT for the condition it propagates lands
    /// (ISO §2023:14.9.33.4 GR2a 2./3.).</summary>
    private BoundStatement WithOperandSteps(BoundStatement core, OperandEvaluationWindow.PendingMark marks, int identificationMark)
    {
        core = WrapReceiverIdentifications(core, identificationMark);
        core = host.Window.Hoist(core, marks.PreOps);
        core = host.PropertyAccess.OoWrapPropertyOps(core, marks.PropertyOps);
        return ctx.Data.Procedure.OperandEvaluations.Current is { Steps: > 0 } count ? new BoundActivationSite(core) { EvaluatesClauses = count.OfClauses, EvaluatesArguments = count.OfArguments } : core;
    }

    /// <summary>⛔ ONE IMPLICIT STATEMENT OF A MULTI-OPERAND STATEMENT, WITH ITS OWN OPERANDS' EVALUATION: INITIALIZE (ISO §2023:14.9.20.4 GR3), FREE
    /// (§2023:14.9.15.4 GR2) and VALIDATE (§2023:14.9.50.4 GR3) with several identifiers are each "the same as if a separate … statement had been
    /// written for each" of them "in the same order", so what identifies an operand (a subscript or reference modifier lowered to a §2023:15.4
    /// temporary, a function activation in one, an object property's accessors) runs when that implicit statement begins, after the ones before it have
    /// stored (§2023:14.6.4: "as the first operation of the execution of that statement"), never ahead of the written statement. Null when
    /// <paramref name="bind"/> refused the operand.
    /// <para><paramref name="repeated"/> are the steps of an operand the written statement names once and every implicit statement has
    /// (INITIALIZE's identifier-2): each implicit statement evaluates it for itself, after its identifier-1 (left to right).</para></summary>
    internal BoundStatement? ImplicitStatement(Func<BoundStatement?> bind, IReadOnlyList<BoundStatement>? repeated = null)
    {
        var marks = host.Window.Mark;
        int identificationMark = ctx.Data.Procedure.ReceiverIdentifications.Mark();
        using var evaluations = ctx.Data.Procedure.OperandEvaluations.Enter(default);
        if (bind() is not { } core) return null;
        if (!core.At.IsSet) core.At = ctx.Edition.Cursor;
        if (repeated is { Count: > 0 }) core = new BoundSequence([.. host.Window.OperandSteps([.. repeated]), core], OwnScope: true);
        return WithOperandSteps(core, marks, identificationMark);
    }

    /// <summary>The receivers <paramref name="core"/> identifies as it stores each one (<c>ReceivingOperandBinder.ResolveReceivingAtStore</c>), drained from <paramref name="mark"/> into the <see cref="BoundReceiverBrackets"/> whose scope the emitter opens
    /// at each receiver's store. The statement unchanged when it has none.</summary>
    private BoundStatement WrapReceiverIdentifications(BoundStatement core, int mark) =>
        ctx.Data.Procedure.ReceiverIdentifications.AnyAfter(mark)
            ? new BoundReceiverBrackets(core, ctx.Data.Procedure.ReceiverIdentifications.DrainFrom(mark))
            : core;

    /// <summary>Whether the paragraph now binding is in a debugging section, whose own statements trigger no debugging section
    /// (X3.23-1985 USE FOR DEBUGGING general rule 1, §1985:XV.3.2.4 GR1).</summary>
    private bool InDebuggingSection => ctx.CurrentSection is { IsDebugging: true };

    /// <summary>The source line of the statement now binding — the §2023:7.3.25 line an operand activation's checking
    /// profile is taken at (<c>OperandEvaluationWindow.DrainPending</c>). Saved and restored around a nested
    /// statement by <see cref="BindStatement"/>. Null while the clauses of files, items and reports bind, whose activations take the state of the statement that
    /// evaluates them (<see cref="WiseOwl.Cobol.Runtime.Exceptions.EcCheckingProfile.OfEvaluatingStatement"/>).</summary>
    internal int? StatementLine { get; private set; }

    /// <summary>How many §2023:14.9.49.3 SR11 violations <see cref="BindStatement"/> has reported — compared across a
    /// statement's bind so an enclosing statement does not report again the store its nested statement reported.</summary>
    private int _controlStoreReports;

    /// <summary>ENTER language-name-1 [routine-name-1] (§1985:VI.6.12.2): not provided. §1985:I.1.5.2.5.5 lets
    /// an implementation "include the ENTER statement or not", ISO 2023 has no ENTER and GnuCOBOL refuses it (CLAUDE.md
    /// rule 1), and no language-name is "specified by the implementor" (§1985:VI.6.12.3 SR1), so every ENTER is refused by
    /// name rather than compiled to nothing, which ran a program as if the other-language routine had run.
    /// <para>The statement's edition gate (the construct <c>enter-removed-2002</c>) is asked where every statement gate is, on
    /// recognition by the version-conformance pass (<c>VersionConformancePass.ParseArm.VisitEnterStatement</c>). The
    /// statement is deleted from COBOL-2002, so from 2002 that gate's error is the one report and the binder binds the no-op. Under <c>--permissive</c> the gate only warns, and the statement, which is not provided at any edition, still draws
    /// the refusal.</para></summary>
    private BoundStatement BindEnter(Core.EnterStatementContext enter) =>
        GateRefuses(Constructs.EnterRemoved2002)
            ? new BoundNop()
            : BoundRejected.Report(ctx.Edition, DiagnosticCatalog.EnterStatementNotProvided,
                $"ENTER {enter.enterOperand().GetText().ToUpperInvariant()}: this implementation does not provide the ENTER "
                + "statement (§1985:I.1.5.2.5.5 leaves it to the implementor; no language-name is specified, §1985:VI.6.12.3 SR1)");

    private BoundStatement BindStatementCore(Core.StatementContext s) => s switch
    {
        _ when s.displayStatement() is { } d => host.Accept.BindDisplay(d),
        _ when s.moveStatement() is { } m => host.Move.Bind(m),
        _ when s.addStatement() is { } a => host.Arith.BindAdd(a),
        _ when s.subtractStatement() is { } sub => host.Arith.BindSubtract(sub),
        _ when s.multiplyStatement() is { } mul => host.Arith.BindMultiply(mul),
        _ when s.divideStatement() is { } div => host.Arith.BindDivide(div),
        _ when s.computeStatement() is { } c => host.Arith.BindCompute(c),
        _ when s.ifStatement() is { } iff => host.ControlFlow.BindIf(iff),
        _ when s.performStatement() is { } p => host.Perform.BindPerform(p),
        _ when s.setStatement() is { } set => host.Set.BindSet(set),
        _ when s.searchStatement() is { } se => host.Search.BindSearch(se),
        _ when s.evaluateStatement() is { } ev => host.Evaluate.Bind(ev),
        _ when s.inspectStatement() is { } ins => host.Inspect.Bind(ins),
        _ when s.searchAllStatement() is { } sa => host.Search.BindSearchAll(sa),
        _ when s.goToStatement() is { } g => host.ControlFlow.BindGoTo(g),
        _ when s.alterStatement() is { } al => host.Alter.BindAlter(al),   // 85-only; rejected ≥2002 inside the pass gate (deleted by ISO/IEC 1989:2002)
        _ when s.exitStatement() is { } e => host.ControlFlow.BindExit(e),
        _ when s.openStatement() is { } o => host.SeqIo.BindOpen(o),
        _ when s.closeStatement() is { } c => host.SeqIo.BindClose(c),
        _ when s.writeStatement() is { } w => host.SeqIo.BindWrite(w),
        _ when s.readStatement() is { } r => host.SeqIo.BindRead(r),
        _ when s.rewriteStatement() is { } rw => host.SeqIo.BindRewrite(rw),
        _ when s.startStatement() is { } st => host.KeyedIo.BindStart(st),
        _ when s.deleteStatement() is { } del => host.KeyedIo.BindDelete(del),
        _ when s.deleteFileStatement() is { } dfs => host.KeyedIo.BindDeleteFile(dfs),
        _ when s.unlockStatement() is { } ul => host.FileLock.BindUnlock(ul),
        _ when s.stringStatement() is { } sstr => host.Strings.BindString(sstr),
        _ when s.unstringStatement() is { } suns => host.Strings.BindUnstring(suns),
        _ when s.acceptStatement() is { } ac => host.Accept.BindAccept(ac),
        // The communication facility (ISO/IEC 1989:2002 Annex A.2). The edition pass gates it.
        _ when s.acceptMessageCountStatement() is { } amc => host.Communication.BindAcceptMessageCount(amc),
        _ when s.enableStatement() is { } en => host.Communication.BindEnable(en),
        _ when s.disableStatement() is { } dis => host.Communication.BindDisable(dis),
        _ when s.purgeStatement() is { } pur => host.Communication.BindPurge(pur),
        _ when s.communicationReceiveStatement() is { } crv => host.Communication.BindReceive(crv),
        _ when s.communicationSendStatement() is { } csn => host.Communication.BindSend(csn),
        _ when s.initializeStatement() is { } ini => host.Init.Bind(ini),
        // ── The asynchronous messaging facility (ISO §2023:14.9.31 RECEIVE, §2023:14.9.38 SEND; DESIGN-message-control.md §4.3). It exists from 2023
        //    (Constructs.AsyncMessaging2023): below that the statement binds to a no-op and the edition pass's COBOL0900 is the whole answer. ──
        _ when s.messagingReceiveStatement() is { } rcv => BindIntroducedAt(Constructs.AsyncMessaging2023, () => host.Messaging.BindReceive(rcv)),
        _ when s.messagingSendStatement() is { } snd => BindIntroducedAt(Constructs.AsyncMessaging2023, () => host.Messaging.BindSend(snd)),
        _ when s.commitFacilityStatement() is not null || s.rollbackFacilityStatement() is not null
            => BindCommitRollback(s.commitFacilityStatement() is not null),
        // ── The VALIDATE facility (ISO/IEC 1989:2002 §14.8.46, §2023:14.9.50; DESIGN-validate-facility.md). It exists from 2002
        //    (Constructs.ValidateStatement2002): below that the statement binds to a no-op and the edition pass's COBOL0900 is the whole answer. ──
        _ when s.validateFacilityStatement() is { } val => BindIntroducedAt(Constructs.ValidateStatement2002, () => host.Validate.Bind(val)),
        _ when s.continueStatement() is { } cont => host.ControlFlow.BindContinue(cont),
        // NEXT SENTENCE is a PHRASE, not a statement: the grammar parses it as one so `statementBlock` spells the
        // printed `{ statement | NEXT SENTENCE }` braces, and THIS is where its position is decided — admitted only
        // as a whole brace alternative (IsNextSentenceArm), refused everywhere else.
        _ when s.nextSentenceStatement() is not null => IsNextSentenceArm(s.Parent as Core.StatementBlockContext)
            ? new BoundNextSentence(ctx.SourceLine(s))
            : BoundRejected.Report(ctx.Edition, DiagnosticCatalog.StatementFormatShape, "NEXT SENTENCE: it is a "
                + ctx.Edition.Edition.Cite(
                    "phrase of exactly two general formats — IF (§1985:VI.6.16.2), as the whole of the THEN or "
                    + "ELSE phrase, and both SEARCH formats (§1985:VI.6.22.2), as the whole of a WHEN phrase's body",
                    "phrase of exactly three general formats — IF Format 2 (§2023:14.9.19.2), as the whole of the THEN or "
                    + "ELSE phrase, and both SEARCH formats (§2023:14.9.37.2), as the whole of a WHEN phrase's body",
                    y2002: "phrase of exactly three general formats — IF Format 2 (§2002:14.8.18.1), as the whole of the THEN or "
                    + "ELSE phrase, and both SEARCH formats (§2002:14.8.34.1), as the whole of a WHEN phrase's body",
                    y2014: "phrase of exactly three general formats — IF Format 2 (§2014:14.9.18.1), as the whole of the THEN or "
                    + "ELSE phrase, and both SEARCH formats (§2014:14.9.34.1), as the whole of a WHEN phrase's body")
                + " — and "
                + "this position is none of them: not an AT END or other conditional phrase, not an inline PERFORM "
                + "or EVALUATE body, not a sentence of its own, and never beside another statement in the same "
                + "phrase. Use CONTINUE, or restructure with a scope terminator"),
        // STOP RUN vs STOP literal (X3.23-1985 Format 2 — communicate to the operator, then CONTINUE): the
        // literal form does not bind as STOP RUN (it is edition-gated ≥2002 by
        // the validator, its 85 semantics implemented via BoundStopLiteral).
        _ when s.stopStatement() is { } stop => host.ControlFlow.BindStop(stop),
        _ when s.gobackStatement() is { } gb => host.Goback.BindGoback(gb),   // §2023:14.9.18 — called-program return; 2002+ gated
        _ when s.invokeStatement() is { } inv => host.Invoke.OoBindInvoke(inv),   // §2023:14.9.23 — OO method invocation (2002+ grammar-gated)
        _ when s.callStatement() is { } call => host.Call.BindCall(call),
        _ when s.cancelStatement() is { } cancel => host.Cancel.BindCancel(cancel),
        // ENTRY: ISO/IEC 1989 defines no ENTRY statement — a vendor extension, which this implementation admits under
        // no dialect (the COBOL1941/1970 posture). It is not a DEFERRAL (a COBOL1756
        // warning and a run-time abort), which would be a promise to build something the standard does not contain.
        _ when s.entryStatement() is not null => BoundRejected.Report(ctx.Edition, DiagnosticCatalog.StatementFormatShape, "ENTRY: ISO/IEC 1989 defines no ENTRY statement — a secondary entry point is a vendor extension, and "
            + "this implementation admits none ("
            + ctx.Edition.Edition.CiteRule("§1985:I.1.5.2.5.2", "§2023:4.2.2",
                y2002: "§2002:3.1.1",
                y2014: "§2014:3.2.1") + "). Make the entry point a separate program, or a "
            + "nested program, and CALL it"),
        // ENTER language-name [routine-name] (X3.23-1985 Nucleus, deleted by ISO 2002 — 0902-gated >=2002 by the
        // version-conformance pass's parse arm, VCR Table 7 row 7.16): not provided at 85, refused by name.
        _ when s.enterStatement() is { } enter => BindEnter(enter),
        // USE (ISO §2023:14.9.49.3 SR1). The ONE legal position, the first sentence of a declarative
        // section, is consumed by ProcedureTableBuilder.DeclCollectSection and never reaches this binder, so a USE
        // statement bound HERE is misplaced by construction: in a nondeclarative paragraph, in a declarative
        // paragraph, or after the section's first sentence. It must not fall to the bottom arm and be announced as
        // a feature WiseOwl COBOL has not implemented.
        _ when s.useStatement() is not null => BoundRejected.Report(ctx.Edition, DiagnosticCatalog.UseStatementPlacement,
            "USE: a USE statement shall immediately follow a section header in the declaratives portion of the "
            + $"procedure division and shall appear in a sentence by itself ({ctx.UsePlacementRule(s.useStatement())}); this one is "
            + (ctx.Enclosing.InDeclarative
                ? "inside a declarative section, after its first sentence"
                : "in the nondeclarative portion of the procedure division")),
        _ when s.sortStatement() is { } srt => host.Sort.BindSort(srt),
        _ when s.mergeStatement() is { } mrg => host.Merge.BindMerge(mrg),
        _ when s.releaseStatement() is { } rls => host.Sort.BindRelease(rls),
        _ when s.returnStatement() is { } ret => host.Sort.BindReturn(ret),
        _ when s.initiateStatement() is { } rwi => host.Rw.BindInitiate(rwi),     // Report Writer (ISO §2023:14.9.21)
        _ when s.generateStatement() is { } rwg => host.Rw.BindGenerate(rwg),     // Report Writer (ISO §2023:14.9.16)
        _ when s.terminateStatement() is { } rwt => host.Rw.BindTerminate(rwt),   // Report Writer (ISO §2023:14.9.46)
        _ when s.suppressStatement() is { } rws => host.Rw.BindSuppress(rws),     // Report Writer (ISO §2023:14.9.45)
        _ when s.raiseStatement() is { } ra => host.Raising.BindRaise(ra),               // EC model (ISO §2023:14.9.29; 2002+ gated)
        _ when s.resumeStatement() is { } rs => host.Ec.BindResume(rs),             // EC model (ISO §2023:14.9.33; 2002+ gated)
        _ when s.allocateStatement() is { } al => host.Ptr.BindAllocate(al),      // dynamic storage (ISO §2023:14.9.3; Phase-4b inc 2)
        _ when s.freeStatement() is { } fr => host.Ptr.BindFree(fr),              // dynamic storage (ISO §2023:14.9.15; Phase-4b inc 2)
        _ => new BoundUnsupported($"statement '{FirstToken(s)}'"),
    };

    internal List<BoundStatement> BindBlocks(IEnumerable<Core.StatementBlockContext> blocks) =>
        blocks.SelectMany(b => b.statement()).Select(BindStatement).ToList();

    /// <summary>⛔ THE ONE READING OF THE PRINTED <c>{ statement | NEXT SENTENCE }</c> BRACES. True
    /// when <paramref name="block"/> is exactly the NEXT SENTENCE alternative of one of the three general formats
    /// that print it — IF Format 2's THEN or ELSE phrase (ISO §2023:14.9.19.2) and a WHEN phrase of either SEARCH
    /// format (§2023:14.9.37.2) — and so the WHOLE of that phrase: a brace offers alternatives, one of which is
    /// written (§2023:5.2.6.3), never both. Read from the parse tree's own shape, so the funnel that binds the
    /// statement and the SEARCH SR4 screen (<c>StatementValidation.CheckSearchEndSearchNextSentence</c>) ask the
    /// same question. Anywhere else the grammar lets NEXT SENTENCE through — an AT END phrase (whose operand is
    /// an imperative-statement), an inline PERFORM or EVALUATE body, a sentence of its own, beside another
    /// statement — no format prints it. IF Format 2's arms under an END-IF are refused by
    /// <c>VersionConformancePass.VisitIfStatement</c> (COBOL7486).</summary>
    internal static bool IsNextSentenceArm(Core.StatementBlockContext? block) =>
        block is { Parent: Core.IfStatementContext or Core.SearchWhenClauseContext or Core.SearchAllWhenClauseContext }
        && block.statement() is [{ } only] && only.nextSentenceStatement() is not null;

    // ── ON SIZE ERROR phrase (ISO §2023:14.7.5) ───────────────────────────────────────────────────────────────────

    /// <summary>The statement's [NOT] ON SIZE ERROR pair through the ONE <see cref="PhraseBlocks.Bind"/>, or null when
    /// neither phrase is written.</summary>
    internal SizeErrorPhrase? BindSizeError(Core.ConditionalPhrasesContext phrases)
    {
        var (onErr, notErr) = PhraseBlocks.Bind(phrases, ConditionalPhraseFamily.SizeError, b => BindBlocks([b]));
        return onErr is null && notErr is null ? null : new SizeErrorPhrase(onErr, notErr);
    }

    // ── Parse-tree helpers ─────────────────────────────────────────────────────────────────────────────────

    internal static IEnumerable<IParseTree> Children(IParseTree node)
    {
        for (int i = 0; i < node.ChildCount; i++) yield return node.GetChild(i);
    }

    private static string FirstToken(IParseTree node) =>
        node.ChildCount > 0 ? node.GetChild(0).GetText() : node.GetText();

    /// <summary>A statement of a facility that exists from an edition on (<paramref name="construct"/>): bound by <paramref name="bind"/> where it exists, and below
    /// that edition a no-op, because the statement parses at EVERY edition (the union grammar) and the edition pass's COBOL0900 is the whole
    /// answer there, with no second diagnosis of operands the edition does not give a meaning.</summary>
    private BoundStatement BindIntroducedAt(string construct, Func<BoundStatement> bind) =>
        GateRefuses(construct) ? new BoundNop() : bind();

    /// <summary>⛔ THE STATEMENT BINDER READS A CONSTRUCT'S EDITION GATE, IT NEVER ASKS ONE (D7, DESIGN-version-conformance-pipeline.md:
    /// <c>VersionConformancePass</c> is THE ONE edition gate): whether the gate of <paramref name="construct"/> reports an ERROR at this compilation,
    /// read from the one verdict <see cref="ConstructRegistry.Check"/> reports (<see cref="ConstructRegistry.GateErrorCodeAt"/>), so the binder's
    /// quiet branch and the pass's report cannot disagree. Where it does, that report is the whole answer and the binder adds no diagnostic of its
    /// own: a facility statement below its introduction (<see cref="BindIntroducedAt"/>; a not-yet-introduced construct is an error on both axes),
    /// ENTER from its removal (<see cref="BindEnter"/>; a removed construct only warns under <c>--permissive</c>, where the binder still refuses it)
    /// and the message-tag operand screen (<see cref="GatedMessageTagScreen"/>).</summary>
    private bool GateRefuses(string construct) => ctx.Edition.GateRefuses(construct);

    /// <summary>COMMIT / ROLLBACK (ISO §2023:14.9.7, §2023:14.9.36): §2023:14.9.7.3/§2023:14.9.36.3 SR1 rejects the
    /// statement in a RECURSIVE source element at bind (a function and a method are ALWAYS recursive, §2023:8.6.6), and the
    /// IDENTITY node lets the VersionConformancePass enforce SR2's SORT/MERGE procedure ban. The statement is the run
    /// unit's whatever element executes it (§2023:14.9.7.1: "all files subject to active APPLY COMMIT clauses in the run
    /// unit"): the emitter calls the run unit's commit control, which raises EC-FLOW-COMMIT / EC-FLOW-ROLLBACK for GR2's
    /// dynamic reach (§2023:9.1.18.7). The node carries this element's files under commit control, the ones whose refusal the
    /// statement tells through its own exception processing (<see cref="BoundCommitRollback.Files"/>).</summary>
    private BoundStatement BindCommitRollback(bool isCommit)
    {
        string verb = isCommit ? "COMMIT" : "ROLLBACK";
        string cite = isCommit ? "§2023:14.9.7.3 SR1" : "§2023:14.9.36.3 SR1";
        if (host.UnitRecursive || host.InMethod || ctx.UnitKind is SourceElementKind.FunctionDefinition or SourceElementKind.FunctionPrototype)
        {
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.CommitRollbackContext,
                $"{verb} shall not be specified in a recursive source element ({EditionInfo.Designated(cite)}; a function or "
                + "method is always recursive, §2023:8.6.6)");
        }
        // The files of a CONTAINER's clause this element names (ApplyCommitBinder.ForeignCommitFiles): a refusal of one is told by
        // its describing element, and a TURN directive here that names it still decides the checking of that refusal
        // (BoundCommitRollback.ForeignFiles).
        return new BoundCommitRollback(isCommit, [.. ctx.Data.ApplyCommit.Clause?.Files ?? []], ctx.Data.ApplyCommit.ForeignCommitFiles());
    }
}
