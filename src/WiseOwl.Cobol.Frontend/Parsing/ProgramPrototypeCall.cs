// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

using Core = CobolParserCore;

/// <summary>
/// Whether the word a CALL statement writes in place of its target is a program-prototype-name, read from the tree parsed so far:
/// the program-prototype format of the CALL statement (§2023:14.9.4.2 Format 2; §2014:14.9.4.1 and §2002:14.8.4.1 Format 3) puts the
/// target and AS in one optional bracket, so <c>CALL program-prototype-name-1</c> is spelled as <c>CALL identifier-1</c> is, and only
/// the declarations tell them apart. Which conditional phrases the statement may own depends on the answer
/// (<see cref="ConditionalPhraseAssociation"/>), and that is asked while the statement is being parsed.
///
/// <para>"Program-prototype-name-1 shall be specified in a program-specifier in the REPOSITORY paragraph" (§2023:14.9.4.3 SR16,
/// §2014:14.9.4.2 SR16, §2002:14.8.4.2 SR14), and the paragraph stands before every procedure division it reaches: the source element's
/// own, or that of an element containing it. The word is looked for from the CALL's source element outward, and a data-name found first
/// is identifier-1: a contained program may give a word its container declares as a prototype to a data item of its own. Out of a
/// contained program only a global name of the container is visible (§2023:13.18.27.4 GR1, GR2). It answers as
/// <c>CallTargetResolver</c> does, which binds the word to the item or the prototype.</para>
/// </summary>
internal static class ProgramPrototypeCall
{
    /// <summary>True when <paramref name="target"/> is one word and that word is a program-prototype-name where it stands.</summary>
    public static bool NamesAPrototype(Core.CallTargetContext target)
    {
        if (target.litProgramName1 is not null || target.Start is not { } word || !ReferenceEquals(word, target.Stop)) return false;
        string name = CobolNames.UpperFold(word.Text);
        bool globalOnly = false;
        for (RuleContext? element = target.Parent; element is not null; element = element.Parent)
        {
            if (element is not ParserRuleContext { children: { } divisions }) continue;
            foreach (var division in divisions)
                if (division is Core.DataDivisionContext data && DeclaresData(data, name, globalOnly)) return false;
            foreach (var division in divisions)
                if (division is Core.EnvironmentDivisionContext environment && SpecifiesProgram(environment, name)) return true;
            globalOnly |= element is Core.NestedProgramContext;
        }
        return false;
    }

    private static bool SpecifiesProgram(Core.EnvironmentDivisionContext environment, string name)
    {
        foreach (var paragraph in environment.configurationSection()?.configurationParagraph() ?? [])
            foreach (var entry in paragraph.repositoryParagraph()?.repositoryEntry() ?? [])
                if (entry.programPrototypeName() is { } specified && CobolNames.UpperFold(specified.GetText()) == name) return true;
        return false;
    }

    private static bool DeclaresData(Core.DataDivisionContext data, string name, bool globalOnly)
    {
        foreach (var section in data.children)
            if (section is ParserRuleContext s && DeclaresData(s, name, globalOnly, global: false)) return true;
        return false;
    }

    /// <summary>Whether the entries directly in <paramref name="container"/> (a section, or a file description entry with its records)
    /// declare the name. An entry of level 1 or 77 is global when it or its file's entry says so, and the entries subordinate to it are
    /// global with it (§2023:13.18.27.4 GR1).</summary>
    private static bool DeclaresData(ParserRuleContext container, string name, bool globalOnly, bool global)
    {
        bool fileIsGlobal = global, recordIsGlobal = global;
        foreach (var child in container.children ?? [])
            switch (child)
            {
                case Core.FileDescriptionEntryContext file:
                    bool says = file.fileDescriptionClauses()?.fileDescriptionClause().Any(c => c.globalClause() is not null) ?? false;
                    if (DeclaresData(file, name, globalOnly, says)) return true;
                    break;
                case Core.DataDescriptionEntryContext entry:
                    if (entry.levelNumber().GetText() is "1" or "01" or "77") recordIsGlobal = fileIsGlobal || SaysGlobal(entry.dataDescriptionBody());
                    if ((recordIsGlobal || !globalOnly) && entry.dataName() is { } declared && CobolNames.UpperFold(declared.GetText()) == name) return true;
                    break;
                case Core.ConstantEntryContext constant:
                    if ((!globalOnly || constant.constantEntryBody().globalClause() is not null) && constant.dataName() is { } named
                        && CobolNames.UpperFold(named.GetText()) == name) return true;
                    break;
                case ParserRuleContext other when DeclaresData(other, name, globalOnly, global):
                    return true;
            }
        return false;
    }

    private static bool SaysGlobal(Core.DataDescriptionBodyContext? body) =>
        body?.constantEntryBody()?.globalClause() is not null
        || (body?.dataDescriptionClauses()?.dataDescriptionClause().Any(c => c.globalClause() is not null) ?? false);
}
