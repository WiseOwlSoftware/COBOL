// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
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

internal sealed class StatementEmitter : IBoundStatementVisitor<Lowered>, IStatementSink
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

    /// <summary>The bounded dispatch that runs ONE procedure range from inside a statement — an out-of-line
    /// PERFORM, a SORT/MERGE INPUT or OUTPUT PROCEDURE, as the nodes of <see cref="DispatchState.DispatchCallNodes"/> (the ONE caller of them:
    /// <c>ProcedureRangeCheckingDriftTests</c> pins that): the range's paragraphs are OTHER source statements, so
    /// when the enclosing statement's guard has run-time checking flags standing they run inside an all-off
    /// <see cref="EcEmitter.CheckingBaseline"/> scope and set only what their own lines enable (§2023:7.3.25.4
    /// GR6). Nothing is emitted around the call when no flag guard encloses it. <paramref name="lastUsed"/> is the per-PERFORM <c>bool</c> local an
    /// ITERATIVE out-of-line PERFORM declared before its loop (null for every other call): the call passes it as the dispatch method's <c>__lastUsed</c>
    /// argument and sets it, so the PERFORM's first execution of the range is the explicit transfer it is and every later one is the implicit transfer
    /// from the control mechanism, which enters an independent segment in its last-used state (§1985:XVI.1.4.3, the last-used case (1); §1985:IV.4.4.2 GR1).</summary>
    public ImmutableArray<EmitStmt> EmitProcedureRange(PcRange range, string comment = "", Local? lastUsed = null) =>
        _ecEmit.CheckingBaseline(() =>
        {
            var b = _dispatchState.Builder;
            using var family = b.Family(Tree.EmitFamily.PerformAndGoTo);
            return [.. _dispatchState.DispatchCallNodes(_ctx.Element, _ctx.Tree?.Self, range, comment, lastUsed)];
        });

    /// <summary>Lower a statement list (a paragraph case, an IF branch, or an inline-PERFORM body), suppressing dead code after an unconditional transfer; its
    /// <see cref="Lowered.Transfers"/> says whether the list ends by transferring control out of the case.
    /// <para>⛔ THE LIST IS A REGION BOUNDARY. Every member is a source statement of its own and
    /// carries its own <c>BoundEcChecked</c> — or none, because §2023:7.3.25.4 GR6 enables nothing at ITS line — so the
    /// enclosing statement's EC region must not stay ambient across it. See
    /// <see cref="EcEmitter.NestedStatements"/> for what leaving it ambient cost §2023:14.9.28.4 GR14.</para></summary>
    public Lowered EmitStatementList(IReadOnlyList<BoundStatement> stmts) =>
        _ecEmit.NestedStatements(() =>
        {
            var body = ImmutableArray.CreateBuilder<EmitStmt>();
            bool terminated = false;
            foreach (var st in stmts)
            {
                if (terminated) break;   // unreachable after an unconditional GO TO / STOP / EXIT PARAGRAPH
                var lowered = EmitStatement(st);
                body.AddRange(lowered.Statements);
                terminated = lowered.Transfers;
            }
            return new Lowered(body.ToImmutable(), terminated);
        });

    private readonly List<StatementSpan> _mappings = [];   // the statements being lowered that map a span of their own, innermost last

    /// <summary>Lower one statement: its nodes, and whether it unconditionally transfers control out of the paragraph case.
    /// Dispatch is the generated exhaustive <see cref="IBoundStatementVisitor{T}"/> (PHASE-07 Step 6b): every bound
    /// statement leaf has a <c>Visit</c> below, so a missing arm is a COMPILE error. An operand-evaluation step (<see cref="BoundStatement.OperandEvaluation"/>)
    /// is lowered inside <c>DispatchState</c>'s operand-evaluation scope, so every RESUME
    /// landing its raise sites build unwinds to the carrying statement's <see cref="BoundActivationSite"/> — one
    /// decision, here, for the hoisted step, the lambda-captured step (<c>ConditionRenderer.PreOps</c>) and the
    /// per-operation step (<c>ControlFlowEmitter.RenderPerEvaluation</c>) alike.
    /// <para>⛔ THE STATEMENT'S BOUNDARY (DESIGN-listing.md section 6.9): a statement written at a place of its own is one <see cref="StatementScope"/> around its
    /// nodes, stamped with the statement's family, whose sequence point is at its first code. A nested statement at the same span (a wrapper's inner statement) is
    /// the same statement and maps nothing of its own, and a statement with no position of its own belongs to the statement enclosing it.</para></summary>
    public Lowered EmitStatement(BoundStatement s)
    {
        // A statement that leaves the sequence owes the after-statement debugging sections of the statements enclosing it first
        // (X3.23-1985 USE FOR DEBUGGING general rules 5 d / 6 c; DebugTriggerEmitter.LandBeforeTransfer).
        ImmutableArray<EmitStmt> before = s is IBoundTransfersControl ? _debug.LandBeforeTransfer() : [];
        var span = s.Span is { } own && (_mappings.Count == 0 || _mappings[^1] != own) ? own : null;
        if (span is not null) _mappings.Add(span);
        Lowered lowered;
        try { lowered = Bounded(s); }
        finally { if (span is not null) _mappings.RemoveAt(_mappings.Count - 1); }
        if (span is not null)
        {
            var b = _ctx.NodeBuilder;
            using var family = b.Family(Tree.EmitFamilies.Of(s).Family);
            lowered = lowered with { Statements = [b.Statement(span, b.Block(lowered.Statements))] };
        }
        return before.IsEmpty ? lowered : lowered with { Statements = [.. before, .. lowered.Statements] };
    }

    /// <summary>The statement's nodes inside its boundary: the arithmetic in force, a debugging section's DEBUG-LINE, then the statement itself.</summary>
    private Lowered Bounded(BoundStatement s)
    {
        // the arithmetic in force for the statement is the one the binder bound it under (§2002:8.8.1.3).
        using var arithmetic = s.NativeArithmeticOperation is { } native
            ? _ctx.NativeArithmeticOperation.Push(native) : (Scoped<bool>.RestoreScope?)null;
        // §1985:XV.3.2.4 GR21 a: the DEBUG-LINE of a USE procedure's debugging section is the statement that causes the procedure to run.
        ImmutableArray<EmitStmt> debugLine = [];
        if (_ctx.Element.DebugActive && _ctx.Element.DebugUseProcedure && s.DebugLine > 0)
        {
            var b = _dispatchState.Builder;
            using var debugging = b.Family(Tree.EmitFamily.Debugging);
            debugLine = [.. _dispatchState.DebugLineNodes(_ctx.Element, b, _ctx.Tree?.Self, s.DebugLine)];
        }
        Lowered lowered;
        if (!s.OperandEvaluation || _dispatchState.InOperandEvaluation) lowered = s.Accept(this);
        else
        {
            bool saved = _dispatchState.EnterOperandEvaluation();
            try { lowered = s.Accept(this); }
            finally { _dispatchState.ExitOperandEvaluation(saved); }
        }
        return debugLine.IsEmpty ? lowered : lowered with { Statements = [.. debugLine, .. lowered.Statements] };
    }

    // ── Control flow / no-op ─────────────────────────────────────────────────────────────────────────────────
    public Lowered Visit(BoundStop n)
    {
        // STOP RUN … WITH {NORMAL|ERROR} STATUS [value] (§2023:14.9.42.4 GR5): pass the status to the OS (the process
        // exit code) before unwinding. No status phrase ⇒ no SetExitStatus (exit stays 0 — byte-identical default).
        if (TerminationNodes.TryStopRun(_ctx, n, out var nodes)) return Lowered.Transfer(nodes);
        // a status VALUE is still the numeric family's text (NumericRenderer.ExitStatus); the end signal is a node.
        var b = _ctx.NodeBuilder;
        using var family = b.Family(Tree.EmitFamily.Termination);
        EmitStmt stop = b.Throw(b.New(RuntimeRefs.StopRun.New));
        return Lowered.Transfer(n.Status is { } st ? [b.TextStatement(RuntimeApi.SetExitStatus(_num.ExitStatus(st)) + ";"), stop] : [stop]);
    }

    public Lowered Visit(BoundStopLiteral n)
    {
        // X3.23-1985 STOP literal: communicate to the operator (stderr), then continue (BoundTree doc).
        return TerminationNodes.TryStopLiteral(_ctx, n, out var node)
            ? Lowered.Through([node])
            : throw new InvalidOperationException("internal: a STOP literal is lowered in a unit with no tree");
    }

    // X3.23-1985 USE FOR DEBUGGING (VCR 7.17): a GO TO transfer is DEBUG-CONTENTS SPACES (Transfer); EXIT PARAGRAPH returns to the paragraph end
    // (a controlled fall-through into pc+1) — DEBUG-CONTENTS "FALL THROUGH". DEBUG-LINE is the transferring statement's own source line.
    // ⛔ Every one of these leaves the paragraph body through the dispatcher's transfer label (DispatchState.TransferOutNodes) and never through a bare `break;`,
    // which C# binds to the innermost lowered container (an inline PERFORM's loop, a DEPENDING switch) rather than to the dispatcher (see EmitterState.cs).
    public Lowered Visit(BoundGoTo n) => Lowered.Transfer(_controlFlow.EmitGoTo(n));
    public Lowered Visit(BoundExitParagraph n) => Lowered.Transfer(_controlFlow.EmitExitParagraph(n));
    public Lowered Visit(BoundExitSection n) => Lowered.Transfer(_controlFlow.EmitExitSection(n));
    public Lowered Visit(BoundExitPerform n) => Lowered.Transfer(_controlFlow.EmitExitPerform(n));

    public Lowered Visit(BoundGoToDepending n) => Lowered.Through(_controlFlow.EmitGoToDepending(n));
    public Lowered Visit(BoundNop n) => Lowered.Through([]);
    // COMMIT/ROLLBACK (ISO §2023:14.9.7, §2023:14.9.36): the run unit's commit control — GR1's CONTINUE when no
    // clause is active is the runtime's answer, because a clause of ANY element of the run unit makes it act.
    public Lowered Visit(BoundCommitRollback n) => Lowered.Through(_transactions.EmitStatement(n));
    public Lowered Visit(BoundCommunicationStatement n) => Lowered.Through(_communication.Emit(n));
    // The asynchronous messaging facility's statements (ISO §2023:14.9.38, §2023:14.9.31; DESIGN-message-control.md §4.4).
    public Lowered Visit(BoundSendToServer n) => Lowered.Through(_messaging.Emit(n));
    public Lowered Visit(BoundSendResponse n) => Lowered.Through(_messaging.Emit(n));
    public Lowered Visit(BoundReceiveMessage n) => Lowered.Through(_messaging.Emit(n));
    /// <summary>⛔ THE INTERVAL OF A RECEIVE'S CONTINUE AFTER, ONE ARM PER CARRIER, THE SIBLING OF <see cref="ContinueAfterCall"/> (DESIGN-message-control.md
    /// §0 Q5): <c>CobolTiming.Interval</c> takes GR1's sign and whole seconds from the value in its own domain, the rule CONTINUE AFTER suspends by, so a RECEIVE waits exactly as
    /// long as the CONTINUE statement would. A carrier this switch does not map throws.</summary>
    internal static string IntervalCall(NumX x) => x.Carrier switch
    {
        NumXCarrier.Binary64 or NumXCarrier.Sdidi => RuntimeApi.TimingInterval(x.Expr),
        NumXCarrier.UnsignedWide => RuntimeApi.TimingIntervalScaled($"(UInt128)({x.Expr})", x.Scale.ToString()),
        NumXCarrier.Scaled => RuntimeApi.TimingIntervalScaled($"(Int128)({x.Expr})", x.Scale.ToString()),
        _ => throw new InvalidOperationException($"CONTINUE AFTER: no interval call for the carrier {x.Carrier}"),
    };

    public Lowered Visit(BoundContinueAfter n) => Lowered.Through(_controlFlow.EmitContinueAfter(n));

    public Lowered Visit(BoundImplicitSeries n)
    {
        // The implicit statements of a multi-operand verb, rendered consecutively — ISO §2023:14.9.20.4 GR3 and its six
        // siblings (see BoundImplicitSeries). There is NOTHING to emit for the boundary itself: the boundary IS
        // each member's own statement site, which EcNameSetBinder.EcWrap gave it by distributing the checked wrapper, and
        // a declarative's RESUME … NEXT STATEMENT then falls out of that member's guard into the next member.
        // "Terminates" iff the last member does — a member that transfers control behaves exactly as the separate
        // statement the standard says it is.
        return Consecutive(n.Members);
    }

    /// <summary>Statements lowered one after another, every one of them, as the parts of ONE source statement (a desugar's steps, an implicit series): the result transfers
    /// control iff the last part does.</summary>
    private Lowered Consecutive(IEnumerable<BoundStatement> parts)
    {
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        bool terminated = false;
        foreach (var part in parts)
        {
            var lowered = EmitStatement(part);
            body.AddRange(lowered.Statements);
            terminated = lowered.Transfers;
        }
        return new Lowered(body.ToImmutable(), terminated);
    }

    public Lowered Visit(BoundReceiverBrackets n) => _brackets.Emit(n);   // the accessors go around each receiver

    public Lowered Visit(BoundSequence n)
    {
        // Render children consecutively (D-P2); "terminates" iff the last child does (a GET/SET
        // wrapper never changes the wrapped statement's fall-through shape).
        Lowered Steps() => Consecutive(n.Steps);
        // An INVOKE's BY REFERENCE views read the identification its sequence declared from inside their lambdas (§2023:14.9.23.4 GR7a, §2023:14.2.3 GR8): the sequence is
        // one capture frame around both.
        if (!OoEmitter.CapturesIdentification(n) || _ctx.Tree is not { } tree) return Steps();
        using var statements = tree.Builder.Family(Tree.EmitFamily.ObjectOrientedStatements);
        return PlaceIdentification.InCaptureFrame(_ctx, tree, Steps);
    }

    public Lowered Visit(BoundNextSentence n) => Lowered.Transfer(_controlFlow.EmitNextSentence(n));

    public Lowered Visit(BoundUnsupported n) => Lowered.Through(BinderResidueNodes.Unsupported(_ctx, _dispatchState, n));
    // A skeleton's bound tree is never emitted (OoDriver.SkeletonClasses): reaching one here is a pipeline defect.
    public Lowered Visit(BoundDeferredToExpansion n) => throw BinderResidueNodes.Deferred(n);

    /// <summary>A refusal can never be compiled into a program: <see cref="BoundRejected.Report"/>
    /// recorded an error, and an error fails the compile before code generation. Arriving here means that
    /// invariant broke, and emitting anything — a no-op, a loud stage — would ship a statement the source got wrong.</summary>
    public Lowered Visit(BoundRejected n) => throw BinderResidueNodes.Rejected(n);

    // ── DISPLAY / MOVE / arithmetic ──────────────────────────────────────────────────────────────────────────
    public Lowered Visit(BoundDisplay n) => Lowered.Through(_acceptDisplay.EmitDisplay(n));
    public Lowered Visit(BoundMove n) => Lowered.Through(_move.Emit(n));
    public Lowered Visit(BoundAddTo n) => Lowered.Through(_arith.EmitInPlace(n.Targets, "+", n.Addends, n.SizeError));
    public Lowered Visit(BoundAddGiving n) => Lowered.Through(_arith.EmitGiving(n.Targets, rcv => _num.Fold(n.Addends, rcv), n.SizeError));
    public Lowered Visit(BoundSubtractFrom n) => Lowered.Through(_arith.EmitInPlace(n.Targets, "-", n.Minuends, n.SizeError));
    public Lowered Visit(BoundSubtractGiving n) => Lowered.Through(_arith.EmitGiving(n.Targets, rcv => _num.Combine(_num.Render(n.From, rcv), "-", _num.Fold(n.Minuends, rcv), rcv), n.SizeError));
    public Lowered Visit(BoundMultiplyBy n) => Lowered.Through(_arith.EmitInPlace(n.Targets, "*", [n.A], n.SizeError));
    public Lowered Visit(BoundMultiplyGiving n) => Lowered.Through(_arith.EmitMultiplyGiving(n.Targets, n.A, n.B, n.SizeError));
    public Lowered Visit(BoundDivideInto n) => Lowered.Through(_arith.EmitDivide(n.Targets, null, n.Divisor, n.SizeError));
    public Lowered Visit(BoundDivideGiving n) => Lowered.Through(_arith.EmitDivide(n.Targets, n.Dividend, n.Divisor, n.SizeError));
    public Lowered Visit(BoundDivideRemainder n) => Lowered.Through(_arith.EmitDivideRemainder(n));
    public Lowered Visit(BoundCompute n) => Lowered.Through(_arith.EmitCompute(n));
    public Lowered Visit(BoundComputeBoolean n) => Lowered.Through(_arith.EmitComputeBoolean(n));
    public Lowered Visit(BoundPositionValue n) => Lowered.Through(_arith.EmitPositionValue(n));
    public Lowered Visit(BoundIdentify n) => Lowered.Through(PlaceIdentification.Declare(_ctx, Tree.EmitFamily.PlaceAccess, n));

    // ── Conditionals / loops / SEARCH / EVALUATE ─────────────────────────────────────────────────────────────
    public Lowered Visit(BoundIf n) => Lowered.Through(_controlFlow.EmitIf(n));
    public Lowered Visit(BoundInlinePerform n) => Lowered.Through(_controlFlow.EmitInlinePerform(n));
    public Lowered Visit(BoundExceptionPerform n) => Lowered.Through(_exceptionPerform.EmitExceptionPerform(n));
    public Lowered Visit(BoundOutOfLinePerform n) => Lowered.Through(_controlFlow.EmitOutOfLinePerform(n));
    public Lowered Visit(BoundSetConditions n) => Lowered.Through(_set.EmitSet(n));
    public Lowered Visit(BoundSetSwitches n) => Lowered.Through(_setSwitches.EmitSetSwitches(n));
    public Lowered Visit(BoundAlter n) => Lowered.Through(_alterSwitch.EmitAlter(n));
    public Lowered Visit(BoundGoToAlterable n) => Lowered.Transfer(_alterSwitch.EmitGoTo(n));
    public Lowered Visit(BoundSetTo n) => Lowered.Through(_set.EmitSetTo(n));
    public Lowered Visit(BoundSetUpDown n) => Lowered.Through(_set.EmitSetUpDown(n));
    public Lowered Visit(BoundSetCapacity n) => Lowered.Through(_set.EmitSetCapacity(n));
    public Lowered Visit(BoundHoldTableAll n) => Lowered.Through(_tableHold.Emit(n));
    public Lowered Visit(BoundSetSize n) => Lowered.Through(_set.EmitSetSize(n));
    public Lowered Visit(BoundSetContent n) => Lowered.Through(_set.EmitSetContent(n));
    public Lowered Visit(BoundSearch n) => Lowered.Through(_search.EmitSearch(n));
    public Lowered Visit(BoundEvaluate n) => Lowered.Through(_evaluate.Emit(n));
    public Lowered Visit(BoundInspect n) => Lowered.Through(_inspect.Emit(n));
    public Lowered Visit(BoundCorresponding n) => Lowered.Through(_corresponding.Emit(n));

    // ── Sequential file I/O ──────────────────────────────────────────────────────────────────────────────────
    public Lowered Visit(BoundOpen n) => Lowered.Through(_seqIo.OpenClose.EmitOpen(n));
    public Lowered Visit(BoundClose n) => Lowered.Through(_seqIo.OpenClose.EmitClose(n));
    public Lowered Visit(BoundUnlock n) => Lowered.Through(_seqIo.OpenClose.EmitUnlock(n));
    public Lowered Visit(BoundWrite n) => Lowered.Through(_seqIo.Write.EmitWrite(n));
    public Lowered Visit(BoundRead n) => Lowered.Through(_seqIo.Read.EmitRead(n));
    public Lowered Visit(BoundRewrite n) => Lowered.Through(_seqIo.Write.EmitRewrite(n));

    // ── Keyed (relative/indexed) file I/O ────────────────────────────────────────────────────────────────────
    public Lowered Visit(BoundKeyedRead n) => Lowered.Through(_keyedIo.EmitRead(n));
    public Lowered Visit(BoundKeyedWrite n) => Lowered.Through(_keyedIo.EmitWrite(n));
    public Lowered Visit(BoundKeyedRewrite n) => Lowered.Through(_keyedIo.EmitRewrite(n));
    public Lowered Visit(BoundKeyedDelete n) => Lowered.Through(_keyedIo.EmitDelete(n));
    public Lowered Visit(BoundKeyedStart n) => Lowered.Through(_keyedIo.EmitStart(n));
    public Lowered Visit(BoundKeyedDeleteFile n) => Lowered.Through(_keyedIo.EmitDeleteFile(n));

    // ── SORT / MERGE / RELEASE / RETURN ──────────────────────────────────────────────────────────────────────
    public Lowered Visit(BoundSort n) => Lowered.Through(_sort.EmitSort(n));
    public Lowered Visit(BoundTableSort n) => Lowered.Through(_sort.EmitTableSort(n));
    public Lowered Visit(BoundMerge n) => Lowered.Through(_sort.EmitMerge(n));
    public Lowered Visit(BoundRelease n) => Lowered.Through(_sort.EmitRelease(n));
    public Lowered Visit(BoundReturn n) => Lowered.Through(_sort.EmitReturn(n));

    // ── STRING / UNSTRING / ACCEPT / INITIALIZE ──────────────────────────────────────────────────────────────
    public Lowered Visit(BoundStringStmt n) => Lowered.Through(_strings.EmitString(n));
    public Lowered Visit(BoundUnstringStmt n) => Lowered.Through(_strings.EmitUnstring(n));
    public Lowered Visit(BoundAccept n) => Lowered.Through(_acceptDisplay.EmitAccept(n));
    public Lowered Visit(BoundInitialize n) => Lowered.Through(_initialize.Emit(n));
    public Lowered Visit(BoundValidate n) => Lowered.Through(_validate.Emit(n));

    // ── Report Writer (ISO §2023:14.9) ────────────────────────────────────────────────────────────────────────────
    public Lowered Visit(BoundInitiate n) => Lowered.Through(_reportWriter.EmitInitiate(n));     // §2023:14.9.21
    public Lowered Visit(BoundGenerate n) => Lowered.Through(_reportWriter.EmitGenerate(n));     // §2023:14.9.16
    public Lowered Visit(BoundTerminate n) => Lowered.Through(_reportWriter.EmitTerminate(n));   // §2023:14.9.46
    public Lowered Visit(BoundSuppress n) => Lowered.Through(_reportWriter.EmitSuppress(n));     // §2023:14.9.45

    // ── Interprogram: CALL / CANCEL / EXIT PROGRAM / GOBACK ──────────────────────────────────────────────────
    public Lowered Visit(BoundCallProgram n) => _call.EmitCall(n);
    public Lowered Visit(BoundCancel n) => Lowered.Through(_call.EmitCancel(n));
    public Lowered Visit(BoundExitProgram n) => Lowered.Through(_call.EmitExitProgram(n));
    public Lowered Visit(BoundGoback n) => _call.EmitGoback(n);

    // ── OO: INVOKE / SET object ref (ISO §2023:14.9.23/§2023:14.9.39; deep-dive D5/D8/D10) ─────────────────────────────
    public Lowered Visit(BoundInvoke n) => Lowered.Through(_oo.EmitInvoke(n));                 // §2023:14.9.23
    public Lowered Visit(BoundInvokeUniversal n) => Lowered.Through(_oo.EmitUniversalInvoke(n));   // D10 universal dispatch (GR7c)
    public Lowered Visit(BoundInvokeNull n) => Lowered.Through(_oo.EmitNullInvoke(n));          // INVOKE NULL → EC-OO-NULL (§2023:14.9.23.4 GR5)
    public Lowered Visit(BoundSetObjectRef n) => Lowered.Through(_oo.EmitSetObjectRef(n));      // SET F5 (§2023:14.9.39; D-U7)
    public Lowered Visit(BoundObjectView n) => Lowered.Through(_oo.EmitObjectView(n));          // object-view pre-op (§2023:8.4.3.5)
    public Lowered Visit(BoundSelfReference n) => Lowered.Through(_oo.EmitSelfReference(n));    // SELF as an identifier operand (§2023:8.4.3.8)

    // ── Pointers: SET / ALLOCATE / FREE (ISO §2023:14.9.39/§2023:14.9.3/§2023:14.9.15; Phase-4b) ────────────────────────────
    public Lowered Visit(BoundSetPointer n) => Lowered.Through(_set.EmitSetPointer(n));               // SET F7 (the whole printed receiving list)
    public Lowered Visit(BoundSetLocale n) => Lowered.Through(_set.EmitSetLocale(n));                 // SET LOCALE F11 (T1)
    public Lowered Visit(BoundSaveLocale n) => Lowered.Through(_set.EmitSaveLocale(n));               // SET … TO LOCALE F12 (T1)
    public Lowered Visit(BoundSetProgramPointer n) => Lowered.Through(_set.EmitSetProgramPointer(n)); // SET program-pointer F9 (P10 Step 7)
    public Lowered Visit(BoundSetFunctionPointer n) => Lowered.Through(_set.EmitSetFunctionPointer(n)); // SET function-pointer F8
    public Lowered Visit(BoundSetMessageTag n) => Lowered.Through(_set.EmitSetMessageTag(n));         // SET message-tag F17
    public Lowered Visit(BoundSetFunctionAddress n) => Lowered.Through(_ptr.EmitSetFunctionAddress(n)); // SET … TO ADDRESS OF FUNCTION (ISO §2023:8.4.3.12)
    public Lowered Visit(BoundSetEntry n) => Lowered.Through(_ptr.EmitSetEntry(n));                   // SET … TO ENTRY (§2023:8.4.3.13)
    public Lowered Visit(BoundSetPointerUpDown n) => Lowered.Through(_ptr.EmitSetPointerUpDown(n));     // SET F10
    public Lowered Visit(BoundAllocate n) => Lowered.Through(_ptr.EmitAllocate(n));                     // ALLOCATE §2023:14.9.3
    public Lowered Visit(BoundFree n) => Lowered.Through(_ptr.EmitFree(n));                             // FREE §2023:14.9.15

    public Lowered Visit(BoundMethodReturn n)
    {
        // method GOBACK/EXIT METHOD (D8). GR1b (§2023:14.9.18.4): the RAISING stages BEFORE the throw; the entry's
        // catch(MethodReturn) still delivers the RETURNING local + copy-outs, so the INVOKE-site pickup sees the
        // exception only AFTER the result — the result-before-exception ordering for free (D-EO6).
        ImmutableArray<EmitStmt> staging = n.Raising is { } mrr ? _call.EmitRaisingStage(mrr, "GOBACK") : [];
        var b = _ctx.NodeBuilder;
        using var family = b.Family(Tree.EmitFamily.Termination);
        return Lowered.Transfer([.. staging, .. _dispatchState.ReturnToActivatorNodes(b, "terminate the METHOD only — at the method entry (ISO §2023:14.9.18.4 GR4)", inMethod: true)]);
    }

    // ── Exception-condition model (ISO §2023:7.3.25 / §2023:14.9.29 / §2023:14.9.33 / §2023:14.9.39) ─────────────────────────────
    public Lowered Visit(BoundRaiseObject n) => _ecEmit.EmitRaiseObject(n);   // EC-OO (§2023:14.9.29; §2023:14.6.13.1.5)
    public Lowered Visit(BoundEcChecked n) => _ecEmit.EmitChecked(n);         // TURN scope (§2023:7.3.25)
    public Lowered Visit(BoundActivationSite n) => _ecEmit.EmitActivationSite(n);   // §2023:14.9.33.4 GR2a.2
    // X3.23-1985 USE FOR DEBUGGING general rules 5-8 (D20). The after-statement fires read the statement's identified operands, so a statement that captures them (a CALL's
    // accessors) has its frame opened around the fires as well.
    public Lowered Visit(BoundDebugTriggered n)
    {
        if (!(CallEmitter.CapturesIdentification(n.Inner) || OoEmitter.CapturesIdentification(n.Inner)) || _ctx.Tree is not { } tree) return _debug.Emit(n, EmitStatement);
        using var debugging = tree.Builder.Family(Tree.EmitFamily.Debugging);
        return PlaceIdentification.InCaptureFrame(_ctx, tree, () => _debug.Emit(n, EmitStatement));
    }
    public Lowered Visit(BoundRaise n) => _ecEmit.EmitRaise(n);               // RAISE (§2023:14.9.29)
    public Lowered Visit(BoundResume n) => _ecEmit.EmitResume(n);   // RESUME (§2023:14.9.33) — unwinds, unless GR1 makes it a CONTINUE
    public Lowered Visit(BoundSetLastException n) => Lowered.Through([SetNodes.ClearException(_ctx)]);
}
