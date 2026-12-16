// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>The SHAPE of a data-description clause-placement rule — what §2023:13.16.3 and the clauses' own syntax
/// rules restrict about WHERE a clause may be written, independent of what the clause means.</summary>
internal enum ClausePlacementKind
{
    /// <summary>Only on an entry with no subordinate entries (§2023:8.5.1.3.1's "not further subdivided"). Decidable
    /// only over the finished forest — the subordinates are not parsed when the entry binds.</summary>
    ElementaryOnly,
    /// <summary>Only at the level-numbers <see cref="ClausePlacementRule.ResidenceLevels"/> admits (level 1 when
    /// the row names none), and only in the sections <see cref="ClausePlacementRule.Sections"/> names — one rule
    /// because every such sentence in the standard states both halves together.</summary>
    Residence,
    /// <summary>Only with the data-name format of the entry-name clause (never FILLER, never omitted).</summary>
    DataNameRequired,
    /// <summary>Never in an entry whose level-number is one of <see cref="ClausePlacementRule.Levels"/> — the
    /// "shall not be specified in a data description entry that has a level-number of …" shape.</summary>
    NotAtLevel,
    /// <summary>Never in the same entry as any clause of <see cref="ClausePlacementRule.Excluded"/>.</summary>
    NotWith,
}
