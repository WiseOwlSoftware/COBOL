// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Frontend.Pipeline;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary><see cref="InlinePerformReading"/> (kb/Work PB8562). §2023:14.9.28.2 prints END-PERFORM of the inline formats outside brackets, so
/// it is required (§2023:5.2.6.2), and §2023:8.3.2.1 SR1 leaves a reserved word no reading as a procedure-name. So a PERFORM without
/// its END-PERFORM is the fault, whatever word the PERFORM inside it begins with, and the word that is right is not.</summary>
public sealed class InlinePerformReadingTests
{
    /// <summary>The front end's answer: no tree where it reported a syntax error.</summary>
    private static (IParseTree? Tree, List<Diagnostic> Diagnostics) Parse(string statements, int edition, bool permissive = false)
    {
        string path = Path.Combine(Path.GetTempPath(), "cn_ipr_" + Guid.NewGuid().ToString("N")[..8] + ".cob");
        File.WriteAllText(path, "IDENTIFICATION DIVISION.\nPROGRAM-ID. P.\nPROCEDURE DIVISION.\nMAIN-P.\n" + statements);
        try
        {
            var diagnostics = new DiagnosticBag();
            var tree = new FrontendDriver(new FrontendOptions { InitialFormat = TestSourceFormat.Inline, DialectLevel = edition, Permissive = permissive })
                .Parse(path, diagnostics).Tree;
            return (tree, [.. diagnostics.Diagnostics]);
        }
        finally { FileHarness.TryDelete(path); }
    }

    /// <summary>The code and the place of each report, line and column counted from 1 as the compiler prints them.</summary>
    private static string Places(IEnumerable<Diagnostic> diagnostics) =>
        string.Join(" ", diagnostics.Select(d => $"{d.Code}@{d.Location?.Line + 1},{d.Location?.Column + 1}"));

    private const string AWhen = "WHEN EC-DATA CONTINUE";

    /// <summary>The first statement stands at line 5. One report, at the PERFORM that is not closed; the inner PERFORM, which is legal, draws none.
    /// The spelling with WITH and the one without are the same phrase (§2023:14.9.28.2: WITH is not underlined).</summary>
    [Theory]
    // The outer PERFORM of each format, and the inner one in each place a statement of it may stand.
    [InlineData("PERFORM\nDISPLAY \"A\"\nWHEN EC-SIZE\nPERFORM {0} CONTINUE\n" + AWhen + " END-PERFORM\nSTOP RUN.", "COBOL2996@5,1", "the period that ends its sentence")]
    [InlineData("PERFORM\nPERFORM {0} CONTINUE\n" + AWhen + " END-PERFORM\nWHEN EC-SIZE CONTINUE\nSTOP RUN.", "COBOL2996@5,1", "the period that ends its sentence")]
    [InlineData("PERFORM\nCONTINUE\nWHEN EC-SIZE CONTINUE\nFINALLY PERFORM {0} CONTINUE\n" + AWhen + " END-PERFORM\nSTOP RUN.", "COBOL2996@5,1", "the period that ends its sentence")]
    [InlineData("PERFORM 2 TIMES\nPERFORM {0} CONTINUE\n" + AWhen + " END-PERFORM\nSTOP RUN.", "COBOL2996@5,1", "the period that ends its sentence")]
    [InlineData("CONTINUE\nPERFORM {0}\nPERFORM {0} CONTINUE\n" + AWhen + " END-PERFORM\nSTOP RUN.", "COBOL2996@6,1", "the period that ends its sentence")]
    // The statement around it, and the end of the source, end it as well.
    [InlineData("IF 1 = 1\nPERFORM\nCONTINUE\nWHEN EC-SIZE\nPERFORM {0} CONTINUE\n" + AWhen + " END-PERFORM\nEND-IF\nSTOP RUN.", "COBOL2996@6,1", "the 'END-IF' of the statement around it")]
    [InlineData("PERFORM 2 TIMES\nPERFORM {0} CONTINUE\n" + AWhen + " END-PERFORM\n", "COBOL2996@5,1", "the end of the source")]
    // The PERFORM with the phrase is itself the one not closed.
    [InlineData("PERFORM {0}\nCONTINUE\n" + AWhen + "\nSTOP RUN.", "COBOL2996@5,1", "the period that ends its sentence")]
    [InlineData("PERFORM {0}\nCONTINUE.\nSTOP RUN.", "COBOL2996@5,1", "the period that ends its sentence")]
    public void APerformThatIsNotClosed_IsNamed_WithEitherSpellingOfTheLocationPhrase(string statements, string expected, string before)
    {
        foreach (string phrase in (string[])["LOCATION", "WITH LOCATION"])
            foreach (bool permissive in (bool[])[false, true])
            {
                var (_, diagnostics) = Parse(string.Format(CultureInfo.InvariantCulture, statements, phrase), 2023, permissive);
                Assert.Equal($"{phrase} {expected}", $"{phrase} {Places(diagnostics)}");
                Assert.Contains($"This PERFORM statement is not closed: no END-PERFORM is written before {before}.", diagnostics[0].Message);
            }
    }

    /// <summary>GOBACK, a whole statement in one word, is the same mechanism at each edition that reserves it (§2002:8.9, §2014:8.9, §2023:8.9).</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void APerformThatIsNotClosed_IsNamed_WhenTheInnerOneHoldsOneGoback(int edition)
        => Assert.Equal("COBOL2996@5,1", Places(Parse("PERFORM 2 TIMES\nPERFORM GOBACK END-PERFORM\nSTOP RUN.", edition).Diagnostics));

    /// <summary>The statement named is the PERFORM, never a statement inside it that the words before the fault have ended or that may end there:
    /// the END-IF of an IF and the END-EVALUATE of an EVALUATE stand in brackets (§2023:14.9.19.2, §2023:14.9.13.2).</summary>
    [Theory]
    [InlineData("PERFORM 2 TIMES\nIF 1 = 1 CONTINUE\nSTOP RUN.")]
    [InlineData("PERFORM 2 TIMES\nIF 1 = 1 CONTINUE\nSTOP RUN")]
    [InlineData("PERFORM 2 TIMES\nIF 1 = 1\nPERFORM GOBACK END-PERFORM")]
    [InlineData("PERFORM 2 TIMES\nIF 1 = 1\nPERFORM CONTINUE END-PERFORM\nSTOP RUN.")]
    [InlineData("PERFORM 2 TIMES\nEVALUATE 1 WHEN 1 CONTINUE\nWHEN 2 PERFORM GOBACK END-PERFORM\nSTOP RUN.")]
    [InlineData("PERFORM 2 TIMES\nPERFORM GOBACK END-PERFORM")]
    public void AStatementInsideThatHasEndedOrMayEnd_IsNotNamed(string statements)
    {
        var (_, diagnostics) = Parse(statements, 2023);
        Assert.Equal("COBOL2996@5,1", Places(diagnostics));
        Assert.StartsWith("This PERFORM statement", diagnostics[0].Message, StringComparison.Ordinal);
    }

    /// <summary>Each unclosed PERFORM of the program is one fault.</summary>
    [Fact]
    public void TwoSentences_HaveOneReportEach()
        => Assert.Equal("COBOL2996@5,1 COBOL2996@7,1", Places(Parse(
            "PERFORM 2 TIMES\nPERFORM LOCATION CONTINUE " + AWhen + " END-PERFORM.\nPERFORM 3 TIMES\nPERFORM GOBACK END-PERFORM.\nSTOP RUN.", 2023).Diagnostics));

    /// <summary>The word stays the procedure-name it is written as, for the later COBOL0901 and COBOL1639, where the inline format does not take
    /// it and what follows it, and where the program has a procedure of that name.</summary>
    [Theory]
    [InlineData("PERFORM LOCATION.\nSTOP RUN.")]
    [InlineData("PERFORM LOCATION THRU P2.\nSTOP RUN.\nP2. CONTINUE.")]
    [InlineData("PERFORM LOCATION 2 TIMES.\nSTOP RUN.")]
    [InlineData("PERFORM GOBACK.\nSTOP RUN.")]
    [InlineData("PERFORM RECEIVE.\nSTOP RUN.")]
    [InlineData("PERFORM LOCATION\nSTOP RUN.\nLOCATION.\nCONTINUE.")]
    [InlineData("PERFORM 2 TIMES\nPERFORM LOCATION\nEND-PERFORM\nSTOP RUN.\nLOCATION SECTION.\nP2. CONTINUE.")]
    public void AWordTheInlineFormatDoesNotTake_OrThatNamesAProcedure_IsAProcedureName(string statements)
    {
        var (tree, diagnostics) = Parse(statements, 2023);
        Assert.Equal("", Places(diagnostics));
        Assert.Contains(PerformsOf(tree!), p => p.END_PERFORM() is null);
    }

    /// <summary>The closed twin is legal, and is the inline format at every depth.</summary>
    [Fact]
    public void TheClosedTwin_Parses()
    {
        var (tree, diagnostics) = Parse("PERFORM\nCONTINUE\nWHEN EC-SIZE\nPERFORM LOCATION CONTINUE\n" + AWhen + " END-PERFORM\nEND-PERFORM\nSTOP RUN.", 2023);
        Assert.Equal("", Places(diagnostics));
        Assert.Equal(2, PerformsOf(tree!).Count(p => p.END_PERFORM() is not null));
    }

    /// <summary>PERFORM_INLINE is a type of the parse alone: the tree and the tokens handed on hold the word as the PERFORM it is.</summary>
    [Fact]
    public void WhatTheParseHandsOn_HoldsNoPerformInline()
    {
        var edition = EditionInfo.Of(2023);
        var flag = new SyntaxErrorFlag();
        var (tokens, _) = CobolTokenStream.Prepare("IDENTIFICATION DIVISION. PROGRAM-ID. P. PROCEDURE DIVISION. PERFORM 2 TIMES PERFORM GOBACK END-PERFORM STOP RUN.",
            edition, TokenRetypes.None, () => flag, CobolTokenStream.NoDebuggingLines, rewriteZero: true, CobolTokenStream.Retype.WholeText);
        var parser = CobolTokenStream.Parser(tokens, edition, TokenRetypes.None.CobolWords);

        var (tree, offenders) = ReservationGateRewriter.ParseToFixpoint(parser, tokens, TokenRetypes.None, new DiagnosticBag(), _ => null);

        Assert.Same(tokens.GetTokens().First(t => t.Text == "PERFORM"), Assert.Single(offenders));   // the PERFORM that is not closed
        Assert.Equal(2, tokens.GetTokens().Count(t => t.Type == CobolLexer.PERFORM));
        Assert.DoesNotContain(tokens.GetTokens(), t => t.Type == CobolParserCore.PERFORM_INLINE);
        Assert.DoesNotContain(Nodes(tree).OfType<ITerminalNode>(), t => t.Symbol.Type == CobolParserCore.PERFORM_INLINE);
    }

    private static List<CobolParserCore.PerformStatementContext> PerformsOf(IParseTree tree) =>
        [.. Nodes(tree).OfType<CobolParserCore.PerformStatementContext>()];

    private static IEnumerable<IParseTree> Nodes(IParseTree node) =>
        Enumerable.Range(0, node.ChildCount).SelectMany(i => Nodes(node.GetChild(i))).Prepend(node);
}
