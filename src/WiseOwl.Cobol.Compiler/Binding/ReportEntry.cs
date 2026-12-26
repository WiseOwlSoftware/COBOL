// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>⛔ ONE REPORT GROUP DESCRIPTION ENTRY AS WRITTEN (ISO §2023:13.15), one object for every replay of a repeating entry: what the
/// report's lines, fields, counters and item occurrences say they are placements of. It is an identity and the facts of the entry
/// that outlive its parse tree; a binder that still reads the clauses asks <see cref="ClauseSyntax.ReportEntries"/>.</summary>
public sealed class ReportEntry
{
    /// <summary>The entry's data-name (§2023:13.15.3 SR7's "entry-name"), or null for an unnamed one (FILLER).</summary>
    public string? Name { get; init; }

    /// <summary>The level-number; 0 when none could be read.</summary>
    public required int Level { get; init; }

    /// <summary>Where the entry stands: the position of a diagnostic about it.</summary>
    public required DiagnosticCursor At { get; init; }

    /// <summary>The names of the levels the entry is subordinate to, INNERMOST FIRST, ending at its 01 report group (a null for an
    /// unnamed level, as <see cref="ReportEntryFamily.Qualification"/> keeps them).</summary>
    public required IReadOnlyList<string?> Qualification { get; init; }

    /// <summary>Whether the entry contains a SUM clause, so its data-name names a sum counter (§2023:13.18.54.4 GR5).</summary>
    public required bool IsSumCounter { get; init; }

    /// <summary>The entry's report group description format, which decides the rule its data-name is held to.</summary>
    public required ReportEntryFormat Format { get; init; }

    /// <summary>⛔ THE DATA ITEM THE ENTRY'S DATA-NAME NAMES: for an entry containing a SUM clause, its sum counter's register
    /// (<see cref="ReportSumFamily.Register"/> — ISO §2023:13.18.54.4 GR5, "the data-name is the name of the sum counter, not the
    /// name of the associated printable item, if any"); for any other entry with a COLUMN clause, its printable item (a repeating
    /// entry's first placement stands for it); for an elementary entry with a PICTURE and no COLUMN clause, the unprintable item
    /// its PICTURE describes. A group entry has none. The one answer the symbol table describes an entry by and
    /// <see cref="ReportSourceFamily.Category"/> reads, recorded where the binder makes each item.</summary>
    public DataItem? Item { get; private set; }

    /// <summary>Record <paramref name="item"/> as what the entry describes (<see cref="Item"/>); the first record stands: a SUM entry's
    /// counter is recorded before its printable item, a repeating entry's first replay before the rest.</summary>
    internal void Describe(DataItem item) => Item ??= item;
}

/// <summary>The three formats of the report group description entry, numbered as ANSI X3.23-1985 numbers them (§1985:XIII.3.9.2),
/// each with its own rule for the entry's data-name (§1985:XIII.3.9.3): format 1, the level 1 entry of a report group, whose
/// data-name serves the uses SR5 lists; format 2, a group entry subordinate to it, whose data-name "may be used only to qualify a
/// sum counter reference" (SR7); format 3, an elementary entry, whose data-name "may be referenced only if the entry defines a sum
/// counter" (SR10d). The 2023 text states one rule for all three (§2023:13.15.3 SR7), so only a COBOL-85 message asks it
///.</summary>
public enum ReportEntryFormat
{
    /// <summary>Format 1: the level 1 entry that begins a report group.</summary>
    ReportGroup = 1,

    /// <summary>Format 2: a group entry below level 1.</summary>
    Group = 2,

    /// <summary>Format 3: an elementary entry.</summary>
    Elementary = 3,
}
