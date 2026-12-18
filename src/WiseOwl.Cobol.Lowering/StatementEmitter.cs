// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Lowering.Verbs;

namespace WiseOwl.Cobol.Lowering;


// ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════
//  The PROCEDURE-DIVISION statement dispatch (PHASE-07 Step 6b; a real collaborator since Step 9n). This class
//  is the ONE IBoundStatementVisitor<bool> — the exhaustive generated interface (WiseOwl.Cobol.Compiler.SourceGen).
//  Every bound statement leaf has a Visit below (bool = "unconditionally transfers control out of the paragraph
//  case"); the hand-maintained 79-arm switch + its loud `default` are GONE, so a NEW BoundStatement leaf is a
//  COMPILE error here (a missing Visit), never a silent runtime LoudStmt. Constructed per unit by UnitEmitters
//  as the FIRST collaborator, before the emitters that take it as their IStatementSink, so it reads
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
    private SetSwitchesEmitter _setSwitches => _u.SetSwitches;
    private ExceptionPerformEmitter _exceptionPerform => _u.ExceptionPerform;
    private SearchEmitter _search => _u.Search;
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
    /// PERFORM, a SORT/MERGE INPUT or OUTPUT PROCEDURE, as the nodes of <see cref="DispatchState.DispatchCallNodes"/> (the ONE caller of them:
    /// <c>ProcedureRangeCheckingDriftTests</c> pins that): the range's paragraphs are OTHER source statements, so
    /// when the enclosing statement's guard has run-time checking flags standing they run inside an all-off
    /// <see cref="EcEmitter.EnterCheckingBaseline"/> scope and set only what their own lines enable (§2023:7.3.25.4
    /// GR6). Nothing is emitted around the call when no flag guard encloses it. <paramref name="lastUsed"/> is the per-PERFORM <c>bool</c> local an
    /// ITERATIVE out-of-line PERFORM declared before its loop (null for every other call): the call passes it as the dispatch method's <c>__lastUsed</c>
    /// argument and sets it, so the PERFORM's first execution of the range is the explicit transfer it is and every later one is the implicit transfer
    /// from the control mechanism, which enters an independent segment in its last-used state (§1985:XVI.1.4.3, the last-used case (1); §1985:IV.4.4.2 GR1).</summary>
    public void EmitProcedureRange(PcRange range, string comment = "", Local? lastUsed = null)
    {
        using (_ecEmit.EnterCheckingBaseline())
        {
            var b = _dispatchState.Builder;
            using var family = b.Family(Tree.EmitFamily.PerformAndGoTo);
            foreach (var node in _dispatchState.DispatchCallNodes(_ctx.Element, _ctx.Tree?.Self, range, comment, lastUsed)) _ctx.Writer.Node(node);
        }
    }

    /// <summary>Emit a statement list (a paragraph case, an IF branch, or an inline-PERFORM body), suppressing dead
    /// code after an unconditional transfer; returns whether the list ends by transferring control out of the case.
    /// <para>⛔ THE LIST IS A REGION BOUNDARY. Every member is a source statement of its own and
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
    /// statement leaf has a <c>Visit</c> below, so a missing arm is a COMPILE error. An operand-evaluation step (<see cref="BoundStatement.OperandEvaluation"/>)
    /// is emitted inside <c>DispatchState</c>'s operand-evaluation scope, so every RESUME
    /// landing its raise sites write unwinds to the carrying statement's <see cref="BoundActivationSite"/> — one
    /// decision, here, for the hoisted step, the lambda-captured step (<c>ConditionRenderer.PreOpText</c>) and the
    /// per-operation step (<c>ControlFlowEmitter.RenderPerEvaluation</c>) alike.</summary>
    public bool EmitStatement(BoundStatement s)
    {
        // A statement that leaves the sequence owes the after-statement debugging sections of the statements enclosing it first
        // (X3.23-1985 USE FOR DEBUGGING general rules 5 d / 6 c; DebugTriggerEmitter.LandBeforeTransfer).
        if (s is IBoundTransfersControl) _debug.LandBeforeTransfer();
        // DESIGN-listing.md section 6.9: the statement's code is mapped to where it is written, its sequence point at its first line of code.
        using var mapped = _ctx.Writer.MapStatement(s.Span, s.Span is null ? Tree.EmitFamily.None : Tree.EmitFamilies.Of(s).Family);
        // the arithmetic in force for the statement is the one the binder bound it under (§2002:8.8.1.3).
        using var arithmetic = s.NativeArithmeticOperation is { } native
            ? _ctx.NativeArithmeticOperation.Push(native) : (Scoped<bool>.RestoreScope?)null;
        // §1985:XV.3.2.4 GR21 a: the DEBUG-LINE of a USE procedure's debugging section is the statement that causes the procedure to run.
        if (_ctx.Element.DebugActive && _ctx.Element.DebugUseProcedure && s.DebugLine > 0)
        {
            var b = _dispatchState.Builder;
            using var debugging = b.Family(Tree.EmitFamily.Debugging);
            foreach (var node in _dispatchState.DebugLineNodes(_ctx.Element, b, _ctx.Tree?.Self, s.DebugLine)) _ctx.Writer.Node(node);
        }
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
        foreach (var node in TerminationNodes.StopRun(_ctx, _num, n)) _ctx.Writer.Node(node);
        return true;
    }

    public bool Visit(BoundStopLiteral n)
    {
        // X3.23-1985 STOP literal: communicate to the operator (stderr), then continue (BoundTree doc).
        if (TerminationNodes.TryStopLiteral(_ctx, n, out var node)) { _ctx.Writer.Node(node); return false; }
        _ctx.Writer.Line($"global::System.Console.Error.WriteLine({CSharpLiteral.Format(n.Text, quote: true)});");
        return false;
    }

    // X3.23-1985 USE FOR DEBUGGING (VCR 7.17): a GO TO transfer is DEBUG-CONTENTS SPACES (Transfer); EXIT PARAGRAPH returns to the paragraph end
    // (a controlled fall-through into pc+1) — DEBUG-CONTENTS "FALL THROUGH". DEBUG-LINE is the transferring statement's own source line.
    // ⛔ Every one of these leaves the paragraph body through the dispatcher's transfer label (DispatchState.TransferOutNodes) and never through a bare `break;`,
    // which C# binds to the innermost lowered container (an inline PERFORM's loop, a DEPENDING switch) rather than to the dispatcher (see EmitterState.cs).
    public bool Visit(BoundGoTo n) { _controlFlow.EmitGoTo(n); return true; }
    public bool Visit(BoundExitParagraph n) { _controlFlow.EmitExitParagraph(n); return true; }
    public bool Visit(BoundExitSection n) { _controlFlow.EmitExitSection(n); return true; }
    public bool Visit(BoundExitPerform n) { _controlFlow.EmitExitPerform(n); return true; }

    private bool Emit(string line, bool terminated) { _ctx.Writer.Line(line); return terminated; }
    public bool Visit(BoundGoToDepending n) { _controlFlow.EmitGoToDepending(n); return false; }
    public bool Visit(BoundNop n) => false;
    // COMMIT/ROLLBACK (ISO §2023:14.9.7, §2023:14.9.36): the run unit's commit control — GR1's CONTINUE when no
    // clause is active is the runtime's answer, because a clause of ANY element of the run unit makes it act.
    public bool Visit(BoundCommitRollback n) { _transactions.EmitStatement(n); return false; }
    public bool Visit(BoundCommunicationStatement n) { _communication.Emit(n); return false; }
    // The asynchronous messaging facility's statements (ISO §2023:14.9.38, §2023:14.9.31; DESIGN-message-control.md §4.4).
    public bool Visit(BoundSendToServer n) { _messaging.Emit(n); return false; }
    public bool Visit(BoundSendResponse n) { _messaging.Emit(n); return false; }
    public bool Visit(BoundReceiveMessage n) { _messaging.Emit(n); return false; }
    public bool Visit(BoundSetMessageTag n) { _set.EmitSetMessageTag(n); return false; }         // SET message-tag F17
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
        if (n.Raising is { } mrr) _ctx.Writer.Node(_call.RaisingStage(mrr));
        foreach (var node in _dispatchState.ReturnToActivatorNodes(_ctx.NodeBuilder, "terminate the METHOD only — at the method entry (ISO §2023:14.9.18.4 GR4)", inMethod: true))
            _ctx.Writer.Node(node);
        return true;
    }

    // ── Exception-condition model (ISO §2023:7.3.25 / §2023:14.9.29 / §2023:14.9.33 / §2023:14.9.39) ─────────────────────────────
    public bool Visit(BoundRaiseObject n) => _ecEmit.EmitRaiseObject(n);   // EC-OO (§2023:14.9.29; §2023:14.6.13.1.5)
    public bool Visit(BoundEcChecked n) => _ecEmit.EmitChecked(n);         // TURN scope (§2023:7.3.25)
    public bool Visit(BoundActivationSite n) => _ecEmit.EmitActivationSite(n);   // §2023:14.9.33.4 GR2a.2
    // X3.23-1985 USE FOR DEBUGGING general rules 5-8 (D20). The after-statement fires read the statement's identified operands, so a statement that captures them (a CALL's
    // accessors) has its frame opened around the fires as well.
    public bool Visit(BoundDebugTriggered n)
    {
        if (!(CallEmitter.CapturesIdentification(n.Inner) || OoEmitter.CapturesIdentification(n.Inner)) || _ctx.Tree is not { } tree) return _debug.Emit(n, EmitStatement);
        using var debugging = tree.Builder.Family(Tree.EmitFamily.Debugging);
        return PlaceIdentification.InCaptureFrame(_ctx, tree, () => _debug.Emit(n, EmitStatement));
    }
    public bool Visit(BoundRaise n) => _ecEmit.EmitRaise(n);               // RAISE (§2023:14.9.29)
    public bool Visit(BoundResume n) => _ecEmit.EmitResume(n);   // RESUME (§2023:14.9.33) — unwinds, unless GR1 makes it a CONTINUE
    public bool Visit(BoundSetLastException n)
    {
        _ctx.Writer.Node(SetNodes.ClearException(_ctx));
        return false;
    }
}
