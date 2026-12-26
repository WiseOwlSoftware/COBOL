// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// The three directive-fragment parse funnels, and the screens every fragment passes.
/// A directive operand is lexed apart from the unit, so no tree walk of the unit reaches it. Every fragment the
/// text-manipulation stage parses comes through one of these three, and each asks the same two things of it: is it syntactically
/// a fragment (COBOL1619 when not), and is every literal in it sound (the literal's own §2023:8.3.3 rules). A fragment that fails
/// either has no value and is returned as null: the "already reported" result every caller keeps. Each asks the edition
/// gates of the literals' formats and of the operators too, in every branch (<see cref="ScreenFragment"/>); a gate leaves
/// the value intact. Any further parse site calls a funnel, never <see cref="DirectiveExpressionFragment"/> directly.
/// </summary>
internal sealed class DirectiveFragmentScreen(EditionInfo edition, FlagState.Scan flagScan, CompilationVariableTable variables,
    DirectiveDiagnostics diag)
{
    /// <summary>Report a directive fragment that does not parse. When it parses with some word the edition reserves read as a
    /// name (<paramref name="parses"/> of the text with that word replaced by a word no edition reserves), the fault is that word
    /// standing as a compilation-variable-name: §2023:8.3.2.1 SR1 bars a reserved word from a user-defined word, and a
    /// compilation-variable-name is one (§2023:8.3.2.2.3). Each such word is reported as COBOL0901, except one whose own DEFINE
    /// was refused and reported, which is silent; any other fragment is COBOL1619. One word at a time is tried, then every
    /// candidate together. A keyword the fragment grammar itself spells (UPON, IS, DEFINED, AND) is never taken for a name
    /// (<see cref="DirectiveExpressionFragment.SpellsKeyword"/>): there it is the directive's own word misplaced.</summary>
    private void ReportUnparsed(string text, string where, Func<string, bool> parses)
    {
        var candidates = DirectiveWords(text).Where(w => diag.IsReservedName(w) && !DirectiveExpressionFragment.SpellsKeyword(w))
            .Distinct(CobolNames.Comparer).ToList();
        List<string>? names = candidates.FirstOrDefault(w => parses(WithNameFor(text, [w]))) is { } one ? [one]
            : candidates.Count > 1 && parses(WithNameFor(text, candidates)) ? candidates : null;
        if (names is null) { diag.Malformed(where, text); return; }
        foreach (var w in names.Where(w => !variables.IsRefused(w))) diag.ReservedName(w, where);
    }

    /// <summary>The COBOL words of a directive fragment's text, outside its literals (a word glued to a quotation symbol is the
    /// literal's prefix, X"41").</summary>
    private static IEnumerable<string> DirectiveWords(string text)
    {
        for (int i = 0; i < text.Length; i++)
        {
            if (CobolSourceText.IsQuotationSymbol(text[i])) { CobolSourceText.LiteralContent(text, i, out int closing); i = closing; continue; }
            if (!CobolCharacterRepertoire.IsWordCharacter(text[i])) continue;
            int start = i;
            while (i < text.Length && CobolCharacterRepertoire.IsWordCharacter(text[i])) i++;
            bool prefix = i < text.Length && CobolSourceText.IsQuotationSymbol(text[i]);
            if (!prefix) yield return text[start..i];
            i--;
        }
    }

    /// <summary><paramref name="text"/> with every occurrence of <paramref name="words"/> outside a literal replaced by a word no
    /// edition reserves, so the fragment parses as it would had a user-defined word been written there.</summary>
    private static string WithNameFor(string text, IReadOnlyCollection<string> words)
    {
        var sb = new System.Text.StringBuilder(text.Length);
        for (int i = 0; i < text.Length; i++)
        {
            if (CobolSourceText.IsQuotationSymbol(text[i]))
            {
                CobolSourceText.LiteralContent(text, i, out int closing);
                int end = Math.Min(closing, text.Length - 1);
                sb.Append(text, i, end - i + 1);
                i = end;
                continue;
            }
            if (!CobolCharacterRepertoire.IsWordCharacter(text[i])) { sb.Append(text[i]); continue; }
            int start = i;
            while (i < text.Length && CobolCharacterRepertoire.IsWordCharacter(text[i])) i++;
            string word = text[start..i];
            sb.Append(words.Contains(word, CobolNames.Comparer) ? "WISEOWL-NAME" : word);
            i--;
        }
        return sb.ToString();
    }

    /// <summary>The compile-time operand fragment of <paramref name="text"/>, or null (reported) when it is malformed or
    /// holds a literal that breaks its own rules. <paramref name="compiled"/>: the directive is in a compiled branch.</summary>
    public CobolParserCore.CompileTimeOperandFragmentContext? ParseOperandFragment(string text, string where, bool compiled)
    {
        if (DirectiveExpressionFragment.ParseOperand(text, edition) is not { } frag)
        {
            ReportUnparsed(text, where, t => DirectiveExpressionFragment.ParseOperand(t, edition) is not null);
            return null;
        }
        if (!compiled) ScreenNames(frag, definedConditionsOnly: false);
        return ScreenFragment(frag, text, compiled) ? frag : null;
    }

    /// <summary>The constant-conditional-expression fragment of <paramref name="text"/>; see <see cref="ParseOperandFragment"/>.</summary>
    public CobolParserCore.ConstantConditionalExpressionFragmentContext? ParseCceFragment(string text, string where, bool compiled)
    {
        if (DirectiveExpressionFragment.ParseCce(text, edition) is not { } frag)
        {
            ReportUnparsed(text, where, t => DirectiveExpressionFragment.ParseCce(t, edition) is not null);
            return null;
        }
        ScreenNames(frag, definedConditionsOnly: compiled);
        return ScreenFragment(frag, text, compiled) ? frag : null;
    }

    /// <summary>The <c>&gt;&gt;DISPLAY</c> operand-list fragment of <paramref name="text"/>; see <see cref="ParseOperandFragment"/>.</summary>
    public CobolParserCore.DisplayDirectiveFragmentContext? ParseDisplayFragment(string text, string where, bool compiled)
    {
        if (DirectiveExpressionFragment.ParseDisplay(text, edition) is not { } frag)
        {
            ReportUnparsed(text, where, t => DirectiveExpressionFragment.ParseDisplay(t, edition) is not null);
            return null;
        }
        if (!compiled)
            foreach (var operand in frag.displayDirectiveOperand())
                if (operand.compileTimeOperand() is { } compileTime) ScreenNames(compileTime, definedConditionsOnly: false);
        return ScreenFragment(frag, text, compiled) ? frag : null;
    }

    /// <summary>FLAG-14 b (§2023:7.3.15.4 GR4 b; E.2 item 6): flag a compile-time arithmetic expression (one with a
    /// real <c>addOp</c>/<c>mulOp</c>, not a bare literal) when COMPILE-TIME-ARITHMETIC-EXPRESSIONS is ON at the
    /// current directive line. Called on the already-parsed operand/cce fragment, in the evaluated context.</summary>
    public void FlagArithmetic(Antlr4.Runtime.Tree.IParseTree tree)
    {
        if (flagScan.IsOn(FlagOption.Flag14CompileTimeArithmeticExpressions)
            && FlagOptions.IsFlaggableCompileTimeArithmetic(tree))
            diag.FlagWarning(FlagOption.Flag14CompileTimeArithmeticExpressions, "a compile-time arithmetic expression", diag.At);
    }

    /// <summary>The boolean-operator introduction gate over a directive fragment: a
    /// compile-time boolean expression is "formed in accordance with 8.8.2" (ISO §2023:7.3.7.2 SR1) of the targeted
    /// edition, so a B-SHIFT-* below COBOL-2023 is the same COBOL0900 its runtime twin draws, asked through
    /// the one body the compilation-unit walk uses (<see cref="BooleanOperatorGate"/>), once per fragment.</summary>
    private void GateBooleanOperators(Antlr4.Runtime.Tree.IParseTree fragment)
    {
        if (diag.Sink is { } sink) BooleanOperatorGate.Check(edition, sink, fragment);
    }

    /// <summary>The DEFINE format's own introduction gate: <c>boolean-expression-1</c> is an operand
    /// alternative of the DEFINE general format only in §2023:7.3.11.2 (SR4, GR7); §2002:7.2.9.1 and §2014:7.3.9.1 print
    /// arithmetic-expression-1, literal-1, PARAMETER and OFF, though a compile-time boolean expression is still admitted in
    /// an EVALUATE directive and a constant conditional expression (§2002:7.2.6), so this is asked at the DEFINE operand
    /// alone, not through <see cref="GateBooleanOperators"/>' per-operator gate. A boolean literal, or the name of a boolean
    /// variable standing for one, is literal-1 and is not an expression: an operator or parentheses make one (§2023:8.8.2). The
    /// grammar enters <c>booleanExpression</c> for both but a name in parentheses, whose category only its
    /// <paramref name="value"/> tells.
    /// Returns false, reported through the one <see cref="ConstructRegistry"/> funnel, when the edition lacks the
    /// alternative: the directive then matches no format and defines nothing.</summary>
    public bool GateDefineBooleanExpression(CobolParserCore.CompileTimeOperandContext operand, CtValue? value)
    {
        bool nameInParentheses = value is { Category: CtCategory.Boolean } && operand.arithmeticExpression() is { } ae
            && SoleOperand.DataRef(ae) is null;
        if ((operand.booleanExpression() is null && !nameInParentheses)
            || ConstructRegistry.IsAvailable(edition, Constructs.DefineBooleanExpression2023)) return true;
        if (diag.Sink is { } sink)
            ConstructRegistry.Check(edition, sink, Constructs.DefineBooleanExpression2023,
                "the operand of a DEFINE directive");
        return false;
    }

    /// <summary>The logical-operator introduction gate over a constant-conditional-expression
    /// fragment: a >>IF operand is "a complex condition as specified in 8.8.4.9" (ISO §2023:7.3.8.2
    /// SR1 d)) of the targeted edition, so an XOR / EXCLUSIVE-OR connective below COBOL-2023 is the same
    /// COBOL0900 its runtime twin draws, asked through the one body the compilation-unit walk uses
    /// (<see cref="LogicalOperatorGate"/>), once per fragment.</summary>
    private void GateLogicalOperators(Antlr4.Runtime.Tree.IParseTree fragment)
    {
        if (diag.Sink is { } sink) LogicalOperatorGate.Check(edition, sink, fragment);
    }

    /// <summary>The relational-operator introduction gate over a constant-conditional-expression fragment:
    /// a >>IF operand is "formed according to the rules in 8.8.4.2" (ISO §2023:7.3.8.2 SR1a) of the
    /// targeted edition, so the symbol <c>&lt;&gt;</c> below COBOL-2014 is the same COBOL0900 its runtime twin draws,
    /// asked through the one body the compilation-unit walk uses (<see cref="RelationalOperatorGate"/>), once per
    /// fragment.</summary>
    private void GateRelationalOperators(Antlr4.Runtime.Tree.IParseTree fragment)
    {
        if (diag.Sink is { } sink) RelationalOperatorGate.Check(edition, sink, fragment);
    }

    /// <summary>The syntax-level screens of a parsed directive fragment, once per fragment, at the directive's line:
    /// the arithmetic operators' own separator context (§2023:8.7.1, through <see cref="SeparatorRule"/>, the one body
    /// the compilation-unit parse uses; it reports and leaves the value intact, as a format gate
    /// does), the operand's literals against their own §2023:8.3.3 syntax rules and the
    /// edition gates of their format, through the one body the compilation-unit walk uses
    /// (<see cref="LiteralScreen"/>), and the introduction gates of the boolean, logical and relational operators. An operator or
    /// a literal format the edition lacks is no part of its directive's syntax, and "compiler directives" shall be "syntactically
    /// correct in the initial source text and library text" (§2023:7.2.1; §2014:7.2; §2002:7.1), so the gates are asked in an
    /// omitted branch as in a compiled one (<see cref="DirectiveDiagnostics.JudgesOmittedText"/>). The digit capacity of a numeric literal is a
    /// limit of this compiler and no syntax rule, so it is asked in a compiled branch alone.
    /// True when every literal is sound; a fragment holding one that is not has no
    /// value and is never evaluated. With no bag the diagnostics have nowhere to go, but the verdict is still the
    /// rule's (the evaluator must not take an unsound literal's empty decoding for the operand's value).
    /// <paramref name="text"/> is the exact text the fragment was lexed from.</summary>
    private bool ScreenFragment(Antlr4.Runtime.Tree.IParseTree fragment, string text, bool compiled)
    {
        // A literal the directive line ends inside (§2023:6.4.2) has no value either.
        bool closed = LiteralScreen.ReportUnterminated(fragment, edition, v => diag.Emit(v.Descriptor.Code, v.Message));
        foreach (var v in SeparatorRule.ArithmeticOperatorViolations(text, fragment, edition)) diag.Emit(v.Descriptor.Code, v.Message);
        bool gated = compiled || diag.JudgesOmittedText;
        if (!LiteralScreen.Run(fragment, edition, diag.Sink ?? new BagSink(new DiagnosticBag(), diag.At), gated, limitDigits: compiled) || !closed)
            return false;
        if (gated)
        {
            GateBooleanOperators(fragment);
            GateLogicalOperators(fragment);
            GateRelationalOperators(fragment);
        }
        return true;
    }

    /// <summary>The compilation-variable-names of a parsed directive fragment, each a word the lexer made: <c>1-2</c> is one, and a
    /// numeric literal or an arithmetic expression (<c>1 - 2</c>, whose operator has its spaces) is none. In a compiled branch
    /// only the name of a defined condition is asked (<paramref name="definedConditionsOnly"/>): it is legal for a variable nobody
    /// defined, so nothing else judges it, where any other operand names a defined variable, whose DEFINE was judged, or is refused
    /// as undefined.</summary>
    private void ScreenNames(Antlr4.Runtime.Tree.IParseTree fragment, bool definedConditionsOnly)
    {
        if (fragment is CobolParserCore.CobolWordContext word
            && (!definedConditionsOnly || word.Parent is CobolParserCore.DefinedConditionContext))
            diag.CompilationVariableName(CobolWordRule.WrittenSpelling(word, word.GetText()));
        for (int i = 0; i < fragment.ChildCount; i++) ScreenNames(fragment.GetChild(i), definedConditionsOnly);
    }
}
