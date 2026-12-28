// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Screens;

/// <summary>
/// The screen records one source element declares, and how far out a GLOBAL one of its containing programs stands. A reference to a
/// screen-name is resolved by <c>ScreenNames</c>. <c>ScreenSectionBinder</c> is the only writer of the records; <c>ScreenTransferBinder</c> adds each
/// item's transfers in the procedure phase, before the first statement binds.
/// </summary>
public sealed class ScreenScope(Containment? containment = null)
{
    private readonly Containment _containment = containment ?? new();

    /// <summary>The screen records in source order.</summary>
    public IReadOnlyList<ScreenModel> Declared => _declared;
    private readonly List<ScreenModel> _declared = [];

    internal void Add(ScreenModel record) => _declared.Add(record);

    /// <summary>The items of this element's records by screen-name, record by record in source order.</summary>
    private readonly Dictionary<string, List<ScreenItemModel>> _items = new(WiseOwl.Cobol.Runtime.CobolNames.Comparer);
    private int _recordsTaken;

    /// <summary>The items of this element's records named <paramref name="name"/>, in source order: asked when the screen section is bound.</summary>
    internal IReadOnlyList<ScreenItemModel> DeclaredItems(string name)
    {
        for (; _recordsTaken < _declared.Count; _recordsTaken++)
            foreach (var item in _declared[_recordsTaken].Items)
                if (item.Name is { } of)
                {
                    if (!_items.TryGetValue(of, out var same)) _items.Add(of, same = []);
                    same.Add(item);
                }
        return _items.TryGetValue(name, out var found) ? found : [];
    }

    /// <summary>The items named by a word in the GLOBAL records of each containing program that declares it, the nearest first, each with its containment distance.</summary>
    internal Func<string, IEnumerable<(IReadOnlyList<ScreenItemModel> Items, int Depth)>> InheritedItems { get; private set; } = static _ => [];

    /// <summary>The GLOBAL screen records of the containing programs, which <paramref name="inheritedItems"/> answers for a word, are visible here (§2023:13.18.27.4 GR1; §2023:8.4.6.2.2: "All data-names and
    /// screen-names subordinate to a global name are global names").</summary>
    internal void ContainedIn(Func<string, IEnumerable<(IReadOnlyList<ScreenItemModel> Items, int Depth)>> inheritedItems) => InheritedItems = inheritedItems;

    /// <summary>How many containment levels out <paramref name="record"/> is declared: 0 for a record of this element, n for a GLOBAL
    /// record of its n-th containing program (§2023:13.18.27.4 GR1, GR2). A GLOBAL record is one engine, a member of the program that
    /// declares it, so the lowering reaches it that many programs out.</summary>
    public int Depth(ScreenModel record) => _containment.DepthOf(record);
}
