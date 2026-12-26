// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Screens;
using WiseOwl.Cobol.Compiler.Binding.NameTables;

namespace WiseOwl.Cobol.Compiler.Binding.ScreenSection;

/// <summary>The resolution of a qualified-screen-name in the screen records of a source element (<see cref="ScreenScope"/>).</summary>
internal static class ScreenNames
{
    /// <summary>The items a qualified-screen-name names (§2023:8.4.2.2.2 format 5): those named <paramref name="name"/> whose
    /// containing entries bear <paramref name="qualifiers"/> in the order written, innermost first, each at a higher level than the
    /// one before. One item is the reference; none is an undefined name; several is an ambiguous one. The records of this element
    /// are asked first, then the GLOBAL records of each containing program, nearest first: "the item in source element B is the
    /// referenced item" (§2023:8.4.6.2.1 GR3). A reference asks <see cref="SymbolTable.ScreenItemsNamed"/>, which also asks whether a
    /// nearer declaration of another class takes the name.</summary>
    public static IReadOnlyList<ScreenItemModel> Resolve(ScreenScope scope, string name, IReadOnlyList<string> qualifiers)
    {
        List<ScreenItemModel> found = [];
        foreach (var record in scope.Declared) Matching(record, name, qualifiers, found);
        foreach (var tier in scope.InheritedByDepth)
        {
            if (found.Count > 0) break;
            foreach (var record in tier) Matching(record, name, qualifiers, found);
        }
        return found;
    }

    /// <summary>The containment distance of the nearest source element that declares a screen-name <paramref name="name"/> which
    /// <paramref name="qualifiers"/> reach (0 = this one), or null when none does: the name set's screen-name row.</summary>
    public static int? NearestDepth(ScreenScope scope, string name, IReadOnlyList<string> qualifiers)
    {
        List<ScreenItemModel> found = [];
        foreach (var record in scope.Declared) Matching(record, name, qualifiers, found);
        if (found.Count > 0) return 0;
        foreach (var tier in scope.InheritedByDepth)
        {
            foreach (var record in tier) Matching(record, name, qualifiers, found);
            if (found.Count > 0) return tier.Key;
        }
        return null;
    }

    private static void Matching(ScreenModel record, string name, IReadOnlyList<string> qualifiers, List<ScreenItemModel> found)
    {
        static bool Same(string? own, string written) => own is not null && NameKeys.Key(own).Equals(NameKeys.Key(written));
        foreach (var item in record.Items)
        {
            if (!Same(item.Name, name)) continue;
            int parent = item.Spec.Parent;
            bool matches = true;
            foreach (var qualifier in qualifiers)
            {
                while (parent >= 0 && !Same(record.Items[parent].Name, qualifier)) parent = record.Items[parent].Spec.Parent;
                if (parent < 0) { matches = false; break; }
                parent = record.Items[parent].Spec.Parent;
            }
            if (matches) found.Add(item);
        }
    }
}
