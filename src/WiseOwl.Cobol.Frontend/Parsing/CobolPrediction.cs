// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Atn;
using Antlr4.Runtime.Dfa;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// The parser's prediction: <see cref="GuessingPrediction"/>, which answers one decision itself, whether the program that opens here is contained in the program before it, and, in a parse that reports its
/// faults, makes any other decision again where the prediction died inside a statement ahead that can be set aside (<see cref="FaultedStatement"/>).
/// <para>The grammar decides the containment by the end markers. §2023:10.7.3 SR1: "An end marker shall be present in every source unit that
/// contains, is contained in, or precedes another source unit." A program that has its end marker belongs to the program still open
/// before it, and one without is a program of its own (<c>nestedProgram</c> requires the marker and <c>programUnit</c> does not, which
/// the end-marker rule then reports). The two readings differ in nothing before that marker, so a prediction would walk the
/// text to its end to tell them apart, once for each contained program. Here the end markers of the whole stream are matched with their programs once.</para>
/// </summary>
internal sealed class CobolPrediction(CobolParserCoreBase cobol, ParserATNSimulator generated)
    : GuessingPrediction(cobol, generated.atn, generated.decisionToDFA, generated.getSharedContextCache())
{
    /// <summary>For each program or function of the stream, by the stream index of the first token of its identification division:
    /// whether an end marker ends it. Null until the first question of a stream.</summary>
    private Dictionary<int, bool>? _ended;
    private ITokenStream? _of;

    /// <summary>Does TIMES follow the word ahead before the next statement, scope terminator or period?</summary>
    private static bool IsACountOfTimes(ITokenStream input)
    {
        for (var at = TokenSpan.NextDefault(input, input.LT(1).TokenIndex); at is { Type: not (TokenConstants.EOF or CobolLexer.DOT) }; at = TokenSpan.NextDefault(input, at.TokenIndex))
        {
            if (at.Type == CobolLexer.TIMES) return true;
            if (ParserGrammarFacts.StatementOpeners.Contains(at.Type) || ParserGrammarFacts.ScopeTerminator(at.Type) is not null) return false;
        }
        return false;
    }

    /// <summary>Do the words ahead, up to the first statement they hold, read as a WHEN phrase of the SEARCH statement?</summary>
    private bool IsAWhenPhraseOfSearch(ITokenStream input)
    {
        var walk = new ReadingWalk(cobol, atn.ruleToStartState[CobolParserCore.RULE_searchWhenClause], ParserRuleContext.EmptyContext, skipsErrorProductions: true);
        for (var at = input.LT(1); at is not null && walk.Over(at.Type); at = TokenSpan.NextDefault(input, at.TokenIndex))
            if (ParserGrammarFacts.StatementOpeners.Contains(at.Type)) return true;
        return false;
    }

    /// <summary>The decisions whether another loop phrase follows the one of a PERFORM.</summary>
    private readonly int[] _loopPhraseLoops = [.. generated.atn.decisionToState.Where(state => state is StarLoopEntryState
        && state.ruleIndex is CobolParserCore.RULE_performInlineHead or CobolParserCore.RULE_performStatement
        && generated.atn.NextTokens(state).Contains(CobolLexer.VARYING)).Select(state => state.decision)];

    /// <summary>The decisions whether another file-name follows in a clause of the I-O-CONTROL paragraph.</summary>
    private readonly int[] _fileNameLoops = [.. generated.atn.decisionToState.Where(state => state is StarLoopEntryState
        && state.ruleIndex is CobolParserCore.RULE_sameClause or CobolParserCore.RULE_multipleFileClause).Select(state => state.decision)];

    /// <summary>The decisions whether the optional last operand of a statement is written: the exit value of STOP RUN and the value of a STATUS phrase.</summary>
    private readonly int[] _optionalValues = [.. generated.atn.decisionToState.Where(state => state is BlockStartState
        && state.ruleIndex is CobolParserCore.RULE_stopStatement or CobolParserCore.RULE_statusPhrase
        && generated.atn.NextTokens(state) is var ahead && ahead.Contains(CobolLexer.INTEGERLIT) && ahead.Contains(TokenConstants.EPSILON)).Select(state => state.decision)];

    /// <summary>The decision between the inline formats of PERFORM and the one that names a procedure.</summary>
    private readonly int _performFormats = ((DecisionState)generated.atn.ruleToStartState[CobolParserCore.RULE_performStatement].Transition(0).target).decision;
    private const int OutOfLine = 2;

    public override int AdaptivePredict(ITokenStream input, int decision, ParserRuleContext outerContext)
    {
        if (IsTheContainedProgramLoop(atn.GetDecisionState(decision)))
        {
            if (_ended is null || !ReferenceEquals(_of, input)) (_ended, _of) = (EndedPrograms(input), input);
            if (_ended.TryGetValue(input.Index, out bool ended)) return ended ? GoRound : Leave;
        }
        // Which statement a conditional phrase belongs to is one rule (§2023:14.5.3.3), and no word after the phrase's own changes it. Predicted, each
        // phrase would be read with every statement around it for its owner, and a nest of n statements 2ⁿ times.
        if (decision == PhraseLoop && cobol.Context is CobolParserCore.ConditionalPhrasesContext phrases && ConditionalPhrases.KindAhead(input) is not null)
            return cobol.EditionWords.conditionalPhraseAssociates(phrases) ? GoRound : Leave;
        // The same rule for a WHEN: read as a WHEN phrase of the SEARCH before it, it is that statement's, whatever WHEN phrases the statements around it lack.
        if (decision == SearchWhenLoop && input.LA(1) == CobolLexer.WHEN && IsAWhenPhraseOfSearch(input)) return GoRound;
        // A name after a file-name of a SAME or MULTIPLE FILE clause is another file-name of the list, unless it is the word that begins the next clause. The other reading takes it, and every name after
        // it, for a clause that no format prints, so each file-name would be read with the rest of the list.
        if (Array.IndexOf(_fileNameLoops, decision) >= 0 && input.LA(1) == CobolLexer.IDENTIFIER && !cobol.EditionWords.keywordContinuesHere()) return GoRound;
        // A paragraph or a section named as the word after PERFORM settles the format (InlinePerformReading). The two formats differ only at the END-PERFORM.
        if (decision == _performFormats && input.LA(1) == CobolLexer.PERFORM && input.LT(2) is { } name && CobolLexerWordSet.IsReservationGated(name.Type)
            && cobol.Declared.NamesAProcedure(name.Text)) return OutOfLine;
        // A second loop phrase is refused by name (COBOL2117). A word that no TIMES follows begins none: it stands where a statement is due.
        if (Array.IndexOf(_loopPhraseLoops, decision) >= 0 && input.LA(1) == CobolLexer.IDENTIFIER && !IsACountOfTimes(input)) return Leave;
        // A header after a statement whose period is forgotten is no operand of it. Answered as a predicate of the grammar the refusal would be a prediction with no alternative,
        // and the fault would be reported inside the statement, not as the period that is missing after it.
        if (Array.IndexOf(_optionalValues, decision) >= 0 && cobol.ProcedureNames.HeaderWithoutItsPeriodHere()) return atn.GetDecisionState(decision).NumberOfTransitions;
        return base.AdaptivePredict(input, decision, outerContext);
    }

    /// <summary>ANTLR's prediction, made again each time the error strategy sets aside the statement it died inside
    /// (<see cref="FaultedStatement"/>), and then for ANTLR's own answer.
    /// <para>A prediction that dies after some alternative has ended the decision's rule answers that alternative, and ANTLR raises no
    /// error: the statements around a fault would be ended before it with nothing said. So the death itself is raised here
    /// (<see cref="Lives"/>), and the answer is asked for only where no statement is set aside.</para></summary>
    protected override int Predict(ITokenStream input, int decision, ParserRuleContext outerContext, PredictionMode mode)
    {
        if (cobol.ErrorHandler is not CobolErrorStrategy strategy) return Ask(input, decision, outerContext, mode);
        while (true)
        {
            _watched = (input, input.LT(1), outerContext);
            try { return Ask(input, decision, outerContext, mode); }
            catch (NoViableAltException died)
            {
                _watched = null;
                if (strategy.SetsAsideTheStatementOf(cobol, died)) continue;
                return !strategy.InErrorRecoveryMode(cobol) && AsksWhichStatementGoesOn(input, died) && died.DeadEndConfigs is { Count: > 0 } alive
                    ? alive.Elements.Min(c => c.alt) : Ask(input, decision, outerContext, mode);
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
