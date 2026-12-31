// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// EQUALS, as in <c>IF A EQUALS B</c>, is the relational operator EQUAL (IBM, Micro Focus and GnuCOBOL; <c>ExtensionIds.RelationEquals</c>: the standard's
/// operator is EQUAL TO). No edition reserves the word, so where the program names something with it the word is that name everywhere: a data item, a file or an index is named outside
/// the procedure division, and a paragraph or a section by its header. In every other program the word in the procedure division stands for nothing else, and the token becomes an EQUAL
/// token, still spelled EQUALS, which every reader of a relation takes.
/// </summary>
public static class EqualsRewriter
{
    private const string Spelling = "EQUALS";

    /// <summary>Retypes the operator EQUALS of <paramref name="tokens"/>, a stream no parse has read. A parenthesis after it begins an expression, no subscript.</summary>
    public static void Rewrite(CommonTokenStream tokens)
    {
        tokens.Fill();
        var written = TokenSpan.DefaultChannelTokens(tokens);
        List<int>? operators = null;
        bool procedure = false;
        for (int i = 0; i < written.Count; i++)
        {
            var token = written[i];
            if (token.Type == CobolLexer.DIVISION) procedure = i > 0 && written[i - 1].Type == CobolLexer.PROCEDURE;
            if (token.Type != CobolLexer.IDENTIFIER || !CobolKeywords.Same(token.Text, Spelling)) continue;
            bool header = i > 0 && written[i - 1].Type == CobolLexer.DOT;
            if (!procedure || header || i > 0 && written[i - 1].Type is CobolLexer.PERFORM or CobolLexer.TO or CobolLexer.THRU or CobolLexer.THROUGH) return;   // the program's own word
            (operators ??= []).Add(i);
        }
        tokens.Seek(0);
        foreach (int at in operators ?? [])
        {
            ((IWritableToken)written[at]).Type = CobolLexer.EQUAL;
            if (at + 1 < written.Count && written[at + 1].Type == CobolLexer.REF_LPAREN) Group(written, at + 1);
        }
    }

    /// <summary>The parenthesis at <paramref name="open"/>, lexed as a subscript's, and the one that closes it group an expression.</summary>
    private static void Group(IReadOnlyList<IToken> written, int open)
    {
        int depth = 0;
        for (int i = open; i < written.Count; i++)
        {
            if (written[i].Type is CobolLexer.LPAREN or CobolLexer.REF_LPAREN or CobolLexer.FNARG_LPAREN) depth++;
            else if (written[i].Type is CobolLexer.RPAREN or CobolLexer.REF_RPAREN && --depth == 0)
            {
                ((IWritableToken)written[open]).Type = CobolLexer.LPAREN;
                ((IWritableToken)written[i]).Type = CobolLexer.RPAREN;
                return;
            }
        }
    }

    /// <summary>Is <paramref name="token"/> the operator in the vendors' spelling?</summary>
    public static bool IsOperator(IToken token) => token.Type == CobolLexer.EQUAL && CobolKeywords.Same(token.Text, Spelling);
}
