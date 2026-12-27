// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Parsing;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// How far the parse of one long statement reads ahead: the terms of a sum are read once and not once for each sign, and a text past a limit of the compiler (COBOL9743) is refused where it
/// passes the limit, whatever follows. The measure is the count of tokens the prediction consumes, never a time.
/// </summary>
public sealed class StatementReadingCostTests
{
    /// <summary>A token stream that counts how far it is read: the prediction reads ahead by consuming.</summary>
    private sealed class CountingStream(ITokenSource source) : CommonTokenStream(source)
    {
        public int Consumed { get; private set; }
        public override void Consume() { Consumed++; base.Consume(); }
    }

    private sealed class Witness : IAntlrErrorListener<IToken>
    {
        public List<string> Messages { get; } = [];
        public void SyntaxError(TextWriter output, IRecognizer recognizer, IToken offendingSymbol, int line, int charPositionInLine, string msg, RecognitionException e) => Messages.Add(msg);
    }

    private static (int Consumed, int Tokens, List<string> Messages) Parse(string statement)
    {
        var lexer = new CobolLexer(new AntlrInputStream($"IDENTIFICATION DIVISION. PROGRAM-ID. P. PROCEDURE DIVISION. P-1. {statement}. STOP RUN."));
        lexer.RemoveErrorListeners();
        var tokens = new CountingStream(lexer);
        var parser = CobolTokenStream.Parser(tokens, EditionInfo.Of(2023), CobolWordsMap.Empty);
        var witness = new Witness();
        CobolTokenStream.ParseWithinLimits(parser, tokens, null, witness);
        return (tokens.Consumed, tokens.Size, witness.Messages);
    }

    private static string Sum(int terms) => "COMPUTE R = A " + string.Concat(Enumerable.Range(1, terms - 1).Select(i => i % 2 == 0 ? "+ A " : "- 3 "));

    [Fact]
    public void ASum_IsReadOnce_NotOncePerSign()
    {
        var (few, many) = (Parse(Sum(500)), Parse(Sum(4_000)));
        Assert.Empty(few.Messages);
        Assert.Empty(many.Messages);
        Assert.True(many.Consumed < 10 * few.Consumed, $"500 terms read {few.Consumed} tokens and 4,000 read {many.Consumed}");
        Assert.True(many.Consumed < 10 * many.Tokens, $"{many.Tokens} tokens were read as {many.Consumed}");
    }

    [Fact]
    public void TheOperatorPastTheLimit_IsRefused_WhateverFollowsIt()
    {
        var (just, far) = (Parse(Sum(SourceLimits.Operators + 100)), Parse(Sum(4 * SourceLimits.Operators)));
        Assert.Contains(SourceLimits.Operators.ToString(CultureInfo.InvariantCulture), Assert.Single(just.Messages), StringComparison.Ordinal);
        Assert.Equal(just.Messages, far.Messages);
        // what follows the limit is read only by the decisions that read the statement to its end
        Assert.True(far.Consumed - just.Consumed < 6 * (far.Tokens - just.Tokens), $"{far.Tokens - just.Tokens} tokens after the limit were read as {far.Consumed - just.Consumed}");
    }

    [Fact]
    public void AParenthesisPastTheLimit_IsRefused_BeforeTheParse()
    {
        int depth = SourceLimits.Nesting * 3;
        var refused = Parse("COMPUTE R = " + new string('(', depth) + "1" + new string(')', depth));
        Assert.Contains("nested more than", Assert.Single(refused.Messages), StringComparison.Ordinal);
        Assert.True(refused.Consumed <= 2 * refused.Tokens, $"{refused.Tokens} tokens were read as {refused.Consumed}");
    }

    /// <summary>A closed parenthesis is not open, and the count starts again at a period.</summary>
    [Fact]
    public void ClosedParentheses_AreNotCounted()
    {
        Assert.Empty(Parse("COMPUTE R = 0 " + string.Concat(Enumerable.Repeat("+ (1) ", SourceLimits.Nesting + 10))).Messages);
        Assert.Empty(Parse(string.Concat(Enumerable.Repeat("COMPUTE R = ((1)) . ", SourceLimits.Nesting)) + "COMPUTE R = 1").Messages);
    }
}
