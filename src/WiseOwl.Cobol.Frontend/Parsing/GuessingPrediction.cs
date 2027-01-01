// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Atn;
using Antlr4.Runtime.Dfa;
using Antlr4.Runtime.Sharpen;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// A prediction whose cost does not grow with the text around a decision. ANTLR's prediction in full context (<see cref="PredictionMode.LL"/>) keeps nothing of what
/// it learned, and where two alternatives match the same tokens it reads on to the token that tells them apart, or to the end of the sentence: a list of n literals
/// or a nest of n statements is then read n times. The prediction without the context (<see cref="PredictionMode.SLL"/>) answers from the shared DFA, and a decision
/// over a whole construct is answered from the next tokens (<see cref="Known"/>). Both are guesses: each answers the first alternative that some text goes on after,
/// so where a guess is not the answer in context, the parse stops at a token the right one takes. A prediction without the context ends at the second period it reads (<see cref="LastPeriod"/>):
/// the alternatives of an index-name after another differ in nothing up to the end of the data division, and each of n tables would read the tables after it.
/// <para>A parse that stops therefore asks <see cref="WasMisled"/>. One walk over the sentence settles it: where no reading takes the token, the fault is the text's, and
/// the guesses before it stand. Where one does, the decision that led away is predicted in full context from then on (<see cref="_misleading"/>), and the parse is made
/// again; each round adds a decision of the grammar, so there are few.</para>
/// </summary>
internal class GuessingPrediction(Parser parser, ATN atn, DFA[] dfa, PredictionContextCache contexts) : ParserATNSimulator(parser, atn, dfa, contexts)
{
    public override int AdaptivePredict(ITokenStream input, int decision, ParserRuleContext outerContext)
    {
        if (_misleading.Contains(decision)) return Predict(input, decision, outerContext, PredictionMode.LL);
        int index = input.Index;
        _reached = null;
        int alternative = Known(input, decision) ?? Outlined(input, decision, outerContext) ?? Predict(input, decision, outerContext, PredictionMode.SLL);
        if (_reached is { requiresFullContext: false }) return alternative;      // the text told the alternatives apart
        // A fault puts the guesses of its own sentence in question.
        if (_guesses is [.., var last] && last.Index < index && input.LA(-1) == CobolLexer.DOT) _guesses.Clear();
        _guesses.Add(new(decision, index, outerContext, alternative));
        return alternative;
    }

    /// <summary>The alternative the outline of the text ahead tells (<see cref="OutlinedTokens"/>), or null where the text ahead has nothing that is outlined, or where no reading of the outline goes on.
    /// It is a guess however far the outline told the alternatives apart.</summary>
    private int? Outlined(ITokenStream input, int decision, ParserRuleContext outerContext)
    {
        var outline = new OutlinedTokens(input, open => GroupAt(input, open) is { Nests: true } group ? (group.Close, group.HoldsColon) : null);
        int index = input.Index;
        _outline = outline;
        try
        {
            int alternative = Ask(outline, decision, outerContext, PredictionMode.SLL);
            if (outline.Outlined)
            {
                _reached = null;
                NotePassed(index, outline.Through);
            }
            return alternative;
        }
        catch (NoViableAltException)
        {
            input.Seek(index);
            _reached = null;
            return null;
        }
        finally { _outline = null; }
    }

    /// <summary>The outline the prediction under way reads. The prediction ends where no alternative goes on, even where one has ended the decision's rule before.</summary>
    private OutlinedTokens? _outline;

    private DFAState Alive(DFAState target, DFAState previous) =>
        _outline is { } outline && ReferenceEquals(target, ERROR) ? throw new NoViableAltException(parser, outline, outline.LT(1), outline.LT(1), previous.configSet, parser.Context) : target;

    /// <summary>The prediction of one decision in the mode given.</summary>
    protected virtual int Predict(ITokenStream input, int decision, ParserRuleContext outerContext, PredictionMode mode) => Ask(input, decision, outerContext, mode);

    protected int Ask(ITokenStream input, int decision, ParserRuleContext outerContext, PredictionMode mode)
    {
        var was = PredictionMode;
        PredictionMode = mode;
        _periods = 0;
        try { return base.AdaptivePredict(input, decision, outerContext); }
        finally { PredictionMode = was; }
    }

    // ── the answers that a fault puts in question ───────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>An answer given before the text had told the alternatives apart.</summary>
    private readonly record struct Guess(int Decision, int Index, ParserRuleContext Context, int Alternative);

    private readonly List<Guess> _guesses = [];

    /// <summary>The decisions that ANTLR predicts in full context, since a guess of one led a parse away from a reading of the text.</summary>
    private readonly HashSet<int> _misleading = [];

    /// <summary>The token of the last fault that was found to be the text's own.</summary>
    private IToken? _settled;

    /// <summary>The state the prediction under way has come to in its DFA.</summary>
    private DFAState? _reached;

    /// <summary>A parse begins, or a fault is behind it: no guess made so far is asked about again.</summary>
    public void ForgetGuesses()
    {
        _guesses.Clear();
        _outlines.Clear();
    }

    /// <summary>The text each decision was answered over without a look at what stands in its parentheses: from the decision through the last closing parenthesis passed.</summary>
    private readonly List<(int From, int Through)> _outlines = [];

    private void NotePassed(int from, int through)
    {
        if (_outlines is [.., var last] && last.Through < from) _outlines.Clear();
        _outlines.Add((from, through));
    }

    /// <summary>Whether <paramref name="fault"/> stands in parentheses that a decision passed over, so the prediction that reads the text itself would have failed at it.</summary>
    public bool WouldHaveFailedAt(IToken fault) => _outlines.Exists(read => read.From < fault.TokenIndex && fault.TokenIndex < read.Through);

    /// <summary>Did a guess lead the parse to stop at <paramref name="fault"/>, where another reading of the sentence goes on? The decision is then predicted in full
    /// context from now on, and the parse is to be made again. No guess did where the sentence, read in every way from the first guess in it on, takes no such token: the
    /// fault is the text's.
    /// <para>What can be read from a guess on holds what can be read from every later one on, so the last that still leaves a reading past the fault is found by steps
    /// back from the fault, each twice the one before, and then by halving.</para></summary>
    public bool WasMisled(ITokenStream input, IToken fault)
    {
        if (ReferenceEquals(fault, _settled)) return false;
        _settled = fault;
        int sentence = fault.TokenIndex;
        while (sentence > 0 && !(input.Get(sentence - 1) is { Type: CobolLexer.DOT, Channel: TokenConstants.DefaultChannel })) sentence--;
        int low = _guesses.FindIndex(g => g.Index >= sentence), high = _guesses.Count;
        if (low < 0 || !Passes(_guesses[low])) return false;
        for (int back = 1; high - back > low; back *= 2)
        {
            if (Passes(_guesses[high - back]))
            {
                low = high - back;
                break;
            }
            high -= back;
        }
        while (high - low > 1)
        {
            int middle = (low + high) / 2;
            if (Passes(_guesses[middle])) low = middle; else high = middle;
        }
        var (decision, _, _, alternative) = _guesses[low];
        // Where the alternative that was answered takes the fault too, no guess led away: a rule that is certain, such as the owner of a phrase, refuses the token.
        if (PassesFrom(_guesses[low], atn.GetDecisionState(decision).Transition(alternative - 1).target) || !_misleading.Add(decision)) return false;
        _settled = null;
        return true;

        bool Passes(Guess guess) => PassesFrom(guess, atn.GetDecisionState(guess.Decision));
        bool PassesFrom(Guess guess, ATNState start) => ReadingWalk.Takes(parser, input, start, guess.Context, guess.Index, fault);
    }

    protected override DFAState GetExistingTargetState(DFAState previousD, int t) => _reached = AtItsPeriod(Alive(base.GetExistingTargetState(previousD, t), previousD), t);

    protected override DFAState ComputeTargetState(DFA dfa, DFAState previousD, int t) => _reached = AtItsPeriod(Alive(base.ComputeTargetState(dfa, previousD, t), previousD), t);

    /// <summary>How many periods the prediction under way has read.</summary>
    private int _periods;

    /// <summary>The period after which no alternative is told from another by what follows. The first can be that of a header, and the word after it tells what it heads (<c>IDENTIFICATION DIVISION.
    /// CLASS-ID.</c>); two alternatives that are both alive after the second match the same entries or sentences, and would be read on together to the end of their division.</summary>
    private const int LastPeriod = 2;

    /// <summary>The state a prediction without the context has come to with the token <paramref name="type"/> (null where the DFA has none yet), or, where that is its last period and has not told the alternatives apart, one that answers as at a
    /// conflict of ANTLR's: the first of them whose predicates hold, a guess. It is no state of the shared DFA, since another decision's text may come to the same state with its first period.</summary>
    private DFAState AtItsPeriod(DFAState? target, int type)
    {
        if (target is null || type != CobolLexer.DOT || ++_periods < LastPeriod || PredictionMode != PredictionMode.SLL || target.isAcceptState || ReferenceEquals(target, ERROR)) return target!;
        var alternatives = new BitSet();
        int last = 0;
        foreach (var configuration in target.configSet.configs)
        {
            alternatives.Set(configuration.alt);
            last = Math.Max(last, configuration.alt);
        }
        var stop = new DFAState(target.configSet) { isAcceptState = true, requiresFullContext = true, prediction = alternatives.NextSetBit(0) };
        if (target.configSet.hasSemanticContext && GetPredsForAmbigAlts(alternatives, target.configSet, last) is { } predicates)
            stop.predicates = GetPredicatePredictions(alternatives, predicates);
        return stop;
    }

    // ── the decisions that need no reading ahead ─────────────────────────────────────────────────────────────────────────────────────────────

    protected const int GoRound = 1;     // the alternatives of a loop: go round, leave
    protected const int Leave = 2;
    private const int Written = 1;       // the alternatives of an optional part: written, left out

    private readonly int _sumLoop = Loop<StarLoopEntryState>(atn, CobolParserCore.RULE_additiveExpression);
    private readonly int _statementLoop = Loop<PlusLoopbackState>(atn, CobolParserCore.RULE_statementBlock);
    protected readonly int SearchWhenLoop = Loop<PlusLoopbackState>(atn, CobolParserCore.RULE_searchStatement);
    protected readonly int PhraseLoop = Loop<StarLoopEntryState>(atn, CobolParserCore.RULE_conditionalPhrases);
    private readonly Dictionary<int, int> _optionalWords = OptionalWords(atn);
    private readonly int _classLoop = Loop<StarLoopEntryState>(atn, CobolParserCore.RULE_classValueSet);
    private readonly int _alphabetLoop = Loop<StarLoopEntryState>(atn, CobolParserCore.RULE_alphabetDefinition);
    private readonly int _residueLoop = Loop<StarLoopEntryState>(atn, CobolParserCore.RULE_unrecognizedClause);
    private readonly int _dataResidueLoop = Loop<StarLoopEntryState>(atn, CobolParserCore.RULE_unrecognizedDataClause);
    private readonly Dictionary<int, int> _lists = Lists(atn);
    private readonly Dictionary<int, (int List, int Modifier)> _parentheses = Parentheses(atn);
    private readonly Choice _argument = new(atn, CobolParserCore.RULE_functionArgument);
    private readonly Choice _condition = new(atn, CobolParserCore.RULE_primaryCondition);
    private readonly Choice[] _operands =
    [
        new(atn, CobolParserCore.RULE_primaryExpression), new(atn, CobolParserCore.RULE_sendingIdentifier),
        new(atn, CobolParserCore.RULE_receivingIdentifier), new(atn, CobolParserCore.RULE_setReceivingIdentifier),
    ];

    /// <summary>The alternative the next tokens settle, or null where ANTLR decides.
    /// <list type="bullet">
    /// <item>A sign after a term of a sum joins another term to it. The other reading takes it as the start of an argument written without a comma.</item>
    /// <item>A verb after a statement of a block is another statement of that block, as §2023:14.5.3.3 gives a phrase to the innermost statement. The other reading ends the block and the statement around
    /// it before the verb.</item>
    /// <item>A conditional phrase after a statement that has such phrases is that statement's, as §2023:14.5.3.3 gives it to the innermost. <see cref="CobolPrediction"/> asks whether the statement
    /// may take it.</item>
    /// <item>A scope terminator that a statement prints in brackets ends the innermost statement of its verb that is open (§2023:14.5.3.2), an ELSE belongs to the innermost IF without one (§2023:14.9.19.3 SR2a),
    /// and EXCEPTION after RAISING LAST is the optional word of that phrase and no phrase of a statement around it.</item>
    /// <item>A literal after a value of a CLASS or ALPHABET clause is another value. The other reading takes it, and every literal after it, for an entry that no format of the SPECIAL-NAMES paragraph prints.</item>
    /// <item>A word before another word is another item of a list of words, and an integer before an integer one of a list of integers. The other reading ends the list at any of its
    /// items, and takes the rest for a clause that no format has.</item>
    /// <item>A word before another word or the period, in a run of words that no format of its place takes, is the run's. The other reading ends the run at any of its words.</item>
    /// <item>Subscripts or arguments and a reference modification are told apart by the colon between the parentheses.</item>
    /// <item>Parentheses that hold a relational or a logical operator, outside any subscript or argument, hold a condition and not an operand.</item>
    /// <item>A name or a function with its parentheses is the operand, unless an object construct goes on after them; as an argument it is an arithmetic expression where no boolean operator makes it a
    /// boolean one.</item>
    /// </list></summary>
    private int? Known(ITokenStream input, int decision)
    {
        if (decision == _sumLoop) return input.LA(1) is CobolLexer.PLUS or CobolLexer.MINUS ? GoRound : null;
        if (decision == _statementLoop) return ParserGrammarFacts.StatementOpeners.Contains(input.LA(1)) ? GoRound : null;
        if (decision == PhraseLoop) return ConditionalPhrases.KindAhead(input) is not null ? GoRound : null;
        if (_optionalWords.TryGetValue(decision, out int word)) return input.LA(1) == word ? Written : null;
        if (decision == _classLoop || decision == _alphabetLoop) return ParserGrammarFacts.WholeLiterals.Contains(input.LA(1)) ? GoRound : null;
        if (_lists.TryGetValue(decision, out int item)) return input.LA(1) == item && input.LA(2) == item ? GoRound : null;
        if (decision == _residueLoop || decision == _dataResidueLoop)
            return input.LA(1) == CobolLexer.IDENTIFIER && input.LA(2) is (CobolLexer.IDENTIFIER or CobolLexer.DOT) ? GoRound : null;
        if (_parentheses.TryGetValue(decision, out var kinds))
            return input.LA(1) is CobolLexer.REF_LPAREN or CobolLexer.FNARG_LPAREN && GroupAt(input, input.Index) is { } pair ? pair.HoldsColon ? kinds.Modifier : kinds.List : null;
        if (decision == _condition.Decision)
            return input.LA(1) == CobolLexer.LPAREN && GroupAt(input, input.Index) is { HoldsCondition: true } ? _condition.OfToken(CobolLexer.LPAREN) : null;
        Choice? operand = Array.Find(_operands, choice => choice.Decision == decision);
        if (decision != _argument.Decision && operand is null) return null;
        bool function = input.LA(1) == CobolLexer.FUNCTION;
        if (!function && input.LA(1) != CobolLexer.IDENTIFIER || input.LT(function ? 3 : 2) is not { } paren || GroupAt(input, paren.TokenIndex) is not { } group) return null;
        if (decision == _argument.Decision) return BooleanExpressionLookahead.AtExpression(input) ? null : _argument.Of(CobolParserCore.RULE_arithmeticExpression);
        IToken? after;
        while ((after = TokenSpan.NextDefault(input, group.Close)) is not null && GroupAt(input, after.TokenIndex) is { } next) group = next;
        if (after?.Type is CobolLexer.COLONCOLON or CobolLexer.AS or CobolLexer.OF or CobolLexer.IN) return null;
        if (!ReferenceEquals(operand, _operands[0])) NotePassed(input.Index, group.Close);   // a term of an expression is a reference or a call as soon as its parenthesis opens
        return operand!.Find(function ? CobolParserCore.RULE_functionCall : CobolParserCore.RULE_dataReference);
    }

    /// <summary>The parentheses that open at the stream index, or null where no closed pair does.</summary>
    private Group? GroupAt(ITokenStream input, int open)
    {
        if (!ReferenceEquals(_grouped, input) || _groups is null) (_groups, _grouped) = (Groups(input), input);
        return _groups.TryGetValue(open, out var group) ? group : null;
    }

    private Dictionary<int, Group>? _groups;
    private ITokenStream? _grouped;

    /// <summary>A pair of parentheses: the stream index of the closing one, and whether a colon stands between the two outside any inner pair, whether another pair stands between the two, and whether a relational or logical operator does,
    /// in this pair or in a pair of plain parentheses inside it. An operand in parentheses holds no such operator but in an argument or a subscript.</summary>
    private readonly record struct Group(int Close, bool HoldsColon, bool HoldsCondition, bool Nests);

    /// <summary>The pairs of parentheses of the stream by the index of the opening one, each read once. A period ends every pair still open.</summary>
    private static Dictionary<int, Group> Groups(ITokenStream tokens)
    {
        var groups = new Dictionary<int, Group>();
        var open = new Stack<(int At, bool Colon, bool Condition, bool Nests)>();
        for (int i = 0; i < tokens.Size; i++)
            switch (tokens.Get(i).Type)
            {
                case var type when TokenSpan.IsLeftParenthesis(type):
                    if (open.TryPop(out var outer)) open.Push(outer with { Nests = true });
                    open.Push((i, false, false, false));
                    break;
                case CobolLexer.COLON when open.TryPop(out var holder): open.Push(holder with { Colon = true }); break;
                case var type when TokenSpan.IsRightParenthesis(type) && open.TryPop(out var pair):
                    groups[pair.At] = new Group(i, pair.Colon, pair.Condition, pair.Nests);
                    if (pair.Condition && tokens.Get(pair.At).Type == CobolLexer.LPAREN && open.TryPop(out var around)) open.Push(around with { Condition = true });
                    break;
                case int type when IsAConditionsOperator(type) && open.TryPop(out var holder): open.Push(holder with { Condition = true }); break;
                case CobolLexer.DOT: open.Clear(); break;
            }
        return groups;
    }

    private static bool IsAConditionsOperator(int type) =>
        type is CobolLexer.AND or CobolLexer.OR or CobolLexer.NOT || ParserGrammarFacts.RelationalOperators.Contains(type);

    /// <summary>The decision of a rule among its alternatives, with the alternative that begins with the call of a rule or with a token.</summary>
    private sealed class Choice
    {
        private readonly Dictionary<int, int> _byRule = [];
        private readonly Dictionary<int, int> _byToken = [];

        public Choice(ATN atn, int rule)
        {
            var state = atn.decisionToState.Where(s => s.ruleIndex == rule && s is BasicBlockStartState).MaxBy(s => s.NumberOfTransitions)!;
            Decision = state.decision;
            for (int i = 0; i < state.NumberOfTransitions; i++)
            {
                switch (First(state.Transition(i)))
                {
                    case RuleTransition call: _byRule[call.target.ruleIndex] = i + 1; break;
                    case AtomTransition atom: _byToken[atom.token] = i + 1; break;
                }
            }
        }

        public int Decision { get; }

        public int Of(int rule) => _byRule[rule];

        /// <summary>The alternative that begins with the call of <paramref name="rule"/>, or null where the rule has none.</summary>
        public int? Find(int rule) => _byRule.TryGetValue(rule, out int alternative) ? alternative : null;

        public int OfToken(int type) => _byToken[type];
    }

    /// <summary>The loops whose whole item is one word or one integer literal: the token of each. A loop that a predicate guards decides by the predicate.</summary>
    private static Dictionary<int, int> Lists(ATN atn)
    {
        var found = new Dictionary<int, int>();
        foreach (var state in atn.decisionToState.Where(s => s is PlusLoopbackState or StarLoopEntryState))
        {
            if (First(state.Transition(0)) is not RuleTransition item || Loops(item.followState) != state) continue;
            if (item.target.ruleIndex == CobolParserCore.RULE_cobolWord) found[state.decision] = CobolLexer.IDENTIFIER;
            if (item.target.ruleIndex == CobolParserCore.RULE_integerLiteral) found[state.decision] = CobolLexer.INTEGERLIT;
        }
        return found;

        static ATNState? Loops(ATNState after)
        {
            while (after is not (PlusLoopbackState or StarLoopEntryState))
            {
                if (after.NumberOfTransitions != 1 || after.Transition(0) is not EpsilonTransition step) return null;
                after = step.target;
            }
            return after;
        }
    }

    /// <summary>The decisions between a list in parentheses, the subscripts of a data item or the arguments of a function, and a reference modification: the alternative of each. Where the list is
    /// optional, the reference modification stands after it, and leaving the list out is the alternative.</summary>
    private static Dictionary<int, (int List, int Modifier)> Parentheses(ATN atn)
    {
        var found = new Dictionary<int, (int, int)>();
        foreach (var state in atn.decisionToState.Where(s => s is BasicBlockStartState && s.ruleIndex is CobolParserCore.RULE_dataReferenceSuffix or CobolParserCore.RULE_functionCall))
        {
            int list = 0, modifier = 0;
            for (int i = 0; i < state.NumberOfTransitions; i++)
                switch (First(state.Transition(i)))
                {
                    case RuleTransition { target.ruleIndex: CobolParserCore.RULE_subscriptPart }: list = i + 1; break;
                    case AtomTransition atom when atom.Label.Contains(CobolLexer.FNARG_LPAREN): list = i + 1; break;
                    case RuleTransition { target.ruleIndex: CobolParserCore.RULE_refModPart }: modifier = i + 1; break;
                }
            if (list == 0) continue;
            found[state.decision] = (list, modifier != 0 ? modifier : state.NumberOfTransitions);
        }
        return found;
    }

    /// <summary>The first transition from <paramref name="transition"/> on that is no step within its rule.</summary>
    private static Transition First(Transition transition)
    {
        while (transition is EpsilonTransition && transition.target is not BlockEndState) transition = transition.target.Transition(0);
        return transition;
    }

    /// <summary>The decisions whether an optional word or the part that begins with it is written, where a statement around the rule may show the same word after it: the explicit scope terminators, the ELSE
    /// and the EXCEPTION of RAISING LAST, each with its token.</summary>
    private static Dictionary<int, int> OptionalWords(ATN atn)
    {
        var found = new Dictionary<int, int>();
        foreach (var state in atn.decisionToState)
            if (state is BasicBlockStartState { NumberOfTransitions: 2 } && First(state.Transition(0)) is AtomTransition { token: var token } && First(state.Transition(1)) is EpsilonTransition
                && (ParserGrammarFacts.ScopeTerminator(token) is not null || token == CobolLexer.ELSE || token == CobolLexer.EXCEPTION && state.ruleIndex == CobolParserCore.RULE_raisingPhrase))
                found[state.decision] = token;
        return found;
    }

    private static int Loop<T>(ATN atn, int rule) where T : DecisionState => atn.decisionToState.Single(state => state is T && state.ruleIndex == rule).decision;
}
