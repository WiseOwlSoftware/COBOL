// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.ReportSection;

/// <summary>
/// ⛔ THE GEOMETRY OF A REPORT DESCRIPTION, STATIC AND PURE OVER THE MODEL (kb/Work PB6669; DESIGN-architecture-review.md
/// §8.3 (12)): the floor of a relative first line, and the nominal horizontal walk of a line with the PRESENT WHEN sets that
/// tell two items apart. It reports nothing: the screens of the report section's binder that report read it, so the
/// arithmetic is written once. The edition, where a rule differs by it, is the <c>year</c> a caller passes, never an edition
/// context. The vertical-limit chain (<c>MinimumLastLine</c>, <c>RelativeGroupLowerLimit</c>, <c>Cobol85FinalLineCounter</c>,
/// <c>GroupLimits</c>) still stands in <c>ReportSectionBinder</c>: nine stored 1985 code reads name it at a text older than
/// main's, so moving it would owe each a re-read; it joins this type once those reads are redone.
/// </summary>
internal static class ReportPageGeometry
{
    /// <summary>The upper limit a RELATIVE first line is held to (§2023:13.18.57.4 GR7 a), b), e), f)): the HEADING integer for
    /// a heading (and for a report footing on a page by itself); FOOTING + 1 for a page footing and a report footing
    /// with no page footing before it. A report footing printed after the page footing has the longer reach — the line
    /// after the page footing's last — but its first line is then that last line plus integer-2, so the question
    /// "does integer-2 put the first line above the limit" is answered by the same difference against the lower seed
    /// (<c>ReportSectionBinder.MinimumLastLine</c>), which <c>ReportSectionBinder.GroupLimits</c>'s reach-dependent upper limit would mis-state.</summary>
    internal static int RelativeFirstLineFloor(ReportGroupModel g, ReportModel model) =>
        g.Kind is ReportGroupKindModel.ReportHeading or ReportGroupKindModel.PageHeading
        || g.Lines is [{ NextPage: true }, ..] ? model.Heading : model.Footing + 1;

    /// <summary>One PLACEMENT of a printable item on a report line, in the line's NOMINAL walk: the field, which of
    /// its COLUMN operands it is, the operand, its printable-size and the leftmost column the walk puts it in.</summary>
    internal readonly record struct NominalPlacement(
        ReportFieldModel Field, int Operand, ReportColumnSpec Spec, int Size, int Left)
    {
        /// <summary>The rightmost column — the value that becomes the horizontal counter (§2023:13.18.14.4 GR9).</summary>
        public int Right => Left + Size - 1;
    }

    /// <summary>⛔ THE ONE NOMINAL HORIZONTAL WALK OF A REPORT LINE (ISO §2023:13.18.14.4 GR6–GR9), read by the line-width
    /// computation and by <c>ReportSectionBinder.ScreenReportColumnArrangement</c>, so the two cannot place an item in different
    /// columns: absolute operands at the leftmost column <see cref="ReportColumnSpec.AbsoluteLeftmost"/> gives,
    /// relative (PLUS) operands against the line's horizontal counter, a step anchor's later repetitions at the
    /// anchor plus their displacement (§2023:13.18.38.4 GR12). Every field of <paramref name="ln"/> is present unless
    /// <paramref name="included"/> says otherwise — presentation-time absence only shrinks what is occupied, so the
    /// all-present walk is the bound, and the walk over the unconditional fields alone is the floor.</summary>
    internal static List<NominalPlacement> NominalPlacements(ReportLineModel ln, Func<ReportFieldModel, bool>? included = null)
    {
        var placements = new List<NominalPlacement>();
        int hc = 0;
        var anchors = new Dictionary<int, int>();
        foreach (var f in ln.Fields)
        {
            if (included is not null && !included(f)) continue;
            int size = f.PrintItem.DisplayTextWidth;   // the printable-size (§2023:13.18.14.4 GR3)
            for (int op = 0; op < f.Columns.Count; op++)
            {
                var spec = f.Columns[op];
                int left = spec.Kind switch
                {
                    ReportColumnKindModel.Absolute => spec.AbsoluteLeftmost(size),   // GR6 b)-d), the ONE computation
                    ReportColumnKindModel.Relative => hc + spec.Value,
                    ReportColumnKindModel.AnchorSeed => anchors[spec.AnchorId] = hc + spec.Value,
                    _ => anchors.GetValueOrDefault(spec.AnchorId) + spec.Value,
                };
                var placement = new NominalPlacement(f, op, spec, size, left);
                placements.Add(placement);
                hc = placement.Right;   // GR9 — the rightmost column becomes the counter
            }
        }
        return placements;
    }

    /// <summary>The PRESENT WHEN clauses a printable item is subject to BELOW its report line — the line's own chain
    /// gates every item on it alike and so tells two of them apart never (§2023:13.18.41.4 GR2b). A GROUP INDICATE clause
    /// "has the same effect as a PRESENT WHEN clause" (§2023:13.18.28.4 GR1, from §2002:13.16.26.3 GR1): its entry stands
    /// as that clause. At COBOL-85 it stands as none: the 1985 language has no PRESENT WHEN clause, and its column rule
    /// has no exception — "Within a given print line, the printable items must be defined in ascending column number
    /// order such that each printable item defined occupies a unique sequence of contiguous character positions"
    /// (§1985:XIII.3.11.3 SR2; kb/Work PB5251). <paramref name="year"/> is the edition.</summary>
    internal static List<object> PresentWhenClausesOf(ReportFieldModel f, int year)
    {
        var clauses = new List<object>(f.PresentWhenCtxs);
        if (f.GroupIndicate && DialectBehaviors.IsActive(DialectBehavior.GroupIndicateAsPresentWhen, year)) clauses.Add((object?)f.Entry ?? f);
        return clauses;
    }

    /// <summary>"Each subject to a different PRESENT WHEN clause" (§2023:13.18.14.3 SR7, SR8 a) and §2023:13.18.35.3 SR6 a)–e)):
    /// each of the two carries a clause the other does not. Two items under the very same clause — or one whose
    /// clauses the other also has — are present together, which is what the rule exists to refuse.</summary>
    internal static bool DifferentPresentWhen(IReadOnlyList<object> a, IReadOnlyList<object> b) =>
        a.Any(x => !b.Contains(x)) && b.Any(x => !a.Contains(x));

    /// <summary>"Unless each of them is subject to a different PRESENT WHEN clause" (§2023:13.18.14.3 SR8c),
    /// §2023:13.18.35.3 SR6d): every item carries a clause and every pair differs (<see cref="DifferentPresentWhen"/>).
    /// An item subject to no clause is never excused, so one such item makes the answer no.</summary>
    internal static bool EachDifferentPresentWhen(IReadOnlyList<IReadOnlyList<object>> clauses)
    {
        for (int i = 0; i < clauses.Count; i++)
        {
            if (clauses[i].Count == 0) return false;
            for (int j = 0; j < i; j++)
                if (!DifferentPresentWhen(clauses[i], clauses[j])) return false;
        }
        return true;
    }
}
