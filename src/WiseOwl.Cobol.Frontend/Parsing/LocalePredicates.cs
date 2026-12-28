// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>The predicates of the locale facility: the LOCALE clause and phrases of the SPECIAL-NAMES paragraph, the CHARACTER
/// CLASSIFICATION clause, SET formats 11 and 12 and the locale PICTURE. Their keywords are words read by their text
/// (<see cref="WordPredicates.Word"/>). A predicate type of the parser (<see cref="CobolParserCoreBase.Locale"/>); the grammar's
/// predicate actions call it.</summary>
internal sealed class LocalePredicates(CobolParserCoreBase parser)
{
    private ITokenStream TokenStream => parser.TokenStream;

    /// <summary>The OBJECT-COMPUTER CHARACTER CLASSIFICATION clause is ahead (ISO §2023:12.3.6.2).
    /// CLASSIFICATION is not a lexer token (a plain word at COBOL-85), so the clause is recognized by the text of
    /// its one REQUIRED word: printed folio 285 underlines CLASSIFICATION and leaves CHARACTER plain, making
    /// CHARACTER an optional word (§2023:5.2.3).
    /// <para>A left-edge predicate. It is not asserted after the CHARACTER token is matched,
    /// which would be sound only while CHARACTER is mandatory: a predicate reached mid-alternative does not steer
    /// prediction, it throws once the alternative has been committed to. With CHARACTER optional the rule can
    /// open on an ordinary word, so this reads both spellings from the left edge, <c>CHARACTER CLASSIFICATION
    /// …</c> and a bare <c>CLASSIFICATION …</c>.</para>
    /// <para>It demands that the clause continue: it steers the name slots, and <c>OBJECT-COMPUTER. CLASSIFICATION.</c> names a
    /// computer at COBOL-85, which has no such clause. From 2002 the word is a keyword at that position (§2023:8.10), and
    /// <see cref="CobolParserCoreBase.ExitRule"/> refuses the name the slot took. That shape check is
    /// the same one <see cref="localeClauseAhead"/> uses to keep off the '85 switch entry.</para></summary>
    internal bool classificationAhead()
    {
        int i = parser.Words.Word(TokenStream.LT(1), "CHARACTER") ? 2 : 1;
        if (!parser.Words.Word(TokenStream.LT(i), "CLASSIFICATION")) return false;
        return TokenStream.LT(i + 1) is { } next && next.Type is not (CobolParserCore.DOT or TokenConstants.EOF);
    }

    /// <summary>The left edge of <c>characterClassificationClause</c>: the clause is ahead (<see cref="classificationAhead"/>), or its
    /// word stands where the paragraph's general format still permits the clause. The clause stands within choice indicators, so it is
    /// written at most once (§2023:5.2.6.4), and in a paragraph that has it CLASSIFICATION is a user-defined word: a second
    /// locale-name or alphabet-name-2.</summary>
    internal bool classificationClauseHere()
        => classificationAhead()
           || parser.Words.Word(TokenStream.LT(parser.Words.Word(TokenStream.LT(1), "CHARACTER") ? 2 : 1), "CLASSIFICATION") && !ClassificationClauseWritten();

    /// <summary>Has the OBJECT-COMPUTER paragraph its CHARACTER CLASSIFICATION clause already, before the next token? The first
    /// CLASSIFICATION that no word introducing an alphabet-name or a locale-name precedes heads it.</summary>
    private bool ClassificationClauseWritten()
    {
        for (int back = 1; TokenStream.LT(-back) is { Type: not CobolParserCore.OBJECT_COMPUTER } word; back++)
            if (parser.Words.Word(word, "CLASSIFICATION")
                && TokenStream.LT(-back - 1)?.Type is not (CobolParserCore.SEQUENCE or CobolParserCore.IS or CobolParserCore.ALPHANUMERIC
                    or CobolParserCore.NATIONAL))
                return true;
        return false;
    }

    private static readonly string[] LocaleCategories =
        ["LC_ALL", "LC_COLLATE", "LC_CTYPE", "LC_MESSAGES", "LC_MONETARY", "LC_NUMERIC", "LC_TIME", "USER-DEFAULT"];

    /// <summary>True when the token spells one of the §2023:14.9.39 Format-11 locale-category words (LC_… /
    /// USER-DEFAULT), through the <see cref="WordPredicates.Word"/> funnel so the directive reaches them.</summary>
    private bool IsLocaleCategory(IToken? t) => Array.Exists(LocaleCategories, c => parser.Words.Word(t, c));

    /// <summary>A word written where Formats 11 and 12 print a category: a category, USER-DEFAULT, or, where LOCALE is a reserved
    /// word, any other word, which the binder refuses by name.</summary>
    private bool IsLocaleOperandWord(IToken? t) =>
        IsLocaleCategory(t) || t?.Type == CobolLexer.IDENTIFIER && parser.EditionWords.editionHasSetLocale();

    /// <summary>SET LOCALE {LC_… | USER-DEFAULT} TO … (ISO §2023:14.9.39 Format 11), a left-edge predicate
    /// (LT(1) is the SET token itself): true when LT(2) spells LOCALE, words follow it and TO follows them, the
    /// format's own keywords, plain words reserved 2002+ (§2023:8.9); below 2002 they are user words and a SET of a data
    /// item named LOCALE keeps its '85 reading. Where LOCALE is reserved no other SET format writes the word there, so a word
    /// that is no category is the statement's own mistake, which the binder names (COBOL1666).</summary>
    internal bool setLocaleAhead()
    {
        if (!parser.Words.Word(TokenStream.LT(2), "LOCALE")) return false;
        if (TokenStream.LT(3) is not { } cat || !IsLocaleOperandWord(cat)) return false;
        // The category operand is a SET (choice indicators): LT(3), LT(4), … are words until the TO (bounded,
        // seven categories exist, so eight words is already malformed and the ordinary SET forms get it).
        int i = 4;
        while (i <= 10 && IsLocaleOperandWord(TokenStream.LT(i))) i++;
        if (!parser.Words.Word(TokenStream.LT(i), "TO")) return false;
        // Edition-gated only for the USER-DEFAULT-first shape. `SET LOCALE LC_… TO x` has NO
        // COBOL-85 reading, LC_ALL … LC_TIME carry an underscore, which is not an '85 word character (§2023:8.3.2.1;
        // Constructs.UserWordUnderscore2002), so the shape is recognized at every edition and the one construct gate
        // (set-locale-2002, ProcedureConstructGate.CheckSetLocaleStatement) answers below 2002 with the explanatory introduction diagnostic
        // instead of "'LOCALE' is not defined". `SET LOCALE USER-DEFAULT TO x` IS a legal '85 Format-1 statement (two
        // receivers named LOCALE and USER-DEFAULT), so that shape keeps its '85 reading below 2002.
        // Keys on the written spelling deliberately: the escape is about lexical shape (an underscore is not an
        // '85 word character), so a >>COBOL-WORDS synonym spelled without one correctly falls to the edition test.
        return CobolKeywords.StartsWith(cat.Text, "LC_") || parser.EditionWords.editionHasSetLocale();
    }

    /// <summary>SET identifier-11 TO LOCALE {LC_ALL | USER-DEFAULT} (ISO §2023:14.9.39 Format 12), a
    /// left-edge predicate: scans past identifier-11 (a bounded token walk to the first TO before the statement's
    /// period) and answers true when the word after TO spells LOCALE and another word follows it. The format admits
    /// LC_ALL and USER-DEFAULT there; every other word is the binder's to refuse by name (COBOL1666).</summary>
    internal bool saveLocaleAhead()
    {
        // A category or USER-DEFAULT is recognized at every edition: `SET p TO LOCALE LC_ALL` has no '85 reading (the
        // underscore) and `SET p TO LOCALE USER-DEFAULT` would be a Format-1 SET followed by a stray word, a parse error
        // either way; so the set-save-locale-2002 gate answers below 2002.
        for (int i = 2; i <= 40; i++)
        {
            var t = TokenStream.LT(i);
            if (t is null || t.Type == TokenConstants.EOF || t.Type == CobolLexer.DOT) return false;
            if (parser.Words.Word(t, "TO"))
                return parser.Words.Word(TokenStream.LT(i + 1), "LOCALE") && IsLocaleOperandWord(TokenStream.LT(i + 2));
        }
        return false;
    }

    /// <summary>PICTURE Format 2 (locale): the word after the picture character-string spells LOCALE (ISO
    /// §2023:13.18.40.2 `PIC IS character-string-1 LOCALE [IS locale-name-1] SIZE IS integer-1`).
    /// <para>Not edition-gated (the ORDER TABLE precedent, <c>orderTableClause</c>): no data description
    /// clause begins with a user-defined word, so at '85 a word LOCALE immediately after a PIC_STRING can begin
    /// nothing else, there is no legal '85 reading to protect (unlike <see cref="localeClauseAhead"/>'s
    /// implementor-switch hazard, which does not exist inside a data description entry). Recognizing the phrase at
    /// every edition is what lets the one construct gate (<c>picture-locale-format2-2002</c>) answer below 2002
    /// with the explanatory introduction diagnostic instead of a raw ANTLR error at SIZE.</para></summary>
    internal bool pictureLocaleAhead() => parser.Words.Word(TokenStream.LT(1), "LOCALE");

    /// <summary>Does the source write a LOCALE clause of the SPECIAL-NAMES paragraph at <paramref name="opening"/>, a token already read
    /// (<see cref="localeClauseAhead"/> asked there)? Diagnosis only: the clause's keyword is a word read by its text, so a clause
    /// whose locale-name is no word opens the error production's run instead, and that run is no foreign clause.</summary>
    internal bool WritesALocaleClause(IToken opening)
    {
        int here = TokenStream.Index;
        TokenStream.Seek(opening.TokenIndex);
        try { return localeClauseAhead(); }
        finally { TokenStream.Seek(here); }
    }

    /// <summary>
    /// True when a SPECIAL-NAMES entry is the §2023:12.3.7 <c>LOCALE locale-name-1 IS {external-locale-name-1 |
    /// literal-4}</c> clause: an <b>§2023:A.4.9 item 10</b> optional-locale element ("SPECIAL-NAMES paragraph: LOCALE
    /// clause and LOCALE phrases in the ALPHABET clause").
    /// <para>Why a text predicate and not a lexer token. LOCALE <i>is</i> reserved at 2002+ (§2023:8.9;
    /// <c>reserved-words.json</c> r2002/r2014/r2023), so a token would be defensible, but the intrinsic side
    /// depends on it arriving as a bare word: <c>IntrinsicArgumentBinder.KeywordWordOf</c> detects
    /// <c>LOWER-CASE(x LOCALE …)</c> precisely because the phrase parses as ordinary space-separated arguments.
    /// Tokenizing LOCALE would silently break that detection, so the reservation stays modelled
    /// where the rest of §2023:8.9 lives and this reads the word.</para>
    /// <para>This predicate is not edition-gated. At COBOL-85 LOCALE is not reserved (r85 = false), so
    /// <c>SPECIAL-NAMES. LOCALE IS FOO.</c> is a legal implementor-switch entry there, and the shape check below keeps it
    /// parsing as one.</para>
    /// <para>The shape check (a following word, then is or the value) is what keeps it off that 85 switch entry
    /// even when the predicate is reached: a bare <c>LOCALE IS FOO</c> has no locale-name and is not this clause.
    /// </para>
    /// </summary>
    internal bool localeClauseAhead() => LocaleClauseAt(1);

    private bool LocaleClauseAt(int at) => IsLocaleClause(TokenStream.LT(at), TokenStream.LT(at + 1));

    private bool IsLocaleClause(IToken first, IToken? next)
    {
        if (!parser.Words.Word(first, "LOCALE")) return false;
        // LOCALE <locale-name> [IS] <external-locale-name | literal>: the second token is the locale-name, a word,
        // so the '85 implementor-switch shapes `LOCALE IS x` / `LOCALE ON|OFF STATUS …` (IS/ON/OFF are tokens) are
        // excluded. Not edition-gated: "SPECIAL-NAMES. LOCALE IS FOO." is a legal '85 switch entry, but the word
        // test excludes that shape here, and `LOCALE FR IS "fr_FR"` has no '85 reading at all. Recognizing the clause
        // at every edition is what lets the one construct gate (special-names-locale-2002,
        // EnvironmentConstructGate.CheckLocaleClause) answer below 2002 with the explanatory introduction
        // diagnostic instead of a parse error at the clause's own literal, the ORDER TABLE precedent.
        return next is { } second
            && second.Type != CobolLexer.IS && second.Type != CobolLexer.ON && second.Type != CobolLexer.OFF
            && second.Type != CobolLexer.DOT && second.Type != TokenConstants.EOF
            && !parser.Words.Word(second, "IS");
    }

    /// <summary>A LOCALE clause opens here and ends the list before it: the left-edge predicate of the SPECIAL-NAMES lists whose
    /// items are words. LOCALE has no lexer token (<see cref="localeClauseAhead"/>) and is is an optional word of the clause
    /// (§2023:12.3.7.2), so nothing in the grammar keeps <c>LOCALE FR "fr-FR"</c> out of them. Where §2023:8.9 reserves LOCALE, the
    /// word is no user-defined word (§2023:8.3.2.1 SR1) and so no item; at COBOL-85 it may be a symbolic-character.</summary>
    internal bool localeClauseHere() => LocaleClauseOpensAt(1);

    private bool LocaleClauseOpensAt(int at) => parser.EditionWords.reservedHere("LOCALE") && LocaleClauseAt(at);

    /// <summary>Is a LOCALE clause (<see cref="localeClauseHere"/>) ahead within the run of words that begins here? Then an IS or are
    /// that ends the run is that clause's and not the one of a SYMBOLIC CHARACTERS group.</summary>
    internal bool localeClauseWithinWords()
    {
        int here = TokenStream.Index;
        if (_words is not { } read || here < read.From || here >= read.End || !ReferenceEquals(read.Of, TokenStream)) _words = read = Words(here, _words);
        return read.LastClause >= here;
    }

    /// <summary>The last run of words read, from the token it was read from to the one after it, and the last token in it that opens a LOCALE clause (-1: none):
    /// every word of a list asks about the rest of the list.</summary>
    private (ITokenStream Of, int From, int End, int LastClause)? _words;

    /// <summary>The run from <paramref name="from"/>, read by the place of each token, up to its end or to the run <paramref name="known"/>.</summary>
    private (ITokenStream Of, int From, int End, int LastClause) Words(int from, (ITokenStream Of, int From, int End, int LastClause)? known)
    {
        bool reserved = parser.EditionWords.reservedHere("LOCALE");
        int last = -1, at = from;
        IToken? before = null;
        for (; ; at++)
        {
            if (known is { } run && at == run.From && at > from && ReferenceEquals(run.Of, TokenStream))
            {
                if (before is not null && reserved && IsLocaleClause(before, TokenStream.Get(at))) last = before.TokenIndex;
                return (TokenStream, from, run.End, Math.Max(last, run.LastClause));
            }
            var t = TokenStream.Get(at);
            if (t.Channel != TokenConstants.DefaultChannel) continue;
            if (before is not null && reserved && IsLocaleClause(before, t)) last = before.TokenIndex;
            if (t.Type != CobolLexer.IDENTIFIER && !ParserGrammarFacts.IsKeywordNameToken(t.Type)) return (TokenStream, from, at, last);
            before = t;
        }
    }

    /// <summary>The left edge of a further operand of the ALPHABET clause's literal-phrase. A word is an operand as a constant-name
    /// (§2023:13.10.3 SR2), but not where it opens the next SPECIAL-NAMES clause.</summary>
    internal bool alphabetOperandHere() => !WordOpensNextClause(TokenStream.LA(1) == CobolLexer.COMMA ? 2 : 1, parser.Declared.ConstantEntryNames);

    /// <summary>The left edge of locale-name-2 in the ALPHABET clause's LOCALE phrase, which is optional (§2023:12.3.7.2).</summary>
    internal bool alphabetLocaleNameHere() => !WordOpensNextClause(1, LocaleClauseNames);

    /// <summary>Does the word at LT(<paramref name="at"/>) open a SPECIAL-NAMES clause that has no keyword token of its own: the LOCALE
    /// clause, or the entry of a switch-name, feature-name or device-name this implementation makes available (§2023:12.3.7.3 SR8),
    /// whose is is an optional word? A word the program declares as the name the position takes
    /// (<paramref name="declared"/>) is that name, whatever system-name it spells.</summary>
    private bool WordOpensNextClause(int at, HashSet<string> declared)
        => LocaleClauseOpensAt(at)
           || TokenStream.LT(at) is { Type: CobolLexer.IDENTIFIER } word && ImplementorNames.Lookup(word.Text) is not null
              && !declared.Contains(word.Text)
              && TokenStream.LA(at + 1) is CobolLexer.IDENTIFIER or CobolLexer.IS or CobolLexer.ON or CobolLexer.OFF;

    private HashSet<string>? _localeClauseNames;

    /// <summary>The locale-names the LOCALE clauses declare, read off the whole token stream once: the word after a LOCALE that is not
    /// the ALPHABET clause's LOCALE phrase, which follows the alphabet-name, its class or IS (§2023:12.3.7.2).</summary>
    private HashSet<string> LocaleClauseNames
    {
        get
        {
            if (_localeClauseNames is not null) return _localeClauseNames;
            var names = new HashSet<string>(CobolNames.Comparer);
            var tokens = TokenSpan.DefaultChannelTokens(TokenStream);
            for (int i = 2; i < tokens.Count - 1; i++)
                if (parser.Words.Word(tokens[i], "LOCALE") && tokens[i - 2].Type != CobolLexer.ALPHABET
                    && tokens[i - 1].Type is not (CobolLexer.IS or CobolLexer.ALPHANUMERIC or CobolLexer.NATIONAL))
                    names.Add(tokens[i + 1].Text);
            return _localeClauseNames = names;
        }
    }
}
