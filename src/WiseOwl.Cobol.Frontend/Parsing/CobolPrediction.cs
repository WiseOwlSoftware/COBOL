// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Atn;
using Antlr4.Runtime.Dfa;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// The parser's prediction. The fast pass is ANTLR's. In the full-context pass it answers one decision itself, whether the program that
/// opens here is contained in the program before it, and makes any other decision again where the prediction died inside a statement
/// ahead that can be set aside (<see cref="FaultedStatement"/>).
/// <para>The grammar decides the containment by the end markers. §2023:10.7.3 SR1: "An end marker shall be present in every source unit that
/// contains, is contained in, or precedes another source unit." A program that has its end marker belongs to the program still open
/// before it, and one without is a program of its own (<c>nestedProgram</c> requires the marker and <c>programUnit</c> does not, which
/// the end-marker rule then reports). The two readings differ in nothing before that marker, so full-context prediction walks the
/// text to its end to tell them apart, once for each contained program: a compilation group of 200 contained programs and one
/// misspelled word would be read 200 times. Here the end markers of the whole stream are matched with their programs once.</para>
/// <para>The fast pass answers some decisions without reading ahead (<see cref="Known"/>). ANTLR reads on while two alternatives match the same tokens, and in these the tokens they share are a
/// whole construct that holds others like itself, so a nest would be read once for each of its levels. Where only the reading not taken is a program, the fast pass fails, and the full-context pass
/// predicts the decision as any other.</para>
/// </summary>
internal sealed class CobolPrediction(CobolParserCoreBase cobol, ParserATNSimulator generated)
    : ParserATNSimulator(cobol, generated.atn, generated.decisionToDFA, generated.getSharedContextCache())
{
    /// <summary>For each program or function of the stream, by the stream index of the first token of its identification division:
    /// whether an end marker ends it. Null until the first question of a stream.</summary>
    private Dictionary<int, bool>? _ended;
    private ITokenStream? _of;

    public override int AdaptivePredict(ITokenStream input, int decision, ParserRuleContext outerContext)
    {
        if (PredictionMode != PredictionMode.LL) return Known(input, decision) ?? Predict(input, decision, outerContext);
        if (IsTheInnermosts(input, decision)) return GoRound;
        if (!IsTheContainedProgramLoop(atn.GetDecisionState(decision))) return Predict(input, decision, outerContext);
        if (_ended is null || !ReferenceEquals(_of, input)) (_ended, _of) = (EndedPrograms(input), input);
        return _ended.TryGetValue(input.Index, out bool ended) ? ended ? Contained : NotContained
            : Predict(input, decision, outerContext);
    }

    /// <summary>ANTLR's prediction, made again each time the error strategy sets aside the statement it died inside
    /// (<see cref="FaultedStatement"/>), and then for ANTLR's own answer.
    /// <para>A prediction that dies after some alternative has ended the decision's rule answers that alternative, and ANTLR raises no
    /// error: the statements around a fault would be ended before it with nothing said. So the death itself is raised here
    /// (<see cref="Lives"/>), and the answer is asked for only where no statement is set aside.</para></summary>
    private int Predict(ITokenStream input, int decision, ParserRuleContext outerContext)
    {
        if (PredictionMode != PredictionMode.LL || cobol.ErrorHandler is not CobolErrorStrategy strategy)
            return base.AdaptivePredict(input, decision, outerContext);
        while (true)
        {
            _watched = (input, input.LT(1), outerContext);
            try { return base.AdaptivePredict(input, decision, outerContext); }
            catch (NoViableAltException died)
            {
                _watched = null;
                if (strategy.SetsAsideTheStatementOf(cobol, died)) continue;
                if (strategy.InErrorRecoveryMode(cobol) || !AsksWhichStatementGoesOn(input, died) || died.DeadEndConfigs is not { Count: > 0 } alive)
                    return base.AdaptivePredict(input, decision, outerContext);
                int first = alive.Elements.Min(c => c.alt);
                if (first == GoRound && (decision == _statementLoop || decision == _phraseLoop || _closings.ContainsKey(decision)))
                    _faulted = (input, cobol.Repairs, input.Index, LastVerbBefore(input, died.OffendingToken));
                return first;
            }
            finally { _watched = null; }
        }
    }

    /// <summary>The prediction whose death is raised where it happens: its text, its first token and its context.</summary>
    private (ITokenStream Input, IToken Start, ParserRuleContext Outer)? _watched;

    /// <summary>Raises the death of the watched prediction where the token ahead leads nowhere (<paramref name="lives"/> false) from
    /// <paramref name="configs"/>. ANTLR restores the position of the text.</summary>
    private void Lives(bool lives, ATNConfigSet configs)
    {
        if (!lives && _watched is { } at) throw new NoViableAltException(cobol, at.Input, at.Start, at.Input.LT(1), configs, at.Outer);
    }

    protected override DFAState GetExistingTargetState(DFAState previousD, int t)
    {
        var target = base.GetExistingTargetState(previousD, t);
        Lives(!ReferenceEquals(target, ERROR), previousD.configSet);
        return target;
    }

    protected override DFAState ComputeTargetState(DFA dfa, DFAState previousD, int t)
    {
        var target = base.ComputeTargetState(dfa, previousD, t);
        Lives(!ReferenceEquals(target, ERROR), previousD.configSet);
        return target;
    }

    protected override ATNConfigSet ComputeReachSet(ATNConfigSet closure, int t, bool fullCtx)
    {
        var reach = base.ComputeReachSet(closure, t, fullCtx);
        Lives(reach is not null || !fullCtx, closure);
        return reach!;
    }

    // ── the decisions that need no reading ahead ─────────────────────────────────────────────────────────────────────────────────────────────

    private const int GoRound = 1;     // the alternatives of a loop: go round, leave

    private readonly int _sumLoop = Loop<StarLoopEntryState>(generated.atn, CobolParserCore.RULE_additiveExpression);
    private readonly int _statementLoop = Loop<PlusLoopbackState>(generated.atn, CobolParserCore.RULE_statementBlock);
    private readonly int _phraseLoop = Loop<StarLoopEntryState>(generated.atn, CobolParserCore.RULE_conditionalPhrases);
    private readonly Dictionary<int, int> _closings = Closings(generated.atn);
    private readonly Dictionary<int, (int List, int Modifier)> _parentheses = Parentheses(generated.atn);
    private readonly Choice _argument = new(generated.atn, CobolParserCore.RULE_functionArgument);
    private readonly Choice _condition = new(generated.atn, CobolParserCore.RULE_primaryCondition);
    private readonly Choice _primary = new(generated.atn, CobolParserCore.RULE_primaryExpression);

    /// <summary>The alternative the next tokens settle, or null where ANTLR decides.
    /// <list type="bullet">
    /// <item>A sign after a term of a sum joins another term to it. The other reading takes it as the start of an argument written without a comma.</item>
    /// <item>A verb after a statement of a block is another statement of that block, as §2023:14.5.3.3 gives a phrase to the innermost statement. The other reading ends the block and the statement around
    /// it before the verb.</item>
    /// <item>Subscripts or arguments and a reference modification are told apart by the colon between the parentheses.</item>
    /// <item>Parentheses that hold a relational or a logical operator, outside any subscript or argument, hold a condition and not an operand.</item>
    /// <item>A name or a function with its parentheses is the operand, unless an object construct goes on after them; as an argument it is an arithmetic expression where no boolean operator makes it a
    /// boolean one.</item>
    /// </list></summary>
    private int? Known(ITokenStream input, int decision)
    {
        if (decision == _sumLoop) return input.LA(1) is CobolLexer.PLUS or CobolLexer.MINUS ? GoRound : null;
        if (decision == _statementLoop) return ParserGrammarFacts.StatementOpeners.Contains(input.LA(1)) ? GoRound : null;
        if (_parentheses.TryGetValue(decision, out var kinds))
            return input.LA(1) is CobolLexer.REF_LPAREN or CobolLexer.FNARG_LPAREN && GroupAt(input, input.Index) is { } pair ? pair.HoldsColon ? kinds.Modifier : kinds.List : null;
        if (decision == _condition.Decision)
            return input.LA(1) == CobolLexer.LPAREN && GroupAt(input, input.Index) is { HoldsCondition: true } ? _condition.OfToken(CobolLexer.LPAREN) : null;
        if (decision != _argument.Decision && decision != _primary.Decision) return null;
        bool function = input.LA(1) == CobolLexer.FUNCTION;
        if (!function && input.LA(1) != CobolLexer.IDENTIFIER || input.LT(function ? 3 : 2) is not { } paren || GroupAt(input, paren.TokenIndex) is not { } group) return null;
        if (decision == _argument.Decision) return cobol.Lookahead.boolExprAhead() ? null : _argument.Of(CobolParserCore.RULE_arithmeticExpression);
        IToken? after;
        while ((after = TokenSpan.NextDefault(input, group.Close)) is not null && GroupAt(input, after.TokenIndex) is { } next) group = next;
        return after?.Type is CobolLexer.COLONCOLON or CobolLexer.AS or CobolLexer.OF or CobolLexer.IN ? null
            : _primary.Of(function ? CobolParserCore.RULE_functionCall : CobolParserCore.RULE_dataReference);
    }

    /// <summary>Is the next statement, conditional phrase, ELSE or scope terminator the innermost open statement's? It is where the sentence can be read to its period: a block or a statement that may end before the word may also
    /// end after what the word begins, so the innermost reading takes every text that another one takes, and it is the first alternative.</summary>
    private bool IsTheInnermosts(ITokenStream input, int decision)
    {
        if (decision == _statementLoop) return ParserGrammarFacts.StatementOpeners.Contains(input.LA(1)) && (LeadsToTheSameFault(input) || RestOfTheSentenceReads(input));
        if (_closings.TryGetValue(decision, out int closing)) return input.LA(1) == closing && (LeadsToTheSameFault(input) || RestOfTheSentenceReads(input));
        if (decision != _phraseLoop || ConditionalPhrases.KindAhead(input) is null) return false;
        if (cobol.Context is CobolParserCore.ConditionalPhrasesContext phrases && cobol.EditionWords.conditionalPhraseAssociates(phrases)) return LeadsToTheSameFault(input) || RestOfTheSentenceReads(input);
        (_sentence, _faulted) = (default, default);   // the walk evaluates no predicate, and may have given the phrase to this statement
        return false;
    }

    /// <summary>Can the tokens from here to the period that ends the sentence be read in the parser's context? One walk answers for the decisions up to that period, until the parse meets a fault or reads
    /// a word otherwise than it is written.</summary>
    private bool RestOfTheSentenceReads(ITokenStream input)
    {
        int here = input.Index;
        if (ReferenceEquals(_sentence.Of, input) && _sentence.Repairs == cobol.Repairs && here >= _sentence.From && here <= _sentence.End) return _sentence.Reads;
        var end = input.LT(1);
        while (end is { Type: not (CobolLexer.DOT or TokenConstants.EOF) }) end = TokenSpan.NextDefault(input, end.TokenIndex);
        bool reads = end?.Type == CobolLexer.DOT && ResimulationWalk.To(cobol, end) is { } walk && walk.Takes(CobolLexer.DOT);
        _sentence = (input, cobol.Repairs, here, end?.TokenIndex ?? here, reads);
        return reads;
    }

    private (ITokenStream? Of, int Repairs, int From, int End, bool Reads) _sentence;

    /// <summary>The decisions between the one that died at a fault and the statement that holds the fault, which is not set aside: each would read to the same fault and take the first alternative alive
    /// there (<see cref="AsksWhichStatementGoesOn"/>).</summary>
    private bool LeadsToTheSameFault(ITokenStream input) =>
        ReferenceEquals(_faulted.Of, input) && _faulted.Repairs == cobol.Repairs && input.Index >= _faulted.From && input.Index < _faulted.Verb && !cobol.ErrorHandler.InErrorRecoveryMode(cobol);

    private (ITokenStream? Of, int Repairs, int From, int Verb) _faulted;

    private static int LastVerbBefore(ITokenStream input, IToken fault)
    {
        int at = fault.TokenIndex - 1;
        while (at >= 0 && input.Get(at) is var token && (token.Channel != TokenConstants.DefaultChannel || !ParserGrammarFacts.StatementOpeners.Contains(token.Type))) at--;
        return at;
    }

    /// <summary>The parentheses that open at the stream index, or null where no closed pair does.</summary>
    private Group? GroupAt(ITokenStream input, int open)
    {
        if (!ReferenceEquals(_grouped, input) || _groups is null) (_groups, _grouped) = (Groups(input), input);
        return _groups.TryGetValue(open, out var group) ? group : null;
    }

    private Dictionary<int, Group>? _groups;
    private ITokenStream? _grouped;

    /// <summary>A pair of parentheses: the stream index of the closing one, and whether a colon stands between the two outside any inner pair, and whether a relational or logical operator does,
    /// in this pair or in a pair of plain parentheses inside it. An operand in parentheses holds no such operator but in an argument or a subscript.</summary>
    private readonly record struct Group(int Close, bool HoldsColon, bool HoldsCondition);

    /// <summary>The pairs of parentheses of the stream by the index of the opening one, each read once. A period ends every pair still open.</summary>
    private static Dictionary<int, Group> Groups(ITokenStream tokens)
    {
        var groups = new Dictionary<int, Group>();
        var open = new Stack<(int At, bool Colon, bool Condition)>();
        for (int i = 0; i < tokens.Size; i++)
            switch (tokens.Get(i).Type)
            {
                case CobolLexer.LPAREN or CobolLexer.REF_LPAREN or CobolLexer.FNARG_LPAREN: open.Push((i, false, false)); break;
                case CobolLexer.COLON when open.TryPop(out var holder): open.Push(holder with { Colon = true }); break;
                case CobolLexer.RPAREN or CobolLexer.REF_RPAREN or CobolLexer.FNARG_RPAREN when open.TryPop(out var pair):
                    groups[pair.At] = new Group(i, pair.Colon, pair.Condition);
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

        public int OfToken(int type) => _byToken[type];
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

    /// <summary>The decisions whether a statement that may end here is written on with its ELSE phrase or its scope terminator, by the word.</summary>
    private static Dictionary<int, int> Closings(ATN atn)
    {
        var found = new Dictionary<int, int>();
        foreach (var state in atn.decisionToState.Where(s => s is BasicBlockStartState { NumberOfTransitions: 2 } && ParserGrammarFacts.ClosedByATerminator(s.ruleIndex)))
            if (First(state.Transition(0)) is AtomTransition { token: var word } && First(state.Transition(1)) is EpsilonTransition
                && (word == CobolLexer.ELSE || ParserGrammarFacts.ScopeTerminator(word) is not null))
                found[state.decision] = word;
        return found;
    }

    /// <summary>The first transition from <paramref name="transition"/> on that is no step within its rule.</summary>
    private static Transition First(Transition transition)
    {
        while (transition is EpsilonTransition && transition.target is not BlockEndState) transition = transition.target.Transition(0);
        return transition;
    }

    private static int Loop<T>(ATN atn, int rule) where T : DecisionState => atn.decisionToState.Single(state => state is T && state.ruleIndex == rule).decision;

    private const int Contained = 1;       // the loop's alternatives: go round, leave
    private const int NotContained = 2;

    /// <summary>Did the prediction die beyond the start of a statement that the rule deciding is not the rule of, or does it decide on a
    /// phrase word that the open statement prints after a statement it holds? The decision (whether a list has another statement, whether
    /// the ELSE, the WHEN or the phrase is this statement's) is then one the fault says nothing of, and it takes the first alternative
    /// alive when the prediction died, the one ANTLR takes where a program without a fault leaves several: a statement or a phrase
    /// belongs to the innermost statement that may take it. The parse goes on and meets the fault where it stands, with the statements
    /// around it open.</summary>
    private bool AsksWhichStatementGoesOn(ITokenStream input, NoViableAltException died)
    {
        if (ParserGrammarFacts.IsStatementRule(cobol.Context.RuleIndex)
            && ParserGrammarFacts.TokensAfterANestedStatement(cobol.Context.RuleIndex).Contains(died.StartToken.Type)) return true;
        for (var at = died.StartToken; at is not null && at.TokenIndex < died.OffendingToken.TokenIndex; at = TokenSpan.NextDefault(input, at.TokenIndex))
            if (at.Type == CobolLexer.DOT) return false;
            else if (ParserGrammarFacts.StatementOpeners.Contains(at.Type) && !FaultedStatement.IsTheParsersOwn(cobol, at)) return true;
        return false;
    }

    /// <summary>The decision of <c>nestedProgram*</c>, in a program and in a contained one.</summary>
    private static bool IsTheContainedProgramLoop(DecisionState state) =>
        state is StarLoopEntryState && state.ruleIndex is CobolParserCore.RULE_programUnit or CobolParserCore.RULE_nestedProgram;

    /// <summary>The end markers matched with the programs of the stream: a marker ends the latest program not yet ended. A class or an
    /// interface stands in no program, so the programs open before one have no marker.</summary>
    private static Dictionary<int, bool> EndedPrograms(ITokenStream tokens)
    {
        var ended = new Dictionary<int, bool>();
        var open = new Stack<int>();
        int[] last = [-1, -1, -1];   // the stream indexes of the three default-channel tokens before this one, the latest first
        for (int i = 0; i < tokens.Size; i++)
        {
            var token = tokens.Get(i);
            if (token.Channel != TokenConstants.DefaultChannel) continue;
            switch (token.Type)
            {
                case CobolLexer.PROGRAM_ID or CobolLexer.FUNCTION_ID:
                    int first = Is(0, CobolLexer.DOT) && Is(1, CobolLexer.DIVISION) && Is(2, CobolLexer.IDENTIFICATION) ? last[2] : i;
                    ended[first] = false;
                    open.Push(first);
                    break;
                case CobolLexer.CLASS_ID or CobolLexer.INTERFACE_ID:
                    open.Clear();
                    break;
                case CobolLexer.PROGRAM or CobolLexer.FUNCTION when Is(0, CobolLexer.END) && open.TryPop(out int program):
                    ended[program] = true;
                    break;
            }
            (last[2], last[1], last[0]) = (last[1], last[0], i);
        }
        return ended;

        bool Is(int back, int type) => last[back] >= 0 && tokens.Get(last[back]).Type == type;
    }
}
