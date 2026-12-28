// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// The second reading of a LIST whose items a space separates (ISO §2023:8.3.5 SR1), with parentheses of it read as the
/// opening of a parenthesized expression instead of the argument list or subscript list of the name before them. The lexer types the
/// '(' after a name as that name's (<c>FNARG_LPAREN</c>, <c>REF_LPAREN</c>); where the name's definition says that it owns no
/// list, the parenthesis begins the next item, and what follows it belongs to that item too: <c>FUNCTION PI (A) * 2</c> is
/// the item <c>PI</c> and the item <c>(A) * 2</c>. So the list is parsed again, and its new node takes the old one's place
/// in the tree: every later reader sees the list as the definitions read it.
/// <para>One reading takes every such parenthesis of an outermost list, those of the lists inside it included: a list costs one more
/// parse, and not one for each parenthesis at each depth.</para>
/// </summary>
public static class ListReading
{
    /// <summary>A parenthesis the name before it does not own.</summary>
    /// <param name="List">The outermost list it stands in, or null where it stands in none.</param>
    /// <param name="Open">Its left parenthesis.</param>
    /// <param name="Close">Its right parenthesis.</param>
    /// <param name="Paren">The node that holds it: the subscript list's, or the function-identifier.</param>
    /// <param name="AtItems">Whether an item can begin there: not inside a parenthesized expression or a reference modifier.</param>
    /// <param name="Depth">How many subscript lists and function-identifiers it stands inside, below the node walked.</param>
    public readonly record struct Unowned(ParserRuleContext? List, IToken Open, IToken Close, ParserRuleContext Paren, bool AtItems, int Depth);

    /// <summary>The parentheses under <paramref name="root"/> that the names before them do not own, in the order written. What stands inside such
    /// a parenthesis is one expression, so no item begins there.</summary>
    /// <param name="root">The list, or the statements, walked.</param>
    /// <param name="notOfItsName">Of a reference or a function-identifier whose name owns no list, its parenthesis; else null.</param>
    /// <param name="lists">Receives every list met.</param>
    public static List<Unowned> UnownedIn(ParserRuleContext root, Func<ParserRuleContext, (IToken Open, IToken Close, ParserRuleContext Paren)?> notOfItsName,
        ICollection<ParserRuleContext> lists)
    {
        var found = new List<Unowned>();
        Walk(root, null, false, null, 0);
        return found;

        // expression: the parenthesis just entered that is one expression, so that the list the parse put in it is none.
        void Walk(ParserRuleContext node, ParserRuleContext? outermost, bool atItems, ParserRuleContext? expression, int depth)
        {
            switch (node)
            {
                case CobolParserCore.StatementContext: (outermost, atItems) = (null, false); break;
                case CobolParserCore.RefModPartContext: atItems = false; break;
                case CobolParserCore.PrimaryExpressionContext grouped when grouped.LPAREN() is not null: atItems = false; break;
            }
            if (RuleOf(node) is not null)
            {
                lists.Add(node);
                outermost ??= node;
                atItems = expression is null || !ReferenceEquals(node.Parent, expression);
            }
            if (notOfItsName(node) is { } parenthesis)
            {
                found.Add(new Unowned(outermost, parenthesis.Open, parenthesis.Close, parenthesis.Paren, atItems, depth));
                expression = parenthesis.Paren;
            }
            if (node is CobolParserCore.SubscriptPartContext or CobolParserCore.FunctionCallContext) depth++;
            for (int i = 0; i < node.ChildCount; i++)
                if (node.GetChild(i) is ParserRuleContext child) Walk(child, outermost, atItems, expression, depth);
        }
    }

    /// <summary>Reads each list that holds one of <paramref name="unowned"/>, all of which stand where an item can begin, again with them as plain parentheses
    /// and puts the reading in the tree. Null, or the first of them, in the order given, with which its list has no such reading: those before it
    /// are read, and it and those after it stay as they stand.</summary>
    public static Unowned? ReadAsNextItems(IReadOnlyList<Unowned> unowned, EditionInfo edition, CobolWordsMap words)
    {
        int end;
        for (int at = 0; at < unowned.Count; at = end)
        {
            int first = at;
            var list = unowned[at].List!;
            for (end = at; end < unowned.Count && ReferenceEquals(unowned[end].List, list);) end++;
            if (Read(end) is { } all) { Put(all); continue; }
            // The longest run of them, from the first, that the list can be read with, by halves.
            ParserRuleContext? longest = null;
            int good = at, bad = end;
            while (bad - good > 1)
            {
                int middle = (good + bad) / 2;
                if (Read(middle) is { } some) (longest, good) = (some, middle);
                else bad = middle;
            }
            if (longest is not null) Put(longest);
            return unowned[good];

            ParserRuleContext? Read(int to)
            {
                var plain = new Dictionary<IToken, int>(ReferenceEqualityComparer.Instance);
                for (int i = first; i < to; i++) (plain[unowned[i].Open], plain[unowned[i].Close]) = (CobolLexer.LPAREN, CobolLexer.RPAREN);
                return ReadAgain(list, plain, edition, words);
            }

            void Put(ParserRuleContext read)
            {
                var parent = (ParserRuleContext)list.Parent;
                parent.children[parent.children.IndexOf(list)] = read;
                read.Parent = parent;
            }
        }
        return null;
    }

    /// <summary><paramref name="list"/> parsed again with the tokens of <paramref name="plain"/> as the types it gives them, or null where that is no list.</summary>
    private static ParserRuleContext? ReadAgain(ParserRuleContext list, Dictionary<IToken, int> plain, EditionInfo edition, CobolWordsMap words)
    {
        var rule = RuleOf(list)!;
        var tokens = new List<IToken>();
        CollectTokens(list, plain, tokens);
        ZeroTokenRewriter.Rewrite(tokens);   // `(ZERO)` is an arithmetic expression now
        // The parse's own token stream numbers the tokens it is given; they are the main stream's, which keeps its numbers.
        var numbers = tokens.ConvertAll(t => t.TokenIndex);
        bool whole = false;
        var read = FragmentParse.ParseTokens(tokens, edition, words, p =>
        {
            var again = rule(p);
            whole = p.CurrentToken.Type == TokenConstants.EOF;
            return again;
        });
        for (int i = 0; i < tokens.Count; i++) ((IWritableToken)tokens[i]).TokenIndex = numbers[i];
        return whole ? read : null;
    }

    /// <summary>The rule that parses <paramref name="node"/> again when it is a list of operands that a space separates, or null.</summary>
    private static Func<CobolParserCore, ParserRuleContext>? RuleOf(ParserRuleContext node) => node switch
    {
        CobolParserCore.FunctionArgListContext => static p => p.functionArgList(),
        CobolParserCore.SubscriptListContext => static p => p.subscriptList(),
        CobolParserCore.ArgumentListContext => static p => p.argumentList(),
        CobolParserCore.CallUsingPhraseContext => static p => p.callUsingPhrase(),
        CobolParserCore.InvokeUsingContext => static p => p.invokeUsing(),
        _ => null,
    };

    /// <summary>The tokens of <paramref name="node"/>, each of <paramref name="plain"/> as a copy with the type it gives.</summary>
    private static void CollectTokens(IParseTree node, Dictionary<IToken, int> plain, List<IToken> tokens)
    {
        if (node is ITerminalNode { Symbol: var token })
            tokens.Add(plain.TryGetValue(token, out int type) ? new CommonToken(token) { Type = type } : token);
        else
            for (int i = 0; i < node.ChildCount; i++) CollectTokens(node.GetChild(i), plain, tokens);
    }
}
