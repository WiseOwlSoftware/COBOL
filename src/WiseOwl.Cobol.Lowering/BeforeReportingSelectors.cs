// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;

namespace WiseOwl.Cobol.Lowering;

/// <summary>The USE BEFORE REPORTING selectors (ISO §2023:14.9.49.4 GR4, GR8) of the source element being emitted, which its GENERATE and TERMINATE statements pass the report engine: a report has one when a
/// qualifying declarative names a group of it, GR4 a) one of the element's own <paramref name="own"/>, or b) "a qualifying declarative with the GLOBAL attribute in the next inclusive directly containing
/// source element", repeated outward, one of <paramref name="containers"/>. Only a program that can name the report can declare one for its groups (§2023:13.18.27.4 GR2).</summary>
internal sealed class BeforeReportingSelectors(IReadOnlyList<BoundDeclarative> own, ContainerOffers? containers)
{
    private readonly HashSet<ReportModel> _own = new(OwnOf(own), ReferenceEqualityComparer.Instance);
    private readonly List<ReportModel> _named = [];
    private readonly HashSet<ReportModel> _isNamed = new(ReferenceEqualityComparer.Instance);

    /// <summary>The selectors of an element with no declaratives in reach.</summary>
    internal static BeforeReportingSelectors None => new([], null);

    /// <summary>The reports the element's own declaratives name a group of, in the order of the declaratives.</summary>
    internal IEnumerable<ReportModel> OwnReports => OwnOf(own).Distinct();

    /// <summary>The reports whose selector the element's statements named (<see cref="Name"/>).</summary>
    internal IReadOnlyList<ReportModel> Named => _named;

    /// <summary>The nearest containing program with a GLOBAL declarative for a group of <paramref name="report"/>, or null.</summary>
    internal BoundUnit? NearestContainer(ReportModel report) => containers?.BeforeReporting.GetValueOrDefault(report);

    /// <summary>Whether a statement on <paramref name="report"/> passes a selector.</summary>
    internal bool Has(ReportModel report) => _own.Contains(report) || NearestContainer(report) is not null;

    /// <summary>A statement on <paramref name="report"/> passes its selector, when it has one: whether it has.</summary>
    internal bool Name(ReportModel report)
    {
        if (!Has(report)) return false;
        if (_isNamed.Add(report)) _named.Add(report);
        return true;
    }

    private static IEnumerable<ReportModel> OwnOf(IEnumerable<BoundDeclarative> declaratives) => declaratives.Select(static d => d.ReportGroup?.Report).OfType<ReportModel>();
}
