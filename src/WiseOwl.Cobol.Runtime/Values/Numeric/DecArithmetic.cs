// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.Values.Numeric;

/// <summary>
/// The arithmetic an intrinsic function's equivalent arithmetic expression is evaluated in on the <see cref="CobolDec"/>
/// carrier, the one parameter that makes a decimal body (the <c>…Dec</c> bodies of the function families) one of the two standard models:
///
/// <list type="bullet">
///   <item><b>The standard-decimal intermediate data item</b> (<see cref="Sdidi"/>; §2023:8.8.1.5.2, and the 2014 STANDARD-DECIMAL
///         mode): each operation's result rounded to 34 digits with the INTERMEDIATE ROUNDING mode, <see cref="Mode"/>.</item>
///   <item><b>The standard intermediate data item of ARITHMETIC IS STANDARD</b> (<see cref="Standard"/>; §2002:8.8.1.3, the same in
///         §2014:8.8.1.3): each operation's result "the exact sum truncated to 32 significant digits" (§2002:8.8.1.3.2, and
///         likewise the product and the quotient, §2002:8.8.1.3.4 and §2002:8.8.1.3.5), in the magnitude range of
///         §2002:8.8.1.3.1.1, <see cref="CobolDec.ToSidi"/>, the one spelling of that item, after the engine's own operation at
///         <see cref="Mode"/> (TRUNCATION, or PROHIBITED; truncation composes, so the 34-digit truncation cut to 32 is the exact
///         result's 32-digit truncation). An integer power develops as its equivalent expression, each multiplication a
///         standard intermediate data item (<see cref="CobolDec.PowStandard"/>, §2002:8.8.1.3.6).</item>
/// </list>
/// The returned value of a function under standard arithmetic "shall equal the value of the equivalent arithmetic
/// expression" (§2002:15.3.1), so a body that spells its expression through these members is the function's value in both
/// models, and the next body written that way is right in both without a second copy.
/// </summary>
[GeneratedCodeCallable]
public readonly struct DecArithmetic
{
    private DecArithmetic(CobolRounding mode, bool standardIntermediate, CobolRounding? integerArgumentRounding)
    {
        Mode = mode;
        StandardIntermediate = standardIntermediate;
        IntegerArgumentRounding = integerArgumentRounding;
    }

    /// <summary>The mode the engine's own operation rounds each result by (the INTERMEDIATE ROUNDING mode; under ARITHMETIC IS
    /// STANDARD, TRUNCATION or PROHIBITED).</summary>
    public CobolRounding Mode { get; }

    /// <summary>Whether this is the 32-digit standard intermediate data item of ARITHMETIC IS STANDARD (§2002:8.8.1.3.1.1).</summary>
    public bool StandardIntermediate { get; }

    /// <summary>The rounding the argument of FUNCTION INTEGER takes where an equivalent arithmetic expression names that function, or
    /// null where it is not rounded. Under ARITHMETIC IS STANDARD from 2014 a standard intermediate data item that "is
    /// the argument of a function and there is no equivalent arithmetic expression defined for the rules of the function" is rounded to
    /// 31 digits (§2014:8.8.1.3.1.3.1 situation 2), and the 2014 INTEGER function has none; §2002:15.34.3 RV1 says that "argument-1 is not
    /// rounded" (<c>DialectBehavior.IntegerArgumentRoundedUnderStandardArithmetic</c>). The SDIDI rounds no argument.</summary>
    public CobolRounding? IntegerArgumentRounding { get; }

    /// <summary>The standard-decimal model (§2023:8.8.1.5.2): 34 digits, each result rounded by <paramref name="mode"/>.</summary>
    /// <param name="mode">The INTERMEDIATE ROUNDING in effect.</param>
    [GeneratedCodeCallable]
    public static DecArithmetic Sdidi(CobolRounding mode) => new(mode, standardIntermediate: false, integerArgumentRounding: null);

    /// <summary>The ARITHMETIC IS STANDARD model (§2002:8.8.1.3): 32 digits, each result truncated; <paramref name="mode"/> is the
    /// engine's own operation mode, TRUNCATION or PROHIBITED, and <paramref name="integerArgumentRounding"/> the 31-digit rounding
    /// of an INTEGER argument (<see cref="IntegerArgumentRounding"/>; null at 2002).</summary>
    /// <param name="mode">TRUNCATION, or PROHIBITED to refuse a value that would be cut.</param>
    /// <param name="integerArgumentRounding">The rounding of the argument of INTEGER to 31 digits, or null for none.</param>
    [GeneratedCodeCallable]
    public static DecArithmetic Standard(CobolRounding mode, CobolRounding? integerArgumentRounding) =>
        new(mode, standardIntermediate: true, integerArgumentRounding);

    /// <summary>A value as this model's intermediate holds it: unchanged on the SDIDI, the 32-digit standard intermediate data item
    /// otherwise (<see cref="CobolDec.ToSidi"/>).</summary>
    /// <param name="v">The value.</param>
    public CobolDec Item(CobolDec v) => StandardIntermediate ? v.ToSidi(Mode) : v;

    /// <summary>operand-1 + operand-2 (§2002:8.8.1.3.2; §2023:8.8.1.5.3).</summary>
    /// <param name="a">Operand-1.</param>
    /// <param name="b">Operand-2.</param>
    public CobolDec Add(CobolDec a, CobolDec b) => Item(CobolDec.Add(a, b, Mode));

    /// <summary>operand-1 - operand-2, the sum of operand-1 and the negated operand-2 (§2002:8.8.1.3.3).</summary>
    /// <param name="a">Operand-1.</param>
    /// <param name="b">Operand-2.</param>
    public CobolDec Sub(CobolDec a, CobolDec b) => Item(CobolDec.Sub(a, b, Mode));

    /// <summary>operand-1 * operand-2 (§2002:8.8.1.3.4).</summary>
    /// <param name="a">Operand-1.</param>
    /// <param name="b">Operand-2.</param>
    public CobolDec Mul(CobolDec a, CobolDec b) => Item(CobolDec.Mul(a, b, Mode));

    /// <summary>operand-1 / operand-2 (§2002:8.8.1.3.5).</summary>
    /// <param name="a">Operand-1.</param>
    /// <param name="b">Operand-2.</param>
    public CobolDec Div(CobolDec a, CobolDec b) => Item(CobolDec.Div(a, b, Mode));

    /// <summary>operand-1 ** operand-2 (§2002:8.8.1.3.6; §2023:8.8.1.5.4).</summary>
    /// <param name="b">Operand-1, the base.</param>
    /// <param name="e">Operand-2, the exponent.</param>
    public CobolDec Pow(CobolDec b, CobolDec e) =>
        StandardIntermediate ? Item(CobolDec.PowStandard(b, e, Mode)) : CobolDec.Pow(b, e, Mode);

    /// <summary>FUNCTION INTEGER as an equivalent arithmetic expression names it (MOD's, §2014:15.60.3 RV1: "(argument-1) -
    /// ((argument-2) * FUNCTION INTEGER ((argument-1) / (argument-2)))"): the greatest integer not greater than its argument, the
    /// argument first rounded to 31 digits where <see cref="IntegerArgumentRounding"/> says so.</summary>
    /// <param name="v">The value of the argument.</param>
    public CobolDec Integer(CobolDec v) =>
        (IntegerArgumentRounding is { } r ? v.ToSidiRounded(r) : v).FloorToInteger();

    /// <summary>FUNCTION INTEGER-PART by its equivalent arithmetic expression, "(FUNCTION SIGN (argument-1) * FUNCTION INTEGER
    /// (FUNCTION ABS (argument-1)))" (§2014:15.45.3 RV1; §2002:15.38.3 RV1 the same), so its inner INTEGER rounds its argument as
    /// <see cref="Integer"/> does; truncation toward zero where nothing is rounded. REM and FRACTION-PART name it in theirs.</summary>
    /// <param name="v">The value of the argument.</param>
    public CobolDec IntegerPart(CobolDec v)
    {
        if (IntegerArgumentRounding is null) return v.TruncateToInteger();
        CobolDec whole = Integer(v.Sig < 0 ? new CobolDec(-v.Sig, v.Exp) : v);
        return v.Sig < 0 ? new CobolDec(-whole.Sig, whole.Exp) : whole;
    }

    /// <summary>The square root: the 34-digit root rounded by <see cref="Mode"/> on the SDIDI (§2023:15.84.4 RV2), and under
    /// ARITHMETIC IS STANDARD "the absolute value of the exact square root of argument-1 truncated to 32 digits"
    /// (§2002:15.68.3 RV2).</summary>
    /// <param name="v">The value of the argument.</param>
    public CobolDec Sqrt(CobolDec v) => Item(CobolDec.Sqrt(v, Mode));
}
