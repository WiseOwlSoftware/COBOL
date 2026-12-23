// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// ⛔ ONE ARGUMENT VALUE, ONE RETURNED VALUE, WHATEVER CARRIES IT. "The returned value is the same for all instances of a given
/// function … so long as the value and order of the arguments … are unchanged" (§2023:15.4.1, of the standard modes of arithmetic; under native
/// arithmetic the approximation is the implementor's, and WiseOwl COBOL's keeps the same rule), so 17.25 in a FLOAT-LONG item, in a fixed-point item, written as a literal or
/// selected by MAX gives one result. A binary64 argument takes the binary64 body and an exact one the exact-intake
/// body (<c>CobolIntrinsics.Float.cs</c>, <c>CobolIntrinsics.FloatWide.cs</c>), whose last bit can be another, so two rules join them:
/// <list type="bullet">
/// <item>an exact argument whose value IS a binary64 takes the binary64 body (<see cref="IsBinary64(CobolDec, out double)"/>):
/// nothing was lost in narrowing it, which is all the exact-intake body is for;</item>
/// <item>an argument whose form only the run time knows (<see cref="CobolExact"/>, a value selected among fixed-point and
/// floating-point arguments) takes the body its value has on its own carrier (<see cref="OfExact"/>): a floating-point item's
/// content the binary64 body, never its 34-digit image, which for 1.0E300 is another angle.</item>
/// </list>
/// ATAN and SQRT need neither: they narrow every argument to the one binary64 nearest it. LOG and LOG10 need the second only:
/// about an exact x − 1 that is a binary64 their formulation is the binary64 body's.
/// </summary>
public static partial class CobolIntrinsics
{
    /// <summary>Whether x is exactly a binary64, and which. x = Sig · 10^Exp = (Sig · 5^Exp) · 2^Exp, so it is one when Sig · 5^Exp
    /// is an integer whose odd part has at most 53 bits, within the exponents a normal binary64 has.</summary>
    private static bool IsBinary64(CobolDec x, out double binary64)
    {
        binary64 = x.ToDouble();
        if (x.IsNonFinite || x.Sig == 0) return true;
        const long Limit = 1L << 53;
        UInt128 odd = (UInt128)Int128.Abs(x.Sig);
        for (int e = x.Exp; e < 0; e++)
        {
            (odd, UInt128 digit) = UInt128.DivRem(odd, 5);
            if (digit != 0) return false;
        }
        odd >>= (int)UInt128.TrailingZeroCount(odd);
        for (int e = x.Exp; e > 0; e--)
            if ((odd *= 5) > Limit) return false;
        return odd <= Limit && double.IsNormal(binary64);
    }

    /// <summary>Whether an exact wide value is exactly a binary64, and which.</summary>
    private static bool IsBinary64(CobolWide x, int scale, out double binary64)
    {
        binary64 = x.ToDouble(scale);
        return CobolExact.Compare(CobolExact.FromWide(x, scale), CobolExact.FromBinary64(binary64)) == 0;
    }

    /// <summary>The body the value of <paramref name="x"/> takes on its own carrier: <paramref name="binary64"/> for a floating-point
    /// item's content, an engine's approximation and an exact value past the wide form that is a binary64, <paramref name="sdidi"/> for a
    /// value the <see cref="Int128"/> carrier or the SDIDI holds, and <paramref name="wide"/> for one past them. A null argument was
    /// rejected by the domain screen.</summary>
    private static double OfExact(CobolExact? x, Func<double, double> binary64, Func<CobolDec, double> sdidi, Func<CobolWide, int, double> wide) =>
        x is not { } v ? double.NaN
        : v.TryBinary64(out double d) ? binary64(d)
        : v.IsBig && double.IsFinite(d = v.ToDouble()) && CobolExact.Compare(v, CobolExact.FromBinary64(d)) == 0 ? binary64(d)
        : !v.TryWide(out CobolWide w, out int scale) ? sdidi(v.Image)
        : w.TryToInt128(out Int128 unscaled) ? sdidi(CobolDec.From(unscaled, scale))
        : wide(w, scale);

    /// <summary>The SAME argument-1 domain screen as <see cref="DomainDecAdmitted"/> — one predicate, <see cref="Admits"/> — over
    /// an exact operand of any form: the admitted value itself, or <c>null</c> after the condition is raised.</summary>
    [GeneratedCodeCallable]
    public static CobolExact? DomainExactAdmitted(CobolExact value, ArgumentDomain domain, string function, string rule)
    {
        if (value.TryBinary64(out double d) ? AdmitsReal(d, domain)
            : Admits(domain, CobolExact.Compare(value, MinusOneExact), value.Sign, CobolExact.Compare(value, OneExact)))
            return value;
        DomainViolation(domain, function, rule);
        return null;
    }

    private static readonly CobolExact OneExact = CobolExact.From(1, 0);
    private static readonly CobolExact MinusOneExact = CobolExact.From(-1, 0);

    /// <summary>§2023:15.82 SIN of an exact argument of any form (<see cref="OfExact"/>).</summary>
    [GeneratedCodeCallable]
    public static double Sin(CobolExact x) => OfExact(x, Sin, Sin, SinWide);

    /// <summary>§2023:15.20 COS of an exact argument of any form (<see cref="OfExact"/>).</summary>
    [GeneratedCodeCallable]
    public static double Cos(CobolExact x) => OfExact(x, Cos, Cos, CosWide);

    /// <summary>§2023:15.89 TAN of an exact argument of any form (<see cref="OfExact"/>).</summary>
    [GeneratedCodeCallable]
    public static double Tan(CobolExact x) => OfExact(x, Tan, Tan, TanWide);

    /// <summary>§2023:15.55 LOG of an exact argument of any form (<see cref="OfExact"/>). <c>null</c> = rejected by §2023:15.55.3 r2.</summary>
    [GeneratedCodeCallable]
    public static double Log(CobolExact? x) => OfExact(x, Log, v => Log(v), (v, scale) => LogWide(v, scale));

    /// <summary>§2023:15.56 LOG10 of an exact argument of any form (<see cref="OfExact"/>). <c>null</c> = rejected by §2023:15.56.3 r2.</summary>
    [GeneratedCodeCallable]
    public static double Log10(CobolExact? x) => OfExact(x, Log10, v => Log10(v), (v, scale) => Log10Wide(v, scale));

    /// <summary>§2023:15.8 ACOS of an exact argument of any form (<see cref="OfExact"/>). <c>null</c> = rejected by §2023:15.8.3 r2.</summary>
    [GeneratedCodeCallable]
    public static double Acos(CobolExact? x) => OfExact(x, Acos, v => Acos(v), (v, scale) => AcosWide(v, scale));

    /// <summary>§2023:15.10 ASIN of an exact argument of any form (<see cref="OfExact"/>). <c>null</c> = rejected by §2023:15.10.3 r2.</summary>
    [GeneratedCodeCallable]
    public static double Asin(CobolExact? x) => OfExact(x, Asin, v => Asin(v), (v, scale) => AsinWide(v, scale));

    /// <summary>§2023:15.34 EXP of an exact argument of any form (<see cref="OfExact"/>).</summary>
    [GeneratedCodeCallable]
    public static double Exp(CobolExact x) => OfExact(x, Exp, Exp, ExpWide);

    /// <summary>§2023:15.35 EXP10 of an exact argument of any form, as <see cref="Exp(CobolExact)"/>.</summary>
    [GeneratedCodeCallable]
    public static double Exp10(CobolExact x) => OfExact(x, Exp10, Exp10, Exp10Wide);
}
