// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Compiler.Binding.Bound.Screens;

namespace WiseOwl.Cobol.Compiler.Binding.ScreenSection;

/// <summary>What the entry walk of one source element's screen section kept of each entry for the procedure phase, in source order: the binder's
/// side of the records of <see cref="ScreenScope"/>.</summary>
internal sealed class ScreenEntries
{
    /// <summary>The entries in source order.</summary>
    public IReadOnlyList<ScreenEntry> All => _all;
    private readonly List<ScreenEntry> _all = [];
    private readonly Dictionary<ScreenItemModel, ScreenEntry> _byItem = new(ReferenceEqualityComparer.Instance);

    /// <summary>The entry an item was built from.</summary>
    public ScreenEntry Of(ScreenItemModel item) => _byItem[item];

    public void Add(ScreenEntry entry)
    {
        _all.Add(entry);
        _byItem[entry.Model] = entry;
    }
}
