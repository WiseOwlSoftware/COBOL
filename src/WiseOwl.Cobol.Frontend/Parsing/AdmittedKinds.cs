// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Misc;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// The kind of element written, against the kinds the parse expects there. A syntax error at
/// a token no general format admits there is named by the kind the parse expects, not by the bare COBOL0001 or by a narrow
/// guess about one or two kinds. The parse at the token knows what it expects: the tokens its configurations take, with their
/// predicates evaluated there, and the context words the refusing text predicates tested
/// (<c>ResimulationWalk.AdmittedAt</c>). This names both sides in the standard's terms, keywords and
/// context words, the literal categories of §2023:8.3.3.1 ("alphanumeric, boolean, national, or numeric", with the integer
/// literal of §2023:8.3.3.3.2 among the numeric ones), a figurative constant, so every position of every general format is
/// named the same way, and a format added tomorrow is named the day it is added, with no table of statements or
/// clauses.
/// <para>What the parse expects, not what the standard prints. The grammar parses a superset of each general format
/// wherever a later phase names the departure better (INSPECT's tallying phrase takes FIRST and TRAILING for COBOL2269,
/// SET's integer-1 is any numeric literal for its bind check, a later edition's words are tokens at every edition), so
/// the expected elements can hold one the format does not print there. The sentence says "expected", the parser's own
/// word, and never "the general format admits only".</para>
/// <para>One exception is the words the targeted edition does not have. The grammar is the superset of the
/// four editions, so its expected set holds the 2002 boolean operators at COBOL-85 and the 2023 shift operators below
/// 2023: words ISO §2023:8.9 has not reserved there, which §2023:8.3.2.1 makes user-defined words. A keyword is named only where
/// <c>theEditionPrints</c> says a general format of the compile edition can print it
/// (<c>EditionWordPredicates.PrintsKeyword</c>: not a word the §2023:8.9 table or the §2023:8.10 row's <c>Introduced</c> edition
/// proves a later edition introduced).</para>
/// <para>Another is an element the edition prints elsewhere only, or nowhere. A literal class or an operator a later edition added
/// (a national literal, the concatenation operator) is no word a table reserves; a word the edition reserves for another place
/// (POINTER is STRING's word at COBOL-85, and a usage from 2002) passes the test of the word, so the place is asked too: what
/// the position takes only at places the compile edition prints nothing at (<see cref="EditionPlace"/>) is not
/// named.</para>
/// <para>A noise word is not an alternative. ISO §2023:8.3.2.4.3: "Within each format, uppercase words that
/// are not underlined are called optional words and may be specified at the user's option with no effect on the
/// semantics of the format." A word after which the parse admits exactly what it admitted without the word
/// (<c>aWordChangesNothing</c>: the IS of <c>USAGE [IS] usage</c>) is left out of the expected words, unless it is all
/// there is to name.</para>
/// <para>Five shapes, one rule (ISO §2023:5.2.1: the elements of a general format are written in its sequence):</para>
/// <list type="bullet">
///   <item><b>A closed position</b>: everything it expects can be named, no user-defined word, no separator period
///         (the construct cannot end here), no statement (a position where a statement may begin expects every
///         statement's opening word; one verb that another clause shares, DISPLAY among the USAGE keywords, makes no
///         statement position). The refusal names all of it:
///         <c>MEMORY SIZE 12 FOO</c> expects CHARACTERS, MODULES or WORDS; <c>SEGMENT-LIMIT IS .</c> an integer
///         literal; <c>USAGE 5</c> the usage keywords.</item>
///   <item><b>A literal or a user-defined word at a statement position</b>: the refusal says that a
///         statement may begin there and that the token cannot, and lists nothing else the position takes: a position
///         that follows an operand also takes what would lengthen it (<c>IF W-N = 1 5</c>: AND, OR, an operator), which
///         the parser has already left behind. A statement "begins with the first word of the statement name"
///         (§2023:14.5.3.1), the names are Table 12's (§2023:14.5.1), and neither a literal nor a user-defined word is one.</item>
///   <item><b>A literal at an open position that takes an operand</b> (a user-defined word or some literal): the
///         literals it expects are named, or that it expects none (<c>SET W-N TO "A"</c> expects a numeric literal,
///         never an alphanumeric one; <c>CALL "P" RETURNING 5</c> no literal).</item>
///   <item><b>A user-defined word at an open position that expects literals but no user-defined word</b>: both are
///         said.</item>
///   <item><b>A reserved word where an operand is due</b>: the position takes a user-defined word or a
///         literal and nothing that continues an operand (no punctuation or operator), so the element before the
///         token is incomplete (<c>OCCURS 0 TO TIMES</c>: the integer after TO is missing, <c>DISPLAY WHEN OTHER</c>: the
///         operand of the DISPLAY): the words and literals it takes are named, the user-defined words once. A separator
///         period where a statement's operand is due is worded the same way, naming the statement.</item>
/// </list>
/// <para>An open position that takes the separator period is left to the missing-period reading wherever a period
/// would let the sentence or entry that starts at the token follow: <c>01 W-X PIC X</c> then <c>05 W-Y PIC X.</c> is a
/// forgotten period before a level-number, never an integer literal the data description entry does not take
/// (hint 14; the closed-format residue arm excludes the same tokens).</para>
/// </summary>
internal static class AdmittedKinds
{
    /// <summary>The refusal sentence for <paramref name="token"/>, written where the parse takes
    /// <paramref name="admitted"/> (predicates evaluated at the token; <paramref name="unprinted"/> are those of them for which
    /// the compile edition prints nothing here, and they are not named) and the text predicates refusing it tested
    /// <paramref name="words"/>; null when the token is taken (the fault lies further on) or no shape applies.
    /// <paramref name="statementStart"/> is FIRST(<c>statementBlock</c>); <paramref name="theEditionPrints"/> says
    /// whether a general format of the compile edition can print a keyword, and a keyword it refuses
    /// is not named. <paramref name="aUserWordIsPrinted"/> is false where every user-defined word the position takes stands
    /// where a format specifies a literal and the compile edition has no constant-name to write there, or at a place where the edition prints nothing:
    /// the word is then no alternative to name. <paramref name="aWordChangesNothing"/> says whether a word, written there, leaves the parse
    /// admitting exactly what it admitted without it (the optional word of §2023:8.3.2.4.3), and such a word
    /// is no alternative to name. <paramref name="whatTheConstructBeforeCouldTake"/> is what the construct the parser
    /// completed just before the token could still take, or null where none was (the operand arm says an operand is due
    /// only where nothing of it is missing from <paramref name="admitted"/>). <paramref name="anOperandIsDue"/> is true when the sentence says that the element before
    /// the token is incomplete (a reserved word was written where an operand is due): the token is the next element's
    /// opening, which the structure around the fault resumes at, so the fault has no tail to discard.
    /// <paramref name="statementOpenAtAPeriod"/> is the name of the statement the parser is inside when <paramref name="token"/> is
    /// the separator period, or null: a period where such a statement's operand is due is refused by naming the statement.
    /// <paramref name="aReservedWordIsRefused"/> is true for a reserved word which every path of the position refuses by a predicate
    /// (<c>Admitted.RefusesTheReservedWord</c>): the token's type in <paramref name="admitted"/> stands for another word.
    /// <para><c>ZERO_ARITH</c> is named "the figurative constant ZERO" wherever the parse expects it. It is
    /// a token no program writes, and a ZERO written where the parse expects it becomes it: <c>ZeroTokenRewriter</c>
    /// makes it so by the ZERO's neighbours, and where no neighbour shows the arithmetic expression the parse does
    /// (<c>ZeroSignReading</c>: a figurative ZERO the slot refuses is read as the expression's operand), so after
    /// <c>SET IX TO</c> a ZERO written instead of <c>"A"</c> parses exactly as after <c>1 +</c>.</para></summary>
    public static string? Refusal(IToken token, IntervalSet admitted, IntervalSet unprinted, IReadOnlyCollection<string> words,
        Func<int, bool> aWordChangesNothing, IntervalSet statementStart, Func<bool> aPeriodLetsTheSentenceFollow,
        Func<string, bool> theEditionPrints, bool aUserWordIsPrinted, Func<IntervalSet?> whatTheConstructBeforeCouldTake,
        EditionInfo edition, string? statementOpenAtAPeriod, bool aReservedWordIsRefused, out bool anOperandIsDue)
    {
        anOperandIsDue = false;
        // The rule that the elements of a general format are written in its sequence, in the edition in force.
        string sequence = edition.FormatSequenceRule;
        if (token.Type == TokenConstants.EOF || admitted.Contains(token.Type) && !aReservedWordIsRefused || admitted.Count == 0 && words.Count == 0)
            return null;
        // A token the construct just before it could have taken is a fault further on, not a kind refused here.
        // The parser leaves a construct as soon as its prediction allows, so the set the parser admits at the
        // token omits what the construct completed just before it would still take: after `PERFORM UNTIL c DISPLAY "A"`
        // the parser admits END-PERFORM, FINALLY and WHEN, and not the IF that the block's next statement begins with. When
        // that statement is the malformed one (`IF W-K = 2 END-IF`, its statement-1 missing), the prediction died inside it
        // and the report stands at its first token; naming that token "not expected here" says a false thing about a
        // statement the source may begin there. The report is carried forward to where the construct's own parse dies
        // (OffendingPosition.Carried), which names the fault: COBOL2072 at the END-IF.
        if (whatTheConstructBeforeCouldTake() is { } couldTake && couldTake.Contains(token.Type))
            return null;
        var named = Name(admitted, unprinted, words, aWordChangesNothing, statementStart, theEditionPrints);
        string written = Written(token);
        if (!named.Open && named.Words.Count + named.Literals.Count + named.Symbols.Count == 0)
            return null;   // nothing the position expects can be named, so nothing is said
        if (!named.Open)
            return $"{written} is not expected here: expected {Join([.. named.Words, .. named.Literals, .. named.Symbols])} "
                   + $"({EditionInfo.Designated(sequence)}).";
        if (admitted.Contains(CobolLexer.DOT) && aPeriodLetsTheSentenceFollow())
            return null;
        // A literal's category is the fault only where the position takes an operand: a user-defined word or a literal of
        // another category. Where it takes neither (a level-number written before the FD that would own it) the token is
        // no operand at all, and saying "no literal" would call it one.
        if (IsLiteral(token.Type) && (admitted.Contains(CobolLexer.IDENTIFIER) || named.Literals.Count > 0))
            return named.Literals.Count == 0
                ? $"{written} is not expected here: no literal is expected at this position ({EditionInfo.Designated(sequence)})."
                : $"{written} is not expected here: of the literals, only {Join(named.Literals)} is expected at this "
                  + $"position ({EditionInfo.Designated(sequence)}).";
        if (token.Type == CobolLexer.IDENTIFIER && !admitted.Contains(CobolLexer.IDENTIFIER) && named.Literals.Count > 0)
            return $"{written} is not expected here: no user-defined word is expected at this position, and of the "
                   + $"literals only {Join(named.Literals)} ({EditionInfo.Designated(sequence)}).";
        // A statement position takes neither a literal nor a user-defined word: a statement begins with the first word of
        // its statement name (§2023:14.5.3.1; the names are Table 12's, §2023:14.5.1), and that is a reserved word.
        // A figurative constant is a literal too (§2023:8.3.3.1: "A literal is defined by a reserved word that references a
        // figurative constant or is a character-string"), the `ALL literal-1` format of §2023:8.3.3.6.2 included.
        // The sentence says what the token is not, never what the position takes. A statement
        // position that directly follows an operand (an IF condition, an EVALUATE selection object) also takes what would
        // lengthen it (AND, OR, an operator, THRU), which the parse has already left behind: the parser stands after the
        // completed condition and its own admitted set holds the statements and not the operator, so a list of "what is
        // expected" would be a false one (`IF W-N = 1 5 CONTINUE END-IF`). That a statement may begin here is true wherever
        // this arm fires, and so is that the token cannot begin one.
        bool literal = IsLiteral(token.Type) || ParserGrammarFacts.FigurativeStarts.Contains(token.Type);
        if (named.Statement && (literal || token.Type == CobolLexer.IDENTIFIER))
            return $"{written} is not expected here: a statement may begin at this position, and a statement begins with the "
                   + $"first word of its statement name, which {(literal ? "a literal" : "a user-defined word")} is not "
                   + $"({edition.CiteRule("§1985:IV.6.4.1.2", "§2023:14.5.3.1; the names are Table 12's, §2023:14.5.1",
                       y2002: "§2002:14.4.2; the names are Table 13's, §2002:14.4",
                       y2014: "§2014:14.5.2; the names are Table 13's, §2014:14.5")}).";
        // A reserved word where an operand is due: the position takes a user-defined word or a
        // literal, and a keyword of the next phrase (the TIMES of `OCCURS 0 TO TIMES`, the WHEN of `DISPLAY WHEN OTHER`)
        // was written instead: the element before it is incomplete, and what it needs is the position's own. Not at a
        // position where a statement may begin, which the arm above words, and said only when the position takes an
        // operand at all (a keyword where nothing but words are due is the phrase out of its sequence, not a missing one).
        // The user-defined word is one element: the context-sensitive words `cobolWord` also takes (§2023:8.10: a user-defined
        // word at the position) are spellings of it, not alternatives to list. Where it can only be a constant-name and the
        // edition has none (COBOL-85), it is not named at all.
        // Said only of a position that takes nothing but an operand. A punctuation mark or an operator in
        // the set ( ')' , '(' , '*' ) means the element before the token is complete and goes on with it
        // (`FUNCTION NUMVAL(A FROM 1)`: the argument is whole, the ')' or a qualifier OF may follow), so "an operand is
        // expected" would be false, and a list of the parser's set after a completed operand is not the set that may follow
        // it (the parser leaves its optional phrases early); such a position is left to the other readings.
        bool takesAWord = admitted.Contains(CobolLexer.IDENTIFIER);
        // The separator period where a statement's required operand is due. `MOVE 1 TO.` writes the
        // period where identifier-2 (§2023:14.9.25.2) must stand: the period is no operand, the statement's own format needs
        // one more element, and the sentence names the statement and what it lacks, as the reserved word of the same
        // position is named above. statementOpenAtAPeriod is the statement the parser is inside when the token is the period (null
        // for any other token, and where no statement is open), so a period ending a data entry or a header says nothing here.
        bool aPeriodEndsAnOperandList = token.Type == CobolLexer.DOT && statementOpenAtAPeriod is not null;
        if (!named.Statement && (CobolKeywordTokens.IsReservedWord(token) || aReservedWordIsRefused || aPeriodEndsAnOperandList)
            && (takesAWord || named.Literals.Count > 0))
        {
            // The grouping '(' opens an arithmetic operand (GROUPING-PAREN-ONLY: the plain LPAREN is meant). Where the period stands in an operand list, a '(' the
            // position admits is the opening of a parenthesized expression (§2023:8.4.3.2.3 SR6: the subscript, reference-
            // modifier and function-argument parens are the lexer's other tokens, which follow a completed word), so it is one more
            // alternative of the operand due, named with the rest, and no sign that an element before the token is complete
            // (the symbol test below): `SET I TO.`, `COMPUTE N =.` and `IF N = .` admit it, and counting it as such a sign
            // would leave them the bare COBOL0001.
            var printed = admitted.Subtract(unprinted);
            bool aGroupingParenIsDue = aPeriodEndsAnOperandList && printed.Contains(CobolLexer.LPAREN);
            // An operand or a relational operator is due after and / or. The abbreviated combined condition
            // (§2023:8.8.4.12.1: `N > 1 AND < 5`) repeats the subject, so after the connective the position takes an operand
            // and a relational operator beside it; where the period stands there, the operator is one more alternative of what
            // is due, no sign that an element before the token is complete. After a completed operand (`IF N.`) the operators
            // are all the position takes and no word does (takesAWord is false), so the symbol test below still says nothing.
            bool aRelationalOperatorIsDue = aPeriodEndsAnOperandList && takesAWord && !printed.And(ParserGrammarFacts.RelationalOperators).IsNil;
            var operandSet = aGroupingParenIsDue ? printed.Subtract(GroupingParen) : printed;
            if (aRelationalOperatorIsDue) operandSet = operandSet.Subtract(ParserGrammarFacts.RelationalOperators);
            // Where a predicate refuses the word on every path, nothing before it goes on, so a '+' or '-' beside the literals is the sign
            // one of them is written with (§2023:8.3.3.3.2), no operator.
            if (aReservedWordIsRefused && named.Literals.Count > 0) operandSet = operandSet.Subtract(Signs);
            var operand = takesAWord
                ? Name(operandSet.Subtract(ParserGrammarFacts.UserWordSpellings), unprinted, [.. words.Where(w => !CobolKeywordTokens.TryTokenType(w, out int t)
                                                                                  || !ParserGrammarFacts.UserWordSpellings.Contains(t) && !ParserGrammarFacts.RelationalOperators.Contains(t))],
                    aWordChangesNothing, statementStart, theEditionPrints)
                : aGroupingParenIsDue ? Name(operandSet, unprinted, words, aWordChangesNothing, statementStart, theEditionPrints) : named;
            if (operand.Symbols.Count > 0) return null;
            // Not after an operand the parser has already left. The parser exits an operand as soon as its
            // prediction allows, so after `SET ADDRESS OF X UP BY` its set holds the next receiver and TO and lacks what
            // would lengthen X (OF, IN, a subscript): "expected" would name an incomplete set. The construct completed just
            // before the token says what it could still take; a token it takes that the set lacks (the user-defined word's
            // own spellings are no difference) leaves the position unsaid.
            if (whatTheConstructBeforeCouldTake() is { } more && !more.Subtract(admitted).Subtract(ParserGrammarFacts.UserWordSpellings).IsNil)
                return null;
            anOperandIsDue = true;
            if (aPeriodEndsAnOperandList)
                return $"{written} ends the {statementOpenAtAPeriod} statement where an operand is still due: expected "
                       + $"{Join([.. takesAWord && aUserWordIsPrinted ? (string[])["a user-defined word"] : [], .. operand.Words, .. operand.Literals,
                           .. aGroupingParenIsDue ? (string[])["'('"] : [], .. aRelationalOperatorIsDue ? (string[])["a relational operator"] : []])} "
                       + $"({EditionInfo.Designated(edition.BracketRule)}).";
            return $"{written} is not expected here: expected "
                   + $"{Join([.. takesAWord && aUserWordIsPrinted ? (string[])["a user-defined word"] : [], .. operand.Words, .. operand.Literals])} "
                   + $"({EditionInfo.Designated(sequence)}).";
        }
        return null;
    }

    /// <summary>The token a parenthesized arithmetic expression opens with (<c>LPAREN</c>, never the subscript or function-argument twin;
    /// GROUPING-PAREN-ONLY).</summary>
    private static readonly IntervalSet GroupingParen = IntervalSet.Of(CobolLexer.LPAREN);

    private static readonly IntervalSet Signs = new(CobolLexer.PLUS, CobolLexer.MINUS);

    private static bool IsLiteral(int type) => ParserGrammarFacts.WholeLiterals.Contains(type);

    /// <summary>The literal families a position may admit whole, named as one element, largest first. A position
    /// admits a family when it takes every token the family's rule opens with on a path no predicate guards; the
    /// guarded openings (the comma decimals <c>1,5</c> and <c>,5</c>, whose contiguity predicate the token written
    /// decides) are then the family's too, not separate elements.</summary>
    private static readonly (int Rule, string Name)[] Families =
    [
        (CobolParserCore.RULE_literal, "a literal"),
        (CobolParserCore.RULE_signedNumericLiteral, "a numeric literal"),
        (CobolParserCore.RULE_numericLiteralCore, "an unsigned numeric literal"),
        (CobolParserCore.RULE_figurativeConstant, "a figurative constant"),
    ];

    /// <summary>Each family's FIRST set over the unguarded paths and over every path, in <see cref="Families"/>' order,
    /// read from the grammar's facts (<see cref="ParserGrammarFacts.UnguardedFirst"/>, <see cref="ParserGrammarFacts.FirstOf"/>).</summary>
    private static readonly (IntervalSet Unguarded, IntervalSet All)[] FamilyFirsts =
        [.. Families.Select(f => (ParserGrammarFacts.UnguardedFirst(f.Rule), ParserGrammarFacts.FirstOf(f.Rule)))];

    /// <summary>What a position expects, named. <paramref name="Statement"/>: a statement may begin here
    /// (<see cref="BeginsAStatement"/>), so the statement names are left out of <paramref name="Words"/>.
    /// </summary>
    private sealed record Named(List<string> Words, List<string> Literals, List<string> Symbols, bool Open, bool Statement);

    private static Named Name(IntervalSet admitted, IntervalSet unprinted, IReadOnlyCollection<string> words, Func<int, bool> aWordChangesNothing,
        IntervalSet statementStart, Func<string, bool> theEditionPrints)
    {
        bool statement = BeginsAStatement(admitted, words, statementStart);
        bool open = admitted.Contains(CobolLexer.IDENTIFIER) || admitted.Contains(CobolLexer.DOT)
                    || admitted.Contains(TokenConstants.EOF) || statement;
        // At a statement position the statement names are not listed: no arm prints Words at a statement position (a
        // position that begins a statement is Open, so the closed-list arm never fires there), and the sentence of the
        // statement arm says "a statement" and nothing of what else the position takes.
        bool ListedByName(int type) => !(statement && statementStart.Contains(type));
        var wordNames = new SortedSet<string>(
            words.Where(w => theEditionPrints(w)
                && (!CobolKeywordTokens.TryTokenType(w, out int t) || ListedByName(t) && !unprinted.Contains(t))),
            CobolNames.Comparer);
        var literals = new List<string>();
        var symbols = new List<string>();
        var rest = new IntervalSet();
        rest.AddAll(admitted.Subtract(unprinted));
        var firsts = FamilyFirsts;
        var classesTheEditionLacks = unprinted.And(EditionPlace.LiteralClasses) ?? new IntervalSet();
        for (int f = 0; f < Families.Length; f++)
        {
            var (unguarded, all) = firsts[f];
            var ofTheEdition = unguarded.Subtract(classesTheEditionLacks);
            if (ofTheEdition.Count == 0 || !ofTheEdition.ToIntegerList().TrueForAll(rest.Contains)) continue;
            literals.Add(Families[f].Name);
            rest = rest.Subtract(all);
        }
        foreach (int type in rest.ToIntegerList())
        {
            if (type is CobolLexer.IDENTIFIER or CobolLexer.DOT or TokenConstants.EOF || !ListedByName(type)) continue;
            if (LiteralTokens.CategoryOf(type) is { } kind) Add(literals, Article(kind));
            // The one character-string that is neither a word nor a literal (ISO §2023:8.3.1: "A character-string is a
            // character or a sequence of contiguous characters that forms a COBOL word, a literal, or a picture
            // character-string"): PICMODE's token, which a separator period after PIC leaves unwritten.
            else if (type == CobolLexer.PIC_STRING) Add(symbols, "a picture character-string");
            else if (Spelling(type) is not { } spelling) open = true;   // a token with no name cannot be listed
            else if (char.IsAsciiLetter(spelling[0]) && !theEditionPrints(spelling)) continue;   // a word the edition lacks
            else if (ParserGrammarFacts.FigurativeWords.Contains(type)) Add(literals, $"the figurative constant {spelling}");
            else if (char.IsAsciiLetter(spelling[0])) wordNames.Add(spelling);
            else Add(symbols, $"'{spelling}'");
        }
        // A noise word is not an alternative. The optional word that may stand before what the position
        // expects (the IS of `USAGE [IS] usage`) is left out of the list, unless it is all there is to name.
        var noise = wordNames.Where(w => CobolKeywordTokens.TryTokenType(w, out int t) && aWordChangesNothing(t)).ToList();
        if (noise.Count < wordNames.Count + literals.Count + symbols.Count) wordNames.ExceptWith(noise);
        return new([.. wordNames], literals, symbols, open, statement);
    }

    /// <summary>A position where a statement may begin expects every statement's opening word, not one of them.
    /// A verb that is also a word of another clause (DISPLAY, the USAGE keyword; INDEX, SET's and SEARCH's)
    /// puts one token in both sets, and that overlap says nothing about the position: <c>USAGE 5</c> expects the usage
    /// keywords, DISPLAY among them, and is no statement position (taking it for one would put it on the open path and
    /// draw the bare COBOL0001). A block begun at the token expects all of <paramref name="statementStart"/>
    /// (<c>OffendingPosition.EmptyBlockOwner</c> tests the same containment); a start the position does not admit but
    /// whose word a text predicate tested (<paramref name="words"/>: a verb of a declined or gated facility, COMMIT,
    /// SEND) is still one it expects.</summary>
    private static bool BeginsAStatement(IntervalSet admitted, IReadOnlyCollection<string> words, IntervalSet statementStart)
    {
        if (statementStart.Count == 0) return false;
        var tested = new HashSet<int>();
        foreach (string word in words)
            if (CobolKeywordTokens.TryTokenType(word, out int type)) tested.Add(type);
        return statementStart.ToIntegerList().TrueForAll(type => admitted.Contains(type) || tested.Contains(type));
    }

    private static void Add(List<string> list, string name)
    {
        if (!list.Contains(name)) list.Add(name);
    }

    private static string Article(string noun) => noun[0] is 'a' or 'e' or 'i' or 'o' or 'u' ? $"an {noun}" : $"a {noun}";

    /// <summary>How a token type is spelled in source: its literal name; for a paren twin (the FUNCTION-argument and
    /// reference parens the lexer retypes a '(' or ')' to, which carry no literal name) the paren; for a keyword several
    /// spellings or lexer modes define (PIC, IS), its symbolic name when the lexer makes that word this token; null for a
    /// token with none of these.</summary>
    private static string? Spelling(int type)
    {
        // Each side's three paren twins are the one character (decided here, both twins).
        if (type is CobolLexer.LPAREN or CobolLexer.FNARG_LPAREN or CobolLexer.REF_LPAREN) return "(";
        if (type is CobolLexer.RPAREN or CobolLexer.FNARG_RPAREN or CobolLexer.REF_RPAREN) return ")";
        if (type == CobolParserCore.ZERO_ARITH) return "ZERO";   // the parser's virtual twin of the ZERO token
        if (type is CobolParserCore.PERFORM_INLINE or CobolParserCore.EXIT_PERFORM) return "PERFORM";   // and of the PERFORM token
        if (type == CobolParserCore.DISPLAY_POSITIONED) return "DISPLAY";
        if (type == CobolParserCore.ACCEPT_POSITIONED) return "ACCEPT";
        var vocabulary = CobolParserCore.DefaultVocabulary;
        if (vocabulary.GetLiteralName(type) is ['\'', .. var inner, '\''] && inner.Length > 0) return new string(inner);
        return vocabulary.GetSymbolicName(type) is { Length: > 0 } symbolic && symbolic.Replace('_', '-') is var word
               && CobolKeywordTokens.TryTokenType(word, out int lexed) && lexed == type
            ? word
            : null;
    }

    /// <summary>The element written, as the refusal names it.</summary>
    private static string Written(IToken token)
    {
        string text = token.Text is { Length: > 40 } full ? full[..40] + "..." : token.Text ?? "";
        if (token.Type == CobolLexer.IDENTIFIER) return $"The word '{text}'";
        if (token.Type == CobolLexer.DOT) return "The separator period";
        if (LiteralTokens.CategoryOf(token.Type) is { } kind) return $"The {kind} {text}";
        return text is [var first, ..] && char.IsAsciiLetter(first) ? $"The word {text}" : $"'{text}'";
    }

    private static string Join(IReadOnlyList<string> names) => names.Count switch
    {
        0 => "",
        1 => names[0],
        _ => $"{string.Join(", ", names.Take(names.Count - 1))} or {names[^1]}",
    };
}
