// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// The window geometry of a variable-length group that lives in a <see cref="StorageCell"/>: the same
/// facts a cell-backed group's helpers (<see cref="StorageCell.ContiguousAt(int, int, int, ReadOnlySpan{int}, ReadOnlySpan{int}, Values.OdoTail, int, CellGroupShape[])"/> and its siblings) take as loose
/// arguments, bundled so that an element of a dynamic-capacity table can be described one level down. A table's
/// elements are element cells that are a scope of their own (ISO §2023:8.5.1.9.1; <c>CellComponents</c>), numbered from
/// zero, so an element that is itself a variable-length group (a runtime-length item or a nested table inside it)
/// composes its image with its own shape - the cell of the element cannot say what its slots mean.
/// </summary>
/// <param name="Width">The element's window width: its fixed run plus the one-element extent each nested dynamic-capacity
/// table reserves (<paramref name="DynTable"/>).</param>
/// <param name="DynFixedAt">Each component's position in the window, relative to the element.</param>
/// <param name="DynTable">Each component's table element width, <see cref="DynamicLengthItem"/> for a dynamic-length item.</param>
/// <param name="DynMax">Each component's maximum size: a dynamic-length item's in characters (§2023:8.5.1.10.1), a table's
/// maximum capacity, what a store into the element truncates at (an element receives its own
/// §2023:8.5.1.12 carrier, §2023:14.6.9.2).</param>
/// <param name="DynLayout">Each component's layout code (<c>CobolDynStructure.Code</c> / <c>PlainCode</c>): a dynamic-length
/// item's unit (two image characters a national position) and structure, a table of leaf elements the unit of its elements
/// (what a space-filled element is made of, ISO §2023:14.6.9.4), 0 otherwise.</param>
/// <param name="Elems">For each component that is a table, the shape of its element when that element is itself a
/// variable-length group; null where every component's element is a fixed image.</param>
[method: GeneratedCodeCallable]
[GeneratedCodeCallable]
public sealed record CellGroupShape(int Width, int[] DynFixedAt, int[] DynTable, int[] DynMax, int[] DynLayout, CellGroupShape?[]? Elems = null)
{
    /// <summary>What a list of table element widths holds for a component that is no table: a dynamic-length elementary item. It is no width,
    /// because a dynamic-capacity table can have elements of width 0: an element whose items are all of variable length has no fixed
    /// character position (ISO §2023:8.5.1.12.3: "all dynamic-length elementary items are considered to be of zero length").</summary>
    public const int DynamicLengthItem = -1;

    /// <summary>Whether <paramref name="tableWidth"/> is the element width of a dynamic-capacity table, not <see cref="DynamicLengthItem"/>.</summary>
    internal static bool IsTable(int tableWidth) => tableWidth != DynamicLengthItem;

    /// <summary>The positions of the window a component reserves: a table's one element, none for a dynamic-length item.</summary>
    internal static int Reserved(int tableWidth) => IsTable(tableWidth) ? tableWidth : 0;
}
