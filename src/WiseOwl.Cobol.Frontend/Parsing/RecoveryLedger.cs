// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Atn;
using Antlr4.Runtime.Tree;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>The statements the recovery left before their end, and what is still due to each. The error strategy owns one per parse
/// (<see cref="CobolErrorStrategy"/>): it records each statement whose rule a recovery returned from, or a report carried
/// into a construct the prediction closed early, and asks, at a report and at each synchronization point, whether the token
/// is such a statement's own terminator or next phrase (ISO §2023:14.5.3.2 GR1, §2023:14.5.3.3 GR4), so the one fault stays
/// one diagnostic.</summary>
internal sealed class RecoveryLedger
{
    /// <summary>Does the ledger hold any statement the recovery left?</summary>
    public bool HasLeft => _left.Count > 0;

    /// <summary>The number of statements the ledger holds.</summary>
    public int Count => _left.Count;

    /// <summary>Forgets the statements recorded since the ledger held <paramref name="count"/>.</summary>
    public void ForgetFrom(int count)
    {
        if (_left.Count > count) _left.RemoveRange(count, _left.Count - count);
    }

    /// <summary>The index of the terminator the last report was suppressed for as a left statement's own
    /// (<see cref="EndsAStatementTheRecoveryLeft"/>), or -1: the resynchronization that follows consumes that token and
    /// stops (<c>CobolErrorStrategy.ConsumeUntil</c>), and a unit that ends at its period forgets it
    /// (<see cref="ForgetSuppressedTerminator"/>).</summary>
    public int SuppressedTerminator { get; private set; } = -1;

    /// <summary>The suppressed terminator is consumed, or the unit it stood in ended: nothing more is due to it.</summary>
    public void ForgetSuppressedTerminator() => SuppressedTerminator = -1;

    /// <summary>Records <paramref name="phraseAt"/> as a phrase word the recovery took as the left statement
    /// <paramref name="statement"/>'s own, where the ledger holds that statement.</summary>
    public void NotePhrase(RuleContext statement, int phraseAt)
        => _left.Find(l => ReferenceEquals(l.Statement, statement))?.Phrases.Add(phraseAt);

    /// <summary>The terminator of a statement the recovery left is that statement's own.
    /// A fault caught by the rule of a statement that an explicit scope terminator closes (ISO §2023:14.5.3.2: "The scope of
    /// a statement may be explicitly terminated by using its associated scope terminator as specified in Table 12")
    /// ends that rule: ANTLR's generated rule reports, recovers and returns. <c>IF W-N = 1 ELSE DISPLAY W-A END-IF.</c>
    /// fails at the ELSE where the IF's statement-1 is due (COBOL2072), and <c>IF X NOT &lt;&gt; 1 DISPLAY "C"
    /// END-IF</c> at the &lt;&gt; of its condition: either way the IF's rule returns, the rest of the IF is parsed as
    /// the sentence's own statements, and its END-IF meets no open IF, which alone would draw a false COBOL0306 "END-IF appears
    /// without a matching IF statement" for an IF the source holds. So <c>CobolErrorStrategy.Recover</c> records each such statement it
    /// leaves, as does a report carried into a construct the prediction closed early (<see cref="_left"/>),
    /// and a terminator of that statement's kind met later in the same unit is that statement's own: it terminates "the
    /// most-recently preceding unterminated statement having the statement-name for which that scope terminator is
    /// defined" (§2023:14.5.3.2 GR1, so the newest record of the kind is searched first), and no separator period stands
    /// between (a separator period terminates every statement's scope, §2023:14.5.3.3 GR1c). The one fault was reported,
    /// the recovery consumes the terminator with the rest of the statement, and nothing more is said. Read from the same
    /// terminator map hint 13 reads, so a statement that gains a terminator is covered.</summary>
    public bool EndsAStatementTheRecoveryLeft(Parser recognizer, OffendingPosition at)
    {
        // Only a terminator no open statement owns (hint 13's test): one an open statement takes is that statement's, and
        // a fault reported at it (the empty block it ends, COBOL2072) is that statement's own.
        if ((_left.Count == 0 && _unclosed.Count == 0) || ScopeTerminatorOwnership.UnownedScopeTerminator(at.Token.Type, at.OpenRules()) is not { } terminator)
            return false;
        // A prediction that died at the terminator from an earlier token meets it again when the parse reaches it, and the phrases
        // before it are still the statement's: the record stays until then.
        bool reached = at.ParserTokenIndex == at.Token.TokenIndex;
        if (!TakenByALeftStatement(recognizer, at.Token, left => terminator.Statements.Contains(recognizer.RuleNames[left.Rule]), reached, out _)
            && !ClosesAStatementReportedUnclosed(recognizer, at.Token.Type, reached))
            return false;
        if (reached) SuppressedTerminator = at.Token.TokenIndex;
        return true;
    }

    /// <summary>The statements reported as not closed before the separator period that ends their sentence (COBOL2996): the terminator
    /// each lacked, the paragraph or section it stands in, and the statement with the phrases met after the period.</summary>
    private readonly List<(int Terminator, RuleContext? Paragraph, LeftStatement Statement)> _unclosed = [];

    /// <summary>Records that <paramref name="statement"/> was reported to lack its terminator before a period, and with it each statement around it: the period ends their scope too
    /// (§2023:14.5.3.3 GR1), and their phrases and terminators are written after it.</summary>
    public void NoteUnclosed(ParserRuleContext statement)
    {
        int first = _unclosed.Count;
        for (var open = statement; open is not null; open = open.Parent as ParserRuleContext)
            if (ParserGrammarFacts.TerminatorOf(open.RuleIndex) is { } terminator && !_unclosed.Exists(u => ReferenceEquals(u.Statement.Statement, open)))
                _unclosed.Insert(first, (terminator, ParagraphAround(open), new(open.RuleIndex, open.Start.TokenIndex, open, null)));     // the innermost last
    }

    /// <summary>Is a terminator of type <paramref name="terminator"/>, which no open statement owns, the one a statement of the same
    /// paragraph was reported to lack? <c>PERFORM 3 TIMES ADD 1 TO A. DISPLAY A END-PERFORM.</c> has one fault, the period
    /// inside the PERFORM; its END-PERFORM is written, after the period that ended the statement's scope
    /// (§2023:14.5.3.3 GR1), and is no second fault.</summary>
    private bool ClosesAStatementReportedUnclosed(Parser recognizer, int terminator, bool consume)
    {
        int at = _unclosed.FindLastIndex(u => u.Terminator == terminator && ReferenceEquals(u.Paragraph, ParagraphAround(recognizer.Context)));
        if (at < 0) return false;
        if (consume) _unclosed.RemoveAt(at);
        return true;
    }

    /// <summary>Is <paramref name="token"/>, which no open statement takes, the next phrase of a statement of the same paragraph that was reported to be unclosed? The WHEN phrases of
    /// <c>PERFORM DISPLAY "A". DISPLAY "B" WHEN EC-USER-A DISPLAY "C" END-PERFORM</c> are written after the period, as its END-PERFORM is, and the period is the one fault.</summary>
    private bool ContinuesAStatementReportedUnclosed(Parser recognizer, IToken token)
    {
        int at = _unclosed.FindLastIndex(u => ReferenceEquals(u.Paragraph, ParagraphAround(recognizer.Context))
            && (u.Statement.Phrases.Contains(token.TokenIndex) || IsTheNextPhraseOf(recognizer, u.Statement, token.TokenIndex)));
        if (at < 0) return false;
        var phrases = _unclosed[at].Statement.Phrases;
        if (!phrases.Contains(token.TokenIndex)) phrases.Add(token.TokenIndex);
        return true;
    }

    /// <summary>The paragraph, section or procedure division that holds the sentence of <paramref name="context"/>.</summary>
    private static RuleContext? ParagraphAround(RuleContext? context)
    {
        while (context is not null && context.RuleIndex is not (CobolParserCore.RULE_paragraphDefinition or CobolParserCore.RULE_sectionDefinition
                   or CobolParserCore.RULE_declarativePart or CobolParserCore.RULE_procedureDivision))
            context = context.Parent;
        return context;
    }

    /// <summary>The terminator of a left statement is its own where an older open statement's optional terminator would
    /// match it (ISO §2023:14.5.3.2 GR1). <c>IF A EVALUATE W WHEN 1 IF B ELSE DISPLAY X END-IF DISPLAY "Y"
    /// END-EVALUATE END-IF.</c>: the inner IF has no statement-1 and is left by the recovery, the WHEN group's block ends
    /// at the END-IF it cannot take, the EVALUATE (whose END-EVALUATE is optional) returns, and the outer IF's optional
    /// END-IF would match the left IF's END-IF without any failure, so no recovery sees it: the EVALUATE is closed early with
    /// no record, and its END-EVALUATE would draw a false COBOL0306. The statement a terminator terminates is "the most-recently
    /// preceding unterminated statement having the statement-name for which that scope terminator is defined", and the
    /// left IF began after the open one, so the END-IF is the left IF's. At every synchronization point a terminator that a
    /// statement open on the parser's stack would take, and that a record of a statement begun after it is due, is
    /// the left statement's own (its record retired; the strategy consumes it, <c>CobolErrorStrategy.Sync</c>), so the statements around it go on as the source wrote them (the EVALUATE
    /// takes the DISPLAY and its END-EVALUATE, the outer IF its END-IF). Where no statement of the kind is open the terminator
    /// is unowned: between two statements of a list it is taken here, so the statements around the list stay open for their own
    /// terminators, and elsewhere <see cref="EndsAStatementTheRecoveryLeft"/> consumes it at its report.</summary>
    public bool TakesTheTerminatorAhead(Parser recognizer)
    {
        var stream = (ITokenStream)recognizer.InputStream;
        var token = stream.LT(1);
        if (ParserGrammarFacts.ScopeTerminator(token.Type) is not { } terminator) return false;
        int open = -1;
        for (RuleContext? c = recognizer.Context; c is not null && open < 0; c = c.Parent)
            if (c is ParserRuleContext { Start: { } begun } && terminator.Statements.Contains(recognizer.RuleNames[c.RuleIndex]))
                open = begun.TokenIndex;
        if ((open < 0 && !StandsInAStatementList(recognizer))
            || !TakenByALeftStatement(recognizer, token, left => left.Start > open
                                                                  && terminator.Statements.Contains(recognizer.RuleNames[left.Rule]),
                consume: true, out _))
            return false;
        return true;
    }

    /// <summary>The next phrase of a containing statement ends the left statements inside it (ISO §2023:14.5.3.3 GR4b). A conditional statement contained within another is implicitly terminated by "the next phrase
    /// of any containing statement", and "any phrase encountered is the next phrase of the most-recently preceding
    /// unterminated statement with which that phrase may be syntactically associated". <c>IF A IF B ELSE DISPLAY X ELSE
    /// DISPLAY Y END-IF END-IF.</c>: the inner IF is left at its first ELSE (its statement-1 is missing), has taken the one
    /// ELSE its format permits, and so the second is the outer IF's, which ends the inner IF: the first END-IF is the
    /// outer IF's, the second a stray one. The parse takes the second ELSE as the open outer IF's phrase without any
    /// failure, so no recovery sees it, and the inner IF's record would take the first END-IF
    /// (<see cref="TakesTheTerminatorAhead"/>) and leave the outer IF the second. At a synchronization point where
    /// the token is a phrase word the statements open on the parser's stack take (not a statement's start, not a
    /// terminator), the records of the statements begun after that open statement are decided newest first: the word is the
    /// next phrase of a record whose format permits it (its own, recorded: the newest such statement is the one it is
    /// associated with), and a record whose format does not is ended by it and retired. A phrase word of a statement begun
    /// after the record ends nothing the record holds.
    /// <para>Between two statements of a list the phrase of a left statement is taken whole: the index of the statement it
    /// begins is returned, the strategy consumes the words before it, and the list goes on with that statement
    /// (<c>SUBTRACT 1 FROM X ON SIZE ERROR ADD TO X ON SIZE ERROR DISPLAY "B" END-ADD END-SUBTRACT.</c>: the second phrase is the
    /// ADD's, and the SUBTRACT stays open for its END-SUBTRACT). Null where the token ahead is no left statement's
    /// phrase, or stands elsewhere.</para></summary>
    public int? TakesThePhraseAhead(Parser recognizer)
    {
        var stream = (ITokenStream)recognizer.InputStream;
        var token = stream.LT(1);
        if (token.Type is CobolLexer.DOT or TokenConstants.EOF || ParserGrammarFacts.ScopeTerminator(token.Type) is not null
            || BeginsAStatement(token.Type))
            return null;
        if (OpenStatementTaking(recognizer, token.Type) is not { Start: { } begun })
            return StandsInAStatementList(recognizer)
                   && TakenByALeftStatement(recognizer, token, left => IsTheNextPhraseOf(recognizer, left, token.TokenIndex), consume: false, out var due)
                ? Take(due!) : null;
        while (TakenByALeftStatement(recognizer, token, left => left.Start > begun.TokenIndex, consume: false, out var left))
        {
            // Every synchronization point at this token meets it again: a word taken already is the record's own.
            if (left!.Phrases.Contains(token.TokenIndex) || IsTheNextPhraseOf(recognizer, left, token.TokenIndex)) return Take(left);
            _left.Remove(left);
        }
        return null;

        int? Take(LeftStatement left)
        {
            if (!left.Phrases.Contains(token.TokenIndex)) left.Phrases.Add(token.TokenIndex);
            if (!StandsInAStatementList(recognizer)) return null;
            for (var at = token; at is { Type: not (CobolLexer.DOT or TokenConstants.EOF) }; at = TokenSpan.NextDefault(stream, at.TokenIndex))
                if (BeginsAStatement(at.Type)) return at.TokenIndex;
            return null;
        }
    }

    /// <summary>Does the parser stand between two statements of a list, an imperative block's or the sentence's?</summary>
    public static bool StandsInAStatementList(Parser recognizer)
        => recognizer.Context.RuleIndex is CobolParserCore.RULE_statementBlock or CobolParserCore.RULE_sentence;

    /// <summary>Is a statement the recovery left, and still due something, one whose format prints the conditional phrase
    /// <paramref name="kind"/> at <paramref name="token"/>, spent already or not?</summary>
    public bool HoldsAStatementPrinting(Parser recognizer, IToken token, ConditionalPhraseKind kind)
        => _left.Count > 0
           && TakenByALeftStatement(recognizer, token, left => ConditionalPhraseAssociation.Prints(left.Rule, kind), consume: false, out _);

    /// <summary>Can a token of type <paramref name="type"/> begin a statement (<c>statement</c>'s first set, read once from the
    /// ATN)? Such a word at a synchronization point inside the statement before it is the next statement's start, which an
    /// enclosing statement's block takes (<see cref="OpenStatementTaking"/> finds that statement open), and no phrase of any
    /// statement: it ends no left statement, since ISO §2023:14.5.3.3 GR4b ends a contained statement at "the next phrase of any
    /// containing statement", not at the next statement of a containing block.</summary>
    private static bool BeginsAStatement(int type) => ParserGrammarFacts.StatementOpeners.Contains(type);

    /// <summary>The statement open on the parser's stack that takes a token of type <paramref name="type"/> as one of its own
    /// phrases here, or null: the first rule invocation, going out from the parser's position through the rules that may end
    /// where it stands, whose own next tokens hold the type, and the nearest statement an explicit scope terminator closes
    /// at or above it. Null where the rule the parser is in takes the token itself (a statement's start), or where no
    /// invocation outside it does.</summary>
    private static ParserRuleContext? OpenStatementTaking(Parser recognizer, int type)
    {
        var atn = recognizer.Atn;
        var local = atn.NextTokens(atn.states[recognizer.State]);
        for (RuleContext? c = recognizer.Context; c is not null; c = c.Parent)
        {
            if (local.Contains(type))
            {
                if (ReferenceEquals(c, recognizer.Context)) return null;
                for (; c is not null; c = c.Parent)
                    if (ParserGrammarFacts.ClosedByATerminator(c.RuleIndex)) return c as ParserRuleContext;
                return null;
            }
            if (!local.Contains(TokenConstants.EPSILON) || c.invokingState < 0) return null;
            local = atn.NextTokens(((RuleTransition)atn.states[c.invokingState].Transition(0)).followState);
        }
        return null;
    }

    /// <summary>A phrase word of a statement the recovery left continues that statement, while the statement's format permits
    /// another occurrence of the phrase. <c>IF A DISPLAY "Q" IF B END-IF ELSE DISPLAY "Z"
    /// END-IF.</c>: the first IF's block cannot take the second IF, whose statement-1 is missing, so the prediction ended the
    /// first IF before it, and the ELSE (the next WHEN or the WHEN OTHER of an EVALUATE or a SEARCH, the NOT phrase of a
    /// statement with paired conditional phrases) meets no open statement that takes it. The statement is left by the
    /// recovery and the word is its own: "Any phrase encountered is the next phrase of the most-recently preceding
    /// unterminated statement with which that phrase may be syntactically associated" (ISO §2023:14.5.3.3 GR4), so the one fault was
    /// reported and the word is no second: the tail it begins belongs to the construct the parse already left
    /// (<c>CobolErrorStrategy.OrphansItsTail</c>), and the resynchronization discards it to the unit's period, as for every construct
    /// the prediction closed early. "If all permitted occurrences of a phrase have already been specified for a given
    /// statement, a subsequent occurrence of that phrase is not syntactically associated with that statement" (the same
    /// paragraph): a second ELSE, or a WHEN OTHER after the statement's WHEN OTHER, is no phrase of the left statement and is
    /// reported as any stray word is. Which phrases a statement's format permits, and how often, is the ATN's:
    /// <see cref="LeftStatement.Phrases"/> holds the phrase words taken for it so far, and the word is the statement's own
    /// where the statement's rule, re-walked from after one of its blocks over those phrases, takes this one
    /// (<see cref="ResimulationWalk.TakesPhraseAt"/>).</summary>
    public bool ContinuesAStatementTheRecoveryLeft(Parser recognizer, OffendingPosition at)
    {
        if (_left.Count == 0 && _unclosed.Count == 0 || at.Token.Type == CobolLexer.DOT || ParserGrammarFacts.ScopeTerminator(at.Token.Type) is not null
            // Only where the statement before the word is complete: a statement still short of an operand
            // (IF A MOVE B TO ADD 1 TO ELSE …) is refused at the word by its own fault.
            || !at.AStatementMayEndBefore())
            return false;
        if (!TakenByALeftStatement(recognizer, at.Token,
                left => left.Phrases.Contains(at.Token.TokenIndex) || IsTheNextPhraseOf(recognizer, left, at.Token.TokenIndex),
                consume: false, out var taker))
            return ContinuesAStatementReportedUnclosed(recognizer, at.Token);
        if (!taker!.Phrases.Contains(at.Token.TokenIndex)) taker.Phrases.Add(at.Token.TokenIndex);
        return true;
    }

    /// <summary>The name of the newest statement the recovery left, still due, whose format prints the token after a
    /// statement it holds (<see cref="ParserGrammarFacts.TokensAfterANestedStatement"/>: the IF of a second ELSE, the EVALUATE of a WHEN after
    /// its WHEN OTHER), or null: the statement hint 0h names for a word no phrase of it may be.</summary>
    public string? NameOfALeftStatementPrinting(Parser recognizer, IToken token)
        => _left.Count > 0
           && TakenByALeftStatement(recognizer, token, left => ParserGrammarFacts.TokensAfterANestedStatement(left.Rule).Contains(token.Type),
               consume: false, out var taker)
           && taker!.Statement is ParserRuleContext statement
            ? StatementNames.Of(statement)
            : null;

    /// <summary>Is the phrase that begins at token <paramref name="first"/> the next phrase of <paramref name="left"/>: the
    /// walk of its rule from after one of its imperative blocks takes the phrases the parse read of it (<see cref="ParsedPhrases"/>)
    /// and those the recovery gave it, and then this one? The paired conditional phrases are one loop of the grammar, whose
    /// occurrence count is <see cref="ConditionalPhraseAssociation"/>'s and not the walk's, so that count is asked of it
    /// (<see cref="ConditionalPhraseAssociation.TakesAnother"/>).</summary>
    private static bool IsTheNextPhraseOf(Parser recognizer, LeftStatement left, int first)
    {
        var stream = (ITokenStream)recognizer.InputStream;
        if (!ConditionalPhraseAssociation.TakesAnother(left.Statement, left.Rule, stream, left.Phrases, first)) return false;
        // A phrase of the parse longer than the walk reads (a WHEN of many selection objects) says nothing of what follows it.
        var walk = AfterThePhrases(recognizer, left, stream, ParsedPhrases(left.Statement, stream).Except(left.Phrases).Concat(left.Phrases))
            ?? AfterThePhrases(recognizer, left, stream, left.Phrases);
        return walk is not null && walk.TakesPhraseAt(stream, first);
    }

    /// <summary>The walk of <paramref name="left"/>'s rule from after one of its blocks over the phrases that begin at
    /// <paramref name="phrases"/>, or null where it cannot take one of them.</summary>
    private static ResimulationWalk? AfterThePhrases(Parser recognizer, LeftStatement left, ITokenStream stream, IEnumerable<int> phrases)
    {
        var walk = ResimulationWalk.AfterABlockOf(recognizer, left.Rule);
        foreach (int taken in phrases)
            if (!walk.TakesPhraseAt(stream, taken)) return null;
        return walk;
    }

    /// <summary>The first token of each phrase the parse read of <paramref name="statement"/> after its first imperative block, the
    /// block a phrase begins after: the ELSE of <c>IF A DISPLAY X ELSE MOVE TO Y ELSE …</c>, whose second imperative statement holds the
    /// fault.</summary>
    private static IEnumerable<int> ParsedPhrases(RuleContext statement, ITokenStream stream)
    {
        ParserRuleContext? before = null;
        foreach (var block in Blocks(statement))
        {
            if (before?.Stop is { } stop && TokenSpan.NextDefault(stream, stop.TokenIndex) is { } first
                && block.Start is { } start && first.TokenIndex < start.TokenIndex)
                yield return first.TokenIndex;
            before = block;
        }
    }

    /// <summary>The imperative blocks of <paramref name="node"/>'s own, in written order; none of a statement inside them.</summary>
    private static IEnumerable<ParserRuleContext> Blocks(RuleContext node)
    {
        for (int i = 0; i < node.ChildCount; i++)
        {
            if (node.GetChild(i) is not ParserRuleContext child) continue;
            if (child.RuleIndex == CobolParserCore.RULE_statementBlock) yield return child;
            else foreach (var block in Blocks(child)) yield return block;
        }
    }

    /// <summary>The newest statement the recovery left (<see cref="_left"/>) that is still due something and
    /// which <paramref name="takes"/> (the token at <paramref name="token"/> is its terminator or its next phrase), returned
    /// in <paramref name="taker"/>; removed from the records when <paramref name="consume"/> (its terminator is met). A
    /// record is not due where a separator period stands
    /// between (§2023:14.5.3.3 GR1c), where the statement ended in its own terminator after all, or where the statement
    /// enclosing it ended (§2023:14.5.3.2 GR2).</summary>
    private bool TakenByALeftStatement(Parser recognizer, IToken token, Func<LeftStatement, bool> takes, bool consume,
        out LeftStatement? taker)
    {
        taker = null;
        var stream = (ITokenStream)recognizer.InputStream;
        for (int i = _left.Count - 1; i >= 0; i--)
        {
            var left = _left[i];
            if (left.EndsAtAPeriodBefore(stream, token.TokenIndex)) { _left.RemoveRange(0, i + 1); return false; }
            // The statement went on after all and ended with its own terminator: nothing is due to it.
            if (EndedWithItsTerminator(recognizer, left.Statement)) { _left.RemoveAt(i); continue; }
            // The statement enclosing it ended: its scope terminator (or its end) terminated this one with it (§2023:14.5.3.2 GR2),
            // so no terminator of its own is still due.
            if (!StillOpen(recognizer, left.Enclosing)) { _left.RemoveAt(i); continue; }
            if (!takes(left)) continue;
            if (consume) _left.RemoveAt(i);
            taker = left;
            return true;
        }
        return false;
    }

    /// <summary>The statements whose rule the recovery left before their end, oldest first: each statement's rule, the
    /// index of its first token and its context, and the nearest statement enclosing it that a terminator of another kind
    /// closes, null where none does (<see cref="EndsAStatementTheRecoveryLeft"/>, <see cref="StillOpen"/>).</summary>
    private readonly List<LeftStatement> _left = [];

    /// <summary>A statement the recovery left before its end (<see cref="_left"/>): its rule, the index of its
    /// first token, its context, and the nearest statement enclosing it that a terminator of another kind closes, null
    /// where none does.</summary>
    private sealed class LeftStatement(int rule, int start, RuleContext statement, RuleContext? enclosing)
    {
        public int Rule { get; } = rule;
        public int Start { get; } = start;
        public RuleContext Statement { get; } = statement;
        public RuleContext? Enclosing { get; } = enclosing;

        /// <summary>The token indexes of the phrase words the recovery took as this statement's own (the ELSE it faulted at,
        /// the ELSE and the WHENs met after it), in order: the statement's phrases so far.</summary>
        public List<int> Phrases { get; } = [];

        /// <summary>The first token after the statement's start that was not looked at for its period.</summary>
        private int _next = start;

        /// <summary>Does a separator period stand between the statement's start and the token at <paramref name="to"/>? A token without one is looked at once, however many tokens after it ask.</summary>
        public bool EndsAtAPeriodBefore(ITokenStream stream, int to)
        {
            while (_next < to && stream.Get(_next).Type != CobolLexer.DOT) _next++;
            return _next < to;
        }
    }

    /// <summary>Records <paramref name="statement"/>, a statement the recovery left before its end
    /// (<see cref="_left"/>), once: the report carried into a closed construct and the recovery of the rule
    /// that failed both name the same statement, and a second record would take a second, stray terminator as that
    /// statement's own. Not a statement no terminator closes, and not one whose fault stands at its own terminator
    /// (<paramref name="faultAt"/>: <c>IF W-N = 1 END-IF</c>, the empty block COBOL2072 reports at the END-IF): that
    /// terminator is the one fault, consumed with the statement (<c>CobolErrorStrategy.Recover</c>), and a terminator met later is
    /// a stray one (COBOL0306, ISO §2023:14.5.3.2).</summary>
    public void NoteLeft(Parser recognizer, int rule, int start, RuleContext statement, IToken? faultAt)
    {
        if (!ParserGrammarFacts.ClosedByATerminator(rule)) return;
        var enclosing = EnclosingStatement(recognizer, statement, rule);
        if (_left.Exists(l => l.Rule == rule && l.Start == start && ReferenceEquals(l.Statement, statement)
                                        && ReferenceEquals(l.Enclosing, enclosing)))
            return;
        if (faultAt is not null && ParserGrammarFacts.ScopeTerminator(faultAt.Type) is { } own
            && own.Statements.Contains(recognizer.RuleNames[rule]))
            return;
        _left.Add(new(rule, start, statement, enclosing));
    }

    /// <summary>A statement whose block the prediction ended before the malformed one is left too.
    /// <c>IF A IF B END-IF END-IF.</c>: the outer IF's block cannot take the inner IF, whose statement-1 is
    /// missing, so the prediction ends the outer IF before it and the inner IF is the sentence's next statement; the
    /// outer IF is as much left before its end (its END-IF is still written) as the one the recovery returns from. A
    /// statement of a list that stands before <paramref name="faulted"/>'s statement, ends in an imperative block and
    /// does not end in its own terminator, could have taken the faulted statement into that block had it been
    /// well-formed: its block ended at the fault, so it and each unterminated statement down its last branch are
    /// recorded (<see cref="NoteLeft"/>), the innermost last. A statement that ends in its terminator is whole, and
    /// the statements inside it end with it (§2023:14.5.3.2 GR2).</summary>
    public void NoteLeftBefore(Parser recognizer, RuleContext faulted)
    {
        // Every statement enclosing the faulted one is a candidate to follow a statement the prediction ended early: the
        // prediction that died inside the malformed IF of `IF A DISPLAY "Z" IF B EVALUATE W WHEN 1 IF C ELSE …` ended the
        // IF A before the IF B, which holds the fault.
        for (var statement = StatementAround(faulted); statement is not null; statement = StatementAround(statement.Parent))
            NoteLeftBeforeStatement(recognizer, statement);
    }

    /// <summary>The nearest statement (the <c>statement</c> dispatcher's context) at or above
    /// <paramref name="context"/>, or null.</summary>
    private static RuleContext? StatementAround(RuleContext? context)
    {
        while (context is not null && context.RuleIndex != CobolParserCore.RULE_statement) context = context.Parent;
        return context;
    }

    private void NoteLeftBeforeStatement(Parser recognizer, RuleContext statement)
    {
        if (statement.Parent is not ParserRuleContext list) return;
        ParserRuleContext? previous = null;
        for (int i = 0; i < list.ChildCount && !ReferenceEquals(list.GetChild(i), statement); i++)
            previous = list.GetChild(i) as ParserRuleContext;
        NoteUnterminated(recognizer, previous);
    }

    /// <summary>Records the last statement of <paramref name="list"/> and those down its last branch, where they end in a block and
    /// not in their terminators: the fault after the list's last statement stands inside that statement
    /// (<c>EVALUATE W WHEN 1 DISPLAY X WHEN OTHER MOVE TO Y …</c>, ended before its WHEN OTHER).</summary>
    public void NoteLeftAtTheEndOf(Parser recognizer, RuleContext list)
        => NoteUnterminated(recognizer, list.ChildCount > 0 ? list.GetChild(list.ChildCount - 1) as ParserRuleContext : null);

    private void NoteUnterminated(Parser recognizer, ParserRuleContext? previous)
    {
        var unterminated = new List<ParserRuleContext>();
        bool endsInABlock = false;
        for (var c = previous; c is not null; c = ParseTreeTail.LastRuleChild(c))
        {
            if (ParserGrammarFacts.ClosedByATerminator(c.RuleIndex))
            {
                if (c.Stop is { } stop && ParserGrammarFacts.ScopeTerminator(stop.Type) is { } own
                    && own.Statements.Contains(recognizer.RuleNames[c.RuleIndex]))
                    break;
                unterminated.Add(c);
            }
            endsInABlock |= c.RuleIndex == CobolParserCore.RULE_statementBlock;
        }
        if (endsInABlock)
            foreach (var c in unterminated)
                NoteLeft(recognizer, c.RuleIndex, c.Start.TokenIndex, c, null);
    }

    /// <summary>The nearest statement above <paramref name="statement"/> (a <paramref name="rule"/> statement) that a
    /// scope terminator of another kind closes, or null. That statement's terminator terminates this one with it: "any
    /// unterminated statements that appear between that statement-name and the explicit scope terminator" (ISO §2023:14.5.3.2
    /// 2)). A statement of the same kind enclosing it does not: the first END-IF belongs to the "most-recently preceding
    /// unterminated" IF (§2023:14.5.3.2 GR1), the left one, wherever the recovery's parse nested it.</summary>
    private static RuleContext? EnclosingStatement(Parser recognizer, RuleContext statement, int rule)
    {
        string name = recognizer.RuleNames[rule];
        for (var c = statement.Parent; c is not null; c = c.Parent)
            if (ParserGrammarFacts.ClosedByATerminator(c.RuleIndex)
                && !ParserGrammarFacts.ScopeTerminators.Values.Any(t => t.Statements.Contains(name) && t.Statements.Contains(recognizer.RuleNames[c.RuleIndex])))
                return c;
        return null;
    }

    /// <summary>Is the statement enclosing a left one still unended (null: in no statement a terminator closes, the
    /// sentence the period ends)? A statement left by the recovery is awaiting its own terminator while the statement
    /// enclosing it has not ended with its terminator (ISO §2023:14.5.3.2 GR2): that terminator ended the left one too. The
    /// enclosing statement is unended while the parser stands inside it, and also where it returned without its
    /// terminator, which its optional END-x lets it do wherever the next token is not its own: an IF faulting at its ELSE
    /// as the first statement of a WHEN group is followed by the DISPLAY the EVALUATE's prediction ended before, and the
    /// IF's END-IF after it is still the IF's own.</summary>
    private static bool StillOpen(Parser recognizer, RuleContext? enclosing)
    {
        if (enclosing is null) return true;
        for (RuleContext? c = recognizer.Context; c is not null; c = c.Parent)
            if (ReferenceEquals(c, enclosing)) return true;
        return !EndedWithItsTerminator(recognizer, enclosing);
    }

    /// <summary>Does <paramref name="statement"/> end in its own explicit scope terminator, the last token it consumed
    /// (a statement whose rule has returned; one still being parsed ends in no token yet)?</summary>
    private static bool EndedWithItsTerminator(Parser recognizer, RuleContext statement)
        => statement is ParserRuleContext { ChildCount: > 0 } ended
           && ended.GetChild(ended.ChildCount - 1) is ITerminalNode { Symbol: { } last }
           && ParserGrammarFacts.ScopeTerminator(last.Type) is { } own
           && own.Statements.Contains(recognizer.RuleNames[ended.RuleIndex]);

    /// <summary>The nearest statement above <paramref name="block"/> that an explicit scope terminator closes (the one
    /// whose imperative block it is), or null.</summary>
    public static ParserRuleContext? OwningStatement(Parser recognizer, RuleContext block)
    {
        for (var c = block.Parent as ParserRuleContext; c is not null; c = c.Parent as ParserRuleContext)
            if (ParserGrammarFacts.ClosedByATerminator(c.RuleIndex)) return c;
        return null;
    }
}
