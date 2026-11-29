// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A WRITTEN RELATIONAL OPERATOR IS FOLDED ONCE, OVER THE TOKEN TYPES OF <c>comparisonOperator</c> (kb/Work PB6334). Until
/// PB6334 the procedure division (<c>ConditionBinder.MapOperator</c>) and the <c>&gt;&gt;IF</c> evaluator
/// (<c>CompileTimeExpressionEvaluator.MapOperator</c>) each re-parsed <c>GetText()</c> by substring, in two layers, with two
/// negation tables; <see cref="RelationalOperators.Of"/> is now the one fold every consumer asks. The expected relation of
/// each spelling is the standard's: ISO §2023:8.8.4.2.2's printed alternatives, the abbreviations of §2023:8.7.5.2 SR3-SR11
/// (<c>&gt;</c> GREATER THAN, <c>NOT &gt;</c> NOT GREATER THAN, <c>&lt;</c> LESS THAN, <c>NOT &lt;</c> NOT LESS THAN,
/// <c>=</c> EQUAL TO, <c>NOT =</c> NOT EQUAL, <c>&gt;=</c> GREATER THAN OR EQUAL TO, <c>&lt;=</c> LESS THAN OR EQUAL TO,
/// <c>&lt;&gt;</c> NOT EQUAL), and §2002:8.7.5.2 SR1: "When specified, NOT creates one relational operator that defines the
/// comparison to be executed for truth value", so NOT GREATER is the relation LESS OR EQUAL and NOT LESS is GREATER OR EQUAL.
/// </summary>
public sealed class RelationalOperatorFoldTests
{
    /// <summary>The <c>comparisonOperator</c> node of the directive relation <c>1 <paramref name="op"/> 2</c>, parsed by the
    /// one compile-time fragment parser (which parses at the newest edition, so <c>&lt;&gt;</c> is admitted).</summary>
    private static CobolParserCore.ComparisonOperatorContext Operator(string op)
    {
        var frag = DirectiveExpressionFragment.ParseCce("1 " + op + " 2");
        Assert.True(frag is not null, $"'1 {op} 2' is not a constant-conditional-expression the fragment parser admits");
        return Find(frag) ?? throw new Xunit.Sdk.XunitException($"'1 {op} 2' parsed with no comparisonOperator node");
    }

    private static CobolParserCore.ComparisonOperatorContext? Find(IParseTree t)
    {
        if (t is CobolParserCore.ComparisonOperatorContext op) return op;
        for (int i = 0; i < t.ChildCount; i++)
            if (Find(t.GetChild(i)) is { } found) return found;
        return null;
    }

    [Theory]
    [InlineData("=", RelationalOperator.Equal)]
    [InlineData("IS =", RelationalOperator.Equal)]
    [InlineData("EQUAL", RelationalOperator.Equal)]
    [InlineData("IS EQUAL TO", RelationalOperator.Equal)]
    [InlineData("is equal to", RelationalOperator.Equal)]
    [InlineData("<>", RelationalOperator.NotEqual)]
    [InlineData("IS <>", RelationalOperator.NotEqual)]
    [InlineData("NOT =", RelationalOperator.NotEqual)]
    [InlineData("IS NOT =", RelationalOperator.NotEqual)]
    [InlineData("NOT EQUAL", RelationalOperator.NotEqual)]
    [InlineData("IS NOT EQUAL TO", RelationalOperator.NotEqual)]
    [InlineData("<", RelationalOperator.Less)]
    [InlineData("LESS", RelationalOperator.Less)]
    [InlineData("IS LESS THAN", RelationalOperator.Less)]
    [InlineData(">", RelationalOperator.Greater)]
    [InlineData("GREATER", RelationalOperator.Greater)]
    [InlineData("IS GREATER THAN", RelationalOperator.Greater)]
    [InlineData(">=", RelationalOperator.GreaterOrEqual)]
    [InlineData("IS >=", RelationalOperator.GreaterOrEqual)]
    [InlineData("GREATER OR EQUAL", RelationalOperator.GreaterOrEqual)]
    [InlineData("IS GREATER THAN OR EQUAL TO", RelationalOperator.GreaterOrEqual)]
    [InlineData("NOT <", RelationalOperator.GreaterOrEqual)]
    [InlineData("NOT LESS", RelationalOperator.GreaterOrEqual)]
    [InlineData("IS NOT LESS THAN", RelationalOperator.GreaterOrEqual)]
    [InlineData("<=", RelationalOperator.LessOrEqual)]
    [InlineData("LESS OR EQUAL", RelationalOperator.LessOrEqual)]
    [InlineData("IS LESS THAN OR EQUAL TO", RelationalOperator.LessOrEqual)]
    [InlineData("NOT >", RelationalOperator.LessOrEqual)]
    [InlineData("NOT GREATER", RelationalOperator.LessOrEqual)]
    [InlineData("IS NOT GREATER THAN", RelationalOperator.LessOrEqual)]
    public void EachPrintedSpelling_FoldsToTheRelationTheStandardNames(string spelling, RelationalOperator expected)
        => Assert.Equal(expected, RelationalOperators.Of(Operator(spelling)));

    /// <summary>The negation is an involution over the six relations, and each relation's negation is its complement:
    /// for every ordering of two values exactly one of a relation and its negation holds.</summary>
    [Fact]
    public void Negated_IsTheComplementOfEachRelation()
    {
        foreach (RelationalOperator op in Enum.GetValues<RelationalOperator>())
        {
            Assert.Equal(op, op.Negated().Negated());
            foreach (int cmp in new[] { -1, 0, 1 })
                Assert.NotEqual(Holds(op, cmp), Holds(op.Negated(), cmp));
        }
    }

    private static bool Holds(RelationalOperator op, int cmp) => op switch
    {
        RelationalOperator.Equal => cmp == 0,
        RelationalOperator.NotEqual => cmp != 0,
        RelationalOperator.Less => cmp < 0,
        RelationalOperator.LessOrEqual => cmp <= 0,
        RelationalOperator.Greater => cmp > 0,
        RelationalOperator.GreaterOrEqual => cmp >= 0,
        _ => throw new ArgumentOutOfRangeException(nameof(op)),
    };

    /// <summary>The bound tree's spelling is total and one-to-one over the six relations.</summary>
    [Fact]
    public void TheBoundSpelling_IsOneToOne()
    {
        var spelled = Enum.GetValues<RelationalOperator>().Select(BoundComparisonOperator.Of).ToList();
        Assert.Equal(["==", "!=", "<", "<=", ">", ">="], spelled);
    }

    private static readonly TreeScope Sources = new(Under: ["src/"], Kinds: [".cs"]);

    /// <summary>No source file folds an operator from its TEXT: the two deleted scrapes stripped <c>IS</c> / <c>THAN</c> /
    /// <c>TO</c> from <c>GetText()</c> and searched the rest for <c>NOT</c>, <c>GREATER</c> and <c>OREQUAL</c>. A third
    /// copy would answer differently the first time the grammar's alternatives change.</summary>
    [Fact]
    [Trait("Sweep", "tree")]
    public void NoSourceFile_FoldsARelationalOperatorFromItsText()
    {
        var scrapes = TrackedTree.Files(Sources)
            .Where(f => Regex.IsMatch(File.ReadAllText(TestRepo.Within("src/", f)),
                @"\.Replace\(\s*""THAN""|Contains\(\s*""OREQUAL""|Contains\(\s*""GREATER""|\bMapOperator\s*\("))
            .ToList();
        Assert.True(scrapes.Count == 0,
            "a relational operator is folded by RelationalOperators.Of over comparisonOperator's token types (kb/Work PB6334); "
            + "these files fold one from its text: " + string.Join(", ", scrapes));
    }
}
