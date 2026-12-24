// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.ReportSection;

using static WiseOwl.Cobol.Compiler.Binding.ReportSection.ReportGroupRules;

using Core = CobolParserCore;

/// <summary>
/// The mutable state of one RD's group build — what the flat entry walk carries from entry to entry, and what
/// a REPEATING ENTRY's replay (ISO §2023:13.18.38 Format 3) therefore has to carry across its repetitions.
/// </summary>
internal sealed class ReportGroupBuild
{
    public ReportGroupModel? Group;
    public ReportLineModel? Line;
    /// <summary>The entry scope stack: one frame per entry on the current level path. It carries the
    /// PRESENT WHEN condition (§2023:13.18.41.4 GR2b) AND the frame entry's REPETITION COUNT (§2023:13.15.4 GR3), so
    /// §2023:13.18.63.3 SR35 / §2023:13.18.53.3 SR6 can read "the repeating entry, and any number of successive
    /// repeating entries at higher levels" off the stack instead of a hand-maintained special case.</summary>
    /// <para>The frame also carries the entry's EFFECTIVE usage (ISO §2023:13.18.60.4 GR1 — "If the USAGE
    /// clause is specified or implied at a group level, it applies only to each elementary item in the
    /// group"), so a printable item inherits the usage written on a group entry above it instead of the
    /// clause being discarded.</para>
    public readonly List<(int Level, Core.ConditionContext? Cond, int Reps, string? Name)> Chain = [];
    /// <summary>Stack frames whose conditions the CURRENT line already carries.</summary>
    public int LineChainDepth;
    /// <summary>The repeating entries enclosing the entry being bound, outermost first (§2023:13.18.38 Format 3).</summary>
    public readonly List<ReportRepetitionFrame> Repetitions = [];
    /// <summary>The VARYING declarations in scope for the entry being bound (§2023:13.18.64.3 SR2 — "only within the
    /// current entry or a subordinate entry"), outermost first: the declaring entry, its counters, and the
    /// repetition frame whose ordinal is the occurrence being bound (null for a leaf that repeats only through
    /// a multiple COLUMN clause, whose occurrences are its placements).</summary>
    public readonly List<(Core.ReportGroupEntryContext Entry, IReadOnlyList<ReportVaryingModel> Counters,
        ReportRepetitionFrame? Frame)> Varying = [];
    /// <summary>The step-anchor register ids, keyed by (entry, COLUMN-operand index) — one per PRINTABLE
    /// PLACEMENT of a repeating entry whose base column is relative (see <see cref="ReportColumnKindModel"/>).</summary>
    public readonly Dictionary<(Core.ReportGroupEntryContext Entry, int Operand, string Undisplaced), int> Anchors = [];
    /// <summary>The VERTICAL twin, keyed the same way over LINE operands — one slot per report LINE of a
    /// STEP'd vertically repeating entry whose line is relative (§2023:13.18.38.4 GR12c/GR12d). Separate from
    /// <see cref="Anchors"/> because the two live in different storage: a column anchor is compose-local to
    /// ONE line, a line anchor spans the whole group presentation and belongs to the engine.</summary>
    public readonly Dictionary<(Core.ReportGroupEntryContext Entry, int Operand, string Undisplaced), int> LineAnchors = [];
    /// <summary>Placements of each entry bound so far — <see cref="ReportFieldModel.RepetitionOrdinal"/>.</summary>
    public readonly Dictionary<Core.ReportGroupEntryContext, int> Placements = [];
    /// <summary>The <see cref="ReportSumFamily"/> of each SUM entry, created at the entry's FIRST replay (when its
    /// counter-id block is reserved) and found again by every later one.</summary>
    public readonly Dictionary<Core.ReportGroupEntryContext, ReportSumFamily> SumFamilies = [];
    /// <summary>The <see cref="ReportSourceFamily"/> of each SOURCE / VALUE entry, found again by every replay
    /// — the twin of <see cref="SumFamilies"/> for the entries a rolled total may name.</summary>
    public readonly Dictionary<Core.ReportGroupEntryContext, ReportSourceFamily> SourceFamilies = [];
    /// <summary>The bind-time EXPECTED vertical offset of the last relative line placed in the group under
    /// construction, measured from the group's own start. It is the §2023:13.18.35.4 GR4c trial sum read
    /// forwards: each line's <see cref="ReportLineModel.TrialInterval"/> is its expected offset minus this
    /// cursor, so Σ intervals is exactly "the expected position of the last line of the report group" for an
    /// all-relative group, whatever mixture of plain repetition and STEP displacement produced it.</summary>
    public int VerticalCursor;
    /// <summary>Each line anchor's expected offset at the moment it was seeded — the datum a Step line's
    /// interval is computed from.</summary>
    public readonly Dictionary<int, int> AnchorOffset = [];

    /// <summary>Σ ordinalⱼ × integer-3ⱼ over the enclosing repeating entries THAT REPEAT ON
    /// <paramref name="axis"/> — the displacement §2023:13.18.38.4 GR12 gives this repetition ("integer-3 columns
    /// to the right of the column they occupy in the preceding occurrence" horizontally, GR12a/GR12b;
    /// "integer-3 lines vertically beneath the line they occupy in the preceding occurrence" vertically,
    /// GR12c/GR12d), which is additive across nested repeating entries of the same axis. A frame on the OTHER
    /// axis contributes nothing: its integer-3 is an interval in the other dimension entirely.</summary>
    public int Shift(ReportRepetitionAxis axis)
    {
        int shift = 0;
        foreach (var rep in Repetitions) shift += rep.Ordinal * StepOn(rep, axis);
        return shift;
    }

    /// <summary>The ordinals of the enclosing repeating entries that do NOT displace on
    /// <paramref name="axis"/> — the rest of a step anchor's key, so genuinely distinct items (produced by a
    /// repetition that steps on the other axis, or not at all) never share one datum.</summary>
    public string Undisplaced(ReportRepetitionAxis axis) =>
        string.Join(".", Repetitions.Where(r => StepOn(r, axis) == 0).Select(r => r.Ordinal));

    /// <summary>The enclosing repeating entries with the occurrence of each being bound, outermost first.</summary>
    public IReadOnlyList<ReportRepetition> RepetitionsHere() =>
        Repetitions.Count == 0 ? [] : [.. Repetitions.Select(r => new ReportRepetition(r.Entry, r.Spec, r.Ordinal))];

    /// <summary>One frame's integer-3 as it acts on <paramref name="axis"/>: its STEP when the entry repeats
    /// on that axis, else 0 (ISO §2023:13.18.38.4 GR12).</summary>
    private static int StepOn(ReportRepetitionFrame f, ReportRepetitionAxis axis) =>
        f.Spec.Axis == axis ? f.Spec.Step ?? 0 : 0;

    /// <summary>The §2023:13.18.38.4 GR13 presence tests this placement inherits (one per enclosing repeating
    /// entry with a DEPENDING phrase), outermost first.</summary>
    private List<ReportRepetitionGuard> GuardsHere()
    {
        var guards = new List<ReportRepetitionGuard>();
        foreach (var rep in Repetitions)
            if (rep.Spec.DependingOperand is not null) guards.Add(new ReportRepetitionGuard(rep.Spec, rep.Ordinal));
        return guards;
    }

    /// <summary>⛔ THE ONE WRITER OF AN ENTRY OCCURRENCE'S PRESENCE: a line, a SUM counter, a printable field and a rolled-total occurrence
    /// (<see cref="IReportPresence"/>) each take the PRESENT WHEN chain (§2023:13.18.41.4 GR2b, "every ancestor condition" and the entry's own),
    /// the VARYING counters that chain needs declared (<see cref="PresentCountersOf"/>), the entry whose GROUP INDICATE clause gates it
    /// (<paramref name="indicatedBy"/>) and the §2023:13.18.38.4 GR13 guards of the enclosing repeating entries (<see cref="GuardsHere"/>). <paramref name="fromDepth"/> skips the frames whose conditions the target's line already
    /// carries. No other code adds to these lists or sets the counters, so a new presence input is added here once (kb/Work PB6674).</summary>
    public void Present(IReportPresence target, Core.ConditionContext? ownCond, IReadOnlyList<ReportVaryingUse> inScope, int fromDepth = 0,
        Core.ReportGroupEntryContext? indicatedBy = null)
    {
        for (int ci = Math.Min(fromDepth, Chain.Count); ci < Chain.Count; ci++)
            if (Chain[ci].Cond is { } c) target.PresentWhenCtxs.Add(c);
        if (ownCond is not null) target.PresentWhenCtxs.Add(ownCond);
        target.PresentCounters = PresentCountersOf(target.PresentWhenCtxs, inScope);
        target.IndicatedBy = indicatedBy;
        target.RepetitionGuards.AddRange(GuardsHere());
    }

    /// <summary>The uses a PRESENT WHEN chain needs declared when it is evaluated (<see cref="ReportLineModel.PresentCounters"/>):
    /// all of <paramref name="inScope"/> when some condition of <paramref name="chain"/> names one of their counters, else none —
    /// a chain that names no counter is the same at every repetition (§2023:13.18.38.4 GR11), so its probe declares nothing.</summary>
    private static IReadOnlyList<ReportVaryingUse> PresentCountersOf(IEnumerable<Core.ConditionContext> chain,
        IReadOnlyList<ReportVaryingUse> inScope) =>
        inScope.Count > 0 && chain.Any(c => inScope.Any(u => HasWord(c, u.Counter.Name))) ? [.. inScope] : [];

    /// <summary>The VARYING counters in scope at entry <paramref name="ge"/> (§2023:13.18.64.3 SR2): its own and every
    /// enclosing entry's, outermost first, each with the occurrence of its declaring entry the placement lies in
    /// (GR3). An enclosing entry's occurrence is its replay's ordinal; this entry's own, when it repeats through a
    /// multiple COLUMN clause as well, is counted per placement (the emitter adds the placement index), after the
    /// replay ordinal's columns. The ONE reader a printable field and an unprintable SOURCE entry share.</summary>
    internal static List<ReportVaryingUse> VaryingUsesOf(Core.ReportGroupEntryContext ge, int columnCount, ReportGroupBuild st)
    {
        var uses = new List<ReportVaryingUse>();
        foreach (var (declaring, counters, frame) in st.Varying)
        {
            bool own = ReferenceEquals(declaring, ge);
            int perReplay = own ? Math.Max(columnCount, 1) : 1;
            foreach (var counter in counters)
                uses.Add(new ReportVaryingUse(counter, (frame?.Ordinal ?? 0) * perReplay,
                    PerPlacement: own && columnCount > 1));
        }
        return uses;
    }
}

/// <summary>One enclosing repeating entry during the replay: the entry, its OCCURS clause and the ordinal being bound.</summary>
internal sealed class ReportRepetitionFrame(Core.ReportGroupEntryContext entry, ReportOccursSpec spec)
{
    public Core.ReportGroupEntryContext Entry { get; } = entry;
    public ReportOccursSpec Spec { get; } = spec;
    public int Ordinal { get; set; }
}
