// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Numerics;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// <c>Pow10.AsWide</c> / <c>FiveAsWide</c> answer ONLY inside their tables. A fallback loop would wrap the Int128
/// silently past 10^38 and return 1 for a negative exponent, which is how a codomain clamp at a trailing-P receiver's
/// scale of -2 would form 10^39 as a negative number and clamp every ACOS result to -1 (= -100 in PIC S9PP).
/// </summary>
/// <remarks>Every expected value is computed by BigInteger arithmetic or from the cited rounding rule, never
/// observed.</remarks>
public sealed class Pow10RangeTests
{
    [Fact]
    public void EveryTableEntry_IsTheExactPower_ByBigIntegerPow()
    {
        for (int n = 0; n <= 38; n++) Assert.Equal((Int128)BigInteger.Pow(10, n), Pow10.AsWide(n));
        for (int n = 0; n <= 54; n++) Assert.Equal((Int128)BigInteger.Pow(5, n), Pow10.FiveAsWide(n));
    }

    [Theory]
    [InlineData(0)]
    [InlineData(1)]
    [InlineData(18)]
    [InlineData(37)]
    [InlineData(38)]
    public void AsWide_InTable_IsTheExactPower(int n) =>
        Assert.Equal((Int128)BigInteger.Pow(10, n), Pow10.AsWide(n));

    [Theory]
    [InlineData(-1)]
    [InlineData(-2)]
    [InlineData(39)]
    [InlineData(40)]
    [InlineData(int.MaxValue)]
    [InlineData(int.MinValue)]
    public void AsWide_OutsideTheTable_FailsLoudly_NeverWrapsOrAnswersOne(int n) =>
        Assert.Throws<ArgumentOutOfRangeException>(() => Pow10.AsWide(n));

    [Theory]
    [InlineData(0)]
    [InlineData(27)]
    [InlineData(54)]
    public void FiveAsWide_InTable_IsTheExactPower(int n) =>
        Assert.Equal((Int128)BigInteger.Pow(5, n), Pow10.FiveAsWide(n));

    [Theory]
    [InlineData(-1)]
    [InlineData(55)]
    [InlineData(56)]
    public void FiveAsWide_OutsideTheTable_FailsLoudly(int n) =>
        Assert.Throws<ArgumentOutOfRangeException>(() => Pow10.FiveAsWide(n));

    /// <summary>The caller the hardening exposed: an Int128 significand reaches 39 digits, where the numerator pre-scale's
    /// headroom (38 - digits) is -1 and <c>AsWide(-1)</c> must not answer 1 while the quotient's exponent still counts
    /// the step: 10^38 x 10^-35 (= 1000) over 10^20 would come out ten times too large. Exact: 1000 / 10^20 = 10^-17.</summary>
    [Fact]
    public void CobolDecDiv_OfA39DigitNumerator_ScalesByTheIntendedPower()
    {
        var a = new CobolDec(Int128.Parse("100000000000000000000000000000000000000"), -35);
        var b = new CobolDec(Int128.Parse("100000000000000000000"), 0);
        Assert.Equal(0, CobolDec.Compare(CobolDec.Div(a, b, CobolRounding.NearestEven), new CobolDec(1, -17)));
    }

    /// <summary>The trailing-P receiver shape (no codomain clamp
    /// can expose a wrapped power): a trailing-P receiver has a NEGATIVE scale, and the float lands ONCE at it
    /// with the statement's mode (§2023:14.7.4.3). One unit at scale s is 10^-s, so ACOS(-1) = 3.14... is 0.314... units at
    /// scale -1 and far less below: truncation and the nearest modes give 0 units, AWAY-FROM-ZERO (r3) gives 1 unit,
    /// TOWARD-LESSER (r9) of ASIN(-1) = -1.57... gives -1 unit and TOWARD-GREATER (r8) gives 0. ACOS(0.5) truncated is
    /// 0 units at every such scale, never the -1 the wrapped 10^39 produced.</summary>
    [Theory]
    [InlineData(-1)]
    [InlineData(-2)]
    [InlineData(-11)]
    [InlineData(-31)]
    public void ABinary64_AtATrailingPScale_RoundsOnceAtThatScale(int scale)
    {
        Assert.Equal(Int128.Zero, CobolFloat.ToScaledUnchecked(Math.Acos(0.5), FloatKind.Approximation, scale, CobolRounding.Truncation));
        Assert.Equal(Int128.Zero, CobolFloat.ToScaledUnchecked(Math.Acos(-1.0), FloatKind.Approximation, scale, CobolRounding.NearestAwayFromZero));
        Assert.Equal(Int128.One, CobolFloat.ToScaledUnchecked(Math.Acos(-1.0), FloatKind.Approximation, scale, CobolRounding.AwayFromZero));
        Assert.Equal(Int128.NegativeOne, CobolFloat.ToScaledUnchecked(Math.Asin(-1.0), FloatKind.Approximation, scale, CobolRounding.TowardLesser));
        Assert.Equal(Int128.Zero, CobolFloat.ToScaledUnchecked(Math.Asin(-1.0), FloatKind.Approximation, scale, CobolRounding.TowardGreater));
    }
}
