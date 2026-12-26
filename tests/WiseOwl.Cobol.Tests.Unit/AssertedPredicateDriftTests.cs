// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime.Atn;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A PREDICATE THE PARSE ASSERTS IS REPORTED IN COBOL TERMS (<c>CobolErrorStrategy.ReportFailedPredicate</c>). A semantic predicate at
/// the left edge of a decision's alternative steers the prediction and never fails; one that stands after a token of its rule, or at the
/// start of a rule called there, is asserted when the parse arrives at it, and the runtime's own report of a failed one prints the
/// grammar rule and the predicate's source text. The user reads what the position expects (ISO §2023:5.2.1: the elements of a general
/// format are written in its sequence).
/// <para>The asserted predicates are read from the parser's ATN, so one a rule gains is red here until it has a program that shows
/// its report, or is one that holds wherever it is asserted.</para>
/// </summary>
public sealed class AssertedPredicateDriftTests
{
    private const string Head = "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. PB9979U.\n";
    private const string SpecialNames = Head + "       ENVIRONMENT DIVISION.\n       CONFIGURATION SECTION.\n       SPECIAL-NAMES.\n";
    private const string Proc = "       PROCEDURE DIVISION.\n       MAIN-P.\n           STOP RUN.\n";

    /// <summary>The rules whose asserted predicate is <c>keywordContinuesHere</c>, which answers in a loop's decision only and so
    /// refuses nothing at the loop's first item, the one place it is asserted.</summary>
    private static readonly string[] HoldWhereAsserted =
        ["fileCollatingSequenceClause", "occursKeyClause", "repositoryEntry", "valueClause"];

    /// <summary>The rule whose predicate fails, the program, and what the user reads.</summary>
    public static TheoryData<string, string, string> Refused() => new()
    {
        // §2023:14.9.31.2: CONTINUE AFTER MESSAGE RECEIVED.
        { "messagingReceiveStatement", Head + "       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n       01 TG USAGE MESSAGE-TAG.\n       01 B PIC X.\n"
            + "       PROCEDURE DIVISION.\n       MAIN-P.\n           RECEIVE FROM TG GIVING B TG CONTINUE AFTER MESSAGE FOO.\n           STOP RUN.\n",
          "COBOL5506: unexpected 'FOO'. The word 'FOO' is not expected here: expected RECEIVED (ISO §2023:5.2.1)." },
        // §2023:12.3.7.2, dynamic-length-structure-clause: [SIGNED] [SHORT] PREFIXED.
        { "dynamicLengthPrefixedWord", SpecialNames + "           DYNAMIC LENGTH STRUCTURE DS IS SHORT FOO.\n" + Proc,
          "COBOL5506: unexpected 'FOO'. The word 'FOO' is not expected here: expected PREFIXED (ISO §2023:5.2.1)." },
        // §2023:12.3.7.2, symbolic-characters-clause: the FOR phrase is followed by symbolic-character-1, and LOCALE is a reserved word.
        { "symbolicCharactersClause", SpecialNames + "           SYMBOLIC CHARACTERS FOR ALPHANUMERIC\n           LOCALE FR IS \"fr-FR\".\n" + Proc,
          "COBOL5506: unexpected 'LOCALE'. The word 'LOCALE' is not expected here: expected a user-defined word (ISO §2023:5.2.1)." },
        // The same clause: IS is followed by integer-1, which a constant-name may stand for (§2023:13.10.3 SR2).
        { "symbolicCharacterEntry", SpecialNames + "           SYMBOLIC CHARACTERS SC-A IS LOCALE FR IS \"fr-FR\".\n" + Proc,
          "COBOL5506: unexpected 'LOCALE'. The word 'LOCALE' is not expected here: expected a user-defined word or an integer literal (ISO §2023:5.2.1)." },
        // §2023:14.2.2: DECLARATIVES and its period are followed by a section-name.
        { "sectionName", Head + "       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n       01 P USAGE POINTER.\n       PROCEDURE DIVISION.\n       DECLARATIVES.\n"
            + "           FREE P.\n       END DECLARATIVES.\n       M SECTION.\n       MAIN-P.\n           STOP RUN.\n",
          "COBOL5506: unexpected 'FREE'. The word FREE is not expected here: expected a user-defined word or an integer literal (ISO §2023:5.2.1)." },
    };

    [Theory]
    [MemberData(nameof(Refused))]
    public void AFailedPredicate_SaysWhatThePositionExpects(string rule, string source, string expected)
    {
        var errors = Compile(source);
        Assert.True(errors.Count > 0, $"[{rule}] the source is non-conforming and must be rejected");
        Assert.Contains(expected, errors[0].ToString(), StringComparison.Ordinal);
        Assert.All(errors, e => Assert.DoesNotContain("predicate", e.ToString(), StringComparison.Ordinal));
        Assert.All(errors, e => Assert.DoesNotContain(rule, e.ToString(), StringComparison.Ordinal));
    }

    [Fact]
    public void EveryAssertedPredicate_HasAProgramThatShowsItsReport()
    {
        var shown = Refused().Select(row => (string)row[0]);
        Assert.Equal(HoldWhereAsserted.Concat(shown).Order(StringComparer.Ordinal), RulesThatAssertAPredicate());
    }

    /// <summary>The rules with a predicate some path reaches from a token with no decision between: every path back from the predicate's
    /// state over epsilon edges and calls ends at a decision of several alternatives, which evaluates the predicate itself, or at the
    /// token matched before it.</summary>
    private static SortedSet<string> RulesThatAssertAPredicate()
    {
        var atn = CobolParserCore._ATN;
        var into = new Dictionary<int, List<(ATNState From, bool Epsilon)>>();
        void Edge(ATNState from, ATNState to, bool epsilon)
        {
            if (!into.TryGetValue(to.stateNumber, out var edges)) into[to.stateNumber] = edges = [];
            edges.Add((from, epsilon));
        }
        var states = atn.states.Where(s => s is not null).ToList();
        foreach (var state in states)
            for (int i = 0; i < state.NumberOfTransitions; i++)
            {
                var edge = state.Transition(i);
                Edge(state, edge.target, edge.IsEpsilon);
                if (edge is RuleTransition call) Edge(atn.ruleToStopState[call.target.ruleIndex], call.followState, epsilon: true);
            }
        bool FollowsAToken(ATNState predicate)
        {
            var seen = new HashSet<int>();
            var work = new Stack<ATNState>([predicate]);
            while (work.TryPop(out var at))
            {
                if (!seen.Add(at.stateNumber) || at is DecisionState { NumberOfTransitions: > 1 } || !into.TryGetValue(at.stateNumber, out var edges)) continue;
                foreach (var (from, epsilon) in edges)
                    if (epsilon) work.Push(from);
                    else return true;
            }
            return false;
        }
        var rules = new SortedSet<string>(StringComparer.Ordinal);
        foreach (var state in states)
            for (int i = 0; i < state.NumberOfTransitions; i++)
                if (state.Transition(i) is PredicateTransition && FollowsAToken(state)) rules.Add(CobolParserCore.ruleNames[state.ruleIndex]);
        return rules;
    }

    private static IReadOnlyList<Diagnostic> Compile(string source)
    {
        string dir = ScratchDirectory.Create("WiseOwlCobol_PB9979_");
        try
        {
            string src = Path.Combine(dir, "pb9979u.cob");
            File.WriteAllText(src, source);
            var r = CompilerDriver.Compile(new CompilerDriver.Options(
                src, EditionInfo.Of(2023), Path.Combine(dir, "pb9979u.dll"), CheckOnly: true, SourceFormat: InitialReferenceFormat.Fixed), new RoslynBackend());
            return r.Success ? [] : r.Diagnostics.Errors();
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
