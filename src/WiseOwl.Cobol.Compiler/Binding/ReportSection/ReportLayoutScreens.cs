// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding.ReportSection;

using static WiseOwl.Cobol.Compiler.Binding.ReportSection.ReportGroupRules;
using static WiseOwl.Cobol.Compiler.Binding.ReportSection.ReportPageGeometry;

using WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// The screens over the bound report groups that the resolve loop asks: the §2023:13.18.57.3
/// SR13 to SR15 census, the group-lines screen, and the §2023:13.18.14.3 SR7 and SR8 column arrangement over the nominal placements, each read
/// through <see cref="ReportPageGeometry"/>. <see cref="ReportResolver"/> holds it as <c>_layout</c>.
/// </summary>
internal sealed class ReportLayoutScreens(DataBinder host, ReportScope scope) : ReportSectionPart(host, scope)
{
    /// <summary>The census of a report's groups (ISO §2023:13.18.57.3 SR13-SR15), asked once every CH/CF
    /// has its control level (<see cref="ReportResolver.ControlLevelOf"/>, SR10/SR11):
    /// <list type="bullet">
    /// <item>SR13: "REPORT HEADING, PAGE HEADING, REPORT FOOTING, and PAGE FOOTING may each appear no more than once
    /// in any given report description."</item>
    /// <item>SR14: "At most one CONTROL HEADING and at most one CONTROL FOOTING may be defined for each control data
    /// item or FINAL of the CONTROL clause for any given report." Counted per resolved level, so an omitted operand
    /// (SR11) and a written one naming the same control collide. A CH or CF whose operand SR10/SR11 refused has no
    /// level and is not counted twice.</item>
    /// <item>SR15: "Each report description shall include at least one body group", a DETAIL, CONTROL HEADING or
    /// CONTROL FOOTING (SR15's own definition). SR16 only relaxes it to a CONTROL group alone (a summary report,
    /// GENERATE report-name), so any one body group meets it.</item>
    /// </list>
    /// At run time <c>CobolReport.AddGroup</c> keeps one slot per heading or footing type (per control level), so an
    /// unscreened second group would replace the first and the first group's lines would never be printed.</summary>
    internal void ScreenReportGroupCensus(ReportModel model)
    {
        var first = new Dictionary<(ReportGroupKindModel Kind, int Level), ReportGroupModel>();
        foreach (var g in model.Groups)
        {
            if (g.Kind == ReportGroupKindModel.Detail) continue;
            bool control = g.Kind is ReportGroupKindModel.ControlHeading or ReportGroupKindModel.ControlFooting;
            if (control && g.ControlLevel < 0) continue;
            if (first.TryAdd((g.Kind, control ? g.ControlLevel : -1), g)) continue;
            using var at = Edition.At(g.Entry);
            if (control)
                Edition.Error(DiagnosticArms.ReportGroupSetRule.ReportGroupSecondControlFirstAt, model.DisplayName, g.Name ?? "FILLER",
                    ReportGroupTypeWords(g.Kind), model.Controls[g.ControlLevel].Display, first[(g.Kind, g.ControlLevel)].Name ?? "FILLER");
            else
                Edition.Error(DiagnosticArms.ReportGroupSetRule.ReportGroupSecondFirstReportHeading, model.DisplayName, g.Name ?? "FILLER",
                    ReportGroupTypeWords(g.Kind), first[(g.Kind, -1)].Name ?? "FILLER");
        }
        if (model.Groups.Count > 0 && !model.Groups.Exists(g => g.Kind is ReportGroupKindModel.Detail
                or ReportGroupKindModel.ControlHeading or ReportGroupKindModel.ControlFooting))
        {
            using var at = Edition.At(model.Groups[0].Entry);
            Edition.Error(DiagnosticArms.ReportGroupSetRule.EachReportDescriptionIncludeAtLeast, model.DisplayName);
        }
    }

    /// <summary>The set of lines of each report group (ISO §2023:13.18.35.3 SR6 a)-e)), asked once
    /// the group is complete and the page regions are known:
    /// <list type="bullet">
    /// <item>a) "If any two or more absolute lines are defined using line numbers that are not in increasing numerical
    /// order, they shall each be subject to a different PRESENT WHEN clause."</item>
    /// <item>b) "If any two or more lines, or groups of lines, overlap each other, they shall each be subject to a
    /// different PRESENT WHEN clause." Two lines with the same number; two groups of lines
    /// with a line of the same number (a group is the lines it prints, not the space between them, §2023:13.18.35.4
    /// GR7). A relative line is placed from the line before it, so it shares no line of the description but where a STEP phrase
    /// puts a later repetition of it on one, and §2023:13.18.35.4 GR3 excepts the integer-2
    /// of zero ("the non-space characters of a relative line specified with an integer-2 of zero will overwrite the
    /// corresponding characters of the preceding line") from the overlap rule altogether.</item>
    /// <item>c) "Any absolute report lines shall be defined in such a way that no line appears above the upper limit
    /// or below the lower limit allowed for the report group", <see cref="GroupLimits"/>; only in a report divided
    /// into pages, the only report with page regions (§2023:13.18.39.4 GR2).</item>
    /// <item>d) "If the report group consists of one or more absolute lines, not subject to any PRESENT WHEN clause,
    /// and ends in a set of relative lines, or groups of relative lines, they shall not cause the report group's lower
    /// limit to be exceeded unless each of them is subject to a different PRESENT WHEN clause, in which case this rule
    /// applies only to the vertically largest of them." The tail is every line after the group's last absolute one
    /// (itself unconditional), judged one alternative at a time (<see cref="ReportPresence.EachAlternative"/>).</item>
    /// <item>e) "If the description of any absolute line appears later than that of a relative line, they shall each
    /// be subject to a different PRESENT WHEN clause."</item>
    /// </list>
    /// The pairs of a), b) and e) are over the lines the description defines, in the order it defines them: a repeating entry
    /// "define[s] integer-2 distinct report items" (§2023:13.18.38.4 GR10) and a multiple LINE clause stands for such an entry
    /// (§2023:13.18.35.4 GR9), so <c>LINE 3 OCCURS 3 TIMES STEP 2</c> and <c>LINE 3 5 7</c> both define lines 3, 5 and 7, and a
    /// LINE 5 or LINE 6 described after either is out of order. Two lines in consecutive repetitions of an entry with a STEP phrase
    /// (<see cref="ReportPageGeometry.RepetitionsApart"/>) that have one line number are the STEP rule's, §2023:13.18.38.3 SR26
    /// ("sufficient to prevent the overlapping of any line … of any two consecutive repetitions"), as two items that share a column
    /// are (<see cref="ScreenReportColumnArrangement"/>). Repetitions whose lines interleave without sharing one do not overlap:
    /// relative lines may, and absolute lines are out of order all the same (a). e) is about the description, so an absolute line
    /// that merely prints after a relative one of the repetition before is no violation. Two lines that a PRESENT WHEN clause of
    /// a third moves apart overlap in some presentations only, and are not refused (<see cref="ReportPresence.InEvery"/>). Each fault is reported once per pair of
    /// written entries, and an integer-3 once per repeating entry, however many lines they define.</summary>
    internal void ScreenReportGroupLines(ReportModel model)
    {
        foreach (var g in model.Groups)
        {
            int? seed = model.Paged ? null : 1;
            var placed = LinePlacements(g, model, _ => true, seed);
            var links = LinksOf(g.Lines, Edition.DialectLevel);
            var index = new Dictionary<ReportLineModel, int>(ReferenceEqualityComparer.Instance);
            for (int i = 0; i < g.Lines.Count; i++) index.Add(g.Lines[i], i);
            List<(ReportLineModel Line, long At)> Placed(IReadOnlyCollection<object> hold, int? from) =>
                LinePlacements(g, model, l => ReportPresence.Present(links[index[l]].Conditions, hold), from);
            var reported = new HashSet<(object?, object?)>();

            void Violation(ReportLineModel l, string rule) =>
                Edition.Error(DiagnosticArms.ReportLineClauseRule.Rd, model.DisplayName, rule);

            string LineWords(ReportLineModel l) => l.Kind switch
            {
                ReportLineKindModel.Absolute => $"LINE {l.Value}",
                ReportLineKindModel.Step => $"LINE PLUS {l.RelativeBase}",
                _ => $"LINE PLUS {l.Value}",
            };

            bool Excused(ReportLineModel li, ReportLineModel lj) =>
                DifferentPresentWhen(PresentWhenClausesOf(li, Edition.DialectLevel), PresentWhenClausesOf(lj, Edition.DialectLevel));

            // SR26 and b): the lines that have one line number, over every line. Lines of one repetition can share a line of another
            // however far apart the two are (lines 4 and 8 with STEP 2: the first and the third).
            var byNumber = new Dictionary<long, List<ReportLineModel>>();
            foreach (var (lj, at) in placed)
            {
                if (!byNumber.TryGetValue(at, out var sharers)) byNumber[at] = sharers = [];
                // A line placed from the line before it shares none but that line's, by the integer-2 of zero that GR3 excepts.
                if (lj.Kind != ReportLineKindModel.Relative)
                    foreach (var li in sharers)
                    {
                        var apart = RepetitionsApart(li.Repetitions, lj.Repetitions);
                        if (apart is { First.Spec.FromMultipleLine: true }) continue;   // the operands' order is SR10 c)'s
                        if (apart is null && (li.Kind != ReportLineKindModel.Absolute || lj.Kind != ReportLineKindModel.Absolute)) continue;
                        if (reported.Contains((apart?.First.Entry, null)) || reported.Contains((li.Entry, lj.Entry)) || Excused(li, lj)) continue;
                        if (!ReportPresence.InEvery(links, [index[li], index[lj]], hold =>
                            {
                                var held = Placed(hold, seed);
                                return held.Find(p => ReferenceEquals(p.Line, li)).At == held.Find(p => ReferenceEquals(p.Line, lj)).At;
                            })) continue;
                        if (apart is { } step && StepSetsApart(step))
                        {
                            reported.Add((step.First.Entry, null));
                            StepTooSmall(model, step.First, "a line of one repetition is also a line of the next");
                            continue;
                        }
                        reported.Add((li.Entry, lj.Entry));
                        using var _ = Edition.At(lj.Entry);
                        Violation(lj, $"the lines {LineWords(li)} and {LineWords(lj)} of one report group overlap"
                            + (apart is null ? "" : ", in different repetitions of an entry,") + " and are not "
                            + $"each subject to a different PRESENT WHEN clause ({Edition.Edition.CiteRule("§1985:XIII.3.15.3 SR4", "§2023:13.18.35.3 SR6b", y2002: "§2002:13.16.33.2 SR6b", y2014: "§2014:13.18.35.2 SR6b")})");
                    }
                sharers.Add(lj);
            }

            // a) and e): the order of the lines, over the occurrences that decide it.
            var lines = placed.FindAll(p => InDecidingOccurrence(p.Line.Repetitions));
            bool relativeBefore = false;
            long highestLine = long.MinValue;
            for (int j = 0; j < lines.Count; j++)
            {
                // Only an absolute line can be out of order: with a relative line before it, or with an absolute one of a higher number.
                bool inOrder = true;
                if (lines[j].Line.Kind != ReportLineKindModel.Absolute) relativeBefore = true;
                else
                {
                    inOrder = !relativeBefore && lines[j].Line.Value >= highestLine;
                    highestLine = Math.Max(highestLine, lines[j].Line.Value);
                }
                for (int i = 0; !inOrder && i < j; i++)
                {
                    var li = lines[i].Line;
                    var lj = lines[j].Line;
                    bool iAbsolute = li.Kind == ReportLineKindModel.Absolute;
                    if (lj.Kind != ReportLineKindModel.Absolute || (iAbsolute && lj.Value >= li.Value)) continue;
                    var apart = RepetitionsApart(li.Repetitions, lj.Repetitions);
                    if (apart is not null && (!iAbsolute || apart is { First.Spec.FromMultipleLine: true })) continue;
                    if (reported.Contains((apart?.First.Entry, null)) || Excused(li, lj) || !reported.Add((li.Entry, lj.Entry))) continue;
                    using var at = Edition.At(lj.Entry);
                    if (iAbsolute)
                        Violation(lj, $"the absolute lines {LineWords(li)} and {LineWords(lj)} of one report group are not in "
                            + "increasing numerical order and are not each subject to a different PRESENT WHEN clause "
                            + $"({Edition.Edition.CiteRule("§1985:XIII.3.15.3 SR4", "§2023:13.18.35.3 SR6a", y2002: "§2002:13.16.33.2 SR6a", y2014: "§2014:13.18.35.2 SR6a")})");
                    else
                        Violation(lj, $"the absolute line {LineWords(lj)} is described after the relative line {LineWords(li)} "
                            + "of one report group, and they are not each subject to a different PRESENT WHEN clause "
                            + $"({Edition.Edition.CiteRule("§1985:XIII.3.15.3 SR3", "§2023:13.18.35.3 SR6e", y2002: "§2002:13.16.33.2 SR6e", y2014: "§2014:13.18.35.2 SR6e")})");
                }
            }

            if (!model.Paged || model.PageRefused) continue;
            var (upper, lower) = GroupLimits(g, model, Edition.DialectLevel);
            var reportedEntries = new HashSet<ReportEntry?>(ReferenceEqualityComparer.Instance);
            foreach (var l in g.Lines)
            {
                if (l.Kind != ReportLineKindModel.Absolute || (l.Value >= upper && l.Value <= lower)) continue;
                if (!reportedEntries.Add(l.Entry)) continue;
                using var at = Edition.At(l.Entry);
                Violation(l, $"the absolute line {LineWords(l)} of {ReportGroupTypeWords(g.Kind).ToLowerInvariant()} report group "
                    + $"'{g.Name ?? "FILLER"}' lies "
                    + (l.Value < upper ? $"above the upper limit {upper}" : $"below the lower limit {lower}")
                    + $" the report group may occupy ({Edition.Edition.CiteRule("§1985:XIII.3.15.3 SR1", "§2023:13.18.35.3 SR6c", y2002: "§2002:13.16.33.2 SR6c", y2014: "§2014:13.18.35.2 SR6c")}); limits per "
                    + Edition.Edition.Cite("§1985:XIII.3.8.3 SR8 from the PAGE clause)", "§2023:13.18.57.4 GR7/GR8 from the PAGE clause, §2023:13.18.39.4)", y2002: "§2002:13.16.55.3 GR7/GR8 from the PAGE clause, §2002:13.16.37.3)", y2014: "§2014:13.18.57.3 GR7/GR8 from the PAGE clause, §2014:13.18.39.3)"));
            }

            // §2023:13.18.39.4 GR1/GR2: a heading or footing group is confined to its region. A group of RELATIVE lines
            // only has no absolute line for SR6 c) to bound, but where §2023:13.18.35.4 GR5 b puts its first line is a
            // number the description fixes: HEADING + integer-2 − 1 (a report heading, a page heading with no report
            // heading before it), FOOTING + integer-2 (a page footing, a report footing with no page footing before
            // it), the seeds MinimumLastLine walks. A page heading after a report heading, a report footing after a page
            // footing, start lower (the previous group's final LINE-COUNTER plus integer-2); at COBOL-85 the description
            // fixes that preceding group, so the walk starts from it (Cobol85FinalLineCounter); from
            // COBOL-2002 PRESENT WHEN makes it conditional and the walk starts from the region. So each of the two
            // questions is answered on every page the group is printed on:
            //   - its last line against the lower limit, GR2 d) "any report heading (when not on a page by itself) or
            //     page heading shall be defined so that it terminates before" FIRST DETAIL; GR2 a) "No report line will
            //     appear below" the page limit, which is the lower limit of a page or report footing (GR8 g);
            //   - its first line against the upper limit (RelativeFirstLineFloor), GR2 c) "No report line will appear
            //     higher than" the HEADING integer; GR2 g) "Any page footing or report footing (when not on a page by
            //     itself) shall be defined so that it begins after" the FOOTING integer.
            // A body group is confined by the page-fit test it takes at run time (GR4), so it is not asked here.
            if (g.Kind is ReportGroupKindModel.ReportHeading or ReportGroupKindModel.PageHeading
                    or ReportGroupKindModel.PageFooting or ReportGroupKindModel.ReportFooting)
            {
                int? preceding = Cobol85FinalLineCounter(g, model, Edition.DialectLevel);
                var bound = RelativeGroupLowerLimit(g, model, Edition.DialectLevel, lower);
                if (!g.Lines.Exists(l => l.Kind == ReportLineKindModel.Absolute)
                    && LinePlacements(g, model, PresentWithGroup(g, Edition.DialectLevel), preceding) is [.., (var bottom, var relativeEnd)] && relativeEnd > bound.Limit)
                {
                    using var at = Edition.At(bottom.Entry);
                    Violation(bottom, $"the relative lines of {ReportGroupTypeWords(g.Kind).ToLowerInvariant()} report group "
                        + $"'{g.Name ?? "FILLER"}' reach line {relativeEnd}"
                        + (preceding is { } p ? $", placed after the {(g.Kind == ReportGroupKindModel.PageHeading
                            ? "report heading" : "page footing")}'s final LINE-COUNTER setting {p}" : "")
                        + $", past {bound.Words}");
                }

                // The group's first line: a relative line that no combination puts below another line of the group. One that
                // is first only when a line above it is absent leaves its region in those presentations alone.
                foreach (var l in g.Lines)
                {
                    if (l.Kind != ReportLineKindModel.Absolute && !l.NextPage
                        && MinimumLastLine(g, model, only => ReferenceEquals(only, l)) is { } first
                        && first < RelativeFirstLineFloor(g, model)
                        && ReportPresence.InEvery(links, [index[l]], hold => ReferenceEquals(Placed(hold, null)[0].Line, l)))
                    {
                        using var at = Edition.At(l.Entry);
                        bool heading = g.Kind is ReportGroupKindModel.ReportHeading or ReportGroupKindModel.PageHeading;
                        Violation(l, $"the relative {LineWords(l)} is the first line of "
                            + $"{ReportGroupTypeWords(g.Kind).ToLowerInvariant()} report group '{g.Name ?? "FILLER"}', and "
                            + $"{Edition.Edition.Cite("§1985:XIII.3.15.4 GR4", "§2023:13.18.35.4 GR5b", y2002: "§2002:13.16.33.3 GR5b", y2014: "§2014:13.18.35.3 GR5b")} prints it on line {first}, "
                            + (heading ? $"above the HEADING integer {model.Heading}, the first line position on which a heading "
                                + $"may be printed ({Edition.Edition.CiteRule("§1985:XIII.3.8.3 SR8)", "§2023:13.18.39.4 GR2c)", y2002: "§2002:13.16.37.3 GR2c)", y2014: "§2014:13.18.39.3 GR2c)")}"
                                : $"not after the FOOTING integer {model.Footing}, after which a footing shall begin ("
                                + $"{EditionInfo.Designated(Edition.Edition.Cite("§1985:XIII.3.8.3 SR8)", "§2023:13.18.39.4 GR2g)", y2002: "§2002:13.16.37.3 GR2g)", y2014: "§2014:13.18.39.3 GR2g)"))}")
                            + Edition.Edition.Cite("", "; limits per §2023:13.18.57.4 GR7)", y2002: "; limits per §2002:13.16.55.3 GR7)", y2014: "; limits per §2014:13.18.57.3 GR7)"));
                    }
                    if (links[index[l]].Conditions.Count == 0) break;
                }
            }

            // §1985:XIII.3.8.3 SR9: "All report groups must be described such that they can be presented on one page."
            // SR8 c) and d) confine a control heading, detail or control footing group to FIRST DETAIL through LAST DETAIL
            // (FOOTING for the footing), so a group of relative lines whose unconditional lines already reach past that
            // limit, placed from FIRST DETAIL (§1985:XIII.3.10.8, the first body group on a page), fits no page. COBOL-2002
            // and later make the page-fit a run-time condition (§2023:13.18.35.4 GR2: EC-REPORT-PAGE-LIMIT), so the
            // description is not refused there. Absolute lines are SR6 c)'s and d)'s, above and below.
            if (!DialectBehaviors.IsActive(DialectBehavior.ReportGroupPageFitAtCompileTime, Edition.DialectLevel)
                && g.Kind is ReportGroupKindModel.Detail or ReportGroupKindModel.ControlHeading or ReportGroupKindModel.ControlFooting
                && !g.Lines.Exists(l => l.Kind == ReportLineKindModel.Absolute)
                && LinePlacements(g, model, AlwaysPresent) is [.., (var last, var bodyEnd)] && bodyEnd > lower)
            {
                using var at = Edition.At(last.Entry);
                Violation(last, $"the relative lines of {ReportGroupTypeWords(g.Kind).ToLowerInvariant()} report group "
                    + $"'{g.Name ?? "FILLER"}' reach line {bodyEnd} from the first detail line {model.FirstDetail}, past the "
                    + $"group's lower limit {lower}: the report group cannot be presented on one page (§1985:XIII.3.8.3 SR9; "
                    + "SR8 c, d)");
            }

            // d): a group of unconditional absolute lines that ends in relative lines. The tail is every line after
            // the group's last absolute one, and it is asked of its lines one alternative at a time (ReportPresence.EachAlternative).
            // The report stands at the lowest line.
            int lastAbsolute = g.Lines.FindLastIndex(l => l.Kind == ReportLineKindModel.Absolute);
            if (lastAbsolute >= 0 && AlwaysPresent(g.Lines[lastAbsolute]))
            {
                (ReportLineModel Line, long At, int With)? lowest = null;
                foreach (var (with, hold) in ReportPresence.EachAlternative(links, lastAbsolute + 1))
                {
                    if (placed[^1].At <= lower) break;   // with every line present the group ends where it may
                    var end = Placed(hold, seed)[^1];
                    if (end.At > lower && !(lowest?.At >= end.At)) lowest = (end.Line, end.At, with);
                }
                if (lowest is { } line)
                {
                    using var at = Edition.At(line.Line.Entry);
                    Violation(line.Line, $"the relative lines at the end of {ReportGroupTypeWords(g.Kind).ToLowerInvariant()} "
                        + $"report group '{g.Name ?? "FILLER"}' carry its last line to line {line.At}, past the group's lower limit {lower}, "
                        + (line.With < 0 ? "in every presentation of the group (" : $"when {LineWords(g.Lines[line.With])} is present (")
                        + $"{Edition.Edition.CiteRule("§1985:XIII.3.8.3 SR9", "§2023:13.18.35.3 SR6d", y2002: "§2002:13.16.33.2 SR6d", y2014: "§2014:13.18.35.2 SR6d")})");
                }
            }
        }
    }

    /// <summary>§2023:13.18.38.3 SR26, on either axis: "The value of integer-3 shall be sufficient to prevent the overlapping
    /// of any line (in the case of vertical repetition) or column (in the case of horizontal repetition) of any two consecutive
    /// repetitions of the associated report item."</summary>
    private void StepTooSmall(ReportModel model, ReportRepetition repetition, string why)
    {
        using var at = Edition.At(repetition.Entry);
        Edition.Error(DiagnosticArms.ReportOccursFormat3Rule.StepNotSufficientPreventOverlappingTwo, model.DisplayName,
            repetition.Entry.Name ?? "FILLER", repetition.Spec.Step, why);
    }

    /// <summary>The words both column-placement rules (SR7, SR8) end their message with: the items "shall each be subject to a
    /// different PRESENT WHEN clause", and the citation of <paramref name="rule"/>.</summary>
    private static string ColumnPresentWhenRule(string rule) =>
        $"are not each subject to a different PRESENT WHEN clause ({EditionInfo.Designated(rule)})";

    /// <summary>The printable items of one report line, taken as a set (ISO §2023:13.18.14.3 SR7, SR8), asked
    /// of each line after the whole source element is described, because the printable-size is a picture's. The
    /// walk is the NOMINAL one (<see cref="NominalPlacements"/>). Where a relative item stands depends on which of the
    /// items before it are present, so what a rule says of the place of an item, or of two, is refused when it is wrong in every
    /// combination that holds them (<see cref="ReportPresence.InEvery"/>):
    /// <list type="bullet">
    /// <item>SR7, "Within a given report line, any two or more absolute items defined using column numbers that are
    /// not in increasing numerical order shall be subject to a different PRESENT WHEN clause."</item>
    /// <item>SR8 a), "If any two or more items overlap each other, they shall each be subject to a different
    /// PRESENT WHEN clause." The operands of one multiple COLUMN clause that overlap are refused here, having one clause
    /// between them; those that are out of order are the SR10 b) screen's.</item>
    /// <item>§2023:13.18.38.3 SR26, integer-3 "shall be sufficient to prevent the overlapping of any … column … of any two
    /// consecutive repetitions": two items of consecutive repetitions of an entry with a STEP phrase
    /// (<see cref="ReportPageGeometry.RepetitionsApart"/>) that share a column. An item occupies its own columns and no others,
    /// so repetitions whose items interleave without sharing one do not overlap; absolute items that interleave are out of order
    /// all the same (SR7: the items of every repetition are items of the line, §2023:13.18.38.4 GR10).</item>
    /// <item>SR8 b), "The rightmost column positions of all absolute items shall not exceed the page width."</item>
    /// <item>SR8 c), "If the report line ends in a set of relative printable items or consists only of such, they shall
    /// not cause the page width to be exceeded unless each of them is subject to a different PRESENT WHEN clause, in
    /// which case this rule applies only to the largest of them." The tail is the placements after the last absolute
    /// one, judged one alternative at a time (<see cref="ReportPresence.EachAlternative"/>). Items under different clauses may all be
    /// present at run time, which is what the run-time EC-REPORT-PAGE-WIDTH (§2023:13.18.14.4 GR5) and
    /// EC-REPORT-COLUMN-OVERLAP (GR4) are left to report.</item>
    /// </list>
    /// Reported once per pair of written entries (<paramref name="reported"/>), however many lines and repetitions
    /// the entries are bound into.</summary>
    internal void ScreenReportColumnArrangement(ReportModel model, ReportLineModel ln,
        HashSet<(ReportEntry?, ReportEntry?, int)> reported)
    {
        var all = NominalPlacements(ln);
        if (all.Count == 0) return;
        var links = LinksOf(all, Edition.DialectLevel);
        // The placement of the items judged when some conditions hold.
        NominalPlacement In(IReadOnlyCollection<object> hold, NominalPlacement item) =>
            NominalPlacements(ln, (f, op) => ReportPresence.Present(ReportPresence.ConditionsOf(f, Edition.DialectLevel, op), hold))
                .Find(p => ReferenceEquals(p.Field, item.Field) && p.Operand == item.Operand);
        static bool Share(NominalPlacement a, NominalPlacement b) => a.Left <= b.Right && b.Left <= a.Right;
        const int Sr26 = 26, Sr7 = 7, Sr8a = 81, Sr8b = 82, Sr8c = 83;
        string EntryName(ReportFieldModel f) => f.PrintItem.DisplayName;
        bool Report(NominalPlacement a, NominalPlacement? b, int rule, string message)
        {
            if (!reported.Add((a.Field.Entry, b?.Field.Entry, rule))) return false;
            using var at = Edition.At(a.Field.Entry);
            Edition.Error(DiagnosticArms.ReportColumnClauseRule.Rd, model.DisplayName, message);
            return true;
        }

        var clauses = all.ConvertAll(p => PresentWhenClausesOf(p.Field, Edition.DialectLevel));
        long rightmost = long.MinValue, highestColumn = long.MinValue;
        for (int j = 0; j < all.Count; j++)
        {
            var pj = all[j];
            // An item that begins right of every item before it shares a column with none of them, and its COLUMN number is in order when none before it is as high.
            bool absolute = pj.Spec.Kind == ReportColumnKindModel.Absolute;
            bool apartFromAll = pj.Left > rightmost && (!absolute || pj.Spec.Value > highestColumn);
            rightmost = Math.Max(rightmost, pj.Right);
            if (absolute) highestColumn = Math.Max(highestColumn, pj.Spec.Value);
            // SR8 b)
            if (pj.Spec.Kind == ReportColumnKindModel.Absolute && model.PageWidth is { } width && pj.Right > width)
                Report(pj, null, Sr8b, $"the absolute item '{EntryName(pj.Field)}' at COLUMN {pj.Spec.Value} ends in column "
                    + $"{pj.Right}, past the page width {width}"
                    + (model.PageWidthWritten ? "" : " (assumed 999, §2023:13.18.39.4 GR5)")
                    + "; the rightmost column positions of all absolute items shall not exceed the page width "
                    + "(ISO §2023:13.18.14.3 SR8 b)" + NotInCobol85("a page width") + ")");
            for (int i = 0; !apartFromAll && i < j; i++)
            {
                var pi = all[i];
                bool sameClause = ReferenceEquals(pi.Field, pj.Field);
                // Two operands of one multiple COLUMN clause that are not in increasing order are SR10 b)'s, said once
                // by ScreenReportColumnClauses; only increasing operands that overlap are left for SR8 a).
                if (sameClause && pi.Spec.Kind == ReportColumnKindModel.Absolute && pj.Spec.Kind == ReportColumnKindModel.Absolute
                    && pj.Spec.Value <= pi.Spec.Value) continue;
                if (DifferentPresentWhen(clauses[i], clauses[j])) continue;
                bool share = Share(pi, pj)
                    && ReportPresence.InEvery(links, [i, j], hold => Share(In(hold, pi), In(hold, pj)));
                // SR26: said instead of SR7 and SR8 a), whose violation it is the cause of.
                if (share && RepetitionsApart(pi.Field.Repetitions, pj.Field.Repetitions) is { } apart && StepSetsApart(apart))
                {
                    if (reported.Add((apart.First.Entry, null, Sr26)))
                        StepTooSmall(model, apart.First, $"column {Math.Max(pi.Left, pj.Left)} belongs to '{EntryName(pi.Field)}' in "
                            + $"one repetition and to '{EntryName(pj.Field)}' in the next");
                    continue;
                }
                // SR7: absolute items by their column numbers, in the order they are defined.
                if (!sameClause && pi.Spec.Kind == ReportColumnKindModel.Absolute && pj.Spec.Kind == ReportColumnKindModel.Absolute
                    && pj.Spec.Value <= pi.Spec.Value)
                {
                    Report(pj, pi, Sr7, $"the absolute items '{EntryName(pi.Field)}' (COLUMN {pi.Spec.Value}) and "
                        + $"'{EntryName(pj.Field)}' (COLUMN {pj.Spec.Value}) are not in increasing numerical order and "
                        + Edition.Edition.Cite(
                            "the printable items of a print line must be defined in ascending column number order (§1985:XIII.3.11.3 SR2)",
                            ColumnPresentWhenRule("§2023:13.18.14.3 SR7"),
                            y2002: ColumnPresentWhenRule("§2002:13.16.14.2 SR7"), y2014: ColumnPresentWhenRule("§2014:13.18.14.2 SR7")));
                    continue;
                }
                // SR8 a)
                if (share)
                    Report(pj, pi, Sr8a, $"the items '{EntryName(pi.Field)}' (columns {pi.Left}-{pi.Right}) and "
                        + $"'{EntryName(pj.Field)}' (columns {pj.Left}-{pj.Right}) overlap and "
                        + Edition.Edition.Cite(
                            "each printable item must occupy a unique sequence of contiguous character positions (§1985:XIII.3.11.3 SR2)",
                            ColumnPresentWhenRule("§2023:13.18.14.3 SR8a"),
                            y2002: ColumnPresentWhenRule("§2002:13.16.14.2 SR8a"), y2014: ColumnPresentWhenRule("§2014:13.18.14.2 SR8a")));
            }
        }

        // SR8 c), the relative tail: the placements after the last absolute one, asked of its items one alternative at a time
        // (ReportPresence.EachAlternative). The report stands at the item that ends furthest right.
        int lastAbsolute = all.FindLastIndex(p => p.Spec.Kind == ReportColumnKindModel.Absolute);
        if (lastAbsolute == all.Count - 1 || model.PageWidth is not { } pageWidth) return;   // no page width at COBOL-85
        (NominalPlacement Item, int Right, int With)? widest = null;
        foreach (var (with, hold) in ReportPresence.EachAlternative(links, lastAbsolute + 1))
        {
            if (all[^1].Right <= pageWidth) break;   // with every item present the line ends where it may
            var last = NominalPlacements(ln, (f, op) => ReportPresence.Present(ReportPresence.ConditionsOf(f, Edition.DialectLevel, op), hold))[^1];
            if (last.Right > pageWidth && !(widest?.Right >= last.Right)) widest = (last, last.Right, with);
        }
        if (widest is { } w)
        {
            Report(w.Item, null, Sr8c, $"the report line ends in relative items, and '{EntryName(w.Item.Field)}' reaches column {w.Right}, past the page "
                + $"width {pageWidth}" + (model.PageWidthWritten ? "" : " (assumed 999, §2023:13.18.39.4 GR5)")
                + (w.With < 0 ? ", whichever items are present" : $", when '{EntryName(all[w.With].Field)}' is present")
                + "; relative printable items at the end of a report line shall not cause the "
                + "page width to be exceeded (ISO §2023:13.18.14.3 SR8 c)" + NotInCobol85("a page width") + ")");
        }
    }
}
