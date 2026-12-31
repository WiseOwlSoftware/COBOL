// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// A PERFORM whose reserved word names no procedure and begins the inline format is the inline PERFORM.
/// ISO §2023:8.3.2.1 SR1 keeps a reserved word from being a procedure-name, so <c>PERFORM LOCATION CONTINUE</c> and
/// <c>PERFORM GOBACK END-PERFORM</c> have one reading in the general formats of §2023:14.9.28.2: Format 2 or 3, where the word is
/// the phrase or the statement it spells. The grammar holds another, a procedure-name (<c>reservedGatedWord</c>). The two differ only at the
/// END-PERFORM, so a prediction would read each statement of the body to choose, and each PERFORM in it again; and an outer PERFORM that lacks its
/// END-PERFORM would take the inner one's, the word drawing the report (COBOL0901, COBOL1639) that the outer PERFORM deserves (COBOL2996).
/// <para>The verb of a statement is reserved in every edition, and the grammar holds no procedure-name of it: there the report alone would read it as one (<c>PERFORM PERFORM 2 TIMES DISPLAY "A".</c>
/// with the END-PERFORM after the period, whose fault is the period).</para>
/// <para>FOREVER, the word of the vendors' <c>PERFORM FOREVER</c> (docs/conformance §3.2), is reserved in no edition, and the same is done with it: the loop is written where the program names no
/// procedure FOREVER and a statement follows the word.</para>
/// <para>So before the source is parsed <see cref="Mark"/> makes the verb of such a PERFORM a <c>PERFORM_INLINE</c>, the token only the
/// inline format takes.</para>
/// <para>In an edition that leaves the word free the same is done where an END-PERFORM follows in the sentence: the program was written for a later edition, and its gate names the phrase or the
/// statement. Without one the word is a name, and the report is that no procedure has it (COBOL1639).</para>
/// <para>The name reading, with its COBOL0901, stands where the inline format does not take the word and the token after it
/// (<c>PERFORM RECEIVE.</c>, <c>PERFORM LOCATION THRU P2</c>): the grammar is asked, no word is listed. It stands too where the
/// program has a paragraph or a section of that name (<see cref="DeclaredNames.NamesAProcedure"/>): the program was written for an edition that
/// leaves the word free, and the word is what it has to change.</para>
/// <para>The token type serves the parse alone: <see cref="Restore"/> gives each verb its own type back when the parse is done.</para>
/// </summary>
internal sealed class InlinePerformReading(CommonTokenStream tokenStream)
{
    private readonly List<CommonToken> _inline = [];

    /// <summary>Makes each PERFORM of the text whose next word is such a word an inline one. The text is gone over from its end, so what follows a PERFORM is known at it.</summary>
    public void Mark(CobolParserCoreBase parser)
    {
        var takes = new Dictionary<(int Word, int Next), bool>();
        IToken? word = null, next = null;
        bool closes = false;      // does an END-PERFORM follow in the sentence?
        for (int i = tokenStream.Size - 1; i >= 0; i--)
        {
            if (tokenStream.Get(i) is not CommonToken { Channel: TokenConstants.DefaultChannel } token) continue;
            if (token.Type is CobolLexer.DOT or CobolLexer.END_PERFORM) closes = token.Type == CobolLexer.END_PERFORM;
            if (token.Type == CobolLexer.PERFORM && word is not null && next is not null
                && (parser.EditionWords.ReservedGatedWord(word) is not null || IsAVerbOfEveryEdition(word.Type) || word.Type == CobolLexer.FOREVER || closes && CobolLexerWordSet.IsReservationGated(word.Type))
                && Takes(word.Type, next.Type) && !parser.Declared.NamesAProcedure(word.Text))
            {
                token.Type = CobolParserCore.PERFORM_INLINE;
                _inline.Add(token);
            }
            (word, next) = (token, word);
        }

        static bool IsAVerbOfEveryEdition(int type) => ParserGrammarFacts.StatementOpeners.Contains(type) && type != CobolLexer.IDENTIFIER && !CobolLexerWordSet.IsReservationGated(type);

        bool Takes(int first, int next)
        {
            if (!takes.TryGetValue((first, next), out bool taken))
                takes[(first, next)] = taken = ResimulationWalk.AtTheStartOf(parser, CobolParserCore.RULE_performStatement)
                    .TakesAll([CobolParserCore.PERFORM_INLINE, first, next]);
            return taken;
        }
    }

    /// <summary>Gives each PERFORM taken its own token type back, in the stream and so in the tree that holds the token.</summary>
    public void Restore()
    {
        foreach (var verb in _inline) verb.Type = CobolLexer.PERFORM;
    }
}
