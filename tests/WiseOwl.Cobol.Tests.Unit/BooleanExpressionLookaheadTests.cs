// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Frontend.Parsing;
using Xunit;
using static WiseOwl.Cobol.Frontend.Parsing.CobolLexer;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The guards of the boolean-expression look-ahead (<c>BooleanExpressionLookahead</c>), asked through the generated
/// parser's two predicates. The operand it steps over is held to the grammar: every token a <c>valueOperand</c> begins with,
/// read off the generated ATN, begins an operand of the look-ahead, and every token a <c>statement</c> begins with
/// ends one.
/// </summary>
public sealed class BooleanExpressionLookaheadTests
{
    private static string Name(int type) => CobolParserCore.DefaultVocabulary.GetSymbolicName(type) ?? type.ToString();

    private static readonly int[] s_booleanTail = [B_AND, IDENTIFIER];

    /// <summary>§2023:8.8.2 joins two operands of any identifier, literal or figurative-constant form with a binary boolean
    /// operator, so <c>operand B-AND B</c> is a boolean expression whatever token the operand begins with. The set of those
    /// tokens is FIRST(<c>valueOperand</c>): a token the grammar gains and the look-ahead lacks fails here.</summary>
    [Fact]
    public void EveryTokenAValueOperandBeginsWith_BeginsAnOperand()
    {
        var atn = CobolParserCore._ATN;
        var first = atn.NextTokens(atn.ruleToStartState[CobolParserCore.RULE_valueOperand]).ToList();
        Assert.True(first.Count > 50, $"only {first.Count} tokens read off the ATN");
        var missed = first.Where(t => !BoolExprAhead([.. CompleteOperand(t), .. s_booleanTail])).Select(Name).ToList();
        Assert.True(missed.Count == 0, $"tokens that begin a valueOperand but no operand of the look-ahead: [{string.Join(",", missed)}]");
    }

    /// <summary>The shortest operand that begins with <paramref name="type"/>.</summary>
    private static int[] CompleteOperand(int type) => type switch
    {
        FUNCTION => [FUNCTION, IDENTIFIER],
        ALL => [ALL, BOOLLIT],
        PLUS or MINUS => [type, INTEGERLIT],
        LPAREN => [LPAREN, IDENTIFIER, RPAREN],
        COMMA => [COMMA, INTEGERLIT],   // the comma decimal ,5
        _ => [type],
    };

    /// <summary>A statement's verb ends the condition before it: <c>IF A = 1 &lt;verb&gt; B B-AND C</c> has no boolean operator
    /// in its condition, for every verb the grammar has.</summary>
    [Fact]
    public void EveryStatementOpener_EndsTheOperand()
    {
        var openers = ParserGrammarFacts.StatementOpeners.ToList();
        Assert.True(openers.Count > 50, $"only {openers.Count} statement openers read off the ATN");
        var crossed = openers.Where(verb => BoolRelationAhead([IDENTIFIER, EQUAL, INTEGERLIT, verb, IDENTIFIER, .. s_booleanTail]))
            .Select(Name).ToList();
        Assert.True(crossed.Count == 0, $"the look-ahead crossed into the statement after the condition at: [{string.Join(",", crossed)}]");
    }

    /// <summary>The operator belongs to the operand it stands beside (§2023:8.8.2), at the operand's nesting level.</summary>
    public static TheoryData<string, int[], bool> Operands() => new()
    {
        { "A B-AND B", [IDENTIFIER, B_AND, IDENTIFIER], true },
        { "A B-SHIFT-L 1", [IDENTIFIER, B_SHIFT_L, INTEGERLIT], true },
        { "B-NOT FUNCTION F (A)", [B_NOT, FUNCTION, IDENTIFIER, FNARG_LPAREN, IDENTIFIER, FNARG_RPAREN], true },
        { "B-NOT ALL B'1'", [B_NOT, ALL, BOOLLIT], true },
        { "B-NOT CYCLE", [B_NOT, CYCLE], true },
        { "NOT A B-AND B, a selection object", [NOT, IDENTIFIER, B_AND, IDENTIFIER], true },
        { "(B'1')", [LPAREN, BOOLLIT, RPAREN], true },
        { "((A B-OR B))", [LPAREN, LPAREN, IDENTIFIER, B_OR, IDENTIFIER, RPAREN, RPAREN], true },
        { "(A) B-OR B", [LPAREN, IDENTIFIER, RPAREN, B_OR, IDENTIFIER], true },
        { "A (I) (1:2) B-AND B", [IDENTIFIER, REF_LPAREN, IDENTIFIER, REF_RPAREN, LPAREN, INTEGERLIT, COLON, INTEGERLIT, RPAREN, B_AND, IDENTIFIER], true },
        { "A OF G B-AND B", [IDENTIFIER, OF, IDENTIFIER, B_AND, IDENTIFIER], true },
        { "O :: 'M' (A) B-AND B", [IDENTIFIER, COLONCOLON, STRINGLIT, FNARG_LPAREN, IDENTIFIER, FNARG_RPAREN, B_AND, IDENTIFIER], true },
        { "O :: 'M' & 'N' (A) B-AND B", [IDENTIFIER, COLONCOLON, STRINGLIT, AMPERSAND, STRINGLIT, FNARG_LPAREN, IDENTIFIER, FNARG_RPAREN, B_AND, IDENTIFIER], true },
        { "FUNCTION F (A B-OR B)", [FUNCTION, IDENTIFIER, FNARG_LPAREN, IDENTIFIER, B_OR, IDENTIFIER, FNARG_RPAREN], false },
        { "T (FUNCTION F (A B-OR B))", [IDENTIFIER, REF_LPAREN, FUNCTION, IDENTIFIER, FNARG_LPAREN, IDENTIFIER, B_OR, IDENTIFIER, FNARG_RPAREN, REF_RPAREN], false },
        { "O :: 'M' (A B-OR B)", [IDENTIFIER, COLONCOLON, STRINGLIT, FNARG_LPAREN, IDENTIFIER, B_OR, IDENTIFIER, FNARG_RPAREN], false },
        { "5, then A B-AND B, two operands", [INTEGERLIT, IDENTIFIER, B_AND, IDENTIFIER], false },
        { "5, then B-NOT A, two operands", [INTEGERLIT, B_NOT, IDENTIFIER], false },
        { "A = B B-AND C", [IDENTIFIER, EQUALS, IDENTIFIER, B_AND, IDENTIFIER], false },
        { "A (I), then (B B-AND C)", [IDENTIFIER, REF_LPAREN, IDENTIFIER, REF_RPAREN, LPAREN, IDENTIFIER, B_AND, IDENTIFIER, RPAREN], false },
        { "B-NOT = 5, a word below 2002", [B_NOT, EQUALS, INTEGERLIT], false },
    };

    [Theory]
    [MemberData(nameof(Operands))]
    public void AnOperatorCountsBesideAnOperandOfTheExpression(string written, int[] types, bool boolean) =>
        Assert.True(boolean == BoolExprAhead(types), $"{written}: expected {boolean}");

    /// <summary>A relation holds a boolean expression on either side of its operator (§2023:8.8.4.2.2 Format 2), in every
    /// spelling of the operator; an operator after the relation is another condition's.</summary>
    public static TheoryData<string, int[], bool> Relations() => new()
    {
        { "=", [EQUALS], true },
        { "IS NOT EQUAL TO", [IS, NOT, EQUAL, TO], true },
        { "GREATER THAN OR EQUAL TO", [GREATER, THAN, OR, EQUAL, TO], true },
        { "LESS", [LESS], true },
        { "= C AND", [EQUALS, IDENTIFIER, AND], false },
        { "= C OR", [EQUALS, IDENTIFIER, OR], false },
    };

    [Theory]
    [MemberData(nameof(Relations))]
    public void ARelation_IsReadToTheEndOfItsSecondOperand(string between, int[] types, bool boolean) =>
        Assert.True(boolean == BoolRelationAhead([IDENTIFIER, .. types, IDENTIFIER, .. s_booleanTail]), $"A {between} B B-AND C: expected {boolean}");

    private static bool BoolExprAhead(int[] types) => ParserAt(types).Expression();

    private static bool BoolRelationAhead(int[] types) => ParserAt(types).Relation();

    /// <summary>A parser standing at the first of <paramref name="types"/>, over a filled stream as the front end parses. The
    /// tokens are contiguous, one character position each: a comma decimal is one character-string.</summary>
    private static Probe ParserAt(int[] types)
    {
        var tokens = new CommonTokenStream(new ListTokenSource(types.Select((t, i) => (IToken)new CommonToken(t, Name(t)) { StartIndex = i, StopIndex = i }).ToList()));
        tokens.Fill();
        return new Probe(tokens);
    }

    /// <summary>The generated parser, asked its protected predicates directly.</summary>
    private sealed class Probe(ITokenStream input) : CobolParserCore(input, TextWriter.Null, TextWriter.Null)
    {
        public bool Expression() => boolExprAhead();

        public bool Relation() => boolRelationAhead();
    }
}
