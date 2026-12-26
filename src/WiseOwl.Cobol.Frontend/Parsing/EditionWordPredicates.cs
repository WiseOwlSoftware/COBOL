// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Atn;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>⛔ THE PREDICATES THAT READ THE COMPILE EDITION, AS ONE SET (<c>DESIGN-architecture-review.md</c> §8.4): whether a word is
/// reserved, free or a keyword at the edition, what a syntax diagnostic says of such a word, and whether the edition has a format. The
/// other predicate types ask here. A predicate type of the parser (<see cref="CobolParserCoreBase.EditionWords"/>); the grammar's
/// predicate and declaration actions call it.</summary>
internal sealed class EditionWordPredicates(CobolParserCoreBase parser)
{
    private ITokenStream TokenStream => parser.TokenStream;

    /// <summary>Whether the targeted edition has the locale formats of the SET statement, so that LOCALE and USER-DEFAULT are the words of
    /// one and not two receivers (<see cref="LocalePredicates.setLocaleAhead"/>).</summary>
    internal bool editionHasSetLocale() => ConstructRegistry.IsAvailable(parser.Edition, Constructs.SetLocale2002);

    /// <summary>A new pass reports its own words.</summary>
    internal void Reset()
    {
        _freeGatedDeclarations = null;
        _reservedProcedureReferences = null;
        _reservedProcedures = null;
    }

    /// <summary>Whether the targeted edition has the RETRY phrase, so an ambiguous <c>RETRY name</c> of an OPEN statement is the phrase
    /// and not two file names (<see cref="LookaheadPredicates.retryPhraseAhead"/>).</summary>
    internal bool editionHasRetryPhrase() => ConstructRegistry.IsAvailable(parser.Edition, Constructs.RetryPhrase2002);

    /// <summary>Whether the targeted edition has the exception-checking PERFORM, so a bare <c>PERFORM LOCATION</c> is its LOCATION phrase
    /// and not a PERFORM of a procedure of that name.</summary>
    internal bool editionHasExceptionCheckingPerform() => ConstructRegistry.IsAvailable(parser.Edition, Constructs.PerformExceptionChecking2023);

    /// <summary>True when the next token opens the ACCEPT-format-3 / DISPLAY-format-2 POSITIONING PHRASE (ISO
    /// §2023:14.9.1.2 / §2023:14.9.11.2: <c>[AT {|[LINE NUMBER …] [{COLUMN|COL} NUMBER …]|}]</c>) — the guard that stops
    /// the DISPLAY operand loop from swallowing it.
    /// <para>⛔ WHY THIS IS SAFE RATHER THAN A HEURISTIC. AT, LINE and COLUMN are §2023:8.9 reserved words at EVERY
    /// edition, so none of them can be a user-defined word and none can legally begin a DISPLAY operand; the
    /// plural/abbreviated spellings COL, COLS and COLUMNS are reserved only from 2002, so they are tested
    /// through <see cref="reservedHere"/> and stay ordinary user words at COBOL-85 (where <c>DISPLAY COLS</c> is
    /// legal and must keep binding as a one-operand device DISPLAY). Without this, `DISPLAY SG COLUMN 5` bound
    /// as a three-operand device DISPLAY while `DISPLAY SG COLUMN NUMBER 5` was a parse error — one construct,
    /// two non-diagnoses.</para></summary>
    internal bool screenPositionAhead()
    {
        var t = TokenStream.LT(1);
        if (t is null) return false;
        return t.Type switch
        {
            CobolLexer.AT or CobolLexer.LINE or CobolLexer.COLUMN => true,
            CobolLexer.COL or CobolLexer.COLS or CobolLexer.COLUMNS => reservedHere(t.Text),
            _ => false,
        };
    }

    /// <summary>True when <paramref name="keyword"/> is a §2023:8.9 reserved word at the compile edition — the
    /// cobolWord exclusion predicate: a word the edition reserves cannot be a user-defined
    /// word, so the alternative that would absorb it into an operand list must not match.
    /// <para>⛔ <paramref name="keyword"/> IS THE WORD OF A KEYWORD TOKEN, so the directive has already been applied to it
    /// and it is NOT resolved again (the once-only rule of <see cref="CobolWordsRewriter.CanonicalWordOf"/>).
    /// The lexer's retype (<see cref="CobolWordsRewriter.Plan"/>) turns a de-reserved word (§2023:7.3.10.4 GR3, GR4) into an
    /// <c>IDENTIFIER</c>, which no caller asks about as a keyword, and a synonym (EQUATE literal-2, SUBSTITUTE literal-5; GR2,
    /// GR4) into its original's token spelled as the original, so the word here is the original the synonym stands for and
    /// is reserved exactly where that original is. Resolving it through the map again read a SUBSTITUTE'd original (literal-4,
    /// which GR4 makes a user-defined word) as "no keyword", so its synonym was neither a reserved word nor the facility it
    /// stands for (<c>CMT.</c> after <c>SUBSTITUTE "COMMIT" BY "CMT"</c> was a paragraph, <c>CRTX STATUS IS</c> after
    /// <c>SUBSTITUTE "CRT" BY "CRTX"</c> no SPECIAL-NAMES clause).</para></summary>
    internal bool reservedHere(string keyword)
        => ReservedWords.Find(CobolKeywords.Spelling(keyword))?.IsReservedAt(parser.Edition.Year) ?? false;

    /// <summary>Is <paramref name="token"/> a word §2023:8.9 reserves at this edition, whether the lexer has a token for it (FREE) or not
    /// (LOCALE)? Diagnosis only; never called while parsing.</summary>
    internal bool IsReserved(IToken token)
        => CobolWordsRewriter.CanonicalWordOf(token, parser.CobolWords) is { } word
           && ReservedWords.Find(word)?.IsReservedAt(parser.Edition.Year) == true;

    /// <summary>⛔ WHETHER A GENERAL FORMAT OF THIS EDITION CAN PRINT <paramref name="keyword"/> — what a syntax
    /// diagnostic may name as EXPECTED (<c>AdmittedKinds</c>). The parse is the superset of the four
    /// editions, so its expected set holds words the compile edition does not have (B-SHIFT-L at COBOL-2014, PROTOTYPE
    /// and the ROUNDED MODE words at COBOL-85); ISO §2023:8.9 has not reserved them there, §2023:8.10 has not listed them, and
    /// §2023:8.3.2.1 makes them user-defined words. A word is refused only when a table proves a LATER edition introduced it
    /// (<see cref="ReservedWords.AdmitsAsKeyword"/>: the §2023:8.9 flags, or the §2023:8.10 row's introduction edition); a word a
    /// format spells where §2023:8.9 leaves it free (<see cref="CobolLexerWordSet.IsKeywordWhereFree"/>: METHOD in COBOL-2023's END METHOD marker)
    /// is printed whatever the table says.
    /// Through the &gt;&gt;COBOL-WORDS resolution as <see cref="reservedHere"/> is: a de-reserved word is no keyword.
    /// Diagnosis only (<c>CobolErrorStrategy</c>); never called while parsing.</summary>
    internal bool PrintsKeyword(string keyword)
        => parser.Words.Canonical(keyword) is { } w
           && (ReservedWords.AdmitsAsKeyword(w, parser.Edition.Year) || CobolLexerWordSet.IsKeywordWhereFree(w));

    /// <summary>⛔ WHETHER THIS EDITION HAS A USER-DEFINED WORD TO PRINT WHERE A FORMAT SPECIFIES A LITERAL.
    /// The word there is a constant-name: ISO §2023:13.10.3 SR2, "Except in a compiler directive, constant-name-1 may be used
    /// anywhere that a format specifies a literal of the class and category of constant-name-1". The parse writes such a
    /// position as a literal-or-word rule (<c>integerOperand</c>, <c>valueTableSubscript</c>) at every edition, but the
    /// constant entry that declares a constant-name is COBOL-2002's (constant-entry-2002), so a COBOL-85 format has no
    /// user-defined word there and a syntax diagnostic may not name one as expected. Diagnosis only
    /// (<c>CobolErrorStrategy</c>); never called while parsing.</summary>
    internal bool PrintsConstantName => ConstructRegistry.IsAvailable(parser.Edition, Constructs.ConstantEntry2002);

    /// <summary>⛔ THE RESERVATION GATE ON THE USER-DEFINED-WORD SLOT — true when this compile
    /// ADMITS <paramref name="keyword"/> to <c>cobolWord</c>. The generated <c>cobolWord</c> alternatives carry
    /// <c>{userWordHere("W")}?</c> and their <c>reservedGatedWord</c> twins the exact inverse, for every name-slot
    /// word ISO §2023:8.9 reserves at some edition (§2023:8.3.2.1 SR1: "Reserved words shall not be used as user-defined
    /// words or system-names").
    /// <para>It is <see cref="reservedHere"/> plus ONE thing: the MIGRATION MODE, and the whole decision lives in
    /// <see cref="ReservedWordSet.AdmitsAsUserWord"/> — the assembly that owns §2023:8.9 — so this gate and the funnel
    /// that reports COBOL0901 can never disagree about which occurrences are names. <c>--permissive</c>
    /// "accepts constructs the targeted edition REMOVED, warning instead of rejecting", and a word the edition
    /// ADDED to §2023:8.9 is precisely such a removal: the funnel computes <c>ConstructAvailability.Removed</c> for it,
    /// <see cref="EditionSeverityPolicy"/> downgrades the COBOL0901 to a warning, and this compile must keep
    /// PARSING the word as a user-defined word or the whole class becomes a parse error that no severity policy
    /// can downgrade.</para>
    /// <para>⛔ BUT THE EXEMPTION IS NOT A BLANKET <c>Edition.Permissive ||</c>. A word §2023:8.9
    /// reserves at this edition AND at every older edition this compiler targets — COLUMN and DESTINATION are
    /// reserved at all four — was never a user-defined word anywhere, so migration mode has NO pre-removal
    /// reading to restore; its verdict is <c>NotYetIntroduced</c>, an error on both axes. Admitting it here let
    /// every greedy operand list absorb it: <c>03 VALUE "DETAIL LINE " COLUMN 20 PIC X(12).</c> (NIST RW104A card
    /// 024500, legal because §2023:13.15.3 SR2 says "All other clauses may be written in any order") parsed COLUMN and
    /// 20 as VALUE operands, dropped the §2023:13.18.14 COLUMN clause, and printed the field in the wrong place with
    /// no diagnostic at all.</para>
    /// <para>A SEPARATE predicate from <see cref="reservedHere"/> rather than a permissive clause inside it:
    /// <see cref="facilityWord"/> and the SPECIAL-NAMES CRT/CURSOR clause guards ask the OTHER question — "is this
    /// token the reserved keyword here" — and must keep recognizing their clauses under <c>--permissive</c>.</para></summary>
    private bool userWordHere(string keyword)
        // ReservedWordSet.Default, not a composed overlay, and the word is NOT resolved through the map: it is the word of a
        // keyword TOKEN, which the lexer's retype has ALREADY resolved against this compilation group's >>COBOL-WORDS
        // directive (a de-reserved word is an IDENTIFIER and never gets here; a synonym carries its original's spelling),
        // exactly as reservedHere reads it, so composing the overlay twice would double-count it. A SUBSTITUTE synonym of a
        // word §2023:8.9 reserves here is therefore reserved here, not a user-defined word (§2023:7.3.10.4 GR4, §2023:8.3.2.1 SR1).
        => ReservedWordSet.Default.AdmitsAsUserWord(CobolKeywords.Spelling(keyword), parser.Edition);

    /// <summary>The reservation-gated words this parse matched in a user-defined-word slot (the generated
    /// <c>reservedGatedWord</c> rule's action, <see cref="gatedDeclaration"/>) that this compile ADMITS as user-defined
    /// words (<see cref="userWordHere"/>) — the input of the token-level §2023:8.9 gate, <see cref="ReservationGateRewriter"/>.
    /// Upper-case, canonical spelling. Cleared by <see cref="CobolParserCoreBase.Reset"/>, so each parse pass reports its own.</summary>
    internal IReadOnlyCollection<string> FreeGatedDeclarations => (IReadOnlyCollection<string>?)_freeGatedDeclarations ?? [];

    private HashSet<string>? _freeGatedDeclarations;

    /// <summary>The <c>reservedGatedWord</c> action: <paramref name="word"/> was read as a USER-DEFINED WORD — every use
    /// of that rule is a user-defined-word slot (CobolWordGate.CheckReservedGatedWord relies on the same fact):
    /// a definition slot, or <c>procedureName</c>, whose REFERENCES match the word only where the full-context parse
    /// found no keyword reading of it that parses — the evidence <see cref="NoteGatedOffender"/> takes from a syntax
    /// error, or the computer-name, a system-name slot that offers the rule only where the word is free
    /// (<see cref="gatedWordFreeHere"/>), and a free word is retyped there for the same reason. Recorded only
    /// when §2023:8.9 leaves it free here; where §2023:8.9 reserves it the match stands and the funnel answers COBOL0901.
    /// Actions never run during prediction.</summary>
    internal void gatedDeclaration(IToken? word)
    {
        FreeGatedWord(word);
        if (ReservedGatedWord(word) is not { } reserved || parser.Context.Parent is not { RuleIndex: CobolParserCore.RULE_procedureName } name) return;
        if (name.Parent is { RuleIndex: CobolParserCore.RULE_paragraphName or CobolParserCore.RULE_sectionName })
            (_reservedProcedures ??= new(StringComparer.Ordinal)).Add(reserved);
        else
            (_reservedProcedureReferences ??= []).Add((word!, reserved));
    }

    /// <summary>The words this pass read as a procedure-name in a reference, that §2023:8.9 reserves at this edition (whatever
    /// <c>--permissive</c> admits), and that the program gives to no paragraph or section: what <see cref="InlinePerformReading"/>
    /// asks about. Cleared by <see cref="CobolParserCoreBase.Reset"/>.</summary>
    internal IEnumerable<IToken> ReservedWordsReferredToAsProcedures =>
        _reservedProcedureReferences?.Where(r => _reservedProcedures?.Contains(r.Reserved) != true).Select(r => r.Word) ?? [];

    private List<(IToken Word, string Reserved)>? _reservedProcedureReferences;
    private HashSet<string>? _reservedProcedures;

    private void FreeGatedWord(IToken? word)
    {
        if (word?.Text is not { Length: > 0 } t || !userWordHere(t)) return;
        (_freeGatedDeclarations ??= new(StringComparer.Ordinal)).Add(CobolNames.UpperFold(t));
    }

    /// <summary>The token-level gate's SECOND witness: a syntax error whose offending token is a
    /// reservation-gated word §2023:8.9 leaves free here. The keyword reading failed to parse, and the only other reading
    /// ISO gives the word at this edition is a user-defined word — so it is retyped exactly as a declared one is.
    /// This is what reaches a name the program introduces in a slot that does not offer <c>reservedGatedWord</c>
    /// (a SPECIAL-NAMES class-name, an index-name, …) and every reference to it. Called by the syntax-error
    /// listener of the authoritative pass.</summary>
    internal void NoteGatedOffender(IToken? offending)
    {
        if (offending is not null && CobolLexerWordSet.IsReservationGated(offending.Type)) FreeGatedWord(offending);
    }

    /// <summary>⛔ A FREE GATED WORD IS A COMPUTER-NAME — the predicate on <c>computerName</c>'s
    /// <c>reservedGatedWord</c> arm. A computer-name is a system-name (§1985:VI.4.4.3 SR1), and §2023:8.3.2.1 SR1 bars only a
    /// reserved word from it, so a reservation-gated word §2023:8.9 leaves free at the targeted edition (CLASS-ID at COBOL-85)
    /// is the name; one it reserves (<see cref="ReservedGatedWord"/>, migration-blind) is not, and the optional slot is skipped
    /// for the construct the word heads (<c>OBJECT-COMPUTER.</c> then <c>REPOSITORY.</c> at 2023). Read-only, so safe in
    /// prediction.</summary>
    internal bool gatedWordFreeHere() => ReservedGatedWord(TokenStream.LT(1)) is null;

    /// <summary>The canonical upper-case word of <paramref name="token"/> when it is a KEYWORD token §2023:8.9 reserves at this
    /// edition (gated or not), else null. What the token denotes under the group's directives is
    /// <see cref="CobolWordsRewriter.CanonicalWordOf"/>, THE ONE PLACE that knows the lexer already resolved a non-IDENTIFIER
    /// token: a synonym of a word the lexer has a token for carries its original's text, and resolving that text AGAIN reads a
    /// SUBSTITUTEd original as withdrawn.</summary>
    internal string? ReservedWordHere(IToken token)
        => token.Type is not (CobolLexer.IDENTIFIER or CobolLexer.DOT or TokenConstants.EOF)
           && token.Text is [var letter, ..] && char.IsLetter(letter)
           && CobolWordsRewriter.CanonicalWordOf(token, parser.CobolWords) is { } w && ReservedWordSet.Default.RejectsAt(w, parser.Edition.Year)
            ? w
            : null;

    /// <summary>⛔ WHICH READING WINS WHEN A WORD COULD BE EITHER — true when the lookahead
    /// word, standing where a greedy operand list could take one more <c>cobolWord</c>, can instead be read as a
    /// KEYWORD of whatever follows the list in this construct. The loops whose body can begin with a name (a
    /// <c>cobolWord</c> at its left edge) and whose follow can hold a keyword-token word carry
    /// <c>{!keywordContinuesHere()}?</c> at the left edge of their body, so the list ENDS there and the keyword reading
    /// wins (<c>OperandListKeywordDriftTests</c> holds the set of loops: every loop the ATN says needs it, and no other).
    /// ⛔ NOT ON <c>cobolWord</c> ITSELF: ANTLR's LL(1) analysis gives up on any decision with a
    /// predicate at an alternative's left edge, and a predicate on the alternatives of the rule every name position
    /// reaches made about a quarter of the parser's decisions adaptive. The predicate sits on the loop bodies instead,
    /// and asks only about the words <c>cobolWord</c> offers as names (<see cref="ParserGrammarFacts.IsKeywordNameToken"/>), so a body that
    /// begins with a keyword token of its own is not refused by it.
    /// <para>THE RULE. §2023:8.3.2.1 SR3: "Context-sensitive words may be used as user-defined words and system-names in
    /// contexts other than the language construct in which they are defined" — inside that construct the word IS
    /// its keyword (§2023:5.2.2/§2023:5.2.3), and a word §2023:8.9 reserves is never a user-defined word at all (§2023:8.3.2.1 SR1).
    /// So a word that takes its keyword reading here (<see cref="IsKeywordReadingHere"/>) and that the enclosing
    /// construct can read as its next keyword is not an operand of the list before it.</para>
    /// <para>WHY DERIVED, NOT LISTED. The question is not answered per word and per site — PROPERTY (two
    /// VALUE-list predicates), DEFAULT (INITIALIZE), five phrase words (DELETE FILE) — nor for every other word by
    /// ALL(*) lookahead luck: <c>01 G VALUE N"AB" GROUP-USAGE NATIONAL.</c> would compile clean strict and draw three
    /// errors under <c>--permissive</c>, because the migration mode admits GROUP-USAGE and <c>NATIONAL</c> keeps the
    /// swallowed reading viable to the period. Here the "what follows" set is COMPUTED from the ATN at the loop's
    /// exit, through the live rule-invocation stack, so every list, every construct and every future keyword is
    /// covered by construction.</para>
    /// <para>MECHANICS. The <c>cobolWord</c> predicates sit at the left edge of every loop body that begins with a
    /// name, so ANTLR hoists them into the LOOP DECISION: during that prediction <see cref="Recognizer{S,A}.State"/>
    /// is the loop's decision state and <see cref="Parser.Context"/> its rule context. Anywhere else (the
    /// alternative decision inside <c>cobolWord</c> itself, a declaration slot, an optional-phrase decision) this
    /// returns false and the ordinary admission stands. The follow walk treats <c>cobolWord</c> and
    /// <c>reservedGatedWord</c> as NAME positions, not keyword positions — otherwise the next operand of an
    /// enclosing list would count as "a keyword that follows".</para></summary>
    internal bool keywordContinuesHere()
    {
        var atn = parser.Interpreter.atn;
        if (!ParserGrammarFacts.IsKeywordNameToken(TokenStream.LA(1))) return false;
        if (parser.State < 0 || parser.State >= atn.states.Count || atn.states[parser.State] is not DecisionState d)
            return false;
        ATNState? exit = null;
        for (int i = 0; i < d.NumberOfTransitions && exit is null; i++)
            if (d.Transition(i).target is LoopEndState le) exit = le;
        return exit is not null && KeywordContinuesFrom(exit);
    }

    /// <summary>The one question behind <see cref="keywordContinuesHere"/> and <see cref="pointerOperandHere"/>: does
    /// the lookahead word take its keyword reading here (<see cref="IsKeywordReadingHere"/>) AND can it be matched as
    /// a keyword of what follows <paramref name="exit"/> in THIS parse — the follow walked through the live
    /// rule-invocation stack (<see cref="ParserGrammarFacts.KeywordFollows"/>), never the context-free FOLLOW of a rule, which unions
    /// every construct that invokes it (the screen entry's clause words leaked into the data
    /// description entry that way).</summary>
    private bool KeywordContinuesFrom(ATNState exit)
    {
        int la = TokenStream.LA(1);
        if (la == CobolParserCore.APPLY && !parser.Lookahead.applyCommitAhead()) return false;   // the walk below reads no predicate
        return IsKeywordReadingHere(la) && ParserGrammarFacts.KeywordFollows(parser.Interpreter.atn, exit, parser.Context, la);
    }

    /// <summary>Whether the lookahead word takes its KEYWORD reading in an operand list.
    /// True when §2023:8.9 reserves the word at this edition (it is never a user-defined word, §2023:8.3.2.1 SR1) — it reaches
    /// <c>cobolWord</c> only through the migration mode), or when it has no §2023:8.9 row at all (a §2023:8.10 context-
    /// sensitive word: a keyword inside its construct, §2023:8.3.2.1 SR3). A word §2023:8.9 leaves FREE at this edition —
    /// GOBACK or END-DISPLAY at COBOL-85, ALTER at 2002 — is a user-defined word exactly when the program
    /// DECLARES it (<see cref="DeclaredNames.declareName"/>): then ISO gives the source one reading and it is one more operand.
    /// Undeclared, the user-word reading could only be an unresolvable reference, so the keyword reading wins and
    /// the union grammar's named edition gate ("END-DISPLAY requires COBOL-2002") answers instead.
    /// ⚠ DETERMINATION: GnuCOBOL (the survey model) drops such a word from its per-standard reserved list and so
    /// always takes the user-word reading; this keeps its acceptance of every declared use and differs only in
    /// the diagnostic for an undeclared one. The word is that of the lookahead's keyword TOKEN, which the lexer's
    /// &gt;&gt;COBOL-WORDS retype has already resolved, so it is not resolved again: a SUBSTITUTE synonym is its
    /// original's token and reserved where the original is (§2023:7.3.10.4 GR4).</summary>
    private bool IsKeywordReadingHere(int tokenType)
    {
        string? literal = parser.Vocabulary.GetLiteralName(tokenType);
        if (literal is null || literal.Length < 3) return false;
        string w = CobolKeywords.Spelling(literal[1..^1]);
        var row = ReservedWords.Find(w);
        return row is null || row.IsReservedAt(parser.Edition.Year) || !parser.Declared.Contains(w);
    }

    /// <summary>The §2023:8.9 message for a syntax error whose offending token is a RESERVED WORD written where a user-defined
    /// word stands, or null when the error is about something else. Two kinds of word, one rule
    /// (ISO §2023:8.3.2.1 SR1: "Reserved words shall not be used as user-defined words or system-names"):
    /// <list type="bullet">
    /// <item>a RESERVATION-GATED word §2023:8.9 reserves at this edition. The gate removes it from <c>cobolWord</c>, which is
    /// right — nothing may absorb it into an operand list — but it also means a REFERENCE to the word has no alternative
    /// left to match, and the bound-tree funnel never runs on a source that failed to parse. Without this the user's
    /// answer to <c>DISPLAY CONSTANT.</c> at <c>--std 2002</c> degrades from "'CONSTANT' is a reserved word in
    /// COBOL-2002" to "no viable alternative at input 'CONSTANT'" — the cause named, then unnamed;</item>
    /// <item>a VERB, a word a statement begins with (<see cref="ParserGrammarFacts.StatementOpeners"/>), reserved at every edition or at
    /// this one. It cannot parse as an operand either, and the cascade is its own: a verb is in every statement-level
    /// recovery set, so the recovery resumed AT it and read it as a statement of its own, refusing the token after it
    /// (<c>MOVE CONTINUE TO W-X.</c> drew COBOL0001 and then COBOL2269 at TO, <c>MOVE EVALUATE TO W-X.</c> three).</item>
    /// </list>
    /// <para>Narrow by construction: the token type must be a gated word's or a verb's (so an ordinary syntax error
    /// on any other reserved keyword keeps its own message — <c>MOVE TO W-X.</c> misses its sender, it does not name TO),
    /// and the word must still <c>RejectsAt</c> the compile edition — the same conservative high-confidence predicate the
    /// funnel reports on, composed with this group's <c>&gt;&gt;COBOL-WORDS</c> overlay. A PERMISSIVE compile reaches here
    /// exactly where the migration mode has nothing to restore — a word §2023:8.9 reserves at this edition and at every older
    /// one (<see cref="ReservedWordSet.AdmitsAsUserWord"/>); for a word an edition merely ADDED the gate
    /// still stands down and this is unreachable. WHETHER the word stands for a user-defined word, rather than being a
    /// verb written correctly, is the strategy's decision (<c>CobolErrorStrategy.ReservedWordUse</c>), which asks
    /// <see cref="SpeculativeReadings.ReadStatementAt"/>.</para>
    /// <para>Where the position can only be a NAME (<paramref name="atAName"/>: the entry-name slot of a data description
    /// entry, <c>OffendingPosition.EntryNameIsDue</c>) every keyword counts, TO and ZERO as
    /// well as a verb: the narrowness above guards a position that may be a phrase, and there is none.</para></summary>
    internal string? ReservedUserWordViolation(IToken? offendingSymbol, bool atAName = false)
        => ReservedWord(offendingSymbol, atAName ? WordScope.AnyReservedWord : WordScope.GatedOrVerb) is not null
            ? UserWordViolationOf(offendingSymbol!)
            : null;

    /// <summary>⛔ DOES THE KEYWORD <paramref name="token"/> BREAK §2023:8.3.2.1 SR1 WRITTEN WHERE A NAME IS DUE? It is
    /// a word §2023:8.9 reserves at this edition (<see cref="ReservedUserWordViolation"/> with <c>atAName</c>), or one this
    /// implementation reserves for a nonstandard extension (§2023:4.2.10, <see cref="NonstandardExtensionRegister.ReservesWord"/>),
    /// the register the parser's own hint for the vendor statement words reads (COBOL0313).</summary>
    internal bool ReservedAsAName(IToken token)
        => ReservedUserWordViolation(token, atAName: true) is not null || ExtensionReservedWord(token) is not null;

    /// <summary>The canonical word of the keyword <paramref name="token"/> when this implementation reserves it for a
    /// nonstandard extension (§2023:4.2.10 GR3), else null.</summary>
    internal string? ExtensionReservedWord(IToken token)
        => CobolKeywordTokens.IsReservedWord(token) && CobolWordsRewriter.CanonicalWordOf(token, parser.CobolWords) is { } w
           && NonstandardExtensionRegister.ReservesWord(w)
            ? w
            : null;

    /// <summary>⛔ THE §2023:8.9 SENTENCE FOR <paramref name="token"/>, a reserved word of the group. A synonym
    /// (<c>&gt;&gt;COBOL-WORDS EQUATE "DISPLAY" WITH "SHOW"</c>, then <c>MOVE TO SHOW</c>) is the keyword TOKEN of its original,
    /// whose text the retype has already overwritten (<c>CobolWordsRewriter.Plan.Apply</c>), so the word the user wrote is read
    /// from the source (<see cref="WrittenSource.Of(IToken)"/>) and named beside the original, exactly as the funnel's report
    /// names it: one rule, one message (<see cref="ReservedWordSet.UserWordViolationMessage"/>).</summary>
    internal string UserWordViolationOf(IToken token)
        => ReservedWordSet.UserWordViolationMessage(CobolKeywords.Spelling(WrittenSource.Of(token)), parser.CobolWords, parser.Edition.Year);

    /// <summary>The canonical upper-case word of <paramref name="token"/> when it is a reservation-gated word that §2023:8.9
    /// RESERVES at this edition (the funnel's high-confidence <see cref="ReservedWordSet.RejectsAt"/>), else null — the
    /// one question <see cref="SpeculativeReadings.entryNameHere"/> and <see cref="ProcedureNameReadings.procedureHeaderHere"/> ask. Migration-blind on
    /// purpose: it asks what the targeted edition reserves, not what <c>--permissive</c> admits.</summary>
    internal string? ReservedGatedWord(IToken? token) => ReservedWord(token, WordScope.Gated);

    /// <summary>Which words <see cref="ReservedWord"/> considers: the reservation-gated words, those and the verbs
    /// (<see cref="ParserGrammarFacts.StatementOpeners"/>), or every keyword the lexer tokenizes — the words of a position that can only
    /// be a name (<see cref="ReservedUserWordViolation"/>'s <c>atAName</c>).</summary>
    private enum WordScope { Gated, GatedOrVerb, AnyReservedWord }

    /// <summary>The one decision under <see cref="ReservedUserWordViolation"/> and <see cref="ReservedGatedWord"/>:
    /// <paramref name="token"/> is a word of <paramref name="scope"/> that is not a user-defined word's token, and §2023:8.9
    /// reserves its word at this edition.</summary>
    private string? ReservedWord(IToken? token, WordScope scope)
    {
        if (token is null || token.Type == CobolLexer.IDENTIFIER) return null;
        bool inScope = scope switch
        {
            WordScope.Gated => CobolLexerWordSet.IsReservationGated(token.Type),
            WordScope.GatedOrVerb => CobolLexerWordSet.IsReservationGated(token.Type) || ParserGrammarFacts.StatementOpeners.Contains(token.Type),
            _ => CobolKeywordTokens.IsReservedWord(token),
        };
        if (!inScope) return null;
        // ReservedWordSet.Default is the generated §2023:8.9 table with no >>COBOL-WORDS overlay — the right set here:
        // CanonicalWordOf reads a word the group's directive ALREADY resolved (a de-reserved word is an IDENTIFIER, so it
        // never reaches here; a synonym carries its original's text), so composing the overlay twice would double-count
        // it. The table is keyed upper-case and the token keeps the source's spelling, so the word is spelled as a keyword.
        return CobolWordsRewriter.CanonicalWordOf(token, parser.CobolWords) is { } w && ReservedWordSet.Default.RejectsAt(w, parser.Edition.Year)
            ? w
            : null;
    }

    /// <summary>True when the current token spells <paramref name="keyword"/> AND §2023:8.9 reserves it at the targeted
    /// edition — the predicate on the recognize-and-name statement arms of COMMIT / ROLLBACK (§2023:14.9.7 / §2023:14.9.36,
    /// Annex A.3 items 6–7). For these verbs the reservation begins at the statement's introduction (2023) and never
    /// lapses, so "reserved here" is exactly "the statement exists here", and where the word is a user word the arm
    /// stays out of the way: <c>COMMIT.</c> at --std 2014 is a paragraph. That is the reason these two need it: the
    /// statement is the bare verb, so below 2023 no parse can tell it from a paragraph header.
    /// <para>⛔ NOT FOR A VERB THAT TAKES OPERANDS. RECEIVE and SEND are reserved at COBOL-85
    /// and 2002 for the communication facility, user words at 2014 and reserved again at 2023 for asynchronous
    /// messaging, so this predicate recognized the 2023 formats at --std 85; and VALIDATE, whose reservation is
    /// monotonic, turned <c>VALIDATE WS-A.</c> at --std 85 into a bare parse error where the edition gate should
    /// name its 2002 introduction. Their arms are the union grammar (<see cref="WordPredicates.wordAhead"/>) and the edition pass
    /// gates their introduction (COBOL0900).</para>
    /// <para>⛔ The arms this gates are KEYWORD-TOKEN-LED, never IDENTIFIER-led: an IDENTIFIER-led <c>statement</c>
    /// alternative poisons ANTLR's ALL(*) boolean-factor prediction DFA and regresses <c>COMPUTE R = B-NOT A.</c> at
    /// every edition (DEVLOG 903). Reads the SAME <see cref="ReservedWords"/> table the §2023:8.9 funnel uses, so
    /// recognition and reservation cannot diverge; read-only, so safe for repeated speculative prediction.</para></summary>
    internal bool facilityWord(string keyword)
    {
        var t = parser.CurrentToken;
        if (t is null) return false;
        if (!parser.Words.Word(t, keyword)) return false;
        return reservedHere(keyword);
    }

    /// <summary>Predicate for the TO-less operand of the three §2023:13.18.60.2 pointer usages: TO
    /// is an optional word there (§2023:5.2.3 — not underlined on the printed folio 503), so the word after
    /// POINTER / FUNCTION-POINTER / PROGRAM-POINTER is the type-name or prototype-name — UNLESS it is the KEYWORD of
    /// what may follow the usage in THIS entry without any operand: a USAGE-clause tail phrase (HIGH-ORDER-RIGHT, the
    /// SIGN phrases — the ones a following semantic check rejects by name) or the next clause of the entry.
    /// <c>cobolWord</c>'s reservation gate does not settle that on its own: it admits a keyword wherever it is not
    /// reserved (an older edition, <c>--permissive</c>; BIT and NATIONAL are also bare USAGE keywords). Both failures
    /// were MEASURED — <c>USAGE POINTER BIT</c> and <c>USAGE POINTER HIGH-ORDER-RIGHT</c> each bound the word as a
    /// type-name.
    /// <para>WHAT FOLLOWS IS THE LIVE CONTEXT'S. The usage clause is a clause of the data description
    /// entry, the report group description entry AND the screen description entry, and each is followed by its own
    /// entry's clauses. §2023:8.10 makes AUTO, BELL, SECURE and the other screen attribute words context-sensitive words of
    /// the "screen description entry", and §2023:8.3.2.1 SR3 lets such a word be a user-defined word "in contexts other than
    /// the language construct in which they are defined" — so in a data description entry <c>USAGE POINTER AUTO</c>
    /// names a type AUTO, exactly as <c>USAGE POINTER TO AUTO</c> does, while in a screen entry AUTO begins the AUTO
    /// clause. The follow is therefore walked from this rule's end through the parser's live rule-invocation stack
    /// (<see cref="KeywordContinuesFrom"/>, the same question <see cref="keywordContinuesHere"/> asks at a list's
    /// end), never the context-free FOLLOW of <c>usageKeyword</c>, which unioned the three entries' clause words.
    /// The rule's END is the operand slot's exit because the optional operand is each pointer rule's last element
    /// (CobolData.g4; PointerUsageOperandDriftTests holds that shape), and reading the rule's stop state keeps the
    /// answer the same during prediction (State = the slot's decision) and in the inline check that follows it.
    /// A plain IDENTIFIER is always the operand (it is no keyword, <see cref="IsKeywordReadingHere"/>), and a word the
    /// program declared that §2023:8.9 leaves free at this edition is its user-word reading, as in every operand list.
    /// </para></summary>
    internal bool pointerOperandHere() => !KeywordContinuesFrom(parser.Interpreter.atn.ruleToStopState[parser.Context.RuleIndex]);

    /// <summary>
    /// ISO §2023:14.5.3.3: whether the conditional phrase the token stream holds next is the next phrase of the statement
    /// that owns <paramref name="phrases"/> — the one predicate of the one <c>conditionalPhrases</c> rule (kb/Work
    /// PB3830). The decision is <see cref="Parsing.ConditionalPhraseAssociation.Associates"/>; this reads the edition
    /// because which general formats a statement has is an edition fact (the CALL statement's ON OVERFLOW format is
    /// printed 85–2014 only), and a phrase belongs to a statement only when a format the edition prints admits it. It
    /// reads the screen-names because the screen format of ACCEPT and DISPLAY, the one that prints the exception phrases,
    /// is the one whose operand is a screen-name.
    /// </summary>
    internal bool conditionalPhraseAssociates(CobolParserCore.ConditionalPhrasesContext phrases) =>
        Parsing.ConditionalPhrases.KindAhead(TokenStream) is { } next
        && Parsing.ConditionalPhraseAssociation.Associates(phrases, next, new(parser.Edition, parser.ScreenNames));
}
