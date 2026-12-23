// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>The statements that end or transfer control, one entry each: STOP (RUN or literal), CONTINUE, GO TO (plain,
/// DEPENDING, and the ALTER subsystem's delegations), EXIT (paragraph / perform / program / section / method / function) and
/// IF. The PERFORM statement is <see cref="PerformBinder"/>'s and the termination status of STOP RUN and GOBACK is
/// <see cref="TerminationStatusBinder"/>'s; <c>StatementBinder</c> composes all three (DESIGN-architecture-review §8.3 (14)).</summary>
internal sealed class ControlFlowBinder(BinderContext ctx, StatementBinder host)
{
    public BoundStatement BindStop(Core.StopStatementContext stop)
    {
        // STOP RUN … WITH STATUS (§2023:14.9.42) is a COBOL-2002 introduction; the edition gate (StopRunStatus2002)
        // lives in the post-bind VersionConformancePass (Step 14d), reading the PARSE tree (ctx.statusPhrase()).
        // The status VALUE → process-exit-code wiring is decoded here into BoundStop.Status (§2023:14.9.42.4 GR5).
        // §2023:8.8.3.3 GR3: a concatenation expression stands anywhere a literal of its class may — fold a
        // STOP literal-1 concat to the equivalent single literal before decoding (GetText on the whole
        // literal context would glue the operands and mis-decode).
        if (stop.cobolWord() is { } word) return BindStopWord(word);
        if (stop.literal() is not { } slit) return new BoundStop(host.TerminationStatus.BindTerminationStatus(stop.statusPhrase()));
        ScreenStopLiteral(slit);
        var nn = slit.nonNumericLiteral();
        return new BoundStopLiteral(nn?.concatenationExpression() is { } ce
            ? ConcatFolder.Fold(ce, ctx.Edition, ctx.Data.LiteralEnv).Value
            // A keyword figurative constant is communicated as the value it represents (§1985:IV.4.2.2.2.3: SPACE
            // "Represents one or more of the character space from the computer's character set"), one character as in
            // DISPLAY, never as its spelling (STOP SPACE does not display the word SPACE).
            : nn?.figurativeConstant() is { } fig
              && ConcatFolder.FigurativeChar(fig, PicCategory.Alphanumeric, ctx.Data.LiteralEnv) is { } c
                ? c.ToString()
                : CobolLiteral.Decode(slit.GetText()));
    }

    /// <summary>STOP literal-1 written as a WORD: a symbolic-character is a figurative constant
    /// (§1985:IV.4.2.2.2.3 GR7), which by §1985:IV.4.2.2.2.3 p4 "may be used whenever 'literal' appears in a format", and "if a figurative
    /// constant ... appears in a DISPLAY, STOP, STRING, or UNSTRING statement, the length of the string is one character"
    /// (GRL2.2), so STOP STAR communicates the one character STAR names (§1985:VI.6.24.4 GR4). A word that names no
    /// symbolic-character is no literal at all and is refused by name (COBOL7558) where STOP literal exists; from 2002 the
    /// statement is removed and the edition gate's COBOL0902 is the whole answer.</summary>
    private BoundStatement BindStopWord(Core.CobolWordContext word)
    {
        string written = word.GetText();
        // The ONE resolution of a literal-alias word (ExpressionBinder.LiteralAliasOf); a constant-name is a
        // COBOL-2002 entry, so at COBOL-85 only the symbolic-character half can answer.
        if (host.Expr.LiteralAliasOf(word) is { Symbolic: { } sym }) return new BoundStopLiteral(sym.Value);
        // From 2002 the statement itself is removed: the edition gate's COBOL0902 refuses it, whatever the word names.
        if (!ConstructRegistry.IsAvailable(ctx.Edition.Edition, Constructs.StopLiteralRemoved2002))
            return new BoundStopLiteral(written);
        using var _ = ctx.Edition.At(word);
        return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.StopLiteralWordNotLiteral,
            $"STOP {written}: '{written}' names no symbolic-character, so it is no literal-1 — STOP is followed by RUN or by a "
            + "literal, and the only word that stands for a literal at COBOL-85 is a symbolic-character, a figurative "
            + "constant (§1985:IV.4.2.2.2.3 GR7, GRL2.3)");
    }

    /// <summary>The two X3.23-1985 rules on the STOP statement's literal-1: §1985:VI.6.24.3 SR1 "Literal-1
    /// must not be a figurative constant that begins with the word ALL." and SR3 "If literal-1 is numeric, then it must be
    /// an unsigned integer." STOP literal is COBOL-85's alone (removed by ISO/IEC 1989:2002, row
    /// <c>stop-literal-removed-2002</c>), so the rules are asked only where the statement exists; a later edition's
    /// COBOL0902 is the whole answer there.</summary>
    private void ScreenStopLiteral(Core.LiteralContext slit)
    {
        if (!ConstructRegistry.IsAvailable(ctx.Edition.Edition, Constructs.StopLiteralRemoved2002)) return;
        string? broken = slit.nonNumericLiteral()?.figurativeConstant()?.ALL() is not null
            ? "SR1: \"Literal-1 must not be a figurative constant that begins with the word ALL.\""
            : slit.numericLiteral() is { } num && !Cobol85OperandForms.IsUnsignedIntegerLiteral(num.signedNumericLiteral())
                ? "SR3: \"If literal-1 is numeric, then it must be an unsigned integer.\""
                : null;
        if (broken is null) return;
        using var _ = ctx.Edition.At(slit);
        ctx.Edition.Error(DiagnosticCatalog.StopLiteralOperand,
            $"STOP {WrittenSource.Of(slit)}: the literal breaks §1985:VI.6.24.3 {broken}");
    }

    /// <summary>CONTINUE [AFTER arithmetic-expression-1 SECONDS] (ISO §2023:14.9.9). Plain CONTINUE is a 1985-continuous
    /// no-op (<see cref="BoundNop"/>). That is §2023:14.9.9.3 SR2 ("processed as if an AFTER phrase were specified with
    /// arithmetic-expression-1 specified as zero") resolved at bind: by §2023:14.9.9.4 GR1 a zero interval suspends
    /// nothing and is not less than zero, so it can never set EC-CONTINUE-LESS-THAN-ZERO, and the AFTER-0 reading
    /// leaves no observable trace for the node to carry. The equivalence is MEASURED, not assumed:
    /// <c>conformance:cases/14.9.9-CONTINUE/pb241_continue_bare_equals_after_zero</c> runs both spellings under checking ON WITH
    /// LOCATION and compares their EXCEPTION-STATUS / -STATEMENT / -LOCATION triples, so giving
    /// <see cref="BoundNop"/> anything observable fails it. The AFTER … SECONDS timed-pause phrase (COBOL-2023, introduction-gated on the
    /// phrase by the VersionConformancePass) binds to a <see cref="BoundContinueAfter"/>. Whether
    /// EC-CONTINUE-LESS-THAN-ZERO checking is enabled at this statement is captured from the TurnState NOW (a bound
    /// node carries no parse line), so the runtime raises the nonfatal exception (GR1b) only under CHECKING ON.</summary>
    public BoundStatement BindContinue(Core.ContinueStatementContext cont)
    {
        if (cont.arithmeticExpression() is not { } secs) return new BoundNop();   // no-op: plain CONTINUE (§2023:14.9.9)
        bool checkLtz = ctx.EcState.Turn.Enabled("EC-CONTINUE-LESS-THAN-ZERO", null, cont.Start.Line);
        var interval = host.Expr.BindExpr(secs);
        if (ConstructRegistry.IsAvailable(ctx.Edition.Edition, Constructs.ContinueAfter2023) && IsFinerThanAMillisecond(interval))
            using (ctx.Edition.At(secs)) ctx.Edition.Declined(DiagnosticCatalog.ContinueIntervalPrecision);
        return new BoundContinueAfter(interval, checkLtz);
    }

    /// <summary>True for an interval written as a numeric literal with a nonzero digit after the last fraction digit a suspension has
    /// (<see cref="CobolTiming.FractionDigits"/>). §2023:A.3 item 8 makes the precision processor-dependent and §2023:4.2.6 asks for a warning
    /// where its use is syntactically detectable, which a literal's is; what a data item or a computed interval holds is known only at run time.</summary>
    private static bool IsFinerThanAMillisecond(BoundExpr interval) =>
        interval is BoundNumLiteral { FunctionValue: false } literal
        && NumericLiteral.TryParseExact(literal.Text, out var significand, out int exponent)
        && new CobolDec(significand, exponent + CobolTiming.FractionDigits).HasFraction;

    /// <summary>Bind a GO TO statement — ONE ARM PER PRINTED GENERAL FORMAT (ISO §2023:14.9.17.2).
    /// <para>⛔ The format is not reconstructed here from optional children: <c>goToStatement</c> carries
    /// one grammar alternative per printed format, so <see cref="GoToFormats.Of"/> is TOTAL and the switch below
    /// has no fall-through arm to catch the complement. Tests such as
    /// <c>dataReference() is not null &amp;&amp; names.Length >= 1</c> and <c>names.Length == 0</c> would leave
    /// "everything else" — <c>GO TO A B.</c> among it — dropping into the Format-1 arm, where
    /// <c>names[0]</c> would be bound and the remaining procedure-names discarded in silence.</para></summary>
    public BoundStatement BindGoTo(Core.GoToStatementContext g)
    {
        var names = g.procedureName();
        switch (GoToFormats.Of(g))
        {
            case GoToFormat.Depending:              // GO TO p1 p2 … DEPENDING ON identifier-1
                var targets = new List<int>();
                bool resolved = true;
                foreach (var n in names)
                {
                    // A section target transfers to its first paragraph (ISO §2023:14.9.17.4 GR1). An unresolvable
                    // procedure-name is REPORTED by the ONE operand resolution — GO TO states no
                    // syntax rule of its own about procedure-name-1, so §2023:8.4.2.1 alone decides. EVERY name in the
                    // series is screened: `GO TO A B C DEPENDING` with two bad names draws two diagnostics, not the
                    // first one only (the CheckCorrespondingGroupOperand discipline — a short-circuit hides the rest).
                    if (ctx.Table.ResolveProcedureOperand(n, "GO TO DEPENDING") is { } proc) targets.Add(proc.Range.Start);
                    else resolved = false;
                }
                // §2023:14.9.17.3 SR1 — identifier-1 is a class-closed position: screened through the
                // ONE operand-class screen, BOTH halves of the rule at once (numeric elementary AND integer). A
                // PIC 9V9 selector would otherwise be truncated by the emitter and silently select procedure-name-2.
                // identifier-1 is any identifier format the grammar's sending slot admits: a
                // function-identifier's temporary item (§2023:8.4.3.2.4 GR1) is classed by its result by the same screen.
                var (selector, written) =
                    g.functionCall() is { } fc ? (host.Intrinsic.IntrinsicOperand(fc), (Antlr4.Runtime.ParserRuleContext)fc)
                    : g.inlineMethodInvocation() is { } imi ? (host.Oo.OoInlineInvocationOperand(imi), imi)
                    : (host.Expr.FieldOperand(g.dataReference()), g.dataReference());
                bool admitted = OperandClassScreen.Screen(ctx.Edition, OperandPositions.GoToDependingSelector,
                    selector, WrittenSource.Of(written));
                return resolved && admitted
                    ? new BoundGoToDepending(selector, targets, ctx.SourceLine(g))
                    : BoundRejected.Reported(ctx.Edition);

            case GoToFormat.Unconditional:          // GO TO procedure-name-1
                return ctx.Table.ResolveProcedureOperand(names[0], "GO TO") is not { } target
                    ? BoundRejected.Reported(ctx.Edition)
                    // alterable when the owning paragraph is an ALTER target, else a plain GO TO
                    : host.Alter.AlterGoTo(g, target.Range.Start);

            default:                                // the 85-only target-less GO TO (ALTER subsystem)
                return host.Alter.AlterBindBareGoTo(g);
        }
    }

    /// <summary>The EXIT statement's own name for a source element kind, for the SR7 diagnostic — the standard's
    /// noun phrases from ISO §2023:14.2.2 SR10, so the programmer is told which of the five elements this is.</summary>
    private static string ElementNoun(SourceElementKind kind) => kind switch
    {
        SourceElementKind.FunctionDefinition => "a function definition",
        SourceElementKind.FunctionPrototype => "a function prototype definition",
        SourceElementKind.MethodDefinition => "a method definition",
        SourceElementKind.ProgramPrototype => "a program prototype definition",
        _ => "a program definition",
    };

    /// <summary>Bind an EXIT statement (ISO §2023:14.9.14), including EVERY placement syntax rule §2023:14.9.14.3 states
    /// for it — each asked of the ONE bind-position probe <c>ctx.Enclosing</c>, never of a
    /// per-format predicate re-derived here:
    /// <list type="bullet">
    ///   <item><b>SR7</b> "An EXIT PROGRAM statement may be specified only in a program procedure division" —
    ///         <c>Enclosing.InProgramProcedureDivision</c>. It is not the single test <c>host.InMethod</c>,
    ///         which would refuse ONE of the four non-program source elements §2023:14.2.2 SR10 names and accept a FUNCTION
    ///         definition's EXIT PROGRAM AND hand it the program-activation machinery.</item>
    ///   <item><b>SR8</b> "The EXIT PERFORM statement may be specified only in an inline or exception-checking
    ///         PERFORM statement. The CYCLE phrase shall not be specified within an exception-checking PERFORM
    ///         statement." — BOTH sentences, <c>Enclosing.InPerform</c> and
    ///         <c>Enclosing.InExceptionCheckingPerform</c>. Sentence 1 must be enforced: an accepted
    ///         statement would not quietly do nothing, because the emitter's F3Region.None arm writes a bare C# <c>break;</c>
    ///         into the pc dispatcher's <c>switch (__pc)</c> without advancing <c>__pc</c>, so the paragraph would run
    ///         forever. Sentence 2 is asked here too, not by a parse-subtree walk owned by the Format-3 PERFORM binder —
    ///         one question, answered in one place.</item>
    ///   <item><b>SR9</b> "The EXIT statement with the SECTION phrase may be specified only in a section" —
    ///         <c>ctx.CurrentSection</c>, the bind position's section (kept: it is the same probe's data, and the
    ///         bound node needs the section's end pc anyway).</item>
    ///   <item><b>SR10</b> "… with the PARAGRAPH phrase may be specified only in a paragraph" — ⛔ NOT A CHECK,
    ///         AND THE ABSENCE IS THE IMPLEMENTATION. §2023:14.4.3 defines a paragraph as "a paragraph-name followed
    ///         by a separator period and by zero, one, or more successive sentences OR, IF THE PARAGRAPH-NAME IS
    ///         OMITTED, one or more successive sentences following the procedure division header or a section
    ///         header", so EVERY sentence of a procedure division is in a paragraph and SR10 admits no violating
    ///         program. A screen here would be dead code that could only ever reject legal source.</item>
    /// </list>
    /// <para>⛔ <b>SR1</b> ("The EXIT statement shall appear in a sentence by itself that shall be the only sentence in
    /// the paragraph or in a section without paragraphs", Format 1) is NOT asked here, and neither are GO TO's
    /// §2023:14.9.17.3 SR2 and STOP's §2023:14.9.42.3 SR1: all three are stated over a statement SEQUENCE, which is a fact
    /// of the parse tree and not of the bind cursor, so they are asked once for every statement by the funnel
    /// (<c>PlacementRules.RefusedOutOfSequence</c> over <c>StatementPosition</c>).</para>
    /// SR2 ("shall not be specified in a declarative procedure for which the GLOBAL phrase is specified") and
    /// SR6 (the RAISING LAST placement) are the remaining §2023:14.9.14.3 placement rules; both are stated again for
    /// GOBACK by §2023:14.9.18.3 SR1/SR5 over the SHARED raising binder, so they are one cluster with the GOBACK verb
    /// and land with it — each is now one <c>ctx.Enclosing</c> question
    /// (<c>InGlobalDeclarative</c>, <c>InDeclarative || InPerformWhen</c>).</summary>
    public BoundStatement BindExit(Core.ExitStatementContext e)
    {
        if (e.PARAGRAPH() is not null) return new BoundExitParagraph(ctx.SourceLine(e));   // SR10: no violating program exists
        if (e.PERFORM() is not null)
        {
            var where = ctx.Enclosing;
            // §2023:14.9.14.3 SR8 sentence 1. The rule is what makes §2023:14.9.14.4 GR5a meaningful at all: control
            // passes "to an implicit CONTINUE statement immediately following the END-PERFORM phrase that matches
            // the most closely preceding, and as yet unterminated, inline PERFORM statement" — outside every
            // PERFORM there is no such END-PERFORM, so the statement has no meaning to carry.
            if (!where.InPerform)
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.ExitStatementPlacement,
                    // Only COBOL-2023 has the exception-checking PERFORM (§2002:14.8.13.2 SR10, §2014:14.9.13.2 SR10).
                    "EXIT PERFORM may be specified only in an "
                    + ctx.Edition.Edition.CiteFrom2002("inline PERFORM statement (ISO §2002:14.8.13.2 SR10)",
                        "inline or exception-checking PERFORM statement (ISO §2023:14.9.14.3 SR8)",
                        y2014: "inline PERFORM statement (ISO §2014:14.9.13.2 SR10)"));
            }
            // §2023:14.9.14.3 SR8 sentence 2 — an exception-checking PERFORM is not a loop, so there is no cycle to
            // take. Measured against the NEAREST enclosing PERFORM, NOT against "does any ancestor check
            // exceptions": §2023:14.9.14.4 GR5 a)/b) fix the referent of every EXIT PERFORM as "the END-PERFORM phrase
            // that matches the most closely preceding, and as yet unterminated, inline PERFORM statement", and
            // GR4/GR5 partition on the SAME phrase SR8 uses ("specified in an exception-checking PERFORM"). The
            // any-ancestor reading would make GR4 claim an EXIT PERFORM written in an ordinary inline PERFORM
            // nested inside a Format-3 one, contradicting GR5 a) and leaving that inner loop with no way out.
            // So a CYCLE inside an ordinary inline PERFORM nested in a Format-3 PERFORM cycles the inline one
            // and is legal — which is also what the emitter's innermost-wins F3Region tracking already does.
            if (e.CYCLE() is not null && where.InExceptionCheckingPerform)
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.ExitPerformCycleInExceptionPerform, "EXIT PERFORM CYCLE shall not appear within an exception-checking "
                    + "PERFORM (ISO §2023:14.9.14.3 SR8)");
            }
            return new BoundExitPerform(e.CYCLE() is not null);
        }
        if (e.PROGRAM() is not null)   // §2023:14.9.14.4 GR2/GR3 — CONTINUE in a non-called program, return-to-caller in a called one (runtime-contextual)
        {
            var element = ctx.Enclosing.SourceElement;
            if (!ctx.Enclosing.InProgramProcedureDivision)   // §2023:14.9.14.3 SR7
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.ExitStatementPlacement,
                    $"EXIT PROGRAM may be specified only in a program procedure division, not in "
                    + $"{ElementNoun(element)} (ISO §2023:14.9.14.3 SR7; the five source elements that may "
                    + "carry this procedure division are §2023:14.2.2 SR10's — a function, function prototype or "
                    + "method definition returns via GOBACK)");
            }
            // §2023:14.9.14.3 SR2, through the ONE asker that also serves GOBACK's §2023:14.9.18.3 SR1.
            // The rule is stated under FORMAT 2, so it is EXIT PROGRAM's; and it is a FLAT prohibition — RESUME's
            // §2023:14.9.33.4 GR1 dynamic-scope CONTINUE arm has no counterpart in §2023:14.9.14.4.
            if (PlacementRules.RefusedInGlobalDeclarative(ctx, EcRaiseSite.Exit("EXIT PROGRAM")))
                return BoundRejected.Reported(ctx.Edition);
            if (e.raisingPhrase() is { } raising)   // Format 2's RAISING tail (§2023:14.9.14.2) — re-raise in the activator
                return host.Raising.EcBindRaising(raising, e.Start.Line, EcRaiseSite.Exit("EXIT PROGRAM")) is { } r
                    ? new BoundExitProgram(r)
                    : new BoundUnsupported("EXIT PROGRAM RAISING identifier (the exception-object form of the RAISING phrase — the OO wave)");
            return new BoundExitProgram();
        }
        if (e.SECTION() is not null)   // §2023:14.9.14 Format 4, GR7 — transfer to the section's end (its return mechanism)
        {
            if (ctx.CurrentSection is not { } sec)   // §2023:14.9.14.3 SR9 — EXIT SECTION may be specified only in a section
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.ExitStatementPlacement,
                    "EXIT SECTION may be specified only in a section (ISO §2023:14.9.14.3 SR9)");
            }
            return new BoundExitSection(sec.EndPc, ctx.SourceLine(e));
        }
        if (e.methodKeyword() is not null) return host.Oo.OoBindExitMethod(e);   // method-return synonym ≤2014; 0902 at 2023 (validator)
        if (e.FUNCTION() is not null) return BindExitFunction(e);   // function-return synonym ≤2014; 0900/0902 window (validator)
        return new BoundNop();   // bare EXIT (§2023:14.9.14.4 GR1); its SR1 placement is asked by the funnel, see above
    }

    /// <summary>EXIT FUNCTION (pre-2023 editions — introduced 2002 with user functions, REMOVED by 2023,
    /// Annex E.2 :49036; the <c>exit-function-window</c> registry row flags 0900/0902 at the window edges
    /// via the version-conformance pass, mirroring EXIT METHOD): inside a function definition it is the
    /// function-return synonym — equivalent to GOBACK (the §2023:14.9.18.4 GR5 semantics: the activation
    /// terminates and the RETURNING item's value becomes the function result); outside one it violates its
    /// placement rule (the 0827 EXIT-family placement band). The optional RAISING tail stages exactly like
    /// GOBACK RAISING (§2023:14.9.18 GR — re-raised in the activator).</summary>
    private BoundStatement BindExitFunction(Core.ExitStatementContext e)
    {
        // The EXIT statement's placement rule for the pre-2023 FUNCTION format, asked of the ONE bind-position
        // probe every other EXIT format now asks — §2023:14.2.2 SR10's source-element kind, not a
        // per-verb predicate. A function PROTOTYPE definition is a function procedure division too: EXIT FUNCTION
        // means "return from this function", and the prototype's procedure division is one.
        if (ctx.Enclosing.SourceElement is not (SourceElementKind.FunctionDefinition or SourceElementKind.FunctionPrototype))
        {
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.ExitStatementPlacement,
                "EXIT FUNCTION may be specified only in a function definition (the pre-2023 §2023:14.9.14 "
                + "function form of the EXIT statement; this is not a function procedure division)");
        }
        // §2002:14.8.13.2 SR2 — a flat prohibition over every EXIT format (as EXIT PROGRAM and GOBACK).
        if (PlacementRules.RefusedInGlobalDeclarative(ctx, EcRaiseSite.Exit("EXIT FUNCTION")))
            return BoundRejected.Reported(ctx.Edition);
        if (e.raisingPhrase() is { } raising)
            return host.Raising.EcBindRaising(raising, e.Start.Line, EcRaiseSite.Exit("EXIT FUNCTION")) is { } r
                ? new BoundGoback(null, r)
                : new BoundUnsupported("EXIT FUNCTION RAISING identifier (the exception-object form of the RAISING phrase — the OO wave)");
        return new BoundGoback(null);
    }


    public BoundStatement BindIf(Core.IfStatementContext iff)
    {
        var thenBlocks = new List<Core.StatementBlockContext>();
        var elseBlocks = new List<Core.StatementBlockContext>();
        bool seenElse = false;
        foreach (var child in StatementBinder.Children(iff))
        {
            if (child is ITerminalNode t && t.Symbol.Type == CobolLexer.ELSE) seenElse = true;
            else if (child is Core.StatementBlockContext sb) (seenElse ? elseBlocks : thenBlocks).Add(sb);
        }
        return new BoundIf(host.Cond.BindCondition(iff.condition()), host.BindBlocks(thenBlocks), host.BindBlocks(elseBlocks));
    }
}
