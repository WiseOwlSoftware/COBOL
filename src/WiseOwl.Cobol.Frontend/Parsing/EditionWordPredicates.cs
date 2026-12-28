// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Atn;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>The predicates that read the compile edition, as one set: whether a word is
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
        _refusedDeclarations = null;
        _reservedProcedureReferences = null;
        _reservedProcedures = null;
    }

    /// <summary>Whether the RETRY ahead in an OPEN statement is the word of its RETRY phrase (§2023:14.7.9), which stands before the
    /// file-names of the list, and not one of them. It is where the targeted edition has the phrase. Below 2002 RETRY is a user-defined
    /// word: a file-name where the program declares it, and where none does the phrase is read and the edition pass names its introduction,
    /// the rule <see cref="IsKeywordReadingHere"/> states. The other RETRY phrases follow their file and have one reading.</summary>
    internal bool retryPhraseHere()
        => ConstructRegistry.IsAvailable(parser.Edition, Constructs.RetryPhrase2002) || !parser.Declared.Contains("RETRY");

    /// <summary>Whether a bare <c>PERFORM LOCATION</c> is the LOCATION phrase of the exception-checking PERFORM (§2023:14.9.28.2 format 3) and not
    /// a PERFORM of a procedure of that name. It is where the targeted edition has the format. Below 2023 it is unless the program names a
    /// procedure LOCATION, and the edition pass names the format's introduction: the rule of <see cref="retryPhraseHere"/>.</summary>
    internal bool performLocationPhraseHere()
        => ConstructRegistry.IsAvailable(parser.Edition, Constructs.PerformExceptionChecking2023) || !parser.Declared.NamesAProcedure("LOCATION");

    /// <summary>True when the next token opens the ACCEPT-format-3 / DISPLAY-format-2 positioning phrase (ISO
    /// §2023:14.9.1.2 / §2023:14.9.11.2: <c>[AT {|[LINE NUMBER …] [{COLUMN|COL} NUMBER …]|}]</c>), the guard that stops
    /// the DISPLAY operand loop from swallowing it.
    /// <para>Why this is safe rather than a heuristic. AT, LINE and COLUMN are §2023:8.9 reserved words at every
    /// edition, so none of them can be a user-defined word and none can legally begin a DISPLAY operand; the
    /// plural/abbreviated spellings COL, COLS and COLUMNS are reserved only from 2002, so they are tested
    /// through <see cref="reservedHere"/> and stay ordinary user words at COBOL-85 (where <c>DISPLAY COLS</c> is
    /// legal and must keep binding as a one-operand device DISPLAY). Without this, `DISPLAY SG COLUMN 5` would bind
    /// as a three-operand device DISPLAY and `DISPLAY SG COLUMN NUMBER 5` would be a parse error: one construct,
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

    /// <summary>True when <paramref name="keyword"/> is a §2023:8.9 reserved word at the compile edition, the
    /// cobolWord exclusion predicate: a word the edition reserves cannot be a user-defined
    /// word, so the alternative that would absorb it into an operand list must not match.
    /// <para><paramref name="keyword"/> is the word of a keyword token, so the directive has already been applied to it
    /// and it is not resolved again (the once-only rule of <see cref="CobolWordsRewriter.CanonicalWordOf"/>).
    /// The lexer's retype (<see cref="CobolWordsRewriter.Plan"/>) turns a de-reserved word (§2023:7.3.10.4 GR3, GR4) into an
    /// <c>IDENTIFIER</c>, which no caller asks about as a keyword, and a synonym (EQUATE literal-2, SUBSTITUTE literal-5; GR2,
    /// GR4) into its original's token spelled as the original, so the word here is the original the synonym stands for and
    /// is reserved exactly where that original is. Resolving it through the map again would read a SUBSTITUTE'd original (literal-4,
    /// which GR4 makes a user-defined word) as "no keyword", so its synonym would be neither a reserved word nor the facility it
    /// stands for (<c>CMT.</c> after <c>SUBSTITUTE "COMMIT" BY "CMT"</c> would be a paragraph, <c>CRTX STATUS IS</c> after
    /// <c>SUBSTITUTE "CRT" BY "CRTX"</c> no SPECIAL-NAMES clause).</para></summary>
    internal bool reservedHere(string keyword)
        => ReservedWords.Find(CobolKeywords.Spelling(keyword))?.IsReservedAt(parser.Edition.Year) ?? false;

    /// <summary>Is <paramref name="token"/> a word §2023:8.9 reserves at this edition, whether the lexer has a token for it (FREE) or not
    /// (LOCALE)? Diagnosis only; never called while parsing.</summary>
    internal bool IsReserved(IToken token)
        => CobolWordsRewriter.CanonicalWordOf(token, parser.CobolWords) is { } word
           && ReservedWords.Find(word)?.IsReservedAt(parser.Edition.Year) == true;

    /// <summary>Whether a general format of this edition can print <paramref name="keyword"/>: what a syntax
    /// diagnostic may name as expected (<c>AdmittedKinds</c>). The parse is the superset of the four
    /// editions, so its expected set holds words the compile edition does not have (B-SHIFT-L at COBOL-2014, PROTOTYPE
    /// and the ROUNDED MODE words at COBOL-85); ISO §2023:8.9 has not reserved them there, §2023:8.10 has not listed them, and
    /// §2023:8.3.2.1 makes them user-defined words. A word is refused only when a table proves a later edition introduced it
    /// (<see cref="ReservedWords.AdmitsAsKeyword"/>: the §2023:8.9 flags, or the §2023:8.10 row's introduction edition); a word a
    /// format spells where §2023:8.9 leaves it free (<see cref="CobolLexerWordSet.IsKeywordWhereFree"/>: METHOD in COBOL-2023's END METHOD marker)
    /// is printed whatever the table says.
    /// The word is resolved through the &gt;&gt;COBOL-WORDS map: a de-reserved word is no keyword.
    /// Diagnosis only (<c>CobolErrorStrategy</c>); never called while parsing.</summary>
    internal bool PrintsKeyword(string keyword)
        => parser.Words.Canonical(keyword) is { } w
           && (ReservedWords.AdmitsAsKeyword(w, parser.Edition.Year) || CobolLexerWordSet.IsKeywordWhereFree(w));

    /// <summary>Whether this edition has a user-defined word to print where a format specifies a literal.
    /// The word there is a constant-name: ISO §2023:13.10.3 SR2, "Except in a compiler directive, constant-name-1 may be used
    /// anywhere that a format specifies a literal of the class and category of constant-name-1". The parse writes such a
    /// position as a literal-or-word rule (<c>integerOperand</c>, <c>valueTableSubscript</c>) at every edition, but the
    /// constant entry that declares a constant-name is COBOL-2002's (constant-entry-2002), so a COBOL-85 format has no
    /// user-defined word there and a syntax diagnostic may not name one as expected. Diagnosis only
    /// (<c>CobolErrorStrategy</c>); never called while parsing.</summary>
    internal bool PrintsConstantName => ConstructRegistry.IsAvailable(parser.Edition, Constructs.ConstantEntry2002);

    /// <summary>The reservation gate on the user-defined-word slot: true when this compile
    /// admits <paramref name="keyword"/> to <c>cobolWord</c>. The generated <c>cobolWord</c> alternatives carry
    /// <c>{userWordHere("W")}?</c> and their <c>reservedGatedWord</c> twins the exact inverse, for every name-slot
    /// word ISO §2023:8.9 reserves at some edition (§2023:8.3.2.1 SR1: "Reserved words shall not be used as user-defined
    /// words or system-names").
    /// <para>It is <see cref="reservedHere"/> plus one thing: the migration mode, and the whole decision lives in
    /// <see cref="ReservedWordSet.AdmitsAsUserWord"/> (the assembly that owns §2023:8.9) so this gate and the funnel
    /// that reports COBOL0901 can never disagree about which occurrences are names. <c>--permissive</c>
    /// "accepts constructs the targeted edition REMOVED, warning instead of rejecting", and a word the edition
    /// added to §2023:8.9 is precisely such a removal: the funnel computes <c>ConstructAvailability.Removed</c> for it,
    /// <see cref="EditionSeverityPolicy"/> downgrades the COBOL0901 to a warning, and this compile must keep
    /// parsing the word as a user-defined word or the whole class becomes a parse error that no severity policy
    /// can downgrade.</para>
    /// <para>But the exemption is not a blanket <c>Edition.Permissive ||</c>. A word §2023:8.9
    /// reserves at this edition and at every older edition this compiler targets (COLUMN and DESTINATION are
    /// reserved at all four) was never a user-defined word anywhere, so migration mode has no pre-removal
    /// reading to restore; its verdict is <c>NotYetIntroduced</c>, an error on both axes. Admitting it here would let
    /// every greedy operand list absorb it: <c>03 VALUE "DETAIL LINE " COLUMN 20 PIC X(12).</c> (NIST RW104A card
    /// 024500, legal because §2023:13.15.3 SR2 says "All other clauses may be written in any order") would parse COLUMN and
    /// 20 as VALUE operands, drop the §2023:13.18.14 COLUMN clause, and print the field in the wrong place with
    /// no diagnostic at all.</para>
    /// <para>A separate predicate from <see cref="reservedHere"/> rather than a permissive clause inside it:
    /// <see cref="bareVerbStatementHere"/> asks the OTHER question ("is this
    /// token the reserved keyword here") and must keep recognizing its statements under <c>--permissive</c>.</para></summary>
    private bool userWordHere(string keyword)
        // ReservedWordSet.Default, not a composed overlay, and the word is not resolved through the map: it is the word of a
        // keyword TOKEN, which the lexer's retype has already resolved against this compilation group's >>COBOL-WORDS
        // directive (a de-reserved word is an IDENTIFIER and never gets here; a synonym carries its original's spelling),
        // exactly as reservedHere reads it, so composing the overlay twice would double-count it. A SUBSTITUTE synonym of a
        // word §2023:8.9 reserves here is therefore reserved here, not a user-defined word (§2023:7.3.10.4 GR4, §2023:8.3.2.1 SR1).
        => ReservedWordSet.Default.AdmitsAsUserWord(CobolKeywords.Spelling(keyword), parser.Edition);

    /// <summary>The reservation-gated words this parse matched in a user-defined-word slot (the generated
    /// <c>reservedGatedWord</c> rule's action, <see cref="gatedDeclaration"/>) that this compile admits as user-defined
    /// words (<see cref="userWordHere"/>): the input of the token-level §2023:8.9 gate, <see cref="ReservationGateRewriter"/>.
    /// Upper-case, canonical spelling. Cleared by <see cref="CobolParserCoreBase.Reset"/>, so each parse pass reports its own.</summary>
    internal IReadOnlyCollection<string> FreeGatedDeclarations => (IReadOnlyCollection<string>?)_freeGatedDeclarations ?? [];

    private HashSet<string>? _freeGatedDeclarations;

    /// <summary>The reservation-gated words this parse matched as the name of a data item and that §2023:8.9 reserves here. The entry is
    /// the fault and the funnel names the word there, so the gate reads every reference to the item, with its subscript, as one, and
    /// keeps each occurrence whose keyword reading parses. Upper-case. Cleared by <see cref="CobolParserCoreBase.Reset"/>.</summary>
    internal IReadOnlyCollection<string> RefusedDeclarations => (IReadOnlyCollection<string>?)_refusedDeclarations ?? [];

    private HashSet<string>? _refusedDeclarations;

    /// <summary>The <c>reservedGatedWord</c> action: <paramref name="word"/> was read as a user-defined word, every use
    /// of that rule is a user-defined-word slot (CobolWordGate.CheckReservedGatedWord relies on the same fact):
    /// a definition slot, or <c>procedureName</c>, whose REFERENCES match the word only where the full-context parse
    /// found no keyword reading of it that parses, the evidence <see cref="NoteGatedOffender"/> takes from a syntax
    /// error, or the computer-name, a system-name slot that offers the rule only where the word is free
    /// (<see cref="gatedWordFreeHere"/>), and a free word is retyped there for the same reason. Recorded only
    /// when §2023:8.9 leaves it free here; where §2023:8.9 reserves it the match stands and the funnel answers COBOL0901.
    /// A data-name slot stands only in a declaration, so the word names an item there although it is reserved (<see cref="RefusedDeclarations"/>).
    /// Actions never run during prediction.</summary>
    internal void gatedDeclaration(IToken? word)
    {
        FreeGatedWord(word);
        if (parser.Context.Parent is { RuleIndex: CobolParserCore.RULE_dataName } && word?.Text is { Length: > 0 } item && !userWordHere(item))
            (_refusedDeclarations ??= new(StringComparer.Ordinal)).Add(CobolNames.UpperFold(item));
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

    /// <summary>The token-level gate's second witness: a syntax error whose offending token is a
    /// reservation-gated word §2023:8.9 leaves free here. The keyword reading failed to parse, and the only other reading
    /// ISO gives the word at this edition is a user-defined word, so it is retyped exactly as a declared one is.
    /// This is what reaches a name the program introduces in a slot that does not offer <c>reservedGatedWord</c>
    /// (a SPECIAL-NAMES class-name, an index-name, …) and every reference to it. Called by the syntax-error
    /// listener of the authoritative pass.</summary>
    internal void NoteGatedOffender(IToken? offending)
    {
        if (offending is not null && CobolLexerWordSet.IsReservationGated(offending.Type)) FreeGatedWord(offending);
    }

    /// <summary>A FREE gated word is a computer-name: the predicate on <c>computerName</c>'s
    /// <c>reservedGatedWord</c> arm. A computer-name is a system-name (§1985:VI.4.4.3 SR1), and §2023:8.3.2.1 SR1 bars only a
    /// reserved word from it, so a reservation-gated word §2023:8.9 leaves free at the targeted edition (CLASS-ID at COBOL-85)
    /// is the name; one it reserves (<see cref="ReservedGatedWord"/>, migration-blind) is not, and the optional slot is skipped
    /// for the construct the word heads (<c>OBJECT-COMPUTER.</c> then <c>REPOSITORY.</c> at 2023). Read-only, so safe in
    /// prediction.</summary>
    internal bool gatedWordFreeHere() => ReservedGatedWord(TokenStream.LT(1)) is null;

    /// <summary>The canonical upper-case word of <paramref name="token"/> when it is a keyword token §2023:8.9 reserves at this
    /// edition (gated or not), else null. What the token denotes under the group's directives is
    /// <see cref="CobolWordsRewriter.CanonicalWordOf"/>, the one place that knows the lexer already resolved a non-IDENTIFIER
    /// token: a synonym of a word the lexer has a token for carries its original's text, and resolving that text again reads a
    /// SUBSTITUTEd original as withdrawn.</summary>
    internal string? ReservedWordHere(IToken token)
        => token.Type is not (CobolLexer.IDENTIFIER or CobolLexer.DOT or TokenConstants.EOF)
           && token.Text is [var letter, ..] && char.IsLetter(letter)
           && CobolWordsRewriter.CanonicalWordOf(token, parser.CobolWords) is { } w && ReservedWordSet.Default.RejectsAt(w, parser.Edition.Year)
            ? w
            : null;

    /// <summary>Which reading wins when a word could be either: true when the lookahead
    /// word, standing where a greedy operand list could take one more <c>cobolWord</c>, can instead be read as a
    /// keyword of whatever follows the list in this construct. The loops whose body can begin with a name (a
    /// <c>cobolWord</c> at its left edge) and whose follow can hold a keyword-token word carry
    /// <c>{!keywordContinuesHere()}?</c> at the left edge of their body, so the list ends there and the keyword reading
    /// wins (<c>OperandListKeywordDriftTests</c> holds the set of loops: every loop the ATN says needs it, and no other).
    /// Not on <c>cobolWord</c> itself: ANTLR's LL(1) analysis gives up on any decision with a
    /// predicate at an alternative's left edge, and a predicate on the alternatives of the rule every name position
    /// reaches would make about a quarter of the parser's decisions adaptive. The predicate sits on the loop bodies instead,
    /// and asks only about the words <c>cobolWord</c> offers as names (<see cref="ParserGrammarFacts.IsKeywordNameToken"/>), so a body that
    /// begins with a keyword token of its own is not refused by it.
    /// <para>The rule. §2023:8.3.2.1 SR3: "Context-sensitive words may be used as user-defined words and system-names in
    /// contexts other than the language construct in which they are defined": inside that construct the word IS
    /// its keyword (§2023:5.2.2/§2023:5.2.3), and a word §2023:8.9 reserves is never a user-defined word at all (§2023:8.3.2.1 SR1).
    /// So a word that takes its keyword reading here (<see cref="IsKeywordReadingHere"/>) and that the enclosing
    /// construct can read as its next keyword is not an operand of the list before it.</para>
    /// <para>Why derived, not listed. The question is not answered per word and per site, such as PROPERTY (two
    /// VALUE-list predicates), DEFAULT (INITIALIZE) or five phrase words (DELETE FILE), nor left to ALL(*) lookahead
    /// luck for every other word: <c>01 G VALUE N"AB" GROUP-USAGE NATIONAL.</c> would compile clean strict and draw three
    /// errors under <c>--permissive</c>, because the migration mode admits GROUP-USAGE and <c>NATIONAL</c> keeps the
    /// swallowed reading viable to the period. Here the "what follows" set is computed from the ATN at the loop's
    /// exit, through the live rule-invocation stack, so every list, every construct and every future keyword is
    /// covered by construction.</para>
    /// <para>Mechanics. The <c>cobolWord</c> predicates sit at the left edge of every loop body that begins with a
    /// name, so ANTLR hoists them into the loop decision: during that prediction <see cref="Recognizer{S,A}.State"/>
    /// is the loop's decision state and <see cref="Parser.Context"/> its rule context. Anywhere else (the
    /// alternative decision inside <c>cobolWord</c> itself, a declaration slot, an optional-phrase decision) this
    /// returns false and the ordinary admission stands. The follow walk treats <c>cobolWord</c> and
    /// <c>reservedGatedWord</c> as NAME positions, not keyword positions, otherwise the next operand of an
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
    /// the lookahead word take its keyword reading here (<see cref="IsKeywordReadingHere"/>) and can it be matched as
    /// a keyword of what follows <paramref name="exit"/> in this parse, the follow walked through the live
    /// rule-invocation stack (<see cref="ParserGrammarFacts.KeywordFollows"/>), never the context-free follow of a rule, which unions
    /// every construct that invokes it (the screen entry's clause words would leak into the data
    /// description entry that way).</summary>
    private bool KeywordContinuesFrom(ATNState exit)
    {
        int la = TokenStream.LA(1);
        if (la == CobolParserCore.APPLY && !parser.Lookahead.applyCommitAhead()) return false;   // the walk below reads no predicate
        return IsKeywordReadingHere(la) && ParserGrammarFacts.KeywordFollows(parser.Interpreter.atn, exit, parser.Context, la);
    }

    /// <summary>Whether the lookahead word takes its keyword reading in an operand list.
    /// True when §2023:8.9 reserves the word at this edition (it is never a user-defined word, §2023:8.3.2.1 SR1; it reaches
    /// <c>cobolWord</c> only through the migration mode), or when it has no §2023:8.9 row at all (a §2023:8.10 context-
    /// sensitive word: a keyword inside its construct, §2023:8.3.2.1 SR3). A word §2023:8.9 leaves FREE at this edition
    /// (GOBACK or END-DISPLAY at COBOL-85, ALTER at 2002) is a user-defined word exactly when the program
    /// declares it (<see cref="DeclaredNames.declareName"/>): then ISO gives the source one reading and it is one more operand.
    /// Undeclared, the user-word reading could only be an unresolvable reference, so the keyword reading wins and
    /// the union grammar's named edition gate ("END-DISPLAY requires COBOL-2002") answers instead.
    /// Determination: GnuCOBOL (the survey model) drops such a word from its per-standard reserved list and so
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

    /// <summary>The §2023:8.9 message for a syntax error whose offending token is a reserved word written where a user-defined
    /// word stands, or null when the error is about something else. Two kinds of word, one rule
    /// (ISO §2023:8.3.2.1 SR1: "Reserved words shall not be used as user-defined words or system-names"):
    /// <list type="bullet">
    /// <item>a reservation-gated word §2023:8.9 reserves at this edition. The gate removes it from <c>cobolWord</c>, which is
    /// right (nothing may absorb it into an operand list) but it also means a reference to the word has no alternative
    /// left to match, and the bound-tree funnel never runs on a source that failed to parse. Without this the user's
    /// answer to <c>DISPLAY CONSTANT.</c> at <c>--std 2002</c> degrades from "'CONSTANT' is a reserved word in
    /// COBOL-2002" to "no viable alternative at input 'CONSTANT'": the cause named, then unnamed;</item>
    /// <item>a VERB, a word a statement begins with (<see cref="ParserGrammarFacts.StatementOpeners"/>), reserved at every edition or at
    /// this one. It cannot parse as an operand either, and the cascade is its own: a verb is in every statement-level
    /// recovery set, so the recovery would resume at it and read it as a statement of its own, refusing the token after it
    /// (<c>MOVE CONTINUE TO W-X.</c> would draw COBOL0001 and then COBOL2269 at TO, <c>MOVE EVALUATE TO W-X.</c> three).</item>
    /// </list>
    /// <para>Narrow by construction: the token type must be a gated word's or a verb's (so an ordinary syntax error
    /// on any other reserved keyword keeps its own message, <c>MOVE TO W-X.</c> misses its sender, it does not name TO),
    /// and the word must still <c>RejectsAt</c> the compile edition, the same conservative high-confidence predicate the
    /// funnel reports on, composed with this group's <c>&gt;&gt;COBOL-WORDS</c> overlay. A permissive compile reaches here
    /// exactly where the migration mode has nothing to restore: a word §2023:8.9 reserves at this edition and at every older
    /// one (<see cref="ReservedWordSet.AdmitsAsUserWord"/>); for a word an edition merely added the gate
    /// still stands down and this is unreachable. Whether the word stands for a user-defined word, rather than being a
    /// verb written correctly, is the strategy's decision (<c>CobolErrorStrategy.ReservedWordUse</c>), which asks
    /// <see cref="SpeculativeReadings.ReadStatementAt"/>.</para>
    /// <para>Where the position can only be a NAME (<paramref name="atAName"/>: the entry-name slot of a data description
    /// entry, <c>OffendingPosition.EntryNameIsDue</c>) every keyword counts, TO and ZERO as
    /// well as a verb: the narrowness above guards a position that may be a phrase, and there is none.</para></summary>
    internal string? ReservedUserWordViolation(IToken? offendingSymbol, bool atAName = false)
        => ReservedWord(offendingSymbol, atAName ? WordScope.AnyReservedWord : WordScope.GatedOrVerb) is not null
            ? UserWordViolationOf(offendingSymbol!)
            : null;

    /// <summary>Does the keyword <paramref name="token"/> break §2023:8.3.2.1 SR1 written where a NAME is due? It is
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

    /// <summary>The §2023:8.9 sentence for <paramref name="token"/>, a reserved word of the group. A synonym
    /// (<c>&gt;&gt;COBOL-WORDS EQUATE "DISPLAY" WITH "SHOW"</c>, then <c>MOVE TO SHOW</c>) is the keyword TOKEN of its original,
    /// whose text the retype has already overwritten (<c>CobolWordsRewriter.Plan.Apply</c>), so the word the user wrote is read
    /// from the source (<see cref="WrittenSource.Of(IToken)"/>) and named beside the original, exactly as the funnel's report
    /// names it: one rule, one message (<see cref="ReservedWordSet.UserWordViolationMessage"/>).</summary>
    internal string UserWordViolationOf(IToken token)
        => ReservedWordSet.UserWordViolationMessage(CobolKeywords.Spelling(WrittenSource.Of(token)), parser.CobolWords, parser.Edition.Year);

    /// <summary>The canonical upper-case word of <paramref name="token"/> when it is a reservation-gated word that §2023:8.9
    /// reserves at this edition (the funnel's high-confidence <see cref="ReservedWordSet.RejectsAt"/>), else null: the
    /// one question <see cref="SpeculativeReadings.entryNameHere"/> and <see cref="ProcedureNameReadings.procedureHeaderHere"/> ask. Migration-blind on
    /// purpose: it asks what the targeted edition reserves, not what <c>--permissive</c> admits.</summary>
    internal string? ReservedGatedWord(IToken? token) => ReservedWord(token, WordScope.Gated);

    /// <summary>Which words <see cref="ReservedWord"/> considers: the reservation-gated words, those and the verbs
    /// (<see cref="ParserGrammarFacts.StatementOpeners"/>), or every keyword the lexer tokenizes, the words of a position that can only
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
        // ReservedWordSet.Default is the generated §2023:8.9 table with no >>COBOL-WORDS overlay, the right set here:
        // CanonicalWordOf reads a word the group's directive already resolved (a de-reserved word is an IDENTIFIER, so it
        // never reaches here; a synonym carries its original's text), so composing the overlay twice would double-count
        // it. The table is keyed upper-case and the token keeps the source's spelling, so the word is spelled as a keyword.
        return CobolWordsRewriter.CanonicalWordOf(token, parser.CobolWords) is { } w && ReservedWordSet.Default.RejectsAt(w, parser.Edition.Year)
            ? w
            : null;
    }

    /// <summary>True when the current token spells <paramref name="keyword"/>, a verb that is its whole statement, and stands where it
    /// can be that statement: the predicate on the arms of COMMIT / ROLLBACK (§2023:14.9.7 / §2023:14.9.36,
    /// Annex A.3 items 6-7). Where §2023:8.9 reserves the word (from 2023, the statements' introduction) it is that everywhere. Below, one
    /// spelling is not the statement: the word alone between two separator periods is the header of a paragraph (<c>COMMIT.</c>
    /// at --std 2014, <c>COMMIT SECTION.</c> too), which no parse can tell from the statement. A word inside a sentence heads nothing, so
    /// there the statement is read and the edition pass names its introduction (COBOL0900); a program that declares the word has every
    /// occurrence retyped to a user-defined word (<see cref="ReservationGateRewriter"/>) and reaches no arm.
    /// <para>Not for a verb that takes operands. RECEIVE and SEND are reserved at COBOL-85
    /// and 2002 for the communication facility, user words at 2014 and reserved again at 2023 for asynchronous
    /// messaging, and no operand-taking verb can be read as a header. Their arms are the union grammar (<see cref="WordPredicates.wordAhead(string)"/>) and the edition pass
    /// gates their introduction (COBOL0900).</para>
    /// <para>The arms this gates are keyword-token-led, never IDENTIFIER-led: an IDENTIFIER-led <c>statement</c>
    /// alternative poisons ANTLR's ALL(*) boolean-factor prediction DFA and regresses <c>COMPUTE R = B-NOT A.</c> at
    /// every edition. Reads the SAME <see cref="ReservedWords"/> table the §2023:8.9 funnel uses, so
    /// recognition and reservation cannot diverge; read-only, so safe for repeated speculative prediction.</para></summary>
    internal bool bareVerbStatementHere(string keyword)
    {
        var t = parser.CurrentToken;
        if (t is null || !parser.Words.Word(t, keyword)) return false;
        return reservedHere(keyword)
               || TokenSpan.PreviousDefault(TokenStream, t.TokenIndex) is { Type: not CobolLexer.DOT }
               || TokenSpan.NextDefault(TokenStream, t.TokenIndex) is { Type: not (CobolLexer.DOT or CobolLexer.SECTION) };
    }

    /// <summary>Predicate for the TO-less operand of the three §2023:13.18.60.2 pointer usages: TO
    /// is an optional word there (§2023:5.2.3, not underlined on the printed folio 503), so the word after
    /// POINTER / FUNCTION-POINTER / PROGRAM-POINTER is the type-name or prototype-name, unless it is the keyword of
    /// what may follow the usage in this entry without any operand: a USAGE-clause tail phrase (HIGH-ORDER-RIGHT, the
    /// SIGN phrases, the ones a following semantic check rejects by name) or the next clause of the entry.
    /// <c>cobolWord</c>'s reservation gate does not settle that on its own: it admits a keyword wherever it is not
    /// reserved (an older edition, <c>--permissive</c>; BIT and NATIONAL are also bare USAGE keywords). Relying on the
    /// gate alone, <c>USAGE POINTER BIT</c> and <c>USAGE POINTER HIGH-ORDER-RIGHT</c> would each bind the word as a
    /// type-name.
    /// <para>What follows is the live context's. The usage clause is a clause of the data description
    /// entry, the report group description entry AND the screen description entry, and each is followed by its own
    /// entry's clauses. §2023:8.10 makes AUTO, BELL, SECURE and the other screen attribute words context-sensitive words of
    /// the "screen description entry", and §2023:8.3.2.1 SR3 lets such a word be a user-defined word "in contexts other than
    /// the language construct in which they are defined", so in a data description entry <c>USAGE POINTER AUTO</c>
    /// names a type AUTO, exactly as <c>USAGE POINTER TO AUTO</c> does, while in a screen entry AUTO begins the AUTO
    /// clause. The follow is therefore walked from this rule's end through the parser's live rule-invocation stack
    /// (<see cref="KeywordContinuesFrom"/>, the same question <see cref="keywordContinuesHere"/> asks at a list's
    /// end), never the context-free follow of <c>usageKeyword</c>, which would union the three entries' clause words.
    /// The rule's END is the operand slot's exit because the optional operand is each pointer rule's last element
    /// (CobolData.g4; PointerUsageOperandDriftTests holds that shape), and reading the rule's stop state keeps the
    /// answer the same during prediction (State = the slot's decision) and in the inline check that follows it.
    /// A plain IDENTIFIER is always the operand (it is no keyword, <see cref="IsKeywordReadingHere"/>), and a word the
    /// program declared that §2023:8.9 leaves free at this edition is its user-word reading, as in every operand list.
    /// </para></summary>
    internal bool pointerOperandHere() => !KeywordContinuesFrom(parser.Interpreter.atn.ruleToStopState[parser.Context.RuleIndex]);

    /// <summary>
    /// ISO §2023:14.5.3.3: whether the conditional phrase the token stream holds next is the next phrase of the statement
    /// that owns <paramref name="phrases"/>, the one predicate of the one <c>conditionalPhrases</c> rule.
    /// The decision is <see cref="Parsing.ConditionalPhraseAssociation.Associates"/>; this reads the edition
    /// because which general formats a statement has is an edition fact (the CALL statement's ON OVERFLOW format is
    /// printed 85-2014 only), and a phrase belongs to a statement only when a format the edition prints admits it. It
    /// reads the screen-names because the screen format of ACCEPT and DISPLAY, the one that prints the exception phrases,
    /// is the one whose operand is a screen-name.
    /// </summary>
    internal bool conditionalPhraseAssociates(CobolParserCore.ConditionalPhrasesContext phrases) =>
        Parsing.ConditionalPhrases.KindAhead(TokenStream) is { } next
        && Parsing.ConditionalPhraseAssociation.Associates(phrases, next, new(parser.Edition, parser.ScreenNames));
}
