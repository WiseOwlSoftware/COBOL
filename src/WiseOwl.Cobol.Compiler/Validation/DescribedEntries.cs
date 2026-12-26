// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Validation;

/// <summary>What each data description and report group entry described, the binders' own record of it: the completed description, which
/// the FLAG rules read instead of the clauses written on the entry (a TYPE clause's description is the item's, §2023:13.18.57.4 GR1). The
/// records of every binder of the group (<see cref="DescriptionDemand"/>) are read as one: an entry and a VALUE operand belong to the one
/// binder that read them.</summary>
internal sealed class DescribedEntries(IReadOnlyList<DescriptionDemand> demands)
{
    public DataItem? ItemOf(CobolParserCore.DataDescriptionEntryContext entry) => First(demand => demand.ItemOf(entry));

    public PicInfo? ReportPictureOf(CobolParserCore.ReportGroupEntryContext entry) => First(demand => demand.ReportPictureOf(entry));

    public string? ValueTextOf(CobolParserCore.ValueClauseOperandContext operand) => First(demand => demand.ValueTextOf(operand));

    private T? First<T>(Func<DescriptionDemand, T?> read) where T : class
    {
        foreach (var demand in demands)
            if (read(demand) is { } found) return found;
        return null;
    }
}
