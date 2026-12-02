// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Generic;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>⛔ <see cref="RecordLayout.OffsetInRootWithEveryIndexOne"/> FOR A CALLER THAT ASKS IT OF MANY ITEMS (kb/Work PB6686): each
/// record's offsets come from ONE walk (<see cref="RecordLayout.OffsetsInRootWithEveryIndexOne"/>), kept per record, so the items of a
/// record of n items cost one walk of n items, not n walks. The one-item answer walks its whole record each time it is asked, and the
/// symbol table's data attributes (<c>SymbolTableFinish</c>) and a FORMAT record's plan (<c>RecordPlans</c>) asked it once per item,
/// which made both quadratic in the size of a record. The answer is the one-item answer's, item for item: the same subject
/// (<see cref="RecordLayout.PlacedSubject"/>), the same record (<see cref="RecordLayout.RecordOf"/>), the same walk.</summary>
internal sealed class RecordOffsets
{
    private readonly Dictionary<DataItem, IReadOnlyDictionary<DataItem, int>> _byRecord = new(ReferenceEqualityComparer.Instance);

    /// <summary><see cref="RecordLayout.OffsetInRootWithEveryIndexOne"/> of <paramref name="item"/>, from its record's one walk.</summary>
    public int? OffsetInRootWithEveryIndexOne(DataItem item)
    {
        var placed = RecordLayout.PlacedSubject(item);
        var record = RecordLayout.RecordOf(placed);
        if (!_byRecord.TryGetValue(record, out var offsets))
            _byRecord.Add(record, offsets = RecordLayout.OffsetsInRootWithEveryIndexOne(record));
        return offsets.TryGetValue(placed, out int at) ? at : null;
    }
}
