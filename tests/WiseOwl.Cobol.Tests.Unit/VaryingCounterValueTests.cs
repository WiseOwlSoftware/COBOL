// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Runtime.Verbs;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>The value a VARYING clause adds to or moves into its counter (<see cref="VaryingCounters"/>), over the three carriers an
/// arithmetic expression arrives on. §2023:13.18.64.4 GR1 makes the counter an integer data item and GR5 makes a noninteger value its
/// exception condition, so each arm answers the integer part and whether the value was an integer; an integer the
/// native carrier cannot hold is an integer, so it is the size error and never GR5's condition.</summary>
public sealed class VaryingCounterValueTests
{
    [Theory]
    [InlineData(12, 0, 12, true)]
    [InlineData(1200, 2, 12, true)]
    [InlineData(-1250, 2, -12, false)]
    [InlineData(5, 1, 0, false)]
    [InlineData(3, -2, 300, true)]   // PIC 9PP holding 300: the P positions are zeros of the value (§2023:13.18.40.4 GR14)
    public void A_fixed_point_value_is_an_integer_when_its_fraction_digits_are_zero(int unscaled, int scale, int whole, bool integral)
    {
        Assert.Equal((Int128)whole, VaryingCounters.Integer((Int128)unscaled, scale, out bool answered));
        Assert.Equal(integral, answered);
        Assert.Equal((Int128)whole, VaryingCounters.Integer(new CobolDec(unscaled, -scale), out answered));
        Assert.Equal(integral, answered);
    }

    [Theory]
    [InlineData(7.0, 7, true)]
    [InlineData(-7.5, -7, false)]
    [InlineData(double.NaN, 0, false)]
    [InlineData(double.PositiveInfinity, 0, false)]
    public void A_floating_point_value_is_an_integer_when_it_has_no_fraction(double value, int whole, bool integral)
    {
        Assert.Equal((Int128)whole, VaryingCounters.Integer(value, out bool answered));
        Assert.Equal(integral, answered);
    }

    [Fact]
    public void An_integer_past_the_carrier_is_the_size_error_on_every_carrier()
    {
        Assert.Throws<CobolSizeError>(() => VaryingCounters.Integer((Int128)3, -38, out _));    // 3 * 10**38
        Assert.Throws<CobolSizeError>(() => VaryingCounters.Integer(new CobolDec(3, 38), out _));
        Assert.Throws<CobolSizeError>(() => VaryingCounters.Integer(3e38, out _));
        Assert.Equal((Int128)1 * Int128.Parse("100000000000000000000000000000000000000"), VaryingCounters.Integer((Int128)1, -38, out bool integral));
        Assert.True(integral);
    }
}
