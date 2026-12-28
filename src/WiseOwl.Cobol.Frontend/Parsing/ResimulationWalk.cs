// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Misc;
using Antlr4.Runtime.Atn;
using Antlr4.Runtime.Tree;
using Antlr4.Runtime.Dfa;
using WiseOwl.Cobol.Frontend.Cst;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>The walk is ANTLR's own full-context simulation, not a copy of it. The re-simulation
/// runs on the runtime's <see cref="ParserATNSimulator"/>: its step over an epsilon transition in full-context mode, its
/// graph-structured call stacks (<see cref="PredictionContext"/>, seeded from the parser's real invocation stack by
/// <see cref="PredictionContext.FromRuleContext"/>) and its merge of the configurations reaching one state. The walk
/// keeps no closure of its own with one linked call stack per path: every argument reaches a function-identifier
/// along many call paths, so the stacks would multiply with each nested argument list and <c>FUNCTION A(FUNCTION B(FUNCTION
/// C(FUNCTION SUBSTRING(X FROM 1 FOR 4))))</c> would never finish. The runtime's own <c>Closure</c> follows every path through the merged
/// stacks, two for each statement of a nest whose word may be either of two statements', so the walk closes with
/// <see cref="Reach"/>, which leaves each rule with each stack once. The work grows with the nesting, never exponentially in it.
/// <para>Why not the failed prediction's own <c>NoViableAltException.DeadEndConfigs</c>: the parse predicts in SLL
/// mode first, and an SLL closure that leaves the decision's rule follows the links to every caller of that rule
/// (the outer context is a wildcard), so those configurations cannot say which list a word stands in. And not the
/// runtime's <c>ComputeReachSet</c>: once a single alternative remains it returns the moved configurations without
/// closing them, which serves prediction and defeats a walk with one alternative. So the token step is the loop of
/// <see cref="Consume"/>, and everything else is the runtime's.</para>
/// <para>The answer is then read off the final configuration set: the closure keeps every configuration at a state
/// with a token edge, each with its whole stack. <see cref="Probe"/> reads the closed-format residue there (a call of
/// the error production is a frame of some stack, and a period in the parser's own context is a period edge whose
/// stack is one of the parser's own, <see cref="_own"/>); <see cref="Expected"/> and <see cref="EmptyBlockOwner"/>
/// read the position of the offending token itself for the hints, which must not read the parser's position: a
/// failed prediction leaves it at the decision's first token, not at the token it reports.</para></summary>
internal sealed class ResimulationWalk : ParserATNSimulator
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

    /// <summary>A walk positioned just after an imperative block of the statement of <paramref name="rule"/>, at every
    /// place its format has one (<see cref="ParserGrammarFacts.BlockFollows"/>): the walk of the phrases a statement may be followed by,
    /// with no token of the statement itself taken. The statement's own rule is the root of every stack, so the walk
    /// never leaves it for what follows the statement.</summary>
    public static ResimulationWalk AfterABlockOf(Parser recognizer, int rule)
    {
        var atn = recognizer.Atn;
        return new(recognizer, [.. ParserGrammarFacts.BlockFollows(rule).Select(b => new ATNConfig(atn.states[b.Follow], 1,
            b.Frames.Aggregate<int, PredictionContext>(EmptyPredictionContext.Instance,
                (parent, frame) => SingletonPredictionContext.Create(parent, frame))))]);
    }

    /// <summary>A walk positioned at the start of <paramref name="rule"/>, which is the root of every stack: what the rule itself
    /// takes, whatever stands around it. With <paramref name="skipsErrorProductions"/> it takes only what a general format prints.</summary>
    public static ResimulationWalk AtTheStartOf(Parser recognizer, int rule, bool skipsErrorProductions = false)
        => new(recognizer, [new ATNConfig(recognizer.Atn.ruleToStartState[rule], 1, EmptyPredictionContext.Instance)], skipsErrorProductions);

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

    /// <summary>A walk re-run from the parser's state to <paramref name="token"/>, or null when no configuration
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
    /// closure evaluating the predicates it meets at the token it precedes, as ANTLR's full-context prediction
    /// evaluates a decision's (its <c>PredTransition</c> seeks the input to <c>startIndex</c>; a closure crosses no
    /// token, so every predicate it meets belongs to that token's position). Its expected set is what the parse
    /// admits there, and the last closure records the words its refusing predicates compared the token with
    /// (<see cref="EvalSemanticContext"/>). Null when it cannot reach the token. Error path only: the runtime restores
    /// the parser's input after each evaluation.
    /// <para>With <paramref name="whateverTheWordIs"/> the closure at the token evaluates none: the result is what the position takes of a
    /// word no predicate withholds there (<see cref="OffendingPosition.Admitted"/>).</para></summary>
    public static Admitted? AdmittedAt(Parser recognizer, ATNState start, RuleContext context, IToken first, IToken token,
        bool whateverTheWordIs = false)
    {
        var stream = (ITokenStream)recognizer.InputStream;
        var walk = new ResimulationWalk(recognizer, start, context, evaluateBefore: first, blindAt: whateverTheWordIs ? token : null);
        if (first.TokenIndex != token.TokenIndex)
        {
            // The closure after a token precedes the next one, so its predicates are asked at that one. All but the last token is read without the runtime's simulation.
            int before = first.TokenIndex;
            var reading = new ReadingWalk(start, context, HoldsThere);
            for (var at = first; ; )
            {
                if (at.TokenIndex > token.TokenIndex || at.Type == TokenConstants.EOF) return null;
                if (TokenSpan.NextDefault(stream, at.TokenIndex) is not { Type: not TokenConstants.EOF } next) return null;
                before = next.TokenIndex;
                if (before == token.TokenIndex)
                {
                    walk._configs = reading.Configurations();
                    walk.startIndex = before;
                    if (!walk.Consume(at.Type)) return null;
                    break;
                }
                if (!reading.Over(at.Type)) return null;
                at = next;
            }

            bool HoldsThere(int rule, int predicate)
            {
                int stands = stream.Index;
                stream.Seek(before);
                bool holds = recognizer.Sempred(null, rule, predicate);
                stream.Seek(stands);
                return holds;
            }
        }
        var configs = walk._configs;
        var tokens = TokensOf(configs);
        return new Admitted(tokens, walk._closureWords ?? [], type => walk.WordChangesNothing(configs, tokens, type),
            EveryWordStandsForALiteral(recognizer.Atn, configs), walk.TakenOnlyAt, whateverTheWordIs);
    }

    /// <summary>Does the general format permit the keyword <paramref name="word"/> spells at its position? The question of
    /// ISO §2023:8.10: "If a context-sensitive word is used where the context-sensitive word is permitted in the general format,
    /// the word is treated as a keyword; otherwise it is treated as a user-defined word". The walk re-runs
    /// <paramref name="construct"/>, the statement, entry or paragraph that holds the word, from its first token to the word, every
    /// predicate evaluated (<see cref="AdmittedAt"/>), and asks whether a configuration takes the word as a keyword.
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
            walk.startIndex = next.TokenIndex;   // the closure after `at` precedes `next`: its predicates are next's
            var moved = isContextWord(at) ? walk.MoveAsKeyword(at.Type) : [];
            if (moved.Count == 0) moved = walk.Move(walk._configs, at.Type);
            if (moved.Count == 0) return false;
            (walk._entered, walk._configs) = (moved, walk.Close(moved));
            at = next;
        }
        if (walk.MoveAsKeyword(word.Type).Count == 0) return false;
        if (TokenSpan.NextDefault(stream, word.TokenIndex) is not { Type: not TokenConstants.EOF } after) return true;
        walk.startIndex = after.TokenIndex;
        return walk.Consume(word.Type) && walk.Takes(after.Type);
    }

    /// <summary>Do <paramref name="word"/> and the token after it begin what a general format prints at <paramref name="start"/> in
    /// <paramref name="context"/>, the error productions left out and every predicate evaluated at the token it precedes?</summary>
    public static bool TakesTheHeadAt(Parser recognizer, ATNState start, RuleContext context, IToken word)
    {
        var walk = new ResimulationWalk(recognizer, start, context, evaluateBefore: word, skipsErrorProductions: true);
        if (TokenSpan.NextDefault((ITokenStream)recognizer.InputStream, word.TokenIndex) is not { Type: not TokenConstants.EOF } next) return false;
        walk.startIndex = next.TokenIndex;   // the closure after the word precedes `next`: its predicates are next's
        return walk.Consume(word.Type) && walk.Takes(next.Type);
    }

    /// <summary>The walk's configurations moved over a token of type <paramref name="ttype"/> where a format spells it as a keyword:
    /// over the keyword's own edge, or, for a word that is no token (IDENTIFIER), over the edge of a rule that is that one word
    /// (<see cref="ParserGrammarFacts.IsContextWordRule"/>), which its predicate opened for this word alone.</summary>
    private List<ATNConfig> MoveAsKeyword(int ttype)
    {
        var moved = new List<ATNConfig>();
        foreach (var c in _configs.Elements)
            for (int i = 0; i < c.state.NumberOfTransitions; i++)
                if (c.state.Transition(i) is var edge && !ParserGrammarFacts.IsNameSlot(edge)
                    && c.state.ruleIndex is not (CobolParserCore.RULE_cobolWord or CobolParserCore.RULE_reservedGatedWord)
                    && (ttype != CobolLexer.IDENTIFIER || ParserGrammarFacts.IsContextWordRule(c.state.ruleIndex))
                    && GetReachableTarget(edge, ttype) is { } target)
                    moved.Add(new ATNConfig(c, target));
        return moved;
    }

    /// <summary>The tokens the position takes at <paramref name="places"/> alone: every configuration that takes the token stands at
    /// one of them. A syntax diagnostic does not name them as expected where the edition prints nothing at
    /// those places.</summary>
    private IntervalSet TakenOnlyAt(EditionPlace[] places)
    {
        var there = new IntervalSet();
        if (places.Length == 0) return there;
        var elsewhere = new IntervalSet();
        var entered = _entered.Select(c => c.context).ToHashSet();
        foreach (var c in _configs.Elements)
            for (int i = 0; i < c.state.NumberOfTransitions; i++)
            {
                if (c.state.Transition(i) is not { IsEpsilon: false } t || t is NotSetTransition || t.Label is not { } label) continue;
                foreach (int type in label.ToIntegerList())
                    (StandsAt(places, c.state.ruleIndex, c.context, type, entered) ? there : elsewhere).Add(type);
            }
        // Everything the position takes is at those places: the program has written the element (USE FOR), its own gate reports
        // that, and what follows the word is what the element's rule says.
        return elsewhere.IsNil ? elsewhere : there.Subtract(elsewhere);
    }

    /// <summary>Does the token <paramref name="type"/>, taken in <paramref name="rule"/> on the stack <paramref name="stack"/>, stand at one
    /// of <paramref name="places"/>, whichever branch of a merged stack is read? The rules asked are those entered since the
    /// last token (<paramref name="entered"/> holds the stacks before the closure). A rule entered earlier holds a word the
    /// program has written; of it only a place that names the token is asked.</summary>
    private bool StandsAt(EditionPlace[] places, int rule, PredictionContext stack, int type, HashSet<PredictionContext> entered)
    {
        bool enteredBefore = entered.Contains(stack);
        foreach (var p in places)
            if ((p.Rule == rule || p.Rule == EditionPlace.AnyRule) && (p.Token == EditionPlace.AnyToken ? !enteredBefore && p.But != type : p.Token == type)
                && (p.Under == EditionPlace.AnyRule || IsUnder(p.Under, stack, entered)))
                return true;
        return !enteredBefore && EveryCaller(stack, (caller, beneath) => StandsAt(places, caller, beneath, type, entered));
    }

    /// <summary>Is <paramref name="rule"/> on every branch of <paramref name="stack"/>, down to the rule that took the last token?</summary>
    private bool IsUnder(int rule, PredictionContext stack, HashSet<PredictionContext> entered) =>
        !entered.Contains(stack)
        && EveryCaller(stack, (caller, beneath) => caller == rule || IsUnder(rule, beneath, entered));

    /// <summary>Does <paramref name="holds"/> hold of the caller on every branch of <paramref name="stack"/>? False at the bottom of the
    /// stack.</summary>
    private bool EveryCaller(PredictionContext stack, Func<int, PredictionContext, bool> holds)
    {
        if (stack.IsEmpty) return false;
        for (int i = 0; i < stack.Size; i++)
            if (stack.GetReturnState(i) is var returnState
                && (returnState == PredictionContext.EMPTY_RETURN_STATE || !holds(atn.states[returnState].ruleIndex, stack.GetParent(i))))
                return false;
        return true;
    }

    /// <summary>The rules whose user-defined word stands where a format specifies a literal. ISO
    /// §2023:13.10.3 SR2: "constant-name-1 may be used anywhere that a format specifies a literal of the class and category
    /// of constant-name-1". The parse cannot tell a constant-name from another word, so these positions are a literal
    /// OR <c>cobolWord</c>, and the binder substitutes the constant: <c>integerOperand</c>, every <c>integer-n</c> a
    /// format prints, and <c>valueTableSubscript</c>, the table VALUE
    /// clause's subscripts (§2023:13.18.63.3 SR19: "Subscript-1 and subscript-2 shall be integer numeric literals"). The
    /// other literal positions that take a word take a symbolic-character too (a figurative constant, §2023:8.3.3.6.2), a
    /// word COBOL-85 has, so they are not here.</summary>
    private static readonly int[] LiteralWordRules = [CobolParserCore.RULE_integerOperand, CobolParserCore.RULE_valueTableSubscript];

    /// <summary>Does every configuration of <paramref name="configs"/> that takes a user-defined word (IDENTIFIER) take
    /// it in one of the <see cref="LiteralWordRules"/>, so the word can only be a constant-name? The IDENTIFIER edge is
    /// <c>cobolWord</c>'s, so the rule asked is the one each return state of the configuration's context returns to.
    /// False when no configuration takes the word.</summary>
    private static bool EveryWordStandsForALiteral(ATN atn, ATNConfigSet configs)
    {
        bool any = false;
        foreach (var c in configs.Elements)
            for (int i = 0; i < c.state.NumberOfTransitions; i++)
                if (c.state.Transition(i) is { IsEpsilon: false } t && t is not NotSetTransition
                    && t.Label is { } label && label.Contains(CobolLexer.IDENTIFIER))
                {
                    any = true;
                    if (!TakenWhereALiteralIs(atn, c)) return false;
                }
        return any;
    }

    private static bool TakenWhereALiteralIs(ATN atn, ATNConfig c)
    {
        if (c.state.ruleIndex != CobolParserCore.RULE_cobolWord) return Array.IndexOf(LiteralWordRules, c.state.ruleIndex) >= 0;
        if (c.context is not { IsEmpty: false } stack) return false;
        for (int k = 0; k < stack.Size; k++)
            if (stack.GetReturnState(k) is var returnState && (returnState == PredictionContext.EMPTY_RETURN_STATE
                || Array.IndexOf(LiteralWordRules, atn.states[returnState].ruleIndex) < 0))
                return false;
        return true;
    }

    /// <summary>Does the word <paramref name="type"/> change nothing about what the parse admits next?
    /// The optional word of ISO §2023:8.3.2.4.3 ("Within each format, uppercase words that are not underlined
    /// are called optional words and may be specified at the user's option with no effect on the semantics of the
    /// format") is the one whose presence leaves the parse admitting exactly what it admitted without it: after
    /// <c>USAGE IS</c> the usages, as after <c>USAGE</c> minus the <c>IS</c> itself. A word that matters narrows
    /// the continuation or opens more (the <c>WHEN</c> of an EVALUATE selection expects a new selection object after
    /// it). The test is the parse's own, one step of the walk past <paramref name="configs"/>, so no word is listed
    /// here.</summary>
    private bool WordChangesNothing(ATNConfigSet configs, IntervalSet tokens, int type)
    {
        if (!tokens.Contains(type)) return false;
        var without = new IntervalSet();
        without.AddAll(tokens);
        without.Remove(type);
        // A word that can end the statement would have each closure leave every statement around it, so the closure stops at the first token the parse did not admit before.
        (_onlyWithin, _leftIt) = (without, false);
        var after = TokensOf(Step(configs, type));
        _onlyWithin = null;
        return !_leftIt && after.Count > 0 && after.Equals(without);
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
        // The construct may be thousands of lines: all of it but its last token is read without the runtime's simulation.
        var walk = new ResimulationWalk(recognizer, start, closed);
        if (written.Count == 0) return walk;
        var reading = new ReadingWalk(start, closed);
        for (int i = 0; i < written.Count - 1; i++)
            if (!reading.Over(written[i])) return null;
        walk._configs = reading.Configurations();
        return walk.Consume(written[^1]) ? walk : null;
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

    /// <summary>Can some configuration at the walk's position take a token of type <paramref name="ttype"/>?</summary>
    public bool Takes(int ttype) => _configs.Elements.Any(c => TakesToken(c, ttype));

    /// <summary>Can some configuration at the walk's position take a user-defined word as a procedure-name, or as the section-name that
    /// qualifies one?</summary>
    public bool TakesAProcedureName() => _configs.Elements.Any(c => TakesToken(c, CobolLexer.IDENTIFIER)
        && (c.state.ruleIndex == CobolParserCore.RULE_procedureName
            || c.state.ruleIndex == CobolParserCore.RULE_cobolWord
               && Enumerable.Range(0, c.context.Size).Any(i => c.context.GetReturnState(i) is var back && back != PredictionContext.EMPTY_RETURN_STATE
                   && atn.states[back].ruleIndex == CobolParserCore.RULE_procedureName)));

    /// <summary>Does a general format print a token of type <paramref name="ttype"/> at the walk's position: can some configuration
    /// outside every error production take it (<see cref="WithoutErrorProductions"/>)?</summary>
    public bool TakesInAFormat(int ttype) => WithoutErrorProductions(_configs).Elements.Any(c => TakesToken(c, ttype));

    /// <summary>Can the parse at the walk's position take the tokens <paramref name="ttypes"/>, in order? The walk
    /// itself does not move.</summary>
    public bool TakesAll(ReadOnlySpan<int> ttypes)
    {
        var configs = _configs;
        foreach (int ttype in ttypes)
            if ((configs = Step(configs, ttype)).Count == 0) return false;
        return true;
    }

    /// <summary>Every token some configuration at the walk's position can take: the expected set at the offending
    /// token, whatever decision the parser itself was rewound to. Predicate-blind, as the parser's own
    /// <c>GetExpectedTokens</c> is: a text-predicated IDENTIFIER edge is in it whatever word was written.</summary>
    public IntervalSet Expected() => TokensOf(_configs);

    private static IntervalSet TokensOf(ATNConfigSet configs)
    {
        var expected = new IntervalSet();
        foreach (var c in configs.Elements)
            for (int i = 0; i < c.state.NumberOfTransitions; i++)
                if (c.state.Transition(i) is { IsEpsilon: false } t && t.Label is { } label && t is not NotSetTransition)
                    expected.AddAll(label);
        return expected;
    }

    /// <summary>Does this walk evaluate the predicates its closures meet (<see cref="AdmittedAt"/>)?</summary>
    private readonly bool _evaluatesPredicates;

    /// <summary>The index of the token before which this walk evaluates no predicate all the same, or -1.</summary>
    private readonly int _blindAt = -1;

    /// <summary>The words the refusing predicates of the last closure tested: the context words the format prints
    /// at the position that closure precedes. Null for a walk that evaluates no predicate.</summary>
    private SortedSet<string>? _closureWords;

    private readonly List<(string Word, bool Matched)> _tested = [];

    /// <summary>A predicate met by a closure of <see cref="AdmittedAt"/>'s walk, evaluated at the token the closure
    /// precedes through the parser base's one word funnel (<see cref="WordPredicates.EvaluateTestingWords"/>).
    /// A predicate that refuses the token with no word of it matching is a word predicate the token is not a word of,
    /// and its words are the ones the position prints there. One that refuses although a word matched (a negated
    /// predicate, <c>{!…Ahead()}?</c>, or a word whose following tokens are wrong, MEMORY without SIZE) names no word
    /// the position admits. A precedence or context-dependent predicate is not evaluated (it reads the parser's own
    /// rule state, which is not the token's): its path stays open, as every path of the other walks does.</summary>
    protected override bool EvalSemanticContext(SemanticContext pred, ParserRuleContext parserCallStack, int alt, bool fullCtx)
    {
        if (!_evaluatesPredicates || startIndex == _blindAt || pred is not SemanticContext.Predicate { isCtxDependent: false }
            || parser is not CobolParserCoreBase wordFunnel)
            return true;
        _tested.Clear();
        bool holds = wordFunnel.Words.EvaluateTestingWords(
            () => base.EvalSemanticContext(pred, parserCallStack, alt, fullCtx), startIndex, _tested);
        if (!holds && !_tested.Exists(w => w.Matched))
            foreach (var (word, _) in _tested) _closureWords?.Add(word);
        return holds;
    }

    /// <summary>The names of every rule open at the walk's position: entered before it and not complete. Read off the
    /// configurations that took the token before the position (<see cref="_entered"/>): the rule of each one's state
    /// and of every frame on its stack, over all of its paths, where that invocation can still take a token of its
    /// own (<see cref="Continues"/>). The rule invocation stack at the offending token, for the hints that ask
    /// whether a construct is open there.
    /// <para>Never the closed configurations at the position, and never a complete invocation.
    /// The closure at the position enters every rule that may begin there, the rule of every statement
    /// where a statement may begin among them, and none of those has taken a token; and the statement whose
    /// terminator was the token before stands complete at its rule's end. Counted as open, either would put an
    /// <c>ifStatement</c> on the stack of a stray END-IF (after a complete MOVE; after <c>IF … IF … END-IF END-IF</c>),
    /// which would then find its IF and lose hint 13's COBOL0306: an explicit scope terminator pairs only with an
    /// unterminated statement (ISO §2023:14.5.3.2). The parser's own stack, read where it stands at the token, holds
    /// neither: it enters the one rule its prediction chose, and a rule it completes it returns from.</para></summary>
    public string[] OpenRuleNames()
    {
        var rules = new HashSet<int>();
        var seen = new HashSet<PredictionContext>();
        var work = new Stack<PredictionContext>();
        foreach (var c in _entered)
        {
            if (Continues(c.state)) rules.Add(c.state.ruleIndex);
            work.Push(c.context);
        }
        while (work.TryPop(out var stack))
        {
            if (!seen.Add(stack)) continue;
            for (int i = 0; i < stack.Size; i++)
            {
                int returnState = stack.GetReturnState(i);
                if (returnState == PredictionContext.EMPTY_RETURN_STATE) continue;
                if (Continues(atn.states[returnState])) rules.Add(atn.states[returnState].ruleIndex);
                work.Push(stack.GetParent(i));
            }
        }
        return [.. rules.Select(r => CobolParserCore.ruleNames[r])];
    }

    /// <summary>Is <paramref name="own"/>, a rule context on the parser's real invocation stack, open at the walk's position on some path at
    /// a place where its rule cannot end: does its rule-local next set lack the rule's end? The frames are those
    /// <see cref="OpenRuleNames"/> reads. A PERFORM before its END-PERFORM is one; an IF whose END-IF stands in brackets is open there too,
    /// and may end.</summary>
    public bool IsUnfinished(ParserRuleContext own)
    {
        bool StandsIn(ATNState state, PredictionContext stack) => state.ruleIndex == own.RuleIndex
            && !atn.NextTokens(state).Contains(TokenConstants.EPSILON) && OwnContexts(stack).Contains(own);
        var seen = new HashSet<PredictionContext>();
        var work = new Stack<PredictionContext>();
        foreach (var c in _entered)
        {
            if (StandsIn(c.state, c.context)) return true;
            work.Push(c.context);
        }
        while (work.TryPop(out var stack))
        {
            if (!seen.Add(stack)) continue;
            for (int i = 0; i < stack.Size; i++)
            {
                int returnState = stack.GetReturnState(i);
                if (returnState == PredictionContext.EMPTY_RETURN_STATE) continue;
                if (StandsIn(atn.states[returnState], stack.GetParent(i))) return true;
                work.Push(stack.GetParent(i));
            }
        }
        return false;
    }

    /// <summary>Can a rule invocation standing at <paramref name="state"/> still take a token of its own: does its
    /// rule-local next set (which the ATN caches) hold a token, not only the rule's end (EPSILON)?</summary>
    private bool Continues(ATNState state)
    {
        var next = atn.NextTokens(state);
        return next.Count > (next.Contains(TokenConstants.EPSILON) ? 1 : 0);
    }

    /// <summary>The empty-block test asks the parse, not the expected set. The statement whose
    /// required imperative-statement is empty at the walk's position, named for the message (<c>IF</c>,
    /// <c>SEARCH ALL</c>), or null when no block is empty there.
    /// <para>A block is empty exactly when one statement written here would let <paramref name="offending"/> follow:
    /// the walk steps each configuration that can begin a statement over a CONTINUE (the no-operation statement,
    /// §2023:14.9.9.1, whose general format §2023:14.9.9.2 is the one word) and asks whether the closed result takes the offending token. A block that already holds
    /// a statement could end where it stands, so a token that may follow one more statement may follow it now and
    /// would not have failed; a token that may follow no statement at all (<c>OF</c> in <c>IF LENGTH OF X</c>, the
    /// NOT of <c>IF A NOT &lt;&gt; B</c>) is a fault of what was written, not a missing statement. An expected-set
    /// test (the set holds every statement start and the token is none) is true of both, and of the
    /// position after a complete statement too.</para>
    /// <para>The name is read off the stack of the configuration that passes: the frame that returns from
    /// <c>statementBlock</c> into its caller, then the first enclosing rule named <c>…Statement</c>, so an ON SIZE
    /// ERROR or AT END phrase is named by its statement. Each stack path is tested on its own, so a merged stack
    /// names the construct whose block the token actually follows.</para></summary>
    public string? EmptyBlockOwner(int offending)
    {
        foreach (var c in _configs.Elements)
        {
            if (c.state.ruleIndex != CobolParserCore.RULE_continueStatement || !TakesToken(c, CobolLexer.CONTINUE)) continue;
            foreach (var (branch, owner) in BlockPaths(c.context, [], inBlock: false))
            {
                var written = Close([new ATNConfig(c.state, c.alt, branch)]);
                if (Step(written, CobolLexer.CONTINUE).Elements.Any(a => TakesToken(a, offending)))
                    return owner;
            }
        }
        return null;
    }

    private ATNConfigSet Step(ATNConfigSet configs, int ttype) => Close(Move(configs, ttype));

    /// <summary>Every configuration of <paramref name="configs"/> moved over one token of type
    /// <paramref name="ttype"/>, not yet closed.</summary>
    private List<ATNConfig> Move(ATNConfigSet configs, int ttype)
    {
        var moved = new List<ATNConfig>();
        foreach (var c in configs.Elements)
            for (int i = 0; i < c.state.NumberOfTransitions; i++)
                if (GetReachableTarget(c.state.Transition(i), ttype) is { } target)
                    moved.Add(new ATNConfig(c, target));
        return moved;
    }

    private bool TakesToken(ATNConfig c, int ttype)
    {
        for (int i = 0; i < c.state.NumberOfTransitions; i++)
            if (GetReachableTarget(c.state.Transition(i), ttype) is not null) return true;
        return false;
    }

    /// <summary>The paths of a CONTINUE configuration's <paramref name="stack"/> on which the CONTINUE would begin a
    /// statement directly in a <c>statementBlock</c> (frames <c>statement</c>, then <c>statementBlock</c>), each as
    /// the single-path stack down to the frame of the statement that owns the block, above the merged remainder,
    /// with that statement's name. <paramref name="above"/> holds the return states walked so far, innermost
    /// first; a path at a sentence or any other statement list is not a block and yields nothing.</summary>
    private IEnumerable<(PredictionContext Branch, string Owner)> BlockPaths(PredictionContext stack,
        List<int> above, bool inBlock)
    {
        if (above.Count > MaxOwnerFrames) yield break;
        for (int i = 0; i < stack.Size; i++)
        {
            int returnState = stack.GetReturnState(i);
            if (returnState == PredictionContext.EMPTY_RETURN_STATE) continue;
            int ruleIndex = atn.states[returnState].ruleIndex;
            string rule = CobolParserCore.ruleNames[ruleIndex];
            bool nowInBlock = inBlock;
            if (!inBlock)
            {
                if (ruleIndex == CobolParserCore.RULE_statementBlock) nowInBlock = true;
                else if (ruleIndex != CobolParserCore.RULE_statement || above.Count > 0) continue;
            }
            else if (rule.EndsWith(ParserGrammarFacts.StatementSuffix, StringComparison.Ordinal))
            {
                PredictionContext branch = SingletonPredictionContext.Create(stack.GetParent(i), returnState);
                for (int k = above.Count - 1; k >= 0; k--) branch = SingletonPredictionContext.Create(branch, above[k]);
                yield return (branch, StatementNames.OfRule(rule));
                continue;
            }
            above.Add(returnState);
            foreach (var found in BlockPaths(stack.GetParent(i), above, nowInBlock)) yield return found;
            above.RemoveAt(above.Count - 1);
        }
    }

    /// <summary>How far above a statement block its owning statement may stand: the block's caller is the statement
    /// itself or one phrase rule of it (an ON SIZE ERROR, AT END or WHEN rule), so a path that has not met one
    /// within this many frames is not a block's.</summary>
    private const int MaxOwnerFrames = 8;
    /// <summary>The stack of each rule context on the parser's real invocation stack: a configuration whose stack is
    /// one of these stands in the parser's own context, not in a rule the walk entered.</summary>
    private readonly Dictionary<PredictionContext, RuleContext> _own = [];

    private readonly Dictionary<PredictionContext, int> _frames = [];

    /// <summary>The configurations at the walk's position, closed: every state with a token edge the position can
    /// reach, each with its whole stack.</summary>
    private ATNConfigSet _configs;

    /// <summary>The configurations <see cref="_configs"/> was closed from: those that took the last token (or the
    /// walk's start, before any): the rules the walk had entered before its position, never one the closure entered
    /// at it (<see cref="OpenRuleNames"/>).</summary>
    private List<ATNConfig> _entered;

    /// <summary>A walk from ATN state <paramref name="start"/> inside the rule context <paramref name="context"/> on
    /// the parser's real invocation stack. It never predicts, so it never reads a DFA: the base constructor only
    /// stores the array it is given, and an empty one of the parser's size keeps the walk from touching the parser's
    /// shared DFA cache at all.
    /// <para>With <paramref name="evaluateBefore"/> the walk evaluates the predicates its closures meet, the first
    /// closure's at that token (<see cref="AdmittedAt"/>). With <paramref name="skipsErrorProductions"/> its
    /// closures hold no configuration inside an error production (<see cref="WithoutErrorProductions"/>).</para></summary>
    private ResimulationWalk(Parser parser, ATNState start, RuleContext context, IToken? evaluateBefore = null,
        bool skipsErrorProductions = false, IToken? blindAt = null)
        : base(parser, parser.Atn, new DFA[parser.Atn.NumberOfDecisions], new PredictionContextCache())
    {
        mergeCache = new MergeCache();
        _skipsErrorProductions = skipsErrorProductions;
        if (evaluateBefore is not null)
        {
            (_evaluatesPredicates, input) = (true, (ITokenStream)parser.InputStream);
            _blindAt = blindAt?.TokenIndex ?? -1;
            startIndex = evaluateBefore.TokenIndex;
        }
        for (RuleContext? c = context; c is not null; c = c.Parent)
            _own.TryAdd(PredictionContext.FromRuleContext(atn, c), c);
        _entered = [new ATNConfig(start, 1, PredictionContext.FromRuleContext(atn, context))];
        _configs = Close(_entered);
    }

    /// <summary>A walk from the ATN positions <paramref name="seeds"/> (each with its own stack), in no rule context of the
    /// parser: <see cref="AfterABlockOf"/>. It never predicts either (see the constructor above).</summary>
    private ResimulationWalk(Parser parser, List<ATNConfig> seeds, bool skipsErrorProductions = false)
        : base(parser, parser.Atn, new DFA[parser.Atn.NumberOfDecisions], new PredictionContextCache())
    {
        mergeCache = new MergeCache();
        _skipsErrorProductions = skipsErrorProductions;
        _entered = seeds;
        _configs = Close(_entered);
    }

    /// <summary>Does this walk leave the error productions out of what it takes?</summary>
    private readonly bool _skipsErrorProductions;

    /// <summary>The configurations of <paramref name="closed"/> that stand in a rule of a general format: a walk that
    /// skips the error productions (<see cref="_skipsErrorProductions"/>) drops each configuration inside one, so a
    /// token is taken only where a general format prints it. A residue run takes any word, and without this the walk
    /// would take the head of every entry. A configuration stands inside one where its stack returns into one: the production is
    /// written through rules of its own and of the literals (<c>residueOpening</c>, <c>quotedLiteral</c>), so the state's rule
    /// does not tell. The ATN's own closure is not overridable, so the configurations are dropped after it, before any token is
    /// stepped over them.</summary>
    private ATNConfigSet WithoutErrorProductions(ATNConfigSet closed)
    {
        var kept = new ATNConfigSet(fullCtx: true);
        foreach (var c in closed.Elements)
            if (!ClosedFormats.IsErrorProduction(c.state.ruleIndex) && OutsideErrorProductions(c.context) is { } stack)
                kept.Add(ReferenceEquals(stack, c.context) ? c : new ATNConfig(c, c.state, stack), mergeCache);
        return kept;
    }

    /// <summary>The paths of <paramref name="stack"/> that return into no error production, or null where every path does.</summary>
    private PredictionContext? OutsideErrorProductions(PredictionContext stack)
    {
        if (_outside.TryGetValue(stack, out var known)) return known;
        var parents = new List<PredictionContext?>();
        var returns = new List<int>();
        bool whole = true;
        for (int i = 0; i < stack.Size; i++)
        {
            int returnState = stack.GetReturnState(i);
            bool isRoot = returnState == PredictionContext.EMPTY_RETURN_STATE;
            var parent = isRoot || ClosedFormats.IsErrorProduction(atn.states[returnState].ruleIndex) ? null
                : OutsideErrorProductions(stack.GetParent(i));
            if (!isRoot && parent is null) { whole = false; continue; }
            whole &= isRoot || ReferenceEquals(parent, stack.GetParent(i));
            parents.Add(parent);
            returns.Add(returnState);
        }
        return _outside[stack] = whole ? stack
            : returns.Count == 0 ? null
            : returns.Count == 1 ? SingletonPredictionContext.Create(parents[0], returns[0])
            : new ArrayPredictionContext([.. parents], [.. returns]);
    }

    private readonly Dictionary<PredictionContext, PredictionContext?> _outside = [];

    /// <summary>Step every configuration over one token of type <paramref name="ttype"/> and close the result;
    /// false when none can take it, and the walk then stays where it was. A walk that evaluates predicates
    /// evaluates the closure's at <c>startIndex</c>, which <see cref="AdmittedAt"/> sets to the token that follows.</summary>
    public bool Consume(int ttype)
    {
        var moved = Move(_configs, ttype);
        if (moved.Count == 0) return false;
        (_entered, _configs) = (moved, Close(moved));
        return true;
    }

    /// <summary>The tokens a closure may come to, null for any; it stops, and <see cref="_leftIt"/> says so, at a state that takes another.</summary>
    private IntervalSet? _onlyWithin;

    private bool _leftIt;

    private ATNConfigSet Close(IEnumerable<ATNConfig> seeds)
    {
        var closed = new ATNConfigSet(fullCtx: true);
        var reached = new HashSet<Place>();
        if (_evaluatesPredicates) _closureWords = new SortedSet<string>(StringComparer.Ordinal);
        foreach (var c in seeds)
            Reach(c, closed, reached, _evaluatesPredicates, depth: 0);
        return _skipsErrorProductions ? WithoutErrorProductions(closed) : closed;
    }

    /// <summary>The end of a rule the closure has gone over with one stack, <paramref name="Depth"/> rules in from the configuration it began at, -1 in every rule around that one. The stacks are compared as objects: the ones the closure
    /// pops to are parts of the merged graph.</summary>
    private readonly record struct Place(int State, PredictionContext Stack, int Alternative, int Depth, bool Predicates)
    {
        public bool Equals(Place other) => ReferenceEquals(Stack, other.Stack) && (State, Alternative, Depth, Predicates) == (other.State, other.Alternative, other.Depth, other.Predicates);

        public override int GetHashCode() => HashCode.Combine(State, System.Runtime.CompilerServices.RuntimeHelpers.GetHashCode(Stack), Alternative, Depth, Predicates);
    }

    /// <summary>Adds to <paramref name="closed"/> what <paramref name="config"/> reaches without a token in full context. The paths of a nest meet where a rule ends, so each such place is gone over once. A predicate is asked where the runtime asks it: in the rule the
    /// closure began in (<paramref name="depth"/> 0) and, for one that reads no context, everywhere.</summary>
    private void Reach(ATNConfig config, ATNConfigSet closed, HashSet<Place> reached, bool predicates, int depth)
    {
        if (_onlyWithin is not null && _leftIt) return;
        if (config.state is RuleStopState)
        {
            if (!reached.Add(new Place(config.state.stateNumber, config.context, config.alt, depth, predicates))) return;
            for (int i = 0; i < config.context.Size; i++)
                if (config.context.GetReturnState(i) == PredictionContext.EMPTY_RETURN_STATE)
                    closed.Add(new ATNConfig(config, config.state, EmptyPredictionContext.Instance), mergeCache);
                else
                    Reach(new ATNConfig(atn.states[config.context.GetReturnState(i)], config.alt, config.context.GetParent(i), config.semanticContext), closed, reached, predicates, Math.Max(depth, 0) - 1);
            return;
        }
        if (!config.state.OnlyHasEpsilonTransitions)
        {
            closed.Add(config, mergeCache);
            if (_onlyWithin is not null && !IsWithin(_onlyWithin, config.state)) _leftIt = true;
        }
        for (int i = 0; i < config.state.NumberOfTransitions; i++)
        {
            var step = config.state.Transition(i);
            bool asks = predicates && step is not Antlr4.Runtime.Atn.ActionTransition;
            if (GetEpsilonTarget(config, step, asks, inContext: depth == 0, fullCtx: true, treatEofAsEpsilon: false) is { } target)
                Reach(target, closed, reached, asks, step is Antlr4.Runtime.Atn.RuleTransition && depth >= 0 ? depth + 1 : depth);
        }
    }

    private static bool IsWithin(IntervalSet tokens, ATNState state)
    {
        for (int i = 0; i < state.NumberOfTransitions; i++)
            if (state.Transition(i) is { IsEpsilon: false } t && t is not NotSetTransition && t.Label is { } label && label.Subtract(tokens).Count > 0) return false;
        return true;
    }

    /// <summary>What the closed configurations show at the refused token: every call of the error production on a
    /// stack (the list rule that made it, at that list's depth, the parser's own call included),
    /// and, at every period edge in the parser's own context, the tokens that may follow the period.</summary>
    public ResidueProbe Probe()
    {
        var probe = new ResidueProbe();
        var searched = new HashSet<(PredictionContext, int)>();
        foreach (var c in _configs.Elements)
        {
            FindProductionCalls(c.context, c.state.ruleIndex, probe, searched);
            for (int i = 0; i < c.state.NumberOfTransitions; i++)
            {
                var t = c.state.Transition(i);
                if (t.IsEpsilon || t is NotSetTransition || t.Label?.Contains(CobolLexer.DOT) != true) continue;
                foreach (var own in OwnContexts(c.context))
                    probe.AfterPeriod.AddAll(atn.NextTokens(t.target, own));
            }
        }
        return probe;
    }

    /// <summary>Walk <paramref name="stack"/> down from a configuration in rule <paramref name="rule"/>: where a
    /// frame returns from the error production, the rule it returns into is the list that called it.</summary>
    private void FindProductionCalls(PredictionContext stack, int rule, ResidueProbe probe,
        HashSet<(PredictionContext, int)> searched)
    {
        if (!searched.Add((stack, rule))) return;
        for (int i = 0; i < stack.Size; i++)
        {
            int returnState = stack.GetReturnState(i);
            if (returnState == PredictionContext.EMPTY_RETURN_STATE) continue;
            int caller = atn.states[returnState].ruleIndex;
            var beneath = stack.GetParent(i);
            if (ClosedFormats.IsErrorProduction(rule)) probe.Found(caller, rule, Frames(beneath) + 1);
            FindProductionCalls(beneath, caller, probe, searched);
        }
    }

    /// <summary>The number of frames on the longest stack <paramref name="stack"/> stands for.</summary>
    private int Frames(PredictionContext stack)
    {
        if (stack.IsEmpty) return 0;
        if (_frames.TryGetValue(stack, out int frames)) return frames;
        frames = 0;
        for (int i = 0; i < stack.Size; i++)
            if (stack.GetReturnState(i) != PredictionContext.EMPTY_RETURN_STATE)
                frames = Math.Max(frames, 1 + Frames(stack.GetParent(i)));
        _frames[stack] = frames;
        return frames;
    }

    /// <summary>The parser's own rule contexts <paramref name="stack"/> stands in: a merged stack may hold one of
    /// them beside stacks the walk built.</summary>
    private IEnumerable<RuleContext> OwnContexts(PredictionContext stack)
    {
        if (_own.TryGetValue(stack, out var whole)) { yield return whole; yield break; }
        for (int i = 0; i < stack.Size; i++)
        {
            int returnState = stack.GetReturnState(i);
            var branch = returnState == PredictionContext.EMPTY_RETURN_STATE
                ? EmptyPredictionContext.Instance
                : SingletonPredictionContext.Create(stack.GetParent(i), returnState);
            if (_own.TryGetValue(branch, out var own)) yield return own;
        }
    }
}

/// <summary>What a position admits at a token (<see cref="ResimulationWalk.AdmittedAt"/>): the tokens its
/// configurations take with their predicates evaluated there, and the context words the refusing text predicates
/// tested; <c>WordChangesNothing</c> says whether a word of the set is an optional word, one after
/// which the walk admits exactly the set without it. <c>WordsStandForLiterals</c> says that every
/// configuration taking a user-defined word takes it where a format specifies a literal, so the word is a
/// constant-name. <c>TakenOnlyAt</c> gives the tokens the position takes at the given places alone.
/// <c>RefusesTheReservedWord</c> says that the token is a reserved word which every path of the position
/// refuses by a predicate: the tokens are then what the position takes in its place (<see cref="OffendingPosition.Admitted"/>).</summary>
internal readonly record struct Admitted(IntervalSet Tokens, IReadOnlyCollection<string> Words,
    Func<int, bool> WordChangesNothing, bool WordsStandForLiterals, Func<EditionPlace[], IntervalSet> TakenOnlyAt,
    bool RefusesTheReservedWord);

/// <summary>What the final closure of a walk made for <see cref="ClosedFormatResidues.ClosedFormatResidue"/> found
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
