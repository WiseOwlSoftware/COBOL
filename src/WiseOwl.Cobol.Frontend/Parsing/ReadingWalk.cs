// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Atn;
using Antlr4.Runtime.Misc;
using WiseOwl.Cobol.Frontend.Cst;
using Stacks = WiseOwl.Cobol.Frontend.Parsing.StackGraph.Stacks;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// Whether some reading of the text takes a token: every reading is followed at once from one place on, each with its whole stack. A predicate is taken for true where nobody is asked about it.
/// <para>It answers what ANTLR's full-context simulation answers, for texts of thousands of tokens, at a cost per token that hardly grows
/// with the nest. The runtime's own closure follows each path through the stacks, and its merge of two stacks goes down both to their ends. The questions about a fault are asked of
/// it by <see cref="ResimulationWalk"/>. What a state reaches without leaving its rule does not depend on the stack, so it is found once for each state (<see cref="Reached"/>). The stacks are one
/// graph (<see cref="StackGraph"/>): a rule called at a token is one <see cref="Call"/>, whichever readings make the call there, over the stacks of all of them. A call at a later token that goes on
/// the same way over the same stacks is the same frame, so a list of any length stands on the frames of one item, and a step made before is not made again. What is reached where the rules of a set of
/// stacks end is found once for each set (<see cref="Left"/>), so a statement after n open ones costs what is new at its own level.</para>
/// </summary>
internal sealed class ReadingWalk
{
    /// <summary>A rule entered at the place the readings stand, with the stacks below it. It becomes a frame of the graph when a reading takes a token in it (<see cref="Known(Call)"/>): most calls end at
    /// the next token.</summary>
    private sealed class Call(ATNState returnTo)
    {
        public ATNState Return { get; } = returnTo;
        public Below Below { get; } = new();
        public Stacks? Frame { get; set; }
    }

    /// <summary>The stacks below a place: those of the graph, and the rules entered since the last token.</summary>
    private sealed class Below
    {
        public Stacks? Graph { get; set; }
        public HashSet<Call> Calls { get; } = [];
        public Stacks? Known { get; set; }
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
    private sealed class Standing(List<(ATNState State, Stacks Stacks)> after)
    {
        /// <summary>The states just after the last token, before any rule ends or begins.</summary>
        public List<(ATNState State, Stacks Stacks)> After { get; } = after;

        public Dictionary<ATNState, Below> At { get; } = [];

        /// <summary>The predicates asked on the way here, with their answers.</summary>
        public Dictionary<(int Rule, int Predicate), bool> Asked { get; } = [];

        /// <summary>Where a token leads from here, for the tokens met, and at its complement where it leads as a keyword; null where no reading takes it. A step on the way of which a predicate is asked is not kept here.</summary>
        public Dictionary<int, Standing?> Next { get; } = [];

        /// <summary>The keywords taken next (<see cref="ReadingWalk.Keywords"/>), once asked for.</summary>
        public IntervalSet? Keywords { get; set; }
    }

    private Standing _standing;

    /// <summary>The places stood at lately (<see cref="MaxPlaces"/>), by the states and stacks just after the token before them: one for each set of answers of the predicates.</summary>
    private readonly Dictionary<string, List<Standing>> _places = [];

    /// <summary>How many places are kept. The steps of a list, and of statement after statement, come round within a few tokens; a place where a statement may begin holds
    /// hundreds of states, and a sentence of thousands of nested statements has tens of thousands of places.</summary>
    private const int MaxPlaces = 200;

    private readonly WalkWork _work;

    private readonly StackGraph _graph;

    /// <summary>Where the readings go on when the rule on top of each stack of a set ends, and each rule around it that may end there too, with the answers of the predicates asked on the way.</summary>
    private sealed record Left(Dictionary<ATNState, Stacks> At, Dictionary<(int Rule, int Predicate), bool>? Asked);

    /// <summary>What is left for each set of stacks: one for each set of answers of the predicates.</summary>
    private readonly Dictionary<Stacks, List<Left>> _left = [];

    private readonly bool _skipsErrorProductions;

    /// <summary>The stack of each rule context the walk began in: a reading whose stack is one of these stands in the parser's own context, not in a rule the walk entered.</summary>
    public Dictionary<Stacks, RuleContext> Own { get; } = [];

    /// <summary>A walk from <paramref name="start"/> in <paramref name="context"/>. <paramref name="holds"/> is asked about each predicate that a reading meets before a token, by its rule and its number:
    /// does it admit that token? Without it every predicate is taken for true. With <paramref name="skipsErrorProductions"/> no reading stands in an error production
    /// (<see cref="ClosedFormats.IsErrorProduction"/>), so a token is taken only where a general format prints it: a residue run takes any word, the head of every entry among them.</summary>
    public ReadingWalk(Parser parser, ATNState start, RuleContext context, Func<int, int, bool>? holds = null, bool skipsErrorProductions = false)
    {
        (_work, _holds, _skipsErrorProductions) = (WorkOf(parser), holds, skipsErrorProductions);
        _graph = new StackGraph(_work);
        _standing = Close([(start, Around(context))]);
    }

    /// <summary>A walk from <paramref name="places"/>, each a state and the states its calls return to, the outermost first.</summary>
    public ReadingWalk(Parser parser, IEnumerable<(ATNState State, IEnumerable<ATNState> Returns)> places, bool skipsErrorProductions = false)
    {
        (_work, _skipsErrorProductions) = (WorkOf(parser), skipsErrorProductions);
        _graph = new StackGraph(_work);
        _standing = Close([.. places.Select(p => (p.State, p.Returns.Aggregate(_graph.Outermost, (below, returnTo) => _graph.Call(returnTo, below))))]);
    }

    private static WalkWork WorkOf(Parser parser) => (parser as CobolParserCoreBase)?.WalkWork ?? new WalkWork();

    /// <summary>The stack of the rules open around <paramref name="context"/>, its own first.</summary>
    private Stacks Around(RuleContext context)
    {
        var calls = new Stack<RuleContext>();
        for (RuleContext? c = context; c is not null; c = c.Parent) calls.Push(c);
        var around = _graph.Outermost;
        foreach (var c in calls)
        {
            if (c.invokingState >= 0) around = _graph.Call(((RuleTransition)CobolParserCore._ATN.states[c.invokingState].Transition(0)).followState, around);
            Own[around] = c;
        }
        return around;
    }

    /// <summary>Does some reading from <paramref name="start"/> in <paramref name="context"/>, at the token of index <paramref name="first"/>, take <paramref name="token"/>?</summary>
    public static bool Takes(Parser parser, ITokenStream text, ATNState start, RuleContext context, int first, IToken token)
    {
        var walk = new ReadingWalk(parser, start, context);
        for (var at = text.Get(first); at is not null && at.TokenIndex < token.TokenIndex; at = TokenSpan.NextDefault(text, at.TokenIndex))
            if (!walk.Over(at.Type)) return false;
        return walk.Takes(token.Type);
    }

    /// <summary>Does some reading take <paramref name="token"/> next?</summary>
    public bool Takes(int token) => States.Any(state => Targets(state, token).Any());

    /// <summary>The keywords that some reading takes next.</summary>
    public IntervalSet Keywords
    {
        get
        {
            if (_standing.Keywords is { } known) return known;
            var words = new IntervalSet();
            foreach (var state in States)
                foreach (var edge in ParserGrammarFacts.TokenEdges(state))
                    if (!ParserGrammarFacts.IsNameSlot(edge) && state.ruleIndex != CobolParserCore.RULE_reservedGatedWord) words.AddAll(edge.Label);
            return _standing.Keywords = words;
        }
    }

    /// <summary>The states with a token to match where the readings stand.</summary>
    public IEnumerable<ATNState> States => _standing.At.Keys;

    /// <summary>Where the readings stand: each state with a token to match, with its stacks.</summary>
    public IEnumerable<(ATNState State, Stacks Stacks)> Places => _standing.At.Select(p => (p.Key, Known(p.Value)));

    /// <summary>Where the readings stood just after the last token, or at the start: in the rules entered before this place, and in none entered here.</summary>
    public IReadOnlyList<(ATNState State, Stacks Stacks)> After => _standing.After;

    /// <summary>The predicates met on the way to this place that refuse the next token.</summary>
    public IEnumerable<(int Rule, int Predicate)> Refused => _standing.Asked.Where(a => !a.Value).Select(a => a.Key);

    /// <summary>A walk of its own from here on; this one stays here. What either finds of a place serves both.</summary>
    public ReadingWalk Fork() => (ReadingWalk)MemberwiseClone();

    /// <summary>The place where the readings stand: walks forked from one that stand at the same place take the same words from there on.</summary>
    public object Here => _standing;

    /// <summary>What <paramref name="question"/> answers about the readings from here on; they stand here again after it.</summary>
    public T Ahead<T>(Func<T> question)
    {
        var here = _standing;
        try { return question(); }
        finally { _standing = here; }
    }

    /// <summary>Does the reading of <paramref name="state"/> under <paramref name="returns"/>, called one after the other on top of <paramref name="stack"/>, take all of <paramref name="tokens"/>?</summary>
    public bool TakesFrom(ATNState state, Stacks stack, IEnumerable<ATNState> returns, params ReadOnlySpan<int> tokens)
    {
        var here = _standing;
        _standing = Close([(state, returns.Aggregate(stack, (below, returnTo) => _graph.Call(returnTo, below)))]);
        bool takes = TakesAll(tokens);
        _standing = here;
        return takes;
    }

    /// <summary>Does some reading take the <paramref name="tokens"/> one after the other? The readings stay here.</summary>
    public bool TakesAll(ReadOnlySpan<int> tokens)
    {
        var here = _standing;
        bool takes = true;
        for (int i = 0; takes && i < tokens.Length; i++) takes = Over(tokens[i]);
        _standing = here;
        return takes;
    }

    /// <summary>The stacks of <paramref name="stacks"/> that return into no error production, or null where every one does. The production is written through rules of its own and of the literals
    /// (<c>residueOpening</c>, <c>quotedLiteral</c>), so the rule of a state does not tell.</summary>
    public Stacks? OutsideErrorProductions(Stacks stacks)
    {
        if (_outside.TryGetValue(stacks, out var known)) return known;
        Stacks? outside;
        if (stacks.Only is not { } frame)
        {
            var (one, other) = (OutsideErrorProductions(stacks.Clear!), OutsideErrorProductions(stacks.Set!));
            outside = one is null ? other : other is null ? one : _graph.Union(one, other);
        }
        else outside = frame.Return is null ? stacks
            : ClosedFormats.IsErrorProduction(frame.Return.ruleIndex) || OutsideErrorProductions(frame.Below!) is not { } below ? null
            : _graph.Call(frame.Return, below);
        return _outside[stacks] = outside;
    }

    private readonly Dictionary<Stacks, Stacks?> _outside = [];

    /// <summary>The states <paramref name="state"/> leads to over <paramref name="token"/>, by the edges that <paramref name="only"/> accepts.</summary>
    public static IEnumerable<ATNState> Targets(ATNState state, int token, Func<ATNState, Transition, bool>? only = null)
    {
        for (int i = 0; i < state.NumberOfTransitions; i++)
            if (state.Transition(i) is var edge && edge.Matches(token, 0, CobolParserCore._ATN.maxTokenType) && only?.Invoke(state, edge) != false) yield return edge.target;
    }

    /// <summary>Every reading goes on over one token, by the edges that <paramref name="only"/> accepts; false where none does, and they stay.</summary>
    public bool Over(int token, Func<ATNState, Transition, bool>? only = null) => Over(token, only, only is null ? token : null);

    /// <summary>Every reading goes on over one keyword as such, and not as a name; false where none does, and they stay.</summary>
    public bool OverAsKeyword(int token)
        => Over(token, static (state, edge) => state.ruleIndex != CobolParserCore.RULE_reservedGatedWord && !ParserGrammarFacts.IsNameSlot(edge), ~token);

    /// <summary>The step over one token, kept under <paramref name="kept"/> in <see cref="Standing.Next"/>.</summary>
    private bool Over(int token, Func<ATNState, Transition, bool>? only, int? kept)
    {
        _work.Steps++;
        if (kept is { } key && _standing.Next.TryGetValue(key, out var seen))
        {
            _standing = seen ?? _standing;
            return seen is not null;
        }
        var after = new List<(ATNState State, Stacks Stacks)>();
        foreach (var (state, below) in _standing.At)
            foreach (var target in Targets(state, token, only)) after.Add((target, Known(below)));
        if (after.Count == 0)
        {
            if (kept is { } refused) _standing.Next[refused] = null;
            return false;
        }
        var next = Place(after);
        if (kept is { } taken && next.Asked.Count == 0) _standing.Next[taken] = next;
        _standing = next;
        return true;
    }

    /// <summary>The stacks as the graph has them.</summary>
    private Stacks Known(Below below) => below.Known ??= below.Calls.Select(Known).Aggregate(below.Graph, (all, one) => all is null ? one : _graph.Union(all, one))!;

    private Stacks Known(Call call) => call.Frame ??= _graph.Call(call.Return, Known(call.Below));

    /// <summary>The place the readings come to from <paramref name="after"/>, made once for the same answers of the predicates.</summary>
    private Standing Place(List<(ATNState State, Stacks Stacks)> after)
    {
        string key = string.Join(' ', after.Select(a => $"{a.State.stateNumber}.{a.Stacks.Number}").Distinct().Order(StringComparer.Ordinal));
        if (!_places.TryGetValue(key, out var places))
        {
            if (_places.Count == MaxPlaces) _places.Clear();
            _places[key] = places = [];
        }
        var place = places.Find(p => p.Asked.All(a => _holds!(a.Key.Rule, a.Key.Predicate) == a.Value));
        if (place is null) places.Add(place = Close(after));
        return place;
    }

    /// <summary>From the states after a token to those with a token to match: first each rule that may end does, with those around it, then each rule that may begin at the next token is entered.</summary>
    private Standing Close(List<(ATNState State, Stacks Stacks)> after)
    {
        var standing = new Standing(after);
        var next = new Dictionary<ATNState, Stacks>();
        foreach (var (state, stacks) in after)
        {
            Add(next, state, stacks);
            if (!From(state, standing.Asked).Ends) continue;
            var left = LeftBy(stacks);
            foreach (var (goesOnAt, below) in left.At) Add(next, goesOnAt, below);
            Record(standing.Asked, left.Asked);
        }
        var entered = new Dictionary<RuleTransition, Call>();
        foreach (var (state, stacks) in next)
            if (!_skipsErrorProductions) Enter(From(state, standing.Asked).Within, stacks, null);
            else if (!ClosedFormats.IsErrorProduction(state.ruleIndex) && OutsideErrorProductions(stacks) is { } outside) Enter(From(state, standing.Asked).Within, outside, null);
        return standing;

        void Add(Dictionary<ATNState, Stacks> all, ATNState state, Stacks stacks) => all[state] = all.TryGetValue(state, out var before) ? _graph.Union(before, stacks) : stacks;

        Left LeftBy(Stacks stacks)
        {
            if (!_left.TryGetValue(stacks, out var known)) _left[stacks] = known = [];
            if (known.Find(l => l.Asked is null || l.Asked.All(a => Holds(a.Key, standing.Asked) == a.Value)) is { } found) return found;
            Dictionary<ATNState, Stacks> at;
            Dictionary<(int Rule, int Predicate), bool> asked = [];
            if (stacks.Only is { } frame)
            {
                at = [];
                if (frame.Return is { } goesOnAt)
                {
                    if (From(goesOnAt, asked).Ends)
                    {
                        var around = LeftBy(frame.Below!);
                        at = new(around.At);
                        Record(asked, around.Asked);
                    }
                    Add(at, goesOnAt, frame.Below!);
                }
            }
            else
            {
                var (one, other) = (LeftBy(stacks.Clear!), LeftBy(stacks.Set!));
                at = new(one.At);
                foreach (var (state, below) in other.At) Add(at, state, below);
                Record(asked, one.Asked);
                Record(asked, other.Asked);
            }
            _work.Steps += at.Count;
            var left = new Left(at, asked.Count > 0 ? asked : null);
            known.Add(left);
            return left;
        }

        static void Record(Dictionary<(int Rule, int Predicate), bool> all, Dictionary<(int Rule, int Predicate), bool>? more)
        {
            if (more is null) return;
            foreach (var (predicate, answer) in more) all[predicate] = answer;
        }

        // the answers it rests on are written into `asked`
        Reached From(ATNState state, Dictionary<(int Rule, int Predicate), bool> asked)
        {
            var reached = s_reached[state.stateNumber];
            if (_holds is null || reached.Met.Count == 0) return reached;
            HashSet<PredicateTransition> refused = [.. reached.Met.Where(p => !Holds((p.ruleIndex, p.predIndex), asked))];
            if (refused.Count == 0) return reached;
            var key = (state.stateNumber, string.Join(' ', refused.Select(p => $"{p.ruleIndex}.{p.predIndex}").Distinct().Order(StringComparer.Ordinal)));
            return _refused.TryGetValue(key, out var known) ? known : _refused[key] = Reach(state, refused);
        }

        bool Holds((int Rule, int Predicate) predicate, Dictionary<(int Rule, int Predicate), bool> asked)
        {
            if (!standing.Asked.TryGetValue(predicate, out bool answer)) standing.Asked[predicate] = answer = _holds!(predicate.Rule, predicate.Predicate);
            return asked[predicate] = answer;
        }

        // the rules a state enters, over the stacks `graph` or the call `call`
        void Enter(Entered within, Stacks? graph, Call? call)
        {
            foreach (var state in within.Matching)
            {
                if (!standing.At.TryGetValue(state, out var below)) standing.At[state] = below = new Below();
                Put(below);
            }
            foreach (var rule in within.Rules)
                if (entered.TryGetValue(rule.Call!, out var known)) Put(known.Below);
                else if (!_skipsErrorProductions || !ClosedFormats.IsErrorProduction(rule.Call!.target.ruleIndex))
                {
                    entered[rule.Call!] = known = new Call(rule.Call!.followState);
                    Put(known.Below);
                    Enter(rule, null, known);
                }

            void Put(Below below)
            {
                if (call is not null) below.Calls.Add(call);
                else below.Graph = below.Graph is null ? graph! : _graph.Union(below.Graph, graph!);
            }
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
