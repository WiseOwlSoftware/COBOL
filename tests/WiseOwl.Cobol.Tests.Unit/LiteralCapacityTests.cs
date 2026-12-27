// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Runtime.Control;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// Whether a numeric literal is truncated by a parameter whose range is its container's (ISO §2023:9.3.6 match rules 4 d) and 5 d); <see cref="LiteralCapacity"/>): it has no digit
/// positions above the point, so the value fits its range or does not. The literals stand at both ends of each range and one beyond them.
/// </summary>
public sealed class LiteralCapacityTests
{
    private static bool Truncated(string digits, int low, bool negative, int scale, string least, string greatest) =>
        new LiteralCapacity(LiteralCapacity.Unlimited, false, 0, scale, LiteralCapacity.Unlimited, least, greatest)
            .Truncates(new LiteralShape(digits.Length, false, digits, low, negative));

    [Theory]
    [InlineData("127", 0, false, false)]
    [InlineData("128", 0, false, true)]
    [InlineData("128", 0, true, false)]
    [InlineData("129", 0, true, true)]
    [InlineData("000127", 0, false, false)]
    [InlineData("0", 0, true, false)]
    [InlineData("99", 0, false, false)]
    [InlineData("1000", 0, false, true)]
    [InlineData("12", 1, false, false)]    // 120
    [InlineData("13", 1, false, true)]     // 130
    [InlineData("10", -1, false, true)]    // 1.0: the digit after the point has no position
    public void A_literal_of_an_integer_range(string digits, int low, bool negative, bool truncated) =>
        Assert.Equal(truncated, Truncated(digits, low, negative, scale: 0, "-128", "127"));

    [Theory]
    [InlineData("127", -2, false, false)]  // 1.27
    [InlineData("128", -2, false, true)]   // 1.28
    [InlineData("1", 0, false, false)]     // 1.00
    [InlineData("2", 0, false, true)]      // 2.00
    [InlineData("1270", -3, false, true)]  // a third digit after the point
    public void A_literal_of_a_range_with_two_decimals(string digits, int low, bool negative, bool truncated) =>
        Assert.Equal(truncated, Truncated(digits, low, negative, scale: 2, "-128", "127"));

    [Fact]
    public void A_negative_literal_and_an_unsigned_range()
    {
        Assert.True(Truncated("1", 0, negative: true, scale: 0, "0", "255"));
        Assert.False(Truncated("255", 0, negative: false, scale: 0, "0", "255"));
    }
}
