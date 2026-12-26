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
    /// <summary>§2023:15.82 SIN of an exact argument of any form (<see cref="NumericArguments.OfExact"/>).</summary>
    [GeneratedCodeCallable]
    public static double Sin(CobolExact x) => NumericArguments.OfExact(x, Sin, Sin, SinWide);

    /// <summary>§2023:15.20 COS of an exact argument of any form (<see cref="NumericArguments.OfExact"/>).</summary>
    [GeneratedCodeCallable]
    public static double Cos(CobolExact x) => NumericArguments.OfExact(x, Cos, Cos, CosWide);

    /// <summary>§2023:15.89 TAN of an exact argument of any form (<see cref="NumericArguments.OfExact"/>).</summary>
    [GeneratedCodeCallable]
    public static double Tan(CobolExact x) => NumericArguments.OfExact(x, Tan, Tan, TanWide);

    /// <summary>§2023:15.55 LOG of an exact argument of any form (<see cref="NumericArguments.OfExact"/>). <c>null</c> = rejected by §2023:15.55.3 r2.</summary>
    [GeneratedCodeCallable]
    public static double Log(CobolExact? x) => NumericArguments.OfExact(x, Log, v => Log(v), (v, scale) => LogWide(v, scale));

    /// <summary>§2023:15.56 LOG10 of an exact argument of any form (<see cref="NumericArguments.OfExact"/>). <c>null</c> = rejected by §2023:15.56.3 r2.</summary>
    [GeneratedCodeCallable]
    public static double Log10(CobolExact? x) => NumericArguments.OfExact(x, Log10, v => Log10(v), (v, scale) => Log10Wide(v, scale));

    /// <summary>§2023:15.8 ACOS of an exact argument of any form (<see cref="NumericArguments.OfExact"/>). <c>null</c> = rejected by §2023:15.8.3 r2.</summary>
    [GeneratedCodeCallable]
    public static double Acos(CobolExact? x) => NumericArguments.OfExact(x, Acos, v => Acos(v), (v, scale) => AcosWide(v, scale));

    /// <summary>§2023:15.10 ASIN of an exact argument of any form (<see cref="NumericArguments.OfExact"/>). <c>null</c> = rejected by §2023:15.10.3 r2.</summary>
    [GeneratedCodeCallable]
    public static double Asin(CobolExact? x) => NumericArguments.OfExact(x, Asin, v => Asin(v), (v, scale) => AsinWide(v, scale));

    /// <summary>§2023:15.34 EXP of an exact argument of any form (<see cref="NumericArguments.OfExact"/>).</summary>
    [GeneratedCodeCallable]
    public static double Exp(CobolExact x) => NumericArguments.OfExact(x, Exp, Exp, ExpWide);

    /// <summary>§2023:15.35 EXP10 of an exact argument of any form, as <see cref="Exp(CobolExact)"/>.</summary>
    [GeneratedCodeCallable]
    public static double Exp10(CobolExact x) => NumericArguments.OfExact(x, Exp10, Exp10, Exp10Wide);
}
