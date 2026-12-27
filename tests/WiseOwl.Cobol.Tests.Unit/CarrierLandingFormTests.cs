// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using System.Numerics;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Runtime.Intrinsics;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// Every carrier's landing into a fixed-point receiver has TWO forms, chosen by the LANDING and never
/// by the value: the CHECKED landing (ON SIZE ERROR / EC-SIZE checking) RAISES the size error past the Int128
/// carrier (EC-SIZE-TRUNCATION: saturating instead is a sentinel that a receiver as wide as the carrier cannot
/// see); the UNCHECKED landing (a MOVE — ISO §2023:14.6.8.2 GR4
/// "truncation on either end"; the no-phrase arithmetic store — §2023:14.6.13.1.3 GR8; INVOKE BY CONTENT) keeps the
/// LOW-ORDER digits, never a sentinel. The SDIDI carrier has both (<c>CobolDec.ToUnscaledChecked</c> /
/// <c>ToUnscaled</c>); the native exact family (its landing at the receiver's scale) and the float family
/// (<c>CobolFloat.ToScaled</c>, <c>NumericResults.FromDouble</c>) had only the saturating one, so
/// <c>MOVE FUNCTION NUMVAL-F("5E+30") TO PIC V9(9)</c> stored 884105727 — the low digits of <c>Int128.MaxValue</c>.
/// </summary>
/// <remarks>Every expected value is derived by EXACT arithmetic on the sending value (Python <c>Decimal</c> over
/// the binary64's exact expansion), never observed: 1.0E+40 as a double is 10000000000000000303786028427003666890752;
/// -2.5E+40 is -25000000000000000155002161260194579873792.</remarks>
public sealed class CarrierLandingFormTests
{
    private static readonly Int128 Ten38 = Int128.Parse("100000000000000000000000000000000000000");

    // ── the exact-expansion kernel ────────────────────────────────────────────────────────────────────────────

    /// <summary>The 38 low-order digits of the exact binary64 expansion, sign kept, at scale 0.</summary>
    [Fact]
    public void LowOrderDigits_PastTheCarrier_AreTheExactExpansions()
    {
        Assert.Equal(Int128.Parse("303786028427003666890752"), CobolBig.LowOrderDigitsOfBinary64(1.0e40, 0, CobolRounding.Truncation));
        Assert.Equal(Int128.Parse("-155002161260194579873792"), CobolBig.LowOrderDigitsOfBinary64(-2.5e40, 0, CobolRounding.Truncation));
    }

    /// <summary>A landing scale multiplies the exact expansion (the fraction digits of an integer are zeros); an
    /// exact half at a 31-digit scale — 20000000.5 × 10^31 = 2×10^38 + 5×10^30 — keeps its low 38 digits.</summary>
    [Fact]
    public void LowOrderDigits_AtScale_MultiplyTheExactExpansion()
    {
        Assert.Equal(Int128.Parse("303786028427003666890752") * 1_000_000_000, CobolBig.LowOrderDigitsOfBinary64(1.0e40, 9, CobolRounding.Truncation) % Ten38);
        Assert.Equal(Int128.Parse("5000000000000000000000000000000"), CobolBig.LowOrderDigitsOfBinary64(20000000.5, 31, CobolRounding.Truncation));
    }

    /// <summary>The kernel is correct for EVERY finite double (so a future exact-everywhere determination is one
    /// branch away): a fraction rounds per the COBOL mode through the ONE <c>RoundDiv</c> kernel, with the sign's
    /// directed modes honoured.</summary>
    [Theory]
    [InlineData(2.5, CobolRounding.Truncation, 2)]
    [InlineData(2.5, CobolRounding.NearestAwayFromZero, 3)]
    [InlineData(2.5, CobolRounding.NearestEven, 2)]
    [InlineData(3.5, CobolRounding.NearestEven, 4)]
    [InlineData(2.5, CobolRounding.NearestTowardZero, 2)]
    [InlineData(2.75, CobolRounding.NearestTowardZero, 3)]
    [InlineData(-2.5, CobolRounding.TowardLesser, -3)]
    [InlineData(-2.5, CobolRounding.TowardGreater, -2)]
    [InlineData(-2.5, CobolRounding.AwayFromZero, -3)]
    [InlineData(0.1, CobolRounding.Truncation, 0)]
    [InlineData(1.0e25, CobolRounding.Truncation, 10000000000000000905969664.0)]
    public void LowOrderDigits_InsideTheCarrier_RoundsExactlyPerMode(double v, CobolRounding mode, double expected) =>
        Assert.Equal((Int128)expected, CobolBig.LowOrderDigitsOfBinary64(v, 0, mode));

    // ── the float family's two landings ───────────────────────────────────────────────────────────────────────

    /// <summary>A landing's answer as one comparable value: the landed integer, or §2023:14.7.4.3 GR7's raise, which every
    /// form makes alike for a PROHIBITED value the scale cannot hold exactly.</summary>
    private static string Landed(Func<Int128> land)
    {
        try { return land().ToString(System.Globalization.CultureInfo.InvariantCulture); }
        catch (CobolSizeError e) when (e.IsProhibitedInexact) { return "PROHIBITED-INEXACT"; }
    }

    /// <summary>Inside the carrier the three landings are ONE function (the same product, the same rounding, the same
    /// PROHIBITED raise).</summary>
    [Theory]
    [InlineData(1.15, 2)]
    [InlineData(-8.2, 1)]
    [InlineData(1.0e25, 0)]
    [InlineData(123456.789, 9)]
    public void ToScaledUnchecked_InsideTheCarrier_IsToScaled(double v, int scale)
    {
        foreach (CobolRounding mode in Enum.GetValues<CobolRounding>())
        {
            Assert.Equal(Landed(() => CobolFloat.ToScaled(v, FloatKind.Standard, scale, mode)), Landed(() => CobolFloat.ToScaledUnchecked(v, FloatKind.Standard, scale, mode)));
            Assert.Equal(Landed(() => CobolFloat.ToScaledIntermediate(v, FloatKind.Standard, scale, mode)), Landed(() => CobolFloat.ToScaledUnchecked(v, FloatKind.Standard, scale, mode)));
        }
    }

    /// <summary>Past the carrier: the CHECKED landing RAISES EC-SIZE-TRUNCATION (never a sentinel a
    /// 16-byte receiver would accept); the INTERMEDIATE one raises EC-SIZE-OVERFLOW (the SDIDI intermediate's
    /// twin, never a sentinel a comparison would take for a value); the UNCHECKED one lands the exact
    /// low-order digits - and a non-finite value lands zero, never a sentinel to truncate.</summary>
    [Fact]
    public void ToScaled_PastTheCarrier_RaisesChecked_RaisesIntermediate_LandsLowOrderDigitsUnchecked()
    {
        Assert.Equal("EC-SIZE-TRUNCATION", Assert.Throws<CobolSizeError>(() => CobolFloat.ToScaled(1.0e40, FloatKind.Standard, 0, CobolRounding.Truncation)).EcName);
        Assert.Equal("EC-SIZE-TRUNCATION", Assert.Throws<CobolSizeError>(() => CobolFloat.ToScaled(-2.5e40, FloatKind.Standard, 5, CobolRounding.Truncation)).EcName);
        Assert.Equal("EC-SIZE-TRUNCATION", Assert.Throws<CobolSizeError>(() => CobolFloat.ToScaled(double.NegativeInfinity, FloatKind.Standard, 0, CobolRounding.Truncation)).EcName);
        Assert.Equal(Int128.Zero, CobolFloat.ToScaled(double.NaN, FloatKind.Standard, 3, CobolRounding.Truncation));   // NaN lands zero, in range, silent
        Assert.Equal("EC-SIZE-OVERFLOW", Assert.Throws<CobolSizeError>(() => CobolFloat.ToScaledIntermediate(1.0e40, FloatKind.Standard, 0, CobolRounding.Truncation)).EcName);
        Assert.Equal("EC-SIZE-OVERFLOW", Assert.Throws<CobolSizeError>(() => CobolFloat.ToScaledIntermediate(-2.5e40, FloatKind.Standard, 5, CobolRounding.Truncation)).EcName);
        Assert.Equal(Int128.Zero, CobolFloat.ToScaledIntermediate(double.NaN, FloatKind.Standard, 3, CobolRounding.Truncation));
        Assert.Equal(Int128.Parse("303786028427003666890752"), CobolFloat.ToScaledUnchecked(1.0e40, FloatKind.Standard, 0, CobolRounding.Truncation));
        Assert.Equal(Int128.Parse("-155002161260194579873792"), CobolFloat.ToScaledUnchecked(-2.5e40, FloatKind.Standard, 0, CobolRounding.Truncation));
        Assert.Equal("EC-SIZE-OVERFLOW", Assert.Throws<CobolSizeError>(() => CobolFloat.ToScaledIntermediate(double.PositiveInfinity, FloatKind.Standard, 0, CobolRounding.Truncation)).EcName);
        Assert.Equal(Int128.Zero, CobolFloat.ToScaledUnchecked(double.PositiveInfinity, FloatKind.Standard, 0, CobolRounding.Truncation));
        Assert.Equal(Int128.Zero, CobolFloat.ToScaledUnchecked(double.NaN, FloatKind.Standard, 3, CobolRounding.Truncation));
    }

    /// <summary>The working-scale quantizer (<c>FromDouble</c>, the arithmetic-receiver landing) follows the same
    /// two-form rule: checked RAISES, unchecked lands the low-order digits at the working scale.
    /// <para>The value it lands is the APPROXIMATION's: 1.0e40 is the decimal 10^40, whose low-order
    /// 38 digits at scale 9 (10^49) are all zero - not the binary expansion's 10000000000000000303786028427003666890752.
    /// 1.2345e39 at scale 0 is the decimal 12345 followed by 35 zeros, 40 digits, and its 38 low-order digits are
    /// 345 followed by 35 zeros.</para></summary>
    [Fact]
    public void FromDouble_PastTheCarrier_FollowsTheLanding()
    {
        Assert.Equal("EC-SIZE-TRUNCATION", Assert.Throws<CobolSizeError>(
            () => NumericResults.FromDouble(1.0e40, 9, CobolRounding.NearestAwayFromZero, checkedLanding: true)).EcName);
        Assert.Equal(Int128.Zero, NumericResults.FromDouble(1.0e40, 9, CobolRounding.NearestAwayFromZero));
        Assert.Equal(Int128.Parse("34500000000000000000000000000000000000"), NumericResults.FromDouble(1.2345e39, 0, CobolRounding.Truncation));
        Assert.Equal(Int128.Zero, NumericResults.FromDouble(double.PositiveInfinity, 9, CobolRounding.NearestAwayFromZero));
        Assert.Equal("EC-SIZE-TRUNCATION", Assert.Throws<CobolSizeError>(
            () => NumericResults.FromDouble(double.PositiveInfinity, 9, CobolRounding.NearestAwayFromZero, checkedLanding: true)).EcName);
        Assert.Equal(NumericResults.FromDouble(2.5, 0, CobolRounding.Truncation), NumericResults.FromDouble(2.5, 0, CobolRounding.Truncation, checkedLanding: true));   // inside: one function
    }

    // ── the NUMVAL family has no scaled-Int128 landing at all ──────────────────────────────────────────────

    /// <summary>NUMVAL-F("5E+30") at a working scale of 9 would be 5×10^39 — past the carrier, which is why the old
    /// scaled-<c>Int128</c> projection needed a checked and an unchecked landing form. There is no such projection now.
    /// <para>⛔ THE WHOLE NUMVAL FAMILY HAS NO LANDING TO GET WRONG. §2023:15.67.4 RV1 / §2023:15.68.4 RV1 fix
    /// the returned value of NUMVAL and NUMVAL-C with no arithmetic-mode qualification, and NUMVAL-F's §2023:15.69.4 RV2
    /// approximation is resolved to r3's exact value, so all three render on the SDIDI carrier, which holds every
    /// conforming argument exactly: a 31-digit significand is not cut to its low 29 digits × 10^9 — it is
    /// simply the value, and 5E+30 is 5×10^30 whatever receiver reads it.</para></summary>
    [Fact]
    public void NumvalFamily_PastTheCarrier_IsTheExactValue_WithNoLanding()
    {
        Assert.Equal(Int128.Parse("5000000000000000000000000000000"),
            NumvalFunctions.NumvalFDec(CobolRounding.NearestAwayFromZero, "5E+30").ToUnscaled(0, CobolRounding.Truncation));
        Assert.Equal(Int128.Parse("-1000000"),
            NumvalFunctions.NumvalFDec(CobolRounding.NearestAwayFromZero, "-1E+6").ToUnscaled(0, CobolRounding.Truncation));
        // The same 31-digit argument through the ONE NUMVAL projection: exact, with no landing to choose.
        Assert.Equal(Int128.Parse("1234567890123456789012345678901"),
            NumvalFunctions.NumvalDec("1234567890123456789012345678901").ToUnscaled(0, CobolRounding.Truncation));
        Assert.Equal(Int128.Parse("1234567890123456789012345678901"),
            NumvalFunctions.NumvalCDec("$1234567890123456789012345678901", "$").ToUnscaled(0, CobolRounding.Truncation));
    }

    // ── the NATIVE Int128 carrier's two landings ─────────────────────────────────────────────

    private static NumProfile Pic(int digits, int scale, bool signed = true,
        NumericTruncation truncation = NumericTruncation.DigitCount, int storage = 0) => new()
        {
            Digits = digits, FractionDigits = scale, Signed = signed, SignKind = NumericSign.TrailingOverpunch,
            Truncation = truncation, ByteForm = NumericByteForm.Zoned,
            StorageLength = storage == 0 ? digits : storage,
        };

    /// <summary>The Int128 lane had a low-order landing (<c>RescaleStoreCap</c>) and a loud one
    /// (<c>RescaleEscape</c>) but its CHECKED landing was the plain wrapping <c>Rescale</c> with only a
    /// PROHIBITED test bolted on — so the carrier's own binary wrap reached both the store's capacity check and
    /// the edit's. This pins all three forms of the ONE alignment.</summary>
    [Fact]
    public void NativeCarrier_HasThreeLandings_AndOnlyOneOfThemWraps()
    {
        Int128 v = Int128.Parse("1000000000000000000000000000000");      // 10^30, 31 digits, the most an item describes (ISO §2023:13.18.40.3 SR14)
        // UNCHECKED: the low-order digits of 10^39 — §2023:14.6.13.1.3 GR8 / DOC-A.1-70.
        Assert.Equal(Int128.Zero, CobolNum.RescaleStoreCap(v, 0, 9, CobolRounding.Truncation));
        // CHECKED: the §2023:14.7.5 case-3 size error, so the receiver can be left unchanged.
        Assert.Throws<CobolSizeError>(() => CobolNum.RescaleChecked(v, 0, 9, CobolRounding.Truncation));
        // LOUD (a value-semantics alignment, §2023:14.7.5 case 5).
        Assert.Throws<CobolSizeError>(() => CobolNum.RescaleEscape(v, 0, 9, CobolRounding.Truncation));
        // Inside the carrier all three are ONE function.
        foreach (CobolRounding mode in Enum.GetValues<CobolRounding>())
        {
            Assert.Equal(CobolNum.Rescale(123456, 2, 9, mode), CobolNum.RescaleStoreCap(123456, 2, 9, mode));
            Assert.Equal(CobolNum.Rescale(123456, 2, 9, mode), CobolNum.RescaleChecked(123456, 2, 9, mode));
        }
    }

    /// <summary>The store's unchecked landing IS the low-order digits at the receiver's scale, for the
    /// arithmetic store and the MOVE alike (they are the same call). Derived, not observed: 10^30 aligned at
    /// scale 9 is 10^39, whose low-order 18 digits are all zero.</summary>
    [Fact]
    public void Store_PastTheCarrier_KeepsTheLowOrderDigits()
    {
        Int128 v = Int128.Parse("1000000000000000000000000000000");
        Assert.Equal(Int128.Zero, FixedPointStore.Store(v, 0, Pic(18, 9)));
        // 123456789012345678 × 10^2 = 12345678901234567800; PIC S9(4)V99's low-order 6 digits are 567800.
        Assert.Equal((Int128)567800, FixedPointStore.Store(Int128.Parse("123456789012345678"), 0, Pic(6, 2)));
        // A BinaryCapacity receiver's low-order digits are the CONTAINER's residue: 10^39 mod 2^64.
        Assert.Equal((Int128)6873995514006732800,
            FixedPointStore.Store(v, 0, Pic(18, 9, truncation: NumericTruncation.BinaryCapacity, storage: 8)));
        // In-carrier stores are untouched by the split.
        Assert.Equal((Int128)123456000000, FixedPointStore.Store(123456, 3, Pic(18, 9)));
    }

    /// <summary>⛔ THE CHECKED ARM'S DISCRIMINATOR. ceil(2^128 / 10^9) aligned at scale 9 WRAPS to 231788544 —
    /// which fits <c>PIC S9(9)V9(9)</c> — so the capacity check passed and the store committed, where §2023:14.7.5
    /// storing rule 2 requires the receiver unchanged. A capacity test may only ever see an alignment the
    /// carrier actually formed.</summary>
    [Fact]
    public void TryStore_AWideningThatWrapsBackIntoCapacity_IsStillASizeError()
    {
        Int128 v = Int128.Parse("340282366920938463463374607432");
        Assert.Equal((Int128)231788544, unchecked(v * 1_000_000_000));           // the wrap this guard must not see
        Assert.False(FixedPointStore.TryStore(v, 0, Pic(18, 9), CobolRounding.Truncation, out Int128 stored));
        Assert.Equal(Int128.Zero, stored);
        Assert.False(FixedPointStore.TryStore(v, 0, Pic(18, 9, truncation: NumericTruncation.BinaryCapacity, storage: 8),
            CobolRounding.Truncation, out _));
        Assert.False(FixedPointStore.TryStore(Int128.Parse("1000000000000000000000000000000"), 0, Pic(18, 9),
            CobolRounding.Truncation, out _));                                   // the control that always worked
        Assert.True(FixedPointStore.TryStore(123456, 3, Pic(18, 9), CobolRounding.Truncation, out stored));
        Assert.Equal((Int128)123456000000, stored);                              // an in-capacity store still stores
    }

    /// <summary>The ONE widening predicate the three siblings share, at its boundary and at Int128.MinValue
    /// (which <c>Int128.Abs</c> throws on — the R10 bits contract can deliver it).</summary>
    [Fact]
    public void WideningFits_IsExactAtTheBoundary_AndSurvivesMinValue()
    {
        Assert.True(CobolNum.WideningFits(Int128.MaxValue / 10, 1));
        Assert.False(CobolNum.WideningFits(Int128.MaxValue / 10 + 1, 1));
        Assert.True(CobolNum.WideningFits(Int128.MinValue / 10, 1));
        Assert.False(CobolNum.WideningFits(Int128.MinValue / 10 - 1, 1));
        Assert.True(CobolNum.WideningFits(Int128.MinValue, 0));      // no widening: always representable
        Assert.False(CobolNum.WideningFits(Int128.MinValue, 1));
        Assert.True(CobolNum.WideningFits(0, 100));                  // zero never overflows
        Assert.False(CobolNum.WideningFits(1, 39));                  // past the decimal reach of the carrier
        // The three siblings answer the same question, so MinValue never reaches an Int128.Abs.
        Assert.Equal(Int128.Zero, CobolNum.RescaleStoreCap(Int128.MinValue, 0, 9, CobolRounding.Truncation) % 1_000_000_000);
        Assert.Throws<CobolSizeError>(() => CobolNum.RescaleEscape(Int128.MinValue, 0, 9, CobolRounding.Truncation));
        Assert.False(FixedPointStore.TryStore(Int128.MinValue, 0, Pic(18, 9), CobolRounding.Truncation, out _));
    }

    /// <summary>The EDITED receiver is the same store with an edit applied, so its two landings must agree with
    /// the numeric ones: <c>Format</c> keeps the low-order digits, <c>TryFormat</c> refuses a widening the
    /// carrier cannot form (it does not capacity-check the WRAP and report "fits").</summary>
    [Fact]
    public void EditedReceiver_FollowsTheSameTwoLandings()
    {
        Int128 v = Int128.Parse("1000000000000000000000000000000");
        Assert.Equal("        0.000000000", CobolEdit.Format(v, 0, new EditMask("ZZZZZZZZ9.999999999", null)));
        Assert.False(CobolEdit.TryFormat(Int128.Parse("340282366920938463463374607432"), 0, new EditMask("ZZZZZZZZ9.999999999", null), out _));
        Assert.False(CobolEdit.TryFormat(v, 0, new EditMask("ZZZZZZZZ9.999999999", null), out _));      // the control
        Assert.True(CobolEdit.TryFormat(123456, 3, new EditMask("ZZZZZZZZ9.999999999", null), out string ok));
        Assert.Equal("      123.456000000", ok);
    }

    // ── ONE binary64, ONE landing: the EXACT value ───────────────────────────────────────────

    /// <summary>⛔ THE LANDING IS THE EXACT VALUE OF THE BINARY64, never a binary64 product of it.
    /// ISO §2023:14.6.8.2 GR1 — "If the sending operand is an intermediate data item or a data item described with a
    /// standard floating-point usage, the value is treated as if it had been converted to a fixed-point value" —
    /// and rule 4's "truncation on either end" of THAT value. Both entry points answer with it, which is what
    /// §2023:15.4.1 ("the returned value is the same for all instances of a given function within a single execution of
    /// the runtime element") requires of the MOVE channel and the arithmetic channel: <c>MOVE FUNCTION TAN(x)</c>
    /// must not store 16331239353195368.96 where <c>COMPUTE</c> of the same call stores 16331239353195369.92,
    /// because forming <c>v × 10^scale</c> in binary64 first rounds that product itself past 2^53.
    /// <para>Every expectation is the EXACT expansion of the sending double, computed offline by exact decimal
    /// arithmetic over its significand, never observed:
    /// 1.633123935319537E+16 is exactly 16331239353195370 (= 8165619676597685 × 2);
    /// 0.1 is 0.1000000000000000055511151231257827021181583404541015625;
    /// 8.2 is 8.199999999999999289457264239899814128875732421875;
    /// 0.3 is 0.299999999999999988897769753748434595763683319091796875;
    /// 1.0E+9 at the NEGATIVE scale of a trailing-P receiver is 10000000 × 10^2.</para></summary>
    [Theory]
    [InlineData(1.633123935319537e16, 2, "1633123935319537000")]
    [InlineData(0.1, 19, "1000000000000000055")]
    [InlineData(0.1, 1, "1")]
    [InlineData(0.1, 9, "100000000")]
    [InlineData(-0.1, 9, "-100000000")]
    [InlineData(8.2, 1, "81")]
    [InlineData(0.3, 1, "2")]
    [InlineData(1.15, 2, "114")]
    [InlineData(1.0e25, 0, "10000000000000000905969664")]
    [InlineData(1.0e30, 8, "100000000000000001988462483865600000000")]
    [InlineData(1.0e9, -2, "10000000")]          // a trailing-P receiver: 10^scale is a DIVISOR, not 10^0
    [InlineData(1.5, 1, "15")]
    public void BothLandings_AreTheExactValue_AtEveryScale(double v, int scale, string expected)
    {
        Int128 want = Int128.Parse(expected);
        Assert.Equal(want, CobolFloat.ToScaled(v, FloatKind.Standard, scale, CobolRounding.Truncation));
        Assert.Equal(want, CobolFloat.ToScaledUnchecked(v, FloatKind.Standard, scale, CobolRounding.Truncation));
    }

    /// <summary>The arithmetic channel's quantizer is the SAME landing: <c>NumericResults.FromDouble</c>
    /// is where <c>COMPUTE r = FUNCTION …</c> lands its working scale, and it held its own <c>d × 10^scale</c>
    /// product until this. Its own mode is NEAREST-AWAY-FROM-ZERO (the working-scale rounding), so that is what it
    /// has to agree with — the VALUE is shared, only the mode and the past-carrier form are its own.
    /// <para>⚠ WHAT THIS DOES AND DOES NOT PROVE, measured rather than assumed: run against the PRE-FIX runtime it
    /// PASSES, because both entry points then held the SAME wrong formula and so agreed at any one scale. What
    /// actually diverged in a program is that the two channels land at DIFFERENT scales — the MOVE at the
    /// receiver's, the COMPUTE at a working scale it then rescales from — so the shared product's rounding error
    /// differed. That end-to-end invariant is pinned by the goldens (<c>pb623_float_landing_exact</c> legs A1/A2 in
    /// 2002/2014/2023), and this is the STRUCTURAL pin that keeps a second formula from coming back.</para></summary>
    [Theory]
    [InlineData(1.633123935319537e16, 2)]
    [InlineData(0.1, 19)]
    [InlineData(8.2, 9)]
    [InlineData(-0.3, 12)]
    [InlineData(1.0e25, 3)]
    [InlineData(1.0e9, -2)]
    public void FromDouble_IsTheSameLandingAsTheMove(double v, int scale)
    {
        // ⛔ THE MOVE OF A FUNCTION'S RETURNED VALUE LANDS THE APPROXIMATION: the value FromDouble lands is
        // an engine-produced approximation's shortest round-trip decimal, so its MOVE twin is ToScaledApproximationUnchecked
        // - a MOVE of a floating-point DATA ITEM, the exact expansion (ToScaledUnchecked), is the other landing, pinned by
        // BothLandings_AreTheExactValue_AtEveryScale. The sweep over every mode stands.
        foreach (CobolRounding mode in System.Enum.GetValues<CobolRounding>())
            Assert.Equal(Landed(() => CobolFloat.ToScaledUnchecked(v, FloatKind.Approximation, scale, mode)),
                         Landed(() => NumericResults.FromDouble(v, scale, mode)));
    }

    /// <summary>The assertion that, for a value whose shortest
    /// round-trip decimal IS its exact value (or lands identically at the scale) the approximation's landing and the float
    /// item's agree - the two differ only where the double's binary expansion sits across a digit boundary from its
    /// decimal, which <see cref="ApproximationLanding_IsTheShortestDecimal_NotTheBinaryExpansion"/> pins.</summary>
    [Theory]
    [InlineData(1.633123935319537e16, 2)]
    [InlineData(1.0e9, -2)]
    public void FromDouble_AgreesWithTheFloatItemLanding_WhereTheDecimalIsTheExpansion(double v, int scale)
    {
        // ⛔ AND THE MODE IS NOW PART OF WHAT "THE SAME LANDING" MEANS. Before it, this assertion
        // could only be written at ONE mode, because the arithmetic quantizer hard-coded NEAREST-AWAY-FROM-ZERO
        // while the MOVE landing took the receiver's — so the two channels agreed on the VALUE and disagreed on
        // the ANSWER (`MOVE FUNCTION SQRT(3) TO S` 1.732050807 against `COMPUTE S = FUNCTION SQRT(3)`
        // 1.732050808 in one PIC 9V9(9)). Sweeping every mode is the drift test: a mode re-introduced inside
        // either landing fails here rather than in a golden six months later.
        foreach (CobolRounding mode in System.Enum.GetValues<CobolRounding>())
            Assert.Equal(Landed(() => CobolFloat.ToScaledUnchecked(v, FloatKind.Standard, scale, mode)),
                         Landed(() => NumericResults.FromDouble(v, scale, mode)));
    }

    /// <summary>⛔ AN APPROXIMATION LANDS BY ITS SHORTEST ROUND-TRIP DECIMAL, IN EVERY FORM AND EVERY MODE.
    /// §2023:15.4: a function's evaluation "produces a returned value in a temporary elementary data item" - ONE value - and
    /// §2023:15.4.1 leaves its native representation to the implementor, whose determination (docs/CONFORMANCE.md "An
    /// implementor-defined APPROXIMATION is not a data item") is the decimal <c>CobolDec.FromApproximation</c> gives.
    /// <para>Expected values are derived from the DECIMAL, never observed: 1e-6 is the decimal 0.000001 (the double
    /// beneath it, 9.99999999999999954748...E-7, truncates to 0 at six places - the defect); 2.5e-6 is the decimal
    /// 0.0000025, an exact TIE at six places, which the eight modes resolve by their definitions (§2023:14.7.4.3): the double
    /// above it, 2.50000000000000020450...E-6, would break the tie upward in NEAREST-TOWARD-ZERO and NEAREST-EVEN.</para></summary>
    [Fact]
    public void ApproximationLanding_IsTheShortestDecimal_NotTheBinaryExpansion()
    {
        // the reduced repro: EXP10(-6) at the receiver's scale of six
        Assert.Equal((Int128)1, CobolFloat.ToScaledUnchecked(1e-6, FloatKind.Approximation, 6, CobolRounding.Truncation));
        Assert.Equal((Int128)1, CobolFloat.ToScaled(1e-6, FloatKind.Approximation, 6, CobolRounding.Truncation));
        Assert.Equal((Int128)1, CobolFloat.ToScaledIntermediate(1e-6, FloatKind.Approximation, 6, CobolRounding.Truncation));
        Assert.Equal((Int128)1, NumericResults.FromDouble(1e-6, 6, CobolRounding.Truncation));
        Assert.Equal((Int128)1, NumericResults.FromDouble(1e-6, 6, CobolRounding.Truncation, checkedLanding: true));
        // a float ITEM holding the same double is not an approximation: its landing is the exact expansion
        Assert.Equal(Int128.Zero, CobolFloat.ToScaledUnchecked(1e-6, FloatKind.Standard, 6, CobolRounding.Truncation));
        // 0.0000025 at scale 6: every mode against the decimal tie
        foreach (var (mode, want) in new[]
        {
            (CobolRounding.Truncation, 2), (CobolRounding.NearestAwayFromZero, 3), (CobolRounding.AwayFromZero, 3),
            (CobolRounding.NearestEven, 2), (CobolRounding.NearestTowardZero, 2), (CobolRounding.TowardGreater, 3),
            (CobolRounding.TowardLesser, 2),
        })
        {
            Assert.Equal((Int128)want, CobolFloat.ToScaledUnchecked(2.5e-6, FloatKind.Approximation, 6, mode));
            Assert.Equal((Int128)want, CobolFloat.ToScaled(2.5e-6, FloatKind.Approximation, 6, mode));
            Assert.Equal((Int128)want, CobolFloat.ToScaledIntermediate(2.5e-6, FloatKind.Approximation, 6, mode));
            Assert.Equal((Int128)(-want), CobolFloat.ToScaledUnchecked(-2.5e-6, FloatKind.Approximation, 6, MirrorOf(mode)));
        }
        // PROHIBITED: the decimal 0.0000025 is not representable at six places, in all three forms
        foreach (var land in new Func<Int128>[]
        {
            () => CobolFloat.ToScaledUnchecked(2.5e-6, FloatKind.Approximation, 6, CobolRounding.Prohibited),
            () => CobolFloat.ToScaled(2.5e-6, FloatKind.Approximation, 6, CobolRounding.Prohibited),
            () => CobolFloat.ToScaledIntermediate(2.5e-6, FloatKind.Approximation, 6, CobolRounding.Prohibited),
            () => NumericResults.FromDouble(2.5e-6, 6, CobolRounding.Prohibited),
        })
            Assert.Equal("PROHIBITED-INEXACT", Landed(land));
        // ... and 1e-6 IS representable at six places, so PROHIBITED lands it (the exact expansion would be refused)
        Assert.Equal((Int128)1, CobolFloat.ToScaledUnchecked(1e-6, FloatKind.Approximation, 6, CobolRounding.Prohibited));
    }

    private static CobolRounding MirrorOf(CobolRounding mode) => mode switch
    {
        CobolRounding.TowardGreater => CobolRounding.TowardLesser,
        CobolRounding.TowardLesser => CobolRounding.TowardGreater,
        _ => mode,
    };

    /// <summary>An approximation past the carrier keeps the landing's three forms (checked raises EC-SIZE-TRUNCATION,
    /// intermediate EC-SIZE-OVERFLOW, unchecked the low-order digits of the DECIMAL), and a non-finite value, which has no
    /// decimal, keeps the binary64 dispositions of the landings it replaced.</summary>
    [Fact]
    public void ApproximationLanding_PastTheCarrier_AndNonFinite_KeepTheThreeForms()
    {
        Assert.Equal("EC-SIZE-TRUNCATION", Assert.Throws<CobolSizeError>(() => CobolFloat.ToScaled(1.0e40, FloatKind.Approximation, 0, CobolRounding.Truncation)).EcName);
        Assert.Equal("EC-SIZE-OVERFLOW", Assert.Throws<CobolSizeError>(() => CobolFloat.ToScaledIntermediate(-2.5e40, FloatKind.Approximation, 5, CobolRounding.Truncation)).EcName);
        Assert.Equal(Int128.Zero, CobolFloat.ToScaledUnchecked(1.0e40, FloatKind.Approximation, 0, CobolRounding.Truncation));   // 10^40: no digit a store could use
        Assert.Equal(Int128.Zero, CobolFloat.ToScaledUnchecked(double.PositiveInfinity, FloatKind.Approximation, 0, CobolRounding.Truncation));
        Assert.Equal(Int128.Zero, CobolFloat.ToScaledUnchecked(double.NaN, FloatKind.Approximation, 3, CobolRounding.Truncation));
        Assert.Equal("EC-SIZE-TRUNCATION", Assert.Throws<CobolSizeError>(() => CobolFloat.ToScaled(double.NegativeInfinity, FloatKind.Approximation, 0, CobolRounding.Truncation)).EcName);
        Assert.Equal("EC-SIZE-OVERFLOW", Assert.Throws<CobolSizeError>(() => CobolFloat.ToScaledIntermediate(double.PositiveInfinity, FloatKind.Approximation, 0, CobolRounding.Truncation)).EcName);
        Assert.Equal(Int128.Zero, CobolFloat.ToScaled(double.NaN, FloatKind.Approximation, 3, CobolRounding.Truncation));
        Assert.Equal(Int128.Zero, CobolFloat.ToScaledIntermediate(double.NaN, FloatKind.Approximation, 3, CobolRounding.Truncation));
        // the smallest subnormal is the decimal 5E-324: it lands zero at any receiver scale, and PROHIBITED refuses it
        Assert.Equal(Int128.Zero, CobolFloat.ToScaledUnchecked(double.Epsilon, FloatKind.Approximation, 9, CobolRounding.Truncation));
        Assert.Equal("PROHIBITED-INEXACT", Landed(() => CobolFloat.ToScaledUnchecked(double.Epsilon, FloatKind.Approximation, 9, CobolRounding.Prohibited)));
    }

    /// <summary>THE DRIFT TEST for the carrier fast path. <see cref="ExactOracle"/> below is a
    /// deliberately separate, unoptimized <see cref="System.Numerics.BigInteger"/> implementation of "this
    /// double's exact value at this scale", so the sweep is a DIFFERENTIAL against the definition and not the
    /// landing agreeing with itself: the landing answers from an <see cref="Int128"/> multiply-and-shift whenever
    /// man·5^scale fits the carrier, and this is what proves that bound. The magnitudes straddle 2^53 (where the
    /// old binary64 product started rounding), the 10^22 largest exactly-representable power of ten, and the
    /// Int128 carrier itself — where the LANDING FORMS diverge and are checked apart (checked
    /// raises, intermediate saturates, unchecked keeps the low-order digits).</summary>
    [Fact]
    public void EveryLanding_MatchesAnIndependentExactOracle_AcrossTheCarrierBoundaries()
    {
        double[] values =
        [
            0.1, 0.3, 1.5, 2.5, 8.2, 1.15, 123456.789, 9007199254740991.0, 9007199254740992.0,
            1.633123935319537e16, 1.0e22, 1.0e23, 1.0e25, 1.0e30, 1.0e37, 5.0e37, 1.7e38, 1.0e40,
            double.Epsilon, 1.0e-300, 0.0, -0.0,
        ];
        int checkedRows = 0, uncheckedRows = 0;
        foreach (double mag in values)
        {
            foreach (double v in new[] { mag, -mag })
            {
                for (int scale = -3; scale <= 34; scale++)
                {
                    foreach (var mode in new[] { CobolRounding.Truncation, CobolRounding.NearestAwayFromZero })
                    {
                        BigInteger exact = ExactOracle(v, scale, mode);
                        string why = $"v={v:R} scale={scale} mode={mode}";
                        if (exact >= (BigInteger)Int128.MinValue && exact <= (BigInteger)Int128.MaxValue)
                        {
                            Assert.True((Int128)exact == CobolFloat.ToScaled(v, FloatKind.Standard, scale, mode), "checked landing: " + why);
                            Assert.True((Int128)exact == CobolFloat.ToScaledIntermediate(v, FloatKind.Standard, scale, mode), "intermediate landing: " + why);
                            Assert.True((Int128)exact == CobolFloat.ToScaledUnchecked(v, FloatKind.Standard, scale, mode), "unchecked landing: " + why);
                            checkedRows++;
                        }
                        else
                        {
                            // Past the carrier the LANDING FORM decides, and the two forms are different answers.
                            Assert.Equal("EC-SIZE-OVERFLOW", Assert.Throws<CobolSizeError>(() => CobolFloat.ToScaledIntermediate(v, FloatKind.Standard, scale, mode)).EcName);
                            Assert.Throws<CobolSizeError>(() => CobolFloat.ToScaled(v, FloatKind.Standard, scale, mode));
                            Assert.True((Int128)(exact % BigInteger.Pow(10, 38)) == CobolFloat.ToScaledUnchecked(v, FloatKind.Standard, scale, mode),
                                "past-carrier low-order digits: " + why);
                            uncheckedRows++;
                        }
                    }
                }
            }
        }
        // A run asserts its own population: both regimes have to be exercised, or the sweep proved half a rule.
        Assert.True(checkedRows > 1000, $"in-carrier rows: {checkedRows}");
        Assert.True(uncheckedRows > 100, $"past-carrier rows: {uncheckedRows}");
    }

    /// <summary>The exact value of a finite binary64 at a decimal scale, rounded per mode — written here a SECOND
    /// time, plainly and always over <see cref="System.Numerics.BigInteger"/>, so the sweep above tests the
    /// runtime's carrier fast path against the definition rather than against itself. A double is ±man·2^exp
    /// exactly, so v·10^scale = ±man·5^scale·2^(exp+scale).</summary>
    private static BigInteger ExactOracle(double v, int scale, CobolRounding mode)
    {
        long bits = BitConverter.DoubleToInt64Bits(v);
        int biased = (int)((bits >> 52) & 0x7FF);
        BigInteger man = bits & 0xF_FFFF_FFFF_FFFFL;
        if (biased == 0) biased = 1; else man += BigInteger.One << 52;
        int exp = biased - 1075;
        BigInteger num = man, den = BigInteger.One;
        if (scale >= 0) num *= BigInteger.Pow(5, scale); else den = BigInteger.Pow(5, -scale);
        if (exp + scale >= 0) num <<= exp + scale; else den <<= -(exp + scale);
        BigInteger q = BigInteger.DivRem(num, den, out BigInteger rem);
        if (!rem.IsZero && mode == CobolRounding.NearestAwayFromZero && rem * 2 >= den) q += 1;
        return bits < 0 ? -q : q;                                   // magnitude-then-sign: truncation is toward zero
    }

    /// <summary>The rule of a FLOAT-LONG or FLOAT-SHORT value (docs/conformance D-FLOAT-TO-FIXED) against an independent statement of it: the exact value of
    /// a whole number, and the shortest decimal of the format for any other value, each cut by the mode, whatever the scale. A FLOAT-BINARY value is the exact one
    /// at every scale. The values are random significands at random exponents (a fixed seed), every power of two from 2^-70 to 2^90 and its neighbors.</summary>
    [Fact]
    public void AFloatItemLands_ExactlyWhenItIsWhole_ElseByItsShortestDecimal()
    {
        var random = new Random(20261226);
        var values = new List<double>();
        for (int e = -70; e <= 90; e++) values.AddRange([Math.ScaleB(1, e), Math.BitDecrement(Math.ScaleB(1, e)), -Math.BitIncrement(Math.ScaleB(1, e))]);
        for (int i = 0; i < 3000; i++) values.Add(Math.ScaleB(random.NextInt64(1L << 53) * (i % 2 == 0 ? 1 : -1), random.Next(-90, 40)));
        for (int i = 0; i < 1000; i++) values.Add(random.Next(-100_000_000, 100_000_000) / 100.0);
        CobolRounding[] modes = [.. Enum.GetValues<CobolRounding>().Where(m => m != CobolRounding.Prohibited)];
        int exact = 0, shortest = 0;
        foreach (double v64 in values)
            foreach (FloatKind kind in (FloatKind[])[FloatKind.Long, FloatKind.Short, FloatKind.Standard])
            {
                double v = kind == FloatKind.Short ? (float)v64 : v64;
                int scale = random.Next(-3, 19);
                CobolRounding mode = modes[random.Next(modes.Length)];
                var (sig, places) = ExactDecimal(v);
                if (kind != FloatKind.Standard && places > 0) { (sig, places) = ShortestDecimalOf(v, kind == FloatKind.Short); shortest++; }
                else exact++;
                BigInteger want = places <= scale ? sig * BigInteger.Pow(10, scale - places) : RoundOracle(sig, BigInteger.Pow(10, places - scale), mode);
                string why = $"{v:R} {kind} at scale {scale}, {mode}";
                if (BigInteger.Abs(want) >= BigInteger.Pow(10, 38)) continue;
                Assert.True((Int128)want == CobolFloat.ToScaled(v, kind, scale, mode), why);
                Assert.True((Int128)want == CobolFloat.ToScaledUnchecked(v, kind, scale, mode), "unchecked: " + why);
                Assert.True((Int128)want == CobolFloat.ToScaledIntermediate(v, kind, scale, mode), "intermediate: " + why);
                bool holds = places <= scale || sig % BigInteger.Pow(10, places - scale) == 0;
                Assert.True(holds == (Landed(() => CobolFloat.ToScaledUnchecked(v, kind, scale, CobolRounding.Prohibited)) != "PROHIBITED-INEXACT"), "PROHIBITED: " + why);
            }
        Assert.True(exact > 2000 && shortest > 2000, $"{exact} exact, {shortest} shortest");
    }

    /// <summary>A binary64 as a significand over a power of ten, with no trailing zero digit after the point.</summary>
    private static (BigInteger Significand, int Places) ExactDecimal(double v)
    {
        long bits = BitConverter.DoubleToInt64Bits(v);
        int field = (int)(bits >> 52 & 0x7FF);
        BigInteger m = (bits & 0xF_FFFF_FFFF_FFFF) | (field == 0 ? 0 : 1L << 52);
        int e = Math.Max(field, 1) - 1075;
        if (bits < 0) m = -m;
        while (e < 0 && m.IsEven && !m.IsZero) { m /= 2; e++; }
        return e >= 0 || m.IsZero ? (m * BigInteger.Pow(2, Math.Max(e, 0)), 0) : (m * BigInteger.Pow(5, -e), -e);
    }

    /// <summary>The shortest decimal .NET writes for the value in its format, as a significand over a power of ten.</summary>
    private static (BigInteger Significand, int Places) ShortestDecimalOf(double v, bool single)
    {
        string text = single ? ((float)v).ToString("R", CultureInfo.InvariantCulture) : v.ToString("R", CultureInfo.InvariantCulture);
        string[] parts = text.Split('E');
        int point = parts[0].IndexOf('.');
        int places = (point < 0 ? 0 : parts[0].Length - point - 1) - (parts.Length > 1 ? int.Parse(parts[1], CultureInfo.InvariantCulture) : 0);
        BigInteger digits = BigInteger.Parse(parts[0].Replace(".", ""), CultureInfo.InvariantCulture);
        return places >= 0 ? (digits, places) : (digits * BigInteger.Pow(10, -places), 0);
    }

    /// <summary>The quotient of a value over a positive divisor in a rounding mode (§2023:14.7.4.3 GR3 to GR10).</summary>
    private static BigInteger RoundOracle(BigInteger value, BigInteger divisor, CobolRounding mode)
    {
        BigInteger down = BigInteger.DivRem(BigInteger.Abs(value), divisor, out BigInteger rest);
        if (rest.IsZero) return value.Sign * down;
        int half = (rest * 2).CompareTo(divisor);
        bool away = mode switch
        {
            CobolRounding.Truncation => false,
            CobolRounding.AwayFromZero => true,
            CobolRounding.TowardGreater => value.Sign > 0,
            CobolRounding.TowardLesser => value.Sign < 0,
            CobolRounding.NearestAwayFromZero => half >= 0,
            CobolRounding.NearestTowardZero => half > 0,
            CobolRounding.NearestEven => half > 0 || (half == 0 && !down.IsEven),
            _ => throw new ArgumentOutOfRangeException(nameof(mode), mode, null),
        };
        return value.Sign * (away ? down + 1 : down);
    }

    /// <summary>ROUNDED MODE PROHIBITED is asked of the SAME exact value the landing rounds, by the landing's own rounding
    /// decision (ISO §2023:14.7.4.3 GR7 — "If the PROHIBITED phrase is specified, and the
    /// arithmetic value cannot be represented exactly in the resultant identifier, the EC-SIZE-TRUNCATION exception
    /// condition is set to exist … and the content of the resultant identifier is unchanged"). A binary64 product test
    /// could not: <c>0.1 * 10.0</c> is exactly 1.0 in binary64, so it called a value with 55 fraction digits
    /// representable in ONE. The UNCHECKED landing answers every row: it raises <see cref="CobolSizeError.ProhibitedInexact"/> where it
    /// would otherwise land the value truncated on either end, and an exact value inside the carrier lands exactly as TRUNCATION lands it.
    /// <para>The exact expansions decide every row: 0.1 has 55 fraction digits, 8.2 has 48, 0.3 has 54, 1.5 has
    /// one, and 1.0E+25 and 2.0 are integers. At 55, 48 and 54 digits the first three are past the carrier, so no fixed-point resultant holds them.</para></summary>
    [Theory]
    [InlineData(0.1, 1, true)]
    [InlineData(0.1, 54, true)]
    [InlineData(0.1, 55, true)]
    [InlineData(8.2, 1, true)]
    [InlineData(8.2, 47, true)]
    [InlineData(8.2, 48, true)]
    [InlineData(0.3, 54, true)]
    [InlineData(1.5, 1, false)]
    [InlineData(1.5, 0, true)]
    [InlineData(2.0, 0, false)]
    [InlineData(1.0e25, 0, false)]
    [InlineData(0.0, 0, false)]
    public void ProhibitedLanding_AsksTheExactValue_NotABinary64Product(double v, int scale, bool refused)
    {
        if (refused)
            Assert.True(Assert.Throws<CobolSizeError>(
                () => CobolFloat.ToScaledUnchecked(v, FloatKind.Standard, scale, CobolRounding.Prohibited)).IsProhibitedInexact);
        else
            Assert.Equal(CobolFloat.ToScaledUnchecked(v, FloatKind.Standard, scale, CobolRounding.Truncation),
                CobolFloat.ToScaledUnchecked(v, FloatKind.Standard, scale, CobolRounding.Prohibited));
    }

    // ── the edited landing ──────────────────────────────────────────────────────────────────

    /// <summary>The numeric-EDITED receiver's landing (<c>NumericRenderer.EditedLandingNode</c>, the ONE carrier switch
    /// the masked and LOCALE arithmetic arms and the MOVE share) is TOTAL over <see cref="NumCarrier"/> and always
    /// hands the edit an <c>Int128</c>: the unsigned-wide carrier does not fall to the native arm and pass its
    /// <c>UInt128</c> through unconverted — at its own scale verbatim — which would be CS1503 on accepted source. A new
    /// carrier has no operand here (<see cref="NumericCarrierOperands"/>) and fails this test before a user meets it.</summary>
    [Fact]
    public void EditedLanding_IsTotalOverTheNumXCarriers_AndNamesItsLandingForm()
    {
        foreach (var x in NumericCarrierOperands.Settled)
        {
            foreach (bool checkedLanding in new[] { true, false })
            {
                string landed = WiseOwl.Cobol.Backend.CSharp.Printing.CSharpExprPrinter.OutsideAnyType.Print(NumericRenderer.EditedLandingNode(x, 2, CobolRounding.NearestEven, checkedLanding));
                string expected = (x.Carrier, checkedLanding) switch
                {
                    (ScaledCarrier, _) => "e",   // already at the receiver's scale: no rescale
                    (UnsignedWideCarrier, true) => "CobolNum.RescaleCheckedU(u, 2, 2, CobolRounding.NearestEven)",
                    (UnsignedWideCarrier, false) => "CobolNum.RescaleStoreCapU(u, 2, 2, CobolRounding.NearestEven)",
                    (SdidiCarrier, true) => "d.ToUnscaledChecked(2, CobolRounding.NearestEven)",
                    (SdidiCarrier, false) => "d.ToUnscaled(2, CobolRounding.NearestEven)",
                    (_, true) => "CobolFloat.ToScaled(r, FloatKind.Long, 2, CobolRounding.NearestEven)",
                    (_, false) => "CobolFloat.ToScaledUnchecked(r, FloatKind.Long, 2, CobolRounding.NearestEven)",
                };
                Assert.Equal(expected, landed);
            }
        }
    }

    /// <summary>The two unsigned-wide edited kernels, against values derived by hand. The
    /// container maximum 2^128 − 1 = 340282366920938463463374607431768211455 (39 digits) widened to scale 2 keeps
    /// its low-order 38 digits at that scale, the no-phrase disposition (DOC-A.1-70) and a MOVE's truncation; the
    /// checked kernel refuses it (§2023:14.7.5 case 3: past every edited receiver's capacity) and refuses a
    /// PROHIBITED-inexact narrowing (§2023:14.7.4.3 GR7); a narrowing rounds the whole value by the mode.</summary>
    [Fact]
    public void UnsignedWideEditedKernels_KeepTheLowOrderDigits_OrRaise()
    {
        Assert.Equal(Int128.Parse("28236692093846346337460743176821145500"),
            CobolNum.RescaleStoreCapU(UInt128.MaxValue, 0, 2, CobolRounding.Truncation));
        Assert.Equal((Int128)124, CobolNum.RescaleStoreCapU(12355, 2, 0, CobolRounding.NearestAwayFromZero));
        Assert.Equal((Int128)123, CobolNum.RescaleStoreCapU(12355, 2, 0, CobolRounding.Truncation));
        Assert.Equal((Int128)1234500, CobolNum.RescaleCheckedU(12345, 0, 2, CobolRounding.Truncation));
        Assert.Equal((Int128)124, CobolNum.RescaleCheckedU(12355, 2, 0, CobolRounding.NearestAwayFromZero));
        Assert.Equal("EC-SIZE-TRUNCATION", Assert.Throws<CobolSizeError>(
            () => CobolNum.RescaleCheckedU(UInt128.MaxValue, 0, 0, CobolRounding.Truncation)).EcName);
        Assert.Equal("EC-SIZE-TRUNCATION", Assert.Throws<CobolSizeError>(
            () => CobolNum.RescaleCheckedU(UInt128.MaxValue / 10, 0, 2, CobolRounding.Truncation)).EcName);
        Assert.Equal("EC-SIZE-TRUNCATION", Assert.Throws<CobolSizeError>(
            () => CobolNum.RescaleCheckedU(12355, 2, 0, CobolRounding.Prohibited)).EcName);
        Assert.Equal("+3.4028E+38", FloatEdit.FormatFloatStoreU(UInt128.MaxValue, 0, new FloatEdit.FloatMask("+9.9999E+99"), CobolRounding.Truncation));
        Assert.True(FloatEdit.TryFormatFloatU(12345, 0, new FloatEdit.FloatMask("+9.9999E+99"), out string img, CobolRounding.Truncation, underflowIsSizeError: true));
        Assert.Equal("+1.2345E+04", img);
        // Past Int128 the floating-point lane folds one digit round-to-odd, and that fold may neither invent nor hide
        // an inexact result: 3 × 10^38 is exact at five significant digits, while 2^128 − 1 and 3 × 10^38 + 5 (whose
        // only nonzero discarded digit is the one the fold drops) are not (§2023:14.7.4.3 GR7); AWAY-FROM-ZERO rounds up.
        UInt128 threeE38 = UInt128.Parse("300000000000000000000000000000000000000");
        Assert.True(FloatEdit.TryFormatFloatU(threeE38, 0, new FloatEdit.FloatMask("+9.9999E+99"), out string exact, CobolRounding.Prohibited, underflowIsSizeError: true));
        Assert.Equal("+3.0000E+38", exact);
        Assert.False(FloatEdit.TryFormatFloatU(UInt128.MaxValue, 0, new FloatEdit.FloatMask("+9.9999E+99"), out _, CobolRounding.Prohibited, underflowIsSizeError: true));
        Assert.False(FloatEdit.TryFormatFloatU(threeE38 + 5, 0, new FloatEdit.FloatMask("+9.9999E+99"), out _, CobolRounding.Prohibited, underflowIsSizeError: true));
        Assert.Equal("+3.4029E+38", FloatEdit.FormatFloatStoreU(UInt128.MaxValue, 0, new FloatEdit.FloatMask("+9.9999E+99"), CobolRounding.AwayFromZero));
    }
}
