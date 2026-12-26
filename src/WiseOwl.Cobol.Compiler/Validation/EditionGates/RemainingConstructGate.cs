// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Validation.EditionGates;

/// <summary>The gate of every grammar fragment that has no gate of its own yet.</summary>
internal sealed class RemainingConstructGate(ConformanceWalk walk, ReservedWordSet reservedWords, CobolWordsMap cobolWords, ClientWrittenTokens clientWritten) : ConstructGate(walk)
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

    // Which cobolWord token TYPES are checked POSITION-BLIND: IDENTIFIER occurrences are ALWAYS genuine words (the lexer
    // didn't tokenize them), and they carry the whole newly-reserved payload (the Annex-E 2023 additions lex as IDENTIFIER).
    // The six EC-band tokens are ALSO checked everywhere: §2023:8.9-reserved since 2002 (except the context-sensitive
    // STATEMENT, inert in the table), and their keyword uses parse through dedicated statement rules, never a name slot. The
    // REMAINING allowlisted tokens (the screen/report/OPTIONS bands: COL, COLUMN, AUTO, …) are checked POSITION-AWARE: the
    // permissive grammar can bind their KEYWORD occurrences into optional entry-name slots (RW104A binds the report COLUMN
    // clause's keyword into the report-group entry-name slot), so a position-blind check would refuse conforming CCVS-85
    // programs. They reject only in a position provably a user-word use (IsProvableUserWordPosition).
    private static readonly HashSet<int> CheckedTokenTypes =
    [
        CobolLexer.IDENTIFIER,
        CobolLexer.RAISE, CobolLexer.RAISING, CobolLexer.RESUME,
        CobolLexer.CONDITION, CobolLexer.EC, CobolLexer.STATEMENT,
        // The 2023 logical-operator words (the W3 XOR regating, VCR rows 32/41): admitted to cobolWord as
        // user words below 2023; their keyword occurrences parse through the operator alternative, never a
        // name slot — so, like the EC band, they are position-safe to check everywhere.
        CobolLexer.XOR, CobolLexer.EXCLUSIVE_OR,
        // The 2002 boolean operators (ISO §2023:8.7.2): user words at 85, funnel-0901'd at ≥2002. Their keyword
        // occurrences parse only through the booleanExpression tiers, never a name slot — position-safe.
        CobolLexer.B_AND, CobolLexer.B_OR, CobolLexer.B_XOR, CobolLexer.B_NOT,
        // The 2002 GROUP-USAGE clause word (ISO §2023:13.18.29): a user word at 85, funnel-0901'd at ≥2002.
        // Its keyword occurrence parses only through groupUsageClause, never a name slot — position-safe.
        CobolLexer.GROUP_USAGE,
        // The 2002 file-sharing §2023:8.9-reserved words (SHARING/RETRY/UNLOCK): user words at 85, 0901'd ≥2002.
        // Keyword occurrences parse only through the gated sharing/lock rules, never a name slot.
        CobolLexer.SHARING, CobolLexer.RETRY, CobolLexer.UNLOCK,
        // The X3.23-1985 notInGrammar 85-acceptance words (VCR Table 7 rows 7.15–7.18): '85-reserved, user
        // words at later editions per the §2023:8.9 table (RERUN/ENTER free ≥2002, DEBUGGING ≥2014, the rest
        // ≥2023). Their keyword occurrences parse through dedicated rules, never a name slot.
        CobolLexer.FACTORY,   // §2023:11.4 (2002+): keyword slots are factoryParagraph/END FACTORY/FACTORY OF only — position-blind safe
        CobolLexer.OVERRIDE,  // §2023:11.7 (2002+): the METHOD-ID attribute slot is a direct token — position-blind safe
        CobolLexer.GET, CobolLexer.PROPERTY, CobolLexer.INTERFACE,   // §2023:11.6/§2023:11.7/§2023:13.18.42 (2002+): keyword slots are direct tokens — position-blind safe. IMPLEMENTS is §2023:8.10 context-sensitive: NEVER here.
        CobolLexer.PROTOTYPE, // §2023:11.5 (2002+): the keyword occurs only in the functionIdParagraph `IS PROTOTYPE` tail — a direct token, never a name slot — position-blind safe
        CobolLexer.CONSTANT,  // §2023:13.10/§2023:13.18.15 (2002+): keyword slots are the constantEntryBody head and `CONSTANT RECORD` — direct tokens, never a name slot — position-blind safe
        CobolLexer.AS,        // §2023:13.10 (2002+): the sole keyword slot is the constantEntryBody `AS` — a direct token, never a name slot — position-blind safe
        CobolLexer.PROGRAM_POINTER,  // §2023:13.18.60 (2002+): the sole keyword slot is the programPointerUsage head — a direct token — position-blind safe
        CobolLexer.FUNCTION_POINTER, // §2023:13.18.60 (2014+): the sole keyword slot is the functionPointerUsage head — a direct token — position-blind safe
        CobolLexer.RERUN, CobolLexer.ENTER, CobolLexer.EVERY, CobolLexer.CLOCK_UNITS,
        CobolLexer.DEBUGGING, CobolLexer.REFERENCES, CobolLexer.PROCEDURES,
    ];

    /// <summary>COBOL1567 for a COBOL word longer than the edition lets one be (§2023:8.3.2.1), once a distinct word.</summary>
    private void CheckWordLength(Antlr4.Runtime.IToken word)
    {
        string raw = word.Text;
        int max = CobolWordRule.MaxLength(Edition.Year);   // ONE ceiling — the directive stages share it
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
    /// The §2023:8.9 reserved-word funnel: every user-defined word reaches the tree through the <c>cobolWord</c> rule — IDENTIFIER
    /// plus the allowlisted context-keyword tokens — so ONE text-based check here covers 2023-new words that lex as IDENTIFIER
    /// (COMMIT, FINALLY, …) AND the EC-band tokens the 2023 edition reserves (RAISE/RAISING/RESUME/CONDITION/EC). The grammar stays
    /// a permissive superset ("legal user word at every edition"); this gate enforces per edition: position-blind for
    /// <see cref="CheckedTokenTypes"/>, position-AWARE for every other allowlisted context keyword
    /// (<see cref="IsProvableUserWordPosition"/>). Only high-confidence rows reject (<see cref="ReservedWordSet.RejectsAt"/>);
    /// severity routes through <see cref="EditionSeverityPolicy"/> (error strict / warning permissive, the 0901 band row).
    /// </summary>
    private void CheckCobolWord(CobolParserCore.CobolWordContext ctx)
    {
        // §2023:8.3.2.1 word-length ceiling — a COBOL word is "not more than 63 characters" at COBOL-2023; the
        // limit was 31 in 2002/2014 and 30 in 1985 (E.3.3 item 11: a 2023 RELAXATION — the OPPOSITE direction
        // from a new-feature introduction gate, so it is NOT a 0900 construct). Fire below 2023 for 32–63-char
        // words, and at EVERY edition for >63 (a hard cap). Checked for every COBOL word regardless of role
        // (reserved words are all short — only user-defined words reach the limit); deduped per distinct word.
        // A word the CLIENT wrote into an expansion's text (an actual, the renamed header) is the written tree's to judge, where the
        // client wrote it: this walk of the expansion's text must not report it again at the EXPANDS entry.
        if (clientWritten.Contains(ctx.Start)) return;
        CheckWordLength(ctx.Start);
        // §2023:8.3.2.1's OTHER half — the word CHARACTER SET (fix-queue R02; the underscore's 2002 gate, the extended
        // letters' 2002 gate and Annex B.3) — is asked of every word the LEXER produced, in
        // WordCharacterScreen (Frontend), not here: this funnel walks the parse tree and so never ran on a source
        // that does not parse.
        if (!CheckedTokenTypes.Contains(ctx.Start.Type) && !VersionConformancePass.IsProvableUserWordPosition(ctx))
            return;
        string word = CobolNames.UpperFold(ctx.Start.Text);
        // A BARE word argument of a function reference may be a §15 PHRASE WORD (FIND-STRING ANYCASE,
        // CONVERT HEX/NAT/ANUM/BYTE, MODULE-NAME CURRENT/ACTIVATING/NESTED/STACK/TOP-LEVEL, …) — a use OF
        // the reserved word, not a user-defined-word use (§2023:8.4.3.2.3 SR8 + the per-function §15 argument
        // rules; the EXCEPTION-OBJECT precedent below). The position is NOT provable: only the sole-word
        // shape skips — a subscripted/qualified/compound argument is provably an operand and stays
        // funneled, and a genuine data-item collision is still caught at its DECLARATION slot.
        if (VersionConformancePass.IsBareFunctionArgumentWord(ctx))
            return;
        // ⛔ NO KEYWORD SLOT IS EXEMPTED HERE, AND THE ABSENCE IS THE DESIGN. This method
        // carries no LADDER of `ctx.Parent is …Context` arms (ENTRY-CONVENTION, CALL AS NESTED, the SPECIAL-NAMES
        // LOCALE clause, ALPHABET IS LOCALE, PICTURE LOCALE, CHARACTER CLASSIFICATION) or ancestor walk over
        // SET LOCALE — each would say "this cobolWord is the general format's own keyword, not a name". A keyword
        // standing where its format prints it is a use OF the word (ISO §2023:5.2.2 / §2023:5.2.3), outside §2023:8.3.2.1 SR1
        // entirely; but a list of the places that happens is exactly what forgets `SORT … WITH DUPLICATES IN ORDER`.
        // Those keywords parse as `formatWord` — IDENTIFIER, never cobolWord —
        // so this funnel does not meet them BY CONSTRUCTION, and the next general format that spells a keyword by
        // text needs no C# here (`FormatWordDriftTests` fails if it borrows cobolWord instead).
        // ⚠ A ladder would also be WRONG in two slots: it would exempt ENTRY-CONVENTION's entry-convention-name-1 and the
        // LOCALE clause's external-locale-name-1, which are SYSTEM-NAMES (§2023:8.3.2.3.1) — and §2023:8.3.2.1 SR1 forbids
        // a reserved word as a system-name exactly as it does as a user-defined word. They reach the funnel.
        // What remains below is not position-keyed.
        // EXCEPTION-OBJECT ANYWHERE INSIDE A STATEMENT is a reference to the PREDEFINED OBJECT REFERENCE
        // (§2023:8.4.3.6), never a user-defined word: §2023:8.4.3.6.3 SR2 declares the name ("implicitly described as
        // class object and category object reference, as an external data item, and as a universal object
        // reference") and the §2023:8.9 reservation is exactly what makes the reference unambiguous — a program
        // CANNOT have defined a word with this spelling, so there is no user-defined word to complain about.
        // ⛔ THIS IS NOT A POSITION WALK (an `objectReference` / SET-statement ancestor), which would be a
        // THIRD opinion about what the name is, narrowed to the one statement that could bind it — so
        // `MOVE U TO EXCEPTION-OBJECT` and `IF EXCEPTION-OBJECT = NULL` would each draw "'EXCEPTION-OBJECT' is a
        // reserved word and cannot be used as a user-defined word" beside "'EXCEPTION-OBJECT' is not
        // defined", a pair of contradictory falsehoods. The RESOLVER knows the register
        // (ReferenceResolver → ExceptionObjectPlace) and the receiving chokepoint screens §2023:8.4.3.6.3 SR1, so
        // every statement position is bound by rule and the funnel has nothing to add.
        // A DECLARATION still keeps the funnel: the walk stops at the enclosing statement, and a data
        // description entry has none — which is what must reject `01 EXCEPTION-OBJECT PIC X.`
        if (OoBinder.OoIsExceptionObject(ctx.Start.Text, _cobolWords))
            for (Antlr4.Runtime.RuleContext? a = ctx.Parent; a is not null; a = a.Parent)
                if (a is CobolParserCore.StatementContext)
                    return;
        // A DEBUG-* occurrence INSIDE A STATEMENT is a reference to the X3.23-1985 DEBUG-ITEM REGISTER family, never a
        // user-defined word (§1985:XV.1.3.2: "The names of the subordinate data items in DEBUG-ITEM are also reserved
        // words"; VCR Table 7 row 7.17). The binder rules on every such reference: inside a debugging section under WITH
        // DEBUGGING MODE it resolves to a DebugRegisterPlace; anywhere else it is §1985:XV.3.2.3 SR11's violation, reported
        // once as COBOL6442 (NameResolution, StatementBinder). Without the mode a debugging section's body is a comment
        // and never gets here. Flagging it here as well told the user a reserved word was misused as a user-defined word,
        // beside the binder's report (kb/Work PB7396).
        // ⛔ ONLY AS A REFERENCE: a DECLARATION (`02 DEBUG-NAME PIC X.`) has no enclosing statement and keeps the
        // funnel, because DEBUG-NAME and its family are reserved at COBOL-85: the register
        // exempts the reference, never a user-defined word of the same spelling.
        if (word.StartsWith("DEBUG-", StringComparison.Ordinal))
            for (Antlr4.Runtime.RuleContext? a = ctx.Parent; a is not null; a = a.Parent)
                if (a is CobolParserCore.StatementContext)
                    return;
        // A RESERVE's word is barred from the user-defined words alone (§2023:7.3.10.4 GR5), so a system-name may be it.
        if (VersionConformancePass.IsSystemNamePosition(ctx) && _cobolWords.Reserved.Contains(word)) return;
        FlagReservedUserWord(word, ctx.Start);
    }

    /// <summary>⛔ THE ONE §2023:8.9 reserved-word report — both checks that can meet a user-defined word call it, so the
    /// message, the code, the once-per-word suppression and the severity have a
    /// single definition.
    /// <para>The severity routes through the ONE policy and the VERDICT is COMPUTED from the word's own
    /// reservation interval, never asserted here. Hard-coding <c>Removed</c> would make <c>--permissive</c> accept a
    /// RE-RESERVED word (RECEIVE, END-RECEIVE) as a user-defined word at COBOL-85, where the '85
    /// communication module reserves it and no conforming '85 program could contain one — a not-yet-introduced construct gets
    /// no migration leniency.</para></summary>
    /// <para><paramref name="word"/> is the Annex C fold the reservation is looked up by and the once-per-word key;
    /// <paramref name="token"/> is the word's token. Its spelling (<c>CobolKeywords.Spelling</c> of the SOURCE's extent,
    /// <c>WrittenSource.Of</c>: the letters the source writes, the basic ones upper-cased; a synonym the lexer retyped to its
    /// original's keyword token carries the original's text) is read only once the word is rejected, so a
    /// word the funnel accepts allocates nothing; the message names it (a word
    /// a <c>&gt;&gt;COBOL-WORDS RESERVE</c> made reserved, written <c>CAFÉ</c>, was named by its fold, <c>'CAFé'</c>).</para>
    /// <para>⛔ A KEYWORD TOKEN IS ASKED OF <see cref="ReservedWordSet.KeywordToken"/>, NOT OF THE SET'S DE-RESERVATIONS.
    /// The lexer's retype has already applied the directive to it: a de-reserved word is an
    /// <c>IDENTIFIER</c>, and a synonym (EQUATE literal-2, SUBSTITUTE literal-5) is its original's keyword token carrying the
    /// original's text, the original the synonym STANDS FOR and so is reserved with (ISO §2023:7.3.10.4 GR2,
    /// GR4; §2023:8.3.2.1 SR1). The suppression of a SUBSTITUTE'd original (literal-4, a user-defined word now, GR4) is the
    /// right answer for the word the source writes as an <c>IDENTIFIER</c> and the wrong one for the synonym that replaced
    /// it: asking it of the original's text read <c>01 RCV</c> after <c>SUBSTITUTE "RECEIVE" BY "RCV"</c> as a user word.
    /// The view keeps the RESERVE layer (GR5), which names words the lexer may well have a token for (REMARKS, PACKED).
    /// The parser's gate reads the generated table through the same once-only rule
    /// (<c>CobolParserCoreBase.userWordHere</c>).</para>
    /// <para>A synonym the gate ADMITTED (<c>--permissive</c> restoring the pre-removal reading of a word §2023:8.9 took away) is
    /// an <c>IDENTIFIER</c> whose text is still the original's, and is the same synonym: when the suppression alone is what
    /// stops the original rejecting, the source's own spelling says whether the token is the freed original or its synonym
    /// (<see cref="CobolWordsMap.SynonymOf"/>). The common case allocates nothing.</para>
    private void FlagReservedUserWord(string word, Antlr4.Runtime.IToken token)
    {
        var reserved = token.Type == CobolLexer.IDENTIFIER && !IsSynonymOfAFreedWord(word, token)
            ? _reservedWords : _reservedWords.KeywordToken;
        if (!reserved.RejectsAt(word, Edition.Year) || !(_flaggedWords ??= []).Add(word)) return;
        VersionConformancePass.ReportReservedWord(Edition, Sink, reserved, word,
            ReservedWordSet.UserWordViolationMessage(CobolKeywords.Spelling(WrittenSource.Of(token)), _cobolWords, Edition.Year));
    }

    /// <summary>True when <paramref name="token"/>, an <c>IDENTIFIER</c> whose Annex C fold is <paramref name="word"/>, is the
    /// SYNONYM of a word this compilation group's suppression freed (SUBSTITUTE literal-4 to literal-5) rather than the freed
    /// word itself: only a suppressed word §2023:8.9 reserves can be asked, so the source spelling is read for it alone.</summary>
    private bool IsSynonymOfAFreedWord(string word, Antlr4.Runtime.IToken token)
        => !_reservedWords.RejectsAt(word, Edition.Year) && _reservedWords.KeywordToken.RejectsAt(word, Edition.Year)
           && _cobolWords.SynonymOf(CobolKeywords.Spelling(WrittenSource.Of(token))) is not null;

    /// <summary>The generated <c>reservedGatedWord</c> rule keeps a reservation-gated
    /// word parseable in a USER-DEFINED-WORD slot (a declaration, or a procedure-name reference) at the editions where
    /// §2023:8.9 reserves it, precisely so this funnel can NAME the word — it bypasses cobolWord entirely, so the §2023:8.9
    /// check must meet it here.
    /// <para>⛔ SLOT-LIST-FREE AND WORD-LIST-FREE BY CONSTRUCTION. The check hangs on the SHARED RULE, not on
    /// the slots that use it: every use of <c>reservedGatedWord</c> is a user-defined-word slot by construction (the
    /// rule exists only to re-admit a word §2023:8.9 forbids as a user-defined word, so its presence in the tree IS
    /// the §2023:8.3.2.1 rule-1 violation), which is why <c>dataName</c>, <c>programName</c> and <c>procedureName</c> all
    /// get their 0901 from this one check, and why the next such slot needs no C# at all. Every alternative of the rule is a
    /// SINGLE token, so the subrule's own text IS the word.</para>
    /// <para>FILLER is deliberately NOT reached: it is a separate <c>dataName</c> alternative, and not a
    /// user-defined word at all.</para>
    /// <para>The one SYSTEM-NAME slot that offers the rule, <c>computerName</c>, takes it only where §2023:8.9
    /// leaves the word free (<c>gatedWordFreeHere</c>), so it never reaches this gate; §2023:8.3.2.1 SR1 bars a reserved word
    /// from a system-name too, so the check would be right there as well.</para></summary>
    private void CheckReservedGatedWord(CobolParserCore.ReservedGatedWordContext ctx)
    {
        FlagReservedUserWord(CobolNames.UpperFold(ctx.GetText()), ctx.Start);
    }
}
