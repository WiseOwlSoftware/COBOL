// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Verbs;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Lowering;

using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// The PC dispatcher (DESIGN §5; a real collaborator since P7 Step 9n): each paragraph is a
/// <c>case</c> in one <c>Dispatch</c> method; control is by pc value (GO TO sets pc; fall-through is pc+1; an
/// out-of-line PERFORM is a recursive bounded <c>Dispatch(start, end)</c>). STOP RUN unwinds all frames via
/// <c>StopRun</c>, caught at <c>Main</c>. This realizes the legacy's proven return-address / exit-bounded
/// dispatch (DEVLOG 259–260) in idiomatic C#. Parameterized over program AND class units — the
/// <c>__MDispatch</c> swap rides <see cref="DispatchState.DispatchName"/> (the OO emit-into-a-type reuse).
/// <para>⛔ THE DISPATCHER IS EMIT-TREE NODES (kb/Work PB6906, plan r2 section 4.2 P2 step 4): its constant, its debugging fields, <c>__Activate</c>, the USE machinery's
/// guard array, <c>__RunUse</c> and <c>__IoCheck</c>, the debug runners and the dispatch method (a <see cref="While"/> over a <see cref="Switch"/> of one section per paragraph, the
/// transfer <see cref="Label"/> after it) are declarations of the program class, and each paragraph body is a run of statements its emitters still write as text, standing in its
/// section between the dispatcher's own nodes. An OO method builds the same bodies and writes each into its text as a local function (the node set has none), behind the header
/// the method's text declares. What stays text, and why, kb/Work PB6906 lists.</para>
/// </summary>
internal sealed class DispatchEmitter(EmitContext ctx, DispatchState dispatchState, EcState ecState,
    ReportWriterEmitter reportWriter, SequentialIoEmitter seqIo, KeyedIoEmitter keyedIo,
    EcEmitter ec, IStatementSink statements, TransactionEmitter transactions, CommunicationEmitter communication)
{
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly PrimitiveType Void = new(Primitive.Void);
    private static readonly PrimitiveType Str = new(Primitive.String);
    private static readonly ArrayType Flags = new(Bool);

    /// <summary>⛔ THE DISPATCHER'S DOORS (kb/Work PB6906 decision 9): what the program class's dispatcher (<see cref="Dispatcher"/>, nodes) takes from the producers whose
    /// families still write text, each a run its producer writes and the door closes, so the shell's own members open no run of text. <see cref="ProducerMembers"/> is the
    /// run of members the ALTER and segment state and the report engines write (it sets <see cref="DispatchState.SegmentEntry"/>); the three statement runs are
    /// <c>__Activate</c>'s prologue; <see cref="UseMachinery"/> and <see cref="DispatchMethod"/> are the USE machinery and the <c>__Dispatch</c> body behind their own doors.</summary>
    private sealed record ProgramDoors(
        Func<ImmutableArray<EmitMember>> ProducerMembers,
        Func<UnconvertedStatements> FileRegistration,
        Func<UnconvertedStatements> ReportConstruction,
        Func<UnconvertedStatements> Activation,
        Func<IReadOnlyList<BoundDeclarative>, int, bool, bool, ImmutableArray<EmitMember>> UseMachinery,
        Func<int, int, int, int, Block> DispatchMethod);

    /// <summary>The single program-counter dispatcher of a program class (<see cref="Dispatcher"/>), behind its doors to the producers that still write text
    /// (<see cref="ProgramDoors"/>, kb/Work PB6906 decision 9): this member opens and closes those runs and nothing else. No run of members is open on entry, and none is left
    /// open.</summary>
    public ImmutableArray<EmitMember> EmitDispatcher(BoundProgram bound, CodeWriter w)
    {
        UnconvertedStatements Text(Action write)
        {
            var run = w.OpenStatements();
            write();
            return run.Close();
        }
        return Dispatcher(bound, new ProgramDoors(
            ProducerMembers: () =>
            {
                var run = w.OpenMembers();
                AlterSwitchEmitter.EmitFields(bound, w);   // the per-altered-paragraph mutable GO TO target fields (control-flow design D4)
                dispatchState.SegmentEntry = AlterSwitchEmitter.EmitSegmentState(bound, w);   // an independent segment's initial state (§1985:XVI.1.4.3)
                reportWriter.EmitReportMembers(w);      // per-report engine fields + line compose methods (Verbs/ReportWriterEmitter.cs)
                return run.Close();
            },
            FileRegistration: () => Text(() => seqIo.Registration.EmitFileRegistration(w, keyedIo)),   // the file connectors' registrations: the sequential and keyed I-O emitters' text
            ReportConstruction: () => Text(() => reportWriter.EmitReportConstruction(w)),   // the report engines: the report writer's text
            Activation: () => Text(() =>
            {
                transactions.EmitActivation(w);
                communication.EmitActivation(w);
            }),
            UseMachinery: (decls, f3Handlers, hasIoChecked, hasF3Perform) => EmitUseMachinery(decls, f3Handlers, hasIoChecked, hasF3Perform, w, asLocal: false),
            DispatchMethod: (fromPc, toPc, handlerFromPc, handlerToPc) => EmitDispatchMethod(bound, w, null, fromPc, toPc, inMethod: false, handlerFromPc, handlerToPc)));
    }

    /// <summary>The single program-counter dispatcher of a program class, its declarations in order: the <c>__Activate</c> entry (file registration at first
    /// activation — the IC114A lesson), the USE machinery when declared, and the instance <c>__Dispatch</c> over the full paragraph range. Nodes only: what its producers
    /// still write as text arrives through <paramref name="doors"/>.</summary>
    private ImmutableArray<EmitMember> Dispatcher(BoundProgram bound, ProgramDoors doors)
    {
        var members = ImmutableArray.CreateBuilder<EmitMember>();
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

        var tree = ctx.Tree!;
        var b = tree.Builder;
        var self = tree.Self;
        using var shell = b.Family(EmitFamily.ProgramShell);
        // The dispatcher internals use a `__` prefix — COBOL data-names cannot contain a double underscore — so they
        // never collide with a program's fields (e.g. a COBOL `01 N` and the paragraph count `__N`).
        members.Add(b.Stamp(new ConstDecl("__N", Visibility.Private, b.Constant(Int, n))));
        members.AddRange(doors.ProducerMembers());   // the ALTER and segment state, the report engines: their emitters' text
        if (dispatchState.DebugActive) members.AddRange(DebugFields(bound, b));
        members.Add(Activate());
        // The machinery also emits for a declarative-FREE program whose statements carry enabled EC-I-O checking
        // (__IoCheckEc needs no declaratives to bridge status→EC and apply the fatal default) — gated so an
        // EC-free program's source is unchanged.
        if (dispatchState.UseDecls || bound.Ec is { HasIoChecked: true } || bound.Ec is { HasF3Perform: true })
            members.AddRange(doors.UseMachinery(bound.Declaratives ?? [], bound.F3HandlerBasePc is int hb0 ? bound.Paragraphs.Count - hb0 : 0,
                bound.Ec is { HasIoChecked: true }, bound.Ec is { HasF3Perform: true }));   // an F3 PERFORM needs __RunUse/__EcPerform even with no USE declaratives (§2023:14.9.28)
        if (dispatchState.DebugActive) members.AddRange(EmitDebugRunner(b, self));
        // The source element's paragraphs are [0..LastElementPc]; the unit's appended Format-3 handler pc-ranges
        // (above them, entered only through __RunUse) are the second case set.
        int last = LastElementPc(bound);
        var parameters = ImmutableArray.CreateBuilder<ParameterDecl>();
        parameters.AddRange(Param(b, "__startPc", Int), Param(b, "__exitPc", Int), Param(b, DispatchState.DirectParam, Bool, b.Constant(Bool, false)));
        if (dispatchState.SegmentEntry) parameters.Add(Param(b, "__lastUsed", Bool, b.Constant(Bool, false)));   // __lastUsed: an implicit entry (§1985:XVI.1.4.3; kb/Work PB5380)
        members.Add(b.Stamp(new MethodDecl("__Dispatch", parameters.ToImmutable(), Int, Nullability.Oblivious, false, Visibility.Private,
            doors.DispatchMethod(0, last, last + 1, bound.Paragraphs.Count - 1), [])));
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
                var registered = Field(b, self, "__filesRegistered", Bool, isStatic: ctx.Data.UnitStaticWs);
                var registration = doors.FileRegistration();
                var register = new List<EmitStmt> { Set(b, registered, b.Constant(Bool, true)) };
                AddRun(register, registration);
                body.Add(b.If(b.Unary(UnaryOp.Not, b.Load(registered)), b.Block([.. register])));
                // Report engines construct AFTER the registration block (hazard: the report FD must be
                // registered before the engine's first write — REPORT_WRITER_DESIGN §4; ordering
                // holds on every path: a skipped registration block means an EARLIER activation registered).
                if (ctx.Data.Reports.Declared.Count > 0)
                {
                    var constructed = Field(b, self, "__reportsConstructed", Bool);
                    var construction = doors.ReportConstruction();
                    var construct = new List<EmitStmt> { Set(b, constructed, b.Constant(Bool, true)) };
                    AddRun(construct, construction);
                    body.Add(b.If(b.Unary(UnaryOp.Not, b.Load(constructed)), b.Block([.. construct])));
                }
            }
            // The APPLY COMMIT clause becomes active with its element (ISO §2023:12.4.6.3.4 GR5; kb/Work PB3338) — after the
            // registration, because commit control sets the connector's registered posture (FileRegistry.RegisterCommitControl).
            // ISO/IEC 1989:2002 A.1.2.3 GR6, GR28: the communication facility's, before the first procedure division statement. Both are their emitters' text.
            AddRun(body, doors.Activation());
            // Execution begins at the first NONdeclarative procedure (ISO §2023:14.2.3 GR1) — declarative sections
            // occupy the pcs below EntryPc, entered only via __RunUse or an explicit PERFORM (ISO §2023:14.9.49.3 SR4 —
            // no other statement may reference them from outside their section; kb/Work PB362).
            // X3.23-1985: the FIRST execution of the first nondeclarative procedure is DEBUG-CONTENTS "START PROGRAM".
            // A later CALL of an instance in its last-used state is not the first execution of that procedure: its entry is a
            // transfer of control with no causing statement of this program, so DEBUG-CONTENTS stays spaces (GR11) and DEBUG-LINE
            // names no statement (kb/Work PB5415). A fresh instance (first CALL, after a CANCEL, an INITIAL program) starts again.
            if (dispatchState.DebugActive)
            {
                var started = Field(b, self, DebugStartedField, Bool);
                var cause = RuntimeRefs.Types.DebugCause;
                body.Add(b.If(b.Unary(UnaryOp.Not, b.Load(started)),
                    b.Block([Set(b, started, b.Constant(Bool, true)), .. dispatchState.DebugCauseNodes(b, self, "StartProgram")]),
                    b.Block(
                        Set(b, Field(b, self, DispatchState.DebugCauseField, cause), b.Constant(cause, (int)DebugCause.Transfer)),
                        Set(b, Field(b, self, DispatchState.DebugFromField, Int), b.Constant(Int, DispatchState.NoDebugSource)),
                        Set(b, Field(b, self, DispatchState.DebugLineField, Int), b.Constant(Int, -1)),
                        Set(b, Field(b, self, DispatchState.DebugInSectionField, Bool), b.Constant(Bool, false)))));
            }
            // The top-level run is bounded at the source element's LAST paragraph (the last MAIN paragraph,
            // F3HandlerBasePc − 1, when the unit has appended Format-3 handler pc-ranges above it): its completion is
            // the activation's own return, taken by the at-exit test, so this one call never reaches the dispatcher's
            // implicit-GOBACK arm (§2023:14.6.3; kb/Work PB3511) and never runs into the synthetic handlers. Every bounded
            // __RunUse / out-of-line PERFORM passes its own exit pc. GOBACK (an implicit one too, §2023:14.6.3) / a called program's EXIT PROGRAM
            // returns to the activator here (ISO §2023:14.9.18.4 GR2/GR3; §2023:14.9.14.4 GR3).
            var args = ImmutableArray.CreateBuilder<EmitExpr>();
            args.AddRange(b.Constant(Int, bound.EntryPc), b.Constant(Int, LastElementPc(bound)), b.Constant(Bool, true));
            if (dispatchState.SegmentEntry) args.Add(b.Constant(Bool, false));
            body.Add(b.Try(b.Block(b.Do(b.Call(DispatchMethod(self), This(b, self), args.ToImmutable()))),
                [b.Catch(RuntimeRefs.Types.ProgramReturn, null, null, b.Block())]));
            return b.Stamp(new MethodDecl("__Activate", [], Void, Nullability.Oblivious, false, Visibility.Public, b.Block([.. body]), []));
        }
    }

    /// <summary>The pc of a program's or function's LAST paragraph — the end of its source element's procedure
    /// division, below any appended Format-3 handler pc-range (−1 for a unit with no paragraphs).</summary>
    private static int LastElementPc(BoundProgram bound) => (bound.F3HandlerBasePc ?? bound.Paragraphs.Count) - 1;

    // The dispatch-method NAME the statement emitters call for a bounded range is DispatchState.DispatchName
    // (Step 9b — see EmitterState.cs for the __Dispatch / __MDispatch contract).

    private static ParameterDecl Param(EmitBuilder b, string name, EmitType type, Constant? defaultValue = null, bool isParams = false) =>
        b.Stamp(new ParameterDecl(name, type, Nullability.Oblivious, defaultValue, isParams));

    /// <summary>A run of statements recorded as text joins a body where it stands; an empty one is no statement.</summary>
    private static void AddRun(List<EmitStmt> body, UnconvertedStatements run)
    {
        if (!run.Recording.IsEmpty) body.Add(run);
    }

    /// <summary>The program's instance <c>__Dispatch</c>, by its declared signature (<see cref="EmitDispatcher"/>): every dispatch method is declared
    /// <c>(int __startPc, int __exitPc, bool __direct = false[, bool __lastUsed = false])</c>, and a call that leaves the options out passes their defaults.</summary>
    private MethodRef DispatchMethod(ModuleType self)
    {
        ImmutableArray<EmitType> parameters = dispatchState.SegmentEntry ? [Int, Int, Bool, Bool] : [Int, Int, Bool];
        ImmutableArray<ParameterDefault> defaults = dispatchState.SegmentEntry
            ? [new(DispatchState.DirectParamIndex, DispatchState.DirectParam, false), new(3, "__lastUsed", false)]
            : [new(DispatchState.DirectParamIndex, DispatchState.DirectParam, false)];
        return new MethodRef(self, "__Dispatch", parameters, Int, false, 0, MethodRole.Ordinary, defaults, false);
    }

    /// <summary>The call of the program's <c>__Dispatch</c> over [<paramref name="start"/>..<paramref name="end"/>] from a frame that does not test its result for the
    /// element's return: <c>__direct</c> (and <c>__lastUsed</c>) false.</summary>
    private EmitStmt BoundedDispatch(EmitBuilder b, ModuleType self, EmitExpr start, EmitExpr end)
    {
        var args = ImmutableArray.CreateBuilder<EmitExpr>();
        args.AddRange(start, end, b.Constant(Bool, false));
        if (dispatchState.SegmentEntry) args.Add(b.Constant(Bool, false));
        return b.Do(b.Call(DispatchMethod(self), This(b, self), args.ToImmutable()));
    }

    private static EmitExpr This(EmitBuilder b, ModuleType self) => b.Load(b.ThisAt(self));

    /// <summary>The type of the unit being emitted where it stands in no program class (an OO class half, whose object files' keys are its fields), or null.</summary>
    private ModuleType? UnitSelf() => ctx.UnitType is { } type ? new ModuleType(type) : null;

    /// <summary>A field of the program class <paramref name="self"/>: an instance field through <c>this</c>, a static one by its type.</summary>
    private static FieldPlace Field(EmitBuilder b, ModuleType self, string name, EmitType type, bool isStatic = false) =>
        b.FieldAt(isStatic ? null : This(b, self), new FieldRef(self, name, type, isStatic));

    private static EmitStmt Set(EmitBuilder b, EmitPlace place, EmitExpr value) => b.Do(b.Store(place, value));

    /// <summary>The X3.23-1985 DEBUG-ITEM special register and the state of its triggers (VCR Table 7 row 7.17), fields of a debug-active program class.</summary>
    private IEnumerable<EmitMember> DebugFields(BoundProgram bound, EmitBuilder b)
    {
        FieldDecl Declare(string name, EmitType type, EmitExpr? initializer = null, bool isStatic = false, bool isReadOnly = false) =>
            b.Stamp(new FieldDecl(name, type, Nullability.Oblivious, isStatic, isReadOnly, Visibility.Private, [], initializer));
        // DEBUG-CONTENTS is declared as wide as the widest data-name or cd-name target needs (general rule 15).
        yield return Declare("__dbgItem", RuntimeRefs.Types.DebugItem, b.New(RuntimeRefs.DebugItem.New, b.Constant(Int, bound.DebugContentsWidth)), isReadOnly: true);
        // DEBUG-SUB-1..3 are numeric items (general rule 10: PICTURE S9999 SIGN IS LEADING SEPARATE), image-carried: a numeric use
        // decodes their image through the profile of their description.
        foreach (var sub in bound.DebugSubRegisters ?? [])
            yield return Declare(sub.ProfileName, RuntimeRefs.Types.NumProfile, NumProfileTree.Of(sub.Pic!, ctx.SignEncoding), isStatic: true, isReadOnly: true);   // the profile of sub.CobolName
        // the transfer-of-control cause of the next debug trigger (default Transfer → SPACES)
        yield return Declare(DispatchState.DebugCauseField, RuntimeRefs.Types.DebugCause);
        // the paragraph (pc) the transfer that set __dbgCause was made from, -1 for none: a section subject runs only for control reaching the section from outside it (§1985:XV.3.2.4 GR3a)
        yield return Declare(DispatchState.DebugFromField, Int, b.Constant(Int, DispatchState.NoDebugSource));
        // this program instance has begun its first execution: START PROGRAM is the first execution only (§1985:XV.3.2.4 GR16)
        yield return Declare(DebugStartedField, Bool);
        // the CAUSING statement's source line — DEBUG-LINE for a non-START-PROGRAM trigger
        yield return Declare(DispatchState.DebugLineField, Int);
        // the statement last begun lies in a debugging section (recorded with __dbgLine where a debugging section monitors a USE procedure)
        yield return Declare(DebugRaisedInSectionField, Bool);
        // the transfer of control that set __dbgCause was written in a debugging section, which causes no debugging section (§1985:XV.3.2.4 GR1)
        yield return Declare(DispatchState.DebugInSectionField, Bool);
    }

    private const string DebugItemField = "__dbgItem";
    private const string DebugStartedField = "__dbgStarted";
    private const string DebugRaisedInSectionField = "__dbgRaisedInSection";

    /// <summary>One dispatch-method body over the pc slice [<paramref name="fromPc"/>..<paramref name="toPc"/>] — SHARED by program classes (<see cref="EmitDispatcher"/>:
    /// the program's paragraphs as the instance <c>__Dispatch</c>, <paramref name="inMethod"/> false) and COBOL classes (<c>OoEmitMethod</c>: an OO method's slice of the
    /// class's ONE pc space, a pc outside it hits <c>default:</c> and exits). <paramref name="toPc"/> is the LAST paragraph of the source element, past which the
    /// §2023:14.6.3 implicit GOBACK executes (<paramref name="inMethod"/> picks the method's return signal); [<paramref name="handlerFromPc"/>..<paramref name="handlerToPc"/>]
    /// is the element's appended Format-3 handler pc-range. A method's dispatcher is a LOCAL FUNCTION of the emitted method, which no node declares (kb/Work PB6907): its body is written into
    /// the method's text behind <paramref name="header"/>, the local function's header; a program's is the body of its declared <c>__Dispatch</c>, and has none.
    /// <para>This member is the body's doors (kb/Work PB6906 decision 9): each sentence is a run of the statement emitters' text it opens and closes (as nodes when the run
    /// holds only nodes, <see cref="CodeWriter.StatementRun.CloseAsNodes"/>), the two reads of an independent segment's table are text (kb/Work PB6907), and a method's body
    /// is written behind its header. <see cref="DispatchBody"/> builds the rest as nodes.</para></summary>
    public Block EmitDispatchMethod(BoundProgram bound, CodeWriter w, string? header, int fromPc, int toPc, bool inMethod, int handlerFromPc = 0, int handlerToPc = -1)
    {
        if (inMethod != header is not null)
            throw new InvalidOperationException("internal: a method's dispatcher is written behind its local function's header, and a program's __Dispatch has none");
        // an OO unit stands in no program class, so it has no tree of its own (TreeEmission): its dispatcher is a fragment of its text
        var b = inMethod ? new EmitBuilder() : ctx.Tree!.Builder;
        UnconvertedStatements Text(string line)
        {
            var run = w.OpenStatements();
            w.Line(line);
            return run.Close();
        }
        var doors = new BodyDoors(
            Sentence: sentence =>
            {
                var run = w.OpenStatements();
                bool terminated = statements.EmitStatementList(sentence);
                return (run.CloseAsNodes(b), terminated);
            },
            // The segment table __SegOf is AlterSwitchEmitter's ReadOnlySpan<byte> property, whose indexer a node reaches only through the address of the
            // property's value, a temporary C# names and the tree cannot (kb/Work PB6907): its reads stay text.
            SegmentEnter: () => Text("if (__SegOf[__pc] != __seg) __EnterSegment(__SegOf[__pc]);"),
            SegmentLastUsed: () => Text("if (__lastUsed && (uint)__pc < (uint)__N) __seg = __SegOf[__pc];"));
        Block dispatcher = DispatchBody(bound, b, doors, fromPc, toPc, inMethod, handlerFromPc, handlerToPc);
        if (header is not null)
        {
            w.Line(header);
            w.Node(dispatcher);
        }
        return dispatcher;
    }

    /// <summary>The doors of a dispatch body (<see cref="EmitDispatchMethod"/>): a sentence's statements and whether they end by transferring control, and an independent
    /// segment's two reads of its table.</summary>
    private sealed record BodyDoors(
        Func<IReadOnlyList<BoundStatement>, (ImmutableArray<EmitStmt> Statements, bool Terminated)> Sentence,
        Func<UnconvertedStatements> SegmentEnter,
        Func<UnconvertedStatements> SegmentLastUsed);

    /// <summary>The dispatch body <see cref="EmitDispatchMethod"/> describes, as nodes built with <paramref name="b"/>; its sentences and the segment table's reads arrive
    /// through <paramref name="doors"/>.</summary>
    private Block DispatchBody(BoundProgram bound, EmitBuilder b, BodyDoors doors, int fromPc, int toPc, bool inMethod, int handlerFromPc, int handlerToPc)
    {
        var self = inMethod ? null : ctx.Tree!.Self;
        using var shell = b.Family(EmitFamily.ProgramShell);
        // Each dispatch method owns its transfer label: a `goto` may not leave the C# member it is written in, and
        // an OO method's __MDispatch is a LOCAL FUNCTION (design SSOT §9.10), so the program's label is not in
        // scope there. Save/restore keeps a nested emission (a class unit emitted while a program is open) honest.
        var savedXfer = dispatchState.BeginTransferScope(dispatchState.DispatchName == "__Dispatch" ? "__xfer" : "__mxfer");
        // §1985:XVI.1.4.3 (kb/Work PB5084): a call returns control to the caller's segment in its LAST-USED state, so the
        // caller's __seg is restored however the call ends, and every pc entered from another segment enters that segment.
        bool segmentEntry = dispatchState.SegmentEntry && !inMethod;
        int count = bound.Paragraphs.Count;   // the class's __N in a method: one pc space
        var pc = b.NewLocal("__pc", Int);
        var atExit = b.NewLocal("__atExit", Bool);
        EmitExpr Pc() => b.Load(b.LocalAt(pc));
        EmitExpr ExitPc() => b.Load(b.ParamAt(1, "__exitPc", Int));

        SwitchSection Case(int i)
        {
            dispatchState.CurrentPc = i;
            string paraName = bound.Paragraphs[i].CobolName;   // "" for the paragraph-name-OMITTED paragraph (§2023:14.4.3)
            // An appended Format-3 handler pc-range (imp-2/3/4): mark the region so an EXIT PERFORM in
            // its body throws ExitPerformSignal to the owning PERFORM boundary (§2023:14.9.14.4 GR4), not a
            // dispatcher break. Owner = F3HandlerOwners[i − base] (the PerformId).
            bool isHandler = bound.F3HandlerBasePc is int hb && i >= hb;
            var f3saved = isHandler
                ? dispatchState.SetF3Region(F3Region.Handler, bound.F3HandlerOwners![i - bound.F3HandlerBasePc!.Value])
                : default;
            var body = new List<EmitStmt>();
            // X3.23-1985 USE FOR DEBUGGING (VCR Table 7 row 7.17): a debug SUBJECT procedure fires
            // its debugging declarative just BEFORE its own body — populate DEBUG-ITEM from the
            // transfer cause (__dbgCause, set by whatever transferred control here) and run the
            // section over its bounded pc range.
            // One procedure-name is one trigger (§1985:XV.3.2.4 GR3a): a section subject and the paragraph subject
            // of its first paragraph are two, the section first, each under its own name.
            if (dispatchState.DebugActive)
                foreach (var subj in dispatchState.DebugByPc[i].OrderByDescending(s => s.IsSection))
                    body.Add(b.Do(b.Call(RunDebugMethod(self!), This(b, self!),
                        b.Constant(Str, subj.SubjectName), b.Constant(Int, subj.SourceLine), b.Constant(Int, subj.SectionStartPc), b.Constant(Int, subj.SectionEndPc),
                        b.Constant(Int, subj.IsSection ? subj.SubjectPc : 0), b.Constant(Int, subj.IsSection ? subj.SubjectEndPc : -1))));
            bool terminated = EmitParagraphBody(bound.Paragraphs[i], i, body);
            if (!terminated)
            {
                // Sequential fall-through into pc+1 is DEBUG-CONTENTS "FALL THROUGH"; DEBUG-LINE is
                // this paragraph's LAST statement (the causing statement that fell through, DB101A
                // FALL-THROUGH-TEST :403-407).
                body.AddRange(dispatchState.DebugCauseNodes(b, self, "FallThrough", bound.Paragraphs[i].SourceLine));
                body.Add(Set(b, b.LocalAt(pc), b.Constant(Int, i + 1)));   // the section completes: control leaves the switch
            }
            if (isHandler) dispatchState.RestoreF3Region(f3saved);
            body[0] = b.Commented(body[0], paraName.Length == 0 ? "(sentences without a paragraph-name)" : paraName, CommentPlacement.OwnLine);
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
            // control enters another segment (§1985:XVI.1.4.3); the segment table's reads are text (EmitDispatchMethod)
            AddRun(loop, doors.SegmentEnter());
        }
        loop.Add(b.Commented(b.LocalDecl(atExit, b.Binary(BinaryOp.Equal, Pc(), ExitPc())), "captured before the body overwrites __pc"));
        loop.Add(b.Switch(Pc(), sections.ToImmutable(), b.Block(Set(b, b.LocalAt(pc), b.Constant(Int, count)))));
        // The ONE dispatcher exit (kb/Work PB405): every statement that transfers control out of a
        // paragraph body sets __pc and jumps HERE, so no lowered C# container (an inline PERFORM's loop,
        // a GO TO … DEPENDING switch) can capture the jump the way a bare `break` was captured, and the
        // paragraph's fall-through epilogue — which is BEFORE this label, inside the case — can no longer
        // overwrite a target the statement set. Planted only when a transfer was rendered, so a
        // transfer-free unit's generated source is unchanged.
        if (dispatchState.TransferUsed)
            loop.Add(b.Commented(b.Label(b.NewLabel(dispatchState.TransferLabel)),
                "a transfer of control out of a paragraph (ISO §2023:14.9.14.4 GR6/GR7, §2023:14.9.17.4, §2023:14.9.19.4 GR4/GR6, §2023:14.9.33.4 GR3)"));
        // a named THRU exit paragraph COMPLETED (an explicit GO TO cleared __atExit — §2023:14.6.3 rule 1)
        loop.Add(b.If(b.Logical(LogicalOp.AndAlso, b.Load(b.LocalAt(atExit)), b.Binary(BinaryOp.Equal, Pc(), b.Binary(BinaryOp.Add, ExitPc(), b.Constant(Int, 1)))),
            b.Block(b.Return(Pc()))));
        // ⛔ CONTROL THAT RUNS PAST THE ELEMENT'S LAST PARAGRAPH WITHOUT COMPLETING THIS CALL'S RANGE EXECUTES
        // THE IMPLICIT GOBACK (kb/Work PB3511). §2023:14.6.3: "There is also no next executable statement after the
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
        var run = new List<EmitStmt> { b.LocalDecl(pc, b.Load(b.ParamAt(0, "__startPc", Int))) };
        // An implicit transfer from the control mechanism of an iterative PERFORM (its second and later executions of the
        // range) enters the independent segment in its last-used state: the call starts in the range's own segment, so
        // the loop head below sees no change of segment and resets nothing (§1985:XVI.1.4.3; kb/Work PB5380). The segment table stays text, as above.
        if (segmentEntry && dispatchState.DispatchName == "__Dispatch")
        {
            AddRun(run, doors.SegmentLastUsed());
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

        // Emit a paragraph body SENTENCE by sentence into body, each sentence a run of the statement emitters' text. When the paragraph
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
                string? label = needLabels && !last ? $"__sent{pc}_{k}" : null;
                dispatchState.SentenceEndLabel = label;
                // Unlike intra-sentence dead code, a LABELLED sentence boundary is reachable via NEXT SENTENCE even
                // after an unconditional transfer — so only skip remaining sentences when no labels exist.
                if (terminated && !needLabels) break;
                var (sentence, ends) = doors.Sentence(sentences[k]);
                terminated = ends;
                body.AddRange(sentence);
                if (label is not null) body.Add(b.Label(b.NewLabel(label)));
            }
            dispatchState.SentenceEndLabel = null;
            return terminated;
        }
    }

    /// <summary>The debug trigger runner <c>__RunDebug</c> of the program class, by its declared signature (<see cref="EmitDebugRunner"/>), its section bounds optional.</summary>
    private static MethodRef RunDebugMethod(ModuleType self) =>
        new(self, "__RunDebug", [Str, Int, Int, Int, Int, Int], Void, false, 0, MethodRole.Ordinary, [new(4, "__ss", 0), new(5, "__se", -1)], false);

    /// <summary>Emit the X3.23-1985 debug trigger runner (VCR Table 7 row 7.17): space-fill DEBUG-ITEM, set
    /// DEBUG-LINE/DEBUG-NAME/DEBUG-CONTENTS for the triggering occurrence, then run the debugging declarative body
    /// over the bounded pc range. Guarded by the OBJECT-TIME switch (<c>RunUnit.DebugMode</c>, default ON — the CCVS
    /// posture) and by the causing statement's place: a statement appearing in a debugging section causes no debugging section (§1985:XV.3.2.4 GR1;
    /// <see cref="EmitterState.EmitDebugCause"/> records it at each transfer), so a statement of a USE procedure the section PERFORMs does (kb/Work
    /// PB5292). Emitted ONLY for a debug-active program.</summary>
    private IEnumerable<EmitMember> EmitDebugRunner(EmitBuilder b, ModuleType self)
    {
        var cause = RuntimeRefs.Types.DebugCause;
        FieldPlace F(string name, EmitType type) => Field(b, self, name, type);
        EmitExpr P(int index, string name, EmitType type) => b.Load(b.ParamAt(index, name, type));
        EmitExpr DebugMode() => b.Call(RuntimeRefs.RunUnit.get_DebugMode, b.Call(RuntimeRefs.RunUnit.get_Current, null));

        // The debugging section runs over its bounded range; the trigger's state it found is restored however the section ends. The section's own PERFORMs and GO TOs
        // set the cause of the transfer they make; the cause this trigger found is the next trigger's too when one procedure-name pair shares the pc (a section and its
        // first paragraph, §1985:XV.3.2.4 GR3a), so it is restored.
        (List<EmitStmt> Saves, List<EmitStmt> Restores) Saved(params (string Field, EmitType Type, string Local, EmitExpr? Restore)[] state)
        {
            var saves = new List<EmitStmt>();
            var restores = new List<EmitStmt>();
            foreach (var (field, type, name, restore) in state)
            {
                var local = name.Length == 0 ? null : b.NewLocal(name, type);
                if (local is not null) saves.Add(b.LocalDecl(local, b.Load(F(field, type))));
                restores.Add(Set(b, F(field, type), restore ?? b.Load(b.LocalAt(local!))));
            }
            return (saves, restores);
        }

        // __RunDebug(string __nm, int __subjLine, int __ds, int __de, int __ss = 0, int __se = -1)
        var runDebug = new List<EmitStmt>
        {
            b.Commented(b.If(b.Unary(UnaryOp.Not, DebugMode()), b.Block(b.Return())), "the X3.23-1985 object-time debug switch (default ON)"),
            // ⛔ THIS GUARD IS NOT §2023:14.9.49.4 GR2's, and deliberately raises no EC-FLOW-USE (kb/Work
            // PB368 asked the question of both guards). The two are EDITION-DISJOINT: USE FOR DEBUGGING is the
            // X3.23-1985 declarative ISO 2002 deleted (`use-for-debugging-removed-2002`, COBOL0902), and
            // EC-FLOW-USE is a 2002 EC-model name — at --std 85 there is no exception-name to set, and at 2002+
            // there is no debugging declarative to re-enter. GR2's guard is EmitRunUseBody's. This one is
            // §1985:XV.3.2.4 GR1's, asked of the statement that transferred control here.
            b.If(b.Load(F(DispatchState.DebugInSectionField, Bool)), b.Block(b.Return())),
            // A SECTION subject (__ss..__se, its own pcs) is executed when control reaches it from outside: a transfer made from one of its own
            // paragraphs, a loop back to its first, is not (§1985:XV.3.2.4 GR3 a; kb/Work PB5414).
            b.If(b.Logical(LogicalOp.AndAlso,
                    b.Binary(BinaryOp.GreaterOrEqual, b.Load(F(DispatchState.DebugFromField, Int)), P(4, "__ss", Int)),
                    b.Binary(BinaryOp.LessOrEqual, b.Load(F(DispatchState.DebugFromField, Int)), P(5, "__se", Int))),
                b.Block(b.Return())),
        };
        // DEBUG-LINE: START PROGRAM has no causing statement — it is the subject's own first executable
        // statement (DB101A START-PROGRAM-TEST :257-264); every other cause is the causing (transferring)
        // statement, carried in __dbgLine by the transfer site.
        var line = b.NewLocal("__line", Int);
        runDebug.Add(b.LocalDecl(line, b.Conditional(
            b.Binary(BinaryOp.Equal, b.Load(F(DispatchState.DebugCauseField, cause)), b.Constant(cause, (int)DebugCause.StartProgram)),
            P(1, "__subjLine", Int), b.Load(F(DispatchState.DebugLineField, Int)))));
        runDebug.Add(b.Do(b.Call(RuntimeRefs.DebugItem.Populate, b.Load(F(DebugItemField, RuntimeRefs.Types.DebugItem)),
            b.Load(b.LocalAt(line)), P(0, "__nm", Str), b.Load(F(DispatchState.DebugCauseField, cause)))));
        var (saves, restores) = Saved(
            (DispatchState.DebugCauseField, cause, "__savedCause", null), (DispatchState.DebugLineField, Int, "__savedLine", null),
            (DispatchState.DebugFromField, Int, "__savedFrom", null), (DebugRaisedInSectionField, Bool, "__savedRaised", null),
            (DispatchState.DebugInSectionField, Bool, "", b.Constant(Bool, false)));
        runDebug.AddRange(saves);
        runDebug.Add(b.Try(b.Block(BoundedDispatch(b, self, P(2, "__ds", Int), P(3, "__de", Int))), [], b.Block([.. restores])));
        yield return b.Stamp(new MethodDecl("__RunDebug",
            [Param(b, "__nm", Str), Param(b, "__subjLine", Int), Param(b, "__ds", Int), Param(b, "__de", Int), Param(b, "__ss", Int, b.Constant(Int, 0)), Param(b, "__se", Int, b.Constant(Int, -1))],
            Void, Nullability.Oblivious, false, Visibility.Private, b.Block([.. runDebug]), []));

        // The data-name, ALL REFERENCES OF and cd-name triggers (docs/CONTROL_FLOW_DESIGN.md D20), named __DebugReady so a fire evaluates its
        // DEBUG-CONTENTS operand only when the section will run. The planner gives a statement of a debugging section no fire (§1985:XV.3.2.4 GR1),
        // so no run-time guard stands in for it: a statement of a USE procedure the section PERFORMs does run the section that monitors what it changes.
        yield return b.Stamp(new PropertyDecl("__DebugReady", Bool, Nullability.Oblivious, false, Visibility.Private,
            b.Block(b.Commented(b.Return(DebugMode()), "the object-time switch"))));

        // __RunDebugRef(int __line, string __nm, string __contents, int __ds, int __de, params long[] __occ)
        var occurrences = new ArrayType(new PrimitiveType(Primitive.Int64));
        var runRef = new List<EmitStmt>
        {
            b.Do(b.Call(RuntimeRefs.DebugItem.PopulateReference, b.Load(F(DebugItemField, RuntimeRefs.Types.DebugItem)),
                P(0, "__line", Int), P(1, "__nm", Str), P(2, "__contents", Str), P(5, "__occ", occurrences))),
        };
        (saves, restores) = Saved(
            (DispatchState.DebugCauseField, cause, "__savedCause", null), (DispatchState.DebugLineField, Int, "__savedLine", null),
            (DispatchState.DebugFromField, Int, "__savedFrom", null), (DispatchState.DebugInSectionField, Bool, "__savedIn", null),
            (DebugRaisedInSectionField, Bool, "__savedRaised", null));
        // the restores in the text's order: the cause, the line, the source pc, the raised-in-section mark, then the in-section mark
        runRef.AddRange(saves);
        runRef.Add(b.Try(b.Block(BoundedDispatch(b, self, P(3, "__ds", Int), P(4, "__de", Int))), [], b.Block(restores[0], restores[1], restores[2], restores[4], restores[3])));
        yield return b.Stamp(new MethodDecl("__RunDebugRef",
            [Param(b, "__line", Int), Param(b, "__nm", Str), Param(b, "__contents", Str), Param(b, "__ds", Int), Param(b, "__de", Int), Param(b, "__occ", occurrences, isParams: true)],
            Void, Nullability.Oblivious, false, Visibility.Private, b.Block([.. runRef]), []));
    }

    /// <summary>Emit the USE-declaratives machinery (ISO §2023:14.9.49; emitted ONLY when the program declares USE
    /// procedures — a declarative-free program's generated source is byte-identical): the per-section
    /// re-entrancy guards (GR2 — instance state, reset by a fresh activation instance §2023:14.6.2.3.2), the
    /// <c>__RunUse</c> bounded-dispatch invoker, and the <c>__IoCheck</c> selector (GR3/GR5/GR6 + §2023:9.1.13.1:
    /// after an unsuccessful I-O status not covered by the statement's own AT END / INVALID KEY phrase, run at
    /// most ONE declarative — file-scoped first, then the open-mode scope incl. a file in the process of being
    /// opened).
    /// <para>⛔ THE ONE SELECTION-MACHINERY EMITTER for a program AND an OO method (kb/Work PB1010): a program's members are declarations of its class
    /// (returned); a method whose own declaratives (§2023:14.2.2 SR10 admits them) or Format-3 PERFORM give it a selection scope is <paramref name="asLocal"/>, so every
    /// member below becomes a LOCAL FUNCTION of the emitted method, its body the same nodes behind a header the method's text declares (kb/Work PB6907: the node set has no local
    /// function) — capturing the method's locals (its LINKAGE / LOCAL-STORAGE data, which its USE procedures reference) and
    /// shadowing any class-level funnel of the same name, which is how each raise site in the body reaches the
    /// declaratives of the source element containing it (§2023:14.9.49.4 GR4a) and never a sibling method's.
    /// <paramref name="f3Handlers"/> is the handler slot count above the declarative slots — the unit's own
    /// appended handlers for a program, the CLASS total for a method (the ONE <c>HandlerUseId</c> formula).</para>
    /// <para>This member is the machinery's doors (kb/Work PB6906 decision 9): the exception-statements family's selectors, which <see cref="EcEmitter"/> still writes as text
    /// between its node members, and an OO method's local functions, their headers and the calls of its local <c>__RunUse</c> and <c>__MDispatch</c> (kb/Work PB6907).
    /// <see cref="UseMachinery"/> builds the rest as nodes.</para></summary>
    public ImmutableArray<EmitMember> EmitUseMachinery(IReadOnlyList<BoundDeclarative> decls, int f3Handlers, bool hasIoChecked,
        bool hasF3Perform, CodeWriter w, bool asLocal)
    {
        UnconvertedStatements Text(string line)
        {
            var run = w.OpenStatements();
            w.Line(line);
            return run.Close();
        }
        // The exception-statements family's selectors (EcEmitter), text: a run of members of a program class, or local functions in a method's text.
        // __EcDispatch and __IoCheckEc of a program class are node members (kb/Work PB6908), each standing between the runs of text where it was written.
        ImmutableArray<EmitMember> Selectors()
        {
            var members = ImmutableArray.CreateBuilder<EmitMember>();
            var selectors = asLocal ? null : w.OpenMembers();
            void Member(MethodDecl? node)
            {
                if (node is null) return;
                members.AddRange(selectors!.Close());
                members.Add(node);
                selectors = w.OpenMembers();
            }
            if (decls.Any(d => d.EcEntries is not null)) Member(ec.EmitDispatchSelector(decls, w, asLocal));
            if (decls.Any(d => d.Eo is not null)) ec.EmitObjDispatchSelector(decls, w, asLocal);   // F4 (EC-OO)
            if (hasIoChecked) Member(ec.EmitIoCheckEc(decls, w, asLocal));
            if (ecState.UnitHasF3Perform) ec.EmitPerformInterceptor(w, asLocal);   // __EcPerform + __RunF3 (§2023:14.9.28 F3 interceptor)
            if (selectors is not null) members.AddRange(selectors.Close());
            return members.ToImmutable();
        }
        void LocalFunction(string header, Block body)
        {
            w.Line(header);
            w.Node(body);
        }
        var local = !asLocal ? null : new LocalUseText(
            Guards: guards => w.Node(guards),
            RunUse: (body, ecModel) => LocalFunction($"{(ecModel ? "int" : "void")} __RunUse(int __id, int __startPc, int __endPc)", body),
            IoCheck: (body, ecInt) => LocalFunction($"{(ecInt ? "int" : "bool")} __IoCheck(string __f, bool __atEnd, bool __invKey)", body),
            RunUseCase: (i, ecInt) => Text(ecInt ? $"return {dispatchState.RunUseCall(i, decls[i].Range)};" : $"{dispatchState.RunUseCall(i, decls[i].Range)}; return true;"),
            MethodDispatch: () => Text($"{dispatchState.DispatchName}(__startPc, __endPc);"));
        return UseMachinery(decls, f3Handlers, hasIoChecked, hasF3Perform, new UseDoors(Selectors, local));
    }

    /// <summary>The doors of the USE machinery (<see cref="EmitUseMachinery"/>): the selectors' members (none in a method, whose selectors are its text), and an OO method's
    /// text, or null for a program class.</summary>
    private sealed record UseDoors(Func<ImmutableArray<EmitMember>> Selectors, LocalUseText? Local);

    /// <summary>An OO method's selection machinery is local functions of its text (kb/Work PB6907): the guard array's declaration, <c>__RunUse</c> and <c>__IoCheck</c> behind
    /// their headers (each with its EC-model form), a case's run of its declarative by the local <c>__RunUse</c> (declarative, EC model), and the call of the local dispatcher.</summary>
    private sealed record LocalUseText(
        Action<EmitStmt> Guards,
        Action<Block, bool> RunUse,
        Action<Block, bool> IoCheck,
        Func<int, bool, EmitStmt> RunUseCase,
        Func<EmitStmt> MethodDispatch);

    /// <summary>The USE machinery <see cref="EmitUseMachinery"/> describes, as nodes: a program class's members, returned; an OO method's, handed to
    /// <paramref name="doors"/>' <see cref="UseDoors.Local"/> text in the order they stand.</summary>
    private ImmutableArray<EmitMember> UseMachinery(IReadOnlyList<BoundDeclarative> decls, int f3Handlers, bool hasIoChecked, bool hasF3Perform, UseDoors doors)
    {
        bool asLocal = doors.Local is not null;
        var members = ImmutableArray.CreateBuilder<EmitMember>();
        var b = asLocal ? new EmitBuilder() : ctx.Tree!.Builder;   // an OO method stands in no program class: its local functions are fragments of its text
        var self = asLocal ? null : ctx.Tree!.Self;
        using var shell = b.Family(EmitFamily.ProgramShell);
        var guards = asLocal ? b.NewLocal(DispatchState.UseActiveField, Flags) : null;
        EmitPlace UseActive() => guards is { } local ? b.LocalAt(local) : Field(b, self!, DispatchState.UseActiveField, Flags);
        // The exception-checking (Format-3) PERFORM handler bodies (imp-2/3/4) are appended pc-ranges invoked by the
        // SAME __RunUse; each needs a __useActive slot above the declarative slots (§2023:14.9.28.4 GR17). H is 0 until the
        // pc-range synthesis wave, so a non-F3-PERFORM unit's array is byte-identical.
        if (decls.Count > 0 || hasF3Perform)
        {
            var size = b.NewArray(Bool, b.Constant(Int, decls.Count + f3Handlers));   // §2023:14.9.49.4 GR2 re-entrancy guards
            if (doors.Local is { } guardsText) guardsText.Guards(b.LocalDecl(guards!, size));
            else members.Add(b.Stamp(new FieldDecl(DispatchState.UseActiveField, Flags, Nullability.Oblivious, false, true, Visibility.Private, [], size)));
            // The EC-model form (an EC-model group): __RunUse RETURNS the declarative's resume action (the dispatch result
            // protocol — EcEmitter): a RESUME statement unwinds via ResumeSignal (§2023:14.9.33; the
            // StopRun/ProgramReturn exception-as-control precedent) and __RunUse converts it to the
            // action; normal completion is -1 (§2023:14.6.13.1.2). An EC-free build keeps the void form.
            bool ecModel = ecState.Active;
            var body = EmitRunUseBody(self, UseActive, ecModel, inMethod: asLocal);
            if (doors.Local is { } runUseText) runUseText.RunUse(body, ecModel);
            else members.Add(b.Stamp(new MethodDecl("__RunUse", [Param(b, "__id", Int), Param(b, "__startPc", Int), Param(b, "__endPc", Int)], ecModel ? Int : Void,
                Nullability.Oblivious, false, Visibility.Private, body, [])));
        }
        members.AddRange(doors.Selectors());   // the exception-statements family's selectors (EmitUseMachinery)
        if (!dispatchState.UseDecls) return members.ToImmutable();   // an EC-only program (no F1/F2 declaratives) needs no plain __IoCheck hooks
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
        var ioCheck = IoCheckBody(self, decls, ecInt);
        if (doors.Local is { } ioCheckText) ioCheckText.IoCheck(ioCheck, ecInt);
        else members.Add(b.Stamp(new MethodDecl("__IoCheck", [Param(b, "__f", Str), Param(b, "__atEnd", Bool), Param(b, "__invKey", Bool)], ecInt ? Int : Bool,
            Nullability.Oblivious, false, Visibility.Private, ioCheck, [])));
        return members.ToImmutable();

        // The body of __IoCheck(string __f, bool __atEnd, bool __invKey): no declarative for a successful status (ISO §2023:14.9.49.4 GR6) or one the
        // statement's own AT END or INVALID KEY phrase covers (§2023:9.1.13.1); else the file-name and open-mode tiers; else the outward walk.
        Block IoCheckBody(ModuleType? self, IReadOnlyList<BoundDeclarative> decls, bool ecInt)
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
            // the determination is written once, on UseTierEmitter itself (kb/Work PB344). Its cases are nodes (kb/Work PB6908).
            // A case runs its declarative through __RunUse: `return __RunUse(…);` under the EC model, else `__RunUse(…); return true;`. An OO method's __RunUse is a local
            // function, which no node names (kb/Work PB6907), so there the case is a run of its text.
            ImmutableArray<EmitStmt> Run(int i)
            {
                if (self is null) return [doors.Local!.RunUseCase(i, ecInt)];
                var call = dispatchState.RunUseNode(b, self, i, decls[i].Range, ecState.Active);
                return ecInt ? [b.Return(call)] : [b.Do(call), b.Return(b.Constant(Bool, true))];
            }
            body.AddRange(UseTierEmitter.EmitScopeTiers(b, decls, () => b.Load(b.ParamAt(0, "__f", Str)), self ?? UnitSelf(), Run));
            // No local declarative qualified — walk OUTWARD to the nearest containing program with a USE GLOBAL
            // declarative (ISO §2023:14.9.49.4 GR4b: "a qualifying declarative with the GLOBAL attribute in the next
            // inclusive directly containing source element", repeated outward). The declarative executes in the
            // DECLARING program's instance — its data (§2023:8.4.6.2) — via the container's __RunGlobalUse (whose
            // RESUME, if any, resolves in the DECLARING program's own dispatch, never this one's pc space).
            if (dispatchState.OuterGlobalUse)
            {
                if (self is null || dispatchState.OuterClass is not { } container)
                    throw new InvalidOperationException("internal: the outward USE GLOBAL walk is a contained program's, and this unit is no program class contained in another");
                var outer = new ModuleType(container);
                var walk = b.Call(new MethodRef(outer, "__RunGlobalUse", [Str], Bool, false, 0), b.Load(Field(b, self, "__outer", outer)), file);
                body.Add(b.If(walk, b.Block(ecInt ? b.Return(b.Constant(Int, DispatchResult.Normal)) : b.Return(b.Constant(Bool, true)))));
            }
            // no qualifying declarative (the __EcDispatch convention)
            body.Add(ecInt ? b.Return(b.Constant(Int, DispatchResult.NoHandler)) : b.Return(b.Constant(Bool, false)));
            return b.Block([.. body]);
        }

        // The shared __RunUse(int __id, int __startPc, int __endPc) body (bounded-dispatch invoker, ISO §2023:14.9.49.4 GR2 re-entrancy guard): the dispatch it
        // runs is DispatchState.DispatchName's — the program's __Dispatch (a node), or a method's local __MDispatch (text: no node names a local
        // function) — so the ONE body serves both scopes. ecModel = the int RESUME-returning form (an EC-model group) vs the void form;
        // inMethod = the method-local form, whose EXIT/GOBACK signal is MethodReturn; useActive is the guard array, the program
        // class's field or the method's local.
        // ⛔ THE GUARD IS THE RAISE SITE (kb/Work PB368). §2023:14.9.49.4 GR2's sole normative content is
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
                if (self is not null) return BoundedDispatch(b, self, b.Load(b.ParamAt(1, "__startPc", Int)), b.Load(b.ParamAt(2, "__endPc", Int)));
                return doors.Local!.MethodDispatch();   // a method's dispatcher is a local function, which no node names
            }
            EmitStmt Release() => Set(b, Slot(), b.Constant(Bool, false));
            var normal = b.Constant(Int, DispatchResult.Normal);
            // The void form belongs to an EC-FREE group (EmitUseMachinery picks it on !ecState.Active), and enabling
            // EC-FLOW-USE checking anywhere makes the group EC-active by construction — EcNameSetBinder.EcWrap binds a
            // BoundEcChecked for it, which is EcFeatures.HasChecked. So the void arm provably cannot need the raise,
            // and skipping it there keeps a declarative-bearing EC-free program byte-identical (SSOT §18.16).
            int decls = ecModel ? dispatchState.DeclCount : 0;
            bool handlers = dispatchState.F3HandlerBasePc is not null;   // the id test is emitted only where handler slots exist; with none, every id is a declarative
            EmitExpr IsDeclarative(int count) => b.Binary(BinaryOp.Less, Id(), b.Constant(Int, count));
            EmitStmt Decline() => ecModel ? b.Return(b.Constant(Int, DispatchResult.Normal)) : b.Return();
            var body = new List<EmitStmt>();
            if (decls > 0)
            {
                EmitStmt raise = b.Do(b.Call(RuntimeRefs.ExceptionState.FlowUseError, null, b.Concat(
                    b.Constant(Str, "USE declarative "), b.Call(RuntimeRefs.Int32.ToString_, b.AddressOf(b.ParamAt(0, "__id", Int))),
                    b.Constant(Str, " is already active (ISO 14.9.49.4 GR2 - a USE procedure activated during its own execution)"))));
                body.Add(b.If(b.Load(Slot()), b.Block(handlers ? b.If(IsDeclarative(decls), b.Block(raise)) : raise,
                    b.Commented(Decline(), "not re-invoked — the §2023:14.6.13.1.3 #8 outcome when checking is off"))));
            }
            else body.Add(b.If(b.Load(Slot()), b.Block(b.Commented(Decline(), "ISO §2023:14.9.49.4 GR2 — an active USE procedure is not re-invoked"))));
            body.Add(Set(b, Slot(), b.Constant(Bool, true)));
            // §1985:XV.3.2.4 GR21: the USE procedure "that is to be executed" is a debug trigger of its own cause, 'USE PROCEDURE';
            // DEBUG-LINE is the statement that caused it (StatementEmitter records each statement's line). Only a declarative id is a
            // USE procedure: the exception-checking PERFORM's handler ranges share this invoker.
            if (dispatchState.DebugActive)
            {
                // The statement that raised the procedure is a debugging section's or not (§1985:XV.3.2.4 GR1): StatementEmitter records it with the line
                // in a program with a debugging section on a USE procedure, the only one that can run for this cause.
                var cause = RuntimeRefs.Types.DebugCause;
                var record = b.Block(
                    Set(b, Field(b, self!, DispatchState.DebugCauseField, cause), b.Constant(cause, (int)DebugCause.UseProcedure)),
                    Set(b, Field(b, self!, DispatchState.DebugFromField, Int), b.Constant(Int, DispatchState.NoDebugSource)),
                    Set(b, Field(b, self!, DispatchState.DebugInSectionField, Bool), b.Load(Field(b, self!, DebugRaisedInSectionField, Bool))));
                body.Add(handlers ? b.If(IsDeclarative(dispatchState.DeclCount), record) : record);
            }
            if (ecModel)
            {
                // The procedure's statements are OTHER source text than the statement whose raise selected it, and
                // that statement's guard flags are still standing here — so the procedure starts from all-off and each
                // of its statements sets only what its own line enables (§2023:7.3.25.4 GR6; kb/Work PB891). This is also
                // §2023:14.9.28.4 GR14's implicit PUSH ALL + TURN OFF ALL for the F3 handlers imp-2/3/4, which run here.
                var baseline = b.NewLocal("__ckU", RuntimeRefs.Types.CheckingFlags);
                body.Add(b.Commented(b.LocalDecl(baseline, b.Call(RuntimeRefs.ExceptionState.PushAllCheckingOff, null)), "the procedure's checking baseline (§2023:7.3.25.4 GR6)"));
                EmitStmt Restore() => b.Do(b.Call(RuntimeRefs.ExceptionState.RestoreChecking, null, b.Load(b.LocalAt(baseline))));
                var signal = b.NewLocal("__rs", RuntimeRefs.Types.ResumeSignal);
                EmitExpr Resumed() => b.Call(RuntimeRefs.ResumeSignal.get_TargetPc, b.Load(b.LocalAt(signal)));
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
                    var token = b.NewLocal("__tok", Int);
                    var action = b.NewLocal("__act", Int);
                    var enter = b.Call(RuntimeRefs.ExceptionState.EnterDeclarative, null, Scope());
                    body.Add(b.Commented(b.LocalDecl(token, handlers ? b.Conditional(IsDeclarative(decls), enter, b.Constant(Int, -1)) : enter),
                        "the declarative's activation record (§2023:14.6.13.1.2 1))"));
                    body.Add(b.LocalDecl(action));
                    var fellOff = b.Conditional(b.Call(RuntimeRefs.ExceptionState.DeclarativeNotNormal, null, b.Load(b.LocalAt(token))),
                        b.Constant(Int, DispatchResult.NotNormal), normal);
                    body.Add(b.Try(
                        b.Block(Dispatch(), b.Commented(Set(b, b.LocalAt(action), fellOff),
                            "fell off its end: normal completion unless a fatal exception occurred within its scope (§2023:14.6.13.1.2 1))")),
                        [
                            b.Catch(RuntimeRefs.Types.ResumeSignal, signal, null, b.Block(b.Commented(Set(b, b.LocalAt(action), Resumed()), "RESUME (§2023:14.9.33) — the resume action"))),
                            // EXIT PROGRAM / GOBACK (and an automatic propagation's return) leave the declarative by the element's
                            // return signal — a completion that is not normal (§2023:14.6.13.1.2 GR1) that the §2023:14.9.40.4 GR17 question
                            // below never sees. The filter asks it on the way out and declines (CobolSort.UseProcedureExited):
                            // another element's active SORT is then terminated once this activation has returned (kb/Work PB1177).
                            UseProcedureExitFilter(b, Scope, inMethod, handlers ? IsDeclarative(decls) : null),
                        ],
                        b.Block(b.Do(b.Call(RuntimeRefs.ExceptionState.LeaveDeclarative, null, b.Load(b.LocalAt(token)))), Release(), Restore())));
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
                // The EC-free __RunUse's activation record of a declarative (kb/Work PB6883): the EC model opens one to answer
                // §2023:14.6.13.1.2 GR1; an EC-free group opens it too, so the I-O status trace (IoStatusTrace) knows whether the run
                // unit is inside a USE procedure when it goes on, whatever the edition. Every id of an EC-free group is a declarative.
                var token = b.NewLocal("__tok", Int);
                body.Add(b.Commented(b.LocalDecl(token, b.Call(RuntimeRefs.ExceptionState.EnterDeclarative, null, Scope())), "the declarative's activation record (kb/Work PB6883)"));
                var leave = b.Block(b.Do(b.Call(RuntimeRefs.ExceptionState.LeaveDeclarative, null, b.Load(b.LocalAt(token)))), Release());
                // An EC-FREE group's declarative completes not normally only by EXIT PROGRAM / GOBACK / STOP — RESUME and
                // the fatal-in-scope mark are EC-model facts — and the first two are §2023:14.9.40.4 GR17's question when another
                // element's SORT is active (kb/Work PB1177). GR17 arrives with the 2002 exception model, so a 1985 program's
                // void form keeps its shape.
                body.Add(ctx.Data.DialectLevel >= 2002
                    ? b.Try(b.Block(Dispatch()), [UseProcedureExitFilter(b, Scope, inMethod, null)], leave)
                    : b.Try(b.Block(Dispatch()), [], leave));
            }
            return b.Block([.. body]);
        }
    }

    /// <summary>The declining exception filter a declarative's <c>__RunUse</c> puts on its element's return signal —
    /// <c>MethodReturn</c> in a method, <c>ProgramReturn</c> otherwise — for §2023:14.9.40.4 GR17 (kb/Work PB1177): an EXIT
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
