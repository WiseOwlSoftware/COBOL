// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Symbols;
using WiseOwl.Cobol.Frontend.Common;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>What a VARYING clause's data-name-1 is, declared in one report group description entry or data description entry (ISO §2023:13.18.64.3
/// SR2).</summary>
internal enum VaryingCounterDeclaration
{
    /// <summary>Declared: no other counter of the entry, and none of an entry above it, carries the name.</summary>
    Declared,
    /// <summary>A second counter of the same name in the same entry.</summary>
    TwiceInEntry,
    /// <summary>A counter of an entry this one is subordinate to carries the name.</summary>
    DeclaredAbove,
}

/// <summary>The walk of <see cref="ReportNames.VaryingCountersOf"/>: the counters of the entries above the current one, and of the current
/// one, by name. A counter declared without conflict joins <see cref="ReportModel.VaryingNames"/> once.</summary>
internal sealed class VaryingCounterNames(ElementEntries entries, ReportModel model)
{
    private readonly List<(int Level, CobolName Name)> _enclosing = [];
    private readonly List<CobolName> _own = [];

    /// <summary>The walk reaches an entry of <paramref name="level"/>: the entries at that level or deeper are not above it.</summary>
    public void BeginEntry(int level)
    {
        _enclosing.RemoveAll(c => c.Level >= level);
        _own.Clear();
    }

    /// <summary>Declare one data-name-1 of the current entry's VARYING clause, <paramref name="word"/>: the counter's entry stands at
    /// it (a refused second declaration is a declaration too, and is entered).</summary>
    public VaryingCounterDeclaration Declare(Frontend.Parsing.CobolParserCore.CobolWordContext word)
    {
        string name = word.GetText();
        entries.Enter(NameClass.ReportVarying, name, NameKeys.PositionOf(word.Start), word);
        var key = NameKeys.Key(name);
        var verdict = _own.Contains(key) ? VaryingCounterDeclaration.TwiceInEntry
            : _enclosing.Any(c => c.Name == key) ? VaryingCounterDeclaration.DeclaredAbove
            : VaryingCounterDeclaration.Declared;
        if (verdict == VaryingCounterDeclaration.Declared) model.VaryingNames.TryAdd(name, ExpansionToken.CursorOf(word.Start));
        _own.Add(key);
        return verdict;
    }

    /// <summary>The first counter of the current entry, as declared, that <paramref name="referenced"/> finds written (§2023:13.18.64.3
    /// SR3: "Data-name-1 shall not be referenced in arithmetic-expression-1 of the same VARYING clause").</summary>
    public string? OwnCounterWhere(Func<string, bool> referenced) =>
        _own.Select(static n => n.Word).FirstOrDefault(referenced);

    /// <summary>The current entry, of <paramref name="level"/>, is done: its counters are above the entries subordinate to it.</summary>
    public void EndEntry(int level) => _enclosing.AddRange(_own.Select(n => (level, n)));

    /// <summary>Declare one data-name-1 of a data description entry's VARYING clause (the VALIDATE leg, §2023:13.18.64.3 SR2), <paramref name="word"/>,
    /// against <paramref name="own"/>, the counters the clause declared before it, and <paramref name="enclosing"/>, those of the entries the entry is
    /// subordinate to: the same verdicts as a report group description entry's (<see cref="Declare"/>), over the walk the data division's entries
    /// already carry. <paramref name="declares"/> is false for a copy a TYPE or SAME AS clause made of the clause: the word declares the name once,
    /// where it is written, and the copy's conflicts are asked all the same.</summary>
    public static VaryingCounterDeclaration DeclareInDataEntry(ElementEntries entries, Frontend.Parsing.CobolParserCore.CobolWordContext word,
        IEnumerable<string> own, IEnumerable<string> enclosing, bool declares)
    {
        string name = word.GetText();
        if (declares) entries.Enter(NameClass.ReportVarying, name, NameKeys.PositionOf(word.Start), word);
        var key = NameKeys.Key(name);
        return own.Any(n => NameKeys.Key(n) == key) ? VaryingCounterDeclaration.TwiceInEntry
            : enclosing.Any(n => NameKeys.Key(n) == key) ? VaryingCounterDeclaration.DeclaredAbove
            : VaryingCounterDeclaration.Declared;
    }
}
