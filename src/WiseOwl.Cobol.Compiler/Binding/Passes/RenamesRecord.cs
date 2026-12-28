// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Passes;

/// <summary>What the level-66 entries of the record <paramref name="owner"/> ask of it, each answer taken from one walk of the record for all of them: the entries by name, the offsets, and what SR8 bars from a range.
/// An entry costs its own range, whatever the size of the record.</summary>
internal sealed class RenamesRecord(DataItem owner, EditionInfo edition)
{
    private Dictionary<DataItem, int>? _order;             // each entry's place in the order written
    private readonly List<int> _end = [];                  // by place, the place of the last entry of its subtree
    private readonly List<(int At, string Fault)> _barred = [];   // the entries SR8 bars, in order

    /// <summary>The record, or the group a TYPEDEF's RENAMES was cloned onto.</summary>
    public DataItem Owner => owner;

    /// <summary>The record's entries by name.</summary>
    public RegionNames Names { get; } = new(owner);

    /// <summary>The record's one offset walk, taken once its first THROUGH alias is tiled.</summary>
    public RenamesWindowTiler Tiler => field ??= new RenamesWindowTiler(owner);

    /// <summary>The first §2023:13.18.45.3 SR8 violation among the items within a RENAMES range, as the clause of the
    /// diagnostic naming the item and its shape, or null. SR8: "None of the items within the range,
    /// including data-name-2 and data-name-3, if specified, shall be of class object, message-tag, or pointer, a
    /// strongly-typed group item, an item subordinate to a strongly-typed group item, a variable-length data item, or
    /// an occurs-depending table."
    /// <para>the RANGE is §2023:13.18.45.4 GR2's: every entry from data-name-2 through the last entry of data-name-3's
    /// subtree, in declaration order (groups and elementary items alike, a REDEFINES view among them) or, without
    /// THROUGH, data-name-2 and its subordinates (GR1). It is enumerated over the declaration tree, not over storage
    /// offsets, because the offending shapes are exactly the ones storage offsets cannot see: a dynamic-length item
    /// has zero fixed width, and a dynamic-capacity or occurs-depending table's extent is not its declared one.</para>
    /// <para>The strongly-typed arms are enforced with the rest of the strong-type rules they share a sentence
    /// with, <c>CheckStrongTypeDeclarations</c> (§2023:13.18.57.3 SR3, COBOL1532); this screen owns the other three.
    /// The class arm reads §2023:13.18.60.3 SR14's phrase reader, whose five phrases are exactly the usages of classes
    /// object (OBJECT REFERENCE), message-tag (MESSAGE-TAG) and pointer (POINTER, PROGRAM-POINTER,
    /// FUNCTION-POINTER).</para></summary>
    public string? RangeFault(DataItem from, DataItem? thru)
    {
        var order = _order ??= Order();
        if (!order.TryGetValue(from, out int first) || !order.TryGetValue(thru ?? from, out int last)) return null;   // not in this record: reported by the operand resolution
        int next = _barred.BinarySearch((first, ""), Comparer<(int At, string Fault)>.Create(static (a, b) => a.At.CompareTo(b.At)));
        if (next < 0) next = ~next;
        return next < _barred.Count && _barred[next].At <= _end[last] ? _barred[next].Fault : null;

        Dictionary<DataItem, int> Order()
        {
            var places = new Dictionary<DataItem, int>(ReferenceEqualityComparer.Instance);
            Place(owner);
            return places;

            void Place(DataItem d)
            {
                int at = _end.Count;
                places.Add(d, at);
                _end.Add(at);
                if (Barred(d) is { } fault) _barred.Add((at, fault));
                foreach (var child in d.Children) Place(child);
                _end[at] = _end.Count - 1;
            }
        }
    }

    private string? Barred(DataItem d)
    {
        string name = $"'{d.DisplayName}'";
        if (VariableLengthCompatibility.IsVariableLengthDataItem(d))
            return $"{name} is a variable-length data item — "
                + (d.IsDynamicTable ? "a dynamic-capacity table" : "a dynamic-length elementary item")
                + $" ({edition.CiteRuleFrom2014("§2014:8.5.1.8", "§2023:8.5.1.11.1")})";
        if (d.OccursSpec is { DependingOperand: not null })
            return $"{name} is an occurs-depending table";
        if (d is { IsGroup: false, DescriptionRefused: false }
            && (ItemCategory.Sr14PhraseOf(d.Pic?.Usage) ?? ItemCategory.Sr14PhraseOf(d.OwnUsage)) is { } phrase)
            return $"{name} is described with USAGE {phrase} — of class " + phrase switch
            {
                "OBJECT REFERENCE" => "object",
                "MESSAGE-TAG" => "message-tag",
                "POINTER" or "PROGRAM-POINTER" or "FUNCTION-POINTER" => "pointer",
                _ => throw new System.Diagnostics.UnreachableException(
                    $"§2023:13.18.60.3 SR14 phrase '{phrase}' has no §2023:8.5.2 class in the RENAMES SR8 screen"),
            };
        return null;
    }
}
