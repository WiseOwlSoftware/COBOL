// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Lowering.Verbs;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Lowering;

using static WiseOwl.Cobol.Lowering.ProgramClassRefs;

/// <summary>
/// THE USE MACHINERY OF A UNIT (ISO §2023:14.9.49; docs/CONDITIONS_EXCEPTIONS_DESIGN.md): the members a program class, or an object-oriented method as its local functions, declares to run its
/// declaratives and its Format-3 PERFORM's handlers: the invoker <c>__RunUse</c>; the selectors <c>__EcDispatch</c> (the §2023:14.9.49.4 GR3c–g Format-3 selector) and
/// <c>__EcObjDispatch</c> (GR14's Format-4 one); the after-verb hooks <c>__IoCheck</c> and <c>__IoCheckEc</c> (the §2023:9.1.13.1 status→EC bridge); and <c>__EcPerform</c> and
/// <c>__RunF3</c> (§2023:14.9.28.4 GR17, GR19). A raise site calls them through <see cref="DispatchState.UseMachineryCall"/>.
/// <para><b>The dispatch result protocol</b> they share is the runtime's <see cref="DispatchResult"/>: every value is rendered by NAME (<c>DispatchResult.Normal</c>,
/// <c>ResumeNext</c>, <c>NoHandler</c>, <c>HandledNonfatal</c>, <c>NotNormal</c>) and every question a consumer asks by PREDICATE (<c>IsTransfer</c>, <c>SuppressesFatal</c>,
/// <c>TerminatesSortMerge</c>), never by a bare literal — <c>DispatchResultProtocolDriftTests</c> pins that. The values' meanings are documented once, on <see cref="DispatchResult"/>.</para>
/// </summary>
internal sealed class DeclarativeDispatchEmitter(EmitContext ctx, EcState ecState, DispatchState dispatch, ProgramClassRefs classRefs)
{
    private static readonly ArrayType Flags = new(Bool);

    /// <summary>An OO method's body, which its selection machinery joins (kb/Work PB6907): <paramref name="Builder"/> is the method's, <paramref name="MethodDispatch"/> its
    /// dispatcher, the local function <c>__MDispatch</c> the method declares.</summary>
    public sealed record LocalUse(EmitBuilder Builder, LocalFunction MethodDispatch);

    /// <summary>Which members of the USE machinery a unit declares: the invoker <c>__RunUse</c> for USE procedures or Format-3 PERFORM handlers, a selector per kind of
    /// declarative, <c>__IoCheckEc</c> for an input-output statement under enabled checking, the Format-3 PERFORM's <c>__EcPerform</c> and <c>__RunF3</c>, and <c>__IoCheck</c>
    /// for the Format-1 declaratives. The one rule <see cref="EmitUseMachinery"/> declares by and <see cref="MethodUseFunctions"/> names a method's functions by.</summary>
    private sealed record UsePlan(bool RunUse, bool EcDispatch, bool ObjDispatch, bool IoCheckEc, bool F3Perform, bool IoCheck);

    private UsePlan PlanOf(IReadOnlyList<BoundDeclarative> decls, bool hasIoChecked, bool hasF3Perform) => new(
        RunUse: decls.Count > 0 || hasF3Perform,
        EcDispatch: decls.Any(d => d.EcEntries is not null),
        ObjDispatch: decls.Any(d => d.Eo is not null),
        IoCheckEc: hasIoChecked,
        F3Perform: ctx.Element.UnitHasF3Perform,
        IoCheck: ctx.Element.UseDecls);

    /// <summary>The local functions an OO method's USE machinery declares (<see cref="EmitUseMachinery"/> with <c>method</c>), named by <paramref name="b"/>, the method's builder,
    /// before any is built: its reports' USE BEFORE REPORTING selectors are built first and call <c>__RunUse</c>, and the selectors call one another.</summary>
    public MethodUseFunctions MethodUseFunctions(EmitBuilder b, IReadOnlyList<BoundDeclarative> decls, bool hasIoChecked, bool hasF3Perform)
    {
        var plan = PlanOf(decls, hasIoChecked, hasF3Perform);
        var functions = new MethodUseFunctions(b);
        bool ecModel = ecState.Active;
        if (plan.RunUse) functions.Declare("__RunUse", ecModel ? Int : Void);
        if (plan.EcDispatch) functions.Declare("__EcDispatch", Int);
        if (plan.ObjDispatch) functions.Declare("__EcObjDispatch", Int);
        if (plan.IoCheckEc) functions.Declare("__IoCheckEc", Int);
        if (plan.F3Perform)
        {
            functions.Declare("__EcPerform", Int);
            functions.Declare("__RunF3", Int);
        }
        if (plan.IoCheck) functions.Declare("__IoCheck", ecModel ? Int : Bool);
        return functions;
    }

    /// <summary>Emit the USE-declaratives machinery (ISO §2023:14.9.49; emitted ONLY when the program declares USE
    /// procedures — a declarative-free program's generated source is byte-identical): the per-section
    /// re-entrancy guards (GR2 — instance state, reset by a fresh activation instance §2023:14.6.2.3.2), the
    /// <c>__RunUse</c> bounded-dispatch invoker, and the <c>__IoCheck</c> selector (GR3/GR5/GR6 + §2023:9.1.13.1:
    /// after an unsuccessful I-O status not covered by the statement's own AT END / INVALID KEY phrase, run at
    /// most ONE declarative — file-scoped first, then the open-mode scope incl. a file in the process of being
    /// opened).
    /// <para>⛔ THE ONE SELECTION-MACHINERY EMITTER for a program AND an OO method: a program's members are declarations of its class
    /// (returned); a method whose own declaratives (§2023:14.2.2 SR10 admits them) or Format-3 PERFORM give it a selection scope passes <paramref name="method"/>, so every
    /// member below becomes a statement of the emitted method's body, returned in order (<see cref="EmitMethodUseMachinery"/>): the guard array a local, <c>__RunUse</c> and
    /// the selectors local functions (<see cref="LocalFunctionDecl"/>, kb/Work PB6907) — capturing the method's locals (its LINKAGE / LOCAL-STORAGE data, which its USE procedures
    /// reference) — whose identities <see cref="MethodUseFunctions"/> named first, so each call in the body reaches the declaratives of the source element containing it
    /// (§2023:14.9.49.4 GR4a) and never a sibling method's (<see cref="DispatchState.UseMachineryCall"/>).
    /// <paramref name="f3Handlers"/> is the handler slot count above the declarative slots — the unit's own
    /// appended handlers for a program, the CLASS total for a method (the ONE <c>HandlerUseId</c> formula).</para></summary>
    public ImmutableArray<EmitMember> EmitUseMachinery(IReadOnlyList<BoundDeclarative> decls, int f3Handlers, bool hasIoChecked, bool hasF3Perform) =>
        UseMachinery(decls, f3Handlers, hasIoChecked, hasF3Perform, method: null).Members;

    /// <summary>An OO method's USE machinery (<see cref="EmitUseMachinery"/>, <paramref name="method"/>): the statements of the method's body, in order, that declare it.</summary>
    public ImmutableArray<EmitStmt> EmitMethodUseMachinery(IReadOnlyList<BoundDeclarative> decls, int f3Handlers, bool hasIoChecked, bool hasF3Perform, LocalUse method) =>
        UseMachinery(decls, f3Handlers, hasIoChecked, hasF3Perform, method).Statements;

    private (ImmutableArray<EmitMember> Members, ImmutableArray<EmitStmt> Statements) UseMachinery(IReadOnlyList<BoundDeclarative> decls, int f3Handlers, bool hasIoChecked,
        bool hasF3Perform, LocalUse? method)
    {
        var plan = PlanOf(decls, hasIoChecked, hasF3Perform);
        bool asLocal = method is not null;
        if (asLocal && dispatch.MethodUse is null)
            throw new InvalidOperationException("internal: an object-oriented method's USE machinery is emitted outside the scope that names its local functions (DispatchState.EnterMethodUse)");
        var members = ImmutableArray.CreateBuilder<EmitMember>();
        var statements = ImmutableArray.CreateBuilder<EmitStmt>();
        var b = method?.Builder ?? ctx.Tree!.Builder;   // an OO method stands in no program class: its local functions are statements of its body
        var self = ctx.RequiredTree("DeclarativeDispatchEmitter: the USE machinery").Self;   // the program class, or the class half an OO method's functions are instance functions of
        using var shell = b.Family(EmitFamily.ProgramShell);
        var guards = asLocal ? b.NewLocal(DispatchState.UseActiveField, Flags) : null;
        EmitPlace UseActive() => guards is { } local ? b.LocalAt(local) : Field(b, self, DispatchState.UseActiveField, Flags);
        // The exception-checking (Format-3) PERFORM handler bodies (imp-2/3/4) are appended pc-ranges invoked by the
        // SAME __RunUse; each needs a __useActive slot above the declarative slots (§2023:14.9.28.4 GR17). H is 0 until the
        // pc-range synthesis wave, so a non-F3-PERFORM unit's array is byte-identical.
        if (plan.RunUse)
        {
            var size = b.NewArray(Bool, b.Constant(Int, decls.Count + f3Handlers));   // §2023:14.9.49.4 GR2 re-entrancy guards
            if (asLocal)
            {
                statements.Add(b.LocalDecl(guards!, size));
                dispatch.MethodUse!.DeclareSlot(guards!);   // a format 1 SORT in the method's body registers them for §2023:14.9.40.4 GR17 (SortEmitter.UseScope)
            }
            else members.Add(b.Stamp(new FieldDecl(DispatchState.UseActiveField, Flags, Nullability.Oblivious, false, true, Visibility.Private, [], size)));
            // The EC-model form (an EC-model group): __RunUse RETURNS the declarative's resume action (the dispatch result
            // protocol): a RESUME statement unwinds via ResumeSignal (§2023:14.9.33; the
            // StopRun/ProgramReturn exception-as-control precedent) and __RunUse converts it to the
            // action; normal completion is -1 (§2023:14.6.13.1.2). An EC-free build keeps the void form.
            bool ecModel = ecState.Active;
            var body = EmitRunUseBody(asLocal ? null : self, UseActive, ecModel, inMethod: asLocal);
            ImmutableArray<ParameterDecl> parameters = [Param(b, "__id", Int), Param(b, "__startPc", Int), Param(b, "__endPc", Int)];
            Declare("__RunUse", parameters, ecModel ? Int : Void, body);
        }
        // the selectors, each a member or a local function as the machinery is
        if (plan.EcDispatch) Place(EmitDispatchSelector(decls));
        if (plan.ObjDispatch) Place(EmitObjDispatchSelector(decls));   // F4 (EC-OO)
        if (plan.IoCheckEc) Place(EmitIoCheckEc(decls, asLocal));
        if (plan.F3Perform)   // __EcPerform + __RunF3 (§2023:14.9.28 F3 interceptor)
        {
            Place(EmitEcPerformMember());
            Place(EmitRunF3());
        }
        if (!plan.IoCheck) return (members.ToImmutable(), statements.ToImmutable());   // an EC-only program (no F1/F2 declaratives) needs no plain __IoCheck hooks
        // Under the EC model __RunUse RETURNS the declarative's resume action, and __IoCheck must HAND IT BACK
        // to the verb site — discarding it (`__RunUse(…); return;`) would leave a Format-1 declarative's RESUME AT
        // procedure-name untransferred on the plain (non-EC-masked) path of any I-O verb (RESUME NEXT
        // STATEMENT alone would survive, because discarding −1 happens to mean fall-through). An EC-free
        // build keeps the void form byte-identical.
        // ⛔ THE HOOK REPORTS WHETHER A PROCEDURE RAN. Every explicit I-O statement treats "no
        // declarative applied" and "a declarative completed normally" alike — both fall through — but the SORT/MERGE
        // implicit transfers do not: MERGE's rules turn on "an applicable USE procedure that completes normally"
        // (§2023:14.9.24.4 GR7a, GR12 a)/b)). So the EC-model form answers -3 (no procedure) apart from -1 (ran,
        // completed normally), exactly as __IoCheckEc and __EcDispatch already do, and the EC-free form answers a
        // bool (a void __RunUse that returns HAS completed normally — RESUME is an EC-model statement, and every
        // other not-normal completion unwinds by its own signal). Callers that do not need the answer discard it.
        bool ecInt = ecState.Active;
        var ioCheck = IoCheckBody(decls, ecInt);
        Declare("__IoCheck", [Param(b, "__f", Str), Param(b, "__atEnd", Bool), Param(b, "__invKey", Bool)], ecInt ? Int : Bool, ioCheck);
        return (members.ToImmutable(), statements.ToImmutable());

        // a member of the machinery
        void Declare(string name, ImmutableArray<ParameterDecl> parameters, EmitType returns, Block body) =>
            Place(b.Stamp(new MethodDecl(name, parameters, returns, Nullability.Oblivious, false, Visibility.Private, body, [])));
        // ⛔ THE ONE PLACE A MEMBER OF THE MACHINERY BECOMES WHAT ITS UNIT DECLARES: a private method of the program class, or the OO method's local function of its name (kb/Work
        // PB6907), in the family that built it, where it stands among the method's statements
        void Place(MethodDecl member)
        {
            if (asLocal) statements.Add(b.LocalFunctionDecl(dispatch.MethodUse!.Declared(member.Name), member.Parameters, member.Body) with { Origin = member.Origin });
            else members.Add(member);
        }

        // The body of __IoCheck(string __f, bool __atEnd, bool __invKey): no declarative for a successful status (ISO §2023:14.9.49.4 GR6) or one the
        // statement's own AT END or INVALID KEY phrase covers (§2023:9.1.13.1); else the file-name and open-mode tiers; else the outward walk.
        Block IoCheckBody(IReadOnlyList<BoundDeclarative> decls, bool ecInt)
        {
            EmitStmt None() => ecInt ? b.Return(b.Constant(Int, DispatchResult.Normal)) : b.Return(b.Constant(Bool, false));
            var file = b.Load(b.ParamAt(0, "__f", Str));
            var status = b.NewLocal("__st", Str);
            EmitExpr St() => b.Load(b.LocalAt(status));
            var body = new List<EmitStmt>
            {
                b.LocalDecl(status, b.Call(RuntimeRefs.CobolFile.Status, null, file)),
                // successful — no declarative (ISO §2023:14.9.49.4 GR6)
                b.If(b.Logical(LogicalOp.OrElse, b.Binary(BinaryOp.Equal, b.Call(RuntimeRefs.String.get_Length, St()), b.Constant(Int, 0)), IoStatusClass.Successful(b, St())),
                    b.Block(None())),
                // the statement's AT END phrase covers the at-end family (§2023:9.1.13.1)
                b.If(b.Logical(LogicalOp.AndAlso, b.Load(b.ParamAt(1, "__atEnd", Bool)), IoStatusClass.AtEnd(b, St())), b.Block(None())),
                // the statement's INVALID KEY phrase covers its family (§2023:9.1.13.1)
                b.If(b.Logical(LogicalOp.AndAlso, b.Load(b.ParamAt(2, "__invKey", Bool)), IoStatusClass.InvalidKey(b, St())), b.Block(None())),
            };
            // The GR3a/GR5 file-name tier and the GR3b/GR6b–e open-mode tier are rendered by the ONE
            // UseTierEmitter that __IoCheckEc and __RunGlobalUse also use. Both tiers are EDITION-INVARIANT —
            // the determination is written once, on UseTierEmitter itself. Its cases are nodes (kb/Work PB6908).
            // A case runs its declarative through __RunUse: `return __RunUse(…);` under the EC model, else `__RunUse(…); return true;`; an OO method's __RunUse is its
            // local function (kb/Work PB6907)
            ImmutableArray<EmitStmt> Run(int i)
            {
                var call = dispatch.RunUseNode(b, self, i, decls[i].Range, ecState.Active);
                return ecInt ? [b.Return(call)] : [b.Do(call), b.Return(b.Constant(Bool, true))];
            }
            body.AddRange(UseTierEmitter.EmitScopeTiers(b, decls, () => b.Load(b.ParamAt(0, "__f", Str)), self, Run));
            // No local declarative qualified — walk OUTWARD to the nearest containing program with a USE GLOBAL
            // declarative (ISO §2023:14.9.49.4 GR4b: "a qualifying declarative with the GLOBAL attribute in the next
            // inclusive directly containing source element", repeated outward). The declarative executes in the
            // DECLARING program's instance — its data (§2023:8.4.6.2) — via the container's __RunGlobalUse (whose
            // RESUME, if any, resolves in the DECLARING program's own dispatch, never this one's pc space).
            if (ctx.Element.OuterGlobalUse)
            {
                var walk = OutwardWalk(b, self, file, inMethod: asLocal);
                body.Add(b.If(walk, b.Block(ecInt ? b.Return(b.Constant(Int, DispatchResult.Normal)) : b.Return(b.Constant(Bool, true)))));
            }
            // no qualifying declarative (the __EcDispatch convention)
            body.Add(ecInt ? b.Return(b.Constant(Int, DispatchResult.NoHandler)) : b.Return(b.Constant(Bool, false)));
            return b.Block([.. body]);
        }

        // The shared __RunUse(int __id, int __startPc, int __endPc) body (bounded-dispatch invoker, ISO §2023:14.9.49.4 GR2 re-entrancy guard): the dispatch it
        // runs is DispatchState.DispatchName's — the program's __Dispatch (a node), or a method's local function __MDispatch (a LocalFunctionCall,
        // kb/Work PB6907) — so the ONE body serves both scopes. ecModel = the int RESUME-returning form (an EC-model group) vs the void form;
        // inMethod = the method-local form, whose EXIT/GOBACK signal is MethodReturn; useActive is the guard array, the program
        // class's field or the method's local.
        // ⛔ THE GUARD IS THE RAISE SITE. §2023:14.9.49.4 GR2's sole normative content is
        // the condition, not the decline: "During the execution of a USE procedure, if a statement raises an
        // exception condition that would cause the execution of a USE procedure that had previously been activated
        // and had not yet returned control to the activating entity, the EC-FLOW-USE exception condition is set to
        // exist." This body is the ONE place in the compiler that knows that has happened — every selection path
        // (__IoCheck, __IoCheckEc, __EcDispatch, __EcObjDispatch, __RunGlobalUse
        // and the report engine's BEFORE REPORTING hook) reaches the active procedure only through here — so the
        // raise is written here and every path inherits it. With checking enabled the fatal condition unwinds to
        // the RAISING statement's own guard for the §2023:14.6.13.1.3 #5/#7 dispatch (a USE AFTER EC EC-FLOW-USE
        // declarative, its RESUME, else abnormal termination); with checking off it is not raised
        // (§2023:14.6.13.1.1) and the quiet decline below is the #8 implementor answer.
        // ⛔ Only a DECLARATIVE id is a USE procedure. The ids at and above DispatchState.DeclCount
        // are the exception-checking PERFORM's imp-2/3/4 handler ranges, which share this array and this invoker but
        // are selected by §2023:14.9.28.4 GR17 — they are not USE procedures and GR2 does not reach them. An OO method's
        // method-local __RunUse is ALL handlers (DeclCount 0), so it emits the bare guard unchanged.
        Block EmitRunUseBody(ModuleType? self, Func<EmitPlace> useActive, bool ecModel, bool inMethod)
        {
            EmitExpr Id() => b.Load(b.ParamAt(0, "__id", Int));
            EmitPlace Slot() => b.ElementAt(b.Load(useActive()), Id());
            // the guard array as the run unit's USE scope (an object parameter of the runtime's declarative and SORT bookkeeping)
            EmitExpr Scope() => b.Convert(b.Load(useActive()), new PrimitiveType(Primitive.Object), ConversionKind.Reference);
            EmitStmt Dispatch()
            {
                if (self is not null) return classRefs.BoundedDispatch(b, self, b.Load(b.ParamAt(1, "__startPc", Int)), b.Load(b.ParamAt(2, "__endPc", Int)));
                // a method's dispatcher is its local function __MDispatch(__startPc, __exitPc, __direct), called with no direct return (the declaration's default)
                return b.Do(b.CallLocal(method!.MethodDispatch, b.Load(b.ParamAt(1, "__startPc", Int)), b.Load(b.ParamAt(2, "__endPc", Int)), b.Constant(Bool, false)));
            }
            EmitStmt Release() => Set(b, Slot(), b.Constant(Bool, false));
            var normal = b.Constant(Int, DispatchResult.Normal);
            // The void form belongs to an EC-FREE group (EmitUseMachinery picks it on !ecState.Active), and enabling
            // EC-FLOW-USE checking anywhere makes the group EC-active by construction — EcNameSetBinder.EcWrap binds a
            // BoundEcChecked for it, which is EcFeatures.HasChecked. So the void arm provably cannot need the raise,
            // and skipping it there keeps a declarative-bearing EC-free program byte-identical (SSOT §18.16).
            int decls = ecModel ? ctx.Element.DeclCount : 0;
            bool handlers = ctx.Element.F3HandlerBasePc is not null;   // the id test is emitted only where handler slots exist; with none, every id is a declarative
            EmitExpr IsDeclarative(int count) => b.Binary(BinaryOp.Less, Id(), b.Constant(Int, count));
            EmitStmt Decline() => ecModel ? b.Return(b.Constant(Int, DispatchResult.Normal)) : b.Return();
            var body = new List<EmitStmt>();
            if (decls > 0)
            {
                EmitStmt raise = b.Do(CheckingScopeEmitter.RaiseIfEnabled(b, CheckedCondition.FlowUse, b.Concat(
                    b.Constant(Str, "USE declarative "), b.Call(RuntimeRefs.Int32.ToString_, b.AddressOf(b.ParamAt(0, "__id", Int))),
                    b.Constant(Str, " is already active (ISO §2023:14.9.49.4 GR2 - a USE procedure activated during its own execution)"))));
                body.Add(b.If(b.Load(Slot()), b.Block(handlers ? b.If(IsDeclarative(decls), b.Block(raise)) : raise,
                    b.Commented(Decline(), "not re-invoked — the §2023:14.6.13.1.3 GR8 outcome when checking is off"))));
            }
            else body.Add(b.If(b.Load(Slot()), b.Block(b.Commented(Decline(), "ISO §2023:14.9.49.4 GR2 — an active USE procedure is not re-invoked"))));
            body.Add(Set(b, Slot(), b.Constant(Bool, true)));
            // §1985:XV.3.2.4 GR21: the USE procedure "that is to be executed" is a debug trigger of its own cause, 'USE PROCEDURE';
            // DEBUG-LINE is the statement that caused it (StatementEmitter records each statement's line). Only a declarative id is a
            // USE procedure: the exception-checking PERFORM's handler ranges share this invoker.
            if (ctx.Element.DebugActive)
            {
                // The statement that raised the procedure is a debugging section's or not (§1985:XV.3.2.4 GR1): StatementEmitter records it with the line
                // in a program with a debugging section on a USE procedure, the only one that can run for this cause.
                var cause = RuntimeRefs.Types.DebugCause;
                var record = b.Block(
                    Set(b, Field(b, self!, DispatchState.DebugCauseField, cause), b.Constant(cause, (int)DebugCause.UseProcedure)),
                    Set(b, Field(b, self!, DispatchState.DebugFromField, Int), b.Constant(Int, DispatchState.NoDebugSource)),
                    Set(b, Field(b, self!, DispatchState.DebugInSectionField, Bool), b.Load(Field(b, self!, DispatchState.DebugRaisedInSectionField, Bool))));
                body.Add(handlers ? b.If(IsDeclarative(ctx.Element.DeclCount), record) : record);
            }
            if (ecModel)
            {
                // The procedure's statements are OTHER source text than the statement whose raise selected it, and
                // that statement's guard flags are still standing here — so the procedure starts from all-off and each
                // of its statements sets only what its own line enables (§2023:7.3.25.4 GR6). This is also
                // §2023:14.9.28.4 GR14's implicit PUSH ALL + TURN OFF ALL for the F3 handlers imp-2/3/4, which run here.
                var baseline = b.NewLocal("__ckU", RuntimeRefs.Types.CheckingFlags);
                body.Add(b.Commented(CheckingScopeEmitter.PushedBaseline(b, baseline), "the procedure's checking baseline (§2023:7.3.25.4 GR6)"));
                EmitStmt Restore() => CheckingScopeEmitter.RestoredChecking(b, baseline);
                var signal = b.NewLocal("__rs", RuntimeRefs.Types.ResumeSignal);
                EmitExpr Resumed() => b.Call(RuntimeRefs.ResumeSignal.get_TargetPc, b.Load(b.LocalAt(signal)));
                // ⛔ THE FALL-OFF IS TWO-WAY. §2023:14.6.13.1.2 GR1: a declarative does not complete normally
                // when a RESUME / GOBACK / EXIT PROGRAM / STOP it specifies is executed "or a fatal exception occurs within
                // the scope of the declarative" (the last condition at COBOL-2023 only:
                // ExceptionEngine.MarkFatalInDeclaratives). The statements unwind (a RESUME returns its action below; the others
                // leave through the finally), so what is left to record is the fatal exception, a RESUME that
                // §2023:14.9.33.4 GR1 made a CONTINUE, which fell through, and a RESUME that ended another declarative run
                // during this one (the catch below). They land on the activation record this declarative opens here; falling
                // off the end answers by what the record says. Only a DECLARATIVE id opens one: the exception-checking
                // PERFORM's imp-2/3/4 handler ids share this invoker (ids at and above DeclCount) but are not
                // declaratives, and §2023:14.6.13.1.2 speaks of declaratives only. A unit with no declaratives never emits it.
                if (decls > 0)
                {
                    var token = b.NewLocal("__tok", Int);
                    var action = b.NewLocal("__act", Int);
                    var enter = b.Call(RuntimeRefs.ExceptionState.EnterDeclarative, null, Scope());
                    body.Add(b.Commented(b.LocalDecl(token, handlers ? b.Conditional(IsDeclarative(decls), enter, b.Constant(Int, -1)) : enter),
                        "the declarative's activation record (§2023:14.6.13.1.2 GR1)"));
                    body.Add(b.LocalDecl(action));
                    var fellOff = b.Conditional(b.Call(RuntimeRefs.ExceptionState.DeclarativeNotNormal, null, b.Load(b.LocalAt(token))),
                        b.Constant(Int, DispatchResult.NotNormal), normal);
                    body.Add(b.Try(
                        b.Block(Dispatch(), b.Commented(Set(b, b.LocalAt(action), fellOff),
                            "fell off its end: normal completion unless its record says otherwise (§2023:14.6.13.1.2 GR1)")),
                        [
                            b.Catch(RuntimeRefs.Types.ResumeSignal, signal, null, b.Block(
                                b.Commented(b.Do(b.Call(RuntimeRefs.ExceptionState.MarkDeclarativesNotNormal, null, Scope())),
                                    "a RESUME of this element was executed, so a declarative of it that this one interrupted does not complete normally either (§2023:14.6.13.1.2 GR1)"),
                                b.Commented(Set(b, b.LocalAt(action), Resumed()), "RESUME (§2023:14.9.33) — the resume action"))),
                            // EXIT PROGRAM / GOBACK (and an automatic propagation's return) leave the declarative by the element's
                            // return signal — a completion that is not normal (§2023:14.6.13.1.2 GR1) that the §2023:14.9.40.4 GR17 question
                            // below never sees. The filter asks it on the way out and declines (CobolSort.UseProcedureExited):
                            // another element's active SORT is then terminated once this activation has returned.
                            UseProcedureExitFilter(b, Scope, inMethod, handlers ? IsDeclarative(decls) : null),
                        ],
                        b.Block(b.Do(b.Call(RuntimeRefs.ExceptionState.LeaveDeclarative, null, b.Load(b.LocalAt(token)))), Release(), Restore())));
                    // ⛔ §2023:14.9.40.4 GR17: "If a USE procedure invoked while a format 1 SORT statement is
                    // active does not complete normally, the SORT statement is terminated." A declarative invoked by a
                    // statement of the SORT's INPUT or OUTPUT PROCEDURE is in that procedure's range (GR10, GR13) and runs
                    // below the procedure's nested dispatch, so no raise site can jump to the statement's end. The question
                    // is therefore asked HERE, the one place every selection path reaches a declarative through, after the
                    // declarative has finished: CobolSort.AfterUseProcedure throws SortTerminationSignal when the completion
                    // was not normal and a format 1 SORT is active in the run unit — this element's, or one whose range CALLed
                    // or INVOKEd it — and SortEmitter's landing ends the statement: one mechanism for every USE procedure
                    // the rule reaches, implicit transfers and other elements' declaratives included. Only
                    // a DECLARATIVE id asks: the exception-checking PERFORM's handlers are not USE procedures (§2023:14.9.28.4
                    // GR17 selects them), and their RESUME keeps the §2023:14.9.33.4 GR2a landing at the raise site.
                    var gr17 = b.Call(RuntimeRefs.CobolSort.AfterUseProcedure, null, Scope(), b.Load(b.LocalAt(action)));
                    body.Add(b.Commented(b.Return(handlers ? b.Conditional(IsDeclarative(decls), gr17, b.Load(b.LocalAt(action))) : gr17),
                        "§2023:14.9.40.4 GR17 — a SORT procedure's USE procedure that did not complete normally terminates the SORT"));
                }
                else
                {
                    // No declarative id exists (an OO method's all-handlers invoker, or an F3-PERFORM-only unit): nothing
                    // to record, the fall-off is the handler's completion.
                    body.Add(b.Try(b.Block(Dispatch()),
                        [b.Catch(RuntimeRefs.Types.ResumeSignal, signal, null, b.Block(b.Commented(b.Return(Resumed()), "RESUME (§2023:14.9.33) — the resume action")))],
                        b.Block(Release(), Restore())));
                    body.Add(b.Commented(b.Return(normal), "the handler completed (§2023:14.6.13.1.2: only declaratives carry the fatal-in-scope half)"));
                }
            }
            else
            {
                // The EC-free __RunUse's activation record of a declarative: the EC model opens one to answer
                // §2023:14.6.13.1.2 GR1; an EC-free group opens it too, so the I-O status trace (IoStatusTrace) knows whether the run
                // unit is inside a USE procedure when it goes on, whatever the edition. Every id of an EC-free group is a declarative.
                var token = b.NewLocal("__tok", Int);
                body.Add(b.Commented(b.LocalDecl(token, b.Call(RuntimeRefs.ExceptionState.EnterDeclarative, null, Scope())), "the declarative's activation record (kb/Work PB6883)"));
                var leave = b.Block(b.Do(b.Call(RuntimeRefs.ExceptionState.LeaveDeclarative, null, b.Load(b.LocalAt(token)))), Release());
                // An EC-FREE group's declarative completes not normally only by EXIT PROGRAM / GOBACK / STOP — RESUME and
                // the fatal-in-scope mark are EC-model facts — and the first two are §2023:14.9.40.4 GR17's question when another
                // element's SORT is active. GR17 arrives with the 2002 exception model, so a 1985 program's
                // void form keeps its shape.
                body.Add(Editions.EditionInfo.Of(ctx.Data.DialectLevel).HasExceptionConditions
                    ? b.Try(b.Block(Dispatch()), [UseProcedureExitFilter(b, Scope, inMethod, null)], leave)
                    : b.Try(b.Block(Dispatch()), [], leave));
            }
            return b.Block([.. body]);
        }
    }

    /// <summary>The declining exception filter a declarative's <c>__RunUse</c> puts on its element's return signal —
    /// <c>MethodReturn</c> in a method, <c>ProgramReturn</c> otherwise — for §2023:14.9.40.4 GR17: an EXIT
    /// PROGRAM, EXIT METHOD or GOBACK leaves the declarative not normally (§2023:14.6.13.1.2 GR1), and
    /// <c>CobolSort.UseProcedureExited</c> records it when another element's format 1 SORT is active, which is then
    /// terminated once this activation has returned. <paramref name="idTest"/> limits it to DECLARATIVE ids.</summary>
    private static CatchClause UseProcedureExitFilter(EmitBuilder b, Func<EmitExpr> scope, bool inMethod, EmitExpr? idTest)
    {
        EmitExpr exited = b.Call(RuntimeRefs.CobolSort.UseProcedureExited, null, scope());
        return b.Catch(inMethod ? RuntimeRefs.Types.MethodReturn : RuntimeRefs.Types.ProgramReturn, null,
            idTest is null ? exited : b.Logical(LogicalOp.AndAlso, idTest, exited),
            b.Block(b.Commented(b.Rethrow(), "§2023:14.9.40.4 GR17 — the filter declines (never runs): the return goes on")));
    }

    /// <summary><c>__outer.__RunGlobalUse(file)</c>: the outward walk to the nearest containing program with a USE GLOBAL declarative (ISO §2023:14.9.49.4 GR4b), true when one ran.</summary>
    private EmitExpr OutwardWalk(EmitBuilder b, ModuleType self, EmitExpr file, bool inMethod)
    {
        if (inMethod || ctx.Element.OuterClass is not { } container)
            throw new InvalidOperationException("internal: the outward USE GLOBAL walk is a contained program's, and this unit is no program class contained in another");
        var outer = new ModuleType(container);
        return b.Call(new MethodRef(outer, "__RunGlobalUse", [Str], Bool, false, 0), b.Load(Field(b, self, MemberNames.OuterField, outer)), file);
    }

    /// <summary>Generate <c>__EcDispatch</c> — the Format-3 declarative selector (ISO §2023:14.9.49.4 GR3c–g): the
    /// USE statements are analyzed in SOURCE order within each tier — file+level-3, file+level-2, level-3,
    /// level-2, level-1 (EC-ALL) — and the FIRST match runs (GR3: "no other declaratives are executed"). Level-2
    /// matching uses the catalog's longest-family-prefix predicate (so the open EC-USER-* names select
    /// correctly). The GR3g outward-GLOBAL continuation is realized only on the I-O path (the existing F1
    /// <c>__RunGlobalUse</c> walk) — recorded in the deep-dive. The declaration is a program class's member (kb/Work PB6908) or an OO method's
    /// local function (kb/Work PB6907, <see cref="EmitMethodUseMachinery"/>).</summary>
    private MethodDecl EmitDispatchSelector(IReadOnlyList<BoundDeclarative> decls)
    {
        var (b, self) = Machinery();
        using var shell = b.Family(EmitFamily.ProgramShell);
        var body = new List<EmitStmt>();
        // The tiers in GR3's order, source order within each; the tier is the bound entry's and the test is the one
        // renderer's that the PERFORM Format-3 WHEN matcher shares (§2023:14.9.28.4 GR17).
        foreach (var tier in Enum.GetValues<ExceptionSelectionTier>())
        {
            bool any = false;
            for (int i = 0; i < decls.Count; i++)
                foreach (var entry in decls[i].EcEntries ?? [])
                    if (entry.Tier == tier)
                    {
                        EmitStmt run = b.Return(dispatch.RunUseNode(b, self, i, decls[i].Range, returnsAction: true));
                        EmitStmt test = b.If(ExceptionSelectionEmitter.Test(b, entry, () => b.Load(b.ParamAt(0, "__ec", Str)), () => b.Load(b.ParamAt(1, "__f", Str)), self), b.Block(run));
                        body.Add(any ? test : b.Commented(test, ExceptionSelectionEmitter.Banner(tier)[3..], CommentPlacement.OwnLine));
                        any = true;
                    }
        }
        body.Add(b.Commented(b.Return(b.Constant(Int, DispatchResult.NoHandler)), "no qualifying declarative (GR3g tail)"));
        return Declared(b, "__EcDispatch", [b.Stamp(new ParameterDecl("__ec", Str, Nullability.Oblivious, null)), b.Stamp(new ParameterDecl("__f", Str, Nullability.Oblivious, null))],
            Int, b.Block([.. body]));
    }

    /// <summary>Generate <c>__EcObjDispatch</c> — the Format-4 exception-OBJECT selector (ISO §2023:14.9.49.4
    /// GR14): a source-order scan ("A declarative is selected for execution by analyzing the USE statements in
    /// a source element in the order in which they are specified"), first match wins.
    /// <para>⛔ GR14 IS A TWO-PASS RULE, and the emitted code is two passes: a) scans the source element's USE
    /// statements in written order for an <i>object-class-name-1</i> entry matching the raised object's class
    /// or a subclass; only if none qualifies does "all of the USE statements in the source element are analyzed
    /// again" and b) scan for an <i>interface-name-1</i> entry the object's IMPLEMENTS clause references. A
    /// single interleaved pass would let an EARLIER interface entry beat a LATER class entry, which GR14 orders
    /// the other way round.</para>
    /// <para>Each pass renders its alternative's OWN CENSUS of emitted C# types as one <c>is</c> or-pattern:
    /// ONE COBOL name is not ONE C# type. GR14 a) selects when the exception object "is a factory object or
    /// instance object of object-class-name-1 or of a subclass of object-class-name-1" — ONE clause naming BOTH
    /// object kinds, and a COBOL class is emitted as TWO DISJOINT C# hierarchies (the instance class and its
    /// sibling <c>__FACTORY_…</c> singleton, each rooted at its base's corresponding half) — so its census is
    /// <see cref="OoClassSymbol.FactoryOrInstanceClrNames"/>; testing only the instance name selected NO
    /// declarative for any factory exception object, silently. GR14 b)'s "described with an
    /// IMPLEMENTS clause that references interface-name-1" is §2023:11.8.4 GR2 (instance objects) / §2023:11.4.4 GR2
    /// (factory objects) as a CLOSURE — the direct IMPLEMENTS, plus anything an implemented interface inherits,
    /// plus anything an inherited class implements — and the emitter renders each emitted HALF of a class with
    /// exactly that closure as its C# interface list, so the one emitted C# interface
    /// (<see cref="OoInterfaceSymbol.ImplementedClrNames"/>) realizes all three legs for both halves.</para>
    /// <para>"Or of a subclass" rides C#'s <c>is</c> in EACH hierarchy, since both mirror INHERITS. GR15
    /// (EXCEPTION-OBJECT references the object on declarative entry) already holds — the raise site set the
    /// register before dispatching. A null object matches nothing (spec-literal: no class describes it) → -3,
    /// the caller's §2023:14.6.13.1.5 conversion.</para>
    /// <para>The declaration is a program class's member (kb/Work PB6909) or an OO method's local function.</para></summary>
    private MethodDecl EmitObjDispatchSelector(IReadOnlyList<BoundDeclarative> decls)
    {
        var (b, self) = Machinery();
        using var shell = b.Family(EmitFamily.ProgramShell);
        var obj = new PrimitiveType(Primitive.Object);
        EmitStmt Run(int i) => b.Return(dispatch.RunUseNode(b, self, i, decls[i].Range, returnsAction: true));
        var body = new List<EmitStmt>();
        EmitObjDispatchPass(decls, eo => (eo as BoundEoClass)?.Symbol.FactoryOrInstanceClrNames,
            "GR14 a) — object-class-name-1 entries, in the order the USE statements are specified", b, obj, Run, body);
        EmitObjDispatchPass(decls, eo => (eo as BoundEoInterface)?.Symbol.ImplementedClrNames,
            "GR14 b) — \"all of the USE statements in the source element are analyzed again\": the interface-name-1 entries", b, obj, Run, body);
        body.Add(b.Commented(b.Return(b.Constant(Int, DispatchResult.NoHandler)), "no qualifying declarative (GR14 b) tail → 14.6.13.1.5)"));
        return Declared(b, "__EcObjDispatch", [b.Stamp(new ParameterDecl("__obj", obj, Nullability.Nullable, null))], Int, b.Block([.. body]));
    }

    /// <summary>One GR14 pass over the declaratives in source order. <paramref name="census"/> IS the pass:
    /// it returns the emitted C# types the entry's operand selects when the entry belongs to THIS pass, and
    /// null when it belongs to the other one — the same null-means-skip shape the F3 <c>Tier</c> scans use, so
    /// the pass structure and the per-alternative census stay one decision each. A pass with no entries emits
    /// NOTHING — not even its banner — so a unit whose Format-4 declaratives are all class entries carries no
    /// interface-pass scaffolding at all (MEASURED: its whole selector is the GR14 a) banner, one <c>is</c>
    /// test and the tail). Each entry's test is one type pattern per census class, joined by <c>or</c> (rule B13), each typed by
    /// <see cref="CarrierTypes.OfClass"/>: the object classes and interfaces of the compilation (the module's TypeDecls, or a type it only names, <see cref="EmitModule.OoTypes"/>), and the standard
    /// class BASE's halves, which are the runtime's types. <paramref name="run"/> returns declarative <c>i</c>'s selection, the
    /// <c>return __RunUse(…);</c> of the selector's placement.</summary>
    private static void EmitObjDispatchPass(IReadOnlyList<BoundDeclarative> decls, Func<BoundEoOperand, IReadOnlyList<ClrTypeName>?> census, string banner,
        EmitBuilder b, EmitType obj, Func<int, EmitStmt> run, List<EmitStmt> body)
    {
        bool any = false;
        for (int i = 0; i < decls.Count; i++)
        {
            if (decls[i].Eo is not { } eo || census(eo) is not { } classes) continue;
            EmitPattern pattern = classes.Select(c => (EmitPattern)b.TypePattern(CarrierTypes.OfClass(c))).Aggregate(b.OrPattern);
            EmitStmt test = b.If(b.IsPattern(b.Load(b.ParamAt(0, "__obj", obj)), pattern), b.Block(run(i)));
            body.Add(any ? test : b.Commented(test, banner, CommentPlacement.OwnLine));
            any = true;
        }
    }

    /// <summary>Generate <c>__IoCheckEc</c> — the EC-aware after-verb hook a statement with enabled EC-I-O
    /// checking calls INSTEAD of <c>__IoCheck</c>: the same F1 behavior (phrase short-circuits §2023:9.1.13.1; GR3a/b
    /// file/mode selection; the GR4b outward-GLOBAL walk) plus the §2023:9.1.13.1 status→EC raise (the per-statement
    /// <c>__mask</c> gates by name — checking is per-(name, file) at COMPILE time), the F3 GR3c–g selection
    /// behind the F1 tiers, and the fatal-status default (status 3x/4x/7x/9x + enabled checking → abnormal
    /// termination unless a RESUME redirected — §2023:9.1.13.1 / §2023:14.9.49.4 GR12c; checking off keeps today's
    /// continue-on-error behavior, scout hazard H6), which a SORT/MERGE implicit transfer suppresses with
    /// <c>__verbRule</c> (§2023:14.6.13.1.3 GR2). Returns the resume action, -1 when a procedure completed
    /// normally, or -3 when none applied. The declaration is a program class's or class half's member (kb/Work PB6908), or an OO method's local function
    /// (<paramref name="inMethod"/>, kb/Work PB6907). The selection members it calls are the method's local functions where the method declares them
    /// (<see cref="DispatchState.UseMachineryCall"/>).</summary>
    public MethodDecl EmitIoCheckEc(IReadOnlyList<BoundDeclarative> decls, bool inMethod)
    {
        var (b, self) = Machinery();
        using var shell = b.Family(EmitFamily.ProgramShell);
        EmitExpr Param(int index, string name, EmitType type) => b.Load(b.ParamAt(index, name, type));
        EmitExpr File() => Param(0, "__f", Str);
        EmitExpr K(int value) => b.Constant(Int, value);
        var stLocal = b.NewLocal("__st", Str);
        var ecLocal = b.NewLocal("__ec", Str);
        var enLocal = b.NewLocal("__en", Bool);
        var wlLocal = b.NewLocal("__wl", Bool);
        var selLocal = b.NewLocal("__sel", Int);
        EmitExpr St() => b.Load(b.LocalAt(stLocal));
        EmitExpr Ec() => b.Load(b.LocalAt(ecLocal));
        EmitExpr En() => b.Load(b.LocalAt(enLocal));
        EmitExpr Sel() => b.Load(b.LocalAt(selLocal));
        EmitExpr Fatal() => IoStatusClass.Fatal(b, St());
        EmitExpr NotVerbRule() => b.Unary(UnaryOp.Not, Param(8, "__verbRule", Bool));
        EmitStmt ReturnNormal() => b.Return(K(DispatchResult.Normal));
        EmitExpr NoHandlerYet() => b.Binary(BinaryOp.Equal, Sel(), K(DispatchResult.NoHandler));
        EmitExpr Selection(string name) => dispatch.UseMachineryCall(b, self, name, [Str, Str], Int, Ec(), File());
        // the condition's checking bit of a mask (__mask, __locMask) is set: __ec is not null && (mask & ExceptionCatalog.IoBit(__ec)) != 0
        EmitExpr Enabled(int maskIndex, string mask) => b.Logical(LogicalOp.AndAlso, b.IsNull(Ec(), negated: true),
            b.Binary(BinaryOp.NotEqual, b.Binary(BinaryOp.And, Param(maskIndex, mask, Int), b.Call(RuntimeRefs.ExceptionCatalog.IoBit, null, Ec())), K(0)));
        EmitExpr Location(int index, string name) => b.Conditional(b.Load(b.LocalAt(wlLocal)), Param(index, name, Str), b.Constant(Str, null));
        var body = new List<EmitStmt>
        {
            b.LocalDecl(stLocal, b.Call(RuntimeRefs.CobolFile.Status, null, File())),
            // ⛔ THE RAISED NAME COMES FROM THE RUNTIME, NOT FROM THE STATUS ALONE. §2023:9.1.13.1's
            // status→EC correspondence is the DEFAULT and covers every EC-I-O condition reached through a status;
            // §2023:13.18.34.4 GR6b 2 NAMES EC-I-O-LINAGE, for which no status value exists, so the connector
            // carries the name and CobolFile.IoConditionName is the one place the two are combined.
            b.Commented(b.LocalDecl(ecLocal, b.Call(RuntimeRefs.CobolFile.IoConditionName, null, File())), "§2023:9.1.13.1 correspondence, or the rule-named condition"),
            b.LocalDecl(enLocal, Enabled(4, "__mask")),
            // §2023:15.32.3 RV1 / §2023:15.30.3 RV1 are PER-CONDITION: the location operands record only when the RAISED
            // name's own TURN carried WITH LOCATION (__locMask shares __mask's bit positions — kb/Work R06).
            b.LocalDecl(wlLocal, Enabled(5, "__locMask")),
            b.If(En(), b.Block(b.Do(b.Call(RuntimeRefs.ExceptionState.SetIo, null, Ec(), Fatal(), File(), St(), Location(6, "__stmt"), Location(7, "__loc"))))),
        };
        // ⛔ A DELETE FILE THAT WRITES AN ON EXCEPTION PHRASE SELECTS NO OTHER PROCEDURE, WHATEVER ITS STATUS. §2023:9.1.13.1: "If the
        // statement is a DELETE FILE statement with the ON EXCEPTION phrase specified, then the only exception processing statements to
        // be executed are those specified within the ON EXCEPTION phrase." The rule speaks of every value that raises an EC-I-O condition,
        // the successful '05' (EC-I-O-WARNING) included, so it stands above both the successful and the unsuccessful arm: no WHEN and no
        // USE declarative is selected, and a '05' goes on to NOT ON EXCEPTION (§2023:14.9.10.4 GR21 b). The level-3 EC is ALREADY set
        // above (GR20 b), so EXCEPTION-STATUS is current inside either phrase.
        body.Add(b.If(Param(3, "__onExc", Bool), b.Block(ReturnNormal())));
        // A successful completion: '00' raises nothing; '0x' (x≠0) is EC-I-O-WARNING — F3 may select it
        // (no F1: those fire on unsuccessful execution only, §2023:14.9.49.4 GR6). Nonfatal — never terminates.
        // With an exception-checking PERFORM active, a matching WHEN preempts (and ignores) the USE (GR17).
        // §2023:14.9.51.4 GR27 — an end-of-page condition rides a SUCCESSFUL WRITE, and the statement's own
        // END-OF-PAGE phrase takes it: b) transfers to the phrase, and c)/d) (the exception-checking
        // PERFORM's WHEN, the USE declarative) apply only "If the END-OF-PAGE phrase is not specified".
        // The condition is still SET above (a)), so EXCEPTION-STATUS names it inside the phrase. __atEnd
        // carries the statement's own condition phrase — AT END on a READ, END-OF-PAGE on a WRITE; no
        // statement has both.
        var warning = b.NewLocal("__w", Int);
        bool f3Dispatch = decls.Any(d => d.EcEntries is not null);
        EmitStmt SelectWarning() =>
            ctx.Element.UnitHasF3Perform
                ? b.Commented(b.LocalDecl(warning, Selection("__EcPerform")), "GR17 — a matching WHEN preempts USE; warning is nonfatal")
                : !f3Dispatch ? b.LocalDecl(warning, K(DispatchResult.NoHandler))
                : b.LocalDecl(warning, Selection("__EcDispatch"));
        body.Add(b.If(b.Logical(LogicalOp.OrElse, b.Binary(BinaryOp.Equal, b.Call(RuntimeRefs.String.get_Length, St()), K(0)), IoStatusClass.Successful(b, St())), b.Block(
            b.If(b.Unary(UnaryOp.Not, En()), b.Block(ReturnNormal())),
            b.Commented(b.If(b.Logical(LogicalOp.AndAlso, Param(1, "__atEnd", Bool), b.Call(RuntimeRefs.ExceptionCatalog.IsEndOfPage, null, Ec())), b.Block(ReturnNormal())),
                "GR27 b) — the END-OF-PAGE phrase takes it"),
            SelectWarning(),
            b.Commented(b.Return(b.Call(RuntimeRefs.ExceptionState.HandledWarning, null, b.Load(b.LocalAt(warning)))), "handled → §2023:14.6.13.1.4 GR2/GR3: no NOT phrase"))));
        body.Add(b.Commented(b.If(b.Logical(LogicalOp.AndAlso, Param(1, "__atEnd", Bool), IoStatusClass.AtEnd(b, St())), b.Block(ReturnNormal())),
            "the statement's AT END phrase covers the family (§2023:9.1.13.1)"));
        body.Add(b.Commented(b.If(b.Logical(LogicalOp.AndAlso, Param(2, "__invKey", Bool), IoStatusClass.InvalidKey(b, St())), b.Block(ReturnNormal())),
            "the statement's INVALID KEY phrase covers its family (§2023:9.1.13.1)"));
        body.Add(b.LocalDecl(selLocal, K(DispatchResult.NoHandler)));
        // The F1 file/open-mode + F3 USE declarative tiers (§2023:14.9.49.4 GR3a–g/GR4b) — byte-identical to a pre-F3
        // build. With an exception-checking PERFORM active they run ONLY when no WHEN matched (GR17: a matching
        // WHEN ignores the USE); the frame is consulted FIRST, above these tiers.
        // The F1 file-name and open-mode tiers come from the ONE UseTierEmitter that __IoCheck and
        // __RunGlobalUse also use, so the EC-model arm cannot drift from the plain one. `__sel == -3` is
        // this arm's OWN precondition (nothing selected yet), never an edition condition: both tiers are
        // edition-invariant, and the determination is written on UseTierEmitter.
        List<EmitStmt> UseTiers()
        {
            var tiers = new List<EmitStmt>(UseTierEmitter.EmitScopeTiers(b, decls, File, self,
                i => [b.Do(b.Store(b.LocalAt(selLocal), dispatch.RunUseNode(b, self, i, decls[i].Range, returnsAction: true)))],
                NoHandlerYet));
            if (f3Dispatch)
            {
                // F3 tiers behind F1 (GR3c–g), inside the trace's selection scope
                EmitStmt select = b.Do(b.Store(b.LocalAt(selLocal), Selection("__EcDispatch")));
                tiers.Add(b.Commented(b.If(b.Logical(LogicalOp.AndAlso, NoHandlerYet(), En()), UseTierEmitter.SelectionScope(b, File(), [select])),
                    "F3 tiers behind F1 (GR3c–g), inside the trace's selection scope (PB6883)"));
            }
            if (ctx.Element.OuterGlobalUse)
            {
                var walk = OutwardWalk(b, self, File(), inMethod);
                tiers.Add(b.Commented(b.If(b.Logical(LogicalOp.AndAlso, NoHandlerYet(), walk), b.Block(b.Do(b.Store(b.LocalAt(selLocal), K(DispatchResult.Normal))))),
                    "outward GLOBAL walk (GR4b)"));
            }
            return tiers;
        }
        if (ctx.Element.UnitHasF3Perform)
        {
            // GR17 — a matching WHEN preempts the USE declaratives; a condition whose checking is not enabled is not raised (§2023:14.6.13.1.1), so no WHEN sees it
            body.Add(b.Do(b.Store(b.LocalAt(selLocal), b.Conditional(En(), b.Call(RuntimeRefs.ExceptionState.RunTopFrame, null, Ec(), File()), K(DispatchResult.NoHandler)))));
            body.Add(b.Commented(b.If(NoHandlerYet(), b.Block([.. UseTiers()])), "no WHEN matched → the USE tiers"));
        }
        else body.AddRange(UseTiers());
        body.Add(b.Commented(b.If(b.Call(RuntimeRefs.DispatchResult.SuppressesFatal, null, Sel()), b.Block(b.Return(Sel()))), "RESUME redirected/suppressed (§2023:14.9.33)"));
        // §2023:14.6.13.1.3 GR3 sends a fatal EC-I-O condition on to "the following rules", so 6)'s automatic propagation
        // applies here exactly as at EmitSelection: no procedure qualified (NoHandler) under >>PROPAGATE ON.
        if (ctx.Element.Propagation is { } propagation)
        {
            var unhandled = b.Logical(LogicalOp.AndAlso, b.Logical(LogicalOp.AndAlso, b.Logical(LogicalOp.AndAlso, NoHandlerYet(), En()), NotVerbRule()), Fatal());
            EmitExpr staged = b.Call(RuntimeRefs.ExceptionState.StageAutomaticPropagation, null, Ec());
            EmitStmt propagate = propagation.InMethod
                ? b.If(staged, b.Block(b.Throw(b.New(RuntimeRefs.MethodReturn.New))))
                : b.If(b.Logical(LogicalOp.AndAlso, b.Load(b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, DispatchState.AsCalledField, Bool, false))), staged),
                    b.Block(b.Throw(b.New(RuntimeRefs.ProgramReturn.New))));
            body.Add(b.Commented(b.If(unhandled, b.Block(propagate)), "automatic propagation (§2023:14.6.13.1.3 GR6)"));
        }
        // ⛔ §2023:14.6.13.1.3 GR2 PRECEDES 5) and 7): "If the executed statement is a MERGE or SORT statement, then
        // the rules for those statements apply." A SORT/MERGE implicit transfer passes __verbRule, and the fatal
        // disposition is then the verb's own (SortTransferEmitter.EmitDisposition — terminate the statement,
        // bypass the file, or continue), never the run-unit termination below.
        var stmt = Param(6, "__stmt", Str);
        var detail = b.Concat(b.Constant(Str, "I-O status "), St(), b.Constant(Str, " on "), File(),
            b.Conditional(b.IsNull(stmt), b.Constant(Str, ""), b.Concat(b.Constant(Str, " ("), Param(6, "__stmt", Str), b.Constant(Str, ")"))));
        var fatal = b.ObjectInit(b.New(RuntimeRefs.CobolFatalException.New, Ec(), detail), b.PropertyInit(RuntimeRefs.CobolFatalException.Dispatched, b.Constant(Bool, true)));
        body.Add(b.If(b.Logical(LogicalOp.AndAlso, b.Logical(LogicalOp.AndAlso, En(), NotVerbRule()), Fatal()),
            b.Block(b.Commented(b.Throw(fatal), "§2023:9.1.13.1 fatal classes; §2023:14.6.13.1.3 GR5/#7 (dispatched above)"))));
        // Normal = a qualifying procedure ran and completed normally; NoHandler = none qualified (HookNoProcedure). The two
        // are the same to every explicit I-O statement (both fall through) but not to the SORT/MERGE implicit
        // transfers, whose rules turn on "an applicable USE procedure that completes normally" (§2023:14.9.24.4
        // GR7 a), GR12 a)/b)).
        body.Add(b.Return(Sel()));
        var block = b.Block([.. body]);
        ImmutableArray<ParameterDecl> parameters =
        [
            Parameter("__f", Str), Parameter("__atEnd", Bool), Parameter("__invKey", Bool), Parameter("__onExc", Bool), Parameter("__mask", Int), Parameter("__locMask", Int),
            Parameter("__stmt", Str, Nullability.Nullable), Parameter("__loc", Str, Nullability.Nullable), Parameter("__verbRule", Bool, defaultValue: b.Constant(Bool, false)),
        ];
        ParameterDecl Parameter(string name, EmitType type, Nullability nullability = Nullability.Oblivious, Constant? defaultValue = null) =>
            b.Stamp(new ParameterDecl(name, type, nullability, defaultValue));
        return Declared(b, "__IoCheckEc", parameters, Int, block);
    }

    /// <summary>Generate <c>__EcPerform</c>, the raise-site funnel of the exception-checking (Format-3) PERFORM (ISO §2023:14.9.28.4 GR17: a matching WHEN preempts the USE declaratives),
    /// emitted ONLY for a unit that contains an F3 PERFORM (<see cref="ElementEmissionScope.UnitHasF3Perform"/>). It consults the ambient F3-frame stack first (GR17: a matching WHEN
    /// preempts, and ignores, the USE declaratives) and falls to <c>__EcDispatch</c> (or the no-declarative <c>NoHandler</c>) only when no frame handled the condition. ALWAYS a class
    /// member: it reaches a handler only through <see cref="ExceptionEngine.RunTopFrame"/> → the frame's Matcher (never <c>__RunF3</c> directly), so it is class-callable even when the F3
    /// PERFORM (and hence <c>__RunF3</c>/<c>__RunUse</c>) is METHOD-LOCAL (an OO method's F3 PERFORM, design SSOT §9.10). Emitted once per program (the interceptor) and once per class that has
    /// any method-F3 (<see cref="ClassUnitEmitter"/>, gated on <c>bound.Ec.HasF3Perform</c>). The declaration is a program class's or class half's member, or an OO method's local
    /// function.</summary>
    public MethodDecl EmitEcPerformMember()
    {
        var (b, self) = Machinery();
        using var shell = b.Family(EmitFamily.ProgramShell);
        EmitExpr Ec() => b.Load(b.ParamAt(0, "__ec", Str));
        EmitExpr File() => b.Load(b.ParamAt(1, "__f", Str));
        // __f.Length == 0 ? null : __f
        EmitExpr TopFrame() => b.Call(RuntimeRefs.ExceptionState.RunTopFrame, null, Ec(),
            b.Conditional(b.Binary(BinaryOp.Equal, b.Call(RuntimeRefs.String.get_Length, File()), b.Constant(Int, 0)), b.Constant(Str, null), File()));
        Block block;
        if (ctx.Element.UnitHasF3)
        {
            var found = b.NewLocal("__a", Int);
            EmitExpr Found() => b.Load(b.LocalAt(found));
            // the selector the USE tiers run: this program's own __EcDispatch, or the method's local function
            EmitExpr Dispatch() => dispatch.UseMachineryCall(b, self, "__EcDispatch", [Str, Str], Int, Ec(), File());
            block = b.Block(b.LocalDecl(found, TopFrame()),
                b.Commented(b.Return(b.Conditional(b.Binary(BinaryOp.NotEqual, Found(), b.Constant(Int, DispatchResult.NoHandler)), Found(), Dispatch())),
                    "GR17/18 win over USE; else the USE tiers"));
        }
        else
            block = b.Block(b.Commented(b.Return(TopFrame()), "GR17/18; no USE Format 3: NoHandler is the answer"));
        return Declared(b, "__EcPerform", [b.Stamp(new ParameterDecl("__ec", Str, Nullability.Oblivious, null)), b.Stamp(new ParameterDecl("__f", Str, Nullability.Oblivious, null))],
            Int, block);
    }

    /// <summary>Generate <c>__RunF3</c> (the WHEN handler + WHEN COMMON composer, ISO §2023:14.9.28.4 GR19). SCOPE-PARAMETERIZED: a class MEMBER for a program's F3 PERFORM, a method-LOCAL
    /// function for an OO method's F3 PERFORM (design SSOT §9.10 — it calls <c>__RunUse</c>, which calls the method-local <c>__MDispatch</c>). Its sole caller is the frame Matcher, emitted inline
    /// where the F3 PERFORM statement is (so a method-local <c>__RunF3</c> is in scope). ONE return path for imp-2 AND imp-3: GR17 and GR19 hand control to GR20, and so does GR18 (its second
    /// sentence, whose cross-reference to the RAISE clause is the standard's misprint for GR20, which names "General rules 17, 18, and 19"; docs/CONFORMANCE.md §3) - the composer returns
    /// <c>Normal</c> and the raise site's guard continues after the raiser (nonfatal) or terminates (fatal), whichever handler ran. The declaration is a program class's member or an OO
    /// method's local function.</summary>
    private MethodDecl EmitRunF3()
    {
        var (b, self) = Machinery();
        using var shell = b.Family(EmitFamily.ProgramShell);
        string[] names = ["__u", "__pc", "__cu", "__cpc"];
        EmitExpr P(int index) => b.Load(b.ParamAt(index, names[index], Int));
        // __RunUse(unit, pc, pc): a single-pc synthetic handler range, through this program's __RunUse or the method's local function
        EmitExpr RunUse(int unit, int pc) => dispatch.UseMachineryCall(b, self, "__RunUse", [Int, Int, Int], Int, P(unit), P(pc), P(pc));
        // §2023:14.9.28.4 GR14: "An implicit PUSH ALL followed by TURN OFF ALL is assumed at the end of imperative-statement-1" — so imp-2/3/4 run with NO exception checking enabled
        // (§2023:14.6.13.1.1: "if checking for an exception that occurs is not enabled, no exception condition is raised"). It has to be done at runtime, and not only by binding the handler
        // bodies under a disabled TurnState: the ambient gates are set by the guard around the RAISING statement, and this composer is called from inside that guard. It is done by __RunUse,
        // which opens the all-off checking scope for EVERY procedure it runs: a second push here would be a second realization of the same window.
        var action = b.NewLocal("__a", Int);
        EmitExpr Action() => b.Load(b.LocalAt(action));
        var block = b.Block(
            b.Commented(b.LocalDecl(action, RunUse(0, 1)), "imp-2 / imp-3 (a single-pc synthetic handler range)"),
            b.Commented(b.If(b.Logical(LogicalOp.AndAlso, b.Binary(BinaryOp.Equal, Action(), b.Constant(Int, DispatchResult.Normal)), b.Binary(BinaryOp.GreaterOrEqual, P(3), b.Constant(Int, 0))),
                b.Block(b.Do(b.Store(b.LocalAt(action), RunUse(2, 3))))), "WHEN COMMON (imp-4, GR19); ResumeNext short-circuits"),
            b.Return(Action()));
        return Declared(b, "__RunF3", [.. names.Select(n => b.Stamp(new ParameterDecl(n, Int, Nullability.Oblivious, null)))], Int, block);
    }

    /// <summary>The builder and class of the USE machinery: the unit's tree's (an OO method's local functions are built by its class half's builder and are instance functions of it).</summary>
    private (EmitBuilder Builder, ModuleType Self) Machinery()
    {
        var tree = ctx.RequiredTree("DeclarativeDispatchEmitter: the USE machinery");
        return (tree.Builder, tree.Self);
    }

    /// <summary>A member of the USE machinery as a private method of the unit's class. An OO method declares it as a local function of its body instead
    /// (<see cref="EmitMethodUseMachinery"/>), from this declaration.</summary>
    private static MethodDecl Declared(EmitBuilder b, string name, ImmutableArray<ParameterDecl> parameters, EmitType returns, Block body) =>
        b.Stamp(new MethodDecl(name, parameters, returns, Nullability.Oblivious, false, Visibility.Private, body, []));
}
