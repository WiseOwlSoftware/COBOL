// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using Antlr4.Runtime;
using Antlr4.Runtime.Atn;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A FACT DERIVED FROM THE GENERATED GRAMMAR HAS ONE HOME, <see cref="ParserGrammarFacts"/> (kb/Work PB6454, PB6458).
/// Until PB6454 eighteen such facts sat in statics of the error strategy, <c>AdmittedKinds</c>, <c>CobolParserCoreBase</c>,
/// <c>ClosedFormats</c> and <c>LiteralTokens</c>, memoized four ways and walked by ten hand-written closures. The source
/// scan holds the parse layer to the one home: outside it (and the generated parser), no file of the front end reads
/// the ATN through <c>CobolParserCore._ATN</c>, lists a rule's states by scanning every state of the ATN, or caches a
/// token set in a static; a position-specific read (<c>atn.states[recognizer.State]</c>) is the parse's own and stays.
/// The facts themselves are pinned beside: the closure's edge rules and a fact read two ways.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class ParserGrammarFactsDriftTests : WiseOwlCobolTestBase
{
    private static IEnumerable<(string File, string[] Lines)> FrontEndSources()
    {
        string root = TestRepo.At("src", "WiseOwl.Cobol.Frontend");
        foreach (string path in Directory.EnumerateFiles(root, "*.cs", SearchOption.AllDirectories))
        {
            string rel = Path.GetRelativePath(root, path).Replace('\\', '/');
            if (rel.StartsWith("Generated/", StringComparison.Ordinal) || rel.StartsWith("obj/", StringComparison.Ordinal)
                || rel.StartsWith("bin/", StringComparison.Ordinal) || rel == "Parsing/ParserGrammarFacts.cs")
                continue;
            yield return (rel, File.ReadAllLines(path));
        }
    }

    private static readonly Regex AtnStatic = new(@"CobolParserCore\._ATN\b", RegexOptions.CultureInvariant);
    private static readonly Regex WholeAtnScan = new(@"\bin\s+[\w.]*\b[Aa]tn\.states\b|[Aa]tn\.states\.(Where|Select|ToLookup)\b", RegexOptions.CultureInvariant);
    private static readonly Regex CachedTokenSet = new(
        @"\bstatic\b[^=;(]*\b(IntervalSet\?|IntervalSet\[\]\?|Lazy<[^>]*IntervalSet|ConcurrentDictionary<[^>]*IntervalSet)", RegexOptions.CultureInvariant);

    [Fact]
    public void NoFrontEndFileOutsideTheFacts_DerivesAGrammarFactOfItsOwn()
    {
        var sources = FrontEndSources().ToList();
        Assert.True(sources.Count > 50, $"the scan read {sources.Count} files; a scan that reads few is not a green result");
        var offenders = new List<string>();
        foreach (var (file, lines) in sources)
            for (int i = 0; i < lines.Length; i++)
            {
                string line = lines[i].TrimStart();
                if (line.StartsWith("//", StringComparison.Ordinal)) continue;
                if (AtnStatic.IsMatch(line) || WholeAtnScan.IsMatch(line) || CachedTokenSet.IsMatch(line))
                    offenders.Add($"{file}:{i + 1}: {line}");
            }
        Assert.True(offenders.Count == 0, "a grammar fact is derived outside ParserGrammarFacts (read it there, memoized as a "
            + "Lazy<T> or a PerIndex<T>, and ask it):\n" + string.Join("\n", offenders));
    }

    /// <summary>The scan sees what it forbids: each pattern matches the line it exists to refuse.</summary>
    [Theory]
    [InlineData("        var atn = CobolParserCore._ATN;")]
    [InlineData("        foreach (var state in recognizer.Atn.states)")]
    [InlineData("        foreach (var state in atn.states.Where(s => s is not null && s.ruleIndex == rule))")]
    [InlineData("    private static IntervalSet? _headerWords;")]
    [InlineData("    private static readonly ConcurrentDictionary<int, IntervalSet> TokensWithinRules = new();")]
    public void TheScan_RefusesEachShape(string line)
        => Assert.True(AtnStatic.IsMatch(line) || WholeAtnScan.IsMatch(line) || CachedTokenSet.IsMatch(line), line);

    /// <summary>The one closure's edge rules: from the start of <c>statement</c> no token edge is reachable without
    /// entering a call (the rule is a dispatcher of calls), and entering calls reaches every opener of a statement.</summary>
    [Fact]
    public void TheClosure_FollowsTheEdgesItsArgumentNames()
    {
        var start = CobolParserCore._ATN.ruleToStartState[CobolParserCore.RULE_statement];
        var local = ParserGrammarFacts.Closure(start, ClosureEdges.Predicates).SelectMany(ParserGrammarFacts.TokenEdges).ToList();
        Assert.Empty(local);
        var entered = new Antlr4.Runtime.Misc.IntervalSet();
        foreach (var t in ParserGrammarFacts.Closure(start, ClosureEdges.Calls | ClosureEdges.Predicates).SelectMany(ParserGrammarFacts.TokenEdges))
            entered.AddAll(t.Label);
        Assert.True(ParserGrammarFacts.StatementOpeners.Subtract(entered).IsNil,
            "a statement opener is not reachable from statement's start through its calls");
        Assert.DoesNotContain(TokenConstants.EPSILON, ParserGrammarFacts.StatementOpeners.ToIntegerList());
        Assert.All(ParserGrammarFacts.Closure(start, ClosureEdges.WithinTheRule), s => Assert.Equal(CobolParserCore.RULE_statement, s.ruleIndex));
    }

    /// <summary>A rule's states, listed one way, are exactly the ATN's states of that rule.</summary>
    [Fact]
    public void StatesOf_IsEveryStateOfTheRule()
    {
        foreach (int rule in new[] { CobolParserCore.RULE_statement, CobolParserCore.RULE_dataDescriptionEntry, CobolParserCore.RULE_sentence })
        {
            var expected = CobolParserCore._ATN.states.Where(s => s is not null && s.ruleIndex == rule).Select(s => s.stateNumber).Order();
            Assert.Equal(expected, ParserGrammarFacts.StatesOf(rule).Select(s => s.stateNumber).Order());
        }
        Assert.Contains(ParserGrammarFacts.StatesOf(CobolParserCore.RULE_sentence), s => s is RuleStopState);
    }

    /// <summary>kb/Work PB6539: the token edges <c>FirstTokenEdges</c> reads from a rule's start belong to that rule. A rule
    /// that can match empty reaches its stop state, whose epsilon edges return into every caller's follow; the walk stops there.</summary>
    [Fact]
    public void FirstTokenEdges_NeverLeavesTheRuleItStartsIn()
    {
        for (int rule = 0; rule < CobolParserCore.ruleNames.Length; rule++)
        {
            var start = CobolParserCore._ATN.ruleToStartState[rule];
            foreach (var t in ParserGrammarFacts.FirstTokenEdges(start))
                Assert.Equal(rule, t.target.ruleIndex);
            Assert.All(ParserGrammarFacts.Closure(start, ClosureEdges.Predicates), s => Assert.Equal(rule, s.ruleIndex));
        }
    }

    /// <summary>kb/Work PB6540: a NOT set's label is the set it excludes, so a rule saying "any token but X" does not spell X.</summary>
    [Fact]
    public void RuleSpells_CountsNoNotSetLabelAsSpelling()
    {
        int checkedRules = 0;
        for (int rule = 0; rule < CobolParserCore.ruleNames.Length; rule++)
            foreach (var state in ParserGrammarFacts.StatesOf(rule))
                for (int i = 0; i < state.NumberOfTransitions; i++)
                    if (state.Transition(i) is Antlr4.Runtime.Atn.NotSetTransition { Label: { } excluded })
                        foreach (int type in excluded.ToIntegerList())
                        {
                            bool spelledElsewhere = ParserGrammarFacts.StatesOf(rule).Any(s => ParserGrammarFacts.TokenEdges(s).Any(e => e.Label.Contains(type)));
                            Assert.Equal(spelledElsewhere, ReservationGateRewriter.RuleSpells(rule, type));
                            checkedRules++;
                        }
        Assert.True(checkedRules > 0, "the grammar has a NOT set (~DOT+) for this test to see");
    }
}
