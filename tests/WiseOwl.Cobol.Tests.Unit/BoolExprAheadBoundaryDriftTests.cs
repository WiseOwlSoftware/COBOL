// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Frontend.Parsing;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The guard for the statement boundary of <c>boolExprAhead</c> (kb/Work PB6250): the scan for a boolean operator of the
/// CURRENT condition ends at every token a <c>statement</c> begins with, read off the generated ATN
/// (<see cref="CobolParserCoreBase.StatementOpeners"/>), never at a hand list of verbs. The hand list it replaced held 41
/// verbs and had drifted from the grammar (ALTER, USE, ENTRY, ENTER, UNLOCK, INITIATE, GENERATE, TERMINATE, SUPPRESS and the
/// communication and facility verbs were missing).
/// </summary>
public sealed class BoolExprAheadBoundaryDriftTests
{
    private static Antlr4.Runtime.Misc.IntervalSet Openers() => CobolParserCoreBase.StatementOpeners(CobolParserCore._ATN);

    private static string Name(int type) => CobolParserCore.DefaultVocabulary.GetSymbolicName(type) ?? type.ToString();

    /// <summary>A statement opener ends the scan, so no token a condition is written with may be one: a user-defined word,
    /// a literal, a parenthesis, NOT, IS, a relational or arithmetic operator, or a boolean operator. One of them in the set
    /// would end every condition's scan at its first operand and lose every boolean condition.</summary>
    [Fact]
    public void StatementOpeners_HoldNoTokenACondition_IsWrittenWith()
    {
        int[] conditionTokens =
        [
            CobolLexer.IDENTIFIER, CobolLexer.INTEGERLIT, CobolLexer.BOOLLIT, CobolLexer.LPAREN, CobolLexer.RPAREN,
            CobolLexer.FNARG_LPAREN, CobolLexer.REF_LPAREN, CobolLexer.NOT, CobolLexer.IS, CobolLexer.EQUAL,
            CobolLexer.GREATER, CobolLexer.LESS, CobolLexer.PLUS, CobolLexer.MINUS, CobolLexer.FUNCTION,
        ];
        var openers = Openers();
        var booleanOperators = Enumerable.Range(1, CobolLexer._ATN.maxTokenType)
            .Where(t => BooleanOperatorTokens.IsInfix(t) || BooleanOperatorTokens.IsPrefix(t)).ToList();
        Assert.NotEmpty(booleanOperators);
        var inBoth = conditionTokens.Concat(booleanOperators).Where(openers.Contains).Select(Name).ToList();
        Assert.True(inBoth.Count == 0, $"statement openers that a condition is written with: [{string.Join(",", inBoth)}]");
    }

    /// <summary>Every statement opener ends the scan: <c>IF A = 1 &lt;verb&gt; B B-AND C</c> has no boolean operator in its
    /// condition, so <c>boolExprAhead</c>, asked at the condition's first token, is false for every verb the grammar has;
    /// and the control, the same tokens with the B-AND in the condition, is true.</summary>
    [Fact]
    public void EveryStatementOpener_EndsTheConditionScan()
    {
        var openers = Openers().ToList();
        Assert.True(openers.Count > 50, $"only {openers.Count} statement openers read off the ATN");
        int[] condition = [CobolLexer.IDENTIFIER, CobolLexer.EQUAL, CobolLexer.INTEGERLIT];
        int[] booleanTail = [CobolLexer.IDENTIFIER, CobolLexer.B_AND, CobolLexer.IDENTIFIER];
        Assert.True(BoolExprAhead([CobolLexer.IDENTIFIER, .. booleanTail]), "the control: A B-AND B is a boolean expression");
        var crossed = openers.Where(verb => BoolExprAhead([.. condition, verb, .. booleanTail])).Select(Name).ToList();
        Assert.True(crossed.Count == 0, $"boolExprAhead crossed into the statement after the condition at: [{string.Join(",", crossed)}]");
    }

    /// <summary><c>boolExprAhead</c> asked of a parser standing at the first of <paramref name="types"/>.</summary>
    private static bool BoolExprAhead(int[] types)
    {
        var tokens = types.Select(t => (IToken)new CommonToken(t, Name(t))).ToList();
        var probe = new Probe(new CommonTokenStream(new ListTokenSource(tokens)));
        probe.RemoveErrorListeners();
        return probe.Ask();
    }

    /// <summary>The generated parser, asked its protected predicate directly.</summary>
    private sealed class Probe(ITokenStream input) : CobolParserCore(input, TextWriter.Null, TextWriter.Null)
    {
        public bool Ask() => boolExprAhead();
    }
}
