// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// The words TALLY of a text: the special register of other compilers (<c>ExtensionIds.Tally</c>) in a program that gives the word no meaning of its own.
/// No edition reserves the word, so a declaration of any kind, in the program or in one it contains, makes it the program's: a word outside a
/// procedure division, or a paragraph's or section's header in one.
/// </summary>
public static class TallyWords
{
    /// <summary>One occurrence, and whether it declares something.</summary>
    public readonly record struct Occurrence(IToken Word, bool Declares);

    /// <summary>The occurrences in <paramref name="tokens"/>, in order.</summary>
    internal static IReadOnlyList<Occurrence> Find(IList<IToken> tokens)
    {
        List<Occurrence>? found = null;
        IToken? candidate = null;
        int division = 0, previous = CobolLexer.DOT;
        bool afterPeriod = false;
        foreach (var token in tokens)
        {
            if (token.Channel != TokenConstants.DefaultChannel) continue;
            if (candidate is { } word)
            {
                bool header = afterPeriod && token.Type is CobolLexer.DOT or CobolLexer.SECTION;
                (found ??= []).Add(new(word, division != CobolLexer.PROCEDURE || header));
                candidate = null;
            }
            if (token.Type == CobolLexer.DIVISION) division = previous;
            else if (token.Type == CobolLexer.IDENTIFIER && CobolKeywords.Same(token.Text, NonstandardExtensionRegister.TallyRegister))
                (candidate, afterPeriod) = (token, previous == CobolLexer.DOT);
            previous = token.Type;
        }
        return found ?? [];
    }

    /// <summary>The references to the register in <paramref name="program"/>, an outermost source unit: none when it or a program it contains declares the word.</summary>
    public static IReadOnlyList<IToken> ReferencesIn(ParserRuleContext program)
    {
        RuleContext root = program;
        while (root.Parent is { } parent) root = parent;
        if (root is not CobolParserCore.CompilationGroupContext { TallyWords: { Count: > 0 } words } || program.Stop is null) return [];
        List<IToken> references = [];
        foreach (var (word, declares) in words)
        {
            if (word.TokenIndex < program.Start.TokenIndex || word.TokenIndex > program.Stop.TokenIndex) continue;
            if (declares) return [];
            references.Add(word);
        }
        return references;
    }
}
