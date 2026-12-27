// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using System.Numerics;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Compiler.Oo;

/// <summary>The two sides of the question whether the MOVE of a literal argument to a formal parameter truncates it (§2023:9.3.6 match rules 4 d) and 5 d);
/// <see cref="LiteralCapacity.Truncates"/>), as the compiler reads them from the literal and from the formal parameter. Resolution step 5 repeats the search without the requirement
/// (<see cref="MethodRoster.Resolve"/>).
/// <para>A figurative constant or an ALL literal has the length of the parameter (§2023:8.3.3.6.4 GR2), and the parameter of an ANY LENGTH clause has the length of the argument
/// (§2023:13.18.2.4 GR1), so neither is ever truncated. A SET statement truncates no literal: NULL is the only one it takes for an object or a pointer.</para></summary>
internal static class LiteralTruncation
{
    /// <summary>Whether storing the literal <paramref name="argument"/> in <paramref name="formal"/> truncates it.</summary>
    public static bool Truncates(BoundCallArg argument, DataItem formal) => ShapeOf(argument) is { } literal && CapacityOf(formal).Truncates(literal);

    /// <summary>The positions the literal <paramref name="argument"/> is written with, or null for an operand that is none or has none of its own.</summary>
    public static LiteralShape? ShapeOf(BoundCallArg argument) => (argument.ContentBool, argument.Value) switch
    {
        (BoundBoolLiteral boolean, _) => new(boolean.Bits.Length, National: false, Digits: null, Low: 0, Negative: false),
        (_, BoundStringLiteral text) => new(text.Value.Length, text.Category is PicCategory.National, Digits: null, Low: 0, Negative: false),
        (_, BoundNumericLiteral number) when NumericLiteral.TryParse(number.Text, out var literal) && literal.TryExponent(out int exponent) =>
            new(literal.Digits.Length, National: false, literal.Digits, exponent - literal.Scale, literal.Negative),
        _ => null,
    };

    /// <summary>What <paramref name="formal"/> holds of a literal moved to it: digits aligned by decimal point when it is a numeric or numeric-edited item with digit positions (a
    /// floating-point usage has none), else characters.</summary>
    public static LiteralCapacity CapacityOf(DataItem formal)
    {
        var characters = new LiteralCapacity(PositionsOf(formal) ?? LiteralCapacity.Unlimited, formal.IsPlainGroup, Digits: LiteralCapacity.Unlimited, Scale: 0,
            SignificantDigits: LiteralCapacity.Unlimited, Least: null, Greatest: null);
        if (formal is not { IsGroup: false, Pic: { Category: PicCategory.Numeric, IsFloat: false, Digits: > 0 } or { Category: PicCategory.NumericEdited } }) return characters;
        var pic = formal.Pic!;
        var (digits, scale) = pic.StoredShape;
        var capacity = characters with
        {
            Digits = digits, Scale = scale,
            SignificantDigits = pic.IsFloatEdited ? new FloatEdit.FloatMask(pic.EditMask ?? "", commaMode: pic.DecimalPointIsComma).SigDigits : LiteralCapacity.Unlimited,
        };
        return pic is { Category: PicCategory.Numeric, Truncation: NumericTruncation.BinaryCapacity } && AlgebraicRanges.Of(pic) is { } band
            ? capacity with { Least = Unscaled(band.FarthestNegative ?? band.Zero, scale), Greatest = Unscaled(band.Farthest, scale) } : capacity;
    }

    /// <summary>The fixed-point value <paramref name="text"/> writes, in units of <paramref name="scale"/>.</summary>
    private static string Unscaled(string text, int scale)
    {
        if (!NumericLiteral.TryParse(text.TrimStart('-'), out var value) || !value.TryExponent(out int exponent))
            throw new InvalidOperationException($"the extreme '{text}' of a container-ranged item is no numeric literal");
        int shift = exponent - value.Scale + scale;
        var digits = BigInteger.Parse(value.Digits, CultureInfo.InvariantCulture);
        digits = shift >= 0 ? digits * BigInteger.Pow(10, shift) : digits / BigInteger.Pow(10, -shift);
        return (text.StartsWith('-') ? -digits : digits).ToString(CultureInfo.InvariantCulture);
    }

    /// <summary>The character or boolean positions a literal has in <paramref name="formal"/>, or null where it has as many as it needs. The insertion symbols of an edited item take none
    /// of the sender's characters.</summary>
    private static int? PositionsOf(DataItem formal) =>
        formal.IsAnyLength ? null
        : formal.IsDynamicLength ? formal.DynMaxSize
        : formal.IsGroup ? ItemDescriptions.Of(formal) is { Shape: ActivationShape.AlphanumericGroup or ActivationShape.Elementary, Positions: > 0 and var positions } ? positions : null
        : formal.Pic switch
        {
            { EditMask: { Length: > 0 } mask } => mask.Count(c => c is 'X' or 'A' or '9' or 'N'),
            { Category: PicCategory.Alphanumeric or PicCategory.National or PicCategory.Boolean } pic => pic.Length,
            _ => null,
        };
}
