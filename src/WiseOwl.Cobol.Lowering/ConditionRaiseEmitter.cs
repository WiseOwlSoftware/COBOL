// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Lowering.Verbs;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Lowering;

using static WiseOwl.Cobol.Lowering.ProgramClassRefs;

/// <summary>
/// The RAISE sites of the exception-condition machinery as EMIT-TREE nodes (ISO §2023:14.6.13): what a statement writes where a condition
/// is set to exist, built from <c>RuntimeRefs</c> and the program class's own members: the last exception status, the selection of a procedure for the condition (<see cref="Select"/>), the
/// landing of its RESUME and the fatal default. Each member returns its statements, which the calling statement emitter places among its own. What scopes the checking of a statement is
/// <see cref="CheckingScopeEmitter"/>'s, the guard of a checked statement <see cref="EcCheckingEmitter"/>'s, and the procedures' selectors are <see cref="DeclarativeDispatchEmitter"/>'s.
/// <para>An operand is a factory, because a node stands in one place and the selection reads some of them more than once.</para>
/// </summary>
internal sealed class ConditionRaiseEmitter(EmitContext ctx, EcState ecState, DispatchState dispatch)
{
    private static readonly PrimitiveType ObjectT = new(Primitive.Object);

    private EmitBuilder B => ctx.NodeBuilder;

    /// <summary>The raise-site selection: the call of the unit's selector (<see cref="Selector"/>) over the unit's own class <paramref name="self"/>, or an
    /// object-oriented method's own local function (<see cref="DispatchState.UseMachineryCall"/>): every raise site, the program shell's <c>INonfatalSelector.NonfatalDispatch</c>
    /// and a method's nonfatal selector read it, so none can disagree.</summary>
    public EmitExpr EcDispatchNode(EmitBuilder b, ModuleType self, EmitExpr ecName, EmitExpr file) =>
        Selector is { } selector
            ? dispatch.UseMachineryCall(b, self, selector, [Str, Str], Int, ecName, file)
            : b.Constant(Int, DispatchResult.NoHandler);

    /// <summary>The selector method the unit's raise sites call (<c>__EcPerform</c> under a Format-3 PERFORM, else <c>__EcDispatch</c> under Format-3 declaratives), or null
    /// when it has neither and the answer is the no-declarative constant: the one choice <see cref="EcDispatchNode"/> states.</summary>
    private string? Selector => ctx.Element.UnitHasF3Perform ? "__EcPerform" : ctx.Element.UnitHasF3 ? "__EcDispatch" : null;

    /// <summary>Does <see cref="EcDispatchNode"/> call a real selector for this unit (rather than the
    /// no-declarative constant)? Asked by the emissions that must agree with it and with each other: the nonfatal selector the runtime raise path
    /// enters the selection through (the <c>INonfatalSelector.NonfatalDispatch</c> override of <c>ProgramClassEmitter</c>, a method's selector in
    /// <c>MethodEmitter</c>) and the RESUME landing the same path needs (<see cref="EcCheckingEmitter.EmitChecked"/>). If one were
    /// emitted without the other a <c>RaiseResumeSignal</c> would have no landing site, so the condition is
    /// spelled once, here.</summary>
    public bool UnitHasDispatchFunnel => ctx.Element.UnitHasF3 || ctx.Element.UnitHasF3Perform;

    /// <summary>The call of the selector the unit's raise sites run (<see cref="Selector"/>): a member of the unit's class, or an object-oriented method's own local function
    /// (<see cref="DispatchState.UseMachineryCall"/>).</summary>
    private EmitExpr DispatchCall(EmitExpr ecName, EmitExpr file) => EcDispatchNode(B, ctx.RequiredTree("ConditionRaiseEmitter: a raise site").Self, ecName, file);

    // ── The raise-site selection: one place for "select, land the RESUME, apply the fatal default" ────────────

    /// <summary>The processing of an exception condition a raise site has just set to exist: the §2023:14.9.49 / §2023:14.9.28 selection (<see cref="DispatchCall"/>), the RESUME landing,
    /// and for a fatal condition the default §2023:14.6.13.1.3 GR5 and 7) prescribe: "If execution of the declarative completes normally the execution of the run unit is terminated
    /// abnormally", and with no handler at all "If checking for the exception condition is enabled, execution of the run unit is terminated abnormally as specified in 14.6.12". Only RESUME
    /// (NOTE 2: <c>ResumeNext</c>, or an <c>IsTransfer</c> result the landing already took) lets execution continue; a nonfatal condition continues in every case (§2023:14.6.13.1.4 3)/4)).
    /// <para>This is the one place the fatal default is decided. A raise site does not spell dispatch plus landing itself, so none is separately responsible for the termination after
    /// it. A site that did and left the termination out (a SET … ADDRESS OF PROGRAM or FUNCTION that raises the fatal EC-PROGRAM-NOT-FOUND or EC-FUNCTION-NOT-FOUND, say) would, with
    /// checking on and no declarative, continue the run unit where the CALL arm of the same condition terminates it.</para>
    /// <para><paramref name="ecName"/> builds the raised level-3 exception-name wherever the selection reads it; <paramref name="terminate"/> builds the statement that terminates the run unit
    /// (normally <see cref="FatalTermination"/>), or is null for a nonfatal condition (prefer <see cref="RaiseCondition"/>, which takes the fatality from Table 13);
    /// <paramref name="fatal"/> builds the test that the condition is fatal, for a site whose name, and so its fatality, is chosen at run time (the GOBACK … RAISING pickup's propagated flag);
    /// <paramref name="terminatesWhen"/> builds the test of a rule that keeps a fatal condition from the default (<see cref="EcCheckingEmitter.VerbDisposes"/>);
    /// <paramref name="file"/> builds the key of the file connector the condition is associated with, for a site whose condition may be an EC-I-O one (the same pickup's), so a format 3
    /// USE statement or a WHEN phrase that names the file qualifies (§2023:14.9.49.4 GR3c and d); no other site's condition has a file.</para>
    /// <para>A unit with no selector has no procedure to run, so the answer is known here (<c>DispatchResult.NoHandler</c>): the site is the fatal default alone, with no selection and no
    /// landing.</para></summary>
    /// <returns>The selection's statements; <paramref name="result"/> is the local holding its <c>DispatchResult</c>, for a site whose NOT phrase must ask whether a handler ran
    /// (<c>DispatchResult.RanAHandler</c>; §2023:14.6.13.1.4 GR3), or null where no handler can run.</returns>
    public ImmutableArray<EmitStmt> Select(Func<EmitExpr> ecName, Func<EmitStmt>? terminate, out Local? result, Func<EmitExpr>? fatal = null,
        Func<EmitExpr>? file = null, Func<EmitExpr>? terminatesWhen = null)
    {
        var b = B;
        using var family = b.Family(EmitFamily.ExceptionMachinery);
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        body.AddRange(PendingStatusStores(b));
        bool endsNonfatal = (UnitHasDispatchFunnel || EndsIdentification) && (terminate is null || fatal is not null);
        if (Selector is null && !endsNonfatal)
        {
            result = null;
            if (terminate is null) return body.ToImmutable();
            var when = (fatal ?? terminatesWhen)?.Invoke();
            EmitStmt[] unhandled = PropagationReturn(ecName) is { } leaves
                ? [b.Commented(leaves, "no handler: automatic propagation (§2023:14.6.13.1.3 GR6; §2023:7.3.21.4 GR2)"), terminate()]
                : [terminate()];
            if (when is null) body.AddRange(unhandled);
            else body.Add(b.If(when, b.Block([.. unhandled])));
            return body.ToImmutable();
        }
        var r = b.NewLocal(ctx.Names.Next(NameStems.RaiseResult), Int);
        result = r;
        var selected = DispatchCall(ecName(), file?.Invoke() ?? b.Constant(Str, ""));
        // A nonfatal condition that was processed: the one rule of where control goes on, and the count the NOT phrase reads (§2023:14.9.49.4 GR13 a); §2023:14.6.13.1.4 3)). With no
        // procedure in the unit it still ends a statement with a rule of its own for a condition of an operand (EcStatementInfo.Identification).
        if (endsNonfatal)
            selected = dispatch.InArgumentEvaluation
                ? b.Call(RuntimeRefs.ExceptionEngine.ArgumentOutcomeOf, RunUnitNodes.Exceptions(b), selected, fatal?.Invoke() ?? b.Constant(Bool, false))
                : b.Call(RuntimeRefs.ExceptionEngine.NonfatalOutcomeOf, RunUnitNodes.Exceptions(b), selected, fatal?.Invoke() ?? b.Constant(Bool, false));
        body.Add(b.LocalDecl(r, selected));
        // The one landing: it unwinds by itself inside an operand-evaluation step.
        body.Add(dispatch.ResumeLandingNode(b, b.Load(b.LocalAt(r))));
        if (terminate is null)
            return body.ToImmutable();   // nonfatal: the site is the end of its statement, so a completed procedure, RESUME NEXT and no handler all go on here (§2023:14.6.13.1.4 3)/4))
        EmitExpr Result() => b.Load(b.LocalAt(r));
        EmitExpr When(EmitExpr test) => (fatal ?? terminatesWhen) is { } when ? b.Logical(LogicalOp.AndAlso, test, when()) : test;
        // §2023:14.6.13.1.3 GR6 sits between 5) (a declarative ran: Normal terminates below) and 7): with no handler (NoHandler) and the element under >>PROPAGATE ON, the condition
        // propagates as if GOBACK RAISING LAST EXCEPTION.
        if (PropagationReturn(ecName) is { } propagate)
            body.Add(b.Commented(b.If(When(b.Binary(BinaryOp.Equal, Result(), b.Constant(Int, DispatchResult.NoHandler))), b.Block(propagate)),
                "no handler: automatic propagation (§2023:14.6.13.1.3 GR6; §2023:7.3.21.4 GR2)"));
        body.Add(b.Commented(b.If(When(b.Binary(BinaryOp.NotEqual, Result(), b.Constant(Int, DispatchResult.ResumeNext))), b.Block(terminate())),
            "fatal, not resumed → abnormal run-unit termination (§2023:14.6.13.1.3 GR5/7))"));
        return body.ToImmutable();
    }

    /// <summary>True while a step is evaluated whose condition, once processed, ends the statement: an operand of a statement that a condition of its identification ends
    /// (<see cref="IdentificationRule"/>, <c>ExceptionEngine.IdentificationEndsStatement</c>), or an argument of a function or a method, which is not activated
    /// (<see cref="BoundStatement.ArgumentEvaluation"/>).</summary>
    public bool EndsIdentification => dispatch.InOperandEvaluation && (dispatch.InArgumentEvaluation || ecState.Info is { IdentificationEndsStatement: true });

    /// <summary>The outcome of an exception object's selection where <see cref="EndsIdentification"/> holds: an object a handler took is a processed condition of the operand's
    /// evaluation, as a named one is (<see cref="Select"/>). Elsewhere the selection stands.</summary>
    private EmitExpr ObjectOutcome(EmitExpr selected) =>
        !EndsIdentification ? selected
        : dispatch.InArgumentEvaluation ? B.Call(RuntimeRefs.ExceptionEngine.ArgumentObjectOutcomeOf, RunUnitNodes.Exceptions(B), selected)
        : B.Call(RuntimeRefs.ExceptionEngine.ObjectOutcomeOf, RunUnitNodes.Exceptions(B), selected);

    /// <summary>The raise site's rendering of automatic propagation of an unhandled fatal condition (ISO §2023:14.6.13.1.3 GR6; the §2023:7.3.21.4 GR2 effect of <c>&gt;&gt;PROPAGATE ON</c>): stage the
    /// condition as the LAST exception for the activator (<c>ExceptionPropagation.StageAutomaticPropagation</c>, which excludes EC-FLOW-GLOBAL-EXIT and EC-FLOW-GLOBAL-GOBACK) and return as a GOBACK
    /// does: <c>ProgramReturn</c> from a called program or function, <c>MethodReturn</c> from a method. Null when the element is not under PROPAGATE ON (GR4's default). Its caller is the
    /// fatal default of <see cref="Select"/>. The generated <c>__IoCheckEc</c> (<see cref="DeclarativeDispatchEmitter.EmitIoCheckEc"/>) states the same
    /// propagation itself for the EC-I-O arm, which §2023:14.6.13.1.3 3) sends on to the same rules.</summary>
    private EmitStmt? PropagationReturn(Func<EmitExpr> ecName)
    {
        if (ctx.Element.Propagation is not { } propagation) return null;
        var b = B;
        EmitExpr staged = b.Call(RuntimeRefs.ExceptionPropagation.StageAutomaticPropagation, RunUnitNodes.Propagation(b), ecName());
        return propagation.InMethod
            ? b.If(staged, b.Block(b.Throw(b.New(RuntimeRefs.MethodReturn.New))))
            : b.If(b.Logical(LogicalOp.AndAlso, AsCalled(b), staged), b.Block(b.Throw(b.New(RuntimeRefs.ProgramReturn.New))));
    }

    /// <summary>The program class's <c>__asCalled</c> flag: true during a CALL activation.</summary>
    private EmitExpr AsCalled(EmitBuilder b) =>
        ctx.Tree?.Self is { } self
            ? b.Load(b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, DispatchState.AsCalledField, Bool, false)))
            : throw new InvalidOperationException("internal: a program's automatic propagation stands in a program class");

    /// <summary>§2023:14.6.13.1.5's EXIT/GOBACK item 3: the activator's automatic propagation of an exception OBJECT that no declarative took: "if a PROPAGATE ON directive is in effect for
    /// the activating runtime element, the exception is propagated as if a GOBACK statement with the RAISING LAST EXCEPTION phrase were specified in this activating runtime element", or
    /// with EXCEPTION EC-OO-EXCEPTION when the object is of no class or interface this element's PROCEDURE DIVISION header RAISING phrase specifies. Null when the element is not under
    /// PROPAGATE ON; then item 4 (the caller's EC-OO-EXCEPTION conversion) applies.</summary>
    public EmitStmt? ObjectPropagation(Func<EmitExpr> obj)
    {
        if (ctx.Element.Propagation is not { } p) return null;
        var b = B;
        // "as if a GOBACK statement with the RAISING LAST EXCEPTION phrase" - whose object status stages the object when it is applicable and "EXCEPTION EC-OO-EXCEPTION, instead of LAST
        // EXCEPTION" when no applicable class or interface is specified in the header (the one SetPropagatingLast, item 1's test too).
        EmitStmt stage = b.Do(b.Call(RuntimeRefs.ExceptionPropagation.SetPropagatingLast, RunUnitNodes.Propagation(b), ObjectApplicable(obj()), b.Constant(new ArrayType(Str), null), b.Constant(Str, null), b.Constant(Str, null)));
        return p.InMethod
            ? b.Block(stage, b.Throw(b.New(RuntimeRefs.MethodReturn.New)))
            : b.If(AsCalled(b), b.Block(stage, b.Throw(b.New(RuntimeRefs.ProgramReturn.New))));
    }

    /// <summary>§2023:14.6.13.1.5 EXIT/GOBACK item 1's test, built once for items 1 and 3: is <paramref name="obj"/> "a) an object whose class is specified or whose class is a subclass of a
    /// class specified in the RAISING phrase of the procedure division header … or b) an object that implements an interface specified in" it. <c>false</c> when the element's header names
    /// no class or interface (<see cref="ElementEmissionScope.PdRaisingObjectCsTypes"/>), because then no object is applicable.</summary>
    public EmitExpr ObjectApplicable(EmitExpr obj)
    {
        var b = B;
        if (ctx.Element.PdRaisingObjectCsTypes.Count == 0) return b.Constant(Bool, false);
        EmitPattern pattern = ctx.Element.PdRaisingObjectCsTypes.Select(c => (EmitPattern)b.TypePattern(CarrierTypes.OfClass(c))).Aggregate(b.OrPattern);
        return b.IsPattern(obj, pattern);
    }

    /// <summary>The standard terminate statement of <see cref="Select"/>: a <c>CobolFatalException</c> pre-marked <c>Dispatched</c> (one dispatch per raise, so an enclosing statement's guard
    /// lets it pass to the §2023:14.6.12 run-unit boundary instead of selecting a second time).</summary>
    public EmitStmt FatalTermination(Func<EmitExpr> ecName, Func<EmitExpr> reason)
    {
        var b = B;
        return b.Throw(b.ObjectInit(b.New(RuntimeRefs.CobolFatalException.New, ecName(), reason()), b.PropertyInit(RuntimeRefs.CobolFatalException.Dispatched, b.Constant(Bool, true))));
    }

    /// <summary>Set the compile-time-named level-3 condition <paramref name="ecName"/> to exist (§2023:14.6.13.1.1), with its fatality taken from Table 13 (<see cref="ExceptionCatalog"/>), never
    /// from the caller. The status half of <see cref="RaiseCondition"/>, alone for a site whose own conditional phrase takes the condition (§2023:14.6.13.1.3 GR1 / §2023:14.6.13.1.4 GR1).</summary>
    public ImmutableArray<EmitStmt> EmitConditionSet(string ecName, string why)
    {
        var info = CataloguedLevel3(ecName);
        var b = B;
        using var family = b.Family(EmitFamily.ExceptionMachinery);
        return [b.Commented(b.Do(b.Call(RuntimeRefs.ExceptionEngine.Set, RunUnitNodes.Exceptions(b), b.Constant(Str, info.Name), b.Constant(Bool, info.IsFatal), b.Constant(Str, null), b.Constant(Str, null))), why)];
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
    /// <returns>The selection's statements; <paramref name="result"/> is the local holding its <c>DispatchResult</c>, or null where no handler can run.</returns>
    public ImmutableArray<EmitStmt> SelectCondition(string ecName, out Local? result, Func<EmitExpr>? detail = null)
    {
        var info = CataloguedLevel3(ecName);
        var b = B;
        string standard = $"{info.Name} was set to exist and not resumed (ISO §2023:14.6.13.1.3 GR5/GR7)";
        return Select(() => b.Constant(Str, info.Name), info.IsFatal
            ? () => FatalTermination(() => b.Constant(Str, info.Name),
                () => detail is null ? b.Constant(Str, standard) : b.Concat(detail(), b.Constant(Str, " — " + standard)))
            : null, out result);
    }

    private static EcInfo CataloguedLevel3(string ecName) =>
        ExceptionCatalog.TryGet(ecName, out var info) && info.Level == 3
            ? info
            : throw new InvalidOperationException(
                $"'{ecName}' is not a catalogued level-3 exception-name (§2023:14.6.13.1.6 Table 13) — an emitter bug");

    /// <summary>The I-O status is SET and stored before the exception processing of a condition that leaves an input-output statement (ISO §2023:9.1.13.1: the status
    /// is set "prior to the execution of any applicable exception processing statements"; §2002:9.1.12 and §2014:9.1.12: prior to "any applicable USE
    /// EXCEPTION procedure"). The connector sets the status as a condition of the program text it evaluates passes it, and <c>CobolFile.EndAtCondition</c> sets the
    /// one of a statement that ended before the connector was called; the statement's own store stands after the point the condition left, so the raise-site
    /// selection makes the store: in the statement's guard, and where a function or method activated for one of its operands propagates a condition. For a SORT, MERGE, COMMIT or ROLLBACK only a file whose status the statement set has one to store. A FILE STATUS item that
    /// cannot take the store (a BASED one with no address) sets a condition of its own: the one being processed was set first and stands
    /// (§2023:14.6.13.1.1).</summary>
    public ImmutableArray<EmitStmt> PendingStatusStores(EmitBuilder b)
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
                ? (EmitExpr)b.Call(RuntimeRefs.CobolFile.EndAtCondition, null, key, before, b.Constant(Bool, stores.Positions))
                : b.Binary(BinaryOp.NotEqual, b.Call(RuntimeRefs.CobolFile.StatusUpdates, null, key), before);
            EmitStmt? statement = file.Store is { } store
                ? b.If(ended, b.Block(b.Try(b.Block(store()), [b.Catch(RuntimeRefs.Types.CobolFatalException, null, null, b.Block())])))
                : operation ? b.Do(ended) : null;
            if (statement is not null) pending.Add(b.Commented(statement, $"the I-O status of '{file.File.DisplayName}' before the exception processing (§2023:9.1.13.1)"));
        }
        return pending.ToImmutable();
    }

    /// <summary>The selection of the procedure that takes the exception object <paramref name="obj"/>, <paramref name="result"/> receiving its dispatch result: the WHEN OTHER phrase of an active
    /// exception-checking PERFORM (§2023:14.9.28.4 GR18, "any exception condition": an exception object is one, §2023:14.6.13.1.1), which has any USE declarative ignored, and otherwise the
    /// USE AFTER EXCEPTION OBJECT declaratives (§2023:14.9.49.4 GR14). One selection for an object a RAISE statement raises here and one an activated element returned.</summary>
    public ImmutableArray<EmitStmt> SelectObject(Local result, Func<EmitExpr> obj)
    {
        var b = B;
        if (!ctx.Element.UnitHasF3Perform) return [b.Commented(b.LocalDecl(result, ObjectOutcome(ObjectDispatch(obj()))), "USE AFTER EXCEPTION OBJECT (§2023:14.9.49.4 GR14)")];
        var selected = ImmutableArray.CreateBuilder<EmitStmt>();
        selected.Add(b.Commented(b.LocalDecl(result, b.Call(RuntimeRefs.PerformFrameStack.RunTopFrame, RunUnitNodes.PerformFrames(b), b.Constant(Str, null), b.Constant(Str, null))),
            "WHEN OTHER (§2023:14.9.28.4 GR18)"));
        if (ctx.Element.UnitHasF4)
            selected.Add(b.Commented(b.If(b.Binary(BinaryOp.Equal, b.Load(b.LocalAt(result)), b.Constant(Int, DispatchResult.NoHandler)), b.Block(b.Do(b.Store(b.LocalAt(result), ObjectDispatch(obj()))))),
                "else USE AFTER EXCEPTION OBJECT (§2023:14.9.49.4 GR14)"));
        if (EndsIdentification) selected.Add(b.Do(b.Store(b.LocalAt(result), ObjectOutcome(b.Load(b.LocalAt(result))))));
        return selected.ToImmutable();
    }

    /// <summary>The exception-OBJECT selector call of a raise (<c>__EcObjDispatch</c>, §2023:14.9.49.4 GR14), or the no-declarative constant when this unit has no Format-4 declaratives.</summary>
    private EmitExpr ObjectDispatch(EmitExpr obj) =>
        !ctx.Element.UnitHasF4 ? B.Constant(Int, DispatchResult.NoHandler)
        : dispatch.UseMachineryCall(B, ctx.RequiredTree("ConditionRaiseEmitter: a raise site").Self, "__EcObjDispatch", [ObjectT], Int, B.Convert(obj, ObjectT, ConversionKind.Reference, isImplicit: false));

    // ── The EC-SIZE family over the checked-arithmetic shape (§2023:14.7.5 ↔ Table 13) ───────────────────────

    /// <summary>The post-store EC-SIZE handling: when the latched size-error name <paramref name="ecn"/> is one of the enabled names, set the last exception status and, unless the statement's own
    /// ON SIZE ERROR phrase takes precedence (§2023:14.6.13.1.3 #1 / §2023:14.6.13.1.4 #1), run the §2023:14.9.49 F3 selection and the fatal default (every EC-SIZE-* is fatal, Table 13).</summary>
    public ImmutableArray<EmitStmt> EmitSizeHandling(Func<EmitExpr> flag, Func<EmitExpr> ecn, IReadOnlyList<string> enabled, bool hasPhrase)
    {
        var b = B;
        using var family = b.Family(EmitFamily.ExceptionMachinery);
        var test = b.Logical(LogicalOp.AndAlso, flag(), b.Call(RuntimeRefs.ExceptionNameList.Contains, null, b.Constant(Str, ExceptionNameList.Of(enabled)), ecn()));
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        // The §2023:15.32.3 RV2 pair rides the ambient statement context (EmitChecked entered it).
        body.Add(b.Commented(b.Do(b.Call(RuntimeRefs.ExceptionEngine.Set, RunUnitNodes.Exceptions(b), ecn(), b.Constant(Bool, true), b.Constant(Str, null), b.Constant(Str, null))), "§2023:14.6.13.1.1 — the last exception status"));
        // With an ON SIZE ERROR phrase the phrase handles it (§2023:14.6.13.1.3 #1): the state is set, the phrase runs below.
        if (!hasPhrase)
            body.AddRange(Select(ecn, () => b.Throw(b.Call(RuntimeRefs.ExceptionEngine.SizeErrorNotResumed, RunUnitNodes.Exceptions(b), ecn())), out _));
        return [b.If(test, b.Block(body.ToImmutable()))];
    }

    // ── The EC-OVERFLOW family (STRING/UNSTRING, §2023:14.9.43.4 GR8b / §2023:14.9.48.4 GR16b) ─────────────

    /// <summary>The EC-OVERFLOW-STRING/-UNSTRING raise after the kernel latched <paramref name="overflow"/>: set the last exception status; without an ON OVERFLOW phrase run the F3 selection
    /// (nonfatal: execution continues either way, §2023:14.6.13.1.4 #3/#4).</summary>
    public ImmutableArray<EmitStmt> EmitOverflow(EmitExpr overflow, string ecName, bool hasPhrase)
    {
        if (!ecState.Checks(ecName)) return [];
        var b = B;
        using var family = b.Family(EmitFamily.ExceptionMachinery);
        // The §2023:15.32.3 RV2 pair rides the ambient statement context. With an ON OVERFLOW phrase the phrase takes the condition (§2023:14.6.13.1.4 GR1), so only the status is set.
        const string why = "§2023:14.9.43.4 GR8b / §2023:14.9.48.4 GR16b — the overflow condition";
        var body = hasPhrase ? EmitConditionSet(ecName, why) : RaiseCondition(ecName, why);
        return [b.If(overflow, b.Block(body))];
    }
}
