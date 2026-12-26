// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;


namespace WiseOwl.Cobol.Compiler.Binding.ReportSection;

using static WiseOwl.Cobol.Compiler.Binding.ReportSection.ReportGroupRules;
using static WiseOwl.Cobol.Compiler.Binding.ReportSection.ReportPageGeometry;

using Core = CobolParserCore;
using ReportNextGroup = WiseOwl.Cobol.Runtime.IO.ReportNextGroup;
using ReportNextGroupKind = WiseOwl.Cobol.Runtime.IO.ReportNextGroupKind;
using WiseOwl.Cobol.Runtime;

/// <summary>
/// ⛔ THE NEXT GROUP CLAUSE (DESIGN-architecture-review.md §8.3 (12), step 7): §2023:13.18.37.1, "The NEXT GROUP clause specifies additional
/// blank lines", bound once per RD after the walk and read against the group's lines through <see cref="ReportPageGeometry"/>
/// (§2023:13.18.37.3 SR1). The report section's binder holds it as <c>_nextGroup</c>.
/// </summary>
internal sealed class ReportNextGroupBinder(DataBinder host, ReportScope scope) : ReportSectionPart(host, scope)
{
    /// <summary>⛔ THE NEXT GROUP CLAUSE (ISO §2023:13.18.37), bound once per RD after every group is
    /// complete — its syntax rules read the group's TYPE (which may follow the clause in the entry) and, for SR6a,
    /// SR6c and SR7, the group's lines. The binding is the runtime's own
    /// <see cref="WiseOwl.Cobol.Runtime.IO.ReportNextGroup"/>; the engine applies it after the group's last line is
    /// printed (§2023:13.18.37.4 GR2).
    /// <list type="bullet">
    /// <item>§2023:13.15.3 SR6 — "The NEXT GROUP clause may be specified only in a level 1 entry." Screened over the flat
    /// entry array, so a §2023:13.18.38 Format 3 replay cannot report it once per repetition.</item>
    /// <item>§2023:13.18.37.3 SR1 — "Integer-1 and integer-2 shall not exceed the page limit, or 9999 if the report is
    /// not divided into pages." (Unsigned: the grammar's integerLiteral carries no sign, and SR2's PLUS/+ is the
    /// relative operator, not a sign.)</item>
    /// <item>SR3 — "If the report is not divided into pages, only the relative form of the clause may be
    /// specified."</item>
    /// <item>SR4 — "The NEXT GROUP clause shall not be specified in a page heading or report footing."</item>
    /// <item>SR5 — "The NEXT PAGE phrase shall not be specified in a page footing."</item>
    /// <item>SR6 a/b/c and SR7 a/b — the absolute and relative integers against the report heading, body group and
    /// page footing regions. "The minimum last line number of the report group" is the last line the group
    /// prints when every line that can be absent IS absent (a PRESENT WHEN chain or an OCCURS DEPENDING guard):
    /// an absent line can only leave the last line where an earlier line put it, so the unconditional lines
    /// alone bound it from below. A group with no unconditional line has no such bound and the comparison with
    /// it is not made.</item>
    /// </list></summary>
    internal void BindNextGroupClauses(Core.ReportGroupEntryContext[] entries, ReportModel model)
    {
        string NextGroupRule(string rule2023, string rule1985) =>
            Edition.Edition.Cite(rule1985, $"§2023:13.18.37.3 {rule2023}",
                y2002: $"§2002:13.16.35.2 {rule2023}", y2014: $"§2014:13.18.37.2 {rule2023}");
        foreach (var ge in entries)
        {
            int level = ge.levelNumber().Value() ?? 0;
            if (level == 1) continue;
            foreach (var c in ge.reportGroupBody().reportGroupClause())
                if (c.reportNextGroupClause() is { } misplaced)
                {
                    using var _ = Edition.At(misplaced);
                    Edition.Error(DiagnosticCatalog.ReportNextGroupClauseRule, $"RD '{model.DisplayName}' entry "
                        + $"'{ge.dataName().NameOrNull() ?? "FILLER"}' is a level {level} entry; the NEXT GROUP "
                        + $"clause may be specified only in a level 1 entry ({Edition.Edition.CiteRule("§1985:XIII.3.9.2, whose format 1 alone prints it", "§2023:13.15.3 SR6", y2002: "§2002:13.13.2 SR6", y2014: "§2014:13.15.2 SR6")})");
                }
        }
        foreach (var g in model.Groups)
        {
            if (!_d.ClauseSyntax.NextGroupClauses.TryGetValue(g, out var ngc)) continue;
            using var _ = Edition.At(ngc);
            var ng = ngc.PAGE() is not null
                ? new ReportNextGroup(ReportNextGroupKind.NextPage, 0, ngc.RESET() is not null)
                : new ReportNextGroup(ngc.reportRelativeSign() is not null
                    ? ReportNextGroupKind.Relative : ReportNextGroupKind.Absolute,
                    _d.IntegerOperands.IntegerOperandValue(ngc.integerOperand(), $"RD '{model.DisplayName}' group '{g.Name ?? "FILLER"}'") ?? IntegerOperandConstants.RecoveredIntegerOperand);
            g.NextGroup = ng;
            string where = $"RD '{model.DisplayName}' group '{g.Name ?? "FILLER"}' ({ReportGroupTypeWords(g.Kind)})";
            void Violation(string rule) =>
                Edition.Error(DiagnosticCatalog.ReportNextGroupClauseRule, $"{where}: {rule}");

            // §1985:XIII.3.16.3 SR1 — "A report group entry must not contain a NEXT GROUP clause unless the description of that
            // report group contains at least one LINE NUMBER clause." COBOL-2002 and later keep no such rule.
            if (!DialectBehaviors.IsActive(DialectBehavior.NextGroupNeedsLineNumber, Edition.DialectLevel) && g.Lines.Count == 0)
                Violation("the description of the report group contains no LINE NUMBER clause; a report group entry must not "
                    + "contain a NEXT GROUP clause unless the description of that report group contains at least one LINE "
                    + "NUMBER clause (§1985:XIII.3.16.3 SR1)");

            if (g.Kind is ReportGroupKindModel.PageHeading or ReportGroupKindModel.ReportFooting)
            {
                Violation("the NEXT GROUP clause shall not be specified in a page heading or report footing ("
                    + $"{EditionInfo.Designated(NextGroupRule("SR4", "§1985:XIII.3.16.3 SR5"))})");
                continue;
            }
            if (ng.Kind == ReportNextGroupKind.NextPage)
            {
                if (g.Kind == ReportGroupKindModel.PageFooting)
                    Violation($"the NEXT PAGE phrase shall not be specified in a page footing ({EditionInfo.Designated(NextGroupRule("SR5", "§1985:XIII.3.16.3 SR4"))})");
                if (!model.Paged)
                    Violation("the report is not divided into pages, so only the relative form of the NEXT GROUP "
                        + $"clause may be specified ({EditionInfo.Designated(NextGroupRule("SR3", "§1985:XIII.3.16.3 SR3"))})");
                continue;
            }
            bool absolute = ng.Kind == ReportNextGroupKind.Absolute;
            // §2023:13.18.37.3 SR1 (§2002:13.16.35.2 SR1 the same) bounds both integers by the page limit, or 9999. COBOL-85 has no
            // such rule: §1985:XIII.3.16.3 SR2 bounds both to three significant digits, and each group type's
            // presentation rules bound the rest. The absolute integer of a body group lies between FIRST DETAIL and FOOTING
            // (§1985:XIII.3.10.8 GR5), of a report heading below FIRST DETAIL (§1985:XIII.3.10.6 GR4a), of a page footing at most
            // the page limit (§1985:XIII.3.10.9 GR4a); a relative one is bounded for a report heading and a page footing
            // (GR4b of each), and for a body group by nothing: its final LINE-COUNTER setting stops at the FOOTING integer
            // (§1985:XIII.3.10.8 GR6b), and a report with no PAGE clause has no vertical subdivisions (§1985:XIII.3.10.2).
            if (DialectBehaviors.IsActive(DialectBehavior.ReportVerticalIntegerLimit, Edition.DialectLevel) && ng.Value > model.VerticalLimit)
                Violation($"{(absolute ? "integer-1" : "integer-2")} {WrittenSource.Of(ngc.integerOperand())} exceeds {model.VerticalLimitWords}"
                    + "; integer-1 and integer-2 shall not exceed the page limit, or 9999 if the report is not "
                    + $"divided into pages ({Edition.Edition.CiteRuleFrom2002("§2002:13.16.35.2 SR1", "§2023:13.18.37.3 SR1", y2014: "§2014:13.18.37.2 SR1")})");
            else if (ExceedsThreeSignificantDigits85(ng.Value))
                Violation($"{(absolute ? "integer-1" : "integer-2")} {WrittenSource.Of(ngc.integerOperand())} has more than three "
                    + "significant digits; integer-1 and integer-2 must not exceed three significant digits in length "
                    + "(§1985:XIII.3.16.3 SR2)");
            if (!model.Paged)
            {
                if (absolute)
                    Violation("the report is not divided into pages, so only the relative form of the NEXT GROUP "
                        + $"clause may be specified ({EditionInfo.Designated(NextGroupRule("SR3", "§1985:XIII.3.16.3 SR3"))})");
                continue;   // SR6/SR7 are stated against the page regions, which an unpaged report has none of
            }
            if (model.PageRefused) continue;   // nor are those of a refused PAGE clause known
            int? minLast = g.Kind is ReportGroupKindModel.ReportHeading or ReportGroupKindModel.PageFooting
                ? MinimumLastLine(g, model) : null;
            switch (g.Kind, absolute)
            {
                case (ReportGroupKindModel.ReportHeading, true)
                    when ng.Value >= model.FirstDetail || (minLast is { } m && ng.Value <= m):
                    Violation($"integer-1 {ng.Value} shall be greater than the minimum last line number of the report "
                        + $"heading ({minLast?.ToString() ?? "none"}) and less than the FIRST DETAIL integer "
                        + $"{model.FirstDetail} ({EditionInfo.Designated(NextGroupRule("SR6a", "§1985:XIII.3.10.6 GR4a"))})");
                    break;
                case (ReportGroupKindModel.ControlHeading or ReportGroupKindModel.Detail
                      or ReportGroupKindModel.ControlFooting, true)
                    when ng.Value < model.FirstDetail || ng.Value > model.Footing:
                    Violation($"integer-1 {ng.Value} shall lie between the FIRST DETAIL integer {model.FirstDetail} and "
                        + $"the FOOTING integer {model.Footing}, inclusive ({EditionInfo.Designated(NextGroupRule("SR6b", "§1985:XIII.3.10.8 GR5"))})");
                    break;
                case (ReportGroupKindModel.PageFooting, true) when !DialectBehaviors.IsActive(DialectBehavior.ReportVerticalIntegerLimit, Edition.DialectLevel) && ng.Value > model.PageLimit:
                    // §1985:XIII.3.10.9 GR4a's second half, which SR1 states for every group type from 2002.
                    Violation($"integer-1 {ng.Value} is greater than the page limit {model.PageLimit}; the NEXT GROUP integer must "
                        + "not be greater than the line number specified by integer-1 of the PAGE clause (§1985:XIII.3.10.9 GR4a)");
                    break;
                case (ReportGroupKindModel.PageFooting, true) when minLast is { } m && ng.Value <= m:
                    Violation($"integer-1 {ng.Value} shall be greater than the minimum last line number of the page "
                        + $"footing ({m}) ({EditionInfo.Designated(NextGroupRule("SR6c", "§1985:XIII.3.10.9 GR4a"))})");
                    break;
                case (ReportGroupKindModel.ReportHeading, false) when minLast is { } m && m + ng.Value >= model.FirstDetail:
                    Violation($"the minimum last line number of the report heading ({m}) plus integer-2 {ng.Value} shall "
                        + $"be less than the FIRST DETAIL integer {model.FirstDetail} ({EditionInfo.Designated(NextGroupRule("SR7a", "§1985:XIII.3.10.6 GR4b"))})");
                    break;
                case (ReportGroupKindModel.PageFooting, false) when minLast is { } m && m + ng.Value > model.PageLimit:
                    Violation($"the minimum last line number of the page footing ({m}) plus integer-2 {ng.Value} shall "
                        + $"not exceed the page limit {model.PageLimit} ({EditionInfo.Designated(NextGroupRule("SR7b", "§1985:XIII.3.10.9 GR4b"))})");
                    break;
            }
        }
    }
}
