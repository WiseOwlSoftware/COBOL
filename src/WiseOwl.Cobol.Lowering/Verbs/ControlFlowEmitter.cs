// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE CONTROL-FLOW STATEMENTS AS EMIT-TREE NODES (kb/Work PB6838 plan r2 package 2-7; DESIGN-emit-tree.md section 4): GO TO, GO TO … DEPENDING, EXIT PARAGRAPH, EXIT SECTION, EXIT PERFORM
/// [CYCLE], NEXT SENTENCE, IF, and the inline and out-of-line PERFORM in every control form (once, TIMES, UNTIL with TEST BEFORE or AFTER, VARYING … AFTER, UNTIL EXIT). A statement's
/// lowering returns its list of nodes; a transfer out of a paragraph is a store to the dispatch method's <c>__pc</c> and a <see cref="Goto"/> of its
/// transfer label (<see cref="DispatchState.TransferOutNodes"/>), a PERFORM's EXIT PERFORM and CYCLE targets are labels the loop plants (<see cref="DispatchState.LabelNamed"/>), and a
/// loop that ends in the middle of its body (the debugging phases' TEST, the TEST AFTER of a VARYING level) ends by a <see cref="Goto"/> of a label after it, since the tree has no
/// <c>break</c> that a nested loop could capture. What a statement nests is lowered by its own emitter, which returns its nodes; a condition is taken from
/// <see cref="ConditionRenderer"/>'s nodes (<see cref="ConditionRenderer.Node"/>).
/// </summary>
internal sealed class ControlFlowEmitter(EmitContext ctx, NumericRenderer num, ConditionRenderer cond, DispatchState dispatch, SetEmitter set,
    ReceiverBracketEmitter brackets, IStatementSink statements, DebugTriggerEmitter debug, EcEmitter ec)
{
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Long = new(Primitive.Int64);
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);

    private EmitBuilder B => dispatch.Builder;

    /// <summary>The program class the unit stands in, or null where it stands in none (an OO method).</summary>
    private ModuleType? Self => ctx.Tree?.Self;

    /// <summary>The debugging causes a transfer records for the next USE FOR DEBUGGING trigger (X3.23-1985 VCR 7.17; none when the facility is not active).</summary>
    private ImmutableArray<EmitStmt> Cause(string cause, int line, PcRange? performed = null) => dispatch.DebugCauseNodes(ctx.Element, B, Self, cause, line, performed);

    private EmitExpr Const(int value) => B.Constant(Int, value);

    private EmitExpr Condition(BoundCondition condition) => cond.Node(condition);

    // ── GO TO, EXIT, NEXT SENTENCE ───────────────────────────────────────────────────────────────────────────

    /// <summary>GO TO procedure-name (§2023:14.9.17.4 GR1; X3.23-1985 USE FOR DEBUGGING VCR 7.17: DEBUG-CONTENTS SPACES, DEBUG-LINE the GO TO's own line). ⛔ Every transfer out of a
    /// paragraph leaves through the dispatcher's transfer label (<see cref="DispatchState.ExplicitTransferOutNodes"/>) and never through a bare <c>break</c>, which C# binds to the innermost
    /// lowered container (an inline PERFORM's loop, a DEPENDING switch) rather than to the dispatcher. It is an EXPLICIT transfer: it clears <c>__atExit</c> so a target that physically
    /// follows a PERFORM's exit paragraph is not mistaken for the paragraph completing.</summary>
    public ImmutableArray<EmitStmt> EmitGoTo(BoundGoTo n)
    {
        var b = B;
        using var family = b.Family(EmitFamily.PerformAndGoTo);
        return [.. Cause("Transfer", n.SourceLine), .. dispatch.ExplicitTransferOutNodes(Const(n.TargetPc))];
    }

    /// <summary>EXIT PARAGRAPH (§2023:14.9.14.4 GR6): control passes to "an implicit CONTINUE statement immediately following the last explicit statement of the current paragraph, preceding
    /// any return mechanisms for that paragraph" — pc+1, where the dispatcher's at-exit test fires the paragraph's PERFORM/SORT/USE return. GR6's NOTE names those return mechanisms
    /// (PERFORM, SORT, USE); an INLINE PERFORM is none of them, so an enclosing inline PERFORM has no standing to intercept the transfer. DEBUG-CONTENTS is "FALL THROUGH".
    /// In a WHEN, WHEN OTHER or WHEN COMMON phrase the current paragraph is the one the exception-checking PERFORM is written in (<see cref="SignalHandlerExit"/>).</summary>
    public ImmutableArray<EmitStmt> EmitExitParagraph(BoundExitParagraph n)
    {
        var b = B;
        using var family = b.Family(EmitFamily.PerformAndGoTo);
        if (dispatch.HandlerOwner is { } owner) return [SignalHandlerExit(b, owner, HandlerExit.Paragraph)];
        return [.. Cause("FallThrough", n.SourceLine), .. dispatch.TransferOutNodes(Const(dispatch.CurrentPc + 1))];
    }

    /// <summary>The statement <paramref name="exit"/> in a WHEN, WHEN OTHER or WHEN COMMON phrase, whose code is a pc case of its own run by a nested dispatch: the signal to the
    /// boundary of the exception-checking PERFORM <paramref name="owner"/>, which performs the transfer where the PERFORM is written
    /// (<see cref="ExceptionPerformEmitter.EmitExceptionPerform"/>).</summary>
    private EmitStmt SignalHandlerExit(EmitBuilder b, int owner, HandlerExit exit) =>
        b.Throw(b.New(RuntimeRefs.HandlerExitSignal.New, Const(owner), b.Constant(RuntimeRefs.Types.HandlerExit, (int)exit)));

    /// <summary>EXIT SECTION (§2023:14.9.14.4 GR7): transfer to the unnamed empty paragraph after the section's last paragraph (SectionEndPc+1) from ANY paragraph of the section. When the
    /// enclosing bounded dispatch was entered with its exit AT the section end (PERFORM SECTION / PERFORM … THRU the section end / SORT-or-USE / the top-level end wall), the section's
    /// return mechanism must fire — an explicit <c>return __pc</c> that mirrors the bounded loop's at-exit test (which a MID-section EXIT SECTION cannot reach, since <c>__atExit</c> was
    /// captured for the current pc, not the section end). Otherwise the transfer lands on SectionEndPc+1 exactly as EXIT PARAGRAPH does at a paragraph boundary. The <c>return</c> is
    /// the section's OWN return mechanism (GR7's "preceding any return mechanisms for that section"), a C# <c>return</c> no lowered container can capture, so it needs no label; it is
    /// reached only after <c>__pc</c> is set, which is why the assignment is first.</summary>
    public ImmutableArray<EmitStmt> EmitExitSection(BoundExitSection n)
    {
        var b = B;
        using var family = b.Family(EmitFamily.PerformAndGoTo);
        if (dispatch.HandlerOwner is { } owner) return [SignalHandlerExit(b, owner, HandlerExit.Section)];
        var exitPc = b.Load(b.ParamAt(1, "__exitPc", Int));
        var pc = b.Load(b.LocalAt(dispatch.Frame.Pc));
        EmitStmt returns = b.Commented(b.If(b.Binary(BinaryOp.Equal, exitPc, Const(n.SectionEndPc)), b.Block(b.Return(pc))),
            "§2023:14.9.14.4 GR7 — the section's PERFORM/SORT/USE return");
        return [.. Cause("FallThrough", n.SourceLine), dispatch.SetPcNode(n.SectionEndPc + 1), returns, dispatch.TransferJumpNode()];
    }

    /// <summary>EXIT PERFORM [CYCLE] (§2023:14.9.14.4 GR4/GR5; §2023:14.9.28.4 GR16). Inside a Format-3 PERFORM: imp-1 jumps to the implicit CONTINUE before FINALLY; a handler pc-range
    /// throws <c>HandlerExitSignal</c> (it crosses the nested dispatcher a goto cannot leave); FINALLY jumps to the end label. Inside an ordinary inline PERFORM: EXIT PERFORM jumps past the
    /// loop, leaving EVERY nested VARYING level (§2023:14.9.14.4 GR5a); EXIT PERFORM CYCLE jumps to the loop-control boundary so the VARYING augment and re-test still run (GR5b,
    /// §2023:14.9.28.4 GR13). A bare break or continue exits only the innermost C# loop, wrong for a multi-level VARYING (CA31/CA32).
    /// <para>⛔ THE INVARIANT IS ESTABLISHED AT BIND TIME, SO "NOT INSIDE ANY PERFORM" THROWS. ISO §2023:14.9.14.3 SR8 forbids EXIT PERFORM there and ControlFlowBinder.BindExit refuses that
    /// program, so a <see cref="BoundExitPerform"/> can only reach it from a compiler defect, and a silent fallback would hide it.</para></summary>
    public ImmutableArray<EmitStmt> EmitExitPerform(BoundExitPerform n)
    {
        var b = B;
        using var family = b.Family(EmitFamily.PerformAndGoTo);
        var (region, id) = dispatch.F3Cur;
        EmitStmt jump = region switch
        {
            F3Region.Imp1 => b.Goto(dispatch.LabelNamed(NameStems.ExceptionPerformFinally.At(id))),
            F3Region.Handler => SignalHandlerExit(b, id, HandlerExit.Perform),
            F3Region.Finally => b.Goto(dispatch.LabelNamed(NameStems.ExceptionPerformEnd.At(id))),
            F3Region.Inline => b.Goto(dispatch.LabelNamed(n.Cycle ? NameStems.PerformContinue.At(id) : NameStems.PerformExit.At(id))),
            _ => throw new InvalidOperationException(
                "EXIT PERFORM emitted outside any PERFORM region (ISO §2023:14.9.14.3 SR8 is enforced at bind time by "
                + "ControlFlowBinder.BindExit — reaching this arm means the binder admitted a statement it must refuse)"),
        };
        return [jump];
    }

    /// <summary>NEXT SENTENCE. §2023:14.9.19.4 GR4 (the THEN phrase) and GR6 (the ELSE phrase) state the SAME transfer — "control is transferred to an implicit CONTINUE statement
    /// immediately preceding the next separator period" — and the binder does not record which arm the node came from, so ONE lowering serves both. Within a paragraph that is the label
    /// planted at the sentence boundary; in the LAST sentence there is no following sentence, so the implicit CONTINUE before the separator period IS the paragraph fall-through (pc+1, where
    /// the dispatcher's at-exit check handles a PERFORM return), reached through the dispatcher transfer. (A bare break would be wrong: inside an inline PERFORM it binds to the loop, so
    /// control would resume after END-PERFORM, inside the very sentence GR4/GR6 say to leave.)</summary>
    public ImmutableArray<EmitStmt> EmitNextSentence(BoundNextSentence n)
    {
        var b = B;
        using var family = b.Family(EmitFamily.IfAndEvaluate);
        if (dispatch.SentenceEnd is { } label) return [b.Goto(label.Ref)];
        return [.. Cause("FallThrough", n.SourceLine), .. dispatch.TransferOutNodes(Const(dispatch.CurrentPc + 1))];
    }

    /// <summary>Emit <c>GO TO … DEPENDING ON sel</c> (ISO §2023:14.9.17 Format 2; GR2): a 1-based selector picks a pc; an out-of-range value transfers nowhere and falls through to the
    /// next statement. The selector "shall reference a numeric elementary data item that is an integer" (§2023:14.9.17.3 SR1) and is read through the ONE integer landing, so a P-scaled or
    /// unsigned-wide item selects by VALUE, and narrowed through the SATURATING <c>CobolNum.Position32</c>, so a value past <c>int</c> stays outside 1..n and falls through (a plain cast
    /// would wrap 4294967297 to 1 and go to procedure-name-1). Content that is not numeric transfers nowhere either when checking for EC-DATA-INCOMPATIBLE is off, whatever digits it holds
    /// (<see cref="SendingRef.GoToSelector"/>; D-INCOMPATIBLE-FIXED for 1985). X3.23-1985 USE FOR DEBUGGING (VCR 7.17): an in-range transfer is DEBUG-CONTENTS SPACES, DEBUG-LINE the statement's own line.
    /// <para>The in-range arm is the transfer, and its jump is the dispatcher-transfer idiom, not a <c>break</c>: the statement's own selector switch is a breakable, so a break would leave
    /// the SELECTOR and the transfer would be silently discarded. The after-statement debugging sections of the statements enclosing this one run on that arm only (the fall-through arm
    /// reaches their ordinary fires; X3.23-1985 general rules 5 d and 6 c; <see cref="DebugTriggerEmitter.LandBeforeTransfer"/>).</para></summary>
    public ImmutableArray<EmitStmt> EmitGoToDepending(BoundGoToDepending d)
    {
        var b = B;
        using var family = b.Family(EmitFamily.AlterAndGoToDepending);
        int id = ctx.Names.Ordinal(NameSequence.Depending);
        var selector = b.NewLocal(NameStems.DependingSelector.At(id), Int);
        var declare = b.LocalDecl(selector, NumericRenderer.HostInt32Node(num.AsNum(d.Selector, ReceiverContext.None, SendingRef.GoToSelector)));
        var sections = ImmutableArray.CreateBuilder<SwitchSection>();
        for (int k = 0; k < d.Targets.Count; k++)
            sections.Add(b.Section([k + 1], b.Block([.. Cause("Transfer", d.SourceLine), dispatch.SetPcNode(d.Targets[k])])));   // this section's break is the SELECTOR switch's own
        var dep = b.Load(b.LocalAt(selector));
        var inRange = b.Logical(LogicalOp.AndAlso, b.Binary(BinaryOp.GreaterOrEqual, dep, Const(1)), b.Binary(BinaryOp.LessOrEqual, dep, Const(d.Targets.Count)));
        var owed = debug.LandBeforeTransfer();
        var transfer = b.Commented(b.If(inRange, b.Block([.. owed, .. dispatch.ExplicitTransferJumpNodes()])),
            "in range → explicit transfer (ISO §2023:14.9.17.4 GR2; §2023:14.9.28.4 GR5)");
        return [declare, b.Switch(dep, sections.ToImmutable()), transfer];
    }

    /// <summary>CONTINUE AFTER n SECONDS (§2023:14.9.9.4 GR1): the interval is evaluated ONCE and handed to the runtime on the carrier it evaluated on
    /// (<see cref="NumericRenderer.ContinueAfterNode"/>); the emitter narrows nothing. §2023:14.6.13.1.4: the NONFATAL condition EC-CONTINUE-LESS-THAN-ZERO's USE-declarative selection is
    /// made at the raise point — the runtime reports the raise and the site dispatches; the nonfatal default is to continue, so no throw arm.</summary>
    public ImmutableArray<EmitStmt> EmitContinueAfter(BoundContinueAfter n)
    {
        var b = B;
        using var family = b.Family(EmitFamily.IfAndEvaluate);
        var call = NumericRenderer.ContinueAfterNode(num.Render(n.Seconds, ReceiverContext.None), n.CheckLessThanZero);
        if (!n.CheckLessThanZero) return [b.Do(call)];
        return [b.If(call, b.Block(ec.Select(() => b.Constant(new PrimitiveType(Primitive.String), "EC-CONTINUE-LESS-THAN-ZERO"), terminate: null, out _)))];
    }

    // ── IF ─────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>IF (§2023:14.9.19.4 GR1-3): the THEN statements run when the condition is true, the ELSE statements when it is false. NEXT SENTENCE in either phrase is
    /// <see cref="EmitNextSentence"/>'s.</summary>
    public ImmutableArray<EmitStmt> EmitIf(BoundIf iff)
    {
        var b = B;
        using var family = b.Family(EmitFamily.IfAndEvaluate);
        var test = Condition(iff.Condition);
        var then = b.Block(statements.EmitStatementList(iff.Then).Statements);
        var otherwise = iff.Else.Count > 0 ? b.Block(statements.EmitStatementList(iff.Else).Statements) : null;
        return [b.If(test, then, otherwise)];
    }

    // ── PERFORM ───────────────────────────────────────────────────────────────────────────────────────────

    // EmitPerform(inline:true) brackets the body with a fresh F3Region.Inline(pid) + the __pcont/__pexit labels, so an EXIT PERFORM here targets THIS loop and a nested inline PERFORM
    // (setting its OWN Inline id) targets the inner loop — §2023:14.9.14.4 GR5a "the most closely preceding, and as yet unterminated, inline PERFORM".
    public ImmutableArray<EmitStmt> EmitInlinePerform(BoundInlinePerform p)
    {
        var b = B;
        using var family = b.Family(EmitFamily.PerformAndGoTo);
        return Perform(p.Control, () => statements.EmitStatementList(p.Body).Statements, inline: true);
    }

    /// <summary>An out-of-line PERFORM is a recursive bounded <c>Dispatch(start, end)</c> over the target pc range (the C# call stack is the return-address stack, DESIGN §5.4).
    /// X3.23-1985 USE FOR DEBUGGING (VCR 7.17): every transfer into the range from the PERFORM's control mechanism, the first included, is DEBUG-CONTENTS "PERFORM LOOP"
    /// (§1985:XV.3.2.4 GR20), in every loop form.</summary>
    public ImmutableArray<EmitStmt> EmitOutOfLinePerform(BoundOutOfLinePerform p)
    {
        var b = B;
        using var family = b.Family(EmitFamily.PerformAndGoTo);
        // ⛔ THE SCAFFOLD IS THE STATEMENT; THE RANGE IS ONLY THE BODY (ISO §2023:14.9.28.4 GR4 — "an inline PERFORM statement and an out-of-line PERFORM statement function
        // identically"). An EMPTY specified set (a zero-paragraph section, §2023:14.4.2) therefore emits the SAME loop — GR13 a)'s induction-variable initialization, GR9's once-only
        // count, GR10's condition tests, GR13's augments and the return — around a body that does nothing, and no transfer of control takes place (GR5). It must NOT reach the
        // dispatcher: the return test cannot fire on an empty range, which is why DispatchCallNodes refuses one.
        if (p.Range.IsEmpty)
            return Perform(p.Control, static () => [], inline: false);
        // §1985:XVI.1.4.3: the PERFORM's first execution of the range is an explicit transfer, and every later one an implicit transfer from the control mechanism (§1985:IV.4.4.2 GR1),
        // which enters an independent segment in its last-used state. The flag is unique to this statement and declared where the statement runs, so each execution of the PERFORM
        // starts with its explicit entry; a unit with no independent segment emits no flag.
        var output = new List<EmitStmt>();
        Local? lastUsed = null;
        if (dispatch.SegmentEntry)
        {
            lastUsed = b.NewLocal(ctx.Names.Next(NameStems.SegmentIteration), Bool);
            output.Add(b.Commented(b.LocalDecl(lastUsed, b.Constant(Bool, false)), "false until the range has been entered once (§1985:XVI.1.4.3)"));
        }
        if (ctx.Element.DebugActive)
        {
            // §1985:XV.3.2.4 GR20: "If the transfer of control from the control mechanism associated with a PERFORM statement caused the debugging section ... to be executed": DEBUG-LINE
            // identifies the PERFORM statement (DB101A PERF-ITERATION-TEST :611-617), DEBUG-CONTENTS contains 'PERFORM LOOP'. The control mechanism transfers on EVERY execution of the
            // range (§1985:IV.4.4.2), so the cause is set inside the body, once per execution, and the first one is no exception (DB101A SIMPLE-PERFORM-TEST).
            output.AddRange(Perform(p.Control, () => [.. Cause("PerformLoop", p.SourceLine, p.Range), .. PerformedRange(p, lastUsed)], inline: false));
        }
        else
            output.AddRange(Perform(p.Control, () => PerformedRange(p, lastUsed), inline: false));
        return [.. output];
    }

    /// <summary>One execution of an out-of-line PERFORM's range — the bounded dispatch, and, for a PERFORM that ENTERS A DECLARATIVE from the nondeclarative portion in a unit that has
    /// RESUME, the RESUME landing ISO §2023:14.9.33.4 GR2b gives that PERFORM:
    /// <list type="bullet">
    ///   <item>RESUME AT NEXT STATEMENT — "the implicit CONTINUE statement immediately follows the last statement of the terminating procedure referenced in that PERFORM statement":
    ///         the range's own end, so the landing simply completes this execution of the range and the PERFORM's control phrase goes on;</item>
    ///   <item>RESUME AT procedure-name — GR3, "as if a GO TO procedure-name-1 were executed": the transfer every other resume landing takes (<see cref="DispatchState.ResumeTransferNode"/>).</item>
    /// </list>
    /// ⛔ THE SAME SIGNAL HAS TWO ENTRIES AND EACH NEEDS ITS LANDING. A declarative is entered by an exception (§2023:14.9.49 — <c>__RunUse</c> catches the <c>ResumeSignal</c> and returns the
    /// action to the raise site) or by this PERFORM (SR4); only the first had a landing, so a performed declarative's RESUME escaped every frame and killed the run unit with an unhandled
    /// .NET exception.</summary>
    private ImmutableArray<EmitStmt> PerformedRange(BoundOutOfLinePerform p, Local? lastUsed)
    {
        var b = B;
        ImmutableArray<EmitStmt> Range() => statements.EmitProcedureRange(p.Range, lastUsed: lastUsed);
        if (!(p.EntersDeclarative && ctx.Element.UnitHasResume)) return Range();
        int id = ctx.Names.Ordinal(NameSequence.Exception);
        var signal = b.NewLocal(NameStems.ResumePerform.At(id), RuntimeRefs.Types.ResumeSignal);
        var body = b.Block(Range());
        var target = b.Call(RuntimeRefs.ResumeSignal.get_TargetPc, b.Load(b.LocalAt(signal)));
        var landing = b.Commented(dispatch.ResumeTransferNode(target, debug.LandBeforeTransfer()),
            "§2023:14.9.33.4 GR2b NEXT STATEMENT → after the range's last statement; GR3 procedure-name → GO TO");
        return [b.Try(body, [b.Catch(RuntimeRefs.Types.ResumeSignal, signal, null, b.Block(landing))])];
    }

    /// <summary>A PERFORM's loop scaffold. For an inline PERFORM this wrapper brackets the body with the per-PERFORM EXIT-PERFORM machinery: a fresh <see cref="F3Region.Inline"/> region, a
    /// <c>__pcont{id}</c> label at the loop-control boundary (target of EXIT PERFORM CYCLE — falls through to the VARYING augment + re-test), and a <c>__pexit{id}</c> label just past the
    /// loop (target of EXIT PERFORM — leaves EVERY nested VARYING level). §2023:14.9.14.4 GR5/GR6 require leaving/continuing the WHOLE inline PERFORM, which a bare C# break/continue cannot do
    /// across the nested loops a multi-level VARYING emits (CA31/CA32). An out-of-line PERFORM never contains its own EXIT PERFORM (SR8), so it takes the bare loop with no region/labels.
    /// <paramref name="body"/> is called once, where the loop writes it.</summary>
    private ImmutableArray<EmitStmt> Perform(BoundPerformControl control, Func<ImmutableArray<EmitStmt>> body, bool inline)
    {
        // The USE FOR DEBUGGING loop phases of THIS PERFORM (X3.23-1985 general rules 5 c and 6 b; docs/CONTROL_FLOW_DESIGN.md D20), taken before anything nested is emitted: a statement
        // in the body is another statement, with fires of its own.
        var savedLoop = _loop;
        var savedVarying = _varying;
        _loop = debug.TakeLoopFires();
        _varying = control as PerformVarying;
        try
        {
            if (!inline) return Loop(control, body, inline: false);
            var b = B;
            int pid = ctx.Names.Ordinal(NameSequence.Loop);
            var saved = dispatch.SetF3Region(F3Region.Inline, pid);
            var loop = Loop(control, () => [.. body(), b.Label(dispatch.LabelNamed(NameStems.PerformContinue.At(pid)))], inline: true);
            dispatch.RestoreF3Region(saved);
            return [.. loop, b.Label(dispatch.LabelNamed(NameStems.PerformExit.At(pid)))];
        }
        finally { (_loop, _varying) = (savedLoop, savedVarying); }
    }

    /// <summary>The debug loop-phase fires of the PERFORM being emitted, and its VARYING control (null for another control).</summary>
    private DebugTriggerEmitter.LoopFires? _loop;
    private PerformVarying? _varying;

    /// <summary>The head of a TEST BEFORE loop around <paramref name="inner"/>: <c>while (!(until)) { … }</c>, or — when a debugging section runs after the condition is evaluated
    /// (X3.23-1985 general rule 5 c / 6 b) — an endless loop whose first statements evaluate the condition, run the section and leave when the condition holds.</summary>
    private ImmutableArray<EmitStmt> TestBefore(BoundCondition until, int level, Func<ImmutableArray<EmitStmt>> inner)
    {
        var b = B;
        if (!DebugTriggerEmitter.HasLoopPhase(_loop, DebugWhen.LoopTest, level))
            return [b.While(b.Unary(UnaryOp.Not, Condition(until)), b.Block(inner()))];
        var exit = b.NewLabel(ctx.Names.Next(NameStems.PerformEnd));
        var test = TestExit(until, level, exit);
        return [b.Loop(b.Block([.. test, .. inner()])), b.Label(exit)];
    }

    /// <summary>The loop's exit test: <c>if (until) goto exit;</c>, or the condition's value held across the debugging section that runs after its evaluation.</summary>
    private ImmutableArray<EmitStmt> TestExit(BoundCondition until, int level, LabelRef exit)
    {
        var b = B;
        if (!DebugTriggerEmitter.HasLoopPhase(_loop, DebugWhen.LoopTest, level))
            return [b.If(Condition(until), b.Block(b.Goto(exit)))];
        var held = b.NewLocal(ctx.Names.Next(NameStems.DebugTriggerHeld), Bool);
        var declare = b.LocalDecl(held, Condition(until));
        var phase = debug.EmitLoopPhase(_loop, DebugWhen.LoopTest, level);
        return [declare, .. phase, b.If(b.Load(b.LocalAt(held)), b.Block(b.Goto(exit)))];
    }

    /// <summary>The level of <paramref name="lv"/> in the PERFORM VARYING being emitted — the key a loop-phase fire carries.</summary>
    private int LevelOf(VaryingLevel lv)
    {
        for (int k = 0; k < _varying!.Levels.Count; k++)
            if (ReferenceEquals(_varying.Levels[k], lv)) return k;
        throw new InvalidOperationException("a PERFORM VARYING level that is not in the PERFORM being emitted");
    }

    private ImmutableArray<EmitStmt> Loop(BoundPerformControl control, Func<ImmutableArray<EmitStmt>> body, bool inline)
    {
        var b = B;
        switch (control)
        {
            case PerformTimes t:
            {
                // The TIMES count is determined ONCE at the start of the PERFORM (ISO §2023:14.9.28.4 GR7) — the body modifying the count item must not change the iteration count
                // (NC102A PFM-TEST-F2-6); a zero or negative count runs the body zero times.
                int id = ctx.Names.Ordinal(NameSequence.Loop);
                if (t.Count is BoundOperandError error) return [CountError(error)];
                var count = b.NewLocal(NameStems.TimesCount.At(id), Long);
                var counter = b.NewLocal(NameStems.TimesCounter.At(id), Long);
                var declare = b.LocalDecl(count, Count(t.Count));
                var loop = b.For([b.LocalDecl(counter, b.Constant(Long, 0L))], b.Binary(BinaryOp.Less, b.Load(b.LocalAt(counter)), b.Load(b.LocalAt(count))),
                    b.Store(b.LocalAt(counter), b.Binary(BinaryOp.Add, b.Load(b.LocalAt(counter)), b.Constant(Long, 1L))), b.Block(body()));
                return [declare, loop];
            }
            case PerformUntil u when u.TestAfter && DebugTriggerEmitter.HasLoopPhase(_loop, DebugWhen.LoopTest, 0):
            {
                // X3.23-1985 USE FOR DEBUGGING general rule 5 c / 6 b: the condition is evaluated, the section runs, then the loop decides.
                var exit = b.NewLabel(ctx.Names.Next(NameStems.PerformEnd));
                var first = body();
                return [b.Loop(b.Block([.. first, .. TestExit(u.Until, 0, exit)])), b.Label(exit)];
            }
            case PerformUntil u when u.TestAfter:
            {
                var first = body();
                return [b.DoWhile(b.Block(first), b.Unary(UnaryOp.Not, Condition(u.Until)))];
            }
            case PerformUntil u:
                return TestBefore(u.Until, 0, body);
            case PerformVarying v:
                return Varying(v, body);
            case PerformForever:
                // UNTIL EXIT (§2023:14.9.28.4 GR11, 2023): the condition never becomes true. An inline EXIT PERFORM leaves via the __pexit label (EmitExitPerform); an out-of-line loop
                // escapes only via GOBACK/STOP.
                return [b.Loop(b.Block(body()))];
            default:   // PerformOnce — an inline body runs once via do/while(false); an out-of-line call is unconditional
                return inline ? [b.DoWhile(b.Block(body()), b.Constant(Bool, false))] : body();
        }
    }

    /// <summary>PERFORM VARYING … [AFTER …] (ISO §2023:14.9.28.4 GR13), leftmost level outermost.
    /// <para>TEST BEFORE (GR13 a/d/e) — the nested <c>while(!cond)</c> nest IS GR13 e)'s current-condition machine, one level per condition: e) 1 and e) 2's "evaluate the current condition" are
    /// the <c>while</c> tests; e) 2's FALSE arm a. ("another AFTER phrase to the right … becomes the current condition") is entering the next inner <c>while</c>; its FALSE arm b. (body, then
    /// augment the current condition's variable) is the innermost level's loop body; and e) 2's TRUE arm is the code that runs when an inner <c>while</c> exits — <b>a. the variable of the
    /// condition that went true is set to its INITIALIZATION VALUE, and only THEN b./c. the condition to its LEFT becomes current and THAT variable is augmented.</b> That order is the whole
    /// rule: because GR12 does item identification for the FROM operand "each time … is used in a setting … operation" and GR13's closing paragraph gives every change "immediate effect",
    /// <c>AFTER B FROM A</c> resets B from the <b>pre-augment</b> A. GR13 a) is the one-shot left-to-right initialization before the outermost test.</para>
    /// <para>TEST AFTER (GR13 b/c): body-first loops — the innermost tests after the body (false → augment, repeat); when true the next level out tests (false → augment it, REINITIALIZE the
    /// inner variable, run again). GR13 c) 4 is the ONE sub-step of GR13 that states the increment BEFORE the reset ("the induction variable associated with that condition is incremented …,
    /// all induction variables to the right of the false condition are set to their initialization values"), and this arm implements exactly it — the two arms are deliberately NOT
    /// symmetric, and each is written to its own sub-step.</para>
    /// <para>FROM/BY render inline so each set/augment re-reads their current contents (GR12).</para>
    /// <para>⚠ THE ORDER IS PER EDITION (<see cref="PerformVarying.AugmentOuterFirst"/>). From 2002, GR13 e) 2 gives 8 executions for the TEST BEFORE <c>AFTER B FROM A</c> nest; the 1985 text
    /// (§1985:VI.6.21.4 GR10d.1 augments the outer variable first and gives 6, which NIST NC201A PFM-TEST-F4-23 asserts and which now passes at <c>--std 85</c>. Determination:
    /// <c>docs/CONFORMANCE.md</c> §3.</para></summary>
    private ImmutableArray<EmitStmt> Varying(PerformVarying v, Func<ImmutableArray<EmitStmt>> body)
    {
        var b = B;
        var levels = v.Levels;
        var output = new List<EmitStmt>();
        if (!v.TestAfter)
        {
            foreach (var lv in levels) output.AddRange(InitVaryingLevel(v, lv));   // GR13a: left-to-right init
            output.AddRange(Before(0));
            ImmutableArray<EmitStmt> Before(int k) => TestBefore(levels[k].Until, k, () =>
            {
                if (k == levels.Count - 1) return [.. body(), .. AugmentLevel(levels[k])];
                var inner = Before(k + 1);
                // The inner while exited ⇒ the condition at k+1 is the current condition and it is TRUE, so ISO §2023:14.9.28.4 GR13e 2's true-branch runs, IN ITS ORDER:
                //   a. "the induction variable associated with the current condition is set to its initialization value"   — level k+1 RESETS FIRST, reading its FROM operand NOW, and
                //   b. "the condition to the left of the current condition becomes the current condition"
                //   c. "the induction variable associated with the new current condition is incremented by its associated augment value"   — level k augments SECOND.
                // So `AFTER B FROM A` resets B from the PRE-augment A (GR12 re-identifies the FROM operand on every setting operation; GR13's closing paragraph gives the change immediate effect).
                // ⛔ The two orders are EDITIONS, not a choice: reset-then-augment from 2002 (this text), augment-then-reset at 1985 (below) — see the method doc-comment, the
                // docs/CONFORMANCE.md §3 determination. §1985:VI.6.21.4 GR10d 1 (v.AugmentOuterFirst) states the OTHER order: "the content of the data item referenced by identifier-2 is
                // augmented …" and only then "the content of the data item referenced by identifier-5 is set to literal-3 or the current value of … identifier-6".
                return v.AugmentOuterFirst
                    ? [.. inner, .. AugmentLevel(levels[k]), .. InitVaryingLevel(v, levels[k + 1])]
                    : [.. inner, .. InitVaryingLevel(v, levels[k + 1]), .. AugmentLevel(levels[k])];
            });
        }
        else
        {
            output.AddRange(InitVaryingLevel(v, levels[0]));
            output.AddRange(After(0));
            ImmutableArray<EmitStmt> After(int k)
            {
                var exit = b.NewLabel(ctx.Names.Next(NameStems.PerformEnd));
                ImmutableArray<EmitStmt> inner;
                if (k == levels.Count - 1) inner = body();
                else
                {
                    // GR13 c) 4: on re-entry from the augment below, "all induction variables to the RIGHT of the false condition are set to their initialization values" — so the augment of
                    // level k (bottom of this block) happens BEFORE this reset of level k+1, the OPPOSITE order to the TEST BEFORE arm's GR13 e) 2 a–c. Deliberate: each arm is written to its
                    // own sub-step.
                    var init = InitVaryingLevel(v, levels[k + 1]);
                    inner = [.. init, .. After(k + 1)];
                }
                return [b.Loop(b.Block([.. inner, .. TestExit(levels[k].Until, k, exit), .. AugmentLevel(levels[k])])), b.Label(exit)];
            }
        }
        return [.. output];
    }

    /// <summary>A PERFORM VARYING (or AFTER) level's initialization, then the debugging section that runs "immediately after each initialization … of the data item" (X3.23-1985 USE FOR
    /// DEBUGGING general rule 5 c / 6 b; docs/CONTROL_FLOW_DESIGN.md D20). A level after the first is initialized ahead of the loop and again inside it, and each time identifies
    /// its FROM operand anew (GR12), so what an identification declares is that operation's own.</summary>
    private ImmutableArray<EmitStmt> InitVaryingLevel(PerformVarying v, VaryingLevel lv)
    {
        var init = InitVaryingTarget(v, lv);
        return [.. OwnScope(init), .. debug.EmitLoopPhase(_loop, DebugWhen.LoopInit, LevelOf(lv))];
    }

    /// <summary>The statements <paramref name="operation"/>, in a block of their own when one of them declares a local or a captured variable.</summary>
    private ImmutableArray<EmitStmt> OwnScope(ImmutableArray<EmitStmt> operation) =>
        operation.Any(static s => s is LocalDecl or DisplayClassDecl) ? [B.Block(operation)] : operation;

    /// <summary>A level's augment, then the section that runs "immediately after each … modification … of the data item" (general rule 5 c / 6 b).</summary>
    private ImmutableArray<EmitStmt> AugmentLevel(VaryingLevel lv)
    {
        var augment = Augment(lv);
        return [.. augment, .. debug.EmitLoopPhase(_loop, DebugWhen.LoopAugment, LevelOf(lv))];
    }

    /// <summary>Initialize a PERFORM VARYING (or AFTER) level's target from its FROM operand (GR13).
    /// <para>An INDEX-NAME target takes the FROM value through THE ONE SET-family amount landing (<see cref="SetNodes.Landed"/>) — §2023:13.18.38.4 GR2 names PERFORM VARYING beside SET and
    /// SEARCH as a statement that "creates a value for the index", and makes a value outside the implementor's index range the EC-RANGE-INDEX case. The former bare <c>(long)(Align(…, 0))</c>
    /// narrowing WRAPPED such a value silently, and §2023:14.9.28.3 SR4a admits an integer data item of up to 31 digits as the FROM operand, so the wrap is reachable from conforming source.
    /// Inside that success leg, when EC-RANGE-PERFORM-VARYING checking is enabled (§2023:14.9.28.4 GR3) and the FROM operand is a data item, the fatal EC is raised for a non-positive value
    /// (<see cref="RangeCheckedFrom"/>). GR3 governs FROM initialization only, so the BY/augment sites are unaffected; a literal FROM and an index-name FROM are out of GR3 scope.</para>
    /// <para>A NUMERIC induction variable (§2023:14.9.28.3 SR2 — the only other legal VARYING identifier) is a PICTURE store with its own §2023:14.7 size rules and has no index range, so it
    /// keeps the plain store.</para></summary>
    private ImmutableArray<EmitStmt> InitVaryingTarget(PerformVarying v, VaryingLevel lv)
    {
        var output = new List<EmitStmt>();
        NumX from = RenderPerEvaluation(lv.From, output);
        if (lv.Var is not SetIndexTarget)
            // GR12: identified as it is set; the setting operation only stores the variable, so an object property's GET is not invoked for it (§2023:8.4.3.9.4 GR2, GR3)
            output.AddRange(brackets.Receive(lv.Var, () => set.StoreSetTarget(lv.Var, from), storesOnly: true));
        else
            output.AddRange(SetNodes.Landed(ctx, num, from, "PERFORM VARYING index-name FROM", (b, places, landed) =>
                [.. RangeCheckedFrom(b, v, lv, landed), SetNodes.Occurrence(b, places, lv.Var, landed)]));
        return [.. output];
    }

    /// <summary>§2023:14.9.28.4 GR3: when EC-RANGE-PERFORM-VARYING checking is enabled and "an identifier is specified in the associated FROM phrase", a non-positive initial value of an
    /// index-name induction variable raises the fatal condition, before the index is set. ⛔ THE GUARD ASKS THE RULE'S QUESTION, NOT THE NODE'S C# TYPE: §2023:8.4.3.1.2 prints THREE
    /// identifier formats (a qualified-and-subscripted data-name, a function-identifier and a reference-modified identifier), and the binder decides the kind once
    /// (<see cref="VaryingOperandKind"/>), so <c>FROM FUNCTION INTEGER(WS-Z)</c> over a zero takes the checked path like a data-name.</summary>
    private static ImmutableArray<EmitStmt> RangeCheckedFrom(EmitBuilder b, PerformVarying v, VaryingLevel lv, EmitExpr landed) =>
        v.CheckIndexRange && lv.FromKind is VaryingOperandKind.Identifier
            ? [b.Do(b.Call(RuntimeRefs.ExceptionState.PerformVaryingIndexError, null, landed,
                b.Constant(new PrimitiveType(Primitive.String), "PERFORM VARYING index-name initialized from a non-positive item (ISO §2023:14.9.28.4 GR3)")))]
            : [];

    /// <summary>Augment a PERFORM VARYING (or AFTER) level's induction variable by its BY operand (GR13), the variable identified as it is augmented (GR12) — an object-property variable's
    /// accessors around THIS store.</summary>
    private ImmutableArray<EmitStmt> Augment(VaryingLevel lv)
    {
        var output = new List<EmitStmt>();
        NumX by = RenderPerEvaluation(lv.By, output);
        output.AddRange(brackets.Receive(lv.Var, () => set.AugmentSetTarget(lv.Var, down: false, by, "PERFORM VARYING")));
        return [.. output];
    }

    /// <summary>Render a varying-phrase operand AT the setting or augmenting operation that reads it, placing any function activations it carries as STATEMENTS immediately before that
    /// operation (into <paramref name="before"/>) — ISO §2023:14.9.28.4 GR12: "Item identification for identifier-3, identifier-4, identifier-6, identifier-7, index-name-2, and index-name-4
    /// is done each time the content of the data item referenced by the identifier or the index referenced by the index-name is used in a setting or augmenting operation", and
    /// §2023:8.4.3.2.4 GR1/GR6a makes a function-identifier's value "determined when the function is referenced at runtime".
    /// <para>STATEMENTS, NOT AN IIFE. The condition twin (<c>ConditionRenderer.Visit(BoundUdfEvaluated)</c>) must render an immediately-invoked <c>Func&lt;bool&gt;</c> because a condition sits
    /// in a C# loop HEADER where no statement can precede it per iteration; every site that calls THIS method is a statement position, so the activations are emitted directly. Both go
    /// through the ONE statement emitter, and in both a condition an activation propagates leaves through the PERFORM's <c>BoundActivationSite</c>. Each of the three call sites emits the
    /// activations exactly once per operation, because each renders the operand exactly once.</para></summary>
    private NumX RenderPerEvaluation(BoundExpr e, List<EmitStmt> before)
    {
        if (e is not BoundUdfEvaluatedExpr w) return num.RenderOperandLike(e);
        foreach (var activation in w.Activations) before.AddRange(statements.EmitStatement(activation).Statements);
        return num.RenderOperandLike(w.Inner);
    }

    /// <summary>The TIMES count as a <c>long</c> (§2023:14.9.28.4 GR7 — determined once), narrowed only through the saturating <c>CobolNum.Position</c> (a plain cast would wrap 2^64 + 1 to ONE
    /// iteration, and a 20-digit literal would not compile): a literal folded at compile time; every other operand — an integer data item (a P-scaled or unsigned-wide read included), a
    /// function-identifier's result, which no default catches (that would run the body ONCE) — through the ONE integer landing at scale 0 (<see cref="NumericRenderer.HostInt64Node"/>).</summary>
    private EmitExpr Count(BoundOperand count) => count is BoundNumericLiteral n
        ? B.Constant(Long, CobolNum.Position(CobolNum.IntegerLiteralValue(n.Text)))
        : NumericRenderer.HostInt64Node(num.AsNum(count, ReceiverContext.None));

    /// <summary>A TIMES count that is an error operand: the statement fails loud at run time when reached (<c>NotImplemented.Run</c>), as the operand's value did.</summary>
    private EmitStmt CountError(BoundOperandError error) => EmitText.LoudStmt(B, error.Feature);
}
