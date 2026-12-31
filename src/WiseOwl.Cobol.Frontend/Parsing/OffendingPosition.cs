// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Misc;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Common;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>The parse at the offending TOKEN: what every hint that infers a cause from parser state reads.
/// Every report but a failed adaptive prediction's stands AT its token, and there the parser's own
/// expected set and rule stack answer. A failed prediction reports the token where every alternative died while the
/// parser stays at the decision's first token: after an open <c>IF … ELSE IF … END-IF</c> the dangling END-IF
/// decision looks ahead through the following statements, so <c>IF LENGTH OF X = 30</c> fails at OF with the parser
/// still before the END-IF, inside the inner IF. Read there, the parser's state would describe the inner IF and not the
/// fault (for example an IF lacking its imperative-statement, or an END-ADD with no ADD when the ADD is written after the
/// decision). So the position is re-simulated to the token (<see cref="ResimulationWalk"/>),
/// once per report (every hint and the residue reading share the one walk) and only when a hint asks; when the walk
/// cannot reach the token, the answers are null and no hint claims anything about it.</summary>
internal sealed class OffendingPosition
{
    private readonly Parser _recognizer;
    private ResimulationWalk? _walk;
    private bool _walked;
    private int _lookahead;
    private OffendingPosition? _carried;
    private bool _carriedAsked;

    /// <summary>The position of <paramref name="token"/>, where the parser reported it;
    /// <paramref name="predictionFailedAt"/> says a prediction failed at it (<c>CobolErrorStrategy.IsPredictionFailedAt</c>). A token that
    /// begins a comma decimal is read as that whole literal (<see cref="TokenSpan.CommaDecimalAt"/>).</summary>
    public OffendingPosition(Parser recognizer, IToken token, bool predictionFailedAt = false)
    {
        (_recognizer, Token, LastTokenIndex, PredictionFailedAt) = (recognizer, token, token.TokenIndex, predictionFailedAt);
        if (TokenSpan.CommaDecimalAt((ITokenStream)recognizer.InputStream, token) is var (literal, last) && literal.TokenIndex == token.TokenIndex)
            (Token, LastTokenIndex) = (literal, last);
    }

    private OffendingPosition(Parser recognizer, IToken token, ResimulationWalk walk, ParserRuleContext closed)
        : this(recognizer, token)
        => (_walk, _walked, CarriedForward, _carriedAsked, _closed) = (walk, true, true, true, closed);

    /// <summary>The position of a literal the parse cut in two: the place of <paramref name="literal"/>, a comma decimal whose
    /// integer the parser took for a whole operand before it died at the comma (<c>OCCURS 1,5 TIMES</c>). The literal is one
    /// character-string, so the fault is the literal at its own first character, where the parser no longer stands: the innermost
    /// construct that began before the literal is re-simulated from its start to there. Null where that walk cannot reach the
    /// literal.</summary>
    public static OffendingPosition? OfACutLiteral(Parser recognizer, IToken literal)
    {
        var owner = LastClosedConstruct(recognizer.Context, literal.TokenIndex) ?? recognizer.Context;
        while (owner is not null && owner.Start.TokenIndex >= literal.TokenIndex) owner = owner.Parent as ParserRuleContext;
        return owner is not null && ResimulationWalk.Over(recognizer, owner, before: literal) is { } walk
            ? new(recognizer, literal, walk, owner)
            : null;
    }

    /// <summary>The construct the parser closed early whose re-simulation found the token, for a position carried
    /// forward (<see cref="CarryForward"/>); null otherwise.</summary>
    private readonly ParserRuleContext? _closed;

    /// <summary>The construct the parser closed early, for a position carried forward into it; null otherwise.</summary>
    public ParserRuleContext? ClosedEarly => _closed;

    /// <summary>The token the report names.</summary>
    public IToken Token { get; }

    /// <summary>The index of the stream's last token of <see cref="Token"/>: its own, or the last of the comma decimal it is.</summary>
    public int LastTokenIndex { get; }

    /// <summary>The name of the statement the recovery left whose format prints the token after a statement it holds,
    /// or null; set by <c>CobolErrorStrategy</c>, whose recovery ledger holds the records
    /// (<see cref="RecoveryLedger.NameOfALeftStatementPrinting"/>).</summary>
    public Func<string?>? LeftStatementPrintingTheToken { get; set; }

    /// <summary>Did an adaptive prediction fail AT the token, refused by a semantic predicate?</summary>
    public bool PredictionFailedAt { get; }

    /// <summary>The index of the token the parser stands at.</summary>
    public int ParserTokenIndex => ((ITokenStream)_recognizer.InputStream).LT(1).TokenIndex;

    /// <summary>Was the report carried forward from where the parser stood into a construct it had closed
    /// (<see cref="Carried"/>)?</summary>
    public bool CarriedForward { get; }

    /// <summary>The position the report is carried forward to, or null; computed once, on first use.</summary>
    public OffendingPosition? Carried
    {
        get
        {
            if (!_carriedAsked) (_carried, _carriedAsked) = (CarryForward(), true);
            return _carried;
        }
    }

    /// <summary>The position a report names: where the parse really failed, not where ANTLR's SLL prediction
    /// left it. An optional phrase is a decision whose exit alternative ends the
    /// statement, and SLL prediction does not know what may follow a rule it leaves, so when the phrase's own
    /// alternative dies further on (<c>ADD 1 TO A ON SIZE ERROR END-ADD</c>: the empty block fails at END-ADD) the
    /// exit is the one viable alternative: the ADD closes before ON, and the parser reports at ON,
    /// after a complete statement, where a period is expected, although ISO §2023:14.9.2.2 prints the phrase. Inside an
    /// open construct the same failure is a failed prediction of the enclosing decision, reported where it dies with the
    /// parse at that token. So that the message does not depend on the depth, where the parser stands at the reported token
    /// and the construct it completed just before it (<see cref="LastClosedConstruct"/>) can, re-simulated in full context from its own
    /// start (<see cref="ResimulationWalk.Over"/>), take that token, the construct was closed early, and the report
    /// moves to the token where that re-simulation dies, read with the walk at that token: the fault the open
    /// construct's prediction names. A token the closed construct cannot take is the parser's fault where it
    /// stands; a re-simulation that reaches the separator period without dying names nothing, and the report
    /// stays. So does a prediction that failed at the token (<c>CobolErrorStrategy.IsPredictionFailedAt</c>): a semantic
    /// predicate refused it, and the walk, which evaluates none, would take it where the parse
    /// may not (<c>OBJECT-COMPUTER. XYZ FOO IS.</c> is the 0g refusal of FOO). So does a header whose period is missing before it, which the
    /// statement was closed before and the walk would take for its operand (<see cref="ProcedureNameReadings.HeaderWithoutItsPeriodHere"/>). <c>CobolErrorStrategy.Report</c> carries a report
    /// only when no structural hint names the token where the parser stands: such a diagnosis is about the token as
    /// written, and outranks the furthest point some parse reached. The one structural hint that reads token
    /// adjacency as a position fault, a present WHEN OTHER body taken for a misplaced phrase (0b), asks it too.</summary>
    private OffendingPosition? CarryForward()
    {
        var stream = (ITokenStream)_recognizer.InputStream;
        if (ClosedJustBefore() is not var (closed, _, walk) || !walk.Consume(Token.Type)
            || _recognizer is CobolParserCoreBase parser && parser.ProcedureNames.HeaderWithoutItsPeriodHere()) return null;
        for (var t = TokenSpan.NextDefault(stream, LastTokenIndex); t is { Type: not TokenConstants.EOF }; t = TokenSpan.NextDefault(stream, t.TokenIndex))
        {
            if (!walk.Takes(t.Type)) return new(_recognizer, t, walk, closed);
            if (t.Type == CobolLexer.DOT || !walk.Consume(t.Type)) break;
        }
        return null;
    }

    /// <summary>The construct the parser completed at the token before the one it stands at
    /// (<see cref="LastClosedConstruct"/>), that token's index, and a fresh full-context re-simulation of the
    /// construct from its own start (<see cref="ResimulationWalk.Over"/>); null where the parser does not stand at
    /// the token, a prediction failed at it (a semantic predicate refused it, and the walk evaluates none), or
    /// nothing was closed. Fresh on every call, because each caller consumes its walk.</summary>
    private (ParserRuleContext Closed, int Previous, ResimulationWalk Walk)? ClosedJustBefore()
    {
        if (!ParserIsThere || PredictionFailedAt || Token.Type == TokenConstants.EOF) return null;
        return TokenSpan.PreviousDefault((ITokenStream)_recognizer.InputStream, Token.TokenIndex) is { } previous
               && LastClosedConstruct(_recognizer.Context as ParserRuleContext, previous.TokenIndex) is { } closed
               && ResimulationWalk.Over(_recognizer, closed) is { } walk
            ? (closed, previous.TokenIndex, walk)
            : null;
    }

    /// <summary>Could a statement end before the token: does the parse where it stands take a token that only a
    /// complete statement is followed by, a separator period, a token that begins the next statement
    /// (<see cref="ParserGrammarFacts.StatementBlockStart"/>) or an explicit scope terminator
    /// (<see cref="ParserGrammarFacts.ScopeTerminators"/>: the
    /// END-PERFORM an inline PERFORM's body is waiting for once its last statement is complete)? False where the open
    /// statement still requires something (<c>DISPLAY</c> before its first operand), and where the expected set
    /// cannot be computed.</summary>
    public bool AStatementMayEndBefore()
        => Expected() is { } expected
           && (expected.Contains(CobolLexer.DOT) || !expected.And(ParserGrammarFacts.StatementBlockStart).IsNil
               || ParserGrammarFacts.ScopeTerminators.Keys.Any(expected.Contains));

    /// <summary>The foreign word run the token ends: the error production's node (either form) the
    /// parser stands inside (<c>SELECT F1 ASIGN TO</c>: the run ASIGN, which the TO the production cannot hold ends,
    /// reported by the loop's Sync) or has just completed (<c>01 B PIC 9 VALEU 5.</c>: the data form's run holds no
    /// integer, so it returned at the 5, which the entry then misses its period before); null otherwise.</summary>
    public ParserRuleContext? ResidueRun
    {
        get
        {
            if (!ParserIsThere || PredictionFailedAt || Token.Type == TokenConstants.EOF) return null;
            if (_recognizer.Context is ParserRuleContext inside && ClosedFormats.IsErrorProduction(inside.RuleIndex))
                return inside.ChildCount > 0 ? inside : null;
            // The production is a child of its list's alternative (`dataDescriptionClause`), the last thing the list wrote.
            if (TokenSpan.PreviousDefault((ITokenStream)_recognizer.InputStream, Token.TokenIndex) is not { } previous) return null;
            for (var c = LastClosedConstruct(_recognizer.Context as ParserRuleContext, previous.TokenIndex); c is not null;
                 c = ParseTreeTail.LastRuleChild(c))
                if (ClosedFormats.IsErrorProduction(c.RuleIndex)) return c.Stop?.TokenIndex == previous.TokenIndex ? c : null;
            return null;
        }
    }

    /// <summary>The foreign paragraph header the token is an entry of: the error production's run (<c>SPECIAL-NAME</c>) of a
    /// paragraph-list format (<see cref="ClosedFormats.IsParagraphList"/>: the configuration section, the identification
    /// division) whose period is the token just before this one, or null. A paragraph list is closed (§2023:12.3.2,
    /// §1985:VI.4.2), so what follows a header the list does not print is that paragraph's own entries
    /// (<c>SPECIAL-NAME.</c> then <c>DECIMAL-POINT IS COMMA.</c>): the fault is the header, not its first entry's word.</summary>
    public ParserRuleContext? ForeignParagraphRun
    {
        get
        {
            if (!ParserIsThere || PredictionFailedAt || Token.Type == TokenConstants.EOF) return null;
            if (TokenSpan.PreviousDefault((ITokenStream)_recognizer.InputStream, Token.TokenIndex) is not { } previous) return null;
            for (var c = LastClosedConstruct(_recognizer.Context as ParserRuleContext, previous.TokenIndex); c is not null;
                 c = ParseTreeTail.LastRuleChild(c))
                if (ClosedFormats.ForeignParagraphHeader(c) is { } run)
                    return c.Stop?.TokenIndex == previous.TokenIndex ? run : null;
            return null;
        }
    }

    /// <summary>The run (<see cref="ResidueRun"/>) that is a LOCALE clause of the SPECIAL-NAMES paragraph (§2023:12.3.7.2) with no word as its
    /// locale-name: the clause's keyword is a word the parser reads by its text, so <c>LOCALE DE IS "de-DE"</c> opens the error
    /// production at LOCALE and dies at the reserved word DE. Null for every other run.</summary>
    public ParserRuleContext? LocaleClauseRun
        => ResidueRun is { Parent: CobolParserCore.SpecialNameEntryContext } run && _recognizer is CobolParserCoreBase parser
           && parser.Locale.WritesALocaleClause(run.Start)
            ? run
            : null;

    /// <summary>Does the token end a foreign word run that a period would let the next sentence follow
    /// (<see cref="ResidueRun"/>, <see cref="APeriodLetsTheSentenceFollow"/>): the run's period is forgotten and the token
    /// is the next entry's?</summary>
    public bool EndsARunBeforeTheNextSentence
        => ResidueRun is not null && APeriodLetsTheSentenceFollow();

    /// <summary>Is the token an integer that no entry's level-number can be? In the data division an integer follows a separator
    /// period only as the next entry's level-number, "expressed as a one-digit or two-digit number" (ISO §2023:8.3.2.2.13;
    /// <see cref="LevelNumberCst.IsWrittenAsALevelNumber"/>), so <c>123</c> never does. No forgotten period stands before such a
    /// token: it is an operand or a residue of the entry it is written in. False outside the data division, where an integer after
    /// a period is a paragraph-name of any length.</summary>
    public bool IsNoLevelNumber
    {
        get
        {
            if (Token.Type != CobolLexer.INTEGERLIT) return false;
            for (RuleContext? c = _recognizer.Context; c is not null; c = c.Parent)
                if (c.RuleIndex == CobolParserCore.RULE_dataDivision)
                    return !LevelNumberCst.IsWrittenAsALevelNumber(Token.Text);
            return false;
        }
    }

    /// <summary>The run's opening item (the <c>residueOpening</c> or <c>residueInteger</c> node), the word
    /// <c>ClosedFormatPass</c> refuses by name at bind, so the parse layer names the same one; null without a run.</summary>
    public ParserRuleContext? ResidueRunOpening
        => ResidueRun is { } run && run.GetChild(0) is ParserRuleContext { Start: { } opening } first
           && opening.TokenIndex < Token.TokenIndex
            ? first
            : null;

    /// <summary>Could the construct the parser completed just before the token have gone on with it
    /// (<see cref="ClosedJustBefore"/>'s re-simulation takes the token where a general format prints it, not as the opening of a
    /// residue run)? False where no construct was closed there.</summary>
    public bool ClosedConstructTakes() => ClosedJustBefore() is var (_, _, walk) && walk.TakesInAFormat(Token.Type);

    /// <summary>Every token the construct the parser completed just before the token could still take (<see cref="ClosedJustBefore"/>),
    /// the predicates of its rules evaluated as they are for what the position itself admits, so the two can be compared; null where
    /// no construct was closed there.</summary>
    public IntervalSet? ClosedConstructCouldTake() => ClosedJustBefore() is var (closed, _, walk)
        ? ResimulationWalk.AdmittedAt(_recognizer, _recognizer.Atn.ruleToStartState[closed.RuleIndex], closed, closed.Start, Token)?.Tokens ?? walk.Expected()
        : null;

    /// <summary>Could a user-defined word stand at the token? The three readings the strategy
    /// already makes of a refused token, each asked of the token read as a user-defined word (<c>IDENTIFIER</c>, the
    /// type the reservation gate retypes a word §2023:8.9 leaves free to): the parse where it stands takes one (an
    /// operand of the statement still open); the construct the parser closed just before it does
    /// (<see cref="ClosedJustBefore"/>: <c>MOVE 1 TO W-N CONSTANT W-K</c>, whose receiving list would go on); or a
    /// separator period would let the sentence that starts at the token follow
    /// (<see cref="APeriodLetsTheSentenceFollow"/>: a paragraph header, <c>STOP RUN CONSTANT.</c>). True where
    /// the expected set cannot be computed, so a report the parse cannot read keeps the §2023:8.9 diagnosis.</summary>
    public bool TakesAUserWord()
    {
        int word = CobolKeywordTokens.IdentifierType;
        if (Expected() is not { } expected) return true;
        return expected.Contains(word)
               || ClosedJustBefore() is var (_, _, walk) && walk.Takes(word)
               || APeriodLetsTheSentenceFollow();
    }

    /// <summary>Would the source go on if the word were the user-defined word it stands for? Does the
    /// parse, having taken an <c>IDENTIFIER</c> at the token, take the token after it? <c>PERFORM UNTIL RECEIVE = 1</c>
    /// does (the condition goes on with '='); <c>MOVE W-X TO SEND TO W-X.</c>, the receiver list of a MOVE the next
    /// statement's verb was taken for, does not, and its recovery is the resynchronization that consumes the word
    /// (<c>CobolErrorStrategy.IsReportedReservedOperand</c>): reading the word as the name there would only move the fault to the
    /// token after it. Asked of a walk to the token of its own (the one of <see cref="Walk"/> is shared by the hints
    /// and this one moves), wherever the parser stands, so a prediction that failed at the token while the parser
    /// stands at the decision's first (<c>PERFORM VARYING RECEIVE FROM 1 BY 1 UNTIL …</c>) is answered like a
    /// mismatch at it. False where the walk cannot reach the token.</summary>
    public bool NameLetsTheSourceContinue()
    {
        if (!WalkAfterTheName(out var walk)) return false;
        var next = TokenSpan.NextDefault((ITokenStream)_recognizer.InputStream, Token.TokenIndex);
        return next is not { Type: not TokenConstants.EOF } || walk.Takes(next.Type);
    }

    /// <summary>How much of the source does the word, read as the user-defined word it stands for, carry?
    /// The number of tokens from the word on (the word included) the parse takes with an <c>IDENTIFIER</c>
    /// at the word, up to the first token it cannot take: <c>MOVE W-X TO ADD 1 TO.</c> stops at the 1 (reach 1), <c>MOVE
    /// W-X TO DISPLAY W-Y UPON.</c> at the period after UPON; <see cref="int.MaxValue"/> where it takes every token up
    /// to the separator period, and the period (<c>MOVE W-X TO MOVE W-Y.</c>, <c>DISPLAY RECEIVE W-X.</c>). The extent the
    /// statement reading of the word (<see cref="SpeculativeReadings.ReadStatementAt"/>) is weighed against: the reading
    /// that stops earlier is the one that has the fault, and the one that goes further is the one the report names. 0
    /// where the walk cannot reach the token.</summary>
    public int NameReach()
    {
        if (!WalkAfterTheName(out var walk)) return 0;
        var stream = (ITokenStream)_recognizer.InputStream;
        int reach = 1;
        for (var next = TokenSpan.NextDefault(stream, Token.TokenIndex); next is { Type: not TokenConstants.EOF }; next = TokenSpan.NextDefault(stream, next.TokenIndex))
        {
            if (next.Type == CobolLexer.DOT) return walk.Takes(CobolLexer.DOT) ? int.MaxValue : reach;
            if (!walk.Consume(next.Type)) return reach;
            reach++;
        }
        return int.MaxValue;
    }

    /// <summary>The walk to the token with an <c>IDENTIFIER</c> taken at it, or false where there is none: the token was
    /// carried forward, the walk cannot reach it, or the parse takes no user-defined word there.</summary>
    private bool WalkAfterTheName(out ResimulationWalk walk)
    {
        walk = null!;
        if (CarriedForward || ResimulationWalk.To(_recognizer, Token) is not { } w
            || !w.Consume(CobolKeywordTokens.IdentifierType)) return false;
        walk = w;
        return true;
    }

    /// <summary>The construct the parser completed at token <paramref name="previous"/>, the last token before the
    /// one it stands at: the last child of the innermost open rule that holds one (a rule entered at the reported
    /// token holds none yet), when that child is a rule context ending there; null when the last thing written is
    /// a token of the open rule itself (nothing was closed).</summary>
    private static ParserRuleContext? LastClosedConstruct(ParserRuleContext? context, int previous)
    {
        for (ParserRuleContext? c = context, entered = null; c is not null; entered = c, c = c.Parent as ParserRuleContext)
        {
            int last = c.ChildCount - 1;
            if (last >= 0 && ReferenceEquals(c.GetChild(last), entered)) last--;
            if (last < 0) continue;
            return c.GetChild(last) is ParserRuleContext { Start: { } start, Stop: { } stop } closed
                   && stop.TokenIndex == previous && start.TokenIndex <= stop.TokenIndex
                ? closed
                : null;
        }
        return null;
    }

    /// <summary>The walk to the token: re-simulated from the parser once, on first use; or, carried forward, the
    /// walk that found the token.</summary>
    public ResimulationWalk? Walk
    {
        get
        {
            if (!_walked) (_walk, _walked) = (ResimulationWalk.To(_recognizer, Token), true);
            return _walk;
        }
    }

    /// <summary>The token's LT index from the parser (1 where the parser stands at it); int.MaxValue when it was
    /// carried forward, lies behind the parser, or past the end of input.</summary>
    public int Lookahead
    {
        get
        {
            if (_lookahead != 0) return _lookahead;
            var stream = (ITokenStream)_recognizer.InputStream;
            _lookahead = int.MaxValue;
            for (int k = 1; !CarriedForward; k++)
            {
                var at = stream.LT(k);
                if (at.TokenIndex == Token.TokenIndex) { _lookahead = k; break; }
                if (at.TokenIndex > Token.TokenIndex || at.Type == TokenConstants.EOF) break;
            }
            return _lookahead;
        }
    }

    /// <summary>Does the parser stand at the token?</summary>
    private bool ParserIsThere => !CarriedForward && ParserTokenIndex == Token.TokenIndex;

    /// <summary>A walk of the grammar to <paramref name="earlier"/>, a token written before this one: from the parser where it stands before that
    /// token, else through the construct that holds it, the one the parser completed last or the innermost one still open; or null.</summary>
    public ResimulationWalk? WalkTo(IToken earlier)
    {
        if (ParserTokenIndex <= earlier.TokenIndex) return ResimulationWalk.To(_recognizer, earlier);
        var around = ClosedJustBefore()?.Closed ?? _recognizer.Context as ParserRuleContext;
        while (around is not null && !(around.Start is { } start && start.TokenIndex <= earlier.TokenIndex)) around = around.Parent as ParserRuleContext;
        return around is null ? null : ResimulationWalk.Over(_recognizer, around, before: earlier);
    }

    /// <summary>Is the entry's own name due at the token? The token is the first word after the
    /// level-number of a data description entry that has written no data-name, so it is read two ways at once, as the
    /// entry-name and as the first clause (<see cref="ClosedFormats.EntryAwaitingItsName"/>). False where the report was
    /// carried forward, a name or a clause stands between, or the slot yields to what follows the entry
    /// (<see cref="EntrySlotYields"/>).</summary>
    public bool EntryNameIsDue => FollowsALevelNumber && !EntrySlotYields;

    /// <summary>Does the word after the level-number name no entry because it begins what follows one?
    /// ISO §2023:13.16.2 ends the entry with a separator period, and a level-number whose period is forgotten runs into
    /// the next line: the word and the one after it write a header wherever it may stand
    /// (<see cref="WritesAHeader"/>: <c>01 FILE SECTION.</c> in the working-storage section), or a period lets them begin
    /// what follows (<see cref="PeriodIsMissingBeforeTheEntrySlot"/>). Such a word is no reserved word written as a name
    /// and no clause.</summary>
    public bool EntrySlotYields => FollowsALevelNumber && (WritesAHeader || PeriodIsMissingBeforeTheEntrySlot);

    /// <summary>Is the word after the level-number what the entry's missing period ran into: do a
    /// period, the token and the word after it read on (<c>01</c> then <c>LINKAGE SECTION.</c>, <c>END PROGRAM P.</c>)?
    /// Two tokens, because the first alone cannot tell <c>01 LINKAGE SECTION.</c> from <c>01 LINKAGE PIC X.</c>, a name
    /// written, and the sentence after them holds faults of its own, reported after the period's
    /// (<c>01 END PROGRAM P Q.</c>). The report and the slot ask this one question (hint 14, <see cref="EntrySlotYields"/>;
    /// two questions would leave a word that passes one and fails the other with neither report).
    /// The word before the token is the level-number, so a header cannot have run into it, the second reading of
    /// <see cref="APeriodLetsTheSentenceFollow"/>.</summary>
    public bool PeriodIsMissingBeforeTheEntrySlot
        => _periodIsMissingBeforeTheEntrySlot ??= FollowsALevelNumber && Walk is { } walk
           && TokenSpan.NextDefault((ITokenStream)_recognizer.InputStream, Token.TokenIndex) is { } next
           && walk.TakesAll([CobolLexer.DOT, Token.Type, next.Type]);

    private bool? _periodIsMissingBeforeTheEntrySlot;

    /// <summary>Does the token begin its fixed-form line in area A? The reference format's own fact
    /// (<see cref="CobolParserCoreBase.OpensAreaA"/>), not a guess: in the COBOL-85 reference format only an area-A item or
    /// a level-number begins its line there, and the entry or sentence before it, continued on a later line, goes on in
    /// area B (§1985:IV.7.3.3), so such a token begins what follows a separator period, never more of the construct before
    /// it. False at every edition without areas (from COBOL-2002 on, §2023:6.3.1) and in free form, where the guesses
    /// stand alone.</summary>
    public bool OpensAreaA => _recognizer is CobolParserCoreBase parser && parser.OpensAreaA(Token);

    /// <summary>Is the separator period before an area-A opening missing? The token begins its line in
    /// area A (<see cref="OpensAreaA"/>) and a period lets the sentence that starts at it follow
    /// (<see cref="APeriodLetsTheSentenceFollow"/>). The token stream already holds the period before an opening of the
    /// shapes <c>MissingPeriodStream</c> knows, so a fault at an opening is one the stream did not name: the
    /// expected-set reading of hint 14 cannot see the period there, and the area says it is missing. Where the token is one
    /// the reference format puts after a separator period (<see cref="OpensTheNextEntry"/>) no walk is asked: the entry or
    /// sentence before it ends there, so its period is missing whatever state the statement before it was left in
    /// (<c>GO TO P2</c> then <c>P1.</c> fails inside GO TO's Format 2).</summary>
    public bool PeriodIsMissingBeforeAnAreaAOpening => OpensAreaA && (OpensTheNextEntry || APeriodLetsTheSentenceFollow());

    /// <summary>Is the token the next entry's level-number or the next procedure header's name?
    /// The fact the token stream's virtual period stands for (<see cref="CobolParserCoreBase.OpensTheNextEntry"/>,
    /// <c>MissingPeriodStream</c>), read where the parse stands: an integer that begins its line in area A in the data division, or a token that begins
    /// its line in area A in a sentence and writes a header (§1985:IV.7.3.3, §1985:IV.7.3.2). The kind-refusal (hint 0i)
    /// and the ended-statement diagnosis yield to it: what the position expected is no fault of a token the reference
    /// format puts after a separator period.</summary>
    public bool OpensTheNextEntry => _recognizer is CobolParserCoreBase parser && parser.OpensTheNextEntry(Token);

    /// <summary>Is the token what follows a word that ends in a hyphen? §1985:IV.4.2.2.1: "the hyphen may not
    /// appear as the first or last character in such words", and the lexer cuts <c>A-</c> into the word <c>A</c> and a MINUS that
    /// touches it (<see cref="WordCharacterScreen"/> joins them back and refuses the word, COBOL2773). The parse then takes that
    /// MINUS for an operator or a clause word and dies at the token after it (<c>SOURCE-COMPUTER. A-.</c> dies at the period): a
    /// consequence of the one fault the word screen reports, never a second one. True when the token is such a MINUS or comes
    /// right after one, the MINUS touching the word-character token before it and no word character after it.</summary>
    public bool FollowsAHyphenEdgeWord
    {
        get
        {
            var stream = (ITokenStream)_recognizer.InputStream;
            var minus = Token.Type == CobolLexer.MINUS ? Token : TokenSpan.PreviousDefault(stream, Token.TokenIndex);
            if (minus is not { Type: CobolLexer.MINUS } || TokenSpan.PreviousDefault(stream, minus.TokenIndex) is not { } word
                || !TokenSpan.Abut(word, minus) || !WordCharacterScreen.IsWordCharacters(word))
                return false;
            var after = TokenSpan.NextDefault(stream, minus.TokenIndex);
            return after is null || !TokenSpan.Abut(minus, after) || !WordCharacterScreen.IsWordCharacters(after);
        }
    }

    /// <summary>Is the token the first word after the level-number of an entry that has written no name? The parser
    /// stands inside the entry (its context holds the level-number, <see cref="ClosedFormats.EntryAwaitingItsName"/>), or
    /// stands before it: a section's entry loop failed its prediction at the token (<c>SCREEN SECTION.</c> then
    /// <c>01 LINKAGE SECTION.</c>), the level-number is the one word the parse has not taken, and the walk to the token
    /// has an entry that prints a level-number and an optional name open
    /// (<see cref="ClosedFormats.LevelNumberEntryRules"/>).</summary>
    public bool FollowsALevelNumber
        => _followsALevelNumber ??= !CarriedForward && TokenSpan.PreviousDefault((ITokenStream)_recognizer.InputStream, Token.TokenIndex) is { Type: CobolLexer.INTEGERLIT } previous
           && (ClosedFormats.EntryAwaitingItsName(_recognizer.Context) is { } entry
               ? previous.TokenIndex == entry.LevelNumber?.TokenIndex
               : ParserTokenIndex == previous.TokenIndex
                 && Walk?.OpenRuleNames().Any(ClosedFormats.LevelNumberEntryRules.Contains) == true);

    private bool? _followsALevelNumber;

    /// <summary>Do the token and its neighbour write a SECTION or DIVISION header: the token is SECTION
    /// or DIVISION (<see cref="ParserGrammarFacts.ClosesAHeader"/>), or the word before one? Such a run is a STRUCTURE fault
    /// wherever it stands, a header out of order or after a missing period, never a clause or an entry-name.</summary>
    public bool WritesAHeader => HeaderOpening is not null;

    /// <summary>The word that opens the header the token and its neighbour write: the token when
    /// the word after it is SECTION or DIVISION, the word before it when the token is that closing word; null when they
    /// write no header. A foreign run that begins before this word is a run the header merely ended (named); a
    /// run that begins at it is the header's own name (<c>PIC X MAIN SECTION.</c>), a structure fault.</summary>
    public IToken? HeaderOpening
    {
        get
        {
            var stream = (ITokenStream)_recognizer.InputStream;
            if (ParserGrammarFacts.ClosesAHeader(Token.Type)) return TokenSpan.PreviousDefault(stream, Token.TokenIndex) ?? Token;
            return TokenSpan.NextDefault(stream, Token.TokenIndex) is { } next && ParserGrammarFacts.ClosesAHeader(next.Type) ? Token : null;
        }
    }

    /// <summary>Is <paramref name="run"/>, the foreign run the token ends, nothing but the name of the header written there
    /// (<see cref="HeaderOpening"/>)?</summary>
    public bool RunIsTheHeadersName(ParserRuleContext run)
        => HeaderOpening is { } opening && run.Start.TokenIndex >= opening.TokenIndex;

    /// <summary>The name of the entry the report stands in: <see cref="ClosedFormats.OwnerName"/> of the
    /// parser's context, and, where a prediction failed ahead of the parser (<c>01 W-A MOVE.</c>: the decision at the
    /// entry's optional name looked past W-A and died at MOVE, with the parser still before the name) the data-name
    /// has not been attached to that context, so the name is the word written after the level-number when that word can
    /// only be an entry-name (<see cref="ParserGrammarFacts.EntryNameOnlyWords"/>) and the parser has not passed it. Null
    /// where the entry is unnamed or the reading is ambiguous.</summary>
    public string? OwnerName()
    {
        if (ClosedFormats.OwnerName(_recognizer.Context) is { } attached) return attached;
        if (CarriedForward || ClosedFormats.EntryAwaitingItsName(_recognizer.Context) is not { Entry: CobolParserCore.DataDescriptionEntryContext, LevelNumber: { } levelNumber })
            return null;
        return TokenSpan.NextDefault((ITokenStream)_recognizer.InputStream, levelNumber.TokenIndex) is { } written
               && written.TokenIndex < Token.TokenIndex && ParserTokenIndex <= written.TokenIndex
               && ParserGrammarFacts.EntryNameOnlyWords.Contains(written.Type)
            ? WrittenSource.Of(written)
            : null;
    }

    /// <summary>The tokens the parse could take at the token, or null.</summary>
    public IntervalSet? Expected() => ParserIsThere ? _recognizer.GetExpectedTokens() : Walk?.Expected();

    /// <summary>What the parse admits at the token, every predicate on the way to it evaluated, or null when that walk
    /// cannot reach it (<see cref="ResimulationWalk.AdmittedAt"/>): from where the parser stands, or, carried forward,
    /// from the start of the construct closed early. Unlike <see cref="Expected"/>, it is walked even where the parser
    /// stands at the token, because the parser's own expected set is predicate-blind too. Computed once.
    /// <para>A predicate can keep a reserved word out of a name position: LOCALE has no lexer token and is an IDENTIFIER, and FREE is a
    /// word some edition leaves free, so a predicate and not the token's type refuses them where a user-defined word is due (the first item of
    /// <c>SYMBOLIC CHARACTERS FOR ALPHANUMERIC</c> before <c>LOCALE FR IS "fr-FR"</c>, the section-name after <c>DECLARATIVES.</c>):
    /// every path then refuses the word and the walk admits nothing. A word ISO §2023:8.9 reserves is no user-defined word (§2023:8.3.2.1 SR1),
    /// so in that case the walk is repeated with no predicate asked at the token, which reports what the position takes of any
    /// other word.</para></summary>
    public Admitted? Admitted()
    {
        if (_admittedAsked) return _admitted;
        _admittedAsked = true;
        if (Token.Type == TokenConstants.EOF) return null;
        _admitted = WalkToAdmitted(whateverTheWordIs: false);
        if (_admitted is { Tokens.Count: 0, Words.Count: 0 } && (_recognizer as CobolParserCoreBase)?.EditionWords.IsReserved(Token) == true)
            _admitted = WalkToAdmitted(whateverTheWordIs: true);
        return _admitted;
    }

    private Admitted? WalkToAdmitted(bool whateverTheWordIs)
    {
        var atn = _recognizer.Atn;
        return _closed is { } closed
            ? ResimulationWalk.AdmittedAt(_recognizer, atn.ruleToStartState[closed.RuleIndex], closed, closed.Start, Token, whateverTheWordIs)
            : ResimulationWalk.AdmittedAt(_recognizer, atn.states[_recognizer.State], _recognizer.Context,
                ((ITokenStream)_recognizer.InputStream).LT(1), Token, whateverTheWordIs);
    }

    private Admitted? _admitted;
    private bool _admittedAsked;

    /// <summary>May a sentence begin at the token, which a separator period precedes? A literal
    /// written where the next sentence would begin (<c>DISPLAY "A". "B".</c>) fails where the parser has left every
    /// sentence, paragraph and section that might have taken it: the procedure division's lists end where their
    /// next token is not their own, and the error surfaces at the program's end, whose expected set (END PROGRAM, the
    /// next program, the end of the file) names nothing about a sentence. The boundary is read from the parse
    /// instead: the rule whose last token is that period (the sentence it ended, the paragraph, section or division
    /// header it ended), re-simulated over its own tokens in its real context
    /// (<see cref="ResimulationWalk.Over"/>), may be followed there by every token a statement begins with. A parser that is still
    /// in the list of sentences answers for itself.</summary>
    public bool SentenceMayBeginAt()
    {
        var stream = (ITokenStream)_recognizer.InputStream;
        if (TokenSpan.PreviousDefault(stream, Token.TokenIndex) is not { } period || !TokenSpan.EndsSentence(period)) return false;
        if (ParserIsThere && ParserGrammarFacts.StatementBlockStart.ToIntegerList().TrueForAll(_recognizer.GetExpectedTokens().Contains)) return true;
        ParserRuleContext? owner = null;
        for (var c = _recognizer.Context; c is not null; c = ParseTreeTail.LastRuleChild(c))
            if (c.Stop?.TokenIndex == period.TokenIndex) owner = c;
            else if (owner is not null) break;
        return owner is not null && ResimulationWalk.Over(_recognizer, owner, throughItsPeriods: true) is { } walk
               && ParserGrammarFacts.StatementBlockStart.ToIntegerList().TrueForAll(walk.Takes);
    }

    /// <summary>The rules open at the token, or null.</summary>
    public string[]? OpenRules() => ParserIsThere ? _recognizer.GetRuleInvocationStack().ToArray() : Walk?.OpenRuleNames();

    /// <summary>Does the format of <paramref name="own"/>, a statement on the parser's own stack, want more of it at the token
    /// (<see cref="ResimulationWalk.IsUnfinished"/>)? A parser that stands before the token, at a decision inside the statement, may have
    /// the statement's last word between the two. True where the walk cannot reach the token.</summary>
    public bool IsUnfinished(ParserRuleContext own) => Walk?.IsUnfinished(own) != false;

    /// <summary>Would a separator period let the sentence that starts at the token follow: does the parse at the
    /// token take a period and the head of that sentence (<see cref="SentenceHeadFrom"/>), or a period, the word before the token
    /// and then the same? The head alone is asked: a fault further on in the sentence is the sentence's own, and it does
    /// not write the period (<c>MAIN</c> then <c>IF (A &lt; 9 DISPLAY "Y" END-IF.</c>).
    /// The second reading is the header a missing period ran into the statement before it: in <c>MOVE 1 TO A</c>
    /// then <c>S2 SECTION.</c> the S2 is a second receiving operand, and the parse dies at SECTION, which no period
    /// lets follow, while <c>. S2 SECTION</c> is the next section. A period the position merely admits (<c>05
    /// A(1)</c>: one may end the entry after A) is not enough, and neither is a
    /// period that lets just the token follow: a word several context-sensitive words may be spelled (IGNORING, RETRY,
    /// PREVIOUS …) is a legal paragraph-name, so in <c>WRITE R IGNORING LOCK.</c> a period before IGNORING
    /// parses, and the LOCK after it, which no paragraph header takes, decides that no period is missing.
    /// Both readings rest on the word before the token being a
    /// word, so one whose characters no edition's Annex B permits makes neither a reading
    /// (<see cref="CobolCharacterRepertoire.IsWordAtSomeEdition"/>): the lexer takes a line holding only U+00A0 for a
    /// word (its word class is a superset, narrowed at bind), and "a period may be missing" after it would name a
    /// paragraph header the source does not hold.</summary>
    public bool APeriodLetsTheSentenceFollow()
    {
        if (IsNoLevelNumber || Walk is not { } walk || Token.Type == TokenConstants.EOF) return false;
        var stream = (ITokenStream)_recognizer.InputStream;
        var before = TokenSpan.PreviousDefault(stream, Token.TokenIndex);
        if (before is { Type: CobolLexer.IDENTIFIER } && !CobolCharacterRepertoire.IsWordAtSomeEdition(CobolWordRule.WrittenText(before)))
            return false;
        var sentence = SentenceHeadFrom(stream, Token);
        return walk.TakesAll([CobolLexer.DOT, .. sentence])
               || before is not null && walk.TakesAll([CobolLexer.DOT, before.Type, .. sentence]);
    }

    /// <summary>The types of the two tokens the sentence, entry or header that starts at <paramref name="first"/> begins with, fewer where
    /// one is a separator period, closes a header (<see cref="ParserGrammarFacts.ClosesAHeader"/>) or is the input's last. Two,
    /// the measure of <see cref="PeriodIsMissingBeforeTheEntrySlot"/> and of <see cref="UnitTailDiscard.Resumes"/>: the first alone cannot
    /// tell the start of a sentence from a phrase of the statement before it. Three where the first is an integer, which a phrase may
    /// hold too: <c>80 COLS 10 LINES.</c> is a PAGE clause's phrases in the wrong order, and <c>10 LINES</c> begins an entry only with the
    /// LINE clause's operand after it.</summary>
    private static int[] SentenceHeadFrom(ITokenStream stream, IToken first)
    {
        List<int> head = [first.Type];
        int measure = first.Type == CobolLexer.INTEGERLIT ? 3 : 2;
        for (var last = first; head.Count < measure && last.Type != CobolLexer.DOT && !ParserGrammarFacts.ClosesAHeader(last.Type)
               && TokenSpan.NextDefault(stream, last.TokenIndex) is { Type: not TokenConstants.EOF } next; last = next)
            head.Add(next.Type);
        return [.. head];
    }

    /// <summary>The statement the parser completed just before the token, when it cannot take the token,
    /// named from its rule (<c>writeStatement</c> → WRITE) as <see cref="ResimulationWalk.EmptyBlockOwner"/>
    /// names one; or null. The parser stands at the token (a prediction that failed earlier, or at the token, speaks
    /// of another place), the construct it closed last (<see cref="LastClosedConstruct"/>) ends at the token before
    /// it and holds a statement ending there, and that construct, re-simulated in full context from its own start
    /// over every path (<see cref="ResimulationWalk.Over"/>), cannot take the token. A construct that can take it was
    /// closed early by an SLL prediction that did not know what may follow (<see cref="CarryForward"/>): the phrase
    /// is the format's, and the fault lies further on.
    /// <para><b>Which statement is named.</b> The innermost of the statement that ended and the statements still open
    /// around it whose format prints the token AFTER a statement it holds (<see cref="ParserGrammarFacts.TokensAfterANestedStatement"/>):
    /// a second ELSE after <c>IF c DISPLAY "A" ELSE DISPLAY "B"</c> follows a complete DISPLAY, but the format that
    /// prints ELSE, once, is the IF's, and naming DISPLAY would send the reader to the wrong statement. A token no
    /// enclosing statement prints there (a misspelled word, an unprinted phrase) is the innermost statement's,
    /// wherever else the enclosing one prints it: the <c>&gt;</c> of <c>IF c MOVE 1 TO A &gt; 2</c> belongs to the
    /// IF's condition, which the MOVE follows, so the IF has not ended and the MOVE has.</para></summary>
    public string? StatementThatEndedBefore()
    {
        // After a recovery no construct ends just before the token: the word can only repeat a phrase of a statement it left.
        string? RepeatsAPhraseOfALeftStatement() => AStatementMayEndBefore() ? LeftStatementPrintingTheToken?.Invoke() : null;
        if (ClosedJustBefore() is not var (closed, previous, walk)
            || StatementEndingAt(closed, previous) is not { } ended)
            return RepeatsAPhraseOfALeftStatement();
        // The walk evaluates no predicate, so every statement with conditional phrases takes the words of any.
        if (walk.Consume(Token.Type))
            return ConditionalPhraseAssociation.PhraseAt((ITokenStream)_recognizer.InputStream, Token.TokenIndex) is null
                ? null : RepeatsAPhraseOfALeftStatement();
        for (ParserRuleContext? c = ended; c is not null; c = c.Parent as ParserRuleContext)
            if (ParserGrammarFacts.IsStatementRule(c.RuleIndex) && ParserGrammarFacts.TokensAfterANestedStatement(c.RuleIndex).Contains(Token.Type))
                return StatementNames.Of(c);
        // A statement the recovery left is no ancestor of the one that ended, though it is the one whose format prints the
        // token (a second ELSE after `IF A DISPLAY "Q" IF B END-IF ELSE DISPLAY "Z"`).
        return LeftStatementPrintingTheToken?.Invoke() ?? StatementNames.Of(ended);
    }

    /// <summary>The innermost statement rule context at or below <paramref name="context"/> whose last token is
    /// <paramref name="last"/> (the last child that holds a token, down), or null.</summary>
    private static ParserRuleContext? StatementEndingAt(ParserRuleContext context, int last)
    {
        if (context.Stop is not { } stop || stop.TokenIndex != last || context.Start.TokenIndex > last) return null;
        for (int k = context.ChildCount - 1; k >= 0; k--)
        {
            if (context.GetChild(k) is not ParserRuleContext child) break;   // a token ends the context: nothing deeper
            if (child.Stop is not { } childStop || childStop.TokenIndex != last || child.Start.TokenIndex > last) continue;
            if (StatementEndingAt(child, last) is { } deeper) return deeper;
            break;
        }
        return ParserGrammarFacts.IsStatementRule(context.RuleIndex) ? context : null;
    }

    /// <summary>The statement whose required imperative-statement is empty at the token, named from its rule
    /// (<c>ifStatement</c> → IF, <c>searchAllStatement</c> → SEARCH ALL), or null. Asked of the parse itself
    /// (<see cref="ResimulationWalk.EmptyBlockOwner"/>), even when the parser stands at the token: an expected-set
    /// test alone (every statement start expected, the token none) also holds after a complete statement and
    /// after a condition the token wrongly continues (<c>IF A NOT &lt;&gt; B</c>).</summary>
    public string? EmptyBlockOwner() => OwnerOfAnEmptyBlockBefore(Token.Type);

    /// <summary>Is a statement due at the token, and nothing else, after which the statement that holds it takes <paramref name="terminator"/>? After the word PERFORM alone a procedure-name may be what is
    /// missing.</summary>
    public bool IsAnEmptyBlockBefore(int terminator) => Expected()?.Contains(CobolLexer.IDENTIFIER) == false && OwnerOfAnEmptyBlockBefore(terminator) is not null;

    private string? OwnerOfAnEmptyBlockBefore(int next)
    {
        var start = ParserGrammarFacts.StatementBlockStart;
        if (start.Contains(Token.Type)) return null;   // it can start a statement: a later error
        // A block begun at the token expects every statement start. Where the parser stands at the token, its own
        // expected set rules that out without a walk: a necessary condition, never the test.
        if (ParserIsThere && Expected() is { } expected && !start.ToIntegerList().TrueForAll(expected.Contains)) return null;
        return Walk?.EmptyBlockOwner(next);
    }
}
