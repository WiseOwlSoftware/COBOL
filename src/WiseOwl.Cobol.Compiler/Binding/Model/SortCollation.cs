// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Model;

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
