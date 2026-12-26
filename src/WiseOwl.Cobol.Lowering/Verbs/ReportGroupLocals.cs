// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>The local each report group's construction is held in while the engines of a unit are built, by report and group ordinal: a SUM counter registers with the group that prints it,
/// and a rolled total with the group that contains its addend, in its own report or another's (ISO §2023:13.18.54.4 GR7, SR4 g)).</summary>
internal sealed class ReportGroupLocals(EmitBuilder builder)
{
    private readonly Dictionary<(int Report, int Group), Local> _groups = [];

    /// <summary>The construction of group <paramref name="group"/> of <paramref name="report"/> is held in <paramref name="local"/>.</summary>
    public void Add(ReportModel report, int group, Local local) => _groups[(report.CsIndex, group)] = local;

    /// <summary>The construction of group <paramref name="group"/> of <paramref name="report"/>.</summary>
    public EmitExpr Of(ReportModel report, int group) =>
        _groups.TryGetValue((report.CsIndex, group), out var local) ? builder.Load(builder.LocalAt(local))
        : throw new InvalidOperationException($"report {report.Name}: group {group} is named by a SUM registration before (or without) its construction — the report has no file, which bind refused (§2023:13.18.46)");
}
