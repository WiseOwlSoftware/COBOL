// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Reports;

/// <summary>The runtime's names for the model's report kinds, which the emitter writes by name
/// (<c>ReportWriterEmitter</c>: <c>ReportGroupKind.{kind}</c>, <c>ReportLineKind.{kind}</c>), for the one line placement the
/// binder's screens share with the engine (<see cref="WiseOwl.Cobol.Runtime.IO.ReportLinePlacement"/>).</summary>
internal static class ReportKindsOfRuntime
{
    public static WiseOwl.Cobol.Runtime.IO.ReportGroupKind ToRuntime(this ReportGroupKindModel kind) => kind switch
    {
        ReportGroupKindModel.ReportHeading => WiseOwl.Cobol.Runtime.IO.ReportGroupKind.ReportHeading,
        ReportGroupKindModel.PageHeading => WiseOwl.Cobol.Runtime.IO.ReportGroupKind.PageHeading,
        ReportGroupKindModel.ControlHeading => WiseOwl.Cobol.Runtime.IO.ReportGroupKind.ControlHeading,
        ReportGroupKindModel.Detail => WiseOwl.Cobol.Runtime.IO.ReportGroupKind.Detail,
        ReportGroupKindModel.ControlFooting => WiseOwl.Cobol.Runtime.IO.ReportGroupKind.ControlFooting,
        ReportGroupKindModel.PageFooting => WiseOwl.Cobol.Runtime.IO.ReportGroupKind.PageFooting,
        ReportGroupKindModel.ReportFooting => WiseOwl.Cobol.Runtime.IO.ReportGroupKind.ReportFooting,
        _ => throw new ArgumentOutOfRangeException(nameof(kind), kind, "a report group kind the runtime does not name"),
    };

    public static WiseOwl.Cobol.Runtime.IO.ReportLineKind ToRuntime(this ReportLineKindModel kind) => kind switch
    {
        ReportLineKindModel.Absolute => WiseOwl.Cobol.Runtime.IO.ReportLineKind.Absolute,
        ReportLineKindModel.Relative => WiseOwl.Cobol.Runtime.IO.ReportLineKind.Relative,
        ReportLineKindModel.Step => WiseOwl.Cobol.Runtime.IO.ReportLineKind.Step,
        _ => throw new ArgumentOutOfRangeException(nameof(kind), kind, "a report line kind the runtime does not name"),
    };
}
