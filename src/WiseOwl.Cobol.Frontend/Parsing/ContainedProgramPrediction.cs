// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Atn;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// The parser's prediction, which answers one decision of the full-context pass itself: whether the program that opens here is
/// contained in the program before it. Every other decision, and every decision of the fast pass, is ANTLR's.
/// <para>The grammar decides it by the end markers. §2023:10.7.3 SR1: "An end marker shall be present in every source unit that
/// contains, is contained in, or precedes another source unit." A program that has its end marker belongs to the program still open
/// before it, and one without is a program of its own (<c>nestedProgram</c> requires the marker and <c>programUnit</c> does not, which
/// the end-marker rule then reports). The two readings differ in nothing before that marker, so full-context prediction walks the
/// text to its end to tell them apart, once for each contained program: a compilation group of 200 contained programs and one
/// misspelled word would be read 200 times. Here the end markers of the whole stream are matched with their programs once.</para>
/// </summary>
internal sealed class ContainedProgramPrediction(CobolParserCoreBase parser, ParserATNSimulator generated)
    : ParserATNSimulator(parser, generated.atn, generated.decisionToDFA, generated.getSharedContextCache())
{
    /// <summary>For each program or function of the stream, by the stream index of the first token of its identification division:
    /// whether an end marker ends it. Null until the first question of a stream.</summary>
    private Dictionary<int, bool>? _ended;
    private ITokenStream? _of;

    public override int AdaptivePredict(ITokenStream input, int decision, ParserRuleContext outerContext)
    {
        if (PredictionMode != PredictionMode.LL || !IsTheContainedProgramLoop(atn.GetDecisionState(decision)))
            return base.AdaptivePredict(input, decision, outerContext);
        if (_ended is null || !ReferenceEquals(_of, input)) (_ended, _of) = (EndedPrograms(input), input);
        return _ended.TryGetValue(input.Index, out bool ended) ? ended ? Contained : NotContained
            : base.AdaptivePredict(input, decision, outerContext);
    }

    private const int Contained = 1;       // the loop's alternatives: go round, leave
    private const int NotContained = 2;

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
