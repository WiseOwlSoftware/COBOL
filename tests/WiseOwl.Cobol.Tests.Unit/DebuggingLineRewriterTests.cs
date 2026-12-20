// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Parsing;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// Owner decision R56: a fixed-form debugging line reaches the lexer as
/// <see cref="TextCarrier.DebugLine.Text"/> plus its program text, and <see cref="DebuggingLineRewriter"/>
/// keeps its tokens (the line is SOURCE) or moves them to the <see cref="CobolLexer.ABSENT_DEBUG_LINE"/> channel (the line
/// is a COMMENT) according to the program's SOURCE-COMPUTER … WITH DEBUGGING MODE clause. The scope of the clause is
/// ISO §2023:12.3.5.4 GR1: "All clauses of the SOURCE-COMPUTER paragraph apply to the source unit in which they are
/// explicitly or implicitly specified and to any source unit contained within that source unit" — the source unit, so a
/// sibling program does not inherit it and a contained one does.
/// </summary>
public sealed class DebuggingLineRewriterTests
{
    private static readonly string Carrier = TextCarrier.DebugLine.Text;

    /// <summary>A debugging line as the logical conversion writes it.</summary>
    private static string D(string text) => Carrier + text;

    private static List<IToken> Rewritten(string[] lines, bool hideAll = false, CobolWordsMap? words = null)
    {
        var lexer = new CobolLexer(new AntlrInputStream(string.Join("\n", lines) + "\n"));
        if (words is not null) (TokenRetypes.None with { CobolWords = words }).PrimeLexer(lexer, EditionInfo.Latest);
        var stream = new CommonTokenStream(lexer);
        if (hideAll) DebuggingLineRewriter.HideAll(stream);
        else DebuggingLineRewriter.Rewrite(stream, DebuggingLinePlacement.AfterObjectComputer);
        return [.. stream.GetTokens()];
    }

    /// <summary>The words of the debugging line whose text contains <paramref name="marker"/>, with the channel each token
    /// ended on — the default channel when the line is source, the absent-line channel when it is a comment.</summary>
    private static int[] ChannelsOf(List<IToken> tokens, string marker)
    {
        int at = tokens.FindIndex(t => t.Type == CobolLexer.DEBUG_LINE && Lines(tokens, t).Any(x => x.Text == marker));
        Assert.True(at >= 0, $"no debugging line holds the word {marker}");
        return [.. Lines(tokens, tokens[at]).Select(t => t.Channel)];
    }

    private static IEnumerable<IToken> Lines(List<IToken> tokens, IToken marker)
        => tokens.Skip(tokens.IndexOf(marker) + 1).TakeWhile(t => t.Type != TokenConstants.EOF && t.Line == marker.Line);

    private static void AssertSource(List<IToken> tokens, string marker)
        => Assert.All(ChannelsOf(tokens, marker), c => Assert.Equal(TokenConstants.DefaultChannel, c));

    private static void AssertComment(List<IToken> tokens, string marker)
        => Assert.All(ChannelsOf(tokens, marker), c => Assert.Equal(CobolLexer.ABSENT_DEBUG_LINE, c));

    [Fact]
    public void NoClause_TheLineIsAComment_AndItsMarkerLeavesWithIt()
    {
        var tokens = Rewritten(["PROGRAM-ID. P.", "SOURCE-COMPUTER. IBM-PC.", D("DISPLAY NOCLAUSE."), "STOP RUN."]);
        AssertComment(tokens, "NOCLAUSE");
        Assert.Equal(CobolLexer.ABSENT_DEBUG_LINE, tokens.Single(t => t.Type == CobolLexer.DEBUG_LINE).Channel);   // a text-less debugging line is found absent by its marker
        Assert.Contains(tokens, t => t.Text == "STOP" && t.Channel == TokenConstants.DefaultChannel);
    }

    [Theory]
    [InlineData("SOURCE-COMPUTER. IBM-PC WITH DEBUGGING MODE.")]
    [InlineData("SOURCE-COMPUTER. IBM-PC DEBUGGING MODE.")]                  // WITH is not underlined: optional
    [InlineData("SOURCE-COMPUTER. IBM-PC\n WITH DEBUGGING MODE\n .")]       // across lines
    public void TheClause_KeepsTheLineAsSource(string paragraph)
    {
        var tokens = Rewritten(["PROGRAM-ID. P.", .. paragraph.Split('\n'), D("DISPLAY CLAUSED."), "STOP RUN."]);
        AssertSource(tokens, "CLAUSED");
    }

    [Fact]
    public void ALineBeforeTheClause_InTheSameUnit_IsKept()
    {
        // The clause is the unit's, wherever its line stands relative to it.
        var tokens = Rewritten(["PROGRAM-ID. P.", D("DISPLAY EARLY."), "SOURCE-COMPUTER. IBM-PC WITH DEBUGGING MODE.", "STOP RUN."]);
        AssertSource(tokens, "EARLY");
    }

    [Fact]
    public void AContainedUnit_InheritsItsContainersClause_AndASiblingDoesNot()
    {
        var tokens = Rewritten([
            "PROGRAM-ID. OUTER.", "SOURCE-COMPUTER. IBM-PC WITH DEBUGGING MODE.", D("DISPLAY OUTERLINE."),
            "PROGRAM-ID. INNER.", D("DISPLAY INNERLINE."), "END PROGRAM INNER.",
            D("DISPLAY AFTERINNER."), "END PROGRAM OUTER.",
            "PROGRAM-ID. SIBLING.", D("DISPLAY SIBLINGLINE."), "END PROGRAM SIBLING."]);
        AssertSource(tokens, "OUTERLINE");
        AssertSource(tokens, "INNERLINE");        // §2023:12.3.5.4 GR1: any source unit contained within it
        AssertSource(tokens, "AFTERINNER");       // back in the container once the contained unit ended
        AssertComment(tokens, "SIBLINGLINE");     // a separate unit names no clause
    }

    [Fact]
    public void AContainedUnitsOwnClause_DoesNotReachItsContainer()
    {
        var tokens = Rewritten([
            "PROGRAM-ID. OUTER.", D("DISPLAY OUTERLINE."),
            "PROGRAM-ID. INNER.", "SOURCE-COMPUTER. IBM-PC WITH DEBUGGING MODE.", D("DISPLAY INNERLINE."),
            "END PROGRAM INNER.", D("DISPLAY AFTERINNER."), "END PROGRAM OUTER."]);
        AssertComment(tokens, "OUTERLINE");
        AssertSource(tokens, "INNERLINE");
        AssertComment(tokens, "AFTERINNER");
    }

    [Fact]
    public void AClauseWrittenOnADebuggingLine_DoesNotDecideItsOwnLine()
    {
        var tokens = Rewritten(["PROGRAM-ID. P.", D("SOURCE-COMPUTER. IBM-PC WITH DEBUGGING MODE."), D("DISPLAY SELF.")]);
        AssertComment(tokens, "SELF");
    }

    [Fact]
    public void AnEmptySourceComputerParagraph_DoesNotReadTheNextParagraphsWords()
    {
        // §2023:12.3.5.3 SR1 lets the second period go with no computer-name: the scan ends at the next header word.
        var tokens = Rewritten(["PROGRAM-ID. P.", "SOURCE-COMPUTER.", "OBJECT-COMPUTER. IBM-PC DEBUGGING MODE.", D("DISPLAY SPILL.")]);
        AssertComment(tokens, "SPILL");
    }

    /// <summary>The rewriter finds a unit's boundaries and its SOURCE-COMPUTER clause by token TYPE, so it must
    /// see the words ISO §2023:7.3.10.4 made of them — a SUBSTITUTE literal-5 for SOURCE-COMPUTER is that paragraph header
    /// (GR4), and a unit headed by a synonym of PROGRAM-ID is a unit. The lexer applies the directive as it emits each token,
    /// so the filled stream the rewriter reads already carries the effective types.</summary>
    [Fact]
    public void ASynonymOfSourceComputer_StillDeclaresTheMode()
    {
        var words = new CobolWordsMap([new CobolWordsOp(CobolWordsAction.Substitute, "SOURCE-COMPUTER", "MACHINE", default)]);
        var tokens = Rewritten(["PROGRAM-ID. P.", "MACHINE. IBM-PC WITH DEBUGGING MODE.", D("DISPLAY VIAMACHINE."), "STOP RUN."],
            words: words);
        AssertSource(tokens, "VIAMACHINE");
    }

    [Fact]
    public void ASynonymOfProgramId_BoundsTheSourceUnit_SoASiblingDoesNotInheritTheClause()
    {
        var words = new CobolWordsMap([new CobolWordsOp(CobolWordsAction.Substitute, "PROGRAM-ID", "PGM-NAME", default)]);
        var tokens = Rewritten([
            "PGM-NAME. FIRST.", "SOURCE-COMPUTER. IBM-PC WITH DEBUGGING MODE.", D("DISPLAY FIRSTLINE."), "END PROGRAM FIRST.",
            "PGM-NAME. SECOND.", D("DISPLAY SECONDLINE."), "END PROGRAM SECOND."], words: words);
        AssertSource(tokens, "FIRSTLINE");
        AssertComment(tokens, "SECONDLINE");     // a separate unit names no clause
    }

    /// <summary>The markers of the debugging lines the stream keeps as SOURCE are named to the caller, who
    /// diagnoses the ones the logical conversion passed over as comments (a source line between the parts of a literal). The
    /// lines of a unit with no clause are comments, and a comment is named to no one.</summary>
    [Fact]
    public void Rewrite_NamesTheDebuggingLinesThatAreSource_PerUnit()
    {
        string[] lines = [
            "PROGRAM-ID. A.", "SOURCE-COMPUTER. IBM-PC WITH DEBUGGING MODE.", D("DISPLAY KEPT."), "END PROGRAM A.",
            "PROGRAM-ID. B.", D("DISPLAY HIDDEN."), "END PROGRAM B."];
        var stream = new CommonTokenStream(new CobolLexer(new AntlrInputStream(string.Join("\n", lines) + "\n")));
        var reading = DebuggingLineRewriter.Rewrite(stream, DebuggingLinePlacement.AfterObjectComputer);
        Assert.Null(reading.FirstSourceRegionLine);
        var kept = Assert.Single(reading.SourceLines);
        Assert.Equal(CobolLexer.DEBUG_LINE, kept.Type);
        Assert.Equal(3, kept.Line);                       // the line of unit A; unit B's line is a comment
    }

    /// <summary>§1985:VI.7.3: "A debugging line is only permitted in the separately compiled program after the
    /// OBJECT-COMPUTER paragraph" — the lines that begin before that paragraph's end, or, in a unit with no such paragraph,
    /// before its Data or Procedure Division, are named, with or without the mode.</summary>
    [Theory]
    [InlineData("PROGRAM-ID. P.|{D}|SOURCE-COMPUTER. X WITH DEBUGGING MODE.|OBJECT-COMPUTER. X.|PROCEDURE DIVISION.", 1)]
    [InlineData("PROGRAM-ID. P.|SOURCE-COMPUTER. X.|{D}|OBJECT-COMPUTER. X.|PROCEDURE DIVISION.", 1)]
    [InlineData("PROGRAM-ID. P.|SOURCE-COMPUTER. X.|OBJECT-COMPUTER. X|{D}|MEMORY SIZE 10 WORDS.|PROCEDURE DIVISION.", 1)]
    [InlineData("PROGRAM-ID. P.|SOURCE-COMPUTER. X.|OBJECT-COMPUTER. X.|{D}|DATA DIVISION.|{D}|PROCEDURE DIVISION.|{D}", 0)]
    [InlineData("PROGRAM-ID. P.|SOURCE-COMPUTER. X.|{D}|PROCEDURE DIVISION.|{D}", 1)]
    [InlineData("{D}|PROGRAM-ID. P.|OBJECT-COMPUTER. X.|{D}", 1)]
    [InlineData("PROGRAM-ID. O.|OBJECT-COMPUTER. X.|PROCEDURE DIVISION.|PROGRAM-ID. I.|{D}|PROCEDURE DIVISION.|END PROGRAM I.|END PROGRAM O.", 0)]   // a contained program follows its container's OBJECT-COMPUTER
    [InlineData("PROGRAM-ID. O.|PROCEDURE DIVISION.|PROGRAM-ID. I.|OBJECT-COMPUTER. X.|{D}|END PROGRAM I.|END PROGRAM O.", 0)]
    public void Rewrite_NamesTheDebuggingLinesBeforeTheEndOfObjectComputer(string program, int expected)
    {
        var stream = new CommonTokenStream(new CobolLexer(new AntlrInputStream(
            string.Join("\n", program.Split('|').Select(l => l == "{D}" ? D("DISPLAY X.") : l)) + "\n")));
        Assert.Equal(expected, DebuggingLineRewriter.Rewrite(stream, DebuggingLinePlacement.AfterObjectComputer).MisplacedLines.Count);
    }

    /// <summary>§2002:6.2.7: "A debugging line is permitted anywhere in a compilation unit after the SOURCE-COMPUTER paragraph"
    /// (kb/Work PB7450): at 2002 the boundary is that paragraph's end, so a line between SOURCE-COMPUTER and OBJECT-COMPUTER, which
    /// COBOL-85 refuses, is in its place; a line before SOURCE-COMPUTER, or in a unit with none before its Data or Procedure
    /// Division, is named; the empty form ends at the next paragraph or the INPUT-OUTPUT SECTION.</summary>
    [Theory]
    [InlineData("PROGRAM-ID. P.|{D}|SOURCE-COMPUTER. X WITH DEBUGGING MODE.|OBJECT-COMPUTER. X.|PROCEDURE DIVISION.", 1)]
    [InlineData("PROGRAM-ID. P.|SOURCE-COMPUTER. X.|{D}|OBJECT-COMPUTER. X.|PROCEDURE DIVISION.", 0)]
    [InlineData("PROGRAM-ID. P.|SOURCE-COMPUTER. X|{D}|WITH DEBUGGING MODE.|PROCEDURE DIVISION.", 1)]
    [InlineData("PROGRAM-ID. P.|SOURCE-COMPUTER.|{D}|INPUT-OUTPUT SECTION.|PROCEDURE DIVISION.", 0)]
    [InlineData("PROGRAM-ID. P.|OBJECT-COMPUTER. X.|{D}|PROCEDURE DIVISION.|{D}", 1)]
    [InlineData("{D}|PROGRAM-ID. P.|SOURCE-COMPUTER. X.|{D}", 1)]
    [InlineData("PROGRAM-ID. O.|SOURCE-COMPUTER. X.|PROCEDURE DIVISION.|PROGRAM-ID. I.|{D}|PROCEDURE DIVISION.|END PROGRAM I.|END PROGRAM O.", 0)]
    public void Rewrite_At2002_NamesTheDebuggingLinesBeforeTheEndOfSourceComputer(string program, int expected)
    {
        var stream = new CommonTokenStream(new CobolLexer(new AntlrInputStream(
            string.Join("\n", program.Split('|').Select(l => l == "{D}" ? D("DISPLAY X.") : l)) + "\n")));
        Assert.Equal(expected, DebuggingLineRewriter.Rewrite(stream, DebuggingLinePlacement.AfterSourceComputer).MisplacedLines.Count);
    }

    /// <summary>An edition without debugging lines (COBOL 2014 on) has no placement rule: the line is the removed construct, and
    /// nothing is named misplaced.</summary>
    [Fact]
    public void Rewrite_WithNoPlacementRule_NamesNoLine()
    {
        var stream = new CommonTokenStream(new CobolLexer(new AntlrInputStream(
            string.Join("\n", new[] { D("DISPLAY X."), "PROGRAM-ID. P.", "PROCEDURE DIVISION." }) + "\n")));
        Assert.Empty(DebuggingLineRewriter.Rewrite(stream, placement: null).MisplacedLines);
    }

    [Fact]
    public void HideAll_HidesEveryLine_ClauseOrNot()
    {
        var tokens = Rewritten(["PROGRAM-ID. P.", "SOURCE-COMPUTER. IBM-PC WITH DEBUGGING MODE.", D("DISPLAY FRAGMENT.")], hideAll: true);
        AssertComment(tokens, "FRAGMENT");
    }

    [Fact]
    public void ASourceWithNoDebuggingLine_IsLeftByteIdentical()
    {
        var stream = new CommonTokenStream(new CobolLexer(new AntlrInputStream("PROGRAM-ID. P.\nSTOP RUN.\n")));
        stream.Fill();
        var before = stream.GetTokens().ToArray();
        DebuggingLineRewriter.Rewrite(stream, DebuggingLinePlacement.AfterObjectComputer);
        Assert.True(before.SequenceEqual(stream.GetTokens()), "no token object may be replaced when no line is carried");
    }

    /// <summary>A subscript is no lexer region of its own (there is no SUBSCRIPT mode), so a
    /// debugging line inside one is lexed like any other — the DEFAULT <see cref="CobolLexer.DEBUG_LINE"/> marker, its text
    /// as tokens behind it — and the rewriter decides it in place: SOURCE under the clause, the absent channel without it
    /// (ISO §2023:12.3.5.4 GR1). Nothing is named for a second lex: that is the PICTURE region's need alone
    /// (below).</summary>
    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public void ADebuggingLineInsideASubscript_IsLexedInPlace_AndTheClauseDecidesIt(bool clause)
    {
        string[] lines = ["PROGRAM-ID. P.", clause ? "SOURCE-COMPUTER. IBM-PC WITH DEBUGGING MODE." : "SOURCE-COMPUTER. IBM-PC.",
            "MOVE A(1", D("+ 2"), ") TO B."];
        var stream = new CommonTokenStream(new CobolLexer(new AntlrInputStream(string.Join("\n", lines) + "\n")));
        var named = DebuggingLineRewriter.Rewrite(stream, DebuggingLinePlacement.AfterObjectComputer).FirstSourceRegionLine;
        var tokens = stream.GetTokens();
        Assert.Single(tokens, t => t.Type == CobolLexer.DEBUG_LINE);
        Assert.DoesNotContain(tokens, t => t.Type == CobolLexer.DEBUG_LINE_IN_REGION);
        Assert.Null(named);
        var plus = tokens.Single(t => t.Text == "+");
        Assert.Equal(clause ? TokenConstants.DefaultChannel : CobolLexer.ABSENT_DEBUG_LINE, plus.Channel);
    }

    /// <summary>The lines a unit without the mode makes comment are returned, and only those, so the caller can read
    /// them as source (§1985:VI.7.3, "with or without"); blanking their carriers makes a second lex find no marker.</summary>
    [Fact]
    public void HiddenLines_AreTheLinesOfAUnitWithoutTheMode_AndBlankingTheirCarriersLeavesNoMarker()
    {
        string text = string.Join("\n", ["PROGRAM-ID. P.", "SOURCE-COMPUTER. IBM-PC.", D("DISPLAY ONE."), "STOP RUN.",
            "END PROGRAM P.", "PROGRAM-ID. Q.", "SOURCE-COMPUTER. IBM-PC WITH DEBUGGING MODE.", D("DISPLAY TWO."), "STOP RUN."]) + "\n";
        var first = new CommonTokenStream(new CobolLexer(new AntlrInputStream(text)));
        var reading = DebuggingLineRewriter.Rewrite(first, DebuggingLinePlacement.AfterObjectComputer);
        var hidden = reading.HiddenLines;
        Assert.Equal([3], hidden.Select(t => t.Line));
        Assert.Equal([8], reading.SourceLines.Select(t => t.Line));

        string blanked = DebuggingLineRewriter.WithCarriersBlanked(text, hidden);
        Assert.Equal(text.Length, blanked.Length);
        var second = new CommonTokenStream(new CobolLexer(new AntlrInputStream(blanked)));
        Assert.Equal([8], DebuggingLineRewriter.Rewrite(second, DebuggingLinePlacement.AfterObjectComputer).SourceLines.Select(t => t.Line));                                      // only the other unit's line still carries a marker
        Assert.Equal(blanked, DebuggingLineRewriter.WithCarriersBlanked(blanked, hidden)); // a blank carrier is left as it stands
    }

    /// <summary>The second lex, over the one region that still needs it — an open PICTURE character-string:
    /// blanking the carrier keeps every column and offset, and the second lex reads the line's text as the picture.</summary>
    [Fact]
    public void WithCarriersBlanked_MakesTheLineSourceAtTheSameColumns_AndTheSecondLexSeesNoMarker()
    {
        string text = string.Join("\n", ["PROGRAM-ID. P.", "SOURCE-COMPUTER. IBM-PC WITH DEBUGGING MODE.",
            "01 X PIC", D("X(5)."), "   VALUE 'A'."]) + "\n";
        var first = new CommonTokenStream(new CobolLexer(new AntlrInputStream(text)));
        string blanked = DebuggingLineRewriter.WithCarriersBlanked(text, [DebuggingLineRewriter.Rewrite(first, DebuggingLinePlacement.AfterObjectComputer).FirstSourceRegionLine!]);
        Assert.Equal(text.Length, blanked.Length);
        Assert.Equal(text.Count(c => c == '\n'), blanked.Count(c => c == '\n'));

        var second = new CommonTokenStream(new CobolLexer(new AntlrInputStream(blanked)));
        Assert.Null(DebuggingLineRewriter.Rewrite(second, DebuggingLinePlacement.AfterObjectComputer).FirstSourceRegionLine);
        var picture = second.GetTokens().Single(t => t.Text == "X(5)");                   // lexed as the picture this time
        Assert.Equal(D("").Length, picture.Column);                                        // the text keeps its column
        Assert.DoesNotContain(second.GetTokens(), t => t.Type is CobolLexer.DEBUG_LINE or CobolLexer.DEBUG_LINE_IN_REGION);
    }

    [Fact]
    public void ADebuggingLineInsideAPicture_IsRegionLine_TooAndItsTextIsNotLexedAsThePictureString()
    {
        var stream = new CommonTokenStream(new CobolLexer(new AntlrInputStream(
            string.Join("\n", ["01 X PIC", D("X(5)."), "   VALUE 'A'."]) + "\n")));
        stream.Fill();
        Assert.Single(stream.GetTokens(), t => t.Type == CobolLexer.DEBUG_LINE_IN_REGION);
        Assert.DoesNotContain(stream.GetTokens(), t => t.Text == "X(5).");   // PICMODE skipped the line; it still waits for its string
    }

    private static List<IToken> RewrittenWithSections(string[] lines)
    {
        var stream = new CommonTokenStream(new CobolLexer(new AntlrInputStream(string.Join("\n", lines) + "\n")));
        DebuggingLineRewriter.Rewrite(stream, DebuggingLinePlacement.AfterObjectComputer, debuggingSectionsAreComments: true);
        return [.. stream.GetTokens()];
    }

    private static string[] Unit(string computer, params string[] declaratives) =>
        [.. new[] { "PROGRAM-ID. P.", computer, "PROCEDURE DIVISION." }, .. declaratives, "MAIN SECTION.", "P1.", "STOP RUN."];

    private static string[] DefaultChannelWords(List<IToken> tokens) =>
        [.. tokens.Where(t => t.Channel == TokenConstants.DefaultChannel && t.Type != TokenConstants.EOF).Select(t => t.Text)];

    /// <summary>§1985:XV.2.1.3 GR2: without WITH DEBUGGING MODE a USE FOR DEBUGGING section is comment text, so its words
    /// leave the default channel whatever they are, and the DECLARATIVES portion that held only such sections leaves with them.</summary>
    [Fact]
    public void NoMode_ADebuggingSectionIsComment_AndSoIsAPortionHoldingNothingElse()
    {
        var words = DefaultChannelWords(RewrittenWithSections(Unit("SOURCE-COMPUTER. X.",
            "DECLARATIVES.", "DBG SECTION.", "USE FOR DEBUGGING ON ALL PROCEDURES.", "DBG-P.", "THIS IS NOT COBOL.", "END DECLARATIVES.")));
        Assert.DoesNotContain("DBG", words);
        Assert.DoesNotContain("COBOL", words);
        Assert.DoesNotContain("DECLARATIVES", words);
        Assert.Contains("MAIN", words);
    }

    [Fact]
    public void NoMode_OnlyTheDebuggingSectionOfAMixedPortionIsComment()
    {
        var words = DefaultChannelWords(RewrittenWithSections(Unit("SOURCE-COMPUTER. X.",
            "DECLARATIVES.", "ERR SECTION.", "USE AFTER STANDARD ERROR PROCEDURE ON F.", "E1.", "EXIT.",
            "DBG SECTION.", "USE FOR DEBUGGING ON ALL PROCEDURES.", "DBG-P.", "NOT COBOL TEXT.", "END DECLARATIVES.")));
        Assert.Contains("ERR", words);
        Assert.Contains("DECLARATIVES", words);   // the portion still holds a section that is source
        Assert.DoesNotContain("DBG", words);
        Assert.DoesNotContain("TEXT", words);
    }

    [Fact]
    public void WithMode_ADebuggingSectionIsSource()
    {
        var words = DefaultChannelWords(RewrittenWithSections(Unit("SOURCE-COMPUTER. X WITH DEBUGGING MODE.",
            "DECLARATIVES.", "DBG SECTION.", "USE FOR DEBUGGING ON ALL PROCEDURES.", "DBG-P.", "DISPLAY 1.", "END DECLARATIVES.")));
        Assert.Contains("DBG", words);
        Assert.Contains("DECLARATIVES", words);
    }

    [Fact]
    public void AnExitSectionStatementInADebuggingSection_IsNoSectionHeader()
    {
        var words = DefaultChannelWords(RewrittenWithSections(Unit("SOURCE-COMPUTER. X.",
            "DECLARATIVES.", "DBG SECTION.", "USE FOR DEBUGGING ON ALL PROCEDURES.", "DBG-P.", "EXIT SECTION.", "NOT COBOL TEXT.", "END DECLARATIVES.")));
        Assert.DoesNotContain("TEXT", words);   // the section ran on past EXIT SECTION to its END DECLARATIVES
        Assert.DoesNotContain("EXIT", words);
    }

    private static int[] CommentLinesOf(string[] lines, bool sections)
    {
        var stream = new CommonTokenStream(new CobolLexer(new AntlrInputStream(string.Join("\n", lines) + "\n")));
        return [.. DebuggingLineRewriter.Rewrite(stream, DebuggingLinePlacement.AfterObjectComputer, debuggingSectionsAreComments: sections).CommentLines.Order()];
    }

    /// <summary>The lines (of the text) the rewriter makes comment are what a reader of the text that skips comment
    /// lines asks (§1985:XV.2.1.3 GR2, §1985:VI.4.3.4 GR5). The lexer skips a floating comment, so no token says it was there: a
    /// debugging line is one line, a debugging section runs from its header to the line before the next header or END DECLARATIVES,
    /// and a portion that holds only such sections is comment with its header and its END DECLARATIVES.</summary>
    [Fact]
    public void NoMode_TheCommentLinesAreTheDebuggingLinesAndTheDebuggingSections()
    {
        Assert.Equal([3], CommentLinesOf(["PROGRAM-ID. P.", "SOURCE-COMPUTER. IBM-PC.", D("DISPLAY NOCLAUSE."), "STOP RUN."], sections: false));
        Assert.Equal([4, 5, 6, 7, 8, 9], CommentLinesOf(Unit("SOURCE-COMPUTER. X.",
            "DECLARATIVES.", "DBG SECTION.", "USE FOR DEBUGGING ON ALL PROCEDURES.", "DBG-P.", "NOT COBOL.", "END DECLARATIVES."), sections: true));
        Assert.Equal([9, 10, 11, 12], CommentLinesOf(Unit("SOURCE-COMPUTER. X.",
            "DECLARATIVES.", "ERR SECTION.", "USE AFTER STANDARD ERROR PROCEDURE ON F.", "E1.", "EXIT.",
            "DBG SECTION.", "USE FOR DEBUGGING ON ALL PROCEDURES.", "DBG-P.", "NOT COBOL TEXT.", "END DECLARATIVES."), sections: true));   // ERR's lines 5-8 are source, the portion's own lines too
    }

    [Fact]
    public void WithMode_NoLineIsComment()
    {
        Assert.Empty(CommentLinesOf(["PROGRAM-ID. P.", "SOURCE-COMPUTER. IBM-PC WITH DEBUGGING MODE.", D("DISPLAY SRC."), "STOP RUN."], sections: false));
    }

    /// <summary>The carrier the logical conversion writes IS the spelling of the lexer's marker rule — one value, two
    /// places (a grammar literal cannot reference a C# constant), held equal here.</summary>
    [Fact]
    public void TheCarrier_IsExactlyTheLexersMarkerToken()
    {
        var first = new CobolLexer(new AntlrInputStream(Carrier + "DISPLAY X.")).NextToken();
        Assert.Equal(CobolLexer.DEBUG_LINE, first.Type);
        Assert.Equal(Carrier, first.Text);
        Assert.Equal(TokenConstants.HiddenChannel, first.Channel);
    }
}
