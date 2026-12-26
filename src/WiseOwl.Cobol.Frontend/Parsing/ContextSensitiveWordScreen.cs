// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Misc;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>The context-sensitive words of ISO §2023:8.10 that the parse read as names (<see cref="CobolParserCoreBase.ContextWords"/>).</summary>
internal sealed class ContextSensitiveWordScreen(CobolParserCoreBase parser)
{
    /// <summary>How many tokens before a context-sensitive word the reading of its construct starts at the earliest
    /// (<see cref="ContextWordConstruct"/>): the longest run a format prints before a keyword a name can stand for is a few words, and an
    /// EVALUATE with thousands of statements before its last WHEN is not read again for each word of it.</summary>
    private const int MaxTokensBeforeAContextWord = 128;

    internal void HoldNameToItsFormat()
    {
        if (parser.Context is CobolParserCore.CobolWordContext { exception: null, Start: { } word } && ContextWordOf(word) is { } entry
            && !parser.ErrorHandler.InErrorRecoveryMode(parser) && ContextWordConstruct(word) is { } construct
            && ResimulationWalk.TakesAsKeyword(parser, construct, word, t => ContextWordOf(t) is not null))
        {
            // The speculative SLL pass reports nothing: it bails, and the authoritative pass reads the source again.
            if (parser.ErrorHandler is BailErrorStrategy) throw new ParseCanceledException();
            parser.NotifyParseError(word, new ParseError(Diagnostics.DiagnosticDescriptors.COBOL9600.Code, ContextWordIsKeywordMessage(word, entry)), null);
        }
    }

    /// <summary>The §2023:8.10 row of the word <paramref name="token"/> spells, where the edition lists it: a synonym a
    /// <c>&gt;&gt;COBOL-WORDS</c> directive made reads as its original, and a word one removed is a user-defined word (§2023:7.3.10.4).</summary>
    internal ContextSensitiveWordEntry? ContextWordOf(IToken token) =>
        (token.Type == CobolLexer.IDENTIFIER && !parser.CobolWords.IsEmpty ? parser.CobolWords.Resolve(token.Text) : token.Text) is { } word
            ? ContextSensitiveWords.FindAt(word, parser.Edition)
            : null;

    /// <summary>The outermost rule on the parser's stack, up to the construct that is the word's general format
    /// (<see cref="ParserGrammarFacts.IsFormatRule"/>), that starts within <see cref="MaxTokensBeforeAContextWord"/> of the word; null
    /// where no format holds the word (a paragraph-name).</summary>
    private ParserRuleContext? ContextWordConstruct(IToken word)
    {
        ParserRuleContext? within = null;
        for (var c = parser.Context; c is not null; c = c.Parent as ParserRuleContext)
        {
            if (c.Start is { } start && word.TokenIndex - start.TokenIndex <= MaxTokensBeforeAContextWord) within = c;
            if (ParserGrammarFacts.IsFormatRule(c.RuleIndex)) return within;
        }
        return null;
    }

    private string ContextWordIsKeywordMessage(IToken word, ContextSensitiveWordEntry entry) =>
        $"'{word.Text}' is a keyword here, not a user-defined word: {entry.Word} is a context-sensitive word ({entry.Context}), the general "
        + "format permits the keyword at this position, and what follows does not complete the format with it "
        + $"({parser.Edition.CiteRuleFrom2002("§2002:8.10", "§2023:8.10", y2014: "§2014:8.10")}: \"If a context-sensitive word is used where the "
        + "context-sensitive word is permitted in the general format, the word is treated as a keyword\").";
}
