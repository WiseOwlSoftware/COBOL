// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// Family F1 — the floating-point math intrinsics (ISO §15; WISEOWL_COBOL_INTRINSICS deep-dive D1: these compute in
/// <see cref="double"/> under the §2023:15.4.1 native-arithmetic license — "the value returned is an implementor-defined
/// approximation of the value of [the equivalent arithmetic] expression"). Out-of-domain arguments produce NaN here
/// and become the EC-ARGUMENT-FUNCTION default result 0 in <see cref="NumericResults.RealResult"/> (§2023:15.3).
/// <para><b>Standard arithmetic (ISO §2023:15.4.1, P10 Step 12).</b> The trig/log/SQRT/E/PI rows stay conforming under
/// ARITHMETIC IS STANDARD / STANDARD-DECIMAL: their returned-value rules are prose approximations, NOT equivalent
/// arithmetic expressions, so the value is implementor-defined in EVERY mode (§2023:15.4.1 last paragraph), and a
/// double result entering a standard-decimal expression converts through the one §2023:8.8.1.5.2 GR1 operand
/// conversion (<c>CobolDec.FromApproximation</c>). ANNUITY / PRESENT-VALUE / VARIANCE / STANDARD-DEVIATION carry
/// EAEs with inexact divisions that §2023:15.4.1 r1 requires be evaluated in SDIDI form — under the standard modes they
/// never reach this file: <c>IntrinsicRenderer.RenderDec</c> evaluates them on their <c>…Dec</c> bodies.</para>
/// </summary>
public static partial class CobolIntrinsics
{
    // ── Trigonometric / logarithmic (each returns the §15.x.4 equivalent-expression value) ────────────────────
    // ⛔ NO DOMAIN TEST IN ANY BODY BELOW. ACOS / ASIN / SQRT / LOG / LOG10 carry §15.x.3 rule-2 VALUE domains and
    // every one is decided by the screen above, on the exact operand, before the value reaches the body
    // (IntrinsicRenderer.FloatBody applies it from the catalog row's Domain column). A second test here, on the
    // double, would be a partial copy — and for a legal argument rounded onto a bound it would
    // raise where the rule does not.
    [GeneratedCodeCallable]
    public static double Acos(double x) => Math.Acos(x);     // §2023:15.8.4 RV1 — arccos in [0, π]
    [GeneratedCodeCallable]
    public static double Asin(double x) => Math.Asin(x);     // §2023:15.10.4 RV1 — arcsin in [−π/2, π/2]
    [GeneratedCodeCallable]
    public static double Atan(double x) => NumericResults.Returned(Math.Atan(x), "ATAN", "§2023:15.11.4 RV1");     // §2023:15.11 — arctan in (−π/2, π/2)
    [GeneratedCodeCallable]
    public static double Cos(double x) => NumericResults.Returned(Math.Cos(x), "COS", "§2023:15.20.4 RV1");       // §2023:15.20
    [GeneratedCodeCallable]
    public static double Sin(double x) => NumericResults.Returned(Math.Sin(x), "SIN", "§2023:15.82.4 RV1");       // §2023:15.82
    [GeneratedCodeCallable]
    public static double Tan(double x) => NumericResults.Returned(Math.Tan(x), "TAN", "§2023:15.89.4 RV1");       // §2023:15.89

    /// <summary>§2023:15.8 ACOS of an exact argument: past |x| = ½ it is 2·asin(√((1 − |x|)/2)) (π minus that for a
    /// negative x) over the EXACT 1 − |x| — at ±1 the arccosine is ill-conditioned, and ACOS(1 − 10^−26) is
    /// 1.414·10^−13, where the arccosine of its binary64, 1.0, is 0. <c>null</c> = rejected by §2023:15.8.3 r2.</summary>
    [GeneratedCodeCallable]
    public static double Acos(CobolDec? x)
    {
        if (x is not { } v) return double.NaN;
        if (NumericArguments.IsBinary64(v, out double d) || Math.Abs(d) <= 0.5) return Math.Acos(d);
        double fromOne = AcosOfMagnitude(v);
        return v.Sig > 0 ? fromOne : (PiHi - fromOne) + PiLo;
    }

    /// <summary>§2023:15.10 ASIN of an exact argument: past |x| = ½ it is ±(π/2 − arccos |x|) over the EXACT 1 − |x|
    /// (<see cref="AcosOfMagnitude"/>). <c>null</c> = rejected by §2023:15.10.3 r2.</summary>
    [GeneratedCodeCallable]
    public static double Asin(CobolDec? x)
    {
        if (x is not { } v) return double.NaN;
        if (NumericArguments.IsBinary64(v, out double d) || Math.Abs(d) <= 0.5) return Math.Asin(d);
        double r = (HalfPiHi - AcosOfMagnitude(v)) + HalfPiLo;
        return v.Sig > 0 ? r : -r;
    }

    /// <summary>arccos |x| for ½ &lt; |x| ≤ 1 as 2·asin(√((1 − |x|)/2)), with 1 − |x| formed on the EXACT carrier —
    /// the half-angle identity, well conditioned in 1 − |x| where arccos is not in x.</summary>
    private static double AcosOfMagnitude(CobolDec v) =>
        AcosOfGap(CobolDec.Sub(NumericArguments.OneDec, v with { Sig = Int128.Abs(v.Sig) }, CobolRounding.NearestEven).ToDouble());

    /// <summary>arccos of the magnitude 1 − <paramref name="fromOne"/> as 2·asin(√(fromOne/2)) — the half-angle identity over the
    /// gap to 1, which <paramref name="fromOne"/> carries at binary64's RELATIVE precision (formed on the exact carrier).</summary>
    private static double AcosOfGap(double fromOne) => 2 * Math.Asin(Math.Sqrt(fromOne / 2));

    /// <summary>§2023:15.82 SIN of an exact argument: sin(q·π/2 + r) by quadrant over the residue r formed EXACTLY
    /// (<see cref="ReduceQuarterTurns"/>) — sin(10^400) is an ordinary value in [−1, +1], not sin(+∞), sin(10^40) is
    /// sin of 10^40, not of the binary64 nearest it, and sin(3.14159265358979323) is the 8.46·10^−18 its residue
    /// makes it.</summary>
    [GeneratedCodeCallable]
    public static double Sin(CobolDec x)
    {
        if (NumericArguments.IsBinary64(x, out double d) || Math.Abs(d) <= QuarterPi) return Sin(d);
        return SinReduced(ReduceQuarterTurns(x), x.Sig < 0);
    }

    /// <summary>sin of an argument already reduced to quadrant and residue (<see cref="ReduceQuarterTurns"/>), the argument's
    /// sign applied by the function's parity — the one place SIN's quadrant rule is written, for every carrier.</summary>
    private static double SinReduced((int Quadrant, double Hi, double Lo) r, bool negative)
    {
        double v = (r.Quadrant & 1) == 0 ? SinDd(r.Hi, r.Lo) : CosDd(r.Hi, r.Lo);
        return (r.Quadrant >= 2) != negative ? -v : v;                 // sin(x + π) = −sin x; sin is odd
    }

    /// <summary>§2023:15.20 COS of an exact argument (<see cref="ReduceQuarterTurns"/>).</summary>
    [GeneratedCodeCallable]
    public static double Cos(CobolDec x)
    {
        if (NumericArguments.IsBinary64(x, out double d) || Math.Abs(d) <= QuarterPi) return Cos(d);
        return CosReduced(ReduceQuarterTurns(x));
    }

    /// <summary>cos of an argument already reduced to quadrant and residue — even, so the magnitude decides.</summary>
    private static double CosReduced((int Quadrant, double Hi, double Lo) r) => r.Quadrant switch
    {
        0 => CosDd(r.Hi, r.Lo),
        1 => -SinDd(r.Hi, r.Lo),
        2 => -CosDd(r.Hi, r.Lo),
        _ => SinDd(r.Hi, r.Lo),
    };

    /// <summary>§2023:15.89 TAN of an exact argument: tan r in an even quadrant, −cot r in an odd one — TAN of an argument
    /// just below π/2 is the reciprocal of its residue, not tan of the binary64 nearest π/2
    /// (<see cref="ReduceQuarterTurns"/>).</summary>
    [GeneratedCodeCallable]
    public static double Tan(CobolDec x)
    {
        if (NumericArguments.IsBinary64(x, out double d) || Math.Abs(d) <= QuarterPi) return Tan(d);
        return TanReduced(ReduceQuarterTurns(x), x.Sig < 0);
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

    /// <summary>sin(hi + lo) to first order in lo (|lo| ≤ 2^−53·|hi|).</summary>
    private static double SinDd(double hi, double lo) => Math.Sin(hi) + lo * Math.Cos(hi);

    /// <summary>cos(hi + lo) to first order in lo.</summary>
    private static double CosDd(double hi, double lo) => Math.Cos(hi) - lo * Math.Sin(hi);

    private const double QuarterPi = Math.PI / 4;

    /// <summary>π as a double-double.</summary>
    private const double PiHi = Math.PI, PiLo = 1.2246467991473532e-16;
}
