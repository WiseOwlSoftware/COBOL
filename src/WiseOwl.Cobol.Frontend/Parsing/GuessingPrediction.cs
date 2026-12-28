// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Atn;
using Antlr4.Runtime.Dfa;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// A prediction whose cost does not grow with the text around a decision. ANTLR's prediction in full context (<see cref="PredictionMode.LL"/>) keeps nothing of what
/// it learned, and where two alternatives match the same tokens it reads on to the token that tells them apart, or to the end of the sentence: a list of n literals
/// or a nest of n statements is then read n times. The prediction without the context (<see cref="PredictionMode.SLL"/>) answers from the shared DFA, and a decision
/// over a whole construct is answered from the next tokens (<see cref="Known"/>). Both are guesses: each answers the first alternative that some text goes on after,
/// so where a guess is not the answer in context, the parse stops at a token the right one takes.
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
        int alternative = Known(input, decision, outerContext) ?? Outlined(input, decision, outerContext) ?? Predict(input, decision, outerContext, PredictionMode.SLL);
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
                NotePassed(input.Get(index), outline.Through, decision, outerContext);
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
    private readonly List<(PredictionStart From, int Through)> _outlines = [];

    private void NotePassed(IToken from, int through, int decision, ParserRuleContext context)
    {
        if (_outlines is [.., var last] && last.Through < from.TokenIndex) _outlines.Clear();
        _outlines.Add((new(atn.GetDecisionState(decision), context, from), through));
    }

    /// <summary>Where <paramref name="fault"/> stands in parentheses that a decision passed over, the first such decision: the prediction that reads the text itself would have
    /// failed at the fault there. Null where it stands in none.</summary>
    public PredictionStart? WouldHaveFailedFrom(IToken fault)
    {
        foreach (var (from, through) in _outlines)
            if (from.At.TokenIndex < fault.TokenIndex && fault.TokenIndex < through) return from;
        return null;
    }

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
        var (decision, index, context, alternative) = _guesses[low];
        int here = input.Index;
        input.Seek(index);
        try { if (Ask(input, decision, context, PredictionMode.LL) == alternative || !_misleading.Add(decision)) return false; }
        catch (NoViableAltException) { return false; }
        finally { input.Seek(here); }
        _settled = null;
        return true;

        bool Passes(Guess guess) => ReadingWalk.Takes(input, atn.GetDecisionState(guess.Decision), guess.Context, guess.Index, fault);
    }

    protected override DFAState GetExistingTargetState(DFAState previousD, int t) => _reached = Alive(base.GetExistingTargetState(previousD, t), previousD);

    protected override DFAState ComputeTargetState(DFA dfa, DFAState previousD, int t) => _reached = Alive(base.ComputeTargetState(dfa, previousD, t), previousD);

    // ── the decisions that need no reading ahead ─────────────────────────────────────────────────────────────────────────────────────────────

    private const int GoRound = 1;     // the alternatives of a loop: go round, leave

    private readonly int _sumLoop = Loop<StarLoopEntryState>(atn, CobolParserCore.RULE_additiveExpression);
    private readonly int _statementLoop = Loop<PlusLoopbackState>(atn, CobolParserCore.RULE_statementBlock);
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
    /// <item>A literal after a value of a CLASS or ALPHABET clause is another value. The other reading takes it, and every literal after it, for an entry that no format of the SPECIAL-NAMES paragraph prints.</item>
    /// <item>A word before another word is another item of a list of words, and an integer before an integer one of a list of integers. The other reading ends the list at any of its
    /// items, and takes the rest for a clause that no format has.</item>
    /// <item>A word before another word or the period, in a run of words that no format of its place takes, is the run's. The other reading ends the run at any of its words.</item>
    /// <item>Subscripts or arguments and a reference modification are told apart by the colon between the parentheses.</item>
    /// <item>Parentheses that hold a relational or a logical operator, outside any subscript or argument, hold a condition and not an operand.</item>
    /// <item>A name or a function with its parentheses is the operand, unless an object construct goes on after them; as an argument it is an arithmetic expression where no boolean operator makes it a
    /// boolean one.</item>
    /// </list></summary>
    private int? Known(ITokenStream input, int decision, ParserRuleContext outerContext)
    {
        if (decision == _sumLoop) return input.LA(1) is CobolLexer.PLUS or CobolLexer.MINUS ? GoRound : null;
        if (decision == _statementLoop) return ParserGrammarFacts.StatementOpeners.Contains(input.LA(1)) ? GoRound : null;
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
        if (!ReferenceEquals(operand, _operands[0])) NotePassed(input.LT(1), group.Close, decision, outerContext);   // a term of an expression is a reference or a call as soon as its parenthesis opens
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
                case CobolLexer.LPAREN or CobolLexer.REF_LPAREN or CobolLexer.FNARG_LPAREN: 
                    if (open.TryPop(out var outer)) open.Push(outer with { Nests = true });
                    open.Push((i, false, false, false));
                    break;
                case CobolLexer.COLON when open.TryPop(out var holder): open.Push(holder with { Colon = true }); break;
                case CobolLexer.RPAREN or CobolLexer.REF_RPAREN or CobolLexer.FNARG_RPAREN when open.TryPop(out var pair):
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

    private static int Loop<T>(ATN atn, int rule) where T : DecisionState => atn.decisionToState.Single(state => state is T && state.ruleIndex == rule).decision;
}

/// <summary>A decision the parse came to: its state in the grammar, the rules open there, and the token the parse stood at.</summary>
internal readonly record struct PredictionStart(ATNState State, ParserRuleContext Context, IToken At);
