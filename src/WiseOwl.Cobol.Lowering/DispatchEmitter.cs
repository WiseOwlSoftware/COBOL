// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Verbs;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering;

using WiseOwl.Cobol.Lowering.Tree;
using static WiseOwl.Cobol.Lowering.ProgramClassRefs;

/// <summary>
/// The PC dispatcher (DESIGN §5; a real collaborator since P7 Step 9n): each paragraph is a
/// <c>case</c> in one <c>Dispatch</c> method; control is by pc value (GO TO sets pc; fall-through is pc+1; an
/// out-of-line PERFORM is a recursive bounded <c>Dispatch(start, end)</c>). STOP RUN unwinds all frames via
/// <c>StopRun</c>, caught at <c>Main</c>. This realizes the legacy's proven return-address / exit-bounded
/// dispatch (DEVLOG 259–260) in idiomatic C#. Parameterized over program AND class units — the
/// <c>__MDispatch</c> swap rides <see cref="DispatchState.DispatchName"/> (the OO emit-into-a-type reuse).
/// <para>⛔ THE DISPATCHER IS EMIT-TREE NODES (kb/Work PB6906, plan r2 section 4.2 P2 step 4): its constant, the debugging fields (<see cref="DebugRunnerEmitter.Fields"/>), <c>__Activate</c>, the USE machinery
/// (<see cref="DeclarativeDispatchEmitter.EmitUseMachinery"/>), the debug runners (<see cref="DebugRunnerEmitter.Runner"/>) and the dispatch method (a <see cref="While"/> over a <see cref="Switch"/> of one section per paragraph, the
/// transfer <see cref="Label"/> after it) are declarations of the program class, and each paragraph body is the statements its emitters return, standing in its section
/// between the dispatcher's own nodes.</para>
/// </summary>
internal sealed class DispatchEmitter(EmitContext ctx, DispatchState dispatchState, ProgramClassRefs classRefs, DebugRunnerEmitter debugRunner,
    ReportSectionEmitter reportSection, ScreenSectionEmitter screenSection, SequentialIoEmitter seqIo, KeyedIoEmitter keyedIo,
    DeclarativeDispatchEmitter declaratives, IStatementSink statements, TransactionEmitter transactions, CommunicationEmitter communication)
{
    /// <summary>The single program-counter dispatcher of a program class, its declarations in order: the constant <c>__N</c>, the ALTER and segment state and the report
    /// engines, the <c>__Activate</c> entry (file registration at first activation — the IC114A lesson), the USE machinery when declared, and the instance <c>__Dispatch</c>
    /// over the full paragraph range. Every producer returns its nodes.</summary>
    public ImmutableArray<EmitMember> EmitDispatcher(BoundProgram bound)
    {
        var members = ImmutableArray.CreateBuilder<EmitMember>();
        int n = bound.Paragraphs.Count;
        var tree = ctx.Tree!;
        var b = tree.Builder;
        var self = tree.Self;
        using var shell = b.Family(EmitFamily.ProgramShell);
        // The dispatcher internals use a `__` prefix — COBOL data-names cannot contain a double underscore — so they
        // never collide with a program's fields (e.g. a COBOL `01 N` and the paragraph count `__N`).
        members.Add(b.Stamp(new ConstDecl("__N", Visibility.Private, b.Constant(Int, n))));
        members.AddRange(AlterSwitchEmitter.Fields(bound, b));   // the per-altered-paragraph mutable GO TO target fields (control-flow design D4)
        members.AddRange(AlterSwitchEmitter.SegmentState(bound, b, self, out bool segmentEntry));   // an independent segment's initial state (§1985:XVI.1.4.3)
        dispatchState.SegmentEntry = segmentEntry;
        members.AddRange(reportSection.EmitReportMembers());   // per-report engine fields, presence probes and line compose methods
        members.AddRange(screenSection.EmitScreenMembers());   // per screen record its engine field and the methods the engine calls back (Verbs/ScreenSectionEmitter.cs)
        if (ctx.Element.DebugActive) members.AddRange(debugRunner.Fields(bound, b));
        members.Add(Activate());
        // The machinery also emits for a declarative-FREE program whose statements carry enabled EC-I-O checking
        // (__IoCheckEc needs no declaratives to bridge status→EC and apply the fatal default) — gated so an
        // EC-free program's source is unchanged.
        if (ctx.Element.UseDecls || bound.Ec is { HasIoChecked: true } || bound.Ec is { HasF3Perform: true })
            members.AddRange(declaratives.EmitUseMachinery(bound.Declaratives ?? [], bound.F3HandlerBasePc is int hb0 ? bound.Paragraphs.Count - hb0 : 0,
                bound.Ec is { HasIoChecked: true }, bound.Ec is { HasF3Perform: true }));   // an F3 PERFORM needs __RunUse/__EcPerform even with no USE declaratives (§2023:14.9.28)
        if (ctx.Element.DebugActive) members.AddRange(debugRunner.Runner(b, self));
        if (n == 0) return members.ToImmutable();   // nothing to dispatch: the activation has a prologue alone
        // The source element's paragraphs are [0..LastElementPc]; the unit's appended Format-3 handler pc-ranges
        // (above them, entered only through __RunUse) are the second case set.
        int last = LastElementPc(bound);
        var parameters = ImmutableArray.CreateBuilder<ParameterDecl>();
        parameters.AddRange(Param(b, "__startPc", Int), Param(b, "__exitPc", Int), Param(b, DispatchState.DirectParam, Bool, b.Constant(Bool, false)));
        if (dispatchState.SegmentEntry) parameters.Add(Param(b, "__lastUsed", Bool, b.Constant(Bool, false)));   // __lastUsed: an implicit entry (§1985:XVI.1.4.3)
        members.Add(b.Stamp(new MethodDecl("__Dispatch", parameters.ToImmutable(), Int, Nullability.Oblivious, false, Visibility.Private,
            EmitDispatchMethod(bound, null, 0, last, inMethod: false, last + 1, bound.Paragraphs.Count - 1), [])));
        return members.ToImmutable();

        // The program's __Activate: the activation's prologue, then the top-level run of the source element's paragraphs.
        MethodDecl Activate()
        {
            var body = new List<EmitStmt>();
            if (ctx.Data.Configuration.Classification is { } cls)
            {
                // ISO §2023:12.3.6.4 GR8 / §2023:14.6.6 GR2 — the classification is established at the module's activation (ObjectComputerEmit).
                body.Add(ObjectComputerEmit.ClassificationPrologue(b, self, cls));
            }
            // Register this program's SELECTed files at FIRST ACTIVATION (the IC114A lesson: connectors
            // belong to the program's entry, not the run-unit Main; a fresh instance after CANCEL / an
            // INITIAL activation re-registers — ISO §2023:14.6.2.3.2). For a UnitStaticWs unit the guard is
            // in the unit's static storage (StaticStorage) — one registration per run unit, §2023:14.6.2.3.3 last-used across recursive activations,
            // false again only on the initial-state cases. Run-unit CloseAll
            // lives in the runtime RunMain boundary.
            if (ctx.Data.Files.Declared.Count > 0)
            {
                // ⛔ ONE GUARD PER SCOPE:
                // connector REGISTRATION is run-unit-scoped for a UnitStaticWs unit (the flag is in the static storage
                // there); report-engine CONSTRUCTION assigns per-INSTANCE fields and takes its own instance
                // guard below, and the engine reads the report's state where the connector is. There is no THIRD thing to guard: the LINAGE operand values and the
                // ASSIGN … USING association are arguments of the OPEN/WRITE statements that read them, so
                // nothing per-activation is installed on a connector at all.
                var registered = ctx.Data.UnitStaticWs ? StaticStorage.Member(b, self, MemberNames.FilesRegisteredField, Bool) : Field(b, self, MemberNames.FilesRegisteredField, Bool);
                var register = new List<EmitStmt> { Set(b, registered, b.Constant(Bool, true)) };
                register.AddRange(seqIo.Registration.FileRegistration(keyedIo));   // the file connectors' registrations (FilesAndDeclaratives)
                body.Add(b.If(b.Unary(UnaryOp.Not, b.Load(registered)), b.Block([.. register])));
                // Report engines construct AFTER the registration block (hazard: the report FD must be
                // registered before the engine's first write — REPORT_WRITER_DESIGN §4; ordering
                // holds on every path: a skipped registration block means an EARLIER activation registered).
                if (ctx.Data.Reports.Declared.Count > 0)
                {
                    var constructed = Field(b, self, "__reportsConstructed", Bool);
                    var construct = new List<EmitStmt> { Set(b, constructed, b.Constant(Bool, true)) };
                    construct.AddRange(reportSection.EmitReportConstruction());
                    body.Add(b.If(b.Unary(UnaryOp.Not, b.Load(constructed)), b.Block([.. construct])));
                }
            }
            // The screen engines of an instance are constructed once, at its first activation. Their attribute settings live as long as the unit's static data
            // (§2023:8.6.4): with the instance, or in the static storage of a unit that has one (StaticStorage), which a CANCEL returns to the initial state.
            if (ctx.Data.Screens.Declared.Count > 0)
            {
                var constructed = Field(b, self, "__screensConstructed", Bool);
                var construct = new List<EmitStmt> { Set(b, constructed, b.Constant(Bool, true)) };
                construct.AddRange(screenSection.EmitScreenConstruction());
                body.Add(b.If(b.Unary(UnaryOp.Not, b.Load(constructed)), b.Block([.. construct])));
            }
            // The APPLY COMMIT clause becomes active with its element (ISO §2023:12.4.6.3.4 GR5) — after the
            // registration, because commit control sets the connector's registered posture (TransactionCoordinator.RegisterCommitControl).
            // ISO/IEC 1989:2002 A.1.2.3 GR6, GR28: the communication facility's, before the first procedure division statement.
            body.AddRange(transactions.EmitActivation());
            body.AddRange(communication.EmitActivation());
            // Execution begins at the first NONdeclarative procedure (ISO §2023:14.2.3 GR1) — declarative sections
            // occupy the pcs below EntryPc, entered only via __RunUse or an explicit PERFORM (ISO §2023:14.9.49.3 SR4 —
            // no other statement may reference them from outside their section).
            // X3.23-1985: the FIRST execution of the first nondeclarative procedure is DEBUG-CONTENTS "START PROGRAM".
            // A later CALL of an instance in its last-used state is not the first execution of that procedure: its entry is a
            // transfer of control with no causing statement of this program, so DEBUG-CONTENTS stays spaces (GR11) and DEBUG-LINE
            // names no statement. A fresh instance (first CALL, after a CANCEL, an INITIAL program) starts again.
            if (ctx.Element.DebugActive)
            {
                var started = Field(b, self, DebugRunnerEmitter.DebugStartedField, Bool);
                var cause = RuntimeRefs.Types.DebugCause;
                body.Add(b.If(b.Unary(UnaryOp.Not, b.Load(started)),
                    b.Block([Set(b, started, b.Constant(Bool, true)), .. dispatchState.DebugCauseNodes(ctx.Element, b, self, "StartProgram")]),
                    b.Block(
                        Set(b, Field(b, self, DispatchState.DebugCauseField, cause), b.Constant(cause, (int)DebugCause.Transfer)),
                        Set(b, Field(b, self, DispatchState.DebugFromField, Int), b.Constant(Int, DispatchState.NoDebugSource)),
                        Set(b, Field(b, self, DispatchState.DebugLineField, Int), b.Constant(Int, -1)),
                        Set(b, Field(b, self, DispatchState.DebugInSectionField, Bool), b.Constant(Bool, false)))));
            }
            // A source element with no procedure has no statement to begin with (§2023:14.2.3 GR1), so its activation ends here.
            if (n == 0) return b.Stamp(new MethodDecl("__Activate", [], Void, Nullability.Oblivious, false, Visibility.Public, b.Block([.. body]), []));
            // The top-level run is bounded at the source element's LAST paragraph (the last MAIN paragraph,
            // F3HandlerBasePc − 1, when the unit has appended Format-3 handler pc-ranges above it): its completion is
            // the activation's own return, taken by the at-exit test, so this one call never reaches the dispatcher's
            // implicit-GOBACK arm (§2023:14.6.3) and never runs into the synthetic handlers. Every bounded
            // __RunUse / out-of-line PERFORM passes its own exit pc. GOBACK (an implicit one too, §2023:14.6.3) / a called program's EXIT PROGRAM
            // returns to the activator here (ISO §2023:14.9.18.4 GR2/GR3; §2023:14.9.14.4 GR3).
            var args = ImmutableArray.CreateBuilder<EmitExpr>();
            args.AddRange(b.Constant(Int, bound.EntryPc), b.Constant(Int, LastElementPc(bound)), b.Constant(Bool, true));
            if (dispatchState.SegmentEntry) args.Add(b.Constant(Bool, false));
            body.Add(b.Try(b.Block(b.Do(b.Call(classRefs.DispatchMethod(self), This(b, self), args.ToImmutable()))),
                [b.Catch(RuntimeRefs.Types.ProgramReturn, null, null, b.Block())]));
            return b.Stamp(new MethodDecl("__Activate", [], Void, Nullability.Oblivious, false, Visibility.Public, b.Block([.. body]), []));
        }
    }

    /// <summary>The pc of a program's or function's LAST paragraph — the end of its source element's procedure
    /// division, below any appended Format-3 handler pc-range (−1 for a unit with no paragraphs).</summary>
    private static int LastElementPc(BoundProgram bound) => (bound.F3HandlerBasePc ?? bound.Paragraphs.Count) - 1;

    // The dispatch-method NAME the statement emitters call for a bounded range is DispatchState.DispatchName
    // (Step 9b — see EmitterState.cs for the __Dispatch / __MDispatch contract).

    /// <summary>The segment-number of the paragraph <paramref name="pc"/>, <c>__SegOf[pc]</c>: an element of the independent segment table, AlterSwitchEmitter's static
    /// <c>ReadOnlySpan&lt;byte&gt; __SegOf</c> property (§1985:XVI.3.2.4 GR1), read by the span's indexer on the address of the temporary that holds the property's value
    /// (<see cref="ValuePlace"/>, kb/Work PB6907), as an <c>int</c>. The widening is explicit where C# would not apply it (rule B2), <paramref name="implicitly"/> where it
    /// would (the value of a store).</summary>
    private static EmitExpr SegmentOf(EmitBuilder b, ModuleType self, EmitExpr pc, bool implicitly)
    {
        var segment = new PrimitiveType(Primitive.Byte);
        var table = new GenericInstance(RuntimeRefs.Types.ReadOnlySpan_1, [segment]);
        var getter = new MethodRef(self, "get___SegOf", [], table, true, 0, MethodRole.Getter, [], false);
        var element = b.Call(RuntimeRefs.ReadOnlySpan_1.get_Item.On(segment), b.AddressOf(b.ValueAt(b.Call(getter, null)), EmitRefKind.In), pc);
        return b.Convert(b.Load(b.DerefAt(element)), Int, ConversionKind.NumericWiden, isImplicit: implicitly);
    }

    /// <summary>One dispatch-method body over the pc slice [<paramref name="fromPc"/>..<paramref name="toPc"/>] — SHARED by program classes (<see cref="EmitDispatcher"/>:
    /// the program's paragraphs as the instance <c>__Dispatch</c>, <paramref name="inMethod"/> false) and COBOL classes (<c>OoEmitMethod</c>: an OO method's slice of the
    /// class's ONE pc space, a pc outside it hits <c>default:</c> and exits). <paramref name="toPc"/> is the LAST paragraph of the source element, past which the
    /// §2023:14.6.3 implicit GOBACK executes (<paramref name="inMethod"/> picks the method's return signal); [<paramref name="handlerFromPc"/>..<paramref name="handlerToPc"/>]
    /// is the element's appended Format-3 handler pc-range. A method's dispatcher is the body of the LOCAL FUNCTION <c>__MDispatch</c> of the emitted method (kb/Work PB6907),
    /// built with the method's builder <paramref name="method"/>, whose body declares it (<c>MethodEmitter</c>); a program's is the body of its declared <c>__Dispatch</c>.
    /// <para>Each sentence is the nodes its statement list returns (<see cref="IStatementSink.EmitStatementList"/>).</para></summary>
    public Block EmitDispatchMethod(BoundProgram bound, EmitBuilder? method, int fromPc, int toPc, bool inMethod, int handlerFromPc = 0, int handlerToPc = -1,
        LocalFunction? dispatchFunction = null)
    {
        if (inMethod != method is not null)
            throw new InvalidOperationException("internal: a method's dispatcher is built with the method's builder, and a program's __Dispatch with the program's tree");
        // an OO method's dispatcher is a local function of the method's body, built with the method's builder (TreeEmission)
        var b = method ?? ctx.Tree!.Builder;
        var self = inMethod ? null : ctx.Tree!.Self;
        using var shell = b.Family(EmitFamily.ProgramShell);
        // Each dispatch method owns its transfer label: a `goto` may not leave the C# member it is written in, and
        // an OO method's __MDispatch is a LOCAL FUNCTION (design SSOT §9.10), so the program's label is not in
        // scope there. Save/restore keeps a nested emission (a class unit emitted while a program is open) honest.
        // §1985:XVI.1.4.3: a call returns control to the caller's segment in its LAST-USED state, so the
        // caller's __seg is restored however the call ends, and every pc entered from another segment enters that segment.
        bool segmentEntry = dispatchState.SegmentEntry && !inMethod;
        int count = bound.Paragraphs.Count;   // the class's __N in a method: one pc space
        var pc = b.NewLocal("__pc", Int);
        var atExit = b.NewLocal("__atExit", Bool);
        var savedXfer = dispatchState.BeginTransferScope(ctx.Element.DispatchName == "__Dispatch" ? "__xfer" : "__mxfer", b, pc, atExit, dispatchFunction);
        EmitExpr Pc() => b.Load(b.LocalAt(pc));
        EmitExpr ExitPc() => b.Load(b.ParamAt(1, "__exitPc", Int));

        SwitchSection Case(int i)
        {
            dispatchState.CurrentPc = i;
            string paraName = bound.Paragraphs[i].CobolName;   // "" for the paragraph-name-OMITTED paragraph (§2023:14.4.3)
            // An appended Format-3 handler pc-range (imp-2/3/4): mark the case and the region, so a statement in its
            // body that leaves the phrase throws HandlerExitSignal to the owning PERFORM boundary (§2023:14.9.14.4 GR4, GR6,
            // GR7), not a dispatcher break. Owner = F3HandlerOwners[i − base] (the PerformId).
            int? owner = bound.F3HandlerBasePc is int hb && i >= hb ? bound.F3HandlerOwners![i - hb] : null;
            dispatchState.HandlerOwner = owner;
            var f3saved = owner is { } performId ? dispatchState.SetF3Region(F3Region.Handler, performId) : default;
            var body = new List<EmitStmt>();
            // X3.23-1985 USE FOR DEBUGGING (VCR Table 7 row 7.17): a debug SUBJECT procedure fires
            // its debugging declarative just BEFORE its own body — populate DEBUG-ITEM from the
            // transfer cause (__dbgCause, set by whatever transferred control here) and run the
            // section over its bounded pc range.
            // One procedure-name is one trigger (§1985:XV.3.2.4 GR3a): a section subject and the paragraph subject
            // of its first paragraph are two, the section first, each under its own name.
            if (ctx.Element.DebugActive)
                foreach (var subj in ctx.Element.DebugByPc[i].OrderByDescending(s => s.IsSection))
                    body.Add(b.Do(b.Call(DebugRunnerEmitter.RunDebug(self!), This(b, self!),
                        b.Constant(Str, subj.SubjectName), b.Constant(Int, subj.SourceLine), b.Constant(Int, subj.SectionStartPc), b.Constant(Int, subj.SectionEndPc),
                        b.Constant(Int, subj.IsSection ? subj.SubjectPc : 0), b.Constant(Int, subj.IsSection ? subj.SubjectEndPc : -1))));
            bool terminated = EmitParagraphBody(bound.Paragraphs[i], i, body);
            if (!terminated)
            {
                // Sequential fall-through into pc+1 is DEBUG-CONTENTS "FALL THROUGH"; DEBUG-LINE is
                // this paragraph's LAST statement (the causing statement that fell through, DB101A
                // FALL-THROUGH-TEST :403-407).
                body.AddRange(dispatchState.DebugCauseNodes(ctx.Element, b, self, "FallThrough", bound.Paragraphs[i].SourceLine));
                body.Add(Set(b, b.LocalAt(pc), b.Constant(Int, i + 1)));   // the section completes: control leaves the switch
            }
            if (owner is not null) dispatchState.RestoreF3Region(f3saved);
            dispatchState.HandlerOwner = null;
            string caption = bound.Paragraphs[i].EndsSection ? "(the unnamed empty paragraph at the end of the section, ISO §2023:14.9.14.4 GR7)"
                : paraName.Length == 0 ? "(sentences without a paragraph-name)" : paraName;
            body[0] = b.Commented(body[0], caption, CommentPlacement.OwnLine);
            return b.Section([i], b.Block([.. body]));
        }

        var sections = ImmutableArray.CreateBuilder<SwitchSection>();
        for (int i = fromPc; i <= toPc; i++) sections.Add(Case(i));
        // The element's Format-3 handler pc-ranges (design SSOT §9.10) — the second case set, appended above
        // the paragraphs (a program's directly after its last paragraph; a method's above the whole class pc
        // space, so outside [EntryPc..EndPc]); entered ONLY via the (method-local) __RunUse(id, hpc, hpc),
        // never by running off the element's last paragraph (the implicit GOBACK below).
        for (int i = handlerFromPc; i <= handlerToPc; i++) sections.Add(Case(i));

        var loop = new List<EmitStmt>();
        if (segmentEntry)
        {
            // control enters another segment (§1985:XVI.1.4.3): `if (__SegOf[__pc] != __seg) __EnterSegment(__SegOf[__pc]);`
            var enter = new MethodRef(self!, "__EnterSegment", [Int], new PrimitiveType(Primitive.Void), false, 0);
            loop.Add(b.If(b.Binary(BinaryOp.NotEqual, SegmentOf(b, self!, Pc(), implicitly: false), b.Load(Field(b, self!, "__seg", Int))),
                b.Block(b.Do(b.Call(enter, b.Load(b.ThisAt(self!)), SegmentOf(b, self!, Pc(), implicitly: false))))));
        }
        loop.Add(b.Commented(b.LocalDecl(atExit, b.Binary(BinaryOp.Equal, Pc(), ExitPc())) with { HeldAcrossStatements = true }, "captured before the body overwrites __pc"));
        loop.Add(b.Switch(Pc(), sections.ToImmutable(), b.Block(Set(b, b.LocalAt(pc), b.Constant(Int, count)))));
        // The ONE dispatcher exit: every statement that transfers control out of a
        // paragraph body sets __pc and jumps HERE, so no lowered C# container (an inline PERFORM's loop,
        // a GO TO … DEPENDING switch) can capture the jump the way a bare `break` was captured, and the
        // paragraph's fall-through epilogue — which is BEFORE this label, inside the case — cannot
        // overwrite a target the statement set. Planted only when a transfer was rendered, so a
        // transfer-free unit's generated source is unchanged.
        if (dispatchState.TransferUsed)
            loop.Add(b.Commented(b.Label(dispatchState.Frame.TransferTarget),
                "a transfer of control out of a paragraph (ISO §2023:14.9.14.4 GR6/GR7, §2023:14.9.17.4, §2023:14.9.19.4 GR4/GR6, §2023:14.9.33.4 GR3)"));
        // a named THRU exit paragraph COMPLETED (an explicit GO TO cleared __atExit — §2023:14.6.3 rule 1)
        loop.Add(b.If(b.Logical(LogicalOp.AndAlso, b.Load(b.LocalAt(atExit)), b.Binary(BinaryOp.Equal, Pc(), b.Binary(BinaryOp.Add, ExitPc(), b.Constant(Int, 1)))),
            b.Block(b.Return(Pc()))));
        // ⛔ CONTROL THAT RUNS PAST THE ELEMENT'S LAST PARAGRAPH WITHOUT COMPLETING THIS CALL'S RANGE EXECUTES
        // THE IMPLICIT GOBACK. §2023:14.6.3: "There is also no next executable statement after the
        // last statement in a source element when the procedure in which it appears is not being executed under
        // the control of some other COBOL statement … an implicit GOBACK statement without any optional phrases
        // is executed." A nested call (an out-of-line PERFORM, a SORT/MERGE procedure, a __RunUse) whose range
        // a GO TO left, or whose THRU exit lies before its start (§2023:14.9.28.4 GR6), arrives here without the
        // at-exit return above: returning __pc would read as its range COMPLETING and resume after the
        // performing statement, although the return mechanism (§2023:14.9.28.4 GR5b) was never reached. It leaves
        // by the element's return to its activator instead (DispatchState.ReturnToActivatorNodes), the path an explicit
        // GOBACK takes, which leaves every nested frame to the activation entry. Fall-through, EXIT PARAGRAPH /
        // SECTION and NEXT SENTENCE all arrive here, so the test sits after the transfer label, not in the
        // paragraph epilogue. The activation's own call is bounded at the last paragraph, so its fall-off
        // returns above and never reaches it.
        loop.Add(b.If(b.Binary(BinaryOp.Equal, Pc(), b.Constant(Int, toPc + 1)),
            b.Block(dispatchState.ReturnToActivatorNodes(b, "the implicit GOBACK past the source element's last paragraph (ISO §2023:14.6.3)", inMethod))));

        var unsigned = new PrimitiveType(Primitive.UInt32);
        var run = new List<EmitStmt> { b.Do(b.Call(RuntimeRefs.ActivationStack.RequireForRange, null)), b.LocalDecl(pc, b.Load(b.ParamAt(0, "__startPc", Int))) };
        // An implicit transfer from the control mechanism of an iterative PERFORM (its second and later executions of the
        // range) enters the independent segment in its last-used state: the call starts in the range's own segment, so
        // the loop head below sees no change of segment and resets nothing (§1985:XVI.1.4.3). The segment table stays text, as above.
        if (segmentEntry && ctx.Element.DispatchName == "__Dispatch")
        {
            // `if (__lastUsed && (uint)__pc < (uint)__N) __seg = __SegOf[__pc];`
            var inRange = b.Binary(BinaryOp.Less, b.Convert(Pc(), unsigned, ConversionKind.NumericNarrowUnchecked), b.Constant(unsigned, (uint)count));
            run.Add(b.If(b.Logical(LogicalOp.AndAlso, b.Load(b.ParamAt(3, "__lastUsed", Bool)), inRange),
                b.Block(Set(b, Field(b, self!, "__seg", Int), SegmentOf(b, self!, Pc(), implicitly: true)))));
        }
        run.Add(b.While(b.Binary(BinaryOp.Less, b.Convert(Pc(), unsigned, ConversionKind.NumericNarrowUnchecked), b.Constant(unsigned, (uint)count)), b.Block([.. loop])));
        run.Add(b.Return(Pc()));
        dispatchState.EndTransferScope(savedXfer);
        Block dispatcher;
        if (!segmentEntry) dispatcher = b.Block([.. run]);
        else
        {
            var segment = Field(b, self!, "__seg", Int);
            var ofCaller = b.NewLocal("__segOfCaller", Int);
            dispatcher = b.Block(
                b.LocalDecl(ofCaller, b.Load(segment)),
                b.Try(b.Block([.. run]), [], b.Block(b.Commented(Set(b, segment, b.Load(b.LocalAt(ofCaller))), "the caller's segment, last-used (§1985:XVI.1.4.3)"))));
        }
        return dispatcher;

        // Lower a paragraph body SENTENCE by sentence into body, each sentence the nodes its statement list returns. When the paragraph
        // contains a NEXT SENTENCE anywhere, each inter-sentence boundary gets a label (`__sentP_K:`) — the §2023:14.9.19.4 GR4/GR6 implicit CONTINUE after the
        // separator period; NEXT SENTENCE in the LAST sentence is the paragraph fall-through. Returns whether the body ends by transferring control out of the case.
        bool EmitParagraphBody(BoundParagraph para, int pc, List<EmitStmt> body)
        {
            var sentences = para.Sentences;
            bool needLabels = sentences.Any(ContainsNextSentence);
            bool terminated = false;
            for (int k = 0; k < sentences.Count; k++)
            {
                bool last = k == sentences.Count - 1;
                DispatchState.PendingLabel? label = needLabels && !last ? new DispatchState.PendingLabel(b, $"__sent{pc}_{k}") : null;
                dispatchState.SentenceEnd = label;
                // Unlike intra-sentence dead code, a LABELLED sentence boundary is reachable via NEXT SENTENCE even
                // after an unconditional transfer — so only skip remaining sentences when no labels exist.
                if (terminated && !needLabels) break;
                var sentence = statements.EmitStatementList(sentences[k]);
                terminated = sentence.Transfers;
                body.AddRange(sentence.Statements);
                if (label is not null) body.Add(b.Label(label.Ref));
            }
            dispatchState.SentenceEnd = null;
            return terminated;
        }
    }

    /// <summary>True when a statement list contains a <see cref="BoundNextSentence"/> anywhere — recursing over the
    /// generated <see cref="BoundStatementTree.StatementChildren"/> (PHASE-07 Step 6g), which is the ONE drift-proof
    /// enumeration of every nesting container the binder produces (IF/EVALUATE arms, inline-PERFORM & SEARCH bodies,
    /// READ/keyed/WRITE/CALL/arithmetic phrases), so a new container node is covered automatically. A missed container
    /// would emit a goto with NO label → a loud backend compile failure, never a silent misjump. (Replaces the former
    /// hand-maintained walker, which had missed EVALUATE/CALL/WRITE phrase bodies.)</summary>
    private static bool ContainsNextSentence(IReadOnlyList<BoundStatement> stmts) => stmts.Any(HasNextSentence);

    private static bool HasNextSentence(BoundStatement s) =>
        s is BoundNextSentence || s.StatementChildren().Any(HasNextSentence);
}
