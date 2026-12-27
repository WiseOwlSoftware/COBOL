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
/// <para>The fast pass answers one decision without looking ahead: a sign after a term of a sum joins another term to it. The other
/// reading ends the sum before the sign and takes the sign as the start of what follows, an argument written without a comma. The two
/// read the same tokens to the end of the statement, where ANTLR takes the first, so a sum of n terms was read n times over. Where only
/// the other reading is a program, the fast pass fails, and the full-context pass predicts this decision as any other.</para>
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
        if (PredictionMode != PredictionMode.LL)
            return decision == _sumLoop && input.LA(1) is CobolLexer.PLUS or CobolLexer.MINUS ? AnotherTerm : Predict(input, decision, outerContext);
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
                return !strategy.InErrorRecoveryMode(cobol) && AsksWhichStatementGoesOn(input, died) && died.DeadEndConfigs is { Count: > 0 } alive
                    ? alive.Elements.Min(c => c.alt) : base.AdaptivePredict(input, decision, outerContext);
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

    private const int AnotherTerm = 1;     // the loop's alternatives: go round, leave

    /// <summary>The decision of <c>( addOp multiplicativeExpression )*</c>.</summary>
    private readonly int _sumLoop = generated.atn.decisionToState
        .Single(state => state is StarLoopEntryState && state.ruleIndex == CobolParserCore.RULE_additiveExpression).decision;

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
