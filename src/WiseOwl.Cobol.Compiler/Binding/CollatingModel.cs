// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// The PAIR of collating sequences one SORT/MERGE statement resolves (ISO §2023:14.9.40.4 GR5 / §2023:14.9.24.4 GR5 — the two
/// are "each separately determined", in this order of precedence: a) the statement's COLLATING SEQUENCE phrase,
/// alphabet-name-1 for keys of class alphabetic and alphanumeric and alphabet-name-2 for keys of class national;
/// b) the program collating sequences). Either half is null for the native order of its class, and the two are
/// independent — a statement may name one, both or neither.
/// </summary>
/// <param name="Alphanumeric">The GR5-resolved sequence for keys of class alphabetic and alphanumeric (and for
/// ordinary group keys, §2023:8.8.4.2.1 — "an alphanumeric group item shall be treated as an elementary alphanumeric
/// data item").</param>
/// <param name="National">The GR5-resolved sequence for keys of class national.</param>
public sealed record SortCollation(AlphabetDef? Alphanumeric, AlphabetDef? National)
{
    /// <summary>Both halves native — no carrier is emitted for either.</summary>
    public static SortCollation Native { get; } = new(null, null);
}

/// <summary>
/// One per-runtime-module carrier for a collating sequence a THROUGH range's <c>IN alphabet-name-1</c> phrase names
/// (ISO §2023:14.7.8 GR2). It is made by <c>SpecialNamesBinder.TryResolveRangeAlphabet</c> when the phrase resolves, and
/// the range's node carries its identity (<see cref="Id"/>: <c>BoundRangeMembership.Collation</c>,
/// <c>Condition88.Collation</c>); its field is declared by <c>ObjectComputerEmit</c> in the type of the unit that
/// made it, and a contained program that renders the node reaches it through that type (<c>Lowering.Emit.RangeCollationFields</c>;
/// docs/rearchitecture/DESIGN-listing.md section 6.7.1, "Step 6b, slice 4": the renderer does not look the alphabet-NAME up in a
/// table of its own, a lookup by name outside the symbol table).
/// </summary>
/// <param name="Id">The identity the range's node carries; its name is alphabet-name-1 as first written.</param>
/// <param name="Table">The non-identity collating table, or null for the LOCALE arm / an identity alphabet.</param>
/// <param name="Locale">The LOCALE arm, or null for a table / an identity alphabet.</param>
/// <param name="National">True when the alphabet is an <c>ALPHABET … FOR NATIONAL</c> one — it becomes a
/// <c>NationalCollation</c> rather than an <c>AlphanumericCollation</c>.</param>
public sealed record RangeCollationCarrier(RangeCollationId Id, CollatingTable? Table,
    LocaleCollatingSpec? Locale, bool National)
{
    /// <summary>True when THIS carrier owns its field's declaration (<see cref="RangeCollationSequence.Own"/>). False for an identity
    /// alphabet (no field) and for one that IS the program collating sequence, whose field is already declared: the carrier still
    /// exists so the range's node names the sequence its phrase chose.</summary>
    public bool Declare => Id.Sequence is RangeCollationSequence.Own;
}
