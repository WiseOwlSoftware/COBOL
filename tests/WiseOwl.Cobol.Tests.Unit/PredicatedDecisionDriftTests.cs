// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime.Atn;
using WiseOwl.Cobol.Frontend.Parsing;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE GENERATED PARSER'S PREDICATED DECISIONS HAVE A CEILING (kb/Work PB6811). ANTLR's LL(1) analysis gives up on a decision
/// as soon as an alternative's lookahead reaches a semantic predicate at its left edge (<c>LL1Analyzer.HIT_PRED</c>), and the
/// decision is then adaptive: every parse of it runs the full prediction machine. A predicate on the alternatives of a rule many
/// decisions reach (<c>cobolWord</c> carried one on each of its 68) made about a quarter of the parser's decisions adaptive, a third
/// of the cold parse CPU. The measure is a COUNT of decisions, never a timer: those whose lookahead reaches a predicate. A new
/// predicate at the left edge of a widely-reached rule raises it by the number of decisions that reach the rule; lower the
/// ceiling when a change removes predicated decisions, and raise it only with the measurement that the new predicate is worth
/// the adaptive decisions it makes.
/// </summary>
public sealed class PredicatedDecisionDriftTests
{
    /// <summary>The decisions whose alternatives' lookahead reaches a predicate when PB6811 landed: 700 of 1,270 (895 of 1,272
    /// before it moved the predicates off <c>cobolWord</c> and the area-A rule onto the token stream).</summary>
    private const int Ceiling = 700;

    [Fact]
    public void ThePredicatedDecisionsOfTheGeneratedParser_StayUnderTheCeiling()
    {
        var atn = CobolParserCore._ATN;
        var analyzer = new LL1Analyzer(atn);
        int decisions = atn.decisionToState.Count, predicated = 0;
        foreach (var decision in atn.decisionToState)
            if (analyzer.GetDecisionLookahead(decision) is not { } lookahead || Array.Exists(lookahead, alt => alt is null))
                predicated++;
        Assert.True(decisions > 1000, $"only {decisions} decisions read — the ATN reading broke");
        Assert.True(predicated <= Ceiling,
            $"{predicated} of {decisions} decisions reach a semantic predicate at an alternative's left edge (ceiling {Ceiling}): each is "
            + "an adaptive prediction on every parse (kb/Work PB6811). Move the predicate to where the fact is decidable (the token "
            + "stream, a loop's body) or measure that it pays for the decisions it makes adaptive.");
    }
}
