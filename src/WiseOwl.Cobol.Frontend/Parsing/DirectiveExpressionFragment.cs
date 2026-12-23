// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// The compile-time directive-expression re-parse (ISO/IEC 1989:2023 §2023:7.3.6/§2023:7.3.7/§2023:7.3.8). The frontend
/// conditional-compilation stage isolates a directive's operand / constant-conditional-expression TEXT (a
/// <c>&gt;&gt;DEFINE</c> value, a <c>&gt;&gt;EVALUATE</c> subject / <c>&gt;&gt;WHEN</c> object, a <c>&gt;&gt;IF</c>
/// cce) and re-lexes it here with the lexer primed as a directive-expression region
/// (<see cref="CobolLexer.PrimeDirectiveExpr"/>: DEFINED is a token and every '(' groups), then parses it through
/// the isolated fragment entry rules — the SAME expression grammar the main parse uses, so there is no hand-rolled
/// tokenizer / condition parser. The tree is evaluated by the ONE
/// shared <see cref="T:WiseOwl.Cobol.Frontend.Expressions.CompileTimeExpressionEvaluator"/>.
///
/// The DEFAULT lexer mode is used (no list region) — §2023:7.3.6 has no argument juxtaposition, so <c>1 - 2</c>
/// is subtraction — and the <see cref="ZeroTokenRewriter"/> is applied so a figurative <c>ZERO</c> in an arithmetic
/// operand becomes <c>ZERO_ARITH</c> (which the evaluator then rejects under §2023:7.3.3 SR10). The operand parses at the
/// newest edition (<see cref="EditionInfo.Latest"/>) — the whole-<c>&gt;&gt;</c>-facility introduction gate below
/// 2002 is tracked separately (ledger C15). A comma or semicolon ending the operand is a syntax error (§2023:7.3.3 SR3: only
/// space characters and an inline comment may follow a directive). Any syntax error becomes a loud <see langword="null"/> — a partial
/// parse is never evaluated.
/// </summary>
public static class DirectiveExpressionFragment
{
    /// <summary>Parse a compile-time OPERAND (a <c>&gt;&gt;DEFINE</c> value / <c>&gt;&gt;EVALUATE</c> subject /
    /// <c>&gt;&gt;WHEN</c> object), or <see langword="null"/> on any syntax error.</summary>
    public static CobolParserCore.CompileTimeOperandFragmentContext? ParseOperand(string text, EditionInfo edition) =>
        Parse(text, edition, static p => p.compileTimeOperandFragment());

    /// <summary>Parse a constant-conditional-expression (a <c>&gt;&gt;IF</c> operand / an <c>&gt;&gt;EVALUATE TRUE</c>
    /// <c>&gt;&gt;WHEN</c> operand), or <see langword="null"/> on any syntax error.</summary>
    public static CobolParserCore.ConstantConditionalExpressionFragmentContext? ParseCce(string text, EditionInfo edition) =>
        Parse(text, edition, static p => p.constantConditionalExpressionFragment());

    /// <summary>Parse the operand list of a <c>&gt;&gt;DISPLAY</c> directive (ISO §2023:7.3.12.2) — the repeated
    /// operands and the UPON phrase's words — or <see langword="null"/> on any syntax error. Each operand is the SAME
    /// <c>compileTimeOperand</c> a DEFINE value is, or a <c>PARAMETER</c> phrase.</summary>
    public static CobolParserCore.DisplayDirectiveFragmentContext? ParseDisplay(string text, EditionInfo edition) =>
        Parse(text, edition, static p => p.displayDirectiveFragment(), operandList: true);

    /// <summary>True when the three directive fragment grammars spell <paramref name="word"/> as one of their own keywords
    /// (UPON, IS, DEFINED, NOT, AND, PARAMETER, …): a token edge of a rule they reach that is no name slot
    /// (<see cref="ParserGrammarFacts.IsNameSlot"/>). Read off the generated parser, so a keyword the grammar adds is counted;
    /// such a word in a fragment that does not parse is the fragment's keyword misplaced, never a compilation-variable-name.</summary>
    public static bool SpellsKeyword(string word) => FragmentKeywords.Value.Contains(word);

    private static readonly System.Lazy<System.Collections.Generic.HashSet<string>> FragmentKeywords = new(static () =>
    {
        var words = new System.Collections.Generic.HashSet<string>(WiseOwl.Cobol.Runtime.CobolNames.Comparer);
        int[] fragments = [CobolParserCore.RULE_compileTimeOperandFragment, CobolParserCore.RULE_constantConditionalExpressionFragment,
            CobolParserCore.RULE_displayDirectiveFragment];
        foreach (int rule in fragments.SelectMany(f => ParserGrammarFacts.RulesReachedFrom(f, static _ => true)).Distinct())
            foreach (var edge in ParserGrammarFacts.StatesOf(rule).SelectMany(ParserGrammarFacts.TokenEdges))
                if (!ParserGrammarFacts.IsNameSlot(edge))
                    foreach (int type in edge.Label.ToArray())
                        if (CobolLexer.DefaultVocabulary.GetSymbolicName(type) is { Length: > 0 } name && type != CobolLexer.IDENTIFIER)
                            words.Add(name.TrimEnd('_').Replace('_', '-'));
        return words;
    });

    /// <summary>⛔ A COMPILATION-VARIABLE-NAME IS A USER-DEFINED WORD OF THE COMPILE EDITION (§2023:8.3.2.2), so a word that
    /// edition's §2023:8.9 leaves free is a name here even where the lexer has a keyword for it — DEBUGGING, reserved to
    /// COBOL-2002 and free from 2014, is a compilation variable in <c>&gt;&gt;IF DEBUGGING = 1</c> (kb/Work PB7387: it was
    /// COBOL1619 "malformed", while <c>&gt;&gt;DEFINE DEBUGGING</c> was accepted). No declaration in the text marks it, so
    /// the parse frees it as the reservation gate does a word its keyword reading cannot parse
    /// (<see cref="FragmentParse.Parse{T}"/>'s <c>wordsFreeAt</c>).</summary>
    private static T? Parse<T>(string text, EditionInfo edition, System.Func<CobolParserCore, T> rule, bool operandList = false) where T : class =>
        FragmentParse.Parse(text, EditionInfo.Latest, TokenRetypes.None, l => l.PrimeDirectiveExpr(operandList), rewriteZero: true, rule,
            trailingSeparatorIsError: true, wordsFreeAt: edition);
}
