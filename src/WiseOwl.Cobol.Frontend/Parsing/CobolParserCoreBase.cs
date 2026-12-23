// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Atn;
using Antlr4.Runtime.Dfa;
using Antlr4.Runtime.Misc;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// Base class for the ANTLR-generated CobolParserCore.
/// Provides semantic predicates for paragraph detection.
/// </summary>
public closed class CobolParserCoreBase : Parser
{
    /// <summary>
    /// The targeted edition (rearch P2.7): the SINGLE source of the dialect year the parser's edition reads
    /// consult (ending the pre-P2 triple-sourcing across the parser base, the frontend, and the compiler).
    /// Defaults to COBOL-85 (strict) — the level the NIST CCVS corpus targets; the front end sets it explicitly,
    /// both axes, for every real parse.
    /// <para>⛔ WRITE-ONLY OUTSIDE THE PARSER (DESIGN §1.1, D7). The getter is
    /// <c>protected</c>: the parser reads the edition only through its own members and grammar predicates, each a
    /// site the verdict adjudicated (<c>EditionReadDriftTests</c>). A listener, pass or driver reading
    /// <c>parser.Edition</c> would be an edition read no inventory sees, so the compiler refuses it.</para>
    /// </summary>
    public EditionInfo Edition { protected get; set; } = EditionInfo.Of(85);

    /// <summary>
    /// The compilation group's <c>&gt;&gt;COBOL-WORDS</c> overrides (ISO §2023:7.3.10), set by the frontend beside
    /// <see cref="Edition"/>. <b>The parser needs it because several of its predicates classify a word by
    /// TEXT</b> — LOCALE, ORDER, CLASSIFICATION, ATTRIBUTE and the LC_ categories are §2023:8.9/§2023:8.10 words that are
    /// deliberately NOT lexer tokens, so the lexer's <c>CobolWordsRewriter.Plan</c> retype cannot reach them and a raw text
    /// comparison here is inert to the directive in both directions: an EQUATEd synonym would not steer the
    /// prediction (legal source rejected) and an UNDEFINE'd word would still steer it (the user's data-name
    /// silently eaten). Every such comparison goes through <see cref="Canonical"/>; .
    /// </summary>
    public CobolWordsMap CobolWords { get; set; } = CobolWordsMap.Empty;

    /// <summary>The canonical COBOL word <paramref name="written"/> denotes under this group's directives, or
    /// null when the directive de-reserved it (ISO §2023:7.3.10.4 GR3/GR4 — it is a user-defined word now, and no
    /// syntax that requires the keyword may recognize it). Delegates to the ONE rule,
    /// <see cref="CobolWordsMap.Resolve"/>. Allocation-free and branch-cheap on the overwhelmingly common
    /// no-directive path, because these run inside ANTLR's speculative prediction.</summary>
    /// <remarks>Takes a word the caller already knows is a plain spelling (a keyword literal passed by the
    /// grammar, never token text) - token text goes through <see cref="Word"/>, which knows whether the
    /// lexer's retype already resolved it.</remarks>
    private string? Canonical(string? written)
        => written is null ? null
         : CobolWords.Resolve(written);   // the keyword spelling, directive or none: Resolve spells it

    [EditionDerived] protected bool is85()   => Edition.Has(85);
    [EditionDerived] protected bool is2002() => Edition.Has(2002);
    [EditionDerived] protected bool is2014() => Edition.Has(2014);
    [EditionDerived] protected bool is2023() => Edition.Has(2023);

    /// <summary>The OBJECT-COMPUTER CHARACTER CLASSIFICATION clause is ahead (ISO §2023:12.3.6.2).
    /// CLASSIFICATION is not a lexer token (a plain word at COBOL-85), so the clause is recognized by the text of
    /// its one REQUIRED word — printed folio 285 underlines CLASSIFICATION and leaves CHARACTER plain, making
    /// CHARACTER an optional word (§2023:5.2.3).
    /// <para>⛔ A LEFT-EDGE PREDICATE. It is not asserted after the CHARACTER token is matched,
    /// which would be sound only while CHARACTER is mandatory: a predicate reached mid-alternative does not steer
    /// prediction, it throws once the alternative has been committed to. With CHARACTER optional the rule can
    /// open on an ordinary word, so this reads BOTH spellings from the left edge — <c>CHARACTER CLASSIFICATION
    /// …</c> and a bare <c>CLASSIFICATION …</c>.</para>
    /// <para>⚠ IT DEMANDS THE CLAUSE CONTINUE: it steers the name slots, and <c>OBJECT-COMPUTER. CLASSIFICATION.</c> names a
    /// computer at COBOL-85, which has no such clause. From 2002 the word is a keyword at that position (§2023:8.10), and
    /// <see cref="ExitRule"/> refuses the name the slot took. That shape check is
    /// the same one <see cref="localeClauseAhead"/> uses to keep off the '85 switch entry.</para></summary>
    protected bool classificationAhead()
    {
        int i = Word(TokenStream.LT(1), "CHARACTER") ? 2 : 1;
        if (!Word(TokenStream.LT(i), "CLASSIFICATION")) return false;
        return TokenStream.LT(i + 1) is { } next && next.Type is not (CobolParserCore.DOT or Antlr4.Runtime.TokenConstants.EOF);
    }

    /// <summary>The left edge of <c>characterClassificationClause</c>: the clause is ahead (<see cref="classificationAhead"/>), or its
    /// word stands where the paragraph's general format still permits the clause. The clause stands within choice indicators, so it is
    /// written at most once (§2023:5.2.6.4), and in a paragraph that has it CLASSIFICATION is a user-defined word: a second
    /// locale-name or alphabet-name-2.</summary>
    protected bool classificationClauseHere()
        => classificationAhead()
           || Word(TokenStream.LT(Word(TokenStream.LT(1), "CHARACTER") ? 2 : 1), "CLASSIFICATION") && !ClassificationClauseWritten();

    /// <summary>Has the OBJECT-COMPUTER paragraph its CHARACTER CLASSIFICATION clause already, before the next token? The first
    /// CLASSIFICATION that no word introducing an alphabet-name or a locale-name precedes heads it.</summary>
    private bool ClassificationClauseWritten()
    {
        for (int back = 1; TokenStream.LT(-back) is { Type: not CobolParserCore.OBJECT_COMPUTER } word; back++)
            if (Word(word, "CLASSIFICATION")
                && TokenStream.LT(-back - 1)?.Type is not (CobolParserCore.SEQUENCE or CobolParserCore.IS or CobolParserCore.ALPHANUMERIC
                    or CobolParserCore.NATIONAL))
                return true;
        return false;
    }

    /// <summary>A coded character set of the ALPHABET clause's FOR NATIONAL branch is ahead: UCS-4, UTF-8 or UTF-16 directly after
    /// NATIONAL [IS] (§2023:12.3.7.2). The FOR ALPHANUMERIC branch prints none of them, and there the word is a user-defined one
    /// (§2023:8.10).</summary>
    protected bool codedCharacterSetAhead()
        => wordAhead("UCS-4", "UTF-8", "UTF-16")
           && TokenStream.LT(TokenStream.LT(-1)?.Type == CobolParserCore.IS ? -2 : -1)?.Type == CobolParserCore.NATIONAL;

    /// <summary>The BYTES ahead is the RECORD clause's own word and no FROM integer: <c>RECORD VARYING BYTES DEPENDING ON D</c>
    /// (§2023:13.18.43.2), where the edition has it as a context-sensitive word (§2023:8.10). A TO or a second size word after it leaves
    /// the keyword reading incomplete, so the integer slot takes the word and <see cref="ExitRule"/> refuses it by name.</summary>
    protected bool recordSizeWordAhead()
        => TokenStream.LA(1) == CobolParserCore.BYTES && ContextWordOf(TokenStream.LT(1)) is not null
           && TokenStream.LA(2) is not (CobolParserCore.TO or CobolParserCore.BYTES or CobolParserCore.CHARACTERS);

    /// <summary>The interface-names the REPOSITORY paragraphs parsed so far declare (the action of <c>repositoryEntry</c>).</summary>
    private readonly HashSet<string> _interfaceNames = new(StringComparer.Ordinal);

    protected void declareInterfaceName(IToken? name)
    {
        if (name?.Text is { } text) _interfaceNames.Add(CobolNames.UpperFold(text));
    }

    /// <summary>The left edge of the object-view's ONLY. The format prints ONLY after object-class-name-1 and not after
    /// interface-name-1 (§2023:8.4.3.5.2), and the grammar reads both as one word, so after a declared interface-name a program's own
    /// data item ONLY is the next argument (§2023:8.10). Where the program declares no such item the word stays with the view, and the
    /// binder refuses it by name.</summary>
    protected bool objectViewOnlyHere()
        => !(_declaredNames?.Contains("ONLY") ?? false) || TokenStream.LT(-1)?.Text is not { } viewed
           || !_interfaceNames.Contains(CobolNames.UpperFold(viewed));

    /// <summary>The APPLY COMMIT clause is ahead (§2023:12.4.6.3.2). COMMIT is a required word of it, and the clause is the first of
    /// the I-O-CONTROL paragraph, so an APPLY with no COMMIT after it is a user-defined word (§2023:8.10): a file-name of a SAME
    /// clause's list or an operand of the APPLY COMMIT clause itself.</summary>
    protected bool applyCommitAhead()
        => TokenStream.LA(1) == CobolParserCore.APPLY && TokenStream.LA(2) == CobolParserCore.COMMIT;

    /// <summary>One of the OBJECT-COMPUTER paragraph's own clauses starts here — the PROGRAM COLLATING SEQUENCE
    /// clause, whose optional words leave it able to open on PROGRAM, COLLATING or SEQUENCE, the CHARACTER
    /// CLASSIFICATION clause via <see cref="classificationAhead"/> (both ISO §2023:12.3.6.2), or one of the two
    /// X3.23-1985 clauses ISO 2002 deleted, MEMORY SIZE and SEGMENT-LIMIT.
    /// <para>⛔ THE ONE PLACE THAT ANSWERS "IS THIS A CLAUSE OR A COMPUTER-NAME?". It steers
    /// whether to enter the optional <c>computer-name-1</c> slot: a clause may open on the bare WORD
    /// CLASSIFICATION, MEMORY or SEGMENT-LIMIT, none of which has a token type a `~(…)` set could exclude. The
    /// '85 clauses belong here too so that a name-less <c>OBJECT-COMPUTER. MEMORY SIZE 8 WORDS.</c> parses as the
    /// clause and draws its named edition gates, instead of binding MEMORY as the computer name and failing at
    /// SIZE.</para>
    /// </summary>
    protected bool objectComputerClauseAhead()
        => TokenStream.LT(1) is { } t
           && (t.Type is CobolParserCore.PROGRAM or CobolParserCore.COLLATING or CobolParserCore.SEQUENCE
               || classificationAhead() || memorySizeAhead() || segmentLimitAhead());

    /// <summary>X3.23-1985 <c>MEMORY [SIZE] integer-1 {WORDS | CHARACTERS | MODULES}</c> — the word MEMORY followed by
    /// the SIZE token or by integer-1 (SIZE is an optional word on the printed §1985:VI.4.4.2 format).
    /// A left-edge predicate; the second-token check keeps a computer named MEMORY a computer-name,
    /// since no other OBJECT-COMPUTER clause opens on an integer.</summary>
    protected bool memorySizeAhead()
        => Word(TokenStream.LT(1), "MEMORY")
           && TokenStream.LT(2)?.Type is CobolParserCore.SIZE or CobolParserCore.INTEGERLIT;

    /// <summary>The MEMORY SIZE clause's unit word — WORDS or MODULES (CHARACTERS is a lexer token and is
    /// matched by the grammar directly).</summary>
    protected bool memoryUnitAhead()
        => Word(TokenStream.LT(1), "WORDS") || Word(TokenStream.LT(1), "MODULES");

    /// <summary>The next token spells the context word <paramref name="word"/> — a word a general format names that
    /// is no lexer token and is never reserved (§2023:8.9), so it arrives as an IDENTIFIER and is recognized by its TEXT
    /// through the one <see cref="Word"/> funnel (>>COBOL-WORDS applied). Written as the LEFT-EDGE predicate of a
    /// one-word rule (e.g. <c>dynamicLengthPrefixedWord : {wordAhead("PREFIXED")}? IDENTIFIER</c>), which is where
    /// a predicate steers prediction rather than throwing (the dynamic-length-structure-clause).</summary>
    protected bool wordAhead(string word) => Word(TokenStream.LT(1), word);

    /// <summary>The NOT here is the LOGICAL operator of a negated abbreviated relation: §1985:VI.6.3.3
    /// GRL2.1 makes NOT part of the relational operator when the word after it is GREATER, &gt;, LESS, &lt;, EQUAL or =,
    /// and GRL2.2 makes it the logical operator otherwise. A NOT followed by NOT is therefore the LOGICAL operator, and the
    /// second NOT is read by the same rule against the word after IT: <c>NOT NOT &lt; C</c> is the logical NOT of the
    /// abbreviated relation <c>NOT &lt; C</c>, as <c>NOT IS NOT &lt; C</c> is. The left-edge predicate of
    /// <c>succeedingCondition</c>'s <c>negatedAbbreviatedRelation</c> alternative; whether an abbreviated relation actually
    /// follows is the grammar's question, not this one's (<c>NOT NOT C</c>, two logical operators, parses as none: §1985:VI.6.3.2.3
    /// "the pair 'NOT NOT' is not permissible"), and the form is refused from 2002 by its construct gate.</summary>
    protected bool logicalNotBeforeRelationalOperator()
        => TokenStream.LA(1) == CobolParserCore.NOT
           && TokenStream.LA(2) is not (CobolParserCore.GREATER or CobolParserCore.GT or CobolParserCore.LESS
               or CobolParserCore.LT or CobolParserCore.EQUAL or CobolParserCore.EQUALS);

    /// <summary>The cd-names the communication sections parsed so far declare. A data division precedes its
    /// procedure division, and an action never runs during prediction, so a name is here by the time a statement can name it.</summary>
    private readonly HashSet<string> _communicationNames = new(StringComparer.Ordinal);

    /// <summary>The action of the <c>cdName</c> rule: record the name it just matched.</summary>
    protected void declareCommunicationName(IToken? name)
    {
        if (name?.Text is { } text) _communicationNames.Add(CobolNames.UpperFold(text));
    }

    /// <summary>Whether the word after the current token (SEND) is a declared cd-name, the one reading of <c>SEND x FROM y</c>
    /// no parse alternative can make: it is ISO/IEC 1989:2002 A.2.6.1 Format 1 when x is a cd-name and the 2023 format
    /// (§2023:14.9.38.2) otherwise. A literal LEFT-EDGE predicate over LT(2), so ANTLR may evaluate it from an enclosing rule.</summary>
    protected bool communicationNameFollows() =>
        _communicationNames.Count > 0 && TokenStream.LT(2)?.Text is { } word && _communicationNames.Contains(CobolNames.UpperFold(word));

    /// <summary>X3.23-1985 <c>SEGMENT-LIMIT IS segment-number</c> (§1985:XVI.2.3.2; IS optional) — the word SEGMENT-LIMIT followed
    /// by IS or by the integer. The second-token check is what lets the clause follow PROGRAM COLLATING
    /// SEQUENCE IS alphabet-name-1, whose optional alphabet-name-2 slot asks <see cref="objectComputerClauseAhead"/>, and keeps
    /// a word SEGMENT-LIMIT with neither after it (a computer-name, or an alphabet-name where the word is not reserved) a name.</summary>
    protected bool segmentLimitAhead()
        => Word(TokenStream.LT(1), "SEGMENT-LIMIT")
           && TokenStream.LT(2)?.Type is CobolParserCore.IS or CobolParserCore.INTEGERLIT;

    /// <summary>How many tokens before a context-sensitive word the reading of its construct starts at the earliest
    /// (<see cref="ContextWordConstruct"/>): the longest run a format prints before a keyword a name can stand for is a few words, and an
    /// EVALUATE with thousands of statements before its last WHEN is not read again for each word of it.</summary>
    private const int MaxTokensBeforeAContextWord = 128;

    /// <summary>⛔ THE ONE PLACE A CONTEXT-SENSITIVE WORD READ AS A NAME IS HELD TO ISO §2023:8.10: "If a context-sensitive word is
    /// used where the context-sensitive word is permitted in the general format, the word is treated as a keyword; otherwise it is treated
    /// as a user-defined word". The grammar offers the word as a name in every name slot, so where the keyword reading of a
    /// construct does not parse the prediction takes the name: <c>COLUMN CENTER.</c> with a constant CENTER would be column 5. Every
    /// <c>cobolWord</c> the parse completes comes here; a word of the edition's list whose construct permits the keyword at that very
    /// position (<see cref="ResimulationWalk.TakesAsKeyword"/>) is refused, and in every other position it stays a name. No word and no
    /// position is listed: the grammar and the edition's table hold both.</summary>
    public override void ExitRule()
    {
        try { HoldNameToItsFormat(); }
        finally { base.ExitRule(); }   // a refusal of the speculative pass is thrown, and each rule it leaves still ends
    }

    private void HoldNameToItsFormat()
    {
        if (Context is CobolParserCore.CobolWordContext { exception: null, Start: { } word } && ContextWordOf(word) is { } entry
            && !ErrorHandler.InErrorRecoveryMode(this) && ContextWordConstruct(word) is { } construct
            && ResimulationWalk.TakesAsKeyword(this, construct, word, t => ContextWordOf(t) is not null))
        {
            // The speculative SLL pass reports nothing: it bails, and the authoritative pass reads the source again.
            if (ErrorHandler is BailErrorStrategy) throw new ParseCanceledException();
            NotifyParseError(word, new ParseError(Diagnostics.DiagnosticDescriptors.COBOL9600.Code, ContextWordIsKeywordMessage(word, entry)), null);
        }
    }

    /// <summary>The §2023:8.10 row of the word <paramref name="token"/> spells, where the edition lists it: a synonym a
    /// <c>&gt;&gt;COBOL-WORDS</c> directive made reads as its original, and a word one removed is a user-defined word (§2023:7.3.10.4).</summary>
    private ContextSensitiveWordEntry? ContextWordOf(IToken token) =>
        (token.Type == CobolLexer.IDENTIFIER && !CobolWords.IsEmpty ? CobolWords.Resolve(token.Text) : token.Text) is { } word
            ? ContextSensitiveWords.FindAt(word, Edition)
            : null;

    /// <summary>The outermost rule on the parser's stack, up to the construct that is the word's general format
    /// (<see cref="ParserGrammarFacts.IsFormatRule"/>), that starts within <see cref="MaxTokensBeforeAContextWord"/> of the word; null
    /// where no format holds the word (a paragraph-name).</summary>
    private ParserRuleContext? ContextWordConstruct(IToken word)
    {
        ParserRuleContext? within = null;
        for (var c = Context; c is not null; c = c.Parent as ParserRuleContext)
        {
            if (c.Start is { } start && word.TokenIndex - start.TokenIndex <= MaxTokensBeforeAContextWord) within = c;
            if (ParserGrammarFacts.IsFormatRule(c.RuleIndex)) return within;
        }
        return null;
    }

    private string ContextWordIsKeywordMessage(IToken word, ContextSensitiveWordEntry entry) =>
        $"'{word.Text}' is a keyword here, not a user-defined word: {entry.Word} is a context-sensitive word ({entry.Context}), the general "
        + "format permits the keyword at this position, and what follows does not complete the format with it "
        + $"({Edition.CiteRuleFrom2002("§2002:8.10", "§2023:8.10", y2014: "§2014:8.10")}: \"If a context-sensitive word is used where the "
        + "context-sensitive word is permitted in the general format, the word is treated as a keyword\").";

    private static readonly string[] LocaleCategories =
        ["LC_ALL", "LC_COLLATE", "LC_CTYPE", "LC_MESSAGES", "LC_MONETARY", "LC_NUMERIC", "LC_TIME", "USER-DEFAULT"];

    /// <summary>⛔ THE ONE WORD-TEXT COMPARISON IN THIS CLASS. Every predicate that recognizes a
    /// COBOL word by its spelling calls this, so <c>&gt;&gt;COBOL-WORDS</c> is applied once, for the whole class,
    /// in both directions: an EQUATE/SUBSTITUTE synonym resolves onto the canonical word and steers the same
    /// prediction (§2023:7.3.10.4 GR2/GR4), and an UNDEFINE'd word resolves to null and steers none (GR3). A new
    /// predicate that writes its own <c>string.Equals(token.Text, …)</c> re-opens the defect.
    /// <para>Being the one comparison, it is also the one place that knows WHICH words a predicate tests: while
    /// <see cref="EvaluateTestingWords"/> runs a predicate for a diagnosis, every word compared against the token it
    /// names is recorded.</para></summary>
    private bool Word(IToken? t, string text)
    {
        bool matched = WiseOwl.Cobol.Frontend.Parsing.CobolWordsRewriter.TokenIs(t, text, CobolWords);
        if (_wordsTested is { } tested && t is not null && t.TokenIndex == _wordsTestedAt && Canonical(text) is not null)
            tested.Add((text, matched));
        return matched;
    }

    /// <summary>⛔ THE WORDS A TEXT PREDICATE TESTS, READ BY RUNNING IT. A context word a general
    /// format prints (MEMORY SIZE's WORDS and MODULES, SORT's ORDER, the STRUCTURE of DYNAMIC LENGTH) is no lexer
    /// token, so the ATN shows only the IDENTIFIER edge its predicate guards, and an expected set built from the ATN
    /// cannot name the word. Run <paramref name="predicate"/> (the parser's input already positioned at the token
    /// <paramref name="tokenIndex"/>) and add to <paramref name="tested"/> every word the <see cref="Word"/> funnel
    /// compares against that token, with whether it matched — every word, because a word predicate that fails has
    /// compared the token with each of its words. A word a <c>&gt;&gt;COBOL-WORDS UNDEFINE</c> removed is no keyword
    /// any more and is not recorded. Diagnosis only (<c>CobolErrorStrategy</c>); never called while parsing.</summary>
    internal bool EvaluateTestingWords(Func<bool> predicate, int tokenIndex, List<(string Word, bool Matched)> tested)
    {
        (_wordsTestedAt, _wordsTested) = (tokenIndex, tested);
        try { return predicate(); }
        finally { _wordsTested = null; }
    }

    private int _wordsTestedAt;
    private List<(string Word, bool Matched)>? _wordsTested;

    /// <summary>The next token spells one of <paramref name="words"/> — the LEFT-EDGE predicate of a
    /// <c>formatWord</c> brace alternative: <c>{wordAhead("NESTED")}? formatWord | cobolWord</c>
    /// takes the general format's KEYWORD arm exactly when the word is that keyword, through the one
    /// <see cref="Word"/> comparison (so &gt;&gt;COBOL-WORDS reaches it both ways). The words are LITERAL
    /// arguments at the use site, never a rule parameter: a predicate that reads a parameter is context-dependent
    /// and cannot be evaluated while ANTLR predicts from an enclosing rule.</summary>
    protected bool wordAhead(params string[] words)
    {
        var t = TokenStream.LT(1);
        foreach (var w in words)
            if (Word(t, w)) return true;
        return false;
    }

    /// <summary>True when the token spells one of the §2023:14.9.39 Format-11 locale-category words (LC_… /
    /// USER-DEFAULT), through the <see cref="Word"/> funnel so the directive reaches them.</summary>
    private bool IsLocaleCategory(IToken? t) => Array.Exists(LocaleCategories, c => Word(t, c));

    /// <summary>SET LOCALE {LC_… | USER-DEFAULT} TO … (ISO §2023:14.9.39 Format 11) — a LEFT-EDGE predicate
    /// (LT(1) is the SET token itself): true when LT(2)/LT(3) spell LOCALE and a locale category and LT(4) is TO — the
    /// format's own keywords, plain words reserved 2002+ (§2023:8.9); below 2002 they are user words and a SET of a data
    /// item named LOCALE keeps its '85 reading.</summary>
    [EditionDerived]
    protected bool setLocaleAhead()
    {
        if (!Word(TokenStream.LT(2), "LOCALE")) return false;
        if (TokenStream.LT(3) is not { } cat || !IsLocaleCategory(cat)) return false;
        // The category operand is a SET (choice indicators): LT(3), LT(4), … are categories until the TO (bounded —
        // seven categories exist, so eight words is already malformed and the ordinary SET forms get it).
        int i = 4;
        while (i <= 10 && IsLocaleCategory(TokenStream.LT(i))) i++;
        if (!Word(TokenStream.LT(i), "TO")) return false;
        // ⚠ EDITION-GATED ONLY FOR THE USER-DEFAULT-FIRST SHAPE. `SET LOCALE LC_… TO x` has NO
        // COBOL-85 reading — LC_ALL … LC_TIME carry an underscore, which is not an '85 word character (§2023:8.3.2.1;
        // Constructs.UserWordUnderscore2002) — so the shape is recognized at every edition and the ONE construct gate
        // (set-locale-2002, VisitSetLocaleStatement) answers below 2002 with the explanatory introduction diagnostic
        // instead of "'LOCALE' is not defined". `SET LOCALE USER-DEFAULT TO x` IS a legal '85 Format-1 statement (two
        // receivers named LOCALE and USER-DEFAULT), so that shape keeps its '85 reading below 2002.
        // Keys on the WRITTEN spelling deliberately: the escape is about LEXICAL shape (an underscore is not an
        // '85 word character), so a >>COBOL-WORDS synonym spelled without one correctly falls to the edition test.
        return CobolKeywords.StartsWith(cat.Text, "LC_") || Edition.Has(2002);
    }

    /// <summary>SET identifier-11 TO LOCALE {LC_ALL | USER-DEFAULT} (ISO §2023:14.9.39 Format 12) — a
    /// LEFT-EDGE predicate: scans past identifier-11 (a bounded token walk to the first TO before the statement's
    /// period) and answers true when the two words after TO spell LOCALE and LC_ALL / USER-DEFAULT.</summary>
    protected bool saveLocaleAhead()
    {
        // NOT edition-gated: `SET p TO LOCALE LC_ALL` has no '85 reading (LC_ALL's underscore) and
        // `SET p TO LOCALE USER-DEFAULT` would be a Format-1 SET followed by a stray word — a parse error either way;
        // recognizing the shape everywhere lets the set-save-locale-2002 gate answer below 2002.
        for (int i = 2; i <= 40; i++)
        {
            var t = TokenStream.LT(i);
            if (t is null || t.Type == TokenConstants.EOF || t.Type == CobolLexer.DOT) return false;
            if (Word(t, "TO"))
                return Word(TokenStream.LT(i + 1), "LOCALE")
                    && (Word(TokenStream.LT(i + 2), "LC_ALL") || Word(TokenStream.LT(i + 2), "USER-DEFAULT"));
        }
        return false;
    }

    /// <summary>PICTURE Format 2 (locale) — the word after the picture character-string spells LOCALE (ISO
    /// §2023:13.18.40.2 `PIC IS character-string-1 LOCALE [IS locale-name-1] SIZE IS integer-1`; live at
    ///  T6).
    /// <para>⛔ NOT EDITION-GATED (the ORDER TABLE precedent — <c>orderTableClause</c>): no data description
    /// clause begins with a user-defined word, so at '85 a word LOCALE immediately after a PIC_STRING can begin
    /// nothing else — there is no legal '85 reading to protect (unlike <see cref="localeClauseAhead"/>'s
    /// implementor-switch hazard, which does not exist inside a data description entry). Recognizing the phrase at
    /// every edition is what lets the ONE construct gate (<c>picture-locale-format2-2002</c>) answer below 2002
    /// with the explanatory introduction diagnostic instead of a raw ANTLR error at SIZE.</para></summary>
    protected bool pictureLocaleAhead() => Word(TokenStream.LT(1), "LOCALE");

    /// <summary>The §2023:12.3.8.2 class-specifier / interface-specifier EXPANDS phrase is ahead.
    /// EXPANDS is a §2023:8.10 context-sensitive word ("class-specifier and interface-specifier of the REPOSITORY
    /// paragraph"), never reserved, so it is read as TEXT — the LOCALE / STEP discipline. Not edition-gated: the
    /// phrase can only follow a CLASS / INTERFACE specifier, whose own introduction gate answers below 2002, and
    /// no other repository entry begins with a user-defined word, so there is no '85 reading to protect.</summary>
    protected bool expandsAhead() => Word(TokenStream.LT(1), "EXPANDS");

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
    protected bool occursStepAhead()
        => Word(TokenStream.LT(1), "STEP")
           && TokenStream.LT(2) is { } n && (IsIntegerToken(n) || n.Type == CobolLexer.IDENTIFIER);

    /// <summary>True when the token is an unsigned integer literal — the STEP-phrase lookahead's second half.</summary>
    private static bool IsIntegerToken(IToken t)
        => t.Text.Length > 0 && Array.TrueForAll(t.Text.ToCharArray(), char.IsAsciiDigit);

    // ⛔ `orderTableAhead()` WAS HERE and is DELETED. It read the word pair (ORDER, TABLE) by text
    // only because ORDER had no lexer token — and that missing token was itself the defect: a KEYWORD slot that
    // borrows `cobolWord` is refused by the §2023:8.9 funnel's position-blind IDENTIFIER check, which is what made
    // `SORT … WITH DUPLICATES IN ORDER` a COBOL0901 at every edition from 2002. ORDER is now a token with a
    // `cobol-words.json` nameSlot row (the FORMAT precedent), so `orderTableClause` matches its own two keywords
    // and the funnel's OrderTableClause slot-0 exemption is gone too. The clause stays UNGATED by edition and
    // still precedes `implementorSwitchEntry`; `Grammar/Core/CobolEnvironment.g4` carries the reasons.

    /// <summary>SET screen-name-1 ATTRIBUTE … (ISO §2023:14.9.39.2 Format 6 — Annex A.4.2 item 24) —
    /// a LEFT-EDGE predicate (LT(1) is the SET token itself): true when the word ATTRIBUTE stands somewhere in
    /// the receiver position, i.e. after a bounded walk over screen-name-1 and any qualifiers.
    /// <para>ATTRIBUTE is a §2023:8.10 CONTEXT-SENSITIVE word ("SET statement"), never reserved, so it is not a lexer
    /// token — the same reason ORDER and LOCALE are read as text here.</para>
    /// <para>⛔ NOT EDITION-GATED, the ORDER TABLE precedent. `SET x ATTRIBUTE …` has no other reading at any
    /// edition: Format 1 requires TO, Format 2 requires UP/DOWN BY, and a bare `SET x y` is not a SET at all — so
    /// there is no COBOL-85 reading to protect, and recognizing the shape everywhere is what lets the named
    /// COBOL1707 refusal replace a raw parse error below 2002 as well as above it.</para></summary>
    protected bool setAttributeAhead()
    {
        for (int i = 2; i <= 12; i++)
        {
            var t = TokenStream.LT(i);
            if (t is null || t.Type == TokenConstants.EOF || t.Type == CobolLexer.DOT) return false;
            if (Word(t, "ATTRIBUTE")) return i > 2;   // i == 2 would mean SET *with no receiver*
        }
        return false;
    }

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
    protected bool screenPositionAhead()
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

    /// <summary>
    /// True when a SPECIAL-NAMES entry is the §2023:12.3.7 <c>LOCALE locale-name-1 IS {external-locale-name-1 |
    /// literal-4}</c> clause — an <b>§2023:A.4.9 item 10</b> optional-locale element ("SPECIAL-NAMES paragraph: LOCALE
    /// clause and LOCALE phrases in the ALPHABET clause"), which must be DIAGNOSED as documented non-support
    /// rather than fail as a parse error.
    /// <para>⛔ WHY A TEXT PREDICATE AND NOT A LEXER TOKEN. LOCALE <i>is</i> reserved at 2002+ (§2023:8.9;
    /// <c>reserved-words.json</c> r2002/r2014/r2023), so a token would be defensible — but the intrinsic side
    /// DEPENDS on it arriving as a bare word: <c>IntrinsicBinder.KeywordWordOf</c> detects
    /// <c>LOWER-CASE(x LOCALE …)</c> precisely because the phrase parses as ordinary space-separated arguments.
    /// Tokenizing LOCALE would silently break that already-working diagnostic, so the reservation stays modelled
    /// where the rest of §2023:8.9 lives and this reads the word.</para>
    /// <para>⚠ EDITION-GATED DELIBERATELY. At COBOL-85 LOCALE is NOT reserved (r85 = false), so
    /// <c>SPECIAL-NAMES. LOCALE IS FOO.</c> is a legal implementor-switch entry there and must keep parsing as
    /// one. Below 2002 this returns false and the entry falls through to <c>implementorSwitchEntry</c> unchanged.
    /// </para>
    /// <para>The shape check (a following word, then IS or the value) is what keeps it off that 85 switch entry
    /// even when the predicate is reached: a bare <c>LOCALE IS FOO</c> has no locale-name and is not this clause.
    /// </para>
    /// </summary>
    protected bool localeClauseAhead()
    {
        if (!Word(TokenStream.LT(1), "LOCALE")) return false;
        // LOCALE <locale-name> [IS] <external-locale-name | literal> — the second token is the locale-name, a WORD,
        // so the '85 implementor-switch shapes `LOCALE IS x` / `LOCALE ON|OFF STATUS …` (IS/ON/OFF are tokens) are
        // excluded. ⚠ NOT edition-gated since T1 (it was, because "SPECIAL-NAMES. LOCALE IS FOO." is a
        // legal '85 switch entry — but that shape is excluded HERE by the word test, and `LOCALE FR IS "fr_FR"` has
        // no '85 reading at all): recognizing the clause at every edition is what lets the ONE construct gate
        // (special-names-locale-2002, VisitLocaleClause) answer below 2002 with the explanatory introduction
        // diagnostic instead of a parse error at the clause's own literal — the ORDER TABLE precedent.
        return TokenStream.LT(2) is { } second
            && second.Type != CobolLexer.IS && second.Type != CobolLexer.ON && second.Type != CobolLexer.OFF
            && second.Type != CobolLexer.DOT && second.Type != TokenConstants.EOF
            && !Word(second, "IS");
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
    protected bool reservedHere(string keyword)
        => ReservedWords.Find(CobolKeywords.Spelling(keyword))?.IsReservedAt(Edition.Year) ?? false;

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
        => Canonical(keyword) is { } w
           && (ReservedWords.AdmitsAsKeyword(w, Edition.Year) || CobolLexerWordSet.IsKeywordWhereFree(w));

    /// <summary>⛔ WHETHER THIS EDITION HAS A USER-DEFINED WORD TO PRINT WHERE A FORMAT SPECIFIES A LITERAL.
    /// The word there is a constant-name: ISO §2023:13.10.3 SR2, "Except in a compiler directive, constant-name-1 may be used
    /// anywhere that a format specifies a literal of the class and category of constant-name-1". The parse writes such a
    /// position as a literal-or-word rule (<c>integerOperand</c>, <c>valueTableSubscript</c>) at every edition, but the
    /// constant entry that declares a constant-name is COBOL-2002's (constant-entry-2002), so a COBOL-85 format has no
    /// user-defined word there and a syntax diagnostic may not name one as expected. Diagnosis only
    /// (<c>CobolErrorStrategy</c>); never called while parsing.</summary>
    internal bool PrintsConstantName => ConstructRegistry.IsAvailable(Edition, Constructs.ConstantEntry2002);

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
    internal bool userWordHere(string keyword)
        // ReservedWordSet.Default, not a composed overlay, and the word is NOT resolved through the map: it is the word of a
        // keyword TOKEN, which the lexer's retype has ALREADY resolved against this compilation group's >>COBOL-WORDS
        // directive (a de-reserved word is an IDENTIFIER and never gets here; a synonym carries its original's spelling),
        // exactly as reservedHere reads it, so composing the overlay twice would double-count it. A SUBSTITUTE synonym of a
        // word §2023:8.9 reserves here is therefore reserved here, not a user-defined word (§2023:7.3.10.4 GR4, §2023:8.3.2.1 SR1).
        => ReservedWordSet.Default.AdmitsAsUserWord(CobolKeywords.Spelling(keyword), Edition);

    /// <summary>The reservation-gated words this parse matched in a user-defined-word slot (the generated
    /// <c>reservedGatedWord</c> rule's action, <see cref="gatedDeclaration"/>) that this compile ADMITS as user-defined
    /// words (<see cref="userWordHere"/>) — the input of the token-level §2023:8.9 gate, <see cref="ReservationGateRewriter"/>.
    /// Upper-case, canonical spelling. Cleared by <see cref="Reset"/>, so each parse pass reports its own.</summary>
    internal IReadOnlyCollection<string> FreeGatedDeclarations => (IReadOnlyCollection<string>?)_freeGatedDeclarations ?? [];

    private HashSet<string>? _freeGatedDeclarations;

    /// <summary>The <c>reservedGatedWord</c> action: <paramref name="word"/> was read as a USER-DEFINED WORD — every use
    /// of that rule is a user-defined-word slot (VersionConformancePass.VisitReservedGatedWord relies on the same fact):
    /// a definition slot, or <c>procedureName</c>, whose REFERENCES match the word only where the full-context parse
    /// found no keyword reading of it that parses — the evidence <see cref="NoteGatedOffender"/> takes from a syntax
    /// error, or the computer-name, a system-name slot that offers the rule only where the word is free
    /// (<see cref="gatedWordFreeHere"/>), and a free word is retyped there for the same reason. Recorded only
    /// when §2023:8.9 leaves it free here; where §2023:8.9 reserves it the match stands and the funnel answers COBOL0901.
    /// Actions never run during prediction.</summary>
    protected void gatedDeclaration(IToken? word) => FreeGatedWord(word);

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

    /// <summary>⛔ THE ENTRY-NAME SLOT YIELDS TO THE CLAUSE A RESERVED WORD BEGINS — the
    /// predicate on the optional entry-name of every entry whose name slot admits a reservation-gated word:
    /// <c>dataDescriptionEntry</c>, <c>reportGroupEntry</c>, whose §2023:13.15.2 format prints the same
    /// <c>[ entry-name-clause ]</c> and <c>[ USAGE IS ] { DISPLAY | NATIONAL }</c>, and <c>screenDescriptionEntry</c>
    /// (§2023:13.17.2). Each entry passes the rule that reads the
    /// rest of it as <paramref name="bodyRule"/> (<c>dataDescriptionBody</c>, <c>reportGroupBody</c>, <c>screenDescriptionBody</c>), a rule followed by
    /// the period alone (<c>ReadingParsesFollowDriftTests</c>). ISO §2023:13.16.3 SR4: "If no entry-name clause
    /// is specified, it is as though the filler format of the entry-name clause were specified"; §2023:13.18.60.2 prints
    /// <c>[ USAGE IS ]</c> as optional, so <c>05 NATIONAL PIC N(3).</c> is a conforming unnamed USAGE NATIONAL item
    /// wherever §2023:8.9 reserves NATIONAL — and there §2023:8.3.2.1 SR1) ("Reserved words shall not be used as user-defined
    /// words") leaves the entry-name reading illegal. So the name reading is refused exactly when the lookahead is a
    /// reservation-gated word §2023:8.9 reserves at this edition AND the rest of the entry parses as its clauses; when it
    /// does not (`05 DEFAULT PIC X.`), the name reading stands and the funnel's COBOL0901 names the word.
    /// <para>The test is <see cref="ReservedGatedWord"/>, never <see cref="userWordHere"/>: the migration mode admits a
    /// word an edition ADDED as a user word, but a source conforming to the TARGETED edition has one reading, and
    /// <c>--permissive</c> never changes the meaning of conforming source (`05 BIT PIC 1(8).` under --permissive at
    /// 2023 must not become an 8-byte item named BIT).</para>
    /// <para>The clause reading is asked of the grammar itself (<see cref="ReadingParses"/>), never of a list,
    /// so a context-sensitive word that begins a clause of the entry (<c>05 BELL LINE 1 …</c>, a screen item with no name) is the
    /// clause by §2023:8.10, and every gated word that begins a clause — every USAGE keyword (BINARY-LONG, FLOAT-LONG, PROGRAM-POINTER …),
    /// ALIGNED, BASED, GROUP-USAGE — is covered by construction. It runs only for a context-sensitive word or a gated word
    /// §2023:8.9 reserves here at the head of an entry; the latter conforming source writes only as an unnamed clause.</para></summary>
    protected bool entryNameHere(int bodyRule)
    {
        if (TokenStream.LT(1) is not { } word || ReservedGatedWord(word) is null && !ContextWordBegins(bodyRule, word)) return true;
        if (_entryClauseProbe is { } p && p.Index == word.TokenIndex && p.Rule == bodyRule) return !p.Parses;
        bool parses = ReadingParses(bodyRule);
        _entryClauseProbe = (word.TokenIndex, bodyRule, parses);
        return !parses;
    }

    /// <summary>Is <paramref name="word"/> a context-sensitive word of the edition that <paramref name="rule"/> can begin with as a keyword? The
    /// error productions take any word as a name, so the entry's rest parsing is no answer by itself: <c>01 BELL PIC X.</c> in the
    /// WORKING-STORAGE SECTION is an item named BELL.</summary>
    private bool ContextWordBegins(int rule, IToken word) =>
        word.Type != CobolLexer.IDENTIFIER && ContextWordOf(word) is not null
        && KeywordFollows(Interpreter.atn, Interpreter.atn.ruleToStartState[rule], null, word.Type);

    private (int Index, int Rule, bool Parses)? _entryClauseProbe;

    /// <summary>⛔ <c>INVALID WHEN</c> AFTER A VALUE CLAUSE IS THE CONTENT-VALIDATION PHRASE ONLY ON A LEVEL-88 ENTRY — the predicate on
    /// <c>valueClause</c>'s format-5 tail. ISO §2023:13.18.63.3 SR33: "Formats 3 and 5 may be specified only when the level-number of the
    /// subject of the entry is 88", and §2023:13.18.31.2 prints the INVALID clause as <c>INVALID WHEN condition-1</c>, a clause of the
    /// validation-clauses group any other entry may write after its VALUE clause. So on an entry that is not level 88 the words are the
    /// INVALID clause, its one conforming reading; any other spelling of the phrase (<c>IS INVALID</c>, <c>VALID</c>) stays the phrase,
    /// which the data binder refuses by SR33 (COBOL2167). Read-only, so safe in prediction.</summary>
    protected bool contentValidationPhraseHere()
    {
        if (TokenStream.LA(1) != CobolLexer.INVALID || TokenStream.LA(2) != CobolLexer.WHEN) return true;
        for (Antlr4.Runtime.RuleContext? c = Context; c is not null; c = c.Parent)
            if (c is CobolParserCore.DataDescriptionEntryContext entry)
                return entry.levelNumber().Value() == 88;
        return true;
    }

    /// <summary>⛔ A GATED WORD IS A DATA-NAME ONLY WHERE IT WRITES NO HEADER — the predicate on
    /// <c>dataName</c>'s <c>reservedGatedWord</c> alternative, the one way a keyword token reaches the name. <c>01</c> with its
    /// period forgotten and then <c>LOCAL-STORAGE SECTION.</c> holds a word the name slot admits, and read as the name it left
    /// the parse at SECTION, past the header, reporting a clause of an entry "for 'LOCAL-STORAGE'". No format follows a
    /// data-name with SECTION or DIVISION (<see cref="ClosesAHeader"/>; <c>ReadingParsesFollowDriftTests</c> pins it on the
    /// FOLLOW set), so no conforming source loses a reading: the parse stops at the word, where the missing period (ISO
    /// §2023:13.16.2 ends the entry with a separator period) is the report and the recovery. Read-only, so safe in prediction.</summary>
    protected bool noHeaderWrittenHere() => !ClosesAHeader(TokenStream.LA(2));

    /// <summary>⛔ A FREE GATED WORD IS A COMPUTER-NAME — the predicate on <c>computerName</c>'s
    /// <c>reservedGatedWord</c> arm. A computer-name is a system-name (§1985:VI.4.4.3 SR1), and §2023:8.3.2.1 SR1 bars only a
    /// reserved word from it, so a reservation-gated word §2023:8.9 leaves free at the targeted edition (CLASS-ID at COBOL-85)
    /// is the name; one it reserves (<see cref="ReservedGatedWord"/>, migration-blind) is not, and the optional slot is skipped
    /// for the construct the word heads (<c>OBJECT-COMPUTER.</c> then <c>REPOSITORY.</c> at 2023). Read-only, so safe in
    /// prediction.</summary>
    protected bool gatedWordFreeHere() => ReservedGatedWord(TokenStream.LT(1)) is null;

    /// <summary>Is <paramref name="tokenType"/> SECTION or DIVISION, the word a section or division header writes after its
    /// first word (<c>LINKAGE SECTION</c>, <c>PROCEDURE DIVISION</c>)?</summary>
    internal static bool ClosesAHeader(int tokenType) => tokenType is CobolLexer.SECTION or CobolLexer.DIVISION;

    /// <summary>⛔ A RESERVED WORD IS READ AS A PROCEDURE HEADER'S NAME ONLY WHERE THE HEADER IT WOULD BEGIN IS WRITTEN
    /// — the predicate on the two definition slots, <c>paragraphName</c> (<paramref name="follower"/>
    /// the separator period) and <c>sectionName</c> (the word SECTION). ISO §2023:14.4.3: "A paragraph consists of a
    /// paragraph-name followed by a separator period"; the general formats of §2023:14.2.1 write a section header as
    /// <c>section-name-1 SECTION.</c> A procedure-name is a user-defined word, so a word §2023:8.9 reserves at this edition stands there only as
    /// the §2023:8.3.2.1 SR1 violation ("Reserved words shall not be used as user-defined words or system-names") the funnel
    /// names with COBOL0901, and the source writes that use only where the header follows: <c>END-DISPLAY.</c> and
    /// <c>RECEIVE SECTION.</c> are headers naming a reserved word. Where the header does not follow, the word is its
    /// keyword: <c>END-DISPLAY MOVE 2 TO W-K.</c> at the start of a sentence is a scope terminator no statement owns
    /// (§2023:14.5.3.2, COBOL0306), exactly as <c>END-ADD</c> there is, and <c>CONSTANT MOVE 1 TO W-N.</c> at --std 2002 a
    /// reserved word where the header's user word stands (COBOL0901 at the word). Without this the gated word was the
    /// only reading the prediction had left, so the header was taken and the parse died at the next token with
    /// "a period may be missing" — and the period it advised turned the terminator into a paragraph-name.
    /// <para>Only a reservation-gated word §2023:8.9 reserves here (<see cref="ReservedGatedWord"/>): a free gated word is the
    /// user-defined word the reservation gate retypes, and every other word's header reading is untouched. A statement VERB
    /// alone before the period (<c>FREE.</c>, <see cref="IsBareVerbSentence"/>) is a header only where the program names the
    /// word as a procedure elsewhere (<see cref="NamedAsAProcedureElsewhere"/>): with none the sentence is
    /// the verb's statement lacking its operand. Read-only, so safe in prediction.</para></summary>
    protected bool procedureHeaderHere(int follower)
        => TokenStream.LT(1) is not { } word || ReservedGatedWord(word) is null
           || (TokenStream.LA(2) == follower
               // ⛔ A BARE VERB IS A HEADER ONLY WHERE THE PROGRAM NAMES IT AS ONE: `FREE.` is the paragraph
               // header of a reserved name only when a procedure reference elsewhere uses the word; with none it is the verb's
               // statement lacking its operand, whose own report the sentence gets (the always-reserved verbs' rule,
               // ReservedProcedureName). A word no statement begins with (END-DISPLAY) has no statement reading to yield to.
               && (follower != CobolLexer.DOT || !SentenceIsTheVerbsStatement(word)));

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

    /// <summary>⛔ WHAT STATEMENT DOES THE WORD <paramref name="from"/> BEGIN, AS WRITTEN (<see cref="CobolErrorStrategy"/>)? The question that tells a reserved verb written as an OPERAND from one that
    /// correctly begins the NEXT statement after an incomplete one (<c>MOVE W-X TO</c> then <c>RECEIVE FROM W-X GIVING W-Y
    /// W-N</c>): the syntax error falls AT the verb either way, and only the statement reading tells them apart. A COMPLETE
    /// reading (<see cref="ReadingParses(int, IToken?)"/>) is the next statement, read as written, and the error is the
    /// missing receiver. A reading <see cref="StatementReading.Faulted"/> (the verb and one token or more, then the sentence's
    /// end, a token a statement may be followed by, or a token no statement is followed by) is a statement with a fault
    /// of its own (<c>ADD 1 TO.</c>, <c>ADD 1 TO DISPLAY W-Y.</c>, <c>ADD 1 FROM W-Y.</c>): the caller weighs it against the
    /// word read as a name, which a statement that merely lacks its tail does not exclude (<c>DISPLAY RECEIVE W-X.</c> is a
    /// DISPLAY of two operands) and which a statement that merely parses as a PREFIX does not either:
    /// GOBACK alone, or VALIDATE, RAISE and FREE with one operand, parse in <c>MOVE GOBACK TO W-X</c> and
    /// <c>ADD VALIDATE W-N TO W-N</c>, and it is the extent that shows the word was an operand there: the name reading takes
    /// the whole sentence, the statement reading two tokens. A reading that stops at the very token
    /// after the verb (<c>ADD TO W-X</c> in <c>MOVE ADD TO W-X.</c>) shows nothing was written beyond the word, and it stood
    /// for the operand the report names. <paramref name="from"/> is the OFFENDING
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
        // A stop at a token no statement is followed by is evidence for the operand reading ONLY where that token is the
        // sentence's own continuation (below); otherwise it is the statement's stray word.
        if (stray && SentenceReadsWithOneOperandFor(from, stoppedAfter)) return StatementReading.None;
        tokensTaken = stoppedAfter;
        return StatementReading.Faulted;
    }

    /// <summary>⛔ DOES THE SENTENCE NEED THE TOKEN A STATEMENT READING STOPPED AT? A statement
    /// reading whose tokens parse as a prefix of a statement and stop at a token no statement is followed by shows the
    /// statement's own fault only when that token belongs to nothing else the sentence writes. <c>MOVE FREE W-X TO W-Y.</c>:
    /// <c>FREE W-X</c> is a statement, and TO is the MOVE's own phrase, so the sentence reads whole with the statement's
    /// <paramref name="taken"/> tokens as ONE operand (<c>MOVE X TO W-Y.</c>): FREE is the operand that stood there
    /// (as in <c>ADD VALIDATE W-N TO W-N.</c>, <c>IF VALIDATE W-N = 1 …</c>). <c>MOVE W-X TO ADD 1 FROM
    /// W-Y.</c>: no reading of the sentence has a place for the FROM — <c>MOVE W-X TO X FROM W-Y.</c> is refused — so the
    /// stray word is the ADD statement's, and the ADD begins the next statement. A sentence the parse cannot place
    /// (<paramref name="from"/> is outside any sentence) keeps the operand reading, the one this question was added to
    /// narrow. Read-only.</summary>
    private bool SentenceReadsWithOneOperandFor(IToken from, int taken)
    {
        IToken? first = null;
        for (var ctx = Context; ctx is not null; ctx = ctx.Parent as ParserRuleContext)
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

    /// <summary>Whether the tokens from <paramref name="from"/> (the lookahead when null) begin a COMPLETE reading of the rule <paramref name="rule"/>
    /// within the sentence: they parse as the rule, and the reading ends at the separator period or at a token that can
    /// follow the rule somewhere in the grammar (its context-free FOLLOW set, <see cref="ParserGrammarFacts.FollowSet"/>, read off the
    /// generated ATN, so a construct the grammar gains is covered by construction). A reading that stops at any other
    /// token parsed only a prefix of what is written, and the token it stopped at is the one the outer parse would
    /// refuse next. For the no-entry-name reading of <see cref="entryNameHere"/> (<c>dataDescriptionBody</c>, <c>reportGroupBody</c> or <c>screenDescriptionBody</c>,
    /// each followed by the period alone) that is every token up to the period; for one statement of a sentence
    /// (<see cref="ReadStatementAt"/>) it is the statement up to the next statement, a scope
    /// terminator, a phrase of the enclosing statement or the period. A speculative parse by a
    /// <see cref="ParserInterpreter"/> over THIS grammar's ATN on a copy of the tokens up to the period, so the outer
    /// parse's stream, prediction and actions are untouched. The interpreter evaluates every semantic predicate as
    /// true, which only ever widens the reading — the authoritative parse that follows still applies them.
    /// Read-only.</summary>
    private bool ReadingParses(int rule, IToken? from = null) => ReadingParses(rule, from, out _, out _);

    /// <summary><see cref="ReadingParses(int, IToken?)"/>, and where the reading does NOT parse completely, how many tokens
    /// from <paramref name="from"/> it took before it stopped (<paramref name="stoppedAfter"/>): the refused token's
    /// position when the grammar refuses the tokens there (at the end of the sentence or at any token), or the length of the
    /// prefix that parsed when the token after it is one the rule is never followed by (<c>ADD 1</c> in <c>ADD 1 FROM
    /// W-Y</c> item 3); -1 where it parsed, or the refusal names no token. The caller judges what the extent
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
    private (ParserRuleContext Tree, int Next, int Taken)? Reading(IList<IToken> tokens, int rule, out IToken? refusedAt)
    {
        refusedAt = null;
        var stream = new CommonTokenStream(new ListTokenSource(tokens));
        var probe = new ReadingInterpreter(this, stream);
        LastReadingDfa = probe.Dfa;
        try
        {
            var tree = probe.Parse(rule);
            return (tree, stream.LA(1), stream.Index);
        }
        catch (Antlr4.Runtime.Misc.ParseCanceledException refused)
        {
            refusedAt = (refused.InnerException as RecognitionException)?.OffendingToken;
            return null;
        }
    }

    /// <summary>The prediction DFA and context cache every <see cref="Reading"/> shares. ANTLR's adaptive prediction
    /// publishes DFA states and edges under the DFA's own lock and merges contexts under the cache's, which is how the
    /// generated parser shares its static DFA between parsers running on several threads; the readings take the same
    /// route. Kept apart from the generated parser's static DFA, so the authoritative parse's prediction state is
    /// exactly what it was when each reading had a private one.</summary>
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
            Interpreter = new ParserATNSimulator(this, grammar.Atn, Dfa, shared.Contexts);
        }

        /// <summary>The DFA this interpreter predicts through.</summary>
        public DFA[] Dfa { get; }
    }

    /// <summary>⛔ A WORD §2023:8.9 RESERVES, WRITTEN WHERE A PROCEDURE-NAME STANDS — the word and its §2023:8.9
    /// message when the sentence the syntax error at <paramref name="offending"/> falls in reads COMPLETELY with one
    /// reserved word of it taken as a user-defined word, and that word then stands in a procedure-name slot
    /// (<c>procedureName</c>, a definition or a reference); else null. ISO §2023:8.3.2.1 SR1: "Reserved words shall not be used
    /// as user-defined words or system-names", and a procedure-name is a user-defined word (§2023:8.3.2.2).
    /// <para>A word reserved at EVERY edition (READ, DISPLAY, EXIT) is a keyword token, which no name slot can take, so
    /// the parse reads it as the keyword and dies after it: <c>PERFORM READ.</c> is an inline PERFORM whose READ statement
    /// refuses the period, <c>GO TO READ.</c> a target-less GO TO and a READ statement, <c>DISPLAY SECTION.</c> a DISPLAY
    /// of the word SECTION where a section header stands — each a COBOL0001 that never names the word. A
    /// reservation-gated word has a name-slot alternative of its own (<c>reservedGatedWord</c>); a word
    /// reserved everywhere cannot have one, because a keyword alternative in <c>procedureName</c> would compete with every
    /// statement and header reading it is one of. So the question is asked after the fact, and only of an error: the
    /// candidates are the offending token and the first token of every open rule and of the rule each matched last (the
    /// misread statement begins at the word), each re-read with the word retyped to <c>IDENTIFIER</c>, from the sentence's first token through its
    /// separator period, as a <c>sentence</c> and — when the word begins the sentence and the sentence is not a bare verb
    /// (<see cref="IsBareVerbSentence"/>) that no other sentence names as a procedure (<see cref="NamedAsAProcedureElsewhere"/>)
    /// — as a <c>sectionDefinition</c> and a <c>paragraphDefinition</c>, whose
    /// header it then names. A reading that parses the whole span with the word under <c>procedureName</c> is the one the
    /// source means; a genuine fault elsewhere fails every re-read, and its own report stands. <c>Through</c> is the stream
    /// index of the span's last token (its separator period): the one fault covers the sentence the re-read judged.
    /// <paramref name="mayName"/> is the caller's veto on a candidate: the error strategy keeps an explicit scope terminator
    /// out (§2023:14.5.3.2: written where a statement may end it IS the terminator, so <c>PERFORM END-PERFORM</c> stays the
    /// empty inline PERFORM, COBOL2072).</para></summary>
    internal (IToken Word, string Message, int Through)? ReservedProcedureName(IToken offending, Func<IToken, bool> mayName)
    {
        IToken? first = null;
        bool inProcedureDivision = false;
        var candidates = new List<IToken> { offending };
        for (var ctx = Context; ctx is not null; ctx = ctx.Parent as ParserRuleContext)
        {
            if (ctx.Start is { } start && !candidates.Contains(start)) candidates.Add(start);
            // ... and of the rule it matched last, which ended before the fault (`GO TO READ P-END DEPENDING ON W-N.`: the
            // READ statement the misreading began is complete when DEPENDING is refused).
            if (ctx.ChildCount > 0 && ctx.GetChild(ctx.ChildCount - 1) is ParserRuleContext { Start: { } last }
                && !candidates.Contains(last))
                candidates.Add(last);
            if (ctx.RuleIndex == CobolParserCore.RULE_sentence) { first = ctx.Start; break; }
            // ⛔ IN THE PROCEDURE DIVISION, OR JUST PAST ITS END. A word no statement begins with and no
            // header takes (`ZERO.`, `FILLER.` after `STOP RUN.`) ends the division's paragraph list, so the parser has
            // returned from procedureDivision when the error is read; the division it completed last is the fact that
            // survives, and the word stands where its next paragraph header would.
            inProcedureDivision |= ctx.RuleIndex == CobolParserCore.RULE_procedureDivision || EndsWithAProcedureDivision(ctx);
        }
        // A prediction that failed BETWEEN sentences (`ALTER READ TO P1.`: neither a sentence nor a procedure header
        // survived READ) stands at the first token of the sentence the source writes, which no sentence context holds yet.
        if (first is null && inProcedureDivision && TokenStream.LT(1) is { } next)
        {
            first = next;
            if (!candidates.Contains(next)) candidates.Add(next);
        }
        if (first is null || offending.TokenIndex < first.TokenIndex) return null;
        candidates.RemoveAll(t => t.TokenIndex < first.TokenIndex || t.TokenIndex > offending.TokenIndex
                                  || ReservedWordHere(t) is null || !mayName(t));
        if (candidates.Count == 0) return null;

        var span = TokenSpan.Sentence(TokenStream, first.TokenIndex, offending.TokenIndex);
        foreach (var word in candidates)
        {
            int at = span.IndexOf(word);
            if (at < 0) continue;   // not a default-channel token of the span
            int[] readings = word == first && !SentenceIsTheVerbsStatement(word)
                ? [CobolParserCore.RULE_sentence, CobolParserCore.RULE_sectionDefinition, CobolParserCore.RULE_paragraphDefinition]   // a header names it too
                : [CobolParserCore.RULE_sentence];
            foreach (int rule in readings)
                if (ReadsWithTheWordAsAProcedureName(span, at, rule))
                    return (word, UserWordViolationOf(word),
                        span[^1].TokenIndex);
        }
        return null;
    }

    /// <summary>⛔ A WORD §2023:8.9 RESERVES, WRITTEN AS THE NAME OF AN ENTRY WHOSE CLAUSE READING TOOK IT — the word
    /// and its §2023:8.9 message when the syntax error at <paramref name="offending"/> falls in an entry that wrote no name, the
    /// word right after the entry's level-number is a keyword reserved at this edition (any keyword, gated or not:
    /// <see cref="ReservedWordHere"/>), and the entry reads COMPLETELY with that word taken as a user-defined word (retyped
    /// <c>IDENTIFIER</c> in a copy, so it stands in the entry's <c>dataName</c>); else null. ISO §2023:8.3.2.1 SR1 and
    /// §1985:IV.4.2.2.1.3: a reserved word may not be a user-defined word, and a data-name is one.
    /// <para>The name slot of an entry is optional (§1985:VI.5.3.2 Format 1 brackets <c>data-name-1 | FILLER</c>; §2023:13.16.3
    /// SR4), so a word that BEGINS a clause is read as that clause: <c>01 CLASS PIC X.</c> parsed as the CLASS clause and died at
    /// PIC, where a class-name was due, with a COBOL5506 that never named the word, while <c>01 MOVE PIC X.</c>, whose word begins
    /// no clause, dies AT the word and has always drawn COBOL0901 (<c>OffendingPosition.EntryNameIsDue</c>). The
    /// question is the grammar's, never a list of the words that begin a clause, so a clause a format gains tomorrow is covered.
    /// A genuine fault elsewhere in the entry fails the re-read too, and its own report stands. <c>Through</c> is the stream index of
    /// the entry's separator period: the one fault covers the entry. Read-only.</para></summary>
    internal (IToken Word, string Message, int Through)? ReservedEntryName(IToken offending)
    {
        for (var ctx = Context; ctx is not null; ctx = ctx.Parent as ParserRuleContext)
        {
            if (!Cst.ClosedFormats.LevelNumberEntryRules.Contains(RuleNames[ctx.RuleIndex])) continue;
            if (ctx.Start is not { } level
                || ctx.children?.OfType<ParserRuleContext>().Any(c => c.RuleIndex == CobolParserCore.RULE_dataName) == true)
                return null;
            // An entry ends at its separator period as a sentence does: the one extent reader.
            var span = TokenSpan.Sentence(TokenStream, level.TokenIndex, offending.TokenIndex);
            if (span.Count < 3 || span[1] is not { } word || word.TokenIndex >= offending.TokenIndex
                || ReservedWordHere(word) is null || ClosesAHeader(span[2].Type))
                return null;
            var copies = span.Select(t => (IToken)new CommonToken(t)).ToList();
            ((CommonToken)copies[1]).Type = CobolLexer.IDENTIFIER;
            return Reading(copies, ctx.RuleIndex, out _) is { Next: TokenConstants.EOF }
                ? (word, UserWordViolationOf(word), span[^1].TokenIndex)
                : null;
        }
        return null;
    }

    /// <summary>Whether <paramref name="span"/>, the tokens of one sentence, reads completely as <paramref name="rule"/> with its
    /// token <paramref name="at"/> taken as a user-defined word (the token is retyped <c>IDENTIFIER</c> in a copy) and that
    /// word then stands in a <c>procedureName</c> (<see cref="NamesAProcedure"/>): the one question "is this reserved word
    /// used as a procedure name here" that <see cref="ReservedProcedureName"/> and <see cref="NamedAsAProcedureElsewhere"/>
    /// both ask. Read-only.</summary>
    private bool ReadsWithTheWordAsAProcedureName(IReadOnlyList<IToken> span, int at, int rule)
    {
        ProcedureNameReadsMade++;
        var copies = span.Select(t => (IToken)new CommonToken(t)).ToList();
        var asName = (CommonToken)copies[at];
        asName.Type = CobolLexer.IDENTIFIER;
        return Reading(copies, rule, out _) is { Next: TokenConstants.EOF } reading && NamesAProcedure(reading.Tree, asName);
    }

    /// <summary>⛔ IS THE RESERVED WORD NAMED AS A PROCEDURE BY ANOTHER SENTENCE OF THE PROGRAM? The one piece
    /// of evidence that decides a bare <c>VERB.</c> sentence (<see cref="IsBareVerbSentence"/>): ISO §2023:8.3.2.1 SR1) ("Reserved
    /// words shall not be used as user-defined words or system-names") is broken by a USE of the word as a name, and a
    /// procedure reference (<c>PERFORM VERB.</c>, <c>GO TO VERB.</c>) elsewhere is what shows the sentence is that name's
    /// paragraph header. With none, nothing written shows a use, and the sentence is the verb's statement lacking its operand.
    /// Every other token of the word's type is asked, by the grammar, never by a list of procedure-name positions: the sentence
    /// it stands in, read with the word as a user-defined word, names a procedure with it
    /// (<see cref="ReadsWithTheWordAsAProcedureName"/>), so <c>FREE ptr.</c>, a statement of the same verb, is no reference.
    /// The token stream is complete when the parser runs (the rewriters fill it), so the whole program is read; the references
    /// are gathered once per word type (<see cref="ProcedureReferencesToTheWord"/>) and kept across passes over the same token
    /// stream: <see cref="Reset"/> only marks the memo for a re-check, and the next pass reuses it while the stream's token types and
    /// channels are unchanged (<see cref="ReferencesMemoForThisPass"/>). Read-only.</summary>
    internal bool NamedAsAProcedureElsewhere(IToken word)
    {
        var memo = _referencesMemoCurrent ? _procedureReferences! : ReferencesMemoForThisPass();
        if (!memo.Found.TryGetValue(word.Type, out var references))
            memo.Found[word.Type] = references = ProcedureReferencesToTheWord(word.Type);
        return references.Exists(i => i != word.TokenIndex);
    }

    /// <summary>The stream index of every token of <paramref name="type"/> whose sentence, read with that token as a user-defined
    /// word, names a procedure with it: the evidence <see cref="NamedAsAProcedureElsewhere"/> asks, gathered ONCE per word
    /// (a legal <c>GOBACK.</c> reaches the question at every <c>GOBACK.</c> sentence, so a
    /// per-token scan of the whole stream was quadratic in them). A token that is itself a bare verb sentence
    /// (<see cref="IsBareVerbSentence"/>) is no reference without a read: <c>VERB.</c> is no <c>sentence</c> when the word is
    /// a user-defined one, so the commonest legal case costs two neighbour lookups per sentence, never a parse.</summary>
    private List<int> ProcedureReferencesToTheWord(int type)
    {
        var references = new List<int>();
        for (int i = 0; i < TokenStream.Size; i++)
        {
            if (TokenStream.Get(i) is not { } other || other.Type != type || IsBareVerbSentence(other)) continue;
            var sentence = TokenSpan.Sentence(TokenStream, TokenSpan.SentenceStart(TokenStream, i), i);
            int at = sentence.IndexOf(other);
            if (at >= 0 && ReadsWithTheWordAsAProcedureName(sentence, at, CobolParserCore.RULE_sentence)) references.Add(i);
        }
        return references;
    }

    /// <summary>What a reading of a sentence depends on is the types and channels of its tokens (every predicate reads as true,
    /// <see cref="Reading"/>), so the references <see cref="ProcedureReferencesToTheWord"/> found in a token stream stay true until
    /// a token's type or channel changes. Each parse pass resets the parser (<see cref="Reset"/>), and the SLL pass and
    /// the LL pass after it, and every round of the reservation gate that leaves the stream as it was, would each rescan the whole
    /// program; the memo is therefore kept across <see cref="Reset"/> and checked once per pass against the stream's shape.</summary>
    private sealed class ReferencesMemo(ITokenStream stream, long[] shape)
    {
        public readonly ITokenStream Stream = stream;
        public readonly long[] Shape = shape;
        public readonly Dictionary<int, List<int>> Found = [];
    }

    private ReferencesMemo? _procedureReferences;
    private bool _referencesMemoCurrent;

    /// <summary>The memo for the stream as it stands now: the one kept from an earlier pass when the stream is the same object with
    /// every token's type and channel unchanged, else a new one. Checked once per pass (<see cref="_referencesMemoCurrent"/>, cleared by
    /// <see cref="Reset"/>), as a token the parse itself retypes during a pass is read the way the memo has always read it.</summary>
    private ReferencesMemo ReferencesMemoForThisPass()
    {
        var shape = new long[TokenStream.Size];
        for (int i = 0; i < shape.Length; i++)
            shape[i] = TokenStream.Get(i) is { } t ? ((long)t.Type << 32) | (uint)t.Channel : -1;
        if (_procedureReferences is not { } kept || !ReferenceEquals(kept.Stream, TokenStream) || !kept.Shape.AsSpan().SequenceEqual(shape))
            _procedureReferences = new ReferencesMemo(TokenStream, shape);
        _referencesMemoCurrent = true;
        return _procedureReferences;
    }

    /// <summary>How many speculative sentence reads <see cref="ReadsWithTheWordAsAProcedureName"/> has made: the witness the
    /// unit tests read, so that conforming source (a program of <c>GOBACK.</c> paragraphs) is shown to cost no read.</summary>
    internal int ProcedureNameReadsMade { get; private set; }

    /// <summary>Whether <paramref name="word"/> is a statement verb that is its sentence's only word: the separator period
    /// stands before it and after it (<c>STOP.</c>, <c>DISPLAY.</c>, <c>MOVE.</c>, <c>PERFORM.</c>, <c>READ.</c>, <c>FREE.</c>),
    /// which the parse took as that statement and refused at the period or at the word (a reservation-gated
    /// verb), the error strategy reporting both at the period. That text is ALSO a paragraph header (§2023:14.4.3: "A paragraph consists of a paragraph-name followed
    /// by a separator period"), and no token of it says which the source meant. The evidence is elsewhere in the program
    /// (<see cref="NamedAsAProcedureElsewhere"/>): a reference makes it the header of a reserved paragraph-name (COBOL0901), and
    /// none leaves the operand the statement lacks, a fault the source certainly holds, with its own report, as every other
    /// incomplete statement has. A section header (<c>DISPLAY SECTION.</c>) has no such twin: the misreading died at SECTION, a
    /// word, not at the period. A word no statement begins with has no statement reading: the header is its only reading.</summary>
    internal bool IsBareVerbSentence(IToken word)
        => ParserGrammarFacts.StatementOpeners.Contains(word.Type)
           && TokenSpan.PreviousDefault(TokenStream, word.TokenIndex) is { } before && TokenSpan.EndsSentence(before)
           && TokenSpan.NextDefault(TokenStream, word.TokenIndex) is { } after && TokenSpan.EndsSentence(after);

    /// <summary>⛔ ONE DECISION FOR A BARE VERB: is <paramref name="word"/> a verb that is its sentence's
    /// only word (<see cref="IsBareVerbSentence"/>) with no procedure reference elsewhere to make it a header
    /// (<see cref="NamedAsAProcedureElsewhere"/>)? Then the sentence is the verb's STATEMENT, whole or lacking its operand, and
    /// the header reading, the reserved-procedure-name reading and the reserved-word report each yield to it.</summary>
    internal bool SentenceIsTheVerbsStatement(IToken word)
        => IsBareVerbSentence(word) && !NamedAsAProcedureElsewhere(word);

    /// <summary>⛔ THE VERB'S STATEMENT LACKING ITS OPERAND, NEVER A COMPLETE ONE:
    /// <see cref="SentenceIsTheVerbsStatement"/> and the verb alone is no statement. <c>FREE.</c> lacks the data-name §2023:14.9.15.2
    /// prints and <c>DISPLAY.</c> the operand of §2023:14.9.11.2 Format 1, but <c>GOBACK.</c> (§2023:14.9.18), <c>COMMIT.</c> (§2023:14.9.7) and
    /// <c>ROLLBACK.</c> (§2023:14.9.36) are complete with none, and a legal sentence is never faulted. Asked of the grammar
    /// (<see cref="VerbAloneIsAStatement"/>), never of a list of verbs.</summary>
    internal bool IsIncompleteVerbSentence(IToken word)
        => SentenceIsTheVerbsStatement(word) && !VerbAloneIsAStatement(word);

    /// <summary>Does the <c>statement</c> rule accept <paramref name="word"/> by itself? A function of the verb's token type
    /// alone (the tokens are the verb, and the interpreter reads every predicate as true, <see cref="Reading"/>), so it is
    /// answered once per type for the process: a program of <c>GOBACK.</c> sentences costs one parse, never one each.</summary>
    private bool VerbAloneIsAStatement(IToken word)
    {
        if (s_verbAloneIsAStatement.TryGetValue(word.Type, out bool alone)) return alone;
        alone = Reading([new CommonToken(word)], CobolParserCore.RULE_statement, out _) is { Next: TokenConstants.EOF };
        return s_verbAloneIsAStatement[word.Type] = alone;
    }

    private static readonly System.Collections.Concurrent.ConcurrentDictionary<int, bool> s_verbAloneIsAStatement = new();

    /// <summary>Is <paramref name="word"/> an incomplete bare-verb sentence (<see cref="IsIncompleteVerbSentence"/>) whose verb
    /// is reservation-gated, so that <see cref="procedureHeaderHere"/> refuses the paragraph-header reading the prediction
    /// would otherwise keep alive beside the statement's? A verb reserved at every edition has no such
    /// second reading, and its sentence is predicted as the statement it is.</summary>
    internal bool HeaderReadingRefused(IToken word)
        => ReservedGatedWord(word) is not null && IsIncompleteVerbSentence(word);

    /// <summary>The separator period that ends the incomplete bare-verb sentence <paramref name="word"/> begins
    /// (<see cref="IsIncompleteVerbSentence"/>), else null: the token where the statement's missing operand is due, and where
    /// its fault is reported. A verb written where a computer-name stands (<c>SOURCE-COMPUTER. ENTER.</c>) begins no sentence: it is a reserved
    /// word used as a system-name, whose report names the word.</summary>
    internal IToken? PeriodOfAnIncompleteVerbSentence(IToken word)
        => IsIncompleteVerbSentence(word) && ClosedFormats.ComputerNameSlotAt(Context, word) is null
            ? TokenSpan.NextDefault(TokenStream, word.TokenIndex) : null;

    /// <summary>Whether the last construct <paramref name="ctx"/> matched (its last rule child, and that child's, down the
    /// chain) is a procedure division: the parse completed the division just before the fault.</summary>
    private static bool EndsWithAProcedureDivision(ParserRuleContext ctx)
    {
        for (var c = ctx; c is { ChildCount: > 0 } && c.GetChild(c.ChildCount - 1) is ParserRuleContext last; c = last)
            if (last.RuleIndex == CobolParserCore.RULE_procedureDivision) return true;
        return false;
    }

    /// <summary>The canonical upper-case word of <paramref name="token"/> when it is a KEYWORD token §2023:8.9 reserves at this
    /// edition (gated or not), else null. What the token denotes under the group's directives is
    /// <see cref="CobolWordsRewriter.CanonicalWordOf"/>, THE ONE PLACE that knows the lexer already resolved a non-IDENTIFIER
    /// token: a synonym of a word the lexer has a token for carries its original's text, and resolving that text AGAIN reads a
    /// SUBSTITUTEd original as withdrawn.</summary>
    private string? ReservedWordHere(IToken token)
        => token.Type is not (CobolLexer.IDENTIFIER or CobolLexer.DOT or TokenConstants.EOF)
           && token.Text is [var letter, ..] && char.IsLetter(letter)
           && CobolWordsRewriter.CanonicalWordOf(token, CobolWords) is { } w && ReservedWordSet.Default.RejectsAt(w, Edition.Year)
            ? w
            : null;

    /// <summary>Whether <paramref name="word"/>'s terminal in <paramref name="tree"/> stands in <c>procedureName</c>
    /// (through the <c>cobolWord</c> rule that holds an IDENTIFIER).</summary>
    private static bool NamesAProcedure(IParseTree tree, IToken word)
    {
        var pending = new Stack<IParseTree>();
        pending.Push(tree);
        while (pending.Count > 0)
        {
            var node = pending.Pop();
            if (node is ITerminalNode leaf)
            {
                if (!ReferenceEquals(leaf.Symbol, word)) continue;
                var owner = leaf.Parent as ParserRuleContext;
                while (owner is { RuleIndex: CobolParserCore.RULE_cobolWord }) owner = owner.Parent as ParserRuleContext;
                return owner is { RuleIndex: CobolParserCore.RULE_procedureName };
            }
            for (int i = node.ChildCount - 1; i >= 0; i--) pending.Push(node.GetChild(i));
        }
        return false;
    }

    /// <summary>The syntax errors the error strategy reported through <see cref="NotifyParseError"/> since the last
    /// <see cref="Reset"/>; ANTLR's own count holds the rest.</summary>
    private int _diagnosedErrors;

    /// <inheritdoc/>
    public override int NumberOfSyntaxErrors => base.NumberOfSyntaxErrors + _diagnosedErrors + MissingPeriods;

    /// <summary>The virtual separator periods the token stream holds (<see cref="MissingPeriodStream"/>): each is a
    /// separator period the source forgot before an area-A opening, a syntax error the parse never meets as such, so the count
    /// is part of <see cref="NumberOfSyntaxErrors"/> and survives <see cref="Reset"/>, which re-reads the same stream.</summary>
    public int MissingPeriods { get; set; }

    /// <summary>⛔ THE ONE REPORT OF A DIAGNOSED SYNTAX ERROR: counted as ANTLR's
    /// <c>NotifyErrorListeners</c> counts one, and handed to each listener: TYPED to a <see cref="IParseErrorSink"/>, so its
    /// code travels as a code, and as ANTLR's <c>SyntaxError</c> with the message to any other listener, at the token's own
    /// line and column as ANTLR places it.</summary>
    internal void NotifyParseError(IToken offending, ParseError error, RecognitionException? e)
    {
        _diagnosedErrors++;
        foreach (var listener in ErrorListeners)
        {
            if (listener is IParseErrorSink sink) sink.ParseError(this, offending, error);
            else listener.SyntaxError(ErrorOutput, this, offending, offending.Line, offending.Column, error.Message, e);
        }
    }

    /// <summary>A syntax error that is the consequence of a fault another stage reports (a word that ends in a hyphen, COBOL2773):
    /// counted, so the parse still FAILS and the stages that follow a failed parse run (the word screen above all),
    /// and handed to no listener, so the fault is reported once.</summary>
    internal void CountUnreportedParseError() => _diagnosedErrors++;

    public override void Reset()
    {
        base.Reset();
        _diagnosedErrors = 0;
        RestoreWordsReadAsNames();   // a new pass reads the source as written
        _freeGatedDeclarations = null;
        _declaredNames = null;
        _communicationNames.Clear();
        _interfaceNames.Clear();
        _entryClauseProbe = null;
        _referencesMemoCurrent = false;   // the stream's shape is checked again before the next pass trusts the memo
    }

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
    protected bool keywordContinuesHere()
    {
        var atn = Interpreter.atn;
        if (!ParserGrammarFacts.IsKeywordNameToken(TokenStream.LA(1))) return false;
        if (State < 0 || State >= atn.states.Count || atn.states[State] is not Antlr4.Runtime.Atn.DecisionState d)
            return false;
        Antlr4.Runtime.Atn.ATNState? exit = null;
        for (int i = 0; i < d.NumberOfTransitions && exit is null; i++)
            if (d.Transition(i).target is Antlr4.Runtime.Atn.LoopEndState le) exit = le;
        return exit is not null && KeywordContinuesFrom(exit);
    }

    /// <summary>The one question behind <see cref="keywordContinuesHere"/> and <see cref="pointerOperandHere"/>: does
    /// the lookahead word take its keyword reading here (<see cref="IsKeywordReadingHere"/>) AND can it be matched as
    /// a keyword of what follows <paramref name="exit"/> in THIS parse — the follow walked through the live
    /// rule-invocation stack (<see cref="KeywordFollows"/>), never the context-free FOLLOW of a rule, which unions
    /// every construct that invokes it (the screen entry's clause words leaked into the data
    /// description entry that way).</summary>
    private bool KeywordContinuesFrom(Antlr4.Runtime.Atn.ATNState exit)
    {
        int la = TokenStream.LA(1);
        if (la == CobolParserCore.APPLY && !applyCommitAhead()) return false;   // the walk below reads no predicate
        return IsKeywordReadingHere(la) && KeywordFollows(Interpreter.atn, exit, Context, la);
    }

    /// <summary>Whether the lookahead word takes its KEYWORD reading in an operand list.
    /// True when §2023:8.9 reserves the word at this edition (it is never a user-defined word, §2023:8.3.2.1 SR1) — it reaches
    /// <c>cobolWord</c> only through the migration mode), or when it has no §2023:8.9 row at all (a §2023:8.10 context-
    /// sensitive word: a keyword inside its construct, §2023:8.3.2.1 SR3). A word §2023:8.9 leaves FREE at this edition —
    /// GOBACK or END-DISPLAY at COBOL-85, ALTER at 2002 — is a user-defined word exactly when the program
    /// DECLARES it (<see cref="declareName"/>): then ISO gives the source one reading and it is one more operand.
    /// Undeclared, the user-word reading could only be an unresolvable reference, so the keyword reading wins and
    /// the union grammar's named edition gate ("END-DISPLAY requires COBOL-2002") answers instead.
    /// ⚠ DETERMINATION: GnuCOBOL (the survey model) drops such a word from its per-standard reserved list and so
    /// always takes the user-word reading; this keeps its acceptance of every declared use and differs only in
    /// the diagnostic for an undeclared one. The word is that of the lookahead's keyword TOKEN, which the lexer's
    /// &gt;&gt;COBOL-WORDS retype has already resolved, so it is not resolved again: a SUBSTITUTE synonym is its
    /// original's token and reserved where the original is (§2023:7.3.10.4 GR4).</summary>
    private bool IsKeywordReadingHere(int tokenType)
    {
        string? literal = Vocabulary.GetLiteralName(tokenType);
        if (literal is null || literal.Length < 3) return false;
        string w = CobolKeywords.Spelling(literal[1..^1]);
        var row = ReservedWords.Find(w);
        return row is null || row.IsReservedAt(Edition.Year) || !(_declaredNames?.Contains(w) ?? false);
    }

    private HashSet<string>? _declaredNames;

    /// <summary>⛔ IS THE LOOKAHEAD THE NEXT OPERAND OF A SPECIAL-NAMES CLASS CLAUSE'S VALUE LIST? The
    /// LEFT-EDGE predicate of the list's loop body. An operand may be a constant-name (§2023:13.10.3 SR2 — "constant-name-1
    /// may be used anywhere that a format specifies a literal of the class and category of constant-name-1"), so the
    /// list admits a WORD; but a switch or device entry written after the clause with no separator period begins with
    /// words too, and an unrecognized word run is the paragraph's last alternative — so a word continues the list only
    /// when the compilation unit DECLARES it a constant-name, and every other token is left to the grammar. The
    /// declaration stands LATER, in the DATA DIVISION, which the parser has not reached: it is read off the token
    /// stream (<see cref="ConstantEntryNames"/>). The binder still decides what the word names
    /// (<c>DataBinder.SpecialNamesConstant</c>); this only keeps a word that names no constant out of the list.</summary>
    protected bool classOperandAhead()
    {
        var t = TokenStream.LT(TokenStream.LA(1) == CobolLexer.COMMA ? 2 : 1);
        return t is null || t.Type != CobolLexer.IDENTIFIER || ConstantEntryNames.Contains(t.Text);
    }

    private HashSet<string>? _constantEntryNames;

    /// <summary>The constant-names the compilation unit's constant entries declare, read off the whole token stream once:
    /// the word between a level-number 1 or 01 and the keyword CONSTANT (§2023:13.10.2: <c>{1 | 01} constant-name-1
    /// CONSTANT …</c>), excluding the CONSTANT RECORD clause of a data description entry (§2023:13.18.15), whose CONSTANT
    /// is followed by RECORD. Default-channel tokens only, so a comment never contributes.</summary>
    private HashSet<string> ConstantEntryNames
    {
        get
        {
            if (_constantEntryNames is not null) return _constantEntryNames;
            var names = new HashSet<string>(CobolNames.Comparer);
            if (TokenStream is BufferedTokenStream buffered)
            {
                buffered.Fill();
                var tokens = buffered.GetTokens().Where(t => t.Channel == TokenConstants.DefaultChannel).ToList();
                for (int i = 2; i < tokens.Count; i++)
                    if (tokens[i].Type == CobolLexer.CONSTANT
                        && (i + 1 >= tokens.Count || tokens[i + 1].Type != CobolLexer.RECORD)
                        && tokens[i - 2] is { Type: CobolLexer.INTEGERLIT, Text: "1" or "01" })
                        names.Add(tokens[i - 1].Text);
            }
            return _constantEntryNames = names;
        }
    }

    /// <summary>Records a user-defined word the program DECLARES (a data-name, a file-name) — called by grammar
    /// actions, which never run during prediction. Read by <see cref="IsKeywordReadingHere"/>.</summary>
    protected void declareName(IToken? name)
    {
        if (name?.Text is { Length: > 0 } t) (_declaredNames ??= new(StringComparer.Ordinal)).Add(CobolNames.UpperFold(t));
    }

    /// <summary>The LL(1) follow walk behind <see cref="keywordContinuesHere"/>: can <paramref name="tokenType"/>
    /// be matched as a TOKEN (not as a name) starting at <paramref name="start"/>, following rule returns through
    /// <paramref name="outer"/> once the local invocation stack empties.</summary>
    private static bool KeywordFollows(Antlr4.Runtime.Atn.ATN atn, Antlr4.Runtime.Atn.ATNState start,
                                       RuleContext? outer, int tokenType)
    {
        var visited = new HashSet<(int, ReturnFrame?, RuleContext?)>();
        var work = new Stack<(Antlr4.Runtime.Atn.ATNState S, ReturnFrame? Local, RuleContext? Outer)>();
        work.Push((start, null, outer));
        while (work.Count > 0)
        {
            var (s, local, ctx) = work.Pop();
            if (!visited.Add((s.stateNumber, local, ctx))) continue;
            if (s is Antlr4.Runtime.Atn.RuleStopState)
            {
                if (local is not null) work.Push((local.Follow, local.Next, ctx));
                else if (ctx is { invokingState: >= 0 } && atn.states[ctx.invokingState].Transition(0)
                             is Antlr4.Runtime.Atn.RuleTransition back)
                    work.Push((back.followState, null, ctx.Parent));
                continue;
            }
            for (int i = 0; i < s.NumberOfTransitions; i++)
            {
                var t = s.Transition(i);
                switch (t)
                {
                    case Antlr4.Runtime.Atn.RuleTransition rt:
                        if (rt.target.ruleIndex is CobolParserCore.RULE_cobolWord or CobolParserCore.RULE_reservedGatedWord)
                            continue;   // a NAME position — never the keyword reading
                        // ANTLR's own LL1Analyzer guard: a rule already on the local stack is not re-entered
                        // at the same lookahead (an epsilon cycle through a rule would never terminate).
                        bool onStack = false;
                        for (var f = local; f is not null && !onStack; f = f.Next) onStack = f.RuleIndex == rt.target.ruleIndex;
                        if (!onStack) work.Push((rt.target, new ReturnFrame(rt.followState, rt.target.ruleIndex, local), ctx));
                        break;
                    case Antlr4.Runtime.Atn.WildcardTransition or Antlr4.Runtime.Atn.NotSetTransition:
                        break;         // matches "anything": no keyword is named there
                    default:
                        if (t.IsEpsilon) work.Push((t.target, local, ctx));
                        else if (t.Matches(tokenType, TokenConstants.MinUserTokenType, atn.maxTokenType)) return true;
                        break;
                }
            }
        }
        return false;
    }

    /// <summary>One frame of the follow walk's LOCAL rule-invocation stack (the rules it descended into itself,
    /// above the parser's live <see cref="RuleContext"/> chain). A reference type so the visited set keys on
    /// frame identity.</summary>
    private sealed record ReturnFrame(Antlr4.Runtime.Atn.ATNState Follow, int RuleIndex, ReturnFrame? Next);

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
    /// <see cref="ReadStatementAt"/>.</para>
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

    /// <summary>⛔ THE ONE EDITION READ OF A DIAGNOSIS (kb/Work PB4950): the edition the parse is diagnosed for, so a syntax diagnostic
    /// cites the rule of the edition in force through <see cref="EditionInfo.Cite"/> (and a closed format's refusal through
    /// <see cref="Cst.ClosedFormat.Refusal"/>). Diagnosis only (<c>CobolErrorStrategy</c>); never read while parsing.</summary>
    internal EditionInfo EditionInForce => Edition;

    /// <summary>The canonical word of the keyword <paramref name="token"/> when this implementation reserves it for a
    /// nonstandard extension (§2023:4.2.10 GR3), else null.</summary>
    internal string? ExtensionReservedWord(IToken token)
        => CobolKeywordTokens.IsReservedWord(token) && CobolWordsRewriter.CanonicalWordOf(token, CobolWords) is { } w
           && NonstandardExtensionRegister.ReservesWord(w)
            ? w
            : null;

    /// <summary>⛔ THE §2023:8.9 SENTENCE FOR <paramref name="token"/>, a reserved word of the group. A synonym
    /// (<c>&gt;&gt;COBOL-WORDS EQUATE "DISPLAY" WITH "SHOW"</c>, then <c>MOVE TO SHOW</c>) is the keyword TOKEN of its original,
    /// whose text the retype has already overwritten (<c>CobolWordsRewriter.Plan.Apply</c>), so the word the user wrote is read
    /// from the source (<see cref="WrittenSource.Of(IToken)"/>) and named beside the original, exactly as the funnel's report
    /// names it: one rule, one message (<see cref="ReservedWordSet.UserWordViolationMessage"/>).</summary>
    private string UserWordViolationOf(IToken token)
        => ReservedWordSet.UserWordViolationMessage(CobolKeywords.Spelling(WrittenSource.Of(token)), CobolWords, Edition.Year);

    /// <summary>The canonical upper-case word of <paramref name="token"/> when it is a reservation-gated word that §2023:8.9
    /// RESERVES at this edition (the funnel's high-confidence <see cref="ReservedWordSet.RejectsAt"/>), else null — the
    /// one question <see cref="entryNameHere"/> and <see cref="procedureHeaderHere"/> ask. Migration-blind on
    /// purpose: it asks what the targeted edition reserves, not what <c>--permissive</c> admits.</summary>
    private string? ReservedGatedWord(IToken? token) => ReservedWord(token, WordScope.Gated);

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
        return CobolWordsRewriter.CanonicalWordOf(token, CobolWords) is { } w && ReservedWordSet.Default.RejectsAt(w, Edition.Year)
            ? w
            : null;
    }

    /// <summary>⛔ A RESERVED WORD THE REPORT REFUSED AS A USER-DEFINED WORD IS READ AS ONE FROM HERE ON:
    /// the word is retyped <c>IDENTIFIER</c> in the token stream, exactly as the reservation gate retypes a word §2023:8.9 leaves
    /// free (<see cref="ReservationGateRewriter.Retype"/>), so the parse goes on with the name the user wrote there. One
    /// fault, one diagnostic: the report has named the word; what the source goes on to say (<c>RECEIVE = 1</c>, a condition
    /// whose whole left operand the word is) is parsed as written, and deleting the word could not repair it. The repair
    /// belongs to the PASS that made it: the original type is kept and put back when the pass ends
    /// (<see cref="RestoreWordsReadAsNames"/>), so the decision of the pass that follows (the gate's retype of a word the
    /// program declares, which looks for a keyword token) sees the source as written. False where the token cannot be retyped.</summary>
    internal bool ReadAsUserWord(IToken word)
    {
        if (word is not IWritableToken writable) return false;
        (_readAsUserWord ??= []).Add((writable, word.Type));
        writable.Type = CobolLexer.IDENTIFIER;
        return true;
    }

    /// <summary>Put back the type of every word <see cref="ReadAsUserWord"/> retyped. Called when a pass ends
    /// (<see cref="ReservationGateRewriter.ParseToFixpoint"/>) and when the parser is reset.</summary>
    internal void RestoreWordsReadAsNames()
    {
        if (_readAsUserWord is not { } repaired) return;
        foreach (var (token, type) in repaired) token.Type = type;
        _readAsUserWord = null;
    }

    private List<(IWritableToken Token, int Type)>? _readAsUserWord;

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
    /// name its 2002 introduction. Their arms are the union grammar (<see cref="wordAhead"/>) and the edition pass
    /// gates their introduction (COBOL0900).</para>
    /// <para>⛔ The arms this gates are KEYWORD-TOKEN-LED, never IDENTIFIER-led: an IDENTIFIER-led <c>statement</c>
    /// alternative poisons ANTLR's ALL(*) boolean-factor prediction DFA and regresses <c>COMPUTE R = B-NOT A.</c> at
    /// every edition (DEVLOG 903). Reads the SAME <see cref="ReservedWords"/> table the §2023:8.9 funnel uses, so
    /// recognition and reservation cannot diverge; read-only, so safe for repeated speculative prediction.</para></summary>
    protected bool facilityWord(string keyword)
    {
        var t = CurrentToken;
        if (t is null) return false;
        if (!Word(t, keyword)) return false;
        return reservedHere(keyword);
    }

    protected CobolParserCoreBase(ITokenStream input, TextWriter output, TextWriter errorOutput)
        : base(input, output, errorOutput) { }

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
    protected bool IsBareInspectOperand()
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
                for (t++; depth > 0 && TokenStream.LA(t) != Antlr4.Runtime.TokenConstants.EOF; t++)
                {
                    int u = TokenStream.LA(t);
                    if (u is CobolLexer.LPAREN or CobolLexer.FNARG_LPAREN or CobolLexer.REF_LPAREN) depth++;
                    else if (u is CobolLexer.RPAREN or CobolLexer.FNARG_RPAREN or CobolLexer.REF_RPAREN) depth--;
                }
                continue;
            }
            if ((k == CobolLexer.OF || k == CobolLexer.IN) && TokenStream.LA(t + 1) != Antlr4.Runtime.TokenConstants.EOF) { t += 2; continue; }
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
    protected bool IsBareInspectReplacingPair() => !BeginsInspectPhrase(TokenStream.LA(1));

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
    protected bool pointerOperandHere() => !KeywordContinuesFrom(Interpreter.atn.ruleToStopState[Context.RuleIndex]);

    /// <summary>
    /// The DISPLAY directive's <c>PARAMETER compilation-variable-name-1</c> operand (ISO §2023:7.3.12.2): the
    /// word PARAMETER followed by a word. PARAMETER is a word of the lexer (a compiler-directive word, §2023:8.12, so never a
    /// compilation-variable-name, §2023:7.3.11.3 SR1), told apart here by its text. Read-only over the token stream
    /// (<see cref="Antlr4.Runtime.ITokenStream.LA"/>).
    /// </summary>
    protected bool parameterPhraseAhead()
        => TokenStream.LT(1) is { Type: CobolLexer.IDENTIFIER } word
           && CobolKeywords.Same(word.Text, "PARAMETER")
           && TokenStream.LA(2) == CobolLexer.IDENTIFIER;

    /// <summary>
    /// COBOL-2002 boolean-condition discriminator (ISO §2023:8.8.4.2.2 / §2023:8.8.4.3): true when a boolean OPERATOR
    /// (B-AND / B-OR / B-XOR / B-NOT / a B-SHIFT-*) appears in the CURRENT condition ahead of the parse position,
    /// before any condition boundary — or a parenthesized boolean LITERAL, the one operator-free boolean expression
    /// the token stream can identify (<see cref="ParenRunOpensOnBoolLiteral"/>). It is the ONE boolean-operand
    /// discriminator of every <c>{boolExprAhead()}?</c> site, the compile-time directive fragments
    /// (<c>compileTimeOperand</c> / <c>cceRelationOrBoolean</c>) included, so the runtime and compile-time lanes
    /// recognize the same boolean expressions. This gates a dedicated <c>primaryCondition</c> alternative WITHOUT touching the
    /// shared <c>comparisonExpression</c> rule (whose modification regressed subscript/ref-mod comparisons at
    /// 2002+, DEVLOG 621) — a normal comparison (no B-op ahead) returns false and falls to comparisonExpression
    /// unchanged. The scan stops at the condition's end: a period, the logical connectives (AND/OR/THEN/ELSE),
    /// a WHEN / ALSO / END-* / UNTIL / VARYING, or any token a statement begins with (<see cref="ParserGrammarFacts.StatementOpeners"/>, so it
    /// never crosses into an IF body), and is window-capped. Read-only over the token stream — safe for ANTLR's repeated prediction calls.
    /// </summary>
    protected bool boolExprAhead()
    {
        // Fires at ALL editions (superset parse — residue migration #2): a below-2002 boolean condition must PARSE so
        // the bind-time gate can name COBOL0900, rather than fail as a generic parse error. A B-op-free comparison
        // still returns false and falls to comparisonExpression unchanged (the shared rule is untouched — DEVLOG 621).
        int prev = 0;   // token immediately BEFORE position i (0 = condition start — a leading binary B-op has no left operand)
        for (int i = 1; i <= 96; i++)
        {
            int t = TokenStream.LA(i);
            switch (t)
            {
                // A BINARY boolean operator is genuine ONLY with a completed operand immediately before it. A leading /
                // operand-less occurrence is a §2023:8.9 user data-name below 2002 (IF B-AND = 5) — NOT the operator, so it
                // must fall to the normal comparison unchanged (else a plain comparison mis-gates as boolean, and RETRY
                // #4's sibling mis-fire class returns). Below 2002 B-AND/B-OR/B-XOR are legal user words; at ≥2002 the
                // §2023:8.9 funnel already reserves them, so a leading occurrence is a name-slot error either way — never here.
                // The four boolean SHIFT operators (§2023:8.8.2 GR8, 2023) are NEVER legal user words (absent from
                // DataNameTokens), so a shift token always IS the operator — detecting it here recognizes a shift-only
                // boolean expression (e.g. `A B-SHIFT-L 2`), which no binary/unary B-op precedes. The token set is
                // BooleanOperatorTokens, the ONE list the binder's discriminator reads too.
                case int when BooleanOperatorTokens.IsInfix(t):
                    if (IsBoolOperandTerm(prev)) return true;
                    break;
                // UNARY prefix B-NOT is genuine when a boolean operand can immediately FOLLOW (IF B-NOT A), not when it
                // heads a comparison as a user data-name (IF B-NOT = 5).
                case int when BooleanOperatorTokens.IsPrefix(t):
                    if (IsBoolOperandStart(TokenStream.LA(i + 1))) return true;
                    break;
                // An OPERATOR-FREE parenthesized boolean literal — `(B"101")` — is a boolean expression with no
                // B-operator in it at all (see ParenRunOpensOnBoolLiteral). GROUPING-PAREN-ONLY: a
                // function argument list (FNARG_LPAREN) or a reference's subscript list (REF_LPAREN) is an operand's
                // own parenthesis, never a boolean group.
                case CobolLexer.LPAREN:
                    if (ParenRunOpensOnBoolLiteral(i)) return true;
                    break;
                // ── Condition boundaries: no B-operator can belong to THIS condition past here ──
                case CobolLexer.DOT:
                case CobolLexer.AND:
                case CobolLexer.OR:
                case CobolLexer.THEN:
                case CobolLexer.ELSE:
                case CobolLexer.WHEN:
                // ALSO separates the selection subjects / objects of an EVALUATE (§2023:14.9.13.2): a condition never
                // contains it, so a B-operator written in a LATER ALSO operand does not belong to this one — without
                // the boundary `EVALUATE X ALSO A B-AND B` made the scan for subject X see the second subject's operator.
                case CobolLexer.ALSO:
                case CobolLexer.END_IF:
                case CobolLexer.END_PERFORM:
                case CobolLexer.END_EVALUATE:
                case CobolLexer.END_SEARCH:
                case CobolLexer.UNTIL:
                case CobolLexer.VARYING:
                case CobolLexer.TIMES:
                case TokenConstants.EOF:
                    return false;
                // A statement's verb: the condition ends where the IF/WHEN body begins, so the scan never crosses into a
                // body that may itself hold a boolean COMPUTE. The verbs are the grammar's, read off the ATN
                // (StatementOpeners), never a list: a statement the grammar gains ends the scan too.
                case int when ParserGrammarFacts.StatementOpeners.Contains(t):
                    return false;
            }
            prev = t;
        }
        return false;
    }

    /// <summary>Are the next <paramref name="count"/> tokens ONE character-string — each starting at the character
    /// after the previous one's last (no space, no hidden-channel token between them)? The comma-decimal literals
    /// <c>123,45</c> and <c>,45</c> are assembled from tokens (§2023:8.3.3.3.2), and a space before the comma begins a
    /// NEW character-string (§2023:8.3.5). A left-edge predicate, so it steers prediction.</summary>
    protected bool tokensAreContiguous(int count) => TokensAreContiguousFrom(1, count);

    /// <summary>Is the next character-string a SIGNED integer literal — a '+' or '-' with the integer's digits directly after
    /// it (§2023:8.3.3.3.2 SR2: a sign "shall appear as the leftmost character of the literal")? The <c>integerLiteral</c>
    /// rule parses such a sign only so that the one integer-n screen refuses it by its rule. The predicate
    /// asks for the digits too, so a position that expects an integer-n and meets anything else (<c>RESERVE AREAS</c>) admits
    /// no sign there, and its refusal still names what it expects as before: an integer literal.</summary>
    protected bool signedIntegerAhead() =>
        TokenStream.LA(1) is CobolLexer.PLUS or CobolLexer.MINUS && TokenStream.LA(2) == CobolLexer.INTEGERLIT
        && TokensAreContiguousFrom(1, 2);

    /// <summary><see cref="tokensAreContiguous"/> for the <paramref name="count"/> tokens starting at
    /// <c>LT(<paramref name="first"/>)</c>.</summary>
    private bool TokensAreContiguousFrom(int first, int count) => TokensAreContiguous(TokenStream, first, count);

    /// <summary>How many tokens the UNSIGNED numeric literal at <c>LT(<paramref name="i"/>)</c> of
    /// <paramref name="stream"/> spans, or 0 when none starts there: one for a one-token literal and the unsigned
    /// integer, three for the contiguous comma decimal <c>1,5</c> and two for <c>,5</c> (numericLiteralCore's
    /// alternatives; a comma that no space follows is no separator, ISO §2023:8.3.5 SR2, so each is ONE character-string).
    /// The one reading of a literal's extent off the token stream, for the parser's predicates and for
    /// <c>CobolErrorStrategy</c>, which must not take <c>1,5</c>'s first token for a level-number.</summary>
    internal static int NumericLiteralWidth(ITokenStream stream, int i) => stream.LA(i) switch
    {
        CobolLexer.FLOATLIT or CobolLexer.COMMA_FLOATLIT or CobolLexer.DECIMALLIT => 1,
        CobolLexer.INTEGERLIT =>
            stream.LA(i + 1) == CobolLexer.COMMA && stream.LA(i + 2) == CobolLexer.INTEGERLIT
                && TokensAreContiguous(stream, i, 3) ? 3 : 1,
        CobolLexer.COMMA =>
            stream.LA(i + 1) == CobolLexer.INTEGERLIT && TokensAreContiguous(stream, i, 2) ? 2 : 0,
        _ => 0,
    };

    /// <summary>Are the <paramref name="count"/> tokens of <paramref name="stream"/> starting at
    /// <c>LT(<paramref name="first"/>)</c> ONE character-string (see <see cref="tokensAreContiguous"/>)?</summary>
    internal static bool TokensAreContiguous(ITokenStream stream, int first, int count)
    {
        for (int i = first; i < first + count - 1; i++)
        {
            var a = stream.LT(i);
            var b = stream.LT(i + 1);
            if (a is null || b is null || a.StopIndex + 1 != b.StartIndex) return false;
        }
        return true;
    }

    /// <summary>The indexes of the tokens that begin their fixed-form line in area A, at an edition whose reference format has
    /// areas (<see cref="Preprocessor.FixedFormAreas.LineOpeningsInAreaA"/>), set by the front end beside
    /// <see cref="Edition"/> for every parse; empty from COBOL-2002 on, in free form, and for a parser no front end set up.</summary>
    public IReadOnlySet<int> AreaAOpenings { get; set; } = System.Collections.Frozen.FrozenSet<int>.Empty;

    /// <summary>Does <paramref name="token"/> begin its fixed-form line in area A (<see cref="AreaAOpenings"/>)? The one
    /// question the parse and its error recovery (<c>CobolErrorStrategy</c>) ask of a token's reference-format area.</summary>
    internal bool OpensAreaA(IToken token) => AreaAOpenings.Count != 0 && AreaAOpenings.Contains(token.TokenIndex);

    /// <summary>⛔ DOES <paramref name="token"/>, WHERE THE PARSE STANDS NOW, BEGIN THE NEXT ENTRY OR THE NEXT PROCEDURE HEADER?
    /// In the COBOL-85 reference format a sentence, entry, phrase or clause is continued "by starting subsequent
    /// line(s) in area B" (§1985:IV.7.2.2), and "successive sentences or entries either begin in area B" (§1985:IV.7.3.3), so a
    /// token that begins its line in area A is no more of what stands before it. Two arms, one per division whose text the areas
    /// govern:
    /// <list type="bullet">
    /// <item>the DATA division: an INTEGER there is the next entry's level-number. "Each Data Division entry begins with a
    /// level indicator or a level-number" and "the last clause is always terminated by a separator period" (§1985:IV.7.4);</item>
    /// <item>a SENTENCE of the procedure division: a word or integer that begins its line in area A and writes a header (the
    /// separator period or SECTION follows it) is the next paragraph's or section's name. "The paragraph header or
    /// paragraph-name starts in area A" (§1985:IV.7.3.3) and "the section header must start in area A" (§1985:IV.7.3.2).</item>
    /// </list>
    /// The parse does not ask: the token stream carries the separator period before such a token
    /// (<see cref="MissingPeriodStream"/>), which ended the entry or sentence before it. The error recovery asks, for a token
    /// that stands at a fault: the follower is the next token on the default channel. False at every edition without areas
    /// (<see cref="AreaAOpenings"/> is empty).</summary>
    internal bool OpensTheNextEntry(IToken token)
    {
        if (AreaAOpenings.Count == 0 || !AreaAOpenings.Contains(token.TokenIndex)) return false;
        for (RuleContext? context = Context; context is not null; context = context.Parent)
        {
            if (context.RuleIndex == CobolParserCore.RULE_sentence)
                return (TokenSpan.NextDefault(TokenStream, token.TokenIndex)?.Type ?? TokenConstants.EOF) is CobolLexer.DOT or CobolLexer.SECTION;
            if (context.RuleIndex == CobolParserCore.RULE_dataDivision) return token.Type == CobolLexer.INTEGERLIT;
        }
        return false;
    }

    /// <summary>⛔ A NUMERIC LITERAL THAT IS THE LEFT OPERAND OF AN ARITHMETIC OPERATOR IS NOT A STANDALONE ARGUMENT
    /// (decision R59). Every USING-argument list (CALL §2023:14.9.4.2, INVOKE §2023:14.9.23.2, the inline
    /// method invocation §2023:8.4.3.4.2) prints the keyword-less operand brace
    /// <c>{ arithmetic-expression-1 | boolean-expression-1 | identifier | literal | OMITTED }</c>, and an
    /// argument list is juxtaposition, so <c>5 + 1</c> is either the ONE expression <c>5 + 1</c> or the two
    /// arguments <c>5</c> and <c>+ 1</c>. The operator tokens of the default lexer mode carry no spacing, but a
    /// sign separated from its digits is not a literal at all (§2023:8.3.3.3.2 SR2 — it "shall appear as the leftmost
    /// character of the literal") and an arithmetic operator is "preceded by a space and followed by a space"
    /// (§2023:8.7.1), so a <c>+ 1</c> after an operand is the binary operator, never a new argument: the expression
    /// wins. The test is on the LITERAL arm because a literal is one token (two or three for the
    /// comma-decimal forms) and the scan over it is exact; an identifier is not scanned at all — the
    /// <c>arithmeticExpression</c> arm simply precedes the <c>dataReference</c> arm's territory, which the
    /// grammar does not name in these lists (the binder recovers the sole identifier, GR8 of §2023:14.9.4.4).
    /// A left-edge predicate, so it steers prediction. Read-only over the token stream.</summary>
    protected bool numericLiteralIsLeftOperand()
    {
        int i = 1;
        // The literal's OWN sign is contiguous with its digits; a separated sign is the operator of an expression
        // that starts here, which no literal alternative can carry.
        if (TokenStream.LA(i) is CobolLexer.PLUS or CobolLexer.MINUS)
        {
            if (!TokensAreContiguousFrom(i, 2)) return false;
            i++;
        }
        int width = NumericLiteralWidth(TokenStream, i);
        return width != 0
            && TokenStream.LA(i + width) is CobolLexer.PLUS or CobolLexer.MINUS or CobolLexer.STAR
                or CobolLexer.SLASH or CobolLexer.POWER;
    }

    /// <summary>The ARGUMENT-scoped twin of <see cref="boolExprAhead"/> (FMT-15.45.2): does a boolean
    /// operator belong to THIS intrinsic-function argument? §2023:8.4.3.2.3 SR8 admits "a boolean expression" as
    /// argument-1 and §2023:15.3 AR3 names it for a Boolean argument (INTEGER-OF-BOOLEAN(BIT-A B-AND BIT-B)). The
    /// scan stops where the ARGUMENT ends — a depth-0 comma, the argument list's ')', or a SPACE-SEPARATED
    /// boundary: two adjacent operand terms with no operator between them (AR-15.3-3 — boolean
    /// expressions connect every term with a B-operator, so `CONCAT(WS-A B1 B-AND B2)` ends WS-A's argument at
    /// B1 and the B-AND belongs to the LATER argument; the old scan predicated EVERY argument of the list into
    /// the boolean alternative once ANY later one held a depth-0 B-operator). A '(' directly after a term is
    /// that term's subscript/ref-mod — the parser's own reading — never a new term. `COMPUTE BR = FUNCTION
    /// BOOLEAN-OF-INTEGER(5, 8) B-AND BB` still does not mistake its numeric argument for a boolean one.
    /// The 512-token cap is the implementor's scan bound: with the boundary arm the scan ends at the first
    /// adjacent-term pair, so only ONE argument written as a single >512-token boolean expression could ever
    /// reach it (it would fall to the non-boolean alternative and draw a bind diagnostic, never parse silently
    /// wrong).</summary>
    protected bool boolArgAhead()
    {
        int prev = 0, depth = 0;
        for (int i = 1; i <= 512; i++)
        {
            int t = TokenStream.LA(i);
            if (depth == 0 && IsBoolOperandTerm(prev) && IsTermStartToken(t))
                return false;   // adjacent operand terms — a space-separated argument boundary
            switch (t)
            {
                // The operator-free parenthesized boolean literal, the same recognition boolExprAhead makes.
                // A grouping '(' straight after a completed term at depth 0 STARTS A NEW TERM ('s space-separated boundary; a
                // subscript / ref-mod '(' is REF_LPAREN), so `CONCAT("A" (B"1"))` is two arguments, not one boolean expression.
                case CobolLexer.LPAREN when depth == 0 && IsBoolOperandTerm(prev) && ParenRunOpensOnBoolLiteral(i):
                    return false;
                case CobolLexer.LPAREN when ParenRunOpensOnBoolLiteral(i):
                    return true;
                case CobolLexer.LPAREN: case CobolLexer.FNARG_LPAREN: case CobolLexer.REF_LPAREN: depth++; break;
                case CobolLexer.RPAREN: case CobolLexer.FNARG_RPAREN: case CobolLexer.REF_RPAREN:
                    if (depth == 0) return false;   // the argument list's ')' — this argument is over
                    depth--; break;
                case CobolLexer.COMMA:
                    if (depth == 0) return false;   // the next argument
                    break;
                case int when BooleanOperatorTokens.IsInfix(t):
                    if (IsBoolOperandTerm(prev)) return true;
                    break;
                case int when BooleanOperatorTokens.IsPrefix(t):
                    if (IsBoolOperandStart(TokenStream.LA(i + 1))) return true;
                    break;
                case CobolLexer.DOT:
                case TokenConstants.EOF:
                    return false;
            }
            prev = t;
        }
        return false;
    }

    /// <summary>Does the grouping-paren run starting at <c>LA(<paramref name="i"/>)</c> open on a boolean literal —
    /// <c>(B"101")</c>, <c>((B"1") B-OR …)</c>? ISO §2023:8.8.2 lists "a boolean expression enclosed in parentheses" as a
    /// boolean expression and rule 1 lets one begin with '(' followed (Table 4, row '(') by a literal, so such an
    /// operand is boolean although it carries NO B-operator — the shape a B-operator scan alone misses, which made
    /// <c>&gt;&gt;DEFINE X AS (B"101")</c> and <c>IF (B"1") = F</c> malformed. The token run is
    /// decisive, not a guess: a boolean literal is never an arithmetic operand (§2023:8.8.1.1), so a grouping '(' whose
    /// first operand is one can only open a boolean expression. A subscript / reference-modifier '(' is REF_LPAREN
    /// and a function-argument '(' is FNARG_LPAREN, so neither reaches this test.
    /// An operator-free parenthesized boolean IDENTIFIER (<c>(F)</c>) is NOT decidable from tokens — its category is
    /// a binding fact — and stays with the binder.</summary>
    private bool ParenRunOpensOnBoolLiteral(int i)
    {
        int k = i;
        // GROUPING-PAREN-ONLY: a function argument list's FNARG_LPAREN opens no parenthesized boolean expression.
        while (TokenStream.LA(k) == CobolLexer.LPAREN) k++;
        return TokenStream.LA(k) == CobolLexer.BOOLLIT;
    }

    /// <summary>An operand-ENDING token — an operand can end with an identifier, a right paren, or a literal. Used by
    /// <see cref="boolExprAhead"/> to confirm a binary B-operator has a genuine LEFT operand (so a §2023:8.9 user data-name
    /// spelled B-AND/B-OR/B-XOR heading a comparison below 2002 is not mistaken for the operator).</summary>
    /// <remarks>FNARG_RPAREN is the function ARGUMENT-LIST ')' (ISO §2023:8.4.3.2.3 SR6) — the same
    /// character, a different token type. A function result IS an operand, so `FUNCTION f(x) B-AND y` ends its
    /// left operand on that token; without it here the predicate would answer false and the whole condition
    /// would take the comparison path instead. Found by sweeping every consumer of the plain paren types after
    /// a second copy of this same omission cost 31 NIST regressions.</remarks>
    private static bool IsBoolOperandTerm(int t) => t is
        CobolLexer.IDENTIFIER or CobolLexer.RPAREN or CobolLexer.REF_RPAREN or CobolLexer.FNARG_RPAREN
        or CobolLexer.INTEGERLIT or CobolLexer.DECIMALLIT or CobolLexer.FLOATLIT or CobolLexer.COMMA_FLOATLIT
        or CobolLexer.STRINGLIT or CobolLexer.NATLIT or CobolLexer.HEXLIT or CobolLexer.BOOLLIT
        or CobolLexer.SIGNED_INTEGERLIT or CobolLexer.SIGNED_DECIMALLIT;

    /// <summary>A token that STARTS A NEW TERM when it directly follows a completed operand term (kb/Work
    ///  — <see cref="boolArgAhead"/>'s space-separated argument boundary): an identifier, any literal,
    /// figurative ZERO, a unary B-NOT, or the FUNCTION keyword opening a nested call. Deliberately NOT a paren:
    /// a REF_LPAREN straight after a term is that term's subscript/ref-mod, the parser's own reading, and a
    /// FNARG_LPAREN follows a function name, never a completed term.</summary>
    private static bool IsTermStartToken(int t) => BooleanOperatorTokens.IsPrefix(t) || t is
        CobolLexer.IDENTIFIER or CobolLexer.ZERO or CobolLexer.ZEROS or CobolLexer.ZEROES
        or CobolLexer.FUNCTION
        or CobolLexer.INTEGERLIT or CobolLexer.DECIMALLIT or CobolLexer.FLOATLIT or CobolLexer.COMMA_FLOATLIT
        or CobolLexer.STRINGLIT or CobolLexer.NATLIT or CobolLexer.HEXLIT or CobolLexer.BOOLLIT
        or CobolLexer.SIGNED_INTEGERLIT or CobolLexer.SIGNED_DECIMALLIT;

    /// <summary>An operand-STARTING token — a boolean operand can start with an identifier, '(', a nested B-NOT, a
    /// boolean literal, or figurative ZERO. Confirms a prefix B-NOT is a genuine unary operator.</summary>
    /// <remarks>GROUPING-PAREN-ONLY: FNARG_LPAREN and REF_LPAREN are deliberately absent. An operand
    /// that STARTS with a parenthesis is a parenthesized sub-expression, and that paren is always a plain LPAREN; a
    /// function operand starts with the FUNCTION keyword or its name, never with the argument-list '(', and a
    /// reference's own '(' follows its name.</remarks>
    private static bool IsBoolOperandStart(int t) => BooleanOperatorTokens.IsPrefix(t) || t is
        CobolLexer.IDENTIFIER or CobolLexer.LPAREN
        or CobolLexer.BOOLLIT or CobolLexer.ZERO or CobolLexer.ZEROS or CobolLexer.ZEROES;

    /// <summary>
    /// COBOL-2002 RETRY-phrase forward detector (ISO §2023:14.7.9) for the OPEN clause, where the phrase sits inside the
    /// <c>openFileSpec+</c> file-name list and <c>RETRY</c> is a legal §2023:8.9 user-defined word below 2002. Returns
    /// true only when the tail after RETRY is UNAMBIGUOUSLY a retry phrase — it contains a numeric count
    /// (<c>n TIMES</c> | <c>FOR? n SECONDS</c>): an integer can never be a file name, so RETRY must be the phrase
    /// keyword, AND at least one further file-name token remains before the sentence terminator (<c>openFileSpec+</c>
    /// stays satisfiable). <c>RETRY FOREVER</c> (FOREVER is a §2023:8.10 user-legal word) and a bare <c>RETRY name</c> are
    /// genuinely ambiguous below 2002, so they return false and DEFER to <c>is2002()</c> — below 2002 they parse as
    /// file names (INV-1 continuity), never a wrong edition claim (fail-safe: a missed gate degrades to a neutral
    /// parse error). The other five RETRY sites name their file BEFORE the phrase, so they carry no ambiguity and
    /// are bind-gated directly (no forward detect needed). Read-only over the token stream — safe for ANTLR's
    /// repeated prediction calls.
    /// </summary>
    protected bool retryPhraseAhead()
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
                // FOREVER is user-legal (ambiguous); a boundary means no numeric tail was found. Defer to is2002().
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
    public static readonly int[] WhenOperandStopTokens =
    {
        CobolLexer.PARSE,
    };

    /// <summary>
    /// True when LT(1) MAY continue a Format-3 WHEN operand list — i.e. it is not one of
    /// <see cref="WhenOperandStopTokens"/>. Gates only the CONTINUATION of the operand list (the first operand
    /// after WHEN / WHEN EXCEPTION is taken unconditionally), so a WHEN body's leading verb cannot be annexed as
    /// a spurious operand. (ISO §2023:14.9.28.2 Format 3; design §1.2–§1.5.)
    /// </summary>
    protected bool whenOperandAhead()
    {
        int la1 = TokenStream.LA(1);
        foreach (int stop in WhenOperandStopTokens)
            if (la1 == stop) return false;
        return true;
    }

    /// <summary>
    /// ISO §2023:14.5.3.3: whether the conditional phrase the token stream holds next is the next phrase of the statement
    /// that owns <paramref name="phrases"/> — the one predicate of the one <c>conditionalPhrases</c> rule (kb/Work
    /// PB3830). The decision is <see cref="Parsing.ConditionalPhraseAssociation.Associates"/>; this reads the edition
    /// because which general formats a statement has is an edition fact (the CALL statement's ON OVERFLOW format is
    /// printed 85–2014 only), and a phrase belongs to a statement only when a format the edition prints admits it.
    /// </summary>
    protected bool conditionalPhraseAssociates(CobolParserCore.ConditionalPhrasesContext phrases) =>
        Parsing.ConditionalPhrases.KindAhead(TokenStream) is { } next
        && Parsing.ConditionalPhraseAssociation.Associates(phrases, next, Edition);
}
