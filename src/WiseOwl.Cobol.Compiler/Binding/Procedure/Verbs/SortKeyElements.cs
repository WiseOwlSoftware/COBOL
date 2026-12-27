// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

/// <summary>What a sort-merge key is compared by. Keys are compared "according to the rules for comparison of operands in a
/// relation condition" (§2023:14.9.40.4 GR8 and GR19, §2023:14.9.24.4 GR3 a), and two strongly-typed groups are compared by their elementary
/// items, one pair after another "in the order in which the elementary items are specified" (§2023:8.8.4.2.12), which is the
/// order of significance of a key list. A strongly-typed group key is therefore the list of its elementary items; every
/// other key is one item.</summary>
internal static class SortKeyElements
{
    /// <summary>One compared item and its occurrence number in each fixed table that lies between it and the key.</summary>
    internal readonly record struct Element(DataItem Item, IReadOnlyList<int> Occurrences);

    /// <summary>The items <paramref name="key"/> is compared by, the most significant first. The key is one
    /// <see cref="SortKeyAdmission"/> admits, so every table within it is of a fixed number of occurrences.</summary>
    public static IReadOnlyList<Element> Of(DataItem key)
    {
        if (!key.IsGroup || !StrongTypeModel.IsStrongGroup(key)) return [new(key, [])];
        var elements = new List<Element>();
        Within(key, [], elements);
        return elements;
    }

    private static void Within(DataItem group, IReadOnlyList<int> occurrences, List<Element> elements)
    {
        foreach (var child in StrongGroupComparison.ComparedChildren(group))
        {
            if (child.Occurs is not { } count) Add(child, occurrences, elements);
            else
                for (int k = 1; k <= count; k++) Add(child, [.. occurrences, k], elements);
        }
    }

    private static void Add(DataItem item, IReadOnlyList<int> occurrences, List<Element> elements)
    {
        if (item.IsGroup) Within(item, occurrences, elements);
        else elements.Add(new(item, occurrences));
    }
}
