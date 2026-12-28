// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Atn;
using Antlr4.Runtime.Misc;
using WiseOwl.Cobol.Frontend.Cst;   // ClosedFormats: which rules are the error production

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>Which edges <see cref="ParserGrammarFacts.Closure"/> follows from a state besides the plain epsilon and
/// action edges, which it always follows.</summary>
[Flags]
internal enum ClosureEdges
{
    /// <summary>The epsilon and action edges of the rule the walk starts in, and nothing else.</summary>
    WithinTheRule = 0,

    /// <summary>Enter every rule a state calls, and step over the call when the called rule can match empty (its
    /// FIRST set holds EPSILON): a call that must consume a token ends that path of the closure at the callee's first
    /// token.</summary>
    Calls = 1,

    /// <summary>Follow the semantic and precedence predicate edges (an edge a predicate guards is taken as though the
    /// predicate held).</summary>
    Predicates = 2,
}

/// <summary>An explicit scope terminator (ISO §2023:14.5.3.2): its reserved word, the statement-name it is defined for
/// (Table 12 pairs END-x with x), and the grammar's statement rules that match it.</summary>
internal sealed record ScopeTerminatorInfo(string Word, string StatementName, IReadOnlySet<string> Statements);

/// <summary>The rules that spell a WHEN OTHER phrase (whose first two tokens are WHEN and OTHER), and the rules that call
/// one.</summary>
internal sealed record WhenOtherRuleSets(IReadOnlySet<int> Phrases, IReadOnlySet<int> Callers);

/// <summary>
/// Every fact the parse layer derives from the generated grammar, in one place. The error
/// strategy (<see cref="CobolErrorStrategy"/>, its resimulation walk and its offending position) and the hint catalogue
/// (<see cref="AdmittedKinds"/>) ask structural questions of the one grammar: which tokens begin a statement, which rules
/// end at a separator period, which words are explicit scope terminators, what a statement's format prints after a
/// statement it holds. Each answer is read from the ATN, never from a list somebody remembered, so a rule the grammar
/// gains tomorrow is answered the day it is added.
///
/// <para>Why one type. The ATN is <see cref="CobolParserCore._ATN"/> alone, every fact over the whole grammar is a
/// <see cref="Lazy{T}"/> and every fact per rule or per state a <see cref="PerIndex{T}"/>, the states of a rule are listed one way
/// (<see cref="StatesOf"/>), and every epsilon closure is the one walker <see cref="Closure"/>, whose edge rules are its
/// argument: a change in how a predicate edge, a call or a rule's end is treated is made once.</para>
///
/// <para>Every fact is immutable and a pure function of the grammar, so the facts are process-wide and shared by every
/// parse, as the ATN is. The observation members (<see cref="PeriodTerminatedUnits"/>, <see cref="ScopeTerminatorWords"/>)
/// enumerate a fact for the drift tests that sweep it.</para>
/// </summary>
internal static class ParserGrammarFacts
{
    private static ATN Atn => CobolParserCore._ATN;

    /// <summary>The one suffix that marks a statement's grammar rule (<c>ifStatement</c>, <c>searchAllStatement</c>): a
    /// statement is named from its rule, never from a table.</summary>
    internal const string StatementSuffix = "Statement";

    // ── The two memo idioms ──

    /// <summary>The one memo of a fact per rule or per state: an array indexed by the rule index or state number, each
    /// entry computed on first use. The value is a pure function of the index, so two threads that both compute an entry
    /// publish equal values; the value is written before its flag, and read only after it (release and acquire), so a
    /// reader never sees a half-written entry. An array, because some facts are asked at every loop decision of the parse
    /// (<see cref="ReachesErrorProduction"/>).</summary>
    internal sealed class PerIndex<T>(int count, Func<int, T> compute)
    {
        private readonly T[] _values = new T[count];
        private readonly bool[] _known = new bool[count];

        public T this[int index]
        {
            get
            {
                if (Volatile.Read(ref _known[index])) return _values[index];
                T value = compute(index);
                _values[index] = value;
                Volatile.Write(ref _known[index], true);
                return value;
            }
        }
    }

    private static PerIndex<T> PerRule<T>(Func<int, T> compute) => new(CobolParserCore.ruleNames.Length, compute);

    // ── The reading primitives ──

    private static readonly Lazy<ILookup<int, ATNState>> StatesByRule =
        new(static () => Atn.states.Where(s => s is not null).ToLookup(s => s.ruleIndex));

    /// <summary>The ATN states of <paramref name="rule"/>, the one way they are listed.</summary>
    internal static IEnumerable<ATNState> StatesOf(int rule) => StatesByRule.Value[rule];

    /// <summary>Every call <paramref name="rule"/> makes: the rule transitions of its states.</summary>
    internal static IEnumerable<RuleTransition> CallsIn(int rule) => StatesOf(rule).SelectMany(CallsOf);

    /// <summary>The rule transitions of <paramref name="state"/>, in edge order.</summary>
    internal static IEnumerable<RuleTransition> CallsOf(ATNState state)
    {
        for (int i = 0; i < state.NumberOfTransitions; i++)
            if (state.Transition(i) is RuleTransition call)
                yield return call;
    }

    /// <summary>The edges of <paramref name="state"/> that match a token: neither epsilon nor a NOT set, and labelled.</summary>
    internal static IEnumerable<Transition> TokenEdges(ATNState state)
    {
        for (int i = 0; i < state.NumberOfTransitions; i++)
            if (state.Transition(i) is { IsEpsilon: false, Label: not null } t and not NotSetTransition)
                yield return t;
    }

    /// <summary>FIRST(<paramref name="rule"/>): the tokens the rule may begin with, and EPSILON where it may match empty.
    /// The ATN memoizes it on the rule's start state, so nothing is cached here.</summary>
    internal static IntervalSet FirstOf(int rule) => Atn.NextTokens(Atn.ruleToStartState[rule]);

    /// <summary>The keyword tokens <c>cobolWord</c> offers as names: FIRST(<c>cobolWord</c>) without IDENTIFIER, the
    /// words that are keywords in context and user-defined words elsewhere (generated, <c>scripts/gen-cobol-words.ps1</c>). The
    /// question <c>keywordContinuesHere</c> asks is about them alone.</summary>
    internal static bool IsKeywordNameToken(int tokenType) => KeywordNameTokens.Value.Contains(tokenType);

    /// <summary>The tokens <c>cobolWord</c> offers as names: IDENTIFIER and the keywords of <see cref="IsKeywordNameToken"/>.</summary>
    internal static bool IsNameToken(int tokenType) => tokenType == CobolLexer.IDENTIFIER || IsKeywordNameToken(tokenType);

    /// <summary>The tokens that can begin a procedure-name: FIRST(<c>procedureName</c>), an integer, a user-defined word
    /// or a reservation-gated one, the tokens a paragraph or section header opens with and an operand position takes.
    /// <c>MissingPeriodStream</c> asks it of a token that begins its line in area A.</summary>
    internal static bool IsProcedureNameToken(int tokenType) => ProcedureNameTokens.Value.Contains(tokenType);

    private static readonly Lazy<IntervalSet> ProcedureNameTokens = new(static () => FirstOf(CobolParserCore.RULE_procedureName));

    private static readonly Lazy<IntervalSet> KeywordNameTokens = new(static () =>
    {
        var names = new IntervalSet(FirstOf(CobolParserCore.RULE_cobolWord));
        names.Remove(CobolLexer.IDENTIFIER);
        return names;
    });

    /// <summary>The one EPSILON closure of the grammar: every state reachable from
    /// <paramref name="from"/> over epsilon and action edges, and over the edges <paramref name="edges"/> adds, each state
    /// once, <paramref name="from"/> first. The caller reads what it needs from the states it is given (their token edges,
    /// their calls). <paramref name="enters"/>, when given, says which called rules a call edge enters (a call it refuses is
    /// not stepped over either: the closure of a rule that must consume a token ends there).</summary>
    internal static IEnumerable<ATNState> Closure(ATNState from, ClosureEdges edges, Func<int, bool>? enters = null)
    {
        var visited = new HashSet<int>();
        var work = new Stack<ATNState>();
        work.Push(from);
        while (work.TryPop(out var state))
        {
            if (!visited.Add(state.stateNumber)) continue;
            yield return state;
            if (state is RuleStopState) continue; // its edges return into the follow of every caller of the rule
            for (int i = 0; i < state.NumberOfTransitions; i++)
                switch (state.Transition(i))
                {
                    case RuleTransition call:
                        if ((edges & ClosureEdges.Calls) == 0 || enters?.Invoke(call.target.ruleIndex) == false) break;
                        work.Push(call.target);
                        if (FirstOf(call.target.ruleIndex).Contains(TokenConstants.EPSILON)) work.Push(call.followState);
                        break;
                    case AbstractPredicateTransition when (edges & ClosureEdges.Predicates) == 0:
                        break;
                    case { IsEpsilon: true } epsilon:
                        work.Push(epsilon.target);
                        break;
                }
        }
    }

    /// <summary>Is the edge a NAME slot, the words a user-defined word may be? The deserializer INLINES a rule
    /// that is one set of tokens (ANTLR's <c>ATNDeserializer</c>): <c>cobolWord</c>, which carries no predicate, becomes a
    /// <see cref="SetTransition"/> at each of its call sites, holding <c>IDENTIFIER</c> and the context-sensitive words
    /// (END-METHOD among them). A fact that asks which tokens a rule spells (the terminator words a statement rule writes, the
    /// keywords a rule's format prints) reads a keyword's own edges, not the words its name slots admit as names: a set that
    /// holds <c>IDENTIFIER</c> is a name slot, and no keyword is spelled there.</summary>
    internal static bool IsNameSlot(Transition edge) => edge is SetTransition && edge.Label.Contains(CobolLexer.IDENTIFIER);

    /// <summary>Is the rule one context word that is no TOKEN: a rule whose every IDENTIFIER edge a text predicate opens
    /// (<c>constantByteLengthWord : {wordAhead("BYTE-LENGTH")}? IDENTIFIER</c>), or <c>formatWord</c>, whose callers carry the
    /// predicate? An IDENTIFIER edge anywhere else takes a user-defined word.</summary>
    internal static bool IsContextWordRule(int rule) => ContextWordRules[rule];

    private static readonly PerIndex<bool> ContextWordRules = PerRule<bool>(static rule =>
    {
        if (rule == CobolParserCore.RULE_formatWord) return true;
        bool TakesAWord(ATNState state) => TokenEdges(state).Any(t => t.Label.Contains(CobolLexer.IDENTIFIER));
        return StatesOf(rule).Any(TakesAWord) && !CallsIn(rule).Any()
               && !Closure(Atn.ruleToStartState[rule], ClosureEdges.WithinTheRule).Any(TakesAWord);
    });

    /// <summary>The construct whose general format a word stands in: a statement, an entry of a section or paragraph, or a paragraph
    /// that is one format. §2023:8.10 asks a context-sensitive word's question of "the general format"; a rule above these is a list of
    /// formats.</summary>
    internal static bool IsFormatRule(int rule) => IsStatementRule(rule) || rule is
        CobolParserCore.RULE_programIdParagraph or CobolParserCore.RULE_classIdParagraph or CobolParserCore.RULE_functionIdParagraph
        or CobolParserCore.RULE_optionsParagraph or CobolParserCore.RULE_factoryParagraph or CobolParserCore.RULE_objectParagraph
        or CobolParserCore.RULE_sourceComputerParagraph or CobolParserCore.RULE_objectComputerParagraph or CobolParserCore.RULE_specialNameEntry
        or CobolParserCore.RULE_repositoryEntry or CobolParserCore.RULE_fileControlClauseGroup or CobolParserCore.RULE_ioControlParagraph
        or CobolParserCore.RULE_fileDescriptionEntry or CobolParserCore.RULE_sortMergeDescriptionEntry or CobolParserCore.RULE_communicationDescriptionEntry
        or CobolParserCore.RULE_reportDescriptionEntry or CobolParserCore.RULE_reportGroupEntry or CobolParserCore.RULE_screenDescriptionEntry
        or CobolParserCore.RULE_constantEntry or CobolParserCore.RULE_dataDescriptionEntry;

    /// <summary>The token edges reachable from <paramref name="from"/> over epsilon edges alone, calling no rule.</summary>
    internal static IEnumerable<Transition> FirstTokenEdges(ATNState from)
        => Closure(from, ClosureEdges.Predicates).SelectMany(TokenEdges);

    /// <summary>Every rule <paramref name="rule"/> reaches through its calls, itself included, entering a called rule only
    /// where <paramref name="enters"/> says so.</summary>
    internal static HashSet<int> RulesReachedFrom(int rule, Func<int, bool> enters)
    {
        var reached = new HashSet<int> { rule };
        for (var work = new Stack<int>([rule]); work.TryPop(out int r); )
            foreach (var call in CallsIn(r))
                if (enters(call.target.ruleIndex) && reached.Add(call.target.ruleIndex))
                    work.Push(call.target.ruleIndex);
        return reached;
    }

    // ── Statements ──

    /// <summary>Is the grammar rule a statement's (<c>writeStatement</c>)? The dispatcher <c>statement</c> and
    /// <c>statementBlock</c> are not.</summary>
    internal static bool IsStatementRule(int rule)
        => CobolParserCore.ruleNames[rule].EndsWith(StatementSuffix, StringComparison.Ordinal);

    private static bool IsStatementOrDispatcher(int rule)
        => IsStatementRule(rule) || rule is CobolParserCore.RULE_statement or CobolParserCore.RULE_statementBlock;

    /// <summary>The token types a <c>statement</c> can begin with, the verbs: FIRST(<c>statement</c>)
    /// without EPSILON, so a statement the grammar gains tomorrow is in it.</summary>
    internal static IntervalSet StatementOpeners => StatementOpenerSet.Value;

    private static readonly Lazy<IntervalSet> StatementOpenerSet = new(static () =>
    {
        var openers = new IntervalSet(FirstOf(CobolParserCore.RULE_statement));
        openers.Remove(TokenConstants.EPSILON);
        openers.SetReadonly(true);
        return openers;
    });

    /// <summary>The verbs of the statements that name a procedure in themselves, outside any statement they hold (PERFORM, GO, ALTER, SORT, MERGE, RESUME).</summary>
    internal static IntervalSet ProcedureNamingVerbs => ProcedureNamingVerbSet.Value;

    private static readonly Lazy<IntervalSet> ProcedureNamingVerbSet = new(static () =>
    {
        var verbs = new IntervalSet();
        foreach (var call in CallsIn(CobolParserCore.RULE_statement))
            if (RulesReachedFrom(call.target.ruleIndex, static rule => rule is not (CobolParserCore.RULE_statement or CobolParserCore.RULE_statementBlock)).Contains(CobolParserCore.RULE_procedureName))
                verbs.AddAll(FirstOf(call.target.ruleIndex));
        return verbs;
    });

    /// <summary>FIRST(<c>statementBlock</c>): every token that can begin the grammar's imperative-statement operand.</summary>
    internal static IntervalSet StatementBlockStart => FirstOf(CobolParserCore.RULE_statementBlock);

    /// <summary>The positions just after an imperative block (<c>statementBlock</c>) of the statement of <paramref name="rule"/>:
    /// for each call of <c>statementBlock</c> in the rules the statement reaches (not into statements: a nested
    /// statement's phrases are its own), the ATN state that follows the call and the return states of the calls from the
    /// statement's rule down to the rule holding it, outermost first. Where the statement's format may be followed by a
    /// phrase, one of these is the position it stands at (the ELSE of an IF, the WHEN and WHEN OTHER of an EVALUATE, the
    /// WHEN of a SEARCH, the NOT of a paired conditional phrase).</summary>
    internal static (int Follow, int[] Frames)[] BlockFollows(int rule) => BlockFollowsByRule[rule];

    private static readonly PerIndex<(int Follow, int[] Frames)[]> BlockFollowsByRule = PerRule<(int Follow, int[] Frames)[]>(static rule =>
    {
        var found = new List<(int, int[])>();
        CollectBlockFollows(rule, [], found, [rule]);
        return [.. found];
    });

    /// <summary>Adds to <paramref name="found"/> the state after each call of <c>statementBlock</c> in
    /// <paramref name="rule"/> and in the rules it reaches, with the return states of the calls on the way
    /// (<paramref name="frames"/>); <paramref name="inProgress"/> are the rules of the path, which a recursive grammar
    /// would enter again.</summary>
    private static void CollectBlockFollows(int rule, List<int> frames, List<(int, int[])> found, HashSet<int> inProgress)
    {
        foreach (var call in CallsIn(rule))
        {
            int callee = call.target.ruleIndex;
            if (callee == CobolParserCore.RULE_statementBlock) found.Add((call.followState.stateNumber, [.. frames]));
            else if (callee != CobolParserCore.RULE_statement && ReachesABlock[callee] && inProgress.Add(callee))
            {
                frames.Add(call.followState.stateNumber);
                CollectBlockFollows(callee, frames, found, inProgress);
                frames.RemoveAt(frames.Count - 1);
                inProgress.Remove(callee);
            }
        }
    }

    /// <summary>Does the rule call <c>statementBlock</c>, directly or through the rules it calls (not into statements)?</summary>
    private static readonly PerIndex<bool> ReachesABlock = PerRule(static rule =>
        RulesReachedFrom(rule, callee => callee != CobolParserCore.RULE_statement)
            .Any(r => CallsIn(r).Any(call => call.target.ruleIndex == CobolParserCore.RULE_statementBlock)));

    /// <summary>The tokens a statement's own format prints after a statement it holds: for
    /// every call a rule of the statement's own syntax (the statement's rule and every rule it calls except another
    /// statement, and the dispatcher and block rules that lead to every statement) makes to a nested statement or block,
    /// the tokens that may follow the call there, continued through the end of the rule it stands in into the rule that
    /// called that one, up to the statement's own end. For IF these are ELSE and END-IF, for PERFORM and EVALUATE
    /// their END-x and WHEN, for the conditional phrases the NOT ... phrase and END-x; the tokens of the condition
    /// before the nested statement (<c>=</c>, <c>AND</c>, <c>&gt;</c>) are not. A token in the set is one the
    /// statement can still be waiting for once the statement it holds is complete, so a second ELSE is the IF's; a token
    /// outside it is no enclosing statement's but the complete statement's own.</summary>
    internal static IntervalSet TokensAfterANestedStatement(int statementRule) => AfterNestedStatementTokenSets[statementRule];

    private static readonly PerIndex<IntervalSet> AfterNestedStatementTokenSets = PerRule(static statementRule =>
    {
        // the rules of the statement's own syntax, the calls each makes to a rule of it (the way back up from a rule's
        // end) and the calls to a nested statement or block
        var callsTo = new Dictionary<int, List<RuleTransition>>();
        var nested = new List<RuleTransition>();
        foreach (int rule in RulesReachedFrom(statementRule, callee => !IsStatementOrDispatcher(callee)))
            foreach (var call in CallsIn(rule))
            {
                int callee = call.target.ruleIndex;
                if (IsStatementOrDispatcher(callee)) { nested.Add(call); continue; }
                if (!callsTo.TryGetValue(callee, out var callers)) callsTo[callee] = callers = [];
                callers.Add(call);
            }
        var set = new IntervalSet();
        var visited = new HashSet<ATNState>();
        var tails = new Stack<ATNState>(nested.Select(call => call.followState));
        while (tails.TryPop(out var from))
        {
            if (!visited.Add(from)) continue;
            var next = Atn.NextTokens(from);
            set.AddAll(next);
            // the rule may end here: what follows its caller follows the nested statement too, up to the statement's own end
            if (next.Contains(TokenConstants.EPSILON) && from.ruleIndex != statementRule
                && callsTo.TryGetValue(from.ruleIndex, out var up))
                foreach (var call in up) tails.Push(call.followState);
        }
        set.Remove(TokenConstants.EPSILON);
        set.SetReadonly(true);
        return set;
    });

    // ── The explicit scope terminators ──

    /// <summary>Every explicit scope terminator by its token TYPE, never by the token's text: a lexer word spelled END-x
    /// that some <c>…Statement</c> rule matches in its own body is the terminator of the statements those rules spell
    /// (END-SEARCH → searchStatement and searchAllStatement). END-OF-PAGE, which only a WRITE phrase matches, and a
    /// user-defined word spelled END-… (END-INVOKE is no ISO word) are no terminator, so the
    /// misplaced-terminator hint never names a statement for them.</summary>
    internal static IReadOnlyDictionary<int, ScopeTerminatorInfo> ScopeTerminators => ScopeTerminatorMap.Value;

    private static readonly Lazy<Dictionary<int, ScopeTerminatorInfo>> ScopeTerminatorMap = new(static () =>
    {
        const string prefix = "END-";
        var map = new Dictionary<int, ScopeTerminatorInfo>();
        var statements = new Dictionary<int, HashSet<string>>();
        foreach (var state in Atn.states)
        {
            if (state is null) continue;
            string rule = CobolParserCore.ruleNames[state.ruleIndex];
            if (!rule.EndsWith(StatementSuffix, StringComparison.Ordinal)) continue;
            for (int i = 0; i < state.NumberOfTransitions; i++)
            {
                var t = state.Transition(i);
                if (t is not (AtomTransition or SetTransition) || t is NotSetTransition || t.Label is null || IsNameSlot(t)) continue;
                foreach (int type in t.Label.ToIntegerList())
                {
                    string? word = CobolParserCore.DefaultVocabulary.GetLiteralName(type)?.Trim('\'');
                    if (word is null || !word.StartsWith(prefix, StringComparison.Ordinal)) continue;
                    if (!statements.TryGetValue(type, out var names))
                    {
                        statements[type] = names = new HashSet<string>(StringComparer.Ordinal);
                        map[type] = new(word, word[prefix.Length..], names);
                    }
                    names.Add(rule);
                }
            }
        }
        return map;
    });

    /// <summary>The scope terminator a token of type <paramref name="tokenType"/> is, or null.</summary>
    internal static ScopeTerminatorInfo? ScopeTerminator(int tokenType) => ScopeTerminators.GetValueOrDefault(tokenType);

    /// <summary>Is <paramref name="rule"/> the rule of a statement an explicit scope terminator closes?</summary>
    internal static bool ClosedByATerminator(int rule) => TerminatedStatementRules.Value.Contains(rule);

    /// <summary>The token type of the scope terminator that closes the statement of <paramref name="rule"/>, or null where none does.</summary>
    internal static int? TerminatorOf(int rule) => ClosedByATerminator(rule) ? ScopeTerminators.First(t => t.Value.Statements.Contains(CobolParserCore.ruleNames[rule])).Key : null;

    /// <summary>The rules of the statements an explicit scope terminator closes.</summary>
    internal static IReadOnlyCollection<int> StatementsWithATerminator => TerminatedStatementRules.Value;

    private static readonly Lazy<HashSet<int>> TerminatedStatementRules = new(static () =>
        [.. ScopeTerminators.Values.SelectMany(t => t.Statements).Select(name => Array.IndexOf(CobolParserCore.ruleNames, name))]);

    /// <summary>The rule of a statement an explicit scope terminator closes that a token of type
    /// <paramref name="tokenType"/> begins (EVALUATE: <c>evaluateStatement</c>), or null.</summary>
    internal static int? TerminatedStatementOpenedBy(int tokenType)
        => TerminatedStatementOpeners.Value.TryGetValue(tokenType, out int found) ? found : null;

    private static readonly Lazy<Dictionary<int, int>> TerminatedStatementOpeners = new(static () =>
    {
        var openers = new Dictionary<int, int>();
        foreach (string name in ScopeTerminators.Values.SelectMany(t => t.Statements))
        {
            int rule = Array.IndexOf(CobolParserCore.ruleNames, name);
            foreach (int type in FirstOf(rule).ToIntegerList())
                openers.TryAdd(type, rule);
        }
        return openers;
    });

    /// <summary>Every explicit scope terminator the grammar spells, as its reserved word (<c>END-ADD</c>): the list
    /// the drift test of the recovery sweeps (<c>ParseRecoveryTailTests</c>), read from the same map
    /// the misplaced-terminator hint reads, so a terminator a statement gains tomorrow is swept the day it is added.</summary>
    internal static IReadOnlyList<string> ScopeTerminatorWords()
        => [.. ScopeTerminators.Values.Select(t => t.Word).Order(StringComparer.Ordinal)];

    // ── Units that end at a separator period, and their tails ──

    /// <summary>Does the rule end at a separator period: some path through it takes a DOT as its last token (the
    /// sentence, <c>statement+ DOT</c>; an entry)?</summary>
    internal static bool EndsWithPeriod(int rule) => EndsWithPeriodRules[rule];

    private static readonly PerIndex<bool> EndsWithPeriodRules = PerRule(static rule =>
    {
        var stop = Atn.ruleToStopState[rule];
        return StatesOf(rule).SelectMany(TokenEdges).Any(t => t.Label is { Count: 1 } label && label.Contains(CobolLexer.DOT)
            && Closure(t.target, ClosureEdges.Predicates).Contains(stop));
    });

    /// <summary>The rules of the entries, the headers and the clause lists that show a separator period themselves, without the sentence and what may begin with one or show one after its header.</summary>
    internal static IReadOnlyList<int> RulesOfOnePeriod => s_rulesOfOnePeriod.Value;

    private static readonly Lazy<int[]> s_rulesOfOnePeriod = new(static () => [.. Enumerable.Range(0, CobolParserCore.ruleNames.Length)
        .Where(static rule => StatesOf(rule).SelectMany(TokenEdges).Any(IsAPeriod) && !Atn.NextTokens(Atn.ruleToStartState[rule]).Contains(CobolLexer.CONTINUE)
            && rule is not (CobolParserCore.RULE_paragraphDefinition or CobolParserCore.RULE_sectionDefinition))]);

    private static bool IsAPeriod(Transition edge) => edge.Label is { Count: 1 } label && label.Contains(CobolLexer.DOT);

    /// <summary>Every token that some format shows after a separator period, in the rule that has the period or in one that goes on after it.</summary>
    internal static IntervalSet TokensAfterAPeriod => s_tokensAfterAPeriod.Value;

    private static readonly Lazy<IntervalSet> s_tokensAfterAPeriod = new(static () =>
    {
        var tokens = new IntervalSet();
        var places = new Queue<ATNState>(Enumerable.Range(0, CobolParserCore.ruleNames.Length).SelectMany(StatesOf).SelectMany(TokenEdges).Where(IsAPeriod).Select(edge => edge.target));
        var ended = new HashSet<int>();
        var callers = Enumerable.Range(0, CobolParserCore.ruleNames.Length).SelectMany(CallsIn).ToLookup(call => call.target.ruleIndex);
        while (places.TryDequeue(out var place))
        {
            var next = Atn.NextTokens(place);
            tokens.AddAll(next);
            if (next.Contains(TokenConstants.EPSILON) && ended.Add(place.ruleIndex))
                foreach (var call in callers[place.ruleIndex]) places.Enqueue(call.followState);
        }
        return tokens;
    });

    /// <summary>The words that tell a clause of the entry <paramref name="rule"/>: each begins one clause and stands in no other (PICTURE, COLUMN; not RECORD, which RECORD KEY and ALTERNATE RECORD KEY share).</summary>
    internal static IntervalSet ClauseWords(int rule) => ClauseWordsOfRules[rule];

    private static readonly PerIndex<IntervalSet> ClauseWordsOfRules = PerRule(static rule =>
    {
        // A rule that only lists clauses holds the words of all of them and is none itself.
        int[] clauses = [.. RulesReachedFrom(rule, static _ => true).Where(static r => IsAClause(r) && !CallsIn(r).Any(static call => IsAClause(call.target.ruleIndex)))];
        var words = new IntervalSet();
        foreach (int clause in clauses)
            foreach (int word in FirstOf(clause).ToIntegerList())
                if (clauses.All(other => other == clause || !TokensWithin(other).Contains(word)))
                    words.Add(word);
        words.SetReadonly(true);
        return words;

        static bool IsAClause(int r) => CobolParserCore.ruleNames[r].EndsWith("Clause", StringComparison.Ordinal);
    });

    /// <summary>Every rule that ends at a separator period (<see cref="EndsWithPeriod"/>), by name: the units whose tail a
    /// discarded fault leaves at the period, the list the drift test of the recovery reads
    /// (<c>ParseRecoveryUnitTailTests</c>).</summary>
    internal static IReadOnlyList<string> PeriodTerminatedUnits()
        => [.. Enumerable.Range(0, CobolParserCore.ruleNames.Length).Where(EndsWithPeriod).Select(r => CobolParserCore.ruleNames[r])];

    /// <summary>Every token a unit of rule <paramref name="rule"/> may hold anywhere in it: the labels of the token edges
    /// of the rule and of every rule it calls, transitively. A token outside it cannot be part of the unit's tail.</summary>
    internal static IntervalSet TokensWithin(int rule) => TokensWithinRules[rule];

    private static readonly PerIndex<IntervalSet> TokensWithinRules = PerRule(static rule =>
    {
        var tokens = new IntervalSet();
        foreach (int r in RulesReachedFrom(rule, static _ => true))
            foreach (var t in StatesOf(r).SelectMany(TokenEdges))
                tokens.AddAll(t.Label);
        tokens.SetReadonly(true);
        return tokens;
    });

    /// <summary>The one token type the rule <paramref name="rule"/> begins with, or -1 where it begins with any of
    /// several or may be empty: a data description entry opens with its level-number, a sentence with any verb.</summary>
    internal static int SoleOpener(int rule) => SoleOpeners[rule];

    private static readonly PerIndex<int> SoleOpeners = PerRule(static rule =>
    {
        var first = FirstOf(rule);
        return first.Count == 1 && !first.Contains(TokenConstants.EPSILON) ? first.MinElement : -1;
    });

    // ── The closed formats' error production ──

    /// <summary>Every token a run of the error production's form <paramref name="production"/> may hold: the union of
    /// the FIRST sets of the run pieces the form calls (<c>residueOpening</c>, <c>residueItem</c>, and in
    /// <c>unrecognizedClause</c> <c>residueInteger</c>: words, every literal token but the reserved ones, a sign, the
    /// concatenation's <c>&amp;</c>, the unsigned integer where the form holds it), so a piece or token either form
    /// admits tomorrow is held here too.</summary>
    internal static IntervalSet ResidueRunTokens(int production) => ResidueRunTokenSets[production];

    private static readonly PerIndex<IntervalSet> ResidueRunTokenSets = PerRule(static production =>
    {
        var set = new IntervalSet();
        foreach (var call in CallsIn(production)) set.AddAll(Atn.NextTokens(call.target));
        set.SetReadonly(true);
        return set;
    });

    /// <summary>Per ATN state: does its closure (epsilon edges, every rule call entered, and a call to a rule that can
    /// match empty stepped over) reach a call of the error production (either form) without leaving the state's rule?
    /// It does not pop out of the rule, so it is a pre-filter, not the answer: <c>ClosedFormatResidues.ClosedFormatResidue</c>
    /// decides with the real context. Asked at every Sync of the parse, so memoized per state in an array.</summary>
    internal static bool ReachesErrorProduction(ATNState start) => ReachesErrorProductionByState[start.stateNumber];

    private static readonly PerIndex<bool> ReachesErrorProductionByState = new(Atn.states.Count, static state =>
        Closure(Atn.states[state], ClosureEdges.Calls | ClosureEdges.Predicates)
            .Any(s => CallsOf(s).Any(call => ClosedFormats.IsErrorProduction(call.target.ruleIndex))));

    // ── Headers ──

    /// <summary>The words that open a division, section or paragraph header: the first token of a rule whose next
    /// token, within that rule, is a separator period or the word SECTION or DIVISION (<c>FILE-CONTROL .</c>,
    /// <c>WORKING-STORAGE SECTION</c>, <c>PROCEDURE DIVISION</c>). Such a word where a clause list stands is a header
    /// written out of order (an I-O-CONTROL paragraph before FILE-CONTROL) or after a missing period, a STRUCTURE error,
    /// which the strategy leaves to the generic diagnosis. A clause keyword never qualifies: no clause rule writes a
    /// separator period. A rule that opens with another rule opens with a word of that rule, so no call is entered.</summary>
    internal static IntervalSet HeaderWords => HeaderWordSet.Value;

    private static readonly Lazy<IntervalSet> HeaderWordSet = new(static () =>
    {
        var closers = new IntervalSet(CobolLexer.DOT, CobolLexer.SECTION, CobolLexer.DIVISION);
        var words = new IntervalSet();
        foreach (var ruleStart in Atn.ruleToStartState)
            foreach (var t in FirstTokenEdges(ruleStart))
                if (t is AtomTransition atom && Atn.NextTokens(atom.target).And(closers).Count > 0)
                    words.AddAll(atom.Label);
        words.SetReadonly(true);
        return words;
    });

    // ── Where a WHEN OTHER phrase stands ──

    /// <summary>The rules that spell a WHEN OTHER phrase, and the rules that call one.</summary>
    internal static WhenOtherRuleSets WhenOtherRules => WhenOtherRuleSet.Value;

    private static readonly Lazy<WhenOtherRuleSets> WhenOtherRuleSet = new(static () =>
    {
        var phrases = new HashSet<int>();
        for (int r = 0; r < Atn.ruleToStartState.Length; r++)
            if (FirstTokenEdges(Atn.ruleToStartState[r]).Any(t => t.Label.Contains(CobolLexer.WHEN)
                    && FirstTokenEdges(t.target).Any(o => o.Label.Contains(CobolLexer.OTHER))))
                phrases.Add(r);
        var callers = new HashSet<int>();
        foreach (var state in Atn.states)
            if (state is not null && CallsOf(state).Any(call => phrases.Contains(call.target.ruleIndex)))
                callers.Add(state.ruleIndex);
        return new WhenOtherRuleSets(phrases, callers);
    });

    /// <summary>The tokens that begin a rule that calls a WHEN OTHER rule (EVALUATE, PERFORM).</summary>
    internal static IntervalSet WhenOtherOwnerOpeners => WhenOtherOwnerOpenerSet.Value;

    private static readonly Lazy<IntervalSet> WhenOtherOwnerOpenerSet = new(static () =>
    {
        var openers = new IntervalSet();
        foreach (int caller in WhenOtherRules.Callers) openers.AddAll(FirstOf(caller));
        openers.Remove(TokenConstants.EPSILON);
        openers.SetReadonly(true);
        return openers;
    });

    // ── Words ──

    /// <summary>The §2023:8.3.3.6.2 figurative-word families (ZERO/ZEROS/ZEROES, SPACE/SPACES, HIGH-VALUE/HIGH-VALUES,
    /// LOW-VALUE/LOW-VALUES, QUOTE/QUOTES) each the FIRST set of the grammar rule that writes the family's
    /// interchangeability once. Derived from the ATN, never spelled here.</summary>
    internal static IReadOnlyList<IntervalSet> FigurativeFamilies => FigurativeFamilySets.Value;

    private static readonly Lazy<IntervalSet[]> FigurativeFamilySets = new(static () =>
    [
        .. new[]
        {
            CobolParserCore.RULE_zeroWord, CobolParserCore.RULE_spaceWord, CobolParserCore.RULE_highValueWord,
            CobolParserCore.RULE_lowValueWord, CobolParserCore.RULE_quoteWord,
        }.Select(FirstOf),
    ]);

    /// <summary>Every token a relational operator opens with (FIRST(<c>comparisonOperator</c>): the symbols, <c>IS</c>, <c>NOT</c>,
    /// <c>EQUAL</c>, <c>GREATER</c>, <c>LESS</c>, ISO §2023:8.7.5), the elements an abbreviated relation may begin with beside an
    /// operand. The ATN memoizes it on the rule's start state, so nothing is cached here.</summary>
    internal static IntervalSet RelationalOperators => FirstOf(CobolParserCore.RULE_comparisonOperator);

    /// <summary>The context-sensitive words the <c>cobolWord</c> rule takes as user-defined words besides
    /// <c>IDENTIFIER</c> (ISO §2023:8.10, §2023:8.3.2.1): FIRST(<c>cobolWord</c>) without it. Where a position admits a
    /// user-defined word they are that element, never an alternative of their own.</summary>
    internal static IntervalSet UserWordSpellings => UserWordSpellingSet.Value;

    private static readonly Lazy<IntervalSet> UserWordSpellingSet = new(static () =>
    {
        var set = new IntervalSet();
        set.AddAll(FirstOf(CobolParserCore.RULE_cobolWord));
        set.Remove(CobolLexer.IDENTIFIER);
        set.SetReadonly(true);
        return set;
    });

    /// <summary>The figurative-constant words, each a literal (ISO §2023:8.3.3.1: "A literal is defined by a reserved word
    /// that references a figurative constant or is a character-string …"): FIRST(<c>figurativeConstant</c>) but its ALL
    /// prefix, and ZERO_ARITH, the ZERO the token rewriter marks arithmetic (§2023:8.8.1.1: an arithmetic expression may be
    /// "the figurative constant ZERO (ZEROS, ZEROES)").</summary>
    internal static IntervalSet FigurativeWords => FigurativeWordSet.Value;

    private static readonly Lazy<IntervalSet> FigurativeWordSet = new(static () =>
    {
        var set = new IntervalSet();
        set.AddAll(FirstOf(CobolParserCore.RULE_figurativeConstant));
        set.Remove(CobolLexer.ALL);
        set.Add(CobolParserCore.ZERO_ARITH);
        set.SetReadonly(true);
        return set;
    });

    /// <summary>Every token a figurative constant opens with: <see cref="FigurativeWords"/> and ALL, the required word of
    /// Format 6, <c>ALL literal-1</c> (ISO §2023:8.3.3.6.2).</summary>
    internal static IntervalSet FigurativeStarts => FigurativeStartSet.Value;

    private static readonly Lazy<IntervalSet> FigurativeStartSet = new(static () =>
    {
        var set = new IntervalSet();
        set.AddAll(FigurativeWords);
        set.Add(CobolLexer.ALL);
        set.SetReadonly(true);
        return set;
    });

    /// <summary>Every token that is a whole literal by itself, of any category: FIRST(<c>residueLiteral</c>), which is
    /// every one-token literal but the unsigned integer, and the unsigned integer, together every single-token
    /// alternative of <c>nonNumericLiteral</c> and <c>numericLiteralCore</c> (<c>ClosedFormatDriftTests</c> holds the
    /// equality): the set the parse-error hints ask "is this token a literal?" of. Every token in it has a category
    /// (<see cref="LiteralTokens.CategoryOf"/>, <c>WrittenKindRefusalTests.EveryWholeLiteralToken_HasACategory</c>).</summary>
    internal static IntervalSet WholeLiterals => WholeLiteralSet.Value;

    private static readonly Lazy<IntervalSet> WholeLiteralSet = new(static () =>
    {
        var set = new IntervalSet();
        set.AddAll(FirstOf(CobolParserCore.RULE_residueLiteral));
        set.Add(CobolLexer.INTEGERLIT);
        set.SetReadonly(true);
        return set;
    });

    /// <summary>The words that can only be a data description entry's NAME: the tokens the data-name rule
    /// begins with that no clause of the entry begins with. The error production (<c>unrecognizedDataClause</c>) opens
    /// with any user word, but it is the diagnosis of a clause the format does not print, not a reading of the source, so
    /// its opening words are not clause starts here: a user word after the level-number is the entry's name. A word that
    /// begins a real clause as well (a context word a program may name or use as a clause) says nothing about which
    /// reading the parser took, so it is not here.</summary>
    internal static IntervalSet EntryNameOnlyWords => EntryNameOnlyWordSet.Value;

    private static readonly Lazy<IntervalSet> EntryNameOnlyWordSet = new(static () =>
    {
        var clauseStarts = FirstOf(CobolParserCore.RULE_dataDescriptionBody).Subtract(FirstOf(CobolParserCore.RULE_unrecognizedDataClause));
        var words = FirstOf(CobolParserCore.RULE_dataName).Subtract(clauseStarts);
        words.SetReadonly(true);
        return words;
    });

    // ── Follow ──

    /// <summary>Every call of each rule, with the rule that makes it: the inverse of <see cref="CallsIn"/>.</summary>
    private static readonly Lazy<ILookup<int, (int Caller, RuleTransition Call)>> CallsTo = new(static () =>
        Atn.states.Where(s => s is not null)
            .SelectMany(s => CallsOf(s).Select(call => (Caller: s.ruleIndex, Call: call)))
            .ToLookup(c => c.Call.target.ruleIndex));

    /// <summary>The context-free follow set of <paramref name="rule"/>: every token that may come after a reading of the
    /// rule somewhere in the grammar, through the end of every rule that may end with it, EPSILON removed.</summary>
    internal static IntervalSet FollowSet(int rule) => FollowSets[rule];

    private static readonly PerIndex<IntervalSet> FollowSets = PerRule(static rule =>
    {
        var result = new IntervalSet();
        var seen = new HashSet<int>();
        for (var work = new Stack<int>([rule]); work.TryPop(out int r); )
        {
            if (!seen.Add(r)) continue;
            foreach (var (caller, call) in CallsTo.Value[r])
            {
                var next = Atn.NextTokens(call.followState);
                if (next.Contains(TokenConstants.EPSILON)) work.Push(caller);   // the caller can end here: its own followers follow too
                result.AddAll(next);
            }
        }
        result.Remove(TokenConstants.EPSILON);
        result.SetReadonly(true);
        return result;
    });

    /// <summary>FIRST(<paramref name="rule"/>) over the paths no semantic predicate guards and no user-defined word is read
    /// on: the tokens the rule opens with whatever the token written is. A name rule (<c>cobolWord</c>,
    /// <c>reservedGatedWord</c>) is not entered: the user-defined word a rule may open with (the constant-name of a literal
    /// position, §2023:13.10.3 SR2) is listed by the position as "a user-defined word", never as one more token of the rule's
    /// own family, and the names <c>cobolWord</c> offers carry no predicate guard that this set could leave out.</summary>
    internal static IntervalSet UnguardedFirst(int rule)
    {
        var set = new IntervalSet();
        foreach (var t in Closure(Atn.ruleToStartState[rule], ClosureEdges.Calls,
                     called => called is not (CobolParserCore.RULE_cobolWord or CobolParserCore.RULE_reservedGatedWord)).SelectMany(TokenEdges))
            set.AddAll(t.Label);
        set.SetReadonly(true);
        return set;
    }

    /// <summary>FIRST(<paramref name="rule"/>) as a general format prints it: the words and symbols it may begin with, whatever predicate guards
    /// them, without what an error production begins with (<see cref="Cst.ClosedFormats.IsErrorProduction"/>) and without the places of a name.</summary>
    internal static IntervalSet PrintedFirst(int rule)
    {
        var set = new IntervalSet();
        foreach (var t in Closure(Atn.ruleToStartState[rule], ClosureEdges.Calls | ClosureEdges.Predicates,
                     static called => !Cst.ClosedFormats.IsErrorProduction(called)).SelectMany(TokenEdges))
            if (!t.Label.Contains(CobolLexer.IDENTIFIER)) set.AddAll(t.Label);
        set.SetReadonly(true);
        return set;
    }

    /// <summary>Is <paramref name="tokenType"/> SECTION or DIVISION, the word a section or division header writes after its
    /// first word (<c>LINKAGE SECTION</c>, <c>PROCEDURE DIVISION</c>)?</summary>
    internal static bool ClosesAHeader(int tokenType) => tokenType is CobolLexer.SECTION or CobolLexer.DIVISION;

    /// <summary>The LL(1) follow walk behind <see cref="EditionWordPredicates.keywordContinuesHere"/>: can <paramref name="tokenType"/>
    /// be matched as a TOKEN (not as a name) starting at <paramref name="start"/>, following rule returns through
    /// <paramref name="outer"/> once the local invocation stack empties.</summary>
    internal static bool KeywordFollows(ATN atn, ATNState start,
                                       RuleContext? outer, int tokenType)
    {
        var visited = new HashSet<(int, ReturnFrame?, RuleContext?)>();
        var work = new Stack<(ATNState S, ReturnFrame? Local, RuleContext? Outer)>();
        work.Push((start, null, outer));
        while (work.Count > 0)
        {
            var (s, local, ctx) = work.Pop();
            if (!visited.Add((s.stateNumber, local, ctx))) continue;
            if (s is RuleStopState)
            {
                if (local is not null) work.Push((local.Follow, local.Next, ctx));
                else if (ctx is { invokingState: >= 0 } && atn.states[ctx.invokingState].Transition(0)
                             is RuleTransition back)
                    work.Push((back.followState, null, ctx.Parent));
                continue;
            }
            for (int i = 0; i < s.NumberOfTransitions; i++)
            {
                var t = s.Transition(i);
                switch (t)
                {
                    case RuleTransition rt:
                        if (rt.target.ruleIndex is CobolParserCore.RULE_cobolWord or CobolParserCore.RULE_reservedGatedWord)
                            continue;   // a NAME position: never the keyword reading
                        // ANTLR's own LL1Analyzer guard: a rule already on the local stack is not re-entered
                        // at the same lookahead (an epsilon cycle through a rule would never terminate).
                        bool onStack = false;
                        for (var f = local; f is not null && !onStack; f = f.Next) onStack = f.RuleIndex == rt.target.ruleIndex;
                        if (!onStack) work.Push((rt.target, new ReturnFrame(rt.followState, rt.target.ruleIndex, local), ctx));
                        break;
                    case WildcardTransition or NotSetTransition:
                        break;         // matches "anything": no keyword is named there
                    default:
                        if (t.IsEpsilon) work.Push((t.target, local, ctx));
                        else if (t.Matches(tokenType, TokenConstants.MinUserTokenType, atn.maxTokenType)) return true;
                        break;
                }
            }
        }
        return false;
    }

    /// <summary>One frame of the follow walk's local rule-invocation stack (the rules it descended into itself,
    /// above the parser's live <see cref="RuleContext"/> chain). A reference type so the visited set keys on
    /// frame identity.</summary>
    private sealed record ReturnFrame(ATNState Follow, int RuleIndex, ReturnFrame? Next);
}
