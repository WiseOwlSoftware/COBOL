// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Runtime.CompilerServices;
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;

namespace WiseOwl.Cobol.Compiler.Binding.ReportSection;

/// <summary>
/// The combinations of lines, or of the items of one line, that a presentation of a report group can hold. A line or an item is present
/// when everything it is subject to holds: "the effect on processing is as though the entry were omitted" otherwise (ISO
/// §2023:13.18.41.4 GR2 b), and GR3 has the clauses "taken into account when assessing the validity of the arrangement of LINE
/// and COLUMN clauses". Where a relative line or item stands depends on which of those before it are present, so a screen that
/// reads a placement refuses only what is wrong in every combination that holds the line, the item or the pair it judges
/// (<see cref="InEvery"/>), and holds the end of a chain to its limit one alternative at a time (<see cref="EachAlternative"/>); what is wrong in some of them is left to the run-time conditions (docs/conformance, the determination
/// on the report layout screens). The conditions are taken as free of each other: that two of them exclude each other is not
/// known here, and a combination more only makes a screen refuse less.
/// </summary>
internal static class ReportPresence
{
    /// <summary>A condition a line or an item is subject to: a PRESENT WHEN clause, with the occurrence of each VARYING counter
    /// it names, since "the action of these clauses may vary from one repetition to another" (§2023:13.18.38.4 GR11), or an entry
    /// with GROUP INDICATE.</summary>
    private sealed record ClauseHolds(object Clause, string Occurrences);

    /// <summary>The number of an OCCURS clause with the DEPENDING phrase reaches repetition <paramref name="Ordinal"/>, from 0
    /// (§2023:13.18.38.4 GR13); then it reaches every repetition before it as well.</summary>
    private sealed record Reaches(ReportOccursSpec Occurs, int Ordinal)
    {
        public bool Equals(Reaches? other) => other is not null && ReferenceEquals(Occurs, other.Occurs) && Ordinal == other.Ordinal;

        public override int GetHashCode() => HashCode.Combine(RuntimeHelpers.GetHashCode(Occurs), Ordinal);
    }

    /// <summary>What <paramref name="entry"/> is subject to. <paramref name="placement"/> is the operand of a multiple COLUMN clause:
    /// a condition that names a VARYING counter of that entry is asked of each operand.</summary>
    public static IReadOnlyList<object> ConditionsOf(IReportPresence entry, int year, int placement = 0)
    {
        if (entry.PresentWhenClauses.Count == 0 && entry.IndicatedBy is null && entry.RepetitionGuards.Count == 0) return [];
        var conditions = new List<object>();
        for (int i = 0; i < entry.PresentWhenClauses.Count; i++)
            conditions.Add(new ClauseHolds(entry.PresentWhenClauses[i], string.Join(' ',
                entry.CountersNamedBy(i).Select(use => $"{use.Counter.Name}:{use.Ordinal + (use.PerPlacement ? placement : 0)}"))));
        foreach (object clause in ReportPageGeometry.PresentWhenClausesOf(entry, year).Skip(entry.PresentWhenClauses.Count))
            conditions.Add(new ClauseHolds(clause, ""));
        foreach (var guard in entry.RepetitionGuards)
            if (guard.Ordinal >= guard.Spec.Min) conditions.Add(new Reaches(guard.Spec, guard.Ordinal));
        return conditions;
    }

    /// <summary>Whether an item subject to <paramref name="conditions"/> is present when those of <paramref name="hold"/> hold.</summary>
    public static bool Present(IReadOnlyList<object> conditions, IReadOnlyCollection<object> hold)
    {
        foreach (object condition in conditions)
        {
            if (hold.Contains(condition)) continue;
            if (condition is Reaches reached && hold.Any(held => held is Reaches further && ReferenceEquals(further.Occurs, reached.Occurs)
                && further.Ordinal > reached.Ordinal)) continue;
            return false;
        }
        return true;
    }

    /// <summary>One line, or one item of a line, as a link of the chain that places the later ones. <paramref name="Seed"/> is the
    /// index of the link a repetition is set apart from by integer-3 (§2023:13.18.38.4 GR12), its own index when it is no such
    /// repetition.</summary>
    public readonly record struct Link(IReadOnlyList<object> Conditions, bool IsAbsolute, int Seed);

    /// <summary>The combinations in which the relative lines or items at the end of a chain, those from <paramref name="tail"/> on, are held to
    /// their limit: "they shall not cause the page width to be exceeded unless each of them is subject to a different PRESENT WHEN
    /// clause, in which case this rule applies only to the largest of them" (ISO §2023:13.18.14.3 SR8 c); §2023:13.18.35.3 SR6 d)
    /// the same for the lower limit). First, when the tail has links without a condition, nothing holds and they stand alone, index -1; then for each link of
    /// the tail what it is subject to, with which those stand too. Two that differ in their clauses are never counted together.</summary>
    public static IEnumerable<(int With, IReadOnlyCollection<object> Hold)> EachAlternative(IReadOnlyList<Link> links, int tail)
    {
        if (links.Skip(tail).Any(static link => link.Conditions.Count == 0)) yield return (-1, []);
        for (int link = tail; link < links.Count; link++)
            if (links[link].Conditions.Count > 0) yield return (link, links[link].Conditions);
    }

    // A screen asks at most this many conditions in all their combinations. Beyond it nothing is refused.
    private const int MostFree = 8;

    /// <summary>Whether <paramref name="broken"/> answers true in every combination that holds the links <paramref name="judged"/>. It is
    /// given the conditions that hold. Only the links before a judged one that its place counts from are varied: an absolute
    /// place counts from none, and a relative one from no link before the last absolute one that is there whenever the judged are.</summary>
    public static bool InEvery(IReadOnlyList<Link> links, ReadOnlySpan<int> judged, Func<IReadOnlyCollection<object>, bool> broken)
    {
        var hold = new HashSet<object>();
        foreach (int link in judged) hold.UnionWith(links[link].Conditions);
        var free = new List<object>();
        bool oneSeed = judged.Length == 2 && !links[judged[0]].IsAbsolute && !links[judged[1]].IsAbsolute
            && links[judged[0]].Seed == links[judged[1]].Seed;
        if (!oneSeed)   // two repetitions of one place are as far apart in every combination
        {
            foreach (int link in judged)
            {
                if (links[link].IsAbsolute) continue;
                bool fromSeed = false;
                for (int before = link - 1; before >= 0; before--)
                {
                    fromSeed |= before < links[link].Seed || links[link].Seed == link;
                    bool always = Present(links[before].Conditions, hold);
                    if (always && links[before].IsAbsolute && fromSeed) break;
                    if (always) continue;
                    foreach (object condition in links[before].Conditions)
                        if (!hold.Contains(condition) && !free.Contains(condition)) free.Add(condition);
                }
            }
        }
        if (!broken(hold)) return false;
        if (free.Count == 0) return true;
        if (free.Count > MostFree) return false;
        for (int combination = 1; combination < 1 << free.Count; combination++)
        {
            var also = new HashSet<object>(hold);
            for (int bit = 0; bit < free.Count; bit++)
                if ((combination & (1 << bit)) != 0) also.Add(free[bit]);
            if (!broken(also)) return false;
        }
        return true;
    }
}
