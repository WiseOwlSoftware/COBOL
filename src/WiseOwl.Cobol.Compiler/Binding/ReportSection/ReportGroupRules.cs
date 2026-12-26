// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.ReportSection;

using Core = CobolParserCore;

/// <summary>
/// ⛔ THE REPORT SECTION'S STATIC RULE FACTS AND WORDS (DESIGN-architecture-review.md §8.3 (12), step 2): what a
/// report group description entry IS as written (its group type, whether it is a group, an absolute LINE or COLUMN clause in a
/// run of entries, a LINE clause above it), the §1985:XIII.3.20.3 SR5 control-data relation and its words, the §2023:13.18.54.3
/// SR4 f) group-type pairing and a group type in the standard's words. It reports nothing and holds no edition context: the
/// report section's binder imports it with <c>using static</c>, and the procedure division's <c>ReportWriterBinder</c> and
/// <c>DataBinder.ScreenReportSignClauses</c> name it, so neither phase depends on the declaration binder's type.
/// </summary>
internal static class ReportGroupRules
{
    /// <summary>The ONE reading of §1985:XIII.3.20.3 SR5's subject: whether a reference to
    /// <paramref name="item"/> from a report group of kind <paramref name="kind"/> of <paramref name="model"/> references control
    /// data the rule forbids, and which CONTROL operand it meets; null when the group's kind is not one the rule names (control
    /// footing, page heading, page footing, report footing) or the item meets none. The edition is the caller's question.</summary>
    internal static (string Relation, ReportControlModel Control)? ControlDataReferenceOf(ReportModel model, ReportGroupKindModel kind,
        DataItem item)
    {
        if (kind is not (ReportGroupKindModel.ControlFooting or ReportGroupKindModel.PageHeading
                or ReportGroupKindModel.PageFooting or ReportGroupKindModel.ReportFooting)) return null;
        bool pageGroup = kind is ReportGroupKindModel.PageHeading or ReportGroupKindModel.PageFooting;
        foreach (var control in model.Controls)
            if (control.Item is { } controlItem && SourceControlRelation(item, controlItem, pageGroup) is { } relation)
                return (relation, control);
        return null;
    }

    /// <summary>The rule's words for a diagnostic about <paramref name="what"/> ("SOURCE clauses", "USE statements") in a report
    /// group of kind <paramref name="kind"/>, ending with the citation.</summary>
    internal static string ControlDataRuleWords(ReportGroupKindModel kind, string what) =>
        (kind is ReportGroupKindModel.PageHeading or ReportGroupKindModel.PageFooting
            ? $"in page heading and page footing report groups {what} must not reference control data-names, nor a group "
              + "containing, an item subordinate to, or a redefinition or renaming of a control data item"
            : $"in control footing and report footing report groups {what} must not reference a group item containing a "
              + "control data item, a data item subordinate to one, or a redefinition or renaming of any part of one")
        + " (§1985:XIII.3.20.3 SR5)";

    /// <summary>How a SOURCE operand's <paramref name="item"/> relates to a control data item in the ways §1985:XIII.3.20.3 SR5
    /// forbids, as a phrase for the diagnostic ("is …"); null for none. The control data item ITSELF is forbidden in a page
    /// heading or page footing only (<paramref name="pageGroup"/>), the closing sentence of the rule.</summary>
    private static string? SourceControlRelation(DataItem item, DataItem control, bool pageGroup)
    {
        if (ReferenceEquals(item, control)) return pageGroup ? "is the control data item" : null;
        if (IsAncestorOf(item, control)) return "is a group item containing the control data item";
        if (IsAncestorOf(control, item)) return "is a data item subordinate to the control data item";
        // c) — a redefinition or renaming of ANY PART of the control data item. Neither ancestry nor descent holds here, so a
        // shared byte can come only through a REDEFINES or a RENAMES: the question is the STORAGE overlap the layout proves
        // (StorageExtent), never the shape of the REDEFINES chains. A RENAMES item is the storage its alias covers, and a
        // table element is every one of its occurrences (a table that redefines the control data item redefines part of
        // it if ANY occurrence shares a byte). An extent the compiler cannot prove (a variable-length item) is not asked.
        if (StorageExtent.OfEveryOccurrence(item) is { } itemExtents && StorageExtent.OfItem(control) is { } controlExtent
            && itemExtents.Overlaps(controlExtent))
            return item.Renames is not null ? "is a renaming of part of the control data item"
                : "is a redefinition of part of the control data item";
        return null;
    }

    private static bool IsAncestorOf(DataItem ancestor, DataItem item)
    {
        for (var x = item.Parent; x is not null; x = x.Parent)
            if (ReferenceEquals(x, ancestor)) return true;
        return false;
    }

    /// <summary>True when any entry in <c>[start, end)</c> carries a LINE clause with an ABSOLUTE operand
    /// (ISO §2023:13.18.38.3 SR25a/SR25b).</summary>
    internal static bool AbsoluteLineClauseIn(Core.ReportGroupEntryContext[] entries, int start, int end)
    {
        for (int k = start; k < end; k++)
            foreach (var clause in entries[k].reportGroupBody().reportGroupClause())
                if (clause.reportLineClause() is { } lc
                    && lc.reportLineOperand().Any(o => o.reportRelativeSign() is null && o.integerOperand() is not null))
                    return true;
        return false;
    }

    /// <summary>True when any entry in <c>[start, end)</c> carries a COLUMN clause with an ABSOLUTE operand
    /// (ISO §2023:13.18.38.3 SR25c / SR25 d)).</summary>
    internal static bool AbsoluteColumnClauseIn(Core.ReportGroupEntryContext[] entries, int start, int end)
    {
        for (int k = start; k < end; k++)
            foreach (var clause in entries[k].reportGroupBody().reportGroupClause())
                if (clause.reportColumnClause() is { } cc && cc.reportColumnOperand().Any(o => o.reportRelativeSign() is null))
                    return true;
        return false;
    }

    /// <summary>True when the entry at <paramref name="self"/> is a report GROUP — the entry after it is subordinate to it
    /// (§2023:13.15.4 GR1: "The report group is defined by this entry and all its subordinate entries"); otherwise it is
    /// ELEMENTARY. The ONE reader of that fact for the flat screens (<c>ReportEntryScreens.ScreenReportEntryClausePresence</c>,
    /// <see cref="DataBinder.ScreenReportSignClauses"/>), over one run of the flat entry array.</summary>
    internal static bool IsReportGroupEntry(Core.ReportGroupEntryContext[] entries, int self) =>
        entries[self].levelNumber().Value() is { } level
        && self + 1 < entries.Length
        && entries[self + 1].levelNumber().Value() is { } next && next > level;

    /// <summary>True when <paramref name="self"/> "is subordinate to an entry with a LINE clause" — the
    /// qualifier ISO §2023:13.18.38.3 SR25 (the "is subordinate to an entry with a LINE clause" leg) and §2023:13.18.38.4 GR10b/GR12b attach to the COLUMN legs. An ANCESTOR is a
    /// preceding entry with a strictly lower level-number, taken innermost-first (the §2023:13.15 level hierarchy).</summary>
    internal static bool SubordinateToLineClause(Core.ReportGroupEntryContext[] entries, int self)
    {
        if (entries[self].levelNumber().Value() is not { } level) return false;
        for (int k = self - 1; k >= 0; k--)
        {
            if (entries[k].levelNumber().Value() is not { } lv || lv >= level) continue;
            level = lv;
            if (entries[k].reportGroupBody().reportGroupClause().Any(c => c.reportLineClause() is not null)) return true;
            if (lv == 1) break;
        }
        return false;
    }

    /// <summary>True when <paramref name="tree"/> contains a word terminal spelled <paramref name="word"/>
    /// (case-insensitive) — the VARYING-counter / report-section-name reference scans.</summary>
    internal static bool HasWord(Antlr4.Runtime.Tree.IParseTree tree, string word) => FindWord(tree, word) is not null;

    /// <summary>The words <paramref name="tree"/> writes, as the model keeps them (<see cref="WrittenWords"/>): it contains exactly the words
    /// <see cref="HasWord"/> finds.</summary>
    internal static WrittenWords WordsOf(Antlr4.Runtime.Tree.IParseTree tree)
    {
        var words = new List<string>();
        Read(tree);
        return new WrittenWords(words);

        void Read(Antlr4.Runtime.Tree.IParseTree node)
        {
            if (node is Antlr4.Runtime.Tree.ITerminalNode t) { words.Add(t.GetText()); return; }
            for (int i = 0; i < node.ChildCount; i++) Read(node.GetChild(i));
        }
    }

    /// <summary>The first word terminal of <paramref name="tree"/> spelled <paramref name="word"/>, or null.</summary>
    private static Antlr4.Runtime.Tree.ITerminalNode? FindWord(Antlr4.Runtime.Tree.IParseTree tree, string word)
    {
        if (tree is Antlr4.Runtime.Tree.ITerminalNode t) return CobolNames.Same(t.GetText(), word) ? t : null;
        for (int i = 0; i < tree.ChildCount; i++)
            if (FindWord(tree.GetChild(i), word) is { } found) return found;
        return null;
    }

    /// <summary>The reference of <paramref name="tree"/> that writes <paramref name="word"/>, as a message names it: the whole reference
    /// when the word is one of its QUALIFIERS (<c>ITEM-A OF DL</c> refers to ITEM-A, not to DL), else the word itself. Null when the
    /// tree does not write the word.</summary>
    internal static string? ReferenceWriting(Antlr4.Runtime.Tree.IParseTree tree, string word)
    {
        if (FindWord(tree, word) is not { } found) return null;
        for (var node = found.Parent; node is not null && !ReferenceEquals(node, tree); node = node.Parent)
        {
            if (node is Core.SubscriptPartContext or Core.RefModPartContext) break;   // a reference of its own, inside another's suffix
            if (node is Core.QualificationContext { Parent.Parent: Core.DataReferenceContext reference }) return WrittenSource.Of(reference);
        }
        return word;
    }

    /// <summary>THE ONE TYPE READER: the report group type a TYPE clause names (ISO §2023:13.18.57 Format 2 + the SR9
    /// abbreviations). <c>ReportEntryBinder.BindGroupType</c> and the flat-entry screens that need the TYPE before the group is
    /// built (<c>ReportEntryScreens.ScreenReportLineClauses</c>) both read it here.</summary>
    internal static ReportGroupKindModel GroupKindOf(Core.ReportGroupTypeContext t) => t.Start.Type switch
    {
        // Decided by the phrase's FIRST token (and the word after REPORT / PAGE / CONTROL): `PAGE` is also a
        // terminal of a control heading's OR PAGE phrase (§2023:13.18.57.2), so a test on `t.PAGE()` would classify
        // `CONTROL HEADING CX OR PAGE` as a page heading.
        CobolLexer.RH => ReportGroupKindModel.ReportHeading,
        CobolLexer.PH => ReportGroupKindModel.PageHeading,
        CobolLexer.CH => ReportGroupKindModel.ControlHeading,
        CobolLexer.DE or CobolLexer.DETAIL => ReportGroupKindModel.Detail,
        CobolLexer.CF => ReportGroupKindModel.ControlFooting,
        CobolLexer.PF => ReportGroupKindModel.PageFooting,
        CobolLexer.REPORT => t.HEADING() is not null ? ReportGroupKindModel.ReportHeading : ReportGroupKindModel.ReportFooting,
        CobolLexer.PAGE => t.HEADING() is not null ? ReportGroupKindModel.PageHeading : ReportGroupKindModel.PageFooting,
        CobolLexer.CONTROL => t.HEADING() is not null ? ReportGroupKindModel.ControlHeading : ReportGroupKindModel.ControlFooting,
        _ => ReportGroupKindModel.ReportFooting,   // RF — the last of the seven alternatives
    };

    /// <summary>The group type a level-01 entry's written TYPE clause names, for the flat-entry screens that run
    /// before the group is built (<c>ReportEntryScreens.ScreenReportLineClauses</c>, <c>ReportEntryScreens.ScreenReportEntryClausePresence</c>):
    /// through <see cref="GroupKindOf"/>, and <see cref="ReportGroupKindModel.Detail"/> — the group model's own
    /// default — when the entry writes none.</summary>
    internal static ReportGroupKindModel WrittenGroupKind(Core.ReportGroupEntryContext ge) =>
        WrittenGroupType(ge) is { } t ? GroupKindOf(t) : ReportGroupKindModel.Detail;

    /// <summary>The TYPE phrase an entry writes (the last one when a repeated clause was written — §2023:13.18.57 has no
    /// ellipsis and <c>ReportSectionBinder.UnrepeatedElements</c> diagnoses it elsewhere), or null.</summary>
    internal static Core.ReportGroupTypeContext? WrittenGroupType(Core.ReportGroupEntryContext ge) =>
        ge.reportGroupBody().reportGroupClause().Select(c => c.reportTypeClause()?.reportGroupType()).LastOrDefault(t => t is not null);

    /// <summary>SR4 f) — within ONE report description, the report types of the SUM entry's group (<paramref name="current"/>)
    /// and of the group that defines data-name-1 (<paramref name="defining"/>) that are permitted together.
    /// "Associated with a lower level of control" is a LARGER index in the control hierarchy, which runs major → minor
    /// (§2023:13.18.16.4 GR1); a body group is a detail, a control heading or a control footing (§2023:13.18.57.3 SR15).</summary>
    internal static bool GroupCombinationPermitted(ReportGroupModel current, ReportGroupModel defining) => current.Kind switch
    {
        ReportGroupKindModel.ControlFooting => defining.Kind == ReportGroupKindModel.Detail
            || (defining.Kind == ReportGroupKindModel.ControlFooting && defining.ControlLevel > current.ControlLevel),
        ReportGroupKindModel.Detail => defining.Kind == ReportGroupKindModel.Detail,
        ReportGroupKindModel.ReportFooting => defining.Kind != ReportGroupKindModel.ReportHeading,
        ReportGroupKindModel.PageFooting => defining.Kind is ReportGroupKindModel.Detail
            or ReportGroupKindModel.ControlHeading or ReportGroupKindModel.ControlFooting,
        _ => false,
    };

    /// <summary>A report group's TYPE in the standard's own words, for a diagnostic (ISO §2023:13.18.57.2).</summary>
    internal static string ReportGroupTypeWords(ReportGroupKindModel kind) => kind switch
    {
        ReportGroupKindModel.ReportHeading => "REPORT HEADING",
        ReportGroupKindModel.PageHeading => "PAGE HEADING",
        ReportGroupKindModel.ControlHeading => "CONTROL HEADING",
        ReportGroupKindModel.ControlFooting => "CONTROL FOOTING",
        ReportGroupKindModel.PageFooting => "PAGE FOOTING",
        ReportGroupKindModel.ReportFooting => "REPORT FOOTING",
        _ => "DETAIL",
    };

    /// <summary>⛔ THE ONE SHAPE SCREEN FOR A CONTROL OPERAND — the syntax rules over data-name-1, one arm per
    /// rule. Returns the diagnostic to raise and the clause of the message naming the rule
    /// violated, or null when the operand is legal. Each arm carries its OWN descriptor, so a rule from outside
    /// §2023:13.18.16.3 keeps its own citation instead of being folded into a clause list it does not belong to.
    /// <para>Every arm was MISSING and each was measured before it was written: SR3 and SR5 compiled and RAN
    /// silently; SR7 and the INDEX shape compiled and then staged a RUNTIME loud — a syntax rule demands a
    /// compile-time rejection, and the emitter's loud is a backstop, not the verdict. Note the SR5/SR7 pair is
    /// exactly the trap <c>feedback_validate_the_premise_not_only_the_rule</c> names: an occurs-DEPENDING table
    /// does NOT make a group "variable-length" (§2023:8.5.1.12.1 defines that term over dynamic-length elementary
    /// items and dynamic-CAPACITY tables), so SR7 does not reach the ODO shape and SR5 exists precisely because
    /// it does not — two rules, two arms, and a screen written for only one of them would leave the other
    /// open.</para>
    /// <para>⛔ THE SR3 ARM RECOGNISES A TABLE WITH <see cref="DataItem.IsTable"/>, NOT <c>Occurs is not null</c>.
    /// <see cref="DataItem.Occurs"/> is the FIXED physical capacity and is NULL
    /// for a Format-4 dynamic-capacity table, so the first spelling missed BOTH dynamic shapes — the operand that
    /// IS the dynamic table and the operand subordinate to one — and SR7 structurally cannot cover the first of
    /// them (§2023:8.5.1.12.1 defines "variable-length group" over items SUBORDINATE to the group, so the table entry
    /// itself is never one). Measured: both compiled clean and reached ReportWriterEmitter's runtime loud. This is
    /// a table-RECOGNITION site, which is exactly what <c>IsTable</c>'s own doc-comment says it is for.</para></summary>
    internal static (DiagnosticDescriptor Code, string Clause)? ControlOperandShapeViolation(
        DataItem item, EditionInfo edition, bool occursAdmitted, bool indexAdmitted)
    {
        // At COBOL-85 no rule names OCCURS here (the lineage records 2023's SR3 NEW, and §1985:XIII.3.7.3 SR1 is the report-section
        // ban plus "Data-name-1 may be qualified"): 1985 refuses the operand because a data-name in a general format may not be
        // subscripted unless the format permits it (§1985:III.2), and SR1 permits only qualification. So the 1985 arm is that
        // composite, written by hand (SR1 alone says nothing of OCCURS).
        // "Subject to an OCCURS clause" is §2023:8.4.2.3.3 SR2's question under another name, so it is asked through
        // THE one walk (DataItem.SubscriptLevels, outermost first); the message names the
        // INNERMOST level.
        // Not reached at 2002, which admits the subscript (SubscriptedClauseOperand.Control).
        if (!occursAdmitted && item.SubscriptLevels() is [.., var innermost])
            return (DiagnosticCatalog.ReportControlOperandShape,
                $"is subject to the OCCURS clause on '{innermost.DisplayName}': data-name-1 shall "
                + $"not be {edition.Cite("subject to any OCCURS clauses", "subject to any OCCURS clauses", y2014: "subscripted", y2002: "subscripted")} "
                + $"({edition.CiteRule("§1985:XIII.3.7.3 SR1: only qualification of data-name-1 is permitted, and a data-name in a general format \"must not be reference-modified, subscripted, or qualified unless specifically permitted\", §1985:III.2", "§2023:13.18.16.3 SR3", y2002: null, y2014: "§2014:13.18.16.2 SR3")})");
        if (RecordTree.OdoTableBeneath(item) is { } odo)
            return (DiagnosticCatalog.ReportControlOperandShape,
                $"has the occurs-depending table '{odo.DisplayName}' subordinate to it: the "
                + "entry specified by data-name-1 shall not have an occurs-depending table subordinate to it "
                + $"({edition.CiteRuleByChain("§2023:13.18.16.3 SR5", y2002: "§2002:13.16.15.2 SR5", y2014: "§2014:13.18.16.2 SR5")})");
        if (item.IsGroup && RecordTree.HasVariableLengthSubordinate(item))
            return (DiagnosticCatalog.ReportControlOperandShape,
                "is a variable-length group (ISO " + edition.CiteFrom2014("§2014:8.5.1.9", "§2023:8.5.1.12.1") + " — a dynamic-length elementary item or a "
                + "dynamic-capacity table is subordinate to it): data-name-1 shall not reference a "
                + "variable-length group (ISO " + edition.CiteFrom2014("§2014:13.18.16.2 SR7", "§2023:13.18.16.3 SR7") + ")");
        // §2023:13.18.60.3 SR10 closes the set of contexts in which an index data item may be referenced EXPLICITLY,
        // and §2023:8.4.5 makes a data-division clause naming a data item exactly such an explicit reference: "a
        // specification in the environment or data division may specify the name of a data item as an explicit
        // reference in order to identify those data items that are to be referenced implicitly in procedure
        // division statements related to such specifications." The CONTROL clause is not on SR10's list. COBOL-85 has neither
        // rule and provides for the control instead (§1985:XIII.3.7.4 GR3b; <see cref="EditionInfo.ControlOperandMayBeIndexDataItem"/>),
        // so <paramref name="indexAdmitted"/> skips the arm there.
        if (!indexAdmitted && item.Pic is { Usage: Usage.Index })
            return (DiagnosticCatalog.ReportControlOperandIndex,
                "is an index data item: \"" + ExplicitReferenceLists.Index + "\" (ISO " + edition.CiteFrom2002("§2002:13.16.58.2 SR9", "§2023:13.18.60.3 SR10", y2014: "§2014:13.18.60.2 SR10") + "; a CONTROL clause naming it is an explicit reference, "
                + "" + edition.CiteFrom2002("§2002:8.4.4", "§2023:8.4.5", y2014: "§2014:8.4.4") + ")");
        return null;
    }
}
