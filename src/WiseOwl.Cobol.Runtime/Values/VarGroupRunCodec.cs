// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime;

/// <summary>The cell-window run codec of a variable-length group (kb/Work PB6531): its FIXED RUN
/// (<see cref="CobolVarGroup.Fixed"/>) cut out of the storage window that holds each dynamic-capacity table's one-element
/// reservation, and laid back around it.</summary>
[GeneratedCodeCallable]
public static class VarGroupRunCodec
{
    /// <summary>⛔ THE ONE FIXED-RUN RULE (ISO §2023:8.5.1.12.3): a variable-length group's FIXED RUN (<see cref="CobolVarGroup.Fixed"/>) is
    /// its <paramref name="window"/> — its storage positions, in which a dynamic-length item occupies none and a
    /// dynamic-capacity table reserves one element (<c>CellComponents</c>) — with each table's reservation cut out:
    /// <paramref name="dynFixedAt"/>[k] is component k's position in the window and <paramref name="dynTable"/>[k] its
    /// table element width, 0 for a dynamic-length item. A cell-backed group's carrier (<c>StorageCell.VarGroupAt</c>) and
    /// a .NET host's published record (kb/Work PB2099) compose their runs through it.</summary>
    [GeneratedCodeCallable]
    public static string RunOf(string window, ReadOnlySpan<int> dynFixedAt, ReadOnlySpan<int> dynTable)
    {
        if (!dynTable.ContainsAnyExcept(0)) return window;
        var sb = new System.Text.StringBuilder(window.Length);
        int at = 0;
        for (int k = 0; k < dynFixedAt.Length; k++)
        {
            if (dynTable[k] == 0) continue;
            sb.Append(window, at, dynFixedAt[k] - at);
            at = dynFixedAt[k] + dynTable[k];
        }
        return sb.Append(window, at, window.Length - at).ToString();
    }

    /// <summary>The inverse of <see cref="RunOf"/>: <paramref name="run"/>, padded or truncated to the run's width
    /// (§2023:14.9.25.4 GR9's fixed part), laid around the tables' reservations, which keep <paramref name="window"/>'s
    /// characters at those positions.</summary>
    [GeneratedCodeCallable]
    public static string WindowOf(string run, string window, ReadOnlySpan<int> dynFixedAt, ReadOnlySpan<int> dynTable)
    {
        int reserved = 0;
        foreach (int w in dynTable) reserved += w;
        run = CobolString.Store(run, window.Length - reserved);
        if (reserved == 0) return run;
        var sb = new System.Text.StringBuilder(window.Length);
        int at = 0, r = 0;
        for (int k = 0; k < dynFixedAt.Length; k++)
        {
            if (dynTable[k] == 0) continue;
            int len = dynFixedAt[k] - at;
            sb.Append(run, r, len).Append(window, dynFixedAt[k], dynTable[k]);
            r += len;
            at = dynFixedAt[k] + dynTable[k];
        }
        return sb.Append(run, r, run.Length - r).ToString();
    }
}
