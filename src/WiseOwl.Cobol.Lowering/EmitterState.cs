// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Control.Signals;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Lowering.Verbs;
using WiseOwl.Cobol.Lowering.Tree;
using System.Collections.Immutable;

namespace WiseOwl.Cobol.Lowering;

// ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════
//  The emitter's mutable state. The emitters' shared mutable fields are cohesive objects, so the collaborator
//  emitters receive their shared state explicitly (ctor-threaded), never through another class's private fields.
//  DispatchState and EcState are run-unit lifetime (fields of ProgramEmitter, like NameAllocator) and hold only what is
//  written while an element's code is emitted (the pc, the transfer scope, the statement's checking state); the facts of
//  the source element itself are one immutable ElementEmissionScope per element, the root of its unit's EmitContext
//  or a method's scope pushed over it, so no fact of one element is left over for the next.
// ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════

/// <summary>The lexical region governing what an <c>EXIT PERFORM</c> compiles to (ISO §2023:14.9.14.4 GR4/GR5 /
/// §2023:14.9.28.4 GR16). For a Format-3 (exception-checking) PERFORM: a plain <c>goto</c> to the PERFORM's
/// implicit-CONTINUE-before-FINALLY label in imperative-statement-1 (<see cref="Imp1"/>), a thrown
/// <see cref="Runtime.Control.Signals.HandlerExitSignal"/> from a handler pc-range (<see cref="Handler"/>, imp-2/3/4,
/// which runs in a nested dispatcher a goto cannot leave), or a <c>goto</c> to the end label in FINALLY
/// (<see cref="Finally"/>, imp-5). For an ordinary inline PERFORM (<see cref="Inline"/>): a <c>goto</c> to the
/// per-PERFORM <c>__pexit</c> label just past the loop (EXIT PERFORM) or the <c>__pcont</c> label at the
/// loop-control boundary (EXIT PERFORM CYCLE), a bare C# <c>break</c>/<c>continue</c> cannot express GR5a/GR6
/// when a multi-level VARYING is emitted as nested loops (it would leave/cycle only the innermost). Every inline
/// PERFORM sets its own <see cref="Inline"/> region with a fresh id, so a nested inline PERFORM's EXIT PERFORM
/// targets the innermost loop (§2023:14.9.14.4 GR5a "the most closely preceding, and as yet unterminated, inline PERFORM").
/// <see cref="None"/> is a defensive fallback the binder never reaches for a valid EXIT PERFORM (SR8 permits it
/// only inside an inline/F3 PERFORM).</summary>
internal enum F3Region { None, Imp1, Handler, Finally, Inline }

/// <summary>The PC-dispatcher state the statement emitters cooperate over: which paragraph
/// is being emitted, the NEXT SENTENCE label, the one way a statement leaves the
/// current paragraph body (<see cref="TransferOutNodes"/>), and the USE-declaratives hooks.</summary>
internal sealed partial class DispatchState
{
    /// <summary>The paragraph index being emitted (for EXIT PARAGRAPH / fall-through). Written per pc case by
    /// the dispatch-method emission.</summary>
    public int CurrentPc { get; set; }

    /// <summary>The <c>PerformId</c> of the exception-checking PERFORM whose WHEN, WHEN OTHER or WHEN COMMON phrase the pc case being
    /// emitted is, or null in a paragraph of the program. Such a case is no paragraph: an EXIT PARAGRAPH or EXIT SECTION
    /// written anywhere in it, at whatever nesting, leaves the paragraph or section the PERFORM is
    /// written in, so it signals the PERFORM's boundary (<see cref="Runtime.Control.Signals.HandlerExitSignal"/>). Written per pc
    /// case by the dispatch-method emission, beside <see cref="CurrentPc"/>.</summary>
    public int? HandlerOwner { get; set; }

    /// <summary>The current Format-3 PERFORM region + its <c>PerformId</c> (see <see cref="F3Region"/>): read by
    /// <c>BoundExitPerform</c>'s emit. Default <see cref="F3Region.None"/> (an ordinary loop EXIT PERFORM). Set by
    /// <c>EmitExceptionPerform</c> (Imp1/Finally), by the dispatcher around a handler <c>case</c> (Handler), and
    /// reset to None around a nested inline/out-of-line PERFORM body.</summary>
    public (F3Region Region, int Id) F3Cur { get; private set; } = (F3Region.None, 0);

    /// <summary>Set <see cref="F3Cur"/>, returning the previous value for a later <see cref="RestoreF3Region"/>
    /// (the save/restore idiom around nested statement bodies).</summary>
    public (F3Region Region, int Id) SetF3Region(F3Region region, int id)
    {
        var saved = F3Cur;
        F3Cur = (region, id);
        return saved;
    }

    /// <summary>Restore <see cref="F3Cur"/> to a value captured by <see cref="SetF3Region"/>.</summary>
    public void RestoreF3Region((F3Region Region, int Id) saved) => F3Cur = saved;

    /// <summary>The program class's <c>bool[]</c> field of the activated-and-not-yet-returned flag of each USE procedure (<c>DeclarativeDispatchEmitter.EmitUseMachinery</c>; a local of
    /// the method in a COBOL-class method body), which <see cref="UseGuards"/> reads.</summary>
    public const string UseActiveField = "__useActive";

    /// <summary>The program class's <c>bool</c> field that is true during a CALL activation (declared by <c>ProgramClassEmitter</c>): EXIT PROGRAM is CONTINUE otherwise
    /// (§2023:14.9.14.4 GR2), and a GOBACK passes its status only when it is false (§2023:14.9.18.4 GR3).</summary>
    public const string AsCalledField = "__asCalled";

    // ── The return to the activator: direct where every frame tests for it ─────────────────
    //  A GOBACK, a called program's EXIT PROGRAM and the §2023:14.6.3 implicit GOBACK end the element from whatever
    //  dispatch frame they execute in. The frames between it and the activation entry are the element's own: the top
    //  frame, the out-of-line PERFORMs and SORT/MERGE procedures it entered (DispatchCall, which tests the result and
    //  passes its own __direct on), and the bounded runs of __RunUse and __RunDebug (which pass none, so __direct is
    //  false below them). Where __direct is true the return is `return ElementReturn.Returned` up that chain; elsewhere
    //  it is the thrown signal, whose exception filter in __RunUse (§2023:14.9.40.4 GR17) must see it pass.

    /// <summary>The parameter of every dispatch method that says the frames above it, up to the activation entry, all test
    /// its result for <c>ElementReturn.Returned</c> (<see cref="DispatchCallNodes"/> and the activation entry's own call).</summary>
    public const string DirectParam = "__direct";

    /// <summary>The index of <see cref="DirectParam"/> among a dispatch method's parameters (<c>this</c> not counted): every dispatch method is declared
    /// <c>(int __startPc, int __exitPc, bool __direct = false, …)</c>, the order <c>DispatchEmitter</c> and <c>MethodEmitter</c> write and the tree's parameter place names.</summary>
    public const int DirectParamIndex = 2;

    /// <summary>The return to the activator as emit-tree nodes (a method's too): <c>if (__direct) return ElementReturn.Returned;</c> then <c>throw new ProgramReturn()</c>
    /// (<c>MethodReturn</c> in a method, <paramref name="inMethod"/>), and the throw alone inside an operand-evaluation step. <see cref="DirectParam"/> is the dispatch method's parameter, which the program shell declares, so the
    /// tree names it by index and name; <c>ElementReturn.Returned</c> is a <c>const</c>, a constant of the tree, commented with its name. <paramref name="comment"/> is the
    /// throw's trailing citation.</summary>
    public ImmutableArray<EmitStmt> ReturnToActivatorNodes(EmitBuilder b, string? comment, bool inMethod = false)
    {
        EmitStmt signal = b.Throw(b.New(inMethod ? RuntimeRefs.MethodReturn.New : RuntimeRefs.ProgramReturn.New));
        if (comment is not null) signal = b.Commented(signal, comment);
        if (InOperandEvaluation) return [signal];
        var direct = b.Load(b.ParamAt(DirectParamIndex, DirectParam, new PrimitiveType(Primitive.Boolean)));
        var returned = b.Commented(b.Return(b.Constant(new PrimitiveType(Primitive.Int32), ElementReturn.Returned)),
            "ElementReturn.Returned: every frame above returns it in turn");
        return [b.If(direct, b.Block(returned)), signal];
    }

    /// <summary>The invocation of one selected declarative's use procedure: the single place a
    /// <see cref="BoundDeclarative"/> becomes a <c>__RunUse(id, start, end)</c> expression, for every selection
    /// path there is (<c>__IoCheck</c>, <c>__IoCheckEc</c>, <c>__EcDispatch</c>, <c>__EcObjDispatch</c>,
    /// <c>__RunGlobalUse</c> and the report engine's BEFORE REPORTING hook). The pair handed to
    /// <c>__RunUse</c> is the declarative section's own range and nothing else: ISO §2023:14.9.49.3 SR1 makes the use
    /// procedure "the remainder of the section", and §2023:14.9.14.4 GR7's NOTE puts the USE return mechanism after
    /// that section's last paragraph. A shorter end derived from paragraph shape would run the selected declarative
    /// only in part, so the pair is spelled once, here, and no selection site can differ.
    /// <para>The exception-checking (Format-3) PERFORM's <c>imp-2</c>/<c>imp-3</c>/<c>imp-4</c> handlers
    /// (<c>DeclarativeDispatchEmitter.EmitEcPerformMember</c>) also go through the generated <c>__RunUse</c>, and they do not
    /// come through here: deliberately. They are not declaratives: they are single-pc synthetic ranges appended
    /// above the pc space (<see cref="ElementEmissionScope.F3HandlerBasePc"/>) and selected by §2023:14.9.28.4 GR17, not §2023:14.9.49.4 GR3, and
    /// their pcs are runtime values of the interceptor rather than a bound node's. What this renderer owns is the
    /// question "what is a DECLARATIVE's range".</para>
    /// <para>An empty range cannot reach here. A declarative section with zero paragraphs is legal
    /// (§2023:14.4.2 / §2023:14.9.49.3 SR1 "zero, one, or more procedural paragraphs"), but the binder gives it one no-op
    /// pc precisely so the bounded dispatch has a range to run, because the selector must still STOP at it
    /// (§2023:14.9.49.4 GR3: "The first declarative that satisfies the selection criteria is executed and no other
    /// declaratives are executed"), which is not the same thing as emitting nothing the way
    /// <see cref="DispatchCallNodes"/>'s callers must. If that invariant is ever relaxed, the selector arms (not this
    /// renderer) are what must learn to say "selected, ran nothing".</para></summary>
    public EmitExpr RunUseNode(EmitBuilder b, ModuleType unitClass, int id, PcRange range, bool returnsAction)
    {
        var @int = new PrimitiveType(Primitive.Int32);
        return UseMachineryCall(b, unitClass, "__RunUse", [@int, @int, @int], returnsAction ? @int : new PrimitiveType(Primitive.Void),
            b.Constant(@int, id), b.Constant(@int, NonEmpty(id, range).Start), b.Constant(@int, range.End));
    }

    /// <summary>The local functions of the USE machinery of the object-oriented method being emitted (<see cref="EnterMethodUse"/>), or null outside one.</summary>
    public MethodUseFunctions? MethodUse { get; private set; }

    /// <summary>Emit an object-oriented method's body with its USE machinery's local functions <paramref name="functions"/> in force; the scope's disposal ends it.</summary>
    public IDisposable EnterMethodUse(MethodUseFunctions functions)
    {
        if (MethodUse is not null) throw new InvalidOperationException("internal: an object-oriented method's USE machinery is entered inside another method's");
        MethodUse = functions;
        return new MethodUseScope(this);
    }

    /// <summary>The one READ of the element's USE re-entrancy guards (<see cref="UseActiveField"/>): the local of an object-oriented method that selects its own USE procedures
    /// (<see cref="MethodUseFunctions.Slot"/>), else the field of the program class <paramref name="unitClass"/>.</summary>
    public EmitExpr UseGuards(EmitBuilder b, ModuleType unitClass) => MethodUse is { } method
        ? b.Load(b.LocalAt(method.Slot(UseActiveField)))
        : b.Load(b.FieldAt(b.Load(b.ThisAt(unitClass)), new FieldRef(unitClass, UseActiveField, new ArrayType(new PrimitiveType(Primitive.Boolean)), false)));

    private sealed class MethodUseScope(DispatchState state) : IDisposable
    {
        public void Dispose() => state.MethodUse = null;
    }

    /// <summary>The CALL of a member of the USE machinery (the selectors <c>__EcDispatch</c>, <c>__EcPerform</c>, <c>__RunF3</c> and <c>__EcObjDispatch</c>, the invoker
    /// <c>__RunUse</c>, the input-output checks <c>__IoCheck</c> and <c>__IoCheckEc</c>): the local function of that name of the object-oriented method being emitted when it declares
    /// one, else the member of the unit's class <paramref name="unitClass"/> (a program class, or the class half whose funnels serve the methods that select nothing of their own).
    /// A method's own declaratives and Format-3 PERFORM make its selection its own (§2023:14.9.49.4 GR4 a): the source element containing the statement); the one answer every
    /// caller reads, so no raise site, selector or input-output statement spells the choice.</summary>
    public EmitExpr UseMachineryCall(EmitBuilder b, ModuleType unitClass, string name, ImmutableArray<EmitType> parameters, EmitType returns, params ImmutableArray<EmitExpr> args) =>
        MethodUse?.Find(name) is { } function
            ? b.CallLocal(function, args)
            : b.Call(new MethodRef(unitClass, name, parameters, returns, false, 0), b.Load(b.ThisAt(unitClass)), args);

    private static PcRange NonEmpty(int id, PcRange range) =>
        range.IsEmpty
            ? throw new InvalidOperationException(
                $"internal: __RunUse({id}, …) requested for an EMPTY declarative range — a declarative section "
                + "always carries at least one pc so its bounded dispatch can run (ISO §2023:14.9.49.3 SR1)")
            : range;

    // ── Leaving the paragraph body: one idiom, one label ────────────────────────────────
    //  A transfer of control out of the current paragraph is spelled `__pc = <target>; goto <TransferLabel>;`
    //  and nowhere spelled as a bare C# `break;`. C# binds `break` to the innermost enclosing breakable
    //  statement, and the emitter lowers COBOL containers to real C# breakables, an inline PERFORM is a
    //  for/while/do (ControlFlowEmitter.Perform), GO TO … DEPENDING is a switch, so a `break` written
    //  for the dispatcher's `switch (__pc)` would be captured by any such container the statement happened to sit in:
    //  the transfer would be silently discarded and the paragraph's fall-through epilogue would then overwrite the target
    //  (§2023:14.9.14.4 GR6/GR7 and §2023:14.9.19.4 GR4/GR6). A `goto` cannot be captured, so
    //  a container the emitter lowers is correct by construction rather than by review.
    //  EXIT PERFORM follows the same reasoning: it uses planted __pexit/__pcont labels, as the statements
    //  that leave the dispatcher use this one.

    /// <summary>The label planted immediately after the dispatcher's <c>switch (__pc)</c> (before the at-exit
    /// return test): the one landing point for every transfer of control out of a paragraph body. Scoped per
    /// dispatch method by <see cref="BeginTransferScope"/> so a program's <c>__Dispatch</c> and an OO method's
    /// local-function <c>__MDispatch</c> each own theirs.</summary>
    public string TransferLabel { get; private set; } = "__xfer";

    /// <summary>Whether the dispatch method currently being emitted rendered at least one
    /// transfer (<see cref="MarkTransfer"/>): the label is planted only then, so a program with no transfers
    /// emits no unreferenced label.</summary>
    public bool TransferUsed { get; private set; }

    /// <summary>A label of a dispatch method that is declared where a statement first names it, or where the dispatcher plants it, whichever comes first: a label no statement jumps to
    /// is declared where it stands.</summary>
    internal sealed class PendingLabel(EmitBuilder builder, string name)
    {
        private LabelRef? _label;

        /// <summary>The label, declared on first use.</summary>
        public LabelRef Ref => _label ??= builder.NewLabel(name);
    }

    /// <summary>What <see cref="BeginTransferScope"/> saves: the scope of the dispatch method being left, restored by <see cref="EndTransferScope"/>.</summary>
    internal readonly record struct TransferScope(string Label, bool Used, DispatchFrame? Frame);

    /// <summary>The nodes a dispatch method's statements name: the builder that made the method's body, its two locals
    /// <c>__pc</c> and <c>__atExit</c>, and the labels the paragraph bodies jump to (<see cref="TransferTarget"/>, the sentence ends, the PERFORMs'). A statement that is
    /// nodes states a transfer as stores to those locals and a <see cref="Goto"/> of those labels, so the dispatcher, which declares them, and the statement agree on one
    /// declaration instead of a spelling.</summary>
    internal sealed class DispatchFrame(EmitBuilder builder, Local pc, Local atExit, PendingLabel transferTarget, LocalFunction? function)
    {
        /// <summary>The local function <c>__MDispatch</c> an OO method's dispatch body is, which a bounded dispatch of its own range calls; null for a program's instance <c>__Dispatch</c>.</summary>
        public LocalFunction? Function { get; } = function;
        public EmitBuilder Builder { get; } = builder;
        public Local Pc { get; } = pc;
        public Local AtExit { get; } = atExit;
        public LabelRef TransferTarget => transferTarget.Ref;
        public Dictionary<string, LabelRef> Labels { get; } = new(StringComparer.Ordinal);
    }

    private DispatchFrame? _frame;

    /// <summary>The frame of the dispatch method being emitted: a statement is emitted inside one.</summary>
    internal DispatchFrame Frame => _frame ?? throw new InvalidOperationException("internal: a control-flow statement was emitted outside every dispatch method");

    /// <summary>The builder of the dispatch method being emitted.</summary>
    public EmitBuilder Builder => Frame.Builder;

    /// <summary>The label named <paramref name="name"/> in the dispatch method being emitted, made on first use: the planter and the jumps of a PERFORM's
    /// <c>__pexit</c> and <c>__pcont</c>, a Format-3 PERFORM's <c>__f3fin</c> and <c>__f3end</c> and a SEARCH's labels share one declaration by name.</summary>
    public LabelRef LabelNamed(string name)
    {
        var frame = Frame;
        if (!frame.Labels.TryGetValue(name, out var label)) frame.Labels[name] = label = frame.Builder.NewLabel(name);
        return label;
    }

    /// <summary>The label the paragraph body of the sentence being emitted jumps to for NEXT SENTENCE (null in the last sentence). Written per sentence by the paragraph-body emission.</summary>
    public PendingLabel? SentenceEnd { get; set; }

    /// <summary>Open a transfer scope for one dispatch method, returning the previous scope for
    /// <see cref="EndTransferScope"/> (the save/restore idiom of <see cref="SetF3Region"/>). <paramref name="pc"/> and
    /// <paramref name="atExit"/> are the method's locals <c>__pc</c> and <c>__atExit</c>, <paramref name="builder"/> the builder of its body and <paramref name="function"/> the local function it is
    /// the body of, for an OO method.</summary>
    internal TransferScope BeginTransferScope(string label, EmitBuilder builder, Local pc, Local atExit, LocalFunction? function)
    {
        var saved = new TransferScope(TransferLabel, TransferUsed, _frame);
        TransferLabel = label;
        TransferUsed = false;
        _frame = new DispatchFrame(builder, pc, atExit, new PendingLabel(builder, label), function);
        return saved;
    }

    /// <summary>Close a scope opened by <see cref="BeginTransferScope"/>.</summary>
    internal void EndTransferScope(TransferScope saved) => (TransferLabel, TransferUsed, _frame) = (saved.Label, saved.Used, saved.Frame);

    /// <summary>The one bounded dispatch for a resolved procedure range (out-of-line PERFORM, SORT/MERGE INPUT/OUTPUT PROCEDURE; an empty range, a zero-paragraph
    /// section, has no first statement to transfer to and is refused, §2023:14.9.28.4 GR4/GR5): the bounded dispatch that runs <paramref name="range"/> from a statement of the dispatch method being emitted, as nodes
    /// (<c>if (__Dispatch(start, end, __direct[, flag]) == ElementReturn.Returned) return ElementReturn.Returned;</c> and, with <paramref name="lastUsed"/>, <c>flag = true;</c>)
    /// the caller's open family stamping them. An empty range is refused as it is there.</summary>
    public ImmutableArray<EmitStmt> DispatchCallNodes(ElementEmissionScope element, ModuleType? self, PcRange range, string comment = "", Local? lastUsed = null)
    {
        if (range.IsEmpty)
            throw new InvalidOperationException(
                $"internal: {element.DispatchName}{range} requested for an EMPTY procedure range — an empty specified "
                + $"set of statements has no first statement to transfer to (ISO §2023:14.9.28.4 GR4/GR5)");
        var b = Builder;
        var @int = new PrimitiveType(Primitive.Int32);
        var @bool = new PrimitiveType(Primitive.Boolean);
        var args = ImmutableArray.CreateBuilder<EmitExpr>();
        args.AddRange(b.Constant(@int, range.Start), b.Constant(@int, range.End), b.Load(b.ParamAt(DirectParamIndex, DirectParam, @bool)));
        if (lastUsed is not null) args.Add(b.Load(b.LocalAt(lastUsed)));
        else if (SegmentEntry && Frame.Function is null) args.Add(b.Constant(@bool, false));
        EmitExpr call = Frame.Function is { } function
            ? b.CallLocal(function, args.ToImmutable())
            : self is null
                ? throw new InvalidOperationException("internal: a program's bounded dispatch stands in a program class")
                : b.Call(ProgramClassRefs.DispatchMethod(self, SegmentEntry), b.Load(b.ThisAt(self)), args.ToImmutable());
        EmitStmt test = b.If(b.Binary(BinaryOp.Equal, call, b.Constant(@int, ElementReturn.Returned)), b.Block(b.Return(b.Constant(@int, ElementReturn.Returned))));
        var list = ImmutableArray.CreateBuilder<EmitStmt>();
        list.Add(comment.Length > 0 ? b.Commented(test, comment.TrimStart(' ', '/')) : test);
        if (lastUsed is not null) list.Add(b.Do(b.Store(b.LocalAt(lastUsed), b.Constant(@bool, true))));
        return list.ToImmutable();
    }

    /// <summary><see cref="ResumeLandingNode"/> outside an operand-evaluation step: a RESUME landing of <paramref name="result"/>, when it is a transfer
    /// (<c>DispatchResult.IsTransfer</c>), the <paramref name="owed"/> after-statement debugging sections, then the explicit transfer to that pc (§2023:14.9.33.4 GR3), which first ends the
    /// USE procedures and WHEN phrases of the element that are still executing (<c>DispatchResult.EndInterruptedProcedures</c>).</summary>
    public EmitStmt ResumeTransferNode(EmitExpr result, ImmutableArray<EmitStmt> owed)
    {
        if (InOperandEvaluation) throw new InvalidOperationException("internal: a RESUME landing of an operand-evaluation step unwinds, and a statement's landing is never emitted inside one");
        var b = Builder;
        var isTransfer = b.Call(RuntimeRefs.DispatchResult.IsTransfer, null, result);
        ImmutableArray<EmitStmt> end = DeclarativeGuardsOf?.Invoke() is { } executing ? [b.Do(b.Call(RuntimeRefs.DispatchResult.EndInterruptedProcedures, null, executing, result))] : [];
        return b.If(isTransfer, b.Block([.. owed, .. end, .. ExplicitTransferOutNodes(result)]));
    }

    // ── The same transfers as emit-tree nodes ─────────────────────────────

    /// <summary><c>__pc = <paramref name="pc"/>;</c>, the store the transfers share. The caller's open family stamps it.</summary>
    public EmitStmt SetPcNode(EmitExpr pc)
    {
        var b = Builder;
        return b.Do(b.Store(b.LocalAt(Frame.Pc), pc));
    }

    /// <summary><c>__pc = <paramref name="pc"/>;</c> of a compile-time pc.</summary>
    public EmitStmt SetPcNode(int pc) => SetPcNode(Builder.Constant(new PrimitiveType(Primitive.Int32), pc));

    /// <summary>The jump half of a transfer, as a node: <c>goto __xfer;</c>. It is refused inside an
    /// operand-evaluation step and sets <see cref="TransferUsed"/> (<see cref="MarkTransfer"/>).</summary>
    public EmitStmt TransferJumpNode()
    {
        MarkTransfer();
        return Builder.Goto(Frame.TransferTarget);
    }

    /// <summary>Mark a transfer out of the paragraph body (<see cref="TransferUsed"/>), refused inside an operand-evaluation step.</summary>
    internal void MarkTransfer()
    {
        // An operand-evaluation step never leaves by `goto`: it may be running inside a per-evaluation window's lambda, where C# forbids the jump (CS0159, the backend
        // rejected legal COBOL), and hoisted before its statement the jump would be right only by accident. Its only transfer is the RESUME landing, which
        // ResumeLandingNode unwinds; anything else reaching here is an emitter bug, reported as one rather than as a C# compile error against a generated path.
        if (InOperandEvaluation)
            throw new InvalidOperationException(
                "internal: a statement-level transfer was requested while emitting an operand-evaluation step "
                + "(BoundStatement.OperandEvaluation) — only the RESUME landing may leave one, and it unwinds");
        TransferUsed = true;
    }

    /// <summary>"Complete the current paragraph and re-dispatch at <paramref name="pc"/>": <c>__pc = pc; goto __xfer;</c>, the transfer of control that reaches the paragraph's end
    /// (EXIT PARAGRAPH §2023:14.9.14.4 GR6, NEXT SENTENCE in a last sentence §2023:14.9.19.4 GR4 and GR6), so the implied return of §2023:14.6.3 GR1 still applies. It marks
    /// <see cref="TransferUsed"/> so the dispatch emission plants the label. A transfer that is not a completion is <see cref="ExplicitTransferOutNodes"/>.</summary>
    public ImmutableArray<EmitStmt> TransferOutNodes(EmitExpr pc) => [SetPcNode(pc), TransferJumpNode()];

    /// <summary>The jump half of an explicit transfer: <c>__atExit = false; goto __xfer;</c>.</summary>
    public ImmutableArray<EmitStmt> ExplicitTransferJumpNodes()
    {
        var b = Builder;
        return [b.Do(b.Store(b.LocalAt(Frame.AtExit), b.Constant(new PrimitiveType(Primitive.Boolean), false))), TransferJumpNode()];
    }

    /// <summary>An explicit transfer (GO TO, its alterable and DEPENDING forms, EXIT SECTION, a RESUME AT landing) is not a paragraph falling off its end: <c>__pc = pc; __atExit = false;
    /// goto __xfer;</c>. The dispatcher's return test (<c>__atExit &amp;&amp; __pc == __exitPc + 1</c>) is the §2023:14.6.3 GR1 implied return "from the last statement in the
    /// procedure", so it fires only for control that leaves the exit paragraph by completing it; a GO TO whose target physically follows the exit paragraph is an explicit
    /// transfer out of the range (§2023:14.9.28.4 GR5), so this clears <c>__atExit</c> before the jump.</summary>
    public ImmutableArray<EmitStmt> ExplicitTransferOutNodes(EmitExpr pc) => [SetPcNode(pc), .. ExplicitTransferJumpNodes()];

    /// <summary>The after-statement debugging sections the statements being emitted owe when control leaves them (<c>DebugTriggerEmitter.OwedStatements</c>), wired by
    /// <c>UnitEmitters</c>; none when no debug target exists. The dispatch state owns every transfer's spelling, the debug emitter owns what the statements owe, and this is the one
    /// edge between them.</summary>
    public Func<ImmutableArray<EmitStmt>>? OwedBeforeTransferNodesOf { get; set; }

    /// <summary>The <see cref="UseGuards"/> of the element being emitted, or null of one without a declarative, in which no RESUME AT is written (§2023:14.9.33.3 SR1); wired by <c>UnitEmitters</c>.</summary>
    public Func<EmitExpr?>? DeclarativeGuardsOf { get; set; }

    /// <summary>The statements that run the owed sections, as nodes.</summary>
    public ImmutableArray<EmitStmt> OwedBeforeTransferNodes() => OwedBeforeTransferNodesOf?.Invoke() ?? [];

    /// <summary>The one RESUME landing, over a result expression: inside an operand-evaluation step the landing unwinds
    /// (<c>if (DispatchResult.SuppressesFatal(result)) throw new RaiseResumeSignal(result);</c>, §2023:14.9.33.4 GR2a.2), else it is
    /// <see cref="ResumeTransferNode"/> with the after-statement debugging sections the statements around the raise site owe.
    /// <para><paramref name="b"/> is the builder of the member the raise site stands in. An operand-evaluation step needs no dispatch method around it: a report clause's runs in
    /// a compose method or a presence probe (§2023:13.18.41.4 GR2) and a clause subscript's in a member of its own (<c>ClauseSubscriptMembers</c>), so only the transfer asks for
    /// the <see cref="Frame"/>.</para></summary>
    public EmitStmt ResumeLandingNode(EmitBuilder b, EmitExpr result)
    {
        if (!InOperandEvaluation) return ResumeTransferNode(result, OwedBeforeTransferNodes());
        // RESUME leaves the statement the activation was specified in (§2023:14.9.33.4 GR2a.2)
        return b.If(b.Call(RuntimeRefs.DispatchResult.SuppressesFatal, null, result), b.Block(b.Throw(b.New(RuntimeRefs.RaiseResumeSignal.New, result))));
    }

    /// <summary>True while the statement emitter is emitting an operand-evaluation step
    /// (<see cref="Binding.Bound.BoundStatement.OperandEvaluation"/>): opened by
    /// <c>StatementEmitter.EmitStatement</c>, the one place every step (hoisted, lambda-captured or
    /// per-operation) is emitted through.</summary>
    public bool InOperandEvaluation { get; private set; }

    /// <summary>True while the step being emitted evaluates an argument of a function or a method
    /// (<see cref="Binding.Bound.BoundStatement.ArgumentEvaluation"/>), opened beside <see cref="InOperandEvaluation"/>.</summary>
    public bool InArgumentEvaluation { get; set; }

    /// <summary>The local that closes the evaluation of the arguments of the activation being emitted (<see cref="Emit.ArgumentConditions.Begin"/>), until the element has returned
    /// (<c>OperandEvaluationEmitter.ElementReturned</c>); null where nothing was opened.</summary>
    public Local? ArgumentsBegun { get; set; }

    /// <summary>Enter the operand-evaluation scope, returning the previous state for
    /// <see cref="ExitOperandEvaluation"/> (the save/restore idiom of <see cref="BeginTransferScope"/>).</summary>
    public bool EnterOperandEvaluation()
    {
        bool saved = InOperandEvaluation;
        InOperandEvaluation = true;
        return saved;
    }

    /// <summary>Close a scope opened by <see cref="EnterOperandEvaluation"/>.</summary>
    public void ExitOperandEvaluation(bool saved) => InOperandEvaluation = saved;

    /// <summary>The reports whose GENERATE / TERMINATE statements in the unit being emitted pass a USE BEFORE
    /// REPORTING selector (ISO §2023:14.9.49.4 GR4 / GR8): the reports the unit emitted a selector
    /// member for. Written per unit by <c>ReportWriterEmitter.EmitBeforeReportingSelectors</c> before any statement
    /// of the unit is emitted; cleared by the OO class-unit emission.</summary>
    public HashSet<WiseOwl.Cobol.Compiler.Binding.Bound.Reports.ReportModel> BeforeReportingSelectors { get; } = new(ReferenceEqualityComparer.Instance);

    /// <summary>True when the program's dispatcher returns an independent segment's ALTERed GO TOs to their initial state on
    /// entry from another segment (§1985:XVI.1.4.3): the program has an
    /// independent segment holding an alterable GO TO, which only COBOL-85 can write. Gates the <c>__seg</c> scaffolding,
    /// so every other program's generated source is unchanged. Set per unit by the dispatcher emission
    /// (<see cref="AlterSwitchEmitter.SegmentState"/>).</summary>
    public bool SegmentEntry { get; set; }

    /// <summary>The assignments that record a debug trigger's cause, as emit-tree nodes (the dispatcher's own transfers: a paragraph's fall-through and the first activation's START PROGRAM): the
    /// fields of the program class <paramref name="self"/> that the dispatcher declares (<see cref="DebugCauseField"/> and its siblings). None
    /// when the debug facility is not active.</summary>
    public ImmutableArray<EmitStmt> DebugCauseNodes(ElementEmissionScope element, EmitBuilder b, ModuleType? self, string cause, int causingLine = 0, PcRange? performed = null)
    {
        if (!element.DebugActive) return [];
        if (self is null) throw new InvalidOperationException("internal: a debug trigger's cause is recorded in a program class, and this unit stands in none");
        var number = new PrimitiveType(Primitive.Int32);
        EmitStmt Set(string field, EmitType type, object value) =>
            b.Do(b.Store(b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, field, type, false)), b.Constant(type, value)));
        var set = ImmutableArray.CreateBuilder<EmitStmt>();
        set.Add(Set(DebugCauseField, RuntimeRefs.Types.DebugCause, (int)Enum.Parse<DebugCause>(cause)));
        if (causingLine > 0) set.Add(Set(DebugLineField, number, causingLine));
        set.Add(Set(DebugFromField, number, DebugEntryFrom(element, cause, performed)));
        set.Add(Set(DebugInSectionField, new PrimitiveType(Primitive.Boolean), cause != "StartProgram" && InDebugSection(element)));
        return set.ToImmutable();
    }

    /// <summary>The program class's field that says the statement last begun lies in a debugging section (recorded with <see cref="DebugLineField"/> where a debugging section monitors a USE procedure).</summary>
    public const string DebugRaisedInSectionField = "__dbgRaisedInSection";

    /// <summary>§1985:XV.3.2.4 GR21 a: the DEBUG-LINE of a USE procedure's debugging section is the statement that causes the procedure to run, <c>__dbgLine = line; __dbgRaisedInSection = …;</c>, the
    /// two fields of the program class the dispatcher declares, as nodes.</summary>
    public ImmutableArray<EmitStmt> DebugLineNodes(ElementEmissionScope element, EmitBuilder b, ModuleType? self, int line)
    {
        if (self is null) throw new InvalidOperationException("internal: a debug trigger's line is recorded in a program class, and this unit stands in none");
        EmitStmt Set(string field, EmitType type, object value) =>
            b.Do(b.Store(b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, field, type, false)), b.Constant(type, value)));
        return [Set(DebugLineField, new PrimitiveType(Primitive.Int32), line), Set(DebugRaisedInSectionField, new PrimitiveType(Primitive.Boolean), InDebugSection(element))];
    }

    /// <summary>The program class's field of the next debug trigger's transfer cause (<c>DebugCause</c>), which the dispatcher declares.</summary>
    public const string DebugCauseField = "__dbgCause";

    /// <summary>The program class's field of the causing statement's source line, DEBUG-LINE for a non-START-PROGRAM trigger.</summary>
    public const string DebugLineField = "__dbgLine";

    /// <summary>The program class's field of the paragraph (pc) a transfer was made from, -1 for none (§1985:XV.3.2.4 GR3a).</summary>
    public const string DebugFromField = "__dbgFrom";

    /// <summary>The <c>__dbgFrom</c> of a transfer made from no paragraph: START PROGRAM, a CALL's entry, a USE procedure's (§1985:XV.3.2.4 GR3a).</summary>
    public const int NoDebugSource = -1;

    /// <summary>The program class's field that says the transfer was written in a debugging section (§1985:XV.3.2.4 GR1).</summary>
    public const string DebugInSectionField = "__dbgInSection";

    /// <summary>The pc a transfer's section-subject test reads (<c>__dbgFrom</c>): a section subject's debugging section runs "Immediately before each
    /// execution of the named procedure" (§1985:XV.3.2.4 GR3a), which is control reaching the section from outside it, so a transfer is "from" the
    /// paragraph that makes it, and START PROGRAM and a CALL's entry come from no paragraph (-1). A PERFORM or SORT/MERGE procedure that names
    /// only part of the section (<paramref name="performed"/> ends before the section's last pc) executes some of its paragraphs, not the section:
    /// it is "from" its own first pc, inside the section.</summary>
    private int DebugEntryFrom(ElementEmissionScope element, string cause, PcRange? performed)
    {
        if (cause == "StartProgram") return NoDebugSource;
        if (performed is { } r && element.DebugByPc[r.Start].Any(s => s.IsSection && s.SubjectEndPc > r.End)) return r.Start;
        return CurrentPc;
    }

    /// <summary>Whether the statement being emitted lies in a debugging section (§1985:XV.3.2.4 GR1).</summary>
    public bool InDebugSection(ElementEmissionScope element) => element.DebugSectionRanges.Any(r => CurrentPc >= r.Start && CurrentPc <= r.End);
}

/// <summary>The I-O statuses one statement sets, each file once. A condition that leaves the statement passes the FILE STATUS store the statement
/// would have made, and ISO §2023:9.1.13.1 (§2002:9.1.12; §2014:9.1.12) sets the I-O status before any applicable exception processing, so the raise
/// site that selects the condition's procedure makes the store first (<c>ConditionRaiseEmitter.PendingStatusStores</c>). <c>EcCheckingEmitter.WithStatusStores</c> opens the
/// frame and names the file of an input-output statement; the one FILE STATUS store adds the files of the as-if statements of a SORT or
/// MERGE.</summary>
internal sealed class StatusStores
{
    /// <summary>One file. <paramref name="before"/> is the local that holds the file's status count where the operation begins; <paramref name="store"/> makes
    /// the store into the FILE STATUS item, null for a file with none.</summary>
    internal sealed class Entry(FileModel file, Tree.Local before, Func<Tree.EmitStmt>? store)
    {
        public FileModel File { get; } = file;
        public Tree.Local Before { get; } = before;
        public Func<Tree.EmitStmt>? Store { get; } = store;

        /// <summary>The operation begins after the MOVE of a FROM phrase, where the lowering reads the count
        /// (<c>SequentialIoEmitter.FromMove</c>), and not where the statement does.</summary>
        public bool BeginsAfterMove { get; set; }
    }

    private readonly List<Entry> _entries = [];

    public IReadOnlyList<Entry> Entries => _entries;

    /// <summary>The input-output statement's own file; null for a statement that is none (a SORT, a MOVE).</summary>
    public Entry? Operation { get; private set; }

    /// <summary>The input-output statement is a READ or START, which leaves no valid record position when it is unsuccessful
    /// (§2023:14.9.30.4 GR18, §2023:14.9.41.4 GR7).</summary>
    public bool Positions { get; private set; }

    /// <summary>A condition was selected inside the statement or can be caught around it, so the counts are read.</summary>
    public bool Read { get; set; }

    /// <summary>The local that holds the activation's count of handled nonfatal conditions where the statement begins, or null when no NOT phrase of the statement asked
    /// (<c>EcCheckingEmitter.NothingHandled</c>).</summary>
    public Tree.Local? HandledBefore { get; set; }

    public Entry Add(FileModel file, Func<Tree.Local> before, Func<Func<Tree.EmitStmt>?> store)
    {
        if (_entries.Find(e => ReferenceEquals(e.File, file)) is { } known) return known;
        var added = new Entry(file, before(), store());
        _entries.Add(added);
        return added;
    }

    public void SetOperation(Entry entry, bool positions) => (Operation, Positions) = (entry, positions);
}

/// <summary>The exception-condition emission state (ISO §2023:14.6.13 / §2023:7.3.25) shared by the EC wrappers, the
/// arithmetic size-error emission, the I/O hooks, CALL propagation, and pointer checks.</summary>
internal sealed class EcState
{
    /// <summary>Group-level: any EC feature in use (gates every machinery emission). Set once per run unit
    /// from the immutable <c>BoundCompilation</c>.</summary>
    public bool Active { get; set; }

    /// <summary>Build <see cref="ElementEmissionScope.PdRaisingObjectCsTypes"/> for an element whose header RAISING phrase is
    /// <paramref name="raising"/>: the §2023:14.6.13.1.5 items 1 and 3 census of its classes and interfaces (an exception object is
    /// applicable when it is an instance of the class or of a subclass, the factory object of one of those, or of a class that implements the
    /// interface).</summary>
    public static IReadOnlyList<ClrTypeName> RaisingObjectCsTypes(IEnumerable<Binding.Model.RaisingTarget> raising) =>
        [.. raising.SelectMany(r => r switch
        {
            { Class: { } c } => c.ObjectClrNames(r.Factory),
            { Interface: { } i } => i.ImplementedClrNames,
            _ => [],
        }).Distinct()];

    /// <summary>The wrapper context of the statement being emitted (else null): statement-scoped, saved/restored
    /// around each <c>BoundEcChecked</c> body.</summary>
    public EcStatementInfo? Info { get; set; }

    /// <summary>True inside the guard that set <c>ExceptionEngine.NonfatalGoesOnChecking</c> for the statement being emitted, so an activation site within it does not set it again.</summary>
    public bool GoesOnStanding { get; set; }

    /// <summary>How many evaluations of arguments have been lowered in which a nonfatal condition can leave the consumer without a value: the steps marked
    /// <see cref="Compiler.Binding.Bound.BoundStatement.ArgumentEvaluation"/> and the reads <see cref="Emit.ArgumentConditions"/> tells the run time of. What lowers a consumer compares the
    /// count before and after it, and catches <c>DispatchResult.NoValue</c> only where one was lowered.</summary>
    public int ArgumentEvaluations { get; set; }

    /// <summary>The one question of a statement's CHECKING (§2023:7.3.25.4 GR6, as folded at bind time into the <c>BoundEcChecked</c> wrapper): does the statement being emitted check the
    /// exception condition <paramref name="condition"/>? Every emission that is written only where checking is enabled asks it, a raise site and a rule whose shape depends on checking
    /// (§2023:14.7.6's CORRESPONDING deferral region) alike, so the checking-off output stays as it is.</summary>
    public bool Checks(string condition) => Info?.Enabled.Any(e => e.Ec == condition) == true;

    /// <summary>The EC-SIZE-* names the statement being emitted has enabled (empty when none).</summary>
    public List<string> EnabledSizeNames() =>
        Info?.Enabled.Where(p => p.Ec.StartsWith("EC-SIZE-", StringComparison.Ordinal)).Select(p => p.Ec).ToList() ?? [];

    /// <summary>The EC-I-O checking of the statement being emitted for <paramref name="file"/>, as masks of <c>ExceptionCatalog.IoBit</c> bits;
    /// <see cref="IoChecks.None"/> when there is none (the caller then emits the plain F1 hook). A null <paramref name="file"/> asks for the pairs
    /// declared with no file, enabled only by a directive that names no file (<c>TurnState.Fold</c>), the checking of
    /// a file this element does not describe (<c>SequentialIoEmitter.EmitForeignFileIoCheck</c>).</summary>
    public IoChecks IoChecksFor(FileModel? file)
    {
        if (Info is not { } info) return IoChecks.None;
        int mask = 0, locMask = 0;
        foreach (var (ec, f, withLoc) in info.Enabled)
        {
            if (!ReferenceEquals(f, file)) continue;
            mask |= ExceptionCatalog.IoBit(ec);
            if (withLoc) locMask |= ExceptionCatalog.IoBit(ec);
        }
        // the names each open mode enables, and the modes that enable the same names together
        var perMode = Enum.GetValues<FileOpenMode>().Select(mode => 1 << (int)mode).Select(bit =>
        {
            int names = 0, located = 0;
            foreach (var (ec, f, modes) in info.EnabledInModes)
            {
                if (!ReferenceEquals(f, file) || (modes.Modes & bit) == 0) continue;
                names |= ExceptionCatalog.IoBit(ec);
                if ((modes.WithLocation & bit) != 0) located |= ExceptionCatalog.IoBit(ec);
            }
            return new ModeChecks(bit, names, located);
        });
        return new IoChecks(mask, locMask, [.. perMode.Where(m => m.Mask != 0).GroupBy(m => (m.Mask, m.LocMask))
            .Select(g => new ModeChecks(g.Aggregate(0, (modes, m) => modes | m.Modes), g.Key.Mask, g.Key.LocMask))]);
    }

    /// <summary>The I-O statuses of the statement being emitted where a condition of it can be selected, else null: opened by
    /// <c>EcCheckingEmitter.WithStatusStores</c> and closed over every nested source statement list, which has guards of its own. Written by the one FILE STATUS store
    /// (<c>SequentialIoEmitter.EmitStoreFileStatus</c>), read by the raise-site selection (<c>ConditionRaiseEmitter.Select</c>).</summary>
    public StatusStores? StatusStores { get; set; }

    /// <summary>True while the code being emitted runs with some statement's run-time checking state standing, a
    /// guard's flags (inside an <c>CheckingScopeEmitter.GateScope</c> scope) or its ambient statement context (inside
    /// <c>EcCheckingEmitter.EmitChecked</c>'s <c>EnterStatement</c>, which the same <c>CheckingFlags</c> value carries), and not yet re-based by an <c>CheckingScopeEmitter.CheckingBaseline</c> one. Read only by
    /// <c>CheckingBaseline</c>, so the all-off scope around other source statements is emitted exactly where a
    /// statement's checking state could leak into them, and a statement list no such statement encloses emits
    /// nothing.</summary>
    public bool FlagsStanding { get; set; }

    /// <summary>The two-phase shape (§2023:14.7.5) the arithmetic statement being built stands in, else null, statement scratch: the arithmetic statement's
    /// size-error scope sets it around the statement's stores and clears it around every statement another emitter lowers inside them (an ON SIZE ERROR phrase's
    /// statements, a receiver's object-property accessors, the EC-SIZE handling), and <see cref="NumericStoreEmitter"/> reads it to choose the checked landing.</summary>
    public SizeScope? SizeScope { get; set; }

    /// <summary>The size error conditions whose checking is enabled at the statement being emitted:
    /// §2023:14.6.13.1.1 raises a condition only "if checking for an exception condition is enabled", which is per
    /// level-3 NAME, never per family. The receiver-less numeric renders inside the statement (a relation operand, a
    /// function argument, a subscript, a SET amount) take the checked operators for exactly these (the scaled sum's range,
    /// the binary64 operators, the checked NUMVAL landing), so an intermediate that leaves its range raises the CobolSizeError of an
    /// enabled name for the ambient EC-SIZE guard to dispatch (§2023:14.7.5 no-phrase rule 3 + §2023:14.6.13.1.3) and takes the
    /// not-enabled disposition (DOC-A.1-70: the unchecked value, execution continuing) for every other name. A name with
    /// no <see cref="SizeChecks"/> bit (EC-SIZE-ZERO-DIVIDE, -exponentiation) is raised by every kernel and dispatched or
    /// terminated by the statement's guard.
    /// <para>The report compose has no statement of its own (<see cref="Info"/> is null there): its checked twin
    /// (<see cref="ComposeSizeChecking"/>) takes the presenting statement's enablement at run time instead.</para></summary>
    public SizeChecks EnabledChecks => Info is null ? SizeChecks.None : ChecksOf(Info.Enabled.Select(p => p.Ec));

    /// <summary>The rows of the one table that says which size error conditions have a per-name check: the Table 13 name,
    /// its <see cref="SizeChecks"/> bit, and the condition the presenting GENERATE or TERMINATE enables for
    /// the report compose. <c>SizeChecksDriftTests</c> holds the table against the enum and the
    /// runtime flags, so a fourth name joins by construction.</summary>
    internal static readonly (string Ec, SizeChecks Bit, CheckedCondition Gate)[] SizeCheckRows =
    [
        ("EC-SIZE-OVERFLOW", SizeChecks.Overflow, CheckedCondition.SizeOverflow),
        ("EC-SIZE-UNDERFLOW", SizeChecks.Underflow, CheckedCondition.SizeUnderflow),
        ("EC-SIZE-TRUNCATION", SizeChecks.Truncation, CheckedCondition.SizeTruncation),
    ];

    /// <summary>The checks of the exception names <paramref name="enabled"/> (the names with no per-name check add
    /// nothing).</summary>
    public static SizeChecks ChecksOf(IEnumerable<string> enabled)
    {
        var checks = SizeChecks.None;
        foreach (string ec in enabled)
            foreach (var row in SizeCheckRows)
                if (string.Equals(row.Ec, ec, StringComparison.Ordinal)) checks |= row.Bit;
        return checks;
    }

    /// <summary>Pushed true (read <c>Over(false)</c>) while the report compose renders its checked twin of one of its numeric renders:
    /// the compose is compiled once, outside every statement, and runs as part of whichever GENERATE or TERMINATE
    /// presents the line, so it is rendered both ways and selects at run time on the presenting statement's EC-SIZE
    /// enablement (<c>ReportClauseEmitter.UnderPresentingChecking</c>, the one writer). Its receiver-less numeric renders
    /// then pass that enablement, read at run time, to the checked operators
    /// instead of a compile-time <see cref="SizeChecks"/>.</summary>
    public Scoped<bool> ComposeSizeChecking { get; } = new();

    /// <summary>True while the statement being emitted has EC-SIZE-TRUNCATION specifically enabled (ISO
    /// §2023:7.3.25's TURN directive; §2023:14.6.13.1.1, "if checking for an exception condition is enabled", which is
    /// per level-3 NAME, not per family). One bit of <see cref="EnabledChecks"/>, read by the one
    /// store shape that has no arithmetic statement to latch a flag in and therefore raises instead: the
    /// §2023:14.2.3 GR9/GR10 argument crossing performed by the ACTIVATING element, on both the CALL lane
    /// (<c>CallArgumentRenderer.LandedForFormal</c>) and the INVOKE lane (<c>InvokeArgumentEmitter</c>'s BY CONTENT arms). It lives here rather than in either emitter because those two lanes are one rule, and a
    /// per-emitter copy of the enablement test is how they would come to disagree.</summary>
    public bool SizeTruncationChecking => (EnabledChecks & SizeChecks.Truncation) != 0;
}

/// <summary>How an element compiled under <c>&gt;&gt;PROPAGATE ON</c> performs the "as if a GOBACK statement with the
/// RAISING LAST EXCEPTION phrase were executed" of ISO §2023:14.6.13.1.3 GR6 / §2023:14.6.13.1.5.</summary>
/// <param name="InMethod">The element is a METHOD: GOBACK returns through <c>MethodReturn</c> and there is always an
/// activator. Otherwise a program or function: <c>ProgramReturn</c>, and only while <c>__asCalled</c>, §2023:7.3.21.1
/// propagates "to the activating runtime element", and a run unit's main program has none (§2023:14.9.18.4 GR3 makes
/// its GOBACK a STOP that ignores RAISING), so there the §2023:14.6.13.1.3 GR7 termination stands.</param>
internal sealed record AutomaticPropagation(bool InMethod)
{
    /// <summary>The element's automatic propagation, or null when it is OFF. The exception-OBJECT half of the
    /// §2023:14.6.13.1.5 disposition tests the element's header census, <see cref="ElementEmissionScope.PdRaisingObjectCsTypes"/>,
    /// which every element has whether or not it is under PROPAGATE ON.</summary>
    public static AutomaticPropagation? Of(bool on, bool inMethod) => on ? new(inMethod) : null;
}
