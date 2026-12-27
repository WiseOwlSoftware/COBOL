// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Intrinsics;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The check of a returned value (<c>NumericResults.NoReturnedValue</c>) on every carrier: §2023:15.3 sets EC-ARGUMENT-FUNCTION
/// for "an incorrect value for that argument or for the returned value", §2014:15.3 and §2002:15.2 for the argument alone. An infinity
/// or a NaN is the only argument for which these functions have no value.
/// </summary>
public sealed class ReturnedValueCheckTests
{
    private const double Inf = double.PositiveInfinity, NaN = double.NaN;
    private static readonly DecArithmetic Sdidi = DecArithmetic.Sdidi(CobolRounding.NearestAwayFromZero);

    private static CobolDec Dec(double v) => CobolDec.FromBinary64(v, CobolRounding.NearestAwayFromZero);
    private static CobolExact Exact(double v) => CobolExact.FromBinary64(v);

    /// <summary>Each function's bodies: its name, whether an infinity has no value too (a NaN never has one), and the body as a binary64.</summary>
    private static readonly (string Function, bool None, Func<double, double> Body)[] Bodies =
    [
        ("SIN", true, TrigonometricFunctions.Sin), ("SIN of an SDIDI", true, v => TrigonometricFunctions.Sin(Dec(v))), ("SIN of an exact value", true, v => TrigonometricFunctions.Sin(Exact(v))),
        ("COS", true, TrigonometricFunctions.Cos), ("COS of an SDIDI", true, v => TrigonometricFunctions.Cos(Dec(v))), ("COS of an exact value", true, v => TrigonometricFunctions.Cos(Exact(v))),
        ("TAN", true, TrigonometricFunctions.Tan), ("TAN of an SDIDI", true, v => TrigonometricFunctions.Tan(Dec(v))), ("TAN of an exact value", true, v => TrigonometricFunctions.Tan(Exact(v))),
        ("ATAN", false, TrigonometricFunctions.Atan),
        ("INTEGER", true, NumericFunctions.FloorReal), ("INTEGER of an SDIDI", true, v => NumericFunctions.FloorDec(Dec(v)).ToDouble()),
        ("INTEGER of an exact value", true, v => NumericFunctions.FloorExact(Exact(v)).Image.ToDouble()),
        ("INTEGER-PART", true, NumericFunctions.TruncateReal), ("INTEGER-PART of an SDIDI", true, v => NumericFunctions.TruncDec(Sdidi, Dec(v)).ToDouble()),
        ("INTEGER-PART of an exact value", true, v => NumericFunctions.TruncateExact(Exact(v)).Image.ToDouble()),
        ("FRACTION-PART", true, NumericFunctions.FractionPartReal), ("FRACTION-PART of an SDIDI", true, v => NumericFunctions.FractionPartDec(Sdidi, Dec(v)).ToDouble()),
        ("FRACTION-PART of an exact value", true, v => NumericFunctions.FractionPartExact(CobolRounding.NearestAwayFromZero, Exact(v)).Image.ToDouble()),
        ("REM", true, v => NumericFunctions.RemReal(v, 3)), ("REM of an SDIDI", true, v => NumericFunctions.RemDec(Sdidi, Dec(v), Dec(3)).ToDouble()),
        ("REM of an exact value", true, v => NumericFunctions.RemWhole(Exact(v), Exact(3)).Image.ToDouble()),
        ("ABS", false, NumericFunctions.AbsReal), ("ABS of an SDIDI", false, v => NumericFunctions.AbsDec(Dec(v)).ToDouble()),
        ("ABS of an exact value", false, v => NumericFunctions.AbsExact(Exact(v)).Image.ToDouble()),
        ("SIGN", false, v => NumericFunctions.SignOfReal(v)), ("SIGN of an SDIDI", false, v => NumericFunctions.SignDec(Dec(v))),
        ("SIGN of an exact value", false, v => NumericFunctions.SignExact(Exact(v))),
    ];

    public static TheoryData<string> Functions => [.. Bodies.Select(b => b.Function)];

    private static T At<T>(int edition, bool checkedArguments, Func<T> body)
    {
        var unit = RunUnit.Current;
        var (running, armed) = (unit.Modules.Running, unit.Exceptions.IsChecked(CheckedCondition.ArgumentFunction));
        unit.Modules.Running = new ActivationContext(null, edition, 0, false);
        unit.Exceptions.SetChecking(CheckedCondition.ArgumentFunction, checkedArguments);
        try { return body(); }
        finally
        {
            unit.Modules.Running = running;
            unit.Exceptions.SetChecking(CheckedCondition.ArgumentFunction, armed);
        }
    }

    [Theory, MemberData(nameof(Functions))]
    public void At2023_AnArgumentWithoutAValue_IsAnArgumentError(string function)
    {
        var (_, none, body) = Bodies.Single(b => b.Function == function);
        foreach (double v in none ? new[] { Inf, -Inf, NaN } : [NaN])
        {
            var x = Assert.Throws<CobolFatalException>(() => At(2023, checkedArguments: true, () => body(v)));
            Assert.Equal("EC-ARGUMENT-FUNCTION", x.EcName);
            Assert.Contains(function.Split(' ')[0], x.Message);
            Assert.Equal(0, At(2023, checkedArguments: false, () => body(v)));   // docs/conformance DOC-A.1-90
        }
    }

    [Theory, MemberData(nameof(Functions))]
    public void Below2023_ItRaisesNothing_AndTheValueIsNotReplaced(string function)
    {
        var (_, none, body) = Bodies.Single(b => b.Function == function);
        foreach (int edition in new[] { 2002, 2014 })
            foreach (double v in none ? new[] { Inf, NaN } : [NaN])
                Assert.True(!double.IsFinite(At(edition, checkedArguments: true, () => body(v))) || function.StartsWith("SIGN", StringComparison.Ordinal));
    }

    [Theory, MemberData(nameof(Functions))]
    public void AFiniteArgument_AndAnInfinityWithAValue_RaiseNothing(string function)
    {
        var (_, none, body) = Bodies.Single(b => b.Function == function);
        Assert.True(double.IsFinite(At(2023, checkedArguments: true, () => body(-2.5))));
        if (!none) Assert.True(At(2023, checkedArguments: true, () => body(Inf)) > 0);   // half of pi, the infinity, 1
    }

    /// <summary>"The value of argument-1 shall be zero or positive" (§2023:15.84.3 AR2) and "greater than or equal to zero" (§2023:15.9.3 AR2): a
    /// NaN is neither, on the SDIDI as on binary64, at every edition that has the condition.</summary>
    [Theory, InlineData(2014), InlineData(2023)]
    public void AStandardDecimalNaN_BreaksTheArgumentRuleOfSqrtAndAnnuity(int edition)
    {
        Assert.Throws<CobolFatalException>(() => At(edition, checkedArguments: true, () => NumericFunctions.SqrtDec(Sdidi, CobolDec.NaN)));
        Assert.Throws<CobolFatalException>(() => At(edition, checkedArguments: true, () => FinancialFunctions.AnnuityDec(Sdidi, CobolDec.NaN, CobolDec.From(3, 0))));
    }
}
