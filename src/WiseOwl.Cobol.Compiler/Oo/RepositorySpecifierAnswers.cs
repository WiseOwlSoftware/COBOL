// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Oo;

using Core = CobolParserCore;

/// <summary>
/// ⛔ THE §2023:12.3.8.3 SR6 / SR9 / SR16 ANSWERS FOR THE REPOSITORY SPECIFIERS OF A COMPILATION GROUP (DESIGN-external-repository §8.4,
/// §8.5; docs/rearchitecture/DESIGN-architecture-review.md §8.3 (13)): whether a CLASS, INTERFACE or PROPERTY specifier
/// written without EXPANDS names something "there shall be information in the external repository" for, asked of the built class table
/// (<see cref="OoClassTable"/>: its name tier and its importer) in the scope of the specifier's source element
/// (<see cref="SourceElementScopes.RepositoryScopeFor"/>). One per bind session (<c>BindSession.RepositoryAnswers</c>), constructed over
/// the table; its state is the questions already asked, so a specifier the source elements that inherit it (§2023:12.3.4 GR1) all see is
/// answered once.
/// </summary>
internal sealed class RepositorySpecifierAnswers(OoClassTable table, SourceElementScopes elements)
{
    /// <summary>⛔ ISO §2023:12.3.8.3 SR6 FOR ONE CLASS-SPECIFIER WITHOUT EXPANDS (DESIGN-external-repository §8.4): "there shall be
    /// information in the external repository for the class" the specifier names — a class the group defines, the standard class
    /// BASE (always there, §2023:16.1), a parameterized definition (an EXPANDS operand, or one the external repository publishes, expanded here or not), the formal of the definition the specifier lies
    /// in, or a class the external repository publishes under the identity <c>literal-1 ?? word</c> (<see cref="ObjectClassNames.ImportClass"/>).
    /// Null when one answers, or the importer refused the question with a finding of its own (REPO-3 … REPO-8, REPO-6); otherwise the
    /// text REPO-1 says was searched. Asked once per specifier (<paramref name="specifier"/>, the entry), however many source elements
    /// inherit it (§2023:12.3.4 GR1).</summary>
    internal string? UnansweredClassSpecifier(Core.RepositoryEntryContext specifier, string word, string? externalized)
    {
        if (!_specifiersAsked.Add(specifier)) return null;
        string identity = externalized ?? word;
        // A parameterized definition or the formal answers before the import is asked; the class is the one the specifier names
        // (ObjectClassNames.ResolveSpecifier, the one word-to-symbol rule).
        if (table.SpecifiesParameterized(word, externalized) || elements.RepositoryScopeFor(specifier).IsFormal(word) || table.Names.ResolveSpecifier(specifier).Class is not null
            || table.Importer?.Skeleton(identity, isInterface: false) is not null
            || table.Importer?.Refused(identity, isInterface: false) == true)
            return null;
        return table.Importer?.Searched(identity, isInterface: false) ?? "no external repository is named";
    }

    /// <summary>ISO §2023:12.3.8.3 SR9 for one interface-specifier without EXPANDS (the twin of
    /// <see cref="UnansweredClassSpecifier"/>): "there shall be information in the external repository for the interface" — one the
    /// group defines, a parameterized definition (an EXPANDS operand), the formal of the definition the specifier lies in, or one the
    /// external repository publishes under <c>literal-2 ?? word</c>. Null when one answers or the importer has reported a finding of
    /// its own; otherwise the text REPO-1 says was searched. Asked once per specifier.</summary>
    internal string? UnansweredInterfaceSpecifier(Core.RepositoryEntryContext specifier, string word, string? externalized)
    {
        if (!_specifiersAsked.Add(specifier)) return null;
        string identity = externalized ?? word;
        if (table.SpecifiesParameterized(word, externalized) || elements.RepositoryScopeFor(specifier).IsFormal(word) || table.Names.ResolveSpecifier(specifier).Interface is not null
            || table.Importer?.Skeleton(identity, isInterface: true) is not null
            || table.Importer?.Refused(identity, isInterface: true) == true)
            return null;
        return table.Importer?.Searched(identity, isInterface: true) ?? "no external repository is named";
    }

    private readonly HashSet<Antlr4.Runtime.ParserRuleContext> _specifiersAsked = new(ReferenceEqualityComparer.Instance);

    /// <summary>The PROPERTY specifiers awaiting <see cref="CheckPropertySpecifiers"/>, each once: a property is "part of one of the
    /// classes or interfaces that are declared in this REPOSITORY paragraph" (§2023:12.3.8.3 SR16), and a class's accessors — a
    /// PROPERTY clause's synthesized pair included — exist only once its data has bound, so the question is asked
    /// when every roster is complete.</summary>
    private readonly List<(Core.RepositoryEntryContext Entry, string Word, string? Externalized)> _propertySpecifiers = [];

    /// <summary>Record a REPOSITORY <c>PROPERTY</c> specifier for <see cref="CheckPropertySpecifiers"/>; the same entry, seen by
    /// the source elements that inherit it (§2023:12.3.4 GR1), is recorded once.</summary>
    internal void DeferPropertySpecifier(Core.RepositoryEntryContext entry, string word, string? externalized)
    {
        if (_propertySpecifiers.All(p => !ReferenceEquals(p.Entry, entry))) _propertySpecifiers.Add((entry, word, externalized));
    }

    /// <summary>⛔ ISO §2023:12.3.8.3 SR16, for every PROPERTY specifier recorded: "a) If literal-4 is specified, there shall be information
    /// in the external repository for the property literal-5 that is part of one of the classes or interfaces that are declared in this
    /// REPOSITORY paragraph" and "b) … for the property property-name-1" otherwise — a class (a definition of the group or an import,
    /// base chain and implemented interfaces included) or an interface (its inherited ones included) of THIS paragraph with an accessor
    /// of the property <c>literal-4 ?? word</c> (DESIGN-external-repository §8.5, determination D-R5). None is REPO-1 at the specifier,
    /// reported through <paramref name="report"/>, which is handed the text of what was searched.</summary>
    internal void CheckPropertySpecifiers(Action<Core.RepositoryEntryContext, string, string?> report)
    {
        foreach (var (entry, word, externalized) in _propertySpecifiers)
        {
            string identity = externalized ?? word;
            var scope = elements.RepositoryScopeFor(entry);
            bool found = false;
            foreach (var other in (entry.Parent as Core.RepositoryParagraphContext)?.repositoryEntry() ?? [])
            {
                // A parameterized definition's own paragraph declares its formals (§2023:11.3.3 SR8): which class or interface each
                // stands for, and so which property it has, is each expansion's (§2023:9.3.12) — whose re-parsed paragraph this rule asks.
                if (other.className() is { } formalClass && other.CLASS() is not null && scope.IsFormal(formalClass.GetText())
                    || other.interfaceName() is { } formalInterface && other.INTERFACE() is not null && scope.IsFormal(formalInterface.GetText()))
                    found = true;
                // A class or interface that was refused, or whose INHERITS clause was, may be the one that has the property: the refusal is there.
                else if ((other.CLASS() is not null || other.INTERFACE() is not null) && table.Names.ResolveSpecifier(other) is var (cls, ifc)
                    && (cls is null && ifc is null || cls is { LineageUndecided: true } || ifc is { ClosureUndecided: true }
                        || cls is not null && ClassHasProperty(cls, identity)
                        || ifc is not null && ObjectClassNames.AccessorAmong(table.Names.AllPrototypes(ifc), identity) != '\0'))
                    found = true;
            }
            if (!found) report(entry, word, externalized);
        }
    }

    private bool ClassHasProperty(OoClassSymbol cls, string property)
    {
        foreach (var c in cls.Lineage())
            if (ObjectClassNames.AccessorAmong(c.Methods.Concat(c.FactoryMethods), property) != '\0') return true;
        return ObjectReferenceFacts.ImplementsClosure(cls, factory: false).Concat(ObjectReferenceFacts.ImplementsClosure(cls, factory: true))
            .Any(i => ObjectClassNames.AccessorAmong(table.Names.AllPrototypes(i), property) != '\0');
    }
}
