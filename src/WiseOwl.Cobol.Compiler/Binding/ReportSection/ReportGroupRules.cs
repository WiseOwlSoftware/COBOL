// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.ReportSection;

using Core = CobolParserCore;

/// <summary>
/// ⛔ THE REPORT SECTION'S STATIC RULE FACTS AND WORDS (kb/Work PB6672; DESIGN-architecture-review.md §8.3 (12), step 2): what a
/// report group description entry IS as written (its group type, whether it is a group, an absolute LINE or COLUMN clause in a
/// run of entries, a LINE clause above it), the §1985:XIII.3.20.3 SR5 control-data relation and its words, the §2023:13.18.54.3
/// SR4 f) group-type pairing and a group type in the standard's words. It reports nothing and holds no edition context: the
/// report section's binder imports it with <c>using static</c>, and the procedure division's <c>ReportWriterBinder</c> and
/// <c>DataBinder.ScreenReportSignClauses</c> name it, so neither phase depends on the declaration binder's type.
/// </summary>
internal static class ReportGroupRules
{
    /// <summary>The ONE reading of §1985:XIII.3.20.3 SR5's subject (kb/Work PB5079, PB5424): whether a reference to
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
    /// ELEMENTARY. The ONE reader of that fact for the flat screens (<c>ReportSectionBinder.ScreenReportEntryClausePresence</c>,
    /// <see cref="DataBinder.ScreenReportSignClauses"/>), over one run of the flat entry array.</summary>
    internal static bool IsReportGroupEntry(Core.ReportGroupEntryContext[] entries, int self) =>
        int.TryParse(entries[self].levelNumber().GetText(), out int level)
        && self + 1 < entries.Length
        && int.TryParse(entries[self + 1].levelNumber().GetText(), out int next) && next > level;

    /// <summary>True when <paramref name="self"/> "is subordinate to an entry with a LINE clause" — the
    /// qualifier ISO §2023:13.18.38.3 SR25 (the "is subordinate to an entry with a LINE clause" leg) and §2023:13.18.38.4 GR10b/GR12b attach to the COLUMN legs. An ANCESTOR is a
    /// preceding entry with a strictly lower level-number, taken innermost-first (the §2023:13.15 level hierarchy).</summary>
    internal static bool SubordinateToLineClause(Core.ReportGroupEntryContext[] entries, int self)
    {
        if (!int.TryParse(entries[self].levelNumber().GetText(), out int level)) return false;
        for (int k = self - 1; k >= 0; k--)
        {
            if (!int.TryParse(entries[k].levelNumber().GetText(), out int lv) || lv >= level) continue;
            level = lv;
            if (entries[k].reportGroupBody().reportGroupClause().Any(c => c.reportLineClause() is not null)) return true;
            if (lv == 1) break;
        }
        return false;
    }

    /// <summary>True when <paramref name="tree"/> contains a word terminal spelled <paramref name="word"/>
    /// (case-insensitive) — the VARYING-counter / report-section-name reference scans.</summary>
    internal static bool HasWord(Antlr4.Runtime.Tree.IParseTree tree, string word)
    {
        if (tree is Antlr4.Runtime.Tree.ITerminalNode t)
            return CobolNames.Same(t.GetText(), word);
        for (int i = 0; i < tree.ChildCount; i++)
            if (HasWord(tree.GetChild(i), word)) return true;
        return false;
    }

    /// <summary>THE ONE TYPE READER: the report group type a TYPE clause names (ISO §2023:13.18.57 Format 2 + the SR9
    /// abbreviations). <c>ReportSectionBinder.BindGroupType</c> and the flat-entry screens that need the TYPE before the group is
    /// built (<c>ReportSectionBinder.ScreenReportLineClauses</c>) both read it here.</summary>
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
    /// before the group is built (<c>ReportSectionBinder.ScreenReportLineClauses</c>, <c>ReportSectionBinder.ScreenReportEntryClausePresence</c>):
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
}
