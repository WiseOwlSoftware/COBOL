// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Validation.EditionGates;

/// <summary>The edition gate of <c>CobolReportWriter.g4</c>: the report description and report group description entries.</summary>
internal sealed class ReportWriterConstructGate(ConformanceWalk walk) : ConstructGate(walk)
{
    /// <inheritdoc/>
    public override void Register(ConstructGateMap map)
    {
        map.On<CobolParserCore.ReportPresentWhenClauseContext>(CheckReportPresentWhenClause);
        map.On<CobolParserCore.ReportVaryingClauseContext>(CheckReportVaryingClause);
        map.On<CobolParserCore.ReportColumnClauseContext>(CheckReportColumnClause);
        map.On<CobolParserCore.ReportSourceClauseContext>(CheckReportSourceClause);
        map.On<CobolParserCore.ReportGroupEntryContext>(CheckReportGroupEntry);
        map.On<CobolParserCore.ReportGroupTypeContext>(CheckReportGroupType);
        map.On<CobolParserCore.ReportControlNameContext>(CheckReportControlName);
        map.On<CobolParserCore.ReportControlClauseContext>(CheckReportControlClause);
        map.On<CobolParserCore.ReportSumResetContext>(CheckReportSumReset);
        map.On<CobolParserCore.ReportRelativeSignContext>(CheckReportRelativeSign);
        map.On<CobolParserCore.ReportLineClauseContext>(CheckReportLineClause);
        map.On<CobolParserCore.ReportLineOperandContext>(CheckReportLineOperand);
        map.On<CobolParserCore.ReportNextGroupClauseContext>(CheckReportNextGroupClause);
        map.On<CobolParserCore.ReportSumClauseContext>(CheckReportSumClause);
        map.On<CobolParserCore.ReportSumGroupContext>(CheckReportSumGroup);
        map.On<CobolParserCore.ReportCodeClauseContext>(CheckReportCodeClause);
        map.On<CobolParserCore.ReportPageClauseContext>(CheckReportPageClause);
        map.On<CobolParserCore.ReportPageSubclauseContext>(CheckReportPageSubclause);
    }

    /// <summary>The report-group PRESENT WHEN clause (ISO §2023:13.18.41 Format 1) — a COBOL-2002
    /// introduction (the 2002 RW modernization; PRESENT itself is §2023:8.9-reserved "added 2002").
    /// Recognition-based: the rule is report-section-exclusive (never shared with data/screen entries), and
    /// the binder drops the condition on its own staging paths, so recognition is the drop-proof home.</summary>
    private void CheckReportPresentWhenClause(CobolParserCore.ReportPresentWhenClauseContext ctx)
    {
        Check(Constructs.ReportPresentWhen2002, "the PRESENT WHEN clause (report group description)");
    }

    /// <summary>The report-group VARYING clause (ISO §2023:13.18.64) — a COBOL-2002 introduction
    /// (the repetition-counter half of the 2002 RW modernization). Recognition-based; report-section-exclusive
    /// rule. The §2023:13.18.64.3 SRs stay bind-time (COBOL1559).</summary>
    private void CheckReportVaryingClause(CobolParserCore.ReportVaryingClauseContext ctx)
    {
        Check(Constructs.ReportVarying2002, "the VARYING clause (report group description)");
    }

    /// <summary>The 2002 COLUMN-clause forms (ISO §2023:13.18.14 Format 1): more than one operand
    /// (the SR10 "multiple COLUMN clause"), a relative PLUS operand, the COL/COLS/COLUMNS/NUMBERS/ARE
    /// spellings, or the LEFT/CENTER/RIGHT alignment phrase (§2023:13.18.14.4 GR6) — the COBOL-85
    /// form was exactly <c>COLUMN NUMBER IS integer-1</c>. ARE needs no test of its own: the grammar admits it
    /// only after COLUMNS, COLS or NUMBERS (§2023:13.18.14.3 SR4), each of which is tested. Fires at
    /// most once per written clause, naming the form that made it 2002; report-section-exclusive rule.</summary>
    private void CheckReportColumnClause(CobolParserCore.ReportColumnClauseContext ctx)
    {
        string? form = ctx.reportColumnOperand().Length > 1 ? "the multiple COLUMN clause form"
            : ctx.reportColumnOperand().Any(o => o.reportRelativeSign() is not null) ? "the relative (PLUS) COLUMN operand"
            : ctx.reportColumnAlignment() is { } aligned   // the §2023:13.18.14.4 GR6 alignment phrase
                ? $"the {WrittenSource.Of(aligned).ToUpperInvariant()} alignment word of the COLUMN clause"
            : (ctx.COL() ?? ctx.COLS() ?? ctx.COLUMNS() ?? ctx.NUMBERS()) is { } spelled
                ? $"the {WrittenSource.Of(spelled).ToUpperInvariant()} spelling of the COLUMN clause"
            : null;
        if (form is not null)
            Check(Constructs.ReportMultiColumn2002, form + " (report group description)");
    }

    /// <summary>The 2002 SOURCE-clause forms (ISO §2023:13.18.53.2): more than one operand (the SR6
    /// multi-operand form, distributed over the entry's repetitions by §2023:13.18.53.4 GR4) or the SOURCES/ARE
    /// spellings — the COBOL-85 form was exactly <c>SOURCE IS identifier-1</c>, matching the single-operand
    /// LINE and COLUMN clauses it repeats with. Fires at most once per written clause; report-section-exclusive
    /// rule, so recognition is the drop-proof home (the CheckReportColumnClause precedent).</summary>
    private void CheckReportSourceClause(CobolParserCore.ReportSourceClauseContext ctx)
    {
        if (ctx.SOURCES() is not null || ctx.ARE() is not null || ctx.reportValueOperand().Length > 1)
            Check(Constructs.ReportMultiSource2002, "the multiple SOURCE operand / SOURCES clause forms (report group description)");
        // The COBOL-85 operand is `identifier-1` alone: any other operand — an arithmetic
        // expression, a function, a literal, even a parenthesized identifier — is §2023:13.18.53.2's
        // arithmetic-expression-1, and so is the rounded phrase (§2023:13.18.53.3 SR3). The SUM clause shares the
        // operand production but not this clause's edition history, so it is not asked here.
        // A function-identifier or method invocation written as the whole operand is identifier-1, not an
        // expression (§2023:15.2; §1985:IV.4.3.8.3.3 SR3 admits an alphanumeric function wherever an identifier is):
        // whether it is the 2002 function operand depends on its category, which only the bind
        // knows, so the bound arm asks it (GateReportSourceFunctions).
        if (ctx.reportValueOperand().Any(o => SoleOperand.DataRef(o.arithmeticExpression()) is null
                                              && SoleOperand.TemporaryIdentifier(o.arithmeticExpression()) is null))
            Check(Constructs.ReportSourceExpression2002, "an arithmetic expression or function as a SOURCE operand (report group description)");
        if (ctx.roundedPhrase() is not null)
            Check(Constructs.ReportSourceRounded2002, "the ROUNDED phrase of the SOURCE clause (report group description)");
    }

    /// <summary>The word FILLER as a report group description entry's name (ISO §2023:13.18.20.3 SR3, §2023:13.18.20.4 GR1):
    /// ANSI X3.23-1985's entry is <c>level-number [data-name-1]</c>, an unnamed entry written by
    /// omitting the name, and ISO/IEC 1989:2002 Annex F.2 item 53 allows FILLER "in the report section". The data
    /// description entry's FILLER is COBOL-85 and is not asked (<c>dataDescriptionEntry</c> is another rule).
    /// Fires once per written entry; report-section-exclusive rule, so recognition is the drop-proof home.</summary>
    private void CheckReportGroupEntry(CobolParserCore.ReportGroupEntryContext ctx)
    {
        if (ctx.dataName()?.FILLER() is not null)
            Check(Constructs.ReportFiller2002, "the word FILLER as a report group description entry name");
    }

    /// <summary>The CONTROL HEADING / CONTROL FOOTING operand of the TYPE clause (ISO §2023:13.18.57.2 Format 2).
    /// §1985:XIII.3.20.2 (the TYPE clause, printed folio XIII-55) braces it, {CONTROL HEADING | CH} {data-name-1 | FINAL}, so at COBOL-85 the
    /// operand is required and OR PAGE does not exist (ISO/IEC 1989:2002 Annex F.2 item 87 adds it); the ON / FOR word
    /// is <see cref="CheckReportControlName"/>'s. Fires once per written form; report-section-exclusive rule.</summary>
    private void CheckReportGroupType(CobolParserCore.ReportGroupTypeContext ctx)
    {
        bool control = ctx.CH() is not null || ctx.CF() is not null || ctx.CONTROL() is not null;
        if (control && ctx.reportControlName() is null)
            Check(Constructs.ReportControlOperandForms2002,
                $"TYPE {WrittenSource.Of(ctx)} without its control operand (report group description)");
        if (ctx.OR() is { } orWord)
        {
            using var _ = Sink.At(orWord.Symbol);
            Check(Constructs.ReportControlOperandForms2002, "the OR PAGE phrase of TYPE CONTROL HEADING (report group description)");
        }
    }

    /// <summary>The optional word ON or FOR before a TYPE clause's control operand (ISO §2023:13.18.57.2 Format 2):
    /// §1985:XIII.3.20.2 prints the operand alone.</summary>
    private void CheckReportControlName(CobolParserCore.ReportControlNameContext ctx)
    {
        if ((ctx.ON() ?? ctx.FOR()) is { } word)
        {
            using var _ = Sink.At(word.Symbol);
            Check(Constructs.ReportControlOperandForms2002,
                $"the word {WrittenSource.Of(word).ToUpperInvariant()} before a TYPE clause's control operand (report group description)");
        }
        if (ctx.dataReference() is { } name)
            CheckCobol85ControlName(name, "TYPE clause's control operand (report group description)", mayBeQualified: false);
    }

    /// <summary>The CONTROL clause of a report description entry (ISO §2023:13.18.16). Its crossed spellings CONTROL ARE and
    /// CONTROLS IS are COBOL-2002: §2023:13.18.16.3 SR1 ("CONTROL and CONTROLS are synonyms") with §2023:5.3.2 lets either word
    /// stand in either alternative of the {CONTROL IS | CONTROLS ARE} brace, and §1985:XIII.3.7.2 prints the brace with no
    /// synonym rule (kb/Work PB7608). Each data-name-1 is a control name, asked by <see cref="CheckCobol85ControlName"/>.</summary>
    private void CheckReportControlClause(CobolParserCore.ReportControlClauseContext ctx)
    {
        if ((ctx.CONTROL() is not null && ctx.ARE() is not null) || (ctx.CONTROLS() is not null && ctx.IS() is not null))
            Check(Constructs.ReportControlSynonymSpellings2002,
                $"the {(ctx.CONTROL() is not null ? "CONTROL ARE" : "CONTROLS IS")} spelling of the CONTROL clause (report description)");
        foreach (var name in ctx.dataReference())
            CheckCobol85ControlName(name, "CONTROL clause operand (report description)", mayBeQualified: true);
    }

    /// <summary>⛔ THE 1985 FORM OF A CONTROL NAME, ASKED IN ONE PLACE FOR EVERY CLAUSE THAT WRITES ONE:
    /// the CONTROL clause's data-name-1, the TYPE clause's CONTROL HEADING / CONTROL FOOTING operand and the SUM
    /// clause's RESET ON operand. §1985:III.2: a 'data-name' "must not be reference-modified, subscripted, or qualified unless
    /// specifically permitted by the rules of the format". The CONTROL clause permits qualification (§1985:XIII.3.7.3 SR1,
    /// "Data-name-1 may be qualified"); the printed TYPE clause (folio XIII-55) permits nothing, its §1985:XIII.3.20.3 SR4
    /// asking only that the operand "must be specified in the CONTROL clause of the corresponding report description entry",
    /// and neither does the SUM clause (§1985:XIII.3.19.3 SR4: "Data-name-2 must be one of the data-names specified in the
    /// CONTROL clause for this report"), so <paramref name="mayBeQualified"/> is the clause's answer. ISO/IEC 1989:2002 adds
    /// reference modification to all three (13.16.15.2 SR4, 13.16.55.2 SR10, 13.16.52.2 SR7) and qualification to the TYPE
    /// and RESET operands (13.16.55.2 SR10, 13.16.52.2 SR7; §2023:13.18.57.3 SR10 and §2023:13.18.54.3 SR8 the same). So the
    /// reference modifier and a qualifier where the clause permits none are 2002 forms, read where every reference reads them
    /// (<c>ReferenceResolver.ReadWritten</c>: a modifier on the word or on a qualifier, <c>WS-KEY OF WS-REC (1:1)</c>). A
    /// subscript is not asked: a subscripted control name is refused at every edition (COBOL1699, COBOL0899), so a 2002
    /// refusal beside it would name an edition that does not admit it either.</summary>
    private void CheckCobol85ControlName(CobolParserCore.DataReferenceContext name, string where, bool mayBeQualified)
    {
        var written = ReferenceResolver.ReadWritten(name);
        using var _ = Sink.At(name);
        if (written.IsReferenceModified)
            Check(Constructs.ReportControlReferenceModification2002, $"the reference-modified {where} {WrittenSource.Of(name)}");
        if (!mayBeQualified && written.Qualifiers.Count > 0)
            Check(Constructs.ReportControlNameQualification2002, $"the qualified {where} {WrittenSource.Of(name)}");
    }

    /// <summary>The RESET ON operand of the SUM clause (§1985:XIII.3.19.2 data-name-2), a control name asked
    /// by <see cref="CheckCobol85ControlName"/> with no qualification permitted (§1985:XIII.3.19.3 SR4 gives none). RESET ON
    /// FINAL names no data item and is not asked.</summary>
    private void CheckReportSumReset(CobolParserCore.ReportSumResetContext ctx)
    {
        if (ctx.dataReference() is { } name)
            CheckCobol85ControlName(name, "SUM clause's RESET operand (report group description)", mayBeQualified: false);
    }

    /// <summary>The '+' symbol for PLUS in a relative LINE or NEXT GROUP operand (ISO §2023:13.18.35.3 SR1, §2023:13.18.37.3
    /// SR2: "PLUS and + are synonyms"): ANSI X3.23-1985 prints the word alone and ISO/IEC 1989:2002
    /// Annex F.2 item 115 lists "PLUS or MINUS can be the symbol '+' or '-'". The ONE production
    /// <c>reportRelativeSign</c> is every relative operand's spelling, so ONE visit is every clause's
    /// gate. A COLUMN operand is not asked: its relative form is whole a 2002 introduction, gated at the clause
    /// (<c>CheckReportColumnClause</c>), and a second COBOL0900 would say the same thing twice.</summary>
    private void CheckReportRelativeSign(CobolParserCore.ReportRelativeSignContext ctx)
    {
        if (ctx.PLUS() is not null && ctx.Parent is not CobolParserCore.ReportColumnOperandContext)
            Check(Constructs.ReportPlusSymbol2002, "the '+' symbol for PLUS in a relative report operand");
    }

    /// <summary>The 2002 LINE-clause forms (ISO §2023:13.18.35 Format 1): more than one operand
    /// (the SR10 "multiple LINE clause") or the LINES/NUMBERS/ARE spellings — the COBOL-85 form was
    /// <c>LINE NUMBER IS</c> with ONE operand. Fires at most once per written clause, naming the form that made
    /// it 2002 — a single-operand <c>LINES 3</c> is reported as the LINES spelling, never as a multiple LINE
    /// clause; report-section-exclusive rule.</summary>
    private void CheckReportLineClause(CobolParserCore.ReportLineClauseContext ctx)
    {
        string? form = ctx.reportLineOperand().Length > 1 ? "the multiple LINE clause form"
            : (ctx.LINES() ?? ctx.NUMBERS() ?? ctx.ARE()) is { } spelled
                ? $"the {WrittenSource.Of(spelled).ToUpperInvariant()} spelling of the LINE clause"
            : null;
        if (form is not null)
            Check(Constructs.ReportMultiLine2002, form + " (report group description)");
    }

    /// <summary>A LINE operand of NEXT PAGE with no integer: §1985:XIII.3.15.2 prints
    /// <c>LINE NUMBER IS {integer-1 [ON NEXT PAGE] | PLUS integer-2}</c>, so every COBOL-85 line is established by an
    /// integer (§1985:XIII.3.15.4 GR1); ISO/IEC 1989:2002 13.16.33.1 Format 1 adds the third alternative
    /// <c>ON NEXT PAGE</c>. Fires once per written operand; report-section-exclusive rule.</summary>
    private void CheckReportLineOperand(CobolParserCore.ReportLineOperandContext ctx)
    {
        if (ctx.NEXT() is not null && ctx.integerOperand() is null)
            Check(Constructs.ReportLineNextPage2002, "a LINE operand of NEXT PAGE with no integer (report group description)");
    }

    /// <summary>The WITH RESET phrase of NEXT GROUP NEXT PAGE: §1985:XIII.3.16.2 prints
    /// <c>NEXT GROUP IS {integer-1 | PLUS integer-2 | NEXT PAGE}</c>, and ISO/IEC 1989:2002 Annex F.2 item 115 lists
    /// "WITH RESET phrase added to NEXT PAGE". Fires once per written clause.</summary>
    private void CheckReportNextGroupClause(CobolParserCore.ReportNextGroupClauseContext ctx)
    {
        if (ctx.RESET() is { } reset)
        {
            using var _ = Sink.At(reset.Symbol);
            Check(Constructs.ReportNextPageReset2002, "the WITH RESET phrase of NEXT GROUP NEXT PAGE (report group description)");
        }
    }

    /// <summary>The 2002 forms of the SUM clause. §1985:XIII.3.19.2 prints
    /// <c>{SUM {identifier-1}... [UPON {data-name-1}...]}... [RESET ON {data-name-2 | FINAL}]</c>: no OF, no ROUNDED,
    /// and an addend that is an identifier (§1985:XIII.3.19.3 SR1: "Identifier-1 must reference a numeric data item";
    /// a numeric function is not one, §1985:IV.4.3.8.3.3 SR4 confining it to an arithmetic expression). ISO/IEC
    /// 1989:2002 13.16.52.1 adds the three, and Annex F.2 item 115 lists "SUM clause has many changes". The ROUNDED
    /// phrase closes the whole clause, so it is asked here; OF and the addends are each group's
    /// (<see cref="CheckReportSumGroup"/>).</summary>
    private void CheckReportSumClause(CobolParserCore.ReportSumClauseContext ctx)
    {
        if (ctx.roundedPhrase() is { } rounded)
        {
            using var _ = Sink.At(rounded);
            Check(Constructs.ReportSumForms2002, "the ROUNDED phrase of the SUM clause (report group description)");
        }
    }

    /// <summary>The word OF after SUM, and an addend that is not an identifier (an arithmetic expression, a literal, a
    /// figurative constant or a function), in one SUM group (<see cref="CheckReportSumClause"/>
    /// carries the rule). Fires at most once per written group, naming the first 2002 form it holds.</summary>
    private void CheckReportSumGroup(CobolParserCore.ReportSumGroupContext ctx)
    {
        string? form = ctx.OF() is not null ? "the word OF after SUM"
            : ctx.reportValueOperand().Any(o => SoleOperand.DataRef(o.arithmeticExpression()) is null)
                ? "a SUM addend that is not an identifier (an arithmetic expression, literal or function)"
            : null;
        if (form is not null)
            Check(Constructs.ReportSumForms2002, form + " (report group description)");
    }

    /// <summary>The word IS of the RD CODE clause: §1985:XIII.3.6.2 prints <c>CODE literal-1</c>;
    /// ISO/IEC 1989:2002 13.16.12.1 prints <c>CODE IS {literal-1 | identifier-1}</c>. The identifier operand is its
    /// own syntax rule's refusal at COBOL-85 (COBOL2713, ReportDescriptionBinder.BindCodeClause).</summary>
    private void CheckReportCodeClause(CobolParserCore.ReportCodeClauseContext ctx)
    {
        if (ctx.IS() is { } word)
        {
            using var _ = Sink.At(word.Symbol);
            Check(Constructs.ReportCodeIs2002, "the word IS of the CODE clause (report description)");
        }
    }

    /// <summary>The page width and the omitted page limit of the RD PAGE clause. §1985:XIII.3.8.2
    /// prints <c>PAGE [LIMIT IS | LIMITS ARE] integer-1 [LINE | LINES]</c> and its phrases: integer-1 is required and
    /// there is no width; ISO/IEC 1989:2002 13.16.37.1 adds <c>integer-2 {COLS | COLUMNS}</c>, and its SR2 lets either
    /// integer stand alone. Only PAGE is underlined in the 1985 bracket (the PDF page rendered), so <c>PAGE IS 20</c> and
    /// <c>PAGE LIMIT 20</c> are COBOL-85 and are not asked. The phrases are
    /// <see cref="CheckReportPageSubclause"/>'s.</summary>
    private void CheckReportPageClause(CobolParserCore.ReportPageClauseContext ctx)
    {
        if (ctx.reportPageWidth() is { } width)
        {
            using var _ = Sink.At(width);
            Check(Constructs.ReportPageForms2002, (ctx.integerOperand() is null
                ? "the PAGE clause without its page limit" : "the page width (COLS or COLUMNS) of the PAGE clause")
                + " (report description)");
        }
    }

    /// <summary>The 2002 forms of a PAGE clause phrase: §1985:XIII.3.8.2 prints
    /// <c>[HEADING integer-2] [FIRST DETAIL integer-3] [LAST DETAIL integer-4] [FOOTING integer-5]</c>, with no LAST
    /// CONTROL HEADING phrase, no DE or CH abbreviation and no IS before the integer; ISO/IEC 1989:2002 13.16.37.1 adds
    /// the three, its SR1 "FIRST DE is synonymous with FIRST DETAIL, LAST CH is synonymous with LAST CONTROL HEADING".
    /// Fires at most once per written phrase, naming the first 2002 form it holds.</summary>
    private void CheckReportPageSubclause(CobolParserCore.ReportPageSubclauseContext ctx)
    {
        string? form = (ctx.CONTROL() ?? ctx.CH()) is not null ? "the LAST CONTROL HEADING phrase"
            : ctx.DE() is not null ? "the DE abbreviation of DETAIL"
            : ctx.IS() is not null ? "the word IS before a phrase's integer"
            : null;
        if (form is not null)
            Check(Constructs.ReportPageForms2002, form + " of the PAGE clause (report description)");
    }
}
