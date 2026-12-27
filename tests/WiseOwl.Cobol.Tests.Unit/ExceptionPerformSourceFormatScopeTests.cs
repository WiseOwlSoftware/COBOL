// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using Xunit;
using WiseOwl.Cobol.Frontend.Pipeline;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The SOURCE FORMAT half — ISO §2023:14.9.28.4 GR14: "An implicit PUSH ALL followed by TURN OFF ALL is
/// assumed at the end of imperative-statement-1. Immediately preceding the END PERFORM phrase, there is an implicit
/// POP ALL". ALL is every pushable directive (§2023:7.3.22.4 GR2: "all of the directives other than EVALUATE, IF, PAGE,
/// POP, or PUSH"), and SOURCE FORMAT is one, so a <c>&gt;&gt;SOURCE FORMAT</c> written in a WHEN or FINALLY phrase is
/// undone before END-PERFORM exactly as a <c>&gt;&gt;DEFINE</c> there is (<see cref="ExceptionPerformDefineScopeTests"/>).
/// <para><b>The decision these tests pin</b> (a reference format is a PER-LINE property, §2023:6.5, so the op is a boundary
/// between physical lines): the POP restores the format BEFORE the physical line that holds END-PERFORM, so that line is
/// itself read in the restored format — the phrase is text FOLLOWING the POP, and §2023:7.3.24.3 GR1 makes a format govern "the
/// source text … following" the directive. The PUSH takes effect after the line that ends imperative-statement-1.</para>
/// </summary>
public sealed class ExceptionPerformSourceFormatScopeTests
{
    // ── the program-level behavior ─────────────────────────────────────────────────────────────────────────────

    /// <summary>FIXED start; the handler switches to FREE; the sequence-numbered fixed-form line after END-PERFORM is read
    /// in the RESTORED fixed form. Before the fix it was read in free form and was a syntax error
    /// (<c>unexpected '000100'</c>).</summary>
    [Fact]
    public void FixedToFree_InAHandler_IsUndoneAtEndPerform()
    {
        var tree = Parse(InitialReferenceFormat.Fixed, """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. PB1066F.
                   PROCEDURE DIVISION.
                       PERFORM
                           DISPLAY "IMP1"
                       WHEN EC-SIZE
                   >>SOURCE FORMAT IS FREE
                           DISPLAY "HANDLER"
                       END-PERFORM
            000100     DISPLAY "FIXED-AFTER".
                       STOP RUN.
            """);
        Assert.Contains("\"HANDLER\"", tree.GetText(), StringComparison.Ordinal);
        Assert.Contains("\"FIXED-AFTER\"", tree.GetText(), StringComparison.Ordinal);
    }

    /// <summary>FREE start; the handler switches to FIXED; END-PERFORM — written at column 1, which only free form
    /// reads as a word — is read in the RESTORED free form, because the POP precedes the phrase. Read in fixed form
    /// its <c>END-PE</c> would be a sequence area and its <c>R</c> an invalid indicator (COBOL2616).</summary>
    [Fact]
    public void FreeToFixed_InAHandler_RestoresBeforeTheEndPerformLineItself()
    {
        var tree = Parse(InitialReferenceFormat.Free, """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB1066G.
            PROCEDURE DIVISION.
            PERFORM
                DISPLAY "IMP1"
            WHEN EC-SIZE
            >>SOURCE FORMAT IS FIXED
                       DISPLAY "HANDLER"
            END-PERFORM
            DISPLAY "FREE-AFTER".
            STOP RUN.
            """);
        Assert.Contains("\"HANDLER\"", tree.GetText(), StringComparison.Ordinal);
        Assert.Contains("\"FREE-AFTER\"", tree.GetText(), StringComparison.Ordinal);
    }

    /// <summary>The control: a directive in imperative-statement-1 PRECEDES the PUSH, so it survives END-PERFORM — the
    /// text after the phrase is still free form.</summary>
    [Fact]
    public void SourceFormat_InImperativeStatement1_PrecedesThePushAndSurvives()
    {
        var tree = Parse(InitialReferenceFormat.Fixed, """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. PB1066I.
                   PROCEDURE DIVISION.
                       PERFORM
                   >>SOURCE FORMAT IS FREE
            DISPLAY "IMP1"
            WHEN EC-SIZE
            DISPLAY "HANDLER"
            END-PERFORM
            DISPLAY "FREE-AFTER".
            STOP RUN.
            """);
        Assert.Contains("\"FREE-AFTER\"", tree.GetText(), StringComparison.Ordinal);
    }

    /// <summary>A directive in the FINALLY phrase is undone at END-PERFORM too (GR14 names the END PERFORM phrase, not the
    /// WHEN phrase).</summary>
    [Fact]
    public void FixedToFree_InAFinallyPhrase_IsUndoneAtEndPerform()
    {
        var tree = Parse(InitialReferenceFormat.Fixed, """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. PB1066Y.
                   PROCEDURE DIVISION.
                       PERFORM
                           DISPLAY "IMP1"
                       WHEN EC-SIZE
                           DISPLAY "HANDLER"
                       FINALLY
                   >>SOURCE FORMAT IS FREE
                           DISPLAY "FINAL"
                       END-PERFORM
            000100     DISPLAY "FIXED-AFTER".
                       STOP RUN.
            """);
        Assert.Contains("\"FIXED-AFTER\"", tree.GetText(), StringComparison.Ordinal);
    }

    /// <summary>Nested constructs: the inner POP restores the OUTER handler's format (free), the outer POP the
    /// program's (fixed). <c>DISPLAY "BETWEEN"</c> at column 1 is legal only in free form, and the sequence-numbered line
    /// at the end only in fixed form.</summary>
    [Fact]
    public void NestedPerforms_EachPopRestoresItsOwnPush()
    {
        var tree = Parse(InitialReferenceFormat.Fixed, """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. PB1066N.
                   PROCEDURE DIVISION.
                       PERFORM
                           DISPLAY "O-IMP1"
                       WHEN EC-SIZE
                   >>SOURCE FORMAT IS FREE
            PERFORM
                DISPLAY "I-IMP1"
            WHEN EC-SIZE
            >>SOURCE FORMAT IS FIXED
                       DISPLAY "I-HANDLER"
            END-PERFORM
            DISPLAY "BETWEEN"
                       END-PERFORM
            000100     DISPLAY "FIXED-AFTER".
                       STOP RUN.
            """);
        string text = tree.GetText();
        Assert.Contains("\"BETWEEN\"", text, StringComparison.Ordinal);
        Assert.Contains("\"FIXED-AFTER\"", text, StringComparison.Ordinal);
    }

    /// <summary>An inner exception-checking PERFORM that ENDS the outer one's imperative-statement-1 (its END-PERFORM is the
    /// last token of it): the inner POP is "immediately preceding" that END-PERFORM and the outer PUSH is "at the end of"
    /// imperative-statement-1, so the inner POP comes FIRST. Ordered by token index the outer PUSH came first, the stack
    /// paired the inner POP with it, and the inner POP was dropped — the inner handler's format outlived its END-PERFORM
    /// (here the sequence-numbered line after the OUTER END-PERFORM is then unreadable).</summary>
    [Fact]
    public void AnInnerPerformEndingTheOuterImperative1_PopsBeforeTheOuterPush()
    {
        var tree = Parse(InitialReferenceFormat.Fixed, """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. PB1066Q.
                   PROCEDURE DIVISION.
                       PERFORM
                           PERFORM
                               DISPLAY "I-IMP1"
                           WHEN EC-SIZE
                   >>SOURCE FORMAT IS FREE
            DISPLAY "I-HANDLER"
                           END-PERFORM
                       WHEN EC-SIZE
                           DISPLAY "O-HANDLER"
                       END-PERFORM
            000100     DISPLAY "FIXED-AFTER".
                       STOP RUN.
            """);
        Assert.Contains("\"I-HANDLER\"", tree.GetText(), StringComparison.Ordinal);
        Assert.Contains("\"FIXED-AFTER\"", tree.GetText(), StringComparison.Ordinal);
    }

    /// <summary>The same program under <c>--source-format auto</c>, the detector's own case (no harness compiles in it): the detector sees
    /// the leading comment indicator, classifies the file FIXED, and the implicit POP restores that detected format (a file
    /// the detector reads as free form restores FREE, which is the format it is in).</summary>
    [Fact]
    public void AutoDetectedFixedForm_IsRestoredAtEndPerform()
    {
        var tree = Parse(InitialReferenceFormat.Auto, """
                  *> a fixed-form file (the column-7 indicator)
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. PB1066A.
                   PROCEDURE DIVISION.
                       PERFORM
                           DISPLAY "IMP1"
                       WHEN EC-SIZE
                   >>SOURCE FORMAT IS FREE
                           DISPLAY "HANDLER"
                       END-PERFORM
            000100     DISPLAY "FIXED-AFTER".
                       STOP RUN.
            """);
        Assert.Contains("\"FIXED-AFTER\"", tree.GetText(), StringComparison.Ordinal);
    }

    /// <summary>The PERFORM lives in library text whose handler switches the format and whose END-PERFORM and following
    /// line need the restored one: library text is converted by its own walker with its own format state
    /// (§2023:7.3.24.3 3 and 5), so the implicit ops reach it keyed to ITS physical lines.</summary>
    [Fact]
    public void ThePerformInALibraryText_IsRestoredByTheLibraryTextsOwnWalker()
    {
        string dir = ScratchDirectory.Create("pb1066sf_");
        try
        {
            File.WriteAllText(Path.Combine(dir, "PB1066SF.cpy"), string.Join("\n",
                "           PERFORM",
                "               DISPLAY \"IMP1\"",
                "           WHEN EC-SIZE",
                "       >>SOURCE FORMAT IS FREE",
                "               DISPLAY \"HANDLER\"",
                "           END-PERFORM",
                "000100     DISPLAY \"CB-AFTER\".", ""));
            var tree = Parse(InitialReferenceFormat.Fixed, """
                       IDENTIFICATION DIVISION.
                       PROGRAM-ID. PB1066L.
                       PROCEDURE DIVISION.
                           COPY PB1066SF.
                           STOP RUN.
                """, dir);
            Assert.Contains("\"CB-AFTER\"", tree.GetText(), StringComparison.Ordinal);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>The phrase is found by what closes the statement, not by its word: each handler writes END-PERFORM before the phrase
    /// where it is none, in the format saved or in the one the handler specifies, and the phrase is read in the free form saved at the end of
    /// imperative-statement-1. The second form of each program has the statement end the imperative-statement-1 of another, where the
    /// recovered tree of a pass that misreads the inner phrase has no inner statement.</summary>
    [Theory]
    [InlineData("DISPLAY \"SEE END-PERFORM\"")]
    [InlineData("DISPLAY|\"SEE IT END-PERFORM\"")]
    [InlineData("*> SEE END-PERFORM")]
    [InlineData("CONTINUE *> SEE END-PERFORM")]
    [InlineData(">>IF 1 = 2|END-PERFORM|>>END-IF")]
    [InlineData("PERFORM 2 TIMES|CONTINUE|END-PERFORM")]
    [InlineData("PERFORM 2 TIMES CONTINUE END-PERFORM")]
    public void TheWordBeforeThePhrase_IsNotThePhrase(string handler)
    {
        string[] lines = handler.Split('|');
        string saved = string.Join('\n', lines) + "\n>>SOURCE FORMAT IS FIXED";
        string specified = ">>SOURCE FORMAT IS FIXED\n" + string.Join('\n', lines.Select(l => "           " + l));
        foreach (string text in (string[])[saved, specified, saved + "\n" + specified.Split('\n', 2)[1]])
        {
            string bracket = "PERFORM\n{0}\nWHEN EC-SIZE\n" + text + "\n           DISPLAY \"HANDLER\"\n   END-PERFORM";
            string one = bracket.Replace("{0}", "DISPLAY \"ONE\"", StringComparison.Ordinal);
            foreach (string statement in (string[])[one, bracket.Replace("{0}", one, StringComparison.Ordinal), one + "\n" + one])
            {
                var tree = Parse(InitialReferenceFormat.Free, string.Join('\n',
                    "IDENTIFICATION DIVISION.", "PROGRAM-ID. PB8026T.", "PROCEDURE DIVISION.",
                    "PERFORM 2 TIMES", "CONTINUE", "END-PERFORM", statement, "DISPLAY \"FREE-AFTER\".", "STOP RUN.", ""));
                Assert.Contains("\"HANDLER\"END-PERFORMDISPLAY\"FREE-AFTER\"", tree.GetText(), StringComparison.Ordinal);
            }
        }
    }

    /// <summary>A text that two COPY statements bring in, one where free form is in force and one where fixed form is: each inclusion
    /// has a phrase of its own.</summary>
    [Fact]
    public void ALibraryTextBroughtInTwice_HasAPhraseInEach()
    {
        string dir = ScratchDirectory.Create("pb8026t_");
        try
        {
            File.WriteAllText(Path.Combine(dir, "PB8026T.cpy"), string.Join('\n',
                ">>SOURCE FORMAT IS FREE", "PERFORM", "CONTINUE", "WHEN EC-SIZE", ">>SOURCE FORMAT IS FIXED",
                "           DISPLAY \"END-PERFORM\"", "END-PERFORM", "DISPLAY \"LIB\"", ""));
            var tree = Parse(InitialReferenceFormat.Free, """
                IDENTIFICATION DIVISION.
                PROGRAM-ID. PB8026V.
                PROCEDURE DIVISION.
                COPY PB8026T.
                >>SOURCE FORMAT IS FIXED
                           COPY PB8026T.
                000100     STOP RUN.
                """, dir);
            Assert.Equal(3, tree.GetText().Split("END-PERFORMDISPLAY\"LIB\"").Length);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>Where a library text ends and the COPY statement's text goes on, each line is of the text it stands in: a phrase that is the
    /// last line of a library text and, read in the format the handler left, is joined to the line before it; and one in the source
    /// text after a COPY statement that a directive line follows.</summary>
    [Theory]
    [InlineData(""), InlineData("\n")]
    public void APhraseAtTheEdgeOfALibraryText_IsRestored(string lastNewLine)
    {
        string dir = ScratchDirectory.Create("pb8026t_");
        try
        {
            File.WriteAllText(Path.Combine(dir, "PB8026H.cpy"),
                ">>SOURCE FORMAT IS FIXED\n           DISPLAY \"HANDLER\"\n   END-PERFORM" + lastNewLine);
            File.WriteAllText(Path.Combine(dir, "PB8026J.cpy"), string.Join('\n', Enumerable.Repeat("CONTINUE", 40)) + lastNewLine);
            var tree = Parse(InitialReferenceFormat.Free, string.Join('\n',
                "IDENTIFICATION DIVISION.", "PROGRAM-ID. PB8026X.", "PROCEDURE DIVISION.",
                "PERFORM", "DISPLAY \"ONE\"", "WHEN EC-SIZE", "COPY PB8026H.", "DISPLAY \"FREE-ONE\"",
                "COPY PB8026J.", ">>DEFINE V AS 1", "PERFORM", "DISPLAY \"TWO\"", "WHEN EC-SIZE", ">>SOURCE FORMAT IS FIXED",
                "           DISPLAY \"HANDLER\"", "END-PERFORM", "DISPLAY \"FREE-TWO\".", "STOP RUN.", ""), dir);
            Assert.Contains("\"HANDLER\"END-PERFORMDISPLAY\"FREE-ONE\"", tree.GetText(), StringComparison.Ordinal);
            Assert.Contains("\"HANDLER\"END-PERFORMDISPLAY\"FREE-TWO\"", tree.GetText(), StringComparison.Ordinal);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>The text through a phrase in a declarative portion leaves the portion open, and the phrase is found there
    /// too.</summary>
    [Fact]
    public void ThePhraseInADeclarativePortion_IsRestored()
    {
        var tree = Parse(InitialReferenceFormat.Free, """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB8026D.
            PROCEDURE DIVISION.
            DECLARATIVES.
            S1 SECTION. USE AFTER EXCEPTION CONDITION EC-SIZE.
            P1.
            PERFORM
            CONTINUE
            WHEN EC-SIZE
            >>SOURCE FORMAT IS FIXED
                       DISPLAY "END-PERFORM"
            END-PERFORM
            DISPLAY "FREE-AFTER".
            END DECLARATIVES.
            S2 SECTION.
            P2.
            STOP RUN.
            """);
        Assert.Contains("END-PERFORMDISPLAY\"FREE-AFTER\"", tree.GetText(), StringComparison.Ordinal);
    }

    /// <summary>A program whose OWN syntax error sits after a handler's format directive reports that error: a misread
    /// phrase in fixed form is no reason to report another.</summary>
    [Fact]
    public void ARealSyntaxError_AfterTheBracket_KeepsItsOwnDiagnostics()
    {
        var (tree, errors) = TryParse(InitialReferenceFormat.Fixed, """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. PB1066E.
                   PROCEDURE DIVISION.
                       PERFORM
                           DISPLAY "IMP1"
                       WHEN EC-SIZE
                   >>SOURCE FORMAT IS FREE
                           DISPLAY "HANDLER"
                       END-PERFORM
                       FOO BAR BAZ.
                       STOP RUN.
            """);
        Assert.Null(tree);
        Assert.NotEmpty(errors);
        Assert.Contains(errors, e => e.Contains("'FOO'", StringComparison.Ordinal));   // the program's own error, named
    }

    /// <summary>Which PERFORM an END-PERFORM closes: each text stands in imperative-statement-1 and in the handler, and the phrase after
    /// it is still that of the exception-checking PERFORM. An out-of-line PERFORM and an EXIT PERFORM open none, an EVALUATE and a
    /// SEARCH have WHEN phrases of their own.</summary>
    [Theory]
    [InlineData("PERFORM P1")]
    [InlineData("PERFORM P1 OF S1")]
    [InlineData("PERFORM P1 IN S1 3 TIMES")]
    [InlineData("PERFORM P1 N (1) TIMES")]
    [InlineData("PERFORM P1 THRU P2 UNTIL A = 1")]
    [InlineData("PERFORM P1 WITH TEST AFTER VARYING A FROM 1 BY 1 UNTIL A = 2")]
    [InlineData("PERFORM N (1) TIMES CONTINUE END-PERFORM")]
    [InlineData("PERFORM N OF G (A + 1) TIMES CONTINUE END-PERFORM")]
    [InlineData("PERFORM FUNCTION MAX (N (1) 2) TIMES CONTINUE END-PERFORM")]
    [InlineData("PERFORM UNTIL EXIT EXIT PERFORM END-PERFORM")]
    [InlineData("PERFORM UNTIL EXIT PERFORM 2 TIMES CONTINUE END-PERFORM EXIT PERFORM END-PERFORM")]
    [InlineData("PERFORM UNTIL EXIT PERFORM CONTINUE WHEN EC-SIZE CONTINUE END-PERFORM EXIT PERFORM END-PERFORM")]
    [InlineData("PERFORM 2 TIMES EXIT PERFORM CYCLE END-PERFORM")]
    [InlineData("PERFORM 2 TIMES EXIT PERFORM PERFORM 2 TIMES CONTINUE END-PERFORM END-PERFORM")]
    [InlineData("PERFORM WITH TEST AFTER UNTIL A = 1 CONTINUE END-PERFORM")]
    [InlineData("PERFORM WITH LOCATION CONTINUE WHEN EC-SIZE CONTINUE FINALLY CONTINUE END-PERFORM")]
    [InlineData("PERFORM LOCATION CONTINUE WHEN OTHER CONTINUE WHEN COMMON CONTINUE END-PERFORM")]
    [InlineData("EVALUATE TRUE WHEN A = 1 CONTINUE WHEN OTHER CONTINUE END-EVALUATE")]
    [InlineData("SEARCH T WHEN A = 1 CONTINUE END-SEARCH")]
    [InlineData("IF A = 1 PERFORM 2 TIMES CONTINUE END-PERFORM ELSE CONTINUE END-IF")]
    [InlineData("READ F AT END PERFORM UNTIL EXIT PERFORM P1 EXIT PERFORM END-PERFORM NOT AT END PERFORM P1 END-READ")]
    [InlineData("SEARCH T AT END PERFORM 2 TIMES CONTINUE END-PERFORM WHEN A = 1 PERFORM P1 END-SEARCH")]
    [InlineData("READ F AT END EVALUATE A WHEN 1 CONTINUE END-EVALUATE NOT AT END CONTINUE END-READ")]
    [InlineData("ADD 1 TO A ON SIZE ERROR PERFORM P1 END-ADD")]
    public void ThePhraseCloses_ThePerformThatIsOpen(string statement)
    {
        var tree = Parse(InitialReferenceFormat.Free, string.Join('\n',
            "IDENTIFICATION DIVISION.", "PROGRAM-ID. PB8026B.", "PROCEDURE DIVISION.", "S1 SECTION.", "P1.", statement + ".", "P2.",
            "PERFORM", statement, "WHEN EC-SIZE", ">>SOURCE FORMAT IS FIXED", "           " + statement.Replace(" ", "\n           ", StringComparison.Ordinal), "END-PERFORM",
            "DISPLAY \"FREE-AFTER\".", "STOP RUN.", ""));
        Assert.Contains(statement.Replace(" ", "", StringComparison.Ordinal) + "END-PERFORMDISPLAY\"FREE-AFTER\"",
            tree.GetText(), StringComparison.Ordinal);
    }

    /// <summary>The line of the phrase is read by the areas of the format saved, and nothing else of it counts: what stands in the
    /// sequence number area (it "is defined by the user and may consist of any character in the computer's coded character set",
    /// §2023:6.3.2), or how far to the right the phrase stands in free form, where no margin bounds it. The areas hold here what
    /// the other format would read as a period, a literal, a directive, a comment, a statement or a COPY statement.</summary>
    [Theory]
    [InlineData("000100")]
    [InlineData("A.    ")]
    [InlineData("AB\"C  ")]
    [InlineData("\"\"\"\"\"\"")]
    [InlineData(">>01  ")]
    [InlineData(">>IF  ")]
    [InlineData("*>01  ")]
    [InlineData("PERFOR")]
    [InlineData("END-IF")]
    [InlineData("WHEN  ")]
    [InlineData("EXIT  ")]
    [InlineData("COPY  ")]
    [InlineData("==A== ")]
    public void ThePhrase_StandsAfterAnySequenceNumberArea(string area)
    {
        var tree = Parse(InitialReferenceFormat.Fixed, string.Join('\n',
            "       IDENTIFICATION DIVISION.", "       PROGRAM-ID. PB8026D.", "       PROCEDURE DIVISION.", "           PERFORM",
            "             DISPLAY \"A\"", "           WHEN EC-SIZE", "       >>SOURCE FORMAT IS FREE", "DISPLAY \"H\"", area + "     END-PERFORM",
            "      * A comment line of fixed form (", area + "     DISPLAY \"FIXED-AFTER\"", "           STOP RUN.", ""));
        Assert.Contains("DISPLAY\"H\"END-PERFORMDISPLAY\"FIXED-AFTER\"STOPRUN.", tree.GetText(), StringComparison.Ordinal);
    }

    /// <inheritdoc cref="ThePhrase_StandsAfterAnySequenceNumberArea"/>
    [Theory]
    [InlineData(0)]
    [InlineData(6)]
    [InlineData(7)]
    [InlineData(61)]
    [InlineData(62)]
    [InlineData(65)]
    [InlineData(71)]
    [InlineData(72)]
    [InlineData(200)]
    public void ThePhrase_StandsAtAnyPositionOfAFreeFormLine(int before)
    {
        var tree = Parse(InitialReferenceFormat.Free, string.Join('\n',
            "IDENTIFICATION DIVISION.", "PROGRAM-ID. PB8026E.", "PROCEDURE DIVISION.", "PERFORM", "DISPLAY \"A\"", "WHEN EC-SIZE",
            ">>SOURCE FORMAT IS FIXED", "           DISPLAY \"H\"", new string(' ', before) + "END-PERFORM", "DISPLAY \"FREE-AFTER\".", "STOP RUN.", ""));
        Assert.Contains("DISPLAY\"H\"END-PERFORMDISPLAY\"FREE-AFTER\".STOPRUN.", tree.GetText(), StringComparison.Ordinal);
    }

    /// <summary>A comment, and text past margin R, that would be the phrase in the format saved: it is the comment or the ignored
    /// text of its own format when the phrase follows, and a source with an error of its own is refused for that error.</summary>
    [Theory]
    [InlineData(true, "*>01       END-PERFORM")]
    [InlineData(true, "    *> END-PERFORM")]
    [InlineData(false, "      * SEE END-PERFORM")]
    [InlineData(false, "           CONTINUE                                                     END-PERFORM")]
    [InlineData(false, "                                                                         END-PERFORM")]
    public void ARemarkThatWouldBeThePhrase_IsNone_WhenThePhraseFollows(bool savedFixed, string remark)
    {
        string margin = savedFixed ? "           " : "";
        string[] Lines(string inHandler) => ["IDENTIFICATION DIVISION.", "PROGRAM-ID. PB8026F.", "PROCEDURE DIVISION.", "PERFORM", "DISPLAY \"A\"", "WHEN EC-SIZE",
            savedFixed ? ">>SOURCE FORMAT IS FREE" : ">>SOURCE FORMAT IS FIXED", remark, (savedFixed ? "" : "           ") + inHandler, "END-PERFORM",
            "DISPLAY \"AFTER\".", "STOP RUN."];
        string Source(string inHandler) => string.Concat(Lines(inHandler).Select((l, i) =>
            (i is 7 or 8 ? l : i == 6 && savedFixed ? "       " + l : margin + l) + "\n"));
        var initial = savedFixed ? InitialReferenceFormat.Fixed : InitialReferenceFormat.Free;

        Assert.Contains("DISPLAY\"H\"END-PERFORMDISPLAY\"AFTER\".STOPRUN.", Parse(initial, Source("DISPLAY \"H\"")).GetText(), StringComparison.Ordinal);
        var (tree, errors) = TryParse(initial, Source("MOVE TO TO"));
        Assert.Null(tree);
        Assert.Contains("near 'TO'", Assert.Single(errors), StringComparison.Ordinal);
    }

    /// <summary>What the implicit ops cost: a source is read once when no exception-checking PERFORM of it changes the format, and once
    /// more when a phrase was misread, whatever else the handler holds. The search for the phrase parses nothing, and reads again
    /// only the lines whose text the two formats read differently.</summary>
    [Theory]
    [InlineData(1)]
    [InlineData(200)]
    public void TheCostOfAMisreadPhrase_DoesNotGrowWithTheHandler(int nested)
    {
        string[] head = ["IDENTIFICATION DIVISION.", "PROGRAM-ID. PB8026C.", "PROCEDURE DIVISION.", "S1 SECTION.", "P1."];
        var inHandler = Enumerable.Repeat("           PERFORM 2 TIMES\n             CONTINUE\n           END-PERFORM", nested);
        Assert.Equal((2, 1), Cost([.. head, "PERFORM", "CONTINUE", "WHEN EC-SIZE", ">>SOURCE FORMAT IS FIXED", .. inHandler, "END-PERFORM",
            "DISPLAY \"T\".", "STOP RUN."]));
        // No exception-checking PERFORM, and one whose handler keeps the format, in a source that changes its format.
        Assert.Equal((1, 0), Cost([.. head, "PERFORM P1 OF S1.", "EVALUATE 1 WHEN 1 CONTINUE END-EVALUATE.", ">>SOURCE FORMAT IS FIXED", .. inHandler,
            "           STOP RUN."]));
        Assert.Equal((1, 0), Cost([.. head, "CONTINUE", ">>SOURCE FORMAT IS FIXED", "           PERFORM", "             CONTINUE", "           WHEN EC-SIZE",
            .. inHandler, "           END-PERFORM", "           STOP RUN."]));
    }

    /// <summary>How often the front end read <paramref name="lines"/>, free form first, and how many lines it read again to find a phrase.</summary>
    private static (int Passes, int LinesReadAgain) Cost(IReadOnlyList<string> lines)
    {
        var options = new FrontendOptions { InitialFormat = InitialReferenceFormat.Free, Edition = EditionInfo.Of(2023) };
        var fixedPoint = new ImplicitOpFixedPoint(options, new TextStages(options), new GroupParse(options));
        var diagnostics = new DiagnosticBag();
        Assert.NotNull(fixedPoint.Run(string.Join('\n', lines) + "\n", "pb8026c.cob", diagnostics).Tree);
        return (fixedPoint.Passes, fixedPoint.LinesReadAgain);
    }

    /// <summary>A program whose own syntax error stands before, in or after a handler that changes the format reports that error and no
    /// other: the lines from END-PERFORM on are read in the format the POP restores, whether or not the text parses.</summary>
    [Theory]
    [InlineData("MOVE TO TO", "CONTINUE", "CONTINUE")]
    [InlineData("CONTINUE", "MOVE TO TO", "CONTINUE")]
    [InlineData("CONTINUE", "CONTINUE", "MOVE TO TO")]
    public void ARealSyntaxError_IsTheOneReported(string before, string inHandler, string after)
    {
        var (tree, errors) = TryParse(InitialReferenceFormat.Free, $"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB1066E.
            PROCEDURE DIVISION.
            {before}
            PERFORM
            DISPLAY "IMP1"
            WHEN EC-SIZE
            >>SOURCE FORMAT IS FIXED
                       DISPLAY "HANDLER"
                       {inHandler}
            END-PERFORM
            {after}
            STOP RUN.
            """);
        Assert.Null(tree);
        Assert.Contains("near 'TO'", Assert.Single(errors), StringComparison.Ordinal);
    }

    /// <summary>The line of a COPY statement stands in the handler, in fixed form, and is a COPY statement in free form alone, which only
    /// the phrase its library text holds would restore: the text has no reading, and it is refused for the line as written.</summary>
    [Fact]
    public void ACopyStatementThatOnlyItsOwnLibraryTextWouldMakeOne_IsRefused()
    {
        string dir = ScratchDirectory.Create("pb8026t_");
        try
        {
            File.WriteAllText(Path.Combine(dir, "L1.cpy"), "ENDPERF\n");
            var (tree, errors) = TryParse(InitialReferenceFormat.Free, """
                IDENTIFICATION DIVISION.
                PROGRAM-ID. PB8026K.
                PROCEDURE DIVISION.
                PERFORM
                DISPLAY "P"
                WHEN EC-SIZE
                >>SOURCE FORMAT IS FIXED
                           DISPLAY "H"
                COPY L1 REPLACING ==ENDPERF== BY ==END-PERFORM==.
                DISPLAY "T"
                STOP RUN.
                """, dir);
            Assert.Null(tree);
            Assert.Contains(errors, e => e.Contains("§2023:6.2.2", StringComparison.Ordinal));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>The phrase is one of the text that text manipulation gives (§2023:7.2.1): the text that the REPLACE statements in force there
    /// replace by END-PERFORM stands after the implicit POP ALL, so its line, or the first of its lines, is read in the format saved. A
    /// REPLACE statement no longer in force writes nothing.</summary>
    [Theory]
    [InlineData("REPLACE ==ENDPERF== BY ==END-PERFORM==.", "ENDPERF")]
    [InlineData("REPLACE ==A B C== BY ==CONTINUE END-PERFORM==.", "A B C")]
    [InlineData("REPLACE ==A B C== BY ==END-PERFORM==.", "A|B|C")]
    [InlineData("REPLACE LEADING ==FIN-== BY ==END-==.", "FIN-PERFORM")]
    [InlineData("REPLACE TRAILING ==-PERF== BY ==-PERFORM==.", "END-PERF")]
    [InlineData("REPLACE ==E1== BY ==END-PERFORM==.|REPLACE ALSO ==E2== BY ==CONTINUE==.", "E1")]
    [InlineData("REPLACE ==E1== BY ==END-PERFORM==.|REPLACE ALSO ==E1== BY ==CONTINUE==.|REPLACE LAST OFF.", "E1")]
    [InlineData("REPLACE ==END-PERFORM== BY ==CONTINUE==.|REPLACE OFF.", "END-PERFORM")]
    public void ThePhrase_IsTheOneAReplaceStatementWrites(string replace, string phrase)
    {
        foreach (bool savedFixed in (bool[])[false, true])
        {
            string Fixed(string line) => "           " + line;
            string Saved(string line) => savedFixed ? Fixed(line) : line;
            // The first line of the phrase is one of the format saved alone: at column 1, or after a sequence number area that holds a
            // quotation symbol.
            string[] phraseLines = phrase.Split('|');
            if (savedFixed) phraseLines = ["A.\"   " + "     " + phraseLines[0], .. phraseLines[1..].Select(Fixed)];
            var tree = Parse(savedFixed ? InitialReferenceFormat.Fixed : InitialReferenceFormat.Free, string.Join('\n',
                [.. replace.Split('|').Select(Saved), Saved("IDENTIFICATION DIVISION."), Saved("PROGRAM-ID. PB8341U."),
                Saved("PROCEDURE DIVISION."), Saved("PERFORM"), Saved("DISPLAY \"A\""), Saved("WHEN EC-SIZE"),
                savedFixed ? "       >>SOURCE FORMAT IS FREE" : ">>SOURCE FORMAT IS FIXED", savedFixed ? "DISPLAY \"H\"" : Fixed("DISPLAY \"H\""),
                .. phraseLines, savedFixed ? "      * A comment line of fixed form (" : "*> A comment line (", Saved("DISPLAY \"AFTER\"."),
                Saved("STOP RUN."), ""]));
            Assert.Contains("END-PERFORMDISPLAY\"AFTER\".STOPRUN.", tree.GetText(), StringComparison.Ordinal);
        }
    }

    /// <summary>The same for the text a REPLACING phrase replaces in the library text its COPY statement brings in: in that inclusion alone,
    /// for another COPY statement brings in the same library text with another phrase.</summary>
    [Fact]
    public void ThePhrase_IsTheOneAReplacingPhraseWritesInItsInclusion()
    {
        string dir = ScratchDirectory.Create("pb8341_");
        try
        {
            File.WriteAllText(Path.Combine(dir, "PB8341U.cpy"), ">>SOURCE FORMAT IS FIXED\n           DISPLAY \"H\"\nE1\nE2\n");
            var tree = Parse(InitialReferenceFormat.Free, """
                IDENTIFICATION DIVISION.
                PROGRAM-ID. PB8341V.
                PROCEDURE DIVISION.
                PERFORM
                DISPLAY "ONE"
                WHEN EC-SIZE
                COPY PB8341U REPLACING ==E1== BY ==END-PERFORM== ==E2== BY ==DISPLAY "E2"==.
                PERFORM
                DISPLAY "TWO"
                WHEN EC-SIZE
                COPY PB8341U REPLACING ==E1 E2== BY ==END-PERFORM==.
                DISPLAY "AFTER".
                STOP RUN.
                """, dir);
            Assert.Contains("DISPLAY\"H\"END-PERFORMDISPLAY\"E2\"PERFORM", tree.GetText(), StringComparison.Ordinal);
            Assert.Contains("DISPLAY\"H\"END-PERFORMDISPLAY\"AFTER\".", tree.GetText(), StringComparison.Ordinal);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>A line that both formats read as statements: in the fixed form in force, whose sequence number area holds EXIT, an inline
    /// PERFORM of its own; in the free form saved, an EXIT PERFORM statement and the phrase. The handler goes on after it, so it is
    /// the first.</summary>
    [Fact]
    public void ALineThatIsWholeInTheFormatInForce_IsReadInIt()
    {
        var tree = Parse(InitialReferenceFormat.Free, """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB8564U.
            PROCEDURE DIVISION.
            PERFORM
            DISPLAY "A"
            WHEN EC-SIZE
            >>SOURCE FORMAT IS FIXED
            EXIT       PERFORM 2 TIMES CONTINUE END-PERFORM
            000100     DISPLAY "H"
            END-PERFORM
            DISPLAY "AFTER".
            STOP RUN.
            """);
        Assert.Contains("WHENEC-SIZEPERFORM2TIMESCONTINUEEND-PERFORMDISPLAY\"H\"END-PERFORMDISPLAY\"AFTER\".", tree.GetText(), StringComparison.Ordinal);
    }

    /// <summary>Two lines are comments of the free form the handler specifies and END-PERFORM in the fixed form saved. The sentence has no
    /// legal text with both as comments, nor with the second as the phrase, which is tried first: that is taken back, and the first is
    /// the phrase.</summary>
    [Fact]
    public void ALineTriedAsThePhrase_IsTakenBack_WhenTheTextAfterItIsNone()
    {
        var tree = Parse(InitialReferenceFormat.Fixed, """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. PB8564T.
                   PROCEDURE DIVISION.
                       PERFORM
                         DISPLAY "ONE"
                       WHEN EC-SIZE
                   >>SOURCE FORMAT IS FREE
            DISPLAY "H"
            *>01       END-PERFORM
                   >>SOURCE FORMAT IS FREE
            >>PUSH SOURCE
            *>         END-PERFORM
            DISPLAY "FREE ONE"
            >>POP SOURCE
            STOP RUN.
            """);
        Assert.Contains("DISPLAY\"H\"END-PERFORMDISPLAY\"FREE ONE\"STOPRUN.", tree.GetText(), StringComparison.Ordinal);
    }

    /// <summary>What a source in error costs: each line of two readings in the sentence of the error adds readings, and no more than the
    /// bound are tried. The error reported is the source's own.</summary>
    [Fact]
    public void ASourceInErrorWithManyLinesOfTwoReadings_IsRefusedAfterBoundedReadings()
    {
        var lines = new List<string> { "IDENTIFICATION DIVISION.", "PROGRAM-ID. PB8564E.", "PROCEDURE DIVISION." };
        for (int i = 0; i < 12; i++) lines.AddRange(["PERFORM", "CONTINUE", "WHEN EC-SIZE", "CONTINUE"]);
        lines.Add(">>SOURCE FORMAT IS FIXED");
        for (int i = 0; i < 24; i++) lines.Add("           CONTINUE".PadRight(75) + "END-PERFORM");
        lines.AddRange(["           MOVE TO TO", .. Enumerable.Repeat("END-PERFORM", 12), "CONTINUE.", "STOP RUN."]);
        var options = new FrontendOptions { InitialFormat = InitialReferenceFormat.Free, Edition = EditionInfo.Of(2023) };
        var fixedPoint = new ImplicitOpFixedPoint(options, new TextStages(options), new GroupParse(options));
        var diagnostics = new DiagnosticBag();
        Assert.Null(fixedPoint.Run(string.Join('\n', lines) + "\n", "pb8564e.cob", diagnostics).Tree);
        Assert.InRange(fixedPoint.Readings, 2, 64);
        Assert.Contains("near 'TO'", Assert.Single(diagnostics.Diagnostics, d => d.IsError).Message, StringComparison.Ordinal);
    }

    // ── the normalizer's boundary rule, directly ───────────────────────────────────────────────────────────────

    /// <summary>The ops are boundaries BETWEEN physical lines: the PUSH after the line that ends imperative-statement-1
    /// (line 1), the POP before END-PERFORM's line (line 4). Line 3 is free form (the directive on line 2 switched it);
    /// line 4 is the sequence-numbered fixed line the POP restores — read as fixed, its sequence area is dropped.</summary>
    [Fact]
    public void TheWalker_AppliesThePopBeforeItsLine_AndThePushAfterItsLine()
    {
        string source = string.Join("\n",
            "           DISPLAY \"A\".",
            "       >>SOURCE FORMAT IS FREE",
            "DISPLAY \"B\"",
            "000100     DISPLAY \"D\".", "");
        var withOps = LogicalLineConverter.NormalizeToFreeFormMapped(source, new ReferenceFormatDiagnostics(2023, false, new DiagnosticBag()), "t.cob",
            initialFixed: true, out var formats,
            implicitOps: [new(1, DirectiveStackKind.Push, null), new(4, DirectiveStackKind.Pop, null)]);
        string[] lines = withOps.Text.Split('\n');
        Assert.Equal("DISPLAY \"B\"", lines[2].Trim());
        Assert.Equal("DISPLAY \"D\".", lines[3].Trim());   // the fixed-form conversion dropped "000100" and the margin
        Assert.True(formats.LibraryTextDefaultAt(3) == false);
        Assert.True(formats.LibraryTextDefaultAt(4) == true);

        // …without the ops the same line is read in free form, sequence area and all — the unfixed behavior.
        var without = LogicalLineConverter.NormalizeToFreeFormMapped(source, new ReferenceFormatDiagnostics(2023, false, new DiagnosticBag()), "t.cob",
            initialFixed: true, out _);
        Assert.Contains("000100", without.Text.Split('\n')[3], StringComparison.Ordinal);
    }

    /// <summary>A PUSH and POP on ONE physical line bracket no line — no directive can lie between — so the pair is
    /// dropped whole and the format is untouched.</summary>
    [Fact]
    public void ABracketOnOneLine_ChangesNothing()
    {
        string source = string.Join("\n",
            "           DISPLAY \"A\".",
            "       >>SOURCE FORMAT IS FREE",
            "DISPLAY \"B\"", "");
        var m = LogicalLineConverter.NormalizeToFreeFormMapped(source, new ReferenceFormatDiagnostics(2023, false, new DiagnosticBag()), "t.cob",
            initialFixed: true, out var formats,
            implicitOps: [new(3, DirectiveStackKind.Push, null), new(3, DirectiveStackKind.Pop, null)]);
        Assert.Equal("DISPLAY \"B\"", m.Text.Split('\n')[2].Trim());
        Assert.True(formats.LibraryTextDefaultAt(3) == false);
    }

    // ── the placement ─────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>A bracket of one text is kept only when it encloses a WRITTEN format directive of that text (a pair enclosing
    /// none restores the format it saved), each op at its physical line; a bracket that crosses into another text is kept, each
    /// op by the inclusion it stands in; and no op is kept when no text writes a format directive.</summary>
    [Fact]
    public void Place_KeepsTheBracketsThatCanChangeTheFormat_EachOpInItsInclusion()
    {
        var origins = Enumerable.Range(1, 20).Select(n => new LineOrigin(new SourceOrigin("main.cob", n))).ToList();
        origins[14] = new LineOrigin(new SourceOrigin("lib.cpy", 3));   // resultant line 15 is library text
        var formats = new Dictionary<int, ReferenceFormatMap>
        {
            [CommentEntryPins.SourceText] = ReferenceFormatMap.Create(true, false, [], [7], [], []),
            [4] = ReferenceFormatMap.Create(true, false, [], [], [], []),
        };
        DirectiveStackOp Push(int l) => new(l, DirectiveStackKind.Push, null);
        DirectiveStackOp Pop(int l) => new(l, DirectiveStackKind.Pop, null);
        int InclusionAt(int line) => line == 15 ? 4 : CommentEntryPins.SourceText;
        var placed = ImplicitFormatOps.Place(
            [Push(2), Pop(4),      // encloses no directive — dropped
             Push(5), Pop(9),      // encloses the directive on line 7 — kept
             Push(10), Pop(15)],   // POP is in library text — a pair across texts, each op kept in its own
            origins, formats, InclusionAt);
        Assert.Equal([Push(5), Pop(9), Push(10)], placed.In(CommentEntryPins.SourceText));
        Assert.Equal([Pop(3)], placed.In(4));
        Assert.True(ImplicitFormatOps.None.Equals(ImplicitFormatOps.Place([Push(2), Pop(4)], origins, formats, InclusionAt)));
        formats[CommentEntryPins.SourceText] = ReferenceFormatMap.Create(true, false, [], [], [], []);
        Assert.True(ImplicitFormatOps.None.Equals(ImplicitFormatOps.Place([Push(10), Pop(15)], origins, formats, InclusionAt)));
    }

    // ── the one pairing ─────────────────────────────────────────────────────────────────────

    /// <summary>The ops nest, so each POP closes the latest open PUSH: an inner PERFORM's pair inside an outer one's
    /// pairs inner first, in the order the POPs stand.</summary>
    [Fact]
    public void Pairs_MatchesEachPopWithTheLatestOpenPush()
    {
        DirectiveStackOp Push(int l) => new(l, DirectiveStackKind.Push, null);
        DirectiveStackOp Pop(int l) => new(l, DirectiveStackKind.Pop, null);
        Assert.Equal([(1, 2), (0, 3), (4, 5)],
            ExceptionPerformDirectiveScope.Pairs([Push(1), Push(2), Pop(3), Pop(4), Push(5), Pop(6)]));
        Assert.Empty(ExceptionPerformDirectiveScope.Pairs([]));
    }

    /// <summary>An op without its partner is a broken invariant of the producer, never source text: the pairing throws.</summary>
    [Fact]
    public void Pairs_AnUnmatchedOp_Throws()
    {
        DirectiveStackOp Push(int l) => new(l, DirectiveStackKind.Push, null);
        DirectiveStackOp Pop(int l) => new(l, DirectiveStackKind.Pop, null);
        Assert.Throws<InvalidOperationException>(() => ExceptionPerformDirectiveScope.Pairs([Pop(1)]));
        Assert.Throws<InvalidOperationException>(() => ExceptionPerformDirectiveScope.Pairs([Push(1), Push(2), Pop(3)]));
    }

    // ── fixture ───────────────────────────────────────────────────────────────────────────────────────────────

    private static WiseOwl.Cobol.Frontend.Parsing.CobolParserCore.CompilationGroupContext Parse(InitialReferenceFormat initial, string source, string? copyDir = null)
    {
        var (tree, errors) = TryParse(initial, source, copyDir);
        Assert.True(tree is not null, string.Join("\n", errors));
        return tree;
    }

    private static (WiseOwl.Cobol.Frontend.Parsing.CobolParserCore.CompilationGroupContext? Tree, IReadOnlyList<string> Errors) TryParse(
        InitialReferenceFormat initial, string source, string? copyDir = null)
    {
        string dir = ScratchDirectory.Create("pb1066s_");
        try
        {
            string path = Path.Combine(dir, "pb1066.cob");
            File.WriteAllText(path, source + "\n");
            var diags = new DiagnosticBag();
            var frontend = new FrontendDriver(new FrontendOptions
                { InitialFormat = initial, Edition = EditionInfo.Of(2023), CopySearchPaths = copyDir is null ? [] : [copyDir] });
            var tree = frontend.Parse(path, diags).Tree;
            return (tree, diags.HasErrors ? [.. diags.Diagnostics.Select(d => d.Message)] : []);
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
