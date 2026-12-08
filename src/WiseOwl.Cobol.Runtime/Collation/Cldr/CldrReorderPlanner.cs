// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.Collation.Cldr;

/// <summary>What a <c>[reorder …]</c> does to a numbered primary scale: the permutation of primaries and the reordering
/// groups as they stand after it (null when the order asked for is the default one).</summary>
/// <param name="Permutation">Maps a numbered primary to its reordered value (the identity when nothing moved).</param>
/// <param name="Groups">The groups in their new order with their new bounds, or null when nothing moved.</param>
internal readonly record struct CldrReorderPlan(Func<int, int> Permutation, ReorderGroup[]? Groups)
{
    /// <summary>No reordering: the identity permutation and no new groups.</summary>
    public static CldrReorderPlan None { get; } = new(static x => x, null);
}

/// <summary>
/// The <c>[reorder …]</c> setting of a CLDR collation as a permutation of the reordering groups' TILES of the numbered
/// primary scale (UTS #35 Part 5 "Collation Reordering"; kb/Work PB6424). A pure function of the base table's groups, the
/// codes and the numbering's primary map; what it cannot honor it appends to the build's unsupported list.
/// </summary>
internal static class CldrReorderPlanner
{
    /// <summary>The plan for <paramref name="codes"/> over <paramref name="baseTable"/>'s groups, on the scale
    /// <paramref name="mapP"/> numbers (base primary → numbered primary).</summary>
    public static CldrReorderPlan Plan(IReadOnlyList<string> codes, CollationTable baseTable, Func<int, int> mapP, List<string> unsupported)
    {
        var groups = baseTable.ReorderGroups;
        if (OrderOf(codes, baseTable, groups, unsupported) is not { } order) return CldrReorderPlan.None;
        // Tiles in the numbered scale: group i runs from its first primary up to the next group's first − 1,
        // EXCEPT that everything between the last regular script's last primary and the Han implicit range —
        // the space CLDR reserves for tailoring, where a `&[last regular]<…` pinyin/stroke/zhuyin order puts
        // the Han characters — belongs to the Hani tile, so those tailored primaries move WITH Hani.
        var tiles = new (int First, int Last)[groups.Length];
        for (int i = 0; i < groups.Length; i++)
        {
            bool nextIsHani = i + 1 < groups.Length && groups[i + 1].Code == "Hani";
            int first = i > 0 && groups[i].Code == "Hani" ? mapP(groups[i - 1].LastPrimary) + 1 : mapP(groups[i].FirstPrimary);
            int last = i + 1 < groups.Length
                ? (nextIsHani ? mapP(groups[i].LastPrimary) : mapP(groups[i + 1].FirstPrimary) - 1)
                : mapP(groups[i].LastPrimary);
            tiles[i] = (first, last);
        }
        var newFirst = new int[groups.Length];
        int cursor = tiles[0].First;
        foreach (int gi in order)
        {
            newFirst[gi] = cursor;
            cursor += tiles[gi].Last - tiles[gi].First + 1;
        }
        bool identity = true;
        for (int i = 0; i < groups.Length; i++) if (newFirst[i] != tiles[i].First) { identity = false; break; }
        if (identity) return CldrReorderPlan.None;
        Func<int, int> perm = x =>
        {
            for (int i = 0; i < tiles.Length; i++)
                if (x >= tiles[i].First && x <= tiles[i].Last) return newFirst[i] + (x - tiles[i].First);
            return x;
        };
        var newGroups = new ReorderGroup[groups.Length];
        int k = 0;
        foreach (int gi in order)
            newGroups[k++] = new ReorderGroup(groups[gi].Codes, perm(mapP(groups[gi].FirstPrimary)), perm(mapP(groups[gi].LastPrimary)));
        return new CldrReorderPlan(perm, newGroups);
    }

    /// <summary>The group indices in the order a <c>[reorder …]</c> asks for (UTS #35 Part 5 "Collation
    /// Reordering"): the special groups not named stay first in their default order; the named codes follow in
    /// order; <c>others</c> stands for every group not named (default order), at its place or at the end.
    /// Null = no reordering (an empty list, or nothing that names a group).</summary>
    private static int[]? OrderOf(IReadOnlyList<string> codes, CollationTable baseTable, IReadOnlyList<ReorderGroup> groups, List<string> unsupported)
    {
        if (codes.Count == 0) return null;
        var listed = new List<int>();
        var seen = new HashSet<int>();
        foreach (string code in codes)
        {
            if (code.Equals("others", StringComparison.OrdinalIgnoreCase)) { listed.Add(-1); continue; }
            if (code is "Zyyy" or "Zinh" or "Zzzz")
            {
                unsupported.Add($"[reorder {code}]: Common/Inherited/Unknown are not reorderable groups");
                continue;
            }
            if (!baseTable.TryGetReorderGroup(code, out var g))
            {
                unsupported.Add($"[reorder {code}]: no such reordering group in the derived table");
                continue;
            }
            int gi = IndexOfGroup(groups, g);
            if (seen.Add(gi)) listed.Add(gi);
        }
        if (listed.Count == 0) return null;
        var order = new List<int>();
        for (int i = 0; i < groups.Count; i++)
            if (groups[i].IsSpecial && !seen.Contains(i)) order.Add(i);
        var others = new List<int>();
        for (int i = 0; i < groups.Count; i++)
            if (!groups[i].IsSpecial && !seen.Contains(i)) others.Add(i);
        bool othersPlaced = false;
        foreach (int gi in listed)
        {
            if (gi == -1) { order.AddRange(others); othersPlaced = true; }
            else order.Add(gi);
        }
        if (!othersPlaced) order.AddRange(others);
        return order.ToArray();

        static int IndexOfGroup(IReadOnlyList<ReorderGroup> gs, ReorderGroup g)
        {
            for (int i = 0; i < gs.Count; i++) if (gs[i].FirstPrimary == g.FirstPrimary) return i;
            return 0;
        }
    }
}
