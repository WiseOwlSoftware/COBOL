// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// <c>ID DIVISION</c> is <c>IDENTIFICATION DIVISION</c> (IBM, Micro Focus and GnuCOBOL; <c>ExtensionIds.IdDivision</c>: no edition of the standard
/// abbreviates the word). DIVISION is a reserved word at every edition and stands in nothing but a division header, so the word before it is the
/// header's, and ID everywhere else stays the program's own word. The token becomes an IDENTIFICATION token, still spelled ID, so every reader of a
/// header, the grammar's and the parser's recovery, reads one word.
/// </summary>
internal static class IdDivisionRewriter
{
    /// <summary>Retypes the ID of each ID DIVISION header of <paramref name="tokens"/>, a stream no parse has read.</summary>
    public static void Rewrite(CommonTokenStream tokens)
    {
        tokens.Fill();
        IToken? last = null;
        foreach (var token in tokens.GetTokens())
        {
            if (token.Channel != TokenConstants.DefaultChannel) continue;
            if (token.Type == CobolLexer.DIVISION && last is { Type: CobolLexer.IDENTIFIER } word && Editions.CobolKeywords.Same(word.Text, Spelling))
                ((IWritableToken)word).Type = CobolLexer.IDENTIFICATION;
            last = token;
        }
        tokens.Seek(0);
    }

    /// <summary>The abbreviation, as the program may write it in any case.</summary>
    internal const string Spelling = "ID";

    /// <summary>Is <paramref name="token"/> the abbreviated word of a division header?</summary>
    public static bool IsAbbreviation(IToken token) => token.Type == CobolLexer.IDENTIFICATION && Editions.CobolKeywords.Same(token.Text, Spelling);
}
