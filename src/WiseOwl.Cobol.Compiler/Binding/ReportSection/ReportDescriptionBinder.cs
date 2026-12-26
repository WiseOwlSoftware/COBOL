// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.ReportSection;


using Core = CobolParserCore;
using WiseOwl.Cobol.Runtime;

/// <summary>
/// ⛔ THE BIND-PHASE RULES OF THE RD ENTRY'S OWN CLAUSES (DESIGN-architecture-review.md §8.3 (12), step 5): PAGE with the §2023:13.18.39.4
/// GR3 defaults and the GR5 page width, the PAGE integers' screen, CODE's capture and its literal screens, the CONTROL operands' capture
/// (through the one capture the driver shares, <see cref="ReportControlOperands"/>) and GLOBAL. The RD's post-build rules belong to the
/// resolve phase and stay with the driver. The report section's binder asks <see cref="BindReportDescriptionClauses"/> for each RD.
/// </summary>
internal sealed class ReportDescriptionBinder(DataBinder host, ReportScope scope, ReportControlOperands controls) : ReportSectionPart(host, scope)
{
    /// <summary>The one capture of an operand that names a control, which the driver shares.</summary>
    private readonly ReportControlOperands _controls = controls;

    /// <summary>The syntax rule that CODE's literal-1 shall be an alphanumeric literal (§2023:13.18.12.3 SR1), in the edition in force; at
    /// COBOL-85 it is the rule that asks for a two-character nonnumeric literal (kb/Work PB4950).</summary>
    private string CodeLiteralRule => Edition.Edition.CiteByChain("§2023:13.18.12.3 SR1", y2002: "§2002:13.16.12.2 SR1", y2014: "§2014:13.18.12.2 SR1");

    /// <summary>Bind one RD entry's description clauses: PAGE geometry (§2023:13.18.39) with the GR3 defaults,
    /// CONTROL (§2023:13.18.16), GLOBAL (§2023:13.18.27 on an RD); CODE (§2023:13.18.12) stages loud.</summary>
    internal void BindReportDescriptionClauses(Core.ReportDescriptionEntryContext rd, ReportModel model)
    {
        bool heading = false, firstDetail = false, lastControlHeading = false, lastDetail = false, footing = false;
        // §2023:13.14.2 prints each clause in its own bracket with no ellipsis; §2023:13.14.3 SR2 licenses any ORDER, never a
        // repeat (COBOL2423 — the grammar's `reportDescriptionClause*` admits both).
        var rdClauses = rd.reportDescriptionClause();
        string rdWhere = $"RD '{model.DisplayName}'";
        UnrepeatedElements.AtMostOnce(Edition, rdClauses.Count(c => c.globalClause() is not null), rdWhere,
            "the GLOBAL clause", Edition.Edition.CiteRule("§1985:XIII.3.5.2", "§2023:13.14.2", y2002: "§2002:13.12.1", y2014: "§2014:13.14.1"));
        UnrepeatedElements.AtMostOnce(Edition, rdClauses.Count(c => c.reportCodeClause() is not null), rdWhere,
            "the CODE clause", Edition.Edition.CiteRule("§1985:XIII.3.5.2", "§2023:13.14.2", y2002: "§2002:13.12.1", y2014: "§2014:13.14.1"));
        UnrepeatedElements.AtMostOnce(Edition, rdClauses.Count(c => c.reportControlClause() is not null), rdWhere,
            "the CONTROL clause", Edition.Edition.CiteRule("§1985:XIII.3.5.2", "§2023:13.14.2", y2002: "§2002:13.12.1", y2014: "§2014:13.14.1"));
        UnrepeatedElements.AtMostOnce(Edition, rdClauses.Count(c => c.reportPageClause() is not null), rdWhere,
            "the PAGE clause", Edition.Edition.CiteRule("§1985:XIII.3.5.2", "§2023:13.14.2", y2002: "§2002:13.12.1", y2014: "§2014:13.14.1"));
        foreach (var clause in rdClauses)
        {
            // §2023:13.18.27.3 SR1e) — the report-name is a global name. The containment half (visibility in contained
            // programs, §2023:13.18.27.4 GR1/GR2, and the declarative a contained GENERATE selects, §2023:14.9.49.4 GR4) is
            // CompilationGroupBinder's inheritance walk and the emitter's GR4 selector.
            if (clause.globalClause() is not null)
                model.IsGlobal = true;
            else if (clause.reportCodeClause() is { } code)
            {
                model.CodeWritten = true;
                model.Code = BindCodeClause(code, model);
            }
            else if (clause.reportControlClause() is { } ctl)
            {
                // Operand order IS the hierarchy, major→minor (§2023:13.18.16.4 GR1); FINAL is the highest level (GR2).
                int clauseStart = model.Controls.Count;   // a repeated CONTROL clause is COBOL2423 above
                for (int i = 0; i < ctl.ChildCount; i++)
                    switch (ctl.GetChild(i))
                    {
                        case Antlr4.Runtime.Tree.ITerminalNode t when t.Symbol.Type == CobolLexer.FINAL:
                            // ⛔ THE GENERAL FORMAT, not a syntax rule: §2023:13.18.16.2 prints
                            // `FINAL [ data-name-1 ] …` — FINAL once, FIRST, the ellipsis on the data-name bracket
                            // alone (§2023:5.2.7). The grammar's `(FINAL | dataReference)+` admits FINAL anywhere and
                            // any number of times; before this screen `CONTROLS ARE FINAL FINAL CX` built a second
                            // FINAL level that could never break, and `CONTROL CX FINAL` made FINAL the MINOR
                            // level — contradicting GR2 — so TERMINATE printed CF FINAL before CF CX.
                            if (model.Controls.Count > clauseStart)
                                Edition.Error(DiagnosticCatalog.ReportControlFinalPlacement, $"RD '{model.DisplayName}': "
                                    + (model.Controls.Skip(clauseStart).Any(c => c.IsFinal)
                                        ? "FINAL is written more than once in the CONTROL clause"
                                        : $"FINAL is written after the data-name '{model.Controls[^1].Display}'")
                                    + $" — {Edition.Edition.CiteRule("§1985:XIII.3.7.2", "§2023:13.18.16.2", y2002: "§2002:13.16.15.1", y2014: "§2014:13.18.16.1")} admits FINAL once, as the first operand (`FINAL "
                                    + $"[ data-name-1 ] …`, {Edition.Edition.Cite("§1985:XIII.3.7.2", "§2023:5.2.7", y2002: "§2002:5.1.6", y2014: "§2014:5.2.6")}), and {Edition.Edition.Cite("§1985:XIII.3.7.4 GR1", "§2023:13.18.16.4 GR2", y2002: "§2002:13.16.15.3 GR2", y2014: "§2014:13.18.16.3 GR2")} makes it the highest level");
                            model.Controls.Add(new ReportControlModel { IsFinal = true });
                            break;
                        case Core.DataReferenceContext dref:
                            model.Controls.Add(new ReportControlModel
                            {
                                Operand = _controls.ControlOperandRef(dref, DiagnosticCatalog.ReportControlOperandShape,
                                    $"RD '{model.DisplayName}': CONTROL operand", new("§1985:XIII.3.7.3 SR1", "§2023:13.18.16.3 SR4", "§2002:13.16.15.2 SR4", "§2014:13.18.16.2 SR4")),
                            });
                            break;
                    }
                // §2023:13.18.16.3 SR6 — "Data-name-1 shall be unique in any given CONTROL clause." Uniqueness is of
                // the WRITTEN reference: SR6's own second sentence permits two operands to "refer to the same
                // physical data item or to overlapping data items", so the referenced ITEM cannot be what
                // distinguishes them, and SR10/SR8 could not name a level unambiguously if it were.
                // COBOL-2002 and later only: §1985:XIII.3.7.3 SR2 asks the opposite question — "Each recurrence of data-name-1
                // must identify a different data item" — of the RESOLVED items (ResolveReports, ScreenControlItemsDistinct).
                for (int i = 1; DialectBehaviors.IsActive(DialectBehavior.ReportControlOperandUniqueness, Edition.DialectLevel) && i < model.Controls.Count; i++)
                    if (model.Controls[i].Operand is { } later)
                        for (int j = 0; j < i; j++)
                            if (model.Controls[j].Operand is { } earlier && earlier.SameOperandAs(later))
                            {
                                Edition.Error(DiagnosticCatalog.ReportControlOperandShape, $"RD '{model.DisplayName}': CONTROL operand "
                                    + $"'{later}' appears twice: data-name-1 shall be unique in any given CONTROL "
                                    + "clause (ISO §2023:13.18.16.3 SR6). Two operands may refer to the same item or to "
                                    + "overlapping data — write them as distinct references (a qualification or a "
                                    + "reference modification), never as the same one twice.");
                                break;
                            }
            }
            else if (clause.reportPageClause() is { } page)
            {
                // §2023:13.18.39.4 GR2a — integer-1 is the page limit, and "If integer-1 is not specified, the report
                // consists of a single page of indefinite length": a PAGE clause that gives only integer-2 (the page
                // width, GR2b) leaves the report UNPAGED. GR5 — "If integer-2 is omitted, a value of 999 is assumed
                // for the page width": ReportModel.PageWidth already holds that default (none at COBOL-85).
                // Every integer of the clause is a literal position, so an integer constant-name stands there
                // (§2023:13.10.3 SR2) — read through the ONE reader; a refused integer is no page dimension
                // (ReportModel.PageRefused, or no page width), so no rule measures a line or a column by it.
                int? writtenLimit = null;   // null: not written, or refused (the compile has already failed)
                if (page.integerOperand() is { } limit)
                {
                    model.Paged = true;
                    writtenLimit = _d.IntegerOperands.IntegerOperandValue(limit, rdWhere);
                    model.PageLimit = writtenLimit ?? IntegerOperandConstants.RecoveredIntegerOperand;
                    model.PageRefused = writtenLimit is null;
                }
                if (page.reportPageWidth() is { } width)
                {
                    model.PageWidth = _d.IntegerOperands.IntegerOperandValue(width.integerOperand(), rdWhere);
                    model.PageWidthWritten = true;
                }
                // §2023:13.18.39.2 prints each phrase in its own bracket with no ellipsis; SR4 licenses any ORDER,
                // never a repeat (COBOL2423).
                var subs = page.reportPageSubclause();
                foreach (var phrase in Enum.GetValues<PagePhrase>())
                    UnrepeatedElements.AtMostOnce(Edition, subs.Count(s => PagePhraseOf(s) == phrase), rdWhere,
                        $"the PAGE clause's {PagePhraseWords(phrase)} phrase", Edition.Edition.CiteRule("§1985:XIII.3.8.2", "§2023:13.18.39.2", y2002: "§2002:13.16.37.1", y2014: "§2014:13.18.39.1"));
                // §2023:13.18.39.3 SR3 — "The HEADING, FIRST DETAIL, LAST CONTROL HEADING, LAST DETAIL, or FOOTING
                // phrase may be specified only if integer-1 is specified." Each phrase subdivides the page
                // (GR2c–GR2g) and a report with no page limit has no page to subdivide.
                if (page.integerOperand() is null && subs.Length > 0)
                    Edition.Error(DiagnosticCatalog.ReportPagePhraseWithoutLimit, $"{rdWhere}: the PAGE clause "
                        + $"specifies {string.Join(", ", subs.Select(s => PagePhraseWords(PagePhraseOf(s))).Distinct())} "
                        + "but no integer-1 (the page limit): "
                        + Edition.Edition.Cite(
                            "the general format prints integer-1 as a required element of the clause, with those phrases after "
                            + "it (§1985:XIII.3.8.2)",
                            "those phrases may be specified only if integer-1 is specified (ISO §2023:13.18.39.3 SR3)",
                                y2002: "those phrases may be specified only if integer-1 is specified (ISO §2002:13.16.37.2 SR3)",
                                y2014: "those phrases may be specified only if integer-1 is specified (ISO §2014:13.18.39.2 SR3)"));
                var writtenPhrases = new List<(PagePhrase Phrase, int Value, Core.ReportPageSubclauseContext Ctx)>();
                foreach (var sub in subs)
                {
                    int? written = _d.IntegerOperands.IntegerOperandValue(sub.integerOperand(), rdWhere);
                    int v = written ?? IntegerOperandConstants.RecoveredIntegerOperand;
                    if (written is { } w) writtenPhrases.Add((PagePhraseOf(sub), w, sub));
                    else model.PageRefused = true;
                    switch (PagePhraseOf(sub))
                    {
                        case PagePhrase.Heading: model.Heading = v; heading = true; break;
                        case PagePhrase.FirstDetail: model.FirstDetail = v; firstDetail = true; break;
                        case PagePhrase.LastControlHeading: model.LastControlHeading = v; lastControlHeading = true; break;
                        case PagePhrase.LastDetail: model.LastDetail = v; lastDetail = true; break;
                        case PagePhrase.Footing: model.Footing = v; footing = true; break;
                    }
                }
                ScreenReportPageIntegers(model, page, writtenLimit, writtenPhrases);
            }
        }
        if (!model.Paged) return;
        // The §2023:13.18.39.4 GR3 defaults:
        if (!heading) model.Heading = 1;                                              // GR3a
        if (!firstDetail) model.FirstDetail = model.Heading;                          // GR3b
        if (!lastDetail) model.LastDetail = footing ? model.Footing : model.PageLimit;   // GR3d
        if (!lastControlHeading)                                                      // GR3c
            model.LastControlHeading = lastDetail ? model.LastDetail
                : footing ? model.Footing : model.PageLimit;
        if (!footing) model.Footing = lastDetail ? model.LastDetail : model.PageLimit;   // GR3e
    }

    /// <summary>⛔ THE PAGE CLAUSE'S INTEGER RULES (ISO §2023:13.18.39.3 SR5, SR6), asked of the WRITTEN
    /// integers before the §2023:13.18.39.4 GR3 defaults exist — a default is the programmer's integer copied, so asking
    /// after it would report one fault twice, and SR6 says "wherever specified".
    /// <list type="bullet">
    /// <item>SR5 — "Integer-1 shall not exceed 9999."</item>
    /// <item>SR6, second sentence — "Integer-3, integer-4, integer-5, integer-6, integer-7, and integer-1 shall be
    /// greater than zero. Wherever specified, they shall be in ascending order, with equality allowed." The order is
    /// the HEADING, FIRST DETAIL, LAST CONTROL HEADING, LAST DETAIL, FOOTING integers and then the page limit
    /// (<see cref="PagePhrase"/>'s declaration order), compared pairwise over the ones written, so an omitted phrase
    /// is skipped and never invents a bound. (The "greater than zero" half is IntegerOperandPass, COBOL2386.)</item>
    /// </list>
    /// An operand a rule has already refused (a constant-name that names no integer) is not in the list, so a
    /// recovered value never trips an ordering rule.</summary>
    private void ScreenReportPageIntegers(ReportModel model, Core.ReportPageClauseContext page, int? limit,
        List<(PagePhrase Phrase, int Value, Core.ReportPageSubclauseContext Ctx)> phrases)
    {
        if (limit is > MaxPageLimit && page.integerOperand() is { } limitCtx)
        {
            model.PageRefused = true;
            using var at = Edition.At(limitCtx);
            Edition.Error(DiagnosticCatalog.ReportPageClauseRule, $"RD '{model.DisplayName}': the page limit {limit} exceeds "
                + $"{MaxPageLimit}; " + Edition.Edition.Cite(
                    "integer-1 must not exceed three significant digits in length (§1985:XIII.3.8.3 SR2)",
                    $"integer-1 shall not exceed {MaxPageLimit} (ISO §2023:13.18.39.3 SR5)",
                        y2002: $"integer-1 shall not exceed {MaxPageLimit} (ISO §2002:13.16.37.2 SR5)",
                        y2014: $"integer-1 shall not exceed {MaxPageLimit} (ISO §2014:13.18.39.2 SR5)"));
        }
        // §1985:XIII.3.8.3 SR2 — "Integer-1 must not exceed three significant digits in length."
        else if (limit is { } written && ExceedsThreeSignificantDigits85(written) && page.integerOperand() is { } limit85Ctx)
        {
            model.PageRefused = true;
            using var at = Edition.At(limit85Ctx);
            Edition.Error(DiagnosticCatalog.ReportPageClauseRule, $"RD '{model.DisplayName}': the page limit {limit} has more than "
                + "three significant digits; integer-1 must not exceed three significant digits in length (§1985:XIII.3.8.3 SR2)");
        }
        phrases.Sort((a, b) => a.Phrase.CompareTo(b.Phrase));
        for (int k = 0; k < phrases.Count; k++)
        {
            var (phrase, value, ctx) = phrases[k];
            // The next written integer up the order: the following phrase, or the page limit after the last one.
            string? nextWords = null;
            int next = 0;
            // The 1985 rule that orders this pair is the one that bounds the NEXT integer from below (§1985:XIII.3.8.3
            // SR4 integer-3 >= integer-2, SR5 integer-4 >= integer-3, SR6 integer-5 >= integer-4, SR7 integer-1 >= integer-5).
            string rule1985 = "SR7";
            if (k + 1 < phrases.Count)
            {
                nextWords = $"the {PagePhraseWords(phrases[k + 1].Phrase)} integer"; next = phrases[k + 1].Value;
                rule1985 = phrases[k + 1].Phrase switch { PagePhrase.FirstDetail => "SR4", PagePhrase.Footing => "SR6", _ => "SR5" };
            }
            else if (limit is { } l) { nextWords = "the page limit"; next = l; }
            if (nextWords is null || value <= next) continue;
            model.PageRefused = true;
            using var at = Edition.At(ctx);
            Edition.Error(DiagnosticCatalog.ReportPageClauseRule, $"RD '{model.DisplayName}': the {PagePhraseWords(phrase)} integer "
                + $"{value} is greater than {nextWords} {next}; the PAGE clause's integers shall be in ascending order, "
                + "HEADING, FIRST DETAIL, LAST CONTROL HEADING, LAST DETAIL, FOOTING, then the page limit, with equality "
                + $"allowed ({Edition.Edition.CiteRule($"§1985:XIII.3.8.3 {rule1985}", "§2023:13.18.39.3 SR6", y2002: "§2002:13.16.37.2 SR6", y2014: "§2014:13.18.39.2 SR6")})");
        }
    }

    /// <summary>ISO §2023:13.18.39.3 SR5 — "Integer-1 shall not exceed 9999."</summary>
    private const int MaxPageLimit = 9999;

    /// <summary>Capture the RD's CODE clause (ISO §2023:13.18.12.2 — <c>CODE IS {literal-1 | identifier-1}</c>).
    /// literal-1 is screened here (SR1 — "Literal-1 shall be an alphanumeric literal": a numeric, national or
    /// boolean literal are not one; a figurative constant is the string it stands for, <see cref="CodeFigurativeCharacters"/>) and decoded through the ONE literal readers
    /// (<see cref="SpecialNamesBinder.OperandLiteralClass"/> / <see cref="SpecialNamesBinder.LiteralCharsOf"/> — a §2023:8.8.3.3 concatenation folds, a
    /// hexadecimal format decodes). identifier-1 is kept as the WRITTEN reference, exactly as the SOURCE clause's
    /// identifier operand is (<see cref="FieldReferenceSource"/>): a data-name's base item is screened post-build with SR2's shape
    /// rules (<see cref="ReportResolver.ResolveReportCode"/>), every other format's temporary item when the procedure phase binds the value
    /// (<c>ReportWriterBinder.BindCodeIdentifier</c>). A constant-name written
    /// where identifier-1 could stand is literal-1: it "may be used anywhere that a format specifies a literal of the
    /// class and category of constant-name-1" (ISO §2023:13.10.3 SR2), "as if literal-1 … were written" (§2023:13.10.4 GR1), so
    /// it takes SR1's screen and the literal's characters.
    /// Returns null for an operand that was refused, so no code is emitted for it.</summary>
    private ReportCodeModel? BindCodeClause(Core.ReportCodeClauseContext cc, ReportModel model)
    {
        string where = $"RD '{model.DisplayName}': the CODE clause";
        if (cc.sendingOperand()?.literal() is { } lit)
        {
            // A figurative constant stands wherever a format says literal (§1985:IV.4.2.2.2.3; §2023:8.3.3.6.3 SR1), and
            // neither CODE rule bars it: it is the alphanumeric string §2023:8.3.3.6.4 GR1, GR3b and GR3c give it.
            if (lit.nonNumericLiteral()?.figurativeConstant() is { } fig)
            {
                if (CodeFigurativeCharacters(fig, where) is not { } figChars) return null;
                return Screen85CodeLiteral(figChars, lit.GetText(), where)
                    ? new ReportCodeModel { Literal = figChars, Written = lit.GetText() } : null;
            }
            if (lit.nonNumericLiteral()?.predefinedNull() is { } predefinedNull)
            {
                // NULL is an identifier, not a literal (§2023:8.4.3.10.3 SR1): the ONE refusal, not the literal-shape verdict.
                using var nullAt = Edition.At(predefinedNull);
                PredefinedNullRule.Report(Edition, $"{where}, whose literal-1 shall be an alphanumeric literal ({Edition.Edition.CiteRuleFrom2002("§2002:13.16.12.2 SR1", "§2023:13.18.12.3 SR1", y2014: "§2014:13.18.12.2 SR1")}),");
                return null;
            }
            if (_d.SpecialNames.OperandLiteralClass(lit) != LiteralClass.Alphanumeric)
            {
                Edition.Error(DiagnosticCatalog.ReportCodeClauseRule, $"{where} names {WrittenSource.Of(lit)}, which is not an "
                    + $"alphanumeric literal: literal-1 shall be an alphanumeric literal ({EditionInfo.Designated(CodeLiteralRule)})");
                return null;
            }
            string chars = _d.SpecialNames.LiteralCharsOf(lit, sr11: false);
            return Screen85CodeLiteral(chars, lit.GetText(), where) ? new ReportCodeModel { Literal = chars, Written = lit.GetText() } : null;
        }
        if (cc.sendingOperand()?.sendingIdentifier() is not { } identifier) return null;   // a syntax error, reported by the parser
        var dref = identifier.dataReference();
        if (dref is not null && _d.Constants.ConstantOf(dref) is { } k)
        {
            if (k.Category != PicCategory.Alphanumeric)
            {
                Edition.Error(DiagnosticCatalog.ReportCodeClauseRule, $"{where} names the constant-name '{WrittenSource.Of(dref)}' "
                    + $"for {k.StandsFor}, which is not an alphanumeric literal: literal-1 shall be an alphanumeric literal "
                    + $"({EditionInfo.Designated(CodeLiteralRule)}{Edition.Edition.Cite("", "; §2023:13.10.4 GR1", y2002: "; §2002:13.9.3 GR1", y2014: "; §2014:13.10.3 GR1")})");
                return null;
            }
            return Screen85CodeLiteral(k.Text, WrittenSource.Of(dref), where)
                ? new ReportCodeModel { Literal = k.Text, Written = WrittenSource.Of(dref) } : null;
        }
        if (dref is not null && (dref.LINE_COUNTER() is not null || dref.PAGE_COUNTER() is not null))
        {
            // LINE-COUNTER / PAGE-COUNTER — the report's registers, numeric: never an alphanumeric data item.
            Edition.Error(DiagnosticCatalog.ReportCodeClauseRule, $"{where} names {WrittenSource.Of(dref)}, a report "
                + "counter, which is numeric: identifier-1 shall reference an alphanumeric data item "
                + $"({Edition.Edition.CiteRuleFrom2002("§2002:13.16.12.2 SR2", "§2023:13.18.12.3 SR2", y2014: "§2014:13.18.12.2 SR2")})");
            return null;
        }
        // §1985:XIII.3.6.2 prints `CODE IS literal-1` alone: the identifier-1 form is COBOL-2002's (§2023:13.18.12.2).
        if (!DialectBehaviors.IsActive(DialectBehavior.ReportCodeClauseOperand, Edition.DialectLevel))
        {
            Edition.Error(DiagnosticCatalog.ReportCodeClauseRule, $"{where} names '{WrittenSource.Of(identifier)}', an identifier; "
                + "the CODE clause of this dialect names a literal (CODE IS literal-1), and literal-1 must be a two-character "
                + "nonnumeric literal (§1985:XIII.3.6.2; §1985:XIII.3.6.3 SR1)");
            return null;
        }
        // The WHOLE written reference rides on the model — a subscript and a reference modification are part of an
        // identifier (§2023:8.4.3.1.2) and bind in the procedure phase, exactly as the SOURCE clause's identifier-1 does.
        var code = new ReportCodeModel { Written = WrittenSource.Of(identifier) };
        _d.ClauseSyntax.CodeIdentifiers.Add(code, identifier);
        return code;
    }

    /// <summary>The characters a figurative constant written as the CODE clause's literal-1 stands for, or null after a
    /// refusal: <c>ALL literal-1</c> is literal-1 itself, "the length of the string is the length of the literal"
    /// (§1985:IV.4.2.2.2.3 GRL2.3; §2023:8.3.3.6.4 GR3c — folded by the ONE Format 6 reader), and ZERO, SPACE, QUOTE, HIGH-VALUE and
    /// LOW-VALUE are the ONE character <see cref="ConcatFolder.FigurativeChar"/> names for the alphanumeric class under this program's
    /// collating sequence (§2023:8.3.3.6.4 GR3b: "When a figurative constant is other than ALL literal-1, the length of the string is
    /// one character"). <c>ALL symbolic-character-1</c> (Format 7) is the one character SPECIAL-NAMES binds the name to. An
    /// <c>ALL</c> literal-1 that is not alphanumeric (a national or boolean one) is no alphanumeric literal (§2023:13.18.12.3 SR1).</summary>
    private string? CodeFigurativeCharacters(Core.FigurativeConstantContext fig, string where)
    {
        if (ConcatFolder.FoldAllLiteral(fig, _d.LiteralEnv, Edition) is { } folded)
        {
            if (folded.Category == PicCategory.Alphanumeric) return folded.Value;
            Edition.Error(DiagnosticCatalog.ReportCodeClauseRule, $"{where} names {WrittenSource.Of(fig)}, whose literal-1 is not an "
                + $"alphanumeric literal: literal-1 shall be an alphanumeric literal ({EditionInfo.Designated(CodeLiteralRule)})");
            return null;
        }
        if (ConcatFolder.FigurativeChar(fig, PicCategory.Alphanumeric, _d.LiteralEnv) is { } fill) return fill.ToString();
        if (fig.ALL() is not null && fig.cobolWord()?.GetText() is { } word && _d.LiteralEnv.IsSymbolicCharacter(word)
            && _d.LiteralEnv.SymbolicOf(fig.cobolWord()) is { } symbolic)
        {
            if (!symbolic.National) return symbolic.Value;
            // A symbol declared SYMBOLIC CHARACTERS FOR NATIONAL is a NATIONAL figurative constant (§2023:12.3.7.4 GR11c), the
            // same class ALL N"C" is refused for above.
            Edition.Error(DiagnosticCatalog.ReportCodeClauseRule, $"{where} names {WrittenSource.Of(fig)}, a national symbolic character, "
                + "whose literal-1 is not an alphanumeric literal: literal-1 shall be an alphanumeric literal "
                + $"({Edition.Edition.CiteRuleFrom2002("§2002:13.16.12.2 SR1", "§2023:13.18.12.3 SR1", y2014: "§2014:13.18.12.2 SR1")}; "
                + $"{Edition.Edition.CiteFrom2002("§2002:12.2.6.3 GR11c", "§2023:12.3.7.4 GR11c", y2014: "§2014:12.3.6.3 GR11c")})");
            return null;
        }
        Edition.Error(DiagnosticCatalog.ReportCodeClauseRule, $"{where} names {WrittenSource.Of(fig)}, which is no alphanumeric literal "
            + $"({EditionInfo.Designated(CodeLiteralRule)})");
        return null;
    }

    /// <summary>§1985:XIII.3.6.3 SR1 — "Literal-1 must be a two-character nonnumeric literal." COBOL-2002 lifts the length
    /// (§2023:13.18.12.3 SR1 asks only for an alphanumeric literal). False after reporting a literal of another length.</summary>
    private bool Screen85CodeLiteral(string chars, string written, string where)
    {
        if (DialectBehaviors.IsActive(DialectBehavior.ReportCodeClauseOperand, Edition.DialectLevel) || chars.Length == 2) return true;
        Edition.Error(DiagnosticCatalog.ReportCodeClauseRule, $"{where} names {written}, a literal of {chars.Length} "
            + $"character{(chars.Length == 1 ? "" : "s")}; literal-1 must be a two-character nonnumeric literal (§1985:XIII.3.6.3 SR1)");
        return false;
    }

    /// <summary>The five trailing phrases of the PAGE clause (§2023:13.18.39.2), each in its own bracket — what
    /// <see cref="PagePhraseOf"/> decides, so the once-only screen, the SR3 screen and the binding read one
    /// classification and the next phrase is one more member here.</summary>
    private enum PagePhrase { Heading, FirstDetail, LastControlHeading, LastDetail, Footing }

    /// <summary>Which §2023:13.18.39.2 phrase a <c>reportPageSubclause</c> is. Read from the phrase's first token and,
    /// for LAST, the word after it — never from <c>HEADING()</c>, which is also a terminal of LAST CONTROL HEADING
    /// (§2023:13.18.39.3 SR1 makes the abbreviations CH and DE synonyms, so the second word may be either spelling).</summary>
    private static PagePhrase PagePhraseOf(Core.ReportPageSubclauseContext sub) => sub.Start.Type switch
    {
        CobolLexer.HEADING => PagePhrase.Heading,
        CobolLexer.FIRST => PagePhrase.FirstDetail,
        CobolLexer.FOOTING => PagePhrase.Footing,
        _ => sub.CONTROL() is not null || sub.CH() is not null ? PagePhrase.LastControlHeading : PagePhrase.LastDetail,
    };

    private static string PagePhraseWords(PagePhrase phrase) => phrase switch
    {
        PagePhrase.Heading => "HEADING",
        PagePhrase.FirstDetail => "FIRST DETAIL",
        PagePhrase.LastControlHeading => "LAST CONTROL HEADING",
        PagePhrase.LastDetail => "LAST DETAIL",
        _ => "FOOTING",
    };
}
