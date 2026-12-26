// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Parsing;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ CONFORMING SOURCE PAYS NOTHING FOR THE BARE-VERB QUESTION. A reservation-gated
/// statement verb alone in its sentence (<c>GOBACK.</c>) is a legal statement, and the parse asks, to take it as a statement,
/// whether another sentence names the word as a procedure (<c>ProcedureNameReadings.NamedAsAProcedureElsewhere</c>). The
/// evidence is gathered once per word, and a token that is itself a bare verb sentence is no reference without a read, so a
/// program of N <c>GOBACK.</c> paragraphs costs no speculative read at all. The witness is the count of reads the parser made
/// (a structural guard, never a wall-clock limit): the first version read the sentence of every other GOBACK for each
/// GOBACK, quadratic in them (800 paragraphs took 36 s).
/// </summary>
public sealed class BareVerbSentenceEvidenceTests
{
    [Theory]
    [InlineData(2002)]
    [InlineData(2023)]
    public void ProgramOfBareGobackParagraphs_MakesNoSpeculativeRead(int edition)
    {
        var text = "PROCEDURE DIVISION.\n" + string.Concat(Enumerable.Range(1, 60).Select(n => $"P{n}.\n    GOBACK.\n"));
        var lexer = new CobolLexer(new AntlrInputStream(text));
        lexer.RemoveErrorListeners();
        var parser = new CobolParserCore(new CommonTokenStream(lexer)) { Edition = EditionInfo.Of(edition, false) };
        parser.RemoveErrorListeners();
        var tree = parser.procedureDivision();
        Assert.Equal(0, parser.NumberOfSyntaxErrors);
        Assert.Equal(60, tree.GetText().Split("GOBACK", StringSplitOptions.None).Length - 1);
        Assert.Equal(0, parser.ProcedureNames.ProcedureNameReadsMade);
    }

    /// <summary>The evidence still decides: one reference elsewhere (<c>PERFORM GOBACK.</c>) is found once, whatever the number
    /// of bare sentences asking.</summary>
    [Fact]
    public void AReferenceElsewhere_IsFoundWithOneReadPerNonBareSentence()
    {
        var text = "PROCEDURE DIVISION.\nMAIN-P.\n    PERFORM GOBACK.\n    STOP RUN.\n"
                   + string.Concat(Enumerable.Range(1, 20).Select(n => $"Q{n}.\n    GOBACK.\n"));
        var lexer = new CobolLexer(new AntlrInputStream(text));
        lexer.RemoveErrorListeners();
        var parser = new CobolParserCore(new CommonTokenStream(lexer)) { Edition = EditionInfo.Of(2023, false) };
        parser.RemoveErrorListeners();
        parser.procedureDivision();
        Assert.True(parser.ProcedureNames.ProcedureNameReadsMade == 1,
            $"the evidence is gathered once for the word, got {parser.ProcedureNames.ProcedureNameReadsMade} reads");
    }

    private const string ReferencedGoback = "PROCEDURE DIVISION.\nMAIN-P.\n    PERFORM GOBACK.\n    STOP RUN.\nQ1.\n    GOBACK.\nQ2.\n    IF 1 = 1 GOBACK END-IF.\n";

    private static (CobolParserCore Parser, CommonTokenStream Tokens) ParserOf(string text)
    {
        var lexer = new CobolLexer(new AntlrInputStream(text));
        lexer.RemoveErrorListeners();
        var tokens = new CommonTokenStream(lexer);
        var parser = new CobolParserCore(tokens) { Edition = EditionInfo.Of(2023, false) };
        parser.RemoveErrorListeners();
        return (parser, tokens);
    }

    /// <summary>The references gathered in one pass stay true for the next while the token stream is as it was: the SLL
    /// pass and the LL pass after it, and a gate round that changes nothing, each reset the parser and parse the same tokens, and a
    /// rescan of the whole program per pass is what the memo kept across <c>Reset</c> removes.</summary>
    [Fact]
    public void References_AreGatheredOncePerTokenStream_NotOncePerPass()
    {
        var (parser, tokens) = ParserOf(ReferencedGoback);
        tokens.Fill();   // the parser runs over a complete stream, as the compiler's rewriters leave it
        parser.procedureDivision();
        int firstPass = parser.ProcedureNames.ProcedureNameReadsMade;
        Assert.True(firstPass > 0, "the program must make the speculative read this test counts");
        tokens.Seek(0);
        parser.Reset();
        parser.procedureDivision();
        Assert.Equal(firstPass, parser.ProcedureNames.ProcedureNameReadsMade);
    }

    /// <summary>A token whose type changes between passes (the reservation gate frees a word) makes the evidence stale: the next pass rescans.</summary>
    [Fact]
    public void References_AreGatheredAgain_WhenATokenIsRetyped()
    {
        var (parser, tokens) = ParserOf(ReferencedGoback);
        tokens.Fill();   // the parser runs over a complete stream, as the compiler's rewriters leave it
        parser.procedureDivision();
        int firstPass = parser.ProcedureNames.ProcedureNameReadsMade;
        var freed = tokens.GetTokens().Where(t => t.Type == CobolLexer.GOBACK).ElementAt(2);   // the one inside the IF
        ((CommonToken)freed).Type = CobolLexer.IDENTIFIER;
        tokens.Seek(0);
        parser.Reset();
        parser.procedureDivision();
        Assert.True(parser.ProcedureNames.ProcedureNameReadsMade > firstPass, $"a changed stream must not be answered from the earlier pass memo: {firstPass} then {parser.ProcedureNames.ProcedureNameReadsMade}");
    }

    /// <summary>Every speculative reading predicts through the one DFA: two parsers' readings predict through the SAME
    /// DFA instance, which holds what the first learned. Read through each parser's own <c>LastReadingDfa</c>, so a parallel test
    /// class's parse cannot move what is asserted.</summary>
    [Fact]
    public void Readings_ShareOneWarmPredictionDfa()
    {
        var (first, _) = ParserOf(ReferencedGoback);
        first.procedureDivision();
        var learned = first.Readings.LastReadingDfa;
        Assert.NotNull(learned);
        Assert.True(learned.Sum(d => d.states.Count) > 0, "the first parser's readings learned no DFA state");
        var (second, _) = ParserOf(ReferencedGoback);
        second.procedureDivision();
        Assert.Same(learned, second.Readings.LastReadingDfa);
    }
}
