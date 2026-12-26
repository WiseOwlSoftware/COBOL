// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// ⛔ THE ILL-CONDITIONED BINARY64-FAMILY BODIES ON THE EXACT WIDE INTERMEDIATE: SIN, COS, TAN, LOG, LOG10,
/// ACOS, ASIN, EXP and EXP10 of an argument expression whose exact value passes the <see cref="Int128"/> carrier (a nested product of 39 to
/// 77 digits, <see cref="CobolWide"/>). They are the exact-intake overloads of <c>CobolIntrinsics.Float.cs</c> on the wider carrier,
/// with the same contracts and the same domain screen.
/// <para>WHY THEY EXIST. §2023:15.82.4 RV1 / §2023:15.20.4 RV1 / §2023:15.89.4 RV1 return an approximation of the sine / cosine / tangent OF
/// argument-1, and argument-1 is the exact value its expression has. The argument must not arrive as the 34-digit round-to-odd
/// image of that value, because the image of a 39-digit product is some 999 radians from the product: <c>FUNCTION SIN (BIG * BIG *
/// K3)</c> of 18-, 18- and 3-digit items printed the sine of the image. LOG, LOG10, ACOS and ASIN are ill-conditioned at 1 and
/// ±1 exactly as they are for an SDIDI, and a wide value can sit 10^−25 from 1 where the image's 10^−34 rounding is the whole
/// answer. So each body forms, on the exact wide value, the quantity its function is well conditioned in (the quadrant and
/// residue about the nearest multiple of π/2, x − 1, 1 − |x|) and narrows only that.</para>
/// <para>EXP and EXP10 are here for the value alone: a wide argument's image is within 10^−34 relative of it, which their condition
/// number (at most 709) keeps far below binary64's error, so they evaluate the image; but the image of a value that IS a binary64
/// is none, and that value has the binary64 body's result (<see cref="IsBinary64(CobolWide, int, out double)"/>). SQRT is NOT here:
/// it narrows every argument to the binary64 nearest it.</para>
/// </summary>
public static partial class CobolIntrinsics
{
    /// <summary>§2023:15.82 SIN of an exact wide argument: sin(q·π/2 + r) over the residue r of the 39-to-77-digit magnitude itself
    /// (<see cref="ReduceQuarterTurns(CobolWide, int)"/>); below π/4 the double body.</summary>
    [GeneratedCodeCallable]
    public static double SinWide(CobolWide x, int scale)
    {
        return NumericArguments.IsBinary64(x, scale, out double d) || Math.Abs(d) <= QuarterPi ? Math.Sin(d) : SinReduced(ReduceQuarterTurns(x, scale), x.Sign < 0);
    }

    /// <summary>§2023:15.20 COS of an exact wide argument.</summary>
    [GeneratedCodeCallable]
    public static double CosWide(CobolWide x, int scale)
    {
        return NumericArguments.IsBinary64(x, scale, out double d) || Math.Abs(d) <= QuarterPi ? Math.Cos(d) : CosReduced(ReduceQuarterTurns(x, scale));
    }

    /// <summary>§2023:15.89 TAN of an exact wide argument.</summary>
    [GeneratedCodeCallable]
    public static double TanWide(CobolWide x, int scale)
    {
        return NumericArguments.IsBinary64(x, scale, out double d) || Math.Abs(d) <= QuarterPi ? Math.Tan(d) : TanReduced(ReduceQuarterTurns(x, scale), x.Sign < 0);
    }

    /// <summary>§2023:15.8 ACOS of an exact wide argument (<see cref="Acos(CobolDec?)"/>'s half-angle identity over the EXACT wide
    /// 1 − |x|). <c>null</c> = rejected by §2023:15.8.3 r2.</summary>
    [GeneratedCodeCallable]
    public static double AcosWide(CobolWide? x, int scale)
    {
        if (x is not { } v) return double.NaN;
        if (NumericArguments.IsBinary64(v, scale, out double d) || Math.Abs(d) <= 0.5) return Math.Acos(d);
        double fromOne = AcosOfMagnitudeWide(v, scale);
        return v.Sign > 0 ? fromOne : (PiHi - fromOne) + PiLo;
    }

    /// <summary>§2023:15.10 ASIN of an exact wide argument. <c>null</c> = rejected by §2023:15.10.3 r2.</summary>
    [GeneratedCodeCallable]
    public static double AsinWide(CobolWide? x, int scale)
    {
        if (x is not { } v) return double.NaN;
        if (NumericArguments.IsBinary64(v, scale, out double d) || Math.Abs(d) <= 0.5) return Math.Asin(d);
        double r = (HalfPiHi - AcosOfMagnitudeWide(v, scale)) + HalfPiLo;
        return v.Sign > 0 ? r : -r;
    }

    private static double AcosOfMagnitudeWide(CobolWide v, int scale) =>
        AcosOfGap(CobolWide.Sub(CobolWide.Up(NumericArguments.OneWide, scale), CobolWide.Abs(v)).ToDouble(scale));
}
