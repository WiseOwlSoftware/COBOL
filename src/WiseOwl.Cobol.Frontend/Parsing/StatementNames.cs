// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>⛔ THE ONE SPELLING OF A STATEMENT'S NAME FROM ITS RULE (kb/Work PB6453): <c>ifStatement</c> → IF,
/// <c>goToStatement</c> → GO TO. The parse-error diagnoses name statements by it, and so does the re-simulation walk that
/// finds the statement an empty block belongs to (<see cref="ResimulationWalk.EmptyBlockOwner"/>).</summary>
internal static class StatementNames
{
    /// <summary>The name of the statement whose rule is <paramref name="rule"/> (a rule name ending in
    /// <see cref="ParserGrammarFacts.StatementSuffix"/>).</summary>
    public static string OfRule(string rule) => SplitCamelCase(rule[..^ParserGrammarFacts.StatementSuffix.Length]).ToUpperInvariant();

    /// <summary>The statement's name as the standard names it: from its rule (<c>ifStatement</c> → IF), and where
    /// the grammar spells a statement's formats as rules of their own under a statement rule (<c>setStatement</c> →
    /// <c>setIndexStatement</c>, one per SET format), the rule that dispatches them (SET, never SET INDEX).</summary>
    public static string Of(ParserRuleContext context)
    {
        while (context.Parent is ParserRuleContext parent && ParserGrammarFacts.IsStatementRule(parent.RuleIndex)) context = parent;
        return OfRule(CobolParserCore.ruleNames[context.RuleIndex]);
    }

    /// <summary>The name of the innermost statement open around <paramref name="context"/>, or null where none is
    /// (a period ending a data entry or a header names no statement).</summary>
    public static string? OpenAround(ParserRuleContext? context)
    {
        for (var c = context; c is not null; c = c.Parent as ParserRuleContext)
            if (ParserGrammarFacts.IsStatementRule(c.RuleIndex)) return Of(c);
        return null;
    }

    /// <summary>The name of the statement <paramref name="context"/> is, or of the innermost one around it, for a message
    /// (<c>EVALUATE</c>, <c>PERFORM</c>; <see cref="Of"/>); a context no statement holds is named for its own rule.</summary>
    public static string Owning(ParserRuleContext context)
        => OpenAround(context) ?? SplitCamelCase(CobolParserCore.ruleNames[context.RuleIndex]).ToUpperInvariant();

    /// <summary>A rule name's words: a space before each upper-case letter after the first (<c>goTo</c> → <c>go To</c>).</summary>
    private static string SplitCamelCase(string name)
    {
        var sb = new System.Text.StringBuilder(name.Length + 4);
        foreach (char c in name)
        {
            if (char.IsUpper(c) && sb.Length > 0) sb.Append(' ');
            sb.Append(c);
        }
        return sb.ToString();
    }
}
