// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>What the form of an arithmetic expression proves of its value: that it is always an integer, in which form a generator can compute it
/// without fraction digits, and the exact value of an expression of literals.</summary>
internal static class IntegralExpression
{
    /// <summary>⛔ THE ONE RULE OF AN INTEGER POWER: an integer base (the caller has shown it) to an exponent that
    /// cannot be negative is an integer, and the literal 1 to any integer exponent is 1. <paramref name="exponentIntegral"/> says whether the
    /// caller has shown the exponent an integer term. <c>1 ** M</c> over a signed M is admitted; <c>N ** M</c> is not (M = −1 gives 1/N).</summary>
    internal static bool IsIntegerPower(BoundExpr @base, BoundExpr exponent, bool exponentIntegral) =>
        IsNonNegativeIntegerExponent(exponent) || (IsLiteralOne(@base) && exponentIntegral);

    /// <summary>Is the expression the literal 1 (a fold whose exact value is 1)?</summary>
    private static bool IsLiteralOne(BoundExpr e) => ExactValue(e) is { IsInteger: true } v && v.Numerator.IsOne && QuotientsAreExact(e);

    /// <summary>Is the exponent a non-negative integer for every valuation: a literal fold that is a non-negative integer the arithmetic
    /// keeps exactly, or an unsigned integer data item under an even number of negations (<c>- (- U)</c> is U)?</summary>
    private static bool IsNonNegativeIntegerExponent(BoundExpr exponent) => exponent switch
    {
        _ when ExactValue(exponent) is { } v => v is { IsInteger: true, Sign: >= 0 } && QuotientsAreExact(exponent),
        BoundNegate { Operand: BoundNegate { Operand: var inner } } => IsNonNegativeIntegerExponent(inner),
        BoundNumRef { Place.DescribedItem: { IsGroup: false, Pic: { Category: PicCategory.Numeric, Signed: false } p } } => !IntegerArgumentRules.AdmitsNonIntegralValue(p),
        _ => false,
    };

    /// <summary>Is <paramref name="e"/> an INTEGER TERM — an integer for EVERY valuation of the items it references, by its structure?
    /// True for a literal fold with an integral value the arithmetic keeps exactly, an item whose description admits only integers, an
    /// integer-type function-identifier, a counter register, an index-name, a report VARYING counter and the run-time extent of an
    /// OCCURS DEPENDING table (each a scale-0 integer by its definition), and +, −, ×, unary − over such terms and such a term to a
    /// non-negative integer power (<see cref="IsNonNegativeIntegerExponent"/>). A quotient over an item, a numeric function and every
    /// other shape answer false. The type 6 classifier reads it only for a product or power whose expansion passes
    /// <see cref="Polynomial.MaxMonomials"/> (the node is then an integer atom when this answers true).
    /// <para>It is also what <see cref="IntegralForm"/> reads to know a form is already at scale 0. Whether an expression is an integer
    /// ARGUMENT is <see cref="TypeSixClassifier.IsAlwaysIntegral"/>'s question, for the screen and for the result-type rows alike.</para>
    /// <para>A COUNTER REGISTER is an unsigned integer data item (§2023:8.4.3.14.4 GR1, §2023:8.4.3.15.4 GR1), so it answers true as
    /// <c>OperandClass.IsIntegerOperand</c> does.</para></summary>
    internal static bool ProvablyIntegral(BoundExpr e) => e switch
    {
        // ⛔ AN INTEGRAL FOLD IS PROOF ONLY WHEN THE ARITHMETIC REPRODUCES IT. The fold is the ALGEBRAIC value, and the
        // arithmetic of a statement stores every quotient at a finite number of digits: `1 / 3 * 3` is exactly 1 and the compiler
        // stores 0.9999, so an argument proved integral by the fold alone was rewritten to the literal 1 (`IntegralForm`) and
        // `FUNCTION ABS (1 / 3 * 3)` returned 1 where `COMPUTE X = 1 / 3 * 3` stores 0.9999. A quotient whose exact value has a
        // non-terminating decimal expansion, or a terminating one longer than the fraction digits the arithmetic keeps
        // (`1 / 1048576 * 1048576`), therefore voids the proof (§2023:15.3 AR6) asks for an expression that "will always result in
        // an integer value", and that value is the one the arithmetic produces); the argument stays a Numeric one and the type 6 screen does not prove it (it is undecided: its exact value is 1, so it is checked at run time).
        _ when ExactValue(e) is { } v => v.IsInteger && QuotientsAreExact(e),
        // Category NUMERIC only: any other operand an extension admits (a de-edited numeric-edited item, say) is
        // not provably integral.
        BoundNumRef { Place.DescribedItem: { IsGroup: false, Pic: { Category: PicCategory.Numeric } p } }
            => !IntegerArgumentRules.AdmitsNonIntegralValue(p),
        BoundBinary { Op: '+' or '-' or '*' } b => ProvablyIntegral(b.Left) && ProvablyIntegral(b.Right),
        BoundNegate n => ProvablyIntegral(n.Operand),
        // An INTEGER-TYPE function-identifier is an integer for every reference (§2023:15.2 type 5 - its value is an integer by the
        // function's TYPE, never by this reference's value), so a sum, product or negation over one is always integral. The
        // ARGUMENTS beneath the call are the call's business, not terms of this sum.
        BoundIntrinsicCall { ResultType: IntrinsicType.Integer } => true,
        BoundIntrinsicCall => false,
        BoundLinageCounterRef or BoundReportCounterRef => AlgebraicRanges.IsCounterRegister(e),
        // An index-name's value is an occurrence number (§2023:13.18.38), a report VARYING counter and an OCCURS DEPENDING extent are
        // scale-0 integers by construction (their node docs).
        BoundIndexRef or BoundVaryingCounterRef or BoundOdoExtent or BoundPositionRead => true,
        BoundPower pw => ProvablyIntegral(pw.Base) && IsIntegerPower(pw.Base, pw.Exp, ProvablyIntegral(pw.Exp)),
        BoundUdfEvaluatedExpr udf => ProvablyIntegral(udf.Inner),
        BoundHeldValue held => ProvablyIntegral(held.Source),
        // ⛔ NOT PROVEN: a literal the fold cannot read, an item that is no numeric item, a quotient (the fold took the
        // literal ones), an operand already refused, and any node kind added later.
        BoundNumLiteral or BoundNumRef or BoundBinary or BoundExprError => false,
        _ => false,
    };

    /// <summary>⛔ THE SCALE-0 FORM OF AN ARGUMENT THAT <see cref="ProvablyIntegral"/> PROVED INTEGRAL.
    /// An integer function "has an operational sign and no digits to the right of the decimal point" (§2023:15.2 GR5), and ABS, MAX, MIN,
    /// RANGE and SUM return their argument's value at the argument's own scale, so an argument integral by VALUE but written with
    /// fraction digits (<c>I2 + 1.0</c>, <c>1.5 + 0.5</c>, <c>4 / 2</c>) would return <c>4.0</c> from a function whose type says it has
    /// none: <c>MOVE FUNCTION ABS(I2 + 1.0) TO A10</c> stored <c>4.0</c>. The rewrite replaces every integral-valued subtree WRITTEN with
    /// fraction digits (a literal of fraction or floating-point form, a quotient) by the integer literal of its exact value (the folds
    /// <see cref="ExactValue"/> makes, the very folds the proof read) and walks the remaining +, −, ×, unary − and ** spine, so the value is
    /// the same and every carrier it reaches is at scale 0. Everything else (an integer-form literal or constant, an item, a register, an
    /// integer function) is returned as the instance it was. Null when the value is an integer wider than the scaled carrier
    /// (<see cref="PicInfo.ScaledCarrierDigits"/>): the argument cannot be given a scale-0 literal, so it is not an Integer argument.</summary>
    internal static BoundExpr? IntegralForm(BoundExpr e, ArithmeticMode arithmetic)
    {
        if (LiteralScaleZeroForm(e) is not { } form) return null;
        // ⛔ AN ARGUMENT THE TYPE 6 CLASSIFIER ADMITS BY A LITERAL FACTOR OR A QUOTIENT BY A LITERAL is an
        // integer by VALUE but is computed at a scale above 0 (`S * 10` at S's scale, `WN / 2 * 2` at the quotient's): its scale-0 form is
        // FUNCTION INTEGER-PART of it, the integer function whose value is the integer part (§2023:15.49.1). ⛔ THE WRAP IS A NO-OP ON
        // EVERY ARGUMENT IT IS GIVEN: IntegerRowArguments wraps only an argument IsAlwaysIntegral admitted under the
        // arithmetic in force, and that admission requires every intermediate to be exact in that arithmetic (the guard digits of a nested
        // quotient, and the significant digits of a standard intermediate), so the value INTEGER-PART receives is the exact integer and
        // it returns it unchanged; it changes only the scale the value is carried at. A form ProvablyIntegral reads is at scale 0 already.
        if (ProvablyIntegral(form)) return form;
        return new BoundIntrinsicCall(IntrinsicCatalog.Of(IntrinsicFunction.IntegerPart), [new BoundComputedOperand(form)], PicCategory.Numeric) { Arithmetic = arithmetic };
    }

    /// <summary>The literal half of <see cref="IntegralForm"/>: every integral-valued subtree written with fraction digits replaced by the
    /// integer literal of its exact value, walking the +, −, ×, unary − and ** spine; null when such a value is wider than the carrier.</summary>
    private static BoundExpr? LiteralScaleZeroForm(BoundExpr e)
    {
        // ⛔ A SUBTREE THAT NEEDS NO REWRITE IS RETURNED AS THE INSTANCE IT WAS: the binder's evaluation-order analysis
        // (OperandOrder, §2023:8.4.3.2.4 GR2) holds an argument by reference, and a rebuilt-but-equal node made it lose
        // the frozen value of `FUNCTION SUM(WS-B * WS-B, FUNCTION RVBMP(WS-B))` (pb3974_expression_subject_frozen_past_carrier);
        // an integer constant such as `10 ** 40` is no business of this rewrite either.
        if (!WrittenWithFraction(e)) return e;
        if (ExactValue(e) is { IsInteger: true } value)
        {
            string text = value.Numerator.ToString(System.Globalization.CultureInfo.InvariantCulture);
            return text.TrimStart('-').Length <= PicInfo.ScaledCarrierDigits ? new BoundNumLiteral(text) : null;
        }
        switch (e)
        {
            case BoundBinary b:
            {
                if (LiteralScaleZeroForm(b.Left) is not { } left || LiteralScaleZeroForm(b.Right) is not { } right) return null;
                return ReferenceEquals(left, b.Left) && ReferenceEquals(right, b.Right) ? b : b with { Left = left, Right = right };
            }
            case BoundNegate n:
            {
                if (LiteralScaleZeroForm(n.Operand) is not { } operand) return null;
                return ReferenceEquals(operand, n.Operand) ? n : n with { Operand = operand };
            }
            case BoundPower pw:
            {
                if (LiteralScaleZeroForm(pw.Base) is not { } @base || LiteralScaleZeroForm(pw.Exp) is not { } exponent) return null;
                return ReferenceEquals(@base, pw.Base) && ReferenceEquals(exponent, pw.Exp) ? pw : pw with { Base = @base, Exp = exponent };
            }
            default:
                return e;
        }
    }

    /// <summary>Does the expression carry a number written with digits to the right of the decimal point, or a quotient, anywhere in its
    /// +, −, ×, ÷, unary − and ** spine? A floating-point literal is such a number (its significand includes a decimal point, §2023:8.3.3.3.3
    /// r2). The leaves beneath an item or a call are not the spine's.</summary>
    private static bool WrittenWithFraction(BoundExpr e) => e switch
    {
        BoundNumLiteral l => l.Carrier is not null || !WiseOwl.Cobol.Frontend.Common.NumericLiteral.IsIntegerLiteralForm(l.Text),
        BoundBinary b => b.Op == '/' || WrittenWithFraction(b.Left) || WrittenWithFraction(b.Right),
        BoundNegate n => WrittenWithFraction(n.Operand),
        BoundPower pw => WrittenWithFraction(pw.Base) || WrittenWithFraction(pw.Exp),
        _ => false,
    };

    /// <summary>The EXACT algebraic value of a literal-only subtree (numeric literals under +, −, ×, ÷, unary −
    /// and an integral literal exponent of modest magnitude), or null when the subtree references anything else,
    /// divides by zero (the zero-divide screen's business) or raises to a power this fold declines.
    /// <para>⚠ DETERMINATION — the value is the ALGEBRAIC one (§2023:8.3.3.3.2 / §2023:8.3.3.3.3 GR5's literal values
    /// combined exactly), not a value rounded to an arithmetic mode's intermediate: §2023:15.3 type 6 asks whether the
    /// expression "will always result in an integer value", a property of the expression, and an exact fold is the
    /// only reading under which the screen's verdict cannot depend on the ARITHMETIC clause.</para></summary>
    internal static ExactRational? ExactValue(BoundExpr e)
    {
        switch (e)
        {
            // ⛔ A FOLDED NUMERIC FUNCTION IS NO LITERAL (kb/Work PB7653): HIGHEST-ALGEBRAIC of a PIC Z9 item folds to 99, and a numeric
            // function's value is read as no integer whatever this reference yields (§2023:8.4.3.2.3 SR11; §2002:8.4.2.2.2 SR9), so the
            // classifier takes it as the real atom it takes the unfolded call for (Build) and the verdict cannot depend on the fold.
            case BoundNumLiteral { FunctionType: IntrinsicType.Numeric }:
                return null;
            case BoundNumLiteral lit:
                return TryLiteralValue(lit.Text, out var sig, out int exp10) ? ExactRational.FromScaled(sig, exp10) : null;
            case BoundNegate n:
                return ExactValue(n.Operand) is { } v ? -v : null;
            case BoundBinary b when ExactValue(b.Left) is { } l && ExactValue(b.Right) is { } r:
                return b.Op switch
                {
                    '+' => l + r,
                    '-' => l - r,
                    '*' => l * r,
                    '/' when r.Sign != 0 => l / r,
                    _ => null,
                };
            case BoundPower pw when ExactValue(pw.Base) is { } bv && ExactValue(pw.Exp) is { IsInteger: true } ev
                && System.Numerics.BigInteger.Abs(ev.Numerator) <= MaxFoldedExponent
                && (bv.Sign != 0 || ev.Sign > 0):
                return bv.Pow((int)ev.Numerator);
            // ⛔ THE FOLD READS LITERALS ONLY: every other kind is no literal, and null is "not a constant", never a value.
            case BoundBinary or BoundPower or BoundNumRef or BoundIntrinsicCall or BoundIndexRef or BoundLinageCounterRef
                or BoundReportCounterRef or BoundVaryingCounterRef or BoundOdoExtent or BoundPositionRead or BoundExprError or BoundUdfEvaluatedExpr
                or BoundHeldValue:
            default:
                return null;
        }
    }

    /// <summary>Does every quotient (and negative-exponent power) in a literal-only subtree have a value the arithmetic STORES
    /// EXACTLY, so that it stores what <see cref="ExactValue"/> folded? ⛔ The ONE statement of what makes an exact fold
    /// trustworthy as a VALUE: <see cref="ProvablyIntegral"/> reads it, and <see cref="IntegralForm"/>,
    /// which rewrites a folded value into a literal, is reached only after that proof. False when the subtree cannot be folded.
    /// <para>A value is stored exactly when its decimal expansion TERMINATES (a denominator of 2s and 5s only) within the fraction
    /// digits the arithmetic keeps. A nested quotient is truncated at <see cref="CobolNum.NestedQuotientScale"/>
    /// <c>(receiver scale, operands' precision)</c> (numeric design D2, <c>NumericRenderer.Divide</c>), and this fold does not know the receiver
    /// (an argument has none): the scale it can rely on is the least that rule gives, <see cref="ExactFractionDigits"/>. A
    /// terminating quotient longer than that (<c>1 / 1048576 * 1048576</c>, 2 ** -20 as a quotient: 20 fraction digits) is cut and
    /// its product with the divisor is 0.99999999999999 where the fold said 1.</para></summary>
    internal static bool QuotientsAreExact(BoundExpr e) => e switch
    {
        BoundBinary { Op: '/' } b => IsKeptExactly(ExactValue(b)) && QuotientsAreExact(b.Left) && QuotientsAreExact(b.Right),
        BoundBinary b => QuotientsAreExact(b.Left) && QuotientsAreExact(b.Right),
        BoundNegate n => QuotientsAreExact(n.Operand),
        BoundPower pw => PowerIsKeptExactly(pw) && QuotientsAreExact(pw.Base) && QuotientsAreExact(pw.Exp),
        BoundNumLiteral => true,
        _ => false,
    };

    /// <summary>The fraction digits a nested quotient keeps whatever the receiver and the operands: the working scale of
    /// <see cref="CobolNum.NestedQuotientScale"/> at receiver scale 0 and operand precision 0 (the guard digits alone). ⛔ Read from
    /// the arithmetic's one home, so a change to the guard moves this fold with it.</summary>

    /// <summary>Does the arithmetic store a power as <see cref="ExactValue"/> folded it? A power to an integer exponent is NOT a nested
    /// quotient and is never cut at <see cref="ExactFractionDigits"/>: a non-negative exponent is the exact power
    /// (<c>CobolExact.Pow</c>), a negative one is the reciprocal <c>1 / (b ** |e|)</c> (<c>CobolExact.Pow</c>), ONE rounding of the exact
    /// quotient to the SDIDI's <see cref="ArithmeticModes.SdidiDigits"/> digits, so <c>2 ** -20</c> (20 fraction digits) is exact. A power that does not fold, or whose value does not terminate, is not kept exactly.</summary>
    private static bool PowerIsKeptExactly(BoundPower pw) => ExactValue(pw) is { FractionDigits: { } digits }

        && (ExactValue(pw.Exp)!.Value.Sign >= 0 || digits <= ArithmeticModes.SdidiDigits);

    /// <summary>Is the value a finite decimal of at most <see cref="ExactFractionDigits"/> fraction digits?</summary>
    private static bool IsKeptExactly(ExactRational? v) => v is { FractionDigits: { } digits } && digits <= ExactFractionDigits;

    /// <summary>The largest literal exponent <see cref="ExactValue"/> folds — a bound on the fold's work, never on
    /// what the source may say: a larger exponent is left unfolded, so a power beyond it is no literal fold.</summary>
    internal const int MaxFoldedExponent = 64;

    /// <summary>
    /// ⛔ THE ONE EXACT DECODE both literal screens read — <see cref="WiseOwl.Cobol.Frontend.Common.NumericLiteral.TryParseExact"/>,
    /// "the ONE exact parser the binder's range checks, the standard-decimal literal operand and the VALUE
    /// initializer share", which handles the FIXED-POINT form (§2023:8.3.3.3.2) and the FLOATING-POINT form
    /// (§2023:8.3.3.3.3, whose GR5 value is "the algebraic product of the value of its significand and the quantity
    /// derived by raising ten to the power of the exponent") alike. Returns the literal's value as an unscaled
    /// significand and a power of ten, or <see langword="false"/> for text that is not a numeric literal.
    /// </summary>
    /// <remarks>⚠ The DECIMAL-POINT IS COMMA radix separator (§2023:12.3.7.4 GR14a — "the character written in
    /// numeric literals to represent the decimal separator shall be the comma") is folded to '.' first: the two
    /// screens below have always treated ',' as the radix point, and §2023:8.3.3.3.2 gives a numeric literal no
    /// grouping separator at all ("digits '0' through '9', the plus sign, the minus sign, and the decimal
    /// point") and at most one decimal point (r3), so the substitution cannot change a literal's value.</remarks>
    private static bool TryLiteralValue(string text, out System.Numerics.BigInteger unscaled, out int exp10)
    {
        unscaled = 0;
        bool ok = WiseOwl.Cobol.Frontend.Common.NumericLiteral.TryParseExact(text.Replace(',', '.'), out var sig, out exp10);
        if (ok) unscaled = sig;
        return ok;
    }

    /// <summary>
    /// Is this numeric literal's VALUE not an integer? §2023:15.3 type 6 admits an integer literal (§2023:5.5 2)a) — "an
    /// integer literal, as defined in 8.3.3.3.2, Fixed-point numeric literals") or an arithmetic expression
    /// that always results in an integer value, and a literal IS an arithmetic expression (§2023:8.8.1.1), so the
    /// question the screen must ask is about the VALUE, not the written form: <c>1.0</c> and <c>1.0E2</c> pass,
    /// <c>1.5</c> and <c>2.02402299E7</c> do not.
    /// </summary>
    /// <remarks>⛔ IT DOES NOT OPEN WITH <c>if (text.Contains('E')) return false;</c> — "an E-form literal is left to
    /// the runtime" would disarm the arm for EVERY floating-point literal, and the grammar
    /// admits one directly in the argument region. <c>FUNCTION TEST-DATE-YYYYMMDD(2.02402299E7)</c> would reach the
    /// runtime's <c>TryIntegerArg</c>, be truncated to 20240229, and answer "valid date".</remarks>
    internal static bool HasNonIntegralValue(string text) =>
        TryLiteralValue(text, out var sig, out int exp10)
        && exp10 < 0
        && System.Numerics.BigInteger.Abs(sig) % System.Numerics.BigInteger.Pow(10, -exp10) != 0;

    /// <summary>The fraction digits a nested quotient keeps.</summary>
    internal static readonly int ExactFractionDigits = CobolNum.NestedQuotientScale(0, 0);
}
