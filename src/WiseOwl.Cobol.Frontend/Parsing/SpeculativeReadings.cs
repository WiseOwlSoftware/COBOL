// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Atn;
using Antlr4.Runtime.Dfa;
using Antlr4.Runtime.Misc;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>The questions the grammar itself answers about a run of tokens: a speculative parse of a copy of them, over the grammar's own
/// ATN, that leaves the outer parse untouched. The entry-name predicate, the statement readings of a syntax error and the entry whose
/// name is a reserved word ask it (<see cref="CobolParserCoreBase.Readings"/>).</summary>
internal sealed class SpeculativeReadings(CobolParserCoreBase parser)
{
    private ITokenStream TokenStream => parser.TokenStream;

    /// <summary>A new pass asks again.</summary>
    internal void Reset() => _entryClauseProbe = null;

    /// <summary>The entry-name slot yields to the clause a reserved word begins, the
    /// predicate on the optional entry-name of every entry whose name slot admits a reservation-gated word:
    /// <c>dataDescriptionEntry</c>, <c>reportGroupEntry</c>, whose §2023:13.15.2 format prints the same
    /// <c>[ entry-name-clause ]</c> and <c>[ USAGE IS ] { DISPLAY | NATIONAL }</c>, and <c>screenDescriptionEntry</c>
    /// (§2023:13.17.2). Each entry passes the rule that reads the
    /// rest of it as <paramref name="bodyRule"/> (<c>dataDescriptionBody</c>, <c>reportGroupBody</c>, <c>screenDescriptionBody</c>), a rule followed by
    /// the period alone (<c>ReadingParsesFollowDriftTests</c>). ISO §2023:13.16.3 SR4: "If no entry-name clause
    /// is specified, it is as though the filler format of the entry-name clause were specified"; §2023:13.18.60.2 prints
    /// <c>[ USAGE IS ]</c> as optional, so <c>05 NATIONAL PIC N(3).</c> is a conforming unnamed USAGE NATIONAL item
    /// wherever §2023:8.9 reserves NATIONAL, and there §2023:8.3.2.1 SR1 ("Reserved words shall not be used as user-defined
    /// words") leaves the entry-name reading illegal. So the name reading is refused exactly when the lookahead is a
    /// reservation-gated word §2023:8.9 reserves at this edition AND the rest of the entry parses as its clauses; when it
    /// does not (`05 DEFAULT PIC X.`), the name reading stands and the funnel's COBOL0901 names the word.
    /// <para>The test is <see cref="EditionWordPredicates.ReservedGatedWord"/>, never <see cref="EditionWordPredicates.userWordHere"/>: the migration mode admits a
    /// word an edition added as a user word, but a source conforming to the targeted edition has one reading, and
    /// <c>--permissive</c> never changes the meaning of conforming source (`05 BIT PIC 1(8).` under --permissive at
    /// 2023 must not become an 8-byte item named BIT).</para>
    /// <para>The clause reading is asked of the grammar itself (<see cref="ReadingParses(int, IToken?)"/>), never of a list,
    /// so a context-sensitive word that begins a clause of the entry (<c>05 BELL LINE 1 …</c>, a screen item with no name) is the
    /// clause by §2023:8.10, and every gated word that begins a clause, every USAGE keyword (BINARY-LONG, FLOAT-LONG, PROGRAM-POINTER …),
    /// ALIGNED, BASED, GROUP-USAGE, is covered by construction. It runs only for a context-sensitive word or a gated word
    /// §2023:8.9 reserves here at the head of an entry; the latter conforming source writes only as an unnamed clause.</para></summary>
    internal bool entryNameHere(int bodyRule)
    {
        if (TokenStream.LT(1) is not { } word || parser.EditionWords.ReservedGatedWord(word) is null && !ContextWordBegins(bodyRule, word)) return true;
        if (_entryClauseProbe is { } p && p.Index == word.TokenIndex && p.Rule == bodyRule) return !p.Parses;
        bool parses = ReadingParses(bodyRule);
        _entryClauseProbe = (word.TokenIndex, bodyRule, parses);
        return !parses;
    }

    /// <summary>Is <paramref name="word"/> a context-sensitive word of the edition that <paramref name="rule"/> can begin with as a keyword? The
    /// error productions take any word as a name, so the entry's rest parsing is no answer by itself: <c>01 BELL PIC X.</c> in the
    /// WORKING-STORAGE SECTION is an item named BELL.</summary>
    private bool ContextWordBegins(int rule, IToken word) =>
        word.Type != CobolLexer.IDENTIFIER && parser.ContextWords.ContextWordOf(word) is not null
        && ParserGrammarFacts.KeywordFollows(parser.Interpreter.atn, parser.Interpreter.atn.ruleToStartState[rule], null, word.Type);

    private (int Index, int Rule, bool Parses)? _entryClauseProbe;

    /// <summary>What the tokens from a verb say about the statement that verb would begin
    /// (<see cref="ReadStatementAt"/>).</summary>
    internal enum StatementReading
    {
        /// <summary>No statement was written there: the token begins none, or the reading stops at the very token after
        /// the verb (<c>ADD TO W-X</c>, <c>GOBACK TO W-X</c>), which shows nothing was written beyond the word.</summary>
        None,

        /// <summary>A complete statement, followed by the period, a statement, a scope terminator or a phrase of the
        /// enclosing statement.</summary>
        Complete,

        /// <summary>The verb and at least one more token, and the statement stops before it is whole, wherever that is: at the sentence's end or at a token a statement may be followed by (the next
        /// statement's verb, a scope terminator), a statement written with an operand missing (<c>ADD 1 TO.</c>,
        /// <c>DISPLAY W-Y UPON.</c>, <c>ADD 1 TO</c> then <c>DISPLAY W-Y.</c>); or at a token no statement is followed by,
        /// whether the grammar refuses it there or the tokens before it already parse as a statement (<c>ADD 1 FROM W-Y.</c>:
        /// <c>ADD 1</c> parses, and FROM follows no statement), a statement with a stray word of its own. How far it went
        /// is the one measure the caller weighs, not where it stopped.</summary>
        Faulted,
    }

    /// <summary>What statement does the word <paramref name="from"/> begin, as written (<see cref="CobolErrorStrategy"/>)? The question that tells a reserved verb written as an operand from one that
    /// correctly begins the next statement after an incomplete one (<c>MOVE W-X TO</c> then <c>RECEIVE FROM W-X GIVING W-Y
    /// W-N</c>): the syntax error falls AT the verb either way, and only the statement reading tells them apart. A complete
    /// reading (<see cref="ReadingParses(int, IToken?)"/>) is the next statement, read as written, and the error is the
    /// missing receiver. A reading <see cref="StatementReading.Faulted"/> (the verb and one token or more, then the sentence's
    /// end, a token a statement may be followed by, or a token no statement is followed by) is a statement with a fault
    /// of its own (<c>ADD 1 TO.</c>, <c>ADD 1 TO DISPLAY W-Y.</c>, <c>ADD 1 FROM W-Y.</c>): the caller weighs it against the
    /// word read as a name, which a statement that merely lacks its tail does not exclude (<c>DISPLAY RECEIVE W-X.</c> is a
    /// DISPLAY of two operands) and which a statement that merely parses as a prefix does not either:
    /// GOBACK alone, or VALIDATE, RAISE and FREE with one operand, parse in <c>MOVE GOBACK TO W-X</c> and
    /// <c>ADD VALIDATE W-N TO W-N</c>, and it is the extent that shows the word was an operand there: the name reading takes
    /// the whole sentence, the statement reading two tokens. A reading that stops at the very token
    /// after the verb (<c>ADD TO W-X</c> in <c>MOVE ADD TO W-X.</c>) shows nothing was written beyond the word, and it stood
    /// for the operand the report names. <paramref name="from"/> is the offending
    /// token, never the parser's lookahead: a failed prediction reports a token the parser has not reached
    /// (<c>MOVE CONTINUE TO W-X</c> fails at CONTINUE while the parser stands at MOVE). A token no statement begins with
    /// answers <see cref="StatementReading.None"/> without a parse. <paramref name="tokensTaken"/> is how far a
    /// <see cref="StatementReading.Faulted"/> reading went (the verb and the tokens after it that it took, up to the one
    /// it stopped at), the extent the caller weighs against the extent of the other reading of the word;
    /// 0 for every other answer. Read-only.</summary>
    internal StatementReading ReadStatementAt(IToken from, out int tokensTaken)
    {
        tokensTaken = 0;
        if (!ParserGrammarFacts.StatementOpeners.Contains(from.Type)) return StatementReading.None;
        if (ReadingParses(CobolParserCore.RULE_statement, from, out int stoppedAfter, out bool stray)) return StatementReading.Complete;
        if (stoppedAfter < 2) return StatementReading.None;
        // A stop at a token no statement is followed by is evidence for the operand reading only where that token is the
        // sentence's own continuation (below); otherwise it is the statement's stray word.
        if (stray && SentenceReadsWithOneOperandFor(from, stoppedAfter)) return StatementReading.None;
        tokensTaken = stoppedAfter;
        return StatementReading.Faulted;
    }

    /// <summary>Does the sentence need the token a statement reading stopped at? A statement
    /// reading whose tokens parse as a prefix of a statement and stop at a token no statement is followed by shows the
    /// statement's own fault only when that token belongs to nothing else the sentence writes. <c>MOVE FREE W-X TO W-Y.</c>:
    /// <c>FREE W-X</c> is a statement, and TO is the MOVE's own phrase, so the sentence reads whole with the statement's
    /// <paramref name="taken"/> tokens as one operand (<c>MOVE X TO W-Y.</c>): FREE is the operand that stood there
    /// (as in <c>ADD VALIDATE W-N TO W-N.</c>, <c>IF VALIDATE W-N = 1 …</c>). <c>MOVE W-X TO ADD 1 FROM
    /// W-Y.</c>: no reading of the sentence has a place for the FROM (<c>MOVE W-X TO X FROM W-Y.</c> is refused) so the
    /// stray word is the ADD statement's, and the ADD begins the next statement. A sentence the parse cannot place
    /// (<paramref name="from"/> is outside any sentence) keeps the operand reading, which this question only ever
    /// narrows. Read-only.</summary>
    private bool SentenceReadsWithOneOperandFor(IToken from, int taken)
    {
        IToken? first = null;
        for (var ctx = parser.Context; ctx is not null; ctx = ctx.Parent as ParserRuleContext)
            if (ctx.RuleIndex == CobolParserCore.RULE_sentence) { first = ctx.Start; break; }
        if (first is null || first.TokenIndex > from.TokenIndex) return true;
        var span = TokenSpan.Sentence(TokenStream, first.TokenIndex, from.TokenIndex).ConvertAll(t => (IToken)new CommonToken(t));
        // The copies keep the originals' stream indexes until the interpreter's stream renumbers them.
        int at = span.FindIndex(t => t.TokenIndex == from.TokenIndex);
        if (at < 0 || at + taken > span.Count) return true;
        // the statement reading's tokens collapse to the one operand they may stand for
        ((CommonToken)span[at]).Type = CobolLexer.IDENTIFIER;
        span.RemoveRange(at + 1, taken - 1);
        return Reading(span, CobolParserCore.RULE_sentence, out _) is { Next: TokenConstants.EOF };
    }

    /// <summary>Whether the tokens from <paramref name="from"/> (the lookahead when null) begin a complete reading of the rule <paramref name="rule"/>
    /// within the sentence: they parse as the rule, and the reading ends at the separator period or at a token that can
    /// follow the rule somewhere in the grammar (its context-free follow set, <see cref="ParserGrammarFacts.FollowSet"/>, read off the
    /// generated ATN, so a construct the grammar gains is covered by construction). A reading that stops at any other
    /// token parsed only a prefix of what is written, and the token it stopped at is the one the outer parse would
    /// refuse next. For the no-entry-name reading of <see cref="entryNameHere"/> (<c>dataDescriptionBody</c>, <c>reportGroupBody</c> or <c>screenDescriptionBody</c>,
    /// each followed by the period alone) that is every token up to the period; for one statement of a sentence
    /// (<see cref="ReadStatementAt"/>) it is the statement up to the next statement, a scope
    /// terminator, a phrase of the enclosing statement or the period. A speculative parse by a
    /// <see cref="ParserInterpreter"/> over this grammar's ATN on a copy of the tokens up to the period, so the outer
    /// parse's stream, prediction and actions are untouched. The interpreter evaluates every semantic predicate as
    /// true, which only ever widens the reading: the authoritative parse that follows still applies them.
    /// Read-only.</summary>
    private bool ReadingParses(int rule, IToken? from = null) => ReadingParses(rule, from, out _, out _);

    /// <summary><see cref="ReadingParses(int, IToken?)"/>, and where the reading does not parse completely, how many tokens
    /// from <paramref name="from"/> it took before it stopped (<paramref name="stoppedAfter"/>): the refused token's
    /// position when the grammar refuses the tokens there (at the end of the sentence or at any token), or the length of the
    /// prefix that parsed when the token after it is one the rule is never followed by (<c>ADD 1</c> in <c>ADD 1 FROM
    /// W-Y</c>); -1 where it parsed, or the refusal names no token. The caller judges what the extent
    /// means (<see cref="ReadStatementAt"/>). <paramref name="stray"/> is true where it stopped at a token that follows
    /// the rule nowhere in the grammar (not the end of the sentence, not a token of the rule's <see cref="ParserGrammarFacts.FollowSet"/>).</summary>
    private bool ReadingParses(int rule, IToken? from, out int stoppedAfter, out bool stray)
    {
        stoppedAfter = -1;
        stray = false;
        // The sentence's tokens from the reading's first, its separator period left out: the rule is read up to it.
        int start = (from ?? TokenStream.LT(1)).TokenIndex;
        var tokens = TokenSpan.Sentence(TokenStream, start, start).ConvertAll(t => (IToken)new CommonToken(t));
        if (tokens is [.., var period] && TokenSpan.EndsSentence(period)) tokens.RemoveAt(tokens.Count - 1);
        if (Reading(tokens, rule, out var refusedAt) is { } reading)
        {
            if (reading.Next == TokenConstants.EOF || ParserGrammarFacts.FollowSet(rule).Contains(reading.Next)) return true;
            stoppedAfter = reading.Taken;
            stray = true;
            return false;
        }
        // The token stream numbers the copies as it fetches them, so the refused token's index is its position.
        if (refusedAt is { } at)
        {
            stoppedAfter = at.TokenIndex;
            stray = at.Type != TokenConstants.EOF && !ParserGrammarFacts.FollowSet(rule).Contains(at.Type);
        }
        return false;
    }

    /// <summary>A speculative parse of <paramref name="tokens"/> (copies, never the outer parse's own) as
    /// <paramref name="rule"/> by a <see cref="ParserInterpreter"/> over this grammar's ATN: the tree, the type of the
    /// token after it and how many tokens it took, or null where the tokens do not begin the rule (<paramref name="refusedAt"/> then the token the
    /// parse was refused at, when it names one). Every semantic predicate is evaluated as true, which only widens the
    /// reading. Read-only.</summary>
    internal (ParserRuleContext Tree, int Next, int Taken)? Reading(IList<IToken> tokens, int rule, out IToken? refusedAt)
    {
        refusedAt = null;
        var stream = new CommonTokenStream(new ListTokenSource(tokens));
        var probe = new ReadingInterpreter(parser, stream);
        LastReadingDfa = probe.Dfa;
        while (true)
        {
            stream.Seek(0);
            probe.Reset();
            probe.Prediction.ForgetGuesses();
            try
            {
                var tree = probe.Parse(rule);
                return (tree, stream.LA(1), stream.Index);
            }
            catch (ParseCanceledException refused)
            {
                refusedAt = (refused.InnerException as RecognitionException)?.OffendingToken;
                if (refusedAt is null || !probe.Prediction.WasMisled(stream, refusedAt)) return null;
            }
        }
    }

    /// <summary>The prediction DFA and context cache every <see cref="Reading"/> shares. ANTLR's adaptive prediction
    /// publishes DFA states and edges under the DFA's own lock and merges contexts under the cache's, which is how the
    /// generated parser shares its static DFA between parsers running on several threads; the readings take the same
    /// route. Kept apart from the generated parser's static DFA, so the readings leave the authoritative parse's
    /// prediction state untouched.</summary>
    private sealed class ProbeDfa
    {
        public readonly DFA[] Dfa;
        public readonly PredictionContextCache Contexts = new();

        public ProbeDfa(ATN atn)
        {
            Dfa = new DFA[atn.NumberOfDecisions];
            for (int i = 0; i < Dfa.Length; i++) Dfa[i] = new DFA(atn.GetDecisionState(i), i);
        }
    }

    private static ProbeDfa? s_probeDfa;

    /// <summary>The prediction DFA this parser's latest <see cref="Reading"/> predicted through, or null before its first: the
    /// per-parser witness the unit tests read to show that two parsers' readings share one DFA. A per-instance
    /// seam, so no other test's parse moves it.</summary>
    internal DFA[]? LastReadingDfa { get; private set; }

    /// <summary>The interpreter of a <see cref="Reading"/>: bailing on the first error, silent, and predicting through the one
    /// warm <see cref="ProbeDfa"/> in place of the empty private DFA <see cref="ParserInterpreter"/>'s constructor allocates.
    /// The simulator is replaced here because <see cref="Recognizer{TSymbol,TATNInterpreter}.Interpreter"/> is protected.</summary>
    private sealed class ReadingInterpreter : ParserInterpreter
    {
        public ReadingInterpreter(CobolParserCoreBase grammar, ITokenStream input)
            : base(grammar.GrammarFileName, grammar.Vocabulary, grammar.RuleNames, grammar.Atn, input)
        {
            ErrorHandler = new BailErrorStrategy();
            RemoveErrorListeners();
            var shared = LazyInitializer.EnsureInitialized(ref s_probeDfa, () => new ProbeDfa(grammar.Atn));
            Dfa = shared.Dfa;
            Interpreter = Prediction = new GuessingPrediction(this, grammar.Atn, Dfa, shared.Contexts);
        }

        public GuessingPrediction Prediction { get; }

        /// <summary>The DFA this interpreter predicts through.</summary>
        public DFA[] Dfa { get; }
    }

    /// <summary>A word §2023:8.9 reserves, written as the name of an entry whose clause reading took it, the word
    /// and its §2023:8.9 message when the syntax error at <paramref name="offending"/> falls in an entry that wrote no name, the
    /// word right after the entry's level-number is a keyword reserved at this edition (any keyword, gated or not:
    /// <see cref="EditionWordPredicates.ReservedWordHere"/>), and the entry reads completely with that word taken as a user-defined word (retyped
    /// <c>IDENTIFIER</c> in a copy, so it stands in the entry's <c>dataName</c>); else null. ISO §2023:8.3.2.1 SR1 and
    /// §1985:IV.4.2.2.1.3: a reserved word may not be a user-defined word, and a data-name is one.
    /// <para>The name slot of an entry is optional (§1985:VI.5.3.2 Format 1 brackets <c>data-name-1 | FILLER</c>; §2023:13.16.3
    /// SR4), so a word that begins a clause is read as that clause: <c>01 CLASS PIC X.</c> parses as the CLASS clause and dies at
    /// PIC, where a class-name is due, which alone would give a COBOL5506 that never names the word, whereas <c>01 MOVE PIC X.</c>,
    /// whose word begins no clause, dies at the word and draws COBOL0901 (<c>OffendingPosition.EntryNameIsDue</c>). The
    /// question is the grammar's, never a list of the words that begin a clause, so a clause a format gains tomorrow is covered.
    /// A genuine fault elsewhere in the entry fails the re-read too, and its own report stands. <c>Through</c> is the stream index of
    /// the entry's separator period: the one fault covers the entry. Read-only.</para></summary>
    internal (IToken Word, string Message, int Through)? ReservedEntryName(IToken offending)
    {
        for (var ctx = parser.Context; ctx is not null; ctx = ctx.Parent as ParserRuleContext)
        {
            if (!Cst.ClosedFormats.LevelNumberEntryRules.Contains(parser.RuleNames[ctx.RuleIndex])) continue;
            if (ctx.Start is not { } level
                || ctx.children?.OfType<ParserRuleContext>().Any(c => c.RuleIndex == CobolParserCore.RULE_dataName) == true)
                return null;
            // An entry ends at its separator period as a sentence does: the one extent reader.
            var span = TokenSpan.Sentence(TokenStream, level.TokenIndex, offending.TokenIndex);
            if (span.Count < 3 || span[1] is not { } word || word.TokenIndex >= offending.TokenIndex
                || parser.EditionWords.ReservedWordHere(word) is null || ParserGrammarFacts.ClosesAHeader(span[2].Type))
                return null;
            var copies = span.Select(t => (IToken)new CommonToken(t)).ToList();
            ((CommonToken)copies[1]).Type = CobolLexer.IDENTIFIER;
            return Reading(copies, ctx.RuleIndex, out _) is { Next: TokenConstants.EOF }
                ? (word, parser.EditionWords.UserWordViolationOf(word), span[^1].TokenIndex)
                : null;
        }
        return null;
    }
}
