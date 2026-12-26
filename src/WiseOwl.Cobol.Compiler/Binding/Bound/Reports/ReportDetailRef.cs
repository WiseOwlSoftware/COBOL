// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Reports;

/// <summary>An <c>UPON data-name-2</c> operand as written (ISO §2023:13.18.54.3 SR7: "Data-name-2 shall be the name
/// of a detail. It may be qualified only by a report-name"). The qualifier is a REPORT-name — §2023:8.4.2.2.2
/// Format 1's file-report-qualifier, the same one <c>GENERATE data-name OF report-name</c> writes — so the
/// operand resolves through the ONE report-group funnel, <see cref="ReportGroupResolution"/>, never by a bare
/// name scan. <see cref="Detail"/> is null until that resolution succeeds; a rejected operand stays null and
/// contributes no run-time filter entry.</summary>
public sealed record ReportDetailRef
{
    public ReportGroupModel? Detail { get; set; }

    /// <summary>Where the operand stands: the position of a refusal of it.</summary>
    public required DiagnosticCursor At { get; init; }

    /// <summary>The operand as written — the form every diagnostic about it quotes, read through the one decomposition of a written
    /// report-group reference (<see cref="ReportGroupResolution.Written"/>) that the lookup reads, so the quote and the candidates
    /// cannot disagree about the head or the qualifier.</summary>
    public required string Written { get; init; }

    /// <summary>The report description the resolved <see cref="Detail"/> belongs to — the RD of the SUM entry itself
    /// for an unqualified operand, ANOTHER report's when SR7's report-name qualifier says so (§2023:13.18.54.4 GR7c.2):
    /// the GENERATE that adds is then executed against that report's engine).</summary>
    public ReportModel? Owner { get; set; }

    /// <inheritdoc/>
    public override string ToString() => Written;
}
