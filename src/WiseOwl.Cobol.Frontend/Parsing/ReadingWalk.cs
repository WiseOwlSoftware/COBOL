// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Atn;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// Whether some reading of the text takes a token: every reading is followed at once from one place on, each with its whole stack, and every predicate is taken for true.
/// <para>It answers what ANTLR's full-context simulation answers (<see cref="ResimulationWalk"/>), for texts of thousands of tokens, at a cost per token that hardly grows
/// with the nest. What a state reaches without leaving its rule does not depend on the stack, so it is found once for each state (<see cref="Reached"/>). The stacks are one
/// graph: a rule called at a token is one <see cref="Frame"/>, whichever readings make the call there, over the frames of all of them.</para>
/// </summary>
internal sealed class ReadingWalk
{
    /// <summary>A rule entered: the state gone on with when it ends, and the frames that may be the next below; null stands for the end of the outermost rule.</summary>
    private sealed record Frame(ATNState Return, HashSet<Frame?> Below)
    {
        public bool Equals(Frame? other) => ReferenceEquals(this, other);

        public override int GetHashCode() => System.Runtime.CompilerServices.RuntimeHelpers.GetHashCode(this);
    }

    /// <summary>What is reached with one more rule entered: the states with a token to match, and the rules entered from here.</summary>
    /// <param name="Call">Where the rule is entered; null where none is.</param>
    private sealed record Entered(RuleTransition? Call)
    {
        public List<ATNState> Matching { get; } = [];
        public List<Entered> Rules { get; } = [];
    }

    /// <summary>What one state reaches before a token is matched, and whether its rule may end there.</summary>
    private sealed record Reached(Entered Within, bool Ends);

    private static readonly ParserGrammarFacts.PerIndex<Reached> s_reached = new(CobolParserCore._ATN.states.Count, i => Reach(CobolParserCore._ATN.states[i]));

    /// <summary>The states with a token to match that the readings stand at, each with its stacks.</summary>
    private Dictionary<ATNState, HashSet<Frame?>> _standing = [];

    /// <summary>A walk from <paramref name="start"/> in <paramref name="context"/>.</summary>
    public ReadingWalk(ATNState start, RuleContext context) => Close(new([(start, Around(context))]));

    /// <summary>The stack of the rules open around <paramref name="context"/>, its own first.</summary>
    private static HashSet<Frame?> Around(RuleContext context)
    {
        var calls = new List<ATNState>();
        for (var c = context; c is { invokingState: >= 0 }; c = c.Parent) calls.Add(((RuleTransition)CobolParserCore._ATN.states[c.invokingState].Transition(0)).followState);
        HashSet<Frame?> around = [null];
        for (int i = calls.Count - 1; i >= 0; i--) around = [new Frame(calls[i], around)];
        return around;
    }

    /// <summary>Does some reading from <paramref name="start"/> in <paramref name="context"/>, at the token of index <paramref name="first"/>, take <paramref name="token"/>?</summary>
    public static bool Takes(ITokenStream text, ATNState start, RuleContext context, int first, IToken token)
    {
        var walk = new ReadingWalk(start, context);
        for (var at = text.Get(first); at is not null && at.TokenIndex < token.TokenIndex; at = TokenSpan.NextDefault(text, at.TokenIndex))
            if (!walk.Over(at.Type)) return false;
        return walk._standing.Keys.Any(state => Targets(state, token.Type).Any());
    }

    /// <summary>The states <paramref name="state"/> leads to over <paramref name="token"/>.</summary>
    private static IEnumerable<ATNState> Targets(ATNState state, int token)
    {
        for (int i = 0; i < state.NumberOfTransitions; i++)
            if (state.Transition(i) is var edge && edge.Matches(token, 0, CobolParserCore._ATN.maxTokenType)) yield return edge.target;
    }

    /// <summary>Every reading goes on over one token; false where none does.</summary>
    public bool Over(int token)
    {
        var after = new Stack<(ATNState, HashSet<Frame?>)>();
        foreach (var (state, frames) in _standing)
            foreach (var target in Targets(state, token)) after.Push((target, frames));
        if (after.Count == 0) return false;
        Close(after);
        return true;
    }

    /// <summary>Where the readings stand, as ANTLR's simulation writes it: each state with a token to match, with its stacks.</summary>
    public ATNConfigSet Configurations()
    {
        var merged = new MergeCache();
        var written = new Dictionary<Frame, PredictionContext>();
        var configurations = new ATNConfigSet(fullCtx: true);
        foreach (var (state, frames) in _standing) configurations.Add(new ATNConfig(state, 1, Stacks(frames)), merged);
        return configurations;

        PredictionContext Stacks(HashSet<Frame?> frames) => frames.Select(Stack).Aggregate((one, other) => one.Equals(other) ? one
            : one is SingletonPredictionContext a && other is SingletonPredictionContext b ? PredictionContext.MergeSingletons(a, b, rootIsWildcard: false, merged)
            : PredictionContext.MergeArrays(AsArray(one), AsArray(other), rootIsWildcard: false, merged));

        PredictionContext Stack(Frame? frame) => frame is null ? EmptyPredictionContext.Instance
            : written.TryGetValue(frame, out var known) ? known
            : written[frame] = SingletonPredictionContext.Create(Stacks(frame.Below), frame.Return.stateNumber);

        static ArrayPredictionContext AsArray(PredictionContext context) => context as ArrayPredictionContext ?? new ArrayPredictionContext((SingletonPredictionContext)context);
    }

    /// <summary>From the states after a token to those with a token to match: first each rule that may end does, with those around it, then each rule that may begin at the next token is entered.</summary>
    private void Close(Stack<(ATNState State, HashSet<Frame?> Frames)> open)
    {
        var next = new Dictionary<ATNState, HashSet<Frame?>>();
        while (open.TryPop(out var at))
        {
            HashSet<Frame?> added = at.Frames;
            if (next.TryGetValue(at.State, out var before))
            {
                added = [.. at.Frames.Where(before.Add)];
                if (added.Count == 0) continue;
            }
            else next[at.State] = [.. at.Frames];
            if (!s_reached[at.State.stateNumber].Ends) continue;
            foreach (var frame in added)
                if (frame is not null) open.Push((frame.Return, frame.Below));
        }
        _standing = [];
        var entered = new Dictionary<RuleTransition, Frame>();
        foreach (var (state, frames) in next) Place(s_reached[state.stateNumber].Within, frames);

        void Place(Entered within, HashSet<Frame?> frames)
        {
            foreach (var state in within.Matching)
                if (_standing.TryGetValue(state, out var before)) before.UnionWith(frames);
                else _standing[state] = [.. frames];
            foreach (var rule in within.Rules)
                if (!entered.TryGetValue(rule.Call!, out var frame))
                {
                    entered[rule.Call!] = frame = new Frame(rule.Call!.followState, [.. frames]);
                    Place(rule, [frame]);
                }
                else frame.Below.UnionWith(frames);
        }
    }

    /// <summary><see cref="Reached"/> of one state.</summary>
    private static Reached Reach(ATNState from)
    {
        var top = new Entered(null);
        return new(top, From(from, top));

        // what is reached in the rule of `start`, into `into`; does the rule end without a token?
        static bool From(ATNState start, Entered into)
        {
            bool ends = false;
            var seen = new HashSet<ATNState>();
            var open = new Stack<ATNState>([start]);
            while (open.TryPop(out var state))
            {
                if (!seen.Add(state)) continue;
                if (state is RuleStopState)
                {
                    ends = true;
                    continue;
                }
                bool matches = false;
                for (int i = 0; i < state.NumberOfTransitions; i++)
                    if (state.Transition(i) is RuleTransition call)
                    {
                        var rule = new Entered(call);
                        if (From(call.target, rule)) open.Push(call.followState);
                        into.Rules.Add(rule);
                    }
                    else if (state.Transition(i) is { IsEpsilon: true } step) open.Push(step.target);
                    else matches = true;
                if (matches) into.Matching.Add(state);
            }
            return ends;
        }
    }
}
