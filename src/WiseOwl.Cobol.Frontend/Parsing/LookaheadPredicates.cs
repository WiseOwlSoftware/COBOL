// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>The predicates that tell two readings apart by the tokens ahead alone: no edition and no declared name decides one. A
/// predicate type of the parser (<see cref="CobolParserCoreBase.Lookahead"/>); the grammar's predicate actions call it.</summary>
internal sealed class LookaheadPredicates(CobolParserCoreBase parser)
{
    private ITokenStream TokenStream => parser.TokenStream;

    /// <summary>A coded character set of the ALPHABET clause's FOR NATIONAL branch is ahead: UCS-4, UTF-8 or UTF-16 directly after
    /// NATIONAL [IS] (§2023:12.3.7.2). The FOR ALPHANUMERIC branch prints none of them, and there the word is a user-defined one
    /// (§2023:8.10).</summary>
    internal bool codedCharacterSetAhead()
        => parser.Words.wordAhead("UCS-4", "UTF-8", "UTF-16")
           && TokenStream.LT(TokenStream.LT(-1)?.Type == CobolParserCore.IS ? -2 : -1)?.Type == CobolParserCore.NATIONAL;

    /// <summary>The BYTES ahead is the RECORD clause's own word and no FROM integer: <c>RECORD VARYING BYTES DEPENDING ON D</c>
    /// (§2023:13.18.43.2), where the edition has it as a context-sensitive word (§2023:8.10). A TO or a second size word after it leaves
    /// the keyword reading incomplete, so the integer slot takes the word and <see cref="CobolParserCoreBase.ExitRule"/> refuses it by name.</summary>
    internal bool recordSizeWordAhead()
        => TokenStream.LA(1) == CobolParserCore.BYTES && parser.ContextWords.ContextWordOf(TokenStream.LT(1)) is not null
           && TokenStream.LA(2) is not (CobolParserCore.TO or CobolParserCore.BYTES or CobolParserCore.CHARACTERS);

    /// <summary>The APPLY COMMIT clause is ahead (§2023:12.4.6.3.2). COMMIT is a required word of it, and the clause is the first of
    /// the I-O-CONTROL paragraph, so an APPLY with no COMMIT after it is a user-defined word (§2023:8.10): a file-name of a SAME
    /// clause's list or an operand of the APPLY COMMIT clause itself.</summary>
    internal bool applyCommitAhead()
        => TokenStream.LA(1) == CobolParserCore.APPLY && TokenStream.LA(2) == CobolParserCore.COMMIT;

    /// <summary>One of the OBJECT-COMPUTER paragraph's own clauses starts here — the PROGRAM COLLATING SEQUENCE
    /// clause, whose optional words leave it able to open on PROGRAM, COLLATING or SEQUENCE, the CHARACTER
    /// CLASSIFICATION clause via <see cref="LocalePredicates.classificationAhead"/> (both ISO §2023:12.3.6.2), or one of the two
    /// X3.23-1985 clauses ISO 2002 deleted, MEMORY SIZE and SEGMENT-LIMIT.
    /// <para>⛔ THE ONE PLACE THAT ANSWERS "IS THIS A CLAUSE OR A COMPUTER-NAME?". It steers
    /// whether to enter the optional <c>computer-name-1</c> slot: a clause may open on the bare WORD
    /// CLASSIFICATION, MEMORY or SEGMENT-LIMIT, none of which has a token type a `~(…)` set could exclude. The
    /// '85 clauses belong here too so that a name-less <c>OBJECT-COMPUTER. MEMORY SIZE 8 WORDS.</c> parses as the
    /// clause and draws its named edition gates, instead of binding MEMORY as the computer name and failing at
    /// SIZE.</para>
    /// </summary>
    internal bool objectComputerClauseAhead()
        => TokenStream.LT(1) is { } t
           && (t.Type is CobolParserCore.PROGRAM or CobolParserCore.COLLATING or CobolParserCore.SEQUENCE
               || parser.Locale.classificationAhead() || memorySizeAhead() || segmentLimitAhead());

    /// <summary>X3.23-1985 <c>MEMORY [SIZE] integer-1 {WORDS | CHARACTERS | MODULES}</c> — the word MEMORY followed by
    /// the SIZE token or by integer-1 (SIZE is an optional word on the printed §1985:VI.4.4.2 format).
    /// A left-edge predicate; the second-token check keeps a computer named MEMORY a computer-name,
    /// since no other OBJECT-COMPUTER clause opens on an integer.</summary>
    internal bool memorySizeAhead()
        => parser.Words.Word(TokenStream.LT(1), "MEMORY")
           && TokenStream.LT(2)?.Type is CobolParserCore.SIZE or CobolParserCore.INTEGERLIT;

    /// <summary>The MEMORY SIZE clause's unit word — WORDS or MODULES (CHARACTERS is a lexer token and is
    /// matched by the grammar directly).</summary>
    internal bool memoryUnitAhead()
        => parser.Words.Word(TokenStream.LT(1), "WORDS") || parser.Words.Word(TokenStream.LT(1), "MODULES");

    /// <summary>The NOT here is the LOGICAL operator of a negated abbreviated relation: §1985:VI.6.3.3
    /// GRL2.1 makes NOT part of the relational operator when the word after it is GREATER, &gt;, LESS, &lt;, EQUAL or =,
    /// and GRL2.2 makes it the logical operator otherwise. A NOT followed by NOT is therefore the LOGICAL operator, and the
    /// second NOT is read by the same rule against the word after IT: <c>NOT NOT &lt; C</c> is the logical NOT of the
    /// abbreviated relation <c>NOT &lt; C</c>, as <c>NOT IS NOT &lt; C</c> is. The left-edge predicate of
    /// <c>succeedingCondition</c>'s <c>negatedAbbreviatedRelation</c> alternative; whether an abbreviated relation actually
    /// follows is the grammar's question, not this one's (<c>NOT NOT C</c>, two logical operators, parses as none: §1985:VI.6.3.2.3
    /// "the pair 'NOT NOT' is not permissible"), and the form is refused from 2002 by its construct gate.</summary>
    internal bool logicalNotBeforeRelationalOperator()
        => TokenStream.LA(1) == CobolParserCore.NOT
           && TokenStream.LA(2) is not (CobolParserCore.GREATER or CobolParserCore.GT or CobolParserCore.LESS
               or CobolParserCore.LT or CobolParserCore.EQUAL or CobolParserCore.EQUALS);

    /// <summary>X3.23-1985 <c>SEGMENT-LIMIT IS segment-number</c> (§1985:XVI.2.3.2; IS optional) — the word SEGMENT-LIMIT followed
    /// by IS or by the integer. The second-token check is what lets the clause follow PROGRAM COLLATING
    /// SEQUENCE IS alphabet-name-1, whose optional alphabet-name-2 slot asks <see cref="objectComputerClauseAhead"/>, and keeps
    /// a word SEGMENT-LIMIT with neither after it (a computer-name, or an alphabet-name where the word is not reserved) a name.</summary>
    internal bool segmentLimitAhead()
        => parser.Words.Word(TokenStream.LT(1), "SEGMENT-LIMIT")
           && TokenStream.LT(2)?.Type is CobolParserCore.IS or CobolParserCore.INTEGERLIT;

    /// <summary>The §2023:12.3.8.2 class-specifier / interface-specifier EXPANDS phrase is ahead.
    /// EXPANDS is a §2023:8.10 context-sensitive word ("class-specifier and interface-specifier of the REPOSITORY
    /// paragraph"), never reserved, so it is read as TEXT — the LOCALE / STEP discipline. Not edition-gated: the
    /// phrase can only follow a CLASS / INTERFACE specifier, whose own introduction gate answers below 2002, and
    /// no other repository entry begins with a user-defined word, so there is no '85 reading to protect.</summary>
    internal bool expandsAhead() => parser.Words.Word(TokenStream.LT(1), "EXPANDS");

    /// <summary>OCCURS … STEP integer-3 — the word in the STEP position spells STEP and an integer follows (ISO
    /// §2023:13.18.38.2 Format 3, the report-writer OCCURS: <c>OCCURS [ integer-1 TO ] integer-2 TIMES [ DEPENDING ON
    /// data-name-1 ] [ STEP integer-3 ]</c>).
    /// <para>STEP is a §2023:8.10 CONTEXT-SENSITIVE word ("OCCURS clause"), never reserved, so — like LOCALE and
    /// ATTRIBUTE — it is read as TEXT rather than given a lexer token: a token would have to be added to the
    /// generated <c>DataNameTokens</c> set to keep <c>STEP (1)</c> subscripting a user item named STEP, and that
    /// set is derived from the §2023:8.9 RESERVED word table, which STEP is not in.</para>
    /// <para>The integer lookahead is what makes the predicate safe: nothing else in an OCCURS clause is a bare
    /// user word followed by an integer literal or by a constant-name (§2023:13.10.3 SR2 — integer-3 is an integer-n
    /// position), so a data item legitimately named STEP can still be the DEPENDING operand or an
    /// ASCENDING KEY: the phrase is attempted only after the bound, TIMES and DEPENDING operand, and every
    /// clause that can follow it opens with a reserved word.</para></summary>
    internal bool occursStepAhead()
        => parser.Words.Word(TokenStream.LT(1), "STEP")
           && TokenStream.LT(2) is { } n && (IsIntegerToken(n) || n.Type == CobolLexer.IDENTIFIER);

    /// <summary>True when the token is an unsigned integer literal — the STEP-phrase lookahead's second half.</summary>
    private static bool IsIntegerToken(IToken t)
        => t.Text.Length > 0 && Array.TrueForAll(t.Text.ToCharArray(), char.IsAsciiDigit);

    /// <summary>SET screen-name-1 ATTRIBUTE … (ISO §2023:14.9.39.2 Format 6 — Annex A.4.2 item 24) —
    /// a LEFT-EDGE predicate (LT(1) is the SET token itself): true when the word ATTRIBUTE stands somewhere in
    /// the receiver position, i.e. after a bounded walk over screen-name-1 and any qualifiers.
    /// <para>ATTRIBUTE is a §2023:8.10 CONTEXT-SENSITIVE word ("SET statement"), never reserved, so it is not a lexer
    /// token — the same reason ORDER and LOCALE are read as text here.</para>
    /// <para>⛔ NOT EDITION-GATED, the ORDER TABLE precedent. `SET x ATTRIBUTE …` has no other reading at any
    /// edition: Format 1 requires TO, Format 2 requires UP/DOWN BY, and a bare `SET x y` is not a SET at all — so
    /// there is no COBOL-85 reading to protect, and recognizing the shape everywhere is what lets the gate of the
    /// format (set-screen-attribute-2002, COBOL0900) replace a raw parse error below 2002.</para></summary>
    internal bool setAttributeAhead()
    {
        for (int i = 2; i <= 12; i++)
        {
            var t = TokenStream.LT(i);
            if (t is null || t.Type == TokenConstants.EOF || t.Type == CobolLexer.DOT) return false;
            if (parser.Words.Word(t, "ATTRIBUTE")) return i > 2;   // i == 2 would mean SET *with no receiver*
        }
        return false;
    }

    /// <summary>⛔ <c>INVALID WHEN</c> AFTER A VALUE CLAUSE IS THE CONTENT-VALIDATION PHRASE ONLY ON A LEVEL-88 ENTRY — the predicate on
    /// <c>valueClause</c>'s format-5 tail. ISO §2023:13.18.63.3 SR33: "Formats 3 and 5 may be specified only when the level-number of the
    /// subject of the entry is 88", and §2023:13.18.31.2 prints the INVALID clause as <c>INVALID WHEN condition-1</c>, a clause of the
    /// validation-clauses group any other entry may write after its VALUE clause. So on an entry that is not level 88 the words are the
    /// INVALID clause, its one conforming reading; any other spelling of the phrase (<c>IS INVALID</c>, <c>VALID</c>) stays the phrase,
    /// which the data binder refuses by SR33 (COBOL2167). Read-only, so safe in prediction.</summary>
    internal bool contentValidationPhraseHere()
    {
        if (TokenStream.LA(1) != CobolLexer.INVALID || TokenStream.LA(2) != CobolLexer.WHEN) return true;
        for (RuleContext? c = parser.Context; c is not null; c = c.Parent)
            if (c is CobolParserCore.DataDescriptionEntryContext entry)
                return entry.levelNumber().Value() == 88;
        return true;
    }

    /// <summary>⛔ A GATED WORD IS A DATA-NAME ONLY WHERE IT WRITES NO HEADER — the predicate on
    /// <c>dataName</c>'s <c>reservedGatedWord</c> alternative, the one way a keyword token reaches the name. <c>01</c> with its
    /// period forgotten and then <c>LOCAL-STORAGE SECTION.</c> holds a word the name slot admits, and read as the name it left
    /// the parse at SECTION, past the header, reporting a clause of an entry "for 'LOCAL-STORAGE'". No format follows a
    /// data-name with SECTION or DIVISION (<see cref="ParserGrammarFacts.ClosesAHeader"/>; <c>ReadingParsesFollowDriftTests</c> pins it on the
    /// FOLLOW set), so no conforming source loses a reading: the parse stops at the word, where the missing period (ISO
    /// §2023:13.16.2 ends the entry with a separator period) is the report and the recovery. Read-only, so safe in prediction.</summary>
    internal bool noHeaderWrittenHere() => !ParserGrammarFacts.ClosesAHeader(TokenStream.LA(2));

    /// <summary>
    /// Predicate for the bare (adjective-less) INSPECT TALLYING count phrase. An ALL or
    /// LEADING adjective is transitive across the operands that follow it (ISO 1989:1985
    /// 14.9.22 GR 10), so "FOR LEADING ""S"" ""S"" ""T""" lists three operands under one
    /// counter. But an identifier followed by FOR is the NEXT tallying counter (§2023:14.9.22.2 writes
    /// <c>identifier-2 FOR</c>), not a transitive operand. Returning false there stops the count-phrase
    /// repetition so the identifier begins a new inspectTallyingItem instead of being swallowed as a pattern.
    /// <para>⛔ THE WHOLE REFERENCE, NOT ITS FIRST TOKEN. The test is not <c>LA(2) != FOR</c>, which
    /// sees the token after the first one only: a SUBSCRIPTED, QUALIFIED or REFERENCE-MODIFIED next counter
    /// (<c>C(1) FOR</c>, <c>M OF G FOR</c>) has <c>(</c> or <c>OF</c> at LA(2), so it would be taken as one more
    /// operand of the previous counter and its FOR clause re-attached to THAT counter — a silent wrong count at every
    /// edition. The scan steps over the reference's own extent — each qualifier (<c>OF|IN word</c>) and each
    /// parenthesised subscript / reference-modification group, which opens with the REF_LPAREN the lexer gives a '('
    /// after a name (or, for a modifier after a subscript list, a plain LPAREN) and closes at its matching paren —
    /// and asks whether FOR follows. A literal or figurative operand has no such extent, so it is still bare.</para></summary>
    internal bool IsBareInspectOperand()
    {
        // A phrase ADJECTIVE begins the NEXT phrase — `ALL "B"` after `ALL "A"` is a new ALL phrase, never the
        // figurative constant ALL "B" as one more operand (which SR3 bars from literal-1 anyway).
        if (BeginsInspectPhrase(TokenStream.LA(1))) return false;
        int t = 2;   // LA(1) is the candidate operand's first token
        while (true)
        {
            int k = TokenStream.LA(t);
            // The reference's own subscript / reference-modification group: REF_LPAREN after the name, LPAREN for a
            // modifier after a subscript list. A function-argument list (FNARG_LPAREN) belongs to a
            // function-identifier, which is never a tallying counter, so it begins no extent this scan steps over —
            // but inside the group every paren flavour nests, so all three count.
            if (k is CobolLexer.REF_LPAREN or CobolLexer.LPAREN)
            {
                int depth = 1;
                for (t++; depth > 0 && TokenStream.LA(t) != TokenConstants.EOF; t++)
                {
                    int u = TokenStream.LA(t);
                    if (u is CobolLexer.LPAREN or CobolLexer.FNARG_LPAREN or CobolLexer.REF_LPAREN) depth++;
                    else if (u is CobolLexer.RPAREN or CobolLexer.FNARG_RPAREN or CobolLexer.REF_RPAREN) depth--;
                }
                continue;
            }
            if ((k == CobolLexer.OF || k == CobolLexer.IN) && TokenStream.LA(t + 1) != TokenConstants.EOF) { t += 2; continue; }
            break;
        }
        return TokenStream.LA(t) != CobolLexer.FOR;
    }

    /// <summary>The words that begin an INSPECT tallying / replacing PHRASE (§2023:14.9.22.2): the adjectives, which are
    /// reserved words and so can never be the first token of a bare operand — except that ALL also begins the
    /// figurative constant <c>ALL literal</c>, which is what makes the test necessary.</summary>
    private static bool BeginsInspectPhrase(int token) =>
        token is CobolLexer.ALL or CobolLexer.LEADING or CobolLexer.CHARACTERS or CobolLexer.FIRST or CobolLexer.TRAILING;

    /// <summary>Predicate for a bare (adjective-less) INSPECT REPLACING pair — the operands AFTER the first under one
    /// ALL / LEADING / FIRST adjective (§2023:14.9.22.4 GR16, transitive). A pair begins with an operand, and an
    /// adjective (or CHARACTERS) begins the NEXT item, so the pair loop ends there. Without this an
    /// <c>ALL "A" BY "Z" ALL "B" BY "Y"</c> would read the second ALL as the figurative constant <c>ALL "B"</c>
    /// starting one more pair.</summary>
    internal bool IsBareInspectReplacingPair() => !BeginsInspectPhrase(TokenStream.LA(1));

    /// <summary>
    /// The DISPLAY directive's <c>PARAMETER compilation-variable-name-1</c> operand (ISO §2023:7.3.12.2): the
    /// word PARAMETER followed by a word. PARAMETER is a word of the lexer (a compiler-directive word, §2023:8.12, so never a
    /// compilation-variable-name, §2023:7.3.11.3 SR1), told apart here by its text. Read-only over the token stream
    /// (<see cref="Antlr4.Runtime.ITokenStream.LA"/>).
    /// </summary>
    internal bool parameterPhraseAhead()
        => TokenStream.LT(1) is { Type: CobolLexer.IDENTIFIER } word
           && CobolKeywords.Same(word.Text, "PARAMETER")
           && TokenStream.LA(2) == CobolLexer.IDENTIFIER;

    /// <summary>The discriminator of every position whose operand may be a boolean expression (a selection subject or object of
    /// EVALUATE, an activation or function argument, a compile-time operand): is the operand ahead one
    /// (<see cref="BooleanExpressionLookahead"/>)? The <c>booleanExpression</c> rule's leaf is <c>valueOperand</c> and so
    /// matches every operand; the predicate gives it only those that are boolean expressions by their own tokens. It asks no
    /// edition: a boolean expression below COBOL-2002 parses so that the introduction gate can name it.</summary>
    internal bool boolExprAhead() => BooleanExpressionLookahead.AtExpression(TokenStream);

    /// <summary><see cref="boolExprAhead"/> for a relation or simple condition, whose boolean expression may stand on either
    /// side of the relational operator: <c>A = B B-AND C</c> is a boolean relation (§2023:8.8.4.2.2 Format 2).</summary>
    internal bool boolRelationAhead() => BooleanExpressionLookahead.AtRelation(TokenStream);

    /// <summary>Are the next <paramref name="count"/> tokens ONE character-string — each starting at the character
    /// after the previous one's last (no space, no hidden-channel token between them)? The comma-decimal literals
    /// <c>123,45</c> and <c>,45</c> are assembled from tokens (§2023:8.3.3.3.2), and a space before the comma begins a
    /// NEW character-string (§2023:8.3.5). A left-edge predicate, so it steers prediction.</summary>
    internal bool tokensAreContiguous(int count) => TokensAreContiguousFrom(1, count);

    /// <summary>Does the comma decimal <c>,45</c> begin here: a comma, its digits directly after it, and no integer directly before
    /// it? The comma of <c>1,45</c> is inside the one character-string its integer begins (§2023:8.3.5 SR2: a comma that no space
    /// follows is no separator), so where a clause took that integer for its operand the comma begins no literal.</summary>
    internal bool leadingCommaDecimalAhead() =>
        TokensAreContiguousFrom(1, 2) && TokenSpan.IntegerHeadOfTheCommaDecimalAt(TokenStream, TokenStream.LT(1)) is null;

    /// <summary>Is the next character-string a SIGNED integer literal — a '+' or '-' with the integer's digits directly after
    /// it (§2023:8.3.3.3.2 SR2: a sign "shall appear as the leftmost character of the literal")? The <c>integerLiteral</c>
    /// rule parses such a sign only so that the one integer-n screen refuses it by its rule. The predicate
    /// asks for the digits too, so a position that expects an integer-n and meets anything else (<c>RESERVE AREAS</c>) admits
    /// no sign there, and its refusal still names what it expects as before: an integer literal.</summary>
    internal bool signedIntegerAhead() =>
        TokenStream.LA(1) is CobolLexer.PLUS or CobolLexer.MINUS && TokenStream.LA(2) == CobolLexer.INTEGERLIT
        && TokensAreContiguousFrom(1, 2);

    /// <summary><see cref="tokensAreContiguous"/> for the <paramref name="count"/> tokens starting at
    /// <c>LT(<paramref name="first"/>)</c>.</summary>
    private bool TokensAreContiguousFrom(int first, int count) => TokenSpan.TokensAreContiguous(TokenStream, first, count);

    /// <summary>⛔ A NUMERIC LITERAL THAT AN ARITHMETIC OPERATOR STANDS BEFORE OR AFTER IS NOT A STANDALONE ARGUMENT
    /// (decision R59). Every USING-argument list (CALL §2023:14.9.4.2, INVOKE §2023:14.9.23.2, the inline
    /// method invocation §2023:8.4.3.4.2) prints the keyword-less operand brace
    /// <c>{ arithmetic-expression-1 | boolean-expression-1 | identifier | literal | OMITTED }</c>, and an
    /// argument list is juxtaposition, so <c>5 + 1</c> is either the ONE expression <c>5 + 1</c> or the two
    /// arguments <c>5</c> and <c>+ 1</c>. The operator tokens of the default lexer mode carry no spacing, but a
    /// sign separated from its digits is not a literal at all (§2023:8.3.3.3.2 SR2 — it "shall appear as the leftmost
    /// character of the literal") and an arithmetic operator is "preceded by a space and followed by a space"
    /// (§2023:8.7.1), so a <c>+ 1</c> after an operand is the binary operator, never a new argument: the expression
    /// wins. For the same reason a separated sign that BEGINS an argument is the unary operator that "any arithmetic expression may be preceded by"
    /// (§2023:8.8.1.1), and <c>- 20</c> and <c>- 20 + 1</c> are one expression each. The test is on the LITERAL arm because a literal is one token (two or three for the
    /// comma-decimal forms) and the scan over it is exact; an identifier is not scanned at all — the
    /// <c>arithmeticExpression</c> arm simply precedes the <c>dataReference</c> arm's territory, which the
    /// grammar does not name in these lists (the binder recovers the sole identifier, GR8 of §2023:14.9.4.4).
    /// A left-edge predicate, so it steers prediction. Read-only over the token stream.</summary>
    internal bool numericExpressionAhead()
    {
        int i = 1;
        // The literal's OWN sign is contiguous with its digits; a separated sign is the operator of an expression
        // that starts here, which the literal alternative cannot carry.
        if (TokenStream.LA(i) is CobolLexer.PLUS or CobolLexer.MINUS)
        {
            if (!TokensAreContiguousFrom(i, 2)) return true;
            i++;
        }
        // In a list region of the lexer the literal and its own sign are one token.
        int width = i == 1 && TokenStream.LA(1) is (CobolLexer.SIGNED_INTEGERLIT or CobolLexer.SIGNED_DECIMALLIT)
            ? 1 : TokenSpan.NumericLiteralWidth(TokenStream, i);
        return width != 0
            && TokenStream.LA(i + width) is CobolLexer.PLUS or CobolLexer.MINUS or CobolLexer.STAR
                or CobolLexer.SLASH or CobolLexer.POWER;
    }

    /// <summary>Whether the ALL at the head of a list item begins a figurative constant whose next word says so: a literal of
    /// class alphanumeric, boolean or national (§2023:8.3.3.6.2 Format 6), or a figurative-constant word (Formats 1 to 5). ZERO beside an
    /// arithmetic operator (<c>ZERO_ARITH</c>) is an operand of an expression, which leaves ALL the subscript it was. A left-edge
    /// predicate, so it steers prediction. Read-only over the token stream.</summary>
    internal bool allFigurativeAhead() =>
        TokenStream.LA(1) == CobolLexer.ALL
        && TokenStream.LA(2) is CobolLexer.STRINGLIT or CobolLexer.HEXLIT or CobolLexer.BOOLLIT or CobolLexer.NATLIT
            or CobolLexer.ZERO or CobolLexer.ZEROS or CobolLexer.ZEROES or CobolLexer.SPACE or CobolLexer.SPACES
            or CobolLexer.HIGH_VALUE or CobolLexer.HIGH_VALUES or CobolLexer.LOW_VALUE or CobolLexer.LOW_VALUES
            or CobolLexer.QUOTE_ or CobolLexer.QUOTES;

    /// <summary>
    /// COBOL-2002 RETRY-phrase forward detector (ISO §2023:14.7.9) for the OPEN clause, where the phrase sits inside the
    /// <c>openFileSpec+</c> file-name list and <c>RETRY</c> is a legal §2023:8.9 user-defined word below 2002. Returns
    /// true only when the tail after RETRY is UNAMBIGUOUSLY a retry phrase — it contains a numeric count
    /// (<c>n TIMES</c> | <c>FOR? n SECONDS</c>): an integer can never be a file name, so RETRY must be the phrase
    /// keyword, AND at least one further file-name token remains before the sentence terminator (<c>openFileSpec+</c>
    /// stays satisfiable). <c>RETRY FOREVER</c> (FOREVER is a §2023:8.10 user-legal word) and a bare <c>RETRY name</c> are
    /// genuinely ambiguous below 2002, so they return false and DEFER to <see cref="EditionWordPredicates.editionHasRetryPhrase"/> — below 2002 they parse as
    /// file names (INV-1 continuity), never a wrong edition claim (fail-safe: a missed gate degrades to a neutral
    /// parse error). The other five RETRY sites name their file BEFORE the phrase, so they carry no ambiguity and
    /// are bind-gated directly (no forward detect needed). Read-only over the token stream — safe for ANTLR's
    /// repeated prediction calls.
    /// </summary>
    internal bool retryPhraseAhead()
    {
        if (TokenStream.LA(1) != CobolLexer.RETRY) return false;
        bool sawNumber = false;
        for (int i = 2; i <= 24; i++)
        {
            switch (TokenStream.LA(i))
            {
                // A numeric literal in the count position (n TIMES | FOR? n SECONDS) — the ambiguity-free signal.
                case CobolLexer.INTEGERLIT:
                case CobolLexer.DECIMALLIT:
                case CobolLexer.FLOATLIT:
                case CobolLexer.COMMA_FLOATLIT:
                case CobolLexer.SIGNED_INTEGERLIT:
                case CobolLexer.SIGNED_DECIMALLIT:
                    sawNumber = true;
                    break;
                // The numeric retry tail closes here — it is the phrase ONLY if a count was seen and a further
                // candidate file-name token still remains for openFileSpec+.
                case CobolLexer.TIMES:
                case CobolLexer.SECONDS:
                    if (!sawNumber) return false;
                    int next = TokenStream.LA(i + 1);
                    return next != CobolLexer.DOT && next != TokenConstants.EOF;
                // FOREVER is user-legal (ambiguous); a boundary means no numeric tail was found. Defer to editionHasRetryPhrase().
                case CobolLexer.FOREVER:
                case CobolLexer.DOT:
                case TokenConstants.EOF:
                    return false;
            }
        }
        return false;
    }

    /// <summary>
    /// The Format-3 PERFORM WHEN operand-list CONTINUATION stop-set (design §1.3 / §1.6): the context-sensitive
    /// verbs that are <c>cobolWord</c>s (so they would otherwise be annexed as a spurious exception-name /
    /// file-name) yet ALSO lead a dispatcher statement (imperative-statement-2). Only PARSE is left, carried
    /// anticipatorily (a future statement verb). RESUME/RAISE/VALIDATE/UNLOCK/SEND/RECEIVE/COMMIT/ROLLBACK/ENTER/GET
    /// are left out: each is RESERVATION-GATED, so it is never a <c>cobolWord</c> alternative at all — it
    /// reaches a name slot only as the IDENTIFIER the token-level gate retypes a DECLARED free word to, and then it
    /// IS a name and annexing it is right.
    /// Pure reserved verbs (MOVE, ADD, DISPLAY, IF, PERFORM…) are NOT cobolWords, so the <c>cobolWord</c> grammar
    /// element itself stops the loop at them — no entry needed. The Format-3 phrase keywords FINALLY / OTHER /
    /// COMMON are likewise not cobolWords (FINALLY is a pure reserved keyword; OTHER/COMMON always were), so they
    /// stop the loop naturally too — no entry here. Completeness is enforced by <c>WhenOperandAheadDriftTests</c>.
    /// Single source of truth: the predicate iterates this array.
    /// </summary>
    internal static readonly int[] WhenOperandStopTokens =
    {
        CobolLexer.PARSE,
    };

    /// <summary>
    /// True when LT(1) MAY continue a Format-3 WHEN operand list — i.e. it is not one of
    /// <see cref="WhenOperandStopTokens"/>. Gates only the CONTINUATION of the operand list (the first operand
    /// after WHEN / WHEN EXCEPTION is taken unconditionally), so a WHEN body's leading verb cannot be annexed as
    /// a spurious operand. (ISO §2023:14.9.28.2 Format 3; design §1.2–§1.5.)
    /// </summary>
    internal bool whenOperandAhead()
    {
        int la1 = TokenStream.LA(1);
        foreach (int stop in WhenOperandStopTokens)
            if (la1 == stop) return false;
        return true;
    }
}
