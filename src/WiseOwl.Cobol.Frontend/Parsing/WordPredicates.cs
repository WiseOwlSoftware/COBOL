// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>The words the parser reads by their text: a word a general format prints that is no lexer token arrives as an IDENTIFIER and
/// is compared here, through the group's <c>&gt;&gt;COBOL-WORDS</c> directives. A predicate type of the parser
/// (<see cref="CobolParserCoreBase.Words"/>); the grammar's predicate actions call it.</summary>
internal sealed class WordPredicates(CobolParserCoreBase parser)
{
    private ITokenStream TokenStream => parser.TokenStream;

    /// <summary>The canonical COBOL word <paramref name="written"/> denotes under this group's directives, or
    /// null when the directive de-reserved it (ISO §2023:7.3.10.4 GR3/GR4, it is a user-defined word now, and no
    /// syntax that requires the keyword may recognize it). Delegates to the one rule,
    /// <see cref="CobolWordsMap.Resolve"/>. Allocation-free and branch-cheap on the overwhelmingly common
    /// no-directive path, because these run inside ANTLR's speculative prediction.</summary>
    /// <remarks>Takes a word the caller already knows is a plain spelling (a keyword literal passed by the
    /// grammar, never token text) - token text goes through <see cref="Word"/>, which knows whether the
    /// lexer's retype already resolved it.</remarks>
    internal string? Canonical(string? written)
        => written is null ? null
         : parser.CobolWords.Resolve(written);   // the keyword spelling, directive or none: Resolve spells it

    /// <summary>The next token spells the context word <paramref name="word"/>: a word a general format names that
    /// is no lexer token and is never reserved (§2023:8.9), so it arrives as an IDENTIFIER and is recognized by its text
    /// through the one <see cref="Word"/> funnel (>>COBOL-WORDS applied). Written as the left-edge predicate of a
    /// one-word rule (e.g. <c>dynamicLengthPrefixedWord : {wordAhead("PREFIXED")}? IDENTIFIER</c>), which is where
    /// a predicate steers prediction rather than throwing (the dynamic-length-structure-clause).</summary>
    internal bool wordAhead(string word) => Word(TokenStream.LT(1), word);

    /// <summary>The one word-text comparison in this class. Every predicate that recognizes a
    /// COBOL word by its spelling calls this, so <c>&gt;&gt;COBOL-WORDS</c> is applied once, for the whole class,
    /// in both directions: an EQUATE/SUBSTITUTE synonym resolves onto the canonical word and steers the same
    /// prediction (§2023:7.3.10.4 GR2/GR4), and an UNDEFINE'd word resolves to null and steers none (GR3). A new
    /// predicate that writes its own <c>string.Equals(token.Text, …)</c> would bypass those directives.
    /// <para>Being the one comparison, it is also the one place that knows which words a predicate tests: while
    /// <see cref="EvaluateTestingWords"/> runs a predicate for a diagnosis, every word compared against the token it
    /// names is recorded.</para></summary>
    internal bool Word(IToken? t, string text)
    {
        bool matched = WiseOwl.Cobol.Frontend.Parsing.CobolWordsRewriter.TokenIs(t, text, parser.CobolWords);
        if (_wordsTested is { } tested && t is not null && t.TokenIndex == _wordsTestedAt && Canonical(text) is not null)
            tested.Add((text, matched));
        return matched;
    }

    /// <summary>The words a text predicate tests, read by running it. A context word a general
    /// format prints (MEMORY SIZE's WORDS and MODULES, SORT's ORDER, the STRUCTURE of DYNAMIC LENGTH) is no lexer
    /// token, so the ATN shows only the IDENTIFIER edge its predicate guards, and an expected set built from the ATN
    /// cannot name the word. Run <paramref name="predicate"/> (the parser's input already positioned at the token
    /// <paramref name="tokenIndex"/>) and add to <paramref name="tested"/> every word the <see cref="Word"/> funnel
    /// compares against that token, with whether it matched: every word, because a word predicate that fails has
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

    /// <summary>The next token spells one of <paramref name="words"/>, the left-edge predicate of a
    /// <c>formatWord</c> brace alternative: <c>{wordAhead("NESTED")}? formatWord | cobolWord</c>
    /// takes the general format's keyword arm exactly when the word is that keyword, through the one
    /// <see cref="Word"/> comparison (so &gt;&gt;COBOL-WORDS reaches it both ways). The words are literal
    /// arguments at the use site, never a rule parameter: a predicate that reads a parameter is context-dependent
    /// and cannot be evaluated while ANTLR predicts from an enclosing rule.</summary>
    internal bool wordAhead(params string[] words)
    {
        var t = TokenStream.LT(1);
        foreach (var w in words)
            if (Word(t, w)) return true;
        return false;
    }
}
