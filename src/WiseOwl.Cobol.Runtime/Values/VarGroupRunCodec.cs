// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Runtime.Values;

/// <summary>The cell-window run codec of a variable-length group: its fixed run
/// (<see cref="CobolVarGroup.Fixed"/>) cut out of the storage window that holds each dynamic-capacity table's one-element
/// reservation, and laid back around it.</summary>
[GeneratedCodeCallable]
public static class VarGroupRunCodec
{
    /// <summary>The one fixed-run rule (ISO §2023:8.5.1.12.3): a variable-length group's fixed run (<see cref="CobolVarGroup.Fixed"/>) is
    /// its <paramref name="window"/>, its storage positions, in which a dynamic-length item occupies none and a
    /// dynamic-capacity table reserves one element (<c>CellComponents</c>), with each table's reservation cut out:
    /// <paramref name="dynFixedAt"/>[k] is component k's position in the window and <paramref name="dynTable"/>[k] its
    /// table element width, <see cref="CellGroupShape.DynamicLengthItem"/> for a dynamic-length item. A cell-backed group's carrier (<c>StorageCell.VarGroupAt</c>) and
    /// a .NET host's published record compose their runs through it.</summary>
    /// <param name="window">The characters of the group's storage, one element reserved for each dynamic-capacity
    /// table.</param>
    /// <param name="dynFixedAt">The 0-based position of each component in the storage.</param>
    /// <param name="dynTable">The element width of each table component, or
    /// <see cref="CellGroupShape.DynamicLengthItem"/>.</param>
    [GeneratedCodeCallable]
    public static string RunOf(string window, ReadOnlySpan<int> dynFixedAt, ReadOnlySpan<int> dynTable)
    {
        if (Reserved(dynTable) == 0) return window;
        var sb = new System.Text.StringBuilder(window.Length);
        int at = 0;
        for (int k = 0; k < dynFixedAt.Length; k++)
        {
            int reserved = CellGroupShape.Reserved(dynTable[k]);
            if (reserved == 0) continue;
            sb.Append(window, at, dynFixedAt[k] - at);
            at = dynFixedAt[k] + reserved;
        }
        return sb.Append(window, at, window.Length - at).ToString();
    }

    /// <summary>The inverse of <see cref="RunOf"/>: <paramref name="run"/>, padded or truncated to the run's width
    /// (§2023:14.9.25.4 GR9's fixed part), laid around the tables' reservations, which keep <paramref name="window"/>'s
    /// characters at those positions.</summary>
    /// <param name="run">The characters of the fixed run.</param>
    /// <param name="window">The characters of the group's storage, one element reserved for each dynamic-capacity
    /// table.</param>
    /// <param name="dynFixedAt">The 0-based position of each component in the storage.</param>
    /// <param name="dynTable">The element width of each table component, or
    /// <see cref="CellGroupShape.DynamicLengthItem"/>.</param>
    [GeneratedCodeCallable]
    public static string WindowOf(string run, string window, ReadOnlySpan<int> dynFixedAt, ReadOnlySpan<int> dynTable)
    {
        int total = Reserved(dynTable);
        run = CobolString.Store(run, window.Length - total);
        if (total == 0) return run;
        var sb = new System.Text.StringBuilder(window.Length);
        int at = 0, r = 0;
        for (int k = 0; k < dynFixedAt.Length; k++)
        {
            int reserved = CellGroupShape.Reserved(dynTable[k]);
            if (reserved == 0) continue;
            int len = dynFixedAt[k] - at;
            sb.Append(run, r, len).Append(window, dynFixedAt[k], reserved);
            r += len;
            at = dynFixedAt[k] + reserved;
        }
        return sb.Append(run, r, run.Length - r).ToString();
    }

    /// <summary>The positions the tables of <paramref name="dynTable"/> reserve in a group's window: the window's width less its fixed run.</summary>
    internal static int Reserved(ReadOnlySpan<int> dynTable)
    {
        int sum = 0;
        foreach (int w in dynTable) sum += CellGroupShape.Reserved(w);
        return sum;
    }
}
