// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Bound.Screens;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.ScreenSection;

using Core = CobolParserCore;

/// <summary>What the entry walk keeps of one screen description entry for the procedure phase: the clauses whose operands are data
/// references, and the item's own description (PICTURE, USAGE, SIGN, JUSTIFIED, BLANK WHEN ZERO), from which the conceptual item of
/// its transfers is made.</summary>
internal sealed class ScreenEntry
{
    public required ScreenItemModel Model { get; init; }
    public required Core.ScreenDescriptionEntryContext Syntax { get; init; }
    public required int Level { get; init; }

    /// <summary>The analyzed PICTURE of an elementary item that has data; null for a group and for an item without data.</summary>
    public PicInfo? Picture { get; init; }
    public bool Justified { get; init; }
    public bool BlankWhenZero { get; init; }

    /// <summary>FROM identifier or literal.</summary>
    public Core.ScreenFromClauseContext? From { get; init; }
    public Core.ScreenToClauseContext? To { get; init; }
    public Core.ScreenUsingClauseContext? Using { get; init; }

    /// <summary>The one literal of the VALUE clause.</summary>
    public Core.ValueClauseOperandContext? Value { get; init; }

    /// <summary>The identifier operands of LINE, COLUMN and the color clauses, in the order of their operand indexes in the record.</summary>
    public List<(Core.DataReferenceContext Reference, ParserRuleContext Clause)> Operands { get; } = [];

    /// <summary>The OCCURS integers of the entry's hierarchy, outermost first; null for one whose OCCURS clause is refused, so its number of
    /// occurrences is not known.</summary>
    public IReadOnlyList<int?> Dimensions { get; init; } = [];
}
