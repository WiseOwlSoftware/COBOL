// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Validation.EditionGates;

/// <summary>The gate of <c>CobolWords.g4</c>: the reserved-word prohibition (COBOL0901) and the length limit (COBOL1567) of a COBOL
/// word. Every user-defined word and system-name of a text comes through it; a COPY statement's names, which reach no tree, through
/// <see cref="CheckCopyNames"/>.</summary>
internal sealed class CobolWordGate(ConformanceWalk walk, ReservedWordSet reservedWords, CobolWordsMap cobolWords, ClientWrittenTokens clientWritten) : ConstructGate(walk)
{
    /// <inheritdoc/>
    public override void Register(ConstructGateMap map)
    {
        map.On<CobolParserCore.CobolWordContext>(CheckCobolWord);
        map.On<CobolParserCore.ReservedGatedWordContext>(CheckReservedGatedWord);
    }

    // The effective reserved-word set of the compilation group: the generated §2023:8.9 table composed with the
    // >>COBOL-WORDS overlay (RESERVE/UNDEFINE/SUBSTITUTE); ReservedWordSet.Default when the group has no directive.
    private readonly ReservedWordSet _reservedWords = reservedWords;

    // The group's >>COBOL-WORDS overrides. The reserved-word set above answers "is this word reserved"; this answers
    // "which keyword does this written word denote", which a raw string comparison gets wrong.
    private readonly CobolWordsMap _cobolWords = cobolWords;

    // One COBOL0901 per distinct word of a text, not one per occurrence; each text is walked with its own gates.
    private HashSet<string>? _flaggedWords;

    // One COBOL1567 per distinct over-long word of a text (the §2023:8.3.2.1 length ceiling).
    private HashSet<string>? _overlongWords;

    // Which cobolWord token types are checked position-blind: IDENTIFIER occurrences are always genuine words (the lexer
    // didn't tokenize them), and they carry the whole newly-reserved payload (the Annex-E 2023 additions lex as IDENTIFIER).
    // The six exception-condition tokens (RAISE, RAISING, RESUME, CONDITION, EC, STATEMENT) are also checked everywhere:
    // they are §2023:8.9-reserved since 2002 (except the context-sensitive STATEMENT, inert in the table), and their keyword
    // uses parse through dedicated statement rules, never a name slot. The
    // remaining allowlisted tokens (the screen, report and OPTIONS words: COL, COLUMN, AUTO, …) are checked position-aware: the
    // permissive grammar can bind their keyword occurrences into optional entry-name slots (RW104A binds the report COLUMN
    // clause's keyword into the report-group entry-name slot), so a position-blind check would refuse conforming CCVS-85
    // programs. They reject only in a position provably a user-word use (IsProvableUserWordPosition).
    private static readonly HashSet<int> CheckedTokenTypes =
    [
        CobolLexer.IDENTIFIER,
        CobolLexer.RAISE, CobolLexer.RAISING, CobolLexer.RESUME,
        CobolLexer.CONDITION, CobolLexer.EC, CobolLexer.STATEMENT,
        // The 2023 logical-operator words: admitted to cobolWord as
        // user words below 2023; their keyword occurrences parse through the operator alternative, never a
        // name slot, so, like the exception-condition words, they are position-safe to check everywhere.
        CobolLexer.XOR, CobolLexer.EXCLUSIVE_OR,
        // The 2002 boolean operators (ISO §2023:8.7.2): user words at 85, reported with COBOL0901 from 2002. Their keyword
        // occurrences parse only through the booleanExpression tiers, never a name slot: position-safe.
        CobolLexer.B_AND, CobolLexer.B_OR, CobolLexer.B_XOR, CobolLexer.B_NOT,
        // The 2002 GROUP-USAGE clause word (ISO §2023:13.18.29): a user word at 85, reported with COBOL0901 from 2002.
        // Its keyword occurrence parses only through groupUsageClause, never a name slot: position-safe.
        CobolLexer.GROUP_USAGE,
        // The 2002 file-sharing §2023:8.9-reserved words (SHARING/RETRY/UNLOCK): user words at 85, COBOL0901 from 2002.
        // Keyword occurrences parse only through the gated sharing/lock rules, never a name slot.
        CobolLexer.SHARING, CobolLexer.RETRY, CobolLexer.UNLOCK,
        // The words X3.23-1985 reserves for elements the compiler accepts at 85 outside the general grammar: '85-reserved, user
        // words at later editions per the §2023:8.9 table (RERUN/ENTER free ≥2002, DEBUGGING ≥2014, the rest
        // ≥2023). Their keyword occurrences parse through dedicated rules, never a name slot.
        CobolLexer.FACTORY,   // §2023:11.4 (2002+): keyword slots are factoryParagraph/END FACTORY/FACTORY OF only, position-blind safe
        CobolLexer.OVERRIDE,  // §2023:11.7 (2002+): the METHOD-ID attribute slot is a direct token, position-blind safe
        CobolLexer.GET, CobolLexer.PROPERTY, CobolLexer.INTERFACE,   // §2023:11.6/§2023:11.7/§2023:13.18.42 (2002+): keyword slots are direct tokens, position-blind safe. IMPLEMENTS is §2023:8.10 context-sensitive: never here.
        CobolLexer.PROTOTYPE, // §2023:11.5 (2002+): the keyword occurs only in the functionIdParagraph `IS PROTOTYPE` tail (a direct token, never a name slot) position-blind safe
        CobolLexer.CONSTANT,  // §2023:13.10/§2023:13.18.15 (2002+): keyword slots are the constantEntryBody head and `CONSTANT RECORD` (direct tokens, never a name slot) position-blind safe
        CobolLexer.AS,        // §2023:13.10 (2002+): the sole keyword slot is the constantEntryBody `AS` (a direct token, never a name slot) position-blind safe
        CobolLexer.PROGRAM_POINTER,  // §2023:13.18.60 (2002+): the sole keyword slot is the programPointerUsage head (a direct token) position-blind safe
        CobolLexer.FUNCTION_POINTER, // §2023:13.18.60 (2014+): the sole keyword slot is the functionPointerUsage head (a direct token) position-blind safe
        CobolLexer.RERUN, CobolLexer.ENTER, CobolLexer.EVERY, CobolLexer.CLOCK_UNITS,
        CobolLexer.DEBUGGING, CobolLexer.REFERENCES, CobolLexer.PROCEDURES,
    ];

    /// <summary>COBOL1567 for a COBOL word longer than the edition lets one be (§2023:8.3.2.1), once a distinct word.</summary>
    private void CheckWordLength(Antlr4.Runtime.IToken word)
    {
        string raw = word.Text;
        int max = CobolWordRule.MaxLength(Edition.Year);   // One ceiling: the directive stages share it
        if (CobolCharacterRepertoire.LengthInCharacters(raw) > max && (_overlongWords ??= []).Add(CobolNames.Fold(raw)))
            Sink.Report(new EditionDiagnostic(DiagnosticCatalog.WordLengthExceeded.Code,
                DiagnosticSeverity.Error, DiagnosticCatalog.WordLengthExceeded.Id,
                CobolWordRule.LengthViolation(raw, Edition.Year)!, "", Edition.Cite("§1985:IV.4.2.2.1", "ISO §2023:8.3.2.1",
                    y2002: "ISO §2002:8.3.1.1",
                    y2014: "ISO §2014:8.3.1.1")));
    }

    /// <summary>The length limit of a procedure-name written in digits alone, an integer token no <c>cobolWord</c> carries. A word the
    /// client wrote into an expansion's text is the written tree's to judge.</summary>
    public void CheckNumericName(Antlr4.Runtime.IToken digits)
    {
        if (!clientWritten.Contains(digits)) CheckWordLength(digits);
    }

    /// <summary>
    /// The §2023:8.9 reserved-word funnel: every user-defined word reaches the tree through the <c>cobolWord</c> rule (IDENTIFIER
    /// plus the allowlisted context-keyword tokens) so one text-based check here covers 2023-new words that lex as IDENTIFIER
    /// (COMMIT, FINALLY, …) and the exception-condition words the 2023 edition reserves (RAISE/RAISING/RESUME/CONDITION/EC). The grammar stays
    /// a permissive superset ("legal user word at every edition"); this gate enforces per edition: position-blind for
    /// <see cref="CheckedTokenTypes"/>, position-aware for every other allowlisted context keyword
    /// (<see cref="IsProvableUserWordPosition"/>). Only high-confidence rows reject (<see cref="ReservedWordSet.RejectsAt"/>);
    /// severity routes through <see cref="EditionSeverityPolicy"/>.
    /// </summary>
    private void CheckCobolWord(CobolParserCore.CobolWordContext ctx)
    {
        // §2023:8.3.2.1 word-length ceiling, a COBOL word is "not more than 63 characters" at COBOL-2023; the
        // limit was 31 in 2002/2014 and 30 in 1985 (E.3.3 item 11: a 2023 relaxation, the opposite direction
        // from a new-feature introduction gate, so it is not a 0900 construct). Fire below 2023 for 32-63-char
        // words, and at every edition for >63 (a hard cap). Checked for every COBOL word regardless of role
        // (reserved words are all short, only user-defined words reach the limit); deduped per distinct word.
        // A word the client wrote into an expansion's text (an actual, the renamed header) is the written tree's to judge, where the
        // client wrote it: this walk of the expansion's text must not report it again at the EXPANDS entry.
        if (clientWritten.Contains(ctx.Start)) return;
        CheckWordLength(ctx.Start);
        // §2023:8.3.2.1's other half, the word character set (the underscore's 2002 gate, the extended
        // letters' 2002 gate and Annex B.3), is asked of every word the lexer produced, in
        // WordCharacterScreen (Frontend), not here: this funnel walks the parse tree and so does not run on a source
        // that does not parse.
        if (!CheckedTokenTypes.Contains(ctx.Start.Type) && !IsProvableUserWordPosition(ctx))
            return;
        string word = CobolNames.UpperFold(ctx.Start.Text);
        // A bare word argument of an intrinsic function may be a word of the function's general format (FIND-STRING's ANYCASE, NUMVAL-C's
        // LOCALE, MODULE-NAME's NESTED): a use of the reserved word and no user-defined word (§2023:5.2.2). It is one only where that
        // format prints it, so TEST-NUMVAL-C(ANYCASE), whose argument-1 is an operand (§2023:15.94.2), is refused below.
        if (IsFunctionPhraseWord(ctx, _cobolWords))
            return;
        // No keyword slot is exempted here, and the absence is the design. This method
        // carries no list of `ctx.Parent is …Context` arms (ENTRY-CONVENTION, CALL AS NESTED, the SPECIAL-NAMES
        // LOCALE clause, ALPHABET IS LOCALE, PICTURE LOCALE, CHARACTER CLASSIFICATION) or ancestor walk over
        // SET LOCALE, each saying "this cobolWord is the general format's own keyword, not a name". A keyword
        // standing where its format prints it is a use of the word (ISO §2023:5.2.2 / §2023:5.2.3), outside §2023:8.3.2.1 SR1
        // entirely; but a list of the places that happens would be easy to leave incomplete (`SORT … WITH DUPLICATES IN ORDER`).
        // Those keywords parse as `formatWord` (IDENTIFIER, never cobolWord)
        // so this funnel does not meet them by construction, and the next general format that spells a keyword by
        // text needs no C# here (`FormatWordDriftTests` fails if it borrows cobolWord instead).
        // Such a list would also be wrong in two slots: it would exempt ENTRY-CONVENTION's entry-convention-name-1 and the
        // LOCALE clause's external-locale-name-1, which are system-names (§2023:8.3.2.3.1), and §2023:8.3.2.1 SR1 forbids
        // a reserved word as a system-name exactly as it does as a user-defined word. They reach the funnel.
        // What remains below is not position-keyed.
        // EXCEPTION-OBJECT anywhere inside a statement is a reference to the predefined object reference
        // (§2023:8.4.3.6), never a user-defined word: §2023:8.4.3.6.3 SR2 declares the name ("implicitly described as
        // class object and category object reference, as an external data item, and as a universal object
        // reference") and the §2023:8.9 reservation is exactly what makes the reference unambiguous, a program
        // cannot have defined a word with this spelling, so there is no user-defined word to complain about.
        // The test is any enclosing statement rather than particular positions (an `objectReference` or SET-statement
        // ancestor): a narrower test would let `MOVE U TO EXCEPTION-OBJECT` or `IF EXCEPTION-OBJECT = NULL` report
        // that a reserved word is used as a user-defined word, which is false. The resolver knows the register
        // (ReferenceResolver → ExceptionObjectPlace) and the check on receiving operands screens §2023:8.4.3.6.3 SR1, so
        // every statement position is bound by rule and this funnel has nothing to add.
        // A declaration still keeps the funnel: the walk stops at the enclosing statement, and a data
        // description entry has none, which is what must reject `01 EXCEPTION-OBJECT PIC X.`
        if (PredefinedObjectRules.OoIsExceptionObject(ctx.Start.Text, _cobolWords))
            for (Antlr4.Runtime.RuleContext? a = ctx.Parent; a is not null; a = a.Parent)
                if (a is CobolParserCore.StatementContext)
                    return;
        // A DEBUG-* occurrence inside a statement is a reference to the X3.23-1985 DEBUG-ITEM register family, never a
        // user-defined word (§1985:XV.1.3.2: "The names of the subordinate data items in DEBUG-ITEM are also reserved
        // words"). The binder rules on every such reference: inside a debugging section under WITH
        // DEBUGGING MODE it resolves to a DebugRegisterPlace; anywhere else it is §1985:XV.3.2.3 SR11's violation, reported
        // once as COBOL6442 (NameResolution, StatementBinder). Without the mode a debugging section's body is a comment
        // and never gets here. Flagging it here as well would tell the user a reserved word is misused as a user-defined word,
        // beside the binder's report.
        // Only as a reference: a declaration (`02 DEBUG-NAME PIC X.`) has no enclosing statement and keeps the
        // funnel, because DEBUG-NAME and its family are reserved at COBOL-85: the register
        // exempts the reference, never a user-defined word of the same spelling.
        if (word.StartsWith("DEBUG-", StringComparison.Ordinal))
            for (Antlr4.Runtime.RuleContext? a = ctx.Parent; a is not null; a = a.Parent)
                if (a is CobolParserCore.StatementContext)
                    return;
        // A RESERVE's word is barred from the user-defined words alone (§2023:7.3.10.4 GR5), so a system-name may be it.
        if (IsSystemNamePosition(ctx) && _cobolWords.Reserved.Contains(word)) return;
        bool namesProgram = ctx.Parent is CobolParserCore.ProgramNameContext name && NamesProgram(name);
        // A literal in the place of the program-name is no word (RelaxedRules.ProgramNameLiteral), so no word of it is reserved.
        if (namesProgram && Edition.Relaxes(RelaxedRules.ProgramNameLiteral) && CobolSourceText.IsQuotationSymbol(WrittenSource.Of(ctx.Start)[0])) return;
        FlagReservedUserWord(word, ctx.Start, namesProgram);
    }

    /// <summary>The program-name of PROGRAM-ID or END PROGRAM, the one name a compatibility mode takes from the reserved words
    /// (<see cref="RelaxedRules.ProgramNameReservedWord"/>): nothing else can stand there, so the word has one reading.</summary>
    private static bool NamesProgram(CobolParserCore.ProgramNameContext name) =>
        name.Parent is CobolParserCore.ProgramIdParagraphContext || name.Parent is Antlr4.Runtime.ParserRuleContext end && end.GetToken(CobolLexer.PROGRAM, 0) is not null;

    /// <summary>The one §2023:8.9 reserved-word report, both checks that can meet a user-defined word call it, so the
    /// message, the code, the once-per-word suppression and the severity have a
    /// single definition.
    /// <para>The severity routes through the one policy and the verdict is computed from the word's own
    /// reservation interval, never asserted here. Hard-coding <c>Removed</c> would make <c>--permissive</c> accept a
    /// re-reserved word (RECEIVE, END-RECEIVE) as a user-defined word at COBOL-85, where the '85
    /// communication module reserves it and no conforming '85 program could contain one: a not-yet-introduced construct gets
    /// no migration leniency.</para>
    /// <para><paramref name="word"/> is the Annex C fold the reservation is looked up by and the once-per-word key;
    /// <paramref name="token"/> is the word's token. Its spelling (<c>CobolKeywords.Spelling</c> of the SOURCE's extent,
    /// <c>WrittenSource.Of</c>: the letters the source writes, the basic ones upper-cased; a synonym the lexer retyped to its
    /// original's keyword token carries the original's text) is read only once the word is rejected, so a
    /// word the funnel accepts allocates nothing; the message names the word by that spelling, not by its fold.</para>
    /// <para>A keyword token is asked of <see cref="ReservedWordSet.KeywordToken"/>, which ignores the set's de-reservations.
    /// The lexer's retype has already applied the directive to it: a de-reserved word is an
    /// <c>IDENTIFIER</c>, and a synonym (EQUATE literal-2, SUBSTITUTE literal-5) is its original's keyword token carrying the
    /// original's text, the original the synonym stands for and so is reserved with (ISO §2023:7.3.10.4 GR2,
    /// GR4; §2023:8.3.2.1 SR1). The suppression of a SUBSTITUTE'd original (literal-4, a user-defined word now, GR4) is the
    /// right answer for the word the source writes as an <c>IDENTIFIER</c> and the wrong one for the synonym that replaced
    /// it: applied to the original's text, it would take <c>01 RCV</c> after <c>SUBSTITUTE "RECEIVE" BY "RCV"</c> for a user word.
    /// The view keeps the RESERVE layer (GR5), which names words the lexer may well have a token for (REMARKS, PACKED).
    /// The parser's gate reads the generated table through the same once-only rule
    /// (<c>EditionWordPredicates.userWordHere</c>).</para>
    /// <para>A synonym the gate admitted (<c>--permissive</c> restoring the pre-removal reading of a word §2023:8.9 took away) is
    /// an <c>IDENTIFIER</c> whose text is still the original's, and is the same synonym: when the suppression alone is what
    /// stops the original rejecting, the source's own spelling says whether the token is the freed original or its synonym
    /// (<see cref="CobolWordsMap.SynonymOf"/>). The common case allocates nothing.</para></summary>
    private void FlagReservedUserWord(string word, Antlr4.Runtime.IToken token, bool namesProgram = false)
    {
        var reserved = token.Type == CobolLexer.IDENTIFIER && !IsSynonymOfAFreedWord(word, token)
            ? _reservedWords : _reservedWords.KeywordToken;
        var relaxed = namesProgram && Edition.Relaxes(RelaxedRules.ProgramNameReservedWord) ? RelaxedRules.ProgramNameReservedWord : null;
        if (!reserved.RejectsAt(word, Edition.Year) || relaxed is null && !(_flaggedWords ??= []).Add(word)) return;
        ReportReservedWord(Edition, Sink, reserved, word,
            ReservedWordSet.UserWordViolationMessage(CobolKeywords.Spelling(WrittenSource.Of(token)), _cobolWords, Edition.Year), relaxed);
    }

    /// <summary>True when <paramref name="token"/>, an <c>IDENTIFIER</c> whose Annex C fold is <paramref name="word"/>, is the
    /// synonym of a word this compilation group's suppression freed (SUBSTITUTE literal-4 to literal-5) rather than the freed
    /// word itself: only a suppressed word §2023:8.9 reserves can be asked, so the source spelling is read for it alone.</summary>
    private bool IsSynonymOfAFreedWord(string word, Antlr4.Runtime.IToken token)
        => !_reservedWords.RejectsAt(word, Edition.Year) && _reservedWords.KeywordToken.RejectsAt(word, Edition.Year)
           && _cobolWords.SynonymOf(CobolKeywords.Spelling(WrittenSource.Of(token))) is not null;

    /// <summary>The generated <c>reservedGatedWord</c> rule keeps a reservation-gated
    /// word parseable in a user-defined-word slot (a declaration, or a procedure-name reference) at the editions where
    /// §2023:8.9 reserves it, precisely so this funnel can NAME the word: it bypasses cobolWord entirely, so the §2023:8.9
    /// check must meet it here.
    /// <para>There is no list of slots or of words to maintain. The check hangs on the shared rule, not on
    /// the slots that use it: every use of <c>reservedGatedWord</c> is a user-defined-word slot by construction (the
    /// rule exists only to re-admit a word §2023:8.9 forbids as a user-defined word, so its presence in the tree is
    /// the §2023:8.3.2.1 rule-1 violation), which is why <c>dataName</c>, <c>programName</c> and <c>procedureName</c> all
    /// get their 0901 from this one check, and why the next such slot needs no C# at all. Every alternative of the rule is a
    /// single token, so the subrule's own text is the word.</para>
    /// <para>FILLER is deliberately NOT reached: it is a separate <c>dataName</c> alternative, and not a
    /// user-defined word at all.</para>
    /// <para>The one system-name slot that offers the rule, <c>computerName</c>, takes it only where §2023:8.9
    /// leaves the word free (<c>gatedWordFreeHere</c>), so it never reaches this gate; §2023:8.3.2.1 SR1 bars a reserved word
    /// from a system-name too, so the check would be right there as well.</para></summary>
    private void CheckReservedGatedWord(CobolParserCore.ReservedGatedWordContext ctx)
    {
        FlagReservedUserWord(CobolNames.UpperFold(ctx.GetText()), ctx.Start, ctx.Parent is CobolParserCore.ProgramNameContext name && NamesProgram(name));
    }

    /// <summary>True when <paramref name="ctx"/> stands where its format takes a system-name (§2023:8.3.2.3.1): computer-name,
    /// entry-convention-name, the device-, feature- or switch-name of a SPECIAL-NAMES entry, code-name, external-locale-name,
    /// physical-structure-name, the device-name of ASSIGN, the feature-name of RECORD DELIMITER, and the 1985 implementor-name of
    /// VALUE OF and RERUN. A word of a <c>&gt;&gt;COBOL-WORDS RESERVE</c> may stand there: "the content of literal-6 shall not be used as a
    /// user-defined word" (§2023:7.3.10.4 GR5) bars it from no system-name, and §2023:7.3.10.1 tells the prohibition of a user-defined
    /// name from the change of the reserved words. A word §2023:8.9 reserves, and a synonym of one (GR2, GR4), may not
    /// (§2023:8.3.2.1 SR1).
    /// <para>Two of the positions take a user-defined word too: a constant-name in the ALPHABET clause (§2023:13.10.3 SR2) and a
    /// file-name in RERUN ON. The word is then refused where the program defines it. The other two system-names, text-name
    /// and library-name, reach no tree and are not asked of the directive
    /// (<see cref="CheckCopyNames"/>, GR6); the CALL-CONVENTION directive's call-convention-name is not either.</para></summary>
    internal static bool IsSystemNamePosition(CobolParserCore.CobolWordContext ctx) => ctx.Parent switch
    {
        CobolParserCore.ComputerNameContext or CobolParserCore.EntryConventionNameContext
            or CobolParserCore.AssignTargetContext or CobolParserCore.RecordDelimiterClauseContext
            or CobolParserCore.DynamicLengthLayoutContext
            or CobolParserCore.ValueOfEntryContext or CobolParserCore.RerunClauseContext => true,
        // code-name-1 is an entry's first word; the word after THROUGH or ALSO is a constant-name.
        CobolParserCore.AlphabetEntryContext entry => entry.refCobolWord1 == ctx,
        // The entry's other words are the mnemonic-name and, below their own rules, the condition-names: user-defined words.
        CobolParserCore.ImplementorSwitchEntryContext entry => entry.nnCobolWord1 == ctx,
        // LOCALE locale-name-1 is external-locale-name-1: the first is a user-defined word.
        CobolParserCore.LocaleClauseContext clause => clause.nnCobolWord1 == ctx,
        _ => false,
    };

    /// <summary>
    /// Whether this <c>cobolWord</c> occurrence sits in a grammar position that is unambiguously a
    /// user-defined-word use (ISO §2023:8.3.2.2), so a context-keyword token there is provably the program naming
    /// something with that word: the §2023:8.3.2.1 rule-1 violation ("reserved words shall not be used as
    /// user-defined words"; restated §2023:8.3.2.4.1) that COBOL0901 reports. Conservative by design: a slot qualifies only
    /// when no clause/statement keyword admitted by
    /// <c>cobolWord</c> can legally occupy it, proven against the grammar rule by rule below. Mis-parse-prone
    /// OPTIONAL entry-name slots stay unchecked, the report-group entry-name (<c>dataName?</c> under <c>reportGroupEntry</c>
    /// swallows the keyword of RW102A/103A/104A's report COLUMN clause, §2023:13.18.14) and the screen entry-name
    /// (<c>dataName?</c> under <c>screenDescriptionEntry</c> would swallow a screen attribute keyword), as does every REFERENCE position
    /// (dataReference, qualification, procedure-name refs, DISPLAY UPON, SPECIAL-NAMES operands, …), keeping
    /// the funnel's no-false-reject guarantee. <c>ReservedWordPositionTests</c>
    /// asks it too.
    /// </summary>
    internal static bool IsProvableUserWordPosition(CobolParserCore.CobolWordContext ctx) => ctx.Parent switch
    {
        // The data-description entry-name slot (§2023:13.16 level-number data-name-1): the
        // slot is optional, and a cobolWord token that lands in it is always the entry's NAME.
        // The ground is not "no
        // dataDescriptionClause alternative begins with a cobolWord-admitted token", which the A.4.14
        // validationClause arm (Grammar/Core/CobolValidation.g4) makes false: DEFAULT, DESTINATION, PRESENT,
        // VAL-STATUS and VALIDATE-STATUS all lead an alternative and all ride cobolWord (they must, so
        // `01 DESTINATION PIC X.` keeps drawing the named COBOL0901 rather than a parse error). The conclusion
        // holds for another reason: ANTLR's prediction here is full-context, so the token lands in a
        // DataNameContext only when the whole entry parses with it as the name, and a program whose entry
        // parses that way is naming something with the word, which is the §2023:8.3.2.1 violation COBOL0901
        // reports. The mis-parse worry that keeps the report-group and screen entry-name slots unchecked (a
        // greedy `dataName?` under `reportGroupEntry` swallowing a COLUMN keyword) does not arise: each validation-clause
        // alternative diverges from the name reading within one or two tokens. The witness that it stays true
        // is `conformance:cases/_unassigned/declined-validate-entry-name-still-0901`.
        CobolParserCore.DataNameContext
        {
            Parent: CobolParserCore.DataDescriptionEntryContext
                // A report-section constant entry (§2023:13.8.2): the only token that may follow the name slot is
                // CONSTANT, so a cobolWord there is always the constant's NAME.
                or CobolParserCore.ConstantEntryContext
        } => true,
        // A paragraph/section definition (§2023:14.4.2/§2023:14.4.3: section-name SECTION. / paragraph-name.): the name
        // stands at a procedure-unit boundary followed by [SECTION] DOT, no statement in cobolWord's token
        // set can begin a sentence there, so the word is the procedure's name. REFERENCES (GO TO / PERFORM /
        // RESUME AT targets) route through procedureName under OTHER parents and stay unchecked.
        CobolParserCore.ProcedureNameContext
        {
            Parent: CobolParserCore.ParagraphNameContext or CobolParserCore.SectionNameContext
        } => true,
        // The SELECT clause file-name (§2023:12.4.5.1 general formats: SELECT [OPTIONAL] file-name-1): the name is
        // mandatory and directly follows SELECT [OPTIONAL], before any file-control clause keyword, the slot
        // is always the file being DEFINED. FD/statement file-name REFERENCES stay unchecked.
        CobolParserCore.FileNameContext { Parent: CobolParserCore.FileControlClauseGroupContext } => true,
        // The CD entry's cd-name (ISO/IEC 1989:2002 A.1.2.1: CD cd-name-1): the name is mandatory and directly follows CD,
        // so the slot is always the
        // description being DEFINED. A statement's cd-name is a REFERENCE and stays unchecked.
        CobolParserCore.CdNameContext => true,
        // The PROGRAM-ID / FUNCTION-ID / END-marker program-name (§2023:11.10.2 / §2023:11.5 / §2023:10.6.1): program-names
        // are user-defined words (§2023:8.3.2.2) and every programName site names the source unit itself, directly
        // after a dedicated header token, no keyword can occupy the slot.
        CobolParserCore.ProgramNameContext => true,
        _ => false,
    };

    /// <summary>Whether <paramref name="ctx"/> is a word the general format of an intrinsic function prints at the argument position it is
    /// written in (<see cref="FunctionPhraseWords"/>). Both the word and the function's name are read through the group's
    /// COBOL-WORDS directives, as the binder reads them.
    /// <para>Shared with <c>FormatWordDriftTests</c>: it is one of the two non-positional reasons
    /// the §2023:8.9 funnel lets a reserved-word <c>cobolWord</c> pass, so the drift test asks the same question.</para></summary>
    internal static bool IsFunctionPhraseWord(CobolParserCore.CobolWordContext ctx, CobolWordsMap cobolWords) =>
        SoleWordArgumentOf(ctx) is { } argument
        && ArgumentPosition(argument) is (Antlr4.Runtime.IToken function, int position)
        && CobolWordsRewriter.CanonicalWordOf(function, cobolWords) is { } name
        && IntrinsicCatalog.TryGet(name, out var sig)
        && CobolWordsRewriter.CanonicalWordOf(ctx.Start, cobolWords) is { } word
        && FunctionPhraseWords.PrintsAt(sig.Id, position, word);

    /// <summary>The function argument whose SOLE word is <paramref name="ctx"/> (unsuffixed, operator-free), or null. The walk ascends the
    /// sole-child expression spine (primary → unary → power → multiplicative → additive → arithmeticExpression);
    /// any operator, suffix, or extra operand makes the word an operand.</summary>
    private static CobolParserCore.FunctionArgumentContext? SoleWordArgumentOf(CobolParserCore.CobolWordContext ctx)
    {
        if (ctx.Parent is not CobolParserCore.DataReferenceContext dref
            || dref.dataReferenceSuffix().Length != 0)
            return null;
        Antlr4.Runtime.RuleContext? n = dref.Parent;
        while (n is CobolParserCore.PrimaryExpressionContext or CobolParserCore.UnaryExpressionContext
            or CobolParserCore.PowerExpressionContext or CobolParserCore.MultiplicativeExpressionContext
            or CobolParserCore.AdditiveExpressionContext or CobolParserCore.ArithmeticExpressionContext)
        {
            if (n.ChildCount != 1) return null;   // an operator / second operand: provably an operand
            n = n.Parent;
        }
        return n as CobolParserCore.FunctionArgumentContext;
    }

    /// <summary>The word that names the function <paramref name="argument"/> is written for, and the argument's one-based position in its
    /// list: a list after FUNCTION function-name, or the parenthesized list of a name written without the word FUNCTION (§2023:8.4.3.2.3
    /// SR2), which parses as a subscript list. Null for an argument-shaped operand of neither.</summary>
    private static (Antlr4.Runtime.IToken Function, int Position)? ArgumentPosition(CobolParserCore.FunctionArgumentContext argument)
    {
        switch (argument.Parent)
        {
            case CobolParserCore.FunctionArgListContext { Parent: CobolParserCore.FunctionCallContext call } list:
                return (call.functionName().Start, ArgumentPositions.Of(list, argument).Position.Before + 1);
            case CobolParserCore.SubscriptItemContext { Parent: CobolParserCore.SubscriptListContext { Parent: CobolParserCore.SubscriptPartContext
                    { Parent: CobolParserCore.DataReferenceSuffixContext { Parent: CobolParserCore.DataReferenceContext named } } } items } item
                when named.cobolWord() is { } name:
                return (name.Start, ArgumentPositions.Of(items, item).Position.Before + 1);
            default:
                return null;
        }
    }

    /// <summary>A text-name or library-name that is a reserved word is refused (COBOL0901, the code of every other reserved
    /// word written as a user-defined word). Below COBOL-2002 both are user-defined words (§1985:IV.4.2.2.1.1 GR9 and
    /// §1985:IV.4.2.2.1.1 GR19), and "Reserved
    /// words form disjoint sets with user-defined words" (§1985:IV.4.2.2.1 SR1); the COBOL words LENGTH, RANDOM and SUM "may not be used as
    /// a system-name or as a user-defined word regardless of context" (SR2). From 2002 both are system-names (§2023:8.3.2.3.1) and
    /// "Reserved words shall not be used as system-names or user-defined words" (§2023:8.3.2.4.1). The verdict is the one reserved-word
    /// table's, of the edition under compile (<see cref="ReservedWordSet.RejectsAt"/>), so a word reserved at 2023 and not at 85 is a legal
    /// text-name at 85. Only a name written as a COBOL word is recorded (<c>CopyNameUse</c>): a literal is no word and is never asked.
    /// Reported at the name, once per distinct word, like every §2023:8.9 report.</summary>
    public static void CheckCopyNames(EditionContext context, ReservedWordSet reserved)
    {
        var edition = context.Edition;
        HashSet<string>? flagged = null;
        foreach (var use in context.CopyNames)
        {
            string word = CobolNames.UpperFold(use.Name);
            if (!reserved.RejectsAt(word, edition.Year) || !(flagged ??= []).Add(word)) continue;
            using var _ = context.At(context.CursorOf(use));
            string kind = use.IsLibraryName ? "library-name" : "text-name";
            ReportReservedWord(edition, context, reserved, word,
                $"'{CobolKeywords.Spelling(use.Name)}' is a reserved word in COBOL-{edition.Year} and cannot be the {kind} of a COPY statement: "
                + (edition.CopyNamesAreUserDefinedWords
                    ? $"a {kind} is a user-defined word, and reserved words form disjoint sets with user-defined words "
                      + "(§1985:IV.4.2.2.1 SR1, SR2; §1985:IV.4.2.2.1.1)"
                    : $"a {kind} is a system-name, and reserved words shall not be used as system-names ({edition.CiteRuleFrom2002("§2002:8.3.1.1 SR1", "§2023:8.3.2.4.1", y2014: "§2014:8.3.1.1")})"));
        }
    }

    /// <summary>The one report of a reserved word written as a user-defined word or a system-name (§2023:8.9; COBOL0901):
    /// the code, the severity (the
    /// word's own reservation interval through the one edition policy) and the clause, whichever stage found the word, a tree walk's word
    /// (<see cref="FlagReservedUserWord"/>) or a COPY statement's name (<see cref="CheckCopyNames"/>). The caller has asked
    /// <see cref="ReservedWordSet.RejectsAt"/> and the once-per-word question, and owns the sentence; the Citation is the edition's one
    /// citation of the prohibition, <see cref="EditionInfo.ReservedWordProhibitionRule"/>, which the sentence prints too.</summary>
    private static void ReportReservedWord(EditionInfo edition, IDiagnosticSink sink, ReservedWordSet reserved, string word, string message,
        RelaxedRule? relaxed = null)
    {
        var severity = EditionSeverityPolicy.For(reserved.UserWordVerdictAt(word, edition.Year), edition);
        var refusal = new EditionDiagnostic(EditionCodes.ReservedWord, severity, "edition-reserved-word", message, "", edition.ReservedWordProhibitionRule)
            { ToleratedByPermissive = severity == DiagnosticSeverity.Warning };
        sink.Report(relaxed is null ? refusal : refusal.Under(relaxed, edition));
    }
}
