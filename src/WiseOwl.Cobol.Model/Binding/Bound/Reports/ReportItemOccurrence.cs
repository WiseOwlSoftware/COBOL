// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Reports;

/// <summary>
/// ⛔ ONE OCCURRENCE OF A VALUE-CARRYING REPORT ENTRY — what one rolled addition adds. It is the
/// entry's counter occurrence (<see cref="Sum"/>), or the operand of its SOURCE or VALUE clause for this occurrence
/// (<see cref="Source"/> — §2023:13.18.63.4 GR23 / §2023:13.18.53.4 GR4: successive operands to successive repeating items, so
/// occurrence n takes operand n mod count), and it carries the FULL presence chain §2023:13.18.54.4 GR11 asks ("declared
/// to be absent as a result of a PRESENT WHEN clause or an OCCURS clause with the DEPENDING phrase"): every condition
/// from the 01 entry down to the entry, and this replay's DEPENDING tests.
/// </summary>
public sealed class ReportItemOccurrence : IReportPresence
{
    public required ReportEntryFamily Family { get; init; }

    /// <summary>Zero-based, one per <see cref="ReportEntryFamily.Extents"/> level, outermost first.</summary>
    public required IReadOnlyList<int> Coordinates { get; init; }

    /// <summary>The counter occurrence, when the entry contains a SUM clause.</summary>
    public ReportSumModel? Sum { get; init; }

    /// <summary>The operand of the entry's SOURCE or VALUE clause for this occurrence, bound in the procedure phase
    /// with the rest of the report's clause operands; null for a SUM entry.</summary>
    public ReportFieldSource? Source { get; init; }

    /// <summary>The VARYING counters in scope at the entry (§2023:13.18.64.3 SR2) — what its SOURCE operand may name.</summary>
    public List<ReportVaryingUse> Varyings { get; } = [];

    /// <summary>The VARYING counters a PRESENT WHEN condition of this entry's chain (a SUM entry's occurrence reads its counter's) names, as the uses to declare when the
    /// chain is evaluated (§2023:13.18.64.3 SR2 — a counter is referenced "within the current entry or a subordinate entry";
    /// §2023:13.18.38.4 GR11 — with a VARYING clause "the action of these clauses may vary from one repetition to
    /// another"). Empty when no condition names a counter: the chain then reads the same at every repetition and the
    /// presence probe declares nothing.</summary>
    public IReadOnlyList<ReportVaryingUse> PresentCounters
    {
        get => Sum?.PresentCounters ?? _presentCounters;
        set { if (Sum is { } counter) counter.PresentCounters = value; else _presentCounters = value; }
    }
    private IReadOnlyList<ReportVaryingUse> _presentCounters = [];

    /// <summary>Those of the counters the SOURCE operand names — whose value is the entry's own occurrence's
    /// (§2023:13.18.64.4 GR3: FROM for the first, BY added for each later one), a compose-local when the entry prints. The
    /// emitter gives a rolled addition of such an operand the same locals for the occurrence it adds.</summary>
    internal IReadOnlyList<ReportVaryingModel> CountersNamed() =>
        Source?.Words is { } operand ? [.. Varyings.Select(u => u.Counter).Where(c => operand.Contains(c.Name))] : [];

    // A SUM entry's chain IS its counter occurrence's (the same lists, so the engine's reset and a rolled addition
    // read one answer); a SOURCE / VALUE entry owns its own.
    private readonly List<ReportPresentWhen> _presentWhenClauses = [];
    private readonly List<BoundCondition> _presentWhen = [];
    private readonly List<ReportRepetitionGuard> _guards = [];

    /// <summary>The PRESENT WHEN conditions 01 → entry as written (§2023:13.18.41.4 GR2b).</summary>
    public List<ReportPresentWhen> PresentWhenClauses => Sum?.PresentWhenClauses ?? _presentWhenClauses;

    /// <summary>The same chain bound in the procedure phase.</summary>
    public List<BoundCondition> PresentWhen => Sum?.PresentWhen ?? _presentWhen;

    /// <summary>This replay's OCCURS … DEPENDING presence tests (§2023:13.18.38.4 GR13), outermost repeating entry first.</summary>
    public List<ReportRepetitionGuard> RepetitionGuards => Sum?.RepetitionGuards ?? _guards;

    /// <summary>The occurrence's entry when it carries a GROUP INDICATE clause, which can declare the addend absent
    /// (<see cref="IReportPresence.IndicatedBy"/>); null for a SUM entry, which cannot carry one (§2023:13.18.28.3 SR1).</summary>
    public ReportEntry? IndicatedBy { get; set; }

    /// <summary>The value one rolled addition adds, bound in the procedure phase: the counter occurrence's content, or
    /// the SOURCE / VALUE operand as a number. Null when the operand was refused (reported where it was).</summary>
    public BoundExpr? Value { get; set; }
}
