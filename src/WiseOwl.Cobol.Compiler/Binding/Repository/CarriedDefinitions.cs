// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Repository;

using Core = CobolParserCore;

/// <summary>
/// ⛔ WHAT A PUBLISHED DEFINITION CARRIES (DESIGN-external-repository §10.5; docs/OO_DESIGN.md, "A copy of an imported class"): the
/// <see cref="CarriedDefinition"/> of a class this group publishes, and the one resolution of a class-specifier or interface-specifier
/// that a carried definition records, which a skeleton's carries too (<c>ExpansionPlacementPass</c>). A class carries its definition when
/// its module is compiled with <c>--repository-definitions on</c> (the design's R1), so that a module compiled later can bind
/// it again as a copy in a subclass of several superclasses (§2002:9.3.9).
/// </summary>
internal static class CarriedDefinitions
{
    /// <summary>The definition the class <paramref name="definition"/> carries: its text (<see cref="SkeletonText"/>), the resolution of every
    /// class-specifier and interface-specifier of its own REPOSITORY paragraph, and the <see cref="CompileState"/> at its first line. Null,
    /// with warning COBOL9437 at the first token compiled under another state, when a directive written inside the definition changes
    /// the state part of it is compiled under: a carried definition states one state, and its text holds no directive line.</summary>
    public static CarriedDefinition? OfClass(Core.ClassDefinitionContext definition, OoClassTable table, SourceElementScopes elements,
        CompileInputs inputs, EditionContext edition)
    {
        var state = inputs.At(definition.Start.Line);
        if (FirstTokenUnder(definition, inputs, state) is { } other)
        {
            using var _ = edition.At(other);
            string name = definition.classIdParagraph().className(0).GetText();
            edition.Warning(DiagnosticCatalog.RepositoryDefinitionWithheld,
                $"class '{name}' is published without its definition (--repository-definitions on): a compiler directive written inside it, "
                + $"before line {other.Line}, changes the state the rest of it is compiled under, and a carried definition states one state "
                + "for the whole definition, so a later compilation could not copy it as it was compiled "
                + $"({edition.Edition.CiteRuleFrom2002("§2002:9.3.9", "§2023:9.3.9", y2014: "§2014:9.3.9")})");
            return null;
        }
        return new CarriedDefinition(SkeletonText.Of(definition),
            new RecordList<ResolutionRecord>([.. RepositoryScope.SpecifierEntries(definition.environmentDivision()).Select(s => Resolution(table, elements, s))]),
            state);
    }

    /// <summary>What the class-specifier or interface-specifier <paramref name="specifier"/> of a carried definition's own REPOSITORY paragraph
    /// stands for: its word, whether it is an interface-specifier, and the externalized name of the class or interface it names (ISO
    /// §2023:12.3.8.4 GR2: the literal, else the word), the one the group resolved it to, else the one it states.</summary>
    public static ResolutionRecord Resolution(OoClassTable table, SourceElementScopes elements, Core.RepositoryEntryContext specifier)
    {
        bool isInterface = specifier.INTERFACE() is not null;
        string word = specifier.className()?.GetText() ?? specifier.interfaceName()!.GetText();
        var (cls, iface) = table.Names.ResolveSpecifier(specifier);
        return new ResolutionRecord(word, isInterface, cls?.ExternalizedName ?? iface?.ExternalizedName ?? WrittenIdentity(elements, specifier));
    }

    /// <summary>The identity a specifier states when nothing answers it: its AS literal, else its word (ISO §2023:12.3.8.4 GR2).</summary>
    public static string WrittenIdentity(SourceElementScopes elements, Core.RepositoryEntryContext specifier)
    {
        var scope = elements.RepositoryScopeFor(specifier);
        string word = specifier.className()?.GetText() ?? specifier.interfaceName()!.GetText();
        string? ext = null;
        if (specifier.className() is not null) scope.ClassTarget(word, out ext);
        else scope.InterfaceTarget(word, out ext);
        return ext ?? word;
    }

    /// <summary>The first token of <paramref name="definition"/> whose line is compiled under a state other than <paramref name="state"/>, or
    /// null when every line of it is compiled under that state. Only a line a token starts on is asked: a state is what a token is bound under.</summary>
    private static IToken? FirstTokenUnder(ParserRuleContext definition, CompileInputs inputs, CompileState state)
    {
        int line = definition.Start.Line;
        foreach (var token in Tokens(definition))
        {
            if (token.Line == line) continue;
            line = token.Line;
            if (inputs.At(line) != state) return token;
        }
        return null;
    }

    /// <summary>The tokens of <paramref name="root"/>, in order.</summary>
    private static IEnumerable<IToken> Tokens(IParseTree root)
    {
        var pending = new Stack<IParseTree>();
        pending.Push(root);
        while (pending.TryPop(out var node))
        {
            if (node is ITerminalNode terminal)
            {
                if (terminal.Symbol.Type != TokenConstants.EOF) yield return terminal.Symbol;
                continue;
            }
            for (int i = node.ChildCount - 1; i >= 0; i--) pending.Push(node.GetChild(i));
        }
    }
}
