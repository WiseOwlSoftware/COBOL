// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Runtime.Intrinsics;

/// <summary>
/// SIN, COS, TAN, ASIN, ACOS and ATAN (ISO §2023:15.82, §2023:15.20, §2023:15.89, §2023:15.10, §2023:15.8, §2023:15.11). The bodies of one function
/// stand together: the binary64 argument, the exact argument (<see cref="CobolDec"/>) and the exact argument past it (<c>…Wide</c>,
/// <see cref="CobolWide"/>).
/// </summary>
/// <remarks>
/// <para>They compute in binary64 in every mode of arithmetic: their returned-value rules are prose approximations ("the approximation of the sine of
/// argument-1"), not equivalent arithmetic expressions, so the value is the implementor's (§2023:15.4.1, last paragraph). An exact argument is not
/// narrowed first: <see cref="QuarterTurnReduction"/> reduces the decimal itself, and an arc function near ±1 takes its argument's exact gap from 1. A
/// wide value whose content is a binary64 (a float item's) takes the binary64 body.</para>
/// <para>No body tests a domain. ACOS's and ASIN's (§2023:15.8.3 AR2, §2023:15.10.3 AR2) is decided by the screens of
/// <see cref="NumericArguments"/>, on the exact operand, before the value reaches the body; a test here, on the double, would raise for a legal argument
/// rounded onto a bound.</para>
/// </remarks>
[GeneratedCodeCallable]
public static class TrigonometricFunctions
{
    // ── SIN ───────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>§2023:15.82 SIN of a floating-point argument: its sine.</summary>
    /// <param name="x">Argument-1: the angle in radians.</param>
    [GeneratedCodeCallable]
    public static double Sin(double x) => NumericResults.Returned(Math.Sin(x), "SIN", "§2023:15.82.4 RV1");       // §2023:15.82

    /// <summary>§2023:15.82 SIN of an exact argument: sin(q·π/2 + r) by quadrant over the residue r formed exactly
    /// (<see cref="QuarterTurnReduction.ReduceQuarterTurns(CobolDec)"/>), sin(10^400) is an ordinary value in [−1, +1], not sin(+∞), sin(10^40) is
    /// sin of 10^40, not of the binary64 nearest it, and sin(3.14159265358979323) is the 8.46·10^−18 its residue
    /// makes it.</summary>
    /// <param name="x">Argument-1: the angle in radians.</param>
    [GeneratedCodeCallable]
    public static double Sin(CobolDec x)
    {
        if (NumericArguments.IsBinary64(x, out double d) || Math.Abs(d) <= QuarterPi) return Sin(d);
        return SinReduced(QuarterTurnReduction.ReduceQuarterTurns(x), x.Sig < 0);
    }

    /// <summary>§2023:15.82 SIN of an exact argument of any form (<see cref="NumericArguments.OfExact"/>).</summary>
    /// <param name="x">Argument-1: the angle in radians.</param>
    [GeneratedCodeCallable]
    public static double Sin(CobolExact x) => NumericArguments.OfExact(x, Sin, Sin, SinWide);

    /// <summary>§2023:15.82 SIN of an exact wide argument: sin(q·π/2 + r) over the residue r of the 39-to-77-digit magnitude itself
    /// (<see cref="QuarterTurnReduction.ReduceQuarterTurns(CobolWide, int)"/>); below π/4 the double body.</summary>
    /// <param name="x">Argument-1: the angle in radians, unscaled: the digits without the decimal point.</param>
    /// <param name="scale">The number of fraction digits of the argument; below zero for the positions of a trailing
    /// P.</param>
    [GeneratedCodeCallable]
    public static double SinWide(CobolWide x, int scale)
    {
        return NumericArguments.IsBinary64(x, scale, out double d) || Math.Abs(d) <= QuarterPi ? Math.Sin(d) : SinReduced(QuarterTurnReduction.ReduceQuarterTurns(x, scale), x.Sign < 0);
    }

    /// <summary>sin of an argument already reduced to quadrant and residue (<see cref="QuarterTurnReduction.ReduceQuarterTurns(CobolDec)"/>), the argument's
    /// sign applied by the function's parity: the one place SIN's quadrant rule is written, for every carrier.</summary>
    private static double SinReduced((int Quadrant, double Hi, double Lo) r, bool negative)
    {
        double v = (r.Quadrant & 1) == 0 ? SinDd(r.Hi, r.Lo) : CosDd(r.Hi, r.Lo);
        return (r.Quadrant >= 2) != negative ? -v : v;                 // sin(x + π) = −sin x; sin is odd
    }

    /// <summary>sin(hi + lo) to first order in lo (|lo| ≤ 2^−53·|hi|).</summary>
    private static double SinDd(double hi, double lo) => Math.Sin(hi) + lo * Math.Cos(hi);

    // ── COS ───────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>§2023:15.20 COS of a floating-point argument: its cosine.</summary>
    /// <param name="x">Argument-1: the angle in radians.</param>
    [GeneratedCodeCallable]
    public static double Cos(double x) => NumericResults.Returned(Math.Cos(x), "COS", "§2023:15.20.4 RV1");       // §2023:15.20

    /// <summary>§2023:15.20 COS of an exact argument (<see cref="QuarterTurnReduction.ReduceQuarterTurns(CobolDec)"/>).</summary>
    /// <param name="x">Argument-1: the angle in radians.</param>
    [GeneratedCodeCallable]
    public static double Cos(CobolDec x)
    {
        if (NumericArguments.IsBinary64(x, out double d) || Math.Abs(d) <= QuarterPi) return Cos(d);
        return CosReduced(QuarterTurnReduction.ReduceQuarterTurns(x));
    }

    /// <summary>§2023:15.20 COS of an exact argument of any form (<see cref="NumericArguments.OfExact"/>).</summary>
    /// <param name="x">Argument-1: the angle in radians.</param>
    [GeneratedCodeCallable]
    public static double Cos(CobolExact x) => NumericArguments.OfExact(x, Cos, Cos, CosWide);

    /// <summary>§2023:15.20 COS of an exact wide argument.</summary>
    /// <param name="x">Argument-1: the angle in radians, unscaled: the digits without the decimal point.</param>
    /// <param name="scale">The number of fraction digits of the argument; below zero for the positions of a trailing
    /// P.</param>
    [GeneratedCodeCallable]
    public static double CosWide(CobolWide x, int scale)
    {
        return NumericArguments.IsBinary64(x, scale, out double d) || Math.Abs(d) <= QuarterPi ? Math.Cos(d) : CosReduced(QuarterTurnReduction.ReduceQuarterTurns(x, scale));
    }

    /// <summary>cos of an argument already reduced to quadrant and residue, even, so the magnitude decides.</summary>
    private static double CosReduced((int Quadrant, double Hi, double Lo) r) => r.Quadrant switch
    {
        0 => CosDd(r.Hi, r.Lo),
        1 => -SinDd(r.Hi, r.Lo),
        2 => -CosDd(r.Hi, r.Lo),
        _ => SinDd(r.Hi, r.Lo),
    };

    /// <summary>cos(hi + lo) to first order in lo.</summary>
    private static double CosDd(double hi, double lo) => Math.Cos(hi) - lo * Math.Sin(hi);

    // ── TAN ───────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>§2023:15.89 TAN of a floating-point argument: its tangent.</summary>
    /// <param name="x">Argument-1: the angle in radians.</param>
    [GeneratedCodeCallable]
    public static double Tan(double x) => NumericResults.Returned(Math.Tan(x), "TAN", "§2023:15.89.4 RV1");       // §2023:15.89

    /// <summary>§2023:15.89 TAN of an exact argument: tan r in an even quadrant, −cot r in an odd one, TAN of an argument
    /// just below π/2 is the reciprocal of its residue, not tan of the binary64 nearest π/2
    /// (<see cref="QuarterTurnReduction.ReduceQuarterTurns(CobolDec)"/>).</summary>
    /// <param name="x">Argument-1: the angle in radians.</param>
    [GeneratedCodeCallable]
    public static double Tan(CobolDec x)
    {
        if (NumericArguments.IsBinary64(x, out double d) || Math.Abs(d) <= QuarterPi) return Tan(d);
        return TanReduced(QuarterTurnReduction.ReduceQuarterTurns(x), x.Sig < 0);
    }

    /// <summary>§2023:15.89 TAN of an exact argument of any form (<see cref="NumericArguments.OfExact"/>).</summary>
    /// <param name="x">Argument-1: the angle in radians.</param>
    [GeneratedCodeCallable]
    public static double Tan(CobolExact x) => NumericArguments.OfExact(x, Tan, Tan, TanWide);

    /// <summary>§2023:15.89 TAN of an exact wide argument.</summary>
    /// <param name="x">Argument-1: the angle in radians, unscaled: the digits without the decimal point.</param>
    /// <param name="scale">The number of fraction digits of the argument; below zero for the positions of a trailing
    /// P.</param>
    [GeneratedCodeCallable]
    public static double TanWide(CobolWide x, int scale)
    {
        return NumericArguments.IsBinary64(x, scale, out double d) || Math.Abs(d) <= QuarterPi ? Math.Tan(d) : TanReduced(QuarterTurnReduction.ReduceQuarterTurns(x, scale), x.Sign < 0);
    }

    /// <summary>tan of an argument already reduced to quadrant and residue: tan r in an even quadrant, −cot r in an odd one,
    /// negated for a negative argument (tan is odd).</summary>
    private static double TanReduced((int Quadrant, double Hi, double Lo) r, bool negative)
    {
        double t = Math.Tan(r.Hi);
        t += r.Lo * (1 + t * t);                                         // tan(hi + lo) to first order in lo
        double v = (r.Quadrant & 1) == 0 ? t : -1 / t;
        return negative ? -v : v;
    }

    // ── ASIN ──────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>§2023:15.10 ASIN of a floating-point argument: its arcsine in radians.</summary>
    /// <param name="x">Argument-1: the sine, from -1 to +1.</param>
    [GeneratedCodeCallable]
    public static double Asin(double x) => Math.Asin(x);     // §2023:15.10.4 RV1: arcsin in [−π/2, π/2]

    /// <summary>§2023:15.10 ASIN of an exact argument: past |x| = ½ it is ±(π/2 − arccos |x|) over the exact 1 − |x|
    /// (<see cref="AcosOfMagnitude"/>). <c>null</c> = rejected by §2023:15.10.3 r2.</summary>
    /// <param name="x">Argument-1: the sine, from -1 to +1, or null when its value was refused.</param>
    [GeneratedCodeCallable]
    public static double Asin(CobolDec? x)
    {
        if (x is not { } v) return double.NaN;
        if (NumericArguments.IsBinary64(v, out double d) || Math.Abs(d) <= 0.5) return Math.Asin(d);
        double r = (QuarterTurnReduction.HalfPiHi - AcosOfMagnitude(v)) + QuarterTurnReduction.HalfPiLo;
        return v.Sig > 0 ? r : -r;
    }

    /// <summary>§2023:15.10 ASIN of an exact argument of any form (<see cref="NumericArguments.OfExact"/>). <c>null</c> = rejected by §2023:15.10.3 r2.</summary>
    /// <param name="x">Argument-1: the sine, from -1 to +1, or null when its value was refused.</param>
    [GeneratedCodeCallable]
    public static double Asin(CobolExact? x) => NumericArguments.OfExact(x, Asin, v => Asin(v), (v, scale) => AsinWide(v, scale));

    /// <summary>§2023:15.10 ASIN of an exact wide argument. <c>null</c> = rejected by §2023:15.10.3 r2.</summary>
    /// <param name="x">Argument-1: the sine, unscaled, or null when its value was refused.</param>
    /// <param name="scale">The number of fraction digits of the argument; below zero for the positions of a trailing
    /// P.</param>
    [GeneratedCodeCallable]
    public static double AsinWide(CobolWide? x, int scale)
    {
        if (x is not { } v) return double.NaN;
        if (NumericArguments.IsBinary64(v, scale, out double d) || Math.Abs(d) <= 0.5) return Math.Asin(d);
        double r = (QuarterTurnReduction.HalfPiHi - AcosOfMagnitudeWide(v, scale)) + QuarterTurnReduction.HalfPiLo;
        return v.Sign > 0 ? r : -r;
    }

    private const double QuarterPi = Math.PI / 4;

    // ── ACOS ──────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>§2023:15.8 ACOS of a floating-point argument: its arccosine in radians.</summary>
    /// <param name="x">Argument-1: the cosine, from -1 to +1.</param>
    [GeneratedCodeCallable]
    public static double Acos(double x) => Math.Acos(x);     // §2023:15.8.4 RV1: arccos in [0, π]

    /// <summary>§2023:15.8 ACOS of an exact argument: past |x| = ½ it is 2·asin(√((1 − |x|)/2)) (π minus that for a
    /// negative x) over the exact 1 − |x|: at ±1 the arccosine is ill-conditioned, and ACOS(1 − 10^−26) is
    /// 1.414·10^−13, where the arccosine of its binary64, 1.0, is 0. <c>null</c> = rejected by §2023:15.8.3 r2.</summary>
    /// <param name="x">Argument-1: the cosine, from -1 to +1, or null when its value was refused.</param>
    [GeneratedCodeCallable]
    public static double Acos(CobolDec? x)
    {
        if (x is not { } v) return double.NaN;
        if (NumericArguments.IsBinary64(v, out double d) || Math.Abs(d) <= 0.5) return Math.Acos(d);
        double fromOne = AcosOfMagnitude(v);
        return v.Sig > 0 ? fromOne : (PiHi - fromOne) + PiLo;
    }

    /// <summary>§2023:15.8 ACOS of an exact argument of any form (<see cref="NumericArguments.OfExact"/>). <c>null</c> = rejected by §2023:15.8.3 r2.</summary>
    /// <param name="x">Argument-1: the cosine, from -1 to +1, or null when its value was refused.</param>
    [GeneratedCodeCallable]
    public static double Acos(CobolExact? x) => NumericArguments.OfExact(x, Acos, v => Acos(v), (v, scale) => AcosWide(v, scale));

    /// <summary>§2023:15.8 ACOS of an exact wide argument (<see cref="Acos(CobolDec?)"/>'s half-angle identity over the exact wide
    /// 1 − |x|). <c>null</c> = rejected by §2023:15.8.3 r2.</summary>
    /// <param name="x">Argument-1: the cosine, unscaled, or null when its value was refused.</param>
    /// <param name="scale">The number of fraction digits of the argument; below zero for the positions of a trailing
    /// P.</param>
    [GeneratedCodeCallable]
    public static double AcosWide(CobolWide? x, int scale)
    {
        if (x is not { } v) return double.NaN;
        if (NumericArguments.IsBinary64(v, scale, out double d) || Math.Abs(d) <= 0.5) return Math.Acos(d);
        double fromOne = AcosOfMagnitudeWide(v, scale);
        return v.Sign > 0 ? fromOne : (PiHi - fromOne) + PiLo;
    }

    /// <summary>arccos |x| for ½ &lt; |x| ≤ 1 as 2·asin(√((1 − |x|)/2)), with 1 − |x| formed on the exact carrier:
    /// the half-angle identity, well conditioned in 1 − |x| where arccos is not in x.</summary>
    private static double AcosOfMagnitude(CobolDec v) =>
        AcosOfGap(CobolDec.Sub(NumericArguments.OneDec, v with { Sig = Int128.Abs(v.Sig) }, CobolRounding.NearestEven).ToDouble());

    private static double AcosOfMagnitudeWide(CobolWide v, int scale) =>
        AcosOfGap(CobolWide.Sub(CobolWide.Up(NumericArguments.OneWide, scale), CobolWide.Abs(v)).ToDouble(scale));

    /// <summary>arccos of the magnitude 1 − <paramref name="fromOne"/> as 2·asin(√(fromOne/2)): the half-angle identity over the
    /// gap to 1, which <paramref name="fromOne"/> carries at binary64's relative precision (formed on the exact carrier).</summary>
    private static double AcosOfGap(double fromOne) => 2 * Math.Asin(Math.Sqrt(fromOne / 2));

    /// <summary>π as a double-double.</summary>
    private const double PiHi = Math.PI, PiLo = 1.2246467991473532e-16;

    // ── ATAN ──────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>§2023:15.11 ATAN of a floating-point argument: its arctangent in radians.</summary>
    /// <param name="x">Argument-1: the tangent.</param>
    [GeneratedCodeCallable]
    public static double Atan(double x) => NumericResults.Returned(Math.Atan(x), "ATAN", "§2023:15.11.4 RV1");     // §2023:15.11: arctan in (−π/2, π/2)
}
