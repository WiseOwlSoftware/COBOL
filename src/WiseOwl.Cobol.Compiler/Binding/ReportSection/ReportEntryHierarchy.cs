// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Runtime.CompilerServices;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.ReportSection;

using Core = CobolParserCore;

/// <summary>The level hierarchy of one report's group description entries (§2023:13.15): the entry each entry is immediately subordinate to,
/// the nearest one before it with a lower level-number. It is found for the whole run in one walk, so an entry among thousands
/// under one group is placed without reading the ones before it.</summary>
internal static class ReportEntryHierarchy
{
    private static readonly ConditionalWeakTable<Core.ReportGroupEntryContext[], int[]> s_enclosing = [];

    /// <summary>The index of the entry that immediately encloses the one at <paramref name="self"/>, or -1 for a level 1 entry.</summary>
    internal static int EnclosingOf(Core.ReportGroupEntryContext[] entries, int self) => s_enclosing.GetValue(entries, Build)[self];

    /// <summary>The indexes of the entries the one at <paramref name="self"/> is subordinate to, innermost first.</summary>
    internal static IEnumerable<int> AllEnclosing(Core.ReportGroupEntryContext[] entries, int self)
    {
        var enclosing = s_enclosing.GetValue(entries, Build);
        for (int at = enclosing[self]; at >= 0; at = enclosing[at]) yield return at;
    }

    private static int[] Build(Core.ReportGroupEntryContext[] entries)
    {
        var enclosing = new int[entries.Length];
        var open = new Stack<(int Level, int Index)>();
        for (int i = 0; i < entries.Length; i++)
        {
            int level = DataBinder.ReportEntryLevel(entries[i]);
            while (open.TryPeek(out var last) && last.Level >= level) open.Pop();
            enclosing[i] = level > 1 && open.TryPeek(out var group) ? group.Index : -1;
            open.Push((level, i));
        }
        return enclosing;
    }
}
