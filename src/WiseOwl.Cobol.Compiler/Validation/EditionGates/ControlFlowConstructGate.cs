// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Procedure;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Validation.EditionGates;

/// <summary>The edition gate of <c>CobolControlFlow.g4</c>: PERFORM, IF, EVALUATE, SEARCH, GO TO, ALTER, EXIT, STOP, CONTINUE and
/// USE.</summary>
internal sealed class ControlFlowConstructGate(ConformanceWalk walk) : ConstructGate(walk)
{
    /// <inheritdoc/>
    public override void Register(ConstructGateMap map)
    {
        map.On<CobolParserCore.StopStatementContext>(CheckStopStatement);
        map.On<CobolParserCore.ContinueStatementContext>(CheckContinueStatement);
        map.On<CobolParserCore.PerformUntilTargetContext>(CheckPerformUntilTarget);
        map.On<CobolParserCore.PerformVaryingContext>(CheckPerformVarying);
        map.On<CobolParserCore.PerformVaryingAfterContext>(CheckPerformVaryingAfter);
        map.On<CobolParserCore.SearchStatementContext>(CheckSearchStatement);
        map.On<CobolParserCore.SearchAllStatementContext>(CheckSearchAllStatement);
        map.On<CobolParserCore.PerformStatementContext>(CheckPerformStatement);
        map.On<CobolParserCore.ExitStatementContext>(CheckExitStatement);
        map.On<CobolParserCore.IfStatementContext>(CheckIfStatement);
        map.On<CobolParserCore.NextSentenceStatementContext>(CheckNextSentenceStatement);
        map.On<CobolParserCore.UseStatementContext>(CheckUseStatement);
        map.On<CobolParserCore.AlterStatementContext>(CheckAlterStatement);
        map.On<CobolParserCore.GoToStatementContext>(CheckGoToStatement);
        map.On<CobolParserCore.EvaluateSubjectContext>(CheckEvaluateSubject);
        map.On<CobolParserCore.EvaluateWhenItemContext>(CheckEvaluateWhenItem);
    }

    /// <summary>STOP literal (Format 2) — obsolete '85 element deleted 2002. The STOP RUN … WITH
    /// STATUS phrase (Format 1, a 2002 INTRODUCTION) is the disjoint alternative, gated in the same check.</summary>
    private void CheckStopStatement(CobolParserCore.StopStatementContext ctx)
    {
        if (ctx.literal() is not null || ctx.cobolWord() is not null)   // literal-1 written as a word too
            Check(Constructs.StopLiteralRemoved2002, "the STOP literal statement");
        // STOP RUN … WITH NORMAL/ERROR STATUS (Format 1) — a COBOL-2002 INTRODUCTION, a disjoint
        // alternative from the STOP literal (Format 2) removal above; both fire from this one check.
        if (ctx.statusPhrase() is not null)
            Check(Constructs.StopRunStatus2002, "the STOP RUN … WITH NORMAL/ERROR STATUS phrase");
    }

    /// <summary>CONTINUE AFTER arithmetic-expression SECONDS (ISO §2023:14.9.9) — the timed-pause phrase is a
    /// COBOL-2023 addition; plain CONTINUE is 1985-continuous. Recognition-based on the phrase's presence (the
    /// arithmeticExpression child ≡ the AFTER … SECONDS phrase); parse-arm so a below-edition occurrence names
    /// its edition even though the phrase would otherwise bind to a no-op.</summary>
    private void CheckContinueStatement(CobolParserCore.ContinueStatementContext ctx)
    {
        if (ctx.arithmeticExpression() is not null)
            Check(Constructs.ContinueAfter2023, "the CONTINUE AFTER … SECONDS phrase");
    }

    /// <summary>PERFORM … UNTIL EXIT (ISO §2023:14.9.28.4 GR11) — the infinite-loop phrase is a COBOL-2023 addition
    /// (plain UNTIL condition is edition-invariant). Recognition-based on the EXIT alternative of the ONE
    /// <c>performUntilTarget</c> rule every UNTIL of a PERFORM shares (the until-phrase's, and the superset EXIT
    /// after a varying-phrase or AFTER level that §2023:14.9.28.3 SR8 refuses at bind), so a
    /// below-2023 occurrence names its edition in every position. Parse-arm, so it reports even though the
    /// statement drops to a bound control node.</summary>
    private void CheckPerformUntilTarget(CobolParserCore.PerformUntilTargetContext ctx)
    {
        if (ctx.EXIT() is not null)
            Check(Constructs.PerformUntilExit2023, "the PERFORM UNTIL EXIT phrase");
    }

    /// <summary>A PERFORM varying-phrase whose BY phrase is OMITTED — ISO §2023:14.9.28.4 GR12, "For any BY phrase that is
    /// omitted, the augment value is 1" — is a post-1985 form (perform-varying-by-omitted-2002; VCR row 7.42):
    /// §2002:14.8.27.3 GR9 states the same rule, and COBOL-85's VARYING and AFTER phrases each write BY
    /// (§1985:VI.6.21.4 GR10d augments by "literal-2 or the value of the data item referenced by identifier-4"; the
    /// edge is quoted). The VARYING phrase and each AFTER phrase
    /// is its own BY site, so each is reported where it is written.</summary>
    private void CheckPerformVarying(CobolParserCore.PerformVaryingContext ctx)
    {
        if (ctx.BY() is null)
        {
            using var _ = Sink.At(ctx);
            Check(Constructs.PerformVaryingByOmitted2002, "a VARYING phrase with no BY phrase");
        }
    }

    /// <summary>An AFTER phrase of a PERFORM varying-phrase with its BY phrase omitted — the twin site of
    /// <see cref="CheckPerformVarying"/> (§2023:14.9.28.4 GR12; perform-varying-by-omitted-2002).</summary>
    private void CheckPerformVaryingAfter(CobolParserCore.PerformVaryingAfterContext ctx)
    {
        if (ctx.BY() is null)
        {
            using var _ = Sink.At(ctx);
            Check(Constructs.PerformVaryingByOmitted2002, "an AFTER phrase with no BY phrase");
        }
        // ISO/IEC 1989:2002 Annex F.2 item 91: "The AFTER phrase is allowed in an inline PERFORM" — a COBOL-85
        // inline PERFORM varied one identifier (inline-perform-after-2002). An inline PERFORM's
        // options hang under its performInlineHead; an out-of-line PERFORM's under the statement itself.
        for (Antlr4.Runtime.RuleContext? a = ctx.Parent; a is not null and not CobolParserCore.PerformStatementContext; a = a.Parent)
            if (a is CobolParserCore.PerformInlineHeadContext)
            {
                using var _ = Sink.At(ctx);
                Check(Constructs.InlinePerformAfter2002, "an AFTER phrase in an inline PERFORM");
                break;
            }
    }

    /// <summary>SEARCH and SEARCH ALL identifier-1 written with a subscript. ISO §2023:14.9.37.3 SR2 and SR3
    /// permit the enclosing tables' subscripts; §2002:14.8.34.2 SR1 and §2014:14.9.34.2 SR1 say
    /// "Identifier-1 shall not be subscripted or reference modified", so a subscript on identifier-1 is a COBOL-2023 permission
    /// (<see cref="Constructs.SearchIdentifier1EnclosingSubscript2023"/>). Recognition-based: whether a subscript is an
    /// enclosing table's or the searched level's (which COBOL2075 refuses at every edition) is the table's resolved arity,
    /// but below 2023 neither is legal, and the gate must survive a table the bind cannot resolve. Both
    /// formats print the same operand, so both visitors ask the one body.</summary>
    private void CheckSearchStatement(CobolParserCore.SearchStatementContext ctx)
    {
        CheckSearchIdentifier1("SEARCH", ctx.dataReference());
    }

    private void CheckSearchAllStatement(CobolParserCore.SearchAllStatementContext ctx)
    {
        CheckSearchIdentifier1("SEARCH ALL", ctx.dataReference());
    }

    private void CheckSearchIdentifier1(string verb, CobolParserCore.DataReferenceContext identifier1)
    {
        if (!identifier1.dataReferenceSuffix().Any(s => s.subscriptPart() is not null || s.qualification()?.subscriptPart().Length > 0)) return;
        using var _ = Sink.At(identifier1);
        Check(Constructs.SearchIdentifier1EnclosingSubscript2023, $"{verb} {WrittenSource.Of(identifier1)}: identifier-1 is subscripted");
    }

    /// <summary>The Format-3 (exception-checking) PERFORM (ISO §2023:14.9.28.2 Format 3) — a COBOL-2023 addition.
    /// Recognition-based on any WHEN / WHEN OTHER / WHEN COMMON / FINALLY phrase or a [WITH] LOCATION head (the
    /// same discriminator the binder uses); disjoint from the UNTIL EXIT gate above. Parse-arm so a below-2023
    /// occurrence names its edition even though it binds to a BoundExceptionPerform.</summary>
    private void CheckPerformStatement(CobolParserCore.PerformStatementContext ctx)
    {
        // The ONE Format-3 discriminator, shared with the binder (PerformFormat.IsFormat3), so the
        // COBOL0900 gate here and the COBOL0899 staged-reject there cannot drift apart.
        if (PerformFormat.IsFormat3(ctx))
            Check(Constructs.PerformExceptionChecking2023, "the Format-3 (exception-checking) PERFORM");
    }

    /// <summary>EXIT METHOD / EXIT FUNCTION — introduced 2002 (0900 below), REMOVED 2023 (Annex E; VCR rows
    /// 5/6) — the dual-obligation window rows; EXIT PROGRAM — ARCHAIC in 2023 (0903 warning; VCR 89).</summary>
    private void CheckExitStatement(CobolParserCore.ExitStatementContext ctx)
    {
        if (ctx.methodKeyword() is not null)
            Check(Constructs.ExitMethodWindow, "the EXIT METHOD statement");
        else if (ctx.FUNCTION() is not null)
            Check(Constructs.ExitFunctionWindow, "the EXIT FUNCTION statement");
        else if (ctx.PROGRAM() is not null)
        {
            Check(Constructs.ExitProgramArchaic2023, "the EXIT PROGRAM statement");
            // ISO/IEC 1989:2002 Annex F.2 item 50: "EXIT PROGRAM is allowed to appear as other than the last
            // statement in a consecutive sequence of imperative statements" (exit-program-not-last-2002).
            // §1985:X.5.4.3 SR1 asks that EXIT PROGRAM be the last statement of a consecutive sequence of
            // IMPERATIVE statements, so a conditional statement after it (an IF without END-IF, READ ... AT END)
            // ends the imperative run and is no violation: the one predicate the GO TO rule asks.
            if (ctx.Parent is CobolParserCore.StatementContext stmt && !StatementPosition.Of(stmt).EndsImperativeRun)
                Check(Constructs.ExitProgramNotLast2002, "an EXIT PROGRAM statement that another statement of its sequence follows");
        }
        else if (ctx.SECTION() is not null)   // §2023:14.9.14 Format 4 — a COBOL-2002 structured-exit introduction
            Check(Constructs.ExitSection2002, "the EXIT SECTION statement");
        else if (ctx.PARAGRAPH() is not null)   // §2023:14.9.14.2 Format 4 — the COBOL-2002 EXIT PARAGRAPH twin of EXIT SECTION
            Check(Constructs.ExitParagraph2002, "the EXIT PARAGRAPH statement");
        else if (ctx.PERFORM() is not null)     // §2023:14.9.14.2 Format 3 — EXIT PERFORM [CYCLE], a COBOL-2002 structured exit
            Check(Constructs.ExitPerform2002, "the EXIT PERFORM statement");
    }

    /// <summary>An IF statement has END-IF or the NEXT SENTENCE phrase, never both (COBOL7486). COBOL-85 states it as a syntax
    /// rule, §1985:VI.6.16.3 SR3; the later editions print it as two general formats: Format 1 (delimited) ends in END-IF and
    /// takes statements only, Format 2 (historic) takes NEXT SENTENCE and has no END-IF (§2002:14.8.18.1, §2014:14.9.18.1,
    /// §2023:14.9.19.2). The NEXT SENTENCE phrase of THIS IF is a statement of one of its two arms; a nested IF's phrase is
    /// that IF's own.</summary>
    private void CheckIfStatement(CobolParserCore.IfStatementContext ctx)
    {
        if (ctx.END_IF() is not null)
            foreach (var block in ctx.statementBlock())
                foreach (var s in block.statement())
                    if (s.nextSentenceStatement() is { } next)
                    {
                        using var _ = Sink.At(next);
                        Sink.Report(new EditionDiagnostic(DiagnosticCatalog.NextSentenceWithEndIf.Code, DiagnosticSeverity.Error,
                            DiagnosticCatalog.NextSentenceWithEndIf.Id,
                            "an IF statement with the END-IF phrase has the NEXT SENTENCE phrase — "
                            + Edition.Cite(
                                "§1985:VI.6.16.3 SR3: \"If the END-IF phrase is specified, the NEXT SENTENCE phrase must not be specified.\"",
                                TwoFormats + "§2023:14.9.19.2).", TwoFormats + "§2002:14.8.18.1).", TwoFormats + "§2014:14.9.18.1).")
                            + " Write CONTINUE in place of NEXT SENTENCE, or remove END-IF and end the sentence with a period.",
                            "NEXT SENTENCE",
                            DiagnosticCatalog.NextSentenceWithEndIf.IsoSection));
                    }
    }

    private const string TwoFormats = "Format 1 (delimited) ends in END-IF and takes statements only, and Format 2 (historic), "
        + "which takes NEXT SENTENCE, has no END-IF (ISO ";

    /// <summary>NEXT SENTENCE — ARCHAIC from 2002 (§2002:G.1 item 3; 0903 warning; VCR 90).</summary>
    private void CheckNextSentenceStatement(CobolParserCore.NextSentenceStatementContext ctx)
    {
        Check(Constructs.NextSentenceArchaic2002, "the NEXT SENTENCE phrase");
    }

    /// <summary>USE FOR DEBUGGING — the '85 debug facility's declarative, deleted 2002 with the whole
    /// facility. Sub-shape gate on the one useStatement rule (the STOP-literal pattern).</summary>
    private void CheckUseStatement(CobolParserCore.UseStatementContext ctx)
    {
        if (ctx.DEBUGGING() is not null)
            Check(Constructs.UseForDebuggingRemoved2002, "the USE FOR DEBUGGING declarative");
        // The EC-model declarative formats: F4 = USE AFTER {EXCEPTION OBJECT | EO} (§2023:14.9.49.2, the EC-OO selector); F3 = USE AFTER
        // {EXCEPTION CONDITION | EC} (§2023:14.9.49.2). Both are 2002 introductions, recognized from the
        // alternative's own tokens (recognition-based, never a bound-arm drop).
        if (ctx.OBJECT() is not null || ctx.EO() is not null)
            Check(Constructs.UseAfterExceptionObject2002, "USE AFTER EXCEPTION OBJECT (Format 4)");
        else if (ctx.CONDITION() is not null || ctx.EC() is not null)
            Check(Constructs.UseAfterExceptionCondition2002, "USE AFTER EXCEPTION CONDITION (Format 3)");
        // Format 1's two words that COBOL-85 underlines and ISO/IEC 1989:2002 does not (§1985:VII.4.6.2 prints
        // `USE AFTER STANDARD {EXCEPTION | ERROR} PROCEDURE ON`): PROCEDURE, which 2002 Annex F.2 item 141 names
        // ("The word PROCEDURE, previously required, is optional"; use-without-procedure-2002), and
        // AFTER, which F.2 does not name and the 2002 format prints optional (use-without-after-2002).
        // Both are asked of the one statement, so a USE that omits both names both.
        else if (ctx.useOnTarget() is not null)
        {
            if (ctx.AFTER() is null)
                Check(Constructs.UseWithoutAfter2002, "a USE STANDARD EXCEPTION/ERROR statement without the word AFTER");
            if (ctx.PROCEDURE() is null)
                Check(Constructs.UseWithoutProcedure2002, "a USE AFTER EXCEPTION/ERROR statement without the word PROCEDURE");
        }
    }

    /// <summary>ALTER (ISO §2023:14.9.2) — obsolete '85, REMOVED by 2002 (one Check for a compound ALTER).</summary>
    private void CheckAlterStatement(CobolParserCore.AlterStatementContext ctx) =>
        Check(Constructs.AlterRemoved2002, "the ALTER statement");

    /// <summary>The target-less <c>GO TO.</c> (ISO §2023:14.9.17; the ANSI-85 alterable GO TO, REMOVED by 2002) —
    /// the grammar's third <c>goToStatement</c> alternative, asked of the ONE format classifier rather than
    /// re-derived from optional children. The condition is not spelled
    /// <c>procedureName().Length == 0 &amp;&amp; dataReference() is null</c> here AND, in its own words, at
    /// <c>BindGoTo</c> and <c>AlterBindBareGoTo</c> — three copies of one format rule would let a
    /// <c>GO TO DEPENDING</c> with no names slip between them. No shape can reach this visitor that
    /// is not one of the two printed formats or this gated legacy arm.</summary>
    private void CheckGoToStatement(CobolParserCore.GoToStatementContext ctx)
    {
        if (GoToFormats.Of(ctx) is GoToFormat.AnsiAlterable)
            Check(Constructs.BareGotoRemoved2002, "the GO TO statement");
    }

    /// <summary>Site — an EVALUATE selection SUBJECT that is boolean-expression-1 (§2023:14.9.13.2).
    /// The same introduction gates as every other host: the operators (2002) and the shifts (2023).</summary>
    private void CheckEvaluateSubject(CobolParserCore.EvaluateSubjectContext ctx)
    {
        BooleanOperatorGate.Check(Edition, Sink, ctx.booleanExpression());
    }

    /// <summary>Site — an EVALUATE selection OBJECT that is boolean-expression-2 (§2023:14.9.13.2). The
    /// partial-expression object's gate is the binder's (<c>EvaluateBinder</c>'s partial-expression arm), because
    /// three parses make that one form and only the bound symbol tells a bare class-name from identifier-2
    ///.</summary>
    private void CheckEvaluateWhenItem(CobolParserCore.EvaluateWhenItemContext ctx)
    {
        BooleanOperatorGate.Check(Edition, Sink, ctx.booleanExpression());
    }
}
