// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

using Core = CobolParserCore;

/// <summary>⛔ THE WORDS ONE SOURCE ELEMENT DECLARES, READ OFF ITS DIVISIONS BEFORE ANYTHING BINDS: a program's own and each method's
/// (<see cref="MethodTier.Words"/>), one mechanism. "If the name is declared in source element B, the item in source element B is the
/// referenced item" (§2023:8.4.6.2.1 GR3a; §2023:11.7.4 GR5 for a method), and the rule has no order in it: an entry written AFTER a
/// reference declares its name all the same. The class tables fill as the entries bind, so a clause that reads a name while they do
/// (a PICTURE repetition, a LINAGE operand, a TYPE clause expanded for a constant's length) would meet a container's GLOBAL name that a
/// later entry of its own element hides. This table answers for the entries still to come: <see cref="NameSet.NearestInNameSet"/> reads
/// it beside the class tables, so every class of name is hidden by one rule at one lookup, whenever it is asked.
/// <para>It holds facts and no symbol: a word's class and line. The element's constant entries are declared by
/// <see cref="ConstantNames"/> and its procedure-names by <see cref="WrittenProcedureNames"/>, both also before anything binds. A
/// VARYING clause's data-name-1 is left out: its definition "may be referenced only within the current entry or a subordinate entry"
/// (§2023:13.18.64.3 SR2).</para>
/// <paramref name="typeDeclared"/> answers a type-name with the type declaration bound under it, and
/// <paramref name="itemsNamed"/> a qualified data-name with the items bound under it: a container's GLOBAL ones, or for a method its object's.</summary>
internal sealed class DeclaredWords(Func<CobolName, DataItem?> typeDeclared, Func<CobolName, IReadOnlyList<string>, IEnumerable<DataItem>> itemsNamed)
{
    /// <summary>One written declaration: its class of the name set, the kind a refusal words it as, and its line.</summary>
    private readonly record struct Word(NameSetClass Class, DeclarationKind Kind, int Line);

    private readonly Dictionary<CobolName, List<Word>> _words = [];

    /// <summary>Whether the element's divisions declare <paramref name="word"/> as anything but a constant-name or a procedure-name.</summary>
    internal bool Declares(CobolName word) => _words.ContainsKey(word);

    /// <summary>The first written declaration of <paramref name="word"/> as one of <paramref name="classes"/>, a fact of this element
    /// (depth 0), or null.</summary>
    internal DeclarationFact? DeclarationOf(CobolName word, NameSetClass classes)
    {
        if (_words.TryGetValue(word, out var declared))
            foreach (var written in declared)
                if ((written.Class & classes) != 0) return new(written.Kind, Line: written.Line);
        return null;
    }

    /// <summary>What an entry takes its subordinates from: the type its TYPE clause names, or the item its SAME AS clause names
    /// (<paramref name="Qualifiers"/>; null for a type).</summary>
    private readonly record struct Source(CobolName Name, IReadOnlyList<string>? Qualifiers, int Line);

    /// <summary>One type declaration as written: the names inside it, and what its entries take their subordinates from.</summary>
    private sealed class TypeBody
    {
        public List<(CobolName Name, Word Word)> Members { get; } = [];
        public List<Source> Sources { get; } = [];
    }

    /// <summary>Reads every word <paramref name="division"/> (an environment or a data division) declares. The names inside a type
    /// declaration "may be referenced only as subordinate items of groups defined using the type-name" (§2023:13.18.58.4 GR1), so they
    /// declare nothing until an entry outside every type declaration names the type, whose subordinates it then has "as though the data
    /// description identified by type-name-1 had been coded in place of the TYPE clause" (§2023:13.18.57.4 GR1). An entry described
    /// SAME AS an item has that item's subordinates too (§2023:13.18.49.4 GR2).</summary>
    internal void Read(ParserRuleContext? division)
    {
        if (division is null) return;
        var bodies = new Dictionary<CobolName, TypeBody>();
        List<Source> sources = [];
        TypeBody? open = null;   // the type declaration the walk is inside
        foreach (var node in ParseTreeWalk.Descendants(division))
            switch (node)
            {
                case Core.DataDescriptionEntryContext entry:
                    bool declaresType = IsTypeDeclaration(entry);
                    if (DataBinder.EntryLevel(entry) is 1 or 77) open = declaresType ? new() : null;
                    if (entry.dataDescriptionBody()?.constantEntryBody() is not null) break;
                    if (declaresType && open is { } body && entry.dataName() is { } type)
                    {
                        Declare(NameKeys.Key(type.GetText()), new(NameSetClass.TypeName, DeclarationKind.TypeName, type.Start.Line));
                        bodies.TryAdd(NameKeys.Key(type.GetText()), body);
                    }
                    else if (DataBinder.EntryLevel(entry) == 88) Name(entry.dataName(), NameSetClass.ConditionName, DeclarationKind.ConditionName);
                    else Name(entry.dataName(), NameSetClass.DataItem, DeclarationKind.DataItem);
                    // data-name-3 is "implicitly defined" by the entry of its table (§2023:13.18.38.3 SR30).
                    Name(DataBinder.CapacityRegisterWord(entry), NameSetClass.CapacityRegister, DeclarationKind.CapacityRegister);
                    break;
                case Core.IndexNameListContext indexes:
                    foreach (var word in indexes.cobolWord()) Name(word, NameSetClass.IndexName, DeclarationKind.IndexName);
                    break;
                case Core.TypeClauseContext clause when clause.cobolWord() is { } named:
                    (open?.Sources ?? sources).Add(new(NameKeys.Key(named.GetText()), Qualifiers: null, named.Start.Line));
                    break;
                case Core.SameAsClauseContext clause when WrittenQualifiedName.Of(clause.dataReference()) is { } copied:
                    (open?.Sources ?? sources).Add(new(NameKeys.Key(copied.Name), copied.QualifierWords, clause.Start.Line));
                    break;
                case Core.ReportDescriptionEntryContext report:
                    open = null;
                    Name(report.reportName(), NameSetClass.ReportName, DeclarationKind.ReportName);
                    break;
                case Core.ReportGroupEntryContext entry:
                    Name(entry.dataName(), NameSetClass.ReportEntry, DeclarationKind.ReportEntry);
                    break;
                case Core.ScreenDescriptionEntryContext entry:
                    open = null;
                    Name(entry.dataName(), NameSetClass.ScreenName, DeclarationKind.ScreenEntry);
                    break;
                case Core.CommunicationDescriptionEntryContext entry:
                    open = null;
                    Name(entry.cdName(), NameSetClass.CdName, DeclarationKind.CdName);
                    foreach (var series in entry.cdSeriesName()) Name(series.dataName(), NameSetClass.DataItem, DeclarationKind.DataItem);
                    break;
                case Core.CdClauseContext clause:   // the data-names a CD's clauses give the fields of its record area (§2002:A.2.1)
                    Name(clause.dataName(), NameSetClass.DataItem, DeclarationKind.DataItem);
                    break;
                case Core.FileControlClauseGroupContext select:
                    Name(select.fileName(), NameSetClass.FileName, DeclarationKind.FileName);
                    break;
                case Core.RecordKeySourcePhraseContext key:
                    Name(key.recordKeyName(), NameSetClass.RecordKeyName, DeclarationKind.RecordKeyName);
                    break;
            }
        DeclareTakenMembers(sources, bodies);

        void Name(ParserRuleContext? written, NameSetClass @class, DeclarationKind kind)
        {
            if (written is null) return;
            string word = written.GetText();
            if (CobolNames.Same(word, "FILLER")) return;
            var declared = new Word(@class, kind, written.Start.Line);
            if (open is null) Declare(NameKeys.Key(word), declared);
            else open.Members.Add((NameKeys.Key(word), declared));
        }
    }

    /// <summary>Declares the members of every type and item an entry outside the type declarations takes its subordinates from
    /// (<paramref name="sources"/>), and of those the types' own entries take theirs from: a type <paramref name="bodies"/> holds as
    /// written, else a type or an item bound already. An item of this element declares its own members where it is written.</summary>
    private void DeclareTakenMembers(List<Source> sources, Dictionary<CobolName, TypeBody> bodies)
    {
        var read = new HashSet<CobolName>();
        for (int i = 0; i < sources.Count; i++)
        {
            var (name, qualifiers, line) = sources[i];
            if (qualifiers is not null)
            {
                if (DeclarationOf(name, NameSetClass.DataItem) is null)
                    foreach (var item in itemsNamed(name, qualifiers)) DeclareMembersOf(item, line);
                continue;
            }
            if (!read.Add(name)) continue;
            if (bodies.TryGetValue(name, out var body))
            {
                foreach (var (member, word) in body.Members) Declare(member, word);
                sources.AddRange(body.Sources);
            }
            else if (typeDeclared(name) is { } declaration) DeclareMembersOf(declaration, line);
        }
    }

    /// <summary>Declares every name subordinate to <paramref name="described"/>, at the line of the clause that brings them.</summary>
    private void DeclareMembersOf(DataItem described, int line)
    {
        foreach (var item in RecordTree.SelfAndDescendantsOf(described))
        {
            if (item.CobolName is { } member && !ReferenceEquals(item, described))
                Declare(NameKeys.Key(member), new(NameSetClass.DataItem, DeclarationKind.DataItem, line));
            foreach (var condition in item.Own88s)
                Declare(NameKeys.Key(condition.Name), new(NameSetClass.ConditionName, DeclarationKind.ConditionName, line));
            foreach (var index in item.IndexNames)
                Declare(NameKeys.Key(index), new(NameSetClass.IndexName, DeclarationKind.IndexName, line));
            if (item.OccursSpec?.CapacityName is { } register)
                Declare(NameKeys.Key(register), new(NameSetClass.CapacityRegister, DeclarationKind.CapacityRegister, line));
        }
    }

    private void Declare(CobolName name, Word word)
    {
        if (!_words.TryGetValue(name, out var declared)) _words[name] = declared = [];
        declared.Add(word);
    }

    private static bool IsTypeDeclaration(Core.DataDescriptionEntryContext entry) =>
        entry.dataDescriptionBody()?.dataDescriptionClauses()?.dataDescriptionClause().Any(static c => c.typedefClause() is not null) == true;
}
