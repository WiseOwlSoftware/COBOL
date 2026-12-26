// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Lowering.Verbs;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// ⛔ THE RAISE SITES OF THE EXCEPTION-CONDITION MACHINERY AS EMIT-TREE NODES (kb/Work PB7251; DESIGN-emit-tree.md section 9; ISO §2023:14.6.13): what a statement writes where a condition
/// is set to exist and where the checking of a statement is scoped, built from <c>RuntimeRefs</c> and the program class's own members. Each member returns its statements, which
/// the calling statement emitter places among its own; a caller that nests statements inside one of the scopes (<see cref="GateScope"/>, <see cref="CheckingBaseline"/>) hands
/// them in as the body the scope lowers, and the scope returns them as the nodes of its <c>try</c>.
/// <para>An operand is a factory, because a node stands in one place and the selection reads some of them more than once.</para>
/// </summary>
internal sealed partial class EcEmitter
{
    private static readonly PrimitiveType StrT = new(Primitive.String);
    private static readonly PrimitiveType BoolT = new(Primitive.Boolean);
    private static readonly PrimitiveType IntT = new(Primitive.Int32);
    private static readonly PrimitiveType ObjectT = new(Primitive.Object);

    private EmitBuilder B => ctx.NodeBuilder;

    /// <summary>A statement with its comment.</summary>
    private EmitStmt Note(EmitStmt statement, string text) => B.Commented(statement, text);

    /// <summary>A null string operand (a defaulted <c>string?</c> parameter the call states).</summary>
    private EmitExpr NoText() => B.Constant(StrT, null);

    /// <summary>The call of the selector the unit's raise sites run (<see cref="Selector"/>): a member of the unit's class, or an object-oriented method's own local function
    /// (<see cref="DispatchState.UseMachineryCall"/>).</summary>
    private EmitExpr DispatchCall(EmitExpr ecName, EmitExpr file) => EcDispatchNode(B, ctx.RequiredTree("EcEmitter: a raise site").Self, ecName, file);

    // ── The raise-site selection: ONE place for "select, land the RESUME, apply the fatal default" ────────────

    /// <summary>The processing of an exception condition a raise site has just set to exist: the §2023:14.9.49 / §2023:14.9.28 selection (<see cref="DispatchCall"/>), the RESUME landing,
    /// and for a FATAL condition the default §2023:14.6.13.1.3 GR5 and 7) prescribe: "If execution of the declarative completes normally the execution of the run unit is terminated
    /// abnormally", and with no handler at all "If checking for the exception condition is enabled, execution of the run unit is terminated abnormally as specified in 14.6.12". Only RESUME
    /// (NOTE 2: <c>ResumeNext</c>, or an <c>IsTransfer</c> result the landing already took) lets execution continue; a nonfatal condition continues in every case (§2023:14.6.13.1.4 3)/4)).
    /// <para>⛔ THIS IS THE ONE PLACE THE FATAL DEFAULT IS DECIDED. A raise site does not spell dispatch plus landing itself, so none is separately responsible for the termination after
    /// it: were one to forget (the SET … ADDRESS OF PROGRAM / FUNCTION sites for the fatal EC-PROGRAM-NOT-FOUND, EC-FUNCTION-NOT-FOUND), a failed SET with checking
    /// on and no declarative would CONTINUE the run unit while the CALL arm of the same condition terminated it.</para>
    /// <para><paramref name="ecName"/> builds the raised level-3 exception-name wherever the selection reads it; <paramref name="terminate"/> builds the statement that terminates the run unit
    /// (normally <see cref="FatalTermination"/>), or is null for a NONFATAL condition (prefer <see cref="RaiseCondition"/>, which takes the fatality from Table 13);
    /// <paramref name="fatal"/> builds the test that the condition is fatal, for a site whose name, and so its fatality, is chosen at run time (the GOBACK … RAISING pickup's propagated flag);
    /// <paramref name="terminatesWhen"/> builds the test of a rule that keeps a fatal condition from the default (<see cref="VerbDisposes"/>);
    /// <paramref name="file"/> builds the key of the file connector the condition is associated with, for a site whose condition may be an EC-I-O one (the same pickup's), so a format 3
    /// USE statement or a WHEN phrase that names the file qualifies (§2023:14.9.49.4 GR3c and d); no other site's condition has a file.</para></summary>
    /// <returns>The selection's statements; <paramref name="result"/> is the local holding its <c>DispatchResult</c>, for a site whose NOT phrase must ask whether a handler ran
    /// (<c>DispatchResult.RanAHandler</c>; §2023:14.6.13.1.4 GR3).</returns>
    public ImmutableArray<EmitStmt> Select(Func<EmitExpr> ecName, Func<EmitStmt>? terminate, out Local result, Func<EmitExpr>? fatal = null,
        Func<EmitExpr>? file = null, Func<EmitExpr>? terminatesWhen = null)
    {
        var b = B;
        using var family = b.Family(EmitFamily.ExceptionMachinery);
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        var r = b.NewLocal(ctx.Names.Next(NameStems.RaiseResult), IntT);
        result = r;
        body.AddRange(PendingStatusStores(b));
        var selected = DispatchCall(ecName(), file?.Invoke() ?? b.Constant(StrT, ""));
        // A nonfatal condition that was processed: the one rule of where control goes on, and the count the NOT phrase reads (§2023:14.9.49.4 GR13 a); §2023:14.6.13.1.4 3)). With no
        // procedure in the unit it still ends a statement with a rule of its own for a condition of an operand (EcStatementInfo.Identification).
        if ((UnitHasDispatchFunnel || EndsIdentification) && (terminate is null || fatal is not null))
            selected = dispatch.InArgumentEvaluation
                ? b.Call(RuntimeRefs.ExceptionState.ArgumentOutcomeOf, null, selected, fatal?.Invoke() ?? b.Constant(BoolT, false))
                : b.Call(RuntimeRefs.ExceptionState.NonfatalOutcomeOf, null, selected, fatal?.Invoke() ?? b.Constant(BoolT, false));
        body.Add(b.LocalDecl(r, selected));
        // The ONE landing: it unwinds by itself inside an operand-evaluation step.
        body.Add(dispatch.ResumeLandingNode(b, b.Load(b.LocalAt(r))));
        if (terminate is null)
            return body.ToImmutable();   // nonfatal: the site is the end of its statement, so a completed procedure, RESUME NEXT and no handler all go on here (§2023:14.6.13.1.4 3)/4))
        EmitExpr Result() => b.Load(b.LocalAt(r));
        EmitExpr When(EmitExpr test) => (fatal ?? terminatesWhen) is { } when ? b.Logical(LogicalOp.AndAlso, test, when()) : test;
        // §2023:14.6.13.1.3 GR6 sits between 5) (a declarative ran: Normal terminates below) and 7): with NO handler (NoHandler) and the element under >>PROPAGATE ON, the condition
        // propagates as if GOBACK RAISING LAST EXCEPTION.
        if (PropagationReturn(ecName) is { } propagate)
            body.Add(Note(b.If(When(b.Binary(BinaryOp.Equal, Result(), b.Constant(IntT, DispatchResult.NoHandler))), b.Block(propagate)),
                "no handler: automatic propagation (§2023:14.6.13.1.3 GR6; §2023:7.3.21.4 GR2)"));
        body.Add(Note(b.If(When(b.Binary(BinaryOp.NotEqual, Result(), b.Constant(IntT, DispatchResult.ResumeNext))), b.Block(terminate())),
            "fatal, not resumed → abnormal run-unit termination (§2023:14.6.13.1.3 GR5/7))"));
        return body.ToImmutable();
    }

    /// <summary>True while a step is evaluated whose condition, once processed, ends the statement: an operand of a statement that a condition of its identification ends
    /// (<see cref="IdentificationRule"/>, <c>ExceptionState.IdentificationEndsStatement</c>), or an argument of a function or a method, which is not activated
    /// (<see cref="BoundStatement.ArgumentEvaluation"/>).</summary>
    public bool EndsIdentification => dispatch.InOperandEvaluation && (dispatch.InArgumentEvaluation || ecState.Info is { IdentificationEndsStatement: true });

    /// <summary>The outcome of an exception object's selection where <see cref="EndsIdentification"/> holds: an object a declarative took is a processed condition of the operand's
    /// evaluation, as a named one is (<see cref="Select"/>). Elsewhere the selection stands.</summary>
    public EmitExpr ObjectOutcome(EmitExpr selected) =>
        !EndsIdentification ? selected
        : dispatch.InArgumentEvaluation ? B.Call(RuntimeRefs.ExceptionState.ArgumentObjectOutcomeOf, null, selected)
        : B.Call(RuntimeRefs.ExceptionState.ObjectOutcomeOf, null, selected);

    /// <summary>The statements that stand after the activation of an element: a condition from here on is no condition of the element's arguments. For a CALL or an INVOKE it is none of
    /// the statement's operands either, so it does not end the statement (<see cref="IdentificationRule.NothingActivated"/>); for a function or a method in an operand the evaluation of
    /// its arguments closes (<see cref="OperandStep"/>).</summary>
    public ImmutableArray<EmitStmt> ElementReturned()
    {
        if (dispatch.ArgumentsBegun is { } outer)
        {
            dispatch.ArgumentsBegun = null;
            return [new ArgumentConditions(ctx, ecState).End(outer)];
        }
        return ecState.Active && !dispatch.InOperandEvaluation && ecState.Info is { Identification: IdentificationRule.NothingActivated }
            ? [B.Do(B.Call(RuntimeRefs.ExceptionState.IdentificationEndsStatement.Setter!, null, B.Constant(BoolT, false)))]
            : [];
    }

    /// <summary>⛔ ONE OPERAND-EVALUATION STEP, lowered by <paramref name="lower"/>, with what the run time needs to know of the arguments it evaluates (<see cref="ArgumentConditions"/>):
    /// the step is itself part of an argument (<see cref="BoundStatement.ArgumentEvaluation"/>), or it activates a function or a method and evaluates that element's arguments first,
    /// until <see cref="ElementReturned"/>.</summary>
    public Lowered OperandStep(BoundStatement step, Func<Lowered> lower)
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
    public ImmutableArray<EmitStmt> OperandEvaluation(Func<ImmutableArray<EmitStmt>> build)
    {
        bool saved = dispatch.EnterOperandEvaluation();
        try { return build(); }
        finally { dispatch.ExitOperandEvaluation(saved); }
    }

    /// <summary>⛔ THE ONE RENDERING OF AUTOMATIC PROPAGATION of an unhandled fatal condition (ISO §2023:14.6.13.1.3 GR6; the §2023:7.3.21.4 GR2 effect of <c>&gt;&gt;PROPAGATE ON</c>): stage the
    /// condition as the LAST exception for the activator (<c>ExceptionState.StageAutomaticPropagation</c>, which excludes EC-FLOW-GLOBAL-EXIT and EC-FLOW-GLOBAL-GOBACK) and return as a GOBACK
    /// does: <c>ProgramReturn</c> from a called program or function, <c>MethodReturn</c> from a method. Null when the element is not under PROPAGATE ON (GR4's default). Its callers are the
    /// fatal defaults: <see cref="Select"/> and the generated <c>__IoCheckEc</c> (the EC-I-O arm, which §2023:14.6.13.1.3 3) sends on to the same rules).</summary>
    private EmitStmt? PropagationReturn(Func<EmitExpr> ecName)
    {
        if (ctx.Element.Propagation is not { } propagation) return null;
        var b = B;
        EmitExpr staged = b.Call(RuntimeRefs.ExceptionState.StageAutomaticPropagation, null, ecName());
        return propagation.InMethod
            ? b.If(staged, b.Block(b.Throw(b.New(RuntimeRefs.MethodReturn.New))))
            : b.If(b.Logical(LogicalOp.AndAlso, AsCalled(b), staged), b.Block(b.Throw(b.New(RuntimeRefs.ProgramReturn.New))));
    }

    /// <summary>The program class's <c>__asCalled</c> flag: true during a CALL activation.</summary>
    private EmitExpr AsCalled(EmitBuilder b) =>
        ctx.Tree?.Self is { } self
            ? b.Load(b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, DispatchState.AsCalledField, BoolT, false)))
            : throw new InvalidOperationException("internal: a program's automatic propagation stands in a program class");

    /// <summary>§2023:14.6.13.1.5's EXIT/GOBACK item 3: the ACTIVATOR's automatic propagation of an exception OBJECT that no declarative took: "if a PROPAGATE ON directive is in effect for
    /// the activating runtime element, the exception is propagated as if a GOBACK statement with the RAISING LAST EXCEPTION phrase were specified in this activating runtime element", or
    /// with EXCEPTION EC-OO-EXCEPTION when the object is of no class or interface this element's PROCEDURE DIVISION header RAISING phrase specifies. Null when the element is not under
    /// PROPAGATE ON; then item 4 (the caller's EC-OO-EXCEPTION conversion) applies.</summary>
    public EmitStmt? ObjectPropagation(Func<EmitExpr> obj)
    {
        if (ctx.Element.Propagation is not { } p) return null;
        var b = B;
        // "as if a GOBACK statement with the RAISING LAST EXCEPTION phrase" — whose object status stages the object when it is applicable and "EXCEPTION EC-OO-EXCEPTION, instead of LAST
        // EXCEPTION" when no applicable class or interface is specified in the header (the one SetPropagatingLast, item 1's test too).
        EmitStmt stage = b.Do(b.Call(RuntimeRefs.ExceptionState.SetPropagatingLast, null, ObjectApplicable(obj()), b.Constant(new ArrayType(StrT), null), NoText(), NoText()));
        return p.InMethod
            ? b.Block(stage, b.Throw(b.New(RuntimeRefs.MethodReturn.New)))
            : b.If(AsCalled(b), b.Block(stage, b.Throw(b.New(RuntimeRefs.ProgramReturn.New))));
    }

    /// <summary>⛔ §2023:14.6.13.1.5 EXIT/GOBACK item 1's test, built ONCE for items 1 and 3: is <paramref name="obj"/> "a) an object whose class is specified or whose class is a subclass of a
    /// class specified in the RAISING phrase of the procedure division header … or b) an object that implements an interface specified in" it. <c>false</c> when the element's header names
    /// no class or interface (<see cref="ElementEmissionScope.PdRaisingObjectCsTypes"/>), because then no object is applicable.</summary>
    public EmitExpr ObjectApplicable(EmitExpr obj)
    {
        var b = B;
        if (ctx.Element.PdRaisingObjectCsTypes.Count == 0) return b.Constant(BoolT, false);
        EmitPattern pattern = ctx.Element.PdRaisingObjectCsTypes.Select(name => (EmitPattern)b.TypePattern(CarrierTypes.OfClass(new ClassRef(name)))).Aggregate(b.OrPattern);
        return b.IsPattern(obj, pattern);
    }

    /// <summary>The standard terminate statement of <see cref="Select"/>: a <c>CobolFatalException</c> pre-marked <c>Dispatched</c> (one dispatch per raise, so an enclosing statement's guard
    /// lets it pass to the §2023:14.6.12 run-unit boundary instead of selecting a second time).</summary>
    public EmitStmt FatalTermination(Func<EmitExpr> ecName, Func<EmitExpr> reason)
    {
        var b = B;
        return b.Throw(b.ObjectInit(b.New(RuntimeRefs.CobolFatalException.New, ecName(), reason()), b.PropertyInit(RuntimeRefs.CobolFatalException.Dispatched, b.Constant(BoolT, true))));
    }

    /// <summary>Set the compile-time-named level-3 condition <paramref name="ecName"/> to exist (§2023:14.6.13.1.1), with its fatality taken from Table 13 (<see cref="ExceptionCatalog"/>), never
    /// from the caller. The status half of <see cref="RaiseCondition"/>, alone for a site whose own conditional phrase takes the condition (§2023:14.6.13.1.3 GR1 / §2023:14.6.13.1.4 GR1).</summary>
    public ImmutableArray<EmitStmt> EmitConditionSet(string ecName, string why)
    {
        var info = CataloguedLevel3(ecName);
        var b = B;
        using var family = b.Family(EmitFamily.ExceptionMachinery);
        return [Note(b.Do(b.Call(RuntimeRefs.ExceptionState.Set, null, b.Constant(StrT, info.Name), b.Constant(BoolT, info.IsFatal), NoText(), NoText())), why)];
    }

    /// <summary>Raise a compile-time-named level-3 condition at an emitted raise site whose checking is enabled: <see cref="EmitConditionSet"/> then <see cref="SelectCondition"/>, the fatal
    /// default applied exactly when Table 13 says the condition is fatal. The form every constant-name raise site uses, so "is this condition fatal?" is answered by the catalog rather than
    /// remembered per emitter. <paramref name="detail"/> builds what the condition was about, evaluated only on the fatal path and put in front of the standard termination reason (the SET … TO ENTRY
    /// and ADDRESS OF FUNCTION miss tells the user which name was not located and why, as the CALL arm's message does).</summary>
    public ImmutableArray<EmitStmt> RaiseCondition(string ecName, string why, Func<EmitExpr>? detail = null)
    {
        var set = EmitConditionSet(ecName, why);
        return [.. set, .. SelectCondition(ecName, out _, detail)];
    }

    /// <summary>The selection half of <see cref="RaiseCondition"/>: <see cref="Select"/> for the compile-time-named level-3 condition <paramref name="ecName"/> the site has set to exist, the fatal
    /// default applied exactly when Table 13 says the condition is fatal. Alone for a site that sets several conditions in one execution and selects only the first (§2023:14.9.49.4 GR11, VALIDATE's stage five).</summary>
    /// <returns>The selection's statements; <paramref name="result"/> is the local holding its <c>DispatchResult</c>.</returns>
    public ImmutableArray<EmitStmt> SelectCondition(string ecName, out Local result, Func<EmitExpr>? detail = null)
    {
        var info = CataloguedLevel3(ecName);
        var b = B;
        string standard = $"{info.Name} was set to exist and not resumed (ISO §2023:14.6.13.1.3 GR5/GR7)";
        return Select(() => b.Constant(StrT, info.Name), info.IsFatal
            ? () => FatalTermination(() => b.Constant(StrT, info.Name),
                () => detail is null ? b.Constant(StrT, standard) : b.Concat(detail(), b.Constant(StrT, " — " + standard)))
            : null, out result);
    }

    private static EcInfo CataloguedLevel3(string ecName) =>
        ExceptionCatalog.TryGet(ecName, out var info) && info.Level == 3
            ? info
            : throw new InvalidOperationException(
                $"'{ecName}' is not a catalogued level-3 exception-name (§2023:14.6.13.1.6 Table 13) — an emitter bug");

    /// <summary>The statement an OPERAND-EVALUATION step was specified in: the landing <see cref="DispatchState.ResumeLandingNode"/> unwinds to from inside such a step. ISO §2023:14.9.33.4 GR2a.2
    /// makes that statement the applicable one for a condition a function reference or an inline invocation propagates, GR2 a) 1. for one a §2023:15.4 subscript temporary store raises, and
    /// GR2 a) 3. makes it the LOWEST such statement, which is why every statement that drained a step carries its own landing: the nearest one catches. RESUME AT procedure-name transfers
    /// (GR3); RESUME AT NEXT STATEMENT falls out after the statement (GR2).
    /// <para>Only a unit whose selection machinery can return a RESUME emits the landing, the same zero-scaffolding reasoning as the nonfatal-gate landing in <see cref="EmitGatesOrInner"/>:
    /// one with a Format-3 or Format-4 selector, or a presenting statement whose USE BEFORE REPORTING selector runs a declarative of a unit with a RESUME statement
    /// (<see cref="PresentsResumableDeclarative"/>). A site that evaluates an argument of a function or a method, in the statement or in a clause, emits it in every unit: a condition
    /// there ends the statement whether or not a procedure takes it (<see cref="BoundStatement.ArgumentEvaluation"/>).</para></summary>
    public Lowered EmitActivationSite(BoundActivationSite site)
    {
        // What an activation propagates is no name the statement declares, so the statement may have no guard: its own facts for such a condition are set here.
        bool goesOn = UnitHasDispatchFunnel && !ecState.GoesOnStanding && GoesOnAfterNonfatal(site.Inner);
        if (!ecState.Active || site.CheckingProfile.IsEmpty || !(site.EvaluatesClauses || goesOn)) return EmitActivationLanding(site);
        return Lowered.Through(GateScope(new StatementChecking([], GoesOnAfterNonfatal: goesOn, Clauses: site.EvaluatesClauses ? site.CheckingProfile : null),
            () => EmitActivationLanding(site).Statements));
    }

    /// <summary>The statement of <see cref="EmitActivationSite"/> inside the landing of a RESUME.</summary>
    private Lowered EmitActivationLanding(BoundActivationSite site)
    {
        bool resumes = UnitHasDispatchFunnel || ctx.Element.UnitHasF4 || PresentsResumableDeclarative(site.Inner);
        if (!ecState.Active || !(resumes || site.EvaluatesArguments || site.EvaluatesClauses))
            return statements.EmitStatement(site.Inner);
        var b = B;
        using var family = b.Family(EmitFamily.ExceptionStatements);
        int id = ctx.Names.Ordinal(NameSequence.Exception);
        // The condition an activation propagates is selected inside the statement whether or not the statement has a guard, so the frame of its I-O statuses opens here when no guard opened it.
        var inner = (ecState.StatusStores?.Operation is null ? WithStatusStores(site.Inner, () => statements.EmitStatement(site.Inner)) : statements.EmitStatement(site.Inner)).Statements;
        // A `goto` out of a catch CLAUSE is legal C#, so the landing uses the dispatcher-transfer idiom. Through, conservatively: a RESUME may continue after a statement that
        // otherwise transfers.
        return Lowered.Through([b.Try(b.Block(inner), [resumes
            ? ResumeCatch(b, NameStems.ActivationResume.At(id), "RESUME after a condition an operand activation propagated: the statement it was specified in (§2023:14.9.33.4 GR2 a) 2./3.; GR3)")
            : b.Catch(RuntimeRefs.Types.RaiseResumeSignal, null, null, b.Block())])]);   // no RESUME can come: a function of the statement was not activated, and the next statement follows
    }

    /// <summary>Does <paramref name="inner"/> — a GENERATE or TERMINATE — hand the report engine a USE BEFORE REPORTING selector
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

    /// <summary>⛔ THE I-O STATUS IS SET AND STORED BEFORE THE EXCEPTION PROCESSING OF A CONDITION THAT LEAVES AN INPUT-OUTPUT STATEMENT (ISO §2023:9.1.13.1: the status
    /// is set "prior to the execution of any applicable exception processing statements"; §2002:9.1.12 and §2014:9.1.12: prior to "any applicable USE
    /// EXCEPTION procedure"). The connector sets the status as a condition of the program text it evaluates passes it, and <c>CobolFile.EndAtCondition</c> sets the
    /// one of a statement that ended before the connector was called; the statement's own store stands after the point the condition left, so the raise-site
    /// selection makes the store: in the statement's guard, and where a function or method activated for one of its operands propagates a condition. For a SORT, MERGE, COMMIT or ROLLBACK only a file whose status the statement set has one to store. A FILE STATUS item that
    /// cannot take the store (a BASED one with no address) sets a condition of its own: the one being processed was set first and stands
    /// (§2023:14.6.13.1.1).</summary>
    private ImmutableArray<EmitStmt> PendingStatusStores(EmitBuilder b)
    {
        if (ecState.StatusStores is not { } stores) return [];
        stores.Read = true;
        using var family = b.Family(EmitFamily.ExceptionMachinery);
        var pending = ImmutableArray.CreateBuilder<EmitStmt>();
        foreach (var file in stores.Entries)
        {
            bool operation = ReferenceEquals(file, stores.Operation);
            var key = FileOperands.Key(ctx, b, file.File);
            var before = b.Load(b.LocalAt(file.Before));
            var ended = operation
                ? (EmitExpr)b.Call(RuntimeRefs.CobolFile.EndAtCondition, null, key, before, b.Constant(BoolT, stores.Positions))
                : b.Binary(BinaryOp.NotEqual, b.Call(RuntimeRefs.CobolFile.StatusUpdates, null, key), before);
            EmitStmt? statement = file.Store is { } store
                ? b.If(ended, b.Block(b.Try(b.Block(store()), [b.Catch(RuntimeRefs.Types.CobolFatalException, null, null, b.Block())])))
                : operation ? b.Do(ended) : null;
            if (statement is not null) pending.Add(Note(statement, $"the I-O status of '{file.File.CobolName}' before the exception processing (§2023:9.1.13.1)"));
        }
        return pending.ToImmutable();
    }

    /// <summary>RAISE identifier-1 (ISO §2023:14.9.29.4 GR2; §2023:14.6.13.1.5): set EXCEPTION-OBJECT, run the F4 declarative if one matches (GR14; GR3: F4 REPLACES the F1/F3 tiers for object
    /// raises), and in EVERY no-match/complete case continue with the next statement: a RAISE of an object is NEVER fatal by itself.</summary>
    public Lowered EmitRaiseObject(BoundRaiseObject ro)
    {
        var b = B;
        using var family = b.Family(EmitFamily.ExceptionStatements);
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        int id = ctx.Names.Ordinal(NameSequence.Exception);
        body.Add(Note(b.Do(b.Call(RuntimeRefs.ExceptionState.SetObject, null, b.Convert(ctx.Tree!.Places.Read(ro.Source), RuntimeRefs.Types.CobolObject, ConversionKind.Reference))),
            "§2023:14.6.13.1.5 (1)/(2) — EXCEPTION-OBJECT + the status sentinel"));
        var r = b.NewLocal(NameStems.RaiseResult.At(id), IntT);
        body.Add(b.LocalDecl(r, ObjectDispatch(b.Call(RuntimeRefs.ExceptionState.get_ExceptionObject, null))));
        body.Add(dispatch.ResumeLandingNode(b, b.Load(b.LocalAt(r))));
        // Normal/ResumeNext/NoHandler: declarative completed / RESUME NEXT / no match: continue after RAISE (§2023:14.9.29.4 GR2); the continue-after-RAISE path IS the normal exit
        // (GR2: never fatal by itself).
        return Lowered.Through(body.ToImmutable());
    }

    /// <summary>The exception-OBJECT selector call of a raise (<c>__EcObjDispatch</c>, §2023:14.9.49.4 GR14), or the no-declarative constant when this unit has no Format-4 declaratives.</summary>
    public EmitExpr ObjectDispatch(EmitExpr obj) =>
        !ctx.Element.UnitHasF4 ? B.Constant(IntT, DispatchResult.NoHandler)
        : dispatch.UseMachineryCall(B, ctx.RequiredTree("EcEmitter: a raise site").Self, "__EcObjDispatch", [ObjectT], IntT, B.Convert(obj, ObjectT, ConversionKind.Reference, isImplicit: false));

    // ── The BoundEcChecked wrapper (the statement EC context + the EC-ARGUMENT-FUNCTION ambient gate) ────────

    /// <summary>The checking of one statement (§2023:7.3.25.4 GR6): when any condition enabled at it carries WITH LOCATION, the (Table-12 statement name, §2023:15.30.3 RV2 location) pair enters the
    /// runtime's ambient slot together with the names it covers (§2023:15.32.3 RV1 is PER-CONDITION, kb/Work R06, so a raise of an uncovered name still answers spaces), and every raise site then
    /// reaches the pair through the 2-argument <c>ExceptionState.Set</c>. Save/restore, not set/clear, so a CALL inside the statement restores this statement's context when the callee returns.
    /// FILE-SCOPED entries are EXCLUDED: WITH LOCATION on <c>EC-I-O-… FILE F1</c> is per-(name, FILE), which a name set cannot express; the I-O path keeps its per-file <c>__locMask</c> channel
    /// through <c>__IoCheckEc</c> (R06), and its SetIo passes the pair POSITIONALLY, which always wins over the ambient fallback.</summary>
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
            var entered = b.NewLocal(NameStems.EnteredStatement.At(id), RuntimeRefs.ExceptionState.EnterStatement.ReturnType);
            var enter = b.LocalDecl(entered, b.Call(RuntimeRefs.ExceptionState.EnterStatement, null, b.Constant(StrT, ec.Info.StatementName), b.Constant(StrT, ec.Info.Location),
                b.ArrayInit(StrT, [.. locNames.Select(name => (EmitExpr)b.Constant(StrT, name))])));
            // The context is part of the run-time checking state (CheckingFlags.Statement), so while it stands the checking state is not the baseline: other source text reached from inside
            // this statement (a PERFORMed range, a nested statement list) opens one, whether or not a gate flag is set.
            bool standing = ecState.FlagsStanding;
            ecState.FlagsStanding = true;
            var inner = EmitGatesOrInner(ec);
            ecState.FlagsStanding = standing;
            lowered = inner with
            {
                Statements = [enter, b.Try(b.Block(inner.Statements), [], b.Block(b.Do(b.Call(RuntimeRefs.ExceptionState.ExitStatement, null, b.Load(b.LocalAt(entered))))))],
            };
        }
        else
            lowered = EmitGatesOrInner(ec);
        ecState.Info = prev;
        return lowered;
    }

    /// <summary>The nonfatal ambient gates enabled at this statement ride a save/set/restore scope around whichever inner dispatch (the fatal-gated or the plain) the statement needs, plus the
    /// RESUME landing for the selection those gates' raise sites now run.
    /// <para>A nonfatal condition raised INSIDE the runtime selects its declarative there (§2023:14.6.13.1.4 #3, through <c>INonfatalSelector.NonfatalDispatch</c>), because the raise has no
    /// statement-level node an emitter could hang a dispatch on. A declarative that completes normally returns to the raise point and the statement finishes; a RESUME does not: §2023:14.9.33.4
    /// GR2/GR3 transfer control OUT of the interrupted statement, and the runtime expresses that as a <c>RaiseResumeSignal</c> it cannot itself land. This catch is that landing, and it is
    /// emitted with the gates because those gates are exactly the statements whose runtime raise sites are armed (kb/Work PB367b).</para></summary>
    private Lowered EmitGatesOrInner(BoundEcChecked ec) => WithStatusStores(ec.Inner, () => EmitGatesWithin(ec));

    /// <summary>⛔ §2023:14.6.13.1.4 3)'s last sentence, the test <see cref="ConditionalPhrase"/> puts before every NOT phrase: no nonfatal condition of this activation's statement was
    /// handled since the statement began, so <c>ExceptionState.HandledNonfatals</c> has the value the statement's frame read first (<see cref="StatusStores.HandledBefore"/>). Null where
    /// nothing can be handled: outside such a frame, or in a unit with no procedure to select.</summary>
    public EmitExpr? NothingHandled()
    {
        if (ecState.StatusStores is not { } frame || !UnitHasDispatchFunnel) return null;
        var b = B;
        var before = frame.HandledBefore ??= b.NewLocal(ctx.Names.Next(NameStems.HandledBefore), IntT);
        return b.Binary(BinaryOp.Equal, b.Call(RuntimeRefs.ExceptionState.get_HandledNonfatals, null), b.Load(b.LocalAt(before)));
    }

    /// <summary>The statement <paramref name="body"/> emits, inside its frame of I-O statuses (<see cref="EcState.StatusStores"/>), with the counts the selections in it compare with
    /// (<see cref="PendingStatusStores"/>) read before it begins. The operation of a WRITE or REWRITE with a FROM phrase begins after the phrase's MOVE, where
    /// <c>SequentialIoEmitter.FromMove</c> reads the count; until then it is negative. A statement no selection of which asks reads none.</summary>
    private Lowered WithStatusStores(BoundStatement statement, Func<Lowered> body)
    {
        var enclosing = ecState.StatusStores;
        var stores = ecState.StatusStores = new StatusStores();
        var b = B;
        if (StatementRaiseDeclarations.IoOperation(statement) is var (io, file))
            stores.SetOperation(stores.Add(file, () => SequentialIoEmitter.StatusBefore(ctx, b), () => RecordAreaStore.FileStatusFactory(ctx.RequiredTree("an input-output statement"), places, file)),
                positions: io is BoundRead or BoundKeyedRead or BoundKeyedStart);
        var lowered = body();
        ecState.StatusStores = enclosing;
        using var family = b.Family(EmitFamily.ExceptionMachinery);
        if (stores.HandledBefore is { } handled)
            lowered = lowered with { Statements = [Note(b.LocalDecl(handled, b.Call(RuntimeRefs.ExceptionState.get_HandledNonfatals, null)), "for the NOT phrase (§2023:14.6.13.1.4 3))"), .. lowered.Statements] };
        if (!stores.Read && !(stores.Operation is { BeginsAfterMove: true })) return lowered;
        return lowered with
        {
            Statements = [.. stores.Entries.Select(e => b.LocalDecl(e.Before,
                e.BeginsAfterMove ? b.Constant(IntT, -1) : b.Call(RuntimeRefs.CobolFile.StatusUpdates, null, FileOperands.Key(ctx, b, e.File)))), .. lowered.Statements],
        };
    }

    /// <summary>Is the statement one whose own rule goes on inside it after a nonfatal condition (<c>ExceptionState.NonfatalGoesOnChecking</c>): GENERATE and TERMINATE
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
        bool raises = conditions.Length > 0 || ends;
        bool goesOn = UnitHasDispatchFunnel && GoesOnAfterNonfatal(ec.Info);
        var checking = new StatementChecking(conditions, EndsAtIdentification: ends, GoesOnAfterNonfatal: goesOn);
        if (checking.IsEmpty) return EmitArgOrPlain(ec);
        var b = B;
        int id = ctx.Names.Ordinal(NameSequence.Exception);
        // save / set / RESTORE — never reset. Through, conservatively: the inner dispatch may itself resume past a transfer.
        return Lowered.Through(GateScope(checking, () =>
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
            // would be dead text in every such program (the zero-scaffolding invariant applies to what CAN happen). A `goto` out of a catch CLAUSE is legal C# (only a finally BLOCK may not
            // be left that way), so the resume landing uses the same dispatcher-transfer idiom as every other raise site. The declarative of an exception object is a format 4 one.
            ImmutableArray<CatchClause> catches = raises && UnitHasDispatchFunnel || ends && ctx.Element.UnitHasF4
                ? [ResumeCatch(b, NameStems.NonfatalResume.At(id), "RESUME out of a runtime-site nonfatal raise: AT procedure-name transfers (§2023:14.9.33.4 GR3), AT NEXT STATEMENT abandons the interrupted statement (GR2)", PendingStatusStores(b))]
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
        // save / set / RESTORE — never reset; a condition the operands throw sets nothing, so it opens no scope. Through, conservatively: the catch can resume past an inner transfer.
        return Lowered.Through(GateScope(new StatementChecking([.. gates.Where(g => !g.ThrownByOperand).Select(g => g.Gate!.Value)]), () =>
        {
            using var family = b.Family(EmitFamily.ExceptionStatements);
            var inner = statements.EmitStatement(ec.Inner).Statements;
            var raised = b.NewLocal(NameStems.ActivationFatal.At(id), RuntimeRefs.Types.CobolFatalException);
            EmitExpr Raised() => b.Load(b.LocalAt(raised));
            EmitExpr RaisedName() => b.Call(RuntimeRefs.CobolFatalException.get_EcName, Raised());
            // One gate: the raised name is the literal; two or more: the actual __af.EcName drives the status/dispatch.
            Func<EmitExpr> ecExpr = gates.Count == 1 ? () => b.Constant(StrT, gates[0].Name) : RaisedName;
            // `!Dispatched`: a condition an INNER statement's guard already processed passes through to the boundary (§2023:14.6.13.1.3 #7): one dispatch per raise, not one per nesting level.
            var filter = b.Logical(LogicalOp.AndAlso, b.Unary(UnaryOp.Not, b.Call(RuntimeRefs.CobolFatalException.get_Dispatched, Raised())),
                b.Chain(LogicalOp.OrElse, [.. gates.Select(g => UseTierEmitter.Equal(b, RaisedName(), b.Constant(StrT, g.Name)))]));
            ImmutableArray<EmitStmt> Handler()
            {
                // §2023:14.6.13.1.1: "If checking for an exception condition is enabled and an exception status indicator is set … the last exception status is set to indicate that exception
                // condition." The guard only exists where checking IS enabled, so the status is set here unconditionally. The §2023:15.32.3 RV2 / §2023:15.30.3 RV2 operands come from the AMBIENT
                // statement context (EmitChecked entered it with exactly the WITH-LOCATION names, so an uncovered name answers r1's spaces): one channel for every raise site.
                var set = b.Do(b.Call(RuntimeRefs.ExceptionState.Set, null, ecExpr(), b.Constant(BoolT, true), NoText(), NoText()));
                // Terminate by RETHROWING the caught condition (its runtime subtype and message intact), marked dispatched so the enclosing guards let it pass. §2023:14.6.13.1.3 GR2: a condition
                // the SORT/MERGE statement raised itself is the verb's to dispose of — the statement is terminated and execution continues after it (VerbDisposes), so on that guard the fatal
                // default applies only to an unmarked condition.
                return [set, .. Select(ecExpr,
                    () => b.Block(b.Do(b.Call(RuntimeRefs.CobolFatalException.set_Dispatched, Raised(), b.Constant(BoolT, true))), b.Rethrow()), out _,
                    terminatesWhen: VerbDisposes(ec.Inner, ctx.Data.DialectLevel) ? () => b.Unary(UnaryOp.Not, b.Call(RuntimeRefs.CobolFatalException.get_RaisedBySortMerge, Raised())) : null)];
            }
            var handler = Handler();
            return [b.Try(b.Block(inner), [b.Catch(RuntimeRefs.Types.CobolFatalException, raised, filter, b.Block(handler))])];
        }));
    }

    // ── RAISE (§2023:14.9.29) and RESUME (§2023:14.9.33) ──────────────────────────────────────────────────────

    /// <summary>RAISE exception-name (ISO §2023:14.9.29.4 GR1): the condition set to exist and EXCEPTION-OBJECT nulled, as one event, then the selection (a nonfatal condition continues after the
    /// RAISE whether handled or not, §2023:14.6.13.1.4 #3/#4). A condition whose checking is not enabled is not raised (§2023:14.6.13.1.1, kb/Work PB867): nonfatal, the statement continues
    /// as if the exception did not occur (§2023:14.6.13.1.4); FATAL, the §2023:14.6.13.1.3 GR8 implementor choice is this implementation's loud termination (the §1.4 doctrine), the
    /// runtime's one unchecked abort, which names no condition an enclosing or activating statement guard could select.</summary>
    public Lowered EmitRaise(BoundRaise r)
    {
        var b = B;
        using var family = b.Family(EmitFamily.ExceptionStatements);
        if (!r.Enabled)
        {
            if (!r.Fatal) return Lowered.Through([]);
            return Lowered.Transfer([Note(b.Throw(b.Call(RuntimeRefs.ExceptionState.RaiseNotEnabled, null, b.Constant(StrT, r.EcName))), "checking not enabled: no condition is raised (ISO §2023:14.6.13.1.1)")]);
        }
        var set = Note(b.Do(b.Call(RuntimeRefs.ExceptionState.Set, null, b.Constant(StrT, r.EcName), b.Constant(BoolT, r.Fatal),
            b.Constant(StrT, r.WithLocation ? "RAISE" : null), b.Constant(StrT, r.WithLocation ? r.Location : null))), "§2023:14.9.29.4 GR1 — raise + EXCEPTION-OBJECT null");
        // Nonfatal: handled-or-not, execution continues after the RAISE (§2023:14.6.13.1.4 #3/#4).
        var selection = Select(() => b.Constant(StrT, r.EcName), r.Fatal
            ? () => FatalTermination(() => b.Constant(StrT, r.EcName), () => b.Constant(StrT, "raised by RAISE and not resumed (ISO §2023:14.6.13.1.3 GR5/GR7)"))
            : null, out _);
        return Lowered.Through([set, .. selection]);
    }

    /// <summary>RESUME (ISO §2023:14.9.33.4). True when the statement UNCONDITIONALLY unwinds (the caller then treats it as a transfer out of the paragraph case), false when GR1 can make it a CONTINUE.
    /// <para>⛔ GR1 IS A RUN-TIME QUESTION, ASKED HERE AND ANSWERED BY THE SAME ARRAY GOBACK USES: "If the RESUME statement is executed within the scope of execution of a global declarative, it is
    /// the equivalent of the execution of a CONTINUE statement." A declarative may PERFORM a LOCAL declarative or any other procedure (§2023:14.9.49.3 SR4), so a RESUME that SR2 let through statically can still be executed while a
    /// GLOBAL declarative is active, and it must then fall through. The "scope of execution of a global declarative" is exactly §2023:14.9.18.4 GR6's
    /// "within the range of a declarative procedure whose USE statement contains the GLOBAL phrase", so the ONE test is <see cref="TerminationNodes.InGlobalDeclarativeRange"/> (the
    /// <c>__useActive[global ids]</c> of the program instance, or of the method's activation); a unit declaring no GLOBAL declarative emits the unconditional unwind. The RESUME was EXECUTED even when it continues, so the declaratives of THIS program that
    /// are open have not completed normally (§2023:14.6.13.1.2 1: "a RESUME … that is specified in this … program is executed"): the no-op arm marks their activation records, and the declarative
    /// falls off its end as <see cref="DispatchResult.NotNormal"/>.</para></summary>
    public Lowered EmitResume(BoundResume r)
    {
        var b = B;
        using var family = b.Family(EmitFamily.ExceptionStatements);
        string why = r.TargetPc == DispatchResult.ResumeNext
            ? "RESUME AT NEXT STATEMENT (§2023:14.9.33.4 GR2)"
            : "RESUME AT procedure-name ≡ GO TO (§2023:14.9.33.4 GR3)";
        // The statements that enclose this RESUME in its declarative are abandoned by the unwind, and the after-statement debugging sections they owe run first, on the arm that unwinds
        // (X3.23-1985 USE FOR DEBUGGING general rules 5 d and 6 c).
        ImmutableArray<EmitStmt> Unwind() =>
            [.. dispatch.OwedBeforeTransferNodes(), Note(b.Throw(b.New(RuntimeRefs.ResumeSignal.New, b.Constant(IntT, r.TargetPc))), why)];
        if (ctx.Tree is not { } tree || TerminationNodes.InGlobalDeclarativeRange(b, tree, dispatch, ctx.Element) is not { } inGlobalRange)
            return Lowered.Transfer(Unwind());
        return Lowered.Through([b.If(b.Unary(UnaryOp.Not, inGlobalRange), b.Block(Unwind()),
            b.Block(Note(b.Do(b.Call(RuntimeRefs.ExceptionState.MarkDeclarativesNotNormal, null, b.Convert(dispatch.UseGuards(b, tree.Self), ObjectT, ConversionKind.Reference, isImplicit: false))),
                "GR1: within a global declarative's scope of execution RESUME ≡ CONTINUE — executed, so not normal completion (§2023:14.6.13.1.2 GR1)")))]);
    }

    // ── The EC-SIZE family over the checked-arithmetic shape (§2023:14.7.5 ↔ Table 13) ───────────────────────

    /// <summary>The post-store EC-SIZE handling: when the latched size-error name <paramref name="ecn"/> is one of the ENABLED names, set the last exception status and, unless the statement's own
    /// ON SIZE ERROR phrase takes precedence (§2023:14.6.13.1.3 #1 / §2023:14.6.13.1.4 #1), run the §2023:14.9.49 F3 selection and the fatal default (every EC-SIZE-* is fatal, Table 13).</summary>
    public ImmutableArray<EmitStmt> EmitSizeHandling(Func<EmitExpr> flag, Func<EmitExpr> ecn, IReadOnlyList<string> enabled, bool hasPhrase)
    {
        var b = B;
        using var family = b.Family(EmitFamily.ExceptionMachinery);
        var test = b.Logical(LogicalOp.AndAlso, flag(), b.Chain(LogicalOp.OrElse, [.. enabled.Select(n => UseTierEmitter.Equal(b, ecn(), b.Constant(StrT, n)))]));
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        // The §2023:15.32.3 RV2 pair rides the ambient statement context (kb/Work R14; EmitChecked entered it).
        body.Add(Note(b.Do(b.Call(RuntimeRefs.ExceptionState.Set, null, ecn(), b.Constant(BoolT, true), NoText(), NoText())), "§2023:14.6.13.1.1 — the last exception status"));
        // With an ON SIZE ERROR phrase the phrase handles it (§2023:14.6.13.1.3 #1): the state is set, the phrase runs below.
        if (!hasPhrase)
            body.AddRange(Select(ecn, () => FatalTermination(ecn, () =>
                {
                    // The message decoration reads the statement name back from the status Set just recorded: the ONE channel, rather than a second baked literal.
                    var statement = b.NewLocal("__szs", StrT);
                    return b.Concat(b.Constant(StrT, "size error and not resumed (ISO §2023:14.7.5; §2023:14.6.13.1.3 GR5/GR7)"),
                        b.Conditional(b.IsPattern(b.Call(RuntimeRefs.ExceptionState.get_LastStatement, null), b.PropertyPattern(), statement),
                            b.Concat(b.Constant(StrT, " in "), b.Call(RuntimeRefs.String.TrimEnd_None, b.Load(b.LocalAt(statement)))), b.Constant(StrT, "")));
                }), out _));
        return [b.If(test, b.Block(body.ToImmutable()))];
    }

    // ── The EC-OVERFLOW family (STRING/UNSTRING, §2023:14.9.43.4 GR8b / §2023:14.9.48.4 GR16b) ─────────────

    /// <summary>The EC-OVERFLOW-STRING/-UNSTRING raise after the kernel latched <paramref name="overflow"/>: set the last exception status; without an ON OVERFLOW phrase run the F3 selection
    /// (nonfatal: execution continues either way, §2023:14.6.13.1.4 #3/#4).</summary>
    public ImmutableArray<EmitStmt> EmitOverflow(EmitExpr overflow, string ecName, bool hasPhrase)
    {
        if (!EnabledHere(ecName)) return [];
        var b = B;
        using var family = b.Family(EmitFamily.ExceptionMachinery);
        // The §2023:15.32.3 RV2 pair rides the ambient statement context (kb/Work R14). With an ON OVERFLOW phrase the phrase takes the condition (§2023:14.6.13.1.4 GR1), so only the status is set.
        const string why = "§2023:14.9.43.4 GR8b / §2023:14.9.48.4 GR16b — the overflow condition";
        var body = hasPhrase ? EmitConditionSet(ecName, why) : RaiseCondition(ecName, why);
        return [b.If(overflow, b.Block(body))];
    }

    // ── The ambient checking flags: ONE save/restore discipline ───────────────────────────────────────────
    //
    // Enablement belongs to the SOURCE TEXT of the executing statement (§2023:7.3.25.4 GR6), and the run-time bits of `CheckingFlags` are how a raise site deep in the runtime learns it.
    // So every change to them is a SCOPE with a saved value, never a set/reset pair: a statement guard SAVES, sets its own flags, and RESTORES (GateScope); and wherever control reaches OTHER
    // source statements while a guard's flags stand, those statements start from ALL-OFF (CheckingBaseline): a nested statement list, a procedure range run by a PERFORM / SORT / MERGE
    // (StatementEmitter.EmitProcedureRange), a USE procedure or F3 handler (__RunUse), a method body (OoEmitter), and a CALL / function activation (the runtime's ProgramTable.CallProgram).
    // The emitter tracks statically whether any guard's flags are standing (EcState.FlagsStanding), so a statement list that no flag guard encloses (every paragraph, every EC-free program)
    // emits nothing at all.

    /// <summary>The flag scope of ONE statement guard around <paramref name="body"/>: save the ambient checking state, set the flags this statement's own line enables, lower the body, and
    /// return it as the <c>try</c> whose <c>finally</c> restores the saved state. An empty checking is no scope (the conditions the operands throw, EC-PROGRAM-NOT-FOUND and the EC-SIZE family, set
    /// nothing): the body's statements come back as they are. The scope restores the SAVED value rather than clearing the flag, which would assume it had been off: a guarded statement
    /// executed while an ENCLOSING statement's guard stands would clear that statement's enable, and a later raise site of the enclosing statement would read "not enabled"
    /// (§2023:14.6.13.1.1: "if checking for an exception condition is not enabled, the exception condition will not be raised"; the converse holds for an enabled one).</summary>
    /// <param name="checking">What the statement sets.</param>
    /// <param name="body">Lowers the guarded statements.</param>
    internal ImmutableArray<EmitStmt> GateScope(StatementChecking checking, Func<ImmutableArray<EmitStmt>> body)
    {
        if (checking.IsEmpty) return body();
        var b = B;
        var opening = ImmutableArray.CreateBuilder<EmitStmt>();
        Local saved;
        using (b.Family(EmitFamily.ExceptionMachinery))
        {
            saved = b.NewLocal(ctx.Names.Next(NameStems.SavedChecking), RuntimeRefs.Types.CheckingFlags);
            opening.Add(Note(b.LocalDecl(saved, b.Call(RuntimeRefs.ExceptionState.SaveChecking, null)), "this statement's checking scope (§2023:7.3.25.4 GR6)"));
            foreach (var condition in checking.Conditions)
                opening.Add(b.Do(b.Call(RuntimeRefs.ExceptionState.SetChecking, null, Condition(b, condition), b.Constant(BoolT, true))));
            if (checking.EndsAtIdentification) opening.Add(b.Do(b.Call(RuntimeRefs.ExceptionState.IdentificationEndsStatement.Setter!, null, b.Constant(BoolT, true))));
            if (checking.GoesOnAfterNonfatal) opening.Add(b.Do(b.Call(RuntimeRefs.ExceptionState.NonfatalGoesOnChecking.Setter!, null, b.Constant(BoolT, true))));
            if (checking.Clauses is { } clauses) opening.Add(b.Do(b.Call(RuntimeRefs.ExceptionState.ClauseChecking.Setter!, null, b.Constant(StrT, clauses.Encoded))));
        }
        bool standing = ecState.FlagsStanding;
        ecState.FlagsStanding = true;
        return [.. opening, Restoring(saved, standing, body())];
    }

    /// <summary>The engine call(s) of a statement whose implicit arithmetic is compiled outside every statement, inside the checking scope that carries the statement's
    /// EC-SIZE enablement to that code at run time: a GENERATE or TERMINATE, whose report compose runs the implicit COMPUTE of each printable item
    /// (<c>ReportSectionEmitter.UnderPresentingChecking</c>), and an ACCEPT screen, whose record's store runs the COMPUTE of each numeric field's transfer
    /// (<c>ScreenSectionEmitter</c>; §2023:14.9.1.4 GR22). One run-time bit for each size condition the statement's line enables (<see cref="EcState.SizeCheckRows"/>);
    /// the compile-time question is <see cref="EcState.EnabledChecks"/>, asked once here. The scope is the ONE save/set/restore every statement guard opens
    /// (<see cref="GateScope"/>), so a procedure the engine runs meanwhile starts from its own baseline and the flags stand again afterwards. A statement whose line
    /// enables none of them emits the bare calls.</summary>
    internal ImmutableArray<EmitStmt> SizeCheckingScope(Func<ImmutableArray<EmitStmt>> calls)
    {
        var enabled = ecState.EnabledChecks;
        return enabled == SizeChecks.None ? calls() : GateScope(new StatementChecking([.. EcState.SizeCheckRows.Where(row => (enabled & row.Bit) != 0).Select(row => row.Gate)]), calls);
    }

    /// <summary><paramref name="condition"/> as an operand of <c>ExceptionState.SetChecking</c>, <c>IsChecked</c> and <c>RaiseIfEnabled</c>.</summary>
    internal static EmitExpr Condition(EmitBuilder b, CheckedCondition condition) => b.Constant(RuntimeRefs.Types.CheckedCondition, (int)condition);

    /// <summary><c>ExceptionState.RaiseIfEnabled(condition, detail)</c>: the raise of a condition a rule states for the generated code itself.</summary>
    internal static EmitExpr RaiseIfEnabled(EmitBuilder b, CheckedCondition condition, EmitExpr detail) =>
        b.Call(RuntimeRefs.ExceptionState.RaiseIfEnabled, null, Condition(b, condition), detail);

    /// <summary>A checking scope at the BASELINE (every flag off) around <paramref name="body"/>, code that runs OTHER source statements, but only when a statement guard's flags are
    /// statically standing here; otherwise the run-time state already IS the baseline and the body's statements come back as they are. §2023:7.3.25.4 GR5/GR6 make each statement's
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
            push = Note(PushedBaseline(b, saved), "other source statements: checking baseline (§2023:7.3.25.4 GR5/GR6)");
        }
        ecState.FlagsStanding = false;
        return [push, Restoring(saved, savedStanding: true, body())];
    }

    /// <summary>The close of a checking scope (<see cref="GateScope"/>, <see cref="CheckingBaseline"/>): the scope's statements as a <c>try</c> whose <c>finally</c> is the ONE
    /// restore, and the static standing of the flags put back as it was before the scope opened.</summary>
    private Try Restoring(Local saved, bool savedStanding, ImmutableArray<EmitStmt> statements)
    {
        var b = B;
        using var family = b.Family(EmitFamily.ExceptionMachinery);
        var scope = b.Try(b.Block(statements), [], b.Block(RestoredChecking(b, saved)));
        ecState.FlagsStanding = savedStanding;
        return scope;
    }

    /// <summary>⛔ THE OPENING OF A CHECKING BASELINE (§2023:7.3.25.4 GR6: other source text starts from every flag off): <paramref name="saved"/> declared to the flags
    /// <c>ExceptionState.PushAllCheckingOff</c> saves as it turns them off. <see cref="CheckingBaseline"/>, a USE procedure's invoker (<c>DispatchEmitter</c>) and a method's
    /// activation (<c>OoEmitter</c>) open theirs here, and each closes it with <see cref="RestoredChecking"/>.</summary>
    internal static EmitStmt PushedBaseline(EmitBuilder b, Local saved) => b.LocalDecl(saved, b.Call(RuntimeRefs.ExceptionState.PushAllCheckingOff, null));

    /// <summary>The close of a checking baseline <see cref="PushedBaseline"/> opened: <c>ExceptionState.RestoreChecking(saved)</c>.</summary>
    internal static EmitStmt RestoredChecking(EmitBuilder b, Local saved) => b.Do(b.Call(RuntimeRefs.ExceptionState.RestoreChecking, null, b.Load(b.LocalAt(saved))));

    /// <summary>The EC region of a NESTED SOURCE statement list — an IF branch, an inline-PERFORM body, an ON SIZE ERROR / AT END / INVALID KEY phrase, a SEARCH or EVALUATE arm,
    /// imperative-statement-1 or the FINALLY phrase of an exception-checking PERFORM — around <paramref name="body"/>, which lowers the list. <see cref="EcState.Info"/> is the region of the
    /// ONE statement being emitted (§2023:7.3.25.4 GR6 keys enablement on the statement's own source LINE), and every member of such a list is a statement of its own that went through
    /// <c>StatementBinder.BindStatement</c> and therefore carries its own <see cref="BoundEcChecked"/> — or carries none, because nothing is enabled at ITS line. Leaving the enclosing
    /// statement's region ambient would make "none" read as the enclosing region, so the region is cleared while the body lowers and put back after it.
    /// <para>⛔ §2023:14.9.28.4 GR14 puts imperative-statement-5 inside the implicit <c>PUSH ALL</c> + <c>TURN OFF ALL</c> window: the binder's GR14 floor binds the FINALLY body with EC-ALL off, and an
    /// ADD inside it would still emit the EC-SIZE guard were the region left ambient, because that guard is decided at EMIT time from this ambient region. The boundary is here, at the ONE
    /// funnel every nested source statement list is lowered through, so every emit-time-gated family sees the region of the statement it guards.</para>
    /// <para>A desugar's <c>BoundSequence</c> / <c>BoundImplicitSeries</c> steps are NOT such a list: they are parts of ONE source statement, lowered through <c>EmitStatement</c> directly, and they must
    /// keep the region their statement's wrapper opened. The same boundary holds for the RUN-TIME flags: the list stands in a <see cref="CheckingBaseline"/> scope, so a nested statement that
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
