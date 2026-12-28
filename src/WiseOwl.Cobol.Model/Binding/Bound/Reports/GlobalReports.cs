// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Reports;

/// <summary>The GLOBAL reports <paramref name="reports"/> of one program and, through <paramref name="outer"/>, those of the nearest program round it that has any. What it answers over all of them it works
/// out once, for every program contained in this one.</summary>
internal sealed class GlobalReports(IReadOnlyList<ReportModel> reports, GlobalReports? outer)
{
    private ImmutableDictionary<FileModel, IReadOnlyList<ReportModel>>? _byFile;
    private ImmutableDictionary<DataItem, IReadOnlyList<DataItem>>? _controls;
    private bool? _evaluates;

    internal IReadOnlyList<ReportModel> Reports => reports;
    internal GlobalReports? Outer => outer;

    /// <summary>The reports written on <paramref name="file"/>, the nearest program's first.</summary>
    internal IReadOnlyList<ReportModel> WrittenOn(FileModel file) => ByFile.GetValueOrDefault(file, []);

    private ImmutableDictionary<FileModel, IReadOnlyList<ReportModel>> ByFile
    {
        get
        {
            if (_byFile is not null) return _byFile;
            var byFile = (outer?.ByFile ?? ImmutableDictionary.Create<FileModel, IReadOnlyList<ReportModel>>(ReferenceEqualityComparer.Instance)).ToBuilder();
            foreach (var tier in reports.Where(static r => r.File is not null).GroupBy(static r => r.File!, ReferenceEqualityComparer.Instance))
                byFile[(FileModel)tier.Key!] = byFile.TryGetValue((FileModel)tier.Key!, out var farther) ? [.. tier, .. farther] : [.. tier];
            return _byFile = byFile.ToImmutable();
        }
    }

    /// <summary>The control data items of the reports that lie in the storage area <paramref name="area"/> (<see cref="StorageExtent.AreaOf"/>), the nearest program's first.</summary>
    internal IReadOnlyList<DataItem> ControlsIn(DataItem area) => Controls.GetValueOrDefault(area, []);

    /// <summary>The control data items by storage area.</summary>
    internal ImmutableDictionary<DataItem, IReadOnlyList<DataItem>> Controls => _controls ??= ReportScope.ControlsByArea(reports, outer?.Controls);

    /// <summary>Whether an operand of any of the reports is evaluated in steps, asked when the containing programs' procedure divisions are bound.</summary>
    internal bool AnyEvaluatesOperandSteps => _evaluates ??= reports.Any(static r => r.EvaluatesOperandSteps) || outer?.AnyEvaluatesOperandSteps == true;
}
