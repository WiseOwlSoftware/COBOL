// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Reports;

/// <summary>
/// ONE repetition's presence test for a repeating entry with the DEPENDING phrase (ISO §2023:13.18.38.4 GR13 with
/// §2023:13.18.63.4 GR22 — "The value of literal-1 is used for the content of the printable item whenever it is
/// printed, except that a GROUP INDICATE, PRESENT WHEN, or OCCURS clause with the DEPENDING phrase may suppress
/// the appearance of the item").
/// <para>GR13: data-name-1 "is evaluated just before the processing for the first LINE clause of the report
/// group. If the value of data-name-1 is not in the range integer-1 to (integer-2 - 1), the report group is
/// processed as though the OCCURS clause had been written without the TO and DEPENDING phrases" — i.e. all
/// integer-2 repetitions appear — "If the value of data-name-1 is in the range integer-1 to (integer-2 - 1), the
/// OCCURS clause has the same effect as an OCCURS clause with no TO or DEPENDING phrases and with an integer-2
/// equal to the current value of data-name-1" — i.e. that many appear. So repetition <paramref name="Ordinal"/>
/// is present exactly when <c>Ordinal &lt; (inRange ? data-name-1 : integer-2)</c>.</para>
/// <para>⛔ Suppression here is NOT absence for VALUE purposes: §2023:13.18.63.4 GR23's last sentence — "If any of the
/// printable items are suppressed as a result of a PRESENT WHEN clause or an OCCURS clause with a DEPENDING
/// phrase, VALUE operands are nevertheless assigned to them, even though they are not printed" — which the
/// bind-time replay satisfies by construction: every repetition is bound, only its PLACEMENT is guarded.</para>
/// </summary>
/// <param name="Spec">The repeating entry's OCCURS clause.</param>
/// <param name="Ordinal">This repetition's zero-based ordinal within that entry.</param>
public sealed record ReportRepetitionGuard(ReportOccursSpec Spec, int Ordinal);
