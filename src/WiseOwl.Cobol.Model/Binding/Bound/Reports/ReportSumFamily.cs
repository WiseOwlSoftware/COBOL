// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Reports;

/// <summary>
/// One sum entry's counters, and they are a TABLE. ISO §2023:13.18.54.4 GR1 gives "each entry
/// containing a SUM clause" an independent sum counter, and when that entry is a repeating entry the counter
/// repeats with it: GR8 a) adds each occurrence of a repeating addend "into the corresponding occurrence of the sum
/// counter", and GR10 suppresses the print and the reset of "the corresponding sum counter" of an absent
/// occurrence. The repetition vehicles are §2023:13.15.4 GR3's three, an OCCURS clause (§2023:13.18.38 Format 3), a multiple
/// LINE clause (§2023:13.18.35.4 GR9: "functionally equivalent to … a simple OCCURS clause") and a multiple COLUMN clause
/// (§2023:13.18.14.4 GR12: the same sentence), and every one of them is an OCCURS level, so the counter's occurrences
/// form a table of <see cref="ReportEntryFamily.Extents"/>, one level per enclosing repetition, outermost first, plus, innermost,
/// the entry's own multiple COLUMN clause.
/// <para>So a procedure division reference subscripts it like any table element (§2023:8.4.2.3.3 SR3, one subscript
/// per OCCURS level; SR5, "Each table element reference shall be subscripted"), which is why the family's
/// <see cref="Register"/> carries a synthetic ancestor chain with one <see cref="DataItem.Occurs"/> per extent: the
/// ordinary arity screen, <see cref="DataItem.SubscriptLevels"/> and the table(ALL) argument read it unchanged.
/// A single shared register would give a multiple COLUMN entry's printable items one counter between them and
/// leave a subscripted reference with nothing to select.</para>
/// <para>The counter ids of a family are one contiguous block, row-major over <see cref="ReportEntryFamily.Extents"/>, reserved when
/// the family is first seen: an occurrence's id is <see cref="BaseId"/> + its linear coordinate. Contiguity is
/// what lets a run-time subscript select the counter by arithmetic: the replay binds sibling entries between the
/// repetitions (A0 B0 A1 B1), so the ids could not be contiguous in binding order.</para>
/// </summary>
public sealed class ReportSumFamily : ReportEntryFamily
{
    /// <summary>The id of occurrence (1, 1, …): the first counter of this family's block.</summary>
    public required int BaseId { get; init; }

    /// <summary>The implicitly defined data item the counter is (ISO §2023:13.18.54.4 GR1, "a conceptual data item
    /// that behaves as a data item of the category numeric"), carrying the GR1 profile
    /// (<see cref="PicInfo.SumCounterItem"/>) and, for a repeating entry, the synthetic OCCURS chain of
    /// <see cref="ReportEntryFamily.Extents"/>. It is engine state, not storage: kept off the symbol table's data-names and the forest roots, and
    /// reachable only through the symbol table's sum counters (<c>SymbolTable.IdentifySumCounter</c>), the resolver
    /// hook that builds a
    /// <see cref="Model.ReportSumCounterPlace"/> (the CAPACITY-register pattern). Every occurrence shares it: they
    /// are occurrences of one description.</summary>
    public required DataItem Register { get; init; }

    /// <summary>The counter's scale: the fractional digit count GR1 derives from the entry's PICTURE.</summary>
    public int Scale { get; init; }

    /// <summary>The COBOL-2002 PICTURE-shape introduction gate (a <c>Constructs.*</c> id) this counter's PICTURE
    /// carries: a floating-point numeric-edited (symbol E) or national-edited picture, from the one
    /// <c>PicInfo.ConstructId</c>. The SUM-counter scale-derivation <c>Analyze</c> (GR1) is a
    /// distinct call off <c>ConformanceForest</c>, so this carries its gate to the post-bind
    /// <c>VersionConformancePass</c> GateData report-Sums walk (without it the COBOL0900 below 2002 would be dropped on
    /// this path). Null when the picture is version-invariant (the normal numeric case).</summary>
    public string? SkeletonGate { get; init; }
    /// <summary>The exact where-string the SUM-counter <c>Analyze</c> used (<c>RD '…' SUM counter '…'</c>): replayed
    /// verbatim by GateData when <see cref="SkeletonGate"/> fires, so the COBOL0900 message names the counter as that
    /// analysis does.</summary>
    public string SkeletonWhere { get; init; } = "";

    /// <summary>The id of the occurrence at <paramref name="coordinates"/> (zero-based, outermost first, one per
    /// <see cref="ReportEntryFamily.Extents"/> level): <see cref="BaseId"/> + the row-major linear coordinate, the same order a
    /// subscript list is written in (§2023:8.4.2.3.3 SR3, "successively less inclusive dimensions"), and the same
    /// arithmetic the engine's <c>SumCounters.SumOccurrence</c> does for a run-time subscript.</summary>
    public int IdAt(IReadOnlyList<int> coordinates) => BaseId + Linear(coordinates);
}
