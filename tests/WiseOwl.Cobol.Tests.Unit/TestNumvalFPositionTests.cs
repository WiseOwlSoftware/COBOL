// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// TEST-NUMVAL-F's §2023:15.95.4 position legs. Two defects pinned here: (1) the r1b/r1c
/// misdispatch — a scan that BROKE on a real character with no significand digit yet returned LENGTH+1
/// (leg c) where leg b requires that character's own position ("Otherwise, if one or more characters are in
/// error, the position of the first character in error"; leg c's NOTE lists only no-character-in-error
/// shapes — zero-length, all-spaces, valid-but-incomplete); (2) the absent r1b sub-note 6 capacity leg —
/// under standard-decimal arithmetic a conforming argument whose magnitude exceeds the SDIDI's range
/// (±9.999…E+6144, §2023:8.8.1.5.2 NOTE 2) must return the position of the FIRST DIGIT of the exponent, and
/// NvfScan checked only the significand digit cap and the exponent digit count, so "1E+9999" reported 0.
/// Native arithmetic has NO capacity leg — r1b.6 names only the standard modes — and underflow is not
/// "exceeds the capacity" (the value twin's subnormal re-round disposes of it).
/// </summary>
public sealed class TestNumvalFPositionTests
{
    [Theory]
    // r1b with no significand digit scanned — the broke-on position, NOT length+1.
    [InlineData("ABC", 1)]
    [InlineData("$1.5", 1)]
    [InlineData("--1", 2)]      // the second sign is the character in error (one leading sign in the format)
    [InlineData("+.A", 3)]
    [InlineData("E+1", 1)]      // an exponent with no significand: 'E' itself is in error
    // r1c — ran off the end with valid-but-incomplete content (the spec NOTE's own examples).
    [InlineData("", 1)]
    [InlineData("   ", 4)]
    [InlineData(" +.", 4)]
    [InlineData("1E", 3)]       // dangling E — incomplete, length+1
    [InlineData("1E+", 4)]      // E-sign with no digit — incomplete, length+1
    // r1b after `E{+|-}`: a character that is not a digit or a space IS in error (§2023:15.69.3 AR1:
    // n is 1..4 digits); only text that ENDS there is r1c. The exponent arm answers the broke-on position, not LENGTH+1, for all of these.
    [InlineData("12.34E+AB", 8)]
    [InlineData("1E++2", 4)]
    [InlineData("1E-X", 4)]
    [InlineData("1E+ A", 5)]    // the space-string after the sign is legal; the A is the first character in error
    [InlineData("1E+1A", 5)]    // one exponent digit, then a trailing character in error
    [InlineData("1E+ ", 5)]     // ends after the sign and its legal space-string: r1c, LENGTH+1
    // r1b after digits — unchanged behavior, guarded here.
    [InlineData("1.5X", 4)]
    [InlineData("1E2", 3)]      // §2023:15.69.3: the sign is REQUIRED once E is written
    [InlineData("1.5E2", 5)]    // GnuCOBOL reads this as 150; the standard refuses it, and NUMVAL-F rides this same scan
    [InlineData("1.5e2", 5)]    // the same with a lowercase e
    [InlineData("0 1E+2", 3)]   // r1b.1 — the spec's own embedded-space example
    [InlineData("1 2E+3", 3)]   // the same, one position along
    // §2023:15.69.3 AR5: "Embedded spaces in argument-1 are ignored except between the first numeric digit and the last
    // digit that precedes a letter 'E'" — a space inside the exponent's n is ignored, so the digits around it are one n.
    [InlineData("1E+1 234", 0)]
    [InlineData("1E+1 2345", 9)]  // a five-digit n: its fifth digit is the character in error
    [InlineData("1E + 1 2", 0)]
    [InlineData("1E+12345", 8)]  // a CONTIGUOUS fifth exponent digit IS r1 b) 5's shape — its own position
    // Conforming.
    [InlineData("1.5E+3", 0)]
    [InlineData("1E+ 1234", 0)]  // the figure's [space-string] between the exponent sign and n
    [InlineData("1E+1234 ", 0)]  // the figure's trailing [space-string] after n
    [InlineData(" -  .5  ", 0)]
    public void Native_PositionLegs(string text, long expected) =>
        Assert.Equal(expected, CobolIntrinsics.TestNumvalF(text));

    [Theory]
    // r1b.6 under standard-decimal (digitCap 34, capacityExponent 6144): magnitude past the SDIDI's +6144 adjusted exponent →
    // the exponent's FIRST digit. Hand-derived: "1E+9999" msd exp 9999 → first exp digit at 4;
    // "123E+6143" msd exp 2+6143 = 6145 → digit '6' at 6; "1E+ 9999" spaces after the sign are legal (r5).
    [InlineData("1E+9999", 4)]
    [InlineData("123E+6143", 6)]
    [InlineData("1E+ 9999", 5)]
    [InlineData("-9.9E+6144", 0)]   // msd exp 6144 — exactly representable, conforms
    [InlineData("1E+6144", 0)]
    [InlineData("0E+9999", 0)]      // zero has no magnitude to exceed anything
    [InlineData("1E-9999", 0)]      // underflow is NOT "exceeds the capacity" (r1b.6 is overflow only)
    [InlineData(".001E+6148", 7)]   // msd exp -3+6148 = 6145 → overflow; the exponent's first digit is at 7
    public void StandardDecimal_CapacityLeg(string text, long expected) =>
        Assert.Equal(expected, CobolIntrinsics.TestNumvalF(text, digitCap: 34, capacityExponent: 6144));

    [Theory]
    // r1b.6 under 2014 standard arithmetic (capacityExponent 999): the item reaches 10**1000 - 10**968
    // (§2014:8.8.1.3.1.1). "15E+999" msd exp 1000 → the exponent's first digit at 5; "1.5E+999" msd exp 999 conforms.
    [InlineData("1.5E+999", 0)]
    [InlineData("15E+999", 5)]
    [InlineData("1E+1000", 4)]
    [InlineData("1E-1234", 0)]
    public void Standard2014_CapacityLeg(string text, long expected) =>
        Assert.Equal(expected, CobolIntrinsics.TestNumvalF(text, capacityExponent: 999));

    [Theory]
    // 2002: "n is one, two, or three digits representing the exponent" (§2002:15.56.2 AR1), and "the character in
    // error for the exponent of an argument that is greater than 3 digits is the position of the 4th digit of the exponent"
    // (§2002:15.77.3 RV1 NOTE 2).
    [InlineData("1.5E+123", 0)]
    [InlineData("1.5E+1234", 9)]
    [InlineData("1E-0002", 7)]
    [InlineData(" 2E + 1000 ", 10)]
    public void ThreeExponentDigits_2002(string text, long expected) =>
        Assert.Equal(expected, CobolIntrinsics.TestNumvalF(text, exponentDigits: 3, embeddedSpacesIgnored: false));

    [Theory]
    // 2002 has no AR5: §2002:15.56.2 AR1's figure admits spaces around n and not inside it, so a space ends n and the
    // next non-space character is the first character in error (§2002:15.77.3 RV1b).
    [InlineData("1E+1 234", 6)]
    [InlineData("1E + 1 2", 8)]
    [InlineData("1E+12 ", 0)]
    [InlineData("1E+ 12", 0)]
    public void ExponentSpace_2002(string text, long expected) =>
        Assert.Equal(expected, CobolIntrinsics.TestNumvalF(text, exponentDigits: 3, embeddedSpacesIgnored: false));

    [Theory]
    // A space after a decimal point no digit precedes (kb/Work PB7654). At 2002 the figure's ". digit" alternative puts the
    // digit straight after the point (§2002:15.56.2 AR1), so the space is the first character in error (§2002:15.77.3 RV1b);
    // text that ends at the point is RV1c's incomplete leg, LENGTH+1.
    [InlineData(" . 5", 3)]
    [InlineData(" +.        ", 4)]
    [InlineData("+ .", 4)]
    [InlineData(" +.", 4)]
    [InlineData(". E+1", 2)]
    [InlineData(" .5 ", 0)]
    public void LonePointSpace_2002(string text, long expected) =>
        Assert.Equal(expected, CobolIntrinsics.TestNumvalF(text, exponentDigits: 3, embeddedSpacesIgnored: false));

    [Theory]
    // From 2014 AR5 ignores the same space, an embedded space before the first digit (§2014:15.64.2 AR5): " . 5" conforms,
    // and " +." followed by spaces is incomplete, LENGTH+1; a space after the first digit is still in error.
    [InlineData(" . 5", 0)]
    [InlineData(" +.        ", 12)]
    [InlineData("+ . 5E+1", 0)]
    [InlineData("1. 5", 4)]
    public void LonePointSpace_From2014(string text, long expected) =>
        Assert.Equal(expected, CobolIntrinsics.TestNumvalF(text));

    [Fact]
    public void Native_HasNoCapacityLeg() =>
        // r1b.6 names only standard-decimal and standard-binary; native (cap 31) reports 0 — conforming —
        // and the native value path's own saturation/approximation disposes of the magnitude.
        Assert.Equal(0L, CobolIntrinsics.TestNumvalF("1E+9999"));
}
