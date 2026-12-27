// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Intrinsics;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The Dec-carrier intrinsic bodies (the <c>…Dec</c> bodies of the function families) — §2023:15.4.1 r1's equivalent
/// arithmetic expressions evaluated ON the SDIDI, spec-derived expected values throughout.
/// </summary>
/// <remarks>
/// The defect these pin out: truncating Dec operands at working scale 6, so a
/// sub-microscale operand reached every exact-family body as ZERO (for example
/// <c>FUNCTION SIGN(1e-9 − 0)</c> returning 0 against §2023:15.81.4 RV1a's +1). The agreement theory is the
/// drift half: on an all-fixed-point shared domain the Dec body and the exact Int128 body are
/// digit-identical (<c>NUMERIC_DESIGN.md</c> D3's documented equivalence), so the two engines
/// cannot drift apart without a red here.
/// </remarks>
public sealed class CobolIntrinsicsDecTests
{
    private static CobolDec D(long unscaled, int scale) => CobolDec.From(unscaled, scale);

    private static void AssertDec(CobolDec expected, CobolDec actual) =>
        Assert.True(CobolDec.Compare(expected, actual) == 0,
            $"expected {expected.ToFunctionText()} got {actual.ToFunctionText()}");

    // ── Sub-working-scale operands are not zero ──────────────

    [Fact]
    public void SignDec_SubMicroscaleOperand_IsPlusOne()
    {
        Assert.Equal(1, NumericFunctions.SignDec(D(1, 9)));      // 1e-9 — the headline shape
        Assert.Equal(-1, NumericFunctions.SignDec(D(-1, 34)));   // −1e-34, finer than any fixed ws
        Assert.Equal(0, NumericFunctions.SignDec(D(0, 0)));
    }

    [Fact]
    public void MaxMinDec_SubMicroscale_SelectsByValue_LeftmostTie()
    {
        AssertDec(D(1, 9), SelectionFunctions.MaxDec(D(1, 9), D(0, 0)));       // 1e-9 > 0
        AssertDec(D(-1, 9), SelectionFunctions.MinDec(D(0, 0), D(-1, 9)));     // −1e-9 < 0
        // §2023:15.59.4 RV2: equal values (different representations) — the LEFTMOST argument is returned.
        var leftmost = SelectionFunctions.MaxDec(D(1000, 3), D(1, 0));         // both exactly 1
        Assert.Equal(-3, leftmost.Exp);                                     // identity, not just value
        Assert.Equal(2, SelectionFunctions.OrdMaxDec(D(1, 0), D(2, 0), D(2, 0)));  // first greatest, §2023:15.71.4 RV2
        Assert.Equal(1, SelectionFunctions.OrdMinDec(D(3, 9), D(4, 9)));
    }

    // ── Floor / truncation semantics (§2023:15.44 / §2023:15.49 / §2023:15.42) ─────────────────────────────────────────

    [Fact]
    public void FloorTruncFraction_NegativeNonIntegral_DifferByOne()
    {
        AssertDec(D(-3, 0), NumericFunctions.FloorDec(D(-25, 1)));           // INTEGER(−2.5) = −3
        AssertDec(D(-2, 0), NumericFunctions.TruncDec(DecArithmetic.Sdidi(CobolRounding.NearestAwayFromZero), D(-25, 1)));           // INTEGER-PART(−2.5) = −2
        AssertDec(D(2, 0), NumericFunctions.FloorDec(D(2, 0)));              // integral fixed point
        AssertDec(D(75, 2), NumericFunctions.FractionPartDec(DecArithmetic.Sdidi(CobolRounding.NearestAwayFromZero), D(275, 2)));
    }

    // ── MOD / REM over the SDIDI (§2023:15.64.4 RV1 / §2023:15.77.4 RV1), including the sign table ─────────────────

    [Theory]
    [InlineData(11, 5, 1)]
    [InlineData(-11, 5, 4)]
    [InlineData(11, -5, -4)]
    [InlineData(-11, -5, -1)]
    public void ModDec_SignTable_AgreesWithExactCarrier(long a, long b, long expected)
    {
        AssertDec(D(expected, 0), NumericFunctions.ModDec(DecArithmetic.Sdidi(CobolRounding.NearestAwayFromZero), D(a, 0), D(b, 0)));
        Assert.Equal(NumericFunctions.ModScaled(a, b), (System.Int128)expected);
    }

    [Fact]
    public void ModDec_SubMicroscale_IsExact() =>
        AssertDec(D(1, 9), NumericFunctions.ModDec(DecArithmetic.Sdidi(CobolRounding.NearestAwayFromZero), D(7, 9), D(3, 9)));

    // ── The inexact-EAE four ───────────────────

    [Fact]
    public void AnnuityDec_RateZero_IsReciprocalOfPeriods() =>
        AssertDec(D(25, 2), FinancialFunctions.AnnuityDec(DecArithmetic.Sdidi(CobolRounding.NearestAwayFromZero), D(0, 0), D(4, 0)));

    /// <summary>⛔ argument-2 is a TOTAL integer (§2023:15.9.3 AR3 "positive integer" is a sign rule), so a
    /// count past <c>long</c> reaches the body whole. At rate 0 the equivalent expression §2023:15.9.4 RV1a is
    /// <c>1 / argument-2</c>, which §2023:15.4.1 r1 makes the standard-decimal value for every n: 10^20 → 1E-20 and
    /// 10^38 → 1E-38 and 10^40 (past <c>Int128</c>: an SDIDI integer the renderer keeps whole, never narrowed
    /// to <c>Int128</c>) → 1E-40, with checking ARMED. The count is 10^exponent.</summary>
    [Theory]
    [InlineData(20)]
    [InlineData(38)]
    [InlineData(40)]
    public void AnnuityDec_RateZero_PastLong_IsReciprocal_AndRaisesNothingUnderChecking(int exponent)
    {
        bool saved = WiseOwl.Cobol.Runtime.Control.RunUnit.Current.Exceptions.IsChecked(CheckedCondition.ArgumentFunction);
        WiseOwl.Cobol.Runtime.Control.RunUnit.Current.Exceptions.SetChecking(CheckedCondition.ArgumentFunction, true);
        try
        {
            AssertDec(D(1, exponent),
                FinancialFunctions.AnnuityDec(DecArithmetic.Sdidi(CobolRounding.NearestAwayFromZero), D(0, 0), D(1, -exponent)));
        }
        finally { WiseOwl.Cobol.Runtime.Control.RunUnit.Current.Exceptions.SetChecking(CheckedCondition.ArgumentFunction, saved); }
    }

    /// <summary>§2023:15.9.4 RV1b past <c>long</c> with a rate small enough that <c>(1 + rate) ** n</c> stays in range:
    /// rate 1E-30, n 10^20. With x = n·ln(1 + rate) = 1E-10 − 5E-41 the denominator is 1 − e^(−x) = x − x²/2 + … and
    /// the value rate / (x − x²/2) = 1E-20 · (1 + 5E-11 + …) = 1.00000000005E-20. The subtraction cancels ten of the
    /// SDIDI's 34 digits (an inherent property of the written expression), so the assertion is to 12 digits.</summary>
    [Fact]
    public void AnnuityDec_TinyRate_PastLong_IsTheExpressionsValue()
    {
        double actual = FinancialFunctions.AnnuityDec(DecArithmetic.Sdidi(CobolRounding.NearestAwayFromZero), D(1, 30),
            D(1, -20)).ToDouble();
        Assert.True(System.Math.Abs(actual - 1.00000000005E-20) <= 1E-32, $"ANNUITY(1E-30 10^20) = {actual:R}");
    }

    /// <summary>The OTHER half of the totality claim: at a positive rate the equivalent expression's own
    /// <c>(1 + rate) ** n</c> leaves the decimal128 range, which is its size condition (EC-SIZE-OVERFLOW,
    /// §2023:8.8.1.5.2 GR2) — and it is the SAME condition at n = 10^6 (inside <c>long</c>) and at n = 10^20 (past it),
    /// never an EC-ARGUMENT-FUNCTION that depends on the carrier's width (§2023:15.3 AR14 has no incorrect argument here).</summary>
    [Theory]
    [InlineData(6)]
    [InlineData(20)]
    [InlineData(40)]
    public void AnnuityDec_PositiveRate_PastTheRange_IsTheExpressionsSizeCondition(int exponent)
    {
        var ex = Assert.ThrowsAny<WiseOwl.Cobol.Runtime.Exceptions.CobolFatalException>(() =>
            FinancialFunctions.AnnuityDec(DecArithmetic.Sdidi(CobolRounding.NearestAwayFromZero), D(5, 2), D(1, -exponent)));
        Assert.Equal("EC-SIZE-OVERFLOW", ex.EcName);
    }

    [Fact]
    public void PresentValueDec_Rate1_SumsDiscountedAmounts() =>
        // §2023:15.74.4 RV1: 8/(1+1)^1 + 8/(1+1)^2 = 4 + 2 = 6.
        AssertDec(D(6, 0), FinancialFunctions.PresentValueDec(DecArithmetic.Sdidi(CobolRounding.NearestAwayFromZero), D(1, 0), D(8, 0), D(8, 0)));

    [Fact]
    public void VarianceDec_OneTwoThree_IsTwoThirds()
    {
        var v = StatisticalFunctions.VarianceDec(DecArithmetic.Sdidi(CobolRounding.NearestAwayFromZero), D(1, 0), D(2, 0), D(3, 0));
        Assert.Equal((System.Int128)66666, v.ToUnscaled(5, CobolRounding.Truncation));
    }

    [Fact]
    public void StdDevDec_ConstantList_IsZero() =>
        Assert.Equal(0, StatisticalFunctions.StdDevDec(DecArithmetic.Sdidi(CobolRounding.NearestAwayFromZero), D(2, 0), D(2, 0), D(2, 0)).Sig);

    // ── The drift half: Dec bodies agree with the exact Int128 bodies on the shared domain ─────────────
    // An all-fixed-point argument list stays on the exact family at the dispatch, so this agreement is what
    // keeps that routing choice HONEST — if the engines disagreed, the dispatch would be selecting answers.

    [Theory]
    [InlineData(new long[] { 31, -47, 500, 0 })]
    [InlineData(new long[] { 7, 7, 3 })]
    public void VariadicFamily_DecAgreesWithExact_OnFixedPointDomain(long[] xs)
    {
        var dec = System.Array.ConvertAll(xs, x => D(x, 2));                // all at scale 2
        var exact = System.Array.ConvertAll(xs, x => (System.Int128)x);
        const CobolRounding m = CobolRounding.NearestAwayFromZero;

        var scales = System.Array.ConvertAll(xs, _ => 2);
        Assert.Equal(SelectionFunctions.MaxAt(2, store: false, exact, scales), SelectionFunctions.MaxDec(dec).ToUnscaled(2, CobolRounding.Truncation));
        Assert.Equal(SelectionFunctions.MinAt(2, store: false, exact, scales), SelectionFunctions.MinDec(dec).ToUnscaled(2, CobolRounding.Truncation));
        Assert.Equal(StatisticalFunctions.SumScaled(exact), StatisticalFunctions.SumDec(DecArithmetic.Sdidi(m), dec).ToUnscaled(2, CobolRounding.Truncation));
        Assert.Equal(StatisticalFunctions.RangeScaled(exact), StatisticalFunctions.RangeDec(DecArithmetic.Sdidi(m), dec).ToUnscaled(2, CobolRounding.Truncation));
        // Median/Midrange: the exact bodies return at scale s+1 (the ×10/2 discipline) — compare there.
        Assert.Equal(StatisticalFunctions.MedianScaled(exact), StatisticalFunctions.MedianDec(DecArithmetic.Sdidi(m), dec).ToUnscaled(3, CobolRounding.Truncation));
        Assert.Equal(StatisticalFunctions.MidrangeScaled(exact), StatisticalFunctions.MidrangeDec(DecArithmetic.Sdidi(m), dec).ToUnscaled(3, CobolRounding.Truncation));
    }

    // ── The NUMVAL family under STANDARD-DECIMAL (RV-15.67.4-1a): the one scan lifted EXACTLY ─────
    // §2023:15.4.1 places the returned value in an SDIDI; §2023:15.67.4 RV1 / §2023:15.68.4 RV1 / §2023:15.69.4 RV3 fix it as "the
    // numeric value represented by argument-1" — no working scale, no receiver, no approximation.

    private const CobolRounding Nafz = CobolRounding.NearestAwayFromZero;

    [Fact]
    public void NumvalDec_IsTheParsedValueAtTheParsedScale()
    {
        var v = NumvalFunctions.NumvalDec("1.2345678");
        Assert.Equal((System.Int128)12345678, v.Sig);                        // identity: the PARSED scale (7),
        Assert.Equal(-7, v.Exp);                                             //   never the native ≥6 floor
        AssertDec(D(-5, 1), NumvalFunctions.NumvalDec("0.5CR"));             // §2023:15.67.4 RV2 — CR negates
        AssertDec(D(-5, 1), NumvalFunctions.NumvalDec(" - 0.5 "));           // §2023:15.67.3 AR2 — spaces before the digit
        AssertDec(D(1500, 3), NumvalFunctions.NumvalDec("1.500"));           // trailing zeros keep their scale
        // A 34-digit argument is legal under the standard-decimal cap (§2023:15.67.3 AR4) and exact (§2023:8.8.1.5.2's
        // 34 digits) — the native projection saturated its Int128 rescale on this input.
        // ⛔ The cap is passed EXPLICITLY because the family's one convention is that the OMITTED default is the
        // NATIVE §2023:15.67.3 AR3 cap of 31 (these bodies serve native arithmetic too, and the
        // emitter names the cap exactly when the mode's cap differs).
        var n34 = NumvalFunctions.NumvalDec("1234567890123456789012345678901234", digitCap: 34);
        Assert.Equal(System.Int128.Parse("1234567890123456789012345678901234"), n34.Sig);
        Assert.Equal(0, n34.Exp);
        AssertDec(D(125, 1), NumvalFunctions.NumvalDec("12,5", commaMode: true));   // §2023:15.67.3 AR5
    }

    [Fact]
    public void NumvalCDec_ConsumesCurrencyAndGrouping_Exactly()
    {
        AssertDec(D(12345678901234, 10), NumvalFunctions.NumvalCDec("$1,234.5678901234", "$"));   // §2023:15.68.4 RV2
        AssertDec(D(-12345, 2), NumvalFunctions.NumvalCDec("R123.45CR", "R"));                    // the r4a position
        AssertDec(D(-12345, 2), NumvalFunctions.NumvalCDec("usd 123.45-", "USD", anycase: true)); // r4f
    }

    [Fact]
    public void NumvalFDec_LiftsTheExponent_ThroughTheOneRangeCheck()
    {
        AssertDec(D(15, 9), NumvalFunctions.NumvalFDec(Nafz, "1.5E-8"));                  // 15 × 10^(−8−1)
        AssertDec(D(123456789012345, 17), NumvalFunctions.NumvalFDec(Nafz, "1.23456789012345E-3"));
        var big = NumvalFunctions.NumvalFDec(Nafz, "1E+40");                               // in range, exact
        Assert.Equal((System.Int128)1, big.Sig);
        Assert.Equal(40, big.Exp);
        AssertDec(D(-350, 1), NumvalFunctions.NumvalFDec(Nafz, " - 35E+0 "));              // §2023:15.69.3 AR5's legal spaces
        var split = NumvalFunctions.NumvalFDec(Nafz, "1.5E+1 2");                          // AR5: a space inside n is ignored
        Assert.Equal((System.Int128)15, split.Sig);
        Assert.Equal(11, split.Exp);                                                       // 1.5 × 10^12
        // A 4-digit E-exponent can leave decimal128 (§2023:8.8.1.5.2 GR2) — the ONE range check every SDIDI result gets.
        var ex = Assert.Throws<CobolSizeError>(() => NumvalFunctions.NumvalFDec(Nafz, "1E+9999"));
        Assert.Equal("EC-SIZE-OVERFLOW", ex.EcName);
    }

    /// <summary>The drift half for this family: on the shared fixed-point domain the three SDIDI projections
    /// are digit-identical, and there is no second (scaled-<c>Int128</c>) projection left to disagree with:
    /// the arithmetic modes read ONE scan and cannot disagree about a conforming argument's
    /// value.</summary>
    [Theory]
    [InlineData("12.5")]
    [InlineData("-0.001")]
    [InlineData("1234567.891")]
    [InlineData("12.5CR")]
    [InlineData(" + 7 ")]
    public void NumvalFamily_IsOneProjection_OnTheSharedDomain(string text)
    {
        // ⛔ NO MEMBER OF THE FAMILY HAS A NATIVE TWIN TO AGREE WITH: §2023:15.67.4 RV1 /
        // §2023:15.68.4 RV1 fix the returned value of NUMVAL and NUMVAL-C with no arithmetic-mode qualification, and NUMVAL-F's
        // §2023:15.69.4 RV2 approximation is resolved to r3's exact value, so ONE projection serves every mode and the
        // agreement question is answered by construction. What is still worth asserting is that the three read one
        // scan: the value is the parsed one at its OWN scale — no working scale, no receiver.
        AssertDec(NumvalFunctions.NumvalDec(text), NumvalFunctions.NumvalCDec(text, "¤"));
        if (!text.Contains("CR"))   // NUMVAL-F has no CR form (§2023:15.69.3 AR1)
            Assert.Equal(NumvalFunctions.NumvalDec(text).ToUnscaled(9, CobolRounding.Truncation),
                         NumvalFunctions.NumvalFDec(Nafz, text).ToUnscaled(9, CobolRounding.Truncation));
    }

    /// <summary>The reject projections are SHARED: a non-conforming argument yields the §2023:15.3 default (0)
    /// from both modes' value functions, through the one message per family (checking off here).</summary>
    [Theory]
    [InlineData("-12-")]                                     // neither §2023:15.67.3 AR1 format
    [InlineData("12345678901234567890123456789012345")]      // 35 digits — past the standard-decimal cap too
    [InlineData("")]                                         // r1c — no digit anywhere
    public void NumvalFamily_RejectProjection_IsSharedAcrossModes(string text)
    {
        AssertDec(D(0, 0), NumvalFunctions.NumvalDec(text, digitCap: 34));
        AssertDec(D(0, 0), NumvalFunctions.NumvalCDec(text, "¤", digitCap: 34));
        AssertDec(D(0, 0), NumvalFunctions.NumvalFDec(Nafz, text));
    }
}
