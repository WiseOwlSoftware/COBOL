// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

using Core = WiseOwl.Cobol.Frontend.Parsing.CobolParserCore;

/// <summary>The names the procedure division header and the LINKAGE SECTION's entry rules ask of an element's linkage records,
/// before the bind's name tables are complete: the header runs inside the data division's bind (<c>LinkageBinder.CallBindLinkage</c>,
/// <c>OoDataBinder.BindMethodData</c>), so each answer reads the records it is handed, by the table's one name equality
/// (docs/rearchitecture/DESIGN-listing.md section 6.7.1, "Equality of COBOL names is private too").</summary>
public sealed partial class SymbolTable
{
    /// <summary>The level-01 or level-77 LINKAGE SECTION record among <paramref name="linkageRoots"/> that a procedure division
    /// header's USING operand or RETURNING item <paramref name="written"/> names (§2023:14.2.2 SR1: each shall be such an entry);
    /// null when none does, which the header reports. The header is the reference itself, so its occurrence is recorded.</summary>
    internal DataItem? IdentifyHeaderOperand(IEnumerable<DataItem> linkageRoots, Core.DataReferenceContext written)
    {
        var key = NameKeys.Key(written.GetText());
        var item = linkageRoots.FirstOrDefault(r => r.CobolName is { } n && NameKeys.Key(n) == key);
        if (item is not null) RecordData(item, written, report: true);
        return item;
    }
}
