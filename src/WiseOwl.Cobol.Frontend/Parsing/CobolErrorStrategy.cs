// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Misc;
using Antlr4.Runtime.Atn;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Frontend.Cst;          // ClosedFormats: the one table of closed general formats (0g)

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// COBOL-aware error strategy that replaces ANTLR's generic messages with
/// actionable, human-readable diagnostics. Pattern-matches common COBOL
/// mistakes and suggests fixes.
/// </summary>
public sealed class CobolErrorStrategy : DefaultErrorStrategy
{
    /// <summary>The statements the recovery left before their end, and what is still due to each.</summary>
    private readonly RecoveryLedger _ledger = new();

    /// <summary>The last report's verdict on its fault, which the recovery after it reads: what the one
    /// report path (<see cref="Report"/>) decided about the fault, kept in one place so a reader sees every fact a
    /// recovery takes on the report's say-so. <see cref="Report"/> writes it; <see cref="Recover"/>,
    /// <see cref="ConsumeUntil"/>, <see cref="BeginUnitTailDiscard"/> and <see cref="IsReportedReservedOperand"/> read and
    /// retire its flags. The strategy is created per parse (<c>CobolTokenStream</c>), so it never crosses programs.</summary>
    private struct ReportedFault
    {
        /// <summary>The token indexes the last report covered: every token from where the parser stood through the token
        /// it named; empty before the first.</summary>
        public (int From, int Through) Covered;

        /// <summary>Did the last report name a fault whose tail the recovery cannot place (<see cref="OrphansItsTail"/>)?
        /// The recovery that follows it discards the rest of the sentence or entry (<see cref="ConsumeUntil"/>).</summary>
        public bool OrphansItsTail;

        /// <summary>Did the last report name its token's §2023:8.9 violation (<see cref="ReservedWordUse"/>)? The recovery that
        /// follows it consumes that token as the operand it stood for (<see cref="IsReportedReservedOperand"/>).</summary>
        public bool NamedAReservedWordUse;

        /// <summary>Did the last report retype a word ahead of the parser so that the construct is parsed afresh from the
        /// decision's first token (<see cref="ReadsAsTheNameAhead"/>)? Its recovery then resumes there (<see cref="Recover"/>).</summary>
        public bool ReparsedFromItsStart;

        /// <summary>The index of the last token of the comma decimal the last report named (<see cref="TokenSpan.CommaDecimalAt"/>), or -1.
        /// The literal is one character-string, so the recovery never resumes at a token inside it (<see cref="ConsumeUntil"/>).</summary>
        public int LiteralThrough = -1;

        public ReportedFault() => Covered = (-1, -2);
    }

    /// <summary>The last report's verdict on its fault (<see cref="ReportedFault"/>).</summary>
    private ReportedFault _fault = new();

    /// <summary>The §2023:8.9 messages already given for a reserved word named as a procedure (<see cref="Report"/>): one word, one
    /// violation.</summary>
    private HashSet<string>? _procedureWordsNamed;

    /// <summary>The token index of the opening word of the last foreign word run refused in a report of its own;
    /// a run's end met by a second report is not a second refusal.</summary>
    private int _lastRunRefused = -1;

    /// <summary>Is this the first refusal of the run opened at <paramref name="opening"/> (and, if so, note it)?</summary>
    private bool NoteRunRefused(IToken opening)
        => opening.TokenIndex > _lastRunRefused && (_lastRunRefused = opening.TokenIndex) >= 0;

    /// <summary>One report per fault. A failed adaptive prediction reports the token where every
    /// alternative died while the parser still stands at the decision's first token, and the recovery resumes there:
    /// after an open <c>IF … ELSE IF … END-IF</c> the parse re-takes the END-IF and the next statement and fails at the
    /// same token again, so <c>IF LENGTH OF X = 30</c> would draw the same COBOL0001 twice where the lone IF draws it once.
    /// A report carried forward from where the parser stood to the token where the closed construct's own parse dies
    /// covers the tokens between the same way (the recovery resumes among them). One fault is one diagnostic; a later
    /// report at a token the last one covered is that fault re-met by the recovery, never a new one. Nor is the end of a residue run the
    /// recovery opened at such a token: <c>OCCURS +1.5 TIMES</c> is refused at the sign, the clause list then reads <c>+1.5</c> as
    /// a run, and the run's report at TIMES would name the sign again.</summary>
    private bool Reported(OffendingPosition at)
        => IsCovered(at.Token) || at.ResidueRunOpening?.Start is { } opening && IsCovered(opening);

    private bool IsCovered(IToken token) => token.TokenIndex >= _fault.Covered.From && token.TokenIndex <= _fault.Covered.Through;

    /// <summary>The one report path every Report* override takes: the one-report-per-fault rule, the hints, the position
    /// the report names, the message. A structural diagnosis of the token where the parser stands (a hint of
    /// <see cref="HintRank.Structural"/> rank or above it) is the report; only where the hints there are
    /// guesses or none is the report carried forward into a construct the prediction closed early
    /// (<see cref="OffendingPosition.Carried"/>), and then worded as the failed prediction the same
    /// failure draws inside an open construct, so a fault draws one message at every depth. Every report kind reads
    /// its hints off the same position (<see cref="OffendingPosition.Expected"/>, <see cref="OffendingPosition.OpenRules"/>),
    /// never off an expected set only some kinds carry: a report the one-report rule suppresses can say nothing the
    /// report it repeats could not.</summary>
    private void Report(Parser recognizer, IToken token, RecognitionException? e, ErrorKind kind)
    {
        if (recognizer is CobolParserCoreBase { ErrorsAreNoLongerShown: true } full)
        {
            full.CountUnreportedParseError();
            return;
        }
        bool predictionFails = false;
        if (recognizer is CobolParserCoreBase { Prediction: { } prediction })
        {
            // Only a fault of the text is reported. What the parse guessed before it is settled with it.
            if (prediction.WasMisled((ITokenStream)recognizer.InputStream, token)) throw new MisledParseException();
            predictionFails = prediction.WouldHaveFailedAt(token);
            prediction.ForgetGuesses();
        }
        var diedAt = token;
        token = HeaderAnEntryLoopReadAsAName(recognizer, token) ?? token;
        // A comma decimal is one literal, whichever of its tokens the parse died at: the report reads it whole, at its first character.
        // The position is the literal's (OffendingPosition), and one the parse cut in two is where the literal begins.
        int literalThrough = -1;
        OffendingPosition? cut = null;
        if (TokenSpan.CommaDecimalAt((ITokenStream)recognizer.InputStream, token) is { } comma)
        {
            literalThrough = comma.Last;
            if (comma.Literal.TokenIndex < token.TokenIndex) cut = OffendingPosition.OfACutLiteral(recognizer, comma.Literal);
        }
        // A fault draws one message whether or not the parentheses round it were outlined for the prediction.
        if (predictionFails) kind = ErrorKind.NoViableAlternative;
        var at = cut ?? new OffendingPosition(recognizer, token, !predictionFails && IsPredictionFailedAt(e, token));
        if (cut is not null) kind = ErrorKind.InputMismatch;
        at.LeftStatementPrintingTheToken = () => _ledger.NameOfALeftStatementPrinting(recognizer, token);
        if (Reported(at))
        {
            // The fault re-met from outside the statement that holds it: the prediction closed that statement before the fault.
            if (RecoveryLedger.StandsInAStatementList(recognizer)) _ledger.NoteLeftAtTheEndOf(recognizer, recognizer.Context);
            return;
        }
        // An embedded precompiler block the parse cannot take here is the block's own fault, which its reading reports
        // (EmbeddedBlockReading.Report), never a second one naming its text.
        if (token.Type == CobolParserCore.EMBEDDED_BLOCK) return;
        if (IsTheRestOfTheFaultedStatement(recognizer, at.Token)) return;
        if (_ledger.EndsAStatementTheRecoveryLeft(recognizer, at)) return;
        if (_ledger.ContinuesAStatementTheRecoveryLeft(recognizer, at))
        {
            _fault.Covered = (at.Token.TokenIndex, at.Token.TokenIndex);   // the recovery re-meets the word: still the one fault
            return;
        }
        // A foreign word run that the next entry follows with its period missing: the run is refused by
        // name in a report of its own, and this one is the missing period's, which the recovery conjures and goes on from.
        if (at.EndsARunBeforeTheNextSentence && ClosedFormatResidues.ClosedFormatResidue(recognizer, at, predictionFailedAt: false) is { Format: var runFormat }
            && ClosedFormatResidues.ResidueRefusal(recognizer, at, runFormat) is { Subject: { } opening } refusal && NoteRunRefused(opening))
        {
            Notify(recognizer, opening, ParseErrorReport.BuildMessage(opening, ErrorKind.UnwantedToken, [refusal]), e);
        }
        var hints = ParseErrorDiagnoses.GuessCobolIntent(recognizer, at);
        if (!ParseErrorReport.HasStructuralHint(hints) && at.Carried is { } carried)
        {
            if (Reported(carried)) return;
            carried.LeftStatementPrintingTheToken = at.LeftStatementPrintingTheToken;
            (at, kind, hints) = (carried, ErrorKind.NoViableAlternative, ParseErrorDiagnoses.GuessCobolIntent(recognizer, carried));
            // The prediction closed the construct before the fault: each statement it holds that a terminator closes,
            // down its last branch, is left before its end.
            if (carried.ClosedEarly is { } root) _ledger.NoteLeftBefore(recognizer, root);
            // The parser stands before the fault, so a terminator there is still due to the statement it ends.
            for (var closed = carried.ClosedEarly; closed is not null; closed = ParseTreeTail.LastRuleChild(closed))
                _ledger.NoteLeft(recognizer, closed.RuleIndex, closed.Start.TokenIndex, closed, null);
        }
        // It or a statement of the same kind inside it failed, and the terminator written may be either one's: the one fault is that statement's.
        if (hints.Count > 0 && hints.MinBy(h => h.Rank) is { Unclosed: { } lacking }
            && FailedInItsOwnWords(recognizer, lacking.Statement, ParserGrammarFacts.ScopeTerminators.Values.First(t => t.Word == lacking.Terminator), e))
        {
            _fault.Covered = (at.Token.TokenIndex, at.Token.TokenIndex);
            if (at.Token.Type == CobolLexer.DOT) _ledger.NoteUnclosed(lacking.Statement);
            return;
        }
        _faulted = StatementOf(recognizer);
        _fault.LiteralThrough = literalThrough;
        _fault.Covered = (Math.Min(at.ParserTokenIndex, at.Token.TokenIndex),
            Math.Max(Math.Max(at.Token.TokenIndex, diedAt.TokenIndex), _fault.LiteralThrough));
        _fault.OrphansItsTail = OrphansItsTail(hints, kind);
        string? violation = ReservedWordUse(recognizer, at);
        var named = at.Token;
        bool repeatedProcedureWord = false;
        // A word reserved at every edition, written as a procedure-name the parse read as its keyword:
        // the report names the word, wherever the misreading died. Where it died after the word, the rest of the sentence
        // is the tail of the reading the parse took (the inline PERFORM's END-PERFORM, the READ statement's phrases): the
        // re-read found the whole sentence sound with the word as a name, so the one fault covers it through its period,
        // and the recovery discards that tail as orphaned.
        if (violation is null && recognizer is CobolParserCoreBase parser && parser.ProcedureNames.ReservedProcedureName(at.Token,
                t => ParserGrammarFacts.ScopeTerminator(t.Type) is null && !BeginsAConditionalPhraseAround(recognizer, at, t)) is { } word)
        {
            (named, violation) = (word.Word, word.Message);
            if (named != at.Token)
            {
                _fault.Covered = (_fault.Covered.From, Math.Max(_fault.Covered.Through, word.Through));
                _fault.OrphansItsTail = true;
            }
            // One word, one violation: a reserved word named as a procedure is §2023:8.3.2.1 SR1's one violation
            // however many sentences name it, and the bound-tree funnel of a word the gate reads (`reservedGatedWord`) says it once,
            // at the first. So a verb reserved at every edition (`PERFORM READ.` and its paragraph header `READ.`) is said once too:
            // the first sentence in source order names it, and the others are recovered silently, as the funnel's are accepted.
            repeatedProcedureWord = !(_procedureWordsNamed ??= []).Add(violation);
        }
        // A reserved word written as the name of an entry whose clause reading took it: `01 CLASS PIC X.` dies at
        // PIC inside the CLASS clause; the entry reads whole with CLASS as its name, so the report names the word, and the rest
        // of the entry is the misreading's orphaned tail.
        else if (violation is null && recognizer is CobolParserCoreBase entryParser
                 && entryParser.Readings.ReservedEntryName(at.Token) is { } entryWord)
        {
            (named, violation) = (entryWord.Word, entryWord.Message);
            _fault.Covered = (_fault.Covered.From, Math.Max(_fault.Covered.Through, entryWord.Through));
            _fault.OrphansItsTail = true;
        }
        // The recovery consumes the named token as the operand it stood for only when it is the offending token itself.
        _fault.NamedAReservedWordUse = violation is not null && named == at.Token;
        if (violation is null && hints.Count > 0 && hints.MinBy(h => h.Rank) is { Unclosed: { } unclosed } && at.Token.Type == CobolLexer.DOT)
            _ledger.NoteUnclosed(unclosed.Statement);
        // A refusal about an earlier token stands at that token (DiagnosticHint.Subject).
        var subject = violation is null ? hints.OrderBy(h => h.Rank).FirstOrDefault().Subject : null;
        // A word that ends in a hyphen is refused once, as a word (COBOL2773, WordCharacterScreen); the parse's death at the token after
        // its split-off hyphen is that fault's consequence, recovered from as any fault is, counted, and never reported twice.
        if (at.FollowsAHyphenEdgeWord) ((CobolParserCoreBase)recognizer).CountUnreportedParseError(subject ?? named, Diagnosis());
        else if (!repeatedProcedureWord && (subject is null || NoteRunRefused(subject)))
            Notify(recognizer, subject ?? named, Diagnosis(), e);
        // Only the word the report named is read as the name. Where the report names an earlier word than
        // the offending token (a procedure-name the misreading died after), the offending token is no word the user
        // wrote as a name (`PERFORM STOP.` dies at its period) and reading it as an IDENTIFIER would re-parse the sentence
        // with the period gone, which `STOP word` (a STOP literal-1 written as a symbolic-character) lets the walk accept, so
        // the `STOP RUN.` after it would be refused as the inline PERFORM's next statement. That case is the orphaned tail above.
        if (violation is not null && named == at.Token && ReadsAsTheNameAhead(recognizer, at, kind))
        {
            ((CobolParserCoreBase)recognizer).ReadAsUserWord(at.Token);
            _fault.NamedAReservedWordUse = false;   // the word stays in the source as the name; the recovery has nothing to consume
            _fault.OrphansItsTail = false;            // and the construct it is in is not closed early: it is parsed afresh
            _fault.ReparsedFromItsStart = true;       // from the decision's first token (Recover)
        }

        ParseError Diagnosis() => violation is not null ? RefusalOfTheWord(recognizer, named, at, violation)
            // One fault, one wording: which decision met the word after a dangling level-number is the
            // grammar's shape (a data entry's optional name, a section's entry loop) and tells the user nothing.
            : ParseErrorReport.BuildMessage(subject ?? at.Token, at.EntrySlotYields ? ErrorKind.InputMismatch : kind, hints);
    }

    /// <summary>The statement the last report was in, by its context.</summary>
    private RuleContext? _faulted;

    /// <summary>The innermost statement whose own rule the parser is in, or null.</summary>
    private static RuleContext? StatementOf(Parser recognizer)
    {
        RuleContext? context = recognizer.Context;
        while (context is not null && !ParserGrammarFacts.IsStatementRule(context.RuleIndex)) context = context.Parent;
        return context;
    }

    /// <summary>Does the statement of the last report end at <paramref name="token"/>, with nothing after that fault but its own words? What the statement still lacks there (the INTO of
    /// <c>IF A = 1 UNSTRING B DELIMITED INTO A ELSE …</c>, whose INTO was refused as an operand) is what the fault took from it. A phrase or a statement written after the fault is judged on its own.</summary>
    private bool IsTheRestOfTheFaultedStatement(Parser recognizer, IToken token)
    {
        if (_faulted is not { } statement || !ReferenceEquals(StatementOf(recognizer), statement)) return false;
        var stream = (ITokenStream)recognizer.InputStream;
        var around = new List<int>();
        for (RuleContext? c = statement; c is not null; c = c.Parent)
            if (ParserGrammarFacts.ClosedByATerminator(c.RuleIndex)) around.Add(c.RuleIndex);
        for (var at = TokenSpan.NextDefault(stream, Math.Max(_fault.Covered.Through, 0)); at is not null; at = TokenSpan.NextDefault(stream, at.TokenIndex))
        {
            bool ends = at.Type == CobolLexer.DOT || ParserGrammarFacts.StatementOpeners.Contains(at.Type) || ParserGrammarFacts.ScopeTerminator(at.Type) is not null
                || FaultedStatement.BeginsAPhraseOf(around, stream, at);
            if (at.TokenIndex >= token.TokenIndex) return ends;
            if (ends) return false;
        }
        return false;
    }

    /// <summary>Did <paramref name="around"/>, or a statement inside it that <paramref name="terminator"/> closes too, fail to parse in its own
    /// words, not in a statement inside it? <c>PERFORM 2 TIMES PERFORM VARYING N END-PERFORM</c> has the fault of its second PERFORM. Whether the
    /// END-PERFORM is that statement's or the first one's is known only when it is written right. <paramref name="now"/> is the fault being
    /// reported, which is none of them.</summary>
    private static bool FailedInItsOwnWords(Parser recognizer, ParserRuleContext around, ScopeTerminatorInfo terminator, RecognitionException? now)
    {
        var within = new Stack<(ParserRuleContext Node, bool Own)>([(around, true)]);
        while (within.TryPop(out var at))
            for (int i = 0; i < at.Node.ChildCount; i++)
            {
                if (at.Node.GetChild(i) is not ParserRuleContext child) continue;
                bool own = terminator.Statements.Contains(recognizer.RuleNames[child.RuleIndex])
                    || (at.Own && child.RuleIndex != CobolParserCore.RULE_statement);
                if (own && child.exception is { } failed && failed != now) return true;
                within.Push((child, own));
            }
        return false;
    }

    /// <summary>What the report says of the reserved word <paramref name="named"/>: that it is no name (<paramref name="violation"/>), except
    /// where the word is the ADDRESS of an address-identifier, which is well formed and misplaced (<see cref="MisplacedAddressIdentifier"/>).
    /// The recovery is one: read as a name, <c>ADDRESS OF X</c> is a qualified reference that lets the source go on.</summary>
    private static ParseError RefusalOfTheWord(Parser recognizer, IToken named, OffendingPosition at, string violation)
        => MisplacedAddressIdentifier.Message((ITokenStream)recognizer.InputStream, named, at.OpenRules(),
                ((CobolParserCoreBase)recognizer).Edition) is { } misplaced
            ? new ParseError(Diagnostics.DiagnosticDescriptors.COBOL9590.Code, misplaced)
            : new ParseError(EditionCodes.ReservedWord, violation);

    /// <summary>An embedded precompiler block stands for what its precompiler writes in its place.
    /// Before the parse, <see cref="EmbeddedBlockReading"/> made each <c>EXEC … END-EXEC</c> block one
    /// <c>EMBEDDED_BLOCK</c> token, which it reports. Where a statement may begin, the parse takes the token as one
    /// (<c>embeddedBlockStatement</c>), so a block that is the only statement of an IF's or an ELSE's branch, a WHEN, an
    /// inline PERFORM or an AT END phrase leaves that construct whole (ISO §2023:14.9.19.3 SR1)). Elsewhere (an entry of
    /// WORKING-STORAGE, a record's subordinate entries) the precompiler writes nothing a statement could be, so the token
    /// is nothing: it is consumed at the decision before it, and a separator period after it that the parse cannot take
    /// there (an entry's, where the block was the whole of it) with it. The hot path (every decision of every parse) is
    /// one token-type test.</summary>
    private bool SkipsEmbeddedBlock(Parser recognizer)
    {
        var stream = (ITokenStream)recognizer.InputStream;
        var block = stream.LT(1);
        if (block.Type != CobolParserCore.EMBEDDED_BLOCK
            || ResimulationWalk.To(recognizer, block) is not { } walk || walk.Takes(CobolParserCore.EMBEDDED_BLOCK))
            return false;
        recognizer.Consume();
        if (stream.LA(1) == CobolLexer.DOT && WasAWholeUnit(recognizer, walk)) recognizer.Consume();
        // The block stood where the precompiler's COBOL would: a fault the parse meets at the very next token is the
        // block's absence (a MOVE's sending operand, the fault at its TO), the block's own fault, never a second.
        else if (stream.LA(1) != TokenConstants.EOF) _fault.Covered = (block.TokenIndex, stream.LT(1).TokenIndex);
        return true;
    }

    /// <summary>Was the skipped block a whole unit, so that the separator period after it is the block's own: does the
    /// block stand where the list the parser is in may END (the rule-local next set of the state holds epsilon: the
    /// entries of WORKING-STORAGE), and can the parse here not take the period (<paramref name="walk"/>, positioned where
    /// the block began)? Where an element is required (a MOVE's sending operand), the block stood for that element, and
    /// where the parse takes a period, the period ends the unit the block sits in: either way it is left for the
    /// unit.</summary>
    private static bool WasAWholeUnit(Parser recognizer, ResimulationWalk walk)
        => recognizer.Atn.NextTokens(recognizer.Atn.states[recognizer.State]).Contains(TokenConstants.EPSILON)
           && !walk.Takes(CobolLexer.DOT);

    /// <summary>A refused prediction that failed at the word, ahead of the parser, is re-run with the word READ as the
    /// name, the other arm of single-token substitution (<see cref="SingleTokenSubstitution"/>). A
    /// decision looks ahead of the parser: <c>PERFORM VARYING RECEIVE FROM 1 BY 1 UNTIL …</c> fails at RECEIVE while the
    /// parser stands at the PERFORM, and the recovery there resumes at the decision's first token, so the construct is
    /// parsed again from its start. Consuming the word as the operand it stood for would re-parse the construct
    /// without its name and refuse its tail (a false COBOL5506/COBOL2269 for the one fault); with the word retyped,
    /// after the report that named it, the second parse finds the name the user wrote and reports nothing. Only where
    /// the name lets the source go on (<see cref="OffendingPosition.NameLetsTheSourceContinue"/>); elsewhere the word is
    /// consumed (<see cref="IsReportedReservedOperand"/>).</summary>
    private static bool ReadsAsTheNameAhead(Parser recognizer, OffendingPosition at, ErrorKind kind)
        => kind == ErrorKind.NoViableAlternative && recognizer is CobolParserCoreBase
           && at.ParserTokenIndex < at.Token.TokenIndex && at.NameLetsTheSourceContinue();

    /// <summary>A reserved word is refused as a user-defined word only where it is used as one.
    /// Returns the §2023:8.9 message for a syntax error on a reserved word §2023:8.9 reserves at this edition
    /// (<see cref="EditionWordPredicates.ReservedUserWordViolation"/>: a reservation-gated word or a verb), or null where
    /// the report is the strategy's own. Such a word is never a <c>cobolWord</c>, so a REFERENCE to it cannot parse and
    /// never reaches the bound-tree funnel: naming ISO §2023:8.3.2.1 SR1) ("Reserved words shall not be used as user-defined
    /// words or system-names") is what keeps <c>DISPLAY CONSTANT.</c> at --std 2002 from degrading to "unexpected
    /// 'CONSTANT'", and <c>MOVE CONTINUE TO W-X.</c> from a COBOL0001 and a COBOL2269 at TO.
    /// <para>But where §2023:8.9 reserves the word the token is its keyword, and the rule is broken only by a use of it as a
    /// user-defined word. Four readings of the source say it is not used so:
    /// <list type="bullet">
    /// <item>the token is an explicit scope terminator no open statement owns (<see cref="ScopeTerminatorOwnership.UnownedScopeTerminator"/>, hint
    /// 13's COBOL0306, read from the ATN), written where a statement may end (<see cref="OffendingPosition.AStatementMayEndBefore"/>). ISO §2023:14.5.3.2: "The
    /// scope of a statement may be explicitly terminated by using its associated scope terminator as specified in Table
    /// 12": END-DISPLAY after a complete MOVE is that terminator with no DISPLAY to end, exactly as END-ADD there is,
    /// even where the MOVE's receiving list would take another operand. Where the open statement still requires an
    /// operand (<c>DISPLAY END-RECEIVE.</c>, a reference to a data item the program named so) no terminator can stand,
    /// and the word is the operand written there;</item>
    /// <item>no user-defined word could stand at the token (<see cref="OffendingPosition.TakesAUserWord"/>): a misplaced
    /// phrase word (<c>READ F ADVANCING ON LOCK RETRY 3 TIMES</c>: the READ has ended, and no statement begins with a
    /// user word) is the keyword out of place, which the strategy's own diagnosis names (hint 0h, COBOL2269);</item>
    /// <item>the word begins the next statement (<see cref="NextStatementBegins"/>): after an incomplete statement
    /// (<c>MOVE W-X TO</c>, its receiver missing) the error falls AT the verb of the NEXT statement,
    /// <c>RECEIVE FROM W-X GIVING W-Y W-N</c>, a verb written correctly. The error is the missing receiver, and calling the
    /// verb a misused name is the wrong cause. The ordinary report stands, and the recovery resumes AT
    /// the verb, so the statement is read as written. So does a statement with an operand missing of its own
    /// (<c>ADD 1 TO.</c>) where the word read as a name would not let the source go on; its own fault is not lost to a
    /// COBOL0901 that consumed the verb. A statement that parses only as a prefix, stopping at a token no
    /// statement is followed by (<c>GOBACK</c> in <c>MOVE GOBACK TO W-X</c>), is an operand.</item>
    /// <item>the word is a phrase word that a statement open around it prints after a statement it holds, written where the statement
    /// before it may end: the second FINALLY of <c>FINALLY DISPLAY "C" FINALLY DISPLAY "B" END-PERFORM</c> is the keyword of a phrase
    /// written twice (hint 0h), though the DISPLAY would take another operand.</item>
    /// </list>
    /// So END-ACCEPT, END-DISPLAY, END-RECEIVE and END-SEND, gated because some edition leaves them free, draw at an edition
    /// that reserves them what every other terminator draws, after a statement and at the start of a sentence alike: the
    /// paragraph and section headers take a reserved word only where the header follows it
    /// (<see cref="ProcedureNameReadings.procedureHeaderHere"/>), so a stray terminator beginning a sentence fails AT the
    /// word and reaches this decision, where it is not read as a header missing its period. A written
    /// header (<c>END-DISPLAY.</c>) parses and is the funnel's reserved paragraph-name. Derived from the grammar (the
    /// expected set, the terminator map and the statement reading), so a word a format gains tomorrow is decided the same way.</para>
    /// <para>It reads only the position and the tokens, never the report's hints, so the report and every recovery of the word
    /// ask this one decision: the resynchronization after the report (<see cref="IsReportedReservedOperand"/>) and the
    /// single-token deletion and substitution, which decide before their report is made (<see cref="IsReservedOperand"/>).</para></summary>
    private static string? ReservedWordUse(Parser recognizer, OffendingPosition at)
    {
        // A reserved word where the entry's name is due is a name written, whatever verb or gated word it is not.
        // Where the slot yields to what follows the entry it is neither, and a header keyword a period lets follow is the
        // period's wherever it stands: `01 LOCAL-STORAGE SECTION.`, `01 A PIC X` then `LOCAL-STORAGE SECTION.`.
        // `LOCALE DE IS "de-DE"`: the word directly after the LOCALE clause's keyword is written as its locale-name, a name only too.
        bool isTheLocaleName = at.LocaleClauseRun is { ChildCount: 1 };
        if (recognizer is not CobolParserCoreBase parser || at.EntrySlotYields
            || (at.WritesAHeader && ParserGrammarFacts.HeaderWords.Contains(at.Token.Type) && at.APeriodLetsTheSentenceFollow())
            || parser.EditionWords.ReservedUserWordViolation(at.Token, atAName: at.EntryNameIsDue || isTheLocaleName) is not { } violation)
            return null;
        if (isTheLocaleName) return violation;
        // No terminator ends a statement where an entry's name is due: END-IF there is a reserved word written as a name.
        if (!at.EntryNameIsDue && ScopeTerminatorOwnership.UnownedScopeTerminator(at.Token.Type, at.OpenRules()) is not null && at.AStatementMayEndBefore())
            return null;
        if (at.AStatementMayEndBefore() && at.OpenRules() is { } around
            && around.Select(parser.GetRuleIndex).Any(rule => ParserGrammarFacts.IsStatementRule(rule)
                && ParserGrammarFacts.TokensAfterANestedStatement(rule).Contains(at.Token.Type)))
            return null;
        if (BeginsAConditionalPhraseAround(recognizer, at, at.Token)) return null;
        // A verb that is its sentence's only word (`FREE.`) is a use of the word as a name only where a procedure reference
        // elsewhere shows one; with none it is the verb's statement lacking its operand, whose own report stands
        // (the rule ReservedProcedureName applies to a verb reserved at every edition).
        if (parser.ProcedureNames.SentenceIsTheVerbsStatement(at.Token))
            return null;
        // An operator that may not follow the symbol before it (`B1 B-AND B-OR B2`) is an operator misplaced, which the pair's own
        // refusal names (hint 0d', COBOL1719), and no word used as a name.
        if (Expressions.ExpressionSymbolPairs.InvalidPairMessage((ITokenStream)recognizer.InputStream, at.Token, parser.Edition) is not null) return null;
        // A word where a closed format's clause list stands is a clause the format does not print, which that format's own
        // refusal names (hint 0g, COBOL1941 and its twins): it is not used as a name, whatever the value
        // clause before it could still take (PROPERTY WITH NO GET SET.).
        if (ClosedFormatResidues.ClosedFormatResidue(recognizer, at, at.PredictionFailedAt) is not null) return null;
        // No statement begins in the data division, so a verb where the entry's name is due is never the next statement's.
        return at.TakesAUserWord() && (at.EntryNameIsDue || !NextStatementBegins(parser, at)) ? violation : null;
    }

    /// <summary>Is <paramref name="word"/> the first word of a conditional phrase of a statement open at the fault? NOT, ON and AT begin such a phrase and nothing else, whatever operand is due before
    /// it.</summary>
    private static bool BeginsAConditionalPhraseAround(Parser recognizer, OffendingPosition at, IToken word)
        => word.Type is CobolLexer.NOT or CobolLexer.ON or CobolLexer.AT && at.OpenRules() is { } open
           && FaultedStatement.BeginsAPhraseOf(open.Select(recognizer.GetRuleIndex), (ITokenStream)recognizer.InputStream, word);

    /// <summary>Does the refused verb begin the next statement, not stand for an operand? Where the
    /// statement it would begin is complete (<see cref="SpeculativeReadings.ReadStatementAt"/>) it does. Where that statement
    /// is faulted (<see cref="SpeculativeReadings.StatementReading.Faulted"/>), stopped by the sentence's end, by the token
    /// after it or by a token no statement is followed by (<c>MOVE W-X TO</c> then <c>ADD 1 TO.</c>,
    /// <c>DISPLAY W-Y UPON.</c>, <c>ADD 1 TO</c> then <c>DISPLAY W-Y.</c>, <c>ADD 1 FROM W-Y.</c> item 3), the two readings of the word are both faults, and
    /// of the two the one that goes further is the one the report names: the statement reading when it took
    /// more of the source than the word read as the user-defined word it would stand for
    /// (<see cref="OffendingPosition.NameReach"/>: <c>ADD 1</c> is no receiver list, so the name reading stops at the 1,
    /// while <c>DISPLAY RECEIVE W-X.</c> is a DISPLAY of two operands). A tie keeps the name, the reading §2023:8.3.2.1 SR1
    /// names, so <c>MOVE W-X TO MOVE W-Y.</c> is one COBOL0901; and a name that carries the source past the statement
    /// reading's stop, to a later fault in the same sentence (<c>MOVE W-X TO RECEIVE W-Y</c> then <c>DISPLAY W-Z UPON.</c>),
    /// is still the name, whatever lies between: the later fault is the sentence's, and is reported too.</summary>
    private static bool NextStatementBegins(CobolParserCoreBase parser, OffendingPosition at)
        => parser.Readings.ReadStatementAt(at.Token, out int statementReach) switch
        {
            SpeculativeReadings.StatementReading.Complete => true,
            SpeculativeReadings.StatementReading.Faulted => at.NameReach() < statementReach,
            _ => false,
        };

    /// <summary>The faults whose tail the parser cannot place: the rest of the unit after
    /// them belongs to a construct the parse has already left, and re-parsed as a unit of its own it draws a false
    /// second diagnostic. Two kinds. A construct the parse closed early (<see cref="EndsAConstructEarly"/>). And an
    /// operand refused where the parse stood inside its phrase (hint 0i, COBOL5506: <c>OCCURS "A" TIMES</c>,
    /// <c>PERFORM "A" TIMES … END-PERFORM</c>, <c>RECORD CONTAINS "A" CHARACTERS</c>; a function-identifier refused as a
    /// receiver, COBOL1632; the symbols left of an expression or an argument refused inside it, COBOL1719, COBOL1543): the rule that failed returns, and
    /// its phrase's remaining words (TIMES, CHARACTERS) are met by the enclosing list as a clause or a statement of
    /// their own, with a false COBOL1941/COBOL1970/COBOL0306 for each. A missing token is no such fault: the recovery
    /// conjures it and the rule goes on, so there is no tail to place.</summary>
    private static bool OrphansItsTail(List<DiagnosticHint> hints, ErrorKind kind)
        => EndsAConstructEarly(hints)
           || (kind != ErrorKind.MissingToken && hints.Count > 0
               && hints.MinBy(h => h.Rank) is { LeavesNoTail: false } first
               && (first.Code == Diagnostics.DiagnosticDescriptors.COBOL5506.Code
                   || first.Code == Diagnostics.DiagnosticDescriptors.COBOL1632.Code
                   || first.Code == Diagnostics.DiagnosticDescriptors.COBOL1719.Code
                   || first.Code == Diagnostics.DiagnosticDescriptors.COBOL1543.Code))
           // A foreign word run's refusal: what follows the opening word is the run's own tail.
           || (hints.Count > 0 && hints.MinBy(h => h.Rank) is { Subject: not null, LeavesNoTail: false });

    /// <summary>The faults that find the enclosing statements already closed: a word the statement
    /// just written does not print there (hint 0h, COBOL2269), a WHEN OTHER phrase repeated or out of place (hint 0b,
    /// COBOL2073: the EVALUATE or PERFORM has taken its one) and an explicit scope terminator no open statement owns
    /// (hint 13, COBOL0306). All are found after the parser has ended the statements around the word, because an
    /// optional END-x (and the lack of a phrase) let every rule end where its next token is not its own and defer the
    /// refusal to the sentence's period. The code that wins the message is the test, as <see cref="ParseErrorReport.BuildMessage"/>
    /// picks it.</summary>
    private static bool EndsAConstructEarly(List<DiagnosticHint> hints)
        => hints.Count > 0 && hints.MinBy(h => h.Rank).Code
               is var code && (code == Diagnostics.DiagnosticDescriptors.COBOL2269.Code
                               || code == Diagnostics.DiagnosticDescriptors.COBOL2073.Code
                               || code == Diagnostics.DiagnosticDescriptors.COBOL0306.Code);

    /// <summary>The predicate a SECTION's entry loop cannot ask is asked here: the word that opens a
    /// header, when a prediction read it as the name of the entry after a dangling level-number and died at the word that
    /// closes the header; else null. <c>dataName</c> keeps a reservation-gated word that writes a header out of the name slot
    /// (<see cref="LookaheadPredicates.noHeaderWrittenHere"/>), and a data description entry asks that where
    /// it decides its optional name, with the parser past its level-number. But the report section's loop chooses between
    /// its two entry kinds BEFORE the level-number (<c>reportDescriptionEntry</c>, §2023:13.8.2), and adaptive prediction
    /// evaluates a predicate only at the left edge of its decision, so past the level-number the predicate reads as true:
    /// <c>RD R.</c> then <c>01 SCREEN SECTION.</c> takes SCREEN as the name and dies at SECTION, one word after the fault the
    /// same entry names in the working-storage section. The report stands where the predicate would have stopped the parse,
    /// and every question after it (the slot, the period, §2023:8.9's freedom of the word, which
    /// <see cref="EditionWordPredicates.NoteGatedOffender"/> reads off the offender) is the data entry's. A word that is no
    /// reservation-gated word (<c>01 MAIN SECTION.</c>) is a name at every slot, and its fault is at SECTION.</summary>
    private static IToken? HeaderAnEntryLoopReadAsAName(Parser recognizer, IToken token)
        => ParserGrammarFacts.ClosesAHeader(token.Type)
           && TokenSpan.PreviousDefault((ITokenStream)recognizer.InputStream, token.TokenIndex) is { } opener
           && CobolLexerWordSet.IsReservationGated(opener.Type)
           && new OffendingPosition(recognizer, opener).FollowsALevelNumber
            ? opener
            : null;

    protected override void ReportNoViableAlternative(Parser recognizer, NoViableAltException e)
        => Report(recognizer, FaultOfABareVerb(recognizer, e) ?? e.OffendingToken ?? recognizer.CurrentToken, e,
            ErrorKind.NoViableAlternative);

    /// <summary>A predicate that refuses the token is a token the format does not take there. A word of a general format that
    /// has no lexer token (the RECEIVED of <c>CONTINUE AFTER MESSAGE RECEIVED</c>, ISO §2023:14.9.31.2) is an IDENTIFIER with a
    /// predicate on its text, so another word there fails the predicate where a keyword's token would fail to match. The runtime's
    /// own report of it names the grammar rule and the predicate's source text; the user reads the one report every
    /// refused token draws, whose hints name what the position expects, the words the refusing predicate tests among
    /// them (<see cref="WordPredicates.EvaluateTestingWords"/>).</summary>
    protected override void ReportFailedPredicate(Parser recognizer, FailedPredicateException e)
        => Report(recognizer, e.OffendingToken ?? recognizer.CurrentToken, e, ErrorKind.InputMismatch);

    /// <summary>A sentence that is a gated verb alone is reported and skipped whole where a sentence may begin.
    /// At the loop that takes the paragraph's sentences the prediction between another sentence and the end of
    /// the paragraph keeps the paragraph-header reading of a gated verb alive beside the statement's, the statement
    /// dies at the period and the header, refused by <see cref="ProcedureNameReadings.procedureHeaderHere"/>, is the sole
    /// survivor: the prediction fails at the verb, in the paragraph's own rule, whose recovery resumes at what follows the
    /// paragraph and discards every sentence after the verb with its faults (<c>FREE.</c> then <c>MOVE.</c> would report
    /// only the first). A sentence is the unit of COBOL's syntax that a fault inside it cannot cut (ISO §2023:14.4.3: a
    /// paragraph is a paragraph-name and its sentences), so the fault is reported where a statement of that verb lacks its
    /// operand (<see cref="FaultOfABareVerb"/>) and the verb and its period are consumed, as the statement's own recovery
    /// consumes the verb of <c>MOVE.</c>, each of a run of them, and the loop predicts the next sentence. A decision at which the sentence
    /// may not begin (the state's own next set does not hold the verb) is left to the base.</summary>
    private void SkipsBareVerbSentences(Parser recognizer)
    {
        var stream = (ITokenStream)recognizer.InputStream;
        while (recognizer is CobolParserCoreBase parser && stream.LT(1) is { } word && parser.ProcedureNames.HeaderReadingRefused(word)
               && recognizer.Atn.NextTokens(recognizer.Atn.states[recognizer.State]).Contains(word.Type)
               && parser.ProcedureNames.PeriodOfAnIncompleteVerbSentence(word) is { } period)
        {
            Report(recognizer, period, null, ErrorKind.NoViableAlternative);
            recognizer.Consume();   // the verb
            recognizer.Consume();   // and its period
        }
    }

    /// <summary>A separator period after a separator period ends nothing: the one before it has ended the header, the entry or the sentence
    /// (COBOL9641: ISO §2023:14.5.1, a sentence is one or more statements). It is reported where it stands and skipped, and each one of a
    /// run of them with it. No general format has a place for it, so left to the base it would end the paragraph or the section, the
    /// division and the program, and what follows, the program's own END PROGRAM or a contained program among it, would belong to no
    /// program.</summary>
    private void SkipsPeriodsThatEndNothing(Parser recognizer)
    {
        var stream = (ITokenStream)recognizer.InputStream;
        if (stream.LA(1) != CobolLexer.DOT
            || TokenSpan.PreviousDefault(stream, stream.LT(1).TokenIndex) is not { Type: CobolLexer.DOT }
            || recognizer.Atn.NextTokens(recognizer.Atn.states[recognizer.State]).Contains(CobolLexer.DOT)) return;
        // Of two periods side by side the first is no separator and is reported as that (COBOL2632).
        if (TokenSpan.PreviousDefault(stream, stream.LT(1).TokenIndex)!.StopIndex + 1 != stream.LT(1).StartIndex)
            Report(recognizer, stream.LT(1), null, ErrorKind.UnwantedToken);
        while (stream.LA(1) == CobolLexer.DOT) recognizer.Consume();
    }

    /// <summary>A sentence of a declarative section that no statement and no header begins is one fault, and the section goes on with the sentence after it. A word that can begin
    /// none (the AT of <c>AT DISPLAY "A".</c>) is refused where it stands, and a name or an integer that neither <c>SECTION</c> nor a period follows (<c>1 TO S.</c>) at the word
    /// after it, which its header does not take. Left to the base, the section and the portion would end there, at a token the division's own sentences may begin with, and the
    /// END DECLARATIVES that is written (ISO §2023:14.3) would be refused as one that ends nothing. The portion's own end, a division header after it and the header of the next section
    /// are no part of the sentence.</summary>
    private void SkipsFaultedDeclarativeSentences(Parser recognizer)
    {
        if ((recognizer.Context as CobolParserCore.DeclarativeSectionContext ?? recognizer.Context.Parent as CobolParserCore.DeclarativeSectionContext) is not { } section
            || recognizer.Context.RuleIndex is not (CobolParserCore.RULE_declarativeSection or CobolParserCore.RULE_declarativeParagraph)
            || !recognizer.Atn.NextTokens(recognizer.Atn.states[recognizer.State]).Contains(CobolLexer.MOVE)) return;
        var stream = (ITokenStream)recognizer.InputStream;
        while (stream.LT(1) is var word && word.Type is not (TokenConstants.EOF or CobolLexer.DOT or CobolLexer.END or CobolLexer.IDENTIFICATION)
               && !ParserGrammarFacts.StatementOpeners.Contains(word.Type) && TokenSpan.PreviousDefault(stream, word.TokenIndex) is { Type: CobolLexer.DOT })
        {
            bool mayBegin = Follows(recognizer).MayFollow(recognizer.Atn.states[recognizer.State], recognizer.Context, word.Type);
            if (mayBegin && stream.LA(2) is CobolLexer.DOT or CobolLexer.SECTION or CobolLexer.OF or CobolLexer.IN or TokenConstants.EOF)
                return;
            // A word the edition reserves is no name whose header lacks its SECTION or its period: the word is the fault (§2023:8.3.2.1 SR1).
            if (!mayBegin || (recognizer as CobolParserCoreBase)?.EditionWords.ReservedGatedWord(word) is not null)
                ReportAfter(section, (ParserRuleContext)section.Parent);
            else
            {
                recognizer.Consume();
                ReportAfter(section.sectionName(), section);
            }
            // The word refused is part of the sentence whatever follows it (AT SECTION.), so every round goes on.
            if (stream.LA(1) is not (TokenConstants.EOF or CobolLexer.DOT)) recognizer.Consume();
            while (stream.LA(1) is not (TokenConstants.EOF or CobolLexer.DOT) && !EndsADeclarativeSection(stream, stream.LT(1))) recognizer.Consume();
            if (stream.LA(1) == CobolLexer.DOT) recognizer.Consume();
            ReportMatch(recognizer);
        }

        // Reports the next token as the rule of `around` would, after an element like `element`: another section after this one, or the SECTION of a header after its name.
        void ReportAfter(ParserRuleContext element, ParserRuleContext around)
        {
            var (state, context) = (recognizer.State, recognizer.Context);
            recognizer.State = ((RuleTransition)recognizer.Atn.states[element.invokingState].Transition(0)).followState.stateNumber;
            recognizer.Context = around;
            Report(recognizer, stream.LT(1), null, ErrorKind.InputMismatch);
            (recognizer.State, recognizer.Context) = (state, context);
        }
    }

    /// <summary>A declarative section whose header is wrong is one fault, and the portion goes on with the next section; a portion that begins with no section goes on after its
    /// END DECLARATIVES. There is no section to hold the sentences between, which are read once the header is right. A portion without its end is left to the base.</summary>
    private bool SkipsToTheNextDeclarativeSection(Parser recognizer)
    {
        if (_fault.ReparsedFromItsStart || recognizer.Context.RuleIndex is not (CobolParserCore.RULE_declarativeSection or CobolParserCore.RULE_declarativePart)) return false;
        bool wholePortion = recognizer.Context.RuleIndex == CobolParserCore.RULE_declarativePart;
        var stream = (ITokenStream)recognizer.InputStream;
        var end = stream.LT(1);
        while (end is not null and not { Type: TokenConstants.EOF or CobolLexer.IDENTIFICATION }
               && (!EndsADeclarativeSection(stream, end) || wholePortion && end.Type != CobolLexer.END))
            end = TokenSpan.NextDefault(stream, end.TokenIndex);
        if (end is null or { Type: TokenConstants.EOF or CobolLexer.IDENTIFICATION }) return false;
        while (stream.LT(1).TokenIndex < end.TokenIndex) recognizer.Consume();
        if (wholePortion)
        {
            recognizer.Consume();   // END
            recognizer.Consume();   // DECLARATIVES
            if (stream.LA(1) == CobolLexer.DOT) recognizer.Consume();
        }
        ReportMatch(recognizer);
        return true;
    }

    /// <summary>Does <paramref name="at"/> end the declarative section before it: is it the first token of the portion's END DECLARATIVES, of the header of the next section or of a division header
    /// of the next program?</summary>
    private static bool EndsADeclarativeSection(ITokenStream stream, IToken at)
        => TokenSpan.NextDefault(stream, at.TokenIndex) is { } next && (at.Type, next.Type) switch
        {
            (CobolLexer.END, CobolLexer.DECLARATIVES) or (CobolLexer.IDENTIFICATION, CobolLexer.DIVISION) => true,
            (not CobolLexer.EXIT, CobolLexer.SECTION) => TokenSpan.NextDefault(stream, next.TokenIndex) is { Type: CobolLexer.DOT },
            _ => false,
        };

    /// <summary>A verb alone in its sentence is faulted at its period, whichever verb. <c>DISPLAY.</c> is
    /// the statement lacking the operand its general format prints (§2023:14.9.11.2 Format 1: identifier-1 or literal-1, one or
    /// more; §2023:14.9.15.2: FREE data-name-1 …), so the prediction runs through the verb and dies at the period, and that is
    /// where the fault is reported. <c>FREE.</c> at an edition that reserves the verb has a second reading, a paragraph header
    /// (<see cref="ProcedureNameReadings.procedureHeaderHere"/>), whose semantic predicate refuses it where no procedure
    /// reference elsewhere names the word (<see cref="ProcedureNameReadings.SentenceIsTheVerbsStatement"/>): the statement
    /// alternative dies at the period and the sole survivor, the header, is refused at the start token, so ANTLR's
    /// exception stands at the verb (<see cref="OffendingPosition.PredictionFailedAt"/>). The two are one fault of one shape, the
    /// missing operand, and are reported at one token: the period, where the exception of a verb whose only reading is
    /// the statement already stands.</summary>
    private static IToken? FaultOfABareVerb(Parser recognizer, NoViableAltException e)
        => recognizer is CobolParserCoreBase parser && e.OffendingToken is { } word && IsPredictionFailedAt(e, word)
            ? parser.ProcedureNames.PeriodOfAnIncompleteVerbSentence(word)
            : null;

    /// <summary>A prediction died inside a statement that begins after the decision. The fault is reported, and the statement is set aside
    /// (<see cref="FaultedStatement"/>), so the decision is made again and no rule fails: true. False where the recovery has the
    /// fault, reported or not: a report given here is not given again, since the error condition it began lasts until the recovery.</summary>
    internal bool SetsAsideTheStatementOf(CobolParserCoreBase parser, NoViableAltException died)
    {
        // The rule of the statement itself has no other alternative to give: its recovery sets it aside.
        if (InErrorRecoveryMode(parser) || FaultedStatementOf(parser, died) is not { } statement
            || FaultedStatement.IsTheParsersOwn(parser, statement.Verb))
            return false;
        int left = _ledger.Count;
        ReportError(parser, died);
        if (_fault.ReparsedFromItsStart || CoversMoreThan(statement)) return false;
        _ledger.ForgetFrom(left);   // the statements the report took for ended are open
        SetAside(parser, statement);
        return true;
    }

    private static FaultedStatement? FaultedStatementOf(CobolParserCoreBase parser, NoViableAltException died)
        => died.StartToken is { } start && died.OffendingToken is { } dead && dead.TokenIndex > start.TokenIndex
            ? FaultedStatement.Around(parser, start, dead) : null;

    /// <summary>Does the last report cover the text beyond <paramref name="statement"/>? It read the sentence otherwise than the parse did
    /// (<c>PERFORM MOVE END-PERFORM</c>, whose MOVE is a word written as a procedure-name), and the statement is none.</summary>
    private bool CoversMoreThan(FaultedStatement statement) => _fault.Covered.Through > statement.End;

    /// <summary>Sets the statement aside. The error condition ends with it, and what follows it has its own reports.</summary>
    private void SetAside(CobolParserCoreBase parser, FaultedStatement statement)
    {
        parser.SetAside(statement);
        // The token after the statement is covered where the report named it (the END-ADD of STOP END-ADD RUN), except a separator period:
        // it ends the statements around this one too, and one it leaves unclosed is a fault of its own (PERFORM 2 TIMES MOVE .).
        bool named = _fault.Covered.Through == statement.End && ((ITokenStream)parser.InputStream).Get(statement.End).Type != CobolLexer.DOT;
        _fault = new() { Covered = (statement.Verb.TokenIndex, named ? statement.End : statement.End - 1) };
        ReportMatch(parser);
    }

    /// <summary>A residue refused where its prediction failed is consumed as one run. When the 0g arm
    /// names the decision's first token as a closed format's residue (<see cref="ClosedFormatResidues.ClosedFormatResidue"/> with
    /// <c>predictionFailedAt</c>: a word a text-predicated clause refused, or a reserved word such as the CHARACTER of
    /// <c>OBJECT-COMPUTER. XYZ CHARACTER FOO IS X.</c>), the base recovery resynchronizes on the first token of the
    /// recovery set, and the run's own tokens are in it: an IDENTIFIER is in nearly every recovery set, because the
    /// error production of an enclosing list opens with one. The rule that caught the error would then return, an
    /// enclosing list would take the rest of the run as its residue, and the next token would be refused a second time,
    /// often against the wrong format (<c>OBJECT-COMPUTER. XYZ FOO IS 12.</c> would also draw "'IS' is not a paragraph
    /// of the CONFIGURATION SECTION"). So the refused token is consumed, and the rest up to a token the context may resume
    /// with that no run of the production's form there holds (<see cref="ParserGrammarFacts.ResidueRunTokens"/>: a period, a clause
    /// keyword, a header word, and in the data division's form the unsigned integer that may be the next entry's
    /// level-number), as the production itself would have consumed the run and the 0g Sync the
    /// reserved word after it; the base recovery then finds itself at that token. One refusal per residue, as
    /// <see cref="Sync"/> gives one.
    /// <para>A construct whose own prediction failed ahead of it is not parsed again from its first token.
    /// Where the rule that failed began at the decision's first token and every alternative died at a
    /// later token (<c>ADD TO "X"</c>: the ADD's formats die at the TO), the base recovery resumes AT that first token,
    /// a statement start, and every enclosing list predicts the same malformed construct from it again and gives up in
    /// turn: inside <c>IF A = 1 THEN ADD TO "X" ELSE MOVE 1 A END-IF.</c> the IF's block, then the IF itself, would end at
    /// the ADD, the sentence would take it, the ELSE branch's statements would become the sentence's, and the END-IF
    /// would draw a false COBOL0306. So the first token, the construct's own, is consumed, and the resynchronization goes on from the
    /// token after it to what the constructs around it take (the ELSE, the END-IF, the next statement). Not where the
    /// report retyped the word ahead so that the construct is parsed afresh (<see cref="ReadsAsTheNameAhead"/>), and
    /// never a separator period, the unit's end.</para></summary>
    public override void Recover(Parser recognizer, RecognitionException e)
    {
        _discardedUnitTail = false;   // a loop recovery (Sync) discards without a Recover to finish it: never carry its mark over
        var input = (ITokenStream)recognizer.InputStream;
        if (EndsTheDefinitionAtItsMarker(recognizer)) return;
        if (SkipsToTheNextDeclarativeSection(recognizer)) return;
        if (!_fault.ReparsedFromItsStart && recognizer is CobolParserCoreBase parser && e is NoViableAltException died
            && FaultedStatementOf(parser, died) is { } statement && FaultedStatement.IsTheParsersOwn(parser, statement.Verb) && !CoversMoreThan(statement))
        {
            SetAside(parser, statement);
            parser.Consume();
            return;
        }
        if (e is NoViableAltException { OffendingToken: { } word } && IsPredictionFailedAt(e, word)
            && input.LT(1).TokenIndex == word.TokenIndex
            && ClosedFormatResidues.ClosedFormatResidue(recognizer, new OffendingPosition(recognizer, word), predictionFailedAt: true) is { } residue)
        {
            recognizer.Consume();
            ConsumeTheRun(recognizer, GetErrorRecoverySet(recognizer).Subtract(ParserGrammarFacts.ResidueRunTokens(residue.Production)),
                recognizer.Atn.ruleToStopState[recognizer.Context.RuleIndex]);
        }
        else if (e is NoViableAltException { StartToken: { } start, OffendingToken: { } dead }
                 && dead.TokenIndex > start.TokenIndex && start.Type != CobolLexer.DOT && !_fault.ReparsedFromItsStart
                 && recognizer.Context.Start?.TokenIndex == start.TokenIndex && input.LT(1).TokenIndex == start.TokenIndex)
        {
            recognizer.Consume();
            // The verb consumed opens a statement of its own where the rule that failed is the dispatcher above it.
            if (!ParserGrammarFacts.ClosedByATerminator(recognizer.Context.RuleIndex)
                && ParserGrammarFacts.TerminatedStatementOpenedBy(start.Type) is { } opened)
                _ledger.NoteLeft(recognizer, opened, start.TokenIndex, recognizer.Context, e.OffendingToken);
            // A conditional phrase whose imperative statement holds the fault: the phrase is written, and its statement is left before
            // its end. The words of the phrase go with its first, so the ON of a NOT ON SIZE ERROR begins no phrase of its own.
            if (recognizer.Context.RuleIndex == CobolParserCore.RULE_conditionalPhrases
                && RecoveryLedger.OwningStatement(recognizer, recognizer.Context) is { Start: { } phraseOwnerStart } phraseOwner)
            {
                _ledger.NoteLeft(recognizer, phraseOwner.RuleIndex, phraseOwnerStart.TokenIndex, phraseOwner, e.OffendingToken);
                _ledger.NotePhrase(phraseOwner, start.TokenIndex);
                while (input.LT(1).TokenIndex < dead.TokenIndex && !ParserGrammarFacts.StatementOpeners.Contains(input.LA(1))) recognizer.Consume();
            }
        }
        // The rule returns after this recovery: a statement an explicit scope terminator closes is left before its end.
        if (!_fault.ReparsedFromItsStart && recognizer.Context.Start is { } begun)
        {
            _ledger.NoteLeftBefore(recognizer, recognizer.Context);
            _ledger.NoteLeft(recognizer, recognizer.Context.RuleIndex, begun.TokenIndex, recognizer.Context, e.OffendingToken);
            // A statement list that cannot go on ends the block of the statement that owns it, and that statement ends with
            // it where the next token is not its own (EVALUATE W-N WHEN 1 IF … ELSE DISPLAY W-A END-IF DISPLAY "X"
            // END-EVALUATE: the IF is the WHEN group's first statement, and the EVALUATE ends before the DISPLAY, its
            // END-EVALUATE still written).
            if (recognizer.Context.RuleIndex == CobolParserCore.RULE_statementBlock
                && RecoveryLedger.OwningStatement(recognizer, recognizer.Context) is { Start: { } ownerStart } owner)
                _ledger.NoteLeft(recognizer, owner.RuleIndex, ownerStart.TokenIndex, owner, e.OffendingToken);
            // A prediction made at the statement's first word can die at its terminator (COMPUTE X = END-COMPUTE): the words between are its own.
            if (e is NoViableAltException { OffendingToken: { } dies } && EndsTheStatementOf(recognizer, dies)
                && !HoldsAStatement(input, input.LT(1), dies))
                while (input.LT(1).TokenIndex < dies.TokenIndex) recognizer.Consume();
            // A fault AT the statement's own terminator (IF W-N = 1 END-IF) is the one fault, and the terminator is consumed
            // with it, as the statement's rule would have matched it (§2023:14.5.3.2 GR1). Left to the resynchronization it would
            // be taken by the statement enclosing it, whose recovery set holds the same word (IF A IF B END-IF END-IF),
            // and the enclosing statement's own terminator would be a stray one.
            if (input.LT(1) is { } at && at.TokenIndex == e.OffendingToken?.TokenIndex && EndsTheStatementOf(recognizer, at))
            {
                _fault.OrphansItsTail = false;
                ReportMatch(recognizer);
                recognizer.Consume();
                return;
            }
            // A fault AT a phrase word of the statement that failed (the ELSE of `IF A ELSE …`, whose statement-1 is missing) is
            // that statement's own word: "Any phrase encountered is the next phrase of the most-recently preceding
            // unterminated statement with which that phrase may be syntactically associated" (§2023:14.5.3.3 GR4), and the failed
            // statement is the most recent. It is consumed with the fault, as its terminator is: left to the
            // resynchronization, an enclosing statement whose recovery set holds the same word would take it for its phrase
            // (`IF A EVALUATE W WHEN 1 IF B ELSE …`: the outer IF's ELSE), and everything after the word would be read as that
            // statement's.
            if (input.LT(1) is { } phraseAt && phraseAt.TokenIndex == e.OffendingToken?.TokenIndex
                && ParserGrammarFacts.ClosedByATerminator(recognizer.Context.RuleIndex)
                && ResimulationWalk.AfterABlockOf(recognizer, recognizer.Context.RuleIndex).TakesPhraseAt(input, phraseAt.TokenIndex))
            {
                _ledger.NotePhrase(recognizer.Context, phraseAt.TokenIndex);
                recognizer.Consume();
            }
        }
        _fault.ReparsedFromItsStart = false;
        Resynchronize(recognizer);
        FinishUnitTailDiscard(recognizer);
    }

    /// <summary>A definition whose own rule failed ends where its end marker does (ISO §2023:10.7.4 GR1), and the parse goes on with what follows it there. ANTLR's recovery would leave
    /// the rule at the first token that may follow the definition, its own END among them, and the definition around it would take that END for its own: the END METHOD, and
    /// each method after it, would draw a fault where the one fault is in the text before.</summary>
    private bool EndsTheDefinitionAtItsMarker(Parser recognizer)
    {
        bool definition = DefinitionExtents.IsADefinition(recognizer.Context.RuleIndex);
        if (!definition && !IsInTheEndMarker(recognizer) || _fault.ReparsedFromItsStart || Extents(recognizer).Around(recognizer.Context) is not { } extent) return false;
        var input = (ITokenStream)recognizer.InputStream;
        while (input.LA(1) != TokenConstants.EOF && input.LT(1).TokenIndex <= extent.Last) recognizer.Consume();
        if (definition) ReportMatch(recognizer);     // the rules around a wrong word of the marker end before what they miss is reported too
        return true;
    }

    /// <summary>Has the recovery of a rule of the end marker gone to the end of it, so that the definition is over whatever else its rule wants?</summary>
    private bool IsAfterTheEndMarker(Parser recognizer) => TokenSpan.PreviousDefault((ITokenStream)recognizer.InputStream, ((ITokenStream)recognizer.InputStream).LT(1).TokenIndex) is { } previous
        && Extents(recognizer).Around(recognizer.Context)?.Last == previous.TokenIndex;

    /// <summary>Is the parser at a word after the END of the end marker that ends the definition it is in? A wrong word there is the one fault of the marker (<c>END PROGRM P2.</c>), and the text goes on after it.</summary>
    private bool IsInTheEndMarker(Parser recognizer) => ((ITokenStream)recognizer.InputStream).LT(1) is { Type: not CobolLexer.DOT } word
        && Extents(recognizer).Around(recognizer.Context) is { } extent && word.TokenIndex > extent.Marker && word.TokenIndex <= extent.Last;

    /// <summary>The definitions of the text <paramref name="recognizer"/> reads.</summary>
    internal DefinitionExtents Extents(Parser recognizer)
        => _extents ??= new((ITokenStream)recognizer.InputStream, ((CobolParserCoreBase)recognizer).CobolWords);

    private DefinitionExtents? _extents;

    /// <summary>Does <paramref name="end"/>, an END the parser is at or before, end what the parse is in: the innermost definition open at the parser, or a declarative portion open in it? Any other END is a
    /// marker written where it ends nothing, or the END of a phrase.</summary>
    private bool EndsWhatIsOpen(Parser recognizer, IToken end)
    {
        for (RuleContext? c = recognizer.Context; c is not null && !DefinitionExtents.IsADefinition(c.RuleIndex); c = c.Parent)
            if (c.RuleIndex == CobolParserCore.RULE_declarativePart && TokenSpan.NextDefault((ITokenStream)recognizer.InputStream, end.TokenIndex) is { Type: CobolLexer.DECLARATIVES })
                return true;
        return Extents(recognizer).Around(recognizer.Context) is not { } extent || extent.Marker == end.TokenIndex;
    }

    /// <summary>A word that begins no sentence, where one may begin, and that nothing around the paragraph takes (the WHEN of <c>DISPLAY "A". WHEN 1 DISPLAY "B".</c>, an END DECLARATIVES that ends none)
    /// is one fault, unless it begins the next definition: it is reported, its sentence is skipped to the period, and the paragraph goes on. Left to the base, every rule up to the definition would end before the word, and the sentences
    /// after it and the definition's own end marker would belong to nothing.</summary>
    private bool SkipsWhatBeginsNoSentence(Parser recognizer)
    {
        if (recognizer.Context.RuleIndex is not (CobolParserCore.RULE_procedureDivision or CobolParserCore.RULE_sectionDefinition or CobolParserCore.RULE_paragraphDefinition
                or CobolParserCore.RULE_declarativeSection or CobolParserCore.RULE_declarativeParagraph)) return false;
        var stream = (ITokenStream)recognizer.InputStream;
        var word = stream.LT(1);
        if (word.Type is TokenConstants.EOF or CobolLexer.DOT || TokenSpan.PreviousDefault(stream, word.TokenIndex) is not { Type: CobolLexer.DOT }) return false;
        if (DefinitionExtents.BeginsADefinition(stream, word) || EndsTheDeclarativesWithAFault(recognizer, word)) return false;
        var state = recognizer.Atn.states[recognizer.State];
        if (word.Type == CobolLexer.END ? EndsWhatIsOpen(recognizer, word) : Follows(recognizer).MayFollow(state, recognizer.Context, word.Type)) return false;
        // The word after END says what it was written to end.
        Report(recognizer, word.Type == CobolLexer.END ? TokenSpan.NextDefault(stream, word.TokenIndex) ?? word : word, null, ErrorKind.InputMismatch);
        int end = Extents(recognizer).Around(recognizer.Context)?.Marker ?? int.MaxValue;
        while (stream.LA(1) is not (TokenConstants.EOF or CobolLexer.DOT) && stream.LT(1).TokenIndex != end) recognizer.Consume();
        if (stream.LA(1) == CobolLexer.DOT) recognizer.Consume();
        ReportMatch(recognizer);
        return true;
    }

    /// <summary>Is the sentence at <paramref name="word"/>, in a declarative portion, the portion's end with a word wrong in it (<c>END-PERFORM DECLARATIVES.</c>)?</summary>
    private static bool EndsTheDeclarativesWithAFault(Parser recognizer, IToken word)
    {
        if (recognizer.Context.RuleIndex is not (CobolParserCore.RULE_declarativeSection or CobolParserCore.RULE_declarativeParagraph)) return false;
        for (var at = word; at is { Type: not (TokenConstants.EOF or CobolLexer.DOT) }; at = TokenSpan.NextDefault((ITokenStream)recognizer.InputStream, at.TokenIndex))
            if (at.Type == CobolLexer.DECLARATIVES) return true;
        return false;
    }

    /// <summary>The end marker of the definition where the END DECLARATIVES of its declarative portion is due: the portion is not ended (COBOL9640), and the END is the marker's.</summary>
    private void LeavesTheDeclarativesAtTheEndOfTheDefinition(Parser recognizer)
    {
        var stream = (ITokenStream)recognizer.InputStream;
        if (recognizer.Context.RuleIndex != CobolParserCore.RULE_declarativePart || stream.LA(1) != CobolLexer.END || stream.LA(2) == CobolLexer.DECLARATIVES
            || Extents(recognizer).Around(recognizer.Context)?.Marker != stream.LT(1).TokenIndex) return;
        BeginErrorCondition(recognizer);
        Report(recognizer, stream.LT(2), null, ErrorKind.InputMismatch);
        throw new InputMismatchException(recognizer);
    }

    /// <summary>Is <paramref name="token"/> the explicit scope terminator of the statement whose rule the parser is in?</summary>
    private static bool EndsTheStatementOf(Parser recognizer, IToken token)
        => ParserGrammarFacts.ScopeTerminator(token.Type) is { } own && own.Statements.Contains(recognizer.RuleNames[recognizer.Context.RuleIndex]);

    /// <summary>Does a statement begin between <paramref name="from"/> and <paramref name="to"/>?</summary>
    private static bool HoldsAStatement(ITokenStream stream, IToken from, IToken to)
    {
        for (var at = from; at is not null && at.TokenIndex < to.TokenIndex; at = TokenSpan.NextDefault(stream, at.TokenIndex))
            if (ParserGrammarFacts.StatementOpeners.Contains(at.Type)) return true;
        return false;
    }

    /// <summary>A recovery that makes no progress is one at the same state of the same call, not of any call.
    /// ANTLR's recovery consumes one token before it resynchronizes when the last recovery stood at this
    /// token and at this ATN state, the guard that keeps a loop failing at one token from recovering forever. It keys
    /// on the state alone, and a rule called twice in one statement fails at the same state in both calls:
    /// <c>RECEIVE FROM W-X GIVING</c> then <c>DISPLAY W-Y …</c> recovers the missing identifier-1 at DISPLAY (the
    /// verb of the next statement, where the resynchronization rightly stops), and then the missing data-name-2,
    /// the same <c>dataReference</c> state, so the base guard would consume the DISPLAY: the next statement would be lost
    /// into the RECEIVE's tail and a fault in it would go unreported. So does a statement inside another of its kind:
    /// <c>PERFORM 2 TIMES PERFORM 2 TIMES PERFORM READ END-PERFORM END-PERFORM.</c> has one fault, and both PERFORM statements left at
    /// the period recover there in one state reached from one call. Consuming the period for the second would make the next sentence
    /// a part of the outer PERFORM, and report it as not closed. The guard here keys on the state, the call that reached it
    /// (the invoking state) and how deep that call is: a loop failing again re-enters the same state from the same call at the same
    /// depth and still consumes, and at one token they are finite, so every recovery still makes progress. Otherwise the base
    /// recovery: begin at the recovery set of the rule invocation stack.</summary>
    private void Resynchronize(Parser recognizer)
    {
        var input = (ITokenStream)recognizer.InputStream;
        // A unit that ends at its period returns here before it: what follows the terminator is its tail, discarded to the
        // period (FinishUnitTailDiscard); only a list that goes on (Sync) or a rule inside the unit parses on after it.
        if (ParserGrammarFacts.EndsWithPeriod(recognizer.Context.RuleIndex)) _ledger.ForgetSuppressedTerminator();
        var at = (recognizer.State, recognizer.Context?.invokingState ?? -1, recognizer.Context?.Depth() ?? 0);
        if (_lastRecoveryIndex == input.Index && _recoveriesAtIndex.Contains(at)) recognizer.Consume();
        if (_lastRecoveryIndex != input.Index) _recoveriesAtIndex.Clear();
        _lastRecoveryIndex = input.Index;
        _recoveriesAtIndex.Add(at);
        ConsumeUntil(recognizer, GetErrorRecoverySet(recognizer));
    }

    /// <summary>The token index of the last <see cref="Resynchronize"/>, and the state, invoking state and depth of each rule that
    /// recovered there; cleared when the error condition ends.</summary>
    private int _lastRecoveryIndex = -1;

    private readonly HashSet<(int State, int InvokingState, int Depth)> _recoveriesAtIndex = [];

    protected override void EndErrorCondition(Parser recognizer)
    {
        base.EndErrorCondition(recognizer);
        _lastRecoveryIndex = -1;
        _recoveriesAtIndex.Clear();
    }

    /// <summary>A fault's tail stays with the unit the fault is in. When the report names a
    /// fault whose tail the parser cannot place (<see cref="OrphansItsTail"/>: a construct closed early, an operand
    /// refused inside its phrase), the tokens that follow are the tail of the construct that failed: the rest of the
    /// phrase, the phrases of the same statement that would follow it (a NOT ON EXCEPTION), the statements still inside
    /// the construct, its explicit terminator (<c>IF c MOVE 1 TO N END-ADD MOVE 2 TO N END-IF.</c>, a second
    /// <c>ON OVERFLOW … END-STRING</c>, <c>PERFORM "A" TIMES … END-PERFORM</c>), the words after a refused
    /// operand (<c>OCCURS "A" TIMES</c>). ANTLR's recovery resumes at the first token the enclosing list or loop can take
    /// and parses that tail as a unit of its own, so its END-IF would meet no IF, its NOT phrase no statement, its TIMES
    /// no clause, and the one fault would draw a second, false diagnostic naming the recovery's own damage. A sentence, and every
    /// entry and paragraph that ends at a separator period, is the unit of COBOL's syntax that a fault inside it cannot
    /// cut, so the resynchronization of such a fault stops only at the unit's period
    /// (<see cref="UnitTailDiscard"/>), and the next unit is parsed afresh. It is not a missing period: hint 0h is
    /// refused where a period lets the sentence that starts at the token follow
    /// (<see cref="OffendingPosition.APeriodLetsTheSentenceFollow"/>), and a scope terminator never begins a sentence.
    /// And it stops earlier where the unit's period is missing and the structure around it resumes
    /// (<see cref="UnitTailDiscard.Resumes"/>). This is the one place the resynchronization is bent, for
    /// both recoveries that reach <see cref="ConsumeUntil"/>: the loop recovery of <see cref="Sync"/> (the sentence's own
    /// <c>statement+</c> loop meets the stray word) and <see cref="Recover"/> (a rule whose match failed). Outside a unit
    /// that ends at a period the set is the caller's, and stays so.</summary>
    private UnitTailDiscard? BeginUnitTailDiscard(Parser recognizer)
    {
        int la = ((ITokenStream)recognizer.InputStream).LT(1).TokenIndex;
        bool discard = _fault.OrphansItsTail && la >= _fault.Covered.From && la <= _fault.Covered.Through;
        _fault.OrphansItsTail = false;   // this fault's recovery: a later fault decides afresh
        var tail = discard ? UnitTailDiscard.Of(recognizer, Follows(recognizer)) : null;
        _discardedUnitTail |= tail is not null;
        return tail;
    }

    /// <summary>The recovery that discarded a unit's tail stands at the unit's period; when the rule that recovered is
    /// the unit itself (<see cref="ParserGrammarFacts.EndsWithPeriod"/>: the sentence, a data description entry) its match of the period
    /// has failed, so the period is consumed here and the list goes on with the next unit. An inner rule that
    /// recovered leaves the period for the unit.</summary>
    private void FinishUnitTailDiscard(Parser recognizer)
    {
        if (!_discardedUnitTail) return;
        _discardedUnitTail = false;
        if (ParserGrammarFacts.EndsWithPeriod(recognizer.Context.RuleIndex) && ((ITokenStream)recognizer.InputStream).LA(1) == CobolLexer.DOT)
            recognizer.Consume();
    }

    private bool _discardedUnitTail;

    /// <summary>ANTLR's recovery set, found once for each rule open in a nest (<see cref="FollowSets"/>).</summary>
    protected override IntervalSet GetErrorRecoverySet(Parser recognizer) => Follows(recognizer).Of(recognizer.Context);

    private FollowSets Follows(Parser recognizer) => _follows ??= new FollowSets(recognizer.Atn);

    private FollowSets? _follows;

    private FollowSets FollowsWithin(Parser recognizer, ParserRuleContext unit)
    {
        if (_followsWithinUnit.Unit != unit) _followsWithinUnit = (unit, new FollowSets(recognizer.Atn, unit));
        return _followsWithinUnit.Follows!;
    }

    private (ParserRuleContext? Unit, FollowSets? Follows) _followsWithinUnit;

    private static readonly IntervalSet UnitEnd = IntervalSet.Of(CobolLexer.DOT);

    protected override void ReportInputMismatch(Parser recognizer, InputMismatchException e)
        => Report(recognizer, e.OffendingToken ?? recognizer.CurrentToken, e, ErrorKind.InputMismatch);

    protected override void ReportMissingToken(Parser recognizer)
    {
        if (errorRecoveryMode) return;
        BeginErrorCondition(recognizer);
        Report(recognizer, recognizer.CurrentToken, null, ErrorKind.MissingToken);
    }

    protected override void ReportUnwantedToken(Parser recognizer)
    {
        if (errorRecoveryMode) return;
        BeginErrorCondition(recognizer);
        Report(recognizer, recognizer.CurrentToken, null, ErrorKind.UnwantedToken);
    }

    /// <summary>A parenthesized group is never a resynchronization point. ISO §2023:8.3.5 SR4: "Except in
    /// pseudo-text, parentheses may appear only in balanced pairs of left and right parentheses": so a '(' the parser
    /// skips while recovering opens a group whose content belongs to the construct that failed, never to the next one.
    /// ANTLR's resync consumes token by token until one is in the recovery set, and a token inside the group can be in
    /// it: the reference paren is its own token, so the integer in <c>05 A(1) PIC X(3).</c> or
    /// <c>01 X PICTURE X(3).</c> would resync as a level-number, and its ')' would then report a second, spurious
    /// "unexpected ')'" for the one error the source holds. So a group met while consuming is consumed whole, through
    /// its balancing ')' of any flavour (the three paren twins), and stops early at the separator period or end of
    /// file, so an unbalanced '(' cannot swallow the rest of the program. A paren that is in the recovery set is still
    /// the resync point: the set is asked first.
    /// <para>And inside a unit that ends at a period, a token only the structure around the unit takes is a
    /// resynchronization point only where that structure resumes. The recovery set is the union of
    /// what may follow every rule on the stack, read one token deep and predicate-blind, so the rules around a sentence
    /// put the first token of a paragraph header in it, a user-defined word (ISO §2023:14.4.3: "A paragraph consists of a
    /// paragraph-name followed by a separator period"). A fault whose sentence tail held such a word not followed by its
    /// period (<c>IF A = 1 THEN ADD TO A END-IF.</c>) would stop there, the sentence could not go on, the paragraph
    /// list could not take the word either, and the procedure division's own recovery would swallow every sentence after
    /// it, leaving every later fault unreported. So a token the set holds only through the rules around the innermost
    /// unit (<see cref="UnitTailDiscard.HeldWithin"/> is what the rules up to the unit hold, with what the caller added:
    /// a loop's own continuation) stops the resynchronization where the structure around the unit resumes there
    /// (<see cref="UnitTailDiscard.Resumes"/>, the two-token test of the tail discard, so a word and the period after
    /// it is the unit's own last operand, not a header), and is otherwise consumed with the fault's tail up to the
    /// unit's period, which the unit itself holds.</para></summary>
    protected override void ConsumeUntil(Parser recognizer, IntervalSet set)
    {
        var input = (ITokenStream)recognizer.InputStream;
        // The terminator of a statement the recovery left is that statement's own: the statement is complete with it, as
        // if its rule had matched it, so the error condition ends and the parse goes on with the token after it.
        // Resynchronizing on from there would swallow a stray terminator written directly after it.
        if (input.LT(1).TokenIndex == _ledger.SuppressedTerminator)
        {
            _ledger.ForgetSuppressedTerminator();
            _fault.OrphansItsTail = false;
            ReportMatch(recognizer);
            recognizer.Consume();
            return;
        }
        var discard = BeginUnitTailDiscard(recognizer);
        if (discard is not null) set = UnitEnd;
        // A comma decimal the report named is consumed whole: its last digits are no element of their own.
        if (_fault.LiteralThrough >= 0 && input.LT(1).TokenIndex >= _fault.Covered.From)
            while (input.LT(1).TokenIndex <= _fault.LiteralThrough) recognizer.Consume();
        var around = discard is null ? UnitTailDiscard.Of(recognizer, Follows(recognizer)) : null;
        var within = around?.HeldWithin(set.Subtract(GetErrorRecoverySet(recognizer)), FollowsWithin(recognizer, around.Unit));
        // A reserved word the report named as an operand is consumed before the resynchronization asks the set.
        // A unit-tail discard's set is the period alone, which is never such a word: the discard consumes the word
        // with the rest of the tail (or stops at it where the structure around the unit resumes there), so the two
        // never decide the same token.
        if (set.Contains(input.LA(1)) && IsReportedReservedOperand(input.LT(1))) recognizer.Consume();
        int endOfTheDefinition = Extents(recognizer).Around(recognizer.Context)?.Marker ?? -1;
        for (int ttype = input.LA(1);
             ttype != TokenConstants.EOF
             && !StopsAt(ttype)
             && input.LT(1).TokenIndex != endOfTheDefinition
             && discard?.Resumes(input) != true
             && !(_nextEntryFrom is { } after && ANamedEntryBegins(recognizer, after));
             ttype = input.LA(1))
        {
            if (!IsOpenParen(ttype))
            {
                recognizer.Consume();
                continue;
            }
            int depth = 0;
            do
            {
                if (IsOpenParen(ttype)) depth++;
                else if (IsCloseParen(ttype)) depth--;
                recognizer.Consume();
                ttype = input.LA(1);
            }
            while (depth > 0 && ttype != TokenConstants.EOF && ttype != CobolLexer.DOT && input.LT(1).TokenIndex != endOfTheDefinition);
        }

        // A phrase word of a statement around the fault ends the faulted statement, whether or not the statement may take another
        // (BeginsAPhraseAround); a word that looks like one and begins none is the fault's tail. A sentence that recovers is itself
        // the outermost list, and none is left around it to go on with the phrase. A word after a NOT, an ON or an
        // AT continues the phrase that word began, which was refused there.
        bool StopsAt(int ttype)
        {
            if (ConditionalPhrases.KindAhead(input) is not null
                && TokenSpan.PreviousDefault(input, input.LT(1).TokenIndex)?.Type is CobolLexer.NOT or CobolLexer.ON or CobolLexer.AT)
                return false;
            if (discard is null && recognizer.Context.RuleIndex != CobolParserCore.RULE_sentence && BeginsAPhraseAround(recognizer) is { } phrase
                && (phrase || !TheStatementGoesOnWith(recognizer, ttype)))
                return phrase;
            if (ttype == CobolLexer.END && within is null && discard is null && !EndsWhatIsOpen(recognizer, input.LT(1))) return false;
            return set.Contains(ttype) && (within is null || within.Contains(ttype) || around!.Resumes(input));
        }
    }

    /// <summary>A keyword that is written further on in the statement is not missing: the words before it are the ones too many, and they are
    /// skipped. Taking it for written in <c>MOVE FUNCTION MODULE-NAME STACK TO V</c> would make STACK the receiver and the statement's own TO
    /// a second fault. The keyword matched, or null where the match wants something else or the statement ends first.</summary>
    private IToken? SkipsToTheKeyword(Parser recognizer)
    {
        if (recognizer.Atn.states[recognizer.State].Transition(0) is not { IsEpsilon: false, Label: { Count: 1 } due }
            || ParserGrammarFacts.ScopeTerminator(due.MinElement) is not null)
            return null;
        var stream = (ITokenStream)recognizer.InputStream;
        for (var at = stream.LT(1); at is { Type: not (CobolLexer.DOT or TokenConstants.EOF) }; at = TokenSpan.NextDefault(stream, at.TokenIndex))
        {
            // One in parentheses is the fault of what they hold (the first TO of MOVE FUNCTION MAX(A TO 4) TO B).
            if (at.Type == due.MinElement && ExpressionSymbolPairs.OpenParenthesisAround(stream, at) is null)
            {
                if (!CobolKeywordTokens.IsReservedWord(at)) return null;
                ReportUnwantedToken(recognizer);
                while (stream.LT(1).TokenIndex < at.TokenIndex) recognizer.Consume();
                ReportMatch(recognizer);
                return at;
            }
            if (ParserGrammarFacts.StatementOpeners.Contains(at.Type) || ParserGrammarFacts.ScopeTerminator(at.Type) is not null) break;
        }
        return null;
    }

    /// <summary>A REFERENCE refused as a reserved word is consumed as the name it was written as. A
    /// syntax error on a reserved word §2023:8.9 reserves at this edition, written where a user-defined word stands, is
    /// reported as that word's §2023:8.9 violation (COBOL0901, <see cref="ReservedWordUse"/>), and ISO §2023:8.3.2.1 SR1) ("Reserved
    /// words shall not be used as user-defined words") is broken once, by that occurrence. A verb such as RECEIVE, SEND or
    /// CONTINUE begins a statement, so it is in every statement-level recovery set, and the base recovery resumed AT it:
    /// <c>DISPLAY RECEIVE.</c> would then parse RECEIVE as a RECEIVE statement and refuse the period, a second diagnostic
    /// naming the recovery's own reading of a word the first had already called a name. So such a word is consumed
    /// first, as the operand it stood for, and the resynchronization goes on from the token after it.
    /// <para>A verb that correctly begins the NEXT statement after an incomplete one (<c>MOVE W-X TO</c>, its receiver
    /// missing) is not that word: <see cref="ReservedWordUse"/> asks the grammar, never a list, whether the statement it
    /// would begin is the next statement written (<see cref="NextStatementBegins"/>), and where it is the
    /// report is the ordinary one for the missing receiver and the recovery resumes at the verb, so the
    /// statement is read as written.</para>
    /// Only the token the last report named (<see cref="ReportedFault.Covered"/>), only where that report named it COBOL0901
    /// (<see cref="ReportedFault.NamedAReservedWordUse"/>: the one decision, so the report and its recovery cannot disagree), and
    /// only when it is a resynchronization point at all (the caller asks the set first): every other refused token keeps
    /// the base recovery.</summary>
    private bool IsReportedReservedOperand(IToken token)
        => token.TokenIndex == _fault.Covered.Through && _fault.NamedAReservedWordUse;

    /// <summary>Is <paramref name="token"/>, the lookahead, a reserved word the report of it will name COBOL0901
    /// (<see cref="ReservedWordUse"/>, asked of the token's own position, since the single-token deletion decides
    /// before its report is made) that stands for an operand? The deletion's form of the question the resynchronization
    /// asks after the report (<see cref="IsReportedReservedOperand"/>): the same decision, so a word the report calls a
    /// misplaced keyword (a stray scope terminator, a phrase word where no user-defined word can stand, or
    /// the next statement's verb) is never deleted as a refused name.</summary>
    internal static bool IsReservedOperand(Parser recognizer, IToken token)
        => ReservedWordUse(recognizer, new OffendingPosition(recognizer, token)) is not null;

    /// <summary>A word slot is a decision among its words, never a token the recovery conjures. <c>cobolWord</c>
    /// lists a user-defined word and each context-sensitive word, one token an alternative; without a predicate on its
    /// alternatives ANTLR collapses them into one set match, whose mismatch is the inline repair
    /// (<see cref="DefaultErrorStrategy.RecoverInline"/>): single-token insertion conjures the word wherever what follows
    /// it may follow a name, so <c>DISPLAY W-Y UPON.</c> would draw "missing token before '.'" and the recovery would go
    /// on with a conjured mnemonic-name. The slot is the decision the grammar writes, and a word that no alternative takes is
    /// refused where it stands, unrepaired: the mismatch the base repair throws when neither deletion nor insertion applies
    /// ("unexpected '.'", the operand still due). Every other inline match keeps ANTLR's repair.</summary>
    public override IToken RecoverInline(Parser recognizer)
        => recognizer.Context.RuleIndex == CobolParserCore.RULE_cobolWord || InErrorRecoveryMode(recognizer) && IsAfterTheEndMarker(recognizer)
            ? throw new InputMismatchException(recognizer)
            : base.RecoverInline(recognizer);

    /// <summary><para>The other half of the same rule: single-token deletion never deletes a '('. Deleting
    /// one paren of a balanced pair (§2023:8.3.5 SR4) orphans the other, so <c>DISPLAY (W-S).</c> would recover by dropping
    /// the '(' and then report its ')' as a second error. Declining here sends the error to <see cref="ConsumeUntil"/>,
    /// which consumes the group whole.</para>
    /// <para>and never the token that ends an empty required block. Where one statement written here
    /// would let the token follow (<see cref="OffendingPosition.EmptyBlockOwner"/>), the token is the owner's own
    /// terminator or next phrase (<c>END-PERFORM</c>, a <c>WHEN</c>), not a stray word: the block is what is missing.
    /// Deleting it because the token after it can start a statement would turn that next statement into the body, and the
    /// PERFORM, whose END-PERFORM the deletion had just consumed, would draw a second, false COBOL0001 at the next
    /// sentence's period (<c>PERFORM UNTIL X = 0 END-PERFORM STOP RUN.</c>); the IF, EVALUATE and SEARCH, whose
    /// terminators are optional, would hide it. Declining leaves the token for the owner to match once the block's missing
    /// statement is reported.</para>
    /// <para>and never a token the missing element would let follow, the same finding for every other
    /// element. ANTLR deletes the token when the one after it is what the rule expects, so a token that merely sits
    /// where an element is required reads as stray. When it is what may follow that element
    /// (<see cref="TheMissingElementLetsItFollow"/>), the element is what is missing, and deleting the token repairs the
    /// wrong thing: the token after it takes the element's place and the parse goes on from something the user did not
    /// write. <c>IF DISPLAY "X" END-IF</c> would lose the DISPLAY, take <c>"X"</c> for the condition and leave the IF with
    /// the empty block of a false COBOL2072; <c>MERGE SW ON ASCENDING KEY USING F1 F2 GIVING F3</c> would take F1 for the
    /// key and meet the GIVING where USING was due. Declining leaves the token for the rule that follows the element, once the
    /// missing element is reported.</para>
    /// <para>but a reserved word written as the operand is not the next statement. A verb such as RECEIVE, SEND or VALIDATE may follow a missing condition, as the first statement of
    /// an inline PERFORM, so the decline above would keep it in <c>PERFORM UNTIL RECEIVE W-X = 1 DISPLAY "X" END-PERFORM</c>,
    /// and the recovery would then lose the PERFORM's reading: a false COBOL5506 "expected TIMES" at DISPLAY after the COBOL0901.
    /// Where its report names the word's §2023:8.9 violation (<see cref="IsReservedOperand"/>, the same question the
    /// resynchronization asks), the word is the operand the user wrote, refused as a name: deleting it lets the operand
    /// after it stand in the element's place, and the fault is the one COBOL0901.</para>
    /// <para>and where deletion cannot repair it, the word is READ as the name: when the word is the
    /// whole operand (<c>PERFORM UNTIL RECEIVE = 1 DISPLAY "X" END-PERFORM</c>) nothing remains of the condition once it is
    /// dropped, ANTLR's resynchronization would stop at the <c>1</c> (an integer begins a TIMES phrase), the PERFORM would
    /// lose its UNTIL reading and a false COBOL5506 "expected TIMES" would follow the COBOL0901. The report has named the word, so the
    /// parse goes on with the user-defined word it stood for (<see cref="CobolParserCoreBase.ReadAsUserWord"/>, single-token substitution):
    /// where an <c>IDENTIFIER</c> is what the parse expects here, the word is retyped and kept, and the condition is
    /// parsed as written. A refused prediction that has already left its rule (<see cref="ConsumeUntil"/>) cannot be
    /// resumed, and consumes the word instead.</para>
    /// <para>and never the verb of a complete next statement where the open statement could have ended,
    /// the finding for a statement missing more than one element. The test above asks what may follow the one
    /// element the parser stands before, and where a second required element follows it the next statement's verb is not
    /// in that follow: <c>RECEIVE FROM W-X GIVING</c> (ISO §2023:14.9.31.2 prints <c>GIVING identifier-1 data-name-2</c>, two
    /// required operands) then <c>DISPLAY W-Y.</c> would have the DISPLAY deleted because W-Y fits identifier-1, and the
    /// period would then draw a second, false COBOL0001 where data-name-2 is due; <c>ADD 1 TO</c> then <c>DISPLAY W-Y.</c>,
    /// whose receiver may be followed by a statement, draws the one diagnostic. Where the token may follow the open statement, completed,
    /// in its real context, and begins a statement that is a complete reading
    /// (<see cref="BeginsTheNextStatement"/>), the open statement's tail is what is missing; declining leaves the
    /// statement written after it to be read as written.</para></summary>
    protected override IToken? SingleTokenDeletion(Parser recognizer)
    {
        if (SkipsToTheKeyword(recognizer) is { } keyword) return keyword;
        var stream = (ITokenStream)recognizer.InputStream;
        if (IsOpenParen(stream.LA(1)) || Extents(recognizer).Around(recognizer.Context)?.Marker == stream.LT(1).TokenIndex) return null;
        // The word FUNCTION brings a function-name and its argument list with it: deleted alone, it leaves them to be refused again.
        if (stream.LA(1) == CobolLexer.FUNCTION) return null;
        bool operand = IsReservedOperand(recognizer, stream.LT(1));
        if (!operand && TheMissingElementLetsItFollow(recognizer)) return null;
        if (new OffendingPosition(recognizer, recognizer.CurrentToken).EmptyBlockOwner() is not null) return null;
        if (BeginsTheNextStatement(recognizer)) return null;
        if (GoesToAStatementAround(recognizer, stream.LT(1))) return null;
        return base.SingleTokenDeletion(recognizer) ?? (operand ? SingleTokenSubstitution(recognizer) : null);
    }

    /// <summary>Is <paramref name="word"/> the scope terminator of a statement open around the parser, or the first word of its conditional phrase? It is then that statement's word, however well the
    /// token after it would continue the operand that is due (the NOT of <c>IF A = 1 AND END-ADD NOT ON EXCEPTION</c>).</summary>
    private static bool GoesToAStatementAround(Parser recognizer, IToken word)
    {
        var at = new OffendingPosition(recognizer, word);
        return BeginsAConditionalPhraseAround(recognizer, at, word)
               || ParserGrammarFacts.ScopeTerminator(word.Type) is { } terminator && at.OpenRules() is { } open && open.Any(terminator.Statements.Contains);
    }

    /// <summary>ANTLR's single-token insertion, where the token in hand may follow the one that is due, asked of <see cref="FollowSets"/>.</summary>
    protected override bool SingleTokenInsertion(Parser recognizer) => !IsInTheEndMarker(recognizer) && InsertsTheMissingToken(recognizer);

    private bool InsertsTheMissingToken(Parser recognizer)
    {
        if (!Follows(recognizer).MayFollow(recognizer.Atn.states[recognizer.State].Transition(0).target, recognizer.Context, ((ITokenStream)recognizer.InputStream).LA(1))) return false;
        ReportMissingToken(recognizer);
        return true;
    }

    /// <summary>ANTLR's missing third repair, next to single-token deletion and insertion: the token in hand is the
    /// element, written under the wrong type. Applies to a reserved word the report names as a refused user-defined word
    /// (<see cref="SingleTokenDeletion"/>), where the parse expects an <c>IDENTIFIER</c> and the token after the word is
    /// one the parse takes after that name (<see cref="OffendingPosition.NameLetsTheSourceContinue"/>); null otherwise.
    /// The report is made first, from the token as written, then the token is retyped and stays in the stream: the
    /// caller consumes it as the match (<see cref="DefaultErrorStrategy.RecoverInline"/>) or goes on with it
    /// (<see cref="Sync"/>).</summary>
    private IToken? SingleTokenSubstitution(Parser recognizer)
    {
        var word = ((ITokenStream)recognizer.InputStream).LT(1);
        if (recognizer is not CobolParserCoreBase parser
            || !GetExpectedTokens(recognizer).Contains(CobolKeywordTokens.IdentifierType)
            || !new OffendingPosition(recognizer, word).NameLetsTheSourceContinue())
            return null;
        ReportUnwantedToken(recognizer);
        if (!parser.ReadAsUserWord(word)) return null;
        ReportMatch(recognizer);
        return word;
    }

    /// <summary>Would the deletion drop the verb of the statement written after an incomplete one? Asked
    /// only where the base deletion would act (the token after the current one is what the parser expects), inside a
    /// statement: the current token may follow the innermost open <c>statement</c>, completed, in its real context (the
    /// ATN's follow of that rule from where it was called, so the next statement of a sentence, of an IF's or an inline
    /// PERFORM's body alike), and it begins a statement that is a complete reading
    /// (<see cref="SpeculativeReadings.ReadStatementAt"/>, the grammar test <see cref="NextStatementBegins"/> uses).
    /// A reserved word written as the operand (<c>DISPLAY RECEIVE W-X.</c>) begins no statement that parses, so it is
    /// still deleted as the refused name. The speculative parse runs last, on an error path only.</summary>
    private bool BeginsTheNextStatement(Parser recognizer)
    {
        var stream = (ITokenStream)recognizer.InputStream;
        if (!GetExpectedTokens(recognizer).Contains(stream.LA(2))) return false;
        var statement = recognizer.Context;
        while (statement is not null && statement.RuleIndex != CobolParserCore.RULE_statement)
            statement = statement.Parent as ParserRuleContext;
        if (statement is null) return false;
        var atn = recognizer.Atn;
        return Follows(recognizer).MayFollow(atn.ruleToStopState[statement.RuleIndex], statement, stream.LA(1))
               && recognizer is CobolParserCoreBase parser
               && parser.Readings.ReadStatementAt(stream.LT(1), out _) == SpeculativeReadings.StatementReading.Complete;
    }

    /// <summary>Is the current token one that may follow the element the parser stands before, in the real context? The
    /// element is, in turn: the token a matching state takes or the block a block-start state opens (the tokens that
    /// follow the state after it are ANTLR's own single-token insertion test, so a token insertion would take is never
    /// deleted instead), and the whole rule when it has consumed nothing yet (the follow of the rule: the condition of
    /// <c>IF DISPLAY "X"</c> is missing though the parser stands at the first, optional, sign of an operand).</summary>
    private bool TheMissingElementLetsItFollow(Parser recognizer)
    {
        var atn = recognizer.Atn;
        var state = atn.states[recognizer.State];
        var current = ((ITokenStream)recognizer.InputStream).LT(1);
        var after = state switch
        {
            BlockStartState block => block.endState,
            { NumberOfTransitions: > 0 } when !state.Transition(0).IsEpsilon => state.Transition(0).target,
            _ => null,
        };
        if (after is not null && Follows(recognizer).MayFollow(after, recognizer.Context, current.Type)) return true;
        return recognizer.Context.Start?.TokenIndex == current.TokenIndex
               && Follows(recognizer).MayFollow(atn.ruleToStopState[recognizer.Context.RuleIndex], recognizer.Context, current.Type);
    }

    /// <summary>A reserved word is refused where the closed format's list stands, not where the parse gives up.
    /// ANTLR synchronizes at every subrule and loop iteration, and at a clause list that may END
    /// (<c>dataDescriptionClause*</c>, <c>sortMergeDescriptionClause+</c>, a paragraph's entry loop) the base
    /// <see cref="DefaultErrorStrategy.Sync"/> lets a token it cannot place pass, because the rule's follow might take
    /// it: the list is exited, and the error surfaces later at the entry's period (<c>SD SF RECORD 80 EXTERNAL.</c>) or
    /// several rules up (<c>SPECIAL-NAMES. GLOBAL.</c> failed in <c>compilationGroup</c>), where nothing remembers that
    /// the list was the place. So at a state whose closure reaches the error production, a reserved word (or a literal
    /// the production does not open with: in the data division's form, one that begins with an unsigned integer)
    /// that no path can take here (it is outside the full-context LL(1) set, so the parse fails at this token whatever
    /// happens next, and no legal program is touched) is reported at once (the 0g hint names the format) and the
    /// residue consumed up to what the list or its follow can take, as the base loop-back recovery does.
    /// <para>Cost: a per-state flag first (<see cref="ParserGrammarFacts.ReachesErrorProduction"/>, computed once per ATN state), then the
    /// rule-local next set the ATN caches; the full-context set and the walk run only for a keyword the list's own
    /// rule cannot continue with, once per clause list's end in a legal program.</para></summary>
    public override void Sync(Parser recognizer)
    {
        // An embedded block that stands where no statement may begin is nothing, consumed here, each of a run of them,
        // and the decision then syncs on what follows them, as the precompiler writes it.
        while (!InErrorRecoveryMode(recognizer) && SkipsEmbeddedBlock(recognizer)) { }
        if (!InErrorRecoveryMode(recognizer))
        {
            SkipsPeriodsThatEndNothing(recognizer);
            SkipsBareVerbSentences(recognizer);
            while (SkipsWhatBeginsNoSentence(recognizer)) SkipsPeriodsThatEndNothing(recognizer);
            LeavesTheDeclarativesAtTheEndOfTheDefinition(recognizer);
        }
        if (InErrorRecoveryMode(recognizer) && APhraseFollowsTheFaultedStatement(recognizer)) ReportMatch(recognizer);
        if (!InErrorRecoveryMode(recognizer)) SkipsFaultedDeclarativeSentences(recognizer);
        if (_ledger.HasLeft)
        {
            if (_ledger.TakesThePhraseAhead(recognizer) is { } statementAt)
            {
                ReportMatch(recognizer);
                while (((ITokenStream)recognizer.InputStream).LT(1).TokenIndex < statementAt) recognizer.Consume();
                return;
            }
            // Each terminator in a row that ends a left statement (END-IF END-PERFORM), so the statement around them all goes on after the last.
            bool ended = false;
            while (_ledger.TakesTheTerminatorAhead(recognizer))
            {
                ReportMatch(recognizer);
                recognizer.Consume();
                ended = true;
            }
            if (ended) return;
        }
        EndTheErrorWhereANamedEntryBegins(recognizer);
        if (!InErrorRecoveryMode(recognizer) && IsClosedFormatResidueAhead(recognizer))
        {
            ReportUnwantedToken(recognizer);
            ConsumeTheRun(recognizer, GetExpectedTokens(recognizer).Or(GetErrorRecoverySet(recognizer)), recognizer.Atn.states[recognizer.State]);
            EndTheErrorWhereANamedEntryBegins(recognizer);
            return;
        }
        if (!InErrorRecoveryMode(recognizer) && IsStrayTokenBeforeOptionalPeriod(recognizer)
            && SingleTokenDeletion(recognizer) is not null)
            return;
        if (SkipsWhatNoOpenStatementTakes(recognizer)) return;
        base.Sync(recognizer);
    }

    /// <summary>A word after a whole statement of a block that neither the block nor any statement around it takes (<c>PERFORM 2 TIMES EVALUATE A WHEN 1 CONTINUE 5 WHEN OTHER …</c>) is one fault, and the
    /// nest goes on after it. Each rule that may end would end before the word, and the phrases and scope terminators after it would meet no open statement. So the word is reported in the innermost
    /// block, and the text is skipped to where a statement around it goes on. A word that the statement before it takes (the AT of <c>READ F AT END-READ</c>) is of that statement, and the fault is in it
    /// (<see cref="OffendingPosition.Carried"/>).</summary>
    private bool SkipsWhatNoOpenStatementTakes(Parser recognizer)
    {
        if (InErrorRecoveryMode(recognizer) || recognizer is not CobolParserCoreBase parser || recognizer.Context.RuleIndex != CobolParserCore.RULE_statementBlock
            || recognizer.Atn.states[recognizer.State] is not PlusLoopbackState) return false;
        var word = ((ITokenStream)recognizer.InputStream).LT(1);
        if (word.Type is TokenConstants.EOF or CobolLexer.DOT || ParserGrammarFacts.StatementOpeners.Contains(word.Type)
            || Follows(recognizer).Next(recognizer.Context).Contains(word.Type)
            || FaultedStatement.WhereTheNestGoesOn(parser, word) is not { } end
            || new OffendingPosition(recognizer, word).Carried is not null) return false;
        ReportUnwantedToken(recognizer);
        if (UnterminatedBefore(parser) is { Start: { } start } unterminated) _ledger.NoteLeft(recognizer, unterminated.RuleIndex, start.TokenIndex, unterminated, word);
        while (((ITokenStream)recognizer.InputStream).LT(1).TokenIndex < end) recognizer.Consume();
        ReportMatch(recognizer);
        return true;
    }

    /// <summary>The last statement of the block the parser is in, where a scope terminator closes it and none has: the terminator of its kind further on is its own (ISO §2023:14.5.3.2 GR1), and not that of a
    /// statement around it (<c>PERFORM 2 TIMSE DISPLAY "A" END-PERFORM</c>). A PERFORM of a procedure has none.</summary>
    private static ParserRuleContext? UnterminatedBefore(CobolParserCoreBase parser)
    {
        var last = parser.Context.ChildCount == 0 ? null : parser.Context.GetChild(parser.Context.ChildCount - 1) as ParserRuleContext;
        while (last is { ChildCount: > 0 } && ParserGrammarFacts.TerminatorOf(last.RuleIndex) is null) last = last.GetChild(0) as ParserRuleContext;
        if (last is not { ChildCount: > 0, Stop: { } stop } || ParserGrammarFacts.TerminatorOf(last.RuleIndex) == stop.Type) return null;
        return last.RuleIndex == CobolParserCore.RULE_performStatement && last.ChildCount > 1 && parser.Declared.NamesAProcedure(last.GetChild(1).GetText()) ? null : last;
    }

    /// <summary>Has the recovery of a statement ended at a phrase of a statement around it (<see cref="BeginsAPhraseAround"/>)? The
    /// faulted statement is over there: "the next phrase of any containing statement" ends it (ISO §2023:14.5.3.3 GR4b), so the
    /// error condition ends with it, and the word is read on its own. A statement that may take the phrase takes it. One that has
    /// every permitted occurrence of it does not (<c>IF A ADD 1 TO X NOT ON SIZE ERROR MOVE TO X NOT ON SIZE ERROR DISPLAY "B"
    /// END-IF.</c>), and the word is a second fault with its own report. While the error condition lasted that report would be
    /// withheld and each open statement left without a record, so the END-IF would draw a false COBOL0306. A word the last report
    /// covered is that fault's own.</summary>
    private bool APhraseFollowsTheFaultedStatement(Parser recognizer)
        => RecoveryLedger.StandsInAStatementList(recognizer)
           && ((ITokenStream)recognizer.InputStream).LT(1).TokenIndex > _fault.Covered.Through
           && BeginsAPhraseAround(recognizer) == true;

    /// <summary>Does the token ahead begin a conditional phrase of a statement open around the parser, or of one the recovery left,
    /// spent already or not? Null for a token no such phrase begins with. ON, AT, NOT and the
    /// keyword of a conditional phrase begin one only as that phrase (<see cref="ConditionalPhrases.KindAhead"/>), and only for a
    /// statement whose format prints it (<see cref="ConditionalPhraseAssociation.Prints"/>): false anywhere else, where the word is
    /// the faulted statement's tail (the ON of <c>MOVE TO X ON A</c>, an AT END where no READ is open), although the one rule of the
    /// conditional phrases puts it in the recovery set of every statement that has such phrases.</summary>
    private bool? BeginsAPhraseAround(Parser recognizer)
    {
        var stream = (ITokenStream)recognizer.InputStream;
        int word = stream.LA(1);
        var kind = ConditionalPhrases.KindAhead(stream);
        if (kind is null && word is (CobolLexer.NOT or CobolLexer.ON or CobolLexer.AT)) return false;
        if (kind is not { } phrase) return null;
        for (RuleContext? c = recognizer.Context; c is not null; c = c.Parent)
            if (ConditionalPhraseAssociation.Prints(c.RuleIndex, phrase)) return true;
        return _ledger.HoldsAStatementPrinting(recognizer, stream.LT(1), phrase);
    }

    /// <summary>Does the statement the parser is in take the token ahead itself, in the rule it stands in or in one that goes on
    /// when that rule returns?</summary>
    private static bool TheStatementGoesOnWith(Parser recognizer, int word)
    {
        var atn = recognizer.Atn;
        if (atn.NextTokens(atn.states[recognizer.State]).Contains(word)) return true;
        for (RuleContext? c = recognizer.Context; c is { RuleIndex: not CobolParserCore.RULE_statement, invokingState: >= 0 }; c = c.Parent)
            if (atn.NextTokens(((RuleTransition)atn.states[c.invokingState].Transition(0)).followState).Contains(word)) return true;
        return false;
    }

    /// <summary>A superset-parsed separator period recovers like a required one. The paragraphs
    /// <see cref="ParagraphPeriods"/> lists write their period as <c>DOT?</c> so the period can be refused BY NAME
    /// (and, in SOURCE-COMPUTER and OBJECT-COMPUTER, so the computer-name's prediction commits). A required period gets
    /// ANTLR's single-token deletion at its match (<c>OBJECT-COMPUTER. XYZ ) .</c> drops the ')' and goes on) but an
    /// optional one is only a decision whose rule may END, where the base <see cref="DefaultErrorStrategy.Sync"/> lets
    /// the stray token pass: the paragraph ends, the error surfaces divisions later, and its recovery swallows the next
    /// paragraphs' own diagnostics. So where the rule could take a period next, a token that no path can take here (it
    /// is outside the full-context LL(1) set, so no legal program is touched) directly followed by a period is deleted
    /// as it would be before a required one. A paragraph, section or division header word (<see cref="ParserGrammarFacts.HeaderWords"/>)
    /// is never stray: followed by its own period it opens the next paragraph, written out of order or after this
    /// paragraph's missing period (<c>SPECIAL-NAMES. DECIMAL-POINT IS COMMA</c> then <c>FILE-CONTROL.</c>), and deleting
    /// it would pour that paragraph's entries into this closed format as false "not a clause" refusals.
    /// <para>Cost: the rule-local next set the ATN caches, then two token types; the full-context set only for a stray
    /// token right before a period.</para></summary>
    private bool IsStrayTokenBeforeOptionalPeriod(Parser recognizer)
    {
        var atn = recognizer.Atn;
        var state = atn.states[recognizer.State];
        var local = atn.NextTokens(state);
        if (!local.Contains(CobolLexer.DOT) || !local.Contains(TokenConstants.EPSILON)) return false;
        var stream = (ITokenStream)recognizer.InputStream;
        int la1 = stream.LA(1);
        return la1 != TokenConstants.EOF && !local.Contains(la1) && stream.LA(2) == CobolLexer.DOT
               && !ParserGrammarFacts.HeaderWords.Contains(la1) && !Follows(recognizer).MayFollow(state, recognizer.Context, la1);
    }

    /// <summary>Does the state stand where a closed format's list may go on, or inside the error production itself (its word run, in
    /// either form), where the residue CONTINUES: <c>SOURCE-COMPUTER. XYZ WIBBLE GLOBAL.</c> stands in the paragraph's single
    /// optional residue, and no loop of the list's own would Sync once the run ended?</summary>
    private static bool StandsAtAClosedList(ATNState state)
        => ClosedFormats.IsErrorProduction(state.ruleIndex) || ParserGrammarFacts.ReachesErrorProduction(state);

    /// <summary>The next entry of a closed format's list is no part of the fault before it, so the error condition ends where it
    /// begins (<see cref="ANamedEntryBegins"/>) and its own faults are reported.</summary>
    private void EndTheErrorWhereANamedEntryBegins(Parser recognizer)
    {
        if (InErrorRecoveryMode(recognizer) && recognizer.Atn.states[recognizer.State] is var here && StandsAtAClosedList(here)
            && ANamedEntryBegins(recognizer, here))
            ReportMatch(recognizer);
    }

    /// <summary>Consume a refused run up to a token of <paramref name="set"/> (<see cref="ConsumeUntil"/>), or to the next entry of the
    /// list, which begins with a word a run holds too (<see cref="ANamedEntryBegins"/>). <paramref name="after"/> is where the
    /// parse goes on after the run.</summary>
    private void ConsumeTheRun(Parser recognizer, IntervalSet set, ATNState after)
    {
        _nextEntryFrom = after;
        ConsumeUntil(recognizer, set);
        _nextEntryFrom = null;
    }

    /// <summary>Where the parse goes on after the run being consumed (<see cref="ConsumeTheRun"/>); null while none is.</summary>
    private ATNState? _nextEntryFrom;

    /// <summary>Does the word ahead begin the next entry of the list, not continue the refused run? An entry of the
    /// SPECIAL-NAMES paragraph may begin with a word that is no reserved word (ISO §2023:12.3.7.2: switch-name-1,
    /// feature-name-1, device-name-1), and so may a run, so the word's type does not tell. The word begins an entry where a
    /// general format takes it and the token after it at the position (<see cref="ResimulationWalk.TakesTheHeadAt"/>), and it
    /// is a name this implementation specifies there (<see cref="ImplementorNames"/>) or the first word of its line. A word
    /// inside a line that is neither (the FR of <c>LOCAL FR IS "fr-FR"</c>) is the run's.</summary>
    private static bool ANamedEntryBegins(Parser recognizer, ATNState from)
    {
        var stream = (ITokenStream)recognizer.InputStream;
        var word = stream.LT(1);
        return word.Type == CobolLexer.IDENTIFIER
               && (ImplementorNames.Lookup(word.Text) is not null
                   || TokenSpan.PreviousDefault(stream, word.TokenIndex) is { } before && before.Line < word.Line)
               && ResimulationWalk.TakesTheHeadAt(recognizer, from, recognizer.Context, word);
    }

    private bool IsClosedFormatResidueAhead(Parser recognizer)
    {
        var atn = recognizer.Atn;
        var state = atn.states[recognizer.State];
        if (!StandsAtAClosedList(state)) return false;
        var token = recognizer.CurrentToken;
        if (token.Type is CobolLexer.IDENTIFIER or TokenConstants.EOF || atn.NextTokens(state).Contains(token.Type))
            return false;   // the production takes an IDENTIFIER itself; a token the rule continues with is legal
        // A word (a reserved word is the candidate) or a literal the production does not open with, in the data
        // division's form, one that begins with an unsigned integer; ClosedFormatResidues.ClosedFormatResidue
        // decides.
        // A run the next entry follows with its period forgotten is not the Sync's: the missing period is the report there
        // (the run is refused beside it).
        var at = new OffendingPosition(recognizer, token);
        return (FaultTokenFacts.IsLiteral(token) || token.Text is [var first, ..] && char.IsAsciiLetter(first))
               && !Follows(recognizer).MayFollow(state, recognizer.Context, token.Type)
               && ClosedFormatResidues.ClosedFormatResidue(recognizer, at, predictionFailedAt: false) is not null
               && !at.EndsARunBeforeTheNextSentence;
    }

    internal static bool IsOpenParen(int ttype) =>
        ttype is CobolLexer.LPAREN or CobolLexer.FNARG_LPAREN or CobolLexer.REF_LPAREN;

    internal static bool IsCloseParen(int ttype) =>
        ttype is CobolLexer.RPAREN or CobolLexer.FNARG_RPAREN or CobolLexer.REF_RPAREN;

    /// <summary>Report <paramref name="error"/> at <paramref name="token"/> through the parser's one typed report
    /// (<see cref="CobolParserCoreBase.NotifyParseError"/>).</summary>
    private static void Notify(Parser recognizer, IToken token, ParseError error, RecognitionException? e)
        => ((CobolParserCoreBase)recognizer).NotifyParseError(token, error, e);

    /// <summary>Did a semantic predicate refuse <paramref name="token"/>: did an adaptive prediction find no viable alternative AT it, the decision's first
    /// token? A NoViableAltException carries the decision's start token and the token it reports; they are one token
    /// when the sole survivor's semantic predicate refused the start token (ANTLR rewinds the input to it before it
    /// evaluates an accept state's predicates). The predicate of a rule the parser has entered
    /// (<see cref="ReportFailedPredicate"/>) refuses the token the parser stands at in the same way.</summary>
    private static bool IsPredictionFailedAt(RecognitionException? e, IToken token)
        => e is FailedPredicateException || e is NoViableAltException { StartToken: { } start } && start.TokenIndex == token.TokenIndex;
}
