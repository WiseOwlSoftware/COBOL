// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Reports;

/// <summary>One PRINTABLE item (an entry with a COLUMN clause, ISO §2023:13.18.14): its column operands (one per
/// repetition — a multiple COLUMN clause is a repeating entry, §2023:13.15.4 GR3), the synthetic
/// <see cref="DataItem"/> carrying its PICTURE/JUSTIFIED/BLANK WHEN ZERO, its value-source OPERAND LIST, the
/// GROUP INDICATE flag (§2023:13.18.28), its field-local PRESENT WHEN chain (the conditions BELOW the line entry —
/// the line's own chain already gates the whole line), and the entry's VARYING counters (§2023:13.18.64).</summary>
public sealed class ReportFieldModel : IReportPresence
{
    public required IReadOnlyList<ReportColumnSpec> Columns { get; init; }
    public required DataItem PrintItem { get; init; }

    /// <summary>The WRITTEN report group description entry this field is a placement of — one entry for every
    /// replay of a repeating entry. The arrangement rules of the line (§2023:13.18.14.3 SR7, SR8) are about entries as
    /// written, so they report once per pair of entries and skip two placements of the same one.</summary>
    public required ReportEntry Entry { get; init; }

    /// <summary>The occurrence of each repeating entry around this field, its own entry's included, outermost first
    /// (<see cref="ReportRepetition"/>); the operands of a multiple COLUMN clause are <see cref="Columns"/>.</summary>
    public IReadOnlyList<ReportRepetition> Repetitions { get; init; } = [];

    /// <summary>⛔ THE VALUE / SOURCE OPERAND LIST — ONE ENTRY PER WRITTEN OPERAND, NEVER A SCALAR.
    /// ISO §2023:13.18.63.2 format 4 is <c>{ literal-1 } …</c> and §2023:13.18.53.2 is
    /// <c>{ identifier-1 / arithmetic-expression-1 } …</c>: BOTH clauses take an operand LIST, and the standard
    /// then writes the same two rules twice — §2023:13.18.63.3 SR35 / §2023:13.18.53.3 SR6 (a multi-operand clause
    /// requires a repeating entry and an operand count that matches its repetitions) and §2023:13.18.63.4 GR23 /
    /// §2023:13.18.53.4 GR4 ("successive operands are assigned to successive repeating printable items, horizontally
    /// and then vertically, as applicable, in that hierarchy. If no further operands remain, assignment begins
    /// again from the first operand"). A single-operand clause is a one-element list, so the cycling rule below
    /// is the ONE reader for both shapes and the model cannot answer "which operand prints in repetition n"
    /// two different ways.</summary>
    public required IReadOnlyList<ReportFieldSource> Sources { get; init; }

    /// <summary>This item's own entry when it carries a GROUP INDICATE clause — ISO §2023:13.18.28.4 GR1: "the same effect as a PRESENT
    /// WHEN clause" whose condition is the report engine's per-detail-group state (<see cref="IReportPresence.IndicatedBy"/>).</summary>
    public ReportEntry? IndicatedBy { get; set; }

    /// <summary>The operand that supplies repetition <paramref name="rep"/> (0-based) — ISO §2023:13.18.63.4 GR23 /
    /// §2023:13.18.53.4 GR4: successive operands to successive repeating printable items, wrapping to the first when
    /// no further operands remain. GR23's last sentence ("If any of the printable items are suppressed … VALUE
    /// operands are nevertheless assigned to them") is honoured BY CONSTRUCTION: the index is the repetition
    /// ORDINAL, never a count of the items actually placed, so a PRESENT WHEN that suppresses the entry cannot
    /// shift the assignment.</summary>
    public ReportFieldSource SourceAt(int rep) => Sources[rep % Sources.Count];

    /// <summary>PRESENT WHEN conditions strictly below the line entry, down to this entry (§2023:13.18.41.4 GR2b).</summary>
    public List<ReportPresentWhen> PresentWhenClauses { get; } = [];
    public List<BoundCondition> PresentWhen { get; } = [];

    /// <summary>The VARYING counters a PRESENT WHEN condition of this entry's chain names, as the uses to declare when the
    /// chain is evaluated (§2023:13.18.64.3 SR2 — a counter is referenced "within the current entry or a subordinate entry";
    /// §2023:13.18.38.4 GR11 — with a VARYING clause "the action of these clauses may vary from one repetition to
    /// another"). Empty when no condition names a counter: the chain then reads the same at every repetition and the
    /// presence probe declares nothing.</summary>
    public IReadOnlyList<ReportVaryingUse> PresentCounters { get; set; } = [];

    /// <summary>The VARYING counters in scope at this field (§2023:13.18.64.3 SR2) — those of its own entry and of every
    /// entry above it, outermost first, each with the occurrence of its declaring entry the field lies in. Empty
    /// outside any VARYING entry.</summary>
    public List<ReportVaryingUse> Varyings { get; } = [];

    /// <summary>The OCCURS … DEPENDING presence tests this placement inherits, outermost repeating entry first
    /// (ISO §2023:13.18.38.4 GR13 / §2023:13.18.63.4 GR22) — empty unless the item lies inside a repeating entry with the
    /// DEPENDING phrase. A nested repetition contributes one guard per enclosing level; all shall hold.</summary>
    public List<ReportRepetitionGuard> RepetitionGuards { get; } = [];

    /// <summary>
    /// How many PLACEMENTS of this entry precede this field's first one — the ordinal of its first repeating
    /// printable item, so placement <c>j</c> of this field is repetition <c>RepetitionOrdinal + j</c> of the
    /// entry. An entry repeats through a multiple COLUMN clause (the operands of ONE field) and/or through an
    /// OCCURS clause (§2023:13.18.38 Format 3 — a REPLAY producing one field per repetition), and the two compose, so
    /// the ordinal has to be counted per entry rather than read off either vehicle.
    /// <para>It is what ISO §2023:13.18.64.4 GR3 counts ("For the first occurrence, the value of
    /// arithmetic-expression-1 is moved to data-name-1 … For the second and subsequent occurrences, the value of
    /// arithmetic-expression-2 is added"), and what §2023:13.18.63.4 GR23 counts when a VALUE clause has more than one
    /// operand ("successive operands are assigned to successive repeating printable items").</para>
    /// </summary>
    public int RepetitionOrdinal { get; init; }
}
