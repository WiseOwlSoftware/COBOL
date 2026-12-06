// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ ONLY THE UNITS A DEBUGGING LINE LIVES IN ARE PARSED AGAIN (§1985:VI.7.3, kb/Work PB6814). The "with or without" check
/// re-parses the program with its debugging lines read the other way; <see cref="DebuggingLineUnits.Slice"/> hands that parse the
/// tokens of the source units that hold such a line and no others, and the whole stream (null) wherever a slice could leave
/// something out. These cases pin the unit set: a unit with no debugging line is never in the slice, and each fall-back arm answers null.
/// </summary>
public sealed class DebuggingLineUnitsDriftTests
{
    private static string Unit(string name) => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. {name}.
        PROCEDURE DIVISION.
            DISPLAY "{name}".
            STOP RUN.
        END PROGRAM {name}.
        """.Replace("\r\n", "\n") + "\n";

    /// <summary>The tree of <paramref name="text"/> and its token list, parsed by the group's one pass.</summary>
    private static (CobolParserCore.CompilationUnitContext Tree, IList<IToken> Tokens) Parse(string text)
    {
        var edition = EditionInfo.Of(2002, false);
        var (tokens, _) = CobolTokenStream.Prepare(text, edition, TokenRetypes.None, () => new LexerErrorListener(),
            CobolTokenStream.NoDebuggingLines, rewriteZero: true, CobolTokenStream.Retype.WholeText);
        var parser = CobolTokenStream.Parser(tokens, edition, TokenRetypes.None.CobolWords);
        var tree = ReservationGateRewriter.ParseToFixpoint(parser, tokens, TokenRetypes.None, new DiagnosticBag(), _ => null).Tree;
        return (tree, tokens.GetTokens());
    }

    [Fact]
    public void A_unit_without_a_debugging_line_is_not_in_the_slice()
    {
        var (tree, tokens) = Parse(Unit("ONE") + Unit("TWO") + Unit("THREE"));
        // TWO's DISPLAY line: units are 6 lines each, so TWO spans lines 7-12.
        var slice = DebuggingLineUnits.Slice(tree, [10], tokens);
        Assert.NotNull(slice);
        var names = slice!.Where(t => t.Type != TokenConstants.EOF).Select(t => t.Line).Distinct().ToList();
        Assert.All(names, line => Assert.InRange(line, 7, 12));
        Assert.Equal(TokenConstants.EOF, slice[^1].Type);
        Assert.Contains(slice, t => t.Text == "TWO");
        Assert.DoesNotContain(slice, t => t.Text is "ONE" or "THREE");
    }

    [Fact]
    public void Two_units_holding_lines_both_come_in_and_the_third_does_not()
    {
        var (tree, tokens) = Parse(Unit("ONE") + Unit("TWO") + Unit("THREE"));
        var slice = DebuggingLineUnits.Slice(tree, [4, 16], tokens);
        Assert.NotNull(slice);
        Assert.Contains(slice!, t => t.Text == "ONE");
        Assert.Contains(slice!, t => t.Text == "THREE");
        Assert.DoesNotContain(slice!, t => t.Text == "TWO");
    }

    [Fact]
    public void A_slice_that_would_save_nothing_answers_the_whole_stream()
    {
        var (tree, tokens) = Parse(Unit("ONE") + Unit("TWO"));
        Assert.Null(DebuggingLineUnits.Slice(tree, [4, 10], tokens));       // every unit holds a line
        Assert.Null(DebuggingLineUnits.Slice(tree, [], tokens));            // no unit holds a line
        var (single, singleTokens) = Parse(Unit("ONE"));
        Assert.Null(DebuggingLineUnits.Slice(single, [4], singleTokens));   // one unit
    }

    [Fact]
    public void A_line_outside_every_unit_answers_the_whole_stream()
    {
        // Line 7 of "ONE\n" + a blank line + "TWO" is between the units: the other reading puts tokens there no unit holds.
        var (tree, tokens) = Parse(Unit("ONE") + "\n" + Unit("TWO") + Unit("THREE"));
        Assert.Null(DebuggingLineUnits.Slice(tree, [7], tokens));
    }

    [Fact]
    public void Units_that_share_a_line_answer_the_whole_stream()
    {
        var text = Unit("ONE").TrimEnd('\n') + " " + Unit("TWO") + Unit("THREE");
        var (tree, tokens) = Parse(text);
        Assert.Null(DebuggingLineUnits.Slice(tree, [10], tokens));
    }
}
