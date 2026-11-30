// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>How many data items answer to each data-name at one qualification level of an operand (§2023:14.7.6 GR6's
/// universe; <c>CorrespondingBinder.NamesakeCounts</c> says which items count).</summary>
internal sealed class NamesakeCounts
{
    private readonly Dictionary<CobolName, int> _counts = [];

    /// <summary>Counts one item named <paramref name="name"/>.</summary>
    public void Count(string name) => _counts[NameKeys.Key(name)] = _counts.GetValueOrDefault(NameKeys.Key(name)) + 1;

    /// <summary>How many counted items are named as <paramref name="item"/> is.</summary>
    public int Of(DataItem item) => _counts[NameKeys.Key(item.CobolName!)];
}
