// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Frontend.Parsing;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE DEFAULT CHANNEL AND A SENTENCE'S EXTENT ARE READ IN ONE PLACE, <see cref="TokenSpan"/>. Nine
/// hand walks of the parse layer had three notions of where a sentence ends (before its period, through it, at a period on
/// any channel); this pins the one reader and its answers.
/// </summary>
public sealed class TokenSpanDriftTests
{
    /// <summary>A sentence is its default-channel tokens through its separator period; a period on another channel (an
    /// absent debugging line) neither ends it nor begins the next.</summary>
    [Fact]
    public void Sentence_IsTheDefaultChannelTokensThroughItsPeriod()
    {
        // MOVE A TO B . | (absent debugging line: DISPLAY X .) | GO TO P . <EOF>
        var stream = Stream(
            (CobolLexer.MOVE, 0), (CobolLexer.IDENTIFIER, 0), (CobolLexer.TO, 0), (CobolLexer.IDENTIFIER, 0), (CobolLexer.DOT, 0),
            (CobolLexer.DISPLAY, CobolLexer.ABSENT_DEBUG_LINE), (CobolLexer.DOT, CobolLexer.ABSENT_DEBUG_LINE),
            (CobolLexer.GO, 0), (CobolLexer.TO, Lexer.Hidden), (CobolLexer.TO, 0), (CobolLexer.IDENTIFIER, 0), (CobolLexer.DOT, 0));
        int procedure = 10;   // the P of GO TO P
        Assert.Equal(5, TokenSpan.SentenceStart(stream, procedure));
        var sentence = TokenSpan.Sentence(stream, TokenSpan.SentenceStart(stream, procedure), procedure);
        Assert.Equal([7, 9, 10, 11], sentence.Select(t => t.TokenIndex));
        Assert.Equal([0, 1, 2, 3, 4], TokenSpan.Sentence(stream, 0, 1).Select(t => t.TokenIndex));
        Assert.Equal(9, TokenSpan.NextDefault(stream, 7)?.TokenIndex);
        Assert.Equal(4, TokenSpan.PreviousDefault(stream, 7)?.TokenIndex);
        Assert.Equal(TokenConstants.EOF, TokenSpan.NextDefault(stream, 11)?.Type);
        Assert.Null(TokenSpan.PreviousDefault(stream, 0));
    }

    /// <summary>A virtual separator period (an empty extent) is a token of the parse and no text of the source: the neighbour of the
    /// default channel, and not the token the source wrote before.</summary>
    [Fact]
    public void PreviousWritten_LooksPastATokenOfNoExtent()
    {
        // MOVE (hidden space) <virtual period> GO
        var stream = Stream((CobolLexer.MOVE, 0), (CobolLexer.WS, Lexer.Hidden), (CobolLexer.DOT, 0), (CobolLexer.GO, 0));
        (int Start, int Stop)[] extents = [(0, 3), (4, 4), (5, 4), (5, 6)];
        for (int i = 0; i < extents.Length; i++)
            (((CommonToken)stream.Get(i)).StartIndex, ((CommonToken)stream.Get(i)).StopIndex) = extents[i];
        Assert.Equal(2, TokenSpan.PreviousDefault(stream, 3)?.TokenIndex);
        Assert.Equal(0, TokenSpan.PreviousWritten(stream, 3)?.TokenIndex);
        Assert.Null(TokenSpan.PreviousWritten(stream, 0));
    }

    private static CommonTokenStream Stream(params (int Type, int Channel)[] tokens)
    {
        var list = tokens.Select(t => (IToken)new CommonToken(t.Type, "w") { Channel = t.Channel }).ToList();
        list.Add(new CommonToken(TokenConstants.EOF, "<EOF>"));
        var stream = new CommonTokenStream(new ListTokenSource(list));
        stream.Fill();
        return stream;
    }
}
