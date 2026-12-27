// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Compiler.Binding.ReportSection;

using ReportLineKind = WiseOwl.Cobol.Runtime.IO.ReportLineKind;
using ReportLinePlacement = WiseOwl.Cobol.Runtime.IO.ReportLinePlacement;
using ReportNextGroupKind = WiseOwl.Cobol.Runtime.IO.ReportNextGroupKind;
using ReportPageRegions = WiseOwl.Cobol.Runtime.IO.ReportPageRegions;

/// <summary>
/// The geometry of a report description, static and pure over the model:
/// the vertical limits of a report group (<see cref="GroupLimits"/>, <see cref="RelativeGroupLowerLimit"/>,
/// <see cref="RelativeFirstLineFloor"/>) and the walks they stand on (<see cref="MinimumLastLine"/>,
/// <see cref="Cobol85FinalLineCounter"/>), and the nominal horizontal walk of a line with the PRESENT WHEN sets that tell two
/// items apart. It reports nothing: the report section's screens, which report the diagnostics, read it, so the arithmetic is
/// written once. The edition, where a rule differs by it, is the <c>year</c> a caller passes, never an edition context.
/// </summary>
internal static class ReportPageGeometry
{
    /// <summary>The upper limit a RELATIVE first line is held to (§2023:13.18.57.4 GR7 a), b), e), f)): the HEADING integer for
    /// a heading (and for a report footing on a page by itself); FOOTING + 1 for a page footing and a report footing
    /// with no page footing before it. A report footing printed after the page footing has the longer reach (the line
    /// after the page footing's last) but its first line is then that last line plus integer-2, so the question
    /// "does integer-2 put the first line above the limit" is answered by the same difference against the lower seed
    /// (<see cref="MinimumLastLine"/>), which <see cref="GroupLimits"/>'s reach-dependent upper limit would mis-state.</summary>
    internal static int RelativeFirstLineFloor(ReportGroupModel g, ReportModel model) =>
        g.Kind is ReportGroupKindModel.ReportHeading or ReportGroupKindModel.PageHeading
        || g.Lines is [{ NextPage: true }, ..] ? model.Heading : model.Footing + 1;

    /// <summary>One placement of a printable item on a report line, in the line's NOMINAL walk: the field, which of
    /// its COLUMN operands it is, the operand, its printable size and the leftmost column the walk puts it in.</summary>
    internal readonly record struct NominalPlacement(
        ReportFieldModel Field, int Operand, ReportColumnSpec Spec, int Size, int Left)
    {
        /// <summary>The rightmost column: the value that becomes the horizontal counter (§2023:13.18.14.4 GR9).</summary>
        public int Right => Left + Size - 1;
    }

    /// <summary>The one nominal horizontal walk of a report line (ISO §2023:13.18.14.4 GR6-GR9), read by the line-width
    /// computation and by <c>ReportLayoutScreens.ScreenReportColumnArrangement</c>, so the two cannot place an item in different
    /// columns: absolute operands at the leftmost column <see cref="ReportColumnSpec.AbsoluteLeftmost"/> gives,
    /// relative (PLUS) operands against the line's horizontal counter, a step anchor's later repetitions at the
    /// anchor plus their displacement (§2023:13.18.38.4 GR12). Every item is present unless <paramref name="included"/>, asked of a
    /// field and one of its operands, says otherwise. An absent item leaves the counter where it is; the first repetition of an
    /// entry with STEP fixes the column the later ones count from although it is absent (docs/conformance,
    /// D-RW-ABSENT-OCCURRENCE-STEP): a field none of whose operands is present lays them out as if each were.</summary>
    internal static List<NominalPlacement> NominalPlacements(ReportLineModel ln, Func<ReportFieldModel, int, bool>? included = null)
    {
        var placements = new List<NominalPlacement>();
        int hc = 0;
        var anchors = new Dictionary<int, int>();
        foreach (var f in ln.Fields)
        {
            bool Present(int op) => included is null || included(f, op);
            bool absent = !Enumerable.Range(0, f.Columns.Count).Any(Present);
            int size = f.PrintItem.DisplayTextWidth;   // the printable-size (§2023:13.18.14.4 GR3)
            int counter = hc;
            for (int op = 0; op < f.Columns.Count; op++)
            {
                var spec = f.Columns[op];
                int left = LeftOf(spec, size, counter, anchors);
                if (!absent && !Present(op)) continue;
                counter = left + size - 1;   // GR9: the rightmost column becomes the counter
                if (!absent) placements.Add(new NominalPlacement(f, op, spec, size, left));
            }
            if (!absent) hc = counter;
        }
        return placements;
    }

    /// <summary>The leftmost column of one operand when the line's horizontal counter is <paramref name="counter"/>.</summary>
    private static int LeftOf(ReportColumnSpec spec, int size, int counter, Dictionary<int, int> anchors) => spec.Kind switch
    {
        ReportColumnKindModel.Absolute => spec.AbsoluteLeftmost(size),   // GR6 b)-d), the one computation
        ReportColumnKindModel.Relative => counter + spec.Value,
        ReportColumnKindModel.AnchorSeed => anchors[spec.AnchorId] = counter + spec.Value,
        _ => anchors.GetValueOrDefault(spec.AnchorId) + spec.Value,
    };

    /// <summary>The furthest column an item of the line can end in: the line holds every item in every combination of those that can
    /// be present. A relative item stands further right without the shorter of two alternatives that the longer one is written
    /// before, so the walk with every item present is no bound. Each item is placed after the furthest of the items before
    /// it; one that is present whenever it is sets the counter as in <see cref="NominalPlacements"/>.</summary>
    internal static int FurthestColumn(ReportLineModel ln, int year)
    {
        var all = NominalPlacements(ln);
        int furthest = all.Count == 0 ? 0 : all.Max(p => p.Right);
        var links = LinksOf(all, year);
        if (links.All(link => link.Conditions.Count == 0)) return furthest;
        for (int item = 0; item < all.Count; item++)
        {
            if (links[item].IsAbsolute) continue;
            int counter = 0, right = 0;
            var anchors = new Dictionary<int, int>();
            for (int at = 0; at <= item; at++)
            {
                right = LeftOf(all[at].Spec, all[at].Size, counter, anchors) + all[at].Size - 1;
                counter = ReportPresence.Present(links[at].Conditions, links[item].Conditions) ? right : Math.Max(counter, right);
            }
            furthest = Math.Max(furthest, right);
        }
        return furthest;
    }

    /// <summary>The items of a line as links of its horizontal chain (<see cref="ReportPresence"/>).</summary>
    internal static List<ReportPresence.Link> LinksOf(List<NominalPlacement> items, int year)
    {
        var seeds = new Dictionary<int, int>();
        var links = new List<ReportPresence.Link>(items.Count);
        for (int i = 0; i < items.Count; i++)
        {
            var spec = items[i].Spec;
            if (spec.Kind == ReportColumnKindModel.AnchorSeed) seeds[spec.AnchorId] = i;
            links.Add(new(ReportPresence.ConditionsOf(items[i].Field, year, items[i].Operand), spec.Kind == ReportColumnKindModel.Absolute,
                spec.AnchorId == 0 ? i : seeds.GetValueOrDefault(spec.AnchorId, i)));
        }
        return links;
    }

    /// <summary>The lines of a report group as links of its vertical chain (<see cref="ReportPresence"/>).</summary>
    internal static List<ReportPresence.Link> LinksOf(List<ReportLineModel> lines, int year)
    {
        var seeds = new Dictionary<int, int>();
        var links = new List<ReportPresence.Link>(lines.Count);
        for (int i = 0; i < lines.Count; i++)
        {
            var line = lines[i];
            if (line.Anchor != 0) seeds.TryAdd(line.Anchor, i);
            links.Add(new(ReportPresence.ConditionsOf(line, year), line.Kind == ReportLineKindModel.Absolute,
                line.Anchor == 0 ? i : seeds[line.Anchor]));
        }
        return links;
    }

    /// <summary>The PRESENT WHEN clauses a report line is subject to, or a printable item below its report line: the line's own chain
    /// gates every item on it alike and so never tells two of them apart (§2023:13.18.41.4 GR2b). A GROUP INDICATE clause
    /// "has the same effect as a PRESENT WHEN clause" (§2023:13.18.28.4 GR1, from §2002:13.16.26.3 GR1): its entry stands
    /// as that clause. At COBOL-85 it stands as none: the 1985 language has no PRESENT WHEN clause, and its column rule
    /// has no exception, "Within a given print line, the printable items must be defined in ascending column number
    /// order such that each printable item defined occupies a unique sequence of contiguous character positions"
    /// (§1985:XIII.3.11.3 SR2). <paramref name="year"/> is the edition.</summary>
    internal static List<object> PresentWhenClausesOf(IReportPresence entry, int year)
    {
        var clauses = new List<object>(entry.PresentWhenClauses);
        if (entry.IndicatedBy is { } indicated && DialectBehaviors.IsActive(DialectBehavior.GroupIndicateAsPresentWhen, year)) clauses.Add(indicated);
        return clauses;
    }

    /// <summary>Whether <paramref name="line"/> is present in every presentation of its report: it is subject to no PRESENT WHEN or GROUP INDICATE clause
    /// and to no OCCURS clause with the DEPENDING phrase. A rule about the group's own presentations asks <see cref="PresentWithGroup"/>.</summary>
    internal static bool AlwaysPresent(ReportLineModel line) =>
        line.PresentWhenClauses.Count == 0 && line.IndicatedBy is null && line.RepetitionGuards.Count == 0;

    /// <summary>The lines that are present whenever any line of <paramref name="g"/> is: those subject to nothing but what every line of
    /// it is subject to, as a PRESENT WHEN clause of the level 01 entry. A group whose lines are all absent has no presentation, so
    /// a rule about where its lines stand is asked of these.</summary>
    internal static Func<ReportLineModel, bool> PresentWithGroup(ReportGroupModel g, int year)
    {
        HashSet<object>? shared = null;
        foreach (var line in g.Lines)
        {
            var conditions = ReportPresence.ConditionsOf(line, year);
            if (shared is null) shared = [.. conditions];
            else shared.IntersectWith(conditions);
        }
        return line => ReportPresence.Present(ReportPresence.ConditionsOf(line, year), shared ?? []);
    }

    /// <summary>"Each subject to a different PRESENT WHEN clause" (§2023:13.18.14.3 SR7, SR8 a) and §2023:13.18.35.3 SR6 a)-e)):
    /// each of the two carries a clause the other does not. Two items under the very same clause (or one whose
    /// clauses the other also has) are present together, which is what the rule exists to refuse.</summary>
    internal static bool DifferentPresentWhen(IReadOnlyList<object> a, IReadOnlyList<object> b) =>
        a.Any(x => !b.Contains(x)) && b.Any(x => !a.Contains(x));

    /// <summary>The one answer to "which repetition tells these two items apart": the occurrences of the outermost repeating
    /// entry that holds both of them at different occurrences, or null when they lie in the same occurrence of every repeating
    /// entry they share (or share none). A repeating entry "define[s] integer-2 distinct report items" (ISO §2023:13.18.38.4
    /// GR10), so every layout rule compares the items of the expanded description, and this says whose rule a pair is: two
    /// consecutive repetitions of an entry with a STEP phrase are the STEP rule's (§2023:13.18.38.3 SR26), any other pair the LINE or COLUMN
    /// clause's own (§2023:13.18.35.3 SR6, §2023:13.18.14.3 SR7 and SR8).</summary>
    internal static (ReportRepetition First, ReportRepetition Second)? RepetitionsApart(
        IReadOnlyList<ReportRepetition> a, IReadOnlyList<ReportRepetition> b)
    {
        for (int k = 0; k < Math.Min(a.Count, b.Count) && ReferenceEquals(a[k].Entry, b[k].Entry); k++)
            if (a[k].Ordinal != b[k].Ordinal) return (a[k], b[k]);
        return null;
    }

    /// <summary>True when the two occurrences are consecutive repetitions an integer-3 sets apart, the subject of
    /// §2023:13.18.38.3 SR26. Without a STEP phrase the relative LINE or COLUMN numbers set them apart (§2023:13.18.38.4 GR12) and
    /// nothing can overlap.</summary>
    internal static bool StepSetsApart((ReportRepetition First, ReportRepetition Second) apart) =>
        apart.First.Spec.Step is not null && apart.Second.Ordinal == apart.First.Ordinal + 1;

    /// <summary>True when the item stands in the first, the second or the last occurrence of every repeating entry around it.
    /// Repetitions are evenly spaced and only descend, so these decide the order of the lines for all of them: the first against the
    /// second, and the last of an entry against the lines described after it. A repeating entry of thousands of
    /// lines is then compared in the same time as one of three. Whether two lines share a line is not asked this way: any two
    /// repetitions can.</summary>
    internal static bool InDecidingOccurrence(IReadOnlyList<ReportRepetition> repetitions)
    {
        foreach (var r in repetitions)
            if (r.Ordinal > 1 && r.Ordinal != r.Spec.Max - 1) return false;
        return true;
    }

    /// <summary>The minimum last LINE number of a report group (ISO §2023:13.18.37.3 SR6a/SR6c/SR7): the placement of
    /// §2023:13.18.35.4 GR5/GR7 and §2023:13.18.38.4 GR12c/GR12d walked over the group's unconditional lines only, each line
    /// placed by <see cref="ReportLinePlacement"/>, the arithmetic the run-time engine places the same lines by,
    /// the anchors seeded as the engine seeds them. Null when every line can be absent and there is no
    /// <paramref name="seed"/>. <paramref name="present"/> names the lines to walk instead, a screen
    /// asks it for a presentation in which a chosen set of conditional lines is present (null: the
    /// unconditional lines, the floor no presentation can lift). <paramref name="seed"/> is the final LINE-COUNTER of the
    /// group GR5 places this one after, when the description fixes it: an OR PAGE control heading above a control
    /// heading (§2023:13.18.57.4 GR7d.2), and at COBOL-85 the report heading before the page heading and the page
    /// footing before the report footing (<see cref="Cobol85FinalLineCounter"/>); with no walked line the seed is
    /// the answer.</summary>
    internal static int? MinimumLastLine(ReportGroupModel g, ReportModel model, Func<ReportLineModel, bool>? present = null, int? seed = null) =>
        LinePlacements(g, model, present ?? AlwaysPresent, seed) is [.., var last]
            ? (int)last.At : seed;

    /// <summary>The one nominal vertical walk of a report group, the twin of <see cref="NominalPlacements"/>: each line of
    /// <paramref name="g"/> that <paramref name="present"/> names, with the page line it is placed on
    /// (<see cref="MinimumLastLine"/> says by which arithmetic and what <paramref name="seed"/> is).</summary>
    internal static List<(ReportLineModel Line, long At)> LinePlacements(ReportGroupModel g, ReportModel model,
        Func<ReportLineModel, bool> present, int? seed = null)
    {
        var placements = new List<(ReportLineModel Line, long At)>();
        long? pos = null;
        var anchors = new Dictionary<int, long>();
        var regions = new ReportPageRegions(model.Paged, model.Heading, model.FirstDetail, model.Footing);
        var groupKind = g.Kind.ToRuntime();
        foreach (var l in g.Lines)
        {
            if (!present(l)) continue;
            var kind = l.Kind.ToRuntime();
            long target = pos is null
                ? ReportLinePlacement.FirstLine(groupKind, kind, l.Value, l.RelativeBase, l.NextPage, regions, seed)
                : ReportLinePlacement.SubsequentLine(kind, l.Value, l.RelativeBase, pos.Value, anchors.GetValueOrDefault(l.Anchor));
            if (l.Anchor != 0 && (kind != ReportLineKind.Step || !anchors.ContainsKey(l.Anchor)))
                anchors[l.Anchor] = ReportLinePlacement.AnchorSeed(kind, l.Value, target);
            placements.Add((l, target));
            pos = target;
        }
        return placements;
    }

    /// <summary>The lower limit a heading or footing of relative lines is held to, with the words of the rule that sets it:
    /// one answer, so the screen refuses a group by the same limit and rule it then names.
    /// <paramref name="lower"/> is <see cref="GroupLimits"/>' lower limit. At COBOL-85 each group type's printed rule:
    /// a report heading with NEXT GROUP NEXT PAGE, alone on the first page, the page limit (§1985:XIII.3.10.6 GR2b); any
    /// other report heading and a page heading, the line before FIRST DETAIL (§1985:XIII.3.10.6 GR2a, §1985:XIII.3.8.4
    /// GR1c); a page footing and a report footing, the page limit (§1985:XIII.3.10.9 GR2, §1985:XIII.3.10.10 GR2), each
    /// line past it presented outside the vertical subdivision of the page (§1985:XIII.3.15.3 SR1). Every group from
    /// COBOL-2002 takes the §2023:13.18.57.4 GR8 limit and §2023:13.18.39.4's words.</summary>
    internal static (int Limit, string Words) RelativeGroupLowerLimit(ReportGroupModel g, ReportModel model, int year, int lower)
    {
        const string Sr1 = "; neither integer-1 nor integer-2 may be specified in such a way as to cause any line of a report "
            + "group to be presented outside the vertical subdivision of the page";
        string headingWords(string rules) => $"line {model.FirstDetail - 1}, the line before the FIRST DETAIL integer "
            + $"{model.FirstDetail}: report heading (without NEXT GROUP NEXT PAGE) and page heading report groups may not be "
            + $"presented on or beyond the line number specified by integer-3 ({EditionInfo.Designated(rules)})";
        if (!DialectBehaviors.IsActive(DialectBehavior.ReportGroupVerticalLimits, year))
            switch (g.Kind)
            {
                case ReportGroupKindModel.ReportHeading when g.NextGroup?.Kind == ReportNextGroupKind.NextPage:
                    return (model.PageLimit, $"the page limit {model.PageLimit}, the last line on which a report heading "
                        + "with NEXT GROUP NEXT PAGE, presented by itself on the first page, can be presented ("
                        + "§1985:XIII.3.10.6 GR2b)" + Sr1 + " (§1985:XIII.3.15.3 SR1)");
                case ReportGroupKindModel.ReportHeading:
                    return (lower, headingWords("§1985:XIII.3.8.4 GR1c; §1985:XIII.3.10.6 GR2a"));
                case ReportGroupKindModel.PageHeading:
                    return (lower, headingWords("§1985:XIII.3.8.4 GR1c"));
                case ReportGroupKindModel.PageFooting:
                    return (model.PageLimit, $"the page limit {model.PageLimit}, the last line on which the page footing can "
                        + "be presented (§1985:XIII.3.10.9 GR2)" + Sr1 + " (§1985:XIII.3.15.3 SR1)");
                case ReportGroupKindModel.ReportFooting:
                    return (model.PageLimit, $"the page limit {model.PageLimit}, the last line on which the report footing can "
                        + "be presented (§1985:XIII.3.10.10 GR2; a relative first line follows the page footing's final "
                        + "LINE-COUNTER, GR3b)" + Sr1 + " (§1985:XIII.3.15.3 SR1)");
            }
        return (lower, $"the group's lower limit {lower}, on every page "
            + (g.Kind is ReportGroupKindModel.PageFooting or ReportGroupKindModel.ReportFooting
                ? "(ISO §2023:13.18.39.4 GR1, GR2 a): no report line will appear below the page limit"
                : "(ISO §2023:13.18.39.4 GR1, GR2 d): each report group shall be confined within its region of the page")
            + "; limits per §2023:13.18.57.4 GR8)");
    }

    /// <summary>The final LINE-COUNTER setting of the report group a COBOL-85 page heading or report footing is placed after,
    /// which at COBOL-85 the description fixes: 1985 has no PRESENT WHEN, so the report heading always precedes the page
    /// heading on the first page and the page footing always precedes the report footing on the last. A relative report
    /// footing is placed from "the final LINE-COUNTER setting established by the page footing report group"
    /// (§1985:XIII.3.10.10 GR3b), which the page footing's NEXT GROUP clause sets (§1985:XIII.3.10.9 GR5); a relative page
    /// heading after the report heading is placed from the report heading's (§1985:XIII.3.10.6 GR5; §1985:XIII.3.16.4 GR4:
    /// "The NEXT GROUP clause of a report heading report group can affect the location at which the page heading report
    /// group is presented"), as the engine places it (§2023:13.18.35.4 GR5b.2). The arithmetic is
    /// <see cref="ReportLinePlacement.AfterHeadingOrFootingNextGroup"/>, the engine's. Null for any other group, for a
    /// report heading alone on its page (its NEXT GROUP NEXT PAGE), and from
    /// COBOL-2002, where PRESENT WHEN makes the preceding group conditional and an over-long group is a run-time
    /// EC-REPORT-PAGE-LIMIT matter (§2023:13.18.35.4 GR2).</summary>
    internal static int? Cobol85FinalLineCounter(ReportGroupModel g, ReportModel model, int year)
    {
        if (DialectBehaviors.IsActive(DialectBehavior.ReportGroupVerticalLimits, year)) return null;
        var before = g.Kind switch
        {
            ReportGroupKindModel.PageHeading => model.Groups.FirstOrDefault(x => x.Kind == ReportGroupKindModel.ReportHeading),
            ReportGroupKindModel.ReportFooting => model.Groups.FirstOrDefault(x => x.Kind == ReportGroupKindModel.PageFooting),
            _ => null,
        };
        if (before is null || before.NextGroup?.Kind == ReportNextGroupKind.NextPage) return null;
        return MinimumLastLine(before, model) is { } last
            ? (int)ReportLinePlacement.AfterHeadingOrFootingNextGroup(before.NextGroup, last) : null;
    }

    /// <summary>The upper and lower limit of a report group (ISO §2023:13.18.57.4 GR7 and GR8), computed once the whole
    /// report is bound: the compile-time consumer of §2023:13.18.35.3 SR6c, and the same numbers the run-time page-fit
    /// test reads for a body group (<c>ReportGroupPresentation.LowerLimit</c>, GR8 d)-f)). GR7: "the uppermost permitted line on
    /// the page that may be occupied by the report group's first line"; GR8: "the lowermost permitted line … that
    /// may be occupied by the report group's last line".
    /// <list type="bullet">
    /// <item>Upper. a) report heading, and page heading where no report heading shares the page: the HEADING integer,
    /// on page 1 a page heading follows the report heading (b), on every later page it does not, so the HEADING integer
    /// is its widest. c) a body group with no OR PAGE control heading: FIRST DETAIL. d) with one: a control heading at
    /// the highest OR PAGE level or above, FIRST DETAIL; a lower control heading, the line after the next higher-level
    /// control heading; a detail, the line after the lowest-level OR PAGE control heading; a control footing, the line
    /// after the lowest OR PAGE heading at its own level or above, else FIRST DETAIL. e) page footing: FOOTING + 1.
    /// f)/g) report footing: on a page by itself (its first LINE clause has the NEXT PAGE phrase, §2023:13.18.35.4 GR5a)
    /// the HEADING integer, else the line after the page footing's last line, or FOOTING + 1 with none.</item>
    /// <item>lower. a)/b) report heading: on a page by itself (its NEXT GROUP clause is NEXT PAGE, §2023:13.18.37.4 GR3c,
    /// the first body group takes no page-fit test, so nothing else separates it) the page limit; else the line before
    /// the page heading's first line, or FIRST DETAIL − 1 with no page heading (at COBOL-85 FIRST DETAIL − 1 whatever the
    /// page heading, §1985:XIII.3.10.6 GR2a). c) page heading: FIRST DETAIL − 1.
    /// d) control heading: LAST CONTROL HEADING. e) detail: LAST DETAIL. f) control footing: FOOTING. g) page footing
    /// and report footing: the page limit.</item>
    /// </list>
    /// <para>determination (docs/conformance, the report group limits block): a limit that depends on how far a
    /// heading reaches, "the line after the last line of" an OR PAGE control heading or the page footing, is taken
    /// at that group's minimum reach (<see cref="MinimumLastLine"/>: its unconditional lines, placed as the engine
    /// places them), the widest region the group's own PRESENT WHEN clauses leave open. The screen is a syntax-rule
    /// screen: a line outside the widest region is outside every presentation's. A heading's last line is walked
    /// from the last line of the nearest OR PAGE heading above it (every page advance prints those first, GR6 c)),
    /// so the d) 2./3./4. limits of a group below two OR PAGE headings sit below both of them.</para>
    /// <para>Edition difference: at COBOL-85 the report footing's f)/g) upper limit is "one greater than the final
    /// LINE-COUNTER setting established by the page footing report group" (§1985:XIII.3.10.10 GR1 a.), and the page
    /// footing's NEXT GROUP clause sets that LINE-COUNTER (<see cref="Cobol85FinalLineCounter"/>); from COBOL-2002 it is
    /// the line after the page footing's last line (§2002:13.16.55.3 GR7g), the NEXT GROUP clause reaching only a report
    /// footing of relative lines (§2002:13.16.35.3 GR5). <paramref name="year"/> is the edition.</para></summary>
    internal static (int Upper, int Lower) GroupLimits(ReportGroupModel g, ReportModel model, int year)
    {
        var controlHeadings = model.Groups.Where(x => x.Kind == ReportGroupKindModel.ControlHeading && x.ControlLevel >= 0).ToList();
        var orPage = controlHeadings.Where(x => x.OrPage).ToList();
        // The last line of a control heading at its UPPERMOST: every OR PAGE heading above it is printed before it on
        // every page advance (§2023:13.18.57.4 GR6c), so its first line follows the nearest such heading's last line
        // instead of standing at FIRST DETAIL (§2023:13.18.35.4 GR5b.3, the first body group on a page), and so on up the
        // chain (the d) 2./d) 3. limits "the line following the last line of" a heading below another one).
        int? HeadingReach(ReportGroupModel h)
        {
            var above = orPage.Where(x => x.ControlLevel < h.ControlLevel).OrderByDescending(x => x.ControlLevel).FirstOrDefault();
            return MinimumLastLine(h, model, null, above is null ? null : HeadingReach(above));
        }
        int AfterHeading(ReportGroupModel h) => HeadingReach(h) is { } last ? last + 1 : model.FirstDetail;
        // GR7 d) 1., 4.: the OR PAGE headings push the body groups below them down; absent any, GR7 c) is FIRST DETAIL.
        int BodyUpper()
        {
            if (orPage.Count == 0 || g.ControlLevel < 0 && g.Kind != ReportGroupKindModel.Detail) return model.FirstDetail;
            switch (g.Kind)
            {
                case ReportGroupKindModel.ControlHeading:
                    if (g.ControlLevel <= orPage.Min(x => x.ControlLevel)) return model.FirstDetail;
                    var higher = controlHeadings.Where(x => x.ControlLevel < g.ControlLevel)
                        .OrderByDescending(x => x.ControlLevel).FirstOrDefault();
                    return higher is null ? model.FirstDetail : AfterHeading(higher);
                case ReportGroupKindModel.Detail:
                    return AfterHeading(orPage.OrderByDescending(x => x.ControlLevel).First());
                default:   // control footing
                    var atOrAbove = orPage.Where(x => x.ControlLevel <= g.ControlLevel)
                        .OrderByDescending(x => x.ControlLevel).FirstOrDefault();
                    return atOrAbove is null ? model.FirstDetail : AfterHeading(atOrAbove);
            }
        }
        switch (g.Kind)
        {
            case ReportGroupKindModel.ReportHeading:
            {
                if (g.NextGroup?.Kind == WiseOwl.Cobol.Runtime.IO.ReportNextGroupKind.NextPage) return (model.Heading, model.PageLimit);
                // Edition difference: COBOL-85 bounds a report heading not on a page by itself by FIRST DETAIL
                // alone, "The last line number on which the report heading report group can be presented is the line
                // number that is obtained by subtracting 1 from the value of integer-3 of the FIRST DETAIL phrase"
                // (§1985:XIII.3.10.6 GR2a; §1985:XIII.3.8.3 SR8a, "to the line number specified by integer-3 minus 1").
                // From COBOL-2002 a page heading's first absolute line bounds it instead (§2023:13.18.57.4 GR8b, "the line preceding the first line of the page heading").
                var pageHeading = model.Groups.FirstOrDefault(x => x.Kind == ReportGroupKindModel.PageHeading);
                bool absoluteFirst = DialectBehaviors.IsActive(DialectBehavior.ReportGroupVerticalLimits, year) && pageHeading is { Lines: [{ Kind: ReportLineKindModel.Absolute } first, ..] }
                    && first.PresentWhenClauses.Count == 0;
                return (model.Heading, absoluteFirst ? pageHeading!.Lines[0].Value - 1 : model.FirstDetail - 1);
            }
            // Edition difference: at COBOL-85 a page heading "presented on the page on which" a report heading was presented begins "one greater than the
            // final LINE-COUNTER setting established by the report heading" (§1985:XIII.3.10.7 GR1), and the description fixes that report
            // heading (Cobol85FinalLineCounter: 1985 has no PRESENT WHEN), the report footing's twin below (§1985:XIII.3.10.10 GR1 a.). From
            // COBOL-2002 the report heading is conditional and the HEADING integer is the widest upper limit (§2023:13.18.57.4 GR7).
            case ReportGroupKindModel.PageHeading:
                return (Cobol85FinalLineCounter(g, model, year) is { } reportHeadingFinal ? reportHeadingFinal + 1 : model.Heading, model.FirstDetail - 1);
            case ReportGroupKindModel.ControlHeading: return (BodyUpper(), model.LastControlHeading);
            case ReportGroupKindModel.Detail: return (BodyUpper(), model.LastDetail);
            case ReportGroupKindModel.ControlFooting: return (BodyUpper(), model.Footing);
            case ReportGroupKindModel.PageFooting: return (model.Footing + 1, model.PageLimit);
            default:   // report footing
            {
                if (g.Lines is [{ NextPage: true }, ..]) return (model.Heading, model.PageLimit);
                var pageFooting = model.Groups.FirstOrDefault(x => x.Kind == ReportGroupKindModel.PageFooting);
                int? below = !DialectBehaviors.IsActive(DialectBehavior.ReportGroupVerticalLimits, year) ? Cobol85FinalLineCounter(g, model, year)
                    : pageFooting is not null ? MinimumLastLine(pageFooting, model) : null;
                return ((below ?? model.Footing) + 1, model.PageLimit);
            }
        }
    }
}
