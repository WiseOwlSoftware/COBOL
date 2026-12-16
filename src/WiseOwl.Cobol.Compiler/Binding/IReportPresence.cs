// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// What gates an occurrence of a report entry when its group is presented: the PRESENT WHEN chain (§2023:13.18.41.4 GR2b), the VARYING counters
/// that chain needs declared when it is evaluated, and the §2023:13.18.38.4 GR13 guards of the enclosing repeating entries. A line
/// (<see cref="ReportLineModel"/>), a SUM counter (<see cref="ReportSumModel"/>), a printable field (<see cref="ReportFieldModel"/>) and a
/// rolled-total occurrence (<see cref="ReportItemOccurrence"/>) carry one; the walk's <c>ReportGroupBuild.Present</c> is its one writer.
/// </summary>
public interface IReportPresence
{
    /// <summary>The PRESENT WHEN conditions, outermost first, AND-composed.</summary>
    List<CobolParserCore.ConditionContext> PresentWhenCtxs { get; }
    /// <summary>The VARYING uses the chain needs declared when it is evaluated (none when it names no counter).</summary>
    IReadOnlyList<ReportVaryingUse> PresentCounters { get; set; }
    /// <summary>The DEPENDING guards of the enclosing repeating entries, outermost first.</summary>
    List<ReportRepetitionGuard> RepetitionGuards { get; }
}
