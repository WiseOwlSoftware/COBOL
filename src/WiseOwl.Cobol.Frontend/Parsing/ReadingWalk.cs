// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Atn;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// Whether some reading of the text takes a token: every reading is followed at once from one place on, each with its whole stack. A predicate is taken for true where nobody is asked about it.
/// <para>It answers what ANTLR's full-context simulation answers (<see cref="ResimulationWalk"/>), for texts of thousands of tokens, at a cost per token that hardly grows
/// with the nest. What a state reaches without leaving its rule does not depend on the stack, so it is found once for each state (<see cref="Reached"/>). The stacks are one
/// graph: a rule called at a token is one <see cref="Frame"/>, whichever readings make the call there, over the frames of all of them. A call at a later token that goes on
/// the same way over the same frames is the same frame, so a list of any length stands on the frames of one item, and a step made before is not made again.</para>
/// </summary>
internal sealed class ReadingWalk
{
    /// <summary>A rule entered: the state gone on with when it ends, and the frames that may be the next below; null stands for the end of the outermost rule.</summary>
    private sealed record Frame(ATNState Return, HashSet<Frame?> Below)
    {
        /// <summary>Whether it is the one frame for what follows it, and stays as it is.</summary>
        public bool IsKnown { get; init; }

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

    /// <summary>What one state reaches before a token is matched, and whether its rule may end there; <c>Met</c> are the predicates on the way that read the text and not the rule they stand in.</summary>
    private sealed record Reached(Entered Within, bool Ends, HashSet<PredicateTransition> Met);

    private static readonly ParserGrammarFacts.PerIndex<Reached> s_reached = new(CobolParserCore._ATN.states.Count, i => Reach(CobolParserCore._ATN.states[i], []));

    /// <summary>What a state reaches where some of the predicates it meets refuse the token, by the state and those predicates.</summary>
    private readonly Dictionary<(int State, string Refused), Reached> _refused = [];

    /// <summary>Does a predicate admit the token the readings stand before?</summary>
    private readonly Func<int, int, bool>? _holds;

    /// <summary>Where the readings stand: the states with a token to match, each with its stacks.</summary>
    private sealed class Standing
    {
        public Dictionary<ATNState, HashSet<Frame?>> At { get; } = [];

        /// <summary>The predicates asked on the way here, with their answers.</summary>
        public Dictionary<(int Rule, int Predicate), bool> Asked { get; } = [];

        /// <summary>Where a token leads from here, for the tokens met; null where no reading takes it. A step on the way of which a predicate is asked is not kept here.</summary>
        public Dictionary<int, Standing?> Next { get; } = [];
    }

    private Standing _standing;

    /// <summary>The places stood at lately (<see cref="MaxPlaces"/>), by the states and stacks just after the token before them: one for each set of answers of the predicates.</summary>
    private readonly Dictionary<string, List<Standing>> _places = [];

    /// <summary>How many places are kept. The steps of a list, and of statement after statement, come round within a few tokens; a place where a statement may begin holds
    /// hundreds of states, and a sentence of thousands of nested statements has tens of thousands of places.</summary>
    private const int MaxPlaces = 200;

    /// <summary>A number for each set of stacks.</summary>
    private readonly Dictionary<HashSet<Frame?>, int> _stacks = new(HashSet<Frame?>.CreateSetComparer());

    /// <summary>Every rule entered so far, by what follows it.</summary>
    private readonly Dictionary<(ATNState Return, HashSet<Frame?> Below), Frame> _frames = new(new SameStack());

    private sealed class SameStack : IEqualityComparer<(ATNState Return, HashSet<Frame?> Below)>
    {
        private static readonly IEqualityComparer<HashSet<Frame?>> s_frames = HashSet<Frame?>.CreateSetComparer();

        public bool Equals((ATNState Return, HashSet<Frame?> Below) one, (ATNState Return, HashSet<Frame?> Below) other)
            => one.Return == other.Return && s_frames.Equals(one.Below, other.Below);

        public int GetHashCode((ATNState Return, HashSet<Frame?> Below) stack) => HashCode.Combine(stack.Return.stateNumber, s_frames.GetHashCode(stack.Below));
    }

    /// <summary>A walk from <paramref name="start"/> in <paramref name="context"/>. <paramref name="holds"/> is asked about each predicate that a reading meets before a token, by its rule and its number:
    /// does it admit that token? Without it every predicate is taken for true.</summary>
    public ReadingWalk(ATNState start, RuleContext context, Func<int, int, bool>? holds = null)
    {
        _holds = holds;
        _standing = Close([(start, Around(context))]);
    }

    /// <summary>The stack of the rules open around <paramref name="context"/>, its own first.</summary>
    private static HashSet<Frame?> Around(RuleContext context)
    {
        var calls = new List<ATNState>();
        for (var c = context; c is { invokingState: >= 0 }; c = c.Parent) calls.Add(((RuleTransition)CobolParserCore._ATN.states[c.invokingState].Transition(0)).followState);
        HashSet<Frame?> around = [null];
        for (int i = calls.Count - 1; i >= 0; i--) around = [new Frame(calls[i], around) { IsKnown = true }];
        return around;
    }

    /// <summary>Does some reading from <paramref name="start"/> in <paramref name="context"/>, at the token of index <paramref name="first"/>, take <paramref name="token"/>?</summary>
    public static bool Takes(ITokenStream text, ATNState start, RuleContext context, int first, IToken token)
    {
        var walk = new ReadingWalk(start, context);
        for (var at = text.Get(first); at is not null && at.TokenIndex < token.TokenIndex; at = TokenSpan.NextDefault(text, at.TokenIndex))
            if (!walk.Over(at.Type)) return false;
        return walk._standing.At.Keys.Any(state => Targets(state, token.Type).Any());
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
        if (_standing.Next.TryGetValue(token, out var seen))
        {
            _standing = seen ?? _standing;
            return seen is not null;
        }
        var after = new List<(ATNState State, HashSet<Frame?> Frames)>();
        var known = new Dictionary<Frame, Frame>();
        foreach (var (state, frames) in _standing.At)
        {
            HashSet<Frame?>? stacks = null;
            foreach (var target in Targets(state, token)) after.Add((target, stacks ??= [.. frames.Select(Known)]));
        }
        if (after.Count == 0)
        {
            _standing.Next[token] = null;
            return false;
        }
        var next = Place(after);
        if (next.Asked.Count == 0) _standing.Next[token] = next;
        _standing = next;
        return true;

        // the one frame for every rule entered that goes on this way: only those whose reading took the token are looked up
        Frame? Known(Frame? frame)
        {
            if (frame is null || frame.IsKnown) return frame;
            if (known.TryGetValue(frame, out var found)) return found;
            HashSet<Frame?> below = [.. frame.Below.Select(Known)];
            if (!_frames.TryGetValue((frame.Return, below), out found)) _frames[(frame.Return, below)] = found = new Frame(frame.Return, below) { IsKnown = true };
            return known[frame] = found;
        }
    }

    /// <summary>The place the readings come to from <paramref name="after"/>, made once for the same answers of the predicates.</summary>
    private Standing Place(List<(ATNState State, HashSet<Frame?> Frames)> after)
    {
        string key = string.Join(' ', after.Select(a => $"{a.State.stateNumber}.{Number(a.Frames)}").Distinct().Order(StringComparer.Ordinal));
        if (!_places.TryGetValue(key, out var places))
        {
            if (_places.Count == MaxPlaces) _places.Clear();
            _places[key] = places = [];
        }
        var place = places.Find(p => p.Asked.All(a => _holds!(a.Key.Rule, a.Key.Predicate) == a.Value));
        if (place is null) places.Add(place = Close(after));
        return place;

        int Number(HashSet<Frame?> frames)
        {
            if (!_stacks.TryGetValue(frames, out int number)) _stacks[frames] = number = _stacks.Count;
            return number;
        }
    }

    /// <summary>Where the readings stand, as ANTLR's simulation writes it: each state with a token to match, with its stacks.</summary>
    public ATNConfigSet Configurations()
    {
        var merged = new MergeCache();
        var written = new Dictionary<Frame, PredictionContext>();
        var configurations = new ATNConfigSet(fullCtx: true);
        foreach (var (state, frames) in _standing.At) configurations.Add(new ATNConfig(state, 1, Stacks(frames)), merged);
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
    private Standing Close(List<(ATNState State, HashSet<Frame?> Frames)> after)
    {
        var open = new Stack<(ATNState State, HashSet<Frame?> Frames)>(after);
        var standing = new Standing();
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
            if (!From(at.State).Ends) continue;
            foreach (var frame in added)
                if (frame is not null) open.Push((frame.Return, frame.Below));
        }
        var entered = new Dictionary<RuleTransition, Frame>();
        foreach (var (state, frames) in next) Enter(From(state).Within, frames);
        return standing;

        Reached From(ATNState state)
        {
            var reached = s_reached[state.stateNumber];
            if (_holds is null || reached.Met.Count == 0) return reached;
            HashSet<PredicateTransition> refused = [.. reached.Met.Where(p => !Holds(p))];
            if (refused.Count == 0) return reached;
            var key = (state.stateNumber, string.Join(' ', refused.Select(p => $"{p.ruleIndex}.{p.predIndex}").Distinct().Order(StringComparer.Ordinal)));
            return _refused.TryGetValue(key, out var known) ? known : _refused[key] = Reach(state, refused);
        }

        bool Holds(PredicateTransition predicate)
            => standing.Asked.TryGetValue((predicate.ruleIndex, predicate.predIndex), out bool answer) ? answer
                : standing.Asked[(predicate.ruleIndex, predicate.predIndex)] = _holds!(predicate.ruleIndex, predicate.predIndex);

        void Enter(Entered within, HashSet<Frame?> frames)
        {
            foreach (var state in within.Matching)
                if (standing.At.TryGetValue(state, out var before)) before.UnionWith(frames);
                else standing.At[state] = [.. frames];
            foreach (var rule in within.Rules)
                if (!entered.TryGetValue(rule.Call!, out var frame))
                {
                    entered[rule.Call!] = frame = new Frame(rule.Call!.followState, [.. frames]);
                    Enter(rule, [frame]);
                }
                else frame.Below.UnionWith(frames);
        }
    }

    /// <summary><see cref="Reached"/> of one state, not past the predicates <paramref name="refused"/>.</summary>
    private static Reached Reach(ATNState from, HashSet<PredicateTransition> refused)
    {
        var top = new Entered(null);
        var met = new HashSet<PredicateTransition>();
        return new(top, From(from, top), met);

        // what is reached in the rule of `start`, into `into`; does the rule end without a token?
        bool From(ATNState start, Entered into)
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
                    else if (state.Transition(i) is { IsEpsilon: true } step)
                    {
                        if (step is PredicateTransition { isCtxDependent: false } predicate)
                        {
                            met.Add(predicate);
                            if (refused.Contains(predicate)) continue;
                        }
                        open.Push(step.target);
                    }
                    else matches = true;
                if (matches) into.Matching.Add(state);
            }
            return ends;
        }
    }
}
