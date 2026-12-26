// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>One Format 2 (table) VALUE phrase (ISO §2023:13.18.63.2, COBOL-2002): a literal list keyed to an occurrence
/// range. <see cref="Literals"/> is the RAW operand text (decoded at emit — the Format-1 currency); <see cref="From"/>
/// is subscript-1 (one integer per OCCURS dimension, SR20); <see cref="To"/> is the optional subscript-2 (SR21), null
/// for the no-TO form (GR14 = fill to the table maximum). <see cref="Ordinal"/> is the source order (GR15 last-FROM
/// wins on an overlap). <see cref="FromWritten"/> / <see cref="ToWritten"/> are the subscripts AS WRITTEN, one per
/// entry of <see cref="From"/> / <see cref="To"/>: a subscript beyond the host range is carried SATURATED in the
/// integer list (still out of every table's range), and a diagnostic quotes the written text, never
/// the saturated number.</summary>
public sealed record TableValueSpec(
    IReadOnlyList<string> Literals, IReadOnlyList<int> From, IReadOnlyList<int>? To, int Ordinal,
    IReadOnlyList<string> FromWritten, IReadOnlyList<string>? ToWritten)
{
    /// <summary>The FROM subscripts as the source wrote them, space-separated.</summary>
    public string FromText => string.Join(" ", FromWritten);

    /// <summary>The TO subscripts as the source wrote them, space-separated; empty for the no-TO form.</summary>
    public string ToText => ToWritten is { } t ? string.Join(" ", t) : "";
}
