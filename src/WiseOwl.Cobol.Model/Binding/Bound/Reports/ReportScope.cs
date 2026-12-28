// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Reports;

/// <summary>
/// The report description entries one source element can name, and what a reference to them asks: the facts
/// <c>ReportSectionBinder</c> produces, read by every later phase, the post-build resolvers, the procedure
/// division's name resolution, the storage passes and the emitters. <c>ReportSectionBinder</c> is the only writer
/// (through <c>SymbolTable</c>, which keys the report-names, the sum counters and the report entries: every lookup of a
/// written name among them is the table's); a reader holds
/// this and cannot reach the binder's screens.
/// </summary>
public sealed class ReportScope(Containment? containment = null)
{
    private readonly Containment _containment = containment ?? new();

    /// <summary>The program unit's report description entries, in source order (ISO §2023:13.8 REPORT SECTION).
    /// (Read-only view)</summary>
    public IReadOnlyList<ReportModel> Declared => _declared;
    private readonly List<ReportModel> _declared = [];

    /// <summary>The reports a procedure division reference can NAME: this unit's own report description
    /// entries, then the GLOBAL ones of its containers, nearest container first (ISO §2023:13.18.27.4 GR1/GR2).
    /// Every NAME resolution (a report-name, a report group, a sum counter, a LINE-/PAGE-COUNTER
    /// qualifier, a USE BEFORE REPORTING operand) reads this set of reports, through the symbol table; <see cref="Declared"/> stays the list of reports
    /// this unit declares: the ones it constructs, owns the storage of, and validates. A container's report is
    /// never re-declared here: the entry is the container's own <see cref="ReportModel"/>, reached at run time
    /// through the <c>__outer</c> chain <see cref="Depth"/> measures.</summary>
    public IEnumerable<ReportModel> Visible
    {
        get
        {
            foreach (var report in _declared) yield return report;
            for (var tier = Inherited; tier is not null; tier = tier.Outer)
                foreach (var report in tier.Reports) yield return report;
        }
    }

    /// <summary>Whether <see cref="Visible"/> holds any report.</summary>
    public bool Any => _declared.Count != 0 || Inherited is not null;

    /// <summary>The GLOBAL reports of the nearest containing program that has any, and through it those of the farther ones; null when no container has one.</summary>
    internal GlobalReports? Inherited { get; private set; }

    /// <summary>What this element's own GLOBAL reports and its containers' are to the programs it contains.</summary>
    private GlobalReports? _offered;
    private bool _offers;

    /// <summary>The reports a contained program inherits from this element and its containers, once the report section is bound. One object for all the programs this element contains.</summary>
    internal GlobalReports? Offer()
    {
        if (_offers) return _offered;
        _offers = true;
        List<ReportModel> global = [.. _declared.Where(static r => r.IsGlobal)];
        return _offered = global.Count == 0 ? Inherited : new GlobalReports(global, Inherited);
    }

    /// <summary>The GLOBAL reports of the containing programs become visible here (ISO §2023:13.18.27.4 GR1/GR2). Whether a report-name is hidden (§2023:8.4.6.2) is the symbol table's question, asked
    /// when the name is referenced.</summary>
    internal void ContainedIn(ReportScope container) => Inherited = container.Offer();

    /// <summary>The reports of <see cref="Visible"/> that the nearest source element with any declares (§2023:8.4.6.2.1 GR3): what an unqualified LINE-COUNTER or PAGE-COUNTER counts.</summary>
    internal IReadOnlyList<ReportModel> Nearest => _declared.Count != 0 ? _declared : Inherited?.Reports ?? [];

    /// <summary>The reports of <see cref="Visible"/> written on <paramref name="file"/>.</summary>
    public IReadOnlyList<ReportModel> WrittenOn(FileModel file)
    {
        List<ReportModel> own = [.. _declared.Where(r => ReferenceEquals(r.File, file))];
        return Inherited?.WrittenOn(file) is { Count: > 0 } inherited ? [.. own, .. inherited] : own;
    }

    private ImmutableDictionary<DataItem, IReadOnlyList<DataItem>>? _controls;

    /// <summary>The control data items of the reports of <see cref="Visible"/> by the storage area they lie in (<see cref="StorageExtent.AreaOf"/>), asked once every report is resolved: a statement can alter
    /// only those of an area it stores into.</summary>
    internal ImmutableDictionary<DataItem, IReadOnlyList<DataItem>> ControlsByArea() => _controls ??= ControlsByArea(_declared, Inherited?.Controls);

    /// <summary>The control data items of <paramref name="reports"/> by storage area, each area's before those <paramref name="farther"/> has of it.</summary>
    internal static ImmutableDictionary<DataItem, IReadOnlyList<DataItem>> ControlsByArea(IReadOnlyList<ReportModel> reports, ImmutableDictionary<DataItem, IReadOnlyList<DataItem>>? farther)
    {
        var controls = (farther ?? ImmutableDictionary.Create<DataItem, IReadOnlyList<DataItem>>(ReferenceEqualityComparer.Instance)).ToBuilder();
        foreach (var area in reports.SelectMany(static r => r.Controls).Select(static c => c.Item).OfType<DataItem>().ToLookup(StorageExtent.AreaOf, ReferenceEqualityComparer.Instance))
            controls[(DataItem)area.Key!] = controls.TryGetValue((DataItem)area.Key!, out var outer) ? [.. area, .. outer] : [.. area];
        return controls.ToImmutable();
    }

    /// <summary>Whether an operand of any report of <see cref="Visible"/> is evaluated in steps (<see cref="ReportModel.EvaluatesOperandSteps"/>).</summary>
    public bool AnyEvaluatesOperandSteps => _declared.Exists(static r => r.EvaluatesOperandSteps) || Inherited?.AnyEvaluatesOperandSteps == true;

    /// <summary>How many containment levels out the storage of <paramref name="report"/> lives: 0 for a report this
    /// unit declares, n for a GLOBAL report inherited from its n-th container (the length of the <c>__outer</c>
    /// chain a reference renders through).</summary>
    public int Depth(ReportModel report) => _containment.DepthOf(report);

    /// <summary>ISO §2023:8.4.6.2.1 GR3: when a name is declared both in this source element and as a global name
    /// of a container (or in two containers), "the item in source element B is the referenced item", else the one
    /// in the nearest containing element: of <paramref name="candidates"/> keep those whose report lives at the
    /// smallest <see cref="Depth"/>. The application of the rule to a
    /// sum counter (<c>CounterResolver.SumCounterFor</c>), so ambiguity (§2023:8.4.2.2.3 SR1)
    /// is asked only among candidates of one source element.</summary>
    internal List<T> NearestInScope<T>(IEnumerable<T> candidates, Func<T, ReportModel> reportOf)
    {
        var nearest = new List<T>();
        int best = int.MaxValue;
        foreach (var c in candidates)
        {
            int depth = Depth(reportOf(c));
            if (depth < best) { nearest.Clear(); best = depth; }
            if (depth == best) nearest.Add(c);
        }
        return nearest;
    }

    /// <summary>This unit's own report <paramref name="model"/>, declared by its RD entry (through <c>ReportNames.Declare</c>,
    /// which keys its report-name).</summary>
    internal void Declare(ReportModel model) => _declared.Add(model);
}
