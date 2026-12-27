// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// The token decisions of one compilation group, the one object every parse of that group's text applies: the
/// <c>&gt;&gt;COBOL-WORDS</c> retype (<see cref="CobolWordsRewriter.Plan"/>, ISO §2023:7.3.10.4 GR2/GR3/GR4), which the lexer
/// applies to each token as it emits it (<see cref="PrimeLexer"/> hands it over), and the §2023:8.9 reservation gate
/// (<see cref="ReservationGateRewriter"/>), which retypes the filled stream between lexing and parsing.
/// <para>It exists because the decisions have more than one reader. The main parse applies them in
/// <c>GroupParse.LexAndParse</c>, and the binder re-lexes source text for a subscript / reference-modifier
/// segment and a keyword-omitted argument list (<see cref="FragmentParse"/>). A fragment that lexed the text
/// afresh without them would read <c>T(GOBACK)</c> (GOBACK a declared data item at COBOL-85) as the GOBACK
/// keyword, and a <c>&gt;&gt;COBOL-WORDS UNDEFINE</c>d word as its keyword again: the same text, two parses, two
/// answers. Carrying one value makes the fragment's token stream the main parse's by construction.</para>
/// </summary>
/// <param name="CobolWords">The group's <c>&gt;&gt;COBOL-WORDS</c> override (empty when none).</param>
/// <param name="FreedReservedWords">The reservation-gated words §2023:8.9 leaves free at the compile edition that the
/// program declares: retyped to <c>IDENTIFIER</c> (upper-case spellings; empty when none).</param>
public sealed record TokenRetypes(CobolWordsMap CobolWords, IReadOnlySet<string> FreedReservedWords)
{
    /// <summary>No directive and no freed word: every parse's token stream is the lexer's, unchanged.</summary>
    public static readonly TokenRetypes None = new(CobolWordsMap.Empty, new HashSet<string>(StringComparer.Ordinal));

    /// <summary>The keyword tokens of a freed word that the retype keeps, by their character offset in the source text
    /// (<see cref="IToken.StartIndex"/>): the occurrences a parse read in a keyword position and whose user-word reading
    /// then failed (<see cref="ReservationGateRewriter.ParseToFixpoint"/>). Offsets of the whole
    /// source, so only a stream lexed from that text applies them (<see cref="Rewrite"/>); a fragment, a slice of it,
    /// holds no such position (<see cref="RewriteSlice"/>).</summary>
    public IReadOnlySet<int> KeptKeywords { get; init; } = new HashSet<int>();

    /// <summary>What the passes that found the freed words read before the retype: the offsets of the words' tokens in a keyword position,
    /// the only ones the gate may put back, and of the faults those passes had. An attempt that lexes the text again with the words
    /// declared never sees that reading, so it is handed on (<see cref="ReservationGateRewriter.ParseToFixpoint"/>).</summary>
    internal (IReadOnlySet<int> Keywords, IReadOnlySet<int> Faults) ReadBeforeTheRetype { get; init; } = (new HashSet<int>(), new HashSet<int>());

    /// <summary>Prime <paramref name="lexer"/> before any tokenization with this compile's decisions about words, which
    /// the lexer must take before any parser predicate runs:
    /// <list type="bullet">
    /// <item>the <c>&gt;&gt;COBOL-WORDS</c> retype: the lexer retypes each synonym to its keyword and
    /// each de-reserved keyword to <c>IDENTIFIER</c> as it emits the token, so every decision it takes from a keyword
    /// (PIC's mode switch, the FUNCTION argument region, the subscript trigger) reads the word the directive made of
    /// it, a de-reserved keyword is a data-name, so its '(' opens a subscript;</item>
    /// <item>a word some edition reserves is a data name only where the program declares it as one (ISO
    /// §2023:8.3.2.1 SR1: reserved words shall not be user-defined words, and <c>--permissive</c> admits the word an
    /// edition added as the user-defined word an older program declared). Until a program declares it, such a
    /// word's '(' is no subscript: the '(' after a boolean operator groups a boolean sub-expression (§2023:8.8.2
    /// Table 4), at COBOL-85 too, where the word is free and the edition pass names the operator's introduction. The declaration is the parser's own finding
    /// (<see cref="FreedReservedWords"/>, the §2023:8.9 gate), so the same decision serves the lexer, the parser's
    /// <c>userWordHere</c> gate and the funnel; <see cref="LexesDifferentlyFrom"/> tells the frontend when a parse
    /// found a declaration that changes which '(' open a subscript, and the text is lexed again.</item>
    /// <item>the edition's Annex C: every word is emitted in <paramref name="edition"/>'s spelling
    /// (<c>CobolNames.EditionSpelling</c>), so the one word comparer answers as that edition's case mapping does.</item>
    /// </list></summary>
    public void PrimeLexer(CobolLexer lexer, EditionInfo edition)
    {
        lexer.SetCobolWords(CobolWordsRewriter.Plan.For(CobolWords));
        lexer.SetReservedNonDataNames(ReservedNonDataNames(edition, FreedReservedWords));
        lexer.SetCaseMappingEdition(edition.Year);
    }

    /// <summary>True when <paramref name="other"/>'s decisions prime the lexer differently from this one's at
    /// <paramref name="edition"/>: the declared words of a parse (<see cref="FreedReservedWords"/>) include one whose
    /// '(' the lexer refused as a subscript trigger. The frontend then lexes and parses the text again with them;
    /// a program that declares no reserved word (nearly every program) never does.</summary>
    public bool LexesDifferentlyFrom(TokenRetypes other, EditionInfo edition) =>
        !ReservedNonDataNames(edition, FreedReservedWords).SetEquals(ReservedNonDataNames(edition, other.FreedReservedWords));

    /// <summary>The subscript-trigger tokens whose word <paramref name="edition"/> reserves (§2023:8.9 at the edition's year,
    /// <b>both axes off</b>: <c>--permissive</c> does not make an undeclared reserved word a name) or another edition does (the
    /// reservation-gated words, <see cref="CobolLexerWordSet.IsReservationGated"/>), and that the program has not declared (<paramref name="declared"/>, upper-case). An intrinsic-function-name token is never in it: its '('
    /// opens a keyword-omitted function call's argument capture (§2023:8.4.3.2.3 SR2) whatever the word's reservation, and
    /// the set of such tokens is read off the generated parser's <c>intrinsicKeywordName</c> rule, the keyword-token arm
    /// of <c>functionName</c>, whose other arm (<c>cobolWord</c>, a function-prototype-name) names no intrinsic function,
    /// never listed here.</summary>
    private static IReadOnlySet<int> ReservedNonDataNames(EditionInfo edition, IReadOnlySet<string> declared)
    {
        var reserved = s_reservedNonDataNames.GetOrAdd(edition.Year, static year =>
        {
            var strict = EditionInfo.Of(year);
            var functionNames = ParserGrammarFacts.FirstOf(CobolParserCore.RULE_intrinsicKeywordName);
            var set = new HashSet<int>();
            foreach (int t in CobolLexer.SubscriptTriggerTokens)
            {
                if (t == CobolLexer.IDENTIFIER || functionNames.Contains(t)) continue;
                if (CobolLexerWordSet.IsReservationGated(t) || WordOf(t) is { } word && !ReservedWordSet.Default.AdmitsAsUserWord(word, strict)) set.Add(t);
            }
            return set;
        });
        if (declared.Count == 0) return reserved;
        var remaining = new HashSet<int>(reserved);
        remaining.RemoveWhere(t => WordOf(t) is { } word && declared.Contains(word));
        return remaining;
    }

    private static readonly System.Collections.Concurrent.ConcurrentDictionary<int, IReadOnlySet<int>>
        s_reservedNonDataNames = new();

    /// <summary>The COBOL word a keyword token spells: its symbolic name with '_' read as '-' and the generator's
    /// clash-avoiding trailing '_' dropped (the <c>cobol-words.json</c> token convention, e.g. <c>B_OR</c> → B-OR,
    /// <c>FULL_</c> → FULL).</summary>
    private static string? WordOf(int tokenType) =>
        CobolLexer.DefaultVocabulary.GetSymbolicName(tokenType) is { } name
            ? name.TrimEnd('_').Replace('_', '-')
            : null;

    /// <summary>Apply the §2023:8.9 reservation-gate retype to the filled token stream of the whole source text these
    /// decisions were taken on, keeping <see cref="KeptKeywords"/> (the <c>&gt;&gt;COBOL-WORDS</c> retype is already done:
    /// the lexer applied it as it emitted each token). Byte-identical when <see cref="None"/>.</summary>
    public void Rewrite(CommonTokenStream tokens)
    {
        ReservationGateRewriter.Retype(tokens, FreedReservedWords, KeptKeywords);
    }

    /// <summary>The retype of a stream lexed from a slice of the source (the subscript and argument-list fragments): its offsets are the
    /// slice's, so no kept keyword applies, and a fragment never holds a construct's keyword position anyway (a subscript
    /// or an argument list reads the word as a reference).</summary>
    public void RewriteSlice(CommonTokenStream tokens)
    {
        ReservationGateRewriter.Retype(tokens, FreedReservedWords, new HashSet<int>());
    }
}
