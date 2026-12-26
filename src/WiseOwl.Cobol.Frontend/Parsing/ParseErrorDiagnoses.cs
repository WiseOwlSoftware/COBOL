// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Misc;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Frontend.Cst;          // ClosedFormats — the ONE table of closed general formats (0g)
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>⛔ THE DIAGNOSES OF A SYNTAX ERROR: what the parse at the offending token
/// (<see cref="OffendingPosition"/>) says the source meant, as hints of COBOL-level codes, and the report they make
/// (<see cref="BuildMessage"/>). The error strategy (<see cref="CobolErrorStrategy"/>) asks it at its one report path and
/// keeps the recovery; nothing here moves the parser.</summary>
internal static class ParseErrorDiagnoses
{
    /// <summary>
    /// Structured diagnostic hint with a COBOL-level code and its rank (<see cref="HintRank"/>); a lower rank sorts first.
    /// <para>A hint is STRUCTURAL (<see cref="HintRank.Structural"/> or above it) when it names the cause from the parser
    /// state or the ATN, and a GUESS when it infers one from a token's kind or its neighbours. A guess that a structural
    /// diagnosis would contradict or restate is an arm that yields to a structural hint (<see cref="HintArm.YieldsToAStructuralHint"/>:
    /// <c>GO TO DEPENDING ON X.</c> read "at least one procedure-name is required. A period may be missing");
    /// one that adds to it does not (the OCCURS KEY phrase after INDEXED BY, hint 8, completes the closed-format refusal of 0g).</para>
    /// <para><paramref name="Subject"/>: the token the refusal is ABOUT where that is not the offending token, because the
    /// fault was written earlier and the offending token only ended it (the opening word of a foreign word run a reserved
    /// word ended); the report stands there and names it.</para>
    /// <para><paramref name="LeavesNoTail"/>: the refusal says an element is INCOMPLETE and the offending token opens the
    /// next one (a reserved word where an operand is due), so the recovery has no operand's tail to discard
    /// (<see cref="OrphansItsTail"/>).</para>
    /// <para><paramref name="Args"/>: the arguments of the descriptor's message template. The hint's sentence is the
    /// descriptor's own, composed once by <see cref="Diagnostics.DiagnosticDescriptor.Format"/>; no site types it again (a
    /// copy of the template kept equal to it only by hand). A twin whose template is <c>{0}</c> passes the
    /// sentence it composed.</para>
    /// <para><paramref name="StandsAlone"/>: the sentence is the whole report. The generic sentence would say that the subject
    /// is unexpected, and it is not: what is missing is written nowhere.</para>
    /// <para><paramref name="Unclosed"/>: the statement the refusal says is not closed, and the terminator it lacks; one written after
    /// the period that ended the statement is that fault's own (<see cref="RecoveryLedger.NoteUnclosed"/>).</para>
    /// </summary>
    internal readonly record struct DiagnosticHint(Diagnostics.DiagnosticDescriptor Descriptor, HintRank Rank, object?[]? Args = null,
        IToken? Subject = null, bool LeavesNoTail = false, bool StandsAlone = false, (ParserRuleContext Statement, string Terminator)? Unclosed = null)
    {
        public string Code => Descriptor.Code;

        public string Message => Descriptor.Format(Args ?? []);

        public bool IsStructural => Rank <= HintRank.Structural;
    }

    /// <summary>Has a structural hint named the cause (<see cref="DiagnosticHint.IsStructural"/>)?</summary>
    internal static bool HasStructuralHint(List<DiagnosticHint> hints) => hints.Exists(h => h.IsStructural);


    // ── Message construction ──


    /// <summary>The report of a fault at <paramref name="token"/>: the generic sentence of its <paramref name="kind"/>, and
    /// the first two hints of distinct codes in rank order after it, filed under the first one's code; with no hint,
    /// the generic COBOL0001 sentence alone.</summary>
    internal static ParseError BuildMessage(IToken token, ErrorKind kind, List<DiagnosticHint> hints)
    {
        // ⛔ The word the SOURCE wrote: a >>COBOL-WORDS synonym of a word the lexer has a token for carries its original's
        // Text (CobolWordsRewriter.Plan.Apply, ISO §2023:7.3.10.4 GR2, GR4), and a sentence naming SECTION where the source
        // wrote SECT names a word the programmer never wrote there.
        string written = Truncate(WrittenSource.Of(token), 40);
        string baseMsg = kind switch
        {
            ErrorKind.NoViableAlternative => $"cannot parse construct near '{written}'",
            ErrorKind.InputMismatch => $"unexpected '{written}'",
            ErrorKind.MissingToken => $"missing token before '{written}'",
            ErrorKind.UnwantedToken => $"unexpected '{written}'",
            _ => "syntax error"
        };

        if (hints.Count == 0)
            return new ParseError(Diagnostics.DiagnosticDescriptors.COBOL0001.Code, baseMsg);

        // Deduplicate by code prefix (first 8 chars), sort by rank, cap at 2
        var seen = new HashSet<string>();
        var filtered = new List<DiagnosticHint>();
        foreach (var h in hints.OrderBy(h => h.Rank))
        {
            string prefix = h.Code.Length >= 8 ? h.Code[..8] : h.Code;
            if (seen.Add(prefix) && filtered.Count < 2)
                filtered.Add(h);
        }

        string code = filtered[0].Code;
        string hintText = string.Join(" ", filtered.Select(h => h.Message));
        return new ParseError(code, filtered[0].StandsAlone ? hintText : $"{baseMsg}. {hintText}");
    }

    // ── COBOL-specific heuristics ──

    /// <summary>The sentence for a word this implementation reserves for a nonstandard extension (ISO §2023:4.2.10 GR3),
    /// docs/CONFORMANCE.md D-RW1) that the source wrote as a user-defined word: which reservation refuses it, and the
    /// synonym as written. It ends without a full stop, for the caller's tail.
    /// <para>⛔ The directive that wrote a synonym decides what becomes of the original: EQUATE keeps the
    /// word reserved beside the new one (GR2), SUBSTITUTE frees it and the new word replaces it (GR4), so the sentence names
    /// the rule of the directive the map holds, never one rule for both.</para></summary>
    private static string ExtensionReservationSentence(Parser recognizer, IToken token, string reserved)
    {
        string written = WrittenSource.Of(token);
        bool isSynonym = !CobolKeywords.Same(written, reserved);
        var synonymBy = isSynonym && recognizer is CobolParserCoreBase { CobolWords: { IsEmpty: false } words }
            ? words.SynonymBy(written) : null;
        string rule = EditionOf(recognizer).Cite("§1985:I.1.5.2.5.2", "§2023:4.2.10", y2002: "§2002:3.1.8", y2014: "§2014:3.2.9");
        return $"{reserved} is a word this implementation reserves for a nonstandard extension ({EditionInfo.Designated(rule)}; WiseOwl COBOL's conformance statement, D-RW1)"
            + (synonymBy is { Action: WiseOwl.Cobol.Editions.CobolWordsAction.Substitute }
                ? $"; {synonymBy.AsWritten} replaces it with '{Truncate(written, 40)}' (ISO §2023:7.3.10.4 GR4), so '{Truncate(written, 40)}' is that reserved word and no user-defined word"
                : isSynonym ? $" and '{Truncate(written, 40)}' is its synonym here (ISO §2023:7.3.10.4 GR2), so neither is a user-defined word"
                            : ", so it is no user-defined word");
    }

    /// <summary>The parse at a fault, as every diagnosis arm reads it: the recognizer, the offending position, the token
    /// and the facts <see cref="GuessCobolIntent"/> reads once for all of them.</summary>
    /// <param name="Expected">The expected set AT the offending token where it does not hold the token, else null.</param>
    /// <param name="RuleStack">The rules open AT the offending token; null when the walk cannot reach the token.</param>
    private readonly record struct Fault(Parser Recognizer, OffendingPosition At, IToken Token, bool PredictionFailedAt,
        ITokenStream Stream, IToken? Prev, IntervalSet? Expected, string[]? RuleStack);

    /// <summary>One diagnosis arm: its label, whether a structural hint already found makes it stand down, and the arm.</summary>
    private sealed record HintArm(string Label, bool YieldsToAStructuralHint, Action<Fault, List<DiagnosticHint>> Contribute);

    /// <summary>⛔ THE DIAGNOSIS ARMS, IN PRIORITY ORDER: each arm reads the fault (<see cref="Fault"/>) and
    /// adds the hints it finds; <see cref="GuessCobolIntent"/> runs them in this order, and an arm that YIELDS TO A STRUCTURAL
    /// HINT (<see cref="HintArm.YieldsToAStructuralHint"/>) is skipped once an earlier arm has named the cause structurally
    /// (<see cref="DiagnosticHint.IsStructural"/>): the one place that rule is applied. The label is the arm's number in the
    /// hints' history (0, 0a … 0i, then 3 … 19); a new arm takes its place in the list, not a line in a method.</summary>
    private static readonly HintArm[] Arms =
    [
        new("0", false, ExtensionReservedWord),
        new("0j", false, DeclarativesDelimiters),
        new("0k", false, SentenceWithoutStatement),
        new("0l", false, PhraseAfterTheSentence),
        new("0a", false, EmptyImperativeBlock),
        new("0b", false, WhenOtherPhrase),
        new("0c", false, GoToShape),
        new("0d", false, FigurativeSpelling),
        new("0d'", false, ExpressionPair),
        new("0d+", true, UnclosedList),
        new("0d''", false, ConditionAsAnArgument),
        new("0d'''", false, FunctionAsAReceiver),
        new("0e", false, SearchShape),
        new("0e'", false, MnemonicSuffix),
        new("0e''", false, UnownedConditionalPhrase),
        new("0f", false, EmptyInlineArgumentList),
        new("0g", false, ClosedFormatResidueWord),
        new("0g'", false, MoveCorrespondingAfterSender),
        new("0c'", false, CorrespondingSecondReceiver),
        new("0h'", true, RequiredTerminatorMissing),
        new("0h", true, StatementEndedBefore),
        new("0i", true, KindNotAdmitted),
        new("7", true, SpecialNamesKeyword),
        new("13", false, MisplacedScopeTerminator),
        new("14", true, MissingPeriod),
        new("17", true, MissingIndexedBy),
        new("19", true, FileControlKeyword),
    ];

    /// <summary>The hints the parse at <paramref name="at"/> gives for its fault: every arm of <see cref="Arms"/>, in order.</summary>
    internal static List<DiagnosticHint> GuessCobolIntent(Parser recognizer, OffendingPosition at)
    {
        var token = at.Token;
        bool predictionFailedAt = at.PredictionFailedAt;
        var stream = (ITokenStream)recognizer.InputStream;
        var prev = GetToken(stream, token.TokenIndex - 1);
        // ⛔ The expected set AT the offending token, for every report kind. It is not
        // the text of the exception's set, which a failed prediction never carries: every guess below that reads it
        // would be silent on the FIRST report of a fault and speak only on the recovery's repeat at the same token, which the
        // one-report rule drops, so a missing separator period would draw a bare COBOL0001. Each of those guesses says the
        // token is refused here and something else was wanted, so the set is read only where it does not hold the token
        // (a failed prediction's walk may take the token and die further on; the parser's own report never holds it).
        var expected = at.Expected() is { } atToken && !atToken.Contains(token.Type) ? atToken : null;
        // ⛔ The rules open AT the offending token, never the parser's stack at a rewound decision;
        // null when the walk cannot reach the token, and then no arm claims a construct is open or missing.
        var ruleStack = at.OpenRules();
        var fault = new Fault(recognizer, at, token, predictionFailedAt, stream, prev, expected, ruleStack);
        var hints = new List<DiagnosticHint>();
        foreach (var arm in Arms)
            if (!(arm.YieldsToAStructuralHint && HasStructuralHint(hints)))
                arm.Contribute(fault, hints);
        return hints;
    }

    // 0. Vendor JSON/XML statements are NOT ISO/IEC 1989 constructs (0 spec occurrences; owner decision 2,
    // DEVLOG 581): the hard-reserved JSON/XML lexer tokens can only surface here as a misplaced vendor statement
    // behind a generic parse error → the vendor-extension hint (COBOL0313, structural so its code wins the prefix),
    // never an edition gate. Every ISO reservation-word introduction gate now fires at BIND (superset parse +
    // bind-time ConstructRegistry.Check → the VersionConformancePass), so the former ReservedWordEditionHints
    // reverse-signature recogniser is gone (residue migration complete, DESIGN-version-conformance-pipeline.md).
    // ⛔ The word is reserved for that extension (ISO §2023:4.2.10 GR3, docs/CONFORMANCE.md D-RW1), so it surfaces here as a
    // vendor statement AND as a user-defined word the program tried to declare or name (`01 JSON`, `MOVE A TO JSON`, a
    // >>COBOL-WORDS synonym `JS` of it): the sentence says which reservation refuses it, and the synonym as written.
    //
    private static void ExtensionReservedWord(Fault fault, List<DiagnosticHint> hints)
    {
        var recognizer = fault.Recognizer;
        var at = fault.At;
        var token = fault.Token;
        if (token.Type is CobolLexer.JSON or CobolLexer.XML)
        {
            string reserved = token.Type == CobolLexer.JSON ? "JSON" : "XML";
            hints.Add(new(Diagnostics.DiagnosticDescriptors.COBOL0313, HintRank.Structural,
                [ExtensionReservationSentence(recognizer, token, reserved)
                + $"; {reserved} GENERATE and {reserved} PARSE are statements of other compilers that ISO/IEC 1989 does not define, and WiseOwl COBOL does not implement them."]));
        }
        // ⛔ 0 again: ANY OTHER WORD THIS IMPLEMENTATION RESERVES FOR AN EXTENSION, WRITTEN WHERE THE ENTRY'S NAME IS DUE
        // (`01 ENTRY PIC X.`): the same reservation and sentence, without the vendor statement's tail.
        else if (at.EntryNameIsDue && recognizer is CobolParserCoreBase extensionParser
                 && extensionParser.EditionWords.ExtensionReservedWord(token) is { } extensionWord)
            hints.Add(new(Diagnostics.DiagnosticDescriptors.COBOL0313, HintRank.Structural,
                [ExtensionReservationSentence(recognizer, token, extensionWord) + "."]));
    }

    // 0j. THE DECLARATIVES ARE GROUPED BETWEEN DECLARATIVES AND END DECLARATIVES (§2023:14.3), with one or more sections between them.
    // The parse of a declarative portion without its end reads the rest of the source element as declarative sections and meets the end of
    // the text, an end marker or a contained program's IDENTIFICATION DIVISION, so the report stands at the DECLARATIVES whose end is
    // missing. The other two forms fail at END.
    private static void DeclarativesDelimiters(Fault fault, List<DiagnosticHint> hints)
    {
        var token = fault.Token;
        bool afterEnd = PreviousDefault(fault) is { Type: CobolLexer.END };
        var open = OpenDeclaratives(fault.Recognizer.Context);
        if (open is null)
        {
            if (afterEnd && token.Type == CobolLexer.DECLARATIVES)
                Report("END DECLARATIVES ends no declaratives: the keyword DECLARATIVES does not begin this procedure division");
            return;
        }
        if (open.declarativeSection().Length == 0)
        {
            if (token.Type == CobolLexer.END && TokenSpan.NextDefault(fault.Stream, token.TokenIndex) is { Type: CobolLexer.DECLARATIVES })
                Report("the declaratives hold no section: one or more sections, each with its USE statement, stand between DECLARATIVES and END DECLARATIVES");
            return;
        }
        if (token.Type is TokenConstants.EOF or CobolLexer.IDENTIFICATION || afterEnd && token.Type != CobolLexer.DECLARATIVES)
            Report("the declaratives that begin here are not ended: the keywords END DECLARATIVES and a separator period are missing after the "
                + "last declarative section", open.Start);

        void Report(string sentence, IToken? subject = null) =>
            hints.Add(new(Diagnostics.DiagnosticDescriptors.COBOL9640, HintRank.Overriding,
                [$"{(subject is null ? char.ToUpperInvariant(sentence[0]) : sentence[0])}{sentence[1..]}. The declarative sections are grouped at the beginning of the procedure division, "
                + $"preceded by DECLARATIVES and followed by END DECLARATIVES ({CiteRuleAt(fault.Recognizer, "§1985:IV.6.4.1.1", "§2023:14.3", "§2002:14.2", "§2014:14.3")})."],
                subject, LeavesNoTail: true, StandsAlone: subject is not null));
    }

    /// <summary>The declarative portion that the parse at <paramref name="context"/> stands in, outside every statement, or null.</summary>
    private static CobolParserCore.DeclarativePartContext? OpenDeclaratives(RuleContext? context)
    {
        for (var c = context; c is not null and not CobolParserCore.StatementContext; c = c.Parent)
            if (c is CobolParserCore.DeclarativePartContext open) return open;
        return null;
    }

    // 0k. "A sentence is a sequence of one or more procedural statements, the last of which is terminated by a separator period"
    // (§2023:14.5.1): a separator period after a separator period, in the procedure division, ends no statement.
    private static void SentenceWithoutStatement(Fault fault, List<DiagnosticHint> hints)
    {
        if (fault.Token.Type == CobolLexer.DOT && FollowsAPeriodInTheProcedureDivision(fault, fault.Token))
            hints.Add(new(Diagnostics.DiagnosticDescriptors.COBOL9641, HintRank.Overriding,
                ["This separator period ends no statement: a sentence is one or more statements, the last of which is ended by a separator period "
                + $"({CiteRuleAt(fault.Recognizer, "§1985:IV.6.4.1.2", "§2023:14.5.1", "§2002:14.4", "§2014:14.5")})."]));
    }

    // 0l. A CONDITIONAL PHRASE AFTER THE PERIOD THAT ENDED ITS STATEMENT. A separator period ends every statement of the sentence
    // (§2023:14.5.3.3), so the phrase belongs to none, and it begins none. `END` alone begins AT END too, where the parse read it as the
    // first word of an end marker and failed at the statement after it.
    private static void PhraseAfterTheSentence(Fault fault, List<DiagnosticHint> hints)
    {
        var phrase = fault.Token;
        if (ParserGrammarFacts.StatementOpeners.Contains(phrase.Type) && PreviousDefault(fault) is { Type: CobolLexer.END } end) phrase = end;
        if (!FollowsAPeriodInTheProcedureDivision(fault, phrase)
            || ConditionalPhraseAssociation.PhraseAt(fault.Stream, phrase.TokenIndex) is not { } words) return;
        string ended = ConditionalPhraseAssociation.EndedStatementPrinting(fault.Recognizer.Context, phrase, words) is { } statement
            ? $" ended the {statement} statement" : " leaves it no statement to belong to";
        hints.Add(new(Diagnostics.DiagnosticDescriptors.COBOL9642, HintRank.Overriding,
            [$"{words} is a phrase of a statement and begins none, and the separator period before it{ended}: a separator period ends "
            + $"every statement of its sentence ({CiteRuleAt(fault.Recognizer, "§1985:IV.4.4.4", "§2023:14.5.3.3", "§2002:14.4.2.2", "§2014:14.5.2.2")})."],
            phrase == fault.Token ? null : phrase));
    }

    /// <summary>The last token of the default channel before the fault.</summary>
    private static IToken? PreviousDefault(Fault fault) => TokenSpan.PreviousDefault(fault.Stream, fault.Token.TokenIndex);

    /// <summary>Does <paramref name="token"/> stand after a separator period, in a procedure division?</summary>
    private static bool FollowsAPeriodInTheProcedureDivision(Fault fault, IToken token)
    {
        if (TokenSpan.PreviousDefault(fault.Stream, token.TokenIndex) is not { Type: CobolLexer.DOT }) return false;
        // the parse may have ended the division because the token fits nothing in it
        for (var c = fault.Recognizer.Context; c is not null; c = c.Parent as ParserRuleContext)
            for (var d = c; d is not null; d = ParseTreeTail.LastRuleChildBefore(d, token))
                if (d is CobolParserCore.ProcedureDivisionContext) return true;
        return false;
    }

    // ⛔ 0a. THE REQUIRED IMPERATIVE-STATEMENT ARM — ONE ARM FOR EVERY GENERAL FORMAT.
    // Nine phrase rules carry an imperative-statement operand that the printed general format leaves
    // UNBRACKETED or stacks inside BRACES (IF's THEN and ELSE arms, EVALUATE's WHEN clause and its WHEN
    // OTHER tail, PERFORM's inline body and its WHEN / WHEN OTHER / WHEN COMMON / FINALLY bodies, SEARCH's
    // and SEARCH ALL's WHEN bodies), and every one of them is now spelled `statementBlock` — a rule that
    // cannot match empty. So the violation always arrives in the SAME shape: at the offending token a statement
    // block has begun and holds nothing, and ONE statement written there would let the token follow it. That
    // test is computed FROM THE ATN, not from a table of verbs, so a general format
    // added tomorrow inherits the diagnostic without editing this method — which is the whole reason the
    // cardinality lives in the grammar rather than in nine bind-time checks. ⛔ The emptiness is asked of the parse
    // AT the offending token, never of the parser's position (OffendingPosition).
    private static void EmptyImperativeBlock(Fault fault, List<DiagnosticHint> hints)
    {
        var recognizer = fault.Recognizer;
        var at = fault.At;
        if (at.EmptyBlockOwner() is { } stmtName)
            hints.Add(new(Diagnostics.DiagnosticDescriptors.COBOL2072, HintRank.Structural, [EmptyBlockMessage(stmtName, EditionOf(recognizer))]));
    }

    // ⛔ 0b. THE WHEN OTHER PHRASE — BOTH OF ITS RULES, SEPARATED BY LOOKAHEAD.
    // `[ WHEN OTHER imperative-statement-2 ]` follows the `{ … } …` repetition in EVALUATE's format, and
    // `[ WHEN OTHER EXCEPTION imperative-statement-3 ]` follows the WHEN group in PERFORM Format 3: ONE
    // bracketed phrase, LAST, whose imperative-statement is inside the bracket and therefore required once
    // the phrase is written. A syntax error at the phrase can only be one of those two rules, and which one
    // is decided by what follows OTHER — a token that can START a statement means the body is there and the
    // PHRASE is misplaced or repeated; anything else means the phrase is where it belongs and its
    // imperative-statement is missing. The parser reports at WHEN (the clause-repetition decision) or at
    // OTHER (a WHEN group cannot spell it), so both spellings are recognised here.
    // ⛔ Neither rule is about the word OTHER: it opens the WHEN OTHER phrase only after WHEN, in a construct whose format
    // prints the phrase or where a statement of the procedure division could end (the construct closed, or the recovery left it).
    // Elsewhere (`SELECT WHEN C1 OTHER`, `PRESENT WHEN OTHER`, `SHARING WITH OTHER`, SEARCH's WHEN) the format of the clause
    // written decides, and the arm says nothing (kb/Work PB8215). An OTHER without its WHEN where a WHEN group has no
    // statement yet (`WHEN 1 OTHER DISPLAY`) is the group's missing statement.
    private static void WhenOtherPhrase(Fault fault, List<DiagnosticHint> hints)
    {
        var recognizer = fault.Recognizer;
        var at = fault.At;
        var token = fault.Token;
        var stream = fault.Stream;
        int otherIndex = token.Type == CobolLexer.OTHER ? token.TokenIndex
            : token.Type == CobolLexer.WHEN && GetToken(stream, token.TokenIndex + 1)?.Type == CobolLexer.OTHER
                ? token.TokenIndex + 1
                : -1;
        var when = otherIndex >= 0 ? TokenSpan.PreviousDefault(stream, otherIndex) : null;
        var placement = WhenOtherPlacement(recognizer, when, out var owner);
        if (!FollowsAPeriodInTheProcedureDivision(fault, token)   // after a period, 0l's
            && (when?.Type == CobolLexer.WHEN
                ? placement != PhrasePlacement.None
                  || token.TokenIndex == when.TokenIndex && IsInTheProcedureDivision(recognizer.Context) && at.AStatementMayEndBefore()
                : placement == PhrasePlacement.InPlace && HoldsNoStatementYet(recognizer.Context, owner)))
        {
            // PERFORM Format 3 prints `WHEN OTHER EXCEPTION imperative-statement-3` with EXCEPTION NOT
            // underlined — an optional word (§2023:8.3.2.4.3), so it is never the body.
            var afterOther = GetToken(stream, otherIndex + 1);
            if (afterOther?.Type == CobolLexer.EXCEPTION) afterOther = GetToken(stream, otherIndex + 2);
            bool bodyPresent = afterOther is not null
                && ParserGrammarFacts.StatementBlockStart.Contains(afterOther.Type);
            // A body that is present says the phrase is misplaced only where no parse can take the phrase here: when the
            // construct the prediction closed takes it, and its parse dies later (`WHEN OTHER IF LENGTH OF X`), the
            // phrase is in place and the fault is where that parse dies (OffendingPosition.Carried).
            // ⛔ And only where the construct the phrase stands in makes it a repeat or puts it before every WHEN group:
            // after a WHEN group and before any WHEN OTHER the phrase is in its place, and the fault is
            // before it: a statement missing its operand (`WHEN A = 2 DISPLAY WHEN OTHER …`), or the WHEN group's own
            // statement. A parse that took the WHEN as the group's next selection phrase and died at the OTHER (`WHEN 1
            // WHEN OTHER …`) did so because the group has no statement yet, its required imperative-statement-1.
            if (bodyPresent && at.Carried is null && placement == PhrasePlacement.InPlace && token.TokenIndex == otherIndex && owner is not null)
                hints.Add(new(Diagnostics.DiagnosticDescriptors.COBOL2072, HintRank.Structural, [EmptyBlockMessage(StatementNames.Owning(owner), EditionOf(recognizer))]));
            else if (!(bodyPresent && (at.Carried is not null || placement is PhrasePlacement.InPlace or PhrasePlacement.Unread)))
                hints.Add(bodyPresent
                    ? new(Diagnostics.DiagnosticDescriptors.COBOL2073, HintRank.Structural,
                        ["A WHEN OTHER phrase may be specified at most once, and only after every WHEN phrase: the "
                        + "general format brackets it as a single phrase FOLLOWING the repeated WHEN group, and an "
                        + "ellipsis applies only to the portion between the delimiters immediately to its left "
                        + CiteAt(recognizer, "(§1985:VI.6.13.2, with §1985:IV.2.1.5).",
                            "(ISO §2023:14.9.13.2 / §2023:14.9.28.2 Format 3, with ISO §2023:5.2.7).",
                            // PERFORM's exception-checking format, the other WHEN OTHER, is 2023's: 2002 and 2014 print it in EVALUATE alone.
                            y2002: "(ISO §2002:14.8.12.1, with ISO §2002:5.1.6).",
                            y2014: "(ISO §2014:14.9.12.1, with ISO §2014:5.2.6).")])
                    : new(Diagnostics.DiagnosticDescriptors.COBOL2072, HintRank.Structural,
                        ["The WHEN OTHER phrase carries an imperative-statement INSIDE its bracket, so writing the "
                        + "phrase obliges the statement: brackets license omitting the whole phrase, never emptying "
                        + "it (" + EditionOf(recognizer).CiteRule("§1985:IV.2.1.4, with §1985:VI.6.13.2",
                            "§2023:5.2.6.2, with §2023:14.9.13.2 / §2023:14.9.28.2 Format 3",
                            y2002: "§2002:5.1.5.1, with §2002:14.8.12.1", y2014: "§2014:5.2.5.1, with §2014:14.9.12.1") + ")."]));
        }
    }

    // ⛔ 0c. A WRITTEN SHAPE NO GENERAL FORMAT OF ITS CLAUSE PRINTS. The grammar
    // rules for GO TO and MOVE each now carry ONE ALTERNATIVE PER PRINTED FORMAT, so their complement — the
    // shapes the old optional-everything union rules admitted — arrives here as a syntax error instead of
    // reaching a bind arm that discarded operands or emitted a loud stage. Both hints are read from the
    // PARSER STATE, not from a catalogue of bad source: the GO TO one asks the ONE format classifier what
    // the partially-built statement context actually holds, and the MOVE one is the position of a
    // statement-selecting keyword inside the rule that cannot spell it.
    private static void GoToShape(Fault fault, List<DiagnosticHint> hints)
    {
        var recognizer = fault.Recognizer;
        var token = fault.Token;
        var stream = fault.Stream;
        if (GoToComplementMessage(recognizer, token, stream) is { } goToMsg)
            hints.Add(new(Diagnostics.DiagnosticDescriptors.COBOL2172, HintRank.Structural, [goToMsg]));
    }

    // ⛔ 0d. A FIGURATIVE SPELLING WHERE A GENERAL FORMAT NAMES ONE KEYWORD. ZERO / ZEROS /
    // ZEROES (and each singular/plural figurative pair) are distinct §2023:8.9 reserved words, one lexer token
    // each, interchangeable only as the §2023:8.3.3.6 figurative constant. A format that prints ONE of them as a
    // keyword (§2023:5.2.2) — BLANK WHEN ZERO, the sign condition's ZERO, OPTIONS INITIALIZE's BINARY ZEROES /
    // HIGH-VALUES / LOW-VALUES / SPACES — therefore fails the parse on a sibling spelling, and it arrives here
    // in ONE shape: the expected set holds a sibling of the offending token's family but not the token. The
    // families are read FROM THE ATN (the FIRST sets of the figurative-word rules), so a format added tomorrow
    // that names one spelling inherits this diagnostic without editing this method.
    private static void FigurativeSpelling(Fault fault, List<DiagnosticHint> hints)
    {
        var recognizer = fault.Recognizer;
        var at = fault.At;
        var token = fault.Token;
        if (FigurativeSpellingMessage(recognizer, token, at) is { } spellingMsg)
            hints.Add(new(Diagnostics.DiagnosticDescriptors.COBOL2418, HintRank.Overriding, [spellingMsg]));   // outranks 0a: the
    }

    // misspelled keyword is the cause wherever the parse gives up. (The sign-condition shape fails at an IS / NOT
    // the enclosing statement cannot continue with; 0a asks whether one statement would let the token follow, not the parser's
    // position, which reads that as an empty imperative-statement.)
    // ⛔ 0d'. AN OPERATOR OR A RIGHT PARENTHESIS THAT AN EXPRESSION'S COMBINATION TABLE DOES NOT LET FOLLOW THE SYMBOL BEFORE
    // IT (`A + * B`, `(B1 B-AND)`, `X = 1 AND OR Y = 2`): the pair and its table are named (ExpressionSymbolPairs), as
    // COBOL1719 names the pairs the grammar admits.
    private static void ExpressionPair(Fault fault, List<DiagnosticHint> hints)
    {
        if (ExpressionSymbolPairs.InvalidPairMessage(fault.Stream, fault.Token, EditionOf(fault.Recognizer)) is { } pairMsg)
            hints.Add(new(Diagnostics.DiagnosticDescriptors.COBOL1719, HintRank.Structural, [pairMsg]));
    }

    // ⛔ 0d+. THE LEFT PARENTHESIS OF A LIST WITH NO RIGHT ONE (`FUNCTION REVERSE(X TO S`, `X(1 TO S`): §2023:8.3.5 SR4 admits parentheses
    // "only in balanced pairs". A grouping parenthesis is not asked here: the expression in it goes on with an operator or ends with its
    // right parenthesis, and 0i lists both. The parse fails at the first token the list cannot hold, which may be the next statement's verb, so the message
    // names the left parenthesis. The fault is the missing right one only where that is what the parse could take next (an operand
    // missing after an operator is another fault) and no right parenthesis of the sentence closes the left one.
    private static void UnclosedList(Fault fault, List<DiagnosticHint> hints)
    {
        if (fault.Expected is not { } expected
            || ExpressionSymbolPairs.OpenParenthesisAround(fault.Stream, fault.Token) is not { Type: CobolLexer.FNARG_LPAREN or CobolLexer.REF_LPAREN } open
            || !expected.Contains(open.Type == CobolLexer.FNARG_LPAREN ? CobolLexer.FNARG_RPAREN : CobolLexer.REF_RPAREN)
            || ExpressionSymbolPairs.IsClosedLater(fault.Stream, fault.Token))
            return;
        string after = TokenSpan.PreviousDefault(fault.Stream, open.TokenIndex) is { } before ? $" after '{Truncate(WrittenSource.Of(before), 40)}'" : "";
        hints.Add(new(Diagnostics.DiagnosticDescriptors.COBOL5506, HintRank.Structural,
            [$"The left parenthesis{after} has no right parenthesis: expected ')'. Parentheses \"may appear only in balanced pairs of left and right parentheses\" ("
                + CiteRuleAt(fault.Recognizer, "§1985:IV.4.2.1 SR4", "§2023:8.3.5 SR4", "§2002:8.3.2 SR4", "§2014:8.3.2 SR4") + ")"]));
    }

    // ⛔ 0d''. A CONDITION WRITTEN AS A FUNCTION'S ARGUMENT (`FUNCTION MAX (A = B)`): a relational or logical operator inside
    // an argument list. §2023:8.4.3.2.3 SR8 lists the forms an argument has, and a condition is none of them.
    private static void ConditionAsAnArgument(Fault fault, List<DiagnosticHint> hints)
    {
        if (fault.Token.Type is CobolLexer.EQUALS or CobolLexer.NOTEQUAL or CobolLexer.LTEQUAL or CobolLexer.GTEQUAL or CobolLexer.LT
                or CobolLexer.GT or CobolLexer.EQUAL or CobolLexer.GREATER or CobolLexer.LESS or CobolLexer.IS or CobolLexer.NOT
                or CobolLexer.AND or CobolLexer.OR
            && !HasStructuralHint(hints)
            && ExpressionSymbolPairs.OpenParenthesisAround(fault.Stream, fault.Token) is { Type: CobolLexer.FNARG_LPAREN } open
            && !IsInlineArgumentList(fault.Stream, open))
        {
            string later = "A function argument shall be an identifier, a literal, a boolean expression, or an arithmetic expression ({0}), and "
                + $"'{WrittenSource.Of(fault.Token)}' makes this one a condition";
            hints.Add(new(Diagnostics.DiagnosticDescriptors.COBOL1543, HintRank.Structural,
                [CiteAt(fault.Recognizer,
                    $"A function argument must be an identifier, a literal, or an arithmetic expression (§1985:IV.4.3.8.3.3 SR1), and '{WrittenSource.Of(fault.Token)}' makes this one a condition",
                    later.Replace("{0}", "ISO §2023:8.4.3.2.3 SR8", StringComparison.Ordinal),
                    later.Replace("{0}", "ISO §2002:8.4.2.2.2 SR6", StringComparison.Ordinal),
                    later.Replace("{0}", "ISO §2014:8.4.2.2.2 SR8", StringComparison.Ordinal))]));
        }
    }

    // ⛔ 0d'''. THE WORD FUNCTION WHERE A RECEIVING OPERAND STANDS (`MOVE A TO FUNCTION F (B)`). The receiving rules of the
    // grammar have no function-identifier, so §2023:8.4.3.2.3 SR1's violation arrives here.
    private static void FunctionAsAReceiver(Fault fault, List<DiagnosticHint> hints)
    {
        if (fault.Token.Type == CobolLexer.FUNCTION
            && (IsInRule(fault.RuleStack, "receivingIdentifier") || IsInRule(fault.RuleStack, "setReceivingIdentifier")))
            hints.Add(new(Diagnostics.DiagnosticDescriptors.COBOL1632, HintRank.Structural,
                ["A function-identifier shall not be specified as a receiving operand ("
                    + CiteRuleAt(fault.Recognizer, "§1985:IV.4.3.8.3.3 SR3a", "§2023:8.4.3.2.3 SR1", "§2002:8.4.2.2.2 SR1", "§2014:8.4.2.2.2 SR1") + ")"]));
    }

    // ⛔ 0e. THE SEARCH PHRASES NO SEARCH FORMAT PRINTS. The two SEARCH rules now spell the
    // two printed formats exactly, so their complement arrives here; each shape is read from the PARSER
    // STATE (the half-built or just-completed SEARCH context), never from a scan for a keyword.
    private static void SearchShape(Fault fault, List<DiagnosticHint> hints)
    {
        var recognizer = fault.Recognizer;
        var token = fault.Token;
        var stream = fault.Stream;
        var expected = fault.Expected;
        if (SearchFormatShapeMessage(recognizer, token, stream, expected) is { } searchMsg)
            hints.Add(new(Diagnostics.DiagnosticDescriptors.COBOL2269, HintRank.Structural, [searchMsg]));
    }

    // ⛔ 0e'. A SUBSCRIPT, REFERENCE MODIFICATION OR QUALIFIER ON A MNEMONIC-NAME. ACCEPT's
    // FROM, DISPLAY's UPON and SET Format 3's receivers are spelled `cobolWord` because a mnemonic-name is a word
    // (§2023:8.3.2.2.16), so the suffix arrives here — read from the PARSER STATE, worded by MnemonicNameSlot.
    private static void MnemonicSuffix(Fault fault, List<DiagnosticHint> hints)
    {
        var recognizer = fault.Recognizer;
        var token = fault.Token;
        var stream = fault.Stream;
        if (MnemonicSuffixMessage(recognizer, token, stream) is { } mnemonicMsg)
            hints.Add(new(Diagnostics.DiagnosticDescriptors.COBOL2269, HintRank.Structural, [mnemonicMsg]));
    }

    // ⛔ 0e''. A TABLE 12 [NOT] PHRASE THAT NO OPEN STATEMENT MAY TAKE (kb/Work PB3830). The one conditionalPhrases
    // rule associates a phrase by §2023:14.5.3.3, so a phrase no open statement's general format admits — a second ON
    // SIZE ERROR, a CALL's NOT ON OVERFLOW, a READ's INVALID KEY beside its AT END — ends every statement and
    // arrives here; ConditionalPhraseAssociation reads the parser state and names the statement and the reason.
    // Added after 0e, so SEARCH's own NOT AT END wording (its WHEN-branch advice) wins the shared code.
    private static void UnownedConditionalPhrase(Fault fault, List<DiagnosticHint> hints)
    {
        var recognizer = fault.Recognizer;
        var token = fault.Token;
        var stream = fault.Stream;
        if (FollowsAPeriodInTheProcedureDivision(fault, token)) return;   // 0l's
        if (ConditionalPhraseAssociation.UnownedPhraseMessage(recognizer.Context, stream, token,
                new(EditionOf(recognizer), ((CobolParserCoreBase)recognizer).ScreenNames),
                (y1985, later, y2002, y2014) => CiteAt(recognizer, y1985, later, y2002, y2014)) is { } phraseMsg)
            hints.Add(new(Diagnostics.DiagnosticDescriptors.COBOL2269, HintRank.Structural, [phraseMsg]));
    }

    // ⛔ 0f. AN INLINE METHOD INVOCATION'S EMPTY PARENTHESIS PAIR. `inlineInvocationSegment`
    // requires its argumentList inside the optional parentheses, so `O :: "M" ( )` arrives here, at the '(' or
    // the ')'. Outranks 0a for the same reason 0d does: the empty pair is the cause wherever the parse gives up.
    private static void EmptyInlineArgumentList(Fault fault, List<DiagnosticHint> hints)
    {
        var token = fault.Token;
        var stream = fault.Stream;
        // The inline method invocation is COBOL-2002's: COBOL-85 names the edition that introduced it (P2.3a(a)).
        static string Sentence(string format, string braces) =>
            $"An inline method invocation's parenthesis pair holds at least one argument: ISO {format} brackets "
            + "the whole parenthesised group but encloses the argument forms in BRACES repeated by the ellipsis "
            + "inside the one pair, and one alternative of a brace group shall be explicitly specified "
            + $"(ISO {braces}). Omit the parentheses when the method is invoked without arguments.";
        if (IsEmptyInlineArgumentList(stream, token))
            hints.Add(new(Diagnostics.DiagnosticDescriptors.COBOL2994, HintRank.Overriding,
                [CiteAt(fault.Recognizer, Sentence("§2002:8.4.2.4.1", "§2002:5.1.5.2"), Sentence("§2023:8.4.3.4.2", "§2023:5.2.6.3"),
                    Sentence("§2002:8.4.2.4.1", "§2002:5.1.5.2"), Sentence("§2014:8.4.2.4.1", "§2014:5.2.5.2"))]));
    }

    // ⛔ 0g. A RESERVED WORD WHERE A CLOSED GENERAL FORMAT'S ERROR PRODUCTION STANDS. Ten closed
    // formats end their alternative list in the error production (`unrecognizedClause`, or `unrecognizedDataClause`
    // in the data division), which ClosedFormatPass refuses BY NAME — but the production never begins at a reserved
    // word, nor its data form at a literal that begins with an unsigned integer, so one the
    // format does not print (`SD SF GLOBAL.`, `FD F DUPLICATES.`, `SPECIAL-NAMES. GLOBAL.`, `01 X PIC X 1,5.`) never
    // enters it and is reported here, not as a bare parse error. Nor does a word the production opens with when a
    // text-predicated clause of the list was the prediction's sole survivor and refused it (`OBJECT-COMPUTER. XYZ
    // FOO IS 12.`: ClosedFormatResidue's predictionFailedAt). The
    // position is read FROM THE ATN (ClosedFormatResidue), the format and the wording from the ONE table the pass
    // reads, so the refusal is the pass's own — same code, same sentence — and a closed format added tomorrow
    // inherits it.
    // ⛔ THE WORD A RUN WAS OPENED BY IS THE ONE REFUSED, NOT THE RESERVED WORD THAT ENDED IT. Where
    // the parser stands INSIDE a foreign word run (`SELECT F1 ASIGN TO "f"`: the run ASIGN, ended by TO, which the
    // production never holds) the word refused by name is the run's opening, as ClosedFormatPass quotes it at bind
    // (that pass never runs once a parse error exists), and the report stands there. Where a period would let the
    // sentence at the token follow (`01 B PIC 9 FOO` then `05 C PIC X.`), the token is the next entry's and the
    // missing period is this report's: the run's refusal is its own report beforehand (<see cref="Report"/>).
    private static void ClosedFormatResidueWord(Fault fault, List<DiagnosticHint> hints)
    {
        var recognizer = fault.Recognizer;
        var at = fault.At;
        var predictionFailedAt = fault.PredictionFailedAt;
        if (ClosedFormatResidue(recognizer, at, predictionFailedAt) is { Format: var closedFormat }
            && !at.EndsARunBeforeTheNextSentence)
            hints.Add(KeyPhraseAfterIndexedBy(fault) ?? ResidueRefusal(recognizer, at, closedFormat));
    }

    /// <summary>The residue word that is the OCCURS clause's own KEY phrase, written after its INDEXED BY phrase: every format of the
    /// clause that has both prints the KEY phrases first (§1985:VI.5.8.2, §2002:13.16.36.1, §2014:13.18.38.1, §2023:13.18.38.2), so the
    /// clause ended at INDEXED BY's last index-name and the entry's closed list refused ASCENDING or DESCENDING. That is the cause,
    /// and the entry's clause list (the residue refusal) is not: the word IS a phrase of a clause the entry wrote. Read from the
    /// tokens of the entry before the word, back to its separator period: an OCCURS followed by INDEXED.</summary>
    private static DiagnosticHint? KeyPhraseAfterIndexedBy(Fault fault)
    {
        if (fault.Token.Type is not (CobolLexer.ASCENDING or CobolLexer.DESCENDING)) return null;
        bool indexedSeen = false;
        for (var t = TokenSpan.PreviousDefault(fault.Stream, fault.Token.TokenIndex); t is not null && t.Type != CobolLexer.DOT;
             t = TokenSpan.PreviousDefault(fault.Stream, t.TokenIndex))
        {
            if (t.Type == CobolLexer.INDEXED) indexedSeen = true;
            else if (t.Type == CobolLexer.OCCURS)
                return !indexedSeen ? null : new(Diagnostics.DiagnosticDescriptors.COBOL0100, HintRank.Structural,
                    [WrittenSource.Of(fault.Token), EditionInfo.Designated(EditionOf(fault.Recognizer).Cite(
                        "§1985:VI.5.8.2", "§2023:13.18.38.2", "§2002:13.16.36.1", "§2014:13.18.38.1"))]);
        }
        return null;
    }

    // Hint 0g'.
    private static void MoveCorrespondingAfterSender(Fault fault, List<DiagnosticHint> hints)
    {
        var recognizer = fault.Recognizer;
        var token = fault.Token;
        var ruleStack = fault.RuleStack;
        if (token.Type is CobolLexer.CORRESPONDING or CobolLexer.CORR && IsInRule(ruleStack, "moveStatement"))
            hints.Add(new(Diagnostics.DiagnosticDescriptors.COBOL2173, HintRank.Structural,
                ["Both general formats of the MOVE statement put the whole sending specification directly after "
                + "the verb — Format 1 is 'MOVE { identifier-1 | literal-1 } TO { identifier-2 } …' and Format 2 "
                + EditionOf(recognizer).Cite(
                    "is 'MOVE { CORRESPONDING | CORR } identifier-1 TO identifier-2' — so no format admits a "
                    + "CORRESPONDING phrase after a sending operand (§1985:VI.6.19.2).",
                    "is 'MOVE { CORRESPONDING | CORR } identifier-3 TO identifier-4' — so no format admits a "
                    + "CORRESPONDING phrase after a sending operand (ISO §2023:14.9.25.2).",
                    y2002: "is 'MOVE { CORRESPONDING | CORR } identifier-3 TO identifier-4' — so no format admits a "
                    + "CORRESPONDING phrase after a sending operand (ISO §2002:14.8.24.1).",
                    y2014: "is 'MOVE { CORRESPONDING | CORR } identifier-3 TO identifier-4' — so no format admits a "
                    + "CORRESPONDING phrase after a sending operand (ISO §2014:14.9.24.1).")]));
    }

    // ⛔ 0c'. A SECOND RECEIVER OF A CORRESPONDING STATEMENT. Read from the statement the parser
    // COMPLETED immediately before the token, never from the token's spelling; the reference format's area-A
    // opening is the missing period's (hint 14), and so is a section or division header (OffendingPosition.WritesAHeader), so neither is claimed here.
    private static void CorrespondingSecondReceiver(Fault fault, List<DiagnosticHint> hints)
    {
        var recognizer = fault.Recognizer;
        var at = fault.At;
        var token = fault.Token;
        var stream = fault.Stream;
        if (!at.PeriodIsMissingBeforeAnAreaAOpening && !at.WritesAHeader
            && CorrespondingReceiverMessage(recognizer, token, stream) is { } receiverMsg)
            hints.Add(new(Diagnostics.DiagnosticDescriptors.COBOL2269, HintRank.Structural, [receiverMsg]));
    }

    // ⛔ 0h'. A STATEMENT WHOSE FORMAT REQUIRES ITS EXPLICIT SCOPE TERMINATOR ENDS WITHOUT IT (kb/Work PB9222). The format prints
    // END-PERFORM outside brackets (§2023:14.9.28.2), so the parser cannot end the statement at the period, or at the word of
    // the statement around it (END-IF, ELSE, WHEN), that ends it for the reader, and refuses THAT token, which is
    // legal where it stands. What is wrong is the statement that opened the scope, so the report names it and stands at it.
    // Read from the grammar: the innermost open statement whose terminator the parse still wants here, where the token would
    // be taken once that statement was closed. A token that would not (a word no format prints) is 0h's own fault.
    // The PERFORM's own format prints WHEN phrases (§2023:14.9.28.2 Format 3), so the next WHEN of an EVALUATE or a SEARCH around an
    // unclosed one is read as its exception phrase, and the parse dies at the selection object no exception phrase takes.
    private static void RequiredTerminatorMissing(Fault fault, List<DiagnosticHint> hints)
    {
        // A verb the block does not take opens a statement that is itself malformed: that statement's fault, not the PERFORM's end.
        if (fault.At.CarriedForward || ParserGrammarFacts.StatementOpeners.Contains(fault.Token.Type)) return;
        var recognizer = fault.Recognizer;
        ParserRuleContext? opened = null;
        ScopeTerminatorInfo? required = null;
        for (var open = recognizer.Context; open is not null; open = open.Parent as ParserRuleContext)
        {
            if (!ParserGrammarFacts.ClosedByATerminator(open.RuleIndex)) continue;
            // A statement that the words before the fault have ended, or that may end there (an IF, whose END-IF stands in brackets), is
            // not the one that lacks its terminator (kb/Work PB8562).
            if (opened is null && !fault.At.IsUnfinished(open)) continue;
            string rule = recognizer.RuleNames[open.RuleIndex];
            if (opened is null && WhenOfAnEnclosingStatement(fault, open) is { } when)
            {
                hints.Add(UnclosedStatement(fault, open, ParserGrammarFacts.ScopeTerminators.Values.First(t => t.Statements.Contains(rule)), when, leavesNoTail: false));
                return;
            }
            // The innermost open statement the parse cannot end here; one around it that it cannot end either is unclosed with it.
            if (opened is null)
            {
                if (fault.Expected is not { } expected
                    || ParserGrammarFacts.ScopeTerminators.Where(t => t.Value.Statements.Contains(rule) && expected.Contains(t.Key))
                        .Select(t => t.Value).FirstOrDefault() is not { } terminator)
                    return;
                (opened, required) = (open, terminator);
            }
            if (fault.Token.Type == TokenConstants.EOF || ResimulationWalk.After(recognizer, open).Takes(fault.Token.Type))
            {
                hints.Add(UnclosedStatement(fault, opened, required!, fault.Token, leavesNoTail: true));
                return;
            }
        }
    }

    /// <summary>The hint for the statement <paramref name="opened"/>, which ends at <paramref name="ender"/> without the
    /// <paramref name="required"/> terminator its format prints. It stands at the statement's first token.</summary>
    private static DiagnosticHint UnclosedStatement(Fault fault, ParserRuleContext opened, ScopeTerminatorInfo required, IToken ender, bool leavesNoTail)
    {
        string before = ender.Type switch
        {
            CobolLexer.DOT => "the period that ends its sentence",
            TokenConstants.EOF => "the end of the source",
            _ => $"the '{Truncate(WrittenSource.Of(ender), 40)}' of the statement around it",
        };
        return new(Diagnostics.DiagnosticDescriptors.COBOL2996, HintRank.Structural,
            [$"This {required.StatementName} statement is not closed: no {required.Word} is written before {before}. Its general format prints "
             + $"{required.Word} outside brackets, and only what stands in brackets may be omitted "
             + $"({EditionInfo.Designated(EditionOf(fault.Recognizer).BracketRule)})."],
            Subject: opened.Start, LeavesNoTail: leavesNoTail, StandsAlone: true, Unclosed: (opened, required.Word));
    }

    /// <summary>The WHEN the parse read as the inline PERFORM <paramref name="perform"/>'s exception phrase and could not finish at the
    /// fault, where the statement around the PERFORM, the PERFORM closed, takes it through the offending token; else null.</summary>
    private static IToken? WhenOfAnEnclosingStatement(Fault fault, ParserRuleContext perform)
    {
        if (perform.RuleIndex != CobolParserCore.RULE_performStatement) return null;
        IToken? when = fault.Stream.LT(1) is { Type: CobolLexer.WHEN } ahead ? ahead : null;
        for (var c = fault.Recognizer.Context; when is null && c is not null && c != perform; c = c.Parent as ParserRuleContext)
            if (c.RuleIndex == CobolParserCore.RULE_performWhenPhrase) when = c.Start;
        if (when is null || when.TokenIndex >= fault.Token.TokenIndex) return null;
        var written = new List<int>();
        for (var t = when; t is not null && t.TokenIndex <= fault.Token.TokenIndex; t = TokenSpan.NextDefault(fault.Stream, t.TokenIndex))
            written.Add(t.Type);
        return written.Count <= ResimulationWalk.MaxResimulatedTokens
               && ResimulationWalk.After(fault.Recognizer, perform).TakesAll(System.Runtime.InteropServices.CollectionsMarshal.AsSpan(written))
            ? when
            : null;
    }

    // ⛔ 0h. A WORD THE STATEMENT JUST WRITTEN DOES NOT PRINT HERE. A statement the parser has ended
    // and a word that no statement, phrase or entry can take after it (not a scope terminator, which hint 13
    // names with the statement it lacks) are a statement written with a phrase its general formats do not print
    // there: an unprinted phrase (`WRITE R IGNORING LOCK`), a second alternative of a bracket that admits one
    // (`READ … ADVANCING ON LOCK RETRY 3 TIMES`), a phrase out of its sequence (`READ … KEY IS K WITH NO LOCK`),
    // an unprinted second occurrence (`WRITE … BEFORE ADVANCING 4 LINES AFTER ADVANCING 0`). The parser reports the
    // word because the statement ended and the sentence cannot go on, and hint 14 does not read that as a missing
    // period — a guess about punctuation that would send the reader to the previous sentence — wherever the word could
    // also be a paragraph-name. It is a STRUCTURAL answer, read from the statement the parser completed
    // (OffendingPosition.StatementThatEndedBefore, whose re-simulation over every path shows the statement itself
    // cannot take the word, and which names the statement whose own syntax prints the word, the IF of a second
    // ELSE) and from the fact that no period lets the sentence that starts at the word follow
    // (OffendingPosition.APeriodLetsTheSentenceFollow), so the sentence is never a missing period's.
    private static void StatementEndedBefore(Fault fault, List<DiagnosticHint> hints)
    {
        var recognizer = fault.Recognizer;
        var at = fault.At;
        var token = fault.Token;
        var expected = fault.Expected;
        if (expected is not null && ParserGrammarFacts.ScopeTerminator(token.Type) is null
            && !at.OpensTheNextEntry && !at.APeriodLetsTheSentenceFollow() && at.StatementThatEndedBefore() is { } endedStatement)
            hints.Add(new(Diagnostics.DiagnosticDescriptors.COBOL2269, HintRank.Structural,
                [$"The {endedStatement} statement ends before this token: no general format of {endedStatement} "
                + "prints it after what is written, and no missing period would let it begin the next sentence. "
                // The later sentence is word for word the 2002 and 2014 one (§2002:5.1, §2014:5.2); its citation is chosen inside.
                + EditionOf(recognizer).Choose(
                    "Clauses must be written in the sequence given in the general formats (§1985:IV.2.1).",
                    "The words, phrases, clauses, punctuation, and operands in each general format shall be written in the "
                    + $"compilation group in the sequence given in the general format ({EditionInfo.Designated(EditionOf(recognizer).FormatSequenceRule)}).")]));
    }

    // ⛔ 0i. THE KIND WRITTEN IS NOT A KIND THE POSITION EXPECTS. Read from the parse AT the
    // token with every predicate on the way evaluated (OffendingPosition.Admitted), so a context word a text
    // predicate refused (`MEMORY SIZE 12 FOO`: the unit is CHARACTERS, MODULES or WORDS) is named with the words
    // expected, a missing operand (`SEGMENT-LIMIT IS .`) with the literal expected, and a literal of the wrong
    // category (`SET W-N TO "A"`) with the categories expected. AdmittedKinds says which positions can be named and
    // how. It replaces the two guesses that named a kind in two shapes only, "a data-name is expected
    // here, not a literal" (COBOL0308, whose silence where some literal was expected left `SET W-N TO "A"` the bare
    // COBOL0001) and its converse (COBOL0309). After 0h, as a later structural diagnosis: a statement
    // that ended before the token, a closed format's residue and an empty block name the fault better; a scope
    // terminator is hint 13's.
    // The words the compile edition has: the parse is the superset of the editions.
    private static void KindNotAdmitted(Fault fault, List<DiagnosticHint> hints)
    {
        var recognizer = fault.Recognizer;
        var at = fault.At;
        var token = fault.Token;
        Func<string, bool> theEditionPrints = recognizer is CobolParserCoreBase editionParser ? editionParser.EditionWords.PrintsKeyword : _ => true;
        // A user-defined word where a format specifies a literal is a constant-name, which COBOL-85 has none of.
        bool constantNamesPrinted = recognizer is not CobolParserCoreBase constantParser || constantParser.EditionWords.PrintsConstantName;
        // A token the reference format puts after a separator period (OffendingPosition.OpensTheNextEntry) is
        // refused by no kind: hint 14 names the missing period.
        if (!at.EntrySlotYields && !at.OpensTheNextEntry && ParserGrammarFacts.ScopeTerminator(token.Type) is null
            && at.Admitted() is { } admitted
            && admitted.TakenOnlyAt(EditionPlace.LackedBy(EditionOf(recognizer)))
                   .Or(ConditionalPhraseAssociation.WordsNotPrinted(recognizer.Context, fault.Stream, fault.Prev, EditionOf(recognizer))) is var unprinted
            && AdmittedKinds.Refusal(token, admitted.Tokens, unprinted, admitted.Words, admitted.WordChangesNothing, ParserGrammarFacts.StatementBlockStart,
                   at.APeriodLetsTheSentenceFollow, theEditionPrints,
                   (constantNamesPrinted || !admitted.WordsStandForLiterals) && !unprinted.Contains(CobolLexer.IDENTIFIER),
                   at.ClosedConstructCouldTake, EditionOf(recognizer),
                   token.Type == CobolLexer.DOT ? StatementOpenAtAPeriod(recognizer) : null, out bool anOperandIsDue) is { } kindMsg)
            hints.Add(new(Diagnostics.DiagnosticDescriptors.COBOL5506, HintRank.Structural, [kindMsg], LeavesNoTail: anOperandIsDue));
        // ⛔ A LITERAL WHERE THE NEXT SENTENCE WOULD BEGIN: the parser's own position has left the
        // procedure division (OffendingPosition.SentenceMayBeginAt), so the position the refusal names is the sentence
        // boundary's, which admits what a sentence begins with: the statement arm of the refusal. A user-defined
        // word there may be a paragraph-name whose period is missing, which hint 14 says; it is not asked.
        else if (token.Type != CobolLexer.IDENTIFIER && at.SentenceMayBeginAt()
                 && AdmittedKinds.Refusal(token, ParserGrammarFacts.StatementBlockStart, new(), [], _ => false, ParserGrammarFacts.StatementBlockStart,
                        () => false, theEditionPrints, aUserWordIsPrinted: true, () => null, EditionOf(recognizer), null, out _) is { } sentenceMsg)
            hints.Add(new(Diagnostics.DiagnosticDescriptors.COBOL5506, HintRank.Structural, [sentenceMsg]));
    }

    // ⛔ NO "MISSING SPACE BEFORE / AFTER STRING LITERAL" GUESS HERE. A literal delimiter that is not
    // separated is §2023:8.3.5 SR5's violation, and SeparatorRule reports it — for every literal token, whether or
    // not the parse happens to fail there — as COBOL2633. The two recovery hints that stood here (COBOL0301 /
    // COBOL0302) stated that rule a second time, only on a parse error, and only for a quotation-mark delimiter.
    // ⛔ NO "DID YOU FORGET TO" GUESS IN MOVE (COBOL0303, retired). Wherever TO alone may follow the sending operand, 0i names
    // it structurally ("expected TO"), and the guess yielded to it in every shape it recognized (kb/Work PB7361).

    // ⛔ NO "MISSING PERIOD AFTER PARAGRAPH NAME" GUESS KEYED ON A TOKEN'S TEXT. The
    // COBOL0304 hint that stood here fired when a token's TEXT contained ".MOVE", ".ADD", ".SUBTRACT", ".PERFORM" or
    // ".IF". No COBOL word can carry a period (ISO §2023:8.3.2.1 limits its characters to letters, digits, hyphen and
    // underscore, and NAME_BODY lexes exactly that), so `MAIN-PARA.MOVE` is three tokens and the separator rule
    // reports the unspaced period (COBOL2632); the only tokens whose text could match were literals and
    // PICTURE strings, where `GO TO "PARA.PERFORM".` answered "the parser is treating it as a qualified
    // reference" — false twice over. The hint is deleted.
    // ⛔ NO "STATUS / PROGRAM IS A RESERVED WORD" GUESS (COBOL0200, COBOL0201, retired). A reserved word written where a
    // user-defined word is due is the bind-time reserved-word check's (COBOL0901) or 0i's (COBOL5506), each of which names the
    // word and the rule; the two guesses only ever appended a sentence to them (kb/Work PB7361).

    // 7. Unrecognized keyword in SPECIAL-NAMES — a GUESS, suppressed once a structural diagnosis has named the
    // rule (a structural rank): 0g names the closed format a stray reserved word violates, and this sentence would only
    // restate it vaguely.
    private static void SpecialNamesKeyword(Fault fault, List<DiagnosticHint> hints)
    {
        var token = fault.Token;
        var ruleStack = fault.RuleStack;
        if (IsInRule(ruleStack, "specialNamesParagraph") && !IsIdentifier(token) && !IsLiteral(token))
            hints.Add(new(Diagnostics.DiagnosticDescriptors.COBOL0305, HintRank.WeakGuess));
    }

    // 8. The OCCURS KEY phrase after INDEXED BY is 0g's diagnosis (KeyPhraseAfterIndexedBy): the residue word is a phrase of a
    // clause the entry wrote, so it replaces the closed-list refusal rather than trailing it (kb/Work PB7361).

    // ⛔ NO "MAY NOT BE SUPPORTED" GUESS KEYED ON A WORD'S SPELLING. The hints that stood here
    // (COBOL0101 BLANK WHEN ZERO "may not be recognized", COBOL0102 "this SET form may not be supported",
    // COBOL0103 "SEARCH statement may not be fully supported", and COBOL0107 "EVALUATE with ALSO may not be fully
    // supported" below) fired on the WORD, wherever the parse happened to fail at it, and each stated a
    // limitation the compiler does not have: every one of those constructs is implemented, so the claim sent the
    // user after a cause that does not exist (`MOVE 1 SET X TO 2` lacks MOVE's TO). They are deleted, as DEVLOG
    // 232 deleted COBOL0104-0106 and COBOL0311; a structural hint above (0a-0f) reads the ATN or the parser state.
    // ⛔ NO "THROUGH/THRU IS NOT RECOGNIZED" GUESS (COBOL0300, retired). A THRU the format does not print is 0g's closed-format
    // residue or 0h's statement-ended-before refusal, which name the format; the guess only trailed them (kb/Work PB7361).

    // 13. A misplaced explicit scope terminator (ISO §2023:14.5.3.2): UnownedScopeTerminator.
    private static void MisplacedScopeTerminator(Fault fault, List<DiagnosticHint> hints)
    {
        var token = fault.Token;
        var ruleStack = fault.RuleStack;
        if (ParseErrorDiagnoses.UnownedScopeTerminator(token.Type, ruleStack) is { } terminator)
            hints.Add(new(Diagnostics.DiagnosticDescriptors.COBOL0306, HintRank.Adjunct,
                [terminator.Word, terminator.StatementName, WhyUnowned(fault, terminator)]));
    }

    /// <summary>The rule that leaves the terminator with no statement, of the edition in force. END-PERFORM after a PERFORM statement that
    /// names a procedure is that statement's fault: COBOL-85 has a syntax rule for it, and the later editions print END-PERFORM in the
    /// formats that hold statements alone. Any other terminator has the rule of explicit scope termination.</summary>
    private static string WhyUnowned(Fault fault, ScopeTerminatorInfo terminator) =>
        fault.Token.Type == CobolLexer.END_PERFORM && FollowsAPerformOfAProcedure(fault.Stream, fault.Token)
            ? "The PERFORM statement before it names a procedure, and END-PERFORM ends only a PERFORM statement that holds its own statements ("
              + CiteRuleAt(fault.Recognizer, "§1985:VI.6.21.3 SR1", "§2023:14.9.28.2", "§2002:14.8.27.1", "§2014:14.9.27.1") + ")."
            : $"An explicit scope terminator ends the most recently preceding {terminator.StatementName} statement that is not yet terminated ("
              + CiteRuleAt(fault.Recognizer, "§1985:IV.6.4.3", "§2023:14.5.3.2", "§2002:14.4.2.1", "§2014:14.5.2.1") + ").";

    /// <summary>Whether a PERFORM statement that names a procedure stands before <paramref name="terminator"/> in its sentence, with every
    /// END-PERFORM between paired with a PERFORM that holds its statements. Read from the tokens, because the parse can fail in the
    /// prediction of an enclosing statement, before it has built the PERFORM.</summary>
    private static bool FollowsAPerformOfAProcedure(ITokenStream stream, IToken terminator)
    {
        int closed = 0;
        for (var token = TokenSpan.PreviousDefault(stream, terminator.TokenIndex); token is not null && !TokenSpan.EndsSentence(token);
             token = TokenSpan.PreviousDefault(stream, token.TokenIndex))
        {
            if (token.Type == CobolLexer.END_PERFORM) closed++;
            else if (token.Type != CobolLexer.PERFORM) continue;
            else if (NamesAProcedure(stream, token)) { if (closed == 0) return true; }
            else if (closed > 0) closed--;
        }
        return false;
    }

    /// <summary>Whether the PERFORM statement that <paramref name="perform"/> begins names a procedure: a name follows it, and that name is
    /// not the count of a TIMES phrase.</summary>
    private static bool NamesAProcedure(ITokenStream stream, IToken perform)
    {
        if (TokenSpan.NextDefault(stream, perform.TokenIndex) is not { } name
            || !(name.Type == CobolLexer.INTEGERLIT || IsIdentifier(name) || ParserGrammarFacts.UserWordSpellings.Contains(name.Type)))
            return false;
        int open = 0;
        for (var token = TokenSpan.NextDefault(stream, name.TokenIndex); token is not null; token = TokenSpan.NextDefault(stream, token.TokenIndex))
        {
            if (token.Type == CobolLexer.LPAREN) open++;
            else if (token.Type == CobolLexer.RPAREN) open--;
            else if (open == 0 && token.Type is CobolLexer.OF or CobolLexer.IN) token = TokenSpan.NextDefault(stream, token.TokenIndex) ?? token;
            else if (open == 0) return token.Type != CobolLexer.TIMES;
        }
        return true;
    }

    // 14. Missing period at end of sentence — a GUESS, and the lowest-ranked one here, so it is suppressed
    // once a STRUCTURAL diagnosis has already named what the general format requires at this position
    // (a structural rank). Otherwise `GO TO DEPENDING ON X.` read "…at least one procedure-name is required. A
    // period may be missing at the end of the previous sentence." — the second sentence contradicting the
    // first. A word SPELLED like a scope terminator is exempt whether or not it is one: whoever
    // wrote END-INVOKE (no ISO word) or END-OF-PAGE at a sentence end meant to close something,
    // and a missing period is not what went wrong. Here the spelling is the evidence, so the text is the test.
    // ⛔ And a period must be able to let the SENTENCE that starts at the token follow
    // (OffendingPosition.APeriodLetsTheSentenceFollow): a period being expected
    // here is not that. `05 A(1)` expects one after A, and no period lets '(' follow; `WRITE R IGNORING LOCK.`
    // lets the word IGNORING follow a period (a paragraph-name may be spelled so), and no period lets the LOCK after
    // it follow it. A guess about punctuation is false when the written words are a phrase the statement before
    // them does not print; hint 0h names that.
    // ⛔ And the word before the token is no paragraph-name the user left a period off, when a >>COBOL-WORDS directive
    // made it a synonym of COPY or REPLACE: `CPY BOOK.` after EQUATE "COPY" WITH "CPY" is the user's
    // COPY statement, which ISO §2023:7.3.10.4 GR6 keeps out of the directive, and the sentence before it has its period.
    // The listener names the directive and the rule beside the error (CobolErrorListener.NoteDirectingStatementSynonym).
    // ⛔ At the entry-name slot the question is OffendingPosition.PeriodIsMissingBeforeTheEntrySlot, the one the slot itself
    // asks. The expected set above is predicate-blind, so it holds a word the name's predicate refused
    // (LookaheadPredicates.noHeaderWrittenHere: LOCAL-STORAGE before SECTION), and that word is the missing period's too.
    // ⛔ And at a token that begins its fixed-form line in area A the reference format answers what the expected set cannot
    // (OffendingPosition.PeriodIsMissingBeforeAnAreaAOpening): the parse refused it as an operand, so the
    // predicate-blind set holds it and is read as null above.
    private static void MissingPeriod(Fault fault, List<DiagnosticHint> hints)
    {
        var recognizer = fault.Recognizer;
        var at = fault.At;
        var token = fault.Token;
        var stream = fault.Stream;
        var expected = fault.Expected;
        if (!(token.Text is { } spelled && CobolKeywords.StartsWith(spelled, "END-"))
            && !(recognizer is CobolParserCoreBase { CobolWords.IsEmpty: false } directed
                 && TokenSpan.PreviousDefault(stream, token.TokenIndex) is { } previousWord
                 && directed.CobolWords.DirectingStatementSynonymOf(WrittenSource.Of(previousWord)) is not null)
            && (at.PeriodIsMissingBeforeTheEntrySlot || at.PeriodIsMissingBeforeAnAreaAOpening
                || expected?.Contains(CobolLexer.DOT) == true && at.APeriodLetsTheSentenceFollow()))
            hints.Add(new(Diagnostics.DiagnosticDescriptors.COBOL0307, HintRank.LastGuess));
    }

    // ⛔ NO "A DATA-NAME IS EXPECTED HERE" / "A LITERAL VALUE IS EXPECTED HERE" GUESS. Hints 15
    // (COBOL0308) and 16 (COBOL0309) named the kind a position admits in two shapes only, from the predicate-blind
    // expected set; 0i names it in every shape, from what the parse admits at the token.
    // 17. INDEXED with no index-name after it — a GUESS, suppressed by a structural diagnosis as 7 is. BY is an optional word
    // of the phrase (`[ INDEXED BY { index-name-1 } … ]`, BY not underlined: §1985:VI.5.8.2, §2023:13.18.38.2), so `INDEXED PX` is
    // the phrase; what the phrase lacks is index-name-1. The arm reads the word before the token: INDEXED, or BY after INDEXED.
    private static void MissingIndexedBy(Fault fault, List<DiagnosticHint> hints)
    {
        var token = fault.Token;
        var prev = fault.Prev;
        if (prev is null || IsIdentifier(token) || !IsInRule(fault.RuleStack, "dataDescriptionEntry")) return;
        bool afterIndexed = prev.Type == CobolLexer.INDEXED
            || prev.Type == CobolLexer.BY && TokenSpan.PreviousDefault(fault.Stream, prev.TokenIndex) is { Type: CobolLexer.INDEXED };
        if (afterIndexed)
            hints.Add(new(Diagnostics.DiagnosticDescriptors.COBOL0310, HintRank.Guess,
                [EditionInfo.Designated(EditionOf(fault.Recognizer).Cite("§1985:VI.5.8.2", "§2023:13.18.38.2", "§2002:13.16.36.1", "§2014:13.18.38.1"))]));
    }

    // 19. FILE CONTROL / SELECT context errors — a GUESS, suppressed by a structural diagnosis as 7 is.
    private static void FileControlKeyword(Fault fault, List<DiagnosticHint> hints)
    {
        var token = fault.Token;
        var ruleStack = fault.RuleStack;
        if (IsInRule(ruleStack, "fileControlParagraph") &&
            !IsIdentifier(token) && !IsLiteral(token) &&
            token.Type is not (CobolLexer.SELECT or CobolLexer.ASSIGN or CobolLexer.FILE_CONTROL))
            hints.Add(new(Diagnostics.DiagnosticDescriptors.COBOL0312, HintRank.Guess));
    }

    /// <summary>COBOL2072's sentence for the statement <paramref name="stmtName"/> whose required imperative-statement is
    /// empty (hint 0a, and 0b's WHEN group with no statement).</summary>
    private static string EmptyBlockMessage(string stmtName, EditionInfo edition)
        => $"The {stmtName} statement's general format shows an imperative-statement here that is not "
           + "bracketed, so at least one statement shall be specified: brackets are what license an "
           + $"omission ({EditionInfo.Designated(edition.BracketRule)}), and one alternative of a brace group shall be explicitly specified "
           + $"({EditionInfo.Designated(edition.BraceRule)}).";

    /// <summary>⛔ THE STATEMENT A SEPARATOR PERIOD ENDS: the innermost statement rule open around the parser, or, where the
    /// prediction that chooses among a verb's formats, or between a paragraph-name and a verb, failed before any statement rule was
    /// entered (<c>ACCEPT.</c>, <c>SEARCH.</c>, <c>DELETE.</c>: the dispatcher <c>statement</c>; <c>UNLOCK.</c>: the
    /// <c>paragraphDefinition</c> that would own it), the verb the parser stands at, when that verb is a reserved word of the compile
    /// edition (§2023:8.9) and so cannot be the paragraph-name this period would end (§2023:8.3.2.1 SR1: "Reserved words shall not be
    /// used as user-defined words"). A verb the edition does not reserve (<c>FREE.</c> at COBOL-85) is a legal paragraph-name, so that
    /// period ends a header and names no statement. Null where none is open.</summary>
    private static string? StatementOpenAtAPeriod(Parser recognizer)
    {
        if (recognizer.Context.RuleIndex is CobolParserCore.RULE_statement or CobolParserCore.RULE_paragraphDefinition
            && recognizer.CurrentToken is { Type: not CobolLexer.DOT } verb && ParserGrammarFacts.StatementOpeners.Contains(verb.Type)
            && ReservedWords.Find(verb.Text)?.IsReservedAt(EditionOf(recognizer).Year) == true)
            return verb.Text.ToUpperInvariant();
        return StatementNames.OpenAround(recognizer.Context);
    }

    // ── A reserved word or a literal at a closed general format's error production ──

    /// <summary>The closed general format whose error production stands where <paramref name="token"/> — a RESERVED
    /// word, or a literal the production does not open with (in the data division's form, one that begins with an
    /// unsigned integer: <c>01 X PIC X 1,5.</c>) — failed the parse, with the form of the
    /// production that stands there, or null.
    /// <para><b>A WORD the production does open with, where the prediction failed AT it.</b>
    /// <paramref name="predictionFailedAt"/> says an adaptive prediction found no viable alternative at
    /// <paramref name="token"/>, the decision's FIRST token (<see cref="IsPredictionFailedAt"/>). An IDENTIFIER the
    /// production could open with fails there only when a TEXT-PREDICATED clause of the same list was the decision's
    /// sole syntactic survivor and its predicate refused the word: ANTLR evaluates the predicates of an SLL accept
    /// state and throws NoViableAlt at the decision's start token when none holds. <c>OBJECT-COMPUTER. XYZ FOO IS
    /// 12.</c> is the shape: the run <c>FOO</c> cannot continue at the reserved IS, so only
    /// <c>{segmentLimitAhead()}? IDENTIFIER IS? integerLiteral</c> survives, and FOO is not SEGMENT-LIMIT. The word is
    /// then exactly what the production would have refused by name: no clause of the list opens with it. The
    /// after-period exclusion below does not apply to it: the decision's own lookahead already tried every path out of
    /// the list, its period included, and none took the tokens written.</para>
    /// <para><b>The position, from the ATN.</b> ANTLR's own full-context simulation (<see cref="ResimulationWalk"/>) re-runs
    /// the parser from its current ATN state and its real invocation stack over the tokens between the parser's current
    /// token and <paramref name="token"/> — the ones a failed adaptive prediction looked past (a decision that read k
    /// tokens before it failed reports the k-th, with the decision's first token still current). If a configuration
    /// at <paramref name="token"/> holds a call of the error production (either form) on its stack, the rule making
    /// that call is the closed format's alternative list
    /// (<see cref="ClosedFormats.OfRule"/>): an IDENTIFIER there would have been taken by the error production and
    /// refused by name, and a reserved word or a literal it cannot hold is the same residue. The integer that may be
    /// the next entry's level-number is the after-period exclusion below, met in the data division's lists (<c>01 X
    /// PIC X 05 Y …</c>), where the missing period stands; the integer that heads a comma decimal (<c>1,5</c>) is no
    /// level-number and is refused here, quoted whole.
    /// So is the list whose call of the production the PARSER is still inside, a frame of the parser's own stack
    /// (<c>SOURCE-COMPUTER. XYZ WIBBLE GLOBAL.</c>: the run WIBBLE ended at GLOBAL) — the innermost
    /// list of all, since the word continues that run.
    /// Where two lists are open at once (<c>SPECIAL-NAMES. GLOBAL.</c> could continue the paragraph's entries or start
    /// a configuration-section paragraph) the INNERMOST wins: the word is written inside it. Nothing is keyed on a
    /// word or a rule name, so a closed format added to the grammar inherits this. Semantic predicates are not
    /// evaluated (it names the format of a source that has already failed; it never decides a parse).</para>
    /// <para><b>A missing separator period is NOT this.</b> A clause list such a format writes ends at a separator
    /// period, and a word that could begin what FOLLOWS that period (<c>PROCEDURE DIVISION</c>, the next <c>SD</c>,
    /// <c>WORKING-STORAGE SECTION</c> after <c>01 X PIC X</c> with its period forgotten) is far likelier the start of
    /// the next construct than a stray clause — so the walk also collects, at each period edge it reaches in the
    /// parser's own context, the tokens that may come after the period, and a word among them is left to the
    /// missing-period guess (hint 14).</para></summary>
    internal static Residue? ClosedFormatResidue(Parser recognizer, OffendingPosition at, bool predictionFailedAt)
    {
        var atn = recognizer.Atn;
        var token = at.Token;
        bool refusedWord = predictionFailedAt && token.Type == CobolLexer.IDENTIFIER;
        if (!(refusedWord || CobolKeywordTokens.IsReservedWord(token) || IsLiteral(token)))
            return null;
        // ⛔ A RESERVED WORD WHERE THE ENTRY'S NAME IS DUE IS THE NAME THE SOURCE WROTE, NOT A CLAUSE IT DOES NOT PRINT:
        // `01 MOVE PIC X.` writes MOVE where §2023:13.16.3 SR4 puts the entry-name, so the fault is §2023:8.3.2.1
        // 1)'s (the reserved-word report, or the extension word's own hint) and "not a clause of the data description
        // entry" would send the reader to the wrong rule.
        if (!refusedWord && at.EntryNameIsDue && recognizer is CobolParserCoreBase parser && parser.EditionWords.ReservedAsAName(token)) return null;
        var stream = (ITokenStream)recognizer.InputStream;
        // The residue is named only where the parse gave up near the parser: a closed construct carried forward, or a
        // prediction that failed past the bound, is not the place a clause list stands (ResimulationWalk.MaxResimulatedTokens).
        if (at.CarriedForward || at.Lookahead > ResimulationWalk.MaxResimulatedTokens || at.Walk is not { } walk) return null;
        // ⛔ A WORD THE CLAUSE JUST WRITTEN COULD HAVE TAKEN IS THAT CLAUSE'S, NOT A FOREIGN ONE: in
        // `OCCURS 0 TO TIMES` the clause is complete at the 0 and the TO is a word OF it, so naming the TO "not a clause"
        // blames the wrong word; the missing integer-2 (ISO §2023:13.18.38.2) is the fault, and the carried report names it.
        if (at.ClosedConstructTakes()) return null;
        // ⛔ A FOREIGN RUN IS REFUSED WHATEVER ENDED IT: `01 B PIC 9 VALEU 5.` may be a missing period
        // before a level-number, but VALEU is no clause in that reading either, and ClosedFormatPass (which a unit with a
        // parse error never reaches) would name it. The missing period is then the report's second reading, the recovery's.
        if (at.LocaleClauseRun is not null) return null;   // a clause the paragraph prints, whose locale-name is the fault
        if (at.ResidueRun is { } run && ClosedFormats.Of(run.Parent?.GetType()) is { } runFormat && !at.RunIsTheHeadersName(run))
            return new Residue(runFormat, run.RuleIndex);
        // ⛔ AN ENTRY UNDER A FOREIGN PARAGRAPH HEADER IS THE HEADER'S FAULT: `SPECIAL-NAME.` then `DECIMAL-POINT IS COMMA.` — the
        // closed paragraph list (§2023:12.3.2) does not print SPECIAL-NAME, and DECIMAL-POINT is an entry of that paragraph, so the
        // header is named (OffendingPosition.ForeignParagraphRun), as ClosedFormatPass names it when no entry follows.
        if (at.ForeignParagraphRun is { } header && ClosedFormats.Of(header.Parent?.GetType()) is { } headerFormat)
            return new Residue(headerFormat, header.RuleIndex);
        // ⛔ A SECTION OR DIVISION HEADER WRITTEN WHERE A CLAUSE LIST STANDS IS A STRUCTURE FAULT, WHATEVER ITS FIRST WORD:
        // "'SECTION' is not a clause ... for 'MAIN'" reads the header's two words as a name and a clause.
        // A foreign run that BEGINS BEFORE the header's opening word is named above all the same: the header
        // merely ended it, refuses a run whatever ended it.
        if (at.WritesAHeader) return null;
        // ⛔ A HEADER'S OPENING WORD IS NO CLAUSE EITHER, BUT IT ENDS A RUN THE SAME WAY: in `01 W-A PIC X VALEU`
        // then `LINKAGE SECTION.` the run VALEU is named above whatever ended it; a header word that ends no run is the
        // generic diagnosis's (HeaderWords).
        if (ParserGrammarFacts.HeaderWords.Contains(token.Type)) return null;
        int k = at.Lookahead;
        var probe = walk.Probe();
        // A token that may begin what follows the period is the missing period's, unless it HEADS a longer literal: the
        // comma decimal `1,5` begins with INTEGERLIT, but it is one character-string (a comma that no space follows is
        // no separator, ISO §2023:8.3.5 SR2), never a level-number — the data division's run cannot hold it.
        // A word refused where its prediction failed is exempt (above).
        // A token that begins its fixed-form line in area A begins what follows the period whatever the walk collects: the
        // reference format says so (OffendingPosition.OpensAreaA).
        bool beginsWhatFollows = at.OpensAreaA
                                 || probe.AfterPeriod.Contains(token.Type)
                                    && TokenSpan.NumericLiteralWidth(stream, k) <= 1;
        return probe.Format is { } format && (refusedWord || !beginsWhatFollows)
            ? new Residue(format, probe.Production)
            : null;
    }

    /// <summary>The refusal of <paramref name="at"/> as a closed format's residue (the 0g hint, and a run's own report): the
    /// row's code and sentence, naming the foreign run's OPENING word where the token ends a run
    /// (<see cref="OffendingPosition.ResidueRunOpening"/>) and the token itself otherwise. A run's tail
    /// belongs to the refusal (<see cref="DiagnosticHint.LeavesNoTail"/> false), a lone residue has none.</summary>
    internal static DiagnosticHint ResidueRefusal(Parser recognizer, OffendingPosition at, ClosedFormat closedFormat)
    {
        var run = at.ResidueRunOpening ?? (at.ResidueRun is null ? at.ForeignParagraphRun?.GetChild(0) as ParserRuleContext : null);
        // ⛔ A RESERVED WORD WHERE COMPUTER-NAME-1 STANDS IS THE NAME WRITTEN AS SOMETHING THAT IS NONE:
        // `OBJECT-COMPUTER. GLOBAL.` and `SOURCE-COMPUTER. MERGE.` are refused here, before any error production can take the
        // word, so the parse layer asks the one reading of the slot and says what ClosedFormatPass says of a literal there
        // (COBOL7654), not that the word is a stray clause or paragraph.
        // A user word there is not asked: the paragraph's own computerName would have taken it, so the parse refused it for what
        // follows it (`OBJECT-COMPUTER. FOO IS 12.`, a clause shape with no clause word), which is the clause list's refusal.
        if (run is null && at.Token.Type != CobolLexer.IDENTIFIER
            && ClosedFormats.ComputerNameSlotAt(recognizer.Context, at.Token) is { } paragraph)
            return new(new Diagnostics.DiagnosticDescriptor(WiseOwl.Cobol.Editions.Diagnostics.DiagnosticCatalog.ComputerNameNotASystemName.Code, "{0}"), HintRank.Structural,
                [ClosedFormats.ComputerNameRefusal(WrittenResidueItem(recognizer, at.Token), paragraph, EditionOf(recognizer),
                    reserved: true) + "."], null, LeavesNoTail: true);
        return new(new Diagnostics.DiagnosticDescriptor(closedFormat.Diagnostic.Code, "{0}"), HintRank.Structural,   // the catalogue code, single-sourced as every twin's is
            [closedFormat.Refusal(run is not null ? WrittenSource.Of(run) : WrittenResidueItem(recognizer, at.Token), at.OwnerName(),
                EditionOf(recognizer)) + "."], run?.Start, LeavesNoTail: run is null);
    }

    /// <summary>A closed format's residue: the format whose list stands there, and the error production's form
    /// (<c>unrecognizedClause</c> or <c>unrecognizedDataClause</c>) that list calls.</summary>
    internal readonly record struct Residue(ClosedFormat Format, int Production);

    /// <summary>The residue item as written from <paramref name="token"/>: the token's own text, or the whole literal it
    /// heads when the literal spans more tokens (the comma decimals <c>1,5</c> and <c>,5</c>), so the parse layer's
    /// refusal quotes a literal whole, as <c>ClosedFormatPass</c> quotes a run's opening.</summary>
    private static string WrittenResidueItem(Parser recognizer, IToken token)
    {
        var stream = (ITokenStream)recognizer.InputStream;
        for (int k = 1; k <= ResimulationWalk.MaxResimulatedTokens; k++)
        {
            var at = stream.LT(k);
            if (at.TokenIndex > token.TokenIndex || at.Type == TokenConstants.EOF) break;
            if (at.TokenIndex != token.TokenIndex) continue;
            int width = TokenSpan.NumericLiteralWidth(stream, k);
            return width > 1 ? stream.GetText(at, stream.LT(k + width - 1)) : WrittenSource.Of(token);
        }
        return WrittenSource.Of(token);
    }

    // ── The GO TO general-format complement ──

    /// <summary>The §2023:14.9.17.2 message for a GO TO written in a shape NEITHER general format prints, or null.
    /// <para>Two parser states carry the two complement shapes, and each is read structurally:</para>
    /// <list type="bullet">
    ///   <item>The statement context is still on the rule-invocation stack — the parser committed to the
    ///         Format-2 alternative on seeing a LIST of procedure-names and then found no DEPENDING. The
    ///         half-built <c>GoToStatementContext</c> already holds the children matched so far, so the counts
    ///         handed to <see cref="GoToFormats.DiagnoseWrittenShape"/> are the ones actually written — no
    ///         re-scan of the token stream, and no second copy of the format rule.</item>
    ///   <item>The offending token IS <c>DEPENDING</c> immediately after <c>GO</c> or <c>GO TO</c> — the
    ///         target-less alternative matched and the statement ended, so the context has already been popped
    ///         and the shape has to be read off the stream. The <c>GO</c> anchor is what keeps this off an
    ///         OCCURS … DEPENDING ON, whose DEPENDING never follows a GO.</item>
    /// </list></summary>
    private static string? GoToComplementMessage(Parser recognizer, IToken token, ITokenStream stream)
    {
        var edition = EditionOf(recognizer);
        for (RuleContext? c = recognizer.Context; c is not null; c = c.Parent)
            if (c is CobolParserCore.GoToStatementContext g)
                return GoToFormats.DiagnoseWrittenShape(g.procedureName().Length, g.DEPENDING() is not null, edition);

        if (token.Type != CobolLexer.DEPENDING) return null;
        var prev = GetToken(stream, token.TokenIndex - 1);
        if (prev?.Type == CobolLexer.TO) prev = GetToken(stream, token.TokenIndex - 2);
        return prev?.Type == CobolLexer.GO ? GoToFormats.DiagnoseWrittenShape(0, hasDepending: true, edition) : null;
    }

    /// <summary>Whether the failure is at the empty parenthesis pair of an inline method invocation segment —
    /// <c>:: literal-1 ( )</c> (§2023:8.4.3.4.2), with <paramref name="token"/> its '(' or its ')'. The §2023:8.7.4 operator has
    /// no other role (§2023:8.3.5 SR7 makes '::' one lexical unit), so the four default-channel tokens are this format and
    /// nothing else. The '(' after literal-1 is the argument-list parenthesis FNARG_LPAREN (<c>CobolLexerBase.OnDefaultLParen</c>).</summary>
    private static bool IsEmptyInlineArgumentList(ITokenStream stream, IToken token)
    {
        var open = token.Type == CobolLexer.FNARG_LPAREN ? token
            : token.Type == CobolLexer.FNARG_RPAREN ? TokenSpan.PreviousDefault(stream, token.TokenIndex) : null;
        return open?.Type == CobolLexer.FNARG_LPAREN && TokenSpan.NextDefault(stream, open.TokenIndex)?.Type == CobolLexer.FNARG_RPAREN
            && IsInlineArgumentList(stream, open);
    }

    /// <summary>Whether the argument-list parenthesis <paramref name="open"/> is an inline method invocation's and not a function's: before it stands literal-1, a
    /// literal token or the constant-name word that spells one (§2023:13.10.3 SR2), or a concatenation of those (§2023:8.8.3), and before that the '::'.</summary>
    private static bool IsInlineArgumentList(ITokenStream stream, IToken open)
    {
        var name = TokenSpan.PreviousDefault(stream, open.TokenIndex);
        while (name is not null)
        {
            var before = TokenSpan.PreviousDefault(stream, name.TokenIndex);
            if (before?.Type != CobolLexer.AMPERSAND) return before?.Type == CobolLexer.COLONCOLON;
            name = TokenSpan.PreviousDefault(stream, before.TokenIndex);
        }
        return false;
    }

    // ── The CORRESPONDING formats' one receiving item ──

    /// <summary>The message for a receiver written after a COMPLETED CORRESPONDING statement, or null. MOVE Format 2,
    /// ADD Format 3 and SUBTRACT Format 3 each print exactly ONE receiving identifier (no ellipsis follows it), so a
    /// further identifier, or the comma that would introduce one, is no second receiver and the parse reports the
    /// sentence as ended. The statement is the one that ENDED immediately before the token (the SEARCH ALL walk of
    /// <see cref="SearchFormatShapeMessage"/>); where the word could instead begin the next sentence the message
    /// says so, because a paragraph-name after a missing period reads the same.</summary>
    private static string? CorrespondingReceiverMessage(Parser recognizer, IToken token, ITokenStream stream)
    {
        if (!(IsIdentifier(token) || token.Type == CobolLexer.COMMA)) return null;
        for (var c = recognizer.Context; c is not null; c = c.Parent as ParserRuleContext)
            for (var d = ParseTreeTail.LastWrittenRuleChild(c); d is not null; d = ParseTreeTail.LastWrittenRuleChild(d))
            {
                var (verb, joiner, y1985, later, y2002, y2014) = d switch
                {
                    CobolParserCore.MoveStatementContext m when m.CORRESPONDING() is not null || m.CORR() is not null
                        => ("MOVE", "TO", "§1985:VI.6.19.2", "§2023:14.9.25.2", "§2002:14.8.24.1", "§2014:14.9.24.1"),
                    CobolParserCore.AddStatementContext m when m.CORRESPONDING() is not null || m.CORR() is not null
                        => ("ADD", "TO", "§1985:VI.6.6.2", "§2023:14.9.2.2", "§2002:14.8.2.1", "§2014:14.9.2.1"),
                    CobolParserCore.SubtractStatementContext m when m.CORRESPONDING() is not null || m.CORR() is not null
                        => ("SUBTRACT", "FROM", "§1985:VI.6.26.2", "§2023:14.9.44.2", "§2002:14.8.40.1", "§2014:14.9.40.1"),
                    _ => (null, null, null, null, null, null),
                };
                if (verb is not null && d.Stop is { } stop && TokenSpan.NextDefault(stream, stop.TokenIndex)?.TokenIndex == token.TokenIndex)
                    return $"{verb} CORRESPONDING names exactly one receiving item: Format "
                        + (verb == "MOVE" ? "2" : "3") + $" is '{verb} {{ CORRESPONDING | CORR }} identifier {joiner} identifier' and no "
                        + "ellipsis follows the receiving identifier (" + CiteRuleAt(recognizer, y1985!, later!, y2002!, y2014!) + "), so "
                        + (token.Type == CobolLexer.COMMA ? "a comma and a further receiver are" : $"'{Truncate(token.Text ?? "", 40)}' is not")
                        + $" a second receiver; write one {verb} CORRESPONDING statement per receiving group. "
                        + "Where the word begins the next sentence, the period before it is missing.";
            }
        return null;
    }

    // ── The SEARCH general-format complement ──

    /// <summary>The §2023:14.9.37.2 message for a SEARCH written with a phrase neither general format prints, or null.
    /// Format 1 is <c>SEARCH identifier-1 [VARYING …] [AT END imperative-statement-1] {WHEN condition-1 {…}} …
    /// [END-SEARCH]</c>; Format 2 is <c>SEARCH ALL identifier-1 [AT END imperative-statement-1] WHEN … [AND …] …
    /// {…} [END-SEARCH]</c> (rendered from PDF page 750 / printed folio 720). Three complement shapes, each read
    /// from the parser state:
    /// <list type="bullet">
    ///   <item>A KEY phrase — the offending token is KEY and a SEARCH context with no WHEN phrase yet is on the stack:
    ///         the table operand is complete, and the failure is at the statement's next element (since the AT END
    ///         phrase became the shared <c>conditionalPhrases</c> rule, which matches empty, that is inside the first
    ///         WHEN clause the parse entered, kb/Work PB3830).</item>
    ///   <item>A NOT AT END phrase — a SEARCH context with no WHEN phrase yet is on the stack (the failure is in
    ///         the AT END region, possibly inside its last statement) and the tokens at the failure spell
    ///         <c>NOT [AT] END</c>.</item>
    ///   <item>A second Format-2 WHEN — the Format-2 statement has already COMPLETED (its one WHEN phrase
    ///         matched), so the SEARCH ALL context is the rightmost descendant of an enclosing context and ends
    ///         immediately before the offending WHEN.</item>
    /// </list></summary>
    private static string? SearchFormatShapeMessage(Parser recognizer, IToken token, ITokenStream stream, IntervalSet? expected)
    {
        string formats = " " + CiteRuleAt(recognizer, "§1985:VI.6.22.2", "§2023:14.9.37.2",
            y2002: "§2002:14.8.34.1", y2014: "§2014:14.9.34.1") + " prints two SEARCH formats and ";
        var ctx = recognizer.Context;
        if (token.Type == CobolLexer.KEY && NearestSearchBeforeWhen(ctx) is { } keyed)
            return (keyed is CobolParserCore.SearchAllStatementContext ? "SEARCH ALL" : "SEARCH")
                + " KEY:" + formats + "neither has a KEY phrase — the key of a SEARCH ALL is declared by the "
                + "ASCENDING/DESCENDING KEY phrase of identifier-1's OCCURS clause ("
                + EditionOf(recognizer).CiteByChain("§2023:14.9.37.3 SR7",
                    y2002: "§2002:14.8.34.2 SR5",
                    y2014: "§2014:14.9.34.2 SR5") + "), and the "
                + "Format-2 WHEN phrase names it. Remove the phrase.";

        bool notAtEnd = token.Type == CobolLexer.NOT ? IsAtEndAhead(stream, token.TokenIndex + 1)
            : token.Type is CobolLexer.AT or CobolLexer.END
              && TokenSpan.PreviousDefault(stream, token.TokenIndex)?.Type == CobolLexer.NOT
              && IsAtEndAhead(stream, token.TokenIndex);
        // "No WHEN phrase yet" is asked of the WHEN TOKEN, not of the clause context: single-token insertion
        // reports a missing WHEN from INSIDE the just-entered (Format-2) WHEN clause, whose context already exists.
        if (notAtEnd && NearestSearchBeforeWhen(ctx) is { } searching)
            return searching is CobolParserCore.SearchAllStatementContext
                ? "SEARCH ALL NOT AT END:" + formats + "each has an AT END phrase alone — there is no "
                  + "NOT AT END phrase. Test for a hit in the WHEN branch instead."
                : "SEARCH NOT AT END:" + formats + "each has an AT END phrase alone — there is no NOT "
                  + "AT END phrase. Test for a hit in a WHEN branch instead.";

        // A SEARCH that ends before any WHEN phrase: both formats print `WHEN` unbracketed, so the
        // sentence or the END-SEARCH arrives where only a WHEN phrase may follow. The expected set says a WHEN is what
        // is due, so a fault inside the AT END statement itself (`AT END MOVE 1 TO.`) is not claimed.
        if (token.Type is CobolLexer.END_SEARCH or CobolLexer.DOT && expected?.Contains(CobolLexer.WHEN) == true
            && NearestSearchBeforeWhen(ctx) is { } unfinished)
            return (unfinished is CobolParserCore.SearchAllStatementContext ? "SEARCH ALL" : "SEARCH")
                + " with no WHEN phrase:" + formats + "each requires at least one WHEN phrase after the table operand and "
                + "any AT END phrase, and "
                + (token.Type == CobolLexer.END_SEARCH ? "END-SEARCH" : "the sentence") + " ends the statement before one is written. "
                + "Add WHEN condition-1 followed by its imperative-statement or NEXT SENTENCE.";

        if (token.Type == CobolLexer.WHEN)
            for (var c = ctx; c is not null; c = c.Parent as ParserRuleContext)
                for (var d = ParseTreeTail.LastWrittenRuleChild(c); d is not null; d = ParseTreeTail.LastWrittenRuleChild(d))
                    if (d is CobolParserCore.SearchAllStatementContext sa && sa.Stop is { } stop
                        && TokenSpan.NextDefault(stream, stop.TokenIndex)?.TokenIndex == token.TokenIndex)
                        return "SEARCH ALL with a second WHEN phrase: Format 2 prints exactly ONE WHEN phrase — its "
                            + "ellipsis sits on the [ AND … ] bracket, not on the WHEN brace ("
                            + CiteRuleAt(recognizer, "§1985:VI.6.22.2, with §1985:IV.2.1.5", "§2023:14.9.37.2, with §2023:5.2.7",
                                y2002: "§2002:14.8.34.1, with §2002:5.1.6", y2014: "§2014:14.9.34.1, with §2014:5.2.6")
                            + "), so a further key condition is written as an AND phrase of the one WHEN.";
        return null;
    }

    /// <summary>The nearest SEARCH or SEARCH ALL context on the stack, when its first WHEN phrase has not been read yet
    /// (the failure is in the region before it: the table operand, VARYING, the AT END phrase); null when the nearest
    /// one is already in its WHEN phrases, or there is none.</summary>
    private static ParserRuleContext? NearestSearchBeforeWhen(RuleContext? ctx)
    {
        for (RuleContext? c = ctx; c is not null; c = c.Parent)
        {
            if (c is CobolParserCore.SearchStatementContext s1)
                return s1.searchWhenClause().Any(w => w.WHEN() is not null) ? null : s1;
            if (c is CobolParserCore.SearchAllStatementContext s2)
                return s2.searchAllWhenClause()?.WHEN() is not null ? null : s2;
        }
        return null;
    }

    // ── A suffix on a mnemonic-name ──

    /// <summary>The <see cref="MnemonicNameSlot"/> message for a subscript, reference modification or qualifier
    /// written on a mnemonic-name in a slot the grammar spells as a word, or null. Two shapes, each read from the
    /// parser state:
    /// <list type="bullet">
    ///   <item>ACCEPT … FROM and DISPLAY … UPON — the statement COMPLETED at the word, so the slot's context
    ///         (<c>acceptSource</c>'s word arm, <c>displayUpon</c>) is the rightmost descendant of an enclosing
    ///         context and ends immediately before the offending '(' / OF / IN.</item>
    ///   <item>SET Format 3 — no SET format admits the suffixed list, so the failure is inside the SET statement
    ///         itself; it is Format 3's when the receiving list that holds the suffix ends at <c>TO ON</c> or
    ///         <c>TO OFF</c>, which only Format 3 writes.</item>
    /// </list></summary>
    private static string? MnemonicSuffixMessage(Parser recognizer, IToken token, ITokenStream stream)
    {
        if (IsMnemonicSuffixStart(token.Type))
            for (var c = recognizer.Context; c is not null; c = c.Parent as ParserRuleContext)
                for (var d = ParseTreeTail.LastWrittenRuleChild(c); d is not null; d = ParseTreeTail.LastWrittenRuleChild(d))
                {
                    var (slot, format, word) = d switch
                    {
                        CobolParserCore.AcceptSourceContext a => ("ACCEPT … FROM", MnemonicNameSlot.SlotFormat.Accept, a.cobolWord()),
                        CobolParserCore.DisplayUponContext u => ("DISPLAY … UPON", MnemonicNameSlot.SlotFormat.Display, u.cobolWord()),
                        _ => (null, default, null),
                    };
                    if (word?.Stop is { } stop && TokenSpan.NextDefault(stream, stop.TokenIndex)?.TokenIndex == token.TokenIndex)
                        return MnemonicNameSlot.SuffixMessage(slot!, WrittenSource.Of(word), format,
                            (y1985, later, y2002, y2014) => CiteAt(recognizer, y1985, later, y2002, y2014));
                }

        for (RuleContext? c = recognizer.Context; c is not null; c = c.Parent)
            if (c is CobolParserCore.SetStatementContext set)
            {
                // SET word … <suffix> … TO {ON | OFF}: the first suffix names its word; the list must end at TO ON/OFF.
                IToken? suffixed = null;
                for (var t = TokenSpan.NextDefault(stream, set.Start.TokenIndex); t is not null; t = TokenSpan.NextDefault(stream, t.TokenIndex))
                {
                    if (t.Type is CobolLexer.DOT or TokenConstants.EOF) return null;
                    if (t.Type == CobolLexer.TO)
                        return suffixed is not null && TokenSpan.NextDefault(stream, t.TokenIndex)?.Type is CobolLexer.ON or CobolLexer.OFF
                            ? MnemonicNameSlot.SuffixMessage("SET … TO ON/OFF", WrittenSource.Of(suffixed), MnemonicNameSlot.SlotFormat.Set,
                                (y1985, later, y2002, y2014) => CiteAt(recognizer, y1985, later, y2002, y2014))
                            : null;
                    if (suffixed is null && IsMnemonicSuffixStart(t.Type))
                        suffixed = TokenSpan.PreviousDefault(stream, t.TokenIndex);
                }
                return null;
            }
        return null;
    }

    /// <summary>A token that opens a subscript or reference modification (any of the three '(' twins) or a
    /// qualifier (OF / IN) — the suffixes a <c>dataReference</c> admits and a mnemonic-name does not.</summary>
    private static bool IsMnemonicSuffixStart(int type) =>
        type is CobolLexer.LPAREN or CobolLexer.FNARG_LPAREN or CobolLexer.REF_LPAREN or CobolLexer.OF or CobolLexer.IN;

    /// <summary>True when the default-channel tokens from <paramref name="index"/> spell <c>[AT] END</c>.</summary>
    private static bool IsAtEndAhead(ITokenStream stream, int index)
    {
        var t = TokenSpan.NextDefault(stream, index - 1);   // the token at index, or the first default-channel one after it
        if (t?.Type == CobolLexer.AT) t = TokenSpan.NextDefault(stream, t.TokenIndex);
        return t?.Type == CobolLexer.END;
    }


    // ── Where a WHEN OTHER phrase stands ──

    /// <summary>Where a WHEN OTHER phrase stands in the construct around the parser.</summary>
    private enum PhrasePlacement
    {
        /// <summary>No open construct takes a WHEN OTHER phrase.</summary>
        None,

        /// <summary>After a WHEN group and before any WHEN OTHER: the place the general format gives it.</summary>
        InPlace,

        /// <summary>A second one, or one before every WHEN group (ISO §2023:14.9.13.2, §2023:14.9.28.2 Format 3, with §2023:5.2.7).</summary>
        Misplaced,

        /// <summary>In a construct a failed prediction looked through, which the parse tree does not hold.</summary>
        Unread,
    }

    /// <summary>⛔ WHERE THE WHEN OTHER PHRASE WHOSE WHEN IS <paramref name="when"/> STANDS, READ FROM THE CONSTRUCT
    /// AROUND THE PARSER. The general formats print <c>[ WHEN OTHER imperative-statement ]</c> once,
    /// after the repeated WHEN group (EVALUATE, §2023:14.9.13.2; PERFORM Format 3, §2023:14.9.28.2), so the phrase is out of place
    /// exactly where its construct already holds one (the parse stands inside it, or it is a child of the construct)
    /// or holds no WHEN group before it. The construct is the innermost rule around the parser that calls a WHEN OTHER
    /// rule, or is one; the rules are read from the ATN (<see cref="WhenOtherRules"/>), so a format that gains the
    /// phrase is covered. A hint that called the program's only WHEN OTHER a repeat (<c>WHEN A = 2 DISPLAY WHEN
    /// OTHER …</c>: the DISPLAY's operand is missing) asked only what follows the OTHER.</summary>
    /// <param name="owner">The construct the phrase stands in: the statement rule that calls the WHEN OTHER rule.</param>
    private static PhrasePlacement WhenOtherPlacement(Parser recognizer, IToken? when, out ParserRuleContext? owner)
    {
        owner = null;
        if (when is null) return PhrasePlacement.None;
        var (phrases, callers) = ParserGrammarFacts.WhenOtherRules;
        // A prediction that failed ahead of the parser looked through tokens no rule context holds yet: where they begin
        // a construct that takes the phrase, the phrase stands in THAT construct, which the parse tree cannot show.
        var stream = (ITokenStream)recognizer.InputStream;
        for (int i = stream.LT(1).TokenIndex; i < when.TokenIndex; i++)
            if (ParserGrammarFacts.WhenOtherOwnerOpeners.Contains(stream.Get(i).Type)) return PhrasePlacement.Unread;
        for (var c = recognizer.Context; c is not null; c = c.Parent as ParserRuleContext)
        {
            if (phrases.Contains(c.RuleIndex) && c.Start.TokenIndex < when.TokenIndex) return PhrasePlacement.Misplaced;
            if (!callers.Contains(c.RuleIndex)) continue;
            owner = c;
            bool holdsAGroup = false;
            foreach (var child in c.children?.OfType<ParserRuleContext>() ?? [])
            {
                if (child.Start is not { } start || start.TokenIndex >= when.TokenIndex) continue;
                if (phrases.Contains(child.RuleIndex)) return PhrasePlacement.Misplaced;
                holdsAGroup |= start.Type == CobolLexer.WHEN;
            }
            return holdsAGroup ? PhrasePlacement.InPlace : PhrasePlacement.Misplaced;
        }
        return PhrasePlacement.None;
    }

    /// <summary>Does the statement block the parse stands in, within <paramref name="construct"/>, hold no statement yet
    /// (<c>WHEN 1</c> before its imperative-statement)?</summary>
    private static bool HoldsNoStatementYet(ParserRuleContext? context, ParserRuleContext? construct)
    {
        for (var c = context; c is not null && c != construct; c = c.Parent as ParserRuleContext)
            if (c.RuleIndex == CobolParserCore.RULE_statementBlock) return c.ChildCount == 0;
        return true;
    }

    private static bool IsInTheProcedureDivision(ParserRuleContext? context)
    {
        for (var c = context; c is not null; c = c.Parent as ParserRuleContext)
            if (c.RuleIndex == CobolParserCore.RULE_procedureDivision) return true;
        return false;
    }

    /// <summary>The words of the edition in force, <see cref="EditionInfo.Cite"/>'s choice (kb/Work PB4950, PB7495): every edition's
    /// arm is required, so a syntax diagnostic cites the rule of the edition the program is compiled under.</summary>
    private static string CiteAt(Parser recognizer, string y1985, string later, string? y2002, string? y2014) =>
        EditionOf(recognizer).Cite(y1985, later, y2002, y2014);

    /// <summary><see cref="CiteAt"/> as a message prints it, the standard named by <c>EditionInfo.Designated</c>.</summary>
    private static string CiteRuleAt(Parser recognizer, string y1985, string later, string? y2002, string? y2014) =>
        EditionOf(recognizer).CiteRule(y1985, later, y2002, y2014);

    /// <summary>⛔ THE ONE EDITION READ OF THE ERROR STRATEGY (kb/Work PB4950): the edition the parse is diagnosed for,
    /// through <see cref="CobolParserCoreBase.Edition"/>. This strategy is installed only on a COBOL parser, so a recognizer
    /// that is not one is an internal error, never a silent later-edition default.</summary>
    private static EditionInfo EditionOf(Parser recognizer) => recognizer is CobolParserCoreBase parser
        ? parser.Edition
        : throw new InvalidOperationException(
            $"CobolErrorStrategy diagnosed a {recognizer.GetType().Name}, which is no COBOL parser and has no edition to cite");

    /// <summary>The COBOL2418 message when the parser failed ON one spelling of a figurative family at a
    /// position whose general format names a DIFFERENT spelling of that family as its keyword; null otherwise.
    /// A position that admits the figurative constant admits every spelling, so the test cannot fire there.</summary>
    private static string? FigurativeSpellingMessage(Parser recognizer, IToken token, OffendingPosition at)
    {
        if (SignConditionSpellingMessage(recognizer, token) is { } signMsg) return signMsg;
        var family = ParserGrammarFacts.FigurativeFamilies.FirstOrDefault(f => f.Contains(token.Type));
        if (family is null) return null;
        var expected = at.Expected();
        if (expected is null || expected.Contains(token.Type)) return null;
        var wanted = family.ToIntegerList().Where(expected.Contains).ToList();
        if (wanted.Count == 0) return null;
        string Spell(int t) => recognizer.Vocabulary.GetLiteralName(t)?.Trim('\'') ?? recognizer.Vocabulary.GetDisplayName(t);
        string required = string.Join(" or ", wanted.Select(Spell));
        return $"The general format requires the keyword {required} here, and {WrittenSource.Of(token).ToUpperInvariant()} is a "
            + CiteAt(recognizer,
                "different reserved word (§1985:IV.4.2.2.2.3): the singular and plural forms of a figurative constant are "
                + "interchangeable only where the figurative constant itself is written, and a keyword underlined in a general "
                + "format is required as printed (§1985:IV.2.1.2).",
                "different reserved word (ISO §2023:8.9): the spellings of a figurative constant are interchangeable only "
                + "where the figurative constant itself is written (ISO §2023:8.3.3.6.2), and a keyword underlined in a "
                + "general format is required as printed (ISO §2023:5.2.2).",
                y2002: "different reserved word (ISO §2002:8.9): the spellings of a figurative constant are interchangeable only "
                + "where the figurative constant itself is written (ISO §2002:8.3.1.2.5.1), and a keyword underlined in a "
                + "general format is required as printed (ISO §2002:5.1.1).",
                y2014: "different reserved word (ISO §2014:8.9): the spellings of a figurative constant are interchangeable only "
                + "where the figurative constant itself is written (ISO §2014:8.3.1.2.5.1), and a keyword underlined in a "
                + "general format is required as printed (ISO §2014:5.2.1).");
    }

    /// <summary>The one keyword position the expected-set test above cannot see: the SIGN CONDITION
    /// (§2023:8.8.4.7.2, <c>operand IS [NOT] { POSITIVE | NEGATIVE | ZERO }</c>). When no comparisonExpression
    /// alternative survives <c>W IS ZEROS</c>, ANTLR's prediction falls back to the alternative that FINISHED the
    /// decision rule — the bare operand — so the failure is reported one token EARLY, at the IS / NOT that the
    /// enclosing statement cannot continue with (<c>W IS ZEROS</c>), or as a no-viable-alternative AT the word
    /// with a decision-state expected set that names no ZERO (<c>W IS NOT ZEROES</c>). Both are recognized here:
    /// a run of IS / NOT that the offending token starts, or ends just before it, meets a ZERO-family spelling
    /// that is not the one the sign condition's format prints (the family read from the ATN).</summary>
    private static string? SignConditionSpellingMessage(Parser recognizer, IToken token)
    {
        // A condition is written only in the procedure division (and its declaratives); an IS / NOT before a
        // figurative spelling elsewhere (VALUE IS ZEROS) is a figurative position, never a sign condition.
        if (!recognizer.GetRuleInvocationStack().Contains("procedureDivision")) return null;
        var stream = (ITokenStream)recognizer.InputStream;
        var zeroFamily = ParserGrammarFacts.FigurativeFamilies[0];
        IToken? next = token;
        if (token.Type is CobolLexer.IS or CobolLexer.NOT)
        {
            do next = TokenSpan.NextDefault(stream, next.TokenIndex) is { Type: not TokenConstants.EOF } word ? word : null;
            while (next is not null && next.Type is CobolLexer.IS or CobolLexer.NOT);
        }
        else
        {
            if (TokenSpan.PreviousDefault(stream, token.TokenIndex) is not { Type: CobolLexer.IS or CobolLexer.NOT }) return null;
        }
        if (next is null || next.Type == CobolLexer.ZERO || !zeroFamily.Contains(next.Type)) return null;
        return $"The sign condition's general format requires the keyword ZERO here, and "
            + $"{WrittenSource.Of(next).ToUpperInvariant()} is a different reserved word "
            + CiteAt(recognizer,
                "(§1985:IV.4.2.2.2.3): its format is 'IS [NOT] { POSITIVE | NEGATIVE | ZERO }' (§1985:VI.6.3.1.5), and the "
                + "singular and plural forms of a figurative constant are interchangeable only where the figurative constant itself is written.",
                "(ISO §2023:8.9): its format is 'IS [NOT] { POSITIVE | NEGATIVE | ZERO }' (ISO §2023:8.8.4.7.2), and the spellings of a "
                + "figurative constant are interchangeable only where the figurative constant itself is written (ISO §2023:8.3.3.6.2).",
                y2002: "(ISO §2002:8.9): its format is 'IS [NOT] { POSITIVE | NEGATIVE | ZERO }' (ISO §2002:8.8.4.1.6.1), and the spellings of a "
                + "figurative constant are interchangeable only where the figurative constant itself is written (ISO §2002:8.3.1.2.5.1).",
                y2014: "(ISO §2014:8.9): its format is 'IS [NOT] { POSITIVE | NEGATIVE | ZERO }' (ISO §2014:8.8.4.1.6.1), and the spellings of a "
                + "figurative constant are interchangeable only where the figurative constant itself is written (ISO §2014:8.3.1.2.5.1).")
            + " To compare against the figurative constant, write a relation condition: '= ZEROS'.";
    }



    // ── Helpers ──

    private static IToken? GetToken(ITokenStream stream, int index)
        => index >= 0 && index < stream.Size ? stream.Get(index) : null;

    private static bool IsIdentifier(IToken token)
        => token.Type == CobolLexer.IDENTIFIER;

    /// <summary>A token that is a whole literal by itself: a <c>residueLiteral</c> token or the unsigned integer, which
    /// together are every single-token alternative of <c>nonNumericLiteral</c> and <c>numericLiteralCore</c>
    /// (ClosedFormatDriftTests holds the equality). Read from the ATN once. It is not STRINGLIT, INTEGERLIT and
    /// DECIMALLIT alone, which would make a national, boolean, hexadecimal or floating-point literal "no literal" to every hint
    /// below.</summary>
    internal static bool IsLiteral(IToken token) => ParserGrammarFacts.WholeLiterals.Contains(token.Type);

    private static bool IsInRule(string[]? ruleStack, string ruleName)
        => ruleStack?.Any(r => CobolNames.Same(r, ruleName)) == true;

    private static string Truncate(string? text, int max)
    {
        if (text == null) return "<EOF>";
        return text.Length <= max ? text : text[..max] + "...";
    }

    // ── The explicit scope terminators: ParserGrammarFacts.ScopeTerminators ──

    /// <summary>The explicit scope terminator (ISO §2023:14.5.3.2) a token TYPE is when no open statement owns it: keyed on
    /// the type and on the statement rules the ATN says can match it, never on the word's spelling, so
    /// END-SEARCH closes both SEARCH rules and a word that closes no statement (END-OF-PAGE, a user word spelled END-…)
    /// is no terminator at all. Null where the type is no terminator, an open rule (<paramref name="openRules"/>, the
    /// position's <see cref="OffendingPosition.OpenRules"/>) owns it, or the open rules are unknown. The one question
    /// hint 13 (COBOL0306) and the §2023:8.9 decision (<c>CobolErrorStrategy.ReservedWordUse</c>) ask.</summary>
    internal static ScopeTerminatorInfo? UnownedScopeTerminator(int tokenType, string[]? openRules)
        => ParserGrammarFacts.ScopeTerminator(tokenType) is { } terminator && openRules is not null
           && !openRules.Any(terminator.Statements.Contains)
            ? terminator
            : null;
}
