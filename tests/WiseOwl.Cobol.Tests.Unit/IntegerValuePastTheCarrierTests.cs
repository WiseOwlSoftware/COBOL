// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Intrinsics;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The integer functions between boolean values and integers past the <see cref="Int128"/> carrier (§2023:15.45.4 RV1 and §2023:15.13.4 RV1,
/// neither of which sets a limit on the boolean positions), and the landing of such a value in the unsigned 16-byte container (DOC-A.1-208).
/// Expected values are powers of two written out by an arbitrary-precision calculator.
/// </summary>
public sealed class IntegerValuePastTheCarrierTests
{
    private const string TwoTo127 = "170141183460469231731687303715884105728";
    private const string TwoTo128Less1 = "340282366920938463463374607431768211455";

    private static UInt128 Whole(CobolExact value) => value.ToUnscaledMagnitude(0, CobolRounding.Truncation, checkedTransfer: true);

    private static CobolExact Exact(Int128 unscaled, int scale = 0) => CobolExact.FromDec(CobolDec.From(unscaled, scale));

    [Fact]
    public void IntegerOfBoolean_IsTheUnsignedValue_AtAndPastTheCarriersLimit()
    {
        Assert.Equal(Int128.MaxValue, ConversionFunctions.IntegerOfBoolean(new string('1', 127)));
        Assert.Equal(UInt128.Parse(TwoTo127), Whole(ConversionFunctions.IntegerOfBooleanExact("1" + new string('0', 127))));
        Assert.Equal(UInt128.Parse(TwoTo128Less1), Whole(ConversionFunctions.IntegerOfBooleanExact(new string('1', 128))));
        // Leading zeros carry no value, and neither does a zero-length configuration.
        Assert.Equal((UInt128)5, Whole(ConversionFunctions.IntegerOfBooleanExact(new string('0', 300) + "101")));
        Assert.Equal(UInt128.Zero, Whole(ConversionFunctions.IntegerOfBooleanExact("")));
        // 2^200 - 1 = 1606938044258990275541962092341162602522202993782792835301375 is past the container: a size error checked,
        // its low-order 38 digits unchecked.
        var past = ConversionFunctions.IntegerOfBooleanExact(new string('1', 200));
        Assert.Equal(Int128.Parse("62092341162602522202993782792835301375"), past.ToUnscaled(0, CobolRounding.Truncation, checkedTransfer: false));
        Assert.Equal("EC-SIZE-TRUNCATION", Assert.Throws<CobolSizeError>(() => Whole(past)).EcName);
    }

    [Fact]
    public void IntegerOfBoolean_OnTheSdidi_IsRoundedOnceTo34Digits()
    {
        // 2^128 - 1 = 3402823669209384634633746074317682|11455 and 2^127 = 1701411834604692317316873037158841|05728.
        var value = ConversionFunctions.IntegerOfBooleanDec(DecArithmetic.Sdidi(CobolRounding.NearestAwayFromZero), new string('1', 128));
        Assert.Equal((Int128.Parse("3402823669209384634633746074317682"), 5), (value.Sig, value.Exp));
        var half = ConversionFunctions.IntegerOfBooleanDec(DecArithmetic.Sdidi(CobolRounding.NearestAwayFromZero), "1" + new string('0', 127));
        Assert.Equal((Int128.Parse("1701411834604692317316873037158841"), 5), (half.Sig, half.Exp));
    }

    [Fact]
    public void BooleanOfInteger_OfAnIntegerPastTheCarrier_IsItsBits()
    {
        var value = ConversionFunctions.IntegerOfBooleanExact("1" + new string('0', 129));   // 2^129
        Assert.Equal("1" + new string('0', 129), ConversionFunctions.BooleanOfIntegerExact(value, 130));
        Assert.Equal("01" + new string('0', 129), ConversionFunctions.BooleanOfIntegerExact(value, 131));
        Assert.Equal(new string('0', 129), ConversionFunctions.BooleanOfIntegerExact(value, 129));   // the low-order positions
    }

    [Fact]
    public void AQuotientIntoTheUnsignedContainer_IsRoundedOnceFromTheExactQuotient()
    {
        static UInt128 Quotient(CobolExact a, CobolExact b) =>
            CobolExact.QuotientMagnitudeAtScale(a, b, 0, CobolRounding.NearestAwayFromZero, checkedTransfer: true);
        // 3000000000000000000000000000001 / 0.00000001 is past 2^127 and below 2^128.
        Assert.Equal(UInt128.Parse("300000000000000000000000000000100000000"), Quotient(Exact(Int128.Parse("3000000000000000000000000000001")), Exact(1, 8)));
        Assert.Equal((UInt128)1, Quotient(Exact(2), Exact(3)));
        Assert.Equal((UInt128)2, Quotient(Exact(-5), Exact(3)));      // an unsigned receiver holds the magnitude (§2023:14.9.25.4 GR6 d 2 b)
        Assert.Equal("EC-SIZE-ZERO-DIVIDE", Assert.Throws<CobolSizeError>(() => Quotient(Exact(1), Exact(0))).EcName);
        Assert.Equal("EC-SIZE-TRUNCATION", Assert.Throws<CobolSizeError>(() => Quotient(Exact(Int128.MaxValue), Exact(1, 1))).EcName);
    }
}
