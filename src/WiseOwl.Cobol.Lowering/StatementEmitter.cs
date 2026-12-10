// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Verbs;

namespace WiseOwl.Cobol.Lowering;

using static WiseOwl.Cobol.Lowering.Emit.EmitText;

// ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════
//  The PROCEDURE-DIVISION statement dispatch (PHASE-07 Step 6b; a real collaborator since Step 9n). This class
//  is the ONE IBoundStatementVisitor<bool> — the exhaustive generated interface (WiseOwl.Cobol.Compiler.SourceGen).
//  Every bound statement leaf has a Visit below (bool = "unconditionally transfers control out of the paragraph
//  case"); the hand-maintained 79-arm switch + its loud `default` are GONE, so a NEW BoundStatement leaf is a
//  COMPILE error here (a missing Visit), never a silent runtime LoudStmt. Constructed per unit by UnitEmitters
//  as the FIRST collaborator, before the emitters that take it as their IStatementSink (kb/Work PB6264), so it reads
//  its own collaborators out of the root when it emits, never when it is constructed.
// ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════

internal sealed class StatementEmitter : IBoundStatementVisitor<bool>, IStatementSink
{
    private readonly UnitEmitters _u;
    private readonly EmitContext _ctx;
    private NumericRenderer _num => _u.Num;
    private readonly DispatchState _dispatchState;
    private MoveEmitter _move => _u.Move;
    private ArithmeticEmitter _arith => _u.Arith;
    private AlterSwitchEmitter _alterSwitch => _u.AlterSwitch;
    private AcceptDisplayEmitter _acceptDisplay => _u.AcceptDisplay;
    private EvaluateEmitter _evaluate => _u.Evaluate;
    private InitializeEmitter _initialize => _u.Initialize;
    private ValidateEmitter _validate => _u.Validate;
    private CorrespondingEmitter _corresponding => _u.Corresponding;
    private InspectEmitter _inspect => _u.Inspect;
    private StringEmitter _strings => _u.Strings;
    private PtrEmitter _ptr => _u.Ptr;
    private SetEmitter _set => _u.Set;
    private TableHoldEmitter _tableHold => _u.TableHold;
    private KeyedIoEmitter _keyedIo => _u.KeyedIo;
    private SequentialIoEmitter _seqIo => _u.SeqIo;
    private SortEmitter _sort => _u.Sort;
    private TransactionEmitter _transactions => _u.Transactions;
    private CommunicationEmitter _communication => _u.Communication;
    private MessagingEmitter _messaging => _u.Messaging;
    private ReportWriterEmitter _reportWriter => _u.ReportWriter;
    private ControlFlowEmitter _controlFlow => _u.ControlFlow;
    private CallEmitter _call => _u.Call;
    private EcEmitter _ecEmit => _u.Ec;
    private ReceiverBracketEmitter _brackets => _u.Brackets;
    private DebugTriggerEmitter _debug => _u.Debug;
    private readonly OoEmitter _oo;

    public StatementEmitter(UnitEmitters u, OoEmitter oo, DispatchState dispatchState)
    {
        _u = u;
        _ctx = u.Ctx;
        _dispatchState = dispatchState;
        _oo = oo;
    }

    /// <summary>Emit the bounded dispatch that runs ONE procedure range from inside a statement — an out-of-line
    /// PERFORM, a SORT/MERGE INPUT or OUTPUT PROCEDURE. The ONE caller of <see cref="DispatchState.DispatchCall"/>
    /// (<c>ProcedureRangeCheckingDriftTests</c> pins that): the range's paragraphs are OTHER source statements, so
    /// when the enclosing statement's guard has run-time checking flags standing they run inside an all-off
    /// <see cref="EcEmitter.EnterCheckingBaseline"/> scope and set only what their own lines enable (§2023:7.3.25.4
    /// GR6; kb/Work PB891). Nothing is emitted around the call when no flag guard encloses it.</summary>
    public void EmitProcedureRange(PcRange range, string comment = "", string? lastUsedFlag = null)
    {
        using (_ecEmit.EnterCheckingBaseline())
            _ctx.Writer.Line(_dispatchState.DispatchCall(_ctx.Element, range, comment, lastUsedFlag));
    }

    /// <summary>Emit a statement list (a paragraph case, an IF branch, or an inline-PERFORM body), suppressing dead
    /// code after an unconditional transfer; returns whether the list ends by transferring control out of the case.
    /// <para>⛔ THE LIST IS A REGION BOUNDARY (kb/Work PB441). Every member is a source statement of its own and
    /// carries its own <c>BoundEcChecked</c> — or none, because §2023:7.3.25.4 GR6 enables nothing at ITS line — so the
    /// enclosing statement's EC region must not stay ambient across it. See
    /// <see cref="EcEmitter.EnterNestedStatements"/> for what leaving it ambient cost §2023:14.9.28.4 GR14.</para></summary>
    public bool EmitStatementList(IReadOnlyList<BoundStatement> stmts)
    {
        using var region = _ecEmit.EnterNestedStatements();
        bool terminated = false;
        foreach (var st in stmts)
        {
            if (terminated) break;   // unreachable after an unconditional GO TO / STOP / EXIT PARAGRAPH
            terminated = EmitStatement(st);
        }
        return terminated;
    }

    /// <summary>Emit one statement; returns true if it unconditionally transfers control out of the paragraph case.
    /// Dispatch is the generated exhaustive <see cref="IBoundStatementVisitor{T}"/> (PHASE-07 Step 6b): every bound
    /// statement leaf has a <c>Visit</c> below, so a missing arm is a COMPILE error — the former 79-arm switch and
    /// its loud <c>default</c> are gone. An operand-evaluation step (<see cref="BoundStatement.OperandEvaluation"/>
    /// — kb/Work PB892, PB1432) is emitted inside <c>DispatchState</c>'s operand-evaluation scope, so every RESUME
    /// landing its raise sites write unwinds to the carrying statement's <see cref="BoundActivationSite"/> — one
    /// decision, here, for the hoisted step, the lambda-captured step (<c>ConditionRenderer.PreOpText</c>) and the
    /// per-operation step (<c>ControlFlowEmitter.RenderPerEvaluation</c>) alike.</summary>
    public bool EmitStatement(BoundStatement s)
    {
        // A statement that leaves the sequence owes the after-statement debugging sections of the statements enclosing it first
        // (X3.23-1985 USE FOR DEBUGGING general rules 5 d / 6 c; DebugTriggerEmitter.LandBeforeTransfer).
        if (s is IBoundTransfersControl) _debug.LandBeforeTransfer();
        // DESIGN-listing.md section 6.9: the statement's code is mapped to where it is written, its sequence point at its first line of code.
        using var mapped = _ctx.Writer.MapStatement(s.Span);
        // kb/Work PB5648: the arithmetic in force for the statement is the one the binder bound it under (§2002:8.8.1.3).
        using var arithmetic = s.NativeArithmeticOperation is { } native
            ? _ctx.NativeArithmeticOperation.Push(native) : (Scoped<bool>.RestoreScope?)null;
        // §1985:XV.3.2.4 GR21 a: the DEBUG-LINE of a USE procedure's debugging section is the statement that causes the procedure to run.
        if (_ctx.Element.DebugActive && _ctx.Element.DebugUseProcedure && s.DebugLine > 0)
            _ctx.Writer.Line($"__dbgLine = {s.DebugLine}; __dbgRaisedInSection = {(_dispatchState.InDebugSection(_ctx.Element) ? "true" : "false")};");
        if (!s.OperandEvaluation || _dispatchState.InOperandEvaluation) return s.Accept(this);
        bool saved = _dispatchState.EnterOperandEvaluation();
        try { return s.Accept(this); }
        finally { _dispatchState.ExitOperandEvaluation(saved); }
    }

    // ── Control flow / no-op ─────────────────────────────────────────────────────────────────────────────────
    public bool Visit(BoundStop n)
    {
        // STOP RUN … WITH {NORMAL|ERROR} STATUS [value] (§2023:14.9.42.4 GR5): pass the status to the OS (the process
        // exit code) before unwinding. No status phrase ⇒ no SetExitStatus (exit stays 0 — byte-identical default).
        if (TerminationNodes.TryStopRun(_ctx, n, out var nodes))
        {
            foreach (var node in nodes) _ctx.Writer.Node(node);
            return true;
        }
        if (n.Status is { } st) _ctx.Writer.Line(RuntimeApi.SetExitStatus(_num.ExitStatus(st)) + ";");
        _ctx.Writer.Line("throw new StopRun();");
        return true;
    }

    public bool Visit(BoundStopLiteral n)
    {
        // X3.23-1985 STOP literal: communicate to the operator (stderr), then continue (BoundTree doc).
        if (TerminationNodes.TryStopLiteral(_ctx, n, out var node)) { _ctx.Writer.Node(node); return false; }
        _ctx.Writer.Line($"global::System.Console.Error.WriteLine({CSharpLiteral.Format(n.Text, quote: true)});");
        return false;
    }

    // X3.23-1985 USE FOR DEBUGGING (VCR 7.17): a GO TO transfer is DEBUG-CONTENTS SPACES (Transfer); EXIT PARAGRAPH
    // returns to the paragraph end (a controlled fall-through into pc+1) — DEBUG-CONTENTS "FALL THROUGH". DEBUG-LINE
    // is the transferring statement's own source line.
    // ⛔ Every one of these leaves the paragraph body through DispatchState.TransferOut — `__pc = t; goto __xfer;`
    // — and never through a bare `break;`, which C# binds to the innermost lowered container (an inline PERFORM's
    // loop, a DEPENDING switch) rather than to the dispatcher (kb/Work PB405; see EmitterState.cs).
    public bool Visit(BoundGoTo n) { var w = _ctx.Writer; _dispatchState.EmitDebugCause(_ctx.Element, w, "Transfer", n.SourceLine); w.Line(_dispatchState.ExplicitTransferOut(n.TargetPc)); return true; }

    // EXIT PARAGRAPH (§2023:14.9.14.4 GR6): control passes to "an implicit CONTINUE statement immediately following the
    // last explicit statement of the current paragraph, preceding any return mechanisms for that paragraph" — pc+1,
    // where the dispatcher's at-exit test fires the paragraph's PERFORM/SORT/USE return. GR6's NOTE names those
    // return mechanisms (PERFORM, SORT, USE); an INLINE PERFORM is none of them — it is a loop inside the paragraph —
    // so an enclosing inline PERFORM has no standing to intercept the transfer (kb/Work PB405).
    public bool Visit(BoundExitParagraph n) { var w = _ctx.Writer; _dispatchState.EmitDebugCause(_ctx.Element, w, "FallThrough", n.SourceLine); w.Line(_dispatchState.TransferOut(_dispatchState.CurrentPc + 1)); return true; }

    // EXIT SECTION (§2023:14.9.14.4 GR7): transfer to the unnamed empty paragraph after the section's last paragraph
    // (SectionEndPc+1) from ANY paragraph of the section. When the enclosing bounded dispatch was entered with its
    // exit AT the section end (PERFORM SECTION / PERFORM … THRU the section end / SORT-or-USE / the top-level end
    // wall), the section's return mechanism must fire — an explicit `return __pc` that mirrors the bounded loop's
    // `__atExit` tail-check (which a MID-section EXIT SECTION cannot reach, since __atExit was captured for the
    // current pc, not the section end). Otherwise (exit ≠ section end) the transfer lands on SectionEndPc+1 exactly
    // as EXIT PARAGRAPH does at a paragraph boundary. The `return __pc` is the section's OWN return mechanism
    // (GR7's "preceding any return mechanisms for that section") and must stay BEFORE the jump: it is a C# `return`,
    // which no lowered container can capture, so it needs no label — but it is reached only when __pc has already
    // been set, which is why the assignment is rendered first.
    public bool Visit(BoundExitSection n)
    {
        var w = _ctx.Writer;
        _dispatchState.EmitDebugCause(_ctx.Element, w, "FallThrough", n.SourceLine);
        w.Line($"__pc = {n.SectionEndPc + 1};");
        w.Line($"if (__exitPc == {n.SectionEndPc}) return __pc;   // §2023:14.9.14.4 GR7 — the section's PERFORM/SORT/USE return");
        w.Line(_dispatchState.TransferJump());
        return true;
    }
    public bool Visit(BoundExitPerform n) => _dispatchState.F3Cur.Region switch   // §2023:14.9.14.4 GR4/GR5; §2023:14.9.28.4 GR16
    {
        // Inside a Format-3 PERFORM: imp-1 → goto the implicit-CONTINUE-before-FINALLY label; a handler pc-range →
        // throw ExitPerformSignal (crosses the nested __Dispatch a goto cannot leave); FINALLY (imp-5) → goto the
        // end label. Each transfers control (returns true — the statement sequence terminates).
        F3Region.Imp1 => Emit($"goto __f3fin{_dispatchState.F3Cur.Id};", terminated: true),
        F3Region.Handler => Emit($"throw new ExitPerformSignal({_dispatchState.F3Cur.Id});", terminated: true),
        F3Region.Finally => Emit($"goto __f3end{_dispatchState.F3Cur.Id};", terminated: true),
        // Ordinary inline PERFORM: EXIT PERFORM → goto __pexit (past the loop, leaving EVERY nested VARYING level,
        // §2023:14.9.14.4 GR5a); EXIT PERFORM CYCLE → goto __pcont (the loop-control boundary, so the VARYING augment +
        // re-test still run, §2023:14.9.14.4 GR5b / §2023:14.9.28.4 GR13). A bare break/continue exits/cycles only the innermost
        // C# loop, wrong for a multi-level VARYING (CA31/CA32). The __pexit/__pcont labels are emitted by EmitPerform.
        F3Region.Inline => Emit(n.Cycle ? $"goto __pcont{_dispatchState.F3Cur.Id};" : $"goto __pexit{_dispatchState.F3Cur.Id};", terminated: true),
        // ⛔ THE INVARIANT IS NOW ESTABLISHED, SO THIS ARM THROWS (kb/Work PB403). F3Region.None means "not inside
        // any PERFORM", which ISO §2023:14.9.14.3 SR8 forbids for EXIT PERFORM — and ControlFlowBinder.BindExit now
        // REFUSES that program, so a BoundExitPerform can only reach here from a compiler defect. It used to emit
        // `break;`/`continue;` as a "defensive fallback (SR8: never reached for a valid bind)" while the binder
        // never established SR8, which made the comment false and the arm live: the bare `break` left the pc
        // dispatcher's `switch (__pc)` WITHOUT advancing __pc, so the enclosing `while` re-entered the same
        // paragraph forever. A fallback that silently means something is how that survived.
        _ => throw new InvalidOperationException(
            "EXIT PERFORM emitted outside any PERFORM region (ISO §2023:14.9.14.3 SR8 is enforced at bind time by "
            + "ControlFlowBinder.BindExit — reaching this arm means the binder admitted a statement it must refuse)"),
    };

    private bool Emit(string line, bool terminated) { _ctx.Writer.Line(line); return terminated; }
    public bool Visit(BoundGoToDepending n) { _controlFlow.EmitGoToDepending(n); return false; }
    public bool Visit(BoundNop n) => false;
    // COMMIT/ROLLBACK (ISO §2023:14.9.7, §2023:14.9.36; kb/Work PB3338): the run unit's commit control — GR1's CONTINUE when no
    // clause is active is the runtime's answer, because a clause of ANY element of the run unit makes it act.
    public bool Visit(BoundCommitRollback n) { _transactions.EmitStatement(n); return false; }
    public bool Visit(BoundCommunicationStatement n) { _communication.Emit(n); return false; }
    // The asynchronous messaging facility's statements (ISO §2023:14.9.38, §2023:14.9.31; DESIGN-message-control.md §4.4; kb/Work PB4743, PB4744).
    public bool Visit(BoundSendToServer n) { _messaging.Emit(n); return false; }
    public bool Visit(BoundSendResponse n) { _messaging.Emit(n); return false; }
    public bool Visit(BoundReceiveMessage n) { _messaging.Emit(n); return false; }
    /// <summary>⛔ THE CONTINUE AFTER SUSPENSION CALL, ONE ARM PER CARRIER (kb/Work PB1529). §2023:14.9.9.4 GR1: the sign
    /// test (GR1a/GR1b: a fractional (-1,0) still sets the EC) and the m=0 truncation (the implicit COMPUTE without
    /// ROUNDED) are taken by <c>CobolTiming.ContinueAfter</c> from the value in ITS OWN DOMAIN, which then clamps to
    /// the maximum meaningful value through the carrier's SATURATING position reader. The emitter narrows nothing: a
    /// <c>(long)</c> cast here wrapped 2^64 seconds to 0, the SDIDI low-digit landing turned 10^40 into 0, an
    /// <c>(Int128)</c> cast of a UInt128 at or above 2^127 went negative, and a binary64 image rounds 0.999... up to
    /// 1.0. A carrier this switch does not map throws, so the carrier drift test (every <see cref="NumXCarrier"/>
    /// renders a call onto its own overload) fails the build of a fifth carrier before a user meets it.</summary>
    internal static string ContinueAfterCall(NumX x, string check) => x.Carrier switch
    {
        NumXCarrier.Binary64 or NumXCarrier.Sdidi => RuntimeApi.ContinueAfter(x.Expr, check),
        NumXCarrier.UnsignedWide => RuntimeApi.ContinueAfterScaled($"(UInt128)({x.Expr})", x.Scale.ToString(), check),
        NumXCarrier.Scaled => RuntimeApi.ContinueAfterScaled($"(Int128)({x.Expr})", x.Scale.ToString(), check),
        _ => throw new InvalidOperationException($"CONTINUE AFTER: no suspension call for the carrier {x.Carrier}"),
    };

    /// <summary>⛔ THE INTERVAL OF A RECEIVE'S CONTINUE AFTER, ONE ARM PER CARRIER, THE SIBLING OF <see cref="ContinueAfterCall"/> (kb/Work PB4744; DESIGN-message-control.md
    /// §0 Q5): <c>CobolTiming.Interval</c> takes GR1's sign and whole seconds from the value in its own domain, the rule CONTINUE AFTER suspends by, so a RECEIVE waits exactly as
    /// long as the CONTINUE statement would. A carrier this switch does not map throws.</summary>
    internal static string IntervalCall(NumX x) => x.Carrier switch
    {
        NumXCarrier.Binary64 or NumXCarrier.Sdidi => RuntimeApi.TimingInterval(x.Expr),
        NumXCarrier.UnsignedWide => RuntimeApi.TimingIntervalScaled($"(UInt128)({x.Expr})", x.Scale.ToString()),
        NumXCarrier.Scaled => RuntimeApi.TimingIntervalScaled($"(Int128)({x.Expr})", x.Scale.ToString()),
        _ => throw new InvalidOperationException($"CONTINUE AFTER: no interval call for the carrier {x.Carrier}"),
    };

    public bool Visit(BoundContinueAfter n)
    {
        // CONTINUE AFTER n SECONDS (§2023:14.9.9.4 GR1; kb/Work PB138, PB1529): the interval is evaluated ONCE and handed to
        // the runtime on the carrier it evaluated on (ContinueAfterCall); the emitter narrows nothing.
        var x = _num.Render(n.Seconds, ReceiverContext.None);
        string check = n.CheckLessThanZero ? "true" : "false";
        string call = ContinueAfterCall(x, check);
        if (!n.CheckLessThanZero)
        {
            _ctx.Writer.Line(call + ";");
            return false;
        }
        // §2023:14.6.13.1.4 (kb/Work PB138): the NONFATAL condition's USE-declarative selection at the raise
        // point — the runtime reports the raise and the site dispatches; the nonfatal default is to
        // continue, so no throw arm. The recorded-but-never-dispatched status left the golden's own
        // generated handler pc as dead code.
        using (_ctx.Writer.Block($"if ({call})"))
            _ecEmit.EmitSelection("\"EC-CONTINUE-LESS-THAN-ZERO\"", terminate: null);
        return false;
    }

    public bool Visit(BoundImplicitSeries n)
    {
        // The implicit statements of a multi-operand verb, rendered consecutively — ISO §2023:14.9.20.4 GR3 and its six
        // siblings (see BoundImplicitSeries). There is NOTHING to emit for the boundary itself: the boundary IS
        // each member's own statement site, which EcNameSetBinder.EcWrap gave it by distributing the checked wrapper, and
        // a declarative's RESUME … NEXT STATEMENT then falls out of that member's guard into the next member.
        // "Terminates" iff the last member does — a member that transfers control behaves exactly as the separate
        // statement the standard says it is.
        bool terminated = false;
        foreach (var member in n.Members) terminated = EmitStatement(member);
        return terminated;
    }

    public bool Visit(BoundReceiverBrackets n) => _brackets.Emit(n);   // kb/Work PB2078 - the accessors go around each receiver

    public bool Visit(BoundSequence n)
    {
        // Render children consecutively (D-P2); "terminates" iff the last child does (a GET/SET
        // wrapper never changes the wrapped statement's fall-through shape).
        bool terminated = false;
        foreach (var step in n.Steps) terminated = EmitStatement(step);
        return terminated;
    }

    public bool Visit(BoundNextSentence n)
    {
        // §2023:14.9.19.4 GR4 (the THEN phrase) and GR6 (the ELSE phrase) state the SAME transfer — "control is
        // transferred to an implicit CONTINUE statement immediately preceding the next separator period" — and the
        // binder does not record which arm the node came from, so ONE lowering serves both and the two arms cannot
        // diverge (kb/Work PB414). Within a paragraph that is the label planted at the sentence boundary; in the
        // LAST sentence there is no following sentence, so the implicit CONTINUE before the separator period IS the
        // paragraph fall-through (pc+1 — the dispatcher's at-exit check then handles a PERFORM return), reached
        // through the dispatcher transfer idiom. (It was a bare `break` until PB405/PB414: inside an inline PERFORM
        // that bound to the loop, so control resumed after END-PERFORM — inside the very sentence GR4/GR6 say to
        // leave — while the same statement in a NON-last sentence was already correct, being a goto.)
        var w = _ctx.Writer;
        if (_dispatchState.SentenceEndLabel is { } lbl) { w.Line($"goto {lbl};"); return true; }
        _dispatchState.EmitDebugCause(_ctx.Element, w, "FallThrough", n.SourceLine);   // to pc+1 (X3.23-1985 "FALL THROUGH", VCR 7.17)
        w.Line(_dispatchState.TransferOut(_dispatchState.CurrentPc + 1));
        return true;
    }

    public bool Visit(BoundUnsupported n) { _ctx.Writer.Line(LoudStmt(n.Feature)); return false; }
    // A skeleton's bound tree is never emitted (OoDriver.SkeletonClasses): reaching one here is a pipeline defect.
    public bool Visit(BoundDeferredToExpansion n) => throw new InvalidOperationException(
        $"a statement of an unexpanded parameterized definition ({n.Construct}) reached code generation (kb/Work PB2937)");

    /// <summary>A refusal can never be compiled into a program (kb/Work PB909): <see cref="BoundRejected.Report"/>
    /// recorded an error, and an error fails the compile before code generation. Arriving here means that
    /// invariant broke, and emitting anything — a no-op, a loud stage — would ship a statement the source got wrong.</summary>
    public bool Visit(BoundRejected n) => throw new InvalidOperationException(
        $"a statement refused under {n.Code ?? "a callee's diagnostic"} reached code generation (kb/Work PB909)");

    // ── DISPLAY / MOVE / arithmetic ──────────────────────────────────────────────────────────────────────────
    public bool Visit(BoundDisplay n) { _acceptDisplay.EmitDisplay(n); return false; }
    public bool Visit(BoundMove n) { _move.Emit(n); return false; }
    public bool Visit(BoundAddTo n) { _arith.EmitInPlace(n.Targets, "+", n.Addends, n.SizeError); return false; }
    public bool Visit(BoundAddGiving n) { _arith.EmitGiving(n.Targets, rcv => _num.Fold(n.Addends, rcv), n.SizeError); return false; }
    public bool Visit(BoundSubtractFrom n) { _arith.EmitInPlace(n.Targets, "-", n.Minuends, n.SizeError); return false; }
    public bool Visit(BoundSubtractGiving n) { _arith.EmitGiving(n.Targets, rcv => _num.Combine(_num.Render(n.From, rcv), "-", _num.Fold(n.Minuends, rcv), rcv), n.SizeError); return false; }
    public bool Visit(BoundMultiplyBy n) { _arith.EmitInPlace(n.Targets, "*", [n.A], n.SizeError); return false; }
    public bool Visit(BoundMultiplyGiving n) { _arith.EmitMultiplyGiving(n.Targets, n.A, n.B, n.SizeError); return false; }
    public bool Visit(BoundDivideInto n) { _arith.EmitDivide(n.Targets, null, n.Divisor, n.SizeError); return false; }
    public bool Visit(BoundDivideGiving n) { _arith.EmitDivide(n.Targets, n.Dividend, n.Divisor, n.SizeError); return false; }
    public bool Visit(BoundDivideRemainder n) { _arith.EmitDivideRemainder(n); return false; }
    public bool Visit(BoundCompute n) { _arith.EmitCompute(n); return false; }
    public bool Visit(BoundComputeBoolean n) { _arith.EmitComputeBoolean(n); return false; }
    public bool Visit(BoundPositionValue n) { _arith.EmitPositionValue(n); return false; }

    // ── Conditionals / loops / SEARCH / EVALUATE ─────────────────────────────────────────────────────────────
    public bool Visit(BoundIf n) { _controlFlow.EmitIf(n); return false; }
    public bool Visit(BoundInlinePerform n) { _controlFlow.EmitInlinePerform(n); return false; }
    public bool Visit(BoundExceptionPerform n) { _controlFlow.EmitExceptionPerform(n); return false; }
    public bool Visit(BoundOutOfLinePerform n) { _controlFlow.EmitOutOfLinePerform(n); return false; }
    public bool Visit(BoundSetConditions n) { _set.EmitSet(n); return false; }
    public bool Visit(BoundSetSwitches n) { _alterSwitch.EmitSetSwitches(n); return false; }
    public bool Visit(BoundAlter n) { _alterSwitch.EmitAlter(n); return false; }
    public bool Visit(BoundGoToAlterable n) { _alterSwitch.EmitGoTo(n); return true; }
    public bool Visit(BoundSetTo n) { _set.EmitSetTo(n); return false; }
    public bool Visit(BoundSetUpDown n) { _set.EmitSetUpDown(n); return false; }
    public bool Visit(BoundSetCapacity n) { _set.EmitSetCapacity(n); return false; }
    public bool Visit(BoundHoldTableAll n) { _tableHold.Emit(n); return false; }
    public bool Visit(BoundSetSize n) { _set.EmitSetSize(n); return false; }
    public bool Visit(BoundSetContent n) { _set.EmitSetContent(n); return false; }
    public bool Visit(BoundSearch n) { _controlFlow.EmitSearch(n); return false; }
    public bool Visit(BoundEvaluate n) { _evaluate.Emit(n); return false; }
    public bool Visit(BoundInspect n) { _inspect.Emit(n); return false; }
    public bool Visit(BoundCorresponding n) { _corresponding.Emit(n); return false; }

    // ── Sequential file I/O ──────────────────────────────────────────────────────────────────────────────────
    public bool Visit(BoundOpen n) { _seqIo.OpenClose.EmitOpen(n); return false; }
    public bool Visit(BoundClose n) { _seqIo.OpenClose.EmitClose(n); return false; }
    public bool Visit(BoundUnlock n) { _seqIo.OpenClose.EmitUnlock(n); return false; }
    public bool Visit(BoundWrite n) { _seqIo.Write.EmitWrite(n); return false; }
    public bool Visit(BoundRead n) { _seqIo.Read.EmitRead(n); return false; }
    public bool Visit(BoundRewrite n) { _seqIo.Write.EmitRewrite(n); return false; }

    // ── Keyed (relative/indexed) file I/O ────────────────────────────────────────────────────────────────────
    public bool Visit(BoundKeyedRead n) { _keyedIo.EmitRead(n); return false; }
    public bool Visit(BoundKeyedWrite n) { _keyedIo.EmitWrite(n); return false; }
    public bool Visit(BoundKeyedRewrite n) { _keyedIo.EmitRewrite(n); return false; }
    public bool Visit(BoundKeyedDelete n) { _keyedIo.EmitDelete(n); return false; }
    public bool Visit(BoundKeyedStart n) { _keyedIo.EmitStart(n); return false; }
    public bool Visit(BoundKeyedDeleteFile n) { _keyedIo.EmitDeleteFile(n); return false; }

    // ── SORT / MERGE / RELEASE / RETURN ──────────────────────────────────────────────────────────────────────
    public bool Visit(BoundSort n) { _sort.EmitSort(n); return false; }
    public bool Visit(BoundTableSort n) { _sort.EmitTableSort(n); return false; }
    public bool Visit(BoundMerge n) { _sort.EmitMerge(n); return false; }
    public bool Visit(BoundRelease n) { _sort.EmitRelease(n); return false; }
    public bool Visit(BoundReturn n) { _sort.EmitReturn(n); return false; }

    // ── STRING / UNSTRING / ACCEPT / INITIALIZE ──────────────────────────────────────────────────────────────
    public bool Visit(BoundStringStmt n) { _strings.EmitString(n); return false; }
    public bool Visit(BoundUnstringStmt n) { _strings.EmitUnstring(n); return false; }
    public bool Visit(BoundAccept n) { _acceptDisplay.EmitAccept(n); return false; }
    public bool Visit(BoundInitialize n) { _initialize.Emit(n); return false; }
    public bool Visit(BoundValidate n) { _validate.Emit(n); return false; }

    // ── Report Writer (ISO §2023:14.9) ────────────────────────────────────────────────────────────────────────────
    public bool Visit(BoundInitiate n) { _reportWriter.EmitInitiate(n); return false; }     // §2023:14.9.21
    public bool Visit(BoundGenerate n) { _reportWriter.EmitGenerate(n); return false; }     // §2023:14.9.16
    public bool Visit(BoundTerminate n) { _reportWriter.EmitTerminate(n); return false; }   // §2023:14.9.46
    public bool Visit(BoundSuppress n) { _reportWriter.EmitSuppress(n); return false; }     // §2023:14.9.45

    // ── Interprogram: CALL / CANCEL / EXIT PROGRAM / GOBACK ──────────────────────────────────────────────────
    public bool Visit(BoundCallProgram n) => _call.EmitCall(n);
    public bool Visit(BoundCancel n) { _call.EmitCancel(n); return false; }
    public bool Visit(BoundExitProgram n) { _call.EmitExitProgram(n); return false; }
    public bool Visit(BoundGoback n) => _call.EmitGoback(n);

    // ── OO: INVOKE / SET object ref (ISO §2023:14.9.23/§2023:14.9.39; deep-dive D5/D8/D10) ─────────────────────────────
    public bool Visit(BoundInvoke n) { _oo.EmitInvoke(n); return false; }                 // §2023:14.9.23
    public bool Visit(BoundInvokeUniversal n) { _oo.EmitUniversalInvoke(n); return false; }   // D10 universal dispatch (GR7c)
    public bool Visit(BoundInvokeNull n) { _oo.EmitNullInvoke(n); return false; }          // INVOKE NULL → EC-OO-NULL (§2023:14.9.23.4 GR5)
    public bool Visit(BoundSetObjectRef n) { _oo.EmitSetObjectRef(n); return false; }      // SET F5 (§2023:14.9.39; D-U7)
    public bool Visit(BoundObjectView n) { _oo.EmitObjectView(n); return false; }          // object-view pre-op (§2023:8.4.3.5; kb/Work PB1425)
    public bool Visit(BoundSelfReference n) { _oo.EmitSelfReference(n); return false; }    // SELF as an identifier operand (§2023:8.4.3.8; kb/Work PB1425)

    // ── Pointers: SET / ALLOCATE / FREE (ISO §2023:14.9.39/§2023:14.9.3/§2023:14.9.15; Phase-4b) ────────────────────────────
    public bool Visit(BoundSetPointer n) { _set.EmitSetPointer(n); return false; }               // SET F7 (the whole printed receiving list)
    public bool Visit(BoundSetLocale n) { _set.EmitSetLocale(n); return false; }                 // SET LOCALE F11 (T1)
    public bool Visit(BoundSaveLocale n) { _set.EmitSaveLocale(n); return false; }               // SET … TO LOCALE F12 (T1)
    public bool Visit(BoundSetProgramPointer n) { _set.EmitSetProgramPointer(n); return false; } // SET program-pointer F9 (P10 Step 7)
    public bool Visit(BoundSetFunctionPointer n) { _set.EmitSetFunctionPointer(n); return false; } // SET function-pointer F8 (kb/Work PB452)
    public bool Visit(BoundSetMessageTag n) { _set.EmitSetMessageTag(n); return false; }         // SET message-tag F17 (kb/Work PB4740)
    public bool Visit(BoundSetFunctionAddress n) { _ptr.EmitSetFunctionAddress(n); return false; } // SET … TO ADDRESS OF FUNCTION (ISO §2023:8.4.3.12)
    public bool Visit(BoundSetEntry n) { _ptr.EmitSetEntry(n); return false; }                   // SET … TO ENTRY (§2023:8.4.3.13)
    public bool Visit(BoundSetPointerUpDown n) { _ptr.EmitSetPointerUpDown(n); return false; }     // SET F10
    public bool Visit(BoundAllocate n) { _ptr.EmitAllocate(n); return false; }                     // ALLOCATE §2023:14.9.3
    public bool Visit(BoundFree n) { _ptr.EmitFree(n); return false; }                             // FREE §2023:14.9.15

    public bool Visit(BoundMethodReturn n)
    {
        // method GOBACK/EXIT METHOD (D8). GR1b (§2023:14.9.18.4): the RAISING stages BEFORE the throw; the entry's
        // catch(MethodReturn) still delivers the RETURNING local + copy-outs, so the INVOKE-site pickup sees the
        // exception only AFTER the result — the result-before-exception ordering for free (D-EO6).
        if (n.Raising is { } mrr) _call.EmitRaisingStage(mrr, "GOBACK");
        _ctx.Writer.Line($"{_dispatchState.ReturnToActivator(inMethod: true)}   // terminate the METHOD only — at the method entry (ISO §2023:14.9.18.4 GR4)");
        return true;
    }

    // ── Exception-condition model (ISO §2023:7.3.25 / §2023:14.9.29 / §2023:14.9.33 / §2023:14.9.39) ─────────────────────────────
    public bool Visit(BoundRaiseObject n) => _ecEmit.EmitRaiseObject(n);   // EC-OO (§2023:14.9.29; §2023:14.6.13.1.5)
    public bool Visit(BoundEcChecked n) => _ecEmit.EmitChecked(n);         // TURN scope (§2023:7.3.25)
    public bool Visit(BoundActivationSite n) => _ecEmit.EmitActivationSite(n);   // §2023:14.9.33.4 GR2a.2 (PB892)
    public bool Visit(BoundDebugTriggered n) => _debug.Emit(n, EmitStatement);   // X3.23-1985 USE FOR DEBUGGING general rules 5-8 (D20)
    public bool Visit(BoundRaise n) => _ecEmit.EmitRaise(n);               // RAISE (§2023:14.9.29)
    public bool Visit(BoundResume n) => _ecEmit.EmitResume(n);   // RESUME (§2023:14.9.33) — unwinds, unless GR1 makes it a CONTINUE
    public bool Visit(BoundSetLastException n)
    {
        if (SetNodes.TryClearException(_ctx, out var node)) _ctx.Writer.Node(node);
        else _ctx.Writer.Line($"{RuntimeApi.Access.ExceptionStateClear}();   // SET LAST EXCEPTION TO OFF (ISO §2023:14.9.39 F13)");
        return false;
    }
}
