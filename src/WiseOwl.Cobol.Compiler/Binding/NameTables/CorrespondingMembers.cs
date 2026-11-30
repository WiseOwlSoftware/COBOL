// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>The pairing of a CORRESPONDING statement (§2023:14.7.6): the subordinates of two resolved groups are paired by their
/// declared data-names, at one qualification level at a time, so the names are compared by the table's key
/// (docs/rearchitecture/DESIGN-listing.md section 6.7.1, "Equality of COBOL names is private too"). No written name is resolved:
/// both operands were identified where they were written.
/// <para>The members of one operand's qualification level, by data-name, each list in the order given.</para></summary>
internal sealed class CorrespondingMembers<T>
{
    private readonly Dictionary<CobolName, List<T>> _byName = [];

    internal CorrespondingMembers(IEnumerable<T> members, Func<T, DataItem> itemOf)
    {
        foreach (var m in members)
        {
            var key = NameKeys.Key(itemOf(m).CobolName!);
            if (!_byName.TryGetValue(key, out var list)) _byName[key] = list = [];
            list.Add(m);
        }
    }

    /// <summary>The members named as <paramref name="item"/> is; null when none is.</summary>
    public IReadOnlyList<T>? NamedAs(DataItem item) => _byName.GetValueOrDefault(NameKeys.Key(item.CobolName!));
}
