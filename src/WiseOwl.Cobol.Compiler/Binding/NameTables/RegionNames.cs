// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>The entries of one record or table <paramref name="region"/>, itself included, by their data-names: what a clause or a statement whose operands are confined to it asks of every
/// operand (the RENAMES entries of a record, the KEY phrases of a table, a SORT of a table). The tree walk, not the name index, because a TYPEDEF template's members are off the name index
/// (§2023:13.18.58.4 GR1), taken once for all of the operands. An instance is made by the one who asks, once the entries stand.</summary>
internal sealed class RegionNames(DataItem region)
{
    private ILookup<string, DataItem>? _named;

    /// <summary>The record or table.</summary>
    public DataItem Region => region;

    /// <summary>The entries of <paramref name="name"/>, in the order written.</summary>
    public IEnumerable<DataItem> Named(string name) =>
        (_named ??= RecordTree.SelfAndDescendantsOf(region).ToLookup(static n => n.CobolName ?? "", CobolNames.Comparer))[name];
}
