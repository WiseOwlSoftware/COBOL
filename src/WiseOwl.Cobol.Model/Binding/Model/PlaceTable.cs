// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// <b>The places of one source element's data, built when binding is done</b>. A statement operand reaches the code generator as a
/// <see cref="Place"/> in the bound tree; the other places it needs are the ones named by an item and no written
/// subscript: a file's record area and its RELATIVE KEY, FILE STATUS and ASSIGN USING items, a linkage formal and the
/// RETURNING item, an OCCURS DEPENDING item, the subject of an object property. The emitters do not build them at emit
/// time by asking the reference resolver (the backend input would carry the binder). The binder builds every one of them once, in the
/// model layer (<see cref="PlaceBuilder"/>), in the pass that follows the last fact the builder reads (the storage-form
/// pass), and the backend reads the finished <see cref="Place"/>.
/// <para>A <see cref="Place"/> exists for an item that is not a table element (§2023:8.4.2.3.3 SR5: a table element is
/// referenced with a subscript, so by-item resolution has none to give) and whose declaration was not refused; every
/// other item has an entry that says so, and <see cref="Of"/> returns null for it. An item the table never saw is a
/// defect of the pass that fills it, and it is loud (<see cref="InvalidOperationException"/>), never a null that reads as
/// "no place".</para>
/// </summary>
internal sealed class PlaceTable
{
    private readonly Dictionary<DataItem, Place?> _places = new(ReferenceEqualityComparer.Instance);
    private readonly PlaceBuilder _builder;

    private readonly Func<DataItem, bool> _inContainer;

    private PlaceTable(PlaceBuilder builder, Func<DataItem, bool> inContainer) => (_builder, _inContainer) = (builder, inContainer);

    /// <summary>The places of <paramref name="items"/>, each built once by <paramref name="builder"/> over the facts
    /// of the finished binding, and the place of an item <paramref name="inContainer"/> knows as a containing program's when it is asked for, over the same facts: a contained program names few of the
    /// items its containers offer.</summary>
    public static PlaceTable Build(PlaceBuilder builder, IEnumerable<DataItem> items, Func<DataItem, bool> inContainer)
    {
        var table = new PlaceTable(builder, inContainer);
        foreach (var item in items)
            if (!table._places.ContainsKey(item)) table.Add(item);
        return table;
    }

    private Place? Add(DataItem item) => _places[item] = item.SubscriptArity == 0 ? _builder.ResolveItem(item) : null;

    /// <summary>Whether the table holds <paramref name="item"/>: an item of the unit's own data, or one of a containing program's that the unit's statements can reach
    /// (<c>DataForests.GlobalPlaceableItems</c>: a global name's, or a root a GLOBAL file's or entry's own clauses name).</summary>
    public bool Holds(DataItem item) => _places.ContainsKey(item) || _inContainer(item);

    /// <summary>The <see cref="Place"/> of <paramref name="item"/> with no subscripts (view-aware, so a REDEFINES view
    /// resolves to its window or its canonical exactly as a verb operand does) or null for a table element or an
    /// unhandled view form.</summary>
    public Place? Of(DataItem item) =>
        _places.TryGetValue(item, out var place)
            ? place
            : _inContainer(item) ? Add(item)
            : throw new InvalidOperationException(
                $"no Place was built for data item '{item.DisplayName}' when binding finished — the pass that "
                + "fills the PlaceTable did not see it");

    /// <summary>The place of a data-name-n clause operand as written: <paramref name="item"/> with the
    /// integer-literal <paramref name="subscripts"/> the clause wrote on it, outermost first, a COBOL-2002 clause operand
    /// <c>K(2)</c> is one occurrence, fixed when the program is compiled. No subscript is the item's own place
    /// (<see cref="Of"/>). Null when the item has none (a table element, a view the builder does not place), or the count is
    /// not the item's arity: the caller has screened that (<c>DataNameOccurrences.ScreenOperandOccurrence</c>).</summary>
    public Place? OccurrenceOf(DataItem item, IReadOnlyList<int> subscripts) =>
        subscripts.Count == 0 ? Of(item) : _builder.ResolveOccurrence(item, subscripts);

    /// <summary>The place of <paramref name="item"/> at the occurrence a clause operand's subscripts name, literal or read at run time
    /// (<see cref="ClauseOccurrence"/>); no subscript is the item's own place (<see cref="Of"/>).</summary>
    public Place? OccurrenceOf(DataItem item, ClauseOccurrence occurrence) =>
        occurrence.Positions.Count == 0 ? Of(item) : _builder.ResolveItemAt(item, occurrence.Positions);

    /// <summary>The place of the current capacity of the dynamic-capacity table <paramref name="table"/>, which lies in no other table, whether or not a CAPACITY phrase
    /// names it (§2023:13.18.38.4 GR15), or null when the builder does not place the table.</summary>
    public Place? CapacityOf(DataItem table) => table.OccursSpec?.CapacityRegister is { } register ? _builder.PlaceForItem(register, []) : null;

    /// <summary>The place a file's FILE STATUS clause names, the item at the occurrence the clause's subscripts name
    /// (<see cref="FileModel.FileStatusOccurrence"/>; COBOL-2002), or null when the file has no resolved FILE STATUS item. A
    /// subscript that is not a literal is read where the place is stored into, at each input-output statement (§2002:12.3.4.7.3 GR1).</summary>
    public Place? FileStatusOf(FileModel file) =>
        file.FileStatusItem is { } item ? OccurrenceOf(item, file.FileStatusOccurrence) : null;

    /// <summary>The place a file's RELATIVE KEY clause names, as <see cref="FileStatusOf"/> reads FILE STATUS (§2002:12.3.4.13.3 GR2).</summary>
    public Place? RelativeKeyOf(FileModel file) =>
        file.RelativeKeyItem is { } item ? OccurrenceOf(item, file.RelativeKeyOccurrence) : null;

    /// <summary>The one resolution of an FD/SD's record area. ISO §2023:13.18.33.4 GR3 ("Multiple level 1
    /// entries subordinate to a FD or SD entry represent implicit redefinitions of the same area") so the area is one
    /// place, and it is the largest description's view (<see cref="FileModel.AreaRecord"/>). Null only for a file whose
    /// record area could not be resolved at all.</summary>
    public Place? RecordArea(FileModel file) => file.AreaRecord is { } area ? Of(area) : null;

    /// <summary>The <see cref="Place"/> of one occurrence of <paramref name="item"/>: one typed occurrence position per
    /// OCCURS level of its path, outermost first. The Format-2 table SORT of a table in shared storage windows its
    /// elements and keys at the element numbers of its own comparator: the positions are the
    /// statement's run-time locals, so they are not known when binding finishes, and the one builder answers them over
    /// the same frozen facts.</summary>
    public Place? Window(DataItem item, IReadOnlyList<Position> occurrence) => _builder.ResolveItemAt(item, occurrence);

    /// <summary>The current occurrence count of <paramref name="table"/> under the given outer occurrence positions (ISO
    /// §2023:14.6.9.1 via <see cref="OccurrenceCounts"/>) - the other windowed answer the shared-storage table SORT asks at its
    /// comparator's element numbers.</summary>
    public AllCount? CurrentOccurrenceCount(DataItem table, IReadOnlyList<Position> outer) =>
        _builder.CurrentOccurrenceCount(table, outer);
}
