// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Verbs;

namespace WiseOwl.Cobol.Lowering;

using static WiseOwl.Cobol.Lowering.Emit.EmitText;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// The PC dispatcher (DESIGN §5; a real collaborator since P7 Step 9n): each paragraph is a
/// <c>case</c> in one <c>Dispatch</c> method; control is by pc value (GO TO sets pc; fall-through is pc+1; an
/// out-of-line PERFORM is a recursive bounded <c>Dispatch(start, end)</c>). STOP RUN unwinds all frames via
/// <c>StopRun</c>, caught at <c>Main</c>. This realizes the legacy's proven return-address / exit-bounded
/// dispatch (DEVLOG 259–260) in idiomatic C#. Parameterized over program AND class units — the
/// <c>__MDispatch</c> swap rides <see cref="DispatchState.DispatchName"/> (the OO emit-into-a-type reuse).
/// </summary>
internal sealed class DispatchEmitter(EmitContext ctx, DispatchState dispatchState, EcState ecState,
    ReportWriterEmitter reportWriter, SequentialIoEmitter seqIo, KeyedIoEmitter keyedIo,
    EcEmitter ec, IStatementSink statements, TransactionEmitter transactions, CommunicationEmitter communication)
{
    /// <summary>Emit the single program-counter dispatcher for a program class: the <c>__Activate</c> entry
    /// (file registration at first activation — the IC114A lesson), the USE machinery when declared, and the
    /// instance <c>__Dispatch</c> over the full paragraph range.</summary>
    public void EmitDispatcher(BoundProgram bound, CodeWriter w)
    {
        int n = bound.Paragraphs.Count;
        // Hooks are needed for the program's OWN declaratives (GR4a) — or, with none, for the outward GR4b walk
        // to a containing program's GLOBAL declaratives (IC233A: the contained unit has no declaratives, yet its
        // failing OPEN must fire the outer's USE GLOBAL).
        dispatchState.UseDecls = bound.Declaratives is { Count: > 0 } || dispatchState.OuterGlobalUse;
        // Exception-checking (Format-3) PERFORM handler context: the declarative count + the first appended handler
        // pc let ControlFlowEmitter derive each handler's __useActive id (DeclCount + pc − base). Null base ⇒ no F3.
        dispatchState.DeclCount = bound.Declaratives?.Count ?? 0;
        dispatchState.F3HandlerBasePc = bound.F3HandlerBasePc;
        dispatchState.UnitHasResume = bound.Ec?.HasResume ?? false;   // §2023:14.9.33.4 GR2b's PERFORM landing
        // §2023:14.9.18.4 GR6 (kb/Work PB409): the GLOBAL declaratives' __useActive slots, so a GOBACK can ask at run
        // time whether it is executing within one's RANGE. Empty for a program with no USE … GLOBAL, which keeps
        // such a program's generated source byte-identical.
        dispatchState.GlobalDeclIds = bound.Declaratives is { } gds
            ? [.. Enumerable.Range(0, gds.Count).Where(i => gds[i].Global)]
            : [];
        // X3.23-1985 USE FOR DEBUGGING procedure-trigger facility (VCR Table 7 row 7.17): active when a
        // procedure-subject debugging declarative was collected under WITH DEBUGGING MODE. Gates all debug
        // scaffolding (zero-scaffolding invariant — a non-debug program is byte-identical).
        dispatchState.DebugActive = bound.DebugSubjects is { Count: > 0 } || bound.DebugTargets is { Count: > 0 };
        dispatchState.DebugByPc = (bound.DebugSubjects ?? []).ToLookup(s => s.SubjectPc);
        dispatchState.DebugSectionRanges =
        [
            .. (bound.DebugSubjects ?? []).Select(s => (s.SectionStartPc, s.SectionEndPc)),
            .. (bound.DebugTargets ?? []).Select(t => (t.SectionStartPc, t.SectionEndPc)),
        ];
        dispatchState.DebugUseProcedure = (bound.DebugSubjects ?? []).Any(s => s.SubjectPc < bound.EntryPc);
        w.Line();
        // The dispatcher internals use a `__` prefix — COBOL data-names cannot contain a double underscore — so they
        // never collide with a program's fields (e.g. a COBOL `01 N` and the paragraph count `__N`).
        w.Line($"private const int __N = {n};   // paragraph count");
        AlterSwitchEmitter.EmitFields(bound, w);   // the per-altered-paragraph mutable GO TO target fields (control-flow design D4)
        dispatchState.SegmentEntry = AlterSwitchEmitter.EmitSegmentState(bound, w);   // an independent segment's initial state (§1985:XVI.1.4.3)
        reportWriter.EmitReportMembers(w);      // per-report engine fields + line compose methods (Verbs/ReportWriterEmitter.cs)
        if (dispatchState.DebugActive)
        {
            // The X3.23-1985 DEBUG-ITEM special register + its per-trigger transfer cause (VCR Table 7 row 7.17).
            // DEBUG-CONTENTS is declared as wide as the widest data-name or cd-name target needs (general rule 15).
            w.Line($"private readonly DebugItem __dbgItem = new DebugItem({bound.DebugContentsWidth});   // X3.23-1985 DEBUG-ITEM register (VCR 7.17)");
            // DEBUG-SUB-1..3 are numeric items (general rule 10: PICTURE S9999 SIGN IS LEADING SEPARATE), image-carried: a numeric use
            // decodes their image through the profile of their description.
            foreach (var sub in bound.DebugSubRegisters ?? [])
                w.Line($"private static readonly NumProfile {sub.ProfileName} = {EmitHole.Text(NumProfileTree.Of(sub.Pic!, ctx.SignEncoding))};   // {sub.CobolName}");
            w.Line("private DebugCause __dbgCause;   // the transfer-of-control cause of the next debug trigger (default Transfer → SPACES)");
            w.Line("private int __dbgFrom = -1;   // the paragraph (pc) the transfer that set __dbgCause was made from, -1 for none: a section subject runs only for control reaching the section from outside it (§1985:XV.3.2.4 GR3a)");
            w.Line("private bool __dbgStarted;   // this program instance has begun its first execution: START PROGRAM is the first execution only (§1985:XV.3.2.4 GR16)");
            w.Line("private int __dbgLine;   // the CAUSING statement's source line — DEBUG-LINE for a non-START-PROGRAM trigger");
            w.Line("private bool __dbgRaisedInSection;   // the statement last begun lies in a debugging section (recorded with __dbgLine where a debugging section monitors a USE procedure)");
            w.Line("private bool __dbgInSection;   // the transfer of control that set __dbgCause was written in a debugging section, which causes no debugging section (§1985:XV.3.2.4 GR1)");
        }
        w.Line();
        using (w.Block("public void __Activate()"))
        {
            if (ctx.Data.Configuration.Classification is { } cls)
                // ISO §2023:12.3.6.4 GR8 / §2023:14.6.6 GR2 — the classification is established at the module's activation.
                w.Line(ObjectComputerEmit.ClassificationPrologue(cls));
            // Register this program's SELECTed files at FIRST ACTIVATION (the IC114A lesson: connectors
            // belong to the program's entry, not the run-unit Main; a fresh instance after CANCEL / an
            // INITIAL activation re-registers — ISO §2023:14.6.2.3.2). For a UnitStaticWs unit the guard is
            // STATIC — one registration per run unit, §2023:14.6.2.3.3 last-used across recursive activations,
            // reset only on the initial-state cases via __ResetStatics (kb/Work PB168). Run-unit CloseAll
            // lives in the runtime RunMain boundary.
            if (ctx.Data.Files.Declared.Count > 0)
            {
                // ⛔ ONE GUARD PER SCOPE (kb/Work PB168 — the review fleet caught all three riding one flag):
                // connector REGISTRATION is run-unit-scoped for a UnitStaticWs unit (the flag is static
                // there); report-engine CONSTRUCTION assigns per-INSTANCE fields and takes its own instance
                // guard below. There is no THIRD thing to guard any more: the LINAGE operand values and the
                // ASSIGN … USING association are arguments of the OPEN/WRITE statements that read them, so
                // nothing per-activation is installed on a connector at all (kb/Work PB673).
                using (w.Block("if (!__filesRegistered)"))
                {
                    w.Line("__filesRegistered = true;");
                    seqIo.EmitFileRegistration(w, keyedIo);
                }
                // Report engines construct AFTER the registration block (hazard: the report FD must be
                // registered before the engine's first write — REPORT_WRITER_DESIGN §4; ordering
                // holds on every path: a skipped registration block means an EARLIER activation registered).
                if (ctx.Data.Reports.Declared.Count > 0)
                    using (w.Block("if (!__reportsConstructed)"))
                    {
                        w.Line("__reportsConstructed = true;");
                        reportWriter.EmitReportConstruction(w);
                    }
            }
            // The APPLY COMMIT clause becomes active with its element (ISO §2023:12.4.6.3.4 GR5; kb/Work PB3338) — after the
            // registration, because commit control sets the connector's registered posture (FileRegistry.RegisterCommitControl).
            transactions.EmitActivation(w);
            communication.EmitActivation(w);   // ISO/IEC 1989:2002 A.1.2.3 GR6, GR28: before the first procedure division statement
            // Execution begins at the first NONdeclarative procedure (ISO §2023:14.2.3 GR1) — declarative sections
            // occupy the pcs below EntryPc, entered only via __RunUse or an explicit PERFORM (ISO §2023:14.9.49.3 SR4 —
            // no other statement may reference them from outside their section; kb/Work PB362).
            // X3.23-1985: the FIRST execution of the first nondeclarative procedure is DEBUG-CONTENTS "START PROGRAM".
            // A later CALL of an instance in its last-used state is not the first execution of that procedure: its entry is a
            // transfer of control with no causing statement of this program, so DEBUG-CONTENTS stays spaces (GR11) and DEBUG-LINE
            // names no statement (kb/Work PB5415). A fresh instance (first CALL, after a CANCEL, an INITIAL program) starts again.
            if (dispatchState.DebugActive)
            {
                using (w.Block("if (!__dbgStarted)"))
                {
                    w.Line("__dbgStarted = true;");
                    dispatchState.EmitDebugCause(w, "StartProgram");
                }
                using (w.Block("else"))
                    w.Line($"__dbgCause = {RuntimeApi.Access.DebugCauseTransfer}; __dbgFrom = -1; __dbgLine = -1; __dbgInSection = false;");
            }
            // The top-level run is bounded at the source element's LAST paragraph (the last MAIN paragraph,
            // F3HandlerBasePc − 1, when the unit has appended Format-3 handler pc-ranges above it): its completion is
            // the activation's own return, taken by the at-exit test, so this one call never reaches the dispatcher's
            // implicit-GOBACK arm (§2023:14.6.3; kb/Work PB3511) and never runs into the synthetic handlers. Every bounded
            // __RunUse / out-of-line PERFORM passes its own exit pc.
            int topExit = LastElementPc(bound);
            w.Line($"try {{ __Dispatch({bound.EntryPc}, {topExit}, {DispatchState.DirectParam}: true); }} catch (ProgramReturn) {{ }}   // GOBACK (an implicit one too, §2023:14.6.3) / called-program EXIT PROGRAM returns to the activator here (ISO §2023:14.9.18.4 GR2/GR3; §2023:14.9.14.4 GR3)");
        }
        w.Line();
        // The machinery also emits for a declarative-FREE program whose statements carry enabled EC-I-O checking
        // (__IoCheckEc needs no declaratives to bridge status→EC and apply the fatal default) — gated so an
        // EC-free program's source is unchanged.
        if (dispatchState.UseDecls || bound.Ec is { HasIoChecked: true } || bound.Ec is { HasF3Perform: true })
            EmitUseMachinery(bound.Declaratives ?? [], bound.F3HandlerBasePc is int hb0 ? bound.Paragraphs.Count - hb0 : 0,
                bound.Ec is { HasIoChecked: true }, bound.Ec is { HasF3Perform: true }, w, asLocal: false);   // an F3 PERFORM needs __RunUse/__EcPerform even with no USE declaratives (§2023:14.9.28)
        if (dispatchState.DebugActive) EmitDebugRunner(w);
        // The source element's paragraphs are [0..LastElementPc]; the unit's appended Format-3 handler pc-ranges
        // (above them, entered only through __RunUse) are the second case set.
        int last = LastElementPc(bound);
        EmitDispatchMethod(bound, w,
            dispatchState.SegmentEntry
                ? $"private int __Dispatch(int __startPc, int __exitPc, bool {DispatchState.DirectParam} = false, bool __lastUsed = false)"   // __lastUsed: an implicit entry (§1985:XVI.1.4.3; kb/Work PB5380)
                : $"private int __Dispatch(int __startPc, int __exitPc, bool {DispatchState.DirectParam} = false)",
            0, last, inMethod: false, handlerFromPc: last + 1, handlerToPc: bound.Paragraphs.Count - 1);
    }

    /// <summary>The pc of a program's or function's LAST paragraph — the end of its source element's procedure
    /// division, below any appended Format-3 handler pc-range (−1 for a unit with no paragraphs).</summary>
    private static int LastElementPc(BoundProgram bound) => (bound.F3HandlerBasePc ?? bound.Paragraphs.Count) - 1;

    // The dispatch-method NAME the statement emitters call for a bounded range is DispatchState.DispatchName
    // (Step 9b — see EmitterState.cs for the __Dispatch / __MDispatch contract).

    /// <summary>Emit one dispatch-method body over the pc slice [<paramref name="fromPc"/>..<paramref name="toPc"/>]
    /// — SHARED by program classes (via <see cref="EmitDispatcher"/>: the program's paragraphs as the instance
    /// <c>__Dispatch</c>) and COBOL classes (<c>OoEmitMethod</c>: each METHOD-ID's contiguous slice of the
    /// class's ONE pc space as a local function; a pc outside the slice hits <c>default:</c> and exits — the
    /// emit-into-a-type parameterization of the OO deep-dive). <paramref name="toPc"/> is the LAST paragraph of the
    /// source element, past which the §2023:14.6.3 implicit GOBACK executes (<paramref name="inMethod"/> picks the
    /// method's return signal); [<paramref name="handlerFromPc"/>..<paramref name="handlerToPc"/>] is the element's
    /// appended Format-3 handler pc-range, empty by default.</summary>
    public void EmitDispatchMethod(BoundProgram bound, CodeWriter w, string header, int fromPc, int toPc,
        bool inMethod, int handlerFromPc = 0, int handlerToPc = -1)
    {
        void EmitCase(int i)
        {
            dispatchState.CurrentPc = i;
            string paraName = bound.Paragraphs[i].CobolName;   // "" for the paragraph-name-OMITTED paragraph (§2023:14.4.3)
            using (w.Block($"case {i}:   // {(paraName.Length == 0 ? "(sentences without a paragraph-name)" : paraName)}"))
            {
                // An appended Format-3 handler pc-range (imp-2/3/4): mark the region so an EXIT PERFORM in
                // its body throws ExitPerformSignal to the owning PERFORM boundary (§2023:14.9.14.4 GR4), not a
                // dispatcher break. Owner = F3HandlerOwners[i − base] (the PerformId).
                bool isHandler = bound.F3HandlerBasePc is int hb && i >= hb;
                var f3saved = isHandler
                    ? dispatchState.SetF3Region(F3Region.Handler, bound.F3HandlerOwners![i - bound.F3HandlerBasePc!.Value])
                    : default;
                // X3.23-1985 USE FOR DEBUGGING (VCR Table 7 row 7.17): a debug SUBJECT procedure fires
                // its debugging declarative just BEFORE its own body — populate DEBUG-ITEM from the
                // transfer cause (__dbgCause, set by whatever transferred control here) and run the
                // section over its bounded pc range.
                // One procedure-name is one trigger (§1985:XV.3.2.4 GR3a): a section subject and the paragraph subject
                // of its first paragraph are two, the section first, each under its own name.
                if (dispatchState.DebugActive)
                    foreach (var subj in dispatchState.DebugByPc[i].OrderByDescending(s => s.IsSection))
                        w.Line($"__RunDebug({CSharpLiteral.Format(subj.SubjectName, true)}, "
                            + $"{subj.SourceLine}, {subj.SectionStartPc}, {subj.SectionEndPc}"
                            + (subj.IsSection ? $", {subj.SubjectPc}, {subj.SubjectEndPc});" : ");"));
                if (!EmitParagraphBody(bound.Paragraphs[i], i))
                {
                    // Sequential fall-through into pc+1 is DEBUG-CONTENTS "FALL THROUGH"; DEBUG-LINE is
                    // this paragraph's LAST statement (the causing statement that fell through, DB101A
                    // FALL-THROUGH-TEST :403-407).
                    dispatchState.EmitDebugCause(w, "FallThrough", bound.Paragraphs[i].SourceLine);
                    w.Line($"__pc = {i + 1};");
                    w.Line("break;");
                }
                if (isHandler) dispatchState.RestoreF3Region(f3saved);
            }
        }
        // Each dispatch method owns its transfer label: a `goto` may not leave the C# member it is written in, and
        // an OO method's __MDispatch is a LOCAL FUNCTION (design SSOT §9.10), so the program's label is not in
        // scope there. Save/restore keeps a nested emission (a class unit emitted while a program is open) honest.
        var savedXfer = dispatchState.BeginTransferScope(dispatchState.DispatchName == "__Dispatch" ? "__xfer" : "__mxfer");
        // §1985:XVI.1.4.3 (kb/Work PB5084): a call returns control to the caller's segment in its LAST-USED state, so the
        // caller's __seg is restored however the call ends, and every pc entered from another segment enters that segment.
        bool segmentEntry = dispatchState.SegmentEntry && !inMethod;
        using (w.Block(header))
        {
            if (!segmentEntry) EmitLoop();
            else
            {
                w.Line("int __segOfCaller = __seg;");
                using (w.Block("try")) EmitLoop();
                using (w.Block("finally")) w.Line("__seg = __segOfCaller;   // the caller's segment, last-used (§1985:XVI.1.4.3)");
            }
        }
        dispatchState.EndTransferScope(savedXfer);

        void EmitLoop()
        {
            w.Line("int __pc = __startPc;");
            // An implicit transfer from the control mechanism of an iterative PERFORM (its second and later executions of the
            // range) enters the independent segment in its last-used state: the call starts in the range's own segment, so
            // the loop head below sees no change of segment and resets nothing (§1985:XVI.1.4.3; kb/Work PB5380).
            if (segmentEntry && dispatchState.DispatchName == "__Dispatch")
                w.Line("if (__lastUsed && (uint)__pc < (uint)__N) __seg = __SegOf[__pc];");
            using (w.Block("while ((uint)__pc < (uint)__N)"))
            {
                if (segmentEntry)
                    w.Line("if (__SegOf[__pc] != __seg) __EnterSegment(__SegOf[__pc]);   // control enters another segment (§1985:XVI.1.4.3)");
                w.Line("bool __atExit = __pc == __exitPc;   // captured before the body overwrites __pc");
                using (w.Block("switch (__pc)"))
                {
                    for (int i = fromPc; i <= toPc; i++) EmitCase(i);
                    // The element's Format-3 handler pc-ranges (design SSOT §9.10) — the second case set, appended above
                    // the paragraphs (a program's directly after its last paragraph; a method's above the whole class pc
                    // space, so outside [EntryPc..EndPc]); entered ONLY via the (method-local) __RunUse(id, hpc, hpc),
                    // never by running off the element's last paragraph (the implicit GOBACK below).
                    for (int i = handlerFromPc; i <= handlerToPc; i++) EmitCase(i);
                    using (w.Block("default:")) { w.Line("__pc = __N;"); w.Line("break;"); }
                }
                // The ONE dispatcher exit (kb/Work PB405): every statement that transfers control out of a
                // paragraph body sets __pc and jumps HERE, so no lowered C# container (an inline PERFORM's loop,
                // a GO TO … DEPENDING switch) can capture the jump the way a bare `break` was captured, and the
                // paragraph's fall-through epilogue — which is BEFORE this label, inside the case — can no longer
                // overwrite a target the statement set. Planted only when a transfer was rendered, so a
                // transfer-free unit's generated source is unchanged.
                if (dispatchState.TransferUsed)
                    w.Line($"{dispatchState.TransferLabel}: ;   // a transfer of control out of a paragraph (ISO §2023:14.9.14.4 GR6/GR7, §2023:14.9.17.4, §2023:14.9.19.4 GR4/GR6, §2023:14.9.33.4 GR3)");
                w.Line("if (__atExit && __pc == __exitPc + 1) return __pc;   // a named THRU exit paragraph COMPLETED (an explicit GO TO cleared __atExit — §2023:14.6.3 rule 1)");
                // ⛔ CONTROL THAT RUNS PAST THE ELEMENT'S LAST PARAGRAPH WITHOUT COMPLETING THIS CALL'S RANGE EXECUTES
                // THE IMPLICIT GOBACK (kb/Work PB3511). §2023:14.6.3: "There is also no next executable statement after the
                // last statement in a source element when the procedure in which it appears is not being executed under
                // the control of some other COBOL statement … an implicit GOBACK statement without any optional phrases
                // is executed." A nested call (an out-of-line PERFORM, a SORT/MERGE procedure, a __RunUse) whose range
                // a GO TO left, or whose THRU exit lies before its start (§2023:14.9.28.4 GR6), arrives here without the
                // at-exit return above: returning __pc would read as its range COMPLETING and resume after the
                // performing statement, although the return mechanism (§2023:14.9.28.4 GR5b) was never reached. It leaves
                // by the element's return to its activator instead (DispatchState.ReturnToActivator), the path an explicit
                // GOBACK takes, which leaves every nested frame to the activation entry. Fall-through, EXIT PARAGRAPH /
                // SECTION and NEXT SENTENCE all arrive here, so the test sits after the transfer label, not in the
                // paragraph epilogue. The activation's own call is bounded at the last paragraph, so its fall-off
                // returns above and never reaches it.
                w.Line($"if (__pc == {toPc + 1}) {{ {dispatchState.ReturnToActivator(inMethod)} }}   // the implicit GOBACK past the source element's last paragraph (ISO §2023:14.6.3)");
            }
            w.Line("return __pc;");
        }
    }

    /// <summary>Emit the X3.23-1985 debug trigger runner (VCR Table 7 row 7.17): space-fill DEBUG-ITEM, set
    /// DEBUG-LINE/DEBUG-NAME/DEBUG-CONTENTS for the triggering occurrence, then run the debugging declarative body
    /// over the bounded pc range. Guarded by the OBJECT-TIME switch (<c>RunUnit.DebugMode</c>, default ON — the CCVS
    /// posture) and by the causing statement's place: a statement appearing in a debugging section causes no debugging section (§1985:XV.3.2.4 GR1;
    /// <see cref="EmitterState.EmitDebugCause"/> records it at each transfer), so a statement of a USE procedure the section PERFORMs does (kb/Work
    /// PB5292). Emitted ONLY for a debug-active program.</summary>
    private static void EmitDebugRunner(CodeWriter w)
    {
        using (w.Block("private void __RunDebug(string __nm, int __subjLine, int __ds, int __de, int __ss = 0, int __se = -1)"))
        {
            w.Line($"if (!{RuntimeApi.Access.RunUnitCurrent}.DebugMode) return;   // the X3.23-1985 object-time debug switch (default ON)");
            // ⛔ THIS GUARD IS NOT §2023:14.9.49.4 GR2's, and deliberately raises no EC-FLOW-USE (kb/Work
            // PB368 asked the question of both guards). The two are EDITION-DISJOINT: USE FOR DEBUGGING is the
            // X3.23-1985 declarative ISO 2002 deleted (`use-for-debugging-removed-2002`, COBOL0902), and
            // EC-FLOW-USE is a 2002 EC-model name — at --std 85 there is no exception-name to set, and at 2002+
            // there is no debugging declarative to re-enter. GR2's guard is EmitRunUseBody's. This one is
            // §1985:XV.3.2.4 GR1's, asked of the statement that transferred control here.
            w.Line("if (__dbgInSection) return;");
            // A SECTION subject (__ss..__se, its own pcs) is executed when control reaches it from outside: a transfer made from one of its own
            // paragraphs, a loop back to its first, is not (§1985:XV.3.2.4 GR3 a; kb/Work PB5414).
            w.Line("if (__dbgFrom >= __ss && __dbgFrom <= __se) return;");
            // DEBUG-LINE: START PROGRAM has no causing statement — it is the subject's own first executable
            // statement (DB101A START-PROGRAM-TEST :257-264); every other cause is the causing (transferring)
            // statement, carried in __dbgLine by the transfer site.
            w.Line($"int __line = __dbgCause == {RuntimeApi.Access.DebugCauseStartProgram} ? __subjLine : __dbgLine;");
            w.Line("__dbgItem.Populate(__line, __nm, __dbgCause);");
            // The debugging section's own PERFORMs and GO TOs set the cause of the transfer they make; the cause this
            // trigger found is the next trigger's too when one procedure-name pair shares the pc (a section and its
            // first paragraph, §1985:XV.3.2.4 GR3a, so it is restored.
            w.Line("var __savedCause = __dbgCause; int __savedLine = __dbgLine; int __savedFrom = __dbgFrom; bool __savedRaised = __dbgRaisedInSection;");
            w.Line("try { __Dispatch(__ds, __de); } finally { __dbgCause = __savedCause; __dbgLine = __savedLine; __dbgFrom = __savedFrom; __dbgRaisedInSection = __savedRaised; __dbgInSection = false; }");
        }
        w.Line();
        // The data-name, ALL REFERENCES OF and cd-name triggers (docs/CONTROL_FLOW_DESIGN.md D20), named __DebugReady so a fire evaluates its
        // DEBUG-CONTENTS operand only when the section will run. The planner gives a statement of a debugging section no fire (§1985:XV.3.2.4 GR1),
        // so no run-time guard stands in for it: a statement of a USE procedure the section PERFORMs does run the section that monitors what it changes.
        w.Line($"private bool __DebugReady => {RuntimeApi.Access.RunUnitCurrent}.DebugMode;   // the object-time switch");
        using (w.Block("private void __RunDebugRef(int __line, string __nm, string __contents, int __ds, int __de, params long[] __occ)"))
        {
            w.Line("__dbgItem.PopulateReference(__line, __nm, __contents, __occ);");
            w.Line("var __savedCause = __dbgCause; int __savedLine = __dbgLine; int __savedFrom = __dbgFrom; bool __savedIn = __dbgInSection; bool __savedRaised = __dbgRaisedInSection;");
            w.Line("try { __Dispatch(__ds, __de); } finally { __dbgCause = __savedCause; __dbgLine = __savedLine; __dbgFrom = __savedFrom; __dbgRaisedInSection = __savedRaised; __dbgInSection = __savedIn; }");
        }
        w.Line();
    }

    /// <summary>Emit the USE-declaratives machinery (ISO §2023:14.9.49; emitted ONLY when the program declares USE
    /// procedures — a declarative-free program's generated source is byte-identical): the per-section
    /// re-entrancy guards (GR2 — instance state, reset by a fresh activation instance §2023:14.6.2.3.2), the
    /// <c>__RunUse</c> bounded-dispatch invoker, and the <c>__IoCheck</c> selector (GR3/GR5/GR6 + §2023:9.1.13.1:
    /// after an unsuccessful I-O status not covered by the statement's own AT END / INVALID KEY phrase, run at
    /// most ONE declarative — file-scoped first, then the open-mode scope incl. a file in the process of being
    /// opened).
    /// <para>⛔ THE ONE SELECTION-MACHINERY EMITTER for a program AND an OO method (kb/Work PB1010): a method whose
    /// own declaratives (§2023:14.2.2 SR10 admits them) or Format-3 PERFORM give it a selection scope calls it with
    /// <paramref name="asLocal"/> true, so every member below becomes a LOCAL FUNCTION of the emitted method —
    /// capturing the method's locals (its LINKAGE / LOCAL-STORAGE data, which its USE procedures reference) and
    /// shadowing any class-level funnel of the same name, which is how each raise site in the body reaches the
    /// declaratives of the source element containing it (§2023:14.9.49.4 GR4a) and never a sibling method's.
    /// <paramref name="f3Handlers"/> is the handler slot count above the declarative slots — the unit's own
    /// appended handlers for a program, the CLASS total for a method (the ONE <c>HandlerUseId</c> formula).</para></summary>
    public void EmitUseMachinery(IReadOnlyList<BoundDeclarative> decls, int f3Handlers, bool hasIoChecked,
        bool hasF3Perform, CodeWriter w, bool asLocal)
    {
        string mod = EcEmitter.MemberMod(asLocal);
        // The exception-checking (Format-3) PERFORM handler bodies (imp-2/3/4) are appended pc-ranges invoked by the
        // SAME __RunUse; each needs a __useActive slot above the declarative slots (§2023:14.9.28.4 GR17). H is 0 until the
        // pc-range synthesis wave, so a non-F3-PERFORM unit's array is byte-identical.
        if (decls.Count > 0 || hasF3Perform)
        {
            w.Line($"{(asLocal ? "" : "private readonly ")}bool[] {DispatchState.UseActiveField} = new bool[{decls.Count + f3Handlers}];   // §2023:14.9.49.4 GR2 re-entrancy guards");
            if (ecState.Active)
                // The EC-model form: __RunUse RETURNS the declarative's resume action (the dispatch result
                // protocol — EcEmitter): a RESUME statement unwinds via ResumeSignal (§2023:14.9.33; the
                // StopRun/ProgramReturn exception-as-control precedent) and __RunUse converts it to the
                // action; normal completion is -1 (§2023:14.6.13.1.2). Emitted ONLY when the group uses the
                // EC model — an EC-free build keeps the void form byte-identical.
                using (w.Block($"{mod}int __RunUse(int __id, int __startPc, int __endPc)")) EmitRunUseBody(w, ecModel: true, inMethod: asLocal);
            else
                using (w.Block($"{mod}void __RunUse(int __id, int __startPc, int __endPc)")) EmitRunUseBody(w, ecModel: false, inMethod: asLocal);
            w.Line();
        }
        if (decls.Any(d => d.EcEntries is not null)) ec.EmitDispatchSelector(decls, w, asLocal);
        if (decls.Any(d => d.Eo is not null)) ec.EmitObjDispatchSelector(decls, w, asLocal);   // F4 (EC-OO)
        if (hasIoChecked) ec.EmitIoCheckEc(decls, w, asLocal);
        if (ecState.UnitHasF3Perform) ec.EmitPerformInterceptor(w, asLocal);   // __EcPerform + __RunF3 (§2023:14.9.28 F3 interceptor)
        if (!dispatchState.UseDecls) return;   // an EC-only program (no F1/F2 declaratives) needs no plain __IoCheck hooks
        // Under the EC model __RunUse RETURNS the declarative's resume action, and __IoCheck must HAND IT BACK
        // to the verb site — the old `__RunUse(…); return;` discarded it, so a Format-1 declarative's RESUME AT
        // procedure-name never transferred on the plain (non-EC-masked) path of any I-O verb (kb/Work PB141;
        // RESUME NEXT STATEMENT survived only because discarding −1 happens to mean fall-through). An EC-free
        // build keeps the void form byte-identical.
        // ⛔ THE HOOK REPORTS WHETHER A PROCEDURE RAN (kb/Work PB993). Every explicit I-O statement treats "no
        // declarative applied" and "a declarative completed normally" alike — both fall through — but the SORT/MERGE
        // implicit transfers do not: MERGE's rules turn on "an applicable USE procedure that completes normally"
        // (§2023:14.9.24.4 GR7a, GR12 a)/b)). So the EC-model form answers -3 (no procedure) apart from -1 (ran,
        // completed normally), exactly as __IoCheckEc and __EcDispatch already do, and the EC-free form answers a
        // bool (a void __RunUse that returns HAS completed normally — RESUME is an EC-model statement, and every
        // other not-normal completion unwinds by its own signal). Callers that do not need the answer discard it.
        bool ecInt = ecState.Active;
        string none = ecInt ? $"return {RuntimeApi.Access.DispatchResultNormal};" : "return false;";
        using (w.Block($"{mod}{(ecInt ? "int" : "bool")} __IoCheck(string __f, bool __atEnd, bool __invKey)"))
        {
            w.Line($"string __st = {RuntimeApi.FileStatus("__f")};");
            w.Line($"if (__st.Length == 0 || {IoStatusClass.Successful("__st")}) {none}   // successful — no declarative (ISO §2023:14.9.49.4 GR6)");
            w.Line($"if (__atEnd && {IoStatusClass.AtEnd("__st")}) {none}    // the statement's AT END phrase covers the at-end family (§2023:9.1.13.1)");
            w.Line($"if (__invKey && {IoStatusClass.InvalidKey("__st")}) {none}   // the statement's INVALID KEY phrase covers its family (§2023:9.1.13.1)");
            string run(int i) => ecInt
                ? $"return {dispatchState.RunUseCall(i, decls[i].Range)};"
                : $"{dispatchState.RunUseCall(i, decls[i].Range)}; return true;";
            // The GR3a/GR5 file-name tier and the GR3b/GR6b–e open-mode tier are rendered by the ONE
            // UseTierEmitter that __IoCheckEc and __RunGlobalUse also use. Both tiers are EDITION-INVARIANT —
            // the determination is written once, on UseTierEmitter itself (kb/Work PB344).
            UseTierEmitter.EmitScopeTiers(w, decls, run);
            // No local declarative qualified — walk OUTWARD to the nearest containing program with a USE GLOBAL
            // declarative (ISO §2023:14.9.49.4 GR4b: "a qualifying declarative with the GLOBAL attribute in the next
            // inclusive directly containing source element", repeated outward). The declarative executes in the
            // DECLARING program's instance — its data (§2023:8.4.6.2) — via the container's __RunGlobalUse (whose
            // RESUME, if any, resolves in the DECLARING program's own dispatch, never this one's pc space).
            if (dispatchState.OuterGlobalUse)
                w.Line(ecInt ? $"if (__outer.__RunGlobalUse(__f)) return {RuntimeApi.Access.DispatchResultNormal};" : "if (__outer.__RunGlobalUse(__f)) return true;");
            w.Line(ecInt ? $"return {RuntimeApi.Access.DispatchResultNoHandler};   // no qualifying declarative (the __EcDispatch convention)" : "return false;");
        }
        w.Line();
    }

    /// <summary>Emit the shared <c>__RunUse</c> body (bounded-dispatch invoker, ISO §2023:14.9.49.4 GR2 re-entrancy guard).
    /// Renders <see cref="DispatchState.DispatchName"/> — <c>__Dispatch</c> as a class member (a program), <c>__MDispatch</c>
    /// as a method-local function (an OO method's F3 PERFORM, design SSOT §9.10) — so the ONE body serves both scopes
    /// (the C3 correction: the former literal <c>__Dispatch</c> hardcode would name a nonexistent method inside a class).
    /// <paramref name="ecModel"/> = the int RESUME-returning form (an EC-model group) vs the void form;
    /// <paramref name="inMethod"/> = the method-local form, whose EXIT/GOBACK signal is <c>MethodReturn</c>.
    /// <para>⛔ <b>THE GUARD IS THE RAISE SITE</b> (kb/Work PB368). §2023:14.9.49.4 GR2's sole normative content is
    /// the condition, not the decline: "During the execution of a USE procedure, if a statement raises an
    /// exception condition that would cause the execution of a USE procedure that had previously been activated
    /// and had not yet returned control to the activating entity, the EC-FLOW-USE exception condition is set to
    /// exist." This body is the ONE place in the compiler that knows that has happened — every selection path
    /// (<c>__IoCheck</c>, <c>__IoCheckEc</c>, <c>__EcDispatch</c>, <c>__EcObjDispatch</c>, <c>__RunGlobalUse</c>
    /// and the report engine's BEFORE REPORTING hook) reaches the active procedure only through here — so the
    /// raise is written here and every path inherits it. With checking enabled the fatal condition unwinds to
    /// the RAISING statement's own guard for the §2023:14.6.13.1.3 #5/#7 dispatch (a USE AFTER EC EC-FLOW-USE
    /// declarative, its RESUME, else abnormal termination); with checking off it is not raised
    /// (§2023:14.6.13.1.1) and the quiet decline below is the #8 implementor answer.</para>
    /// <para>⛔ Only a DECLARATIVE id is a USE procedure. The ids at and above <see cref="DispatchState.DeclCount"/>
    /// are the exception-checking PERFORM's imp-2/3/4 handler ranges, which share this array and this invoker but
    /// are selected by §2023:14.9.28.4 GR17 — they are not USE procedures and GR2 does not reach them. An OO method's
    /// method-local <c>__RunUse</c> is ALL handlers (DeclCount 0), so it emits the bare guard unchanged.</para></summary>
    internal void EmitRunUseBody(CodeWriter w, bool ecModel, bool inMethod)
    {
        string ret = ecModel ? $" {RuntimeApi.Access.DispatchResultNormal}" : "";
        // The void form belongs to an EC-FREE group (EmitUseMachinery picks it on !ecState.Active), and enabling
        // EC-FLOW-USE checking anywhere makes the group EC-active by construction — EcBinder.EcWrap binds a
        // BoundEcChecked for it, which is EcFeatures.HasChecked. So the void arm provably cannot need the raise,
        // and skipping it there keeps a declarative-bearing EC-free program byte-identical (SSOT §18.16).
        int decls = ecModel ? dispatchState.DeclCount : 0;
        if (decls > 0)
        {
            using (w.Block("if (__useActive[__id])"))
            {
                // The id test is emitted only where handler slots exist; with none, every id is a declarative.
                string only = dispatchState.F3HandlerBasePc is not null ? $"if (__id < {decls}) " : "";
                w.Line($"{only}{RuntimeApi.Access.ExceptionStateFlowUseError}(\"USE declarative \" + __id + \" is already active"
                    + " (ISO 14.9.49.4 GR2 - a USE procedure activated during its own execution)\");");
                w.Line($"return{ret};   // not re-invoked — the §2023:14.6.13.1.3 #8 outcome when checking is off");
            }
        }
        else
            w.Line($"if (__useActive[__id]) return{ret};   // ISO §2023:14.9.49.4 GR2 — an active USE procedure is not re-invoked");
        w.Line("__useActive[__id] = true;");
        // §1985:XV.3.2.4 GR21: the USE procedure "that is to be executed" is a debug trigger of its own cause, 'USE PROCEDURE';
        // DEBUG-LINE is the statement that caused it (StatementEmitter records each statement's line). Only a declarative id is a
        // USE procedure: the exception-checking PERFORM's handler ranges share this invoker.
        if (dispatchState.DebugActive)
        {
            string useTest = dispatchState.F3HandlerBasePc is not null ? $"if (__id < {dispatchState.DeclCount}) " : "";
            // The statement that raised the procedure is a debugging section's or not (§1985:XV.3.2.4 GR1): StatementEmitter records it with the line
            // in a program with a debugging section on a USE procedure, the only one that can run for this cause.
            w.Line($"{useTest}{{ __dbgCause = {RuntimeApi.Access.DebugCauseUseProcedure}; __dbgFrom = -1; __dbgInSection = __dbgRaisedInSection; }}");
        }
        if (ecModel)
        {
            // The procedure's statements are OTHER source text than the statement whose raise selected it, and
            // that statement's guard flags are still standing here — so the procedure starts from all-off and each
            // of its statements sets only what its own line enables (§2023:7.3.25.4 GR6; kb/Work PB891). This is also
            // §2023:14.9.28.4 GR14's implicit PUSH ALL + TURN OFF ALL for the F3 handlers imp-2/3/4, which run here.
            w.Line($"var __ckU = {RuntimeApi.Access.ExceptionStatePushAllCheckingOff}();   // the procedure's checking baseline (§2023:7.3.25.4 GR6)");
            // ⛔ THE FALL-OFF IS TWO-WAY (kb/Work PB1122 Task B). §2023:14.6.13.1.2 GR1: a declarative does not complete normally
            // when a RESUME / GOBACK / EXIT PROGRAM / STOP it specifies is executed "or a fatal exception occurs within
            // the scope of the declarative". The statements unwind (a RESUME returns its action below; the others leave
            // through the finally), so what is left to record is the fatal exception — and a RESUME that GR1 made a
            // CONTINUE, which fell through. Both land on the activation record this declarative opens here; falling
            // off the end answers by what the record says. Only a DECLARATIVE id opens one: the exception-checking
            // PERFORM's imp-2/3/4 handler ids share this invoker (ids at and above DeclCount) but are not
            // declaratives, and §2023:14.6.13.1.2 speaks of declaratives only. A unit with no declaratives never emits it.
            if (decls > 0)
            {
                w.Line(dispatchState.F3HandlerBasePc is not null
                    ? $"int __tok = __id < {decls} ? {RuntimeApi.Access.ExceptionStateEnterDeclarative}(__useActive) : -1;   // the declarative's activation record (§2023:14.6.13.1.2 1))"
                    : $"int __tok = {RuntimeApi.Access.ExceptionStateEnterDeclarative}(__useActive);   // the declarative's activation record (§2023:14.6.13.1.2 1))");
                w.Line("int __act;");
                w.Line($"try {{ {dispatchState.DispatchName}(__startPc, __endPc);"
                    + $" __act = {RuntimeApi.Access.ExceptionStateDeclarativeNotNormal}(__tok) ? {RuntimeApi.Access.DispatchResultNotNormal} : {RuntimeApi.Access.DispatchResultNormal}; }}"
                    + "   // fell off its end: normal completion unless a fatal exception occurred within its scope (§2023:14.6.13.1.2 1))");
                w.Line("catch (ResumeSignal __rs) { __act = __rs.TargetPc; }   // RESUME (§2023:14.9.33) — the resume action");
                // EXIT PROGRAM / GOBACK (and an automatic propagation's return) leave the declarative by the element's
                // return signal — a completion that is not normal (§2023:14.6.13.1.2 GR1) that the §2023:14.9.40.4 GR17 question
                // below never sees. The filter asks it on the way out and declines (CobolSort.UseProcedureExited):
                // another element's active SORT is then terminated once this activation has returned (kb/Work PB1177).
                w.Line(UseProcedureExitFilter(inMethod, dispatchState.F3HandlerBasePc is not null ? $"__id < {decls} && " : ""));
                w.Line($"finally {{ {RuntimeApi.Access.ExceptionStateLeaveDeclarative}(__tok); __useActive[__id] = false; {RuntimeApi.Access.ExceptionStateRestoreChecking}(__ckU); }}");
                // ⛔ §2023:14.9.40.4 GR17 (kb/Work PB1177): "If a USE procedure invoked while a format 1 SORT statement is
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
                string gr17 = RuntimeApi.SortAfterUseProcedure("__useActive", "__act");
                w.Line(dispatchState.F3HandlerBasePc is not null
                    ? $"return __id < {decls} ? {gr17} : __act;   // §2023:14.9.40.4 GR17 — a SORT procedure's USE procedure that did not complete normally terminates the SORT"
                    : $"return {gr17};   // §2023:14.9.40.4 GR17 — a SORT procedure's USE procedure that did not complete normally terminates the SORT");
            }
            else
            {
                // No declarative id exists (an OO method's all-handlers invoker, or an F3-PERFORM-only unit): nothing
                // to record, the fall-off is the handler's completion.
                w.Line($"try {{ {dispatchState.DispatchName}(__startPc, __endPc); }}");
                w.Line("catch (ResumeSignal __rs) { return __rs.TargetPc; }   // RESUME (§2023:14.9.33) — the resume action");
                w.Line($"finally {{ __useActive[__id] = false; {RuntimeApi.Access.ExceptionStateRestoreChecking}(__ckU); }}");
                w.Line($"return {RuntimeApi.Access.DispatchResultNormal};   // the handler completed (§2023:14.6.13.1.2: only declaratives carry the fatal-in-scope half)");
            }
        }
        else if (ctx.Data.DialectLevel >= 2002)
        {
            // An EC-FREE group's declarative completes not normally only by EXIT PROGRAM / GOBACK / STOP — RESUME and
            // the fatal-in-scope mark are EC-model facts — and the first two are §2023:14.9.40.4 GR17's question when another
            // element's SORT is active (kb/Work PB1177). GR17 arrives with the 2002 exception model, so a 1985 program's
            // void form keeps its shape.
            w.Line(EnterDeclarativeLine);
            w.Line($"try {{ {dispatchState.DispatchName}(__startPc, __endPc); }}");
            w.Line(UseProcedureExitFilter(inMethod, ""));
            w.Line($"finally {{ {LeaveDeclarativeStatement} __useActive[__id] = false; }}");
        }
        else
        {
            w.Line(EnterDeclarativeLine);
            w.Line($"try {{ {dispatchState.DispatchName}(__startPc, __endPc); }} finally {{ {LeaveDeclarativeStatement} __useActive[__id] = false; }}");
        }
    }

    /// <summary>The EC-free <c>__RunUse</c>'s activation record of a declarative (kb/Work PB6883): the EC model opens one to answer
    /// §2023:14.6.13.1.2 GR1; an EC-free group opens it too, so the I-O status trace (<c>IoStatusTrace</c>) knows whether the run
    /// unit is inside a USE procedure when it goes on, whatever the edition. Every id of an EC-free group is a declarative.</summary>
    private static readonly string EnterDeclarativeLine =
        $"int __tok = {QualifiedExceptions}{RuntimeApi.Access.ExceptionStateEnterDeclarative}(__useActive);   // the declarative's activation record (kb/Work PB6883)";

    /// <summary>The close of <see cref="EnterDeclarativeLine"/>'s record, first in the <c>finally</c>.</summary>
    private static readonly string LeaveDeclarativeStatement = $"{QualifiedExceptions}{RuntimeApi.Access.ExceptionStateLeaveDeclarative}(__tok);";

    /// <summary>The namespace qualifier an EC-free program spells: it imports no <c>Runtime.Exceptions</c> (the zero-scaffolding
    /// invariant keeps the directive for the EC model and for classes), so the activation record is named in full.</summary>
    private const string QualifiedExceptions = "global::WiseOwl.Cobol.Runtime.Exceptions.";

    /// <summary>The declining exception filter a declarative's <c>__RunUse</c> puts on its element's return signal —
    /// <c>MethodReturn</c> in a method, <c>ProgramReturn</c> otherwise — for §2023:14.9.40.4 GR17 (kb/Work PB1177): an EXIT
    /// PROGRAM, EXIT METHOD or GOBACK leaves the declarative not normally (§2023:14.6.13.1.2 GR1), and
    /// <c>CobolSort.UseProcedureExited</c> records it when another element's format 1 SORT is active, which is then
    /// terminated once this activation has returned. <paramref name="idTest"/> limits it to DECLARATIVE ids.</summary>
    private static string UseProcedureExitFilter(bool inMethod, string idTest) =>
        $"catch ({DispatchState.ReturnSignal(inMethod)}) when ({idTest}{RuntimeApi.SortUseProcedureExited("__useActive")}) "
        + "{ throw; }   // §2023:14.9.40.4 GR17 — the filter declines (never runs): the return goes on";

    /// <summary>Emit a paragraph body SENTENCE by sentence. When the paragraph contains a NEXT SENTENCE anywhere,
    /// each inter-sentence boundary gets a label (`__sentP_K:`) — the §2023:14.9.19.4 GR4/GR6 implicit CONTINUE after the
    /// separator period; NEXT SENTENCE in the LAST sentence is the paragraph fall-through. Returns whether the
    /// body ends by transferring control out of the case.</summary>
    private bool EmitParagraphBody(BoundParagraph para, int pc)
    {
        var w = ctx.Writer;
        var sentences = para.Sentences;
        bool needLabels = sentences.Any(ContainsNextSentence);
        bool terminated = false;
        for (int k = 0; k < sentences.Count; k++)
        {
            bool last = k == sentences.Count - 1;
            dispatchState.SentenceEndLabel = needLabels && !last ? $"__sent{pc}_{k}" : null;
            // Unlike intra-sentence dead code, a LABELLED sentence boundary is reachable via NEXT SENTENCE even
            // after an unconditional transfer — so only skip remaining sentences when no labels exist.
            if (terminated && !needLabels) break;
            terminated = statements.EmitStatementList(sentences[k]);
            if (needLabels && !last) w.Line($"__sent{pc}_{k}: ;");
        }
        dispatchState.SentenceEndLabel = null;
        return terminated;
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
