// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Reports;

/// <summary>One report group description (ISO §2023:13.15): its 01-level name (a detail's GENERATE handle,
/// §2023:14.9.16.3 SR1), TYPE, CH/CF control association, and the LINE-built report lines.</summary>
public sealed class ReportGroupModel
{
    public string? Name { get; set; }
    public ReportGroupKindModel Kind { get; set; } = ReportGroupKindModel.Detail;

    /// <summary>The report the group belongs to.</summary>
    public required ReportModel Report { get; init; }

    /// <summary>The level 1 entry that opened the group, where a diagnostic about the group as a whole stands
    /// (§2023:13.18.57.3 SR13-SR15, <c>ScreenReportGroupCensus</c>).</summary>
    public required ReportEntry Entry { get; init; }

    /// <summary>The CH/CF control operand as written (§2023:13.18.57.3 SR10, qualifiable and reference-modifiable);
    /// null when omitted (legal only with a one-operand CONTROL clause, SR11), for FINAL, or for a non-control
    /// group.</summary>
    public ReportControlRef? ControlOperand { get; set; }
    public bool ControlFinal { get; set; }

    /// <summary>A control heading written with the OR PAGE phrase (§2023:13.18.57.2): it is printed "in addition after each
    /// page advance, following any page heading" (§2023:13.18.57.4 GR6c), the engine's <c>ReportGroup.OrPage</c>.</summary>
    public bool OrPage { get; set; }

    /// <summary>The resolved control level (the index into <see cref="ReportModel.Controls"/>); −1 until
    /// resolved / for non-control groups.</summary>
    public int ControlLevel { get; set; } = -1;

    public List<ReportLineModel> Lines { get; } = [];

    /// <summary>The bound NEXT GROUP clause: the runtime's own record, which the emitter writes verbatim, so the
    /// engine and the model cannot disagree about its shape (ISO §2023:13.18.37.2).</summary>
    public WiseOwl.Cobol.Runtime.IO.ReportNextGroup? NextGroup { get; set; }
}
