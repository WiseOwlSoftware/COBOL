// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// The one reader of the token stream's default channel and of a sentence's extent. The parser reads
/// only the default channel, so a token's neighbour, as the grammar sees it, is the next default-channel token; and a
/// sentence, as the grammar reads it, is the default-channel tokens from its first token through its separator period, the
/// <c>DOT</c> token the <c>sentence</c> rule ends at (<see cref="EndsSentence"/>). Every speculative re-read of a sentence
/// (<see cref="SpeculativeReadings"/>, <see cref="ProcedureNameReadings"/>), every look at a neighbouring token
/// (<see cref="CobolErrorStrategy"/>, <see cref="ConditionalPhraseAssociation"/>) and the embedded-block scan
/// (<see cref="EmbeddedBlockReading"/>) asks here, so a change to what ends a sentence is made once and every reading
/// judges the span the parse reads.
/// <para>The end-of-file token stands on the default channel, so the readers return it like any other token; a caller
/// that wants the program's text alone asks <c>{ Type: not TokenConstants.EOF }</c>.</para>
/// </summary>
internal static class TokenSpan
{
    /// <summary>Is <paramref name="type"/> the left parenthesis, whichever of its three tokens the lexer made it: of an expression, of a name's subscripts or modifier, or of a function's
    /// arguments? Every count of parentheses asks this and <see cref="IsRightParenthesis"/>, so no count takes one kind on one side alone.</summary>
    internal static bool IsLeftParenthesis(int type) => type is CobolLexer.LPAREN or CobolLexer.REF_LPAREN or CobolLexer.FNARG_LPAREN;

    /// <summary>Is <paramref name="type"/> the right parenthesis, whichever of its three tokens the lexer made it?</summary>
    internal static bool IsRightParenthesis(int type) => type is CobolLexer.RPAREN or CobolLexer.REF_RPAREN or CobolLexer.FNARG_RPAREN;

    /// <summary>The first default-channel token after the stream index <paramref name="index"/>, the end-of-file token
    /// included, or null past the stream's end.</summary>
    public static IToken? NextDefault(ITokenStream stream, int index) => Neighbour(stream, index, +1);

    /// <summary>The last default-channel token before the stream index <paramref name="index"/>, or null at the stream's
    /// start.</summary>
    public static IToken? PreviousDefault(ITokenStream stream, int index) => Neighbour(stream, index, -1);

    /// <summary>The last default-channel token before the stream index <paramref name="index"/> that the source wrote, one of a
    /// nonempty extent, or null at the stream's start. A virtual separator period (<see cref="MissingPeriodStream"/>) is a token
    /// of the parse and no text of the source, so a note about the text beside a syntax error looks past it.</summary>
    public static IToken? PreviousWritten(ITokenStream stream, int index)
    {
        var token = PreviousDefault(stream, index);
        while (token is not null && token.StopIndex < token.StartIndex) token = PreviousDefault(stream, token.TokenIndex);
        return token;
    }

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

    /// <summary>The tokens of the whole source the parser reads, without those off the default channel (comments).</summary>
    internal static List<IToken> DefaultChannelTokens(ITokenStream stream)
    {
        if (stream is not BufferedTokenStream buffered) return [];
        buffered.Fill();
        return buffered.GetTokens().Where(t => t.Channel == TokenConstants.DefaultChannel).ToList();
    }

    /// <summary>How many tokens the unsigned numeric literal at <c>LT(<paramref name="i"/>)</c> of
    /// <paramref name="stream"/> spans, or 0 when none starts there: one for a one-token literal and the unsigned
    /// integer, three for the contiguous comma decimal <c>1,5</c> and two for <c>,5</c> (numericLiteralCore's
    /// alternatives; a comma that no space follows is no separator, ISO §2023:8.3.5 SR2, so each is one character-string).
    /// The one reading of a literal's extent off the token stream, for the parser's predicates and for
    /// <c>CobolErrorStrategy</c>, which must not take <c>1,5</c>'s first token for a level-number.</summary>
    internal static int NumericLiteralWidth(ITokenStream stream, int i) => NumericLiteralWidth(stream.LT(i), stream);

    /// <summary><see cref="NumericLiteralWidth(ITokenStream, int)"/> of the literal that begins at the token
    /// <paramref name="first"/> of <paramref name="stream"/>.</summary>
    internal static int NumericLiteralWidth(IToken? first, ITokenStream stream)
    {
        switch (first?.Type)
        {
            case CobolLexer.FLOATLIT or CobolLexer.COMMA_FLOATLIT or CobolLexer.DECIMALLIT:
                return 1;
            case CobolLexer.INTEGERLIT:
                return Next(first, CobolLexer.COMMA) is { } comma && Next(comma, CobolLexer.INTEGERLIT) is not null ? 3 : 1;
            case CobolLexer.COMMA:
                return Next(first, CobolLexer.INTEGERLIT) is not null ? 2 : 0;
            default:
                return 0;
        }

        // the default-channel token after `token` when it is of the type and nothing stands between the two
        IToken? Next(IToken token, int type) =>
            TokenSpan.NextDefault(stream, token.TokenIndex) is { } next && next.Type == type && Abut(token, next) ? next : null;
    }

    /// <summary>The integer that begins the comma decimal <c>1,5</c> whose comma is <paramref name="comma"/>, or null where that token is no
    /// such comma: the three tokens are one character-string (<see cref="NumericLiteralWidth(IToken?, ITokenStream)"/>).</summary>
    internal static IToken? IntegerHeadOfTheCommaDecimalAt(ITokenStream stream, IToken comma) =>
        comma.Type == CobolLexer.COMMA && PreviousDefault(stream, comma.TokenIndex) is { Type: CobolLexer.INTEGERLIT } head
        && Abut(head, comma) && NumericLiteralWidth(head, stream) == 3 ? head : null;

    /// <summary>The comma decimal that <paramref name="token"/> begins, or whose comma it is, as the ONE literal it is
    /// (ISO §2023:8.3.5 SR2, §2023:8.3.3.3.2): a fixed-point literal token over the literal's whole extent, at the index of its first
    /// token, with the index of its last. Null for every other token. A report reads it in place of the piece the parse died at, so a
    /// literal assembled from tokens is quoted and named as the one-token <c>1.5</c> is.</summary>
    internal static (IToken Literal, int Last)? CommaDecimalAt(ITokenStream stream, IToken token)
    {
        var first = IntegerHeadOfTheCommaDecimalAt(stream, token) ?? token;
        int width = NumericLiteralWidth(first, stream);
        if (width < 2) return null;
        var last = first;
        for (int i = 1; i < width; i++) last = NextDefault(stream, last.TokenIndex)!;
        return (new CommonToken(first)
        {
            Type = CobolLexer.DECIMALLIT, StopIndex = last.StopIndex, Text = WrittenSource.Of(first, last), TokenIndex = first.TokenIndex,
        }, last.TokenIndex);
    }

    /// <summary>Does <paramref name="second"/> begin at the character after <paramref name="first"/>'s last, with no separator between them
    /// (a space or a line break, ISO §2023:8.3.5)? The one adjacency test of two tokens, measured on their places in the input
    /// and never on their text, which holds no trace of what stood between them.</summary>
    internal static bool Abut(IToken first, IToken second) => first.StopIndex + 1 == second.StartIndex;

    /// <summary>Are the <paramref name="count"/> tokens of <paramref name="stream"/> starting at
    /// <c>LT(<paramref name="first"/>)</c> one character-string (see <see cref="LookaheadPredicates.tokensAreContiguous"/>)?</summary>
    internal static bool TokensAreContiguous(ITokenStream stream, int first, int count)
    {
        for (int i = first; i < first + count - 1; i++)
        {
            var a = stream.LT(i);
            var b = stream.LT(i + 1);
            if (a is null || b is null || !Abut(a, b)) return false;
        }
        return true;
    }
}
