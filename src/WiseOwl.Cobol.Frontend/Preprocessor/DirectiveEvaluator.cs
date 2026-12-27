// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// The value of a compiler directive's compile-time operand: every <c>&gt;&gt;DEFINE</c> and <c>&gt;&gt;DISPLAY</c> operand,
/// <c>&gt;&gt;IF</c> constant-conditional-expression and <c>&gt;&gt;EVALUATE</c>/<c>&gt;&gt;WHEN</c> operand is parsed by
/// <see cref="DirectiveFragmentScreen"/> and evaluated by the one shared <see cref="CompileTimeExpressionEvaluator"/> against the
/// compilation variables as they stand where the directive is met (ISO §2023:7.3.6 arithmetic, §2023:7.3.7 boolean, §2023:7.3.8
/// constant-conditional-expression).
/// <para>An operand in an omitted branch is evaluated by an evaluator that reads no names
/// (<see cref="CompileTimeExpressionEvaluator.ReadsNoNames"/>), so it is asked the rules a compiled one is; its value is one only
/// when no name decides it.</para>
/// </summary>
internal sealed class DirectiveEvaluator
{
    private readonly DirectiveDiagnostics _diag;
    private readonly DirectiveFragmentScreen _screen;
    private readonly CompileTimeExpressionEvaluator _evaluator;
    // The operands of the directives that conditional compilation leaves out, asked of their written form alone
    // (CompileTimeExpressionEvaluator.ReadsNoNames).
    private readonly CompileTimeExpressionEvaluator _omittedEvaluator;

    public DirectiveEvaluator(EditionInfo edition, CompilationVariableTable variables, DirectiveFragmentScreen screen, DirectiveDiagnostics diag)
    {
        _diag = diag;
        _screen = screen;
        // The one shared compile-time expression evaluator. Name resolution reads the current
        // table (a directive may reference a variable an earlier directive, or a copybook, set); the
        // frontend routes every formation diagnostic to COBOL1619; a directive operand is dot-decimal (§2023:5.3).
        var vocabulary = new CtOperandVocabulary("previously defined numeric compilation variables", "ISO " + edition.CiteFrom2002("§2002:7.2.5.1 SR1b", "§2023:7.3.6.2 SR1b", y2014: "§2014:7.3.5.1 SR1b") + "");
        _omittedEvaluator = new CompileTimeExpressionEvaluator(edition, _ => null, diag, vocabulary, decimalPointIsComma: false) { ReadsNoNames = true };
        _evaluator = new CompileTimeExpressionEvaluator(
            edition: edition,
            resolveName: w => variables.ValueOf(w.GetText()),
            isRefusedName: variables.IsRefused,
            diag: diag,
            vocab: vocabulary,
            decimalPointIsComma: false);
    }

    /// <summary>The evaluator of a directive's operands: <paramref name="compiled"/> when the directive is in a selected branch.</summary>
    private CompileTimeExpressionEvaluator EvaluatorFor(bool compiled) => compiled ? _evaluator : _omittedEvaluator;

    /// <summary>Fragment-parse and evaluate one compile-time operand to a <see cref="CtValue"/>, or null (a
    /// syntax error is reported as COBOL1619; a formation error is reported by the evaluator).</summary>
    /// <param name="defineValue">The operand is the value of a <c>&gt;&gt;DEFINE</c>, whose format admits a boolean
    /// expression only from COBOL-2023; an EVALUATE subject or WHEN object admits one from 2002.</param>
    /// <param name="text">The operand alone, as the directive line writes it.</param>
    /// <param name="where">The directive the operand belongs to (<c>&gt;&gt;WHEN</c>), which a report names.</param>
    /// <param name="compiled">The directive is in a compiled branch.</param>
    public CtValue? EvaluateOperandText(string text, string where, bool compiled, bool defineValue = false)
    {
        if (_screen.ParseOperandFragment(text, where, compiled) is not { } frag || !(compiled || _diag.JudgesOmittedText)) return null;
        var operand = frag.compileTimeOperand();
        // A refusal of the DEFINE format still evaluates the operand, so every violation of it is reported, not the first
        // (as the operator gates report and continue); the directive then defines nothing.
        var value = EvaluateOperand(operand, where, compiled);
        return !defineValue || _screen.GateDefineBooleanExpression(operand, value) ? value : null;
    }

    /// <summary>The value of the parsed compile-time operand <paramref name="operand"/> of the directive <paramref name="where"/>, or
    /// null (reported by the shared evaluator).</summary>
    public CtValue? EvaluateOperand(CobolParserCore.CompileTimeOperandContext operand, string where, bool compiled)
    {
        if (compiled) _screen.FlagArithmetic(operand);   // FLAG-14 b COMPILE-TIME-ARITHMETIC-EXPRESSIONS (§2023:7.3.15.4 GR4b): evaluated context
        return EvaluatorFor(compiled).EvaluateOperand(operand, where);
    }

    /// <summary>Fragment-parse and evaluate a constant-conditional-expression; a malformed cce / formation error
    /// yields false for line selection (and is reported).</summary>
    public bool EvaluateCceText(string text, string where, bool compiled)
    {
        if (_screen.ParseCceFragment(text, where, compiled) is not { } frag || !(compiled || _diag.JudgesOmittedText)) return false;
        var cce = frag.constantConditionalExpression();
        if (compiled) _screen.FlagArithmetic(cce);   // FLAG-14 b COMPILE-TIME-ARITHMETIC-EXPRESSIONS (§2023:7.3.15.4 GR4b): evaluated context
        return EvaluatorFor(compiled).EvaluateCce(cce, where) ?? false;
    }
}
