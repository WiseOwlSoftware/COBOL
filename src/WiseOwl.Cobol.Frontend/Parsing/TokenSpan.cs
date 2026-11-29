// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// ⭐ THE ONE READER OF THE TOKEN STREAM'S DEFAULT CHANNEL AND OF A SENTENCE'S EXTENT (kb/Work PB6241). The parser reads
/// only the default channel, so a token's neighbour, as the grammar sees it, is the next default-channel token; and a
/// sentence, as the grammar reads it, is the default-channel tokens from its first token through its separator period, the
/// <c>DOT</c> token the <c>sentence</c> rule ends at (<see cref="EndsSentence"/>). Every speculative re-read of a sentence
/// (<see cref="CobolParserCoreBase"/>'s reserved-word and statement readings), every look at a neighbouring token
/// (<see cref="CobolErrorStrategy"/>, <see cref="ConditionalPhraseAssociation"/>) and the embedded-block scan
/// (<see cref="EmbeddedBlockReading"/>) asks here, so a change to what ends a sentence is made once and every reading
/// judges the span the parse reads.
/// <para>The end-of-file token stands on the default channel, so the readers return it like any other token; a caller
/// that wants the program's text alone asks <c>{ Type: not TokenConstants.EOF }</c>.</para>
/// </summary>
internal static class TokenSpan
{
    /// <summary>The first default-channel token after the stream index <paramref name="index"/>, the end-of-file token
    /// included, or null past the stream's end.</summary>
    public static IToken? NextDefault(ITokenStream stream, int index) => Neighbour(stream, index, +1);

    /// <summary>The last default-channel token before the stream index <paramref name="index"/>, or null at the stream's
    /// start.</summary>
    public static IToken? PreviousDefault(ITokenStream stream, int index) => Neighbour(stream, index, -1);

    private static IToken? Neighbour(ITokenStream stream, int index, int step)
    {
        for (int i = index + step; i >= 0 && i < stream.Size; i += step)
            if (stream.Get(i) is { Channel: TokenConstants.DefaultChannel } t) return t;
        return null;
    }

    /// <summary>Does <paramref name="token"/>, a default-channel token, end the sentence it stands in? The separator period,
    /// as the grammar's <c>sentence</c> rule reads it (ISO §2023:14.5.1: "A sentence is a sequence of one or more
    /// procedural statements, the last of which is terminated by a separator period").</summary>
    public static bool EndsSentence(IToken token) => token.Type == CobolLexer.DOT;

    /// <summary>The stream index the sentence holding the token at <paramref name="index"/> begins at: just after the
    /// default-channel separator period before it, or 0. A period on another channel (an absent debugging line, the text
    /// of an embedded block) is no token of the program the parse reads, and ends no sentence.</summary>
    public static int SentenceStart(ITokenStream stream, int index)
    {
        for (var t = PreviousDefault(stream, index); t is not null; t = PreviousDefault(stream, t.TokenIndex))
            if (EndsSentence(t)) return t.TokenIndex + 1;
        return 0;
    }

    /// <summary>The default-channel tokens from the stream index <paramref name="first"/> through the first separator
    /// period at or after <paramref name="through"/>, or through the last token before the end of the file: the sentence
    /// the parse reads from <paramref name="first"/> that holds the token at <paramref name="through"/>. The stream's own
    /// tokens; a caller that retypes one copies them first.</summary>
    public static List<IToken> Sentence(ITokenStream stream, int first, int through)
    {
        var span = new List<IToken>();
        for (int i = first; i < stream.Size; i++)
        {
            var t = stream.Get(i);
            if (t.Type == TokenConstants.EOF) break;
            if (t.Channel != TokenConstants.DefaultChannel) continue;
            span.Add(t);
            if (EndsSentence(t) && i >= through) break;
        }
        return span;
    }
}
