// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>An integer literal's value is exact on the 128-bit carrier (ISO §2023:8.3.3.3.2: at most 31 digits), a function's value folded
/// past the carrier saturates at it, and a text that is no integer is refused (kb/Work PB8360).</summary>
public sealed class CobolNumIntegerLiteralTests
{
    [Theory]
    [InlineData("0", "0")]
    [InlineData("-7", "-7")]
    [InlineData("+7", "7")]
    [InlineData("9999999999999999999999999999999", "9999999999999999999999999999999")]
    [InlineData("170141183460469231731687303715884105727", "170141183460469231731687303715884105727")]    // 2^127 - 1
    [InlineData("170141183460469231731687303715884105728", "170141183460469231731687303715884105727")]    // 2^127
    [InlineData("340282366920938463463374607431768211455", "170141183460469231731687303715884105727")]    // 2^128 - 1
    [InlineData("-170141183460469231731687303715884105729", "-170141183460469231731687303715884105728")]  // -2^127 - 1
    public void TheValueIsExactAndSaturatesPastTheCarrier(string literal, string expected) =>
        Assert.Equal(expected, CobolNum.IntegerLiteralValue(literal).ToString(System.Globalization.CultureInfo.InvariantCulture));

    [Theory]
    [InlineData("")]
    [InlineData("-")]
    [InlineData("1.5")]
    [InlineData("34028236692093846346337460743176821145X")]
    public void ATextThatIsNoIntegerIsRefused(string literal) =>
        Assert.Throws<FormatException>(() => CobolNum.IntegerLiteralValue(literal));
}
