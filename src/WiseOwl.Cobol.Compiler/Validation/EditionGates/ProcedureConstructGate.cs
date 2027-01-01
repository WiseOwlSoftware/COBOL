// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Procedure;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Validation.EditionGates;

/// <summary>The edition gate of <c>CobolProcedure.g4</c>: the PROCEDURE DIVISION, its sections and header phrases, and the
/// statements CobolProcedure.g4 defines.</summary>
internal sealed class ProcedureConstructGate(ConformanceWalk walk, CobolWordGate words, DebuggingModeUnits debuggingModes) : ConstructGate(walk)
{
    /// <inheritdoc/>
    public override void Register(ConstructGateMap map)
    {
        map.On<CobolParserCore.ProcedureDivisionContext>(CheckProcedureDivision);
        map.On<CobolParserCore.ConditionalPhrasesContext>(CheckConditionalPhrases);
        map.On<CobolParserCore.SectionDefinitionContext>(CheckSectionDefinition);
        map.On<CobolParserCore.DeclarativeSectionContext>(CheckDeclarativeSection);
        map.On<CobolParserCore.SetBooleanStatementContext>(CheckSetBooleanStatement);
        map.On<CobolParserCore.SetLocaleStatementContext>(CheckSetLocaleStatement);
        map.On<CobolParserCore.ReturningClauseContext>(CheckReturningClause);
        map.On<CobolParserCore.RaisingClauseContext>(CheckRaisingClause);
        map.On<CobolParserCore.UsingByValueContext>(CheckUsingByValue);
        map.On<CobolParserCore.FreeStatementContext>(CheckFreeStatement);
        map.On<CobolParserCore.EnterStatementContext>(CheckEnterStatement);
        map.On<CobolParserCore.SetToStatementContext>(CheckSetToStatement);
        map.On<CobolParserCore.AllocateStatementContext>(CheckAllocateStatement);
        map.On<CobolParserCore.GobackStatementContext>(CheckGobackStatement);
        map.On<CobolParserCore.CallStatementContext>(CheckCallStatement);
        map.On<CobolParserCore.DisplayStatementContext>(CheckDisplayStatement);
        map.On<CobolParserCore.AcceptStatementContext>(CheckAcceptStatement);
        map.On<CobolParserCore.RaiseStatementContext>(CheckRaiseStatement);
        map.On<CobolParserCore.ResumeStatementContext>(CheckResumeStatement);
        map.On<CobolParserCore.SetLastExceptionStatementContext>(CheckSetLastExceptionStatement);
        map.On<CobolParserCore.SetContentStatementContext>(CheckSetContentStatement);
        map.On<CobolParserCore.RaisingPhraseContext>(CheckRaisingPhrase);
        map.On<CobolParserCore.RoundedPhraseContext>(CheckRoundedPhrase);
        map.On<CobolParserCore.MessagingReceiveStatementContext>(CheckMessagingReceiveStatement);
        map.On<CobolParserCore.MessagingSendStatementContext>(CheckMessagingSendStatement);
        map.On<CobolParserCore.CommitFacilityStatementContext>(_ => CheckCommitStatement("COMMIT"));
        map.On<CobolParserCore.RollbackFacilityStatementContext>(_ => CheckCommitStatement("ROLLBACK"));
        map.On<CobolParserCore.ValidateFacilityStatementContext>(CheckValidateFacilityStatement);
        map.On<CobolParserCore.UsingParameterContext>(CheckUsingParameter);
        map.On<CobolParserCore.UsingByReferenceContext>(CheckUsingByReference);
        map.On<CobolParserCore.ComputeStatementContext>(CheckComputeStatement);
        map.On<CobolParserCore.ProcedureNameContext>(CheckProcedureName);
    }

    // The ISO/IEC 1989:2002 Annex F.2 relaxations of COBOL-85 restrictions (docs/conformance D-F2-85): each F.2 "formerly" statement is the
    // rule for the 85 edge. Those whose identity is a resolved fact (a CALL operand's level, a class condition's alphabet-name, a
    // qualified index-name) are asked in the binder; the rest are syntax, recognised here and in the gates of their fragments.

    /// <summary>F.2 item 90: "A paragraph-name is not required at the beginning of the procedure division or a
    /// section": at COBOL-85 the first sentence of the procedure division follows a paragraph-name.</summary>
    private void CheckProcedureDivision(CobolParserCore.ProcedureDivisionContext ctx)
    {
        CheckLeadingSentences(ctx.sentence(), "the procedure division");
    }

    /// <summary>F.2 item 90's one test, asked of the procedure division and of each section
    /// (<see cref="CheckSectionDefinition"/>) and of each declarative section (<see cref="CheckDeclarativeSection"/>),
    /// which asks it of the sentences after its USE statement: the USE statement itself is the section's first
    /// sentence at every edition (ISO §2023:14.2.1 Format 1, "use-statement.").</summary>
    private void CheckLeadingSentences(CobolParserCore.SentenceContext[] sentences, string where)
    {
        if (sentences.Length == 0) return;
        using var _ = Sink.At(sentences[0]);
        Check(Constructs.ProcedureWithoutLeadingParagraph2002, $"a sentence before the first paragraph-name of {where}");
    }

    /// <summary>F.2 item 33: "The conditional phrases in the ACCEPT, ADD, CALL, COMPUTE, DELETE, DISPLAY, DIVIDE,
    /// MULTIPLY, READ, RECEIVE, REWRITE, START, STRING, SUBTRACT, UNSTRING, and WRITE statements may be specified in
    /// any order" (§2002:F.2; RETURN's twin is §2023:14.9.34.3 SR4). COBOL-85 writes them "in the sequence given in the
    /// general formats" (§1985:IV.2.1), the positive phrase before its NOT twin. Every statement's phrases are the
    /// one <c>conditionalPhrases</c> rule, so this one visit covers every owner, and the printed
    /// order is the owner's row in <see cref="ConditionalPhraseAssociation.Owners"/>.</summary>
    private void CheckConditionalPhrases(CobolParserCore.ConditionalPhrasesContext ctx)
    {
        if (ConditionalPhraseAssociation.OutOfPrintedOrder(ctx) is { } breach)
        {
            using var _ = Sink.At(breach.Phrase);
            Check(Constructs.ConditionalPhrasesAnyOrder2002,
                $"the {breach.Statement} statement writes {breach.Kind.Words} after {breach.PrintedAfter.Words}, and "
                + $"its COBOL-85 general format prints {breach.Kind.Words} first");
        }
    }

    /// <summary>A section-header segment-number: the '85 Segmentation module's priority number, deleted
    /// 2002. At 85, and under --permissive where the number keeps that meaning (<see cref="Segmentation.MeaningKept"/>), its
    /// range is checked here (<see cref="SegmentNumberScreen.Check"/>); the binder reads the number into the
    /// section (<see cref="Segmentation.ValueOf"/>) for the module's flow restrictions and the initial state of an
    /// independent segment.</summary>
    private void CheckSectionDefinition(CobolParserCore.SectionDefinitionContext ctx)
    {
        if (ctx.integerLiteral() is not null)
            Check(Constructs.SegmentNumbersRemoved2002,
                $"the segment-number on section '{ProcedureNameShape.Head(ctx.sectionName().procedureName())}'");
        SegmentNumberScreen.Check(Edition, Sink, ctx.integerLiteral(), 0, 99, Constructs.SegmentNumbersRemoved2002,
            $"section '{ProcedureNameShape.Head(ctx.sectionName().procedureName())}'",
            "§1985:XVI.3.2.3 SR1: \"The segment-number must be an integer ranging in value from 0 through 99.\"");
        CheckLeadingSentences(ctx.sentence(), $"section '{ProcedureNameShape.Head(ctx.sectionName().procedureName())}'");
    }

    /// <summary>The declarative-section twin of <see cref="CheckSectionDefinition"/> (one registry row, the site named per header).
    /// It also applies the '85 comment treatment: without WITH DEBUGGING MODE, X3.23-1985 compiles a USE FOR DEBUGGING
    /// section as if it were comment lines, so the walk visits only the USE statement (its ≥2002 0902 gate must still fire) and
    /// never the section body, keeping the §2023:8.9 funnel off the DEBUG-* register references inside (NIST DB103M is a
    /// program that does this).</summary>
    private Descent CheckDeclarativeSection(CobolParserCore.DeclarativeSectionContext ctx)
    {
        if (ctx.integerLiteral() is not null)
            Check(Constructs.SegmentNumbersRemoved2002,
                $"the segment-number on declarative section '{ProcedureNameShape.Head(ctx.sectionName().procedureName())}'");
        SegmentNumberScreen.Check(Edition, Sink, ctx.integerLiteral(), 0, 49, Constructs.SegmentNumbersRemoved2002,
            $"declarative section '{ProcedureNameShape.Head(ctx.sectionName().procedureName())}'",
            "§1985:XVI.3.2.3 SR3: \"Sections in the declaratives must contain segment-numbers less than 50.\"");
        if (!InDebuggingMode(ctx)
            && ctx.sentence() is { Length: > 0 } sentences
            && sentences[0].statement() is { Length: 1 } first
            && first[0].useStatement() is { } use && use.DEBUGGING() is not null)
        {
            // Positioned, as the walk positions every child: the 0902 names the USE statement, not the section header.
            Walk.VisitPositioned(use);
            return Descent.None;
        }
        // The sentences after the USE statement are F.2 item 90's too (ISO §2023:14.2.1 Format 1 prints
        // "use-statement. [ sentence ] … [ paragraph-name-1. …]").
        if (ctx.sentence() is { Length: > 1 } declared)
            CheckLeadingSentences(declared[1..], $"declarative section '{ProcedureNameShape.Head(ctx.sectionName().procedureName())}'");
        return Descent.Children;
    }

    /// <summary>Whether the source unit <paramref name="ctx"/> stands in is in WITH DEBUGGING MODE (the X3.23-1985 compile-time
    /// debug switch). The nearest unit's answer is the one <c>DebuggingLineRewriter</c> decided for it,
    /// containment included (§2023:12.3.5.4 GR1).</summary>
    private bool InDebuggingMode(Antlr4.Runtime.RuleContext ctx)
    {
        for (Antlr4.Runtime.RuleContext? a = ctx.Parent; a is not null; a = a.Parent)
            if (a is CobolParserCore.ProgramUnitContext or CobolParserCore.NestedProgramContext or CobolParserCore.MethodDefinitionContext
                or CobolParserCore.ClassDefinitionContext or CobolParserCore.InterfaceDefinitionContext)
                return debuggingModes.IsOn((Antlr4.Runtime.ParserRuleContext)a);
        return false;
    }

    /// <summary><c>SET condition-name+ TO FALSE</c> (ISO §2023:14.9.39 Format 4's FALSE arm): a COBOL-2002
    /// introduction on the same derived authority as its VALUE-clause half; COBOL-85's Format 4 carries the
    /// TRUE arm only, which is why the gate keys on the FALSE_ token and not on the statement. Recognition-
    /// based so it survives the §2023:14.9.39.3 SR7 refusal (COBOL2049) the binder may raise on the same
    /// statement.</summary>
    private void CheckSetBooleanStatement(CobolParserCore.SetBooleanStatementContext ctx)
    {
        // The token is on the phrase, and a statement may carry several: §2023:14.9.39.2
        // Format 4's outer `…` repeats the whole `{ condition-name-1 } … TO { TRUE | FALSE }` unit, so
        // `SET A TO TRUE B TO FALSE` writes one FALSE arm inside the second group. Asking the statement
        // node for FALSE_ would find none and let the COBOL-2002
        // introduction through ungated at --std 85.
        var phrases = ctx.setConditionPhrase();
        if (phrases.Any(p => p.FALSE_() is not null))
            Check(Constructs.SetConditionFalse2002, "SET condition-name TO FALSE");
        // The outer `…` itself is the 2002 addition: COBOL-85's Format 4 is `SET {condition-name-1}… TO TRUE` with no
        // ellipsis on the unit (§1985:VI.6.23.2), so a second phrase is the repetition 2002 introduced.
        // Reported once per statement, however many phrases follow the first.
        if (phrases.Length > 1)
            Check(Constructs.SetConditionRepeated2002, "a second condition-name TO TRUE phrase in one SET statement");
    }

    /// <summary>SET LOCALE … (ISO §2023:14.9.39 Format 11) / SET … TO LOCALE … (Format 12): the locale facility's statements
    /// (Annex A.4.9 item 9), 2002 introductions gated on recognition. The two formats share one parse
    /// rule; the words' POSITION tells them apart (format 12's LOCALE follows the identifier and TO).</summary>
    private void CheckSetLocaleStatement(CobolParserCore.SetLocaleStatementContext ctx)
    {
        bool save = ctx.setLocaleSource() is null;   // F12 has no Format-11 TO operand
        Check(save ? Constructs.SetSaveLocale2002 : Constructs.SetLocale2002,
            save ? $"SET … TO LOCALE (save-locale, {Edition.CiteFrom2002("§2002:14.8.35 Format 11", "§2023:14.9.39 Format 12", y2014: "§2014:14.9.35 Format 12")})"
                 : $"SET LOCALE (set-locale, {Edition.CiteFrom2002("§2002:14.8.35 Format 10", "§2023:14.9.39 Format 11", y2014: "§2014:14.9.35 Format 11")})");
    }

    /// <summary>PROCEDURE DIVISION … RETURNING (ISO §2023:14.2): a COBOL-2002 introduction. Gated only outside a method
    /// (the shared procedureDivision rule serves both, but CallBindLinkage runs for program units only; a method's RETURNING
    /// binds through OoDataBinder.BindMethodData, ungated). §2023:14.2.3 GR6/SR1 stay bind-time.</summary>
    private void CheckReturningClause(CobolParserCore.ReturningClauseContext ctx)
    {
        if (!InMethodDefinition(ctx))
            Check(Constructs.ProcedureReturning2002, "the PROCEDURE DIVISION RETURNING phrase");
    }

    /// <summary>PROCEDURE DIVISION … RAISING (ISO §2023:14.2.2): a COBOL-2002 introduction. Same program-only scope as
    /// RETURNING; the RAISING clause's EC semantics stay in StatementBinder.Exceptions.</summary>
    private void CheckRaisingClause(CobolParserCore.RaisingClauseContext ctx)
    {
        if (!InMethodDefinition(ctx))
            Check(Constructs.ProcedureRaising2002, "the PROCEDURE DIVISION RAISING phrase");
    }

    /// <summary>PROCEDURE DIVISION USING … BY VALUE (ISO §2023:14.2.2 using-phrase), a COBOL-2002
    /// introduction, the header-side twin of <see cref="Constructs.CallByValue2002"/> (one-construct-one-gate:
    /// §2023:14.2 header vs §2023:14.9.4 statement). Fires on recognition, once per BY VALUE parameter phrase, in
    /// programs, functions, and methods alike (a method-header occurrence below 2002 is already inside the
    /// gated class construct, the extra where-string only sharpens the report). The §2023:14.2.2 SR2 class
    /// restriction and the §2023:14.2.3 GR10 value-copy semantics stay bind-time (LinkageBinder.CallBindLinkage).</summary>
    private void CheckUsingByValue(CobolParserCore.UsingByValueContext ctx)
    {
        Check(Constructs.PdHeaderByValue2002, "the PROCEDURE DIVISION USING BY VALUE phrase");
    }

    /// <summary>FREE (ISO §2023:14.9.15): a COBOL-2002 introduction (one Check for the whole pointer list).</summary>
    private void CheckFreeStatement(CobolParserCore.FreeStatementContext ctx) =>
        Check(Constructs.Free2002, "the FREE statement");

    /// <summary>ENTER (§1985:VI.6.12.2): obsolete '85, removed by 2002, gated on recognition like ALTER.
    /// The statement is provided at no edition: <c>StatementBinder.BindEnter</c> reads
    /// this gate's verdict and refuses the statement with COBOL7240 where the verdict is no error (at 85, and under <c>--permissive</c>).</summary>
    private void CheckEnterStatement(CobolParserCore.EnterStatementContext ctx) =>
        Check(Constructs.EnterRemoved2002, "the ENTER statement");

    /// <summary>SET ADDRESS OF (ISO §2023:14.9.39 Format 7): a COBOL-2002 introduction, gated on recognition of its
    /// spelling. The one <c>setToStatement</c> rule carries every <c>SET … TO</c> shape, and a
    /// statement that spells the ADDRESS phrase (an <c>ADDRESS OF data-name-1</c> receiver anywhere in the receiving
    /// list, or a §2023:8.4.3.11 data-address-identifier sender) is Format 7 by that spelling
    /// (<see cref="SetToStatementCst.SpellsAddressPhrase"/>, the same question SetBinder routes on), so there is one Check
    /// per statement however the operands are spelled. The plain
    /// <c>SET p TO q</c> / <c>SET p TO NULL</c> spelling is no recognition: only the resolved receivers make it
    /// Format 7.</summary>
    private void CheckSetToStatement(CobolParserCore.SetToStatementContext ctx)
    {
        if (ctx.SpellsAddressPhrase()) Check(Constructs.SetAddress2002, $"SET ADDRESS OF ({Edition.CiteRuleFrom2002("§2002:14.8.35 Format 7", "§2023:14.9.39 Format 7", y2014: "§2014:14.9.35 Format 7")})");
    }

    /// <summary>ALLOCATE (ISO §2023:14.9.3): a COBOL-2002 introduction. Recognition-based so a below-2002 ALLOCATE
    /// names its edition even when its RETURNING fails to resolve (SR3/0869).</summary>
    private void CheckAllocateStatement(CobolParserCore.AllocateStatementContext ctx) =>
        Check(Constructs.Allocate2002, "the ALLOCATE statement");

    /// <summary>GOBACK … RETURNING/GIVING (ISO §2023:14.9.18): a COBOL-2002 introduction. The RETURNING operand is
    /// the only direct <c>sendingOperand</c> child of <c>gobackStatement</c> (the RAISING tail nests its own), so
    /// its presence ≡ the phrase. A method context is excluded: a method is of COBOL-2002 itself, and its GOBACK is a method return
    /// (<c>BoundMethodReturn</c>). A UDF GOBACK is not
    /// excluded (it binds like a program's). Recognition-based so an undeclared RETURNING
    /// operand (refused before any BoundGoback exists) still names its edition.</summary>
    private void CheckGobackStatement(CobolParserCore.GobackStatementContext ctx)
    {
        if (ctx.sendingOperand() is not null && !InMethodDefinition(ctx))
            Check(Constructs.GobackReturning2002, "GOBACK … RETURNING");
        // GOBACK itself is a 2002 introduction (§2023:14.9.18; §2023:14.9.16 in 2002). Fires only for a bare GOBACK: when
        // RETURNING is present its more-specific 0900
        // (above) subsumes the 0880, and a METHOD GOBACK is a method return, never an activation return
        // (§2023:14.9.18.4 GR4).
        else if (ctx.sendingOperand() is null && !InMethodDefinition(ctx))
            Check(Constructs.GobackBare2002, "the GOBACK statement");
        // GOBACK … WITH NORMAL/ERROR STATUS (§2023:14.9.18.2), a COBOL-2023 introduction (annex item 32: GOBACK
        // "now allows the same status phrase as the STOP statement"). Distinct edition from the STOP-status
        // gate (StopRunStatus2002 = 2002); the shared statusPhrase rule is 2002-gated on STOP, 2023 on GOBACK.
        // No InMethodDefinition exclusion, unlike the two gates above, and the asymmetry is the rule's.
        // Those two exclude a method because §2023:14.9.18.4 GR4 makes a method's GOBACK a
        // different statement meaning (a method return, not an activation return) so the phrase they gate
        // is not the phrase that was written. This gate asks a different question: was this syntax available
        // in the targeted edition? §2023:14.9.18.2 is the one general format a method's GOBACK is written in, the
        // status phrase was added to it at 2023, and §2023:14.9.18.3 SR6/SR7/SR8 carry no context qualifier at
        // all.
        // `.Length > 0`, not `is not null`: §2023:14.9.18.2's tail is a choice-indicator group, so
        // gobackStatement carries `(raisingPhrase | statusPhrase)*` and ANTLR's accessor returns an array,
        // which is never null, so a null test would fire this gate on every GOBACK. STOP's own check is a null test
        // because `stopStatement` writes `(statusPhrase)?`.
        if (ctx.statusPhrase().Length > 0)
            Check(Constructs.GobackStatus2023, "the GOBACK … WITH NORMAL/ERROR STATUS phrase");
    }

    /// <summary>CALL phrases: ON OVERFLOW (the COBOL-74 synonym for ON EXCEPTION, removed at 2023), RETURNING and the AS
    /// phrase. OVERFLOW fires on the ON OVERFLOW phrase (matching BoundCallProgram.UsedOverflowSpelling). An argument's
    /// spelling (BY VALUE, OMITTED, a literal or expression) is judged in one place at every edition,
    /// CallArgumentSpellings.Format1Narrowing, which reports the 2002 introduction below 2002 and the format from 2002 on:
    /// gating it here too would report it twice.</summary>
    private void CheckCallStatement(CobolParserCore.CallStatementContext ctx)
    {
        // The phrases are the one conditionalPhrases rule.
        if (ConditionalPhrases.HasFamily(ctx.conditionalPhrases(), ConditionalPhraseFamily.Overflow))
            Check(Constructs.CallOnOverflowRemoved2023, "the CALL statement");
        // CALL … RETURNING identifier (§2023:14.9.4): a 2002 introduction. GIVING, and RETURNING OMITTED, are extensions at every edition.
        if (ctx.callReturningPhrase() is { } returning && returning.GIVING() is null && returning.receivingIdentifier() is not null)
            Check(Constructs.CallReturning2002, "CALL … RETURNING");
        // CALL … AS {NESTED | program-prototype-name-1} (§2023:14.9.4.2 Format 2): a 2002 introduction with the
        // program prototypes (§2023:8.9 reserves NESTED from 2002).
        if (ctx.callAsPhrase() is not null)
            Check(Constructs.CallAsPhrase2002, $"the CALL … AS phrase ({Edition.CiteRuleFrom2002("§2002:14.8.4.1 Format 3", "§2023:14.9.4.2 Format 2", y2014: "§2014:14.9.4.1 Format 3")})");
    }

    /// <summary>END-DISPLAY (§2023:14.9.11.2, a COBOL-2002 addition like every explicit scope terminator added in
    /// 2002), and the 1985 restriction on a numeric literal operand.</summary>
    private void CheckDisplayStatement(CobolParserCore.DisplayStatementContext ctx)
    {
        for (int i = 0; i < ctx.ChildCount; i++)
            if (ctx.GetChild(i) is Antlr4.Runtime.Tree.ITerminalNode { Symbol.Type: CobolLexer.END_DISPLAY })
            {
                Check(Constructs.EndDisplay2002, "the DISPLAY statement");
                break;
            }
        // §1985:VI.6.10.3 SR2: "If literal-1 is numeric, then it must be an unsigned integer." ISO/IEC 1989:2002 Annex F.2
        // item 46 lifts the sign half ("If the literal in a DISPLAY statement is numeric, it may be signed") and its
        // 14.8.10.2 prints no rule on the literal at all, so one row answers both halves: a signed literal, and one with
        // a digit position right of the decimal point (display-numeric-literal-2002).
        foreach (var literal in ctx.literal())
            if (literal.numericLiteral()?.signedNumericLiteral() is { } n && !Cobol85OperandForms.IsUnsignedIntegerLiteral(n))
            {
                using var _ = Sink.At(literal);
                Check(Constructs.DisplayNumericLiteral2002, $"the numeric literal {WrittenSource.Of(literal)}, which is not an unsigned integer, as a DISPLAY operand");
            }
    }

    /// <summary>END-ACCEPT (ISO §2023:14.9.1, a 2002 introduction): <c>acceptStatement</c> admits the terminator at every
    /// edition and this gate checks it; and the four-digit-year temporal phrases, also 2002's.</summary>
    private void CheckAcceptStatement(CobolParserCore.AcceptStatementContext ctx)
    {
        for (int i = 0; i < ctx.ChildCount; i++)
            if (ctx.GetChild(i) is Antlr4.Runtime.Tree.ITerminalNode { Symbol.Type: CobolLexer.END_ACCEPT })
            {
                Check(Constructs.EndAccept2002, "the ACCEPT statement");
                break;
            }
        // The four-digit-year temporal phrases (§2023:14.9.1, the 1985 formats list only bare DATE / DAY /
        // DAY-OF-WEEK / TIME): a 2002 introduction.
        if (ctx.acceptSource() is { } src && (src.YYYYMMDD() ?? src.YYYYDDD()) is not null)
            Check(Constructs.AcceptFourDigitYear2002,
                src.DATE() is not null ? "ACCEPT FROM DATE YYYYMMDD" : "ACCEPT FROM DAY YYYYDDD");
    }

    /// <summary>RAISE (ISO §2023:14.9.29): the 2002+ exception-condition statement.</summary>
    private void CheckRaiseStatement(CobolParserCore.RaiseStatementContext ctx) =>
        Check(Constructs.RaiseStatement2002, "the RAISE statement");

    /// <summary>RESUME (ISO §2023:14.9.33): the 2002+ exception-recovery statement.</summary>
    private void CheckResumeStatement(CobolParserCore.ResumeStatementContext ctx) =>
        Check(Constructs.ResumeStatement2002, "the RESUME statement");

    /// <summary>SET LAST EXCEPTION TO OFF (ISO §2023:14.9.39 Format 13): the 2002+ saved-exception form.</summary>
    private void CheckSetLastExceptionStatement(CobolParserCore.SetLastExceptionStatementContext ctx) =>
        Check(Constructs.SetLastException2002, "SET LAST EXCEPTION TO OFF");

    /// <summary>SET CONTENT OF … TO … (ISO §2023:14.9.39.2 Format 15, numeric-content): a COBOL-2014 introduction.
    /// A recognition gate, not a semantic one: the statement is self-identifying from its own grammar rule, so a
    /// below-edition occurrence names its edition even when the statement would also fail SR31/SR32.</summary>
    private void CheckSetContentStatement(CobolParserCore.SetContentStatementContext ctx) =>
        Check(Constructs.SetNumericContent2014, "the SET CONTENT OF … TO … statement (numeric-content, Format 15)");

    /// <summary>The statement-level RAISING phrase (ISO §2023:14.9.18.2 / §2023:14.9.14.2 F2, the one rule GOBACK and
    /// the EXIT forms share), 2002+ exception propagation. Distinct from the PROCEDURE DIVISION header
    /// RAISING clause (<c>raisingClause</c> → procedure-raising-2002).</summary>
    private void CheckRaisingPhrase(CobolParserCore.RaisingPhraseContext ctx) =>
        Check(Constructs.StatementRaising2002, "the GOBACK / EXIT … RAISING phrase");

    /// <summary>Whether <paramref name="ctx"/> is nested inside a METHOD definition (the parse-tree analogue of
    /// the binder's <c>InMethod</c> flag): the GOBACK-RETURNING exclusion.</summary>
    private static bool InMethodDefinition(Antlr4.Runtime.RuleContext ctx)
    {
        for (Antlr4.Runtime.RuleContext? a = ctx.Parent; a is not null; a = a.Parent)
            if (a is CobolParserCore.MethodDefinitionContext) return true;
        return false;
    }

    /// <summary>ROUNDED MODE IS (ISO §2023:14.7.4): a COBOL-2014 introduction (the explicit MODE phrase + the 8-mode
    /// set); a bare ROUNDED is version-invariant. One <c>roundedPhrase</c> per receiver → one node here,
    /// matching the per-receiver RoundingOf gate.</summary>
    private void CheckRoundedPhrase(CobolParserCore.RoundedPhraseContext ctx)
    {
        if (ctx.roundingModeName() is not null)
            Check(Constructs.RoundedModeIs2014, "the ROUNDED MODE IS phrase");
    }

    /// <summary>The asynchronous messaging statements, RECEIVE (ISO §2023:14.9.31) and SEND (§2023:14.9.38): a COBOL-2023
    /// introduction (§2023:E.3.2 item 1), gated on recognition. Both arms are the union grammar:
    /// they parse at every edition, because §2023:8.9 reserves the two verbs at COBOL-85 for the '85 communication
    /// module and at 2023 for this facility with a user-word gap between, so a reservation predicate on them
    /// would recognize the 2023 formats at --std 85 and compile them under a warning naming the 2023 facility.
    /// At 2023 the binder binds it (MessagingBinder).</summary>
    private void CheckMessagingReceiveStatement(CobolParserCore.MessagingReceiveStatementContext ctx) =>
        Check(Constructs.AsyncMessaging2023, "the RECEIVE statement (asynchronous messaging)");

    /// <summary>SEND: the RECEIVE arm's twin; see <see cref="CheckMessagingReceiveStatement"/>.</summary>
    private void CheckMessagingSendStatement(CobolParserCore.MessagingSendStatementContext ctx) =>
        Check(Constructs.AsyncMessaging2023, "the SEND statement (asynchronous messaging)");

    /// <summary>The COMMIT statement (ISO §2023:14.9.7) and the ROLLBACK statement (§2023:14.9.36): a COBOL-2023 introduction
    /// (§2023:E.3.2 item 2), gated on recognition like the APPLY COMMIT clause that gives them their effect.</summary>
    private void CheckCommitStatement(string verb) => Check(Constructs.CommitRollbackStatements2023, $"the {verb} statement");

    /// <summary>The VALIDATE statement (ISO §2023:14.9.50): a COBOL-2002 introduction, gated on recognition.
    /// The arm is the union grammar like RECEIVE and SEND, so <c>VALIDATE WS-A.</c> at --std 85 reaches here
    /// and names the edition instead of failing as a bare parse error at its operand. From 2002 the statement is
    /// bound by <c>ValidateBinder</c>.</summary>
    private void CheckValidateFacilityStatement(CobolParserCore.ValidateFacilityStatementContext ctx) =>
        Check(Constructs.ValidateStatement2002, "the VALIDATE statement");

    /// <summary>The omitted-argument facility's callee surfaces, COBOL-2002 introductions on
    /// one construct row: the OPTIONAL formal-parameter phrase (§2023:14.2.2) and the §2023:8.8.4.8 omitted-argument condition.
    /// The CALL's OMITTED argument is CallArgumentSpellings.Format1Narrowing's.</summary>
    private void CheckUsingParameter(CobolParserCore.UsingParameterContext ctx)
    {
        if (ctx.OPTIONAL() is not null)
            Check(Constructs.OmittedArguments2002, "the OPTIONAL formal parameter");
    }

    /// <summary>PROCEDURE DIVISION USING … [BY] REFERENCE (ISO §2023:14.2.1 using-phrase), a COBOL-2002 introduction,
    /// the twin of <see cref="CheckUsingByValue"/>: the 1985 header is <c>PROCEDURE DIVISION [USING {data-name-1} ...]</c>
    /// with no BY phrase (§1985:X.5.1). Fires on recognition of REFERENCE, once per phrase; the
    /// node exists only when REFERENCE is written, so a plain <c>USING L1</c> never reaches it.</summary>
    private void CheckUsingByReference(CobolParserCore.UsingByReferenceContext ctx)
    {
        Check(Constructs.PdHeaderByReference2002, "the PROCEDURE DIVISION USING BY REFERENCE phrase");
        if (ctx.OPTIONAL() is not null)
            Check(Constructs.OmittedArguments2002, "the OPTIONAL formal parameter");
    }

    /// <summary>Site 2: the COMPUTE Format 2 RHS (ISO §2023:14.9.8). The F1 arithmetic alternative has no
    /// <c>booleanExpression</c>.</summary>
    private void CheckComputeStatement(CobolParserCore.ComputeStatementContext ctx)
    {
        BooleanOperatorGate.Check(Edition, Sink, ctx.booleanExpression());
    }

    /// <summary>A paragraph-name or a section-name may be written in digits alone (§2023:8.3.2.2: every other user-defined word
    /// "shall contain at least one basic letter or extended letter"), and such a name reaches the tree as an integer token, never
    /// as a <c>cobolWord</c>. It is a COBOL word all the same, so the length limit is asked of it here, its definition, its
    /// references and their qualifier alike.</summary>
    private void CheckProcedureName(CobolParserCore.ProcedureNameContext ctx)
    {
        foreach (var digits in ctx.INTEGERLIT()) words.CheckNumericName(digits.Symbol);
    }
}
