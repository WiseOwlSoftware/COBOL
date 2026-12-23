// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Frozen;
using Antlr4.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>⛔ THE ONE SPELLING OF A STATEMENT'S NAME FROM ITS RULE, the name §2023:14.5.1 Table 12 gives it: <c>ifStatement</c> → IF,
/// <c>goToStatement</c> → GO TO. The binder's statement names are these (<c>Table12StatementNames</c>), the parse-error diagnoses name statements by it, and so does the re-simulation walk that
/// finds the statement an empty block belongs to (<see cref="ResimulationWalk.EmptyBlockOwner"/>).</summary>
public static class StatementNames
{
    /// <summary>The name of the statement whose rule is <paramref name="rule"/> (a rule name ending in
    /// <see cref="ParserGrammarFacts.StatementSuffix"/>, or an alternative of <c>statement</c> named without it).</summary>
    public static string OfRule(string rule)
    {
        string stem = rule.EndsWith(ParserGrammarFacts.StatementSuffix, StringComparison.Ordinal) ? rule[..^ParserGrammarFacts.StatementSuffix.Length] : rule;
        return Irregular.TryGetValue(stem, out string? name) ? name : SplitCamelCase(stem).ToUpperInvariant();
    }

    /// <summary>The rules whose NAME differs from their Table 12 row, never a rule whose projection already matches: a rule for one
    /// format of a statement (DELETE FILE, SEARCH ALL, ACCEPT MESSAGE COUNT), and a rule whose affix tells it from another in the
    /// grammar (the messaging, communication, VALIDATE, COMMIT and ROLLBACK arms).</summary>
    private static readonly FrozenDictionary<string, string> Irregular = new Dictionary<string, string>
    {
        ["acceptMessageCount"] = "ACCEPT",    // ISO/IEC 1989:2002 A.2.1 — the communication facility's format of ACCEPT
        ["communicationReceive"] = "RECEIVE", // ISO/IEC 1989:2002 A.2.5
        ["communicationSend"] = "SEND",       // ISO/IEC 1989:2002 A.2.6
        ["deleteFile"] = "DELETE",            // §2023:14.9.10.1
        ["searchAll"] = "SEARCH",             // §2023:14.9.37
        ["messagingReceive"] = "RECEIVE",     // §2023:14.9.31
        ["messagingSend"] = "SEND",           // §2023:14.9.38
        ["validateFacility"] = "VALIDATE",
        ["commitFacility"] = "COMMIT",
        ["rollbackFacility"] = "ROLLBACK",
    }.ToFrozenDictionary(StringComparer.Ordinal);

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
