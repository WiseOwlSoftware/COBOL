// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Intrinsics;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ VARIANCE, STANDARD-DEVIATION, PRESENT-VALUE AND ANNUITY OVER A NESTED SELECTION OF A FLOAT ITEM ARE BINARY64
/// (docs/CONFORMANCE.md DOC-A.1-92b). MAX returns "the content of the argument" (§2023:15.59.4 RV1), so a float item's content may reach these
/// bodies as an exact value carrying the item's binary64 (<see cref="CobolExact.TryBinary64"/>); the body then evaluates the equivalent
/// arithmetic expression in binary64 as the float lane does for the item written directly, and the value is an approximation (the
/// floating-math family: it lands by its shortest round-trip decimal). A list of fixed-point values stays exact. The expected values are
/// Python floats.
/// </summary>
public sealed class CobolExactFloatFamilyBodiesTests
{
    private static readonly CobolRounding Away = CobolRounding.NearestAwayFromZero;
    private static CobolExact F => CobolExact.FromBinary64(0.1);
    private static CobolExact Half => CobolExact.From(5, 1);

    [Fact]
    public void Variance_AndStandardDeviation_OfABinary64Argument_AreTheBinary64Body_AsAnApproximation()
    {
        CobolExact variance = StatisticalFunctions.VarianceExact(Away, F, Half);
        Assert.True(variance.TryBinary64(out double v) && v == 0.04);
        Assert.False(variance.IsFloatContent);
        CobolExact deviation = StatisticalFunctions.StdDevExact(Away, F, Half);
        Assert.True(deviation.TryBinary64(out double s) && s == 0.2);
        Assert.False(deviation.IsFloatContent);
    }

    [Fact]
    public void Variance_OfFixedPointArguments_StaysTheExactValue()
    {
        CobolExact variance = StatisticalFunctions.VarianceExact(Away, CobolExact.From(5, 1), CobolExact.From(5, 2));
        Assert.False(variance.TryBinary64(out _));
        Assert.Equal(0, CobolDec.Compare(new CobolDec(50625, -6), variance.Image));
    }

    [Fact]
    public void PresentValue_OfABinary64RateOrAmount_IsTheBinary64Body()
    {
        // 0.1 / 1.5 + 0.5 / 1.5 ** 2 over the exact rate 0.5 and the float amount 0.1.
        CobolExact amount = FinancialFunctions.PresentValueExact(Away, Half, F, Half);
        Assert.True(amount.TryBinary64(out double a) && a == 0.28888888888888886);
        // A float rate: the discount base is the binary64 1 + 0.1.
        CobolExact rate = FinancialFunctions.PresentValueExact(Away, F, CobolExact.From(11, 1));
        Assert.True(rate.TryBinary64(out double r) && r == 11d / 10d / (1 + 0.1));
        // Fixed-point arguments: exact.
        Assert.False(FinancialFunctions.PresentValueExact(Away, Half, CobolExact.From(1, 0)).TryBinary64(out _));
    }

    [Fact]
    public void Annuity_OfABinary64Rate_IsTheBinary64Body_AndAFixedRateStaysTheSdidiValue()
    {
        CobolDec three = CobolDec.From(3, 0);
        CobolExact binary = FinancialFunctions.AnnuityExact(Away, F, three);
        Assert.True(binary.TryBinary64(out double d) && d == FinancialFunctions.Annuity(0.1, 3));
        Assert.False(binary.IsFloatContent);
        CobolExact fixedRate = FinancialFunctions.AnnuityExact(Away, CobolExact.From(1, 1), three);
        Assert.False(fixedRate.TryBinary64(out _));
        Assert.Equal(FinancialFunctions.AnnuityDec(DecArithmetic.Sdidi(Away), CobolDec.From(1, 1), three), fixedRate.Image);
    }

    /// <summary>§2023:15.4.1: under native arithmetic ANNUITY approximates the value of its expression (§2023:15.9.4 RV1b), whatever a 34-digit
    /// intermediate would lose of it. With r·n = 1 the value is r / (1 − 1/e); with r·n large, r; with r tiny and n = 12, 1/12; and 1.05 ** 1000000, which
    /// no decimal128 holds, leaves 0.05. A rate from 1E-4 up and one just below it agree with the reference.</summary>
    [Theory]
    [InlineData(1, 38, 1, 38, 1.5819767068693264244)]
    [InlineData(1, 39, 1, 39, 1.5819767068693264244)]
    [InlineData(1, 6000, 1, 6000, 1.5819767068693264244)]
    [InlineData(1, 39, 1, 45, 1)]
    [InlineData(5, 2, 1, 6, 1)]
    [InlineData(5, 2, 1, 6000, 1)]
    [InlineData(1, 5, 1, 7, 1)]
    [InlineData(1, 5, 3, 5, 1.0523965236076777958)]   // r·n = 3, past the series band
    public void Annuity_OfAnExactRate_ApproximatesTheExpressionsValue(int rate, int places, int count, int zeros, double timesRate)
    {
        CobolDec r = CobolDec.From(rate, places), n = CobolDec.From(count, -zeros);
        CobolDec value = FinancialFunctions.AnnuityExact(Away, CobolExact.FromDec(r), n).Image;
        Assert.Equal(timesRate, CobolDec.Div(value, r, Away).ToDouble(), 1e-15);
    }

    [Theory]
    [InlineData(38)]
    [InlineData(6000)]   // the square of the rate is below the decimal128 range
    public void Annuity_OfTwelvePeriodsAtATinyRate_IsATwelfth(int places) =>
        Assert.Equal(1d / 12, FinancialFunctions.AnnuityExact(Away, CobolExact.FromDec(CobolDec.From(1, places)), CobolDec.From(12, 0)).Image.ToDouble(), 1e-17);

    [Fact]
    public void SubsidiaryQuotient_OfAFloatItemsContent_IsTheTruncatedBinary64Quotient()
    {
        // 0.5 / 0.1: the exact operands' quotient is 4.99999999999999972244, the binary64 quotient is 5.0.
        CobolExact subsidiary = CobolExact.SubsidiaryQuotient(Half, F, 5);
        Assert.Equal(0, CobolExact.Compare(CobolExact.From(5, 0), subsidiary));
        // The same divisor as an unmarked exact decimal (its 34-digit image) is the exact quotient, truncated one unit lower.
        CobolExact unmarked = CobolExact.FromDec(F.Image);
        Assert.False(unmarked.TryBinary64(out _));
        Assert.Equal(0, CobolExact.Compare(CobolExact.From(499999, 5), CobolExact.SubsidiaryQuotient(Half, unmarked, 5)));
    }
}
