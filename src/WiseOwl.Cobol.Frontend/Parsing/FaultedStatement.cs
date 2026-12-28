// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// The statement a prediction died inside, by its first token and the token that ends it: the one that the parse sets aside, so that
/// everything around it is read as the source wrote it.
/// <para>A decision far before a fault reads ahead to it: the loop of the block a READ's AT END phrase begins, the ELSE of an IF, the
/// phrases of an ADD. Each such decision fails where the fault stands, although nothing is wrong where the decision is made, and a rule
/// that fails returns: the statements around the fault would all be ended before it, and their remaining phrases and terminators
/// would meet no open statement. No record of what was ended can give back every phrase and terminator to its statement, since the
/// parse then nests the rest of the sentence otherwise than the source does. So the decision is made again with the faulted statement
/// read as a CONTINUE statement, "a no operation statement" (ISO §2023:14.9.9.1), and the nesting is the source's.</para>
/// <para>Only a statement no explicit scope terminator closes is set aside. One that has a terminator holds phrases and statements of its
/// own, whose faults are reported too, so the recovery leaves it and its phrases stay its own (<see cref="RecoveryLedger"/>).</para>
/// </summary>
internal readonly record struct FaultedStatement(IToken Verb, int End)
{
    /// <summary>The statement that holds the fault at <paramref name="dead"/>, where a prediction made at <paramref name="start"/> died, or
    /// null: where no statement begins between them, where the one that does has a scope terminator or is complete before the fault, and
    /// where its end is not known.</summary>
    public static FaultedStatement? Around(CobolParserCoreBase parser, IToken start, IToken dead)
    {
        var stream = (ITokenStream)parser.InputStream;
        if (OpenStatements(parser) is not { } open) return null;
        IToken? verb = null;
        for (var at = start; at is not null && at.TokenIndex < dead.TokenIndex; at = TokenSpan.NextDefault(stream, at.TokenIndex))
        {
            if (at.Type == CobolLexer.DOT)
            {
                verb = null;
                open.Clear();
            }
            else if (ParserGrammarFacts.ScopeTerminator(at.Type) is { } terminator)
            {
                // It ends the newest open statement it is defined for, and the statements in it (§2023:14.5.3.2).
                int newest = open.FindLastIndex(rule => terminator.Statements.Contains(parser.RuleNames[rule]));
                if (newest >= 0) open.RemoveRange(newest, open.Count - newest);
            }
            else if (ParserGrammarFacts.StatementOpeners.Contains(at.Type))
            {
                verb = at;
                if (ParserGrammarFacts.TerminatedStatementOpenedBy(at.Type) is { } opened) open.Add(opened);
            }
        }
        if (verb is null || ParserGrammarFacts.TerminatedStatementOpenedBy(verb.Type) is not null) return null;
        var fault = new OffendingPosition(parser, dead);
        if (fault.Expected() is null || fault.AStatementMayEndBefore()
            || !StandsWhereAStatementMay(parser, verb)
            || EndOf(parser, stream, dead, open) is not { } end)
            return null;
        return new(verb, end);
    }

    /// <summary>The index of the first token from <paramref name="stray"/> on with which the statements open around the parser go on, or null where a period, a header or the end of the text comes first,
    /// or where the token begins a phrase of a statement or is a scope terminator, which has its own report.
    /// The token stands after a whole statement, and none of them takes it.</summary>
    public static int? WhereTheNestGoesOn(CobolParserCoreBase parser, IToken stray)
    {
        var stream = (ITokenStream)parser.InputStream;
        return !BeginsAPhraseOf(ParserGrammarFacts.StatementsWithATerminator, stream, stray) && OpenStatements(parser) is { Count: > 0 } open && EndOf(parser, stream, stray, open) is { } end && end > stray.TokenIndex && stream.Get(end).Type != CobolLexer.DOT ? end : null;
    }

    /// <summary>May a statement begin at <paramref name="verb"/>, ahead of the parser or at the start of the statement's own rule?</summary>
    private static bool StandsWhereAStatementMay(CobolParserCoreBase parser, IToken verb)
        => IsTheParsersOwn(parser, verb) || ResimulationWalk.To(parser, verb) is { } before && before.Takes(CobolLexer.CONTINUE);

    /// <summary>Is <paramref name="verb"/> the first token of the statement whose rule the parser is in, with nothing of it consumed?</summary>
    public static bool IsTheParsersOwn(Parser parser, IToken verb)
        => (parser.Context.RuleIndex == CobolParserCore.RULE_statement || ParserGrammarFacts.IsStatementRule(parser.Context.RuleIndex))
           && parser.Context.Start?.TokenIndex == verb.TokenIndex && ((ITokenStream)parser.InputStream).LT(1).TokenIndex == verb.TokenIndex;

    /// <summary>The rules of the statements with a scope terminator that are open where the parser stands, outermost first, or null
    /// outside the procedure division.</summary>
    private static List<int>? OpenStatements(CobolParserCoreBase parser)
    {
        var open = new List<int>();
        for (RuleContext? c = parser.Context; c is not null; c = c.Parent)
        {
            if (c.RuleIndex == CobolParserCore.RULE_procedureDivision)
            {
                open.Reverse();
                return open;
            }
            if (ParserGrammarFacts.ClosedByATerminator(c.RuleIndex)) open.Add(c.RuleIndex);
        }
        return null;
    }

    /// <summary>The index of the first token from the fault on that is no part of the statement: a separator period, the next statement's
    /// verb, a scope terminator, or a phrase word of a statement around it. Null where a header word or the end of the text comes first,
    /// since the period that ends the statement is then missing too. A fault that is a reserved word written as an operand (the FREE of
    /// <c>MOVE FREE W-X TO W-Y</c>) is the statement's, though the word is a verb.</summary>
    private static int? EndOf(CobolParserCoreBase parser, ITokenStream stream, IToken dead, List<int> open)
    {
        int depth = 0;
        var from = CobolErrorStrategy.IsReservedOperand(parser, dead) ? TokenSpan.NextDefault(stream, dead.TokenIndex) : dead;
        for (var at = from; at is { Type: not TokenConstants.EOF }; at = TokenSpan.NextDefault(stream, at.TokenIndex))
        {
            if (at.Type == CobolLexer.DOT) return at.TokenIndex;
            if (CobolErrorStrategy.IsOpenParen(at.Type)) depth++;
            else if (CobolErrorStrategy.IsCloseParen(at.Type)) depth--;
            else if (depth <= 0)
            {
                if (ParserGrammarFacts.StatementOpeners.Contains(at.Type) || ParserGrammarFacts.ScopeTerminator(at.Type) is not null
                    || BeginsAPhraseOf(open, stream, at))
                    return at.TokenIndex;
                if (ParserGrammarFacts.HeaderWords.Contains(at.Type)) return null;
            }
        }
        return null;
    }

    /// <summary>Does <paramref name="word"/> begin a phrase that one of the statements <paramref name="open"/> (rules) prints after a
    /// statement it holds, whether or not the statement has every permitted occurrence of it? A conditional phrase begins at its first
    /// word, and ON, AT and NOT begin nothing else (<see cref="ConditionalPhrases.KindOfLeadingTokens"/>).</summary>
    internal static bool BeginsAPhraseOf(IEnumerable<int> open, ITokenStream stream, IToken word)
    {
        var second = TokenSpan.NextDefault(stream, word.TokenIndex);
        var third = second is null ? null : TokenSpan.NextDefault(stream, second.TokenIndex);
        if (ConditionalPhrases.KindOfLeadingTokens(word.Type, second?.Type ?? TokenConstants.EOF, third?.Type ?? TokenConstants.EOF) is { } kind)
            return open.Any(rule => ConditionalPhraseAssociation.Prints(rule, kind));
        return word.Type is not (CobolLexer.NOT or CobolLexer.ON or CobolLexer.AT)
               && open.Any(rule => ParserGrammarFacts.TokensAfterANestedStatement(rule).Contains(word.Type));
    }
}
