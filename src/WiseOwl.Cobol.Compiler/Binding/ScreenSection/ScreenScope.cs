// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.ScreenSection;

using Core = CobolParserCore;

/// <summary>
/// The screen records one source element declares (docs/rearchitecture/DESIGN-screen-facility.md section 3.3) and what a reference to a
/// screen-name asks. <see cref="ScreenSectionBinder"/> is the only writer of the records; <see cref="ScreenTransferBinder"/> adds each
/// item's transfers in the procedure phase, before the first statement binds.
/// </summary>
public sealed class ScreenScope
{
    /// <summary>The screen records in source order.</summary>
    public IReadOnlyList<ScreenModel> Declared => _declared;
    private readonly List<ScreenModel> _declared = [];

    /// <summary>What the entry walk kept of each entry for the procedure phase, in source order.</summary>
    internal List<ScreenEntry> Entries { get; } = [];

    internal void Add(ScreenModel record) => _declared.Add(record);

    /// <summary>How many containment levels out <paramref name="record"/> is declared: 0 for a record of this element, n for a GLOBAL
    /// record of its n-th containing program (§2023:13.18.27.4 GR1, GR2). A GLOBAL record is one engine, a member of the program that
    /// declares it, so the lowering reaches it that many programs out.</summary>
    public int Depth(ScreenModel record) => _inherited.TryGetValue(record, out int depth) ? depth : 0;
    private readonly Dictionary<ScreenModel, int> _inherited = new(ReferenceEqualityComparer.Instance);

    /// <summary>A GLOBAL record of the containing program <paramref name="depth"/> levels out, which this element can name.</summary>
    internal void Inherit(ScreenModel record, int depth) => _inherited[record] = depth;

    /// <summary>The entry an item was built from.</summary>
    internal ScreenEntry EntryOf(ScreenItemModel item) => _byItem[item];
    private readonly Dictionary<ScreenItemModel, ScreenEntry> _byItem = new(ReferenceEqualityComparer.Instance);

    internal void Register(ScreenEntry entry)
    {
        Entries.Add(entry);
        _byItem[entry.Model] = entry;
    }

    /// <summary>The items a qualified-screen-name names (§2023:8.4.2.2.2 format 5): those named <paramref name="name"/> whose
    /// containing entries bear <paramref name="qualifiers"/> in the order written, innermost first, each at a higher level than the
    /// one before. One item is the reference; none is an undefined name; several is an ambiguous one. The records of this element
    /// are asked first, then the GLOBAL records of each containing program, nearest first: "the item in source element B is the
    /// referenced item" (§2023:8.4.6.2.1 GR3).</summary>
    public IReadOnlyList<ScreenItemModel> Resolve(string name, IReadOnlyList<string> qualifiers)
    {
        List<ScreenItemModel> found = [];
        foreach (var record in _declared) Matching(record, name, qualifiers, found);
        foreach (var tier in _inherited.GroupBy(pair => pair.Value).OrderBy(tier => tier.Key))
        {
            if (found.Count > 0) break;
            foreach (var (record, _) in tier) Matching(record, name, qualifiers, found);
        }
        return found;
    }

    private static void Matching(ScreenModel record, string name, IReadOnlyList<string> qualifiers, List<ScreenItemModel> found)
    {
        static bool Same(string? own, string written) => own is not null && NameKeys.Key(own).Equals(NameKeys.Key(written));
        foreach (var item in record.Items)
        {
            if (!Same(item.Name, name)) continue;
            int parent = item.Spec.Parent;
            bool matches = true;
            foreach (var qualifier in qualifiers)
            {
                while (parent >= 0 && !Same(record.Items[parent].Name, qualifier)) parent = record.Items[parent].Spec.Parent;
                if (parent < 0) { matches = false; break; }
                parent = record.Items[parent].Spec.Parent;
            }
            if (matches) found.Add(item);
        }
    }
}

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
