// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.DataDescription;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;

using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.ReportSection;

using static WiseOwl.Cobol.Compiler.Binding.ReportSection.ReportGroupRules;

using Core = CobolParserCore;
using WiseOwl.Cobol.Runtime;

/// <summary>
/// ⛔ THE SUM CLAUSE'S POST-BUILD HALF (DESIGN-architecture-review.md §8.3 (12), step 12): each addend resolved to a data item, a sum counter or a
/// rolled entry family (§2023:13.18.54.4 GR6), the rolled-total screens and the COBOL-2002 dependency-order chain screen, the UPON detail groups and
/// their triggers, and the RESET level's footing rule. The per-sum loop stays with the caller, whose order is the diagnostic stream's; this type
/// answers per addend, per UPON operand and per sum. It shares the driver's <see cref="ReportOperandNames"/>; the report section's binder holds it
/// as <c>Sums</c> until the resolver takes it (step 13).
/// </summary>
internal sealed class ReportSumResolver(DataBinder host, ReportScope scope, ReportOperandNames names) : ReportSectionPart(host, scope)
{
    /// <summary>The post-build reading of the names a clause operand writes, which the driver shares.</summary>
    private readonly ReportOperandNames _names = names;

    /// <summary>The level of the RESET operand against the control footing that holds the SUM clause. A level is the operand's
    /// index in the CONTROL clause, so a LOWER level control has the GREATER index (§2023:13.18.16.4 GR1: major to minor).
    /// <list type="bullet">
    /// <item>§2023:13.18.54.3 SR8 (COBOL-2002 and later) — "If the current report group is a control footing, its level of
    /// control shall be a lower level than that of data-name-3": the footing's index is greater than the operand's. The sentence asks this
    /// of data-name-3 alone, where the one before it speaks of "Data-name-3 or FINAL": RESET ON FINAL is legal in the control footing of
    /// FINAL, and the sum is reset after it as GR2 says.</item>
    /// <item>§1985:XIII.3.19.3 SR4 — "Data-name-2 must not be a lower level control than the associated control for the report
    /// group in which the RESET phrase appears": the operand's index is not greater than the footing's.</item>
    /// </list></summary>
    internal void ScreenResetLevel(ReportModel model, ReportSumModel sum, ReportGroupModel footing)
    {
        bool legacy = !DialectBehaviors.IsActive(DialectBehavior.SumResetLevelOrder, Edition.DialectLevel);
        if (sum.ResetFinal || (legacy ? sum.ResetLevel <= footing.ControlLevel : footing.ControlLevel > sum.ResetLevel)) return;
        using var at = Edition.At(sum.ResetAt);
        string operand = sum.ResetOperand?.ToString() ?? "?";
        Edition.Error(DiagnosticCatalog.ReportResetLevel, $"RD '{model.DisplayName}': RESET ON {operand} is "
            + Edition.Edition.Cite(
                $"a lower level control than '{model.Controls[footing.ControlLevel].Display}', the control of the control footing "
                    + "that holds the SUM clause; data-name-2 must not be a lower level control than the associated control "
                    + "for the report group in which the RESET phrase appears (§1985:XIII.3.19.3 SR4)",
                $"not a higher level control than '{model.Controls[footing.ControlLevel].Display}', the control of the control "
                    + "footing that holds the SUM clause; the control footing's level of control shall be a lower level than "
                    + "that of data-name-3 (ISO §2023:13.18.54.3 SR8)",
                        y2002: $"not a higher level control than '{model.Controls[footing.ControlLevel].Display}', the control of the control "
                    + "footing that holds the SUM clause; the control footing's level of control shall be a lower level than "
                    + "that of data-name-3 (ISO §2002:13.16.52.2 SR7)",
                        y2014: $"not a higher level control than '{model.Controls[footing.ControlLevel].Display}', the control of the control "
                    + "footing that holds the SUM clause; the control footing's level of control shall be a lower level than "
                    + "that of data-name-3 (ISO §2014:13.18.54.2 SR8)"));
    }

    /// <summary>⛔ THE ONE ARM CHOICE FOR A SUM ADDEND. ISO §2023:13.18.54.3 SR1 admits three addend
    /// forms and the arms differ by WHERE the operand is defined, so the choice is made once, here, after the
    /// whole storage forest and every report description exist:
    /// <list type="number">
    /// <item>SR4's <c>data-name-1</c> — "the name of a numeric data item IN THE REPORT SECTION" (a rolled total,
    /// §2023:13.18.54.4 GR6), resolved by <see cref="ResolveRolledAddend"/>.</item>
    /// <item>SR4 g)'s cross-report form — the operand qualified by a REPORT-name: the same arm, the report-name being
    /// the outermost qualifier of the entry (§2023:8.4.2.2.2 Format 1).</item>
    /// <item>SR5's <c>identifier-1</c> — "it shall specify a numeric data item NOT defined in the report
    /// section". Both halves of that sentence are screened: resolution against ordinary storage (report-section
    /// names never enter the symbol table's data-names) and the CATEGORY, which nothing checked before —
    /// <c>SUM WS-TXT</c> over a <c>PIC X(6)</c> holding "123456" totalled 123456 per GENERATE, silently.</item>
    /// </list>
    /// The SUBSCRIPT is deliberately absent from this method: the arm choice is about the base name, and the
    /// subscript is evaluated by <c>ArithmeticExpressionBinder</c> in the procedure phase off <see cref="ClauseSyntax.SumAddends"/>.</summary>
    internal void ResolveSumAddend(ReportSumAddend addend, ReportSumTerm term, ReportSumModel sum, ReportModel model)
    {
        if (addend.Rejected) return;
        var (operand, written) = _d.ClauseSyntax.SumAddends[addend];
        using var addendAt = Edition.At(addend.At);   // every rule below is about this addend as written
        addend.Rejected = true;   // cleared only by the one success path at the end
        // ⛔ AN ARITHMETIC-EXPRESSION ADDEND TAKES SR6, NOT SR4/SR5 (ISO §2023:13.18.54.3 SR6 — "If the addend is
        // arithmetic-expression-1, any identifiers it contains may reference entries in any section of the data
        // division other than the report section"). There is no base name to look up: the whole
        // tree binds through the ONE expression binder in the procedure phase, and the only DATA-phase question
        // is SR6's — does any identifier in it name a report-section item?
        if (addend.IsExpression)
        {
            if (_names.ReportSectionNameIn(operand, varyingOf: model) is { } rsName)
            {
                Edition.Error(DiagnosticCatalog.ReportExpressionOperandSection, $"RD '{model.DisplayName}': SUM addend "
                    + $"'{addend.Written}' contains '{rsName}', which names a report section item. If the addend "
                    + "is arithmetic-expression-1, any identifiers it contains may reference entries in any "
                    + "section of the data division OTHER THAN the report section ("
                    // COBOL-85's SUM addend is identifier-1 alone (§1985:XIII.3.19.2): an arithmetic-expression addend is a 2002 form
                    // (report-sum-forms-2002, gated at 85), so its rule says so the edition gate's way.
                    + Edition.Edition.CiteRuleFrom2002("§2002:13.16.52.2 SR5", "§2023:13.18.54.3 SR6", y2014: "§2014:13.18.54.2 SR6") + NotInCobol85("an arithmetic-expression addend of the SUM clause") + ").");
                return;
            }
            addend.Rejected = false;
            return;
        }
        // §2023:8.4.3.14.3 SR1 — a bare LINAGE-COUNTER addend names no data item, so the lookup below would answer "does
        // not resolve" under SR5, a sentence about a different rule. The expression forms bind through
        // CounterResolver.LinageFileOf, which asks the same rule by binding context.
        if (written?.LINAGE_COUNTER() is not null)
        {
            DataNameOperands.ReportLinageCounterOutsideProcedure(Edition, operand, $"RD '{model.DisplayName}': SUM addend", addend.Written);
            return;
        }
        // SR4's data-name-1 — a report-section item: a name ALSO declared in ordinary storage resolves THERE
        // (§2023:8.4.2.1) and is an SR5 identifier-1 (`IsRolledAddendName`).
        // SR4 g) — "If data-name-1 specifies an entry in a different report description". The qualifier that
        // says so is a REPORT-name (§2023:8.4.2.2.2 Format 1), and `dataReference` swallows it as an ordinary IN/OF
        // qualification, so the spelling is recognised HERE rather than at `sumOperand`'s own `OF reportName`
        // alternative, which the qualification tail makes unreachable — it is the same arm, the report-name being
        // the outermost qualifier of the entry.
        if (IsRolledAddendName(addend))
        {
            ResolveRolledAddend(addend, term, sum, model);
            return;
        }
        if (_names.LookupQualified(addend.Operand, $"RD '{model.DisplayName}': SUM addend", out bool sumAmbiguous) is not { } item)
        {
            if (sumAmbiguous) return;
            // A word that names no data item may be a function written without FUNCTION, or a property of an object (COBOL-2002): the
            // procedure phase's one identifier resolution binds the addend, asks its class, and reports a word that is none of them.
            // A name the report section declares (a VARYING counter) is that declaration, which SR5 refuses.
            if (written is { } reference && reference.Register() == SpecialRegister.None
                && _names.ReportSectionNameIn(operand, varyingOf: model) is null
                && ConstructRegistry.IsAvailable(Edition.Edition, Constructs.RepositoryFunction2002))
            {
                addend.Rejected = false;
                return;
            }
            if (written?.cobolWord()?.GetText() is { } refusedName
                && Edition.NoteCauseReportedAtEntry(_d.Symbols.Reports.RefusedEntriesOf(refusedName))) return;
            Edition.Error(DiagnosticCatalog.ReportSumAddendUnresolved, $"RD '{model.DisplayName}': SUM addend '{addend.Written}' does not resolve "
                // At 85 the rule is the SUM clause's SR1: "If identifier-1 is defined in the Report Section, identifier-1 must
                // reference a sum counter" (a PAGE-COUNTER or LINE-COUNTER addend is no sum counter).
                + $"to a data item outside the report section ({Edition.Edition.CiteRule("§1985:XIII.3.19.3 SR1", "§2023:13.18.54.3 SR5", y2002: "§2002:13.16.52.2 SR4", y2014: "§2014:13.18.54.2 SR5")})");
            return;
        }
        // SR5's category half. A group item and every non-numeric category fail it — the addend is added into
        // the counter by §2023:13.18.54.4 GR3's ADD, which has no meaning for a non-numeric sending operand.
        // A USAGE INDEX item is class INDEX, never numeric (§2023:8.5.2.1 Table 2), but its storage PicInfo carries category
        // Numeric, so the usage is tested as well.
        if (item.Pic is not { Category: PicCategory.Numeric, Usage: not Usage.Index })
        {
            Edition.Error(DiagnosticCatalog.ReportSumAddendNotNumeric, $"RD '{model.DisplayName}': SUM addend '{addend.Written}' is "
                + $"{(item.IsGroup ? "a group item" : $"of category {(item.Pic is { } pic ? ItemCategory.CategoryName(pic) : "unknown")}")}; "
                + $"the addend shall specify a numeric data item ({Edition.Edition.CiteRule("§1985:XIII.3.19.3 SR1", "§2023:13.18.54.3 SR5", y2002: "§2002:13.16.52.2 SR4", y2014: "§2014:13.18.54.2 SR5")}) — its content is added "
                + $"into the sum counter by an implicit ADD ({Edition.Edition.Cite("§1985:XIII.3.19.4 GR2", "§2023:13.18.54.4 GR3", y2002: "§2002:13.16.52.3 GR3", y2014: "§2014:13.18.54.3 GR3")}).");
            return;
        }
        addend.Item = item;
        addend.Rejected = false;
    }

    /// <summary>Is this addend SR4's <c>data-name-1</c> (a report section item) rather than SR5's identifier-1? A name
    /// declared in the report section AND NOWHERE ELSE is (<see cref="ReportOperandNames.IsReportSectionOnlyName"/> — the set §2023:13.18.16.3
    /// SR2 and §2023:13.15.3 SR16 use: a name ALSO declared in ordinary storage resolves THERE, §2023:8.4.2.1); so is one a
    /// REPORT-name qualifier points at an entry of (SR4 g) — the report-name says which report description's entry
    /// is meant, whatever else the word names).</summary>
    private bool IsRolledAddendName(ReportSumAddend addend) => _d.Symbols.Declared.IsRolledAddendName(addend.Operand.Name, addend.Operand.Qualifiers);

    /// <summary>Per WRITTEN addend (its parse node), the entry its data-name-1 names — null when it was refused. A
    /// repeating SUM entry binds its clause once per occurrence of the counter, and each occurrence meets the same
    /// written addend, so the rules over the WRITTEN clause are asked and reported once.</summary>
    private readonly Dictionary<Core.ReportValueOperandContext, ReportEntryFamily?> _rolledAddendEntries =
        new(ReferenceEqualityComparer.Instance);

    /// <summary>⛔ SR4's DATA-NAME-1 — A ROLLED TOTAL (ISO §2023:13.18.54.3 SR4). The addend names an entry
    /// of the report section whose VALUE §2023:13.18.54.4 GR6 adds: the sum counter of an entry that contains a SUM clause,
    /// else "the operand of the SOURCE or VALUE clause". Resolved once per written addend against every entry of every
    /// report description of the source element (a report-name qualifier picks the description, SR4 g)), then screened
    /// by the rules that govern it —
    /// <list type="bullet">
    /// <item>SR4: a NUMERIC data item with a value, "specified without the subscripting normally required";</item>
    /// <item>SR4 a): no UPON phrase in the SUM clause;</item>
    /// <item>SR4 b)/c)/d): the repetition levels — see <see cref="RolledRepetitionFault"/>;</item>
    /// <item>SR4 f): the combination of report group TYPEs, within one report description (g lifts it across two);</item>
    /// <item>SR4 e): the chain of references terminates — <see cref="ScreenRolledChains"/>, once every report is resolved.</item>
    /// </list>
    /// and finally mapped per COUNTER OCCURRENCE (§2023:13.18.54.4 GR8): this addend object belongs to ONE occurrence of the
    /// counter, and takes every occurrence of data-name-1 that corresponds to it. The additions themselves are
    /// registered with the engine whose group contains data-name-1 (GR7 a)/b)), which is why the addend carries
    /// OCCURRENCES and not a value.</summary>
    private void ResolveRolledAddend(ReportSumAddend addend, ReportSumTerm term, ReportSumModel sum, ReportModel model)
    {
        var target = sum.Family;
        if (!_rolledAddendEntries.TryGetValue(_d.ClauseSyntax.SumAddends[addend].Operand, out var data))
        {
            using var at = Edition.At(addend.At);
            _rolledAddendEntries[_d.ClauseSyntax.SumAddends[addend].Operand] = data = ScreenRolledAddend(addend, term, target, model);
        }
        if (data is null) return;   // refused, and said so once
        var targetCoordinates = target.CoordinatesOf(sum.Id - target.BaseId);
        int levels = data.Extents.Count, targetLevels = targetCoordinates.Length;
        int common = CommonRepetitions(data, target);
        foreach (var occurrence in data.Occurrences)
        {
            // GR8 a)/b), levels outermost first in both lists. The COMMON levels, clauses the addend and the subject are both subject to, are the
            // first ones of each and one repetition of them holds both entries: the addend's occurrence and the counter's are in
            // the same one, and no total is formed over them ("excluding any OCCURS, multiple LINE, or multiple COLUMN clauses to which
            // the addend and the entry containing the SUM clause are both subject"). Of the levels below, the subject's correspond
            // to the addend's INNERMOST ones ("in order beginning with the lowest level of nesting", SR4 d), and the addend's others,
            // its highest that are not common, are the ones "the total of a complete table of occurrences" is formed over. A
            // non-repeating addend is the one addend of every occurrence of the counter (SR4 c).
            bool corresponds = true;
            for (int k = 0; k < common; k++)
                corresponds &= occurrence.Coordinates[k] == targetCoordinates[k];
            for (int k = 0; k < targetLevels - common && levels > 0; k++)
                corresponds &= occurrence.Coordinates[levels - 1 - k] == targetCoordinates[targetLevels - 1 - k];
            if (corresponds) addend.RolledFrom.Add(occurrence);
        }
        addend.Rolled = true;
        addend.Rejected = false;
    }

    /// <summary>How many repetitions the two entries are BOTH subject to (§2023:13.18.54.4 GR8 b): the repeating entries that enclose both, which
    /// are the first of each list. A repetition is one CLAUSE, so it is compared by the object the clause was bound to, never by its count: two
    /// LINE clauses that each say OCCURS 2 are two repetitions. An entry's own multiple COLUMN clause is never common, since the addend and the
    /// subject are two elementary entries. (Each family is made at its entry's first replay, where the entries of one enclosing
    /// occurrence are bound under the same frames, so a shared clause is one object in both lists.)</summary>
    private static int CommonRepetitions(ReportEntryFamily data, ReportEntryFamily target)
    {
        int common = 0;
        while (common < data.Repetitions.Count && common < target.Repetitions.Count
               && ReferenceEquals(data.Repetitions[common], target.Repetitions[common])) common++;
        return common;
    }

    /// <summary>The combinations of report types that §2023:13.18.54.3 SR4 f) permits, as COBOL-2002 and later state them, before the citation.</summary>
    private const string PermittedGroups = "that combination of report types is not permitted "
        + "(a control footing: a detail or a control footing of a lower level of control; a detail: a different detail; "
        + "a report footing: any other group but the report heading; a page footing: any body group — ";

    /// <summary>The rules over a WRITTEN rolled addend (see <see cref="ResolveRolledAddend"/>) — null after reporting
    /// the first that fails, else the entry data-name-1 names. First-failure, like every other screen of this
    /// clause: one wrong word is one diagnostic.</summary>
    private ReportEntryFamily? ScreenRolledAddend(ReportSumAddend addend, ReportSumTerm term, ReportSumFamily target, ReportModel model)
    {
        string where = $"RD '{model.DisplayName}': SUM addend '{addend.Written}'";
        // The entry the word names — the qualifiers are consumed against each entry's own hierarchy, the REPORT-name
        // last (§2023:8.4.2.2.3 SR4, §2023:8.4.2.2.2 Format 1), exactly as a sum counter's reference is.
        IReadOnlyList<ReportEntryFamily> candidates = _d.ClauseSyntax.SumAddends[addend].Reference is { } written
            && _d.Symbols.Identify(written, NameClasses.ReportSumOperand, report: true)?.Symbol is { } named
            ? named.Hits : [];
        // §2023:8.4.2.2.3 SR1 — the ONE verdict counts the entries and owns the disposition and the edition's rule:
        // an error, or under --permissive a warning and the first-declared entry, screened by the rules below like a unique one.
        var entries = new NameCandidates<ReportEntryFamily>([.. candidates]);
        var data = _d.Uniqueness.UniqueOrReportAmbiguous(entries, $"RD '{model.DisplayName}': SUM addend", addend.Written, out bool ambiguous,
            wording: entries.Count > 1
                ? new AmbiguityWording(DiagnosticCatalog.ReportSumDataNameRule, "an entry of the report section",
                    $"{entries.Count} entries of the report section carry that name", "qualify it by report group entry or report-name")
                : null);
        if (data is null && ambiguous) return null;
        if (data is null)
        {
            // (A report GROUP, an entry with no SUM, SOURCE or VALUE clause and a name no entry carries are one answer
            // here: none is an elementary entry with a value, and telling them apart would search the groups by name
            // outside the one funnel, `ReportGroupResolution`.)
            Edition.Error(DiagnosticCatalog.ReportSumDataNameRule, $"{where} names no entry of the report section that carries "
                + "a value (a report group is not an elementary item, and an entry with no SUM, SOURCE or VALUE clause has "
                + "nothing to add): " + Edition.Edition.Cite(
                    "identifier-1 must reference a numeric data item and, defined in the Report Section, a sum counter (§1985:XIII.3.19.3 SR1), "
                    + "and no entry that is no sum counter has a value to add.",
                    $"data-name-1 shall be the name of a numeric data item in the report section ({Edition.Edition.CiteRule("§2023:13.18.54.3 SR4", "§2023:13.18.54.3 SR4", y2002: "§2002:13.16.52.2 SR3", y2014: "§2014:13.18.54.2 SR4")}), and "
                    + $"{Edition.Edition.Cite("§2023:13.18.54.4 GR6", "§2023:13.18.54.4 GR6", y2002: "§2002:13.16.52.3 GR6", y2014: "§2014:13.18.54.3 GR6")} adds the sum counter of an entry containing a SUM clause or the operand of its SOURCE or "
                    + "VALUE clause — an entry with none of them has no value to add.",
                        y2002: "data-name-1 shall be the name of a numeric data item in the report section (ISO §2002:13.16.52.2 SR3), and "
                    + "§2002:13.16.52.3 GR6 adds the sum counter of an entry containing a SUM clause or the operand of its SOURCE or "
                    + "VALUE clause — an entry with none of them has no value to add.",
                        y2014: "data-name-1 shall be the name of a numeric data item in the report section (ISO §2014:13.18.54.2 SR4), and "
                    + "§2014:13.18.54.3 GR6 adds the sum counter of an entry containing a SUM clause or the operand of its SOURCE or "
                    + "VALUE clause — an entry with none of them has no value to add."));
            return null;
        }
        // SR4 — "a numeric data item". A SUM entry's counter is one by definition (§2023:13.18.54.4 GR1: "a conceptual data
        // item that behaves as a data item of the category numeric"); a SOURCE / VALUE entry's PICTURE says.
        if (data is ReportSourceFamily { Category: not PicCategory.Numeric } source)
        {
            Edition.Error(DiagnosticCatalog.ReportSumDataNameRule, $"{where} names the entry '{data.Name}', whose PICTURE is "
                + $"{(source.Category is { } cat ? $"of category {ItemCategory.CategoryName(cat)}" : "absent")}: "
                + "data-name-1 shall be the name of a numeric data item in the report section ("
                + Edition.Edition.CiteRule("§1985:XIII.3.19.3 SR1", "§2023:13.18.54.3 SR4", y2002: "§2002:13.16.52.2 SR3", y2014: "§2014:13.18.54.2 SR4") + ").");
            return null;
        }
        // §1985:XIII.3.19.3 SR1 — "If identifier-1 is defined in the Report Section, identifier-1 must reference a sum
        // counter." The 2002 SUM clause adds the operand of a SOURCE or VALUE entry (§2023:13.18.54.4 GR6): the edition fact is
        // DialectBehavior.SumDataNameRules (VCR row 7.89), shared with the two arms below.
        if (!DialectBehaviors.IsActive(DialectBehavior.SumDataNameRules, Edition.DialectLevel) && data is not ReportSumFamily)
        {
            Edition.Error(DiagnosticCatalog.ReportSumAddendNotSumCounter, $"{where} names the entry '{data.Name}', a SOURCE or "
                + "VALUE entry of the report section: \"If identifier-1 is defined in the Report Section, identifier-1 must "
                + "reference a sum counter\" (§1985:XIII.3.19.3 SR1)");
            return null;
        }
        // SR4 — "If it is associated with an OCCURS clause, it shall be specified without the subscripting normally
        // required": the reference names the WHOLE repeating item, and GR8 says how its occurrences are added.
        if (_d.ClauseSyntax.SumAddends[addend].Reference is { } reference && RefModBinder.SuffixParts(reference).Subscripts.Count > 0)
        {
            Edition.Error(DiagnosticCatalog.ReportSumDataNameRule, $"{where} is subscripted: " + Edition.Edition.Cite(
                // A sum counter is the one report section addend of COBOL-85, and no report group entry of that edition is a table element.
                "\"A reference to an item must not be subscripted if the item is not a table element or an item or condition-name "
                + "within a table element\" (§1985:II.4.4), and no entry of a COBOL-85 report group description is a table element.",
                "if data-name-1 is associated with an OCCURS clause, it shall be specified without the subscripting normally required "
                + "(ISO §2023:13.18.54.3 SR4) — §2023:13.18.54.4 GR8 adds each occurrence of a repeating addend into the corresponding "
                + "occurrence of the counter.",
                y2002: "if data-name-1 is associated with an OCCURS clause, it shall be specified without the subscripting normally required "
                + "(ISO §2002:13.16.52.2 SR3) — §2002:13.16.52.3 GR8 adds each occurrence of a repeating addend into the corresponding "
                + "occurrence of the counter.",
                y2014: "if data-name-1 is associated with an OCCURS clause, it shall be specified without the subscripting normally required "
                + "(ISO §2014:13.18.54.2 SR4) — §2014:13.18.54.3 GR8 adds each occurrence of a repeating addend into the corresponding "
                + "occurrence of the counter."));
            return null;
        }
        // SR4 a)
        if (term.Upon.Count > 0)
        {
            Edition.Error(DiagnosticCatalog.ReportSumDataNameRule, $"{where} "
                + Edition.Edition.Cite(
                    "is a sum counter, and the SUM clause also writes an UPON phrase: if the UPON phrase is specified, any identifiers in the "
                    + "associated SUM clause must not be sum counters (§1985:XIII.3.19.3 SR1)",
                    "is data-name-1, and the SUM clause also writes an UPON phrase: when data-name-1 is specified the UPON phrase shall not be "
                    + "specified (ISO §2023:13.18.54.3 SR4 a))",
                    y2002: "is data-name-1, and the SUM clause also writes an UPON phrase: when data-name-1 is specified the UPON phrase shall not be "
                    + "specified (ISO §2002:13.16.52.2 SR3 a))",
                    y2014: "is data-name-1, and the SUM clause also writes an UPON phrase: when data-name-1 is specified the UPON phrase shall not be "
                    + "specified (ISO §2014:13.18.54.2 SR4 a))")
                + " — a rolled total is added when the group that contains it is processed, not on a GENERATE.");
            return null;
        }
        if (RolledRepetitionFault(data, target) is { } fault)
        {
            Edition.Error(DiagnosticCatalog.ReportSumDataNameRule, $"{where} names '{data.Name}': {fault}");
            return null;
        }
        // §1985:XIII.3.19.3 SR1 — with no UPON phrase a sum counter addend "must be defined either in the same report
        // group that contains this SUM clause or in a report group which is at a lower level in the control hierarchy of
        // this report": a counter of ANOTHER report is in neither. SR4 g) ("there are no restrictions" for a different
        // report description) is COBOL-2002's (§2002:13.16.52.2 SR3g), so below 2002 it is refused (DialectBehavior.SumDataNameRules, VCR row 7.89).
        if (!DialectBehaviors.IsActive(DialectBehavior.SumDataNameRules, Edition.DialectLevel) && !ReferenceEquals(data.Report, target.Report))
        {
            Edition.Error(DiagnosticCatalog.ReportSumDataNameGroups, $"{where} names the sum counter '{data.Name}' of report "
                + $"'{data.Report.DisplayName}', another report than the SUM entry's '{model.DisplayName}': it must be defined either in the "
                + "same report group that contains this SUM clause or in a report group which is at a lower level in the "
                + "control hierarchy of this report (§1985:XIII.3.19.3 SR1)");
            return null;
        }
        // SR4 f)/g)
        if (ReferenceEquals(data.Report, target.Report) && !ReferenceEquals(data.Group, target.Group)
            && !GroupCombinationPermitted(target.Group, data.Group))
        {
            Edition.Error(DiagnosticCatalog.ReportSumDataNameGroups, $"{where} names the entry '{data.Name}' of a "
                + $"{ReportGroupTypeWords(data.Group.Kind)} report group, and the SUM entry is in a "
                + $"{ReportGroupTypeWords(target.Group.Kind)} report group: "
                + Edition.Edition.Choose(
                    "a sum counter must be defined either in the same report group that contains this SUM clause or in a report group which is at a "
                    + "lower level in the control hierarchy of this report (§1985:XIII.3.19.3 SR1).",
                    PermittedGroups + "ISO §2023:13.18.54.3 SR4f).",
                    y2002: PermittedGroups + "ISO §2002:13.16.52.2 SR3f).", y2014: PermittedGroups + "ISO §2014:13.18.54.2 SR4f)."));
            return null;
        }
        return data;
    }

    /// <summary>SR4 b)/c)/d) — what a rolled addend's repetition may be against its counter's, or null when it fits.
    /// "Levels of repetition" are <see cref="ReportEntryFamily.Extents"/> (§2023:13.15.4 GR3's three vehicles, all OCCURS
    /// levels). b) data-name-1 in the SAME report group description as the subject "shall be a repeating item … and
    /// subject to at least one more level of repetition than the subject of the entry"; c) in a DIFFERENT one it
    /// "either shall not reference a repeating item or shall reference a repeating item that is subject to at least
    /// the same number of levels of repetition as the subject of the entry"; d) "The maximum number of repetitions of
    /// data-name-1 and the subject of the entry shall be equal at each corresponding level taken in order beginning
    /// with the lowest level of nesting. Levels superordinate to those corresponding levels may specify any number of
    /// repetitions." The rule is COBOL-2002's (§2002:13.16.52.2 SR3b); COBOL-85's SUM clause (§1985:XIII.3.19.3 SR1)
    /// has no repetition and admits a sum counter of the SUM entry's own group — the crossfoot of
    /// §1985:XIII.3.19.4 GR9a — so below 2002 the same-group arm asks nothing of repetition (<see cref="DialectBehavior.SumDataNameRules"/>, VCR row 7.89).</summary>
    private string? RolledRepetitionFault(ReportEntryFamily data, ReportSumFamily target)
    {
        int d = data.Extents.Count, t = target.Extents.Count;
        // SR4 b), c) and d) at the edition in force (they are COBOL-2002's SR3).
        string Sr4(string sub2002, string sub) => Edition.Edition.CiteRuleFrom2002(
            $"§2002:13.16.52.2 {sub2002}", $"§2023:13.18.54.3 {sub}", y2014: $"§2014:13.18.54.2 {sub}");
        if (ReferenceEquals(data.Group, target.Group))
        {
            if (!DialectBehaviors.IsActive(DialectBehavior.SumDataNameRules, Edition.DialectLevel)) return null;
            if (d == 0)
                return "it is in the same report group description as the SUM entry, so it shall be a repeating item "
                    + $"({Sr4("SR3b", "SR4b")})";
            if (d < t + 1)
                return $"it is in the same report group description as the SUM entry, so it shall be subject to at least one more "
                    + $"level of repetition than the subject of the entry ({d} against {t}) ({Sr4("SR3b", "SR4b")})";
        }
        else if (d > 0 && d < t)
            return $"it is in a different report group description and is a repeating item, so it shall be subject to at least "
                + $"the same number of levels of repetition as the subject of the entry ({d} against {t}) ({Sr4("SR3 c)", "SR4 c)")})";
        for (int k = 0; k < Math.Min(d, t); k++)
            if (data.Extents[d - 1 - k] != target.Extents[t - 1 - k])
                return $"its maximum number of repetitions at level {k + 1} counted from the innermost "
                    + $"({data.Extents[d - 1 - k]}) differs from the subject's ({target.Extents[t - 1 - k]}): the maximum number of "
                    + "repetitions shall be equal at each corresponding level taken in order beginning with the lowest level of "
                    + $"nesting ({Sr4("SR3d", "SR4d")})";
        return null;
    }

    /// <summary>⛔ SR4 e) — "Any chain of reference shall terminate at an entry that does not contain a SUM clause
    /// referring to a data-name-1 defined in the report section." A SUM entry that rolls up a counter that rolls up
    /// the first is a cycle no addition order resolves (GR6 asks "the additions necessary to compute its value are
    /// completed before the adding of the operand"), so it is refused, once per cycle, naming the entries on it.
    /// Edges are only those of counter → counter: a SOURCE or VALUE entry contains no SUM clause, so it ends a chain.</summary>
    internal void ScreenRolledChains()
    {
        var edges = new Dictionary<ReportSumFamily, List<ReportSumFamily>>(ReferenceEqualityComparer.Instance);
        // The first rolled addend each counter writes: where a cycle through the counter is reported.
        var firstAddend = new Dictionary<ReportSumFamily, ReportSumAddend>(ReferenceEqualityComparer.Instance);
        foreach (var r in _scope.Declared)
            foreach (var sum in r.Sums)
                foreach (var a in sum.Terms.SelectMany(t => t.Addends).Where(a => a.Rolled))
                    foreach (var o in a.RolledFrom)
                        if (o.Sum is { } s)
                        {
                            if (!edges.TryGetValue(sum.Family, out var outgoing)) edges[sum.Family] = outgoing = [];
                            if (!outgoing.Contains(s.Family)) outgoing.Add(s.Family);
                            firstAddend.TryAdd(sum.Family, a);
                        }
        var done = new HashSet<ReportSumFamily>(ReferenceEqualityComparer.Instance);
        var path = new List<ReportSumFamily>();
        void Visit(ReportSumFamily f)
        {
            int at = path.IndexOf(f);
            if (at >= 0)
            {
                var cycle = path.Skip(at).Append(f).Select(x => $"'{x.Name ?? "FILLER"}' of report '{x.Report.DisplayName}'");
                using var cycleAt = Edition.At(firstAddend[f].At);
                Edition.Error(DiagnosticCatalog.ReportSumDataNameRule, "a chain of SUM data-name-1 references never terminates: "
                    + $"{string.Join(" → ", cycle)} — any chain of reference shall terminate at an entry that does not contain a SUM "
                    + $"clause referring to a data-name-1 defined in the report section ({Edition.Edition.CiteRuleFrom2002("§2002:13.16.52.2 SR3e", "§2023:13.18.54.3 SR4e", y2014: "§2014:13.18.54.2 SR4e")})");
                return;
            }
            if (!done.Add(f)) return;
            path.Add(f);
            if (edges.TryGetValue(f, out var next)) foreach (var n in next) Visit(n);
            path.RemoveAt(path.Count - 1);
        }
        foreach (var f in edges.Keys.ToList()) Visit(f);
    }

    /// <summary>Resolve one <c>UPON data-name-2</c> operand (ISO §2023:13.18.54.3 SR7 — "Data-name-2 shall be the name
    /// of a detail. It may be qualified only by a report-name") through the ONE report-group funnel, which owns
    /// the §2023:8.4.2.2.3 SR1 ambiguity rule as well. The TYPE test is SR7's own sentence: a
    /// control footing or a report heading is not a detail, and §2023:13.18.54.4 GR7c.2 can only fire for a detail,
    /// because only a detail is GENERATE-able (§2023:14.9.16.3 SR1). Below 2002 the detail must be of the SUM's own report
    /// (§1985:XIII.3.19.3 SR2), asked first.</summary>
    internal void ResolveUponDetail(ReportDetailRef det, ReportModel model)
    {
        string where = $"RD '{model.DisplayName}': the UPON operand '{det}'";
        using var uponAt = Edition.At(det.At);   // the operand as written
        // ⛔ §1985:XIII.3.19.3 SR2 — "Data-name-1 must be the name of a detail report group described in the same report as
        // the control footing report group in which the SUM clause appears": SR2 restricts what the name may DENOTE; it does
        // not make a nonunique name unique, so the name resolves across the unit at every edition ("For each nonunique
        // user-defined name that is explicitly referenced, uniqueness must be established through a sequence of qualifiers
        // which precludes any ambiguity of reference", §1985:IV.4.3.8.1 SRL2.1) and below 2002 a detail of ANOTHER report is
        // then refused by name. COBOL-2002's SR7 lets the report-name qualifier name any report.
        var match = ReportGroupResolution.Resolve(_d, _d.ClauseSyntax.UponOperands[det], where, out var owner, out var group, NameReach.Own, preferred: model);
        if (match == ReportGroupResolution.Match.Ambiguous) return;   // COBOL1920 is reported; binding its first candidate cascades
        if (match == ReportGroupResolution.Match.None)
        {
            Edition.Error(DiagnosticCatalog.ReportSumUponNotDetail, $"{where} does not name a report group. Data-name-2 shall be "
                + $"the name of a detail ({Edition.Edition.CiteRuleByChain("§2023:13.18.54.3 SR7", y2002: "§2002:13.16.52.2 SR6", y2014: "§2014:13.18.54.2 SR7")}).");
            return;
        }
        if (group!.Kind is not ReportGroupKindModel.Detail)
        {
            Edition.Error(DiagnosticCatalog.ReportSumUponNotDetail, $"{where} names a report group of TYPE "
                + $"{ReportGroupTypeWords(group.Kind)}; data-name-2 shall be the name of a DETAIL ("
                + Edition.Edition.CiteRule("§1985:XIII.3.19.3 SR2) — only a detail is the operand of a GENERATE statement (§1985:XIII.4.3.3 SR1), "
                    + "which is the event the UPON phrase selects subtotalling on (§1985:XIII.3.19.4 GR8).",
                    "§2023:13.18.54.3 SR7) — only a detail is the operand of a GENERATE statement (§2023:14.9.16.3 SR1), "
                    + "which is the event §2023:13.18.54.4 GR7c.2 accumulates on.",
                        y2002: "§2002:13.16.52.2 SR6) — only a detail is the operand of a GENERATE statement (§2002:14.8.15.2 SR1), "
                    + "which is the event §2002:13.16.52.3 GR7c.2 accumulates on.",
                        y2014: "§2014:13.18.54.2 SR7) — only a detail is the operand of a GENERATE statement (§2014:14.9.15.2 SR1), "
                    + "which is the event §2014:13.18.54.3 GR7c.2 accumulates on."));
            return;
        }
        if (!DialectBehaviors.IsActive(DialectBehavior.SumUponSameReport, Edition.DialectLevel) && !ReferenceEquals(owner, model))
        {
            Edition.Error(DiagnosticCatalog.ReportSumUponNotDetail, $"{where} names a detail report group of report "
                + $"'{owner?.DisplayName}', another report than the control footing's '{model.DisplayName}': data-name-1 must be the name of "
                + "a detail report group described in the same report as the control footing report group in which the "
                + "SUM clause appears (§1985:XIII.3.19.3 SR2)");
            return;
        }
        // A detail of ANOTHER report (SR7's report-name qualifier): GR7 c) 2) accumulates on a GENERATE of that detail,
        // which runs on THAT report's engine, so the emitter registers the addition with it (`AddGenerateTrigger`) —
        // the owner travels with the operand.
        det.Detail = group;
        det.Owner = owner;
    }

    /// <summary>A SUM term whose UPON phrase names a detail of ANOTHER report is evaluated by a GENERATE of that detail
    /// (§2023:13.18.54.4 GR7c.2), so the report that owns the detail records the term: its presentation evaluates the term's
    /// operands (<see cref="ReportModel.UponTriggeredTerms"/>). Asked once every UPON operand of the term has resolved.</summary>
    internal static void RecordUponTriggers(ReportSumTerm term, ReportModel model)
    {
        foreach (var det in term.Upon)
            if (det.Owner is { } owner && !ReferenceEquals(owner, model) && !owner.UponTriggeredTerms.Contains(term))
                owner.UponTriggeredTerms.Add(term);
    }
}
