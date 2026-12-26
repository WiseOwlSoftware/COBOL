// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Reports;

/// <summary>
/// ⛔ ONE WRITTEN REPORT ENTRY THAT CARRIES A VALUE, AND THE GEOMETRY OF ITS REPETITION. ISO
/// §2023:13.18.54.4 GR6 gives the three kinds of entry a SUM clause's data-name-1 can name one value each — an entry that
/// contains a SUM clause is "the corresponding sum counter", and one that has a SOURCE or VALUE clause is "the operand
/// of the SOURCE or VALUE clause" — so the entry is the unit a rolled total is resolved against, whether it prints
/// (a COLUMN clause) or not (§2023:13.18.53.4 GR3: "the SOURCE clause causes no action, except where the entry is referred
/// to by means of a SUM clause").
/// <para>Its REPETITION geometry is the one a sum counter always had (<see cref="ReportSumFamily"/>):
/// §2023:13.15.4 GR3's three vehicles — an OCCURS clause, a multiple LINE clause (§2023:13.18.35.4 GR9) and a multiple COLUMN
/// clause (§2023:13.18.14.4 GR12) — are all OCCURS levels, so an entry's occurrences form a table of
/// <see cref="Extents"/>, outermost level first. §2023:13.18.54.4 GR8 maps an addend's occurrences onto a counter's by
/// those levels, which is why both kinds of entry carry them.</para>
/// </summary>
public closed class ReportEntryFamily
{
    /// <summary>The entry's data-name — for a SUM entry GR5's name of the counter, "not the name of the associated
    /// printable item, if any" — or null for an unnamed entry (such an entry can be named by no clause).</summary>
    public string? Name { get; init; }

    /// <summary>The report description the entry is written in.</summary>
    public required ReportModel Report { get; init; }

    /// <summary>The written entry (one of <see cref="ReportModel.WrittenEntries"/>) whose occurrences the family gathers.</summary>
    public required ReportEntry Entry { get; init; }

    /// <summary>The report group description (the 01-level entry and everything under it) the entry is part of —
    /// §2023:13.18.54.3 SR4 b)/c) ask whether data-name-1 and the subject share one, and SR4 f) asks its TYPE.</summary>
    public required ReportGroupModel Group { get; init; }

    /// <summary>The enclosing repeating entries' OCCURS clauses, outermost first (§2023:13.18.38 Format 3, or a multiple
    /// LINE clause's §2023:13.18.35.4 GR9 equivalent) — one table level each. They also answer what a table(ALL)
    /// argument asks of a level's CURRENT range: §2023:15.3, "If the ALL subscript is associated with a data item
    /// described with an OCCURS DEPENDING ON clause, the range of values is determined by the object of the OCCURS
    /// DEPENDING ON clause", read by §2023:13.18.38.4 GR13's own count (<see cref="Model.AllCount.ReportDepending"/>).</summary>
    public required IReadOnlyList<ReportOccursSpec> Repetitions { get; init; }

    /// <summary>The operand count of the entry's own multiple COLUMN clause — the innermost level — or 1 when the
    /// entry has no multiple COLUMN clause (§2023:13.18.14.3 SR10a keeps an OCCURS clause out of such an entry).</summary>
    public required int Columns { get; init; }

    /// <summary>The occurrence count of each level, outermost first: each of <see cref="Repetitions"/>' integer-2,
    /// then <see cref="Columns"/> when it is a level. Empty for a non-repeating entry: one occurrence. Derived, so the
    /// levels, a sum register's synthetic OCCURS chain and the occurrence arithmetic read one answer.</summary>
    public IReadOnlyList<int> Extents => _extents ??= LevelsOf(Repetitions, Columns);
    private IReadOnlyList<int>? _extents;

    /// <summary>⛔ THE ONE COUNT OF A REPORT ITEM'S LEVELS: the occurrence count of each, outermost first, for an entry within
    /// <paramref name="repetitions"/> (its own included) whose COLUMN clause has <paramref name="columns"/> operands. Its length is the number of subscripts a
    /// reference to the item writes (§2023:8.4.2.3.3 SR3) and the number §2023:13.18.38.3 SR10 limits (<see cref="SubscriptLimit"/>). A multiple LINE clause and a
    /// multiple COLUMN clause are levels: each is "functionally equivalent" to a clause with a single operand "together with a simple OCCURS clause"
    /// (§2023:13.18.35.4 GR9, §2023:13.18.14.4 GR12).</summary>
    public static IReadOnlyList<int> LevelsOf(IEnumerable<ReportOccursSpec> repetitions, int columns) =>
        [.. repetitions.Select(r => r.Max), .. columns > 1 ? [columns] : (int[])[]];

    /// <summary>How many occurrences the entry has — the product of <see cref="Extents"/> (1 for none).</summary>
    public int Count => Extents.Aggregate(1, (n, e) => n * e);

    /// <summary>⛔ THE ENTRY'S QUALIFICATION HIERARCHY: the data-names of the report group
    /// description entries it is subordinate to, INNERMOST FIRST and ending at the 01 report group, a null for an
    /// entry without a data-name (FILLER). ISO §2023:8.4.2.2.3 SR4 — "Each data-name-2 shall be the name associated with a
    /// level number to which the item being qualified is subordinate" — so an entry is qualifiable by every named
    /// level above it, and by its REPORT as the outermost container (§2023:8.4.2.2.2 Format 1's file-report-qualifier).
    /// Read by <c>QualifierChains.QualifierWalk</c>, the ONE qualifier walk a data item's own ancestors go through.</summary>
    public IReadOnlyList<string?> Qualification { get; init; } = [];

    /// <summary>The entry's occurrences, one per replay of it and per operand of its own multiple COLUMN clause, in
    /// binding order (which is NOT row-major order: the replay binds siblings between repetitions).</summary>
    public List<ReportItemOccurrence> Occurrences { get; } = [];

    /// <summary>The row-major linear coordinate of <paramref name="coordinates"/> (zero-based, one per
    /// <see cref="Extents"/> level, outermost first) — the order a subscript list is written in (§2023:8.4.2.3.3 SR3,
    /// "successively less inclusive dimensions"), and the arithmetic the engine's <c>SumCounters.SumOccurrence</c>
    /// does for a run-time subscript.</summary>
    public int Linear(IReadOnlyList<int> coordinates)
    {
        int linear = 0;
        for (int k = 0; k < Extents.Count; k++) linear = linear * Extents[k] + coordinates[k];
        return linear;
    }

    /// <summary>The inverse of <see cref="Linear"/>: the zero-based coordinates of occurrence <paramref name="linear"/>.</summary>
    public int[] CoordinatesOf(int linear)
    {
        var coordinates = new int[Extents.Count];
        for (int k = Extents.Count - 1; k >= 0; k--)
        {
            coordinates[k] = linear % Extents[k];
            linear /= Extents[k];
        }
        return coordinates;
    }
}
