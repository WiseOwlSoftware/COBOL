// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;

using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.ReportSection;

using Core = CobolParserCore;

/// <summary>
/// ⛔ THE POST-BUILD READING OF THE NAMES A REPORT CLAUSE OPERAND WRITES (DESIGN-architecture-review.md §8.3 (12), step 11): after the data division
/// is built, the lookup of a clause operand's data-name with its ambiguity report (<see cref="LookupQualified"/>, one §2023:8.4.2.2.3 SR1 verdict),
/// the report-section-only test the CONTROL operand rule asks (§2023:13.18.16.3 SR2, "data-name-1 shall not be defined in the report section"),
/// the report-section item a SOURCE or SUM operand names (§2023:13.18.53.3 SR4) and the subscript readers with their screen. The report section's
/// binder holds it as <c>_names</c> until the resolver takes it (step 13).
/// </summary>
internal sealed class ReportOperandNames(DataBinder host, ReportScope scope) : ReportSectionPart(host, scope)
{
    /// <summary>Resolve a report clause's (possibly IN/OF-qualified) data-name — CONTROL, SOURCE, SUM — through the
    /// ONE §2023:8.4.2.2 resolver (<see cref="SymbolTable.IdentifyDataName(WrittenDataName, Model.Scope)"/>) and the ONE ambiguity verdict
    /// (<see cref="ReferenceUniqueness.UniqueOrReportAmbiguous"/>). <paramref name="ambiguous"/> says the null was reported here as
    /// §2023:8.4.2.2.3 SR1's ambiguity; any other null names nothing, which the caller's own clause rule reports.
    /// <para>⛔ THIS WAS A PRIVATE FIRST-MATCH TWIN: an unqualified name took <c>ByName[n][0]</c>
    /// and a qualified one the first candidate whose chain matched, so <c>RD RPT CONTROL IS K OF G</c> with both
    /// <c>A.G.K</c> and <c>B.G.K</c> declared compiled clean and broke control on whichever K came first. Its
    /// qualifier walk also knew nothing of the file-name qualifier (§2023:8.4.2.2.2 Format 1).</para></summary>
    internal DataItem? LookupQualified(WrittenDataName operand, string face, out bool ambiguous) =>
        _d.Uniqueness.UniqueOrReportAmbiguous(_d.Symbols.IdentifyDataName(operand, Model.Scope.Program), face, operand.Written, out ambiguous);

    /// <summary>True when <paramref name="name"/> is defined in the report section AND NOWHERE ELSE — the test
    /// §2023:13.18.16.3 SR2 needs of a CONTROL operand and §2023:13.15.3 SR16 needs of a PRESENT WHEN condition. A name
    /// also declared in ordinary storage resolves THERE (§2023:8.4.2.1), so it is not a report-section reference; the
    /// set is therefore "report-section-exclusive", never "every report-section name".</summary>
    internal bool IsReportSectionOnlyName(string name) => _d.Symbols.Declared.IsReportSectionOnlyName(name);

    /// <summary>⛔ THE ONE SECTION SCREEN OVER A REPORT VALUE CLAUSE'S ARITHMETIC-EXPRESSION OPERAND. Both clauses constrain which items the identifiers INSIDE the expression may name, and
    /// they draw the line in different places — so one walk, one caller-supplied policy:
    /// <list type="bullet">
    /// <item>SUM, ISO §2023:13.18.54.3 SR6: "If the addend is arithmetic-expression-1, any identifiers it contains may
    /// reference entries in any section of the data division other than the report section." Nothing of the
    /// report section is admitted — not a sum counter, and (by §2023:8.4.3.15.3 SR1, "In the report section,
    /// PAGE-COUNTER and LINE-COUNTER may be referenced only in a SOURCE clause") not a report counter either.
    /// Nor is the data-name-1 of a VARYING clause, which an entry of the report section defines (§2023:13.18.64.3 SR2).
    /// Pass <paramref name="countersOf"/> = null and the report as <paramref name="varyingOf"/>.</item>
    /// <item>SOURCE, ISO §2023:13.18.53.3 SR4: "If identifier-1 specifies a report section item, it shall be a report
    /// counter identifier or a sum counter defined in the current report. This same Syntax rule applies to any
    /// identifier appearing in arithmetic-expression-1." Pass the CURRENT report.</item>
    /// </list>
    /// Returns the first offending identifier as written, or null when every identifier is admissible.</summary>
    internal string? ReportSectionNameIn(Antlr4.Runtime.Tree.IParseTree node, ReportModel? countersOf = null, ReportModel? varyingOf = null)
    {
        bool isReportItem(string word) => IsReportSectionOnlyName(word)
            || varyingOf is not null && varyingOf.VaryingNames.ContainsKey(word);
        // A subscript list's names are read by SubscriptWordsOfReference below, which leaves §2023:8.4.2.3.3 SR8's counters
        // to ScreenReportSubscripts; walking into the list as well would judge a counter subscript a second time.
        if (node is Core.SubscriptPartContext) return null;
        if (node is Core.DataReferenceContext dref)
        {
            if (dref.LINE_COUNTER() is not null || dref.PAGE_COUNTER() is not null)
            {
                // A report counter is admissible only in a SOURCE clause (§2023:8.4.3.15.3 SR1), and — "report counter
                // identifier", SR4's first admitted item — of ANY report: §2023:8.4.2.2.3 SR9/SR10's third sentence says
                // how the counter of a DIFFERENT report is referenced ("shall be qualified explicitly by the
                // report-name associated with the different report"), so that spelling is legal. A qualifier that
                // names no report is the qualification rule's own error, reported where the counter is bound;
                // it is not a report section NAME and is not flagged here.
                if (countersOf is null) return WrittenSource.Of(dref);
                return null;
            }
            if (dref.cobolWord()?.GetText() is { } w && isReportItem(w))
            {
                // A sum counter of the CURRENT report is SR4's other admitted report-section item.
                // A counter the written qualifiers reach in ANOTHER report only (SC OF R2) is no counter "defined in the current
                // report" though the current report also owns a counter of that base word (§1985:XIII.3.19.3 SR5: the
                // report-name is a sum counter's highest qualifier, so homonyms are legal).
                bool ownCounter = countersOf is not null && _d.Symbols.Declared.IsSumCounterOf(countersOf, w)
                    && !_d.Symbols.Reports.NamesOnlyCountersOfOtherReports(dref, countersOf);
                return ownCounter ? null : WrittenSource.Of(dref);
            }
            // identifier-1 is a qualified-data-name-with-subscripts (§2023:8.4.3.1.2): a name inside a SUBSCRIPT or a
            // reference-modification is an identifier of the clause too (SR4's "any identifier appearing in…"). A
            // subscript's words are read here: a report section item other than a sum counter or a
            // counter register — those are §2023:8.4.2.3.3 SR8's, said once by ScreenReportSubscripts — is a report section
            // name like any other.
            foreach (var subscripted in SubscriptWordsOfReference(dref))
                if (!IsReportSubscriptCounter(subscripted) && isReportItem(subscripted)) return subscripted;
            for (int i = 0; i < dref.ChildCount; i++)
                if (ReportSectionNameIn(dref.GetChild(i), countersOf, varyingOf) is { } inner) return inner;
            return null;
        }
        for (int i = 0; i < node.ChildCount; i++)
            if (ReportSectionNameIn(node.GetChild(i), countersOf, varyingOf) is { } bad) return bad;
        return null;
    }

    /// <summary>The report counters (LINE-COUNTER, PAGE-COUNTER, qualified or not) that an expression of a clause other than SOURCE
    /// references, as written: ISO §2023:8.4.3.15.3 SR1, "In the report section, PAGE-COUNTER and LINE-COUNTER may be
    /// referenced only in a SOURCE clause". It names the two counters alone, never a sum counter or another report section name. A
    /// counter written as a subscript of a data item is §2023:8.4.2.3.3 SR8's, which <see cref="ScreenReportSubscripts"/> says; one
    /// written as an argument of a function-identifier without the word FUNCTION, whose list has a subscript list's shape, is this
    /// rule's.</summary>
    private IEnumerable<string> ReportCountersIn(Antlr4.Runtime.Tree.IParseTree node)
    {
        if (node is Antlr4.Runtime.Tree.ITerminalNode { Symbol.Type: Core.LINE_COUNTER or Core.PAGE_COUNTER }) return [node.GetText()];
        var children = Enumerable.Range(0, node.ChildCount).Select(node.GetChild);
        if (node is Core.DataReferenceContext dref)
        {
            if (dref.LINE_COUNTER() is not null || dref.PAGE_COUNTER() is not null) return [WrittenSource.Of(dref)];
            if (SubscriptPartsOfReference(dref).Any()) children = children.Where(static c => c is not Core.DataReferenceSuffixContext);
        }
        return children.SelectMany(ReportCountersIn);
    }

    /// <summary>⛔ ISO §2023:8.4.3.15.3 SR1 in the VARYING clause, which has no sentence that admits a report counter (§2023:13.18.64.3): neither
    /// arithmetic-expression-1 nor arithmetic-expression-2 references LINE-COUNTER or PAGE-COUNTER. Asked once per written entry.</summary>
    internal void ScreenReportVaryingCounters(ReportModel model)
    {
        foreach (var ge in model.WrittenEntries.Select(e => _d.ClauseSyntax.ReportEntries[e]))
            foreach (var spec in ge.reportGroupBody().reportGroupClause().Select(static c => c.reportVaryingClause())
                .OfType<Core.ReportVaryingClauseContext>().SelectMany(static vc => vc.reportVaryingSpec()))
                foreach (string counter in spec.arithmeticExpression().SelectMany(ReportCountersIn))
                {
                    using var at = Edition.At(spec);
                    Edition.Error(DiagnosticCatalog.ReportGroupClauseRule, $"RD '{model.DisplayName}' entry "
                        + $"'{ge.dataName().NameOrNull() ?? "FILLER"}' VARYING '{spec.cobolWord().GetText()}': '{counter}' is referenced in "
                        + "the VARYING clause. In the report section, PAGE-COUNTER and LINE-COUNTER may be referenced only in a "
                        + $"SOURCE clause (ISO §2023:8.4.3.15.3 SR1{Since2002})");
                }
    }

    /// <summary>The words of the SUBSCRIPTS of one written reference: every name written in
    /// its subscript lists (<c>subscriptPart</c>). The reference counts only when its base word is a data item or a
    /// report section entry — a keyword-omitted function call has the same parenthesised shape, and its arguments
    /// are not subscripts (§2023:8.4.3.2.3 SR2) — and a reference modification (<c>refModPart</c>) has none.</summary>
    private IEnumerable<string> SubscriptWordsOfReference(Core.DataReferenceContext dref) =>
        SubscriptPartsOfReference(dref).SelectMany(SubscriptIdentifiers);

    /// <summary>The subscript lists of one written reference (<see cref="SubscriptWordsOfReference"/> says which reference has any).</summary>
    private IEnumerable<Core.SubscriptPartContext> SubscriptPartsOfReference(Core.DataReferenceContext dref) =>
        dref.cobolWord()?.GetText() is { } baseWord && (_d.Symbols.DataNames.DeclaresOwnDataName(baseWord) || IsReportSectionOnlyName(baseWord))
            ? dref.dataReferenceSuffix().SelectMany(static suffix =>
                suffix.subscriptPart() is { } direct ? [direct] : suffix.qualification()?.subscriptPart() ?? [])
            : [];

    private static IEnumerable<string> SubscriptIdentifiers(Antlr4.Runtime.Tree.IParseTree node) =>
        ParseTreeWalk.SelfAndDescendants(node).OfType<Antlr4.Runtime.Tree.ITerminalNode>()
            .Where(t => WrittenListReader.IsNameToken(t.Symbol) || t.Symbol.Type is Core.LINE_COUNTER or Core.PAGE_COUNTER)
            .Select(t => t.GetText());

    /// <summary>Is <paramref name="word"/> one of the identifiers ISO §2023:8.4.2.3.3 SR8 bars as a report section subscript:
    /// the LINE-COUNTER or PAGE-COUNTER register, or a sum counter — the name of a report section entry (and of no
    /// ordinary-storage item, §2023:8.4.2.1) that contains a SUM clause.</summary>
    private bool IsReportSubscriptCounter(string word) => _d.Symbols.Declared.IsReportSubscriptCounter(word);

    /// <summary>⛔ ISO §2023:8.4.2.3.3 SR8 — "In the report section, neither a sum counter nor the LINE-COUNTER
    /// and PAGE-COUNTER identifiers may be used as a subscript." Asked ONCE per written entry, over every clause that
    /// can carry a subscripted reference — SOURCE, SUM, VARYING, OCCURS … DEPENDING ON — because the rule is about the
    /// SUBSCRIPT wherever it is written, not about one clause's operand: three arms each resolved the base name and
    /// evaluated the subscript in the procedure phase, and none asked it. A PRESENT WHEN condition is §2023:13.15.3 SR16's
    /// (it refuses every sum counter, register and report section item the condition references, subscript or not),
    /// so it is not asked twice. A report section item that is neither is the clause's own section rule
    /// (<see cref="ReportSectionNameIn"/>, §2023:13.18.53.3 SR4 / §2023:13.18.54.3 SR6).</summary>
    internal void ScreenReportSubscripts(ReportModel model)
    {
        foreach (var ge in model.WrittenEntries.Select(e => _d.ClauseSyntax.ReportEntries[e]))
            foreach (var clause in ge.reportGroupBody().reportGroupClause())
            {
                if (clause.reportPresentWhenClause() is not null) continue;
                foreach (var word in _d.Symbols.ReportSubscriptCountersIn(SubscriptWordsOf(clause)))
                    {
                        using var at = Edition.At(clause);
                        Edition.Error(DiagnosticCatalog.ReportSubscriptCounter, $"RD '{model.DisplayName}' entry "
                            + $"'{ge.dataName().NameOrNull() ?? "FILLER"}': '{word}' is used as a subscript. In the report "
                            + "section, neither a sum counter nor the LINE-COUNTER and PAGE-COUNTER identifiers may be used "
                            + $"as a subscript ({Edition.Edition.CiteRule("§1985:XIII.1.2.4", "§2023:8.4.2.3.3 SR8", y2002: "§2002:8.4.1.2.2 SR8", y2014: "§2014:8.4.1.2.2 SR8")})");
                    }
            }
    }

    private IEnumerable<string> SubscriptWordsOf(Antlr4.Runtime.Tree.IParseTree node) =>
        ParseTreeWalk.SelfAndDescendants(node).OfType<Core.DataReferenceContext>().SelectMany(SubscriptWordsOfReference);
}
