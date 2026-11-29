// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using Antlr4.Runtime;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE DEFAULT CHANNEL AND A SENTENCE'S EXTENT ARE READ IN ONE PLACE, <see cref="TokenSpan"/> (kb/Work PB6241). Nine
/// hand walks of the parse layer had three notions of where a sentence ends (before its period, through it, at a period on
/// any channel); this pins the one reader and its answers.
/// </summary>
public sealed class TokenSpanDriftTests
{
    /// <summary>No file of the parse layer but TokenSpan.cs declares a default-channel neighbour walk of its own.</summary>
    [Fact]
    public void NoParseLayerFile_DeclaresItsOwnDefaultChannelWalk()
    {
        var declaration = new Regex(@"\b(IToken\?|int)\s+(NextDefault|PreviousDefault|DefaultNeighbour|FollowerType)\s*\(");
        string parsing = TestRepo.Src("WiseOwl.Cobol.Frontend", "Parsing");
        var offenders = Directory.GetFiles(parsing, "*.cs", SearchOption.AllDirectories)
            .Where(f => Path.GetFileName(f) != "TokenSpan.cs" && declaration.IsMatch(File.ReadAllText(f)))
            .Select(Path.GetFileName).ToList();
        Assert.True(offenders.Count == 0, $"a default-channel walk outside TokenSpan: [{string.Join(",", offenders)}]");
    }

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

    private static CommonTokenStream Stream(params (int Type, int Channel)[] tokens)
    {
        var list = tokens.Select(t => (IToken)new CommonToken(t.Type, "w") { Channel = t.Channel }).ToList();
        list.Add(new CommonToken(TokenConstants.EOF, "<EOF>"));
        var stream = new CommonTokenStream(new ListTokenSource(list));
        stream.Fill();
        return stream;
    }
}
