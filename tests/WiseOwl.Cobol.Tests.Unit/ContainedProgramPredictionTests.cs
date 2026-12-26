// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Parsing;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// Which program contains which is decided by the end markers (ISO §2023:10.7.3 SR1), in a source with a syntax error as in one
/// without, and the decision reads the stream once, not once per contained program.
/// </summary>
public sealed class ContainedProgramPredictionTests
{
    /// <summary>A token stream that counts how far it is read: the prediction reads ahead by consuming.</summary>
    private sealed class CountingStream(ITokenSource source) : CommonTokenStream(source)
    {
        public int Consumed { get; private set; }
        public override void Consume() { Consumed++; base.Consume(); }
    }

    private sealed class Witness : IAntlrErrorListener<IToken>
    {
        public int Errors { get; private set; }
        public void SyntaxError(TextWriter output, IRecognizer recognizer, IToken offendingSymbol, int line, int charPositionInLine,
            string msg, RecognitionException e) => Errors++;
    }

    private static (CobolParserCore.CompilationUnitContext Tree, int Consumed) Parse(string text)
    {
        var lexer = new CobolLexer(new AntlrInputStream(text));
        lexer.RemoveErrorListeners();
        var tokens = new CountingStream(lexer);
        var parser = CobolTokenStream.Parser(tokens, EditionInfo.Of(2023), CobolWordsMap.Empty);
        var witness = new Witness();
        var tree = CobolTokenStream.ParseWithinLimits(parser, tokens, witness, witness);
        Assert.True(parser.NumberOfSyntaxErrors > 0);   // the full-context pass is the one that built the tree
        return (tree, tokens.Consumed);
    }

    private static string Unit(string name, string body = "") =>
        $"IDENTIFICATION DIVISION. PROGRAM-ID. {name}. PROCEDURE DIVISION. {name}-P. DISPLAY \"{name}\". {body}";

    private static string Shape(CobolParserCore.CompilationUnitContext tree)
    {
        return string.Join(" ", tree.compilationGroup().SelectMany(g => g.programUnit())
            .Select(u => Name(u.identificationDivision()) + Inner(u.nestedProgram())));

        static string Name(CobolParserCore.IdentificationDivisionContext d) => d.identificationBody().programIdParagraph().programName().GetText();
        static string Inner(CobolParserCore.NestedProgramContext[] inner) =>
            inner.Length == 0 ? "" : "(" + string.Join(" ", inner.Select(n => Name(n.identificationDivision()) + Inner(n.nestedProgram()))) + ")";
    }

    private const string Stray = "MOVE TO. ";

    [Fact]
    public void TheEndMarkers_SayWhichProgramContainsWhich()
    {
        // B and C are each ended before A is, so A contains both, and C contains D.
        Assert.Equal("A(B C(D))", Shape(Parse(Unit("A") + Unit("B", Stray) + "END PROGRAM B. " + Unit("C") + Unit("D")
            + "END PROGRAM D. END PROGRAM C. END PROGRAM A.").Tree));
        // The one marker ends C: A and B are programs of their own, and B contains C.
        Assert.Equal("A B(C)", Shape(Parse(Unit("A", Stray) + Unit("B") + Unit("C") + "END PROGRAM C.").Tree));
        // Two programs one after the other, the last without its marker, which only the last may omit.
        Assert.Equal("A B", Shape(Parse(Unit("A", Stray) + "END PROGRAM A. " + Unit("B")).Tree));
    }

    [Fact]
    public void TheReadingAhead_GrowsWithTheText_NotWithItsSquare()
    {
        static int Read(int contained) => Parse(Unit("OUTER")
            + string.Concat(Enumerable.Range(0, contained).Select(i => Unit($"IN{i}") + $"END PROGRAM IN{i}. "))
            + Stray + "END PROGRAM OUTER.").Consumed;
        int ten = Read(10), forty = Read(40);
        Assert.True(forty < 5 * ten, $"10 contained programs read {ten} tokens and 40 read {forty}");
    }
}
