// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Numerics;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>An arithmetic expression whose operands are all numeric literals and which has no exponentiation operator, as
/// <see cref="LiteralExpressionReader"/> reads it.</summary>
/// <param name="Operands">What its operands are (<see cref="LiteralOperands"/>).</param>
/// <param name="IsPositiveInteger">Whether its exact value is a positive integer; null when the reader cannot say (a division by zero, an
/// operand of extreme magnitude).</param>
/// <param name="Integer">Its exact value when that is an integer of the host's <c>long</c>, or null.</param>
/// <param name="EveryModeAgrees">Every arithmetic mode computes <paramref name="Integer"/>: each intermediate value is a decimal the
/// modes hold whole, and no operator has a floating-point operand. Otherwise the value is the run time's to compute.</param>
/// <param name="ConstantNames">The references to constant-names among its operands.</param>
internal readonly record struct LiteralExpression(LiteralOperands Operands, bool? IsPositiveInteger, long? Integer, bool EveryModeAgrees,
    IReadOnlyList<Core.DataReferenceContext> ConstantNames);

/// <summary>⛔ THE READER OF A SUBSCRIPT OR REFERENCE MODIFIER WRITTEN WITH NUMERIC LITERALS ALONE. The rules that place a bit data item
/// on a byte boundary admit in those positions "only fixed-point numeric literals or arithmetic expressions in which all operands are
/// fixed-point numeric literals and the exponentiation operator is not specified" (§2014:14.9.4.2 SR6), whatever the operators,
/// a division and a decimal literal included, and COBOL-2023 asks in four statements for a result that is a positive integer
/// (§2023:14.9.4.3 SR6). So the question is of the parse tree, and the value is computed exactly, as a quotient of integers. A constant-name
/// is a literal (§2023:13.10.4 GR1), and so is ZERO beside an operator (§2023:8.8.1.1).</summary>
internal sealed class LiteralExpressionReader(DataBinder data)
{
    /// <summary>A quotient of integers in lowest terms, the denominator positive.</summary>
    private readonly record struct Exact(BigInteger Numerator, BigInteger Denominator)
    {
        public static Exact Of(BigInteger numerator, BigInteger denominator)
        {
            var divisor = BigInteger.GreatestCommonDivisor(numerator, denominator) * denominator.Sign;
            return new(numerator / divisor, denominator / divisor);
        }

        /// <summary>True when a decimal of finite length holds the value: the denominator has no prime factor but 2 and 5.</summary>
        public bool IsFiniteDecimal
        {
            get
            {
                var rest = Denominator;
                while (rest.IsEven) rest /= 2;
                while (rest % 5 == 0) rest /= 5;
                return rest.IsOne;
            }
        }
    }

    /// <summary>The largest power of ten an operand is read at: one beyond it leaves the value unread, never the operands.</summary>
    private const int LargestExponent = 60;

    /// <summary>The largest intermediate value read, in bits: 28 decimal digits, which every arithmetic mode holds.</summary>
    private const int LargestMagnitude = 93;

    private readonly List<Core.DataReferenceContext> _constantNames = [];
    private bool _floatingPoint;
    private bool _everyModeAgrees = true;

    /// <summary><paramref name="expression"/> read as an expression of numeric literals, or null when an operand is no numeric literal or the
    /// exponentiation operator is written. Reports nothing.</summary>
    public static LiteralExpression? Read(Core.ArithmeticExpressionContext expression, DataBinder data)
    {
        var reader = new LiteralExpressionReader(data);
        if (!reader.Additive(expression.additiveExpression(), out var value)) return null;
        bool integer = value is { Denominator.IsOne: true };
        return new(reader._floatingPoint ? LiteralOperands.AnyNumeric : LiteralOperands.FixedPoint,
            value is null ? null : integer && value.Value.Numerator.Sign > 0,
            integer && value!.Value.Numerator is var n && n >= long.MinValue && n <= long.MaxValue ? (long)n : null,
            reader._everyModeAgrees, reader._constantNames);
    }

    // Each step answers whether the tree is one of literals; its value is null once a part of it cannot be read.

    private bool Additive(Core.AdditiveExpressionContext expression, out Exact? value)
    {
        var terms = expression.multiplicativeExpression();
        var operators = expression.addOp();
        if (!Multiplicative(terms[0], out value)) return false;
        for (int i = 0; i < operators.Length; i++)
        {
            if (!Multiplicative(terms[i + 1], out var right)) return false;
            var sign = operators[i].MINUS() is null ? BigInteger.One : BigInteger.MinusOne;
            value = Checked(value is { } l && right is { } r
                ? Exact.Of(l.Numerator * r.Denominator + sign * r.Numerator * l.Denominator, l.Denominator * r.Denominator) : null);
        }
        return true;
    }

    private bool Multiplicative(Core.MultiplicativeExpressionContext expression, out Exact? value)
    {
        var factors = expression.powerExpression();
        var operators = expression.mulOp();
        if (!Power(factors[0], out value)) return false;
        for (int i = 0; i < operators.Length; i++)
        {
            if (!Power(factors[i + 1], out var right)) return false;
            value = Checked(value is not { } l || right is not { } r ? null
                : operators[i].SLASH() is null ? Exact.Of(l.Numerator * r.Numerator, l.Denominator * r.Denominator)
                : r.Numerator.IsZero ? null
                : Exact.Of(l.Numerator * r.Denominator, l.Denominator * r.Numerator));
        }
        return true;
    }

    private bool Power(Core.PowerExpressionContext expression, out Exact? value)
    {
        value = null;
        return expression.POWER().Length == 0 && Unary(expression.unaryExpression(0), out value);
    }

    private bool Unary(Core.UnaryExpressionContext expression, out Exact? value)
    {
        if (expression.addOp() is not { } sign) return Primary(expression.primaryExpression(), out value);
        if (!Unary(expression.unaryExpression(), out value)) return false;
        if (sign.MINUS() is not null && value is { } operand) value = operand with { Numerator = -operand.Numerator };
        return true;
    }

    private bool Primary(Core.PrimaryExpressionContext expression, out Exact? value)
    {
        value = null;
        if (expression.LPAREN() is not null) return Additive(expression.arithmeticExpression().additiveExpression(), out value);
        if (expression.ZERO_ARITH() is not null)
        {
            value = new(BigInteger.Zero, BigInteger.One);
            return true;
        }
        if (expression.numericLiteral() is { } literal)
        {
            string text = NumericLiteral.Normalize(literal.GetText(), data.State.Configuration.DecimalPointIsComma, out _);
            value = Literal(text);
            return true;
        }
        // constant-name-1: a bare word
        if (expression.dataReference() is not { } reference || reference.dataReferenceSuffix().Length != 0 || reference.cobolWord() is not { } word
            || data.Symbols.Identify(word, NameClasses.Constant, report: false)?.Symbol is not { Category: PicCategory.Numeric } constant)
            return false;
        _constantNames.Add(reference);
        value = Literal(constant.Text);
        return true;
    }

    /// <summary>The value of a numeric literal of either form, or null when it is not read (<see cref="LargestExponent"/>; a literal its own
    /// screen refuses).</summary>
    private Exact? Literal(string canonicalText)
    {
        _floatingPoint |= NumericLiteral.IsFloatingPointForm(canonicalText);
        if (!NumericLiteral.TryParseExact(canonicalText, out var significand, out int exponent) || Math.Abs(exponent) > LargestExponent) return null;
        var scale = BigInteger.Pow(10, Math.Abs(exponent));
        return exponent >= 0 ? new((BigInteger)significand * scale, BigInteger.One) : Exact.Of(significand, scale);
    }

    /// <summary>The result of an operation, noting one that an arithmetic mode may hold only in part.</summary>
    private Exact? Checked(Exact? result)
    {
        if (_floatingPoint || result is not { } value || !value.IsFiniteDecimal || value.Numerator.GetBitLength() > LargestMagnitude
            || value.Denominator.GetBitLength() > LargestMagnitude)
            _everyModeAgrees = false;
        return result;
    }
}
