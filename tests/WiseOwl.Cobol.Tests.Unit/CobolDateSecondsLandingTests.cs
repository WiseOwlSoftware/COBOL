// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Intrinsics;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE STANDARD-NUMERIC-TIME-FORM FLOOR IS ENFORCED ON EVERY CARRIER.
/// <para>§2023:7.3.17.4 GR4/GR5: a standard numeric time form value "shall be greater than or equal to zero and less than
/// 86,401 / 86,400". The formatted-time family screens the LANDED (unscaled, scale) pair, and the float and SDIDI
/// landings must not truncate toward zero first — a COMP-2 <c>−1.0E−10</c> would become 0 and be formatted as midnight.
/// <c>DateTimeFunctions.SecondsOfReal</c> / <c>SecondsOfDec</c> round toward negative infinity instead, so a negative value
/// lands negative and every bound is crossed by the landed value exactly when it is crossed by the exact one.</para>
/// </summary>
public sealed class CobolDateSecondsLandingTests
{
    [Theory]
    [InlineData(-1.0E-10)]
    [InlineData(-5e-324)]                    // the smallest negative subnormal
    [InlineData(-0.999999999)]
    [InlineData(double.NegativeInfinity)]
    public void ANegativeBinary64Value_LandsNegative(double seconds) =>
        Assert.True(DateTimeFunctions.SecondsOfReal(seconds, FloatKind.Long) < 0);

    [Theory]
    [InlineData(0.0, 0L)]
    [InlineData(1.5, 1_500_000_000L)]
    [InlineData(86399.0, 86_399_000_000_000L)]
    [InlineData(18867.8125, 18_867_812_500_000L)]
    public void AValueInTheForm_LandsAsItsTruncation(double seconds, long unscaledAtScale9) =>
        Assert.Equal((Int128)unscaledAtScale9, DateTimeFunctions.SecondsOfReal(seconds, FloatKind.Long));

    [Fact]
    public void NaNAndPositiveInfinity_LandOutsideTheForm()
    {
        Assert.True(DateTimeFunctions.SecondsOfReal(double.NaN, FloatKind.Long) < 0);                   // neither bound holds for a NaN
        Assert.Equal(Int128.MaxValue, DateTimeFunctions.SecondsOfReal(double.PositiveInfinity, FloatKind.Long));
    }

    /// <summary>The binary64 screen is the SDIDI's: a magnitude of 10^19 or more is out of the form by
    /// sign and never a size error, although the intermediate landing every OTHER consumer takes raises past the
    /// carrier; the largest magnitude below the bound still lands exactly at scale 9.</summary>
    [Fact]
    public void ABinary64PastTheBound_SaturatesBySign_WhereTheIntermediateLandingRaises()
    {
        Assert.Equal(Int128.MaxValue, DateTimeFunctions.SecondsOfReal(1.0E+19, FloatKind.Long));
        Assert.Equal(Int128.MaxValue, DateTimeFunctions.SecondsOfReal(1.0E+300, FloatKind.Long));
        Assert.Equal(Int128.MinValue, DateTimeFunctions.SecondsOfReal(-1.0E+300, FloatKind.Long));
        Assert.Equal(Int128.MinValue, DateTimeFunctions.SecondsOfReal(double.NegativeInfinity, FloatKind.Long));
        Assert.Equal((Int128)9_999_999_999_999_997_952 * 1_000_000_000, DateTimeFunctions.SecondsOfReal(Math.BitDecrement(1.0E+19), FloatKind.Long));
        Assert.Equal("EC-SIZE-OVERFLOW", Assert.Throws<CobolSizeError>(
            () => CobolFloat.ToScaledIntermediate(1.0E+300, FloatKind.Long, 9, CobolRounding.TowardLesser)).EcName);
    }

    [Fact]
    public void TheSdidiLanding_KeepsTheSignAndSaturatesPastTheCarrier()
    {
        Assert.True(DateTimeFunctions.SecondsOfDec(new CobolDec(-1, -30)) < 0);          // −1E−30 is below zero
        Assert.Equal((Int128)0, DateTimeFunctions.SecondsOfDec(new CobolDec(0, 0)));
        Assert.Equal((Int128)1_500_000_000_000_000_000, DateTimeFunctions.SecondsOfDec(new CobolDec(15, -1)));
        Assert.Equal(Int128.MaxValue, DateTimeFunctions.SecondsOfDec(new CobolDec(1, 40)));   // 10^40 seconds: out of the form, not a size error
        Assert.Equal(Int128.MinValue, DateTimeFunctions.SecondsOfDec(new CobolDec(-1, 40)));
    }

    /// <summary>End to end through the formatted-time body: the landed negative takes the §2023:15.3 out-of-range path
    /// (the substituted zero-length result with checking off, the fatal EC-ARGUMENT-FUNCTION with it on) — under
    /// LEAP-SECOND OFF and ON alike — never as midnight.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void ATinyNegativeFloat_TakesTheOutOfRangePath(bool leapSecond)
    {
        Int128 landed = DateTimeFunctions.SecondsOfReal(-1.0E-10, FloatKind.Long);
        Assert.Equal("", DateTimeFunctions.FormattedTime("hhmmss", landed, 9, 0, leapSecond));
        bool saved = RunUnit.Current.Exceptions.IsChecked(CheckedCondition.ArgumentFunction);
        RunUnit.Current.Exceptions.SetChecking(CheckedCondition.ArgumentFunction, true);
        try
        {
            Assert.Throws<CobolFatalException>(() => DateTimeFunctions.FormattedTime("hhmmss", landed, 9, 0, leapSecond));
            Assert.Throws<CobolFatalException>(() => DateTimeFunctions.FormattedDatetime("YYYYMMDDThhmmss", 1, landed, 9, 0, leapSecond));
        }
        finally { RunUnit.Current.Exceptions.SetChecking(CheckedCondition.ArgumentFunction, saved); }
    }

    /// <summary>§2023:15.54.4 RV2 — "a character-string containing hours, minutes, and seconds of the time specified by
    /// argument-1" (the leap second's seconds subfield is 60 under ON, §2023:15.3.3.3): the ONE reading
    /// of whole seconds as a time of day makes the leap second (86 400 under ON) the time 23:59:60, and every other
    /// value the ordinary hh:mm:ss — shared by FORMATTED-TIME, FORMATTED-DATETIME and LOCALE-TIME-FROM-SECONDS.</summary>
    [Theory]
    [InlineData(0L, false, 0, 0, 0)]
    [InlineData(3661L, false, 1, 1, 1)]
    [InlineData(86399L, false, 23, 59, 59)]
    [InlineData(86399L, true, 23, 59, 59)]
    [InlineData(86400L, true, 23, 59, 60)]
    public void TimeOfDay_ReadsTheLeapSecondAs235960(long whole, bool leap, int hh, int mm, int ss) =>
        Assert.Equal((hh, mm, ss), NumericTimeForm.TimeOfDay(whole, leap));
}
