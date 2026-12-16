// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Parsing;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE <c>&gt;&gt;COBOL-WORDS</c> RETYPE IS APPLIED BY THE LEXER, AND NO KEYWORD RULE ACTS ON ITS OWN TOKEN
/// (ISO §2023:7.3.10.4 GR2/GR3/GR4). Every decision <c>CobolLexer</c> takes from a keyword — PIC's switch to
/// PICMODE, the FUNCTION argument region, the SUBSCRIPT trigger — is frozen at lex time, so a retype that ran after
/// lexing could reach none of them. <c>NextToken</c> retypes each token FIRST and acts on the EFFECTIVE word, which holds
/// only while no keyword rule carries a lexer command of its own (a command runs before <c>NextToken</c> can ask the
/// directive what the word is). This class measures the behaviour: a synonym of PIC/FUNCTION acts as the
/// keyword, and a de-reserved PICTURE is a data-name.
/// </summary>
public sealed class CobolLexerWordRetypeDriftTests
{
    private static List<IToken> Lex(string text, params CobolWordsOp[] ops)
    {
        var lexer = new CobolLexer(new AntlrInputStream(text));
        (TokenRetypes.None with { CobolWords = new CobolWordsMap(ops) }).PrimeLexer(lexer, EditionInfo.Latest);
        var stream = new CommonTokenStream(lexer);
        stream.Fill();
        return [.. stream.GetTokens().Where(t => t.Channel == TokenConstants.DefaultChannel && t.Type != TokenConstants.EOF)];
    }

    private static int[] Types(List<IToken> tokens) => [.. tokens.Select(t => t.Type)];

    [Fact]
    public void ASynonymOfPic_EntersPicMode()
    {
        var tokens = Lex("01 X PX 9(3) VALUE 7.\n", new CobolWordsOp(CobolWordsAction.Equate, "PIC", "PX", default));
        Assert.Contains(tokens, t => t.Type == CobolLexer.PIC && t.Text == "PIC");        // re-spelled canonically
        Assert.Contains(tokens, t => t.Type == CobolLexer.PIC_STRING && t.Text == "9(3)");   // the picture string is ONE token
    }

    [Fact]
    public void ASubstituteForPicture_EntersPicMode_AndPictureIsADataName()
    {
        var tokens = Lex("01 X LOOKS 9(3) VALUE 7.\n01 PICTURE PIC X(3).\n",
            new CobolWordsOp(CobolWordsAction.Substitute, "PICTURE", "LOOKS", default));
        Assert.Equal(2, tokens.Count(t => t.Type == CobolLexer.PIC));
        Assert.Contains(tokens, t => t.Type == CobolLexer.PIC_STRING && t.Text == "9(3)");
        Assert.Contains(tokens, t => t.Type == CobolLexer.IDENTIFIER && t.Text == "PICTURE");   // literal-4 is a user word now
    }

    [Fact]
    public void AnUndefinedPicture_IsADataName_AndSwallowsNothing()
    {
        var tokens = Lex("01 PICTURE PIC X(3) VALUE \"P\".\n", new CobolWordsOp(CobolWordsAction.Undefine, "PICTURE", null, default));
        Assert.Equal([CobolLexer.INTEGERLIT, CobolLexer.IDENTIFIER, CobolLexer.PIC], Types(tokens).Take(3));
        Assert.Contains(tokens, t => t.Type == CobolLexer.PIC_STRING && t.Text == "X(3)");
    }

    /// <summary>One token type carries two COBOL words (<c>PIC : 'PIC' | 'PICTURE'</c>) and GR3 de-reserves exactly the
    /// one the literal names — the retype keeps the text test.</summary>
    [Fact]
    public void UndefiningPic_LeavesPictureAKeyword()
    {
        var tokens = Lex("01 PIC PICTURE X(3).\n", new CobolWordsOp(CobolWordsAction.Undefine, "PIC", null, default));
        Assert.Equal(1, tokens.Count(t => t.Type == CobolLexer.PIC));
        Assert.Contains(tokens, t => t.Type == CobolLexer.IDENTIFIER && t.Text == "PIC");
        Assert.Contains(tokens, t => t.Type == CobolLexer.PIC_STRING && t.Text == "X(3)");
    }

    [Fact]
    public void ASynonymOfFunction_OpensTheArgumentRegion()
    {
        var tokens = Lex("DISPLAY FN UPPER-CASE(X).\n", new CobolWordsOp(CobolWordsAction.Equate, "FUNCTION", "FN", default));
        Assert.Contains(tokens, t => t.Type == CobolLexer.FUNCTION);
        Assert.Contains(tokens, t => t.Type == CobolLexer.FNARG_LPAREN);
        Assert.Contains(tokens, t => t.Type == CobolLexer.FNARG_RPAREN);
    }

    [Fact]
    public void AnUndefinedKeyword_UsedAsASubscriptedDataName_OpensASubscript()
    {
        // The seam this replaces (a set of de-reserved types the lexer consulted at '('): the retype made it redundant.
        var tokens = Lex("COMPUTE MOVE(2) = 5.\n", new CobolWordsOp(CobolWordsAction.Undefine, "MOVE", null, default));
        Assert.Contains(tokens, t => t.Type == CobolLexer.IDENTIFIER && t.Text == "MOVE");
        // The '(' after a data-name is a REFERENCE paren (REF_LPAREN … REF_RPAREN), exactly as after any ordinary
        // data-name — and NOT as it is after a reserved MOVE, which opens none.
        string Shape(List<IToken> ts) => string.Join(" ", ts.Skip(2).Select(t => CobolLexer.DefaultVocabulary.GetSymbolicName(t.Type)));
        Assert.Equal(Shape(Lex("COMPUTE XDATA(2) = 5.\n")), Shape(tokens));
        Assert.NotEqual(Shape(Lex("COMPUTE MOVE(2) = 5.\n")), Shape(tokens));
    }

    [Fact]
    public void WithoutADirective_TheLexerRetypesNothing()
    {
        var tokens = Lex("01 PX PIC 9(3).\n");
        Assert.Equal(CobolLexer.IDENTIFIER, tokens[1].Type);
        Assert.Equal(1, tokens.Count(t => t.Type == CobolLexer.PIC));
    }
}
