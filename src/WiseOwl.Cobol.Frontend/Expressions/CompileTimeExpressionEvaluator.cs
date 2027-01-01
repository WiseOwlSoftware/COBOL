// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Frontend.Expressions;

using Core = CobolParserCore;

/// <summary>
/// The one compile-time expression evaluator (ISO/IEC 1989:2023 §2023:7.3.6 arithmetic; §2023:7.3.7/§2023:8.8.2 boolean).
/// It walks a parsed expression and returns its value,
/// reachable by both consumers of a compile-time expression, so there is one set of rules: the
/// frontend conditional-compilation stage (which fragment-parses a directive operand) and the CONSTANT-entry
/// binder (§2023:13.10.4 GR4, which already has the parse tree). It reads no consumer state, everything specific is
/// injected: how a name resolves to a numeric value, where diagnostics go (code-preserving), the per-consumer
/// operand wording/citation, and the DECIMAL-POINT IS COMMA mode.
///
/// The §2023:7.3.11.4 GR5 reclassification (a single numeric literal stays a literal, keeping its fractional value) and
/// the §2023:7.3.6.3 GR3 truncation (an arithmetic expression's final result is truncated to its integer part) are
/// applied here, at the public <see cref="EvaluateArithmeticOperand"/> boundary: the raw-value recursion stays
/// private so intermediate results are correctly un-truncated (§2023:7.3.6.3 GR1), and no consumer re-implements the
/// probe/truncate rule.
///
/// The MODE of arithmetic (§2023:7.3.6.3 GR2) is the edition's: the constructor selects it through
/// <see cref="CompileTimeArithmetic.For"/>, standard arithmetic at 2002 (32 digits, every result truncated), standard-decimal at
/// 2014, where Annex E.2 6) says the previous standards prescribed it, and the documented System.Decimal mode from 2023.
/// Values travel in the
/// mode-independent <see cref="CtNumeric"/> carrier, so a consumer never sees which mode produced one.
///
/// A non-numeric literal operand arrives screened: a directive fragment is lexed apart from the unit, and the
/// conditional-compilation stage's fragment funnels ask <see cref="T:WiseOwl.Cobol.Frontend.Parsing.LiteralScreen"/> its
/// §2023:8.3.3 rules before any evaluation, so the decoders here never see a literal that has no value.
/// </summary>
public sealed class CompileTimeExpressionEvaluator
{
    private readonly Func<Core.CobolWordContext, CtValue?> _resolveName;
    private readonly Func<string, bool>? _isRefusedName;
    private readonly ICtDiagnostics _diag;
    private readonly CtOperandVocabulary _vocab;
    private readonly bool _decimalPointIsComma;
    private readonly CompileTimeArithmetic _arithmetic;
    private readonly EditionInfo _edition;

    /// <param name="edition">The targeted edition: it selects the §2023:7.3.6.3 GR2 arithmetic mode
    /// (<see cref="CompileTimeArithmetic.For"/>) and the §2023:8.3.3.3.2 fixed-point literal capacity
    /// (<see cref="EditionInfo.MaxDigits"/>) every literal operand and every §2023:7.3.6.3 GR3 result is held to.</param>
    /// <param name="resolveName">A bare (unqualified, unsubscripted) name → its bound <see cref="CtValue"/> if it is
    /// a currently-defined constant/compilation-variable, else <see langword="null"/>. An arithmetic operand uses
    /// only the NUMERIC case (§2023:7.3.6.2 SR1b, a non-numeric or undefined name is rejected); a boolean operand uses
    /// the BOOLEAN case (§2023:7.3.7 substitution); a defined-condition uses mere presence (§2023:7.3.8.4.4).</param>
    /// <param name="diag">The code-preserving diagnostic sink.</param>
    /// <param name="vocab">Per-consumer operand wording + citation.</param>
    /// <param name="decimalPointIsComma">The active §2023:12.3.7.4 GR14a mode (binder: the real SPECIAL-NAMES setting;
    /// frontend: false, a directive operand is processed before SPECIAL-NAMES is bound, so it is dot-decimal).</param>
    /// <param name="isRefusedName">Optional. A name that resolves to nothing because its own definition was refused
    /// (a malformed or unevaluable <c>&gt;&gt;DEFINE</c>, already reported at that directive): an operand that names
    /// it fails silently, so one bad definition reports once and does not cascade into "not a previously-defined
    /// compilation variable" at every later use. Absent for a consumer whose names are never
    /// defined by a directive that can be refused (the CONSTANT-entry binder keeps its own recovery value).</param>
    public CompileTimeExpressionEvaluator(
        EditionInfo edition, Func<Core.CobolWordContext, CtValue?> resolveName, ICtDiagnostics diag, CtOperandVocabulary vocab,
        bool decimalPointIsComma, Func<string, bool>? isRefusedName = null)
    {
        _edition = edition;
        _arithmetic = CompileTimeArithmetic.For(edition);
        _resolveName = resolveName;
        _isRefusedName = isRefusedName;
        _diag = diag;
        _vocab = vocab;
        _decimalPointIsComma = decimalPointIsComma;
    }

    /// <summary>The operands of a directive that conditional compilation leaves out. "Compiler directives" shall be "syntactically
    /// correct in the initial source text and library text" (§2023:7.2.1; §2014:7.2; §2002:7.1), so such an operand is asked every rule
    /// of its written form by the evaluator a selected one is asked by. No name is resolved: the DEFINE that would give it a
    /// value may be left out too, so an operand holding one has no value (<see cref="CtValue.Unread"/>) and no rule about the value
    /// or the category of the name is decided. The digit capacity of a numeric literal is a limit of this compiler and no
    /// syntax rule (§2023:8.3.3.3.2), so it is not asked, and a literal past it has no value here either.</summary>
    public bool ReadsNoNames { get; init; }

    /// <summary>The operators are applied in the order they are written, multiplication before no addition, and each quotient is cut to its integer part: the
    /// arithmetic of a level-number 78 entry (Micro Focus, GnuCOBOL; <c>ExtensionIds.Level78Constant</c>), where <c>5 + 2 * 3</c> is 21 and
    /// <c>7 / 2 * 2</c> is 6. Parentheses group as everywhere. False: the precedence of §2023:8.8.1.2.</summary>
    public bool AppliesOperatorsInWrittenOrder { get; init; }

    /// <summary>The final value of one compile-time arithmetic operand (§2023:7.3.6). A single numeric literal is
    /// treated as a literal and not truncated (§2023:7.3.11.4 GR5 / §2023:13.10.3 SR1). <paramref name="Value"/> is the value in the <see cref="CtNumeric"/> carrier.
    /// <paramref name="Literal"/> is the literal the operand stands for, as source text, the substitution form a
    /// consumer stores: a single literal exactly as written (its sign and its decimal separator included, §2023:13.10.4
    /// GR1, "as if literal-1 … were written where constant-name-1 is written"), or an expression's
    /// §2023:7.3.6.3 GR3 integer literal. It is never a normalized form: a consumer that needs the value reads
    /// <paramref name="Value"/>, and one that re-binds the literal takes it through its own literal chokepoint in the
    /// active DECIMAL-POINT mode, exactly as it would the written literal. <paramref name="IsInteger"/> is true for
    /// an integer literal (fixed-point, no decimal separator) and for every expression result (GR3).</summary>
    public readonly record struct CtNumber(CobolDec Value, string Literal, bool IsInteger)
    {
        /// <summary>True for an operand whose value is not read (<see cref="ReadsNoNames"/>): its <see cref="Value"/> is meaningless.</summary>
        public bool IsUnread { get; init; }
    }

    /// <summary>An intermediate value of the arithmetic recursion; <see cref="Unread"/> when a name or a literal that is not read
    /// (<see cref="ReadsNoNames"/>) decides it. Null in the recursion means reported.</summary>
    private readonly record struct Intermediate(CobolDec Value, bool IsUnread)
    {
        public static readonly Intermediate Unread = new(default, IsUnread: true);
        public static implicit operator Intermediate(CobolDec value) => new(value, IsUnread: false);
    }

    /// <summary>An intermediate value of the boolean fold: its bits, or null bits and the least length it can have when a name that
    /// is not read decides it (<see cref="ReadsNoNames"/>). Null in the fold means reported.</summary>
    private readonly record struct Bits(BitString? Value, int LeastLength)
    {
        public static Bits Of(BitString value) => new(value, value.Length);
    }

    /// <summary>Evaluate one compile-time arithmetic operand (ISO §2023:7.3.6), applying §2023:7.3.11.4 GR5 (single-literal
    /// reclassification) and §2023:7.3.6.3 GR3 (integer truncation of an expression's final result) at this boundary.
    /// <see langword="null"/> (already reported) on any §2023:7.3.6.2 violation.</summary>
    public CtNumber? EvaluateArithmeticOperand(Core.ArithmeticExpressionContext expr, string where)
    {
        // The §2023:8.8.1.2 TABLE 3 formation screen runs first, before the single-literal probe below, and that
        // ORDER matters. The screen and the probe below share
        // one contiguity test (ArithmeticFormationRules.SignIsPartOfLiteral) so `- - 5` is neither a
        // permissible (unary, literal) pair nor a single literal; what the ORDER buys is that the violation is
        // reported here instead of falling silently through to EvalArith. This method's recursion, the
        // compiler's ArithmeticExpressionBinder and that probe are three evaluating arms of one rule, which is exactly why
        // the rule is one shared frontend screen invoked per tree rather than a gate copied into each walker.
        if (FormationViolation(expr, where)) return null;
        // §2023:7.3.11.4 GR5 / §2023:13.10.3 SR1: a single (possibly signed) numeric literal is a literal, not an
        // expression, so it keeps its value (AS 0.25 stays 0.25) and is not truncated. As a literal it may be of
        // ANY numeric class, so a floating-point (E-form) literal is valid here, unlike a §2023:7.3.6.2 SR1b
        // arithmetic-EXPRESSION operand, which must be fixed-point (see ParseLiteral). No arithmetic mode applies to
        // it: the carrier holds every valid literal exactly, so the only limits are the literal's
        // own, its fixed-point digit capacity (§2023:8.3.3.3.2) and the decimal128 exponent range this compiler gives a
        // floating-point literal in every arithmetic mode (§2023:8.3.3.3.3 SR3), each rejected loudly (never a silent
        // null, the boundary's "null means already reported" contract).
        if (SoleNumericLiteral(expr) is { } lit)
        {
            string text = WiseOwl.Cobol.Frontend.Common.NumericLiteral.Normalize(lit, _decimalPointIsComma, out var issue);
            ReportSeparator(issue, lit);
            bool floating = WiseOwl.Cobol.Frontend.Common.NumericLiteral.IsFloatingPointForm(text);
            if (!floating && !WithinLiteralCapacity(lit))
                return ReadsNoNames ? new CtNumber(default, lit, WiseOwl.Cobol.Frontend.Common.NumericLiteral.IsIntegerLiteralForm(text)) { IsUnread = true } : null;
            if (CtNumeric.TryParseLiteral(text, out var v))
                return new CtNumber(v, lit, IsInteger: WiseOwl.Cobol.Frontend.Common.NumericLiteral.IsIntegerLiteralForm(text));
            _diag.Report(CtDiagCode.ArithmeticRule, $"{where}: the numeric literal '{lit}' lies outside the "
                + "decimal128 range this compiler gives a numeric literal, about 1E-6176 to 9.99E+6144 (ISO "
                + "" + _edition.CiteFrom2002("§2002:8.3.1.2.2.2 SR3", "§2023:8.3.3.3.3 SR3", y2014: "§2014:8.3.1.2.2.2 SR3") + "; " + _edition.CiteFrom2014("§2014:8.8.1.5.1", "§2023:8.8.1.5.2") + " r2; Wise Owl COBOL's conformance statement, section 7)");
            return null;
        }
        // An arithmetic expression: evaluate the raw value in the edition's mode (intermediates un-truncated,
        // §2023:7.3.6.3 GR1), then truncate the FINAL result to its integer part (§2023:7.3.6.3 GR3 / INTEGER-PART §2023:15.49).
        // GR3 also makes that value "an integer numeric literal", so it is held to the literal's digit capacity
        // (§2023:8.3.3.3.2): reachable only under standard arithmetic, whose 32- or 34-digit intermediates can carry a
        // product of two 31-digit operands that no literal of this edition can spell.
        if (EvalArith(expr, where) is not { } result) return null;
        if (result.IsUnread) return new CtNumber(default, "", IsInteger: true) { IsUnread = true };
        CobolDec truncated = result.Value.TruncateToInteger();
        int digits = CtNumeric.IntegerDigits(truncated);
        if (!_edition.AcceptsDigits(digits))
        {
            if (ReadsNoNames) return new CtNumber(default, "", IsInteger: true) { IsUnread = true };
            _diag.Report(CtDiagCode.ArithmeticRule, $"{where}: the final result of the compile-time arithmetic "
                + $"expression has {digits} digits, but it is an integer numeric literal (" + _edition.CiteRule("§1985:I.1.5.2.5.2", "§2023:7.3.6.3 GR3", y2002: "§2002:7.2.5.2 GR2", y2014: "§2014:7.3.5.2 GR2") + $") and a "
                + $"fixed-point numeric literal has at most {_edition.MaxAcceptedDigits} digits (ISO " + _edition.CiteFrom2002("§2002:8.3.1.2.2.1", "§2023:8.3.3.3.2", y2014: "§2014:8.3.1.2.2.1") + $")");
            return null;
        }
        return new CtNumber(truncated, CtNumeric.ToIntegerText(truncated), IsInteger: true);
    }

    /// <summary>Whether a fixed-point numeric literal is within the digit capacity (§2023:8.3.3.3.2;
    /// <see cref="EditionInfo.AcceptsDigits"/>). Reports nothing: the literal screen
    /// (<see cref="Parsing.LiteralScreen"/>) counts the digits of every literal of a compiled text, a constant entry's and a directive's
    /// included, and has reported this one.</summary>
    private bool WithinLiteralCapacity(string written) =>
        _edition.AcceptsDigits(WiseOwl.Cobol.Frontend.Common.NumericLiteral.WrittenDigits(written));

    // ── The §2023:7.3.6 raw-value recursion (the one evaluator of the constant entry and of every directive operand) ─

    /// <summary>Evaluate a compile-time arithmetic expression to its raw (un-truncated) value (ISO §2023:7.3.6):
    /// operands are fixed-point numeric literals (§2023:7.3.6.2 SR1b; never the figurative ZERO) or previously-defined numeric names substituting
    /// them; exponentiation is rejected (SR1a); division by zero is rejected (SR1c); every operand enters, and every
    /// operation runs in, the edition's <see cref="CompileTimeArithmetic"/> mode (§2023:7.3.6.3 GR2), whose range bounds
    /// the intermediate results. <see langword="null"/> (already reported) on any violation. An operand that is not read leaves the
    /// rest of the expression to be asked its rules.</summary>
    private Intermediate? EvalArith(IParseTree node, string where)
    {
        switch (node)
        {
            case Core.ArithmeticExpressionContext a:
                return EvalArith(a.GetChild(0), where);
            case Core.AdditiveExpressionContext or Core.MultiplicativeExpressionContext:
            {
                Intermediate? acc = null;
                foreach (var (op, c) in Operands(node))
                {
                    if (EvalArith(c, where) is not { } v) return null;
                    if (acc is not { } left) { acc = v; continue; }
                    if (op == '/' && !v.IsUnread && v.Value.Sig == 0)
                    {
                        _diag.Report(CtDiagCode.ArithmeticRule, $"{where}: the compile-time arithmetic "
                            + "expression divides by zero — the expression shall be specified in such a "
                            + "way that a division by zero cannot occur (" + _edition.CiteRule("§1985:I.1.5.2.5.2", "§2023:7.3.6.2 SR1c", y2002: "§2002:7.2.5.1 SR1c", y2014: "§2014:7.3.5.1 SR1c") + ")");
                        return null;
                    }
                    if (left.IsUnread || v.IsUnread) { acc = Intermediate.Unread; continue; }
                    if (_arithmetic.Apply(op, left.Value, v.Value) is { } applied)
                        acc = AppliesOperatorsInWrittenOrder && op == '/' ? applied.TruncateToInteger() : applied;
                    else
                    {
                        _diag.Report(CtDiagCode.ArithmeticRule, $"{where}: an intermediate result of the compile-time "
                            + $"arithmetic expression is outside {_arithmetic.RangeDescription}");
                        return null;
                    }
                }
                return acc;
            }
            case Core.PowerExpressionContext p:
            {
                var bases = p.unaryExpression();
                if (bases.Length > 1)
                {
                    _diag.Report(CtDiagCode.ArithmeticRule, $"{where}: the exponentiation operator shall not be "
                        + "specified in a compile-time arithmetic expression (" + _edition.CiteRule("§1985:I.1.5.2.5.2", "§2023:7.3.6.2 SR1a", y2002: "§2002:7.2.5.1 SR1a", y2014: "§2014:7.3.5.1 SR1a") + ")");
                    return null;
                }
                return EvalArith(bases[0], where);
            }
            case Core.UnaryExpressionContext u:
            {
                if (u.primaryExpression() is { } pr) return EvalArith(pr, where);
                var inner = EvalArith(u.unaryExpression(), where);
                return inner is not { IsUnread: false, Value: var value } ? inner
                    : u.addOp().GetText() == "-" ? new CobolDec(-value.Sig, value.Exp)   // negation is exact
                    : value;
            }
            case Core.PrimaryExpressionContext pe:
            {
                if (pe.numericLiteral() is { } num) return ParseLiteral(num.GetText(), where);
                // The figurative ZERO (the ZERO_ARITH token ZeroTokenRewriter mints next to an arithmetic operator)
                // is not a numeric literal: §2023:7.3.6.2 SR1b admits only fixed-point numeric literals, and §2023:13.10.3 SR6
                // adds that none of the literals of arithmetic-expression-1 shall be a figurative constant (an arm that returned 0 would let
                // `AS ZERO + 1` compile). The rule lives here, in the one
                // raw-value recursion, so every consumer of an arithmetic operand inherits it; the directive entry's
                // §2023:7.3.3 SR10 scan states that master constraint under its own code and runs first.
                if (pe.ZERO_ARITH() is not null)
                {
                    _diag.Report(CtDiagCode.ArithmeticRule, $"{where}: the figurative constant ZERO (ZEROS, ZEROES) is not a numeric literal, and "
                        + "no operand of a compile-time arithmetic expression shall be one — all operands shall be "
                        + $"fixed-point numeric literals ({_vocab.GoverningCitation})");
                    return null;
                }
                if (pe.arithmeticExpression() is { } paren) return EvalArith(paren, where);
                if (pe.dataReference() is { } dref)
                {
                    // A name operand substitutes its literal (§2023:7.3.6.2 SR1b), only a bare (unqualified,
                    // unsubscripted) NUMERIC constant/compilation-variable is a valid operand, and its value
                    // enters the expression through the edition's mode like any literal operand.
                    if (dref.dataReferenceSuffix().Length == 0 && dref.cobolWord() is { } w)
                    {
                        if (_resolveName(w) is { Category: CtCategory.Numeric } cv)
                            return EnterOperand(cv.Number, w.GetText(), where);
                        if (ReadsNoNames) return Intermediate.Unread;
                        if (IsRefusedName(w)) return null;   // its DEFINE was reported
                    }
                    _diag.Report(CtDiagCode.ArithmeticRule, $"{where}: '{WrittenSource.Of(dref)}' — all operands of the "
                        + $"compile-time arithmetic expression shall be fixed-point numeric literals or {_vocab.OperandSource} "
                        + $"({_vocab.GoverningCitation})");
                    return null;
                }
                _diag.Report(CtDiagCode.ArithmeticRule, $"{where}: '{WrittenSource.Of(pe)}' is not a valid compile-time "
                    + $"arithmetic operand — operands shall be fixed-point numeric literals ({_vocab.GoverningCitation})");
                return null;
            }
            default:
                _diag.Report(CtDiagCode.ArithmeticRule,
                    $"{where}: unsupported compile-time arithmetic expression shape (" + _edition.CiteRule("§1985:I.1.5.2.5.2", "§2023:7.3.6", y2002: "§2002:7.2.5", y2014: "§2014:7.3.5") + $")");
                return null;
        }
    }

    /// <summary>The operands of a sum or of a product, each with the operator before it ('+' for the first), in the order they are combined: those of the node
    /// itself, or, where the operators apply in written order (<see cref="AppliesOperatorsInWrittenOrder"/>), those of the products in it too, one after the
    /// other.</summary>
    private IEnumerable<(char Op, IParseTree Operand)> Operands(IParseTree node)
    {
        char op = '+';
        for (int i = 0; i < node.ChildCount; i++)
        {
            var c = node.GetChild(i);
            if (c is Core.AddOpContext or Core.MulOpContext) op = c.GetText()[0];
            else if (AppliesOperatorsInWrittenOrder && c is Core.MultiplicativeExpressionContext product)
            {
                bool isFirst = true;
                foreach (var (inner, operand) in Operands(product))
                {
                    yield return (isFirst ? op : inner, operand);
                    isFirst = false;
                }
            }
            else yield return (op, c);
        }
    }

    /// <summary>Parse one fixed-point numeric literal operand (§2023:7.3.6.2 SR1b): dot-decimal after the §2023:12.3.7.4 GR14a
    /// normalization; a floating-point (E-form) literal is not fixed-point and rejects; a literal past the
    /// §2023:8.3.3.3.2 digit capacity rejects; the value then enters the edition's mode (<see cref="EnterOperand"/>),
    /// whose range is the §2023:7.3.6.2 SR2 limit, a separate rule from SR1b, reported as such.</summary>
    private Intermediate? ParseLiteral(string text, string where)
    {
        string norm = WiseOwl.Cobol.Frontend.Common.NumericLiteral.Normalize(text, _decimalPointIsComma, out var issue);
        ReportSeparator(issue, text);
        bool fixedPoint = !WiseOwl.Cobol.Frontend.Common.NumericLiteral.IsFloatingPointForm(norm);
        if (fixedPoint && !WithinLiteralCapacity(text)) return ReadsNoNames ? Intermediate.Unread : null;
        if (!fixedPoint || !CtNumeric.TryParseLiteral(norm, out var v))
        {
            _diag.Report(CtDiagCode.ArithmeticRule, $"{where}: '{text}' — all operands of a compile-time arithmetic "
                + "expression shall be fixed-point numeric literals (" + _edition.CiteRule("§1985:I.1.5.2.5.2", "§2023:7.3.6.2 SR1b", y2002: "§2002:7.2.5.1 SR1b", y2014: "§2014:7.3.5.1 SR1b") + ")");
            return null;
        }
        return EnterOperand(v, text, where);
    }

    /// <summary>An operand value entering the expression in the edition's mode (§2023:7.3.6.3 GR2), or
    /// <see langword="null"/> (reported) when it lies outside the mode's range (§2023:7.3.6.2 SR2), or when it has more digits than a standard literal
    /// (<see cref="RelaxedRules.MoreThan31Digits"/>) and the mode would round them away.</summary>
    private Intermediate? EnterOperand(CobolDec value, string written, string where)
    {
        if (_arithmetic.Enter(value) is { } entered
            && (CobolDec.Compare(entered, value) == 0 || !NumericLiteral.TryParse(written, out var parts) || parts.Digits.Length <= _edition.MaxDigits)) return entered;
        _diag.Report(CtDiagCode.ArithmeticRule, $"{where}: the operand '{written}' of the compile-time arithmetic "
            + $"expression is outside {_arithmetic.RangeDescription}");
        return null;
    }

    /// <summary>Report a §2023:12.3.7.4 GR14a decimal-separator violation through the code-preserving sink (the consumer
    /// routes <see cref="CtDiagCode.NumericSeparator"/> to COBOL0895 / its own code).</summary>
    private void ReportSeparator(NumericSeparatorIssue issue, string text)
    {
        switch (issue)
        {
            case NumericSeparatorIssue.DecimalPointUnderCommaMode:
                _diag.Report(CtDiagCode.NumericSeparator, $"numeric literal '{text}': under DECIMAL-POINT IS COMMA "
                    + "the decimal separator is the comma (ISO §2023:12.3.7.4 GR14a); '.' is not valid in a numeric literal");
                break;
            case NumericSeparatorIssue.CommaWithoutCommaMode:
                _diag.Report(CtDiagCode.NumericSeparator, $"numeric literal '{text}': a comma decimal separator "
                    + "requires DECIMAL-POINT IS COMMA (ISO §2023:12.3.7.4 GR14a; " + _edition.CiteFrom2002("§2002:8.3.1.2.2.1", "§2023:8.3.3.3.2", y2014: "§2014:8.3.1.2.2.1") + " admits only '.' as the decimal point)");
                break;
        }
    }

    /// <summary>The single (possibly signed) numeric literal an arithmetic expression consists of, as written, or
    /// null: the §2023:13.10.3 SR1 / §2023:7.3.11.4 GR5 re-classification probe ("if the operand consists of a single numeric
    /// literal, that operand is treated as a literal, not as an arithmetic-expression").
    /// <para>The literal is returned as written: its '+' is not dropped, so <c>CONSTANT AS +5</c> substitutes
    /// <c>+5</c> and the constant DISPLAYs '+5', as §2023:13.10.4 GR1's "as if literal-1 … were written" requires.
    /// Equal values are <see cref="CtNumber.Value"/>'s question, never the text's.</para>
    /// <para>The descent is <see cref="SoleOperand.NumericLiteral(Core.ArithmeticExpressionContext?)"/>, not a local copy. It applies
    /// §2023:8.3.3.3.2 SR2's contiguity test, so exactly one adjacent sign is part of the literal
    /// and everything else (<c>- -5</c>, which does not consist of a single literal) is an arithmetic-expression operand
    /// and is therefore §2023:7.3.6.3 GR3-truncated.</para></summary>
    private static string? SoleNumericLiteral(Core.ArithmeticExpressionContext expr) => SoleOperand.NumericLiteral(expr);

    // ══ Directive-context operand dispatch (§2023:7.3.3 SR10 master constraint) ═══════════════════════════════════════

    /// <summary>Evaluate one compile-time operand (a <c>&gt;&gt;DEFINE</c> value / <c>&gt;&gt;EVALUATE</c> subject /
    /// <c>&gt;&gt;WHEN</c> object) to a category-tagged <see cref="CtValue"/> (ISO §2023:7.3). Enforces the §2023:7.3.3 SR10
    /// master constraint (no floating-point literal, no figurative constant, no concatenation expression in a
    /// compiler directive) which is why a directive numeric operand is not the same as a CONSTANT data-entry
    /// operand (§2023:13.10.3 admits a floating-point literal; a directive does not). <see langword="null"/> (already
    /// reported) on any violation.</summary>
    public CtValue? EvaluateOperand(Core.CompileTimeOperandContext op, string where)
    {
        if (op.booleanExpression() is { } be)
            return FoldBoolean(be, where) is not { } b ? null
                : b.Value is { } known ? CtValue.Boolean(known) : CtValue.Unread(CtCategory.Boolean);
        if (op.arithmeticExpression() is { } ae)
        {
            // A bare (unqualified, unsubscripted) NAME substitutes its stored value: of ANY category (numeric /
            // alphanumeric / national / boolean; §2023:7.3.11.4 GR6-GR8). Only a genuine arithmetic expression (or a
            // numeric literal) runs through the §2023:7.3.6 numeric core.
            if (SoleOperand.DataRef(ae) is { } dref && dref.dataReferenceSuffix().Length == 0 && dref.cobolWord() is { } w)
            {
                if (ReadsNoNames) return CtValue.Unread(CtCategory.Unread);
                if (_resolveName(w) is { } cv) return cv;
                if (IsRefusedName(w)) return null;   // its DEFINE was reported
                ReportDirective(where, $"'{WrittenSource.Of(w)}' is not a previously-defined compilation variable (ISO §2023:7.3.11.4 GR1)", w.GetText());
                return null;
            }
            // §2023:8.8.2: "a boolean expression enclosed in parentheses" is a boolean expression, and the name of a boolean variable
            // stands where its literal may (§2023:7.3.11.4 GR1), so `(BV)` is `(B"1")`: the value of an expression, no literal of its own.
            // A numeric name in parentheses is an arithmetic expression, and one of another category is no expression.
            if (SoleOperand.DataRef(SoleOperand.Unparenthesized(ae)) is { } enclosed && enclosed.dataReferenceSuffix().Length == 0
                && enclosed.cobolWord() is { } inner)
            {
                if (ReadsNoNames) return CtValue.Unread(CtCategory.Unread);
                if (_resolveName(inner) is { Category: CtCategory.Boolean, Bits: { } bits }) return CtValue.Boolean(bits);
            }
            return EvaluateDirectiveArithmetic(ae, where) is not { } n ? null
                : n.IsUnread ? CtValue.Unread(CtCategory.Numeric) : CtValue.Numeric(n.Value, n.Literal);
        }
        if (op.nonNumericLiteral() is { } nn)
            return NonNumericOperand(nn, where);
        ReportDirective(where, "an empty compile-time operand");
        return null;
    }

    /// <summary>A directive arithmetic operand: the §2023:7.3.3 SR10 float/figurative bar applied BEFORE the shared
    /// §2023:7.3.6 arithmetic core (which stays consumer-agnostic, the CONSTANT binder keeps float acceptance).</summary>
    private CtNumber? EvaluateDirectiveArithmetic(Core.ArithmeticExpressionContext expr, string where)
    {
        if (ContainsToken(expr, Core.FLOATLIT) || ContainsToken(expr, Core.COMMA_FLOATLIT))
        { ReportDirective(where, "a floating-point numeric literal shall not appear in a compiler directive (ISO " + _edition.CiteFrom2002("§2002:7.2.2 SR10", "§2023:7.3.3 SR10", y2014: "§2014:7.3.2 SR10") + ")"); return null; }
        if (ContainsToken(expr, Core.ZERO_ARITH))
        { ReportDirective(where, "a figurative constant shall not appear in a compiler directive (ISO " + _edition.CiteFrom2002("§2002:7.2.2 SR10", "§2023:7.3.3 SR10", y2014: "§2014:7.3.2 SR10") + ")"); return null; }
        return EvaluateArithmeticOperand(expr, where);
    }

    private CtValue? NonNumericOperand(Core.NonNumericLiteralContext nn, string where)
    {
        if (nn.concatenationExpression() is not null)
        { ReportDirective(where, "a concatenation expression shall not appear in a compiler directive (ISO " + _edition.CiteFrom2002("§2002:7.2.2 SR10", "§2023:7.3.3 SR10", y2014: "§2014:7.3.2 SR10") + ")"); return null; }
        if (nn.figurativeConstant() is not null)
        { ReportDirective(where, "a figurative constant shall not appear in a compiler directive (ISO " + _edition.CiteFrom2002("§2002:7.2.2 SR10", "§2023:7.3.3 SR10", y2014: "§2014:7.3.2 SR10") + ")"); return null; }
        // Each keeps the literal as written (CtValue.WrittenLiteral): a constant entry FROM the variable asks its form.
        if (QuotedLiteral.In(nn) is { } literal)
            return (literal.Class switch
            {
                LiteralClass.National => CtValue.National(literal.Value),
                LiteralClass.Boolean => CtValue.Boolean(BitString.Of(literal.Value)),
                _ => CtValue.Alphanumeric(literal.Value),   // X"…" too: the alphanumeric literal's hexadecimal format
            }) with { WrittenLiteral = literal.Written };
        ReportDirective(where, $"'{WrittenSource.Of(nn)}' is not a supported compile-time literal operand");
        return null;
    }

    // ══ Boolean fold (§2023:7.3.7 → §2023:8.8.2) via the one shared BooleanExpressionResolver ═════════════════════════════

    /// <summary>Evaluate one compile-time boolean operand (ISO §2023:7.3.7 → §2023:8.8.2) to its bit string via the one
    /// shared <see cref="BooleanExpressionResolver"/>: the same precedence/grouping the runtime binder uses,
    /// including the context-inherited rule-7b shift precedence a context-free grammar cannot express. Compile-time
    /// operands are boolean literals (§2023:7.3.7.2 SR1) and previously-defined boolean compilation-variable
    /// substitutions; §2023:7.3.3 SR10 bars the figurative constants (<c>ZERO</c> / <c>ALL "literal"</c>) that the
    /// runtime §2023:8.8.2 admits. <see langword="null"/> (already reported) on any violation, propagated through the
    /// fold so an errored sub-expression never yields a value.</summary>
    private Bits? FoldBoolean(Core.BooleanExpressionContext expr, string where) =>
        // §2023:8.8.2 Table 4's (B-NOT, B-NOT) cell: the boolean twin of the arithmetic screen above, from the same
        // shared rule so the two tables are enforced by one mechanism.
        FormationViolation(expr, where) ? null
        : BooleanExpressionResolver.Resolve<Bits?>(
            expr,
            leaf: vo => BooleanLeaf(vo, where),
            not: b => b is { Value: { } bits } ? Bits.Of(bits.Not()) : b,
            binary: (l, op, r) => l is not { } left || r is not { } right ? null
                : left.Value is { } a && right.Value is { } b ? Bits.Of(BitString.Combine(a, op, b))
                : new Bits(null, Math.Max(left.LeastLength, right.LeastLength)),   // the shorter operand is extended (§2023:8.8.2)
            shift: (b, suf) => BooleanShift(b, suf, where));

    /// <summary>Resolve a boolean-expression leaf operand (§2023:8.8.2 operand list) to its bit string. §2023:7.3.7.2 SR1
    /// admits only a boolean literal (or a substituted previously-defined boolean compilation variable); §2023:7.3.3
    /// SR10 bars a figurative constant / concatenation; a non-boolean literal is not a boolean operand.</summary>
    private Bits? BooleanLeaf(Core.ValueOperandContext vo, string where)
    {
        if (vo.nonNumericLiteral() is { } nn)
        {
            if (QuotedLiteral.In(nn) is { Class: LiteralClass.Boolean } bl) return Bits.Of(BitString.Of(bl.Value));
            if (nn.concatenationExpression() is not null)
            { ReportDirective(where, "a concatenation expression shall not appear in a compiler directive (ISO " + _edition.CiteFrom2002("§2002:7.2.2 SR10", "§2023:7.3.3 SR10", y2014: "§2014:7.3.2 SR10") + ")"); return null; }
            if (nn.figurativeConstant() is not null)
            { ReportDirective(where, "a figurative constant shall not appear in a compile-time boolean expression (ISO " + _edition.CiteFrom2002("§2002:7.2.2 SR10", "§2023:7.3.3 SR10", y2014: "§2014:7.3.2 SR10") + " / " + _edition.CiteFrom2002("§2002:7.2.6.1 SR1", "§2023:7.3.7.2 SR1", y2014: "§2014:7.3.6.1 SR1") + " — boolean literals only)"); return null; }
            ReportDirective(where, $"'{WrittenSource.Of(nn)}' is not a boolean operand — a compile-time boolean expression admits boolean literals only (ISO " + _edition.CiteFrom2002("§2002:7.2.6.1 SR1", "§2023:7.3.7.2 SR1", y2014: "§2014:7.3.6.1 SR1") + " / " + _edition.CiteFrom2002("§2002:8.8.2", "§2023:8.8.2", y2014: "§2014:8.8.2") + ")");
            return null;
        }
        // A bare data-name substitutes a previously-defined BOOLEAN compilation variable (§2023:7.3.7, its value is a
        // boolean literal). Any other arithmetic operand is not a boolean operand.
        if (vo.arithmeticExpression() is { } expr && SoleOperand.DataRef(expr) is { } dref
            && dref.dataReferenceSuffix().Length == 0 && dref.cobolWord() is { } w)
        {
            if (ReadsNoNames) return new Bits(null, LeastLength: 1);
            if (_resolveName(w) is { Category: CtCategory.Boolean, Bits: { } b }) return Bits.Of(b);
            if (IsRefusedName(w)) return null;   // its DEFINE was reported
            ReportDirective(where, $"'{WrittenSource.Of(w)}' is not a previously-defined boolean compilation variable (ISO " + _edition.CiteFrom2002("§2002:7.2.6.1 SR1", "§2023:7.3.7.2 SR1", y2014: "§2014:7.3.6.1 SR1") + ")");
            return null;
        }
        ReportDirective(where, $"'{WrittenSource.Of(vo)}' is not a valid compile-time boolean operand (ISO " + _edition.CiteFrom2002("§2002:7.2.6.1 SR1", "§2023:7.3.7.2 SR1", y2014: "§2014:7.3.6.1 SR1") + " / " + _edition.CiteFrom2002("§2002:8.8.2", "§2023:8.8.2", y2014: "§2014:8.8.2") + ")");
        return null;
    }

    /// <summary>Apply one boolean shift suffix (<c>(B-SHIFT-L|R|LC|RC) integer</c>, §2023:8.8.2 GR8). The second
    /// operand is an INTEGER operand (rule 5). Its shape, a single identifier or literal (Table 4), was already
    /// screened by <see cref="FormationViolation"/> through the shared <see cref="ArithmeticFormationRules"/>, so it
    /// is one literal or one compilation-variable name here. Either way the operand the rule sees
    /// is a literal (a name is used "where a literal of the category associated with the name is permitted",
    /// §2023:7.3.11.4 GR1, and stands for its value), and §2023:5.5 SR2a requires an INTEGER literal:
    /// a form test (<see cref="WiseOwl.Cobol.Frontend.Common.NumericLiteral.IsIntegerLiteralForm"/>), so <c>1.0</c> is refused
    /// though its value is integral, and a name holding 1.5 is refused rather than truncated. A negative count is
    /// rejected (the spec defines only counts ≥ 1). Result length = the first operand's length.</summary>
    private Bits? BooleanShift(Bits? shifted, Core.BooleanShiftSuffixContext suf, string where)
    {
        if (shifted is not { } first) return null;   // already reported
        bool circular = suf.B_SHIFT_LC() is not null || suf.B_SHIFT_RC() is not null;
        bool left = suf.B_SHIFT_L() is not null || suf.B_SHIFT_LC() is not null;
        if (ShiftCount(suf.arithmeticExpression(), where) is not { } count) return null;
        if (!count.IsInteger)
        {
            ReportDirective(where, $"the second operand of a boolean shift shall be an integer operand (ISO §2023:8.8.2 "
                + $"rule 5) — '{count.Literal}' is not an integer literal: \"An integer literal is a fixed-point numeric "
                + "literal that contains no decimal point\" (ISO " + _edition.CiteFrom2002("§2002:8.3.1.2.2.1", "§2023:8.3.3.3.2", y2014: "§2014:8.3.1.2.2.1") + "; §2023:5.5 SR2a)");
            return null;
        }
        if (!count.IsUnread && count.Value.Sig < 0)
        { ReportDirective(where, "a boolean shift count shall not be negative (ISO §2023:8.8.2 rule 8)"); return null; }
        if (count.IsUnread || first.Value is not { } operand) return new Bits(null, first.LeastLength);   // as long as its first operand
        // Reduce the count to a small equivalent BEFORE the (long) cast so an astronomically large literal count
        // cannot overflow the cast: a logical shift by ≥ the length is all boolean zeros (cap at the length), and a
        // circular shift is periodic in the length (mod). A zero-length operand shifts to itself. The count is an
        // integer of at most the edition's literal capacity (31 digits, 38 in a compatibility mode, the boundary above enforced it), so it
        // fits an Int128.
        int n = operand.Length;
        Int128 c = CtNumeric.ToInt128(count.Value);
        long k = n == 0 ? 0
               : circular ? (long)(c % n)
               : c > n ? n : (long)c;
        return Bits.Of(operand.Shift(k, circular, left));
    }

    /// <summary>The literal a well-formed shift count stands for: a numeric literal as written, or the value of a
    /// previously-defined NUMERIC compilation variable (§2023:7.3.11.4 GR1, the name stands for its literal, whose
    /// text <see cref="CtValue.Text"/> keeps; an expression-valued variable's text is its §2023:7.3.6.3 GR3 integer), its
    /// <see cref="CtNumber.IsInteger"/> the one integer-literal form test over that text. <see langword="null"/>
    /// (reported) otherwise: a name is never GR3-truncated here, so a variable holding 1.5 is refused rather than
    /// shifting by 1.</summary>
    private CtNumber? ShiftCount(Core.ArithmeticExpressionContext count, string where)
    {
        if (SoleOperand.DataRef(count) is not { } dref) return EvaluateDirectiveArithmetic(count, where);
        if (dref.dataReferenceSuffix().Length == 0 && dref.cobolWord() is { } w)
        {
            if (ReadsNoNames) return new CtNumber(default, w.GetText(), IsInteger: true) { IsUnread = true };
            if (_resolveName(w) is { Category: CtCategory.Numeric } cv)
                return new CtNumber(cv.Number, cv.Text,
                    IsInteger: WiseOwl.Cobol.Frontend.Common.NumericLiteral.IsIntegerLiteralForm(cv.Text));
            if (IsRefusedName(w)) return null;   // its DEFINE was reported
        }
        ReportDirective(where, $"'{WrittenSource.Of(dref)}' — the second operand of a boolean shift shall be an integer "
            + "operand (ISO §2023:8.8.2 SR5): an integer literal or a previously-defined numeric compilation variable "
            + "holding one (§2023:7.3.11.4 GR1)");
        return null;
    }

    // ══ Constant-conditional-expression (§2023:7.3.8) over the ANTLR tree ═════════════════════════════════════════════

    /// <summary>Evaluate a constant-conditional-expression (ISO §2023:7.3.8): true/false, or <see langword="null"/>
    /// when a formation rule is violated (already reported). Per §2023:8.8.4.13 the VALUE may short-circuit, but a
    /// formation error is reportable regardless of branch, so every AND/XOR/OR operand is evaluated; the frontend
    /// treats a null result as false for line selection.</summary>
    public bool? EvaluateCce(Core.ConstantConditionalExpressionContext cce, string where) => EvalCceOr(cce.cceOr(), where);

    private bool? EvalCceOr(Core.CceOrContext o, string where)
    {
        bool result = false, ok = true;
        foreach (var x in o.cceXor())
        {
            var v = EvalCceXor(x, where);
            if (v is null) ok = false; else result |= v.Value;
        }
        return ok ? result : (bool?)null;
    }

    /// <summary>The exclusive-or tier (§2023:8.8.4.9, "true if one but not both of the included conditions is true";
    /// precedence between AND and OR, §2023:8.8.4.11.3). Both operands are always evaluated, as for AND and OR, and XOR
    /// has no short circuit to take in any case. Its 2023 introduction gate is the conditional-compilation stage's
    /// (<see cref="LogicalOperatorGate"/>), asked of the whole fragment before it is evaluated.</summary>
    private bool? EvalCceXor(Core.CceXorContext x, string where)
    {
        bool result = false, ok = true;
        foreach (var a in x.cceAnd())
        {
            var v = EvalCceAnd(a, where);
            if (v is null) ok = false; else result ^= v.Value;
        }
        return ok ? result : (bool?)null;
    }

    private bool? EvalCceAnd(Core.CceAndContext a, string where)
    {
        bool result = true, ok = true;
        foreach (var n in a.cceNot())
        {
            var v = EvalCceNot(n, where);
            if (v is null) ok = false; else result &= v.Value;
        }
        return ok ? result : (bool?)null;
    }

    /// <summary>§2023:8.8.4.10's negation: one not at most (Table 5: 'NOT NOT' is not permissible; the grammar's
    /// <c>NOT? ccePrimary</c> makes a second one a malformed fragment).</summary>
    private bool? EvalCceNot(Core.CceNotContext n, string where) =>
        EvalCcePrimary(n.ccePrimary(), where) is { } v ? (n.NOT() is not null ? !v : v) : (bool?)null;

    private bool? EvalCcePrimary(Core.CcePrimaryContext p, string where)
    {
        if (p.constantConditionalExpression() is { } inner) return EvaluateCce(inner, where);   // ( … )
        if (p.definedCondition() is { } d) return EvalDefined(d, where);
        return EvalRelationOrBoolean(p.cceRelationOrBoolean(), where);
    }

    /// <summary>A defined-condition (§2023:7.3.8.4.4): <c>name IS [NOT] DEFINED</c>, true iff the compilation variable
    /// is currently defined (a name in scope resolves to a non-null value), negated by NOT.</summary>
    private bool EvalDefined(Core.DefinedConditionContext d, string where)
    {
        string name = d.cobolWord().GetText();
        // §2023:7.3.8.4.3 SR1: "Compilation-variable-name-1 shall not be the same as a compiler-directive
        // word": the same screen as the DEFINE's own name slot, asked of the one §2023:8.12 representation.
        if (WiseOwl.Cobol.Frontend.Common.CompilerDirectiveWords.IsReserved(name, _edition.Year))
        {
            _diag.Report(CtDiagCode.DirectiveWordAsName, $"{where}: '{name}' is a compiler-directive word ("
                + $"{EditionInfo.Designated(WiseOwl.Cobol.Frontend.Common.CompilerDirectiveWords.TableCitation(_edition.Year))}) and shall not be used as a "
                + "compilation-variable-name in a defined condition ("
                + $"{EditionInfo.Designated(WiseOwl.Cobol.Frontend.Common.CompilerDirectiveWords.Citation(_edition.Year, WiseOwl.Cobol.Frontend.Common.CompilerDirectiveWords.Site.DefinedCondition))})");
            return false;
        }
        bool defined = _resolveName(d.cobolWord()) is not null;
        return d.NOT() is not null ? !defined : defined;
    }

    private bool? EvalRelationOrBoolean(Core.CceRelationOrBooleanContext r, string where)
    {
        // The bare simple-boolean-condition alt (§2023:8.8.4.3): a genuine boolean expression used as a condition.
        if (r.booleanExpression() is { } be) return SimpleBoolean(FoldBoolean(be, where), where);
        var operands = r.compileTimeOperand();
        var left = EvaluateOperand(operands[0], where);
        if (r.comparisonOperator() is not { } opCtx)
        {
            // A bare operand as a cce primary, only a BOOLEAN operand (a length-1 boolean literal) is a valid
            // simple boolean condition (§2023:8.8.4.3); any other bare operand is not a condition.
            if (left is null) return null;
            if (left.Category == CtCategory.Unread) return null;
            if (left.Category == CtCategory.Boolean) return SimpleBoolean(left.Bits is { } b ? Bits.Of(b) : new Bits(null, LeastLength: 1), where);
            ReportDirective(where, $"'{WrittenSource.Of(operands[0])}' is not a valid constant-conditional-expression (ISO " + _edition.CiteFrom2002("§2002:7.2.7", "§2023:7.3.8", y2014: "§2014:7.3.7") + $")");
            return null;
        }
        var right = operands.Length > 1 ? EvaluateOperand(operands[1], where) : null;
        if (left is null || right is null) return null;
        return CceRelation(left, right, opCtx, where);
    }

    /// <summary>A simple boolean condition (§2023:8.8.4.3): SR1 (the value shall be of length 1; GR1) true iff the
    /// bit is 1.</summary>
    private bool? SimpleBoolean(Bits? bits, string where)
    {
        if (bits is not { } condition) return null;
        if (condition.LeastLength != 1)
        {
            ReportDirective(where, "a simple boolean condition shall reference a boolean value of length 1 (ISO "
                + _edition.CiteFrom2002("§2002:8.8.4.1.2.2 SR1", "§2023:8.8.4.3.3 SR1", y2014: "§2014:8.8.4.1.2.2 SR1") + ")");
            return null;
        }
        return condition.Value?.IsTrue;
    }

    /// <summary>A constant-conditional relation (§2023:7.3.8.2 SR1a / §2023:7.3.8.3 GR2): SR1a.1 both operands same category;
    /// SR1a.2 non-numeric operands admit only equal/unequal; numeric compared by value; non-numeric compared by
    /// binary character/bit value, length-sensitive (unequal length ⇒ unequal, no collating). The relation-level
    /// <c>NOT</c> is part of the relational operator (§2023:8.8.4.2.2), so <see cref="RelationalOperators.Of"/>, the one fold of
    /// a written relational operator, folds it.</summary>
    private bool? CceRelation(CtValue left, CtValue right, Core.ComparisonOperatorContext opCtx, string where)
    {
        if (left.IsOfAnotherCategoryThan(right))
        {
            ReportDirective(where, $"the operands of a constant-conditional relation shall be of the same category ('{left.Category}' vs '{right.Category}', ISO "
                + _edition.CiteFrom2002("§2002:7.2.7.1 SR1a.1", "§2023:7.3.8.2 SR1a.1", y2014: "§2014:7.3.7.1 SR1a.1") + ")");
            return null;
        }
        RelationalOperator op = RelationalOperators.Of(opCtx);
        if ((left.IsNonNumeric || right.IsNonNumeric) && op is not (RelationalOperator.Equal or RelationalOperator.NotEqual))
        { ReportDirective(where, "a non-numeric constant-conditional relation admits only IS EQUAL / IS NOT EQUAL (ISO " + _edition.CiteFrom2002("§2002:7.2.7.1 SR1a.2", "§2023:7.3.8.2 SR1a.2", y2014: "§2014:7.3.7.1 SR1a.2") + ")"); return null; }
        if (!left.HasValue || !right.HasValue) return null;
        if (left.Category == CtCategory.Numeric)
        {
            int cmp = CobolDec.Compare(left.Number, right.Number);
            return op switch
            {
                RelationalOperator.Equal => cmp == 0,
                RelationalOperator.NotEqual => cmp != 0,
                RelationalOperator.Less => cmp < 0,
                RelationalOperator.Greater => cmp > 0,
                RelationalOperator.LessOrEqual => cmp <= 0,
                RelationalOperator.GreaterOrEqual => cmp >= 0,
                _ => throw new ArgumentOutOfRangeException(nameof(opCtx), op, "not a relational operator"),
            };
        }
        // §2023:7.3.8.3 GR2: alphanumeric and national operands compare by binary value and are length-sensitive
        // (§2023:8.8.4.2.8); boolean operands right-zero-extend the shorter one (GR2's length-sensitivity is for
        // operands "not numeric or boolean").
        bool eq = left.RelationalEquals(right);
        return op == RelationalOperator.Equal ? eq : !eq;
    }

    // ── shared small helpers ─────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Report a compiler-directive expression formation violation through the code-preserving sink (the
    /// frontend routes <see cref="CtDiagCode.DirectiveRule"/> to COBOL1619).</summary>
    private void ReportDirective(string where, string message, string about = "") =>
        _diag.Report(CtDiagCode.DirectiveRule, $"{where}: {message}", about);

    /// <summary>The frontend's invocation of the shared expression-formation rule (ISO §2023:8.8.1.2 Table 3 /
    /// §2023:8.8.2 Table 4): <see cref="ArithmeticFormationRules"/>, the same rule the compiler's
    /// <c>ExpressionFormationPass</c> applies to a whole parse tree. Routed to
    /// <see cref="CtDiagCode.ArithmeticRule"/>, the kind this consumer already owns for §2023:7.3.6 formation
    /// violations. Returns true when at least one violation was reported, so the caller returns its
    /// "null means already reported" result rather than evaluating a shape the standard does not admit.</summary>
    private bool FormationViolation(IParseTree expr, string where)
    {
        bool any = false;
        ArithmeticFormationRules.Check(expr, (_, message) =>
        {
            any = true;
            _diag.Report(CtDiagCode.ArithmeticRule, $"{where}: {message}");
        }, _edition);
        return any;
    }

    /// <summary>True for a name that resolves to nothing because its own definition was refused and reported
    /// (<c>isRefusedName</c> of the constructor). Asked at every site that would otherwise report an undefined or
    /// wrong-category name, so the cascade is cut at the one place a name is read.</summary>
    private bool IsRefusedName(Core.CobolWordContext name) => _isRefusedName?.Invoke(name.GetText()) == true && _resolveName(name) is null;

    /// <summary>True when the subtree contains a terminal of the given token <paramref name="type"/>: the §2023:7.3.3
    /// SR10 float/figurative scan over a directive arithmetic operand.</summary>
    private static bool ContainsToken(IParseTree t, int type)
    {
        if (t is ITerminalNode term) return term.Symbol.Type == type;
        for (int i = 0; i < t.ChildCount; i++) if (ContainsToken(t.GetChild(i), type)) return true;
        return false;
    }
}
