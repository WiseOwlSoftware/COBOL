// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.DataDescription;

using Core = CobolParserCore;

/// <summary>
/// What the level-number of a data description entry says about the hierarchy (ISO §2023:13.18.33, §2023:8.5.1.3.2): which entry opens a record,
/// which can have subordinate entries, and the one level-number of a group's immediate members. <see cref="EntryRunWalk"/> asks them of data
/// description entries, and the report and screen sections ask the last of their own entries.
/// </summary>
internal sealed class EntryLevelRules(DataBinder host) : DataDescriptionPart(host)
{
    /// <summary>Does <paramref name="entry"/> write a clause that gives an entry its whole description or its value, so that it is no header of
    /// subordinate entries? Asked of an entry whose level-number is refused, whose place its own clauses must decide.</summary>
    internal static bool DescribesElementaryItem(Core.DataDescriptionEntryContext entry) =>
        (entry.WrittenClauses() & (DataClauseKind.Picture | DataClauseKind.Type | DataClauseKind.SameAs | DataClauseKind.Value)) != DataClauseKind.None;

    /// <summary>The level-number of the entry written after the one at <paramref name="position"/>, when that entry can only be subordinate to
    /// something: 2 through 49, past any condition-name entry and any entry whose own level-number is refused. Null at a record's end.</summary>
    internal static int? LevelOfFirstSubordinate(IReadOnlyList<Core.DataDescriptionEntryContext> run, int position)
    {
        for (int i = position + 1; i < run.Count; i++)
        {
            int level = DataBinder.EntryLevel(run[i]);
            if (level is 1 or 66 or 77 || run[i].dataDescriptionBody().constantEntryBody() is not null) return null;
            if (level is > 1 and <= 49) return level;
        }
        return null;
    }

    /// <summary>COBOL2771 for a record description whose first entry <paramref name="entry"/> has level-number <paramref name="level"/>, 2 through 49.</summary>
    internal void ReportOpensNoRecord(Core.DataDescriptionEntryContext entry, int level) =>
        Edition.Error(DiagnosticCatalog.LevelNumberHierarchy, $"'{WrittenNameOf(entry)}': level-number "
            + $"{level} opens no record — the first entry of a record description shall have level-number 1 "
            + $"({Edition.Edition.CiteRule("§1985:VI.5.7.4 GR1", "§2023:13.11.1, §2023:13.18.33.4 GR1",
                y2002: "§2002:13.10, §2002:13.16.31.3 GR1",
                y2014: "§2014:13.11, §2014:13.18.33.3 GR1")}), and a level-77 item is not itself subdivided "
            + $"({Level77Rule}); a level-number 2 through 49 entry shall follow an entry it can be subordinate to");

    /// <summary>COBOL2771 for a level-77 entry written as the header of subordinate entries, the first of which is <paramref name="below"/>.</summary>
    internal void ReportSubdivided77(Core.DataDescriptionEntryContext entry, Core.DataDescriptionEntryContext below) =>
        Edition.Error(DiagnosticCatalog.LevelNumberHierarchy, $"'{WrittenNameOf(entry)}': level-number 77 identifies an item that is not "
            + $"itself subdivided ({Level77Rule}), but this entry describes no elementary item and the entry of '{WrittenNameOf(below)}' follows "
            + $"it at level-number {below.levelNumber().GetText()}; a group item takes a level-number 1 through 49");

    private string Level77Rule => Edition.Edition.CiteRule("§1985:IV.4.3.2.1", "§2023:8.5.1.3.2", y2002: "§2002:8.5.1.2.1", y2014: "§2014:8.5.1.2.1");

    private static string WrittenNameOf(Core.DataDescriptionEntryContext entry) =>
        entry.Name() is { } name && !CobolNames.Same(name, "FILLER") ? CobolWordRule.WrittenSpelling(entry.dataName(), name) : "FILLER";

    /// <summary>⛔ ISO §2023:8.5.1.3.2's EQUAL-SIBLING RULE, stated once for both walks that build a level-number hierarchy:
    /// "All items that are immediately subordinate to a given group item shall be described using numerically equal
    /// level-numbers greater than the level-number used to describe that group item." <see cref="DataEntryBinder.BindEntries"/> asks
    /// it of a data description entry and <c>ScreenReportLevelNumbers</c> of a report group
    /// description entry (§2023:13.18.33.1 gives level-numbers 1 through 49 the same meaning in both).
    /// <paramref name="memberLevel"/> is the level-number of the group's FIRST immediate member, or null when
    /// <paramref name="level"/> belongs to the first; <paramref name="subject"/> and <paramref name="group"/> name the
    /// entry and its group for the message.</summary>
    internal void ScreenImmediateMemberLevel(int? memberLevel, int level, string subject, string group)
    {
        if (memberLevel is not { } first || first == level) return;
        Edition.Error(DiagnosticCatalog.LevelNumberHierarchy, $"{subject}: level-number {level} is not the level-number "
            + $"{first} of the other items immediately subordinate to {group} — all items immediately subordinate to a "
            + $"given group item shall be described using numerically equal level-numbers ({Edition.Edition.CiteRule("§1985:IV.4.3.2.1", "§2023:8.5.1.3.2",
                y2002: "§2002:8.5.1.2.1",
                y2014: "§2014:8.5.1.2.1")})");
    }
}
