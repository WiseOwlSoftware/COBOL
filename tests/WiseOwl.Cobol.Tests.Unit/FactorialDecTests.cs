// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Intrinsics;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// FACTORIAL on the SDIDI lane (ISO §2023:15.36.4 RV1c — the equivalent arithmetic expression
/// n × (n−1) × … × 1 in standard-decimal arithmetic). Expected values hand-derived: 34! =
/// 295232799039604140847618609643520000000 — 39 digits with 7 trailing zeros, so every intermediate product
/// fits decimal128 exactly (the dropped digits are always trailing zeros) and the result is EXACT. The native half is
/// the exact product at any size (§2023:15.36.4 RV1 sets no limit; DOC-A.1-123).
/// </summary>
public sealed class FactorialDecTests
{
    private static CobolDec D(string sig, int exp) => new(Int128.Parse(sig), exp);

    [Fact]
    public void Factorial34_IsExactOnTheSdidi()
    {
        // 34! = 295232799039604140847618609643520000000 (39 digits, 7 trailing zeros): the per-multiply
        // Round34 only ever drops trailing zeros, landing the 34-digit significand at 10^5 — exact in any mode.
        var expected = D("2952327990396041408476186096435200", 5);
        Assert.Equal(expected, NumericFunctions.FactorialDec(DecArithmetic.Sdidi(CobolRounding.NearestAwayFromZero), 34));
        Assert.Equal(expected, NumericFunctions.FactorialDec(DecArithmetic.Sdidi(CobolRounding.Truncation), 34));
    }

    [Fact]
    public void Factorial_ZeroAndOne_AreOne()
    {
        Assert.Equal(D("1", 0), NumericFunctions.FactorialDec(DecArithmetic.Sdidi(CobolRounding.NearestAwayFromZero), 0));
        Assert.Equal(D("1", 0), NumericFunctions.FactorialDec(DecArithmetic.Sdidi(CobolRounding.NearestAwayFromZero), 1));
    }

    [Fact]
    public void Factorial_Negative_IsTheArgumentErrorDefault()
    {
        // §2023:15.36.3 AR1 via EC-ARGUMENT-FUNCTION → the §2023:15.3 default 0 (checking disabled in-process).
        Assert.Equal(D("0", 0), NumericFunctions.FactorialDec(DecArithmetic.Sdidi(CobolRounding.NearestAwayFromZero), -1));
    }

    [Fact]
    public void Factorial_MultipliesFromLeftToRight()
    {
        // 38 * 37 * ... * 1 with each product rounded to 34 digits ends in 746 (1 * 2 * ... * 38 ends in 742): the value is the
        // equivalent arithmetic expression's (§2023:15.4.1 RV1), evaluated from left to right (§2023:8.8.1.2 GR3).
        Assert.Equal(D("5230226174666011117600072241000746", 11),
            NumericFunctions.FactorialDec(DecArithmetic.Sdidi(CobolRounding.NearestAwayFromZero), 38));
    }

    [Fact]
    public void Factorial_PastDecimal128_RaisesSizeOverflow()
    {
        // The product exceeds 9.999…E+6144 near n ≈ 1755; the raise comes from CobolDec.Mul's range check
        // (§2023:8.8.1.5.2 GR2), never from an iteration cap.
        Assert.Throws<CobolSizeError>(() =>
            NumericFunctions.FactorialDec(DecArithmetic.Sdidi(CobolRounding.NearestAwayFromZero), 9999));
    }

    [Fact]
    public void NativeFactorial_PastInt128_IsTheExactProduct()
    {
        // 33! is the last one the Int128 body is called for; 34! = 295232799039604140847618609643520000000 fits neither
        // 38 digits nor Int128. Expected values from an arbitrary-precision product.
        Assert.Equal(Int128.Parse("8683317618811886495518194401280000000"), NumericFunctions.Factorial(33));
        Assert.Equal(0, CobolExact.Compare(NumericFunctions.FactorialExact(34), CobolExact.FromDec(D("2952327990396041408476186096435200", 5))));
        Assert.Equal(UInt128.Parse("295232799039604140847618609643520000000"),
            NumericFunctions.FactorialExact(34).ToUnscaledMagnitude(0, CobolRounding.Truncation, checkedTransfer: true));
        // 40! = 815915283247897734345611269596115894272000000000, its low-order 38 digits in an unchecked transfer.
        Assert.Equal(Int128.Parse("47897734345611269596115894272000000000"),
            NumericFunctions.FactorialExact(40).ToUnscaled(0, CobolRounding.Truncation, checkedTransfer: false));
    }

    [Fact]
    public void NativeFactorial_PastThePublishedRange_RaisesSizeOverflow()
    {
        // 2200! has 6400 digits, past the 10^6145 of DOC-A.1-179.
        Assert.Equal("EC-SIZE-OVERFLOW", Assert.Throws<CobolSizeError>(() => NumericFunctions.FactorialExact(2200)).EcName);
    }
}
