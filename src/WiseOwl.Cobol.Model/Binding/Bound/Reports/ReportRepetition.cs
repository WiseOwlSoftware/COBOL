// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Reports;

/// <summary>One occurrence of a repeating entry that a report line or a printable item lies in: the "integer-2 distinct
/// report items" of ISO §2023:13.18.38.4 GR10 are told apart by it. The layout rules compare the items a description defines, not
/// the entries it writes, and this is what says which of them belong to consecutive repetitions (§2023:13.18.38.3 SR26).</summary>
/// <param name="Entry">The repeating entry as written, one for every replay of it.</param>
/// <param name="Spec">Its OCCURS clause, or the one a multiple LINE clause stands for.</param>
/// <param name="Ordinal">The zero-based occurrence.</param>
public sealed record ReportRepetition(ReportEntry Entry, ReportOccursSpec Spec, int Ordinal);
