// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// ⛔ A PERFORM WHOSE RESERVED WORD NAMES NO PROCEDURE AND BEGINS THE INLINE FORMAT IS THE INLINE PERFORM (kb/Work PB8562).
/// ISO §2023:8.3.2.1 SR1 keeps a reserved word from being a procedure-name, so <c>PERFORM LOCATION CONTINUE</c> and
/// <c>PERFORM GOBACK END-PERFORM</c> have one reading in the general formats of §2023:14.9.28.2: Format 2 or 3, where the word is
/// the phrase or the statement it spells. The parse takes the other one, a procedure-name (<c>reservedGatedWord</c>), where that is
/// the only way to end the sentence: an outer PERFORM that lacks its END-PERFORM then takes the inner one's, the sentence parses,
/// and the report blames the word (COBOL0901, COBOL1639), which is right where it stands.
/// <para>So after each pass <see cref="Revise"/> makes the verb of such a PERFORM a <c>PERFORM_INLINE</c>, the token only the
/// inline format takes, and the source is parsed again (<see cref="ReservationGateRewriter.ParseToFixpoint"/>). The sentence
/// then fails as the same sentence with a word that is never a name does (<c>PERFORM WITH LOCATION</c>, <c>PERFORM CONTINUE</c>),
/// and the diagnosis names the statement that is not closed (COBOL2996).</para>
/// <para>The name reading, with its COBOL0901, stands where the inline format does not take the word and the token after it
/// (<c>PERFORM RECEIVE.</c>, <c>PERFORM LOCATION THRU P2</c>): the grammar is asked, no word is listed. It stands too where the
/// program has a paragraph or a section of that name: the program was written for an edition that leaves the word free, and the
/// word is what it has to change.</para>
/// <para>The token type serves the parse alone: <see cref="Restore"/> gives each verb its own type back when the loop ends.</para>
/// </summary>
internal sealed class InlinePerformReading(CommonTokenStream tokenStream)
{
    private readonly List<CommonToken> _inline = [];

    /// <summary>Makes each PERFORM of the pass that just ran whose procedure-name is such a word an inline one. Returns whether there
    /// was one, in which case the caller parses again; each round takes at least one more PERFORM, so the loop ends.</summary>
    public bool Revise(CobolParserCoreBase parser)
    {
        bool changed = false;
        foreach (var word in parser.EditionWords.ReservedWordsReferredToAsProcedures)
        {
            if (TokenSpan.PreviousDefault(tokenStream, word.TokenIndex) is not CommonToken { Type: CobolLexer.PERFORM } verb
                || TokenSpan.NextDefault(tokenStream, word.TokenIndex) is not { } next
                || !ResimulationWalk.AtTheStartOf(parser, CobolParserCore.RULE_performStatement)
                       .TakesAll([CobolParserCore.PERFORM_INLINE, word.Type, next.Type]))
                continue;
            verb.Type = CobolParserCore.PERFORM_INLINE;
            _inline.Add(verb);
            changed = true;
        }
        if (changed) tokenStream.Seek(0);
        return changed;
    }

    /// <summary>Gives each PERFORM taken its own token type back, in the stream and so in the tree that holds the token.</summary>
    public void Restore()
    {
        foreach (var verb in _inline) verb.Type = CobolLexer.PERFORM;
    }
}
