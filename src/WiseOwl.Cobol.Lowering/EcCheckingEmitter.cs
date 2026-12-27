// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Lowering.Verbs;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Lowering;

using static WiseOwl.Cobol.Lowering.ProgramClassRefs;

/// <summary>
/// A statement under exception checking (ISO §2023:14.6.13, §2023:7.3.25.4 GR6): the guard a <see cref="BoundEcChecked"/> wrapper carries, with the
/// flags the statement's own line enables (<see cref="CheckingScopeEmitter"/>), the catch of a fatal condition an operand raises, the landing of a RESUME a runtime raise site or an operand
/// activation propagates, and the frame of the statement's I-O statuses. The processing of a condition is <see cref="ConditionRaiseEmitter"/>'s.
/// <para>Every artifact here is gated: a compilation group with no enabling TURN, no F3, no RAISE/RESUME/RAISING and no EXCEPTION-* function emits no exception scaffolding at all
/// (the zero-scaffolding invariant).</para>
/// </summary>
internal sealed class EcCheckingEmitter(EmitContext ctx, EcState ecState, DispatchState dispatch, IStatementSink statements, PlaceTable places, CheckingScopeEmitter scopes, ConditionRaiseEmitter raises)
{
    private EmitBuilder B => ctx.NodeBuilder;

    /// <summary>The conditions a statement guard is emitted for, in the order of Table 13: the rows of the one catalog that a runtime raise site raises
    /// while the statement runs. A guard sets <c>ExceptionEngine.SetChecking</c> for each enabled condition whose raise site asks the run time
    /// (<see cref="EcInfo.Gate"/>) and sets nothing for one its operands throw because the compiler told them to (<see cref="EcInfo.ThrownByOperand"/>). A fatal condition's guard also catches what is thrown,
    /// for the USE F3 dispatch (<see cref="EmitArgOrPlain"/>); a nonfatal one's needs no catch, for the raise site itself runs the selection
    /// (<see cref="EmitGatesOrInner"/>).</summary>
    internal static readonly ImmutableArray<EcInfo> Gates = [.. ExceptionCatalog.Level3Rows.Where(row => row.Gate is not null || row.ThrownByOperand)];

    /// <summary>§2023:14.6.13.1.3 GR2 ("If the executed statement is a MERGE or SORT statement, then the rules for
    /// those statements apply") precedes the declarative-then-terminate of 5) and the run-unit termination of 7).
    /// True for a SORT or MERGE statement's guard, whose catch then disposes of every condition the runtime marked
    /// <c>RaisedBySortMerge</c> by the verb: the applicable declarative runs, the statement is terminated and
    /// execution continues after it, the reading <c>__IoCheckEc(…, __verbRule: true)</c> applies to the implicit
    /// transfers' I-O statuses (docs/conformance/3 D-SMA). The mark, not the exception-name,
    /// decides, because the rule keys on the statement that executed: <c>CobolSort</c> sets it on whatever its
    /// statement entries raise (an EC-SORT-MERGE-* condition, an EC-LOCALE-* one from a locale-collated key), while a
    /// condition from a statement of an input or output procedure (or the same EC-SORT-MERGE names raised by a
    /// RELEASE or RETURN) arrives unmarked and keeps 5)/7).
    /// <para>Only from 2023 (VCR row 7.133, <see cref="DialectBehavior.SortMergeStatementDisposesItsFatalConditions"/>):
    /// §2014:14.6.12.1.2 and §2002:14.5.12.1.2 have no such item, a fatal exception condition runs the applicable declarative
    /// and "If execution of the declarative completes normally the execution of the run unit is terminated abnormally", so at
    /// <c>--std 2002</c> and <c>2014</c> the SORT/MERGE guard keeps the general fatal disposition like every other statement's.
    /// <see cref="SortTransferEmitter"/>'s implicit-transfer hooks ask this one predicate too
    /// (<see cref="SortMergeDisposesFatalConditions"/>).</para></summary>
    internal static bool VerbDisposes(BoundStatement inner, int dialectLevel) =>
        inner is BoundSort or BoundMerge && SortMergeDisposesFatalConditions(dialectLevel);

    /// <summary>Does the edition compiled for hand a SORT/MERGE's own fatal conditions (its raises and the fatal status of
    /// an implicit transfer) to the verb's rules (§2023:14.6.13.1.3 GR2) rather than to the general fatal procedure?</summary>
    internal static bool SortMergeDisposesFatalConditions(int dialectLevel) =>
        DialectBehaviors.IsActive(DialectBehavior.SortMergeStatementDisposesItsFatalConditions, dialectLevel);

    /// <summary>The checking of one statement (§2023:7.3.25.4 GR6): when any condition enabled at it carries WITH LOCATION, the (Table-12 statement name, §2023:15.30.3 RV2 location) pair enters the
    /// runtime's ambient slot together with the names it covers (§2023:15.32.3 RV1 is per-condition, so a raise of an uncovered name still answers spaces), and every raise site then
    /// reaches the pair through the 2-argument <c>ExceptionEngine.Set</c>. Save/restore, not set/clear, so a CALL inside the statement restores this statement's context when the callee returns.
    /// File-scoped entries are excluded: WITH LOCATION on <c>EC-I-O-… FILE F1</c> is per-(name, FILE), which a name set cannot express; the I-O path keeps its per-file <c>__locMask</c> channel
    /// through <c>__IoCheckEc</c>, and its SetIo passes the pair positionally, which always wins over the ambient fallback.</summary>
    public Lowered EmitChecked(BoundEcChecked ec)
    {
        var prev = ecState.Info;
        ecState.Info = ec.Info;
        Lowered lowered;
        var locNames = ec.Info.Enabled.Where(e => e.WithLocation && e.File is null).Select(e => e.Ec).Distinct().ToList();
        if (locNames.Count > 0)
        {
            var b = B;
            using var family = b.Family(EmitFamily.ExceptionStatements);
            int id = ctx.Names.Ordinal(NameSequence.Exception);
            var entered = b.NewLocal(NameStems.EnteredStatement.At(id), RuntimeRefs.ExceptionEngine.EnterStatement.ReturnType);
            var enter = b.LocalDecl(entered, b.Call(RuntimeRefs.ExceptionEngine.EnterStatement, RunUnitNodes.Exceptions(b), b.Constant(Str, ec.Info.StatementName), b.Constant(Str, ec.Info.Location),
                b.ArrayInit(Str, [.. locNames.Select(name => (EmitExpr)b.Constant(Str, name))])));
            // The context is part of the run-time checking state (CheckingFlags.Statement), so while it stands the checking state is not the baseline: other source text reached from inside
            // this statement (a PERFORMed range, a nested statement list) opens one, whether or not a gate flag is set.
            bool standing = ecState.FlagsStanding;
            ecState.FlagsStanding = true;
            var inner = EmitGatesOrInner(ec);
            ecState.FlagsStanding = standing;
            lowered = inner with
            {
                Statements = [enter, b.Try(b.Block(inner.Statements), [], b.Block(b.Do(b.Call(RuntimeRefs.ExceptionEngine.ExitStatement, RunUnitNodes.Exceptions(b), b.Load(b.LocalAt(entered))))))],
            };
        }
        else
            lowered = EmitGatesOrInner(ec);
        ecState.Info = prev;
        return lowered;
    }

    /// <summary>The nonfatal ambient gates enabled at this statement ride a save/set/restore scope around whichever inner dispatch (the fatal-gated or the plain) the statement needs, plus the
    /// RESUME landing for the selection those gates' raise sites now run.
    /// <para>A nonfatal condition raised inside the runtime selects its declarative there (§2023:14.6.13.1.4 #3, through <c>INonfatalSelector.NonfatalDispatch</c>), because the raise has no
    /// statement-level node an emitter could hang a dispatch on. A declarative that completes normally returns to the raise point and the statement finishes; a RESUME does not: §2023:14.9.33.4
    /// GR2/GR3 transfer control out of the interrupted statement, and the runtime expresses that as a <c>RaiseResumeSignal</c> it cannot itself land. This catch is that landing, and it is
    /// emitted with the gates because those gates are exactly the statements whose runtime raise sites are armed.</para></summary>
    private Lowered EmitGatesOrInner(BoundEcChecked ec) => WithStatusStores(ec.Inner, () => EmitGatesWithin(ec));

    /// <summary>§2023:14.6.13.1.4 3)'s last sentence, the test <see cref="ConditionalPhrase"/> puts before every NOT phrase: no nonfatal condition of this activation's statement was
    /// handled since the statement began, so <c>ExceptionEngine.HandledNonfatals</c> has the value the statement's frame read first (<see cref="StatusStores.HandledBefore"/>). Null where
    /// nothing can be handled: outside such a frame, or in a unit with no procedure to select.</summary>
    public EmitExpr? NothingHandled()
    {
        if (ecState.StatusStores is not { } frame || !raises.UnitHasDispatchFunnel) return null;
        var b = B;
        var before = frame.HandledBefore ??= b.NewLocal(ctx.Names.Next(NameStems.HandledBefore), Int);
        return b.Binary(BinaryOp.Equal, b.Call(RuntimeRefs.ExceptionEngine.get_HandledNonfatals, RunUnitNodes.Exceptions(b)), b.Load(b.LocalAt(before)));
    }

    /// <summary>The statement <paramref name="body"/> emits, inside its frame of I-O statuses (<see cref="EcState.StatusStores"/>), with the counts the selections in it compare with
    /// (<see cref="ConditionRaiseEmitter.PendingStatusStores"/>) read before it begins. The operation of a WRITE or REWRITE with a FROM phrase begins after the phrase's MOVE, where
    /// <c>SequentialIoEmitter.FromMove</c> reads the count; until then it is negative. A statement no selection of which asks reads none.</summary>
    private Lowered WithStatusStores(BoundStatement statement, Func<Lowered> body)
    {
        var enclosing = ecState.StatusStores;
        var stores = ecState.StatusStores = new StatusStores();
        var b = B;
        if (IoStatements.IoOperation(statement) is var (io, file))
            stores.SetOperation(stores.Add(file, () => SequentialIoEmitter.StatusBefore(ctx, b), () => RecordAreaStore.FileStatusFactory(ctx.RequiredTree("an input-output statement"), places, file)),
                positions: io is BoundRead or BoundKeyedRead or BoundKeyedStart);
        var lowered = body();
        ecState.StatusStores = enclosing;
        using var family = b.Family(EmitFamily.ExceptionMachinery);
        if (stores.HandledBefore is { } handled)
            lowered = lowered with { Statements = [b.Commented(b.LocalDecl(handled, b.Call(RuntimeRefs.ExceptionEngine.get_HandledNonfatals, RunUnitNodes.Exceptions(b))), "for the NOT phrase (§2023:14.6.13.1.4 3))"), .. lowered.Statements] };
        if (!stores.Read && !(stores.Operation is { BeginsAfterMove: true })) return lowered;
        return lowered with
        {
            Statements = [.. stores.Entries.Select(e => b.LocalDecl(e.Before,
                e.BeginsAfterMove ? b.Constant(Int, -1) : b.Call(RuntimeRefs.CobolFile.StatusUpdates, null, FileOperands.Key(ctx, b, e.File)))), .. lowered.Statements],
        };
    }

    /// <summary>Is the statement one whose own rule goes on inside it after a nonfatal condition (<c>ExceptionEngine.NonfatalGoesOnChecking</c>): GENERATE and TERMINATE
    /// (§2023:14.9.16.4 GR8, §2023:14.9.46.4 GR5) and VALIDATE (§2023:14.9.50.4 GR6)?</summary>
    private static bool GoesOnAfterNonfatal(EcStatementInfo statement) => statement.StatementName.TrimEnd() is "GENERATE" or "TERMINATE" or "VALIDATE";

    /// <summary><see cref="GoesOnAfterNonfatal(EcStatementInfo)"/> of a statement no guard of its own wraps.</summary>
    private static bool GoesOnAfterNonfatal(BoundStatement statement) => statement switch
    {
        BoundGenerate or BoundTerminate or BoundValidate => true,
        BoundActivationSite site => GoesOnAfterNonfatal(site.Inner),
        BoundSequence sequence => sequence.Steps.Any(GoesOnAfterNonfatal),
        _ => false,
    };

    /// <summary>The body of <see cref="EmitGatesOrInner"/>.</summary>
    private Lowered EmitGatesWithin(BoundEcChecked ec)
    {
        ImmutableArray<CheckedCondition> conditions = [.. Gates.Where(g => !g.IsFatal && g.Gate is not null && ec.Info.Enabled.Any(p => p.Ec == g.Name)).Select(g => g.Gate!.Value)];
        // A statement with that rule of its own ends where a condition of its operands' identification was processed (EcStatementInfo.Identification): the same scope and landing.
        // A group with no EC feature raises nothing: its activations have no pickup either.
        bool ends = ecState.Active && ec.Info.IdentificationEndsStatement;
        bool raisesCondition = conditions.Length > 0 || ends;
        bool goesOn = raises.UnitHasDispatchFunnel && GoesOnAfterNonfatal(ec.Info);
        var checking = new StatementChecking(conditions, EndsAtIdentification: ends, GoesOnAfterNonfatal: goesOn);
        if (checking.IsEmpty) return EmitArgOrPlain(ec);
        var b = B;
        int id = ctx.Names.Ordinal(NameSequence.Exception);
        // save / set / restore, never reset. Through, conservatively: the inner dispatch may itself resume past a transfer.
        return Lowered.Through(scopes.GateScope(checking, () =>
        {
            using var family = b.Family(EmitFamily.ExceptionStatements);
            bool enclosing = ecState.GoesOnStanding;
            ecState.GoesOnStanding = goesOn;
            int evaluated = ecState.ArgumentEvaluations;
            var inner = EmitArgOrPlain(ec).Statements;
            ecState.GoesOnStanding = enclosing;
            // A condition the run time raises in an argument leaves the statement without a procedure too (ArgumentConditions).
            bool leaves = ends || ecState.ArgumentEvaluations > evaluated;
            // Only a unit with F3 selection machinery can produce a RESUME here at all: with none, NonfatalDispatch answers "no qualifying declarative" and nothing is thrown, so the catch
            // would be dead text in every such program (the zero-scaffolding invariant applies to what can happen). A `goto` out of a catch clause is legal C# (only a finally block may not
            // be left that way), so the resume landing uses the same dispatcher-transfer idiom as every other raise site. The declarative of an exception object is a format 4 one.
            ImmutableArray<CatchClause> catches = raisesCondition && raises.UnitHasDispatchFunnel || ends && ctx.Element.UnitHasF4
                ? [ResumeCatch(b, NameStems.NonfatalResume.At(id), "RESUME out of a runtime-site nonfatal raise: AT procedure-name transfers (§2023:14.9.33.4 GR3), AT NEXT STATEMENT abandons the interrupted statement (GR2)", raises.PendingStatusStores(b))]
                : leaves ? [b.Catch(RuntimeRefs.Types.RaiseResumeSignal, null, null, b.Block())] : [];   // no RESUME can come: the statement ended, and the next one follows
            // with no catch the guarded statements stand as they are: the scope's own try carries the restore
            return catches.IsEmpty ? inner : [b.Try(b.Block(inner), catches)];
        }));
    }

    /// <summary>The inner EC dispatch of a checked statement: the fatal ambient gates enabled at it (with USE F3 dispatch on the raise) or, when none is enabled, a plain statement emission. Wrapped
    /// by <see cref="EmitGatesOrInner"/> with the nonfatal gates when needed.</summary>
    private Lowered EmitArgOrPlain(BoundEcChecked ec)
    {
        // The fatal ambient gates enabled at this statement: intrinsic calls / ref-mod render inline inside arbitrary expressions, so the guard wraps the STATEMENT and the runtime error sites
        // consult the flag(s). An ARITHMETIC statement owns its EC-SIZE family (EmitArith), so those gates skip it.
        bool arithmetic = ec.Inner is IArithmeticStatement;
        var gates = Gates
            .Where(g => g.IsFatal && ec.Info.Enabled.Any(p => p.Ec == g.Name) && !(arithmetic && g.Name.StartsWith("EC-SIZE-", StringComparison.Ordinal)))
            .ToList();
        if (gates.Count == 0)
            return statements.EmitStatement(ec.Inner);

        var b = B;
        int id = ctx.Names.Ordinal(NameSequence.Exception);
        // save / set / restore, never reset; a condition the operands throw sets nothing, so it opens no scope. Through, conservatively: the catch can resume past an inner transfer.
        return Lowered.Through(scopes.GateScope(new StatementChecking([.. gates.Where(g => !g.ThrownByOperand).Select(g => g.Gate!.Value)]), () =>
        {
            using var family = b.Family(EmitFamily.ExceptionStatements);
            var inner = statements.EmitStatement(ec.Inner).Statements;
            var raised = b.NewLocal(NameStems.ActivationFatal.At(id), RuntimeRefs.Types.CobolFatalException);
            EmitExpr Raised() => b.Load(b.LocalAt(raised));
            EmitExpr RaisedName() => b.Call(RuntimeRefs.CobolFatalException.get_EcName, Raised());
            // One gate: the raised name is the literal; two or more: the actual __af.EcName drives the status/dispatch.
            Func<EmitExpr> ecExpr = gates.Count == 1 ? () => b.Constant(Str, gates[0].Name) : RaisedName;
            // `!Dispatched`: a condition an inner statement's guard already processed passes through to the boundary (§2023:14.6.13.1.3 #7): one dispatch per raise, not one per nesting level.
            var filter = b.Logical(LogicalOp.AndAlso, b.Unary(UnaryOp.Not, b.Call(RuntimeRefs.CobolFatalException.get_Dispatched, Raised())),
                b.Chain(LogicalOp.OrElse, [.. gates.Select(g => UseTierEmitter.Equal(b, RaisedName(), b.Constant(Str, g.Name)))]));
            ImmutableArray<EmitStmt> Handler()
            {
                // §2023:14.6.13.1.1: "If checking for an exception condition is enabled and an exception status indicator is set … the last exception status is set to indicate that exception
                // condition." The guard only exists where checking is enabled, so the status is set here unconditionally. The §2023:15.32.3 RV2 / §2023:15.30.3 RV2 operands come from the ambient
                // statement context (EmitChecked entered it with exactly the WITH-LOCATION names, so an uncovered name answers r1's spaces): one channel for every raise site.
                var set = b.Do(b.Call(RuntimeRefs.ExceptionEngine.Set, RunUnitNodes.Exceptions(b), ecExpr(), b.Constant(Bool, true), b.Constant(Str, null), b.Constant(Str, null)));
                // Terminate by rethrowing the caught condition (its runtime subtype and message intact), marked dispatched so the enclosing guards let it pass. §2023:14.6.13.1.3 GR2: a condition
                // the SORT/MERGE statement raised itself is the verb's to dispose of, the statement is terminated and execution continues after it (VerbDisposes), so on that guard the fatal
                // default applies only to an unmarked condition.
                return [set, .. raises.Select(ecExpr,
                    () => b.Block(b.Do(b.Call(RuntimeRefs.CobolFatalException.set_Dispatched, Raised(), b.Constant(Bool, true))), b.Rethrow()), out _,
                    terminatesWhen: VerbDisposes(ec.Inner, ctx.Data.DialectLevel) ? () => b.Unary(UnaryOp.Not, b.Call(RuntimeRefs.CobolFatalException.get_RaisedBySortMerge, Raised())) : null)];
            }
            var handler = Handler();
            return [b.Try(b.Block(inner), [b.Catch(RuntimeRefs.Types.CobolFatalException, raised, filter, b.Block(handler))])];
        }));
    }

    /// <summary>The statement an operand-evaluation step was specified in: the landing <see cref="DispatchState.ResumeLandingNode"/> unwinds to from inside such a step. ISO §2023:14.9.33.4 GR2a.2
    /// makes that statement the applicable one for a condition a function reference or an inline invocation propagates, GR2 a) 1. for one a §2023:15.4 subscript temporary store raises, and
    /// GR2 a) 3. makes it the lowest such statement, which is why every statement that drained a step carries its own landing: the nearest one catches. RESUME AT procedure-name transfers
    /// (GR3); RESUME AT NEXT STATEMENT falls out after the statement (GR2).
    /// <para>Only a unit whose selection machinery can return a RESUME emits the landing, the same zero-scaffolding reasoning as the nonfatal-gate landing in <see cref="EmitGatesOrInner"/>:
    /// one with a Format-3 or Format-4 selector, or a presenting statement whose USE BEFORE REPORTING selector runs a declarative of a unit with a RESUME statement
    /// (<see cref="PresentsResumableDeclarative"/>). A site that evaluates an argument of a function or a method, in the statement or in a clause, emits it in every unit: a condition
    /// there ends the statement whether or not a procedure takes it (<see cref="BoundStatement.ArgumentEvaluation"/>).</para></summary>
    public Lowered EmitActivationSite(BoundActivationSite site)
    {
        // What an activation propagates is no name the statement declares, so the statement may have no guard: its own facts for such a condition are set here.
        bool goesOn = raises.UnitHasDispatchFunnel && !ecState.GoesOnStanding && GoesOnAfterNonfatal(site.Inner);
        if (!ecState.Active || site.CheckingProfile.IsEmpty || !(site.EvaluatesClauses || goesOn)) return EmitActivationLanding(site);
        return Lowered.Through(scopes.GateScope(new StatementChecking([], GoesOnAfterNonfatal: goesOn, Clauses: site.EvaluatesClauses ? site.CheckingProfile : null),
            () => EmitActivationLanding(site).Statements));
    }

    /// <summary>The statement of <see cref="EmitActivationSite"/> inside the landing of a RESUME.</summary>
    private Lowered EmitActivationLanding(BoundActivationSite site)
    {
        bool resumes = raises.UnitHasDispatchFunnel || ctx.Element.UnitHasF4 || PresentsResumableDeclarative(site.Inner);
        if (!ecState.Active || !(resumes || site.EvaluatesArguments || site.EvaluatesClauses))
            return statements.EmitStatement(site.Inner);
        var b = B;
        using var family = b.Family(EmitFamily.ExceptionStatements);
        int id = ctx.Names.Ordinal(NameSequence.Exception);
        // The condition an activation propagates is selected inside the statement whether or not the statement has a guard, so the frame of its I-O statuses opens here when no guard opened it.
        var inner = (ecState.StatusStores?.Operation is null ? WithStatusStores(site.Inner, () => statements.EmitStatement(site.Inner)) : statements.EmitStatement(site.Inner)).Statements;
        // A `goto` out of a catch clause is legal C#, so the landing uses the dispatcher-transfer idiom. Through, conservatively: a RESUME may continue after a statement that
        // otherwise transfers.
        return Lowered.Through([b.Try(b.Block(inner), [resumes
            ? ResumeCatch(b, NameStems.ActivationResume.At(id), "RESUME after a condition an operand activation propagated: the statement it was specified in (§2023:14.9.33.4 GR2 a) 2./3.; GR3)")
            : b.Catch(RuntimeRefs.Types.RaiseResumeSignal, null, null, b.Block())])]);   // no RESUME can come: a function of the statement was not activated, and the next statement follows
    }

    /// <summary>Does <paramref name="inner"/> (a GENERATE or TERMINATE) hand the report engine a USE BEFORE REPORTING selector
    /// (<see cref="DispatchState.BeforeReportingSelectors"/>) in a unit that has a RESUME statement? Then a RESUME in a declarative the
    /// selector runs ends the statement (§2002:14.8.31.3 GR2, GR3; §2002:14.8.45.3 GR9), and the engine throws it to this landing
    /// (<c>ReportGroupPresentation.RunBeforeReporting</c>).</summary>
    private bool PresentsResumableDeclarative(BoundStatement inner) =>
        ctx.Element.UnitHasResume && inner switch
        {
            BoundGenerate g => dispatch.BeforeReportingSelectors.Contains(g.Report),
            BoundTerminate t => t.Reports.Any(dispatch.BeforeReportingSelectors.Contains),
            _ => false,
        };

    /// <summary><c>catch (RaiseResumeSignal name) { landing of name.TargetPc }</c>: a RESUME a runtime raise site or an operand activation propagated, landed where the statement it was
    /// specified in stands (§2023:14.9.33.4 GR2, GR3).</summary>
    private CatchClause ResumeCatch(EmitBuilder b, string name, string why, ImmutableArray<EmitStmt> first = default)
    {
        var signal = b.NewLocal(name, RuntimeRefs.Types.RaiseResumeSignal);
        var landing = dispatch.ResumeLandingNode(b, b.Call(RuntimeRefs.RaiseResumeSignal.get_TargetPc, b.Load(b.LocalAt(signal))));
        return b.Catch(RuntimeRefs.Types.RaiseResumeSignal, signal, null, first.IsDefaultOrEmpty ? b.Block(landing) : b.Block([.. first, landing]));
    }
}
