// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.Values.Numeric;

/// <summary>
/// The ISO/IEC 1989:2023 §2023:8.8.4.4.4 GR3 class questions asked of a computed numeric operand, a LINAGE-COUNTER,
/// LINE-COUNTER or PAGE-COUNTER register, or a numeric / integer function-identifier (§2023:8.5.2.12 items 3-7): a
/// category-numeric data item that has no storage of its own, only a value. The operand arrives
/// lifted into the one decimal form every non-float carrier lifts to exactly (<see cref="CobolDec.From"/>); a
/// binary64 function result is asked on its raw bits by <see cref="CobolFloatClass"/> instead, the float twin of
/// this class.
/// <para>Each question takes the operand's value once: the caller evaluates the function or reads the register a
/// single time and every comparison is made here, so a function with an effect (RANDOM's seed, an
/// EC-ARGUMENT-FUNCTION raise) is evaluated exactly as often as it is written.</para>
/// </summary>
[GeneratedCodeCallable]
public static class CobolValueClass
{
    /// <summary>GR3 n) 1. c., NUMERIC over a computed numeric operand: "the content … consists entirely of a valid
    /// representation for the usage". A computed operand's content is a value its carrier holds (there is no
    /// stored image that could hold anything else, and no PICTURE clause whose range it could exceed) so the
    /// answer is true once the operand has been evaluated; the argument is taken so it is.</summary>
    /// <param name="value">The value of the operand.</param>
    [GeneratedCodeCallable]
    public static bool IsNumeric(CobolDec value) => true;

    /// <summary>GR3 g) / m), FARTHEST-FROM-ZERO / NEAREST-TO-ZERO over a computed operand: the value is one of the
    /// description's extremes (<paramref name="positive"/> and, when the description can hold a sign,
    /// <paramref name="negative"/>), compared algebraically in the one decimal form.</summary>
    /// <param name="value">The value of the operand.</param>
    /// <param name="positive">The extreme value above zero.</param>
    /// <param name="negative">The extreme value below zero, or null when the description holds no sign.</param>
    [GeneratedCodeCallable]
    public static bool IsExtreme(CobolDec value, CobolDec positive, CobolDec? negative) =>
        CobolDec.Compare(value, positive) == 0 || negative is { } n && CobolDec.Compare(value, n) == 0;

    /// <summary>GR3 l), IN-ARITHMETIC-RANGE over a computed operand: "the numeric content … is neither farther
    /// from zero nor closer to zero than is permitted for the form of an intermediate data item appropriate to the
    /// mode of arithmetic in effect". <paramref name="farthest"/> and <paramref name="nearest"/> are that form's
    /// extreme magnitudes; zero is permitted (the intermediate holds zero exactly, so "closer to zero than is
    /// permitted" cannot describe zero itself).</summary>
    /// <param name="value">The value of the operand.</param>
    /// <param name="farthest">The largest magnitude the intermediate data item holds.</param>
    /// <param name="nearest">The smallest magnitude above zero it holds.</param>
    [GeneratedCodeCallable]
    public static bool IsInArithmeticRange(CobolDec value, CobolDec farthest, CobolDec nearest)
    {
        if (value.IsNaN) return false;
        if (value.Sig == 0) return true;
        var magnitude = value with { Sig = Int128.Abs(value.Sig) };
        return CobolDec.Compare(magnitude, farthest) <= 0 && CobolDec.Compare(magnitude, nearest) >= 0;
    }
}
