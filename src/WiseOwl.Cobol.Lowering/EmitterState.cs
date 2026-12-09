// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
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
//  fields formerly scattered over the CSharpEmitter partials become three cohesive per-scope objects so the
//  Step-9 collaborator emitters receive their shared state EXPLICITLY (ctor-threaded), never through a god
//  class's private fields. All three are RUN-UNIT lifetime (fields of ProgramEmitter since Step 9n, like
//  NameAllocator); the "per unit" / "per statement" designations below document the MUTATION discipline —
//  which emitter writes the field, and when — preserved exactly from the pre-split partials (byte-exactness
//  gate: the 32 characterization snapshots).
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

    /// <summary>The unit's declarative count and the first appended Format-3 handler pc — the emitter derives a
    /// handler's <c>__useActive</c> id as <c>DeclCount + (pc − F3HandlerBasePc)</c> (the handler pc-ranges reuse
    /// <c>__RunUse</c>'s re-entrancy array above the declarative slots). Set per unit by the dispatcher emission;
    /// <see cref="F3HandlerBasePc"/> is null for a non-F3 unit.</summary>
    public int DeclCount { get; set; }
    public int? F3HandlerBasePc { get; set; }

    /// <summary>The unit contains a RESUME statement (<c>EcFeatures.HasResume</c>) — so a <c>ResumeSignal</c> can
    /// be thrown at all, and a PERFORM that enters a declarative needs its §2023:14.9.33.4 GR2b landing. Set per unit
    /// beside <see cref="DeclCount"/>; a unit without RESUME emits byte-identical PERFORMs.</summary>
    public bool UnitHasResume { get; set; }

    /// <summary>The <c>__useActive</c> ids of this unit's <c>USE … GLOBAL</c> declaratives — empty when it
    /// declares none. Set per unit beside <see cref="DeclCount"/>, and cleared around an OO method body (a
    /// method has no USE declaratives of its own).</summary>
    public IReadOnlyList<int> GlobalDeclIds { get; set; } = [];

    /// <summary>ISO §2023:14.9.18.4 GR6's run-time question, rendered — "is one of THIS program's GLOBAL declarative
    /// procedures currently activated and not yet returned", i.e. is the executing statement within its RANGE —
    /// or null when the unit declares no GLOBAL declarative and the test can never be true.
    /// <para>⛔ IT IS THE SAME ARRAY §2023:14.9.49.4 GR2's re-entrancy guard uses, and that is the point (kb/Work
    /// PB409): "within the range of a declarative procedure" is a DYNAMIC relation — a declarative may PERFORM
    /// arbitrary procedures — so no bind-time "is this paragraph inside a declarative" test can answer it, and
    /// <c>__RunUse</c> already maintains exactly the activated-and-not-yet-returned flag the rule asks for.
    /// "Specified in the same program as the GOBACK statement" comes free: the array is per program instance,
    /// and a container's GLOBAL declarative selected on behalf of a contained program (GR4 b)) runs in the
    /// CONTAINER's instance.</para>
    /// <para>It is the ONE test of "within a global declarative's range" for BOTH rules that ask it: §2023:14.9.18.4 GR6's
    /// EC-FLOW-GLOBAL-GOBACK (<c>CallEmitter.EmitGoback</c>) and §2023:14.9.33.4 GR1's RESUME-is-CONTINUE
    /// (<c>EcEmitter.EmitResume</c>, kb/Work PB1160).</para></summary>
    public string? InGlobalDeclarativeRangeTest =>
        GlobalDeclIds.Count == 0 ? null : string.Join(" || ", GlobalDeclIds.Select(i => $"{UseActiveField}[{i}]"));

    /// <summary>The program class's <c>bool[]</c> field of the activated-and-not-yet-returned flag of each USE procedure (<c>DispatchEmitter.EmitUseMachinery</c>; a local of
    /// the method in a COBOL-class method body), which <see cref="InGlobalDeclarativeRangeTest"/> and its tree twin (<c>TerminationNodes</c>) read.</summary>
    public const string UseActiveField = "__useActive";

    /// <summary>The program class's <c>bool</c> field that is true during a CALL activation (declared by <c>ProgramClassEmitter</c>, whose line the traceability inventory cites as written): EXIT PROGRAM is CONTINUE otherwise
    /// (§2023:14.9.14.4 GR2), and a GOBACK passes its status only when it is false (§2023:14.9.18.4 GR3).</summary>
    public const string AsCalledField = "__asCalled";

    /// <summary>The goto target NEXT SENTENCE jumps to (null in the last sentence). Written per sentence by the
    /// paragraph-body emission.</summary>
    public string? SentenceEndLabel { get; set; }

    /// <summary>The dispatch-method NAME the statement emitters call for a bounded range (out-of-line PERFORM,
    /// SORT/MERGE procedures): <c>__Dispatch</c> for a program's instance method; <c>__MDispatch</c> while a
    /// COBOL-class METHOD body emits — its dispatcher is a LOCAL FUNCTION of the emitted method, so the
    /// method's LINKAGE/LOCAL-STORAGE locals are capturable (OO deep-dive D3/D6, slice 2). Saved/swapped/
    /// restored around each OO method body.</summary>
    public string DispatchName { get; set; } = "__Dispatch";

    /// <summary>Render the bounded dispatch call for ONE resolved procedure range — the single place a
    /// <see cref="PcRange"/> becomes a <c>__Dispatch(start, end)</c> statement (out-of-line PERFORM, SORT/MERGE
    /// INPUT/OUTPUT PROCEDURE). <paramref name="comment"/> is appended as a trailing <c>//</c> note.
    /// <para>⛔ An EMPTY range (a zero-paragraph section, ISO §2023:14.4.2) has no first statement to transfer to
    /// (§2023:14.9.28.4 GR4/GR5), and the dispatcher's return test (<c>__atExit &amp;&amp; __pc == __exitPc + 1</c>) can never
    /// fire on it — it would run from the range start to the END OF THE PC SPACE, executing the following
    /// sections once per iteration of whatever control phrase was written. Callers must therefore emit NOTHING
    /// for an empty range; asking for the call is an emitter bug and throws here rather than shipping that
    /// program (kb/Work PB440). Note that a LEGAL INVERTED range (GR6) also has <c>End &lt; Start</c>, so this
    /// is <see cref="PcRange.IsEmpty"/> and never an arithmetic test.</para>
    /// <para>The call passes the calling frame's <see cref="DirectParam"/> on and returns <c>ElementReturn.Returned</c> when the
    /// range executed the element's return (<see cref="ReturnToActivator"/>; kb/Work PB6140).</para>
    /// <para><paramref name="lastUsedFlag"/> is the name of a per-PERFORM <c>bool</c> local an ITERATIVE out-of-line PERFORM
    /// declared before its loop (null for every other call): the call passes it as the dispatch method's <c>__lastUsed</c>
    /// argument and sets it, so the PERFORM's first execution of the range is the explicit transfer it is and every later
    /// one is the implicit transfer from the control mechanism, which enters an independent segment in its last-used state
    /// (§1985:XVI.1.4.3, the last-used case (1); §1985:IV.4.4.2 GR1; kb/Work PB5380).</para></summary>
    public string DispatchCall(PcRange range, string comment = "", string? lastUsedFlag = null)
    {
        if (range.IsEmpty)
            throw new InvalidOperationException(
                $"internal: {DispatchName}{range} requested for an EMPTY procedure range — an empty specified "
                + $"set of statements has no first statement to transfer to (ISO §2023:14.9.28.4 GR4/GR5)");
        string arg = lastUsedFlag is null ? "" : ", " + lastUsedFlag;
        string mark = lastUsedFlag is null ? "" : $" {lastUsedFlag} = true;";
        return $"if ({DispatchName}({range.Start}, {range.End}, {DirectParam}{arg}) == {Returned}) return {Returned};{mark}{comment}";
    }

    // ── The return to the activator: direct where every frame tests for it (kb/Work PB6140) ─────────────────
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

    /// <summary>⛔ THE SAME RETURN AS EMIT-TREE NODES (kb/Work PB6893; a method's too, PB6906): <c>if (__direct) return ElementReturn.Returned;</c> then <c>throw new ProgramReturn()</c>
    /// (<c>MethodReturn</c> in a method, <paramref name="inMethod"/>), and the throw alone inside an operand-evaluation step. <see cref="DirectParam"/> is the dispatch method's parameter, which the program shell's text declares, so the
    /// tree names it by index and name; <c>ElementReturn.Returned</c> is a <c>const</c>, a constant of the tree, commented with its name. <paramref name="comment"/> is the
    /// throw's trailing citation. The text twin above keeps the callers no family has converted (kb/Work PB6896).</summary>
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
    /// only in part (kb/Work PB367), and the way that stayed invisible was that SIX call sites each spelled the
    /// pair out themselves — so the pair is spelled ONCE, here.
    /// <para>The exception-checking (Format-3) PERFORM's <c>imp-2</c>/<c>imp-3</c>/<c>imp-4</c> handlers
    /// (<c>EcEmitter.EmitPerformInterceptor</c>) also go through the generated <c>__RunUse</c>, and they do NOT
    /// come through here — deliberately. They are not declaratives: they are single-pc SYNTHETIC ranges appended
    /// above the pc space (<see cref="F3HandlerBasePc"/>) and selected by §2023:14.9.28.4 GR17, not §2023:14.9.49.4 GR3, and
    /// their pcs are runtime values of the interceptor rather than a bound node's. What this renderer owns is the
    /// question "what is a DECLARATIVE's range", which is the question PB367 was about.</para>
    /// <para>⛔ An EMPTY range cannot reach here. A declarative section with zero paragraphs is legal
    /// (§2023:14.4.2 / §2023:14.9.49.3 SR1 "zero, one, or more procedural paragraphs"), but the binder gives it ONE no-op
    /// pc precisely so the bounded dispatch has a range to run — because the selector must still STOP at it
    /// (§2023:14.9.49.4 GR3: "The first declarative that satisfies the selection criteria is executed and no other
    /// declaratives are executed"), which is not the same thing as emitting nothing the way
    /// <see cref="DispatchCall"/>'s callers must. If that invariant is ever relaxed, the selector arms — not this
    /// renderer — are what must learn to say "selected, ran nothing".</para></summary>
    public string RunUseCall(int id, PcRange range) =>
        $"__RunUse({id}, {NonEmpty(id, range).Start}, {range.End})";

    /// <summary>The same call as a node (kb/Work PB6908): <c>this.__RunUse(id, start, end)</c> of the program class <paramref name="self"/>, whose <c>__RunUse</c> returns the
    /// declarative's resume action under the EC model (<paramref name="returnsAction"/>) and nothing otherwise (DispatchEmitter.EmitUseMachinery declares it).</summary>
    public EmitExpr RunUseNode(EmitBuilder b, ModuleType self, int id, PcRange range, bool returnsAction)
    {
        var @int = new PrimitiveType(Primitive.Int32);
        var method = new MethodRef(self, "__RunUse", [@int, @int, @int], returnsAction ? @int : new PrimitiveType(Primitive.Void), false, 0);
        return b.Call(method, b.Load(b.ThisAt(self)), b.Constant(@int, id), b.Constant(@int, NonEmpty(id, range).Start), b.Constant(@int, range.End));
    }

    private static PcRange NonEmpty(int id, PcRange range) =>
        range.IsEmpty
            ? throw new InvalidOperationException(
                $"internal: __RunUse({id}, …) requested for an EMPTY declarative range — a declarative section "
                + "always carries at least one pc so its bounded dispatch can run (ISO §2023:14.9.49.3 SR1)")
            : range;

    // ── Leaving the paragraph body: ONE idiom, one label (kb/Work PB405/PB414) ────────────────────────────────
    //  ⛔ A transfer of control OUT of the current paragraph is spelled `__pc = <target>; goto <TransferLabel>;`
    //  and NOWHERE spelled as a bare C# `break;`. C# binds `break` to the innermost enclosing breakable
    //  statement, and the emitter lowers COBOL containers to real C# breakables — an inline PERFORM is a
    //  for/while/do (ControlFlowEmitter.EmitPerformLoop), GO TO … DEPENDING is a switch — so a `break` written
    //  for the dispatcher's `switch (__pc)` was CAPTURED by any such container the statement happened to sit in:
    //  the transfer was silently discarded and the paragraph's fall-through epilogue then overwrote the target
    //  (§2023:14.9.14.4 GR6/GR7 and §2023:14.9.19.4 GR4/GR6 all measured wrong that way). A `goto` cannot be captured, so
    //  the NEXT container the emitter learns to lower is correct by construction rather than by review; the
    //  DispatcherTransferIdiomDriftTests pin that. The same reasoning already governed EXIT PERFORM, which has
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

    /// <summary>Open a transfer scope for one dispatch method, returning the previous scope for
    /// <see cref="EndTransferScope"/> (the save/restore idiom of <see cref="SetF3Region"/>).</summary>
    public (string Label, bool Used) BeginTransferScope(string label)
    {
        var saved = (TransferLabel, TransferUsed);
        TransferLabel = label;
        TransferUsed = false;
        return saved;
    }

    /// <summary>Close a transfer scope opened by <see cref="BeginTransferScope"/>.</summary>
    public void EndTransferScope((string Label, bool Used) saved) => (TransferLabel, TransferUsed) = saved;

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
        // ⛔ AN OPERAND-EVALUATION STEP NEVER LEAVES BY `goto` (kb/Work PB1432): it may be running inside a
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
    /// paragraph falling off its end (kb/Work PB1148). The dispatcher's return test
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
    /// cannot be forgotten by one arm (kb/Work PB3491: the DEPENDING arm used the bare jump, and a selected target
    /// physically after the PERFORM's exit paragraph was mistaken for the exit paragraph completing).</summary>
    public string ExplicitTransferJump() => $"__atExit = false; {TransferJump()}";

    /// <summary>The <see cref="ExplicitTransferOut(string,string)"/> of a compile-time pc.</summary>
    public string ExplicitTransferOut(int pc, string comment = "") => ExplicitTransferOut(pc.ToString(), comment);

    /// <summary>Render the RESUME landing of one dispatch result: a USE declarative / Format-3 handler that
    /// completed with RESUME AT procedure-name returns that paragraph's pc, and the raise site transfers there
    /// (ISO §2023:14.9.33.4 GR3); a negative result is "no transfer" (normal completion, RESUME NEXT STATEMENT, or no
    /// qualifying declarative) and falls through. Written ONCE here because every raise site there is — I/O,
    /// CALL, pointer, SEARCH, RAISE, size-error, CONTINUE AFTER — lands the same way, and each site that spelled
    /// it itself spelled the transfer as a capturable <c>break</c> (kb/Work PB405).</summary>
    /// <para>⛔ INSIDE AN OPERAND-EVALUATION STEP (<see cref="InOperandEvaluation"/>) THE SAME CALL UNWINDS
    /// (kb/Work PB892, PB1432): see <see cref="OperandEvaluationResume"/>. Every raise site of such a step — a
    /// function activation's propagation pickup, a §2023:15.4 subscript temporary store's size-error selection, any
    /// raise a sending-value temp's MOVE makes — lands through this one method, so none of them decides the landing
    /// itself and a new raise site inherits the right one.</para>
    /// <para>⛔ THE LANDING RUNS THE AFTER-STATEMENT DEBUGGING SECTIONS the statements around the raise site owe, before it leaves them
    /// (<see cref="OwedBeforeTransfer"/>; X3.23-1985 USE FOR DEBUGGING general rules 5 d and 6 c, kb/Work PB4857): a RESUME AT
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
    /// method invocation, an object-property accessor, a §2023:15.4 subscript temporary store; kb/Work PB892, PB1432).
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

    /// <summary>The program being emitted declares USE procedures (drives the <c>__IoCheck</c> hooks). Set per
    /// unit by the dispatcher emission; cleared by the OO class-unit emission (a class owns no USE
    /// declaratives).</summary>
    public bool UseDecls { get; set; }

    /// <summary>A CONTAINING program has USE … GLOBAL declaratives (ISO §2023:14.9.49.4 GR4b — the child's
    /// <c>__IoCheck</c> walks outward). Set per unit by the program-class emission.</summary>
    public bool OuterGlobalUse { get; set; }

    /// <summary>The qualified name of the containing program's class, whose <c>__RunGlobalUse</c> the outward walk calls through <c>__outer</c>; null for an outermost
    /// program. Set per unit by the program-class emission, with <see cref="OuterGlobalUse"/>.</summary>
    public string? OuterClass { get; set; }

    /// <summary>The reports whose GENERATE / TERMINATE statements in the unit being emitted pass a USE BEFORE
    /// REPORTING selector (ISO §2023:14.9.49.4 GR4 / GR8; kb/Work PB369) — the reports the unit emitted a selector
    /// member for. Written per unit by <c>ReportWriterEmitter.EmitBeforeReportingSelectors</c> before any statement
    /// of the unit is emitted; cleared by the OO class-unit emission.</summary>
    public HashSet<Binding.ReportModel> BeforeReportingSelectors { get; } = new(ReferenceEqualityComparer.Instance);

    /// <summary>The program being emitted has an ACTIVE X3.23-1985 USE FOR DEBUGGING procedure-trigger facility
    /// (WITH DEBUGGING MODE + a procedure-subject, data-name or cd-name debugging declarative; VCR Table 7 row 7.17). Gates the debug
    /// scaffolding — the <c>__dbgItem</c>/<c>__dbgCause</c> fields, the <c>__RunDebug</c> and <c>__RunDebugRef</c> helpers, the per-subject
    /// entry triggers, and the DEBUG-CONTENTS cause assignments threaded through every transfer of control — so a
    /// non-debug program's generated source is byte-identical (the zero-scaffolding invariant). Set per unit by the
    /// dispatcher emission; a class unit owns no debug facility.</summary>
    public bool DebugActive { get; set; }

    /// <summary>True when the program's dispatcher returns an independent segment's ALTERed GO TOs to their initial state on
    /// entry from another segment (§1985:XVI.1.4.3; kb/Work PB5084; CONTROL_FLOW_DESIGN D4): the program has an
    /// independent segment holding an alterable GO TO, which only COBOL-85 can write. Gates the <c>__seg</c> scaffolding,
    /// so every other program's generated source is unchanged. Set per unit by the dispatcher emission
    /// (<see cref="AlterSwitchEmitter.EmitSegmentState"/>).</summary>
    public bool SegmentEntry { get; set; }

    /// <summary>The debug trigger subjects grouped by their pc (empty unless <see cref="DebugActive"/>), a section subject and its first paragraph sharing one:
    /// the dispatch-method emission injects a <c>__RunDebug(...)</c> per subject at the case entry.</summary>
    public ILookup<int, BoundDebugSubject> DebugByPc { get; set; } =
        Enumerable.Empty<BoundDebugSubject>().ToLookup(s => s.SubjectPc);

    /// <summary>A debug subject is a USE procedure (§1985:XV.3.2.4 GR21): each statement then records its line before it runs
    /// (<c>__dbgLine</c>), the DEBUG-LINE of the statement that "causes execution of the USE procedure".</summary>
    public bool DebugUseProcedure { get; set; }

    /// <summary>Emit a DEBUG-CONTENTS cause + DEBUG-LINE assignment at a transfer of control, but ONLY when the
    /// debug facility is active (else nothing — the zero-scaffolding gate). <paramref name="cause"/> is a
    /// <c>DebugCause</c> enumerand name (the emitted file has <c>using WiseOwl.Cobol.Runtime;</c>);
    /// <paramref name="causingLine"/> is the source line of the CAUSING (transferring) statement — the X3.23-1985
    /// DEBUG-LINE (VCR 7.17). A non-positive line is omitted (e.g. START PROGRAM, whose DEBUG-LINE is the subject's
    /// own first statement, applied in __RunDebug).</summary>
    public void EmitDebugCause(CodeWriter w, string cause, int causingLine = 0, PcRange? performed = null)
    {
        if (!DebugActive) return;
        // §1985:XV.3.2.4 GR1: "Automatic execution of a debugging section is not caused by a statement appearing in a debugging section." The
        // causing statement's place is known here, so the transfer says whether a debugging section wrote it (kb/Work PB5292; START PROGRAM is no statement's): the one fact
        // __RunDebug reads, in place of a run-time flag that suppressed every trigger while any debugging section ran.
        w.Line(DebugCauseAssignments(cause, causingLine, performed));
    }

    /// <summary>⛔ THE SAME ASSIGNMENTS AS EMIT-TREE NODES (kb/Work PB6906, the dispatcher's own transfers: a paragraph's fall-through and the first activation's START PROGRAM): the
    /// fields of the program class <paramref name="self"/> that the dispatcher declares (<see cref="DebugCauseField"/> and its siblings), in the order the text writes them. None
    /// when the debug facility is not active, as <see cref="EmitDebugCause"/> writes none.</summary>
    public ImmutableArray<EmitStmt> DebugCauseNodes(EmitBuilder b, ModuleType? self, string cause, int causingLine = 0, PcRange? performed = null)
    {
        if (!DebugActive) return [];
        if (self is null) throw new InvalidOperationException("internal: a debug trigger's cause is recorded in a program class, and this unit stands in none");
        var number = new PrimitiveType(Primitive.Int32);
        EmitStmt Set(string field, EmitType type, object value) =>
            b.Do(b.Store(b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, field, type, false)), b.Constant(type, value)));
        var set = ImmutableArray.CreateBuilder<EmitStmt>();
        set.Add(Set(DebugCauseField, RuntimeRefs.Types.DebugCause, (int)Enum.Parse<DebugCause>(cause)));
        if (causingLine > 0) set.Add(Set(DebugLineField, number, causingLine));
        set.Add(Set(DebugFromField, number, DebugEntryFrom(cause, performed)));
        set.Add(Set(DebugInSectionField, new PrimitiveType(Primitive.Boolean), cause != "StartProgram" && InDebugSection));
        return set.ToImmutable();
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
    /// own arm (GO TO ... DEPENDING's in-range case), where every transfer arm gives <c>__dbgInSection</c> its value with the cause (kb/Work PB5292).</summary>
    public string DebugCauseAssignments(string cause, int causingLine = 0, PcRange? performed = null)
    {
        string inSection = $"__dbgInSection = {(cause != "StartProgram" && InDebugSection ? "true" : "false")};";
        string from = $"__dbgFrom = {DebugEntryFrom(cause, performed)};";
        return causingLine > 0
            ? $"__dbgCause = DebugCause.{cause}; __dbgLine = {causingLine}; {from} {inSection}"
            : $"__dbgCause = DebugCause.{cause}; {from} {inSection}";
    }

    /// <summary>The pc a transfer's section-subject test reads (<c>__dbgFrom</c>): a section subject's debugging section runs "Immediately before each
    /// execution of the named procedure" (§1985:XV.3.2.4 GR3a), which is control reaching the section from outside it, so a transfer is "from" the
    /// paragraph that makes it, and START PROGRAM and a CALL's entry come from no paragraph (-1). A PERFORM or SORT/MERGE procedure that names
    /// only part of the section (<paramref name="performed"/> ends before the section's last pc) executes some of its paragraphs, not the section:
    /// it is "from" its own first pc, inside the section (kb/Work PB5414).</summary>
    private int DebugEntryFrom(string cause, PcRange? performed)
    {
        if (cause == "StartProgram") return NoDebugSource;
        if (performed is { } r && DebugByPc[r.Start].Any(s => s.IsSection && s.SubjectEndPc > r.End)) return r.Start;
        return CurrentPc;
    }

    /// <summary>Whether the statement being emitted lies in a debugging section (§1985:XV.3.2.4 GR1).</summary>
    public bool InDebugSection => DebugSectionRanges.Any(r => CurrentPc >= r.Start && CurrentPc <= r.End);

    /// <summary>The pc ranges of the program's debugging sections (a procedure subject's, a data-name's or a cd-name's), the paragraphs whose own
    /// statements cause no debugging section (§1985:XV.3.2.4 GR1). Empty unless <see cref="DebugActive"/>.</summary>
    public IReadOnlyList<(int Start, int End)> DebugSectionRanges { get; set; } = [];
}

/// <summary>The exception-condition emission state (ISO §2023:14.6.13 / §2023:7.3.25) shared by the EC wrappers, the
/// arithmetic size-error emission, the I/O hooks, CALL propagation, and pointer checks.</summary>
internal sealed class EcState
{
    /// <summary>Group-level: ANY EC feature in use (gates every machinery emission). Restored once per run unit
    /// from the immutable <c>BoundCompilation</c>.</summary>
    public bool Active { get; set; }

    /// <summary>The program class being emitted has F3 declaratives (→ <c>__EcDispatch</c> exists). Set per
    /// unit.</summary>
    public bool UnitHasF3 { get; set; }

    /// <summary>The program class being emitted has an exception-checking (Format-3) PERFORM (§2023:14.9.28) → the funnel
    /// emits <c>__EcPerform</c> (consult the ambient F3-frame stack before the USE dispatch) and the pc-range
    /// handler machinery is installed, EVEN when the unit declares no F3 USE declaratives (the <c>UnitHasF3</c>
    /// gate alone is insufficient — §9.5). Set per unit from <c>EcFeatures.HasF3Perform</c>; false for OO methods
    /// (F3-in-method is loud-rejected). A non-F3 unit emits byte-identical source.</summary>
    public bool UnitHasF3Perform { get; set; }

    /// <summary>… has F4 (EXCEPTION OBJECT) declaratives (→ <c>__EcObjDispatch</c> exists). Set per unit.</summary>
    public bool UnitHasF4 { get; set; }

    /// <summary>The source element being emitted runs with AUTOMATIC PROPAGATION enabled (ISO §2023:7.3.21.4 GR1 — a
    /// <c>&gt;&gt;PROPAGATE ON</c> precedes it; kb/Work PB1119), or null when it does not (GR4's OFF default). Set per
    /// program unit and per METHOD, restored after each; read only by <c>EcEmitter</c>, where the fatal default is
    /// decided (§2023:14.6.13.1.3 GR6) and where an activator disposes of an exception object (§2023:14.6.13.1.5).</summary>
    public AutomaticPropagation? Propagation { get; set; }

    /// <summary>⛔ THE ONE CENSUS OF "AN APPLICABLE CLASS OR INTERFACE … SPECIFIED IN THE RAISING PHRASE OF THE
    /// PROCEDURE DIVISION HEADER" (ISO §2023:14.6.13.1.5 EXIT/GOBACK items 1 and 3; kb/Work PB1121): the C# types an
    /// exception object must be an instance of for the element being emitted — each class entry's own type (a
    /// FACTORY OF entry: the factory type, "the presence or absence of the FACTORY phrase is the same", item 1 a)),
    /// and each interface entry's implementing types (item 1 b)). EVERY element with a header has one, so item 1
    /// (<c>GOBACK … RAISING LAST EXCEPTION</c> of an object status) and item 3 (the activator's automatic propagation
    /// under <c>&gt;&gt;PROPAGATE ON</c>) ask the same list; it used to exist only under PROPAGATE ON, which is how
    /// item 1 went untested. Empty when the header has no RAISING phrase (no object is then applicable). Set per
    /// program unit and per METHOD, saved and restored beside <see cref="Propagation"/>; rendered by
    /// <c>EcEmitter.ObjectApplicableTest</c>.</summary>
    public IReadOnlyList<string> PdRaisingObjectCsTypes { get; set; } = [];

    /// <summary>Build <see cref="PdRaisingObjectCsTypes"/> for an element whose header RAISING phrase's classes and
    /// interfaces the binder resolved to <paramref name="raising"/> (<see cref="Binding.Model.RaisingObject"/>; kb/Work
    /// PB2403).</summary>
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
    /// <c>EcEmitter.EmitChecked</c>'s <c>EnterStatement</c>, which the same <c>CheckingFlags</c> value carries; kb/Work
    /// PB2745) — and not yet re-based by an <c>EcEmitter.EnterCheckingBaseline</c> one (kb/Work PB891). Read only by
    /// <c>EnterCheckingBaseline</c>, so the all-off scope around other source statements is emitted exactly where a
    /// statement's checking state could leak into them, and a statement list no such statement encloses emits
    /// nothing.</summary>
    public bool FlagsStanding { get; set; }

    /// <summary>The size error conditions whose checking is enabled at the statement being emitted (kb/Work PB91,
    /// PB4092): §2023:14.6.13.1.1 raises a condition only "if checking for an exception condition is enabled", which is per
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
    /// the report compose (kb/Work PB4031, PB4092). <c>SizeChecksDriftTests</c> holds the table against the enum and the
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

    /// <summary>True while the report compose renders its CHECKED twin of one of its numeric renders (kb/Work PB4031):
    /// the compose is compiled once, outside every statement, and runs as part of whichever GENERATE or TERMINATE
    /// presents the line, so it is rendered both ways and selects at run time on the presenting statement's EC-SIZE
    /// enablement (<c>ReportWriterEmitter.UnderPresentingChecking</c>, the one writer). Its receiver-less numeric renders
    /// then pass that enablement, read at run time (<c>RuntimeApi.SizeChecksEnabled</c>), to the checked operators
    /// instead of a compile-time <see cref="SizeChecks"/> (kb/Work PB4092).</summary>
    public bool ComposeSizeChecking { get; set; }

    /// <summary>The conditions the arithmetic statement being emitted TAKES (kb/Work PB4092, PB4093) — set with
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
    /// (<c>CallEmitter.LandedForFormal</c>) and the INVOKE lane (<c>OoEmitter</c>'s BY CONTENT arms) — kb/Work
    /// PB640. It lives HERE rather than in either emitter because those two lanes are one rule, and a
    /// per-emitter copy of the enablement test is how they would come to disagree.</summary>
    public bool SizeTruncationChecking => (EnabledChecks & SizeChecks.Truncation) != 0;

    /// <summary>The current <c>__sizeErr</c> flag while emitting a checked arithmetic body (else null) —
    /// statement-scoped scratch set/cleared by the ON SIZE ERROR two-phase wrapper and read by the checked
    /// arithmetic stores (the EC↔arithmetic interlock).</summary>
    public string? SizeErrVar { get; set; }

    /// <summary>The <c>__sizeErr</c> flag for a store that takes the CHECKED LANDING (kb/Work PB4093): <see cref="SizeErrVar"/>
    /// while the statement takes EC-SIZE-TRUNCATION (<see cref="SizeErrChecks"/>), else null - the store is then the
    /// plain one, which keeps the result's low-order digits (§2023:14.6.13.1.3 GR8; docs/CONFORMANCE.md DOC-A.1-70). Before
    /// PB4093 any enabled EC-SIZE name made every store a Try store, so a truncation that was NOT enabled left the
    /// receiver unchanged as if a SIZE ERROR phrase had run.</summary>
    public string? SizeErrLandingVar => (SizeErrChecks & SizeChecks.Truncation) != 0 ? SizeErrVar : null;

    /// <summary>The EC-SIZE names a NO-PHRASE arithmetic statement's size-error catches take (kb/Work PB4092), or null
    /// for a statement with a SIZE ERROR phrase, whose catches take everything (§2023:14.7.5).</summary>
    public IReadOnlyList<string>? SizeErrOnlyNames { get; set; }

    /// <summary>The current EC-SIZE name local while emitting a checked arithmetic body (else null) — the
    /// <c>&gt;&gt;TURN EC-SIZE</c> half of the interlock.</summary>
    public string? SizeErrEcVar { get; set; }

    /// <summary>The statement's outer size-error try while its header still waits for a line of code outside a receiver's own try
    /// (kb/Work PB6821, <see cref="CodeWriter.DeferBlock"/>), else null: a receiver's guarded store suspends it, so a COBOL-85 statement whose
    /// every evaluation sits inside its receivers' tries writes no outer one.</summary>
    public CodeWriter.DeferredBlock? SizeErrOuterTry { get; set; }
}

/// <summary>The inter-program emission state of the unit being emitted (INTERPROGRAM_DESIGN D1–D5).</summary>
internal sealed class CallUnitState
{
    /// <summary>The emitted unit's qualified program path (<see cref="BoundUnit.RegistryKey"/>) — the CALL/CANCEL calling-path
    /// argument (§2023:8.4.6.3). Set per unit; <see cref="NoProgramPath"/> in a method body.</summary>
    public string SelfPath { get; set; } = NoProgramPath;

    /// <summary>The calling path of a CALL or CANCEL written in a METHOD: a method is contained in no program, so
    /// §2023:8.4.6.3 SR3)'s outermost programs are the only ones it can name. No unit's path is empty (an outermost path is
    /// rooted at a non-empty externalized name), so this path names no program. The class name used to stand here,
    /// and it named any program whose path is spelled like it, exposing that program's containees to the method
    /// (kb/Work PB2843). It is not null: a null calling path is an activator outside every program, the host
    /// boundary (DESIGN-external-repository §4.1).</summary>
    public const string NoProgramPath = "";

    /// <summary>The LINKAGE RETURNING item's place (null when none) — the EXIT PROGRAM / GOBACK result store.
    /// Set per unit (methods deliver results via slice-2 RETURNING, never the program ABI).</summary>
    public Place? ReturningPlace { get; set; }

    /// <summary>This unit's PROCEDURE DIVISION USING formals (ISO §2023:14.2.3 GR2), so a CALL site can recognize
    /// an argument that IS a whole formal parameter and forward its ARGUMENT CARRIER rather than a freshly
    /// built one (kb/Work PB165). That recognition is what realizes §2023:8.8.4.8.4 GR1c — "the omitted-argument
    /// condition is true … if the argument corresponding to data-name-1 is itself a formal parameter for which
    /// the omitted-argument condition is true" — and §2023:14.9.4.4 GR12's "except as an argument" exemption: a
    /// rebuilt carrier answers <c>IsNull</c> false, so the next callee saw a PRESENT argument, and a rebuilt
    /// BY CONTENT snapshot READ the omitted formal and raised EC-PROGRAM-ARG-OMITTED where the exemption
    /// applies. ⛔ The recognition is STRUCTURAL (identity against these items), never a <c>__lnk</c> name
    /// match: the name match only ever saw a CARRIER-RESIDENT formal, which is exactly why a GROUP formal —
    /// whose carrier is a copy-in field, not the caller's storage — lost its omission.
    /// Set per unit alongside <see cref="ReturningPlace"/>.</summary>
    public IReadOnlyList<LinkageFormal> Formals { get; set; } = [];

    /// <summary>The formals of the METHOD whose body is being emitted (empty outside a method body) — the method
    /// arm of the same recognition (kb/Work PB757): a method formal forwarded as a CALL or INVOKE argument carries
    /// its omitted-presence flag on, per §2023:8.8.4.8.4 GR1c. Set and cleared by <c>OoEmitter.EmitMethod</c>.</summary>
    public IReadOnlyList<OoFormal> MethodFormals { get; set; } = [];

    /// <summary>⛔ THE AREA A WHOLE FORMAL OF THIS SOURCE ELEMENT OCCUPIES, when <paramref name="p"/> is one (ISO §2023:14.2.3
    /// GR8; kb/Work PB2087, PB2089): the expression a forward of it BY REFERENCE states as its argument's area, so an area
    /// formal of the next activation is laid over the same positions. A program formal: a resident one's kept
    /// <c>ArgumentAreaField</c>, an area one's own pointer. A method formal: a resident one's area PARAMETER, an area
    /// one's own pointer. Null when <paramref name="p"/> is not a whole formal; "null" text when the formal has no area
    /// (a BY VALUE formal, a formal no cell carries).</summary>
    public string? WholeFormalArea(Place p)
    {
        if (p is RefModPlace) return null;
        foreach (var f in Formals)
            if (ReferenceEquals(f.Item, p.Item))
                return f.KeepsArgumentArea ? f.ArgumentAreaField : f.IsArea ? $"{f.CarrierField} as CellPointer" : "null";
        foreach (var f in MethodFormals)
            if (ReferenceEquals(f.Item, p.Item))
                return f is { CarrierResident: true, ByValue: false } ? f.AreaParam : f.IsArea ? $"{f.AreaPointerClrName} as CellPointer" : "null";
        return null;
    }

    /// <summary>⛔ THE ONE "IS THIS ARGUMENT A WHOLE FORMAL PARAMETER?" RECOGNITION, over BOTH activation ABIs
    /// (§2023:8.8.4.8.4 GR1c; kb/Work PB165 program arm, PB757 method arm): the presence fact to carry on, or null
    /// when the place is not a whole formal. A REFERENCE-MODIFIED view is never the formal itself (GR1c speaks
    /// of an argument that "is itself a formal parameter"); identity against the level-01/77 item is the
    /// whole-item test, since a subitem resolves to its own item and a level-01 entry carries no OCCURS.</summary>
    public OmittedProbe? WholeFormalProbe(Place p)
    {
        if (p is RefModPlace) return null;
        foreach (var f in Formals)
            if (ReferenceEquals(f.Item, p.Item)) return f.Probe;
        foreach (var f in MethodFormals)
            if (ReferenceEquals(f.Item, p.Item)) return f.Probe;
        return null;
    }
}

/// <summary>How an element compiled under <c>&gt;&gt;PROPAGATE ON</c> performs the "as if a GOBACK statement with the
/// RAISING LAST EXCEPTION phrase were executed" of ISO §2023:14.6.13.1.3 GR6 / §2023:14.6.13.1.5 (kb/Work PB1119).</summary>
/// <param name="InMethod">The element is a METHOD: GOBACK returns through <c>MethodReturn</c> and there is always an
/// activator. Otherwise a program or function: <c>ProgramReturn</c>, and only while <c>__asCalled</c> — §2023:7.3.21.1
/// propagates "to the activating runtime element", and a run unit's main program has none (§2023:14.9.18.4 GR3 makes
/// its GOBACK a STOP that ignores RAISING), so there the §2023:14.6.13.1.3 GR7 termination stands.</param>
internal sealed record AutomaticPropagation(bool InMethod)
{
    /// <summary>The element's automatic propagation, or null when it is OFF. The exception-OBJECT half of the
    /// §2023:14.6.13.1.5 disposition tests the element's header census, <see cref="EcState.PdRaisingObjectCsTypes"/>,
    /// which every element has whether or not it is under PROPAGATE ON.</summary>
    public static AutomaticPropagation? Of(bool on, bool inMethod) => on ? new(inMethod) : null;
}
