// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Misc;
using Antlr4.Runtime.Atn;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Frontend.Cst;
using Stacks = WiseOwl.Cobol.Frontend.Parsing.StackGraph.Stacks;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>The questions about a fault are answered by reading the tokens before it again in every way the grammar allows
/// (<see cref="ReadingWalk"/>), from the parser's real invocation stack on: which readings stand at the token, with which rules open.
/// <para>Why not the failed prediction's own <c>NoViableAltException.DeadEndConfigs</c>: the parse predicts in SLL
/// mode first, and an SLL closure that leaves the decision's rule follows the links to every caller of that rule
/// (the outer context is a wildcard), so those configurations cannot say which list a word stands in.</para>
/// <para>The answer is then read off the places the readings stand at: every state
/// with a token edge, each with its whole stacks. <see cref="Probe"/> reads the closed-format residue there (a call of
/// the error production is a frame of some stack, and a period in the parser's own context is a period edge whose
/// stack is one of the parser's own, <see cref="ReadingWalk.Own"/>); <see cref="Expected"/> and <see cref="EmptyBlockOwner"/>
/// read the position of the offending token itself for the hints, which must not read the parser's position: a
/// failed prediction leaves it at the decision's first token, not at the token it reports.</para></summary>
internal sealed class ResimulationWalk
{
    /// <summary>How far past the parser a closed format's residue may stand (<c>ClosedFormatResidues.ClosedFormatResidue</c>,
    /// <c>WrittenResidueItem</c>), how many words a phrase may hold (<see cref="TakesPhraseAt"/>), and how many tokens of a
    /// sentence are tried after an assumed period (<see cref="OffendingPosition.APeriodLetsTheSentenceFollow"/>): a clause-list
    /// prediction that failed further ahead than this is not at a position anyone would call the list's place, and the 0g
    /// hint says nothing. It bounds those readings only, never a walk to a token (<see cref="To"/>): a dangling decision
    /// (the optional END-IF of an <c>IF … ELSE IF … END-IF</c> nest) looks ahead to the end of the sentence, and the parse
    /// at the token where it failed is read however far that is, or the empty-block test would go silent past this bound. The walk costs what the failed prediction already spent over the same tokens, on the
    /// error path only.</summary>
    internal const int MaxResimulatedTokens = 16;

    /// <summary>A walk positioned just AFTER <paramref name="container"/> completes, in its real context: the
    /// parse's position at the end of an enclosing rule, where it takes what may follow that rule
    /// (<see cref="UnitTailDiscard.Resumes"/>). With <paramref name="skipsErrorProductions"/> it takes only what a
    /// general format prints: no call of an error production (<see cref="ClosedFormats.IsErrorProduction"/>) is
    /// entered, since a residue run takes any word and every head would read as an entry.</summary>
    public static ResimulationWalk After(Parser recognizer, ParserRuleContext container, bool skipsErrorProductions = false)
        => new(recognizer, recognizer.Atn.ruleToStopState[container.RuleIndex], container,
            skipsErrorProductions: skipsErrorProductions);

    /// <summary>Is a token of type <paramref name="ttype"/> taken just after <paramref name="open"/>, a rule open where the walk began, completes? What <see cref="After"/> answers, for each rule of a nest from one
    /// walk.</summary>
    public bool TakesAfter(ParserRuleContext open, int ttype)
    {
        _stackOf ??= _reading.Own.ToDictionary(own => own.Value, own => own.Key);
        return _reading.TakesFrom(_atn.ruleToStopState[open.RuleIndex], _stackOf[open], [], ttype);
    }

    private Dictionary<RuleContext, Stacks>? _stackOf;

    /// <summary>A walk positioned just after an imperative block of the statement of <paramref name="rule"/>, at every
    /// place its format has one (<see cref="ParserGrammarFacts.BlockFollows"/>): the walk of the phrases a statement may be followed by,
    /// with no token of the statement itself taken. The statement's own rule is the root of every stack, so the walk
    /// never leaves it for what follows the statement.</summary>
    public static ResimulationWalk AfterABlockOf(Parser recognizer, int rule)
    {
        var states = recognizer.Atn.states;
        return new(recognizer, ParserGrammarFacts.BlockFollows(rule).Select(b => (states[b.Follow], b.Frames.Select(frame => states[frame]))));
    }

    /// <summary>A walk positioned at the start of <paramref name="rule"/>, which is the root of every stack: what the rule itself
    /// takes, whatever stands around it. With <paramref name="skipsErrorProductions"/> it takes only what a general format prints.</summary>
    public static ResimulationWalk AtTheStartOf(Parser recognizer, int rule, bool skipsErrorProductions = false)
        => new(recognizer, [(recognizer.Atn.ruleToStartState[rule], [])], skipsErrorProductions);

    /// <summary>Takes the phrase that begins at token <paramref name="first"/>, and the imperative block that follows its
    /// words as one statement. The words are the tokens from <paramref name="first"/> up to where a
    /// statement may begin (<c>ELSE</c>; <c>WHEN OTHER</c>; <c>WHEN</c> and its selection objects; <c>NOT ON SIZE
    /// ERROR</c>): the walk takes them one at a time, and the first position that takes a statement (CONTINUE, the
    /// no-operation statement, ISO §2023:14.9.9.1, as <see cref="EmptyBlockOwner"/> uses it) is the block's, which one CONTINUE
    /// stands for: what the real statements between this phrase and the next are is no phrase's concern. False, the
    /// walk where it stopped, where a token the phrase cannot hold comes first (a period, the end of the input, a word
    /// no position takes), so a phrase whose permitted occurrences were all written is not taken again: after
    /// <c>ELSE</c> and its block the IF's walk takes only its END-IF.</summary>
    public bool TakesPhraseAt(ITokenStream stream, int first)
    {
        int index = first;
        for (int words = 0; words < MaxResimulatedTokens; words++)
        {
            var token = stream.Get(index);
            if (token.Type is TokenConstants.EOF or CobolLexer.DOT || !Consume(token.Type)) return false;
            if (Takes(CobolLexer.CONTINUE)) return Consume(CobolLexer.CONTINUE);
            if (TokenSpan.NextDefault(stream, index) is not { Type: not TokenConstants.EOF } next) return false;
            index = next.TokenIndex;
        }
        return false;
    }

    /// <summary>A walk re-run from the parser's state to <paramref name="token"/>, or null when no reading
    /// takes the tokens before it (a recovery the walk cannot follow, or an SLL prediction that looked past a
    /// failure the full context would meet first).</summary>
    public static ResimulationWalk? To(Parser recognizer, IToken token)
    {
        var stream = (ITokenStream)recognizer.InputStream;
        var walk = new ResimulationWalk(recognizer, recognizer.Atn.states[recognizer.State], recognizer.Context);
        for (int lookahead = 1; ; lookahead++)
        {
            var at = stream.LT(lookahead);
            if (at.TokenIndex == token.TokenIndex) return walk;
            if (at.TokenIndex > token.TokenIndex || at.Type == TokenConstants.EOF || !walk.Consume(at.Type))
                return null;
        }
    }

    /// <summary>What the parse admits at <paramref name="token"/>, every predicate on the way evaluated.
    /// The walks of <see cref="To"/> and <see cref="Over"/> evaluate no predicate, so a path a text predicate
    /// cuts stays open: an IDENTIFIER edge a predicate guards (<c>(CHARACTERS | {memoryUnitAhead()}?
    /// IDENTIFIER)</c>, MEMORY SIZE's unit) is in their expected set whatever word was written, and a clause whose
    /// left-edge predicate refused an earlier word goes on taking the tokens after it (<c>XYZ SEGMENT-LIMIT IS .</c>
    /// reaches the period through CHARACTER CLASSIFICATION's path, which SEGMENT-LIMIT never opens, so the period
    /// would seem to admit a locale-name). This walk re-runs the same simulation from <paramref name="start"/> in
    /// <paramref name="context"/> over the tokens from <paramref name="first"/> to <paramref name="token"/> with every
    /// step evaluating the predicates it meets at the token the readings then stand before, as ANTLR's full-context prediction
    /// evaluates a decision's. Its expected set is what the parse
    /// admits there, and the last step records the words its refusing predicates compared the token with
    /// (<see cref="Holds"/>). Null when it cannot reach the token. Error path only: the parser's input is restored
    /// after each evaluation.
    /// <para>With <paramref name="whateverTheWordIs"/> the step to the token evaluates none: the result is what the position takes of a
    /// word no predicate withholds there (<see cref="OffendingPosition.Admitted"/>).</para></summary>
    public static Admitted? AdmittedAt(Parser recognizer, ATNState start, RuleContext context, IToken first, IToken token,
        bool whateverTheWordIs = false)
    {
        var stream = (ITokenStream)recognizer.InputStream;
        var walk = new ResimulationWalk(recognizer, start, context, evaluateBefore: first, blindAt: whateverTheWordIs ? token : null);
        if (first.TokenIndex != token.TokenIndex)
        {
            for (var at = first; at.TokenIndex != token.TokenIndex; )
            {
                if (at.TokenIndex > token.TokenIndex || at.Type == TokenConstants.EOF
                    || TokenSpan.NextDefault(stream, at.TokenIndex) is not { Type: not TokenConstants.EOF } next) return null;
                walk._before = next.TokenIndex;   // the readings after a token stand before the next one, so their predicates are asked at that one
                if (!walk.Consume(at.Type)) return null;
                at = next;
            }
        }
        var tokens = walk.Expected();
        return new Admitted(tokens, walk.RefusedWords(), type => walk.WordChangesNothing(tokens, type),
            walk.EveryWordStandsForALiteral(), walk.TakenOnlyAt, whateverTheWordIs);
    }

    /// <summary>Does the general format permit the keyword <paramref name="word"/> spells at its position? The question of
    /// ISO §2023:8.10: "If a context-sensitive word is used where the context-sensitive word is permitted in the general format,
    /// the word is treated as a keyword; otherwise it is treated as a user-defined word". The walk re-runs
    /// <paramref name="construct"/>, the statement, entry or paragraph that holds the word, from its first token to the word, every
    /// predicate evaluated (<see cref="AdmittedAt"/>), and asks whether a reading takes the word as a keyword.
    /// <para>The walk obeys the same rule at every context-sensitive word before it (<paramref name="isContextWord"/>): where the
    /// keyword is permitted, the paths that take the word as a name are dropped. After <c>COLUMN CENTER</c> only the paths past the
    /// alignment word are left, so a second CENTER stands where no format permits the keyword.</para>
    /// <para>False too where no reading takes the token after the word (<c>COL NUMBERS IS 3</c>): the parse fails there, and that syntax
    /// error is the one report of the fault.</para></summary>
    public static bool TakesAsKeyword(Parser recognizer, ParserRuleContext construct, IToken word, Func<IToken, bool> isContextWord)
    {
        var stream = (ITokenStream)recognizer.InputStream;
        var walk = new ResimulationWalk(recognizer, recognizer.Atn.ruleToStartState[construct.RuleIndex], construct,
            evaluateBefore: construct.Start, skipsErrorProductions: true);
        for (var at = construct.Start; at.TokenIndex != word.TokenIndex; )
        {
            if (at.TokenIndex > word.TokenIndex || TokenSpan.NextDefault(stream, at.TokenIndex) is not { Type: not TokenConstants.EOF } next)
                return false;
            walk._before = next.TokenIndex;   // the readings after `at` stand before `next`: their predicates are next's
            if (!(isContextWord(at) && walk._reading.Over(at.Type, IsAKeywordEdge(at.Type))) && !walk.Consume(at.Type)) return false;
            at = next;
        }
        if (!walk._reading.States.Any(state => ReadingWalk.Targets(state, word.Type, IsAKeywordEdge(word.Type)).Any())) return false;
        if (TokenSpan.NextDefault(stream, word.TokenIndex) is not { Type: not TokenConstants.EOF } after) return true;
        walk._before = after.TokenIndex;
        return walk.Consume(word.Type) && walk.Takes(after.Type);
    }

    /// <summary>Do <paramref name="word"/> and the token after it begin what a general format prints at <paramref name="start"/> in
    /// <paramref name="context"/>, the error productions left out and every predicate evaluated at the token it precedes?</summary>
    public static bool TakesTheHeadAt(Parser recognizer, ATNState start, RuleContext context, IToken word)
    {
        var walk = new ResimulationWalk(recognizer, start, context, evaluateBefore: word, skipsErrorProductions: true);
        if (TokenSpan.NextDefault((ITokenStream)recognizer.InputStream, word.TokenIndex) is not { Type: not TokenConstants.EOF } next) return false;
        walk._before = next.TokenIndex;   // the readings after the word stand before `next`: their predicates are next's
        return walk.Consume(word.Type) && walk.Takes(next.Type);
    }

    /// <summary>The edges over which a format spells a token of type <paramref name="ttype"/> as a keyword:
    /// the keyword's own, or, for a word that is no token (IDENTIFIER), that of a rule that is that one word
    /// (<see cref="ParserGrammarFacts.IsContextWordRule"/>), which its predicate opened for this word alone.</summary>
    private static Func<ATNState, Transition, bool> IsAKeywordEdge(int ttype) => (state, edge) => !ParserGrammarFacts.IsNameSlot(edge)
        && state.ruleIndex is not (CobolParserCore.RULE_cobolWord or CobolParserCore.RULE_reservedGatedWord)
        && (ttype != CobolLexer.IDENTIFIER || ParserGrammarFacts.IsContextWordRule(state.ruleIndex));

    /// <summary>The tokens the position takes at <paramref name="places"/> alone: every reading that takes the token stands at
    /// one of them. A syntax diagnostic does not name them as expected where the edition prints nothing at
    /// those places.</summary>
    private IntervalSet TakenOnlyAt(EditionPlace[] places)
    {
        var there = new IntervalSet();
        if (places.Length == 0) return there;
        var elsewhere = new IntervalSet();
        var entered = _reading.After.Select(a => a.Stacks).ToHashSet();
        foreach (var (state, stacks) in _reading.Places)
            for (int i = 0; i < state.NumberOfTransitions; i++)
            {
                if (state.Transition(i) is not { IsEpsilon: false } t || t is NotSetTransition || t.Label is not { } label) continue;
                foreach (int type in label.ToIntegerList())
                    (StandsAt(places, state.ruleIndex, stacks, type, entered) ? there : elsewhere).Add(type);
            }
        // Everything the position takes is at those places: the program has written the element (USE FOR), its own gate reports
        // that, and what follows the word is what the element's rule says.
        return elsewhere.IsNil ? elsewhere : there.Subtract(elsewhere);
    }

    /// <summary>Does the token <paramref name="type"/>, taken in <paramref name="rule"/> on the stack <paramref name="stack"/>, stand at one
    /// of <paramref name="places"/>, whichever branch of a merged stack is read? The rules asked are those entered since the
    /// last token (<paramref name="entered"/> holds the stacks just after it). A rule entered earlier holds a word the
    /// program has written; of it only a place that names the token is asked.</summary>
    private bool StandsAt(EditionPlace[] places, int rule, Stacks stack, int type, HashSet<Stacks> entered)
    {
        bool enteredBefore = entered.Contains(stack);
        foreach (var p in places)
            if ((p.Rule == rule || p.Rule == EditionPlace.AnyRule) && (p.Token == EditionPlace.AnyToken ? !enteredBefore && p.But != type : p.Token == type)
                && (p.Under == EditionPlace.AnyRule || IsUnder(p.Under, stack, entered)))
                return true;
        return !enteredBefore && EveryCaller(stack, (caller, beneath) => StandsAt(places, caller, beneath, type, entered));
    }

    /// <summary>Is <paramref name="rule"/> on every branch of <paramref name="stack"/>, down to the rule that took the last token?</summary>
    private bool IsUnder(int rule, Stacks stack, HashSet<Stacks> entered) =>
        !entered.Contains(stack)
        && EveryCaller(stack, (caller, beneath) => caller == rule || IsUnder(rule, beneath, entered));

    /// <summary>Does <paramref name="holds"/> hold of the caller on every branch of <paramref name="stack"/>? False at the bottom of the
    /// stack.</summary>
    private static bool EveryCaller(Stacks stack, Func<int, Stacks, bool> holds)
        => stack.Frames().All(frame => frame.Return is not null && holds(frame.Return.ruleIndex, frame.Below!));

    /// <summary>The rules whose user-defined word stands where a format specifies a literal. ISO
    /// §2023:13.10.3 SR2: "constant-name-1 may be used anywhere that a format specifies a literal of the class and category
    /// of constant-name-1". The parse cannot tell a constant-name from another word, so these positions are a literal
    /// OR <c>cobolWord</c>, and the binder substitutes the constant: <c>integerOperand</c>, every <c>integer-n</c> a
    /// format prints, and <c>valueTableSubscript</c>, the table VALUE
    /// clause's subscripts (§2023:13.18.63.3 SR19: "Subscript-1 and subscript-2 shall be integer numeric literals"). The
    /// other literal positions that take a word take a symbolic-character too (a figurative constant, §2023:8.3.3.6.2), a
    /// word COBOL-85 has, so they are not here.</summary>
    private static readonly int[] LiteralWordRules = [CobolParserCore.RULE_integerOperand, CobolParserCore.RULE_valueTableSubscript];

    /// <summary>Does every reading that takes a user-defined word (IDENTIFIER) take
    /// it in one of the <see cref="LiteralWordRules"/>, so the word can only be a constant-name? The IDENTIFIER edge is
    /// <c>cobolWord</c>'s, so the rule asked is the one each of its callers is.
    /// False when no reading takes the word.</summary>
    private bool EveryWordStandsForALiteral()
    {
        bool any = false;
        foreach (var (state, stacks) in _reading.Places)
            for (int i = 0; i < state.NumberOfTransitions; i++)
                if (state.Transition(i) is { IsEpsilon: false } t && t is not NotSetTransition
                    && t.Label is { } label && label.Contains(CobolLexer.IDENTIFIER))
                {
                    any = true;
                    if (!TakenWhereALiteralIs(state, stacks)) return false;
                }
        return any;
    }

    private static bool TakenWhereALiteralIs(ATNState state, Stacks stacks)
        => state.ruleIndex != CobolParserCore.RULE_cobolWord ? LiteralWordRules.Contains(state.ruleIndex)
            : stacks.Frames().All(frame => frame.Return is not null && LiteralWordRules.Contains(frame.Return.ruleIndex));

    /// <summary>Does the word <paramref name="type"/> change nothing about what the parse admits next?
    /// The optional word of ISO §2023:8.3.2.4.3 ("Within each format, uppercase words that are not underlined
    /// are called optional words and may be specified at the user's option with no effect on the semantics of the
    /// format") is the one whose presence leaves the parse admitting exactly what it admitted without it: after
    /// <c>USAGE IS</c> the usages, as after <c>USAGE</c> minus the <c>IS</c> itself. A word that matters narrows
    /// the continuation or opens more (the <c>WHEN</c> of an EVALUATE selection expects a new selection object after
    /// it). The test is the parse's own, one step of the walk past its place, so no word is listed
    /// here.</summary>
    private bool WordChangesNothing(IntervalSet tokens, int type)
    {
        if (!tokens.Contains(type)) return false;
        var without = new IntervalSet();
        without.AddAll(tokens);
        without.Remove(type);
        return _reading.Ahead(() => _reading.Over(type) && Expected() is { Count: > 0 } after && after.Equals(without));
    }

    /// <summary>A walk over <paramref name="closed"/>, a construct the parser has completed, re-run from its rule's
    /// start in its real context over its own tokens, so every path the parser's prediction did not take in it is
    /// open again; null when the walk cannot take them, or they cross a separator period (a construct closed by its
    /// period is no candidate: the period is where it ended). With <paramref name="before"/> the walk stops before that token of the
    /// construct, which may still be open.</summary>
    public static ResimulationWalk? Over(Parser recognizer, ParserRuleContext closed, bool throughItsPeriods = false, IToken? before = null)
    {
        var stream = (ITokenStream)recognizer.InputStream;
        var start = recognizer.Atn.ruleToStartState[closed.RuleIndex];
        int end = before?.TokenIndex ?? closed.Stop.TokenIndex + 1;
        var written = new List<int>();
        var faulted = new Dictionary<int, int>();
        var taken = new HashSet<int>();
        CollectWhatTheRecoveryRead(closed, closed, faulted, taken);
        for (int i = closed.Start.TokenIndex; i < end; i++)
        {
            if (faulted.TryGetValue(i, out int last) && last < end)
            {
                written.Add(CobolLexer.CONTINUE);
                i = last;
                continue;
            }
            var t = stream.Get(i);
            if (t.Channel != Lexer.DefaultTokenChannel || taken.Contains(i)) continue;
            if (t.Type == TokenConstants.EOF || t.Type == CobolLexer.DOT && !throughItsPeriods) return null;
            written.Add(t.Type);
        }
        var walk = new ResimulationWalk(recognizer, start, closed);
        return written.TrueForAll(walk.Consume) ? walk : null;
    }

    /// <summary>What the recovery read inside <paramref name="root"/>. <paramref name="faulted"/>: the statements in which it met a fault,
    /// each by the indexes of its first and last token, the innermost statement around each fault. No path of the grammar takes the text of one, and the construct around it was
    /// parsed as if it were sound, so a walk over the construct reads it as a CONTINUE statement, "a no operation statement"
    /// (ISO §2023:14.9.9.1). <paramref name="taken"/>: the tokens that stand in a statement list and in no statement of it, the phrase words
    /// and the terminator of a statement the recovery left, which it took there for that statement
    /// (<see cref="RecoveryLedger"/>); the walk passes over them. Returns whether <paramref name="context"/> holds a fault that no such statement holds.</summary>
    private static bool CollectWhatTheRecoveryRead(ParserRuleContext context, ParserRuleContext root, Dictionary<int, int> faulted,
        HashSet<int> taken)
    {
        bool holdsAFault = context.exception is not null;
        bool isAList = context.RuleIndex is CobolParserCore.RULE_statementBlock or CobolParserCore.RULE_sentence;
        for (int i = 0; i < context.ChildCount; i++)
            switch (context.GetChild(i))
            {
                case ITerminalNode word when isAList && word.Symbol.Type != CobolLexer.DOT:
                    taken.Add(word.Symbol.TokenIndex);
                    break;
                case IErrorNode:
                    holdsAFault = true;
                    break;
                case ParserRuleContext child:
                    holdsAFault |= CollectWhatTheRecoveryRead(child, root, faulted, taken);
                    break;
            }
        if (!holdsAFault || ReferenceEquals(context, root) || context.RuleIndex != CobolParserCore.RULE_statement
            || context is not { Start: { } start, Stop: { } stop } || stop.TokenIndex < start.TokenIndex)
            return holdsAFault;
        faulted[start.TokenIndex] = stop.TokenIndex;
        return false;
    }

    /// <summary>Can some reading at the walk's position take a token of type <paramref name="ttype"/>?</summary>
    public bool Takes(int ttype) => _reading.Takes(ttype);

    /// <summary>Can some reading at the walk's position take a user-defined word as a procedure-name, or as the section-name that
    /// qualifies one?</summary>
    public bool TakesAProcedureName() => _reading.Places.Any(p => ReadingWalk.Targets(p.State, CobolLexer.IDENTIFIER).Any()
        && (p.State.ruleIndex == CobolParserCore.RULE_procedureName
            || p.State.ruleIndex == CobolParserCore.RULE_cobolWord
               && p.Stacks.Frames().Any(frame => frame.Return is { ruleIndex: CobolParserCore.RULE_procedureName })));

    /// <summary>Does a general format print a token of type <paramref name="ttype"/> at the walk's position: can some reading
    /// outside every error production take it (<see cref="ReadingWalk.OutsideErrorProductions"/>)?</summary>
    public bool TakesInAFormat(int ttype) => _reading.Places.Any(p => ReadingWalk.Targets(p.State, ttype).Any()
        && !ClosedFormats.IsErrorProduction(p.State.ruleIndex) && _reading.OutsideErrorProductions(p.Stacks) is not null);

    /// <summary>Can the parse at the walk's position take the tokens <paramref name="ttypes"/>, in order? The walk
    /// itself does not move.</summary>
    public bool TakesAll(ReadOnlySpan<int> ttypes) => _reading.TakesAll(ttypes);

    /// <summary>Every token some reading at the walk's position can take: the expected set at the offending
    /// token, whatever decision the parser itself was rewound to. Predicate-blind, as the parser's own
    /// <c>GetExpectedTokens</c> is: a text-predicated IDENTIFIER edge is in it whatever word was written.</summary>
    public IntervalSet Expected()
    {
        var expected = new IntervalSet();
        foreach (var state in _reading.States)
            for (int i = 0; i < state.NumberOfTransitions; i++)
                if (state.Transition(i) is { IsEpsilon: false } t && t.Label is { } label && t is not NotSetTransition)
                    expected.AddAll(label);
        return expected;
    }

    /// <summary>The index of the token the readings stand before, at which a walk that evaluates predicates asks them (<see cref="AdmittedAt"/>).</summary>
    private int _before;

    /// <summary>The index of the token before which this walk evaluates no predicate all the same, or -1.</summary>
    private readonly int _blindAt = -1;

    /// <summary>The words that each refusing predicate tested at the place the readings stand, none of which the token is: the context words the format prints there.</summary>
    private readonly Dictionary<(int Rule, int Predicate), string[]> _refusedWords = [];

    private readonly List<(string Word, bool Matched)> _tested = [];

    private IReadOnlyCollection<string> RefusedWords()
        => new SortedSet<string>(_reading.Refused.SelectMany(p => _refusedWords.TryGetValue(p, out var words) ? words : []), StringComparer.Ordinal);

    /// <summary>Does the predicate, evaluated at the token the readings stand before through the parser base's one word funnel (<see cref="WordPredicates.EvaluateTestingWords"/>), admit it?
    /// A predicate that refuses the token with no word of it matching is a word predicate the token is not a word of,
    /// and its words are the ones the position prints there. One that refuses although a word matched (a negated
    /// predicate, <c>{!…Ahead()}?</c>, or a word whose following tokens are wrong, MEMORY without SIZE) names no word
    /// the position admits. A context-dependent predicate is not asked (it reads the parser's own
    /// rule state, which is not the token's): its path stays open, as every path of the other walks does.</summary>
    private bool Holds(int rule, int predicate)
    {
        if (_before == _blindAt || _parser is not CobolParserCoreBase wordFunnel) return true;
        var stream = (ITokenStream)_parser.InputStream;
        int stands = stream.Index;
        stream.Seek(_before);
        _tested.Clear();
        bool holds = wordFunnel.Words.EvaluateTestingWords(() => _parser.Sempred(null, rule, predicate), _before, _tested);
        stream.Seek(stands);
        if (!holds) _refusedWords[(rule, predicate)] = _tested.Exists(w => w.Matched) ? [] : [.. _tested.Select(w => w.Word)];
        return holds;
    }

    /// <summary>The names of every rule open at the walk's position: entered before it and not complete. Read off the
    /// states just after the last token (<see cref="ReadingWalk.After"/>): the rule of each one's state
    /// and of every frame on its stack, over all of its paths, where that invocation can still take a token of its
    /// own (<see cref="Continues"/>). The rule invocation stack at the offending token, for the hints that ask
    /// whether a construct is open there.
    /// <para>Never the places the readings stand at, and never a complete invocation.
    /// The step to the position enters every rule that may begin there, the rule of every statement
    /// where a statement may begin among them, and none of those has taken a token; and the statement whose
    /// terminator was the token before stands complete at its rule's end. Counted as open, either would put an
    /// <c>ifStatement</c> on the stack of a stray END-IF (after a complete MOVE; after <c>IF … IF … END-IF END-IF</c>),
    /// which would then find its IF and lose hint 13's COBOL0306: an explicit scope terminator pairs only with an
    /// unterminated statement (ISO §2023:14.5.3.2). The parser's own stack, read where it stands at the token, holds
    /// neither: it enters the one rule its prediction chose, and a rule it completes it returns from.</para></summary>
    public string[] OpenRuleNames()
    {
        var rules = _reading.After.Select(a => a.State).Concat(OpenFrames().Select(frame => frame.Return!)).Where(Continues).Select(state => state.ruleIndex).ToHashSet();
        return [.. rules.Select(r => CobolParserCore.ruleNames[r])];
    }

    /// <summary>Every rule the readings had open just after the last token.</summary>
    private IEnumerable<StackGraph.Frame> OpenFrames()
    {
        var seen = new HashSet<Stacks>();
        var work = new Stack<Stacks>(_reading.After.Select(a => a.Stacks));
        while (work.TryPop(out var stacks))
        {
            if (!seen.Add(stacks)) continue;
            if (stacks.Only is not { } frame)
            {
                work.Push(stacks.Clear!);
                work.Push(stacks.Set!);
            }
            else if (frame.Return is not null)
            {
                yield return frame;
                work.Push(frame.Below!);
            }
        }
    }

    /// <summary>Is <paramref name="own"/>, a rule context on the parser's real invocation stack, open at the walk's position on some path at
    /// a place where its rule cannot end: does its rule-local next set lack the rule's end? The frames are those
    /// <see cref="OpenRuleNames"/> reads. A PERFORM before its END-PERFORM is one; an IF whose END-IF stands in brackets is open there too,
    /// and may end.</summary>
    public bool IsUnfinished(ParserRuleContext own)
    {
        if (_unfinishedAt != _reading.After) (_unfinishedAt, _unfinished) = (_reading.After, Unfinished());
        return _unfinished.Contains(own);
    }

    /// <summary>The rules of <see cref="IsUnfinished"/> for the position <see cref="_unfinishedAt"/>.</summary>
    private HashSet<RuleContext> _unfinished = [];

    private IReadOnlyList<(ATNState State, Stacks Stacks)>? _unfinishedAt;

    private HashSet<RuleContext> Unfinished()
    {
        var unfinished = new HashSet<RuleContext>(ReferenceEqualityComparer.Instance);
        var seen = new HashSet<(Stacks, int)>();
        foreach (var (state, stacks) in _reading.After) Stands(state, stacks);
        foreach (var frame in OpenFrames()) Stands(frame.Return!, frame.Below!);
        return unfinished;

        void Stands(ATNState state, Stacks stacks)
        {
            if (!_atn.NextTokens(state).Contains(TokenConstants.EPSILON)) Mark(stacks, state.ruleIndex);
        }

        void Mark(Stacks stacks, int rule)
        {
            if (!seen.Add((stacks, rule))) return;
            if (stacks.Only is null)
            {
                Mark(stacks.Clear!, rule);
                Mark(stacks.Set!, rule);
            }
            else if (_reading.Own.TryGetValue(stacks, out var own) && own is ParserRuleContext context && context.RuleIndex == rule) unfinished.Add(own);
        }
    }

    /// <summary>Can a rule invocation standing at <paramref name="state"/> still take a token of its own: does its
    /// rule-local next set (which the ATN caches) hold a token, not only the rule's end (EPSILON)?</summary>
    private bool Continues(ATNState state)
    {
        var next = _atn.NextTokens(state);
        return next.Count > (next.Contains(TokenConstants.EPSILON) ? 1 : 0);
    }

    /// <summary>The empty-block test asks the parse, not the expected set. The statement whose
    /// required imperative-statement is empty at the walk's position, named for the message (<c>IF</c>,
    /// <c>SEARCH ALL</c>), or null when no block is empty there.
    /// <para>A block is empty exactly when one statement written here would let <paramref name="offending"/> follow:
    /// the walk takes each reading that can begin a statement over a CONTINUE (the no-operation statement,
    /// §2023:14.9.9.1, whose general format §2023:14.9.9.2 is the one word) and asks whether the closed result takes the offending token. A block that already holds
    /// a statement could end where it stands, so a token that may follow one more statement may follow it now and
    /// would not have failed; a token that may follow no statement at all (<c>OF</c> in <c>IF LENGTH OF X</c>, the
    /// NOT of <c>IF A NOT &lt;&gt; B</c>) is a fault of what was written, not a missing statement. An expected-set
    /// test (the set holds every statement start and the token is none) is true of both, and of the
    /// position after a complete statement too.</para>
    /// <para>The name is read off the stack of the reading that passes: the frame that returns from
    /// <c>statementBlock</c> into its caller, then the first enclosing rule named <c>…Statement</c>, so an ON SIZE
    /// ERROR or AT END phrase is named by its statement. Each stack path is tested on its own, so a merged stack
    /// names the construct whose block the token actually follows.</para></summary>
    public string? EmptyBlockOwner(int offending)
    {
        foreach (var (state, stacks) in _reading.Places.Where(p => p.State.ruleIndex == CobolParserCore.RULE_continueStatement && ReadingWalk.Targets(p.State, CobolLexer.CONTINUE).Any()).ToList())
            foreach (var (owner, returns, name) in BlockPaths(stacks, [], inBlock: false))
                if (_reading.TakesFrom(state, owner, returns, CobolLexer.CONTINUE, offending)) return name;
        return null;
    }

    /// <summary>The paths of the <paramref name="stacks"/> of a CONTINUE on which it would begin a
    /// statement directly in a <c>statementBlock</c> (frames <c>statement</c>, then <c>statementBlock</c>): the stack of the statement that owns the block, the calls above it, the outermost first,
    /// and that statement's name. <paramref name="above"/> holds the calls walked so far, innermost
    /// first; a path at a sentence or any other statement list is not a block and yields nothing.</summary>
    private static IEnumerable<(Stacks Owner, ATNState[] Returns, string Name)> BlockPaths(Stacks stacks, List<ATNState> above, bool inBlock)
    {
        if (above.Count > MaxOwnerFrames) yield break;
        foreach (var stack in stacks.Each())
        {
            if (stack.Only!.Return is not { } returnTo) continue;
            string rule = CobolParserCore.ruleNames[returnTo.ruleIndex];
            bool nowInBlock = inBlock;
            if (!inBlock)
            {
                if (returnTo.ruleIndex == CobolParserCore.RULE_statementBlock) nowInBlock = true;
                else if (returnTo.ruleIndex != CobolParserCore.RULE_statement || above.Count > 0) continue;
            }
            else if (rule.EndsWith(ParserGrammarFacts.StatementSuffix, StringComparison.Ordinal))
            {
                yield return (stack, [.. Enumerable.Reverse(above)], StatementNames.OfRule(rule));
                continue;
            }
            above.Add(returnTo);
            foreach (var found in BlockPaths(stack.Only.Below!, above, nowInBlock)) yield return found;
            above.RemoveAt(above.Count - 1);
        }
    }

    /// <summary>How far above a statement block its owning statement may stand: the block's caller is the statement
    /// itself or one phrase rule of it (an ON SIZE ERROR, AT END or WHEN rule), so a path that has not met one
    /// within this many frames is not a block's.</summary>
    private const int MaxOwnerFrames = 8;
    private readonly Parser _parser;

    private readonly ATN _atn;

    private readonly ReadingWalk _reading;

    /// <summary>The longest stack of each set (<see cref="Frames"/>).</summary>
    private readonly Dictionary<Stacks, int> _frames = [];

    /// <summary>A walk from ATN state <paramref name="start"/> inside the rule context <paramref name="context"/> on
    /// the parser's real invocation stack. It never predicts, so it reads no DFA.
    /// <para>With <paramref name="evaluateBefore"/> the walk evaluates the predicates its readings meet, the first
    /// at that token (<see cref="AdmittedAt"/>). With <paramref name="skipsErrorProductions"/> no reading
    /// stands in an error production.</para></summary>
    private ResimulationWalk(Parser parser, ATNState start, RuleContext context, IToken? evaluateBefore = null,
        bool skipsErrorProductions = false, IToken? blindAt = null)
    {
        (_parser, _atn, _blindAt, _before) = (parser, parser.Atn, blindAt?.TokenIndex ?? -1, evaluateBefore?.TokenIndex ?? 0);
        _reading = new ReadingWalk(parser, start, context, evaluateBefore is null ? null : Holds, skipsErrorProductions);
    }

    /// <summary>A walk from <paramref name="places"/>, each with its own stack, in no rule context of the
    /// parser: <see cref="AfterABlockOf"/>.</summary>
    private ResimulationWalk(Parser parser, IEnumerable<(ATNState State, IEnumerable<ATNState> Returns)> places, bool skipsErrorProductions = false)
        => (_parser, _atn, _reading) = (parser, parser.Atn, new ReadingWalk(parser, places, skipsErrorProductions));

    /// <summary>Takes one token, on every reading that can take it; false when none can. A token whose edge the grammar reaches only through a predicate is
    /// followed whether or not the predicate holds, unless the walk evaluates them.</summary>
    public bool Consume(int ttype) => _reading.Over(ttype);

    /// <summary>What the readings show at the refused token: every call of the error production on a
    /// stack (the list rule that made it, at that list's depth, the parser's own call included),
    /// and, at every period edge in the parser's own context, the tokens that may follow the period.</summary>
    public ResidueProbe Probe()
    {
        var probe = new ResidueProbe();
        var searched = new HashSet<(Stacks, int)>();
        foreach (var (state, stacks) in _reading.Places)
        {
            FindProductionCalls(stacks, state.ruleIndex, probe, searched);
            for (int i = 0; i < state.NumberOfTransitions; i++)
            {
                var t = state.Transition(i);
                if (t.IsEpsilon || t is NotSetTransition || t.Label?.Contains(CobolLexer.DOT) != true) continue;
                foreach (var stack in stacks.Each())
                    if (_reading.Own.TryGetValue(stack, out var own)) probe.AfterPeriod.AddAll(_atn.NextTokens(t.target, own));
            }
        }
        return probe;
    }

    /// <summary>Walk <paramref name="stacks"/> down from a state in rule <paramref name="rule"/>: where a
    /// frame returns from the error production, the rule it returns into is the list that called it.</summary>
    private void FindProductionCalls(Stacks stacks, int rule, ResidueProbe probe, HashSet<(Stacks, int)> searched)
    {
        if (!searched.Add((stacks, rule))) return;
        if (stacks.Only is not { } frame)
        {
            FindProductionCalls(stacks.Clear!, rule, probe, searched);
            FindProductionCalls(stacks.Set!, rule, probe, searched);
        }
        else if (frame.Return is { ruleIndex: var caller })
        {
            if (ClosedFormats.IsErrorProduction(rule)) probe.Found(caller, rule, Frames(frame.Below!) + 1);
            FindProductionCalls(frame.Below!, caller, probe, searched);
        }
    }

    /// <summary>The number of frames on the longest stack of <paramref name="stacks"/>.</summary>
    private int Frames(Stacks stacks)
        => _frames.TryGetValue(stacks, out int frames) ? frames
            : _frames[stacks] = stacks.Only is not { } frame ? Math.Max(Frames(stacks.Clear!), Frames(stacks.Set!)) : frame.Below is null ? 0 : 1 + Frames(frame.Below);
}

/// <summary>What a position admits at a token (<see cref="ResimulationWalk.AdmittedAt"/>): the tokens its
/// readings take with their predicates evaluated there, and the context words the refusing text predicates
/// tested; <c>WordChangesNothing</c> says whether a word of the set is an optional word, one after
/// which the walk admits exactly the set without it. <c>WordsStandForLiterals</c> says that every
/// reading taking a user-defined word takes it where a format specifies a literal, so the word is a
/// constant-name. <c>TakenOnlyAt</c> gives the tokens the position takes at the given places alone.
/// <c>RefusesTheReservedWord</c> says that the token is a reserved word which every path of the position
/// refuses by a predicate: the tokens are then what the position takes in its place (<see cref="OffendingPosition.Admitted"/>).</summary>
internal readonly record struct Admitted(IntervalSet Tokens, IReadOnlyCollection<string> Words,
    Func<int, bool> WordChangesNothing, bool WordsStandForLiterals, Func<EditionPlace[], IntervalSet> TakenOnlyAt,
    bool RefusesTheReservedWord);

/// <summary>What the last step of a walk made for <see cref="ClosedFormatResidues.ClosedFormatResidue"/> found
/// (<see cref="ResimulationWalk.Probe"/>): the innermost closed format whose
/// error production it reached, the form of the production that list calls, and the tokens that may follow a
/// period it reached.</summary>
internal sealed class ResidueProbe
{
    private int _depth = -1;
    public ClosedFormat? Format { get; private set; }
    public int Production { get; private set; } = -1;
    public IntervalSet AfterPeriod { get; } = new();

    public void Found(int listRule, int production, int depth)
    {
        if (depth <= _depth || ClosedFormats.OfRule(listRule) is not { } format) return;
        Format = format;
        Production = production;
        _depth = depth;
    }
}
