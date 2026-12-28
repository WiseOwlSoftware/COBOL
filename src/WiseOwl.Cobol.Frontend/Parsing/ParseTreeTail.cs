// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>The construct a parse-tree node ended with: its last child, when that is a rule context (the
/// error strategy, the offending position and the conditional-phrase association all walk down it).</summary>
internal static class ParseTreeTail
{
    /// <summary>The last child when it is a rule context; null when it is a token (nothing to the right of a token
    /// can be a just-completed statement). Shared with ConditionalPhraseAssociation.UnownedPhraseMessage.</summary>
    public static ParserRuleContext? LastRuleChild(ParserRuleContext c) =>
        c.ChildCount > 0 ? c.GetChild(c.ChildCount - 1) as ParserRuleContext : null;

    /// <summary>The last child that wrote something, when it is a rule context: <see cref="LastRuleChild"/> past the
    /// trailing rule contexts that matched no token. Every statement that owns conditional phrases ends in its
    /// <c>conditionalPhrases</c>, which the parser enters (and so adds) even when no phrase is written; a walk that asks
    /// which construct ended immediately before the offending token must look past it (ACCEPT's
    /// <c>acceptSource</c> and DISPLAY's <c>displayUpon</c> are followed by it). UnownedPhraseMessage keeps
    /// <see cref="LastRuleChild"/>: the empty phrase loop is the ended statement it is looking for.</summary>
    public static ParserRuleContext? LastWrittenRuleChild(ParserRuleContext c)
    {
        for (int i = c.ChildCount - 1; i >= 0; i--)
            if (c.GetChild(i) is not ParserRuleContext { ChildCount: 0 })
                return c.GetChild(i) as ParserRuleContext;
        return null;
    }

    /// <summary>What <paramref name="context"/> and each rule around it ended with, down to the last (<see cref="LastWrittenRuleChild"/>), innermost first and each once: the descent from a rule
    /// around another meets that one's own.</summary>
    public static IEnumerable<ParserRuleContext> LastWrittenRulesAround(ParserRuleContext? context)
    {
        var met = new HashSet<ParserRuleContext>(ReferenceEqualityComparer.Instance);
        for (var c = context; c is not null; c = c.Parent as ParserRuleContext)
            for (var d = LastWrittenRuleChild(c); d is not null && met.Add(d); d = LastWrittenRuleChild(d))
                yield return d;
    }

    /// <summary>The last child of <paramref name="c"/> that wrote something before <paramref name="token"/>, when it is a rule context,
    /// past a separator period: what a separator period before the token ended, wherever the parse went from there (a
    /// construct the parse opened at the token is passed over).</summary>
    public static ParserRuleContext? LastRuleChildBefore(ParserRuleContext c, IToken token)
    {
        for (int i = c.ChildCount - 1; i >= 0; i--)
            switch (c.GetChild(i))
            {
                case ParserRuleContext { ChildCount: 0 }:
                case ParserRuleContext { Start: { } start } when start.TokenIndex >= token.TokenIndex:
                case Antlr4.Runtime.Tree.ITerminalNode { Symbol: { } symbol } when symbol.Type == CobolLexer.DOT || symbol.TokenIndex >= token.TokenIndex:
                    continue;
                case var child:
                    return child as ParserRuleContext;
            }
        return null;
    }
}
