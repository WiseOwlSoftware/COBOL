// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>Where a name is written when it is written in a REPORT SECTION clause: the report description the clause belongs to
/// (<see cref="Report"/>, null in the procedure division and everywhere else) and the VARYING counters of the entry being bound
/// (<see cref="Varyings"/>, null outside a report entry's clause). The two scope the report-section names: a SOURCE operand's
/// sum counters are those "defined in the current report" (ISO §2023:13.18.53.3 SR4), and a VARYING counter "may be referenced
/// only within the current entry or a subordinate entry" (§2023:13.18.64.3 SR2). The caller states it, as a procedure-name's
/// caller states its <see cref="ProcedureSite"/>: the cursor is the report clause binder's, not the table's.</summary>
internal readonly record struct ReportSite(ReportModel? Report, IReadOnlyList<VaryingCounterModel>? Varyings);
