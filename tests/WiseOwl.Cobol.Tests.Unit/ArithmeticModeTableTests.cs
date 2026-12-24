// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// <see cref="ArithmeticModes"/> — the per-mode spec facts, asserted EXHAUSTIVELY over
/// <see cref="ArithmeticMode"/> rather than for the modes that happen to be reachable.
///
/// <para><b>What this replaces.</b> The NUMVAL digit cap was a two-state ternary
/// (<c>num.StandardDecimal ? 34 : ""</c>), so STANDARD-BINARY fell through the else-branch and would have taken
/// the NATIVE cap of 31 where §2023:15.93.4 RV1b sub-note 3 says 35. Unreachable — the mode is declined at bind — but
/// that is precisely the kind of entry that is never contradicted and so is never found wrong
/// (<c>feedback_a_dead_lookup_is_also_unverified</c>). The table now states all four modes and this test walks
/// the enum, so a fifth mode cannot be added and silently inherit somebody's else-branch.</para>
/// </summary>
public sealed class ArithmeticModeTableTests
{
    [Fact]
    public void NumvalDigitCap_IsTotalOverEveryArithmeticMode()
    {
        foreach (ArithmeticMode mode in Enum.GetValues<ArithmeticMode>())
        {
            int cap = ArithmeticModes.NumvalDigitCap(mode, 2023);   // throws for an unmapped mode — that IS the assertion
            Assert.InRange(cap, 31, 35);
        }
    }

    [Theory]
    // "The total number of digits in argument-1 must not exceed 18" (§1989:A.2.29.3 AR2, §1989:A.2.30.3 AR3); "digit is a string
    // of one to 31 digits" (§2002:15.54.2 AR1).
    [InlineData(85, 18)]
    [InlineData(2002, 31)]
    [InlineData(2014, 31)]
    public void NumvalDigitCap_OfNativeArithmetic_IsTheEditions(int edition, int expected) =>
        Assert.Equal(expected, ArithmeticModes.NumvalDigitCap(ArithmeticMode.Native, edition));

    [Theory]
    // §2023:15.93.4 RV1b (and its §2023:15.94.4 twin) states the cap in three sub-notes, one per mode:
    [InlineData(ArithmeticMode.Native, 31)]           //  2) "…greater than 31 digits is the 32nd digit…"
    [InlineData(ArithmeticMode.StandardBinary, 35)]   //  3) "…the argument has more than 35 digits…"
    [InlineData(ArithmeticMode.StandardDecimal, 34)]  //  4) "…the argument has more than 34 digits…"
    // The 2002 STANDARD mode takes native's 31 in both editions that have it: §2002:15.54.2 AR1 "digit is a
    // string of one to 31 digits" for every mode, and §2014:15.86.3 RV1 NOTE 2 "If either standard arithmetic or native
    // arithmetic is in effect, because the character in error for an argument that is greater than 31 digits is the 32nd digit".
    [InlineData(ArithmeticMode.Standard, 31)]
    public void NumvalDigitCap_PinnedToSpec(ArithmeticMode mode, int expected) =>
        Assert.Equal(expected, ArithmeticModes.NumvalDigitCap(mode, 2023));

    [Fact]
    public void DefaultDigitCap_IsTheNativeOne_SoOmissionMeansNative()
    {
        // The emitted call omits `digitCap:` when the mode's cap equals the runtime default. If these two ever
        // disagreed, every native compilation would silently emit — or silently omit — the wrong cap.
        Assert.Equal(ArithmeticModes.DefaultDigitCap, ArithmeticModes.NumvalDigitCap(ArithmeticMode.Native, 2023));
    }

    [Fact]
    public void StandardBinaryCap_IsUnreachable_TheOtherHalfOfTheDoubleDefence()
    {
        // The entry exists and is correct, and it must stay UNREACHABLE: the render lane is the second line of
        // defence behind the bind-time decline, never a substitute for it. If a compilation could reach the
        // renderer under StandardBinary, this cap would start deciding real output — so the assertion that
        // matters is the pair: the value is the spec's, AND the mode never survives binding
        // (ArithmeticModeScreenDriftTests proves the decline for every unit kind).
        Assert.Equal(35, ArithmeticModes.NumvalDigitCap(ArithmeticMode.StandardBinary, 2023));
        Assert.NotEqual(ArithmeticModes.DefaultDigitCap, ArithmeticModes.NumvalDigitCap(ArithmeticMode.StandardBinary, 2023));
    }

    [Theory]
    // TEST-NUMVAL-F's magnitude leg (§2014:15.88.3 RV1 NOTE 6) names the standard modes from 2014; 2002 states
    // none (§2002:15.77.3 RV1). Standard arithmetic's item reaches 10**1000 - 10**968 (§2014:8.8.1.3.1.1): adjusted exponent 999
    // for a significand of at most 31 digits.
    [InlineData(ArithmeticMode.Native, 2002, null)]
    [InlineData(ArithmeticMode.Native, 2023, null)]
    [InlineData(ArithmeticMode.Standard, 2002, null)]
    [InlineData(ArithmeticMode.Standard, 2014, 999)]
    [InlineData(ArithmeticMode.StandardDecimal, 2014, 6144)]
    [InlineData(ArithmeticMode.StandardDecimal, 2023, 6144)]
    public void NumvalFCapacityExponent_PinnedToSpec(ArithmeticMode mode, int edition, int? expected) =>
        Assert.Equal(expected, ArithmeticModes.NumvalFCapacityExponent(mode, edition));

    // ── the mode SET, and the bounds it selects, live in ONE place ────────────────────────────

    [Theory]
    // ARITHMETIC IS STANDARD runs on the carrier of STANDARD-DECIMAL; its precision and its range are its own.
    [InlineData(ArithmeticMode.Native, false, "native (binary64)")]
    [InlineData(ArithmeticMode.Standard, true, "standard")]
    [InlineData(ArithmeticMode.StandardDecimal, true, "standard-decimal")]
    [InlineData(ArithmeticMode.StandardBinary, false, "standard-binary")]
    public void EngineAndName_OfEveryMode(ArithmeticMode mode, bool decimalEngine, string name)
    {
        Assert.Equal(decimalEngine, ArithmeticModes.IsDecimalEngine(mode));
        Assert.Equal(name, ArithmeticModes.IntermediateName(mode));
    }

    // ── the mode's intermediate EXTREME VALUES (SET format 15, §2023:14.9.39.4 GR32 b / GR36 b) ──

    [Fact]
    public void IntermediateExtremes_AreTotalOverEveryArithmeticMode()
    {
        foreach (ArithmeticMode mode in Enum.GetValues<ArithmeticMode>())
        {
            var (far, near) = ArithmeticModes.IntermediateExtremes(mode);   // throws for an unmapped mode
            Assert.False(string.IsNullOrWhiteSpace(far));
            Assert.False(string.IsNullOrWhiteSpace(near));
            // A magnitude, never a signed value: GR32 c / GR36 c apply the sign separately.
            Assert.NotEqual('-', far[0]);
            Assert.NotEqual('-', near[0]);
        }
    }

    [Theory]
    // §2014:8.8.1.3.1.1 (and §2002): "10^-999 (1.000 000 000 000 000 000 000 000 000 000 0E-999) through 10^1000 - 10^968
    // (9.999 999 999 999 999 999 999 999 999 999 9E+999) inclusive".
    [InlineData(ArithmeticMode.Standard, "9.9999999999999999999999999999999E+999", "1E-999")]
    // §2023:8.8.1.5.2 NOTE 2: 34 digits of precision, the smallest positive nonzero value 1.0E-6176.
    [InlineData(ArithmeticMode.StandardDecimal, "9.999999999999999999999999999999999E+6144", "1E-6176")]
    public void IntermediateExtremes_PinnedToSpec(ArithmeticMode mode, string farthest, string nearest) =>
        Assert.Equal((farthest, nearest), ArithmeticModes.IntermediateExtremes(mode));
}
