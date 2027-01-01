// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

using Core = CobolParserCore;

/// <summary>
/// The names of the data divisions being parsed, screen-names and the others, kept by the parser as it reads each entry: which
/// word a statement of the source element being parsed writes as a screen-name. A data division precedes its procedure division, so
/// a name is here by the time a statement writes it. <see cref="ConditionalPhraseAssociation"/> asks it which format an ACCEPT or DISPLAY statement is written in:
/// the screen format writes <c>screen-name-1</c> where the device format writes <c>identifier-1</c>
/// (§2023:14.9.1.2 Format 3, §2023:14.9.11.2 Format 2), and only the screen format prints the exception phrases.
/// <para>A source element can write the screen-names of its own screen section; a contained program also those of the
/// GLOBAL screen records of the programs that contain it ("All data-names and screen-names subordinate to a global name
/// are global names", §2023:8.4.6.2.2); a method also those of its factory or instance definition, which is where a class
/// has its screen section ("only in a factory definition or an instance definition, but not in a method definition",
/// §2023:13.9.3 SR1). A name declared nearer hides one declared farther out, whatever the two name: "If the name is declared in
/// source element B, the item in source element B is the referenced item" (§2023:8.4.6.2.1 GR3a). This is the scope
/// <c>SymbolTable.WritesScreenName</c> answers for in the binder.</para>
/// <para>The mnemonic-names of the SPECIAL-NAMES paragraph are kept beside them, for the other operand that selects a format: an ACCEPT or DISPLAY of an environment or
/// command-line device takes the exception phrases as well (<see cref="NamesHostDevice"/>).</para>
/// </summary>
public sealed class ScreenNameScopes
{
    /// <summary>One source element: the names its data division declares, the screen-names among them, those that are global, and
    /// whether its names reach the elements it contains without GLOBAL (a factory or instance definition, for its methods).</summary>
    private sealed class Scope(bool reachesMembers)
    {
        public HashSet<string> Names { get; } = new(CobolNames.Comparer);
        public HashSet<string> Screens { get; } = new(CobolNames.Comparer);
        public HashSet<string> Global { get; } = new(CobolNames.Comparer);
        public bool ReachesMembers => reachesMembers;

        /// <summary>The system-name each mnemonic-name of the element's SPECIAL-NAMES paragraph stands for.</summary>
        public Dictionary<string, string> Mnemonics { get; } = new(CobolNames.Comparer);

        /// <summary>Whether the record the entries now being read belong to is GLOBAL.</summary>
        public bool InGlobalRecord { get; set; }

        /// <summary>Whether an entry of this element's screen section has been read.</summary>
        public bool HasScreenEntry { get; set; }

        /// <summary>Enters <paramref name="name"/>, global when the record it belongs to is.</summary>
        public void Add(string name)
        {
            Names.Add(name);
            if (InGlobalRecord) Global.Add(name);
        }
    }

    private readonly List<Scope> _open = [];

    /// <summary>Whether <paramref name="element"/> is a source element with a data division of its own.</summary>
    public static bool IsSourceElement(Antlr4.Runtime.ParserRuleContext element) =>
        element is Core.ProgramUnitContext or Core.NestedProgramContext or Core.FactoryParagraphContext or Core.ObjectParagraphContext
            or Core.MethodDefinitionContext;

    /// <summary>The parser enters <paramref name="element"/>, a source element.</summary>
    public void Enter(Antlr4.Runtime.ParserRuleContext element) =>
        _open.Add(new Scope(reachesMembers: element is Core.FactoryParagraphContext or Core.ObjectParagraphContext));

    /// <summary>The parser leaves the source element it entered last.</summary>
    public void Exit()
    {
        if (_open.Count > 0) _open.RemoveAt(_open.Count - 1);
    }

    /// <summary>The parser read <paramref name="entry"/>, a data description entry. A record begins at level 1 or 77 and is global when
    /// that entry has the GLOBAL clause, or the file description entry it stands under has ("All data-names and screen-names subordinate
    /// to a global name are global names", §2023:8.4.6.2.2).</summary>
    public void Declare(Core.DataDescriptionEntryContext entry)
    {
        if (_open.Count == 0) return;
        var scope = _open[^1];
        var body = entry.dataDescriptionBody();
        if (entry.levelNumber().Value() is 1 or 77)
            scope.InGlobalRecord = body?.constantEntryBody()?.globalClause() is not null
                || Any(body?.dataDescriptionClauses()?.dataDescriptionClause(), static clause => clause.globalClause() is not null)
                || entry.Parent is Core.FileDescriptionEntryContext file
                    && Any(file.fileDescriptionClauses()?.fileDescriptionClause(), static clause => clause.globalClause() is not null);
        if (entry.dataName().NameOrNull() is { } name) scope.Add(name);
    }

    /// <summary>The parser read <paramref name="entry"/>, a constant entry of the report or the screen section.</summary>
    public void Declare(Core.ConstantEntryContext entry)
    {
        if (_open.Count == 0 || entry.dataName().NameOrNull() is not { } name) return;
        _open[^1].Names.Add(name);
        if (entry.constantEntryBody()?.globalClause() is not null) _open[^1].Global.Add(name);
    }

    /// <summary>The parser read <paramref name="entry"/>. A screen record begins at the section's first entry and at each
    /// entry of level 1, as <c>ScreenSectionBinder</c> cuts the section, and is GLOBAL when that entry has the clause: "If the
    /// GLOBAL clause is specified, the screen-name format of the entry-name clause shall be specified and level-number shall
    /// be 1" (§2023:13.17.3 SR2).</summary>
    public void Declare(Core.ScreenDescriptionEntryContext entry)
    {
        if (_open.Count == 0) return;
        var scope = _open[^1];
        string? name = entry.dataName().NameOrNull();
        if (!scope.HasScreenEntry || entry.levelNumber().Value() == 1)
            scope.InGlobalRecord = entry.levelNumber().Value() == 1 && name is not null
                && Any(entry.screenDescriptionBody()?.screenClause(), static clause => clause.globalClause() is not null);
        scope.HasScreenEntry = true;
        if (name is null) return;
        scope.Screens.Add(name);
        scope.Add(name);
    }

    /// <summary>The parser read <paramref name="entry"/>, a SPECIAL-NAMES entry that gives a system-name a mnemonic-name.</summary>
    public void Declare(Core.ImplementorSwitchEntryContext entry)
    {
        if (entry.cobolWord() is [var system, var mnemonic]) (_open.Count == 0 ? _ofDefinition : _open[^1].Mnemonics)[mnemonic.GetText()] = system.GetText();
    }

    /// <summary>The mnemonic-names of a class or interface definition, whose configuration section stands outside its factory and instance definitions.</summary>
    private readonly Dictionary<string, string> _ofDefinition = new(CobolNames.Comparer);

    /// <summary>Whether <paramref name="word"/>, written in the source element being parsed where ACCEPT and DISPLAY write a mnemonic-name, is a device of the
    /// environment or the command line (<see cref="ImplementorName.Host"/>): the device the nearest declaration of the mnemonic-name gives it, and the
    /// device-name the word itself is where no SPECIAL-NAMES entry in scope declares it.</summary>
    public bool NamesHostDevice(string word)
    {
        string? system = null;
        for (int i = _open.Count - 1; i >= 0 && system is null; i--) system = _open[i].Mnemonics.GetValueOrDefault(word);
        return ImplementorNames.Lookup(system ?? _ofDefinition.GetValueOrDefault(word) ?? word) is { Host: not HostValue.None };
    }

    private static bool Any<T>(T[]? clauses, Predicate<T> writes) => clauses is not null && Array.Exists(clauses, writes);

    /// <summary>Whether <paramref name="reference"/>, written in the source element being parsed, names a screen item: the nearest source
    /// element that declares its name and every qualifier it writes declares the name in its screen section.</summary>
    public bool Names(Core.DataReferenceContext reference)
    {
        return reference.cobolWord()?.GetText() is { } word && Names(word, reference.dataReferenceSuffix());
    }

    /// <summary>Whether <paramref name="word"/>, written without a qualifier in the source element being parsed, names a screen item.</summary>
    public bool Names(string word) => Names(word, []);

    private bool Names(string word, Core.DataReferenceSuffixContext[] suffixes)
    {
        for (int i = _open.Count - 1; i >= 0; i--)
        {
            var scope = _open[i];
            var visible = i == _open.Count - 1 || scope.ReachesMembers ? scope.Names : scope.Global;
            if (!visible.Contains(word)) continue;
            bool reached = true;
            foreach (var suffix in suffixes)
                if (suffix.qualification()?.cobolWord()?.GetText() is { } qualifier && !scope.Names.Contains(qualifier)) reached = false;
            if (reached) return scope.Screens.Contains(word);
        }
        return false;
    }

    /// <summary>A new pass reads the source from its start.</summary>
    public void Clear()
    {
        _open.Clear();
        _ofDefinition.Clear();
    }
}
