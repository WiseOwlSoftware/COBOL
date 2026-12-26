// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Reports;

/// <summary>One report line: its LINE clause, its printable fields in declaration order, and its effective
/// PRESENT WHEN chain (ISO §2023:13.18.41 Format 1) — every condition on the entry that opened the line AND on its
/// ancestors up to the 01 (GR2b: an absent ancestor makes every subordinate absent, so the line is present iff
/// ALL chain conditions are true). Conditions are captured as written at data bind and bound through the
/// ONE <c>ConditionBinder</c> when the procedure phase runs (<c>ReportWriterBinder.BindReportGroupClauses</c>).</summary>
public sealed class ReportLineModel(ReportLineKindModel kind, int value) : IReportPresence
{
    public ReportLineKindModel Kind { get; } = kind;
    public int Value { get; } = value;
    public List<ReportFieldModel> Fields { get; } = [];

    /// <summary>The WRITTEN report group description entry whose LINE clause opened this line — the same entry for
    /// every replay of a repeating entry, so the line-set rules of §2023:13.18.35.3 SR6 report once per pair of entries.
    /// Null only before <c>BindReportEntry</c> has stamped the line it made.</summary>
    public ReportEntry? Entry { get; set; }

    /// <summary>The occurrence of each repeating entry around this line, its own entry's included, outermost first
    /// (<see cref="ReportRepetition"/>).</summary>
    public IReadOnlyList<ReportRepetition> Repetitions { get; init; } = [];

    /// <summary>This line's step-anchor slot (ISO §2023:13.18.38.4 GR12c/GR12d), 0 when the line neither seeds one
    /// nor steps from one. A non-Step line with an anchor SEEDS it with the page line it lands on; a
    /// <see cref="ReportLineKindModel.Step"/> line places at anchor + <see cref="Value"/>.</summary>
    public int Anchor { get; init; }

    /// <summary>A Step line's own written integer-2 — the fallback when the first occurrence of this line was
    /// absent under a PRESENT WHEN clause, so its anchor was never seeded (§2023:13.18.41.4 GR2b).</summary>
    public int RelativeBase { get; init; }

    /// <summary>The line's LINE clause carries the NEXT PAGE phrase (ISO §2023:13.18.35.2 Format 1 — <c>integer-1 ON
    /// NEXT PAGE</c>, or the bare <c>ON NEXT PAGE</c> operand). Set on the FIRST occurrence only: §2023:13.18.35.3 SR7
    /// allows the phrase only in the group's first LINE clause, and SR10a only with a multiple LINE clause's first
    /// operand, so a later occurrence of the same clause places as the phrase-less form. The engine reads it on
    /// the group's first PRESENT line (§2023:13.18.35.4 GR4a / GR5a).</summary>
    public bool NextPage { get; init; }

    /// <summary>The PRESENT WHEN condition chain (01 → line entry) as written (§2023:13.18.41).</summary>
    public List<ReportPresentWhen> PresentWhenClauses { get; } = [];
    /// <summary>The bound chain (AND-composed by the emitter); parallel to <see cref="PresentWhenClauses"/>.</summary>
    public List<BoundCondition> PresentWhen { get; } = [];

    /// <summary>The VARYING counters a PRESENT WHEN condition of this entry's chain names, as the uses to declare when the
    /// chain is evaluated (§2023:13.18.64.3 SR2 — a counter is referenced "within the current entry or a subordinate entry";
    /// §2023:13.18.38.4 GR11 — with a VARYING clause "the action of these clauses may vary from one repetition to
    /// another"). Empty when no condition names a counter: the chain then reads the same at every repetition and the
    /// presence probe declares nothing.</summary>
    public IReadOnlyList<ReportVaryingUse> PresentCounters { get; set; } = [];

    /// <summary>The OCCURS … DEPENDING presence tests this LINE inherits (ISO §2023:13.18.38.4 GR13), outermost
    /// repeating entry first — empty unless the line lies inside a VERTICALLY repeating entry with the
    /// DEPENDING phrase. GR13 makes such an OCCURS "have the same effect as an OCCURS clause with no TO or
    /// DEPENDING phrases and with an integer-2 equal to the current value of data-name-1", so a repetition past
    /// that count does not EXIST — on the vertical axis that means its whole report line is absent, not blank.
    /// The emitter composes it into the same delegate the PRESENT WHEN chain feeds, which is what makes
    /// §2023:13.18.35.4 GR4c ("If any of the LINE clauses used in computing the trial sum are subject to a PRESENT
    /// WHEN clause or to an OCCURS clause with the DEPENDING phrase, these clauses are taken into account")
    /// true for both suppressors at once.</summary>
    public List<ReportRepetitionGuard> RepetitionGuards { get; } = [];

    /// <summary>This line's own entry when it carries a GROUP INDICATE clause that takes the line with it (<see cref="IReportPresence.IndicatedBy"/>).</summary>
    public ReportEntry? IndicatedBy { get; set; }
}
