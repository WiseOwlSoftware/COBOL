// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ WHICH READING WINS WHEN A WORD COULD BE EITHER AN OPERAND OR THE NEXT KEYWORD (kb/Work PB805).
/// <para>A greedy operand list whose items can be a <c>cobolWord</c> will absorb any keyword token that
/// <c>cobolWord</c> admits, and the construct that keyword begins vanishes. The migration mode admits every word
/// §2023:8.9 took away from an older edition (<c>ConstructAvailability.Removed</c>), so under <c>--permissive</c>
/// <c>01 G VALUE N"AB" GROUP-USAGE NATIONAL.</c> lost its §2023:13.18.29 GROUP-USAGE clause to the VALUE list while
/// the strict compile accepted it. The answer used to be written per word and per list — PROPERTY in two VALUE
/// loops, DEFAULT in INITIALIZE, five phrase words in DELETE FILE — and left to ALL(*) lookahead luck for the
/// rest. It is now ONE predicate, <c>{!keywordContinuesHere()}?</c> at the body of every loop that can take a name and end
/// at a keyword (kb/Work PB6811 moved it off the alternatives of <c>cobolWord</c>), whose follow set is computed from the ATN
/// (CobolParserCoreBase).</para>
/// <para>These tests are DERIVED: the words from <c>reserved-words.json</c>, the clause-initial tokens from the
/// parser's own ATN, the predicate's presence from the generated grammar — so the next restored word, the next
/// clause and the next list are covered with no edit here (CLAUDE.md rule 5).</para>
/// </summary>
public sealed class OperandListKeywordDriftTests
{
    private static readonly int[] Editions = [85, 2002, 2014, 2023];

    /// <summary>⛔ THE LOOPS THAT CAN END AT A KEYWORD CARRY THE LIST-END PREDICATE, AND NO ALTERNATIVE OF <c>cobolWord</c> DOES
    /// (kb/Work PB6811). ANTLR's LL(1) analysis gives up on a decision as soon as an alternative's left edge reaches a predicate, and
    /// every decision whose alternatives can begin with a name reaches <c>cobolWord</c>: the predicate on its 67 keyword alternatives
    /// made about a quarter of the parser's decisions adaptive. The question is asked where it can matter, the loops. Derived from
    /// the ATN: a loop needs <c>{!keywordContinuesHere()}?</c> at its body's left edge exactly when the body can begin with a
    /// <c>cobolWord</c> and what follows the loop (a conservative whole-grammar FOLLOW, a superset of the live follow the predicate
    /// walks) can hold one of the words <c>cobolWord</c> offers as names. The four loops whose body begins with those words as
    /// KEYWORD TOKENS of its own, not through <c>cobolWord</c>, are exempt by rule: a predicate that asked there would refuse the
    /// body's own keyword.</summary>
    [Fact]
    public void EveryLoopThatCanTakeAWordAndEndAtAKeyword_CarriesTheListEndPredicate()
    {
        var atn = CobolParserCore._ATN;
        var names = ParserGrammarFacts.FirstOf(CobolParserCore.RULE_cobolWord);
        var words = Enumerable.Range(1, atn.maxTokenType).Where(t => t != CobolLexer.IDENTIFIER && names.Contains(t)).ToList();
        Assert.True(words.Count > 40, $"only {words.Count} keyword names read from cobolWord — the ATN reading broke");

        // Conservative FOLLOW of every rule: what any invocation of it can be followed by.
        var follow = new HashSet<int>[atn.ruleToStartState.Length];
        for (int i = 0; i < follow.Length; i++) follow[i] = [];
        for (bool changed = true; changed;)
        {
            changed = false;
            foreach (var state in atn.states)
                for (int i = 0; i < state.NumberOfTransitions; i++)
                {
                    if (state.Transition(i) is not Antlr4.Runtime.Atn.RuleTransition call) continue;
                    var next = atn.NextTokens(call.followState);
                    int callee = call.target.ruleIndex;
                    foreach (int t in next.ToList().Where(t => t > 0)) changed |= follow[callee].Add(t);
                    if (next.Contains(TokenConstants.EPSILON))
                        foreach (int t in follow[state.ruleIndex].ToList()) changed |= follow[callee].Add(t);
                }
        }

        string[] bodyBeginsWithTheKeywords = ["dynamicLengthLayout", "floatDecimalClause", "occursClause", "usageClause"];
        var exemptSeen = new HashSet<string>();
        var missing = new List<string>();
        int needing = 0;
        var analyzer = new Antlr4.Runtime.Atn.LL1Analyzer(atn);
        foreach (var state in atn.states)
        {
            if (state is not Antlr4.Runtime.Atn.DecisionState decision) continue;
            Antlr4.Runtime.Atn.ATNState? exit = null, body = null;
            for (int i = 0; i < decision.NumberOfTransitions; i++)
                if (decision.Transition(i).target is Antlr4.Runtime.Atn.LoopEndState end) exit = end; else body = decision.Transition(i).target;
            if (exit is null || body is null) continue;
            var first = atn.NextTokens(body);
            var after = atn.NextTokens(exit);
            var following = new HashSet<int>(after.ToList().Where(t => t > 0));
            if (after.Contains(TokenConstants.EPSILON)) following.UnionWith(follow[state.ruleIndex]);
            if (!words.Any(first.Contains) || !words.Any(following.Contains)) continue;
            string rule = CobolParserCore.ruleNames[state.ruleIndex];
            if (bodyBeginsWithTheKeywords.Contains(rule)) { exemptSeen.Add(rule); continue; }
            needing++;
            // The predicate is at the body's left edge exactly when the body's lookahead hits a predicate (LL1Analyzer's HIT_PRED).
            var look = analyzer.GetDecisionLookahead(decision);
            int bodyAlt = decision.Transition(0).target is Antlr4.Runtime.Atn.LoopEndState ? 1 : 0;
            if (look is null || look[bodyAlt] is not null) missing.Add($"{rule} (state {state.stateNumber})");
        }
        Assert.Equal(bodyBeginsWithTheKeywords.Order(StringComparer.Ordinal), exemptSeen.Order(StringComparer.Ordinal));
        Assert.True(needing >= 20, $"only {needing} loops need the list-end predicate — the ATN reading broke");
        Assert.True(missing.Count == 0, $"{missing.Count} loop(s) can take a name and end at a keyword but carry no "
            + $"{{!keywordContinuesHere()}}? at the body's left edge: {string.Join(", ", missing)} (kb/Work PB805, PB6811)");

        // And cobolWord itself carries no predicate, so every decision that reaches it stays LL(1)-able.
        string path = TestRepo.Src("WiseOwl.Cobol.Frontend", "Grammar", "Core", "CobolWords.g4");
        var text = Regex.Replace(File.ReadAllText(path), @"//[^\r\n]*", string.Empty);
        var rule2 = Regex.Match(text, @"^cobolWord\s*:(?<body>.*?)^\s*;", RegexOptions.Multiline | RegexOptions.Singleline);
        Assert.True(rule2.Success, "the cobolWord rule is gone from Core/CobolWords.g4 — this guard is blind");
        Assert.DoesNotContain("}?", rule2.Groups["body"].Value, StringComparison.Ordinal);
    }

    /// <summary>No hand-written lookahead predicate survives in the grammar: <c>TokenStream.LA(</c> in a
    /// <c>.g4</c> predicate is the per-word list-guard family this mechanism retired, and a new one would be the
    /// second mechanism for the same job (feedback_one_mechanism_per_job).</summary>
    [Fact]
    public void NoHandWrittenLookaheadListGuard_InTheGrammar()
    {
        string dir = TestRepo.Src("WiseOwl.Cobol.Frontend", "Grammar");
        var hits = Directory.EnumerateFiles(dir, "*.g4", SearchOption.AllDirectories)
            .Where(f => !Path.GetFileName(f).Contains("Lexer", StringComparison.Ordinal))
            .SelectMany(f => File.ReadLines(f).Select((l, i) => (f, i, l)))
            .Where(x => { string code = x.l.Split("//")[0]; return code.Contains("TokenStream.LA(", StringComparison.Ordinal); })
            .Select(x => $"{Path.GetFileName(x.f)}:{x.i + 1}").ToList();
        Assert.True(hits.Count == 0, $"hand-written lookahead predicate(s) in parser grammar: [{string.Join(", ", hits)}] "
            + "— end an operand list through keywordContinuesHere(), never a per-word guard (kb/Work PB805)");
    }

    /// <summary>⛔ THE GROUP-USAGE REGRESSION, over its whole derived population. For every word §2023:8.9 reserves at
    /// edition E and left free at an older one (the migration mode restores it at E) whose token can BEGIN a data
    /// description clause (the FIRST set of <c>dataDescriptionClause</c>, read off the ATN), a VALUE clause
    /// followed by that word must keep exactly ONE operand under <c>--permissive</c> — the word opens the next
    /// clause and is never a second VALUE operand. The strict compile is asserted too (the gate already keeps the
    /// word out of <c>cobolWord</c> there), so a regression on either axis fails here.</summary>
    [Fact]
    public void RestoredWord_ThatOpensADataClause_IsNeverAbsorbedByTheValueList()
    {
        var reserved = CobolWordsDriftTests.LoadReservedIntervals();
        var gate = CobolWordsDriftTests.DerivedGateSet();
        var probe = NewParser("01 G.", EditionInfo.Of(2023));
        var atn = probe.Atn;
        var clauseFirst = atn.NextTokens(atn.ruleToStartState[CobolParserCore.RULE_dataDescriptionClause]);

        // Control: an ordinary two-operand entry still reads two operands (the probe measures something).
        Assert.Equal(2, ValueOperandCount("01 G VALUE \"AB\" X.", EditionInfo.Of(2023, permissive: true)));

        var failures = new List<string>();
        int pairs = 0;
        bool sawGroupUsage = false;
        foreach (string token in gate.OrderBy(t => t, StringComparer.Ordinal))
        {
            int type = CobolLexer.DefaultVocabulary is var v
                ? Enumerable.Range(1, ((Antlr4.Runtime.Vocabulary)v).getMaxTokenType()).FirstOrDefault(t => v.GetSymbolicName(t) == token) : 0;
            if (type == 0 || !clauseFirst.Contains(type)) continue;
            string word = CobolWordsDriftTests.ToWord(token);
            if (!reserved.TryGetValue(word, out var flags)) continue;
            for (int i = 1; i < Editions.Length; i++)
            {
                if (!flags[i] || !flags[..i].Contains(false)) continue;   // restored only where §2023:8.9 took it away
                pairs++;
                sawGroupUsage |= word == "GROUP-USAGE";
                foreach (bool permissive in (bool[])[false, true])
                {
                    int n = ValueOperandCount($"01 G VALUE \"AB\" {word} .", EditionInfo.Of(Editions[i], permissive));
                    if (n != 1 && failures.Count < 8)
                        failures.Add($"{word}@{Editions[i]}{(permissive ? " --permissive" : "")}: {n} VALUE operands");
                }
            }
        }
        Assert.True(pairs > 0 && sawGroupUsage, $"the derivation found {pairs} pairs and GROUP-USAGE={sawGroupUsage} — it broke");
        Assert.True(failures.Count == 0,
            $"a VALUE operand list absorbed a clause-opening word (kb/Work PB805; §2023:13.16.3 4) clauses in any order): "
            + string.Join(" | ", failures));
    }

    private static CobolParserCore NewParser(string text, EditionInfo edition)
    {
        var lexer = new CobolLexer(new AntlrInputStream(text));
        lexer.RemoveErrorListeners();
        var parser = new CobolParserCore(new CommonTokenStream(lexer)) { Edition = edition };
        parser.RemoveErrorListeners();
        return parser;
    }

    /// <summary>The number of operands the first VALUE clause of a single data description entry parsed with
    /// (a syntax error after the clause is expected and ignored — only the list's extent is measured).</summary>
    private static int ValueOperandCount(string entry, EditionInfo edition)
    {
        var tree = NewParser(entry, edition).dataDescriptionEntry();
        var value = Descendants(tree).OfType<CobolParserCore.ValueClauseContext>().FirstOrDefault();
        return value is null ? -1 : Descendants(value).OfType<CobolParserCore.ValueClauseOperandContext>().Count();
    }

    private static IEnumerable<IParseTree> Descendants(IParseTree t)
    {
        yield return t;
        for (int i = 0; i < t.ChildCount; i++)
            foreach (var d in Descendants(t.GetChild(i))) yield return d;
    }
}
