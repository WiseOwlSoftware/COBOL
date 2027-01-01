// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Frontend.Expressions;

/// <summary>
/// The compile-time numeric value carrier: every numeric compile-time value (a numeric literal, a
/// compilation-variable or constant-name value, an intermediate or final result of a §2023:7.3.6 compile-time arithmetic
/// expression) is a <see cref="CobolDec"/>, an exact significand × 10^exponent within the decimal128 range
/// (ISO §2023:8.8.1.5.2). The carrier is not an arithmetic mode: it holds every accepted literal (at most 31 digits fixed-point,
/// §2023:8.3.3.3.2, or 38 in a compatibility mode, and 36 in a floating-point significand, §2023:8.3.3.3.3 SR2) exactly, and every value either mode of <see cref="CompileTimeArithmetic"/>
/// produces, so a single literal (§2023:7.3.11.4 GR5, "treated as a literal, not as an arithmetic-expression") keeps its
/// value whatever the edition's arithmetic mode is, and only a value that enters an arithmetic expression meets the
/// mode's own range (<see cref="CompileTimeArithmetic.Enter"/>).
/// <para>This class holds the carrier's mode-independent facts (parse, integer part, digit count, text, hash) so
/// no consumer re-derives them from a second numeric type.</para>
/// </summary>
public static class CtNumeric
{
    /// <summary>The one compile-time value of a canonical (dot-decimal) numeric literal of either form, through the one literal
    /// parser (<see cref="NumericLiteral.TryParseExact"/>): exact for every literal the editions admit, the 31 digits of a fixed-point one
    /// (§2023:8.3.3.3.2; 38 in a compatibility mode) and the 36 of a floating-point significand (§2023:8.3.3.3.3 SR2) alike, so a rule that compares literals
    /// compares their values. A value that enters an arithmetic expression is rounded there, by the edition's mode
    /// (<see cref="CompileTimeArithmetic.Enter"/>), never here. False when the text is not a numeric literal or its value lies
    /// outside the decimal128 range (§2023:8.8.1.5.2 GR2), which the SDIDI's rounding funnel answers.</summary>
    public static bool TryParseLiteral(string canonicalText, out CobolDec value)
    {
        value = default;
        if (!NumericLiteral.TryParseExact(canonicalText, out var sig, out int exp10)) return false;
        try
        {
            CobolDec.FromParsed(sig, exp10, CobolRounding.NearestEven);
            value = CobolDec.From(sig, -exp10);
            return true;
        }
        catch (CobolSizeError)
        {
            return false;
        }
    }

    /// <summary>The exact carrier value of a .NET <see cref="decimal"/>: its 96-bit coefficient and scale.</summary>
    public static CobolDec FromDecimal(decimal d)
    {
        Span<int> bits = stackalloc int[4];
        decimal.GetBits(d, bits);
        Int128 magnitude = ((Int128)(uint)bits[2] << 64) | ((Int128)(uint)bits[1] << 32) | (uint)bits[0];
        int scale = (bits[3] >> 16) & 0xFF;
        return new CobolDec(bits[3] < 0 ? -magnitude : magnitude, -scale);
    }

    /// <summary>The number of digits of an integer value as <see cref="CobolDec.TruncateToInteger"/> returns it (exponent at least
    /// zero); zero has one digit.</summary>
    public static int IntegerDigits(CobolDec integer)
    {
        if (integer.Sig == 0) return 1;
        Int128 m = Int128.Abs(integer.Sig);
        int digits = 1;
        while (m >= 10) { m /= 10; digits++; }
        return digits + Math.Max(0, integer.Exp);
    }

    /// <summary>The value of an integer carrier value of at most 38 digits as an <see cref="Int128"/>: exact, since
    /// the truncating transfer drops no nonzero digit of an integer.</summary>
    public static Int128 ToInt128(CobolDec integer) => integer.ToUnscaledChecked(0, CobolRounding.Truncation);

    /// <summary>The integer-literal text of an integer value as <see cref="CobolDec.TruncateToInteger"/> returns it (§2023:7.3.6.3 GR3:
    /// "the resultant value shall be considered to be an integer numeric literal"), sign, digits, no point; zero is
    /// <c>0</c>.</summary>
    public static string ToIntegerText(CobolDec integer)
    {
        if (integer.Sig == 0) return "0";
        string digits = Int128.Abs(integer.Sig).ToString(CultureInfo.InvariantCulture)
            + new string('0', Math.Max(0, integer.Exp));
        return integer.Sig < 0 ? "-" + digits : digits;
    }

    /// <summary>The value in the scientific text form a <see cref="decimal"/> parse accepts
    /// (<c>significandEexponent</c>): the one bridge from the carrier into System.Decimal, so a value entering that
    /// mode goes through a decimal parse, which rounds excess fraction digits.</summary>
    public static string ToScientificText(CobolDec v) =>
        v.Sig.ToString(CultureInfo.InvariantCulture) + "E" + v.Exp.ToString(CultureInfo.InvariantCulture);

    /// <summary>A hash consistent with value equality (<see cref="CobolDec.Compare"/> == 0): trailing zeros of the
    /// significand fold into the exponent, so <c>1</c>, <c>1.0</c> and <c>10E-1</c> hash alike.</summary>
    public static int ValueHash(CobolDec v)
    {
        if (v.Sig == 0) return 0;
        Int128 sig = v.Sig;
        int exp = v.Exp;
        while (sig % 10 == 0) { sig /= 10; exp++; }
        return HashCode.Combine(sig, exp);
    }
}
