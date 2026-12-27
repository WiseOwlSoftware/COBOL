// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>The steps of §2023:9.3.6's search, by what each asks of an argument passed by content or by value.</summary>
internal enum MethodMatchStep
{
    /// <summary>Steps 1 and 2: the argument matches exactly.</summary>
    Exact,
    /// <summary>Steps 3 and 4: it matches, and a literal is not truncated.</summary>
    Match,
    /// <summary>Step 5: it matches, "ignoring the requirements ... that the SET and MOVE statements not cause truncation".</summary>
    Truncating,
}

/// <summary>The positions a literal argument is written with, leading zeros and trailing spaces among them, for the question whether a parameter truncates it
/// (<see cref="LiteralCapacity.Truncates"/>).</summary>
/// <param name="Length">The characters of a literal that is not numeric, and the digits of a numeric one.</param>
/// <param name="National">A national literal, each character of which takes two positions of an alphanumeric group.</param>
/// <param name="Digits">The digits of a numeric literal without its sign and decimal point; null for any other.</param>
/// <param name="Low">The power of ten of the last of <paramref name="Digits"/>.</param>
/// <param name="Negative">A numeric literal with a minus sign.</param>
[method: GeneratedCodeCallable]
[GeneratedCodeCallable]
public sealed record LiteralShape(int Length, bool National, string? Digits, int Low, bool Negative);

/// <summary>Whether the MOVE of a literal argument to a parameter truncates it, the last sentence of match rules 4 d) and 5 d) of §2023:9.3.6 (§2014:9.3.6): "If the sending
/// data item is a literal, the MOVE statement shall not cause truncation". This is the parameter's side of the question, which the compiler asks of the described class's methods and
/// the class of an object of its own.
/// <para>Truncation is a question of positions, as §2023:14.6.8 states the transfer: a numeric literal "is aligned by decimal point and is transferred to the receiving digits with zero
/// fill or truncation on either end as required", any other is aligned at one end "with space fill or truncation". So the positions counted are those the literal is written with, leading
/// zeros and trailing spaces among them, which is also how the exact match describes a literal ("the same number of picture symbol characters '9' as there are digits in the literal").</para></summary>
/// <param name="Positions">The character or boolean positions of a parameter that receives characters; <see cref="Unlimited"/> for one that has as many as the literal needs.</param>
/// <param name="AlphanumericGroup">The parameter is an alphanumeric group, which receives the representation of a national literal.</param>
/// <param name="Digits">The digit positions of a parameter that receives digits aligned by decimal point; <see cref="Unlimited"/> for any other.</param>
/// <param name="Scale">How many of <paramref name="Digits"/> are to the right of the decimal point.</param>
/// <param name="SignificantDigits">The digits of the significand of a floating-point numeric-edited parameter; <see cref="Unlimited"/> for any other.</param>
/// <param name="Least">The lowest value, zero or less, of a parameter whose range is its container's, as an integer in units of <paramref name="Scale"/>; null for any other.</param>
/// <param name="Greatest">Its highest value, zero or more.</param>
[method: GeneratedCodeCallable]
[GeneratedCodeCallable]
public sealed record LiteralCapacity(int Positions, bool AlphanumericGroup, int Digits, int Scale, int SignificantDigits, string? Least, string? Greatest)
{
    /// <summary>No limit of the kind.</summary>
    public const int Unlimited = -1;

    /// <summary>Whether storing the literal truncates it.</summary>
    /// <param name="literal">The positions the literal is written with.</param>
    public bool Truncates(LiteralShape literal)
    {
        ArgumentNullException.ThrowIfNull(literal);
        // §2023:14.9.25.4: a character sender of a numeric receiver is an unsigned integer
        if (literal.Digits is not { } digits)
            return Digits != Unlimited ? OutsideDigits(literal.Length - 1, 0)
                : Positions != Unlimited && (AlphanumericGroup && literal.National ? 2 * literal.Length : literal.Length) > Positions;
        if (SignificantDigits != Unlimited) return digits.Length > SignificantDigits;
        if (Digits == Unlimited) return Positions != Unlimited && digits.Length > Positions;
        // a container-ranged usage (BINARY-LONG, COMP-5) has no digit positions above the point: the value does or does not fit it
        if (Least is null || Greatest is null) return OutsideDigits(literal.Low + digits.Length - 1, literal.Low);
        if (literal.Low < -Scale) return true;
        // the farthest value of a range on either side of zero, compared as the digits of an integer
        string magnitude = digits.TrimStart('0');
        if (magnitude.Length > 0) magnitude = magnitude.PadRight(magnitude.Length + literal.Low + Scale, '0');
        string farthest = (literal.Negative ? Least.TrimStart('-') : Greatest).TrimStart('0');
        return magnitude.Length != farthest.Length ? magnitude.Length > farthest.Length : string.CompareOrdinal(magnitude, farthest) > 0;
    }

    /// <summary>Whether a digit of the powers of ten <paramref name="low"/> to <paramref name="high"/> has no digit position in the parameter.</summary>
    private bool OutsideDigits(int high, int low) => low < -Scale || high > Digits - Scale - 1;
}
