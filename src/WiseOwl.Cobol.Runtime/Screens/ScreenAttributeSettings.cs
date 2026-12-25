// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.Screens;

/// <summary>
/// What the SET ATTRIBUTE statements changed for the entries of one screen record (ISO/IEC 1989:2023 §2023:14.9.39.4 GR11). It is an
/// object apart from the record's engine because the two live differently: "screen item attributes in a source element that is not
/// an initial program are treated as static items" (§2023:8.6.4), one copy in the run unit, while a <see cref="CobolScreen"/>
/// belongs to one activation of a function or of a recursive program, whose callbacks read that activation's data. The generated
/// code keeps it where the source element's static items are and builds every engine of the record over it. A new object holds no
/// setting: every attribute is "as specified in the screen description entry" (§2023:14.6.2.3.2).
/// </summary>
[GeneratedCodeCallable]
public sealed class ScreenAttributeSettings
{
    private ScreenAttributeSetting[] _entries = [];

    /// <summary>The settings of a record for which no SET ATTRIBUTE statement was executed.</summary>
    [GeneratedCodeCallable]
    public ScreenAttributeSettings()
    {
    }

    /// <summary>One setting for each entry of the record's layout, or none while no SET ATTRIBUTE statement was executed.</summary>
    internal ReadOnlySpan<ScreenAttributeSetting> Entries => _entries;

    /// <summary>Turn attributes of the entry <paramref name="item"/> on or off, in a layout of <paramref name="entries"/> entries.</summary>
    internal void Set(int entries, int item, ScreenAttributes attributes, bool on)
    {
        if (_entries.Length == 0) _entries = new ScreenAttributeSetting[entries];
        _entries[item].Set(attributes, on);
    }
}
