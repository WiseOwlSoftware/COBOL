// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Screens;

/// <summary>
/// The screen records of one source element: those it declares and the GLOBAL ones of its containing programs. A reference to a
/// screen-name is resolved against them (<c>ScreenNames</c>). <c>ScreenSectionBinder</c> is the only writer of the records; <c>ScreenTransferBinder</c> adds each
/// item's transfers in the procedure phase, before the first statement binds.
/// </summary>
public sealed class ScreenScope
{
    /// <summary>The screen records in source order.</summary>
    public IReadOnlyList<ScreenModel> Declared => _declared;
    private readonly List<ScreenModel> _declared = [];

    internal void Add(ScreenModel record) => _declared.Add(record);

    /// <summary>How many containment levels out <paramref name="record"/> is declared: 0 for a record of this element, n for a GLOBAL
    /// record of its n-th containing program (§2023:13.18.27.4 GR1, GR2). A GLOBAL record is one engine, a member of the program that
    /// declares it, so the lowering reaches it that many programs out.</summary>
    public int Depth(ScreenModel record) => _inherited.TryGetValue(record, out int depth) ? depth : 0;
    private readonly Dictionary<ScreenModel, int> _inherited = new(ReferenceEqualityComparer.Instance);

    /// <summary>A GLOBAL record of the containing program <paramref name="depth"/> levels out, which this element can name.</summary>
    internal void Inherit(ScreenModel record, int depth) => _inherited[record] = depth;

    /// <summary>The GLOBAL records of the containing programs, nearest program first.</summary>
    public IEnumerable<IGrouping<int, ScreenModel>> InheritedByDepth =>
        _inherited.GroupBy(pair => pair.Value, pair => pair.Key).OrderBy(tier => tier.Key);
}
