// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Reports;

/// <summary>One SUM counter, one occurrence of a <see cref="ReportSumFamily"/> (ISO §2023:13.18.54): its identity
/// (GR1, see <see cref="Id"/>), the addend terms (SR5's items outside the report section, and SR4's data-name-1
/// rolled totals, which register with their addend's own group, <see cref="ReportSumAddend.RolledFrom"/>), each
/// carrying its own UPON detail names (GR7c2), the RESET operand
/// (GR2), and the presence tests that suppress its print and reset (GR10).</summary>
public sealed class ReportSumModel : IReportPresence
{
    /// <summary>The counter's identity is the ENTRY's occurrence, never its spelling.
    /// ISO §2023:13.18.54.4 GR1: "Each entry containing a SUM clause establishes an independent sum counter and size
    /// error indicator", and a repeating entry establishes one per occurrence (<see cref="ReportSumFamily"/>). This
    /// is the occurrence's id within its report description: <see cref="ReportSumFamily.IdAt"/>, the index of this
    /// model in <see cref="ReportModel.Sums"/> and, at run time, of its counter in the engine's list. It is not
    /// the entry's data-name, which would make two entries that legally share a data-name share one counter: the second
    /// registration would overwrite the first and both printable faces render the second total.</summary>
    public required int Id { get; init; }

    /// <summary>The SUM ENTRY this counter is an occurrence of: its name, its register, its scale and its
    /// qualification hierarchy are the entry's, shared by every occurrence.</summary>
    public required ReportSumFamily Family { get; init; }

    /// <summary>The clause's <c>SUM … [UPON …]</c> groups in written order: one counter per ENTRY (GR1),
    /// however many times the SUM keyword appears (SR1).</summary>
    public List<ReportSumTerm> Terms { get; } = [];

    /// <summary>The VARYING counters in scope at the entry (§2023:13.18.64.3 SR2), each at this occurrence of the entry
    /// (§2023:13.18.64.4 GR3): what a subscript of an identifier-1 addend may name. §2023:13.18.54.3 SR5 asks of identifier-1 that
    /// it specify a numeric item not defined in the report section, and a counter in its subscript is not identifier-1.</summary>
    public List<ReportVaryingUse> Varyings { get; } = [];

    /// <summary>The counters <paramref name="addend"/> names, so that the item it adds is the one of this counter's own occurrence:
    /// the addition declares the counters before it reads the addend.</summary>
    internal IReadOnlyList<ReportVaryingModel> CountersNamedBy(ReportSumAddend addend) =>
        [.. Varyings.Select(u => u.Counter).Where(c => addend.Words.Contains(c.Name))];

    /// <summary>The RESET ON operand as written (§2023:13.18.54.3 SR8, data-name-3 "may be qualified and
    /// reference-modified"; it "shall be an operand of the CONTROL clause of the current report description").
    /// Null for RESET ON FINAL and for no RESET phrase.</summary>
    public ReportControlRef? ResetOperand { get; set; }
    public bool ResetFinal { get; set; }

    /// <summary>Where the RESET phrase stands, the position of a diagnostic about its operand; unset when none.</summary>
    public DiagnosticCursor ResetAt { get; set; }

    /// <summary>Whether the clause has the ROUNDED phrase (§2023:13.18.54.2's trailing <c>[ rounded-phrase ]</c>, §2023:14.7.4).
    /// §2023:13.18.54.4 GR4: "If the ROUNDED phrase is specified …, the content of the sum counter is computed
    /// according to the general rules for the COMPUTE statement with the ROUNDED phrase", the phrase governs the
    /// counter's delivery to the printable item, which is why §2023:13.18.54.3 SR3 admits it only with a COLUMN
    /// clause. No phrase ⇒ the transfer truncates (§2023:14.7.4.3 GR2).</summary>
    public bool HasRoundedPhrase { get; set; }

    /// <summary>The rounding mode the ROUNDED phrase selects (§2023:14.7.4.3), resolved in the procedure phase
    /// through the one <c>ArithmeticReceiverBinder.RoundingOf</c>.</summary>
    public WiseOwl.Cobol.Runtime.Values.Numeric.CobolRounding Rounding { get; set; } = WiseOwl.Cobol.Runtime.Values.Numeric.CobolRounding.Truncation;
    /// <summary>The resolved RESET control level; −1 = no RESET phrase (reset where printed, GR2).</summary>
    public int ResetLevel { get; set; } = -1;
    /// <summary>The group whose processing end resets the counter when no RESET phrase is given (GR2).</summary>
    public required ReportGroupModel PrintedIn { get; init; }

    /// <summary>The arithmetic the SUM clause is one operation of under ARITHMETIC IS STANDARD (§2002:8.8.1.3 "the SUM clause"):
    /// true when an addend has an operand of a native usage, so every addition into the counter is native arithmetic; false when none has;
    /// null when the arithmetic is not STANDARD. Decided once in the procedure phase (<c>ReportWriterBinder</c>), read by the emitter's addition.</summary>
    public bool? NativeArithmetic { get; set; }

    /// <summary>The SUM entry's full PRESENT WHEN chain (01 → entry). When any condition is false at a group
    /// presentation the counter is neither printed nor reset for that instance (ISO §2023:13.18.41.4 GR3g /
    /// §2023:13.18.54.4 GR10): the engine consults the AND of these per presentation.</summary>
    public List<ReportPresentWhen> PresentWhenClauses { get; } = [];
    public List<BoundCondition> PresentWhen { get; } = [];

    /// <summary>The VARYING counters a PRESENT WHEN condition of this entry's chain names, as the uses to declare when the
    /// chain is evaluated (§2023:13.18.64.3 SR2, a counter is referenced "within the current entry or a subordinate entry";
    /// §2023:13.18.38.4 GR11, with a VARYING clause "the action of these clauses may vary from one repetition to
    /// another"). Empty when no condition names a counter: the chain then reads the same at every repetition and the
    /// presence probe declares nothing.</summary>
    public IReadOnlyList<ReportVaryingUse> PresentCounters { get; set; } = [];

    /// <summary>GR10's other half: the OCCURS … DEPENDING presence tests of this occurrence (ISO §2023:13.18.38.4
    /// GR13), outermost repeating entry first. §2023:13.18.54.4 GR10: "If the entry is associated with an absent data item
    /// as a result of a PRESENT WHEN clause or an OCCURS clause with the DEPENDING phrase, the corresponding sum
    /// counter is not printed and is not reset to zero for the current instance of the report group." The PRESENT
    /// WHEN half is <see cref="PresentWhen"/>; an occurrence the DEPENDING count excludes is absent exactly as its
    /// printable item is (<see cref="ReportFieldModel.RepetitionGuards"/>), and the two are ANDed into the one
    /// presence slot the engine's reset reads.</summary>
    public List<ReportRepetitionGuard> RepetitionGuards { get; } = [];

    /// <summary>Always null: a SUM entry cannot carry a GROUP INDICATE clause (§2023:13.18.28.3 SR1).</summary>
    public ReportEntry? IndicatedBy { get; set; }
}
