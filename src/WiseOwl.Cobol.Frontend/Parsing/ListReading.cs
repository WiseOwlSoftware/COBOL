// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// The second reading of a LIST whose items a space separates (ISO §2023:8.3.5 SR1), with one of its parentheses read as the
/// opening of a parenthesized expression instead of the argument list or subscript list of the name before it. The lexer types the
/// '(' after a name as that name's (<c>FNARG_LPAREN</c>, <c>REF_LPAREN</c>); where the name's definition says that it owns no
/// list, the parenthesis begins the next item, and what follows it belongs to that item too: <c>FUNCTION PI (A) * 2</c> is
/// the item <c>PI</c> and the item <c>(A) * 2</c>. So the list is parsed again, and its new node takes the old one's place
/// in the tree: every later reader sees the list as the definitions read it.
/// </summary>
public static class ListReading
{
    /// <summary>Reads the nearest list around <paramref name="reference"/> again with <paramref name="open"/> and
    /// <paramref name="close"/> as plain parentheses and puts the reading in the tree. False, and the tree unchanged, where the
    /// reference stands in no list or the list has no such reading.</summary>
    public static bool TryReadAsNextItem(ParserRuleContext reference, IToken open, IToken close, EditionInfo edition, CobolWordsMap words)
    {
        var node = reference.Parent as ParserRuleContext;
        while (node is not null && RuleOf(node) is null)
            node = node is CobolParserCore.StatementContext ? null : node.Parent as ParserRuleContext;
        if (node?.Parent is not ParserRuleContext parent || RuleOf(node) is not { } rule) return false;

        var tokens = new List<IToken>();
        CollectTokens(node, tokens);
        Replace(tokens, open, CobolLexer.LPAREN);
        Replace(tokens, close, CobolLexer.RPAREN);
        ZeroTokenRewriter.Rewrite(tokens);   // `(ZERO)` is an arithmetic expression now
        // The parse's own token stream numbers the tokens it is given; they are the main stream's, which keeps its numbers.
        var numbers = tokens.ConvertAll(t => t.TokenIndex);
        bool whole = false;
        var read = FragmentParse.ParseTokens(tokens, edition, words, p =>
        {
            var list = rule(p);
            whole = p.CurrentToken.Type == TokenConstants.EOF;
            return list;
        });
        for (int i = 0; i < tokens.Count; i++) ((IWritableToken)tokens[i]).TokenIndex = numbers[i];
        if (read is null || !whole) return false;
        parent.children[parent.children.IndexOf(node)] = read;
        read.Parent = parent;
        return true;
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

    private static void CollectTokens(IParseTree node, List<IToken> tokens)
    {
        if (node is ITerminalNode terminal) { tokens.Add(terminal.Symbol); return; }
        for (int i = 0; i < node.ChildCount; i++) CollectTokens(node.GetChild(i), tokens);
    }

    private static void Replace(List<IToken> tokens, IToken parenthesis, int type) =>
        tokens[tokens.IndexOf(parenthesis)] = new CommonToken(parenthesis) { Type = type };
}
