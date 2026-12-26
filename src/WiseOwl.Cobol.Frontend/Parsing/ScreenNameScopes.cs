// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

using Core = CobolParserCore;

/// <summary>
/// The screen-names a statement of the source element being parsed can write, kept by the parser as it reads each screen
/// description entry. A data division precedes its procedure division, so a screen-name is here by the time a statement
/// names it. <see cref="ConditionalPhraseAssociation"/> asks it which format an ACCEPT or DISPLAY statement is written in:
/// the screen format writes <c>screen-name-1</c> where the device format writes <c>identifier-1</c>
/// (§2023:14.9.1.2 Format 3, §2023:14.9.11.2 Format 2), and only the screen format prints the exception phrases.
/// <para>A source element can write the screen-names of its own screen section; a contained program also those of the
/// GLOBAL screen records of the programs that contain it ("All data-names and screen-names subordinate to a global name
/// are global names", §2023:8.4.6.2.2); a method also those of its factory or instance definition, which is where a class
/// has its screen section ("only in a factory definition or an instance definition, but not in a method definition",
/// §2023:13.9.3 SR1). This is the scope <c>DataNames.DeclaresScreenName</c> answers for in the binder.</para>
/// </summary>
public sealed class ScreenNameScopes
{
    /// <summary>One source element: the names its screen section declares, those of them in a GLOBAL record, and whether its
    /// names reach the elements it contains without GLOBAL (a factory or instance definition, for its methods).</summary>
    private sealed class Scope(bool reachesMembers)
    {
        public HashSet<string> Names { get; } = new(CobolNames.Comparer);
        public HashSet<string> Global { get; } = new(CobolNames.Comparer);
        public bool ReachesMembers => reachesMembers;

        /// <summary>Whether the record the entries now being read belong to is GLOBAL.</summary>
        public bool InGlobalRecord { get; set; }

        /// <summary>Whether an entry of this element's screen section has been read.</summary>
        public bool HasEntry { get; set; }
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

    /// <summary>The parser read <paramref name="entry"/>. A screen record begins at the section's first entry and at each
    /// entry of level 1, as <c>ScreenSectionBinder</c> cuts the section, and is GLOBAL when that entry has the clause: "If the
    /// GLOBAL clause is specified, the screen-name format of the entry-name clause shall be specified and level-number shall
    /// be 1" (§2023:13.17.3 SR2).</summary>
    public void Declare(Core.ScreenDescriptionEntryContext entry)
    {
        if (_open.Count == 0) return;
        var scope = _open[^1];
        string? name = entry.dataName().NameOrNull();
        if (!scope.HasEntry || entry.levelNumber().Value() == 1)
            scope.InGlobalRecord = entry.levelNumber().Value() == 1 && name is not null && WritesGlobal(entry);
        scope.HasEntry = true;
        if (name is null) return;
        scope.Names.Add(name);
        if (scope.InGlobalRecord) scope.Global.Add(name);
    }

    private static bool WritesGlobal(Core.ScreenDescriptionEntryContext entry)
    {
        if (entry.screenDescriptionBody()?.screenClause() is { } clauses)
            foreach (var clause in clauses)
                if (clause.globalClause() is not null) return true;
        return false;
    }

    /// <summary>Whether a statement of the source element being parsed can write <paramref name="word"/> as a screen-name.</summary>
    public bool Declares(string word)
    {
        for (int i = _open.Count - 1; i >= 0; i--)
        {
            var scope = _open[i];
            if ((i == _open.Count - 1 || scope.ReachesMembers ? scope.Names : scope.Global).Contains(word)) return true;
        }
        return false;
    }

    /// <summary>A new pass reads the source from its start.</summary>
    public void Clear() => _open.Clear();
}
