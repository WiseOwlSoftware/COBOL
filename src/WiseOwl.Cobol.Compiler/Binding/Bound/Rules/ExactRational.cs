// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Numerics;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

/// <summary>An exact rational in lowest terms with a positive denominator: the carrier of the type 6 classifier's literal fold
/// (<c>IntegralExpression.ExactValue</c>) and of its polynomial coefficients (<see cref="Polynomial"/>). A decimal literal is
/// num/10^k; a quotient of literals may leave any denominator, which is why this is not a scaled decimal.</summary>
internal readonly record struct ExactRational
{
    public BigInteger Numerator { get; }
    public BigInteger Denominator { get; }

    private ExactRational(BigInteger num, BigInteger den)
    {
        if (den.Sign < 0) { num = -num; den = -den; }
        var g = BigInteger.GreatestCommonDivisor(num, den);
        if (!g.IsZero && !g.IsOne) { num /= g; den /= g; }
        Numerator = num;
        Denominator = num.IsZero ? BigInteger.One : den;
    }

    public static ExactRational Zero => new(0, 1);
    public static ExactRational One => new(1, 1);

    /// <summary>The integer <paramref name="value"/>.</summary>
    public static ExactRational Of(BigInteger value) => new(value, 1);

    /// <summary>significand × 10^exp10, the decomposition of a literal.</summary>
    public static ExactRational FromScaled(BigInteger significand, int exp10) => exp10 >= 0
        ? new(significand * BigInteger.Pow(10, exp10), 1)
        : new(significand, BigInteger.Pow(10, -exp10));

    public bool IsInteger => Denominator.IsOne;

    /// <summary>The fraction digits of the value as a finite decimal (a denominator of 2s and 5s only: the larger of the two
    /// exponents), or null when the expansion does not terminate.</summary>
    public int? FractionDigits
    {
        get
        {
            var den = Denominator;
            int twos = 0, fives = 0;
            while (den.IsEven) { den /= 2; twos++; }
            while (den % 5 == 0) { den /= 5; fives++; }
            return den.IsOne ? Math.Max(twos, fives) : null;
        }
    }

    public int Sign => Numerator.Sign;

    /// <summary>The least h with |value| ≤ 10^h (<paramref name="strict"/>: |value| &lt; 10^h); the value is nonzero.</summary>
    public int DecimalExponent(bool strict)
    {
        var num = BigInteger.Abs(Numerator);
        int h = (int)Math.Floor(BigInteger.Log10(num) - BigInteger.Log10(Denominator)) - 1;
        while (!WithinPowerOfTen(num, h, strict)) h++;
        return h;
    }

    private bool WithinPowerOfTen(BigInteger num, int h, bool strict)
    {
        BigInteger lhs = h >= 0 ? num : num * BigInteger.Pow(10, -h);
        BigInteger rhs = h >= 0 ? BigInteger.Pow(10, h) * Denominator : Denominator;
        return strict ? lhs < rhs : lhs <= rhs;
    }

    public static ExactRational operator -(ExactRational a) => new(-a.Numerator, a.Denominator);
    public static ExactRational operator +(ExactRational a, ExactRational b) =>
        new(a.Numerator * b.Denominator + b.Numerator * a.Denominator, a.Denominator * b.Denominator);
    public static ExactRational operator -(ExactRational a, ExactRational b) => a + -b;
    public static ExactRational operator *(ExactRational a, ExactRational b) =>
        new(a.Numerator * b.Numerator, a.Denominator * b.Denominator);
    /// <summary>Division; the caller guarantees a nonzero divisor.</summary>
    public static ExactRational operator /(ExactRational a, ExactRational b) =>
        new(a.Numerator * b.Denominator, a.Denominator * b.Numerator);

    /// <summary>this^n; the caller guarantees a nonzero base when n &lt; 0.</summary>
    public ExactRational Pow(int n) => n >= 0
        ? new(BigInteger.Pow(Numerator, n), BigInteger.Pow(Denominator, n))
        : new(BigInteger.Pow(Denominator, -n), BigInteger.Pow(Numerator, -n));

    /// <summary>The value as a diagnostic prints it: a decimal numeral when the denominator is a product of 2s and 5s (every sum
    /// of decimal literals), otherwise the fraction.</summary>
    public override string ToString()
    {
        if (FractionDigits is not { } k) return $"{Numerator}/{Denominator}";
        var scaled = BigInteger.Abs(Numerator * BigInteger.Pow(10, k) / Denominator);
        string digits = scaled.ToString(System.Globalization.CultureInfo.InvariantCulture).PadLeft(k + 1, '0');
        string text = k == 0 ? digits : $"{digits[..^k]}.{digits[^k..]}";
        return Numerator.Sign < 0 ? "-" + text : text;
    }
}
