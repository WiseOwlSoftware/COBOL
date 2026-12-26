// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// ⭐ THE ONE FRAGMENT RE-PARSE. A place that must isolate a run of SOURCE TEXT re-parses it through an isolated
/// fragment entry rule rather than growing a second expression compiler: today the compile-time directive expression
/// (<see cref="DirectiveExpressionFragment"/>). (The D2 keyword-omitted argument list and the D18 subscript /
/// reference-modifier segment are parse nodes of the main tree,
/// bound where they are parsed, not fragments.) Each needs the SAME five steps — lex the text, prime the lexer
/// for its region, normalize the token stream, parse at an edition, and return null on any syntax error — and
/// each had its own copy. The first four are now the whole parse's own, <see cref="CobolTokenStream"/>.
/// </summary>
/// <remarks>
/// <para>
/// ⛔ THE COPIES DISAGREED, AND BOTH DISAGREEMENTS WERE DEFECTS. Exactly one of the
/// three applied <see cref="ZeroTokenRewriter"/>, which is what turns a figurative <c>ZERO</c> adjacent to an
/// arithmetic operator into the <c>ZERO_ARITH</c> token <c>arithmeticExpression</c> can match (§2023:8.8.1.1 admits
/// "the figurative constant ZERO" as an arithmetic operand). The two that did not:
/// </para>
/// <list type="bullet">
/// <item><b>Subscript / ref-mod</b> — <c>E(ZERO + 1)</c> could not parse, so the D18 route returned null and the
/// reference ABORTED AT RUN TIME on legal source. The queue entry blamed a missing arm in
/// the subscript token renderer's switch; had already widened that switch's <c>default:</c> to route
/// everything unrenderable here, so the arm was not the cause — this omission was.</item>
/// <item><b>Keyword-omitted arguments</b> — <c>MIN(ZERO + 5, 2)</c> returned <b>0</b> while
/// <c>FUNCTION MIN(ZERO + 5, 2)</c> returned 2, because the un-rewritten <c>ZERO</c> ended one argument and
/// <c>+ 5</c> began another. A SILENT WRONG ANSWER, and §2023:8.4.3.2.3 SR2 makes the two spellings the same reference
///.</item>
/// </list>
/// <para>
/// ⚠ <paramref name="rewriteZero"/> IS AN EXPLICIT ARGUMENT, NOT A DEFAULT, so a new fragment has to answer the
/// question rather than inherit an answer by omission — which is exactly how the two defects above arose. It is
/// safe for an argument-list fragment despite §2023:8.4.3.2.3 SR6: the rewriter keys on adjacency to an arithmetic
/// operator or a PLAIN paren, and a fragment's text is the content BETWEEN its delimiters, so a bare <c>ZERO</c>
/// argument has no adjacent operator and keeps the figurative identity §2023:8.3.3.6.4 GR4 requires the BINDER to
/// resolve by the function's §2023:15.3 argument type (the rule).
/// </para>
/// </remarks>
public static class FragmentParse
{
    /// <summary>Re-parse <paramref name="text"/> through <paramref name="rule"/>, or null on any syntax error
    /// from either recognizer — a partial parse is never returned, so every caller keeps its own loud posture.</summary>
    /// <param name="prime">The lexer-region prime for this fragment (<c>PrimeDirectiveExpr</c>, or null for the
    /// DEFAULT mode, where no list region is open and a sign before digits is the arithmetic operator).</param>
    /// <param name="rewriteZero">Apply <see cref="ZeroTokenRewriter"/> to the token stream — required wherever
    /// the fragment's grammar can contain an ARITHMETIC EXPRESSION, since §2023:8.8.1.1 admits the figurative ZERO as
    /// an operand and only the rewrite makes it matchable.</param>
    /// <param name="retypes">The post-lex token decisions of the tree this text came from
    /// (<c>CompilationUnitContext.TokenRetypes</c>) — so the fragment reads every word exactly as the tree does: a
    /// §2023:8.9 word the program declared where the edition frees it and a <c>&gt;&gt;COBOL-WORDS</c>
    /// synonym or de-reserved word (ISO §2023:7.3.10.4) are the same tokens here as there.</param>
    /// <param name="trailingSeparatorIsError">The fragment is a compiler-directive operand that ends its line:
    /// the lexer hides a ';' with no space after it (<c>SEMICOLON</c>, so SeparatorRule can see it), and nothing
    /// in the grammar then notices one that ends the text, so <c>&gt;&gt;IF 1 = 1;</c> parsed while the comma twin
    /// <c>&gt;&gt;IF 1 = 1,</c> was a syntax error. §2023:7.3.3 SR3 lets a compiler directive be followed only by space
    /// characters and an optional inline comment, and a semicolon is none: with this set a trailing one is a syntax error,
    /// as the comma is.</param>
    /// <param name="wordsFreeAt">The edition whose §2023:8.9 reservations decide the fragment's user-defined words, when the
    /// text is parsed at another (<paramref name="edition"/>) and names no declared word: a syntax error whose offending token
    /// is a reservation-gated word this edition leaves free is that word's user-defined reading — the reservation gate's
    /// second witness (<see cref="EditionWordPredicates.NoteGatedOffender"/>) — so the word is retyped to
    /// <c>IDENTIFIER</c> everywhere in the text and the text parsed again. Each round frees one more word of the text, so
    /// the rounds end.</param>
    public static T? Parse<T>(string text, EditionInfo edition, TokenRetypes retypes, System.Action<CobolLexer>? prime,
        bool rewriteZero, System.Func<CobolParserCore, T> rule, bool trailingSeparatorIsError = false,
        EditionInfo? wordsFreeAt = null) where T : class
    {
        while (true)
        {
            var flag = new SyntaxErrorFlag();
            var (tokens, _) = CobolTokenStream.Prepare(text, edition, retypes, () => flag, CobolTokenStream.HideDebuggingLines,
                rewriteZero, CobolTokenStream.Retype.Slice, prime);
            var tree = WithinLimits(rule, CobolTokenStream.Parser(tokens, edition, retypes.CobolWords, flag));
            if (tree is null) return null;
            if (trailingSeparatorIsError && EndsWithHiddenSemicolon(tokens)) return null;
            if (!flag.HasError) return tree;
            if (wordsFreeAt is not { } free) return null;
            var freed = new HashSet<string>(retypes.FreedReservedWords, System.StringComparer.Ordinal);
            if (!flag.Offenders.Any(t => CobolLexerWordSet.IsReservationGated(t.Type) && t.Text is { Length: > 0 } w
                    && ReservedWordSet.Default.AdmitsAsUserWord(CobolKeywords.Spelling(w), free) && freed.Add(CobolNames.UpperFold(w))))
                return null;
            retypes = retypes with { FreedReservedWords = freed };
        }
    }

    /// <summary>What <paramref name="rule"/> reads, or null for a fragment past a limit of the compiler (<see cref="SourceLimits"/>).</summary>
    private static T? WithinLimits<T>(System.Func<CobolParserCore, T> rule, CobolParserCore parser) where T : class
    {
        try { return rule(parser); }
        catch (SourceLimitException) { return null; }
    }

    /// <summary>The last token before the end of the text is the lexer's hidden <c>SEMICOLON</c> (see
    /// <c>trailingSeparatorIsError</c> of <see cref="Parse{T}"/>).</summary>
    private static bool EndsWithHiddenSemicolon(CommonTokenStream tokens)
    {
        tokens.Fill();
        var all = tokens.GetTokens();
        return all.Count >= 2 && all[^2].Type == CobolLexer.SEMICOLON;
    }

    /// <summary>Re-parse an already-LEXED token run through <paramref name="rule"/>, or null on any syntax error —
    /// the entry for a fragment whose SOURCE is a parse-tree slice rather than text: the §2023:12.3.8.4 GR5/GR8
    /// EXPANSION of a parameterized class or interface, which is the definition's own tokens with
    /// each formal parameter-name replaced by its actual. The tokens were lexed, zero-rewritten and
    /// <c>&gt;&gt;COBOL-WORDS</c>-retyped by the frontend's one pass, so none of those steps repeats here; the
    /// parser still takes <paramref name="words"/> because its TEXT predicates (<c>Word</c>) consult the map.
    /// The tokens' positions are the caller's: an expansion of a definition written in this compilation keeps the
    /// definition's own lines and columns, so a diagnostic raised while binding the result points at the definition's
    /// own source; one of a definition read from the repository carries the EXPANDS entry's line and the column of the
    /// token in the recorded text, and its diagnostics are printed at the entry (<c>OoExpansion.SubstitutedTokens</c>,
    /// <c>DiagnosticRegion</c>).</summary>
    public static T? ParseTokens<T>(IList<IToken> tokens, EditionInfo edition, CobolWordsMap words,
        System.Func<CobolParserCore, T> rule) where T : class
    {
        var flag = new SyntaxErrorFlag();
        var tree = WithinLimits(rule, CobolTokenStream.Parser(new CommonTokenStream(new ListTokenSource(tokens)), edition, words, flag));
        return flag.HasError ? null : tree;
    }

    /// <summary>⛔ Re-parse SOURCE TEXT that already went through text manipulation as a COMPILATION UNIT, under the words map and
    /// the edition it was written under — the entry for a parameterized definition a skeleton published to the external repository
    /// (DESIGN-external-repository §10.5). It is the whole-group parse of the frontend in miniature: the lexer is
    /// primed with the <c>&gt;&gt;COBOL-WORDS</c> decisions, the figurative ZERO next to a sign is settled, and the §2023:8.9 reservation
    /// gate and the ZERO-sign round run to their fixpoint (<see cref="ReservationGateRewriter.ParseToFixpoint"/>, whose every round is the
    /// group's own pass, <see cref="CobolTokenStream.ParseWithinLimits"/>: the same recovery, so the same offenders free the same words), after which the
    /// text is lexed again if the declarations the parse found change which '(' open a subscript (<see cref="TokenRetypes.LexesDifferentlyFrom"/>)
    /// — so the tokens are the ones the defining group's parse produced. Null on any lexical or syntax error: a recorded skeleton
    /// parsed once, so a failure here is a damaged record, which the caller reports.</summary>
    /// <param name="text">The source text, in free form.</param>
    /// <param name="edition">The edition (both axes) the text was written under.</param>
    /// <param name="words">The <c>&gt;&gt;COBOL-WORDS</c> map it was written under.</param>
    public static CobolParserCore.CompilationUnitContext? ParseUnit(string text, EditionInfo edition, CobolWordsMap words) =>
        CobolTokenStream.UntilLexStable(TokenRetypes.None with { CobolWords = words }, edition, retypes =>
        {
            var flag = new SyntaxErrorFlag();
            var (tokens, _) = CobolTokenStream.Prepare(text, edition, retypes, () => flag, CobolTokenStream.NoDebuggingLines,
                rewriteZero: true, CobolTokenStream.Retype.WholeText);
            var parser = CobolTokenStream.Parser(tokens, edition, words);
            var tree = ReservationGateRewriter.ParseToFixpoint(parser, tokens, retypes, new Diagnostics.DiagnosticBag(), _ => null).Tree;
            return (flag.HasError || parser.NumberOfSyntaxErrors != 0 ? null : tree, tree.TokenRetypes);
        });
}
