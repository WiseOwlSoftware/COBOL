// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Intrinsics;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A WHOLE-RANGE float body takes an SDIDI argument UNNARROWED, and its domain is still the ONE screen's.
/// The SDIDI reaches 10^±6144 (ISO §2023:8.8.1.5.2) and binary64 does not, so narrowing before the body would answer
/// LOG10(10^−400) with log10(+0.0) and SIN(10^400) with sin(+∞) — the §2023:15.56.4 RV1 / §2023:15.82.4 RV1 returned value is the
/// approximation of the function OF ARGUMENT-1, not of a substitute.
/// </summary>
/// <remarks>
/// The values are pinned against an independent oracle (Python <c>decimal</c> with π to 6400 digits).
/// </remarks>
public sealed class WholeRangeBodiesDriftTests
{
    private static CobolDec Pow10(int e) => new(1, e);

    private static void UnderChecking(bool on, Action body)
    {
        bool saved = RunUnit.Current.Exceptions.IsChecked(CheckedCondition.ArgumentFunction);
        RunUnit.Current.Exceptions.SetChecking(CheckedCondition.ArgumentFunction, on);
        try { body(); }
        finally { RunUnit.Current.Exceptions.SetChecking(CheckedCondition.ArgumentFunction, saved); }
    }

    [Fact]
    public void LogFamily_OutsideBinary64_AnswersForTheRealArgument()
    {
        Assert.Equal(0.0, Pow10(-400).ToDouble());                           // the substitute the old lane used
        Assert.Equal(-400.0, NumericFunctions.Log10(Pow10(-400)));
        Assert.Equal(400.0, NumericFunctions.Log10(Pow10(400)));
        Assert.Equal(-400 * Math.Log(10), NumericFunctions.Log(Pow10(-400)), 10);
        Assert.Equal(1e-200, NumericFunctions.Sqrt(Pow10(-400)), 1e-214);
        Assert.Equal(1e200, NumericFunctions.Sqrt(Pow10(400)) / 1.0, 1e186);
        // Inside the range the overloads ARE the double bodies.
        Assert.Equal(Math.Log10(123.5), NumericFunctions.Log10(new CobolDec(1235, -1)));
        Assert.Equal(NumericFunctions.Sqrt(2.0), NumericFunctions.Sqrt(new CobolDec(2, 0)));
        Assert.True(double.IsNaN(NumericFunctions.Log10((CobolDec?)null)));      // a rejected argument
    }

    [Fact]
    public void Trig_ReducesTheExactArgumentModuloTwoPi()
    {
        // Oracle: x mod 2π centred on [−π, π) by an independent Python decimal computation (prec 6400, π by Machin).
        Assert.Equal(-0.9985382319830978, TrigonometricFunctions.Sin(Pow10(400)), 1e-14);
        Assert.Equal(-0.054049970102390536, TrigonometricFunctions.Cos(Pow10(400)), 1e-14);
        Assert.Equal(18.474353086440175, TrigonometricFunctions.Tan(Pow10(400)), 1e-11);
        Assert.Equal(0.9985382319830978, TrigonometricFunctions.Sin(new CobolDec(-1, 400)), 1e-14);   // odd
        Assert.Equal(-0.5696334009536362, TrigonometricFunctions.Sin(Pow10(40)), 1e-14);              // inside binary64
        Assert.Equal(0.9168078385445297, TrigonometricFunctions.Sin(Pow10(6144)), 1e-14);             // the SDIDI's top place
        Assert.Equal(-0.8296453523350967, TrigonometricFunctions.Cos(                                  // its largest value
            new CobolDec(Int128.Parse("9999999999999999999999999999999999"), 6111)), 1e-14);
        Assert.Equal(-0.06632189735120068, TrigonometricFunctions.Sin(new CobolDec(125, -1)), 1e-15);  // a negative Exp
        Assert.Equal(0.22506860600748407, TrigonometricFunctions.Sin(                                  // 34 digits, Exp −10
            new CobolDec(Int128.Parse("1234567890123456789012345678901234"), -10)), 1e-14);
        Assert.Equal(Math.Sin(0.5), TrigonometricFunctions.Sin(new CobolDec(5, -1)));                  // below π/4: the double body
    }

    /// <summary>⛔ Every EXACT-INTAKE arm, each against an independent oracle — Python
    /// <c>decimal</c> at 140 digits, π by Machin — to within two binary64 ulps. The rows sit where each body is
    /// ILL-CONDITIONED (sin / cos / tan within 10^−18 … 10^−34 of a multiple of π/2, in all four quadrants and both
    /// signs; LOG / LOG10 at 1 ± 10^−26; ACOS / ASIN at ±(1 − 10^−26); EXP / EXP10 at |x| ≈ 700 / 22), where
    /// narrowing the argument first would answer 1.22·10^−16 for 8.46·10^−18, 0 for 10^−26, 0 for 1.414·10^−13 and be
    /// 150 ulps off — plus ordinary arguments, so the reduced path is pinned, not the double body.</summary>
    [Theory]
    [InlineData("Sin", "314159265358979323", -17, 8.462643383279504e-18)]
    [InlineData("Sin", "-314159265358979323", -17, -8.462643383279504e-18)]
    [InlineData("Sin", "3141592653589793238462643383279503", -33, -1.158028306006249e-34)]
    [InlineData("Cos", "1570796326794896619231321691639", -30, 7.514420985846997e-31)]
    [InlineData("Tan", "1570796326794896619231321691639", -30, 1.3307745225925532e+30)]
    [InlineData("Tan", "-1570796326794896619231321691639", -30, -1.3307745225925532e+30)]
    [InlineData("Sin", "4712388980384689857693965074919", -30, -1.0)]
    [InlineData("Cos", "4712388980384689857693965074919", -30, -2.5432629575409906e-31)]
    [InlineData("Tan", "4712388980384689857693965074919", -30, 3.931956768508404e+30)]
    [InlineData("Cos", "6283185307179586476925286766559", -30, 1.0)]
    [InlineData("Sin", "6283185307179586476925286766559", -30, -5.7683943387987505e-33)]
    [InlineData("Sin", "1", 0, 0.8414709848078965)]
    [InlineData("Cos", "1", 0, 0.5403023058681398)]
    [InlineData("Tan", "1", 0, 1.5574077246549023)]
    [InlineData("Sin", "2", 0, 0.9092974268256817)]
    [InlineData("Cos", "3", 0, -0.9899924966004454)]
    [InlineData("Tan", "5", 0, -3.380515006246586)]
    [InlineData("Sin", "-4", 0, 0.7568024953079282)]
    [InlineData("Sin", "12345678901234567", 0, 0.31833323676993)]
    [InlineData("Cos", "12345678901234567", 0, -0.9479788765408118)]
    [InlineData("Tan", "12345678901234567", 0, -0.3358020359393792)]
    [InlineData("Sin", "1", 30, -0.09011690191213806)]
    [InlineData("Cos", "1", 30, -0.9959311944053957)]
    [InlineData("Tan", "1", 30, 0.09048506806330217)]
    [InlineData("Log", "100000000000000000000000001", -26, 1e-26)]
    [InlineData("Log", "99999999999999999999999999", -26, -1e-26)]
    [InlineData("Log10", "100000000000000000000000001", -26, 4.3429448190325184e-27)]
    [InlineData("Log", "125", -2, 0.22314355131420976)]
    [InlineData("Log10", "7", -1, -0.15490195998574316)]
    [InlineData("Acos", "99999999999999999999999999", -26, 1.414213562373095e-13)]
    [InlineData("Acos", "-99999999999999999999999999", -26, 3.141592653589652)]
    [InlineData("Acos", "75", -2, 0.7227342478134157)]
    [InlineData("Acos", "-6", -1, 2.214297435588181)]
    [InlineData("Asin", "99999999999999999999999999", -26, 1.5707963267947551)]
    [InlineData("Asin", "-99999999999999999999999999", -26, -1.5707963267947551)]
    [InlineData("Asin", "75", -2, 0.848062078981481)]
    [InlineData("Exp", "700123456789012345678901234567", -27, 1.1475032771153836e+304)]
    [InlineData("Exp", "-700123456789012345678901234567", -27, 8.714572062171533e-305)]
    [InlineData("Exp", "25", -1, 12.182493960703473)]
    [InlineData("Exp", "-55", -1, 0.004086771438464067)]
    [InlineData("Exp10", "221234567890123456789012345678", -28, 1.3287913398290713e+22)]
    [InlineData("Exp10", "-221234567890123456789012345678", -28, 7.525636042515409e-23)]
    [InlineData("Exp10", "3", 0, 1000.0)]
    public void EveryExactIntakeArm_AnswersForTheExactArgument(string method, string sig, int exp, double expected)
    {
        var x = new CobolDec(Int128.Parse(sig), exp);
        double actual = method switch
        {
            "Sin" => TrigonometricFunctions.Sin(x),
            "Cos" => TrigonometricFunctions.Cos(x),
            "Tan" => TrigonometricFunctions.Tan(x),
            "Log" => NumericFunctions.Log((CobolDec?)x),
            "Log10" => NumericFunctions.Log10((CobolDec?)x),
            "Acos" => TrigonometricFunctions.Acos((CobolDec?)x),
            "Asin" => TrigonometricFunctions.Asin((CobolDec?)x),
            "Exp" => NumericFunctions.Exp(x),
            "Exp10" => NumericFunctions.Exp10(x),
            _ => throw new ArgumentOutOfRangeException(nameof(method), method, "no such arm"),
        };
        double ulp = Math.BitIncrement(Math.Abs(expected)) - Math.Abs(expected);
        Assert.True(Math.Abs(actual - expected) <= 2 * ulp,
            $"{method}({sig}E{exp}) = {actual:R}, oracle {expected:R} ({Math.Abs(actual - expected) / ulp:F1} ulps)");
    }

    /// <summary>⛔ ONE ARGUMENT VALUE, ONE RETURNED VALUE (ISO §2023:15.4.1: "the returned value is the same for all instances
    /// of a given function … so long as the value and order of the arguments … are unchanged"): an argument that is exactly a binary64 gives the binary64 body's result on every carrier — the SDIDI, the
    /// exact wide form and the run-time-formed exact value, a floating-point item's content among them.</summary>
    [Theory]
    [InlineData("Exp", 700)]
    [InlineData("Exp10", 300)]
    [InlineData("Sin", 1000)]
    [InlineData("Cos", 1000)]
    [InlineData("Tan", 1000)]
    [InlineData("Log", 1000)]
    [InlineData("Log10", 1000)]
    [InlineData("Acos", 1)]
    [InlineData("Asin", 1)]
    [InlineData("Sqrt", 1000)]
    [InlineData("Atan", 1000)]
    public void ABinary64Value_HasOneResult_OnEveryCarrier(string method, int bound)
    {
        const int Places = 12;                                          // 2^-12 has 12 decimal places
        const int WidePlaces = 40;                                      // past the Int128 carrier
        var (binary64, sdidi, wide, exact) = Bodies(method);
        for (int i = 1; i <= 2000; i++)
        {
            double d = Math.Floor(bound * 4096.0 * i / 2000) / 4096;    // bound/2000 … bound, in 4096ths
            if (d == 0) continue;
            Int128 unscaled = (Int128)(d * 4096) * (Pow(12) / 4096);
            double expected = binary64(d);
            Assert.Equal(expected, sdidi(new CobolDec(unscaled, -Places)));
            Assert.Equal(expected, exact(CobolExact.FromBinary64(d)));
            Assert.Equal(expected, exact(CobolExact.From(unscaled, Places)));
            Assert.Equal(expected, wide(CobolWide.Up(CobolWide.From(unscaled), WidePlaces - Places), WidePlaces));
        }
    }

    private static Int128 Pow(int e) => e == 0 ? 1 : 10 * Pow(e - 1);

    private static (Func<double, double> Binary64, Func<CobolDec, double> Sdidi, Func<CobolWide, int, double> Wide, Func<CobolExact, double> Exact)
        Bodies(string method) => method switch
    {
        "Exp" => (NumericFunctions.Exp, NumericFunctions.Exp, NumericFunctions.ExpWide, NumericFunctions.Exp),
        "Exp10" => (NumericFunctions.Exp10, NumericFunctions.Exp10, NumericFunctions.Exp10Wide, NumericFunctions.Exp10),
        "Sqrt" => (NumericFunctions.Sqrt, x => NumericFunctions.Sqrt(x), (x, s) => NumericFunctions.SqrtWide(x, s), x => NumericFunctions.Sqrt(x)),
        // A wide or run-time-formed argument of ATAN is narrowed (its recipe: Binary64Intake.Doubles).
        "Atan" => (TrigonometricFunctions.Atan, x => TrigonometricFunctions.Atan(x.ToDouble()), (x, s) => TrigonometricFunctions.Atan(x.ToDouble(s)), x => TrigonometricFunctions.Atan(x.ToDouble())),
        "Sin" => (TrigonometricFunctions.Sin, TrigonometricFunctions.Sin, TrigonometricFunctions.SinWide, TrigonometricFunctions.Sin),
        "Cos" => (TrigonometricFunctions.Cos, TrigonometricFunctions.Cos, TrigonometricFunctions.CosWide, TrigonometricFunctions.Cos),
        "Tan" => (TrigonometricFunctions.Tan, TrigonometricFunctions.Tan, TrigonometricFunctions.TanWide, TrigonometricFunctions.Tan),
        "Log" => (NumericFunctions.Log, x => NumericFunctions.Log(x), (x, s) => NumericFunctions.LogWide(x, s), x => NumericFunctions.Log(x)),
        "Log10" => (NumericFunctions.Log10, x => NumericFunctions.Log10(x), (x, s) => NumericFunctions.Log10Wide(x, s), x => NumericFunctions.Log10(x)),
        "Acos" => (TrigonometricFunctions.Acos, x => TrigonometricFunctions.Acos(x), (x, s) => TrigonometricFunctions.AcosWide(x, s), x => TrigonometricFunctions.Acos(x)),
        "Asin" => (TrigonometricFunctions.Asin, x => TrigonometricFunctions.Asin(x), (x, s) => TrigonometricFunctions.AsinWide(x, s), x => TrigonometricFunctions.Asin(x)),
        _ => throw new ArgumentOutOfRangeException(nameof(method), method, "no such body"),
    };

    /// <summary>A value of the run time's form is screened on its own value: the binary64 of a float item's content, a NaN
    /// among them, and the exact value of any other.</summary>
    [Fact]
    public void TheExactScreen_IsTheOnePredicate()
    {
        static CobolExact? Screen(CobolExact x) =>
            NumericArguments.DomainExactAdmitted(x, NumericArguments.ArgumentDomain.ClosedUnit, "ACOS", "§2023:15.8.3 rule 2");
        UnderChecking(false, () =>
        {
            Assert.NotNull(Screen(CobolExact.FromBinary64(-1)));
            Assert.Null(Screen(CobolExact.FromBinary64(Math.BitIncrement(1.0))));
            Assert.Null(Screen(CobolExact.FromBinary64(double.NaN)));
            Assert.NotNull(Screen(X("1")));
            Assert.Null(Screen(X("1000000000000000000000000000000001", -33)));
            Assert.True(double.IsNaN(TrigonometricFunctions.Acos((CobolExact?)null)));
        });
        UnderChecking(true, () => Assert.Throws<CobolFatalException>(() => Screen(CobolExact.FromBinary64(2))));
    }

    /// <summary>⛔ ANNUITY's §2023:15.9.4 RV1b denominator 1 − (1 + rate)^−n, evaluated without forming 1 + rate in
    /// binary64: a rate below 2^−53 made it 1 − 1 = 0 and the value 0 where it is about 1/n.
    /// Oracle: Python <c>decimal</c> at 80 digits, to within two ulps.</summary>
    [Theory]
    [InlineData(1e-17, 12, 0.08333333333333334)]
    [InlineData(1e-20, 12, 0.08333333333333333)]
    [InlineData(1e-8, 360, 0.002777782791669667)]
    [InlineData(0.05, 10, 0.1295045749654567)]
    [InlineData(0.5, 3, 0.7105263157894737)]
    public void Annuity_KeepsATinyRate(double rate, double periods, double expected)
    {
        double actual = FinancialFunctions.Annuity(rate, periods);
        double ulp = Math.BitIncrement(expected) - expected;
        Assert.True(Math.Abs(actual - expected) <= 2 * ulp, $"ANNUITY({rate:R} {periods}) = {actual:R}, oracle {expected:R}");
    }

    private static CobolDec D(string sig, int exp = 0) => new(Int128.Parse(sig), exp);

    /// <summary>An SDIDI value's exact value, the intake the list bodies take.</summary>
    private static CobolExact X(string sig, int exp = 0) => CobolExact.FromDec(D(sig, exp));

    /// <summary>The list bodies answer for the EXACT arguments (Python <c>decimal</c> at 80 digits, <c>fractions.Fraction</c>): the
    /// narrowing body cancelled the first five to 0, and the 34-digit SDIDI body lost the last two.</summary>
    [Fact]
    public void ExactListBodies_DoNotCancelTheArgumentsLowDigits()
    {
        var mode = CobolRounding.NearestEven;
        CobolExact a = X("100000000000000001"), b = X("100000000000000002");
        Assert.Equal(0.0, StatisticalFunctions.Variance(D("100000000000000001").ToDouble(), D("100000000000000002").ToDouble()));   // the narrowing body
        Assert.Equal(0.25, StatisticalFunctions.Variance(mode, a, b));
        Assert.Equal(0.5, StatisticalFunctions.StandardDeviation(mode, a, b));
        Assert.Equal(1.0, FinancialFunctions.PresentValue(mode, X("0"), a, X("-100000000000000000")));
        Assert.Equal(2.0, FinancialFunctions.PresentValue(mode, X("5", -1), X("300000000000000003"), X("-450000000000000000")));
        UnderChecking(false, () =>                                                     // a rejected rate: the §2023:15.3 default
            Assert.Equal(0.0, FinancialFunctions.PresentValue(mode, X("-1"), a)));
        Assert.Equal(1.5555555555555556, StatisticalFunctions.Variance(mode, X("1"), X("2"), X("4")));   // 14/9
        // 31-digit items 10^30, 10^30 + 1, 10^30 + 1 have variance 2/9 (the 34-digit mean made it 0.2222223333…), and
        // PRESENT-VALUE (3, 10^33 + 1, −4·10^33) is exactly 0.25 (a 34-digit term quotient made it 0.3).
        CobolExact e30 = X("1000000000000000000000000000000"), e30p1 = X("1000000000000000000000000000001");
        Assert.Equal(2.0 / 9, StatisticalFunctions.Variance(mode, e30, e30p1, e30p1));
        Assert.Equal(0.25, FinancialFunctions.PresentValue(mode, X("3"), X("1000000000000000000000000000000001"),
            X("-4000000000000000000000000000000000")));
    }

    /// <summary>⛔ A returned value outside binary64 is the size error condition (ISO §2023:14.7.5 case
    /// 5 under CONFORMANCE.md DOC-A.1-179): ±∞ is EC-SIZE-OVERFLOW, a nonzero value rounded to zero
    /// EC-SIZE-UNDERFLOW — on the exact arm, the floating arm and a list body's narrowed result alike. A subnormal is
    /// in range, and a non-finite ARGUMENT keeps its own disposition.</summary>
    [Fact]
    public void AResultOutsideBinary64_IsTheSizeErrorCondition()
    {
        static string Ec(Action body) => Assert.Throws<CobolSizeError>(body).EcName;
        Assert.Equal("EC-SIZE-OVERFLOW", Ec(() => NumericFunctions.Exp(D("1000"))));
        Assert.Equal("EC-SIZE-UNDERFLOW", Ec(() => NumericFunctions.Exp(D("-1000"))));
        Assert.Equal("EC-SIZE-OVERFLOW", Ec(() => NumericFunctions.Exp(D("7098", -1))));      // inside the split arm
        Assert.Equal("EC-SIZE-OVERFLOW", Ec(() => NumericFunctions.Exp(Pow10(400))));         // SDIDI past binary64
        Assert.Equal("EC-SIZE-OVERFLOW", Ec(() => NumericFunctions.Exp10(D("400"))));
        Assert.Equal("EC-SIZE-UNDERFLOW", Ec(() => NumericFunctions.Exp10(D("-400"))));
        Assert.Equal("EC-SIZE-OVERFLOW", Ec(() => NumericFunctions.Exp(1000.0)));
        Assert.Equal("EC-SIZE-UNDERFLOW", Ec(() => NumericFunctions.Exp10(-400.0)));
        var twenty = Enumerable.Repeat(X("1"), 20).ToArray();                                   // Σ 10^20i, i ≤ 20
        Assert.Equal("EC-SIZE-OVERFLOW", Ec(() => FinancialFunctions.PresentValue(
            CobolRounding.NearestEven, X("-99999999999999999999", -20), twenty)));
        Assert.True(NumericFunctions.Exp(D("-740")) > 0);                                       // subnormal: in range
        Assert.Equal(8.218407461554972e+307, NumericFunctions.Exp(D("709")), 8e+293);
        Assert.True(double.IsPositiveInfinity(NumericFunctions.Exp(double.PositiveInfinity)));  // non-finite argument
        Assert.Equal(0.0, NumericFunctions.Exp(double.NegativeInfinity));
    }

    [Fact]
    public void TheNewDomainArms_TurnARejectedArgumentIntoNaN()
    {
        Assert.True(double.IsNaN(TrigonometricFunctions.Acos((CobolDec?)null)));
        Assert.True(double.IsNaN(TrigonometricFunctions.Asin((CobolDec?)null)));
        Assert.Equal(0.0, TrigonometricFunctions.Acos((CobolDec?)new CobolDec(1, 0)));                 // the bound itself
        Assert.Equal(Math.PI, TrigonometricFunctions.Acos((CobolDec?)new CobolDec(-1, 0)));
        Assert.Equal(Math.PI / 2, TrigonometricFunctions.Asin((CobolDec?)new CobolDec(1, 0)));
        Assert.Equal(0.0, NumericFunctions.Log((CobolDec?)new CobolDec(1, 0)));
    }

    [Fact]
    public void TheAdmittedScreen_IsDomainDecsPredicate()
    {
        UnderChecking(true, () =>
        {
            Assert.Equal(Pow10(-400), NumericArguments.DomainDecAdmitted(Pow10(-400), NumericArguments.ArgumentDomain.Positive, "LOG10", "§2023:15.56.3 rule 2"));
            Assert.Throws<CobolFatalException>(() => NumericArguments.DomainDecAdmitted(new CobolDec(-1, -400), NumericArguments.ArgumentDomain.NonNegative, "SQRT", "§2023:15.84.3 rule 2"));
        });
        UnderChecking(false, () =>
            Assert.Null(NumericArguments.DomainDecAdmitted(new CobolDec(0, 0), NumericArguments.ArgumentDomain.Positive, "LOG", "§2023:15.55.3 rule 2")));
    }
}
