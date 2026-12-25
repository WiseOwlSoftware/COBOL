// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Oo;

/// <summary>⛔ WHETHER THE MOVE OF A LITERAL ARGUMENT TO A FORMAL PARAMETER TRUNCATES IT, the last sentence of match rules 4 d) and 5 d) of §2023:9.3.6 (§2014:9.3.6): "If the sending
/// data item is a literal, the MOVE statement shall not cause truncation". Resolution step 5 repeats the search without it (<see cref="MethodRoster.Resolve"/>).
/// <para>Truncation is a question of positions, as §2023:14.6.8 states the transfer: a numeric literal "is aligned by decimal point and is transferred to the receiving digits with zero
/// fill or truncation on either end as required", any other is aligned at one end "with space fill or truncation". So the positions counted are those the literal is written with, leading
/// zeros and trailing spaces among them, which is also how the exact match describes a literal ("the same number of picture symbol characters '9' as there are digits in the literal").
/// A figurative constant or an ALL literal has the length of the parameter (§2023:8.3.3.6.4 GR2), and the parameter of an ANY LENGTH clause has the length of the argument
/// (§2023:13.18.2.4 GR1), so neither is ever truncated. A SET statement truncates no literal: NULL is the only one it takes for an object or a pointer.</para></summary>
internal static class LiteralTruncation
{
    /// <summary>Whether storing <paramref name="argument"/> in <paramref name="formal"/> truncates it. False for an argument that is no literal.</summary>
    public static bool Truncates(BoundCallArg argument, DataItem formal) => (argument.ContentBool, argument.Value) switch
    {
        (BoundBoolLiteral boolean, _) => TruncatesCharacters(boolean.Bits.Length, PicCategory.Boolean, formal),
        (_, BoundStringLiteral text) => TruncatesCharacters(text.Value.Length, text.Category, formal),
        (_, BoundNumericLiteral { FunctionValue: false } number) => TruncatesNumber(number.Text, formal),
        _ => false,
    };

    private static bool TruncatesCharacters(int length, PicCategory category, DataItem formal) =>
        IsDigitReceiver(formal, out var pic) ? OutsideDigits(pic, length - 1, 0)   // §2023:14.9.25.4: a character sender of a numeric receiver is an unsigned integer
        : PositionsOf(formal) is { } positions && (formal.IsPlainGroup && category is PicCategory.National ? 2 * length : length) > positions;

    private static bool TruncatesNumber(string text, DataItem formal)
    {
        if (!NumericLiteral.TryParse(text, out var literal) || !literal.TryExponent(out int exponent)) return false;
        if (!IsDigitReceiver(formal, out var pic)) return PositionsOf(formal) is { } positions && literal.Digits.Length > positions;
        if (pic.IsFloatEdited) return literal.Digits.Length > CobolEdit.FloatMask.Parse(pic.EditMask ?? "", pic.DecimalPointIsComma).SigDigits;
        int low = exponent - literal.Scale;
        // a container-ranged usage (BINARY-LONG, COMP-5) has no digit positions above the point: the value does or does not fit it
        return pic is { Category: PicCategory.Numeric, Truncation: NumericTruncation.BinaryCapacity }
            ? low < -pic.Scale || AlgebraicRanges.Of(pic) is { } band && !AlgebraicRanges.Admits(band, text.Trim().TrimStart('+', '-'), literal.Negative)
            : OutsideDigits(pic, low + literal.Digits.Length - 1, low);
    }

    /// <summary>Whether a digit of the powers of ten <paramref name="low"/> to <paramref name="high"/> has no digit position in <paramref name="pic"/>.</summary>
    private static bool OutsideDigits(PicInfo pic, int high, int low)
    {
        var (digits, scale) = ValueLiteralScreen.StoredShapeOf(pic);
        return low < -scale || high > digits - scale - 1;
    }

    /// <summary>Whether <paramref name="formal"/> receives digits aligned by decimal point: a numeric or numeric-edited item with digit positions. A floating-point usage has none.</summary>
    private static bool IsDigitReceiver(DataItem formal, out PicInfo pic)
    {
        pic = formal.Pic!;
        return formal is { IsGroup: false, Pic: { Category: PicCategory.Numeric, IsFloat: false, Digits: > 0 } or { Category: PicCategory.NumericEdited } };
    }

    /// <summary>The character or boolean positions a literal has in <paramref name="formal"/>, or null where it has as many as it needs. The insertion symbols of an edited item take none
    /// of the sender's characters.</summary>
    private static int? PositionsOf(DataItem formal) =>
        formal.IsAnyLength ? null
        : formal.IsDynamicLength ? formal.DynMaxSize
        : formal.IsGroup ? ActivationDescriptions.Of(formal, classes: null) is { Shape: ActivationShape.AlphanumericGroup or ActivationShape.Elementary, Positions: > 0 and var positions } ? positions : null
        : formal.Pic switch
        {
            { EditMask: { Length: > 0 } mask } => mask.Count(c => c is 'X' or 'A' or '9' or 'N'),
            { Category: PicCategory.Alphanumeric or PicCategory.National or PicCategory.Boolean } pic => pic.Length,
            _ => null,
        };
}
