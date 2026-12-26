// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Passes;

/// <summary>
/// ⛔ <b>EVERY PLACE THE CODE GENERATOR NEEDS IS IN THE BOUND TREE BEFORE IT STARTS</b> (DESIGN-architecture-review §8.3 (4),
/// DESIGN-backend-abstraction §1.3 L6). Requires <c>StorageComputed</c>, Produces <c>PlacesBuilt</c>: it
/// builds, once per source element, the <see cref="PlaceTable"/> of every data item and the place of every CONTROL
/// operand of a report, from the facts a finished binding fixed. It follows the storage-form pass because the places it
/// builds read the early-image facts that pass settles (<see cref="IPlaceFacts.IsImageBackedEarly"/>), and it precedes
/// nothing that changes one, so a place built here is the place the emitters build when they ask for it.
/// <para>A compilation that already carries a failing diagnostic is not emitted, so no table is built for it: a refused
/// declaration is a state the builder is not asked about.</para>
/// </summary>
internal static class PlaceTablePass
{
    public static void Run(GroupBindContext ctx)
    {
        if (ctx.Session.Edition.HasErrors) return;
        var binders = ctx.Session.Binders;
        foreach (var unit in ctx.Units)
        {
            var (data, refs) = binders.Of(unit);
            unit.Places = TableOf(data, refs, ContainersOf(unit).SelectMany(c => binders.Of(c).Data.Forests.GlobalPlaceableItems()));
        }
        foreach (var cls in ctx.Classes)
        {
            var (data, refs) = binders.ObjectOf(cls);
            cls.Places = TableOf(data, refs, []);
            var (factoryData, factoryRefs) = binders.FactoryOf(cls);
            cls.FactoryPlaces = TableOf(factoryData, factoryRefs, []);
        }
    }

    /// <summary>The units that contain <paramref name="unit"/>, nearest first. A contained program names its containers'
    /// GLOBAL data (ISO §2023:13.18.27.4 GR1) - a file's record area - and its I-O statements on a GLOBAL file read the file's own
    /// clause operands - the FILE STATUS, RELATIVE KEY, ASSIGN USING, DEPENDING ON and LINAGE items (§2023:8.4.5).
    /// The place of such an item is built over THIS program's facts, so the containers' GLOBAL items (§2023:8.4.6.2.2) and those
    /// operands (<see cref="DataForests.GlobalPlaceableItems"/>), and only those, join its table.</summary>
    private static IEnumerable<BoundUnit> ContainersOf(BoundUnit unit)
    {
        for (var anc = unit.Parent; anc is not null; anc = anc.Parent) yield return anc;
    }

    private static PlaceTable TableOf(DataBinder data, ReferenceResolver refs, IEnumerable<DataItem> inherited)
    {
        var builder = new PlaceBuilder(data);
        var table = PlaceTable.Build(builder, data.Forests.PlaceableItems().Concat(inherited).Concat(data.Forests.SumCounterRegisters())
            .Concat(data.Symbols.CapacityRegisters.ReferenceableRegisters));
        // A report's CONTROL operand is saved and compared as it is written (§2023:13.18.16.4 GR3): a reference-modified
        // operand as its slice (§2023:8.4.3.3.4 GR5), the others as the item. The positions are integer literals (SR4), so the
        // view is the ONE reference-modification view builder reached by item.
        // A subscript read at run time is held: the place reads a variable each GENERATE and TERMINATE assigns as its first act
        // (ReportControlModel.Held, §2002:13.16.15.3 GR3, GR4a; §2002:14.8.42.3 GR3).
        foreach (var report in data.State.Reports.Declared)
            for (int level = 0; level < report.Controls.Count; level++)
                if (report.Controls[level] is { Item: { } item } control)
                {
                    var occurrence = Held(report, level, control);
                    control.Place = control.Operand?.RefModStart is { } start
                        ? refs.RefMods.ResolveItemRefMod(item, occurrence, start, control.Operand.RefModLength)
                        : table.OccurrenceOf(item, occurrence);
                }
        return table;
    }

    /// <summary>The control's occurrence with each subscript that is not a literal replaced by the variable it is held in
    /// (<see cref="HeldControlPosition"/>), recorded as <see cref="ReportControlModel.Held"/>.</summary>
    private static ClauseOccurrence Held(ReportModel report, int level, ReportControlModel control)
    {
        if (control.Occurrence.Constants is not null) return control.Occurrence;
        var held = new List<(HeldControlPosition, Position)>();
        var positions = control.Occurrence.Positions.Select((p, i) =>
        {
            if (p.Int32Literal is not null) return p;
            var local = new HeldControlPosition(report.CsIndex, level, i);
            held.Add((local, p));
            return (Position)new PositionLocal(local);
        }).ToList();
        control.Held = held;
        return new ClauseOccurrence(positions);
    }
}
