// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

// ── Statements ─────────────────────────────────────────────────────────────────────────────────────────────────

/// <summary>A bound statement.</summary>
[BoundNode]
public closed record BoundStatement
{
    /// <summary>True when this node is not a statement the programmer wrote but a step of EVALUATING AN OPERAND of
    /// one — every pre-op drained from <c>ProcedureBindState.PendingPreOps</c> (a user-function activation, an inline method
    /// invocation, a D18 function-bearing subscript's §2023:15.4 temporary store, a sending-value temp) and every
    /// object-property accessor lowered around a statement. Wherever the step runs —
    /// hoisted before the statement, or inside a per-evaluation window's lambda — a condition it raises or
    /// propagates belongs to the statement it was written in: ISO §2023:14.9.33.4 GR2a.1) ("the one in which the
    /// exception condition was raised") and 2. ("for an inline invocation or a function invocation, … the statement
    /// in which the inline invocation or function invocation was specified"), and NOTE 1 ("If an exception condition
    /// was raised during the evaluation of 'a', transfer would be after the END-IF"). So its RESUME landing never
    /// falls back into that statement and never writes a <c>goto</c> (which a lambda cannot hold): the statement
    /// emitter opens <c>DispatchState.OperandEvaluation</c> around it, and the ONE landing
    /// (<c>DispatchState.ResumeLandingNode</c>) unwinds to the carrying statement's <see cref="BoundActivationSite"/>.
    /// Set at exactly two places — <c>OperandEvaluationWindow.DrainPending</c> and <c>PropertyAccessBinder.OoWrapPropertyOps</c> — never by a
    /// construction site remembering to.</summary>
    public bool OperandEvaluation { get; init; }

    /// <summary>⛔ TRUE WHEN THIS OPERAND-EVALUATION STEP BELONGS TO AN ARGUMENT OF A FUNCTION-IDENTIFIER OR OF AN INLINE METHOD INVOCATION (or to the object the method is
    /// invoked on). A condition it raises means that the element is not activated: "If an exception condition exists, no function is activated"
    /// (ISO §2023:8.4.3.2.4 GR6a; §2014:8.4.2.2.3 GR6a; §2002:8.4.2.2.3 GR5a), "no method is invoked" (§2023:14.9.23.4 GR7a by §2023:8.4.3.4.4 GR1). The identifier then
    /// references no value, and the statement it is written in ends (determination D-FUNCTION-NOT-ACTIVATED). Set by
    /// <c>OperandEvaluationWindow.MarkArgumentSteps</c> alone, when the argument list is bound.</summary>
    public bool ArgumentEvaluation { get; init; }

    /// <summary>⛔ WHERE THE STATEMENT IS WRITTEN — ON EVERY STATEMENT NODE, STAMPED BY THE ONE FUNNEL. A rule asked AFTER binding, from the bound tree (every gate of
    /// <c>VersionConformancePass</c>'s bound-tree arm: the SORT/MERGE/COMMIT/ROLLBACK placement rules, the SET and MOVE
    /// edition gates), has no parse tree to read a position off, and a bound node carries no span, so the position is a
    /// property of the base node, set once by <c>StatementBinder.BindStatement</c> — the one place every statement the
    /// grammar accepted passes through, which already positions the diagnostic cursor — so a NEW
    /// statement node, and a NEW gate over one, inherits it by construction. Unset for a node the binder synthesised
    /// (an implicit-series member, a pre-op, a wrapper): the walker that reads it leaves the enclosing statement's
    /// position standing (<c>DiagnosticCursorExtensions.At</c>).</summary>
    public WiseOwl.Cobol.Editions.DiagnosticCursor At { get; internal set; }

    /// <summary>⛔ WHERE THE STATEMENT IS WRITTEN IN THE FILE THE USER EDITS (DESIGN-listing.md section 6.9): the span every backend places
    /// the statement's sequence point at. Stamped by <c>StatementBinder.BindStatement</c> on the node it returns for a statement the
    /// programmer wrote (the outermost node: a checked wrapper, a debug trigger, an implicit series), so the backend maps the statement's
    /// code once, there. Null for a node the binder synthesised (its code is part of the statement that encloses it) and for a statement
    /// of a skeleton read from the repository, whose text is no file of this compilation.</summary>
    public StatementSpan? Span { get; internal set; }

    /// <summary>The user's source line of this statement - the X3.23-1985 DEBUG-LINE of a debugging section that "the statement
    /// ... causes" to run (§1985:XV.3.2.4 GR21 a, a USE procedure the statement executes), stamped by
    /// <c>StatementBinder.BindStatement</c> only in a program with a debug subject in the declaratives portion (a USE procedure);
    /// 0 otherwise, and for a node the binder synthesised.</summary>
    public int DebugLine { get; internal set; }

    /// <summary>⛔ WHETHER THE STATEMENT IS EVALUATED BY NATIVE ARITHMETIC UNDER ARITHMETIC IS STANDARD: true when
    /// it performs an operation of its own and every one has an operand of usage binary-char … float-extended (§2002:8.8.1.3,
    /// §2014:8.8.1.3; <c>NativeArithmeticOperations.StatementUsesNativeArithmetic</c>), false otherwise, each operation then
    /// carrying its own decision (<see cref="BoundExpr.NativeArithmeticOperation"/>); null when
    /// the source element's arithmetic is not STANDARD, and for a node the binder synthesised, which inherits the statement
    /// that encloses it. Stamped by <c>StatementBinder.BindStatement</c> on the outermost node, which bound the statement under
    /// the same decision; <c>StatementEmitter.EmitStatement</c> pushes it so the renderers read the arithmetic in force.</summary>
    public bool? NativeArithmeticOperation { get; internal set; }
}

/// <summary>⛔ A DEFERRAL, AND NOTHING ELSE: a statement whose construct WiseOwl COBOL HAS NOT BUILT. The backend
/// emits a loud runtime guard (§1.4) and <see cref="StatementBinder.BindStatement"/> reports COBOL1756 at
/// compile time, so the gap is visible before the program is run.
/// <para>⛔ IT IS NOT THE CARRIER FOR AN ILL-FORMED OPERAND OR AN ILLEGAL PLACEMENT. The emitter could not tell
/// those from a gap, so a violated syntax rule would reach the programmer as
/// a claim that THE COMPILER is incomplete when in fact THE SOURCE is wrong — at run time, and on an
/// unexecuted path not at all. A statement whose operand or position the standard forbids reports its own
/// diagnostic (<see cref="Editions.Diagnostics.DiagnosticCatalog.StatementOperandRule"/> or the rule's own
/// descriptor, per ISO §2023:4.2.2 ¶2's compile-time mechanism) and binds to <see cref="BoundRejected"/>; it does NOT
/// come here. If you are about to construct one of these while holding a §/SR citation for why the SOURCE is
/// wrong, that citation is telling you this is the wrong node — build a <see cref="BoundRejected"/> instead. A
/// deferral's message never carries the vocabulary of a violated rule (a syntax-rule number, "shall", "extension",
/// "general format").
/// <para>An operand the reference resolver could not bind is the one case a SITE cannot classify — the null means
/// "reported" (an undefined name, a subscript on a non-table) or "a shape the resolver has not built" — so the
/// funnel classifies it: a <c>BoundUnsupported</c> from a statement whose bind already drew an error is a
/// refused statement and announces nothing.</para></summary>
public sealed record BoundUnsupported(string Feature) : BoundStatement;

/// <summary>⛔ A STATEMENT WHOSE MEANING IS EACH EXPANSION'S (OO deep-dive D12 determination 6). A
/// parameterized class definition that nothing expands binds its method bodies as itself, so every rule of their text is
/// asked; but a statement that reaches a method or property THROUGH a parameter-name — an INVOKE whose receiver is a
/// formal-typed reference or a formal class-name, SELF or SUPER whose search runs into a formal superclass, an inline
/// invocation or an object property of a formal-typed object — selects a method (or a property's description) only once
/// the actual is substituted (ISO §2023:9.3.8.2.4), and every expansion re-binds it with that actual. Its operands were bound
/// for their own rules before the site deferred (<see cref="Binding.EditionContext.NoteExpansionDeferred"/>); this node
/// is what <c>StatementBinder.BindStatement</c> keeps in its place. Never emitted: no pass that produces code reads a
/// skeleton's bound tree (<c>OoDriver.SkeletonClasses</c>). <paramref name="Construct"/> names what waits.
/// <paramref name="Bound"/> is what the verb binder built for the statement, KEPT so the generated
/// <c>StatementChildren</c> walk reaches the statements nested in it: an IF whose condition reads through a
/// formal defers, but its branches are the same in every expansion, so the edition pass asks their gates in the
/// skeleton. Null when the site IS the deferral and built nothing else (an INVOKE or SET through a formal).</summary>
public sealed record BoundDeferredToExpansion(string Construct, BoundStatement? Bound = null) : BoundStatement;

/// <summary>⛔ A REFUSAL, AND NOTHING ELSE: a statement the SOURCE got wrong — written in a shape no
/// general format prints, or with an operand its syntax rules exclude. It is the other half of the split with
/// <see cref="BoundUnsupported"/>: an ungrammatical statement and an unbuilt feature must not
/// compile to the same COBOL1756 warning and the same run-time abort.
/// <para>The WRONG USE IS UNREPRESENTABLE: the constructor is private and <see cref="Report"/> is the only way to
/// obtain one, and it records the error (ISO §2023:4.2.2 ¶2's compile-time indication) before it returns — so a refusal
/// can never be silent, and since any error fails the compile before code generation, a refusal can never be
/// compiled into a program either (<c>StatementEmitter</c> throws if one ever arrives).</para></summary>
public sealed record BoundRejected : BoundStatement
{
    /// <summary>The COBOL#### code the refusal was reported under — always an error; null when a CALLEE reported it
    /// (<see cref="Reported"/>).</summary>
    public string? Code { get; }

    private BoundRejected(string? code) => Code = code;

    /// <summary>For a refused SORT or MERGE whose sort-merge file was resolved: the file and the INPUT/OUTPUT PROCEDURE ranges the refusal
    /// left. The refused statement is never a <see cref="BoundSort"/>/<see cref="BoundMerge"/>, so the placement of
    /// a RELEASE or RETURN written in those ranges cannot be judged against it; one written elsewhere still can.</summary>
    public RefusedSortMerge? RefusedSortMerge { get; private init; }

    /// <summary>This refusal, marked as the refusal of a SORT or MERGE statement.</summary>
    public BoundRejected RefusingSortMerge(RefusedSortMerge refused) => this with { RefusedSortMerge = refused };

    /// <summary>A refusal whose diagnostic a CALLEE already reported — a file-name or procedure-name resolution, an
    /// operand screen, a placement rule (a bare <c>return new BoundNop();</c> after such a
    /// call would leave nothing to check that the callee had in fact reported). The refusal is put on the ledger, and the
    /// one statement funnel fails the compile with COBOL2362 if the statement drew no error.
    /// <para>⛔ NOT for a null from the reference resolver: that null is either reported or a shape WiseOwl COBOL has not
    /// built, and only the funnel can tell which — bind a <see cref="BoundUnsupported"/> there.</para></summary>
    public static BoundRejected Reported(EditionContext edition)
    {
        edition.NoteRefusal(Editions.Diagnostics.DiagnosticCatalog.UnreportedRefusal, "a statement");
        return new BoundRejected((string?)null);
    }

    /// <summary>⛔ A STATEMENT WHOSE MEANING RESTS ON A CLAUSE ALREADY REFUSED WHERE IT IS WRITTEN: a START or READ
    /// whose KEY operand is judged against a file control entry key clause (<see cref="FileModel.RelativeKeyRefused"/>,
    /// <see cref="FileModel.RecordKeyClauseRefused"/>) that the entry's own resolution or syntax rules refused and reported, or a SORT
    /// or MERGE whose COLLATING SEQUENCE phrase names an alphabet whose ALPHABET clause was refused. The
    /// statement has no meaning and no rule of its own to report: a second verdict about the refused operand, at the statement,
    /// would be a cascade of the first. The refusal is reported at the clause, outside this statement, so it is not put on the
    /// per-statement ledger (the funnel would read COBOL2362 for a statement that rightly drew no error of its own); the
    /// compile-wide backstop stands: with no error recorded when the group is bound the compile is failed under COBOL2362
    /// (<see cref="EditionContext.NoteRestsOnRefusedClause"/>).</summary>
    public static BoundRejected OnRefusedClause(EditionContext edition)
    {
        edition.NoteRestsOnRefusedClause();
        return new BoundRejected((string?)null);
    }

    /// <summary>Report <paramref name="message"/> under <paramref name="rule"/> and return the refusal node. A
    /// warning-severity descriptor is a programming error: a refusal that does not fail the compile would reach
    /// code generation with no meaning to emit.</summary>
    public static BoundRejected Report(EditionContext edition, Editions.Diagnostics.DiagnosticDescriptor rule,
        string message)
    {
        if (rule.Severity != Editions.Diagnostics.DiagnosticSeverity.Error)
            throw new InvalidOperationException(
                $"BoundRejected needs an error-severity descriptor; {rule.Code} is {rule.Severity} (kb/Work PB909).");
        edition.Error(rule, message);
        return new BoundRejected(rule.Code);
    }

    /// <summary>The same for the message an arm states, with the site's <paramref name="values"/>.</summary>
    public static BoundRejected Report(EditionContext edition, Editions.Diagnostics.DiagnosticArm arm, params ReadOnlySpan<object?> values) =>
        Report(edition, arm.Descriptor, arm.Render(edition.Edition, values));
}

/// <summary>A no-op statement: bare <c>EXIT</c>, <c>CONTINUE</c>, or <c>EXIT PROGRAM</c> in the main program.</summary>
public sealed record BoundNop : BoundStatement;

/// <summary>A fixed pre/main/post statement group emitted in order — the carrier for bind-time desugars
/// that wrap ONE source statement in synthesized neighbors (first client: object-property references,
/// ISO §2023:8.4.3.9.4 GR1–GR3 — the pre-GET / statement / post-SET triple over a compiler temp; deep-dive
/// D-P2). NOT a control-flow construct: no pc identity of its own, both backends render the children
/// consecutively; a child that transfers control (GO TO/EXIT) behaves exactly as if written in line.
/// <para><paramref name="RepeatsPhraseOperands"/> marks a sequence whose steps are COPIES of the pre-ops a conditional phrase's own
/// per-evaluation window runs again when the phrase is evaluated (a dynamic SEARCH's scan-bound prelude): the program
/// wrote their operands in that phrase, so they are the phrase's references and never the statement's (X3.23-1985 USE FOR DEBUGGING
/// general rules 5 and 6: "If identifier-1 is specified in a phrase that is not executed or evaluated, the associated debugging section
/// is not executed").</para>
/// <para><paramref name="OwnScope"/> marks a sequence whose steps the element runs at another point too: the operand of a multi-operand statement that every
/// implicit statement evaluates for itself (<c>StatementBinder.ImplicitStatement</c>). The steps are one bound instance, so a local one of them
/// declares (<see cref="BoundIdentify"/>, a function activation's own identification) is declared at each point; the sequence is the scope of its declarations.</para></summary>
public sealed record BoundSequence(IReadOnlyList<BoundStatement> Steps, bool RepeatsPhraseOperands = false, bool OwnScope = false) : BoundStatement, IBoundStatementLayer
{
    /// <inheritdoc/>
    public IEnumerable<BoundStatement> Layered() => Steps;

    /// <inheritdoc/>
    public BoundStatement MapLayered(Func<BoundStatement, BoundStatement> map) => this with { Steps = [.. Steps.Select(map)] };
}

/// <summary>⛔ ONE WRITTEN STATEMENT THAT *IS* N SEPARATE STATEMENTS — the multi-operand rule the standard states
/// SEVEN times, once per verb, in identical words: CLOSE (ISO §2023:14.9.6.4 GR10), FREE (§2023:14.9.15.4 GR2), INITIALIZE
/// (§2023:14.9.20.4 GR3), INITIATE (§2023:14.9.21.4 GR5), OPEN (§2023:14.9.27.4 GR20), TERMINATE (§2023:14.9.46.4 GR4) and VALIDATE
/// (§2023:14.9.50.4 GR3) each read "the result of executing this … statement is the same as if a separate … statement
/// had been written for each … in the same order as specified", and each then adds the sentence THIS NODE EXISTS
/// FOR: "If an implicit … statement results in the execution of a declarative procedure that executes a RESUME
/// statement with the NEXT STATEMENT phrase, processing resumes at the next implicit … statement, if any."
/// <para>That second sentence is what §2023:14.9.33.4 GR2a leaves room for — "the implicit CONTINUE statement
/// immediately follows the end of the statement that was executing when control was transferred to the exception
/// processing procedure UNLESS GENERAL RULES ASSOCIATED WITH THE APPLICABLE STATEMENT SPECIFY OTHERWISE" — so a
/// multi-operand verb's resumption point is a PER-OPERAND boundary, never the end of the written statement. The
/// compiler's resume protocol addresses STATEMENT SITES (a declarative's <c>-2</c> action falls out of the
/// statement's own EC guard, EcEmitter's dispatch-result protocol), so the boundary exists exactly when each
/// operand owns a site — and this node is that and nothing else. <c>EcNameSetBinder.EcWrap</c> DISTRIBUTES the
/// <see cref="BoundEcChecked"/> wrapper over <paramref name="Members"/>, which is what makes each member a site
/// the <c>-2</c> action lands AFTER rather than past the whole verb (a declarative that resumes
/// NEXT STATEMENT out of the FIRST identifier-1 of <c>INITIALIZE A B</c> must still run B).</para>
/// <para>⛔ A ONE-OPERAND STATEMENT NEVER BUILDS ONE — <see cref="Of"/> returns the lone member. Every one of the
/// seven rules is conditioned on "more than one", and the zero-scaffolding invariant (design SSOT §18.16) holds:
/// with EC checking OFF no wrapper is built at all, so the series emits its members consecutively and the text is
/// byte-identical to the former flat run (with no wrapper there is no <c>-2</c> to land).</para>
/// <para>NOT a <see cref="BoundSequence"/>, and the difference is the whole point: a sequence is ONE statement
/// made of steps — a desugar's hoisted pre-ops belong to the statement they decorate, and a RESUME out of one
/// abandons the whole thing — while a series is N statements. <see cref="Rewrap"/> is how a desugar wrap keeps
/// the series outermost.</para></summary>
public sealed record BoundImplicitSeries(IReadOnlyList<BoundStatement> Members) : BoundStatement, IBoundStatementLayer
{
    /// <inheritdoc/>
    public IEnumerable<BoundStatement> Layered() => Members;

    /// <inheritdoc/>
    public BoundStatement MapLayered(Func<BoundStatement, BoundStatement> map) => this with { Members = [.. Members.Select(map)] };

    /// <summary>The ONE constructor a multi-operand verb binder calls: the series when the standard's "more than
    /// one" premise holds, the bare member otherwise (and an empty series for the operand-less recovery shapes a
    /// screen may leave behind, which emits nothing).</summary>
    public static BoundStatement Of(IReadOnlyList<BoundStatement> members) =>
        members.Count == 1 ? members[0] : new BoundImplicitSeries(members);

    /// <summary>Apply a bind-time desugar wrap (the UDF activation hoist, the OO property pre-op triple) of an operand no implicit statement owns
    /// (one that owns its operands is bound through <c>StatementBinder.ImplicitStatement</c>) to a statement that may be a series, keeping the SERIES OUTERMOST so <c>EcWrap</c> still sees it. The wrap lands
    /// on the FIRST implicit statement, which is where the hoisted operands are evaluated and therefore which
    /// implicit statement they belong to; wrapping the series itself would put the boundary back inside a single
    /// site and silently skip the later operands for exactly the statements that carry a function-identifier or
    /// a property reference. Returns <paramref name="node"/> untouched when the wrap was a no-op.</summary>
    public static BoundStatement Rewrap(BoundStatement node, Func<BoundStatement, BoundStatement> wrap)
    {
        if (node is not BoundImplicitSeries ser || ser.Members.Count == 0) return wrap(node);
        var first = wrap(ser.Members[0]);
        return ReferenceEquals(first, ser.Members[0]) ? ser : new BoundImplicitSeries([first, .. ser.Members.Skip(1)]);
    }
}
