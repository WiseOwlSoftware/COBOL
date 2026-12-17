// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Verbs;
using WiseOwl.Cobol.Lowering.Tree;
using System.Collections.Immutable;

namespace WiseOwl.Cobol.Lowering;

// ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════
//  The emitter's mutable state model (P7 Step 9b; the phase doc's AS-BUILT PLAN). The cross-partial mutable
//  fields formerly scattered over the CSharpEmitter partials become cohesive objects so the Step-9 collaborator
//  emitters receive their shared state EXPLICITLY (ctor-threaded), never through a god class's private fields. The two
//  here are RUN-UNIT lifetime (fields of ProgramEmitter since Step 9n, like NameAllocator) and hold only what is
//  written while an element's code is emitted (the pc, the transfer scope, the statement's checking state); the facts of
//  the source element itself are one immutable ElementEmissionScope per element, the root of its unit's EmitContext
//  or a method's scope pushed over it, so no fact of one element is left over for the next.
// ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════

/// <summary>The lexical region governing what an <c>EXIT PERFORM</c> compiles to (ISO §2023:14.9.14.4 GR4/GR5 /
/// §2023:14.9.28.4 GR16). For a Format-3 (exception-checking) PERFORM: a plain <c>goto</c> to the PERFORM's
/// implicit-CONTINUE-before-FINALLY label in imperative-statement-1 (<see cref="Imp1"/>), a thrown
/// <see cref="Runtime.Exceptions.ExitPerformSignal"/> from a handler pc-range (<see cref="Handler"/> — imp-2/3/4,
/// which runs in a nested dispatcher a goto cannot leave), or a <c>goto</c> to the end label in FINALLY
/// (<see cref="Finally"/> — imp-5). For an ORDINARY inline PERFORM (<see cref="Inline"/>): a <c>goto</c> to the
/// per-PERFORM <c>__pexit</c> label just past the loop (EXIT PERFORM) or the <c>__pcont</c> label at the
/// loop-control boundary (EXIT PERFORM CYCLE) — a bare C# <c>break</c>/<c>continue</c> cannot express GR5a/GR6
/// when a multi-level VARYING is emitted as nested loops (it would leave/cycle only the innermost). Every inline
/// PERFORM sets its OWN <see cref="Inline"/> region with a fresh id, so a nested inline PERFORM's EXIT PERFORM
/// targets the innermost loop (§2023:14.9.14.4 GR5a "the most closely preceding, and as yet unterminated, inline PERFORM").
/// <see cref="None"/> is a defensive fallback the binder never reaches for a valid EXIT PERFORM (SR8 permits it
/// only inside an inline/F3 PERFORM).</summary>
internal enum F3Region { None, Imp1, Handler, Finally, Inline }

/// <summary>The PC-dispatcher state the statement emitters cooperate over (DESIGN §5): which paragraph
/// is being emitted, the NEXT SENTENCE label, the dispatch-method name, the ONE way a statement leaves the
/// current paragraph body (<see cref="TransferOut(string,string)"/>), and the USE-declaratives hooks.</summary>
internal sealed class DispatchState
{
    /// <summary>The paragraph index being emitted (for EXIT PARAGRAPH / fall-through). Written per pc case by
    /// the dispatch-method emission.</summary>
    public int CurrentPc { get; set; }

    /// <summary>The current Format-3 PERFORM region + its <c>PerformId</c> (see <see cref="F3Region"/>) — read by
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

    /// <summary>The program class's <c>bool[]</c> field of the activated-and-not-yet-returned flag of each USE procedure (<c>DispatchEmitter.EmitUseMachinery</c>; a local of
    /// the method in a COBOL-class method body), which <see cref="ElementEmissionScope.InGlobalDeclarativeRangeTest"/> and its tree twin (<c>TerminationNodes</c>) read.</summary>
    public const string UseActiveField = "__useActive";

    /// <summary>The program class's <c>bool</c> field that is true during a CALL activation (declared by <c>ProgramClassEmitter</c>, whose line the traceability inventory cites as written): EXIT PROGRAM is CONTINUE otherwise
    /// (§2023:14.9.14.4 GR2), and a GOBACK passes its status only when it is false (§2023:14.9.18.4 GR3).</summary>
    public const string AsCalledField = "__asCalled";

    /// <summary>Render the bounded dispatch call for ONE resolved procedure range — the single place a
    /// <see cref="PcRange"/> becomes a <c>__Dispatch(start, end)</c> statement (out-of-line PERFORM, SORT/MERGE
    /// INPUT/OUTPUT PROCEDURE). <paramref name="comment"/> is appended as a trailing <c>//</c> note.
    /// <para>⛔ An EMPTY range (a zero-paragraph section, ISO §2023:14.4.2) has no first statement to transfer to
    /// (§2023:14.9.28.4 GR4/GR5), and the dispatcher's return test (<c>__atExit &amp;&amp; __pc == __exitPc + 1</c>) can never
    /// fire on it — it would run from the range start to the END OF THE PC SPACE, executing the following
    /// sections once per iteration of whatever control phrase was written. Callers must therefore emit NOTHING
    /// for an empty range; asking for the call is an emitter bug and throws here rather than shipping that
    /// program. Note that a LEGAL INVERTED range (GR6) also has <c>End &lt; Start</c>, so this
    /// is <see cref="PcRange.IsEmpty"/> and never an arithmetic test.</para>
    /// <para>The call passes the calling frame's <see cref="DirectParam"/> on and returns <c>ElementReturn.Returned</c> when the
    /// range executed the element's return (<see cref="ReturnToActivator"/>).</para>
    /// <para><paramref name="lastUsedFlag"/> is the name of a per-PERFORM <c>bool</c> local an ITERATIVE out-of-line PERFORM
    /// declared before its loop (null for every other call): the call passes it as the dispatch method's <c>__lastUsed</c>
    /// argument and sets it, so the PERFORM's first execution of the range is the explicit transfer it is and every later
    /// one is the implicit transfer from the control mechanism, which enters an independent segment in its last-used state
    /// (§1985:XVI.1.4.3, the last-used case (1); §1985:IV.4.4.2 GR1).</para></summary>
    public string DispatchCall(ElementEmissionScope element, PcRange range, string comment = "", string? lastUsedFlag = null)
    {
        if (range.IsEmpty)
            throw new InvalidOperationException(
                $"internal: {element.DispatchName}{range} requested for an EMPTY procedure range — an empty specified "
                + $"set of statements has no first statement to transfer to (ISO §2023:14.9.28.4 GR4/GR5)");
        string arg = lastUsedFlag is null ? "" : ", " + lastUsedFlag;
        string mark = lastUsedFlag is null ? "" : $" {lastUsedFlag} = true;";
        return $"if ({element.DispatchName}({range.Start}, {range.End}, {DirectParam}{arg}) == {Returned}) return {Returned};{mark}{comment}";
    }

    // ── The return to the activator: direct where every frame tests for it ─────────────────
    //  A GOBACK, a called program's EXIT PROGRAM and the §2023:14.6.3 implicit GOBACK end the element from whatever
    //  dispatch frame they execute in. The frames between it and the activation entry are the element's own: the top
    //  frame, the out-of-line PERFORMs and SORT/MERGE procedures it entered (DispatchCall, which tests the result and
    //  passes its own __direct on), and the bounded runs of __RunUse and __RunDebug (which pass none, so __direct is
    //  false below them). Where __direct is true the return is `return ElementReturn.Returned` up that chain; elsewhere
    //  it is the thrown signal, whose exception filter in __RunUse (§2023:14.9.40.4 GR17) must see it pass.

    /// <summary>The parameter of every dispatch method that says the frames above it, up to the activation entry, all test
    /// its result for <c>ElementReturn.Returned</c> (<see cref="DispatchCall"/> and the activation entry's own call).</summary>
    public const string DirectParam = "__direct";

    /// <summary>The index of <see cref="DirectParam"/> among a dispatch method's parameters (<c>this</c> not counted): every dispatch method is declared
    /// <c>(int __startPc, int __exitPc, bool __direct = false, …)</c>, the order <c>DispatchEmitter</c> and <c>OoEmitter</c> write and the tree's parameter place names.</summary>
    public const int DirectParamIndex = 2;

    /// <summary>The direct return value, as emitted C#.</summary>
    private const string Returned = $"{RuntimeApi.Access.ElementReturnReturned}";

    /// <summary>The source element's return signal: <c>MethodReturn</c> in a method (§2023:14.9.18.4 GR4), <c>ProgramReturn</c>
    /// in a program or a function (GR2, GR3, GR5).</summary>
    public static string ReturnSignal(bool inMethod) => inMethod ? "MethodReturn" : "ProgramReturn";

    /// <summary>Render the return of the element being emitted to its activator, from a statement of a dispatch frame: the
    /// direct return when the frame's <see cref="DirectParam"/> says every frame above it tests for it, the thrown
    /// <see cref="ReturnSignal"/> otherwise. The ONE spelling of that return, as text for the dispatcher's implicit GOBACK, a method's GOBACK and
    /// the termination statements a converted family refuses, and as nodes in <see cref="ReturnToActivatorNodes"/> beside it. An operand-evaluation step may run inside a lambda, where no <c>return</c> leaves
    /// the frame, so it always throws (the rule <see cref="TransferJump"/> states for its <c>goto</c>).</summary>
    public string ReturnToActivator(bool inMethod) =>
        InOperandEvaluation
            ? $"throw new {ReturnSignal(inMethod)}();"
            : $"if ({DirectParam}) return {Returned}; throw new {ReturnSignal(inMethod)}();";

    /// <summary>⛔ THE SAME RETURN AS EMIT-TREE NODES (a method's too): <c>if (__direct) return ElementReturn.Returned;</c> then <c>throw new ProgramReturn()</c>
    /// (<c>MethodReturn</c> in a method, <paramref name="inMethod"/>), and the throw alone inside an operand-evaluation step. <see cref="DirectParam"/> is the dispatch method's parameter, which the program shell's text declares, so the
    /// tree names it by index and name; <c>ElementReturn.Returned</c> is a <c>const</c>, a constant of the tree, commented with its name. <paramref name="comment"/> is the
    /// throw's trailing citation. The text twin above keeps the callers no family has converted.</summary>
    public ImmutableArray<EmitStmt> ReturnToActivatorNodes(EmitBuilder b, string? comment, bool inMethod = false)
    {
        EmitStmt signal = b.Throw(b.New(inMethod ? RuntimeRefs.MethodReturn.New : RuntimeRefs.ProgramReturn.New));
        if (comment is not null) signal = b.Commented(signal, comment);
        if (InOperandEvaluation) return [signal];
        var direct = b.Load(b.ParamAt(DirectParamIndex, DirectParam, new PrimitiveType(Primitive.Boolean)));
        var returned = b.Commented(b.Return(b.Constant(new PrimitiveType(Primitive.Int32), ElementReturn.Returned)),
            $"{Returned}: every frame above returns it in turn (kb/Work PB6140)");
        return [b.If(direct, b.Block(returned)), signal];
    }

    /// <summary>Render the invocation of ONE selected declarative's use procedure — the single place a
    /// <see cref="BoundDeclarative"/> becomes a <c>__RunUse(id, start, end)</c> expression, for every selection
    /// path there is (<c>__IoCheck</c>, <c>__IoCheckEc</c>, <c>__EcDispatch</c>, <c>__EcObjDispatch</c>,
    /// <c>__RunGlobalUse</c> and the report engine's BEFORE REPORTING hook). The pair handed to
    /// <c>__RunUse</c> is the DECLARATIVE SECTION'S OWN RANGE and nothing else: ISO §2023:14.9.49.3 SR1 makes the use
    /// procedure "the remainder of the section", and §2023:14.9.14.4 GR7's NOTE puts the USE return mechanism after
    /// that section's last paragraph. Deriving a shorter end from paragraph shape ran the selected declarative
    /// only in part, and the way that stayed invisible was that SIX call sites each spelled the
    /// pair out themselves — so the pair is spelled ONCE, here.
    /// <para>The exception-checking (Format-3) PERFORM's <c>imp-2</c>/<c>imp-3</c>/<c>imp-4</c> handlers
    /// (<c>EcEmitter.EmitPerformInterceptor</c>) also go through the generated <c>__RunUse</c>, and they do NOT
    /// come through here — deliberately. They are not declaratives: they are single-pc SYNTHETIC ranges appended
    /// above the pc space (<see cref="F3HandlerBasePc"/>) and selected by §2023:14.9.28.4 GR17, not §2023:14.9.49.4 GR3, and
    /// their pcs are runtime values of the interceptor rather than a bound node's. What this renderer owns is the
    /// question "what is a DECLARATIVE's range".</para>
    /// <para>⛔ An EMPTY range cannot reach here. A declarative section with zero paragraphs is legal
    /// (§2023:14.4.2 / §2023:14.9.49.3 SR1 "zero, one, or more procedural paragraphs"), but the binder gives it ONE no-op
    /// pc precisely so the bounded dispatch has a range to run — because the selector must still STOP at it
    /// (§2023:14.9.49.4 GR3: "The first declarative that satisfies the selection criteria is executed and no other
    /// declaratives are executed"), which is not the same thing as emitting nothing the way
    /// <see cref="DispatchCall"/>'s callers must. If that invariant is ever relaxed, the selector arms — not this
    /// renderer — are what must learn to say "selected, ran nothing".</para></summary>
    public string RunUseCall(int id, PcRange range) =>
        $"__RunUse({id}, {NonEmpty(id, range).Start}, {range.End})";

    /// <summary>The same call as a node: <c>this.__RunUse(id, start, end)</c> of the program class <paramref name="self"/>, whose <c>__RunUse</c> returns the
    /// declarative's resume action under the EC model (<paramref name="returnsAction"/>) and nothing otherwise (DispatchEmitter.EmitUseMachinery declares it).</summary>
    public EmitExpr RunUseNode(EmitBuilder b, ModuleType self, int id, PcRange range, bool returnsAction)
    {
        var @int = new PrimitiveType(Primitive.Int32);
        var method = new MethodRef(self, "__RunUse", [@int, @int, @int], returnsAction ? @int : new PrimitiveType(Primitive.Void), false, 0);
        return b.Call(method, b.Load(b.ThisAt(self)), b.Constant(@int, id), b.Constant(@int, NonEmpty(id, range).Start), b.Constant(@int, range.End));
    }

    /// <summary>The same call of an OO method's local function <c>__RunUse</c> (<paramref name="runUse"/>; kb/Work PB6907), which DispatchEmitter.UseMachinery declares.</summary>
    public EmitExpr RunUseNode(EmitBuilder b, LocalFunction runUse, int id, PcRange range)
    {
        var @int = new PrimitiveType(Primitive.Int32);
        return b.CallLocal(runUse, b.Constant(@int, id), b.Constant(@int, NonEmpty(id, range).Start), b.Constant(@int, range.End));
    }

    private static PcRange NonEmpty(int id, PcRange range) =>
        range.IsEmpty
            ? throw new InvalidOperationException(
                $"internal: __RunUse({id}, …) requested for an EMPTY declarative range — a declarative section "
                + "always carries at least one pc so its bounded dispatch can run (ISO §2023:14.9.49.3 SR1)")
            : range;

    // ── Leaving the paragraph body: ONE idiom, one label ────────────────────────────────
    //  ⛔ A transfer of control OUT of the current paragraph is spelled `__pc = <target>; goto <TransferLabel>;`
    //  and NOWHERE spelled as a bare C# `break;`. C# binds `break` to the innermost enclosing breakable
    //  statement, and the emitter lowers COBOL containers to real C# breakables — an inline PERFORM is a
    //  for/while/do (ControlFlowEmitter.EmitPerformLoop), GO TO … DEPENDING is a switch — so a `break` written
    //  for the dispatcher's `switch (__pc)` was CAPTURED by any such container the statement happened to sit in:
    //  the transfer was silently discarded and the paragraph's fall-through epilogue then overwrote the target
    //  (§2023:14.9.14.4 GR6/GR7 and §2023:14.9.19.4 GR4/GR6 all measured wrong that way). A `goto` cannot be captured, so
    //  the NEXT container the emitter learns to lower is correct by construction rather than by review.
    //  The same reasoning already governed EXIT PERFORM, which has
    //  used planted __pexit/__pcont labels since CA31/CA32 — this is that reasoning applied to the statements
    //  that leave the DISPATCHER instead of a PERFORM.

    /// <summary>The label planted immediately after the dispatcher's <c>switch (__pc)</c> (before the at-exit
    /// return test) — the ONE landing point for every transfer of control out of a paragraph body. Scoped per
    /// dispatch method by <see cref="BeginTransferScope"/> so a program's <c>__Dispatch</c> and an OO method's
    /// local-function <c>__MDispatch</c> each own theirs.</summary>
    public string TransferLabel { get; private set; } = "__xfer";

    /// <summary>Whether the dispatch method currently being emitted rendered at least one
    /// <see cref="TransferOut(string,string)"/> — the label is planted only then, so a program with no transfers
    /// emits no unreferenced label (and its generated source is unchanged).</summary>
    public bool TransferUsed { get; private set; }

    /// <summary>A label of a dispatch method that is declared where a statement first names it, or where the dispatcher plants it, whichever comes first: a label no statement jumps to
    /// is declared where it stands, so a unit whose statements never name it builds the tree it built before the labels were nodes.</summary>
    internal sealed class PendingLabel(EmitBuilder builder, string name)
    {
        private LabelRef? _label;

        /// <summary>The label, declared on first use.</summary>
        public LabelRef Ref => _label ??= builder.NewLabel(name);
    }

    /// <summary>What <see cref="BeginTransferScope"/> saves: the scope of the dispatch method being left, restored by <see cref="EndTransferScope"/>.</summary>
    internal readonly record struct TransferScope(string Label, bool Used, DispatchFrame? Frame);

    /// <summary>⛔ THE NODES A DISPATCH METHOD'S STATEMENTS NAME (kb/Work PB6838 package 2-7): the builder that made the method's body, its two locals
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

    /// <summary>Render "leave the current paragraph body and re-dispatch at <paramref name="pcExpr"/>" — the
    /// single place a transfer of control out of a paragraph becomes C# (GO TO and its alterable/DEPENDING forms,
    /// EXIT PARAGRAPH §2023:14.9.14.4 GR6, EXIT SECTION GR7, NEXT SENTENCE in a last sentence §2023:14.9.19.4 GR4/GR6, and
    /// every RESUME AT landing §2023:14.9.33.4 GR3). <paramref name="comment"/> is appended as a trailing <c>//</c>
    /// note. Marks <see cref="TransferUsed"/> so the dispatch emission plants the label.</summary>
    public string TransferOut(string pcExpr, string comment = "") => $"__pc = {pcExpr}; {TransferJump()}{comment}";

    /// <summary>The JUMP half of <see cref="TransferOut(string,string)"/>, for the one statement that must run
    /// something between setting <c>__pc</c> and leaving: EXIT SECTION fires the section's own return mechanism
    /// first (§2023:14.9.14.4 GR7 "preceding any return mechanisms for that section").</summary>
    public string TransferJump()
    {
        // ⛔ AN OPERAND-EVALUATION STEP NEVER LEAVES BY `goto`: it may be running inside a
        // per-evaluation window's lambda, where C# forbids the jump (CS0159 — the backend rejected legal COBOL),
        // and hoisted before its statement the jump would be right only by accident. Its only transfer is the
        // RESUME landing, which ResumeTransfer already unwinds; anything else reaching here is an emitter bug,
        // reported as one rather than as a C# compile error against a generated path.
        if (InOperandEvaluation)
            throw new InvalidOperationException(
                "internal: a statement-level transfer was requested while emitting an operand-evaluation step "
                + "(BoundStatement.OperandEvaluation) — only the RESUME landing may leave one, and it unwinds");
        TransferUsed = true;
        return $"goto {TransferLabel};";
    }

    /// <summary>The <see cref="TransferOut(string,string)"/> of a compile-time pc.</summary>
    public string TransferOut(int pc, string comment = "") => TransferOut(pc.ToString(), comment);

    /// <summary>⛔ AN EXPLICIT TRANSFER — GO TO (and its alterable / DEPENDING forms) or a RESUME AT landing — is NOT a
    /// paragraph falling off its end. The dispatcher's return test
    /// (<c>__atExit &amp;&amp; __pc == __exitPc + 1</c>) is the §2023:14.6.3 GR1 implied return "from the last statement in
    /// the procedure", so it must fire only for control that LEAVES the exit paragraph by completing it: fall-through,
    /// EXIT PARAGRAPH (§2023:14.9.14.4 GR6), EXIT SECTION (GR7), NEXT SENTENCE in a last sentence — all
    /// <see cref="TransferOut(string,string)"/>. A GO TO whose target is the paragraph that physically follows the
    /// exit paragraph is an explicit transfer out of the range (§2023:14.9.28.4 GR5: the return mechanism sits after the
    /// last statement, which never executes), so this clears <c>__atExit</c> before the jump and the test cannot mistake
    /// the target for fall-through.</summary>
    public string ExplicitTransferOut(string pcExpr, string comment = "") => $"__pc = {pcExpr}; {ExplicitTransferJump()}{comment}";

    /// <summary>The JUMP half of <see cref="ExplicitTransferOut(string,string)"/>, for the explicit transfer whose
    /// <c>__pc</c> an earlier selector already set (GO TO … DEPENDING ON sets it inside its own selector
    /// <c>switch</c>, §2023:14.9.17.4 GR2): it clears <c>__atExit</c> and then takes <see cref="TransferJump"/>. Every
    /// explicit transfer — format 1, ALTERed, DEPENDING, RESUME AT — leaves through here, so the one flag-clear
    /// cannot be forgotten by one arm (an arm that used the bare jump would let a selected target
    /// physically after the PERFORM's exit paragraph be mistaken for the exit paragraph completing).</summary>
    public string ExplicitTransferJump() => $"__atExit = false; {TransferJump()}";

    /// <summary>The <see cref="ExplicitTransferOut(string,string)"/> of a compile-time pc.</summary>
    public string ExplicitTransferOut(int pc, string comment = "") => ExplicitTransferOut(pc.ToString(), comment);

    /// <summary>The program class's <c>__Dispatch</c> by its declared signature: <c>(int __startPc, int __exitPc, bool __direct = false[, bool __lastUsed = false])</c>, the last
    /// parameter present when an independent segment's state is kept (<see cref="SegmentEntry"/>).</summary>
    public MethodRef DispatchMethodRef(ModuleType self)
    {
        var @int = new PrimitiveType(Primitive.Int32);
        var @bool = new PrimitiveType(Primitive.Boolean);
        ImmutableArray<EmitType> parameters = SegmentEntry ? [@int, @int, @bool, @bool] : [@int, @int, @bool];
        ImmutableArray<ParameterDefault> defaults = SegmentEntry
            ? [new(DirectParamIndex, DirectParam, false), new(3, "__lastUsed", false)]
            : [new(DirectParamIndex, DirectParam, false)];
        return new MethodRef(self, "__Dispatch", parameters, @int, false, 0, MethodRole.Ordinary, defaults, false);
    }

    /// <summary>The twin of <see cref="DispatchCall"/>: the bounded dispatch that runs <paramref name="range"/> from a statement of the dispatch method being emitted, as nodes
    /// — <c>if (__Dispatch(start, end, __direct[, flag]) == ElementReturn.Returned) return ElementReturn.Returned;</c> and, with <paramref name="lastUsed"/>, <c>flag = true;</c> —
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
                : b.Call(DispatchMethodRef(self), b.Load(b.ThisAt(self)), args.ToImmutable());
        EmitStmt test = b.If(b.Binary(BinaryOp.Equal, call, b.Constant(@int, ElementReturn.Returned)), b.Block(b.Return(b.Constant(@int, ElementReturn.Returned))));
        var list = ImmutableArray.CreateBuilder<EmitStmt>();
        list.Add(comment.Length > 0 ? b.Commented(test, comment.TrimStart(' ', '/')) : test);
        if (lastUsed is not null) list.Add(b.Do(b.Store(b.LocalAt(lastUsed), b.Constant(@bool, true))));
        return list.ToImmutable();
    }

    /// <summary>The twin of <see cref="ResumeTransfer"/> outside an operand-evaluation step: a RESUME landing of <paramref name="result"/> — when it is a transfer
    /// (<c>DispatchResult.IsTransfer</c>), the <paramref name="owed"/> after-statement debugging sections, then the explicit transfer to that pc (§2023:14.9.33.4 GR3).</summary>
    public EmitStmt ResumeTransferNode(EmitExpr result, ImmutableArray<EmitStmt> owed)
    {
        if (InOperandEvaluation) throw new InvalidOperationException("internal: a RESUME landing of an operand-evaluation step unwinds, and a statement's landing is never emitted inside one");
        var b = Builder;
        var isTransfer = b.Call(RuntimeRefs.DispatchResult.IsTransfer, null, result);
        return b.If(isTransfer, b.Block([.. owed, .. ExplicitTransferOutNodes(result)]));
    }

    // ── The same transfers as emit-tree nodes (kb/Work PB6838 package 2-7) ─────────────────────────────

    /// <summary><c>__pc = <paramref name="pc"/>;</c>, the store the transfers share. The caller's open family stamps it.</summary>
    public EmitStmt SetPcNode(EmitExpr pc)
    {
        var b = Builder;
        return b.Do(b.Store(b.LocalAt(Frame.Pc), pc));
    }

    /// <summary><c>__pc = <paramref name="pc"/>;</c> of a compile-time pc.</summary>
    public EmitStmt SetPcNode(int pc) => SetPcNode(Builder.Constant(new PrimitiveType(Primitive.Int32), pc));

    /// <summary>The jump half of a transfer, as a node: <c>goto __xfer;</c>. The twin of <see cref="TransferJump"/>, which it keeps in step (the same refusal inside an
    /// operand-evaluation step, the same <see cref="TransferUsed"/> mark).</summary>
    public EmitStmt TransferJumpNode()
    {
        _ = TransferJump();
        return Builder.Goto(Frame.TransferTarget);
    }

    /// <summary>The twin of <see cref="TransferOut(string,string)"/>: <c>__pc = pc; goto __xfer;</c>.</summary>
    public ImmutableArray<EmitStmt> TransferOutNodes(EmitExpr pc) => [SetPcNode(pc), TransferJumpNode()];

    /// <summary>The twin of <see cref="ExplicitTransferJump"/>: <c>__atExit = false; goto __xfer;</c>.</summary>
    public ImmutableArray<EmitStmt> ExplicitTransferJumpNodes()
    {
        var b = Builder;
        return [b.Do(b.Store(b.LocalAt(Frame.AtExit), b.Constant(new PrimitiveType(Primitive.Boolean), false))), TransferJumpNode()];
    }

    /// <summary>The twin of <see cref="ExplicitTransferOut(string,string)"/>: <c>__pc = pc; __atExit = false; goto __xfer;</c>.</summary>
    public ImmutableArray<EmitStmt> ExplicitTransferOutNodes(EmitExpr pc) => [SetPcNode(pc), .. ExplicitTransferJumpNodes()];

    /// <summary>Render the RESUME landing of one dispatch result: a USE declarative / Format-3 handler that
    /// completed with RESUME AT procedure-name returns that paragraph's pc, and the raise site transfers there
    /// (ISO §2023:14.9.33.4 GR3); a negative result is "no transfer" (normal completion, RESUME NEXT STATEMENT, or no
    /// qualifying declarative) and falls through. Written ONCE here because every raise site there is — I/O,
    /// CALL, pointer, SEARCH, RAISE, size-error, CONTINUE AFTER — lands the same way, and each site that spelled
    /// it itself spelled the transfer as a capturable <c>break</c>.</summary>
    /// <para>⛔ INSIDE AN OPERAND-EVALUATION STEP (<see cref="InOperandEvaluation"/>) THE SAME CALL UNWINDS:
    /// see <see cref="OperandEvaluationResume"/>. Every raise site of such a step — a
    /// function activation's propagation pickup, a §2023:15.4 subscript temporary store's size-error selection, any
    /// raise a sending-value temp's MOVE makes — lands through this one method, so none of them decides the landing
    /// itself and a new raise site inherits the right one.</para>
    /// <para>⛔ THE LANDING RUNS THE AFTER-STATEMENT DEBUGGING SECTIONS the statements around the raise site owe, before it leaves them
    /// (<see cref="OwedBeforeTransfer"/>; X3.23-1985 USE FOR DEBUGGING general rules 5 d and 6 c): a RESUME AT
    /// procedure-name is a GO TO (§2023:14.9.33.4 GR3), so control never reaches the code after the statements it abandons, exactly as for a
    /// nested GO TO (docs/CONTROL_FLOW_DESIGN.md D20). RESUME NEXT STATEMENT continues after the lowest statement, which reaches its enclosing
    /// statements' ordinary fires, so it owes none here.</para>
    public string ResumeTransfer(string resultVar, string comment = "   // RESUME AT procedure-name (§2023:14.9.33.4 GR3)")
        => InOperandEvaluation
            ? OperandEvaluationResume(resultVar)
            : $"if ({RuntimeApi.Access.DispatchResultIsTransfer}({resultVar})) {{ {OwedBeforeTransferText()}{ExplicitTransferOut(resultVar)} }}{comment}";

    /// <summary>The C# that runs the after-statement debugging sections the statements being emitted owe when control leaves them
    /// (<c>DebugTriggerEmitter.OwedBeforeTransferText</c>), wired by <c>UnitEmitters</c>; null when no debug target exists. The dispatch state
    /// owns every transfer's spelling, the debug emitter owns what the statements owe, and this is the one edge between them.</summary>
    public Func<string>? OwedBeforeTransfer { get; set; }

    /// <summary>The statements that run the owed sections, each followed by a space, or "" when none is owed.</summary>
    public string OwedBeforeTransferText() => OwedBeforeTransfer?.Invoke() is { Length: > 0 } text ? text + " " : "";

    /// <summary>True while the statement emitter is emitting an operand-evaluation step
    /// (<see cref="Binding.Bound.BoundStatement.OperandEvaluation"/>) — opened by
    /// <c>StatementEmitter.EmitStatement</c>, the one place every step (hoisted, lambda-captured or
    /// per-operation) is emitted through.</summary>
    public bool InOperandEvaluation { get; private set; }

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

    /// <summary>The RESUME landing of a dispatch result selected for a condition an OPERAND-EVALUATION step raised
    /// or propagated (<see cref="Binding.Bound.BoundStatement.OperandEvaluation"/> — a function reference, an inline
    /// method invocation, an object-property accessor, a §2023:15.4 subscript temporary store).
    /// ISO §2023:14.9.33.4 GR2a.2: "for an inline invocation or a function invocation, it [the applicable statement]
    /// is the statement in which the inline invocation or function invocation was specified", and GR2 a) 1. makes
    /// the statement a store was evaluated for "the one in which the exception condition was raised" — so RESUME
    /// AT NEXT STATEMENT leaves THAT statement, and GR3's RESUME AT procedure-name leaves it too. Neither can be
    /// written here: the step may be running
    /// inside a C# expression (a per-evaluation window's immediately-invoked lambda), where no <c>goto</c> can
    /// leave, and even a hoisted one sits BEFORE the statement, so <see cref="ResumeTransfer"/>'s fall-through
    /// would re-enter the very statement GR2 says to abandon. Both actions therefore unwind as
    /// <c>RaiseResumeSignal</c> to the carrying statement's <c>BoundActivationSite</c>, which lands them with
    /// <see cref="ResumeTransfer"/>. A declarative that completed normally (Normal) or no qualifying declarative (NoHandler)
    /// leaves the activation's result in place and the statement continues (§2023:14.9.18.4 GR1b) "execution continues
    /// … as specified in the rules for the activating statement after the result … is returned").</summary>
    private static string OperandEvaluationResume(string resultVar) =>
        $"if ({RuntimeApi.Access.DispatchResultSuppressesFatal}({resultVar})) throw new RaiseResumeSignal({resultVar});"
        + "   // RESUME leaves the statement the activation was specified in (§2023:14.9.33.4 GR2a.2)";

    /// <summary>The reports whose GENERATE / TERMINATE statements in the unit being emitted pass a USE BEFORE
    /// REPORTING selector (ISO §2023:14.9.49.4 GR4 / GR8) — the reports the unit emitted a selector
    /// member for. Written per unit by <c>ReportWriterEmitter.EmitBeforeReportingSelectors</c> before any statement
    /// of the unit is emitted; cleared by the OO class-unit emission.</summary>
    public HashSet<Binding.ReportModel> BeforeReportingSelectors { get; } = new(ReferenceEqualityComparer.Instance);

    /// <summary>True when the program's dispatcher returns an independent segment's ALTERed GO TOs to their initial state on
    /// entry from another segment (§1985:XVI.1.4.3; CONTROL_FLOW_DESIGN D4): the program has an
    /// independent segment holding an alterable GO TO, which only COBOL-85 can write. Gates the <c>__seg</c> scaffolding,
    /// so every other program's generated source is unchanged. Set per unit by the dispatcher emission
    /// (<see cref="AlterSwitchEmitter.EmitSegmentState"/>).</summary>
    public bool SegmentEntry { get; set; }

    /// <summary>Emit a DEBUG-CONTENTS cause + DEBUG-LINE assignment at a transfer of control, but ONLY when the
    /// debug facility is active (else nothing — the zero-scaffolding gate). <paramref name="cause"/> is a
    /// <c>DebugCause</c> enumerand name (the emitted file has <c>using WiseOwl.Cobol.Runtime;</c>);
    /// <paramref name="causingLine"/> is the source line of the CAUSING (transferring) statement — the X3.23-1985
    /// DEBUG-LINE (VCR 7.17). A non-positive line is omitted (e.g. START PROGRAM, whose DEBUG-LINE is the subject's
    /// own first statement, applied in __RunDebug).</summary>
    public void EmitDebugCause(ElementEmissionScope element, CodeWriter w, string cause, int causingLine = 0, PcRange? performed = null)
    {
        if (!element.DebugActive) return;
        // §1985:XV.3.2.4 GR1: "Automatic execution of a debugging section is not caused by a statement appearing in a debugging section." The
        // causing statement's place is known here, so the transfer says whether a debugging section wrote it (START PROGRAM is no statement's): the one fact
        // __RunDebug reads, in place of a run-time flag that suppressed every trigger while any debugging section ran.
        w.Line(DebugCauseAssignments(element, cause, causingLine, performed));
    }

    /// <summary>⛔ THE SAME ASSIGNMENTS AS EMIT-TREE NODES (the dispatcher's own transfers: a paragraph's fall-through and the first activation's START PROGRAM): the
    /// fields of the program class <paramref name="self"/> that the dispatcher declares (<see cref="DebugCauseField"/> and its siblings), in the order the text writes them. None
    /// when the debug facility is not active, as <see cref="EmitDebugCause"/> writes none.</summary>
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

    /// <summary>§1985:XV.3.2.4 GR21 a: the DEBUG-LINE of a USE procedure's debugging section is the statement that causes the procedure to run — <c>__dbgLine = line; __dbgRaisedInSection = …;</c>, the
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

    /// <summary>The statements that record a transfer's cause for the next debug trigger: <see cref="EmitDebugCause"/>'s text, for a transfer written inside another construct's
    /// own arm (GO TO ... DEPENDING's in-range case), where every transfer arm gives <c>__dbgInSection</c> its value with the cause.</summary>
    public string DebugCauseAssignments(ElementEmissionScope element, string cause, int causingLine = 0, PcRange? performed = null)
    {
        string inSection = $"__dbgInSection = {(cause != "StartProgram" && InDebugSection(element) ? "true" : "false")};";
        string from = $"__dbgFrom = {DebugEntryFrom(element, cause, performed)};";
        return causingLine > 0
            ? $"__dbgCause = DebugCause.{cause}; __dbgLine = {causingLine}; {from} {inSection}"
            : $"__dbgCause = DebugCause.{cause}; {from} {inSection}";
    }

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

/// <summary>The exception-condition emission state (ISO §2023:14.6.13 / §2023:7.3.25) shared by the EC wrappers, the
/// arithmetic size-error emission, the I/O hooks, CALL propagation, and pointer checks.</summary>
internal sealed class EcState
{
    /// <summary>Group-level: ANY EC feature in use (gates every machinery emission). Restored once per run unit
    /// from the immutable <c>BoundCompilation</c>.</summary>
    public bool Active { get; set; }

    /// <summary>Build <see cref="PdRaisingObjectCsTypes"/> for an element whose header RAISING phrase's classes and
    /// interfaces the binder resolved to <paramref name="raising"/> (<see cref="Binding.Model.RaisingObject"/>).</summary>
    public static IReadOnlyList<string> RaisingObjectCsTypes(IEnumerable<Binding.Model.RaisingObject> raising) =>
        [.. raising.SelectMany(r => r switch
        {
            { Class: { } c } => (IEnumerable<string>)[r.Factory ? c.FactoryClrName : c.ClrName],
            { Interface: { } i } => i.ImplementedClrNames,
            _ => [],
        }).Distinct(StringComparer.Ordinal)];

    /// <summary>The wrapper context of the statement being emitted (else null) — statement-scoped, saved/restored
    /// around each <c>BoundEcChecked</c> body.</summary>
    public EcStatementInfo? Info { get; set; }

    /// <summary>True while the code being emitted runs with some statement's run-time checking state STANDING — a
    /// guard's flags (inside an <c>EcEmitter.OpenGateFlags</c> scope) or its ambient statement context (inside
    /// <c>EcEmitter.EmitChecked</c>'s <c>EnterStatement</c>, which the same <c>CheckingFlags</c> value carries) — and not yet re-based by an <c>EcEmitter.EnterCheckingBaseline</c> one. Read only by
    /// <c>EnterCheckingBaseline</c>, so the all-off scope around other source statements is emitted exactly where a
    /// statement's checking state could leak into them, and a statement list no such statement encloses emits
    /// nothing.</summary>
    public bool FlagsStanding { get; set; }

    /// <summary>The size error conditions whose checking is enabled at the statement being emitted:
    /// §2023:14.6.13.1.1 raises a condition only "if checking for an exception condition is enabled", which is per
    /// level-3 NAME, never per family. The receiver-less numeric renders inside the statement — a relation operand, a
    /// function argument, a subscript, a SET amount — take the CHECKED operators for exactly these (AddChecked /
    /// MulChecked, the checked NUMVAL landing), so an intermediate that leaves its range raises the CobolSizeError of an
    /// ENABLED name for the ambient EC-SIZE guard to dispatch (§2023:14.7.5 no-phrase rule 3 + §2023:14.6.13.1.3) and takes the
    /// not-enabled disposition (DOC-A.1-70: the unchecked value, execution continuing) for every other name. A name with
    /// no <see cref="SizeChecks"/> bit (EC-SIZE-ZERO-DIVIDE, -EXPONENTIATION) is raised by every kernel and dispatched or
    /// terminated by the statement's guard.
    /// <para>The report compose has no statement of its own (<see cref="Info"/> is null there): its CHECKED twin
    /// (<see cref="ComposeSizeChecking"/>) takes the PRESENTING statement's enablement at run time instead.</para></summary>
    public SizeChecks EnabledChecks => Info is null ? SizeChecks.None : ChecksOf(Info.Enabled.Select(p => p.Ec));

    /// <summary>The rows of the ONE table that says which size error conditions have a per-name check: the Table 13 name,
    /// its <see cref="SizeChecks"/> bit, and the <c>ExceptionState</c> flag the presenting GENERATE or TERMINATE sets for
    /// the report compose. <c>SizeChecksDriftTests</c> holds the table against the enum and the
    /// runtime flags, so a fourth name joins by construction.</summary>
    internal static readonly (string Ec, SizeChecks Bit, string Flag)[] SizeCheckRows =
    [
        ("EC-SIZE-OVERFLOW", SizeChecks.Overflow, nameof(Runtime.Exceptions.ExceptionState.SizeOverflowChecking)),
        ("EC-SIZE-UNDERFLOW", SizeChecks.Underflow, nameof(Runtime.Exceptions.ExceptionState.SizeUnderflowChecking)),
        ("EC-SIZE-TRUNCATION", SizeChecks.Truncation, nameof(Runtime.Exceptions.ExceptionState.SizeTruncationChecking)),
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

    /// <summary>Pushed true (read <c>Over(false)</c>) while the report compose renders its CHECKED twin of one of its numeric renders:
    /// the compose is compiled once, outside every statement, and runs as part of whichever GENERATE or TERMINATE
    /// presents the line, so it is rendered both ways and selects at run time on the presenting statement's EC-SIZE
    /// enablement (<c>ReportWriterEmitter.UnderPresentingChecking</c>, the one writer). Its receiver-less numeric renders
    /// then pass that enablement, read at run time (<c>RuntimeApi.SizeChecksEnabled</c>), to the checked operators
    /// instead of a compile-time <see cref="SizeChecks"/>.</summary>
    public Scoped<bool> ComposeSizeChecking { get; } = new();

    /// <summary>The conditions the arithmetic statement being emitted TAKES — set with
    /// <see cref="SizeErrVar"/> by the two-phase wrapper (<c>ArithmeticEmitter.EmitArith</c>) and clear outside it.
    /// <see cref="SizeChecks.All"/> for a statement with a SIZE ERROR phrase (§2023:14.7.5: the phrase enables checking of
    /// every condition its operations meet); the <see cref="EnabledChecks"/> of a statement without one. A store takes the
    /// CHECKED landing (leaving the receiver unchanged on a size error) only when <see cref="SizeChecks.Truncation"/> is
    /// taken, and stores the low-order digits otherwise (DOC-A.1-70).</summary>
    public SizeChecks SizeErrChecks { get; set; }

    /// <summary>True while the statement being emitted has EC-SIZE-TRUNCATION specifically enabled (ISO
    /// §2023:7.3.25's TURN directive; §2023:14.6.13.1.1 — "if checking for an exception condition is enabled", which is
    /// per level-3 NAME, not per family). One bit of <see cref="EnabledChecks"/>, read by the ONE
    /// store shape that has no arithmetic statement to latch a flag in and therefore RAISES instead: the
    /// §2023:14.2.3 GR9/GR10 argument crossing performed by the ACTIVATING element, on both the CALL lane
    /// (<c>CallEmitter.LandedForFormal</c>) and the INVOKE lane (<c>OoEmitter</c>'s BY CONTENT arms). It lives HERE rather than in either emitter because those two lanes are one rule, and a
    /// per-emitter copy of the enablement test is how they would come to disagree.</summary>
    public bool SizeTruncationChecking => (EnabledChecks & SizeChecks.Truncation) != 0;

    /// <summary>The current <c>__sizeErr</c> flag while emitting a checked arithmetic body (else null) —
    /// statement-scoped scratch set/cleared by the ON SIZE ERROR two-phase wrapper and read by the checked
    /// arithmetic stores (the EC↔arithmetic interlock).</summary>
    public string? SizeErrVar { get; set; }

    /// <summary>The <c>__sizeErr</c> flag for a store that takes the CHECKED LANDING: <see cref="SizeErrVar"/>
    /// while the statement takes EC-SIZE-TRUNCATION (<see cref="SizeErrChecks"/>), else null - the store is then the
    /// plain one, which keeps the result's low-order digits (§2023:14.6.13.1.3 GR8; docs/CONFORMANCE.md DOC-A.1-70). An enabled EC-SIZE name other than
    /// truncation must not make the store a Try store: a truncation that is NOT enabled would leave the
    /// receiver unchanged as if a SIZE ERROR phrase had run.</summary>
    public string? SizeErrLandingVar => (SizeErrChecks & SizeChecks.Truncation) != 0 ? SizeErrVar : null;

    /// <summary>The EC-SIZE names a NO-PHRASE arithmetic statement's size-error catches take, or null
    /// for a statement with a SIZE ERROR phrase, whose catches take everything (§2023:14.7.5).</summary>
    public IReadOnlyList<string>? SizeErrOnlyNames { get; set; }

    /// <summary>The current EC-SIZE name local while emitting a checked arithmetic body (else null) — the
    /// <c>&gt;&gt;TURN EC-SIZE</c> half of the interlock.</summary>
    public string? SizeErrEcVar { get; set; }

    /// <summary>The statement's outer size-error try while its header still waits for a line of code outside a receiver's own try
    /// (<see cref="CodeWriter.DeferBlock"/>), else null: a receiver's guarded store suspends it, so a COBOL-85 statement whose
    /// every evaluation sits inside its receivers' tries writes no outer one.</summary>
    public CodeWriter.DeferredBlock? SizeErrOuterTry { get; set; }
}

/// <summary>How an element compiled under <c>&gt;&gt;PROPAGATE ON</c> performs the "as if a GOBACK statement with the
/// RAISING LAST EXCEPTION phrase were executed" of ISO §2023:14.6.13.1.3 GR6 / §2023:14.6.13.1.5.</summary>
/// <param name="InMethod">The element is a METHOD: GOBACK returns through <c>MethodReturn</c> and there is always an
/// activator. Otherwise a program or function: <c>ProgramReturn</c>, and only while <c>__asCalled</c> — §2023:7.3.21.1
/// propagates "to the activating runtime element", and a run unit's main program has none (§2023:14.9.18.4 GR3 makes
/// its GOBACK a STOP that ignores RAISING), so there the §2023:14.6.13.1.3 GR7 termination stands.</param>
internal sealed record AutomaticPropagation(bool InMethod)
{
    /// <summary>The element's automatic propagation, or null when it is OFF. The exception-OBJECT half of the
    /// §2023:14.6.13.1.5 disposition tests the element's header census, <see cref="ElementEmissionScope.PdRaisingObjectCsTypes"/>,
    /// which every element has whether or not it is under PROPAGATE ON.</summary>
    public static AutomaticPropagation? Of(bool on, bool inMethod) => on ? new(inMethod) : null;
}
