// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary><see cref="RecordLayout.OffsetInRootWithEveryIndexOne"/> for a caller that asks it of many items: each
/// record's offsets come from one walk (<see cref="RecordLayout.OffsetsInRootWithEveryIndexOne"/>), kept per record, so the items of a
/// record of n items cost one walk of n items, not n walks. A caller that asks of one item alone makes one of its own, which walks that item's record. The symbol table's data attributes
/// (<c>SymbolTableFinish</c>), a FORMAT record's plan (<c>RecordPlans</c>) and the keys of a file and of a sort (<see cref="FileKeyMatching"/>) ask it once per item. An instance is kept no longer
/// than the layout of its records stands: a bind pass that asks makes its own.</summary>
internal sealed class RecordOffsets
{
    private readonly Dictionary<DataItem, IReadOnlyDictionary<DataItem, int>> _byRecord = new(ReferenceEqualityComparer.Instance);
    private readonly Dictionary<DataItem, IReadOnlyDictionary<DataItem, FileKeyMatching.ContiguousPlace>?> _contiguous = new(ReferenceEqualityComparer.Instance);
    private readonly DataItem? _entry;

    /// <summary>Offsets measured from the record's own first byte.</summary>
    public RecordOffsets() { }

    /// <summary>Offsets measured from the first byte of <paramref name="entry"/>, a data item that is not its record's root (the description a FROM or
    /// INTO operand names): <see cref="OffsetInEntry"/> answers the place of an item beneath it as that entry's own image has it.</summary>
    public RecordOffsets(DataItem entry) => _entry = entry;

    /// <summary><see cref="RecordLayout.OffsetInRootWithEveryIndexOne"/> of <paramref name="item"/>, from its record's one walk.</summary>
    public int? OffsetInRootWithEveryIndexOne(DataItem item)
    {
        var placed = RecordLayout.PlacedSubject(item);
        var record = placed.Root;
        if (!_byRecord.TryGetValue(record, out var offsets))
            _byRecord.Add(record, offsets = RecordLayout.OffsetsInRootWithEveryIndexOne(record));
        return offsets.TryGetValue(placed, out int at) ? at : null;
    }

    /// <summary>Where each item of a variable-length record begins (<see cref="FileKeyMatching.ContiguousPlacesOf"/>), from the record's one walk; null for a record of one length.</summary>
    public IReadOnlyDictionary<DataItem, FileKeyMatching.ContiguousPlace>? ContiguousPlacesOf(DataItem record)
    {
        if (!_contiguous.TryGetValue(record, out var places))
            _contiguous.Add(record, places = RecordLayout.IsVariableLengthRecord(record) ? FileKeyMatching.ContiguousPlacesOf(record, this) : null);
        return places;
    }

    /// <summary>The offset of <paramref name="item"/>, a descendant of the entry this instance was made for (or of any record, for the parameterless one), from
    /// the entry's first byte.</summary>
    public int? OffsetInEntry(DataItem item) =>
        OffsetInRootWithEveryIndexOne(item) is { } at ? at - (_entry is null ? 0 : OffsetInRootWithEveryIndexOne(_entry) ?? 0) : null;
}
