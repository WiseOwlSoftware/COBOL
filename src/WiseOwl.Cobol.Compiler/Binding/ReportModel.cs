// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>An entry that carries a SOURCE or VALUE clause and no SUM clause (ISO §2023:13.18.54.4 GR6 — "the value added
/// is that of the operand of the SOURCE or VALUE clause"), printable or not.
/// <see cref="Category"/> is its PICTURE's category, which SR4's "numeric data item" asks.</summary>
public sealed class ReportSourceFamily : ReportEntryFamily
{
    /// <summary>The category of the entry's PICTURE, read off the item the entry describes (<see cref="ReportEntry.Item"/>);
    /// null when it has none or none that analyzed.</summary>
    public PicCategory? Category => Entry.Item?.Pic?.Category;
}
