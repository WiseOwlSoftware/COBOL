// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Runtime.Values;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Runtime.Values.Tables;
using WiseOwl.Cobol.Runtime.Values.Text;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// <see cref="Occurrence"/> — an occurrence number as a subscript reads it, with the exact value beside the
/// saturated <c>long</c>. ISO §2023:8.4.2.3.4 GR2 — "If the value of the subscript is not a positive
/// integer or is less than one or is greater than the highest permissible occurrence number, the EC-BOUND-SUBSCRIPT
/// exception condition is set to exist" — needs an out-of-range subscript to STAY out of range through the narrowing
/// (so <see cref="Occurrence.Value"/> saturates), and a diagnostic needs the value the program holds (so
/// <see cref="Occurrence.ToString"/> is exact). The end-to-end termination text is asserted in the conformance
/// project (<c>WideSubscriptDiagnosticTests</c>); these are the seams a COBOL program cannot reach: the unsigned-wide
/// carrier, the scale arithmetic, and the expression intake's capacity.
/// </summary>
public sealed class OccurrenceTests
{
    private static NumProfile Profile(int digits, int fractionDigits, bool signed = false) => new()
    {
        Digits = digits, FractionDigits = fractionDigits, Signed = signed,
        Truncation = NumericTruncation.DigitCount, ByteForm = NumericByteForm.Zoned,
    };

    /// <summary>An <see cref="Int128"/> from its decimal text — C# has no literal past <c>ulong</c>.</summary>
    private static Int128 I(string digits) => Int128.Parse(digits, CultureInfo.InvariantCulture);

    [Fact]
    public void InRange_IsThePlainLong_AndConvertsBothWays()
    {
        Occurrence o = CobolPosition<PositionUse.Subscript>.Read(3L, Profile(4, 0));
        Assert.Equal(3L, o.Value);
        Assert.Equal("3", o.ToString());
        long asLong = o;
        Occurrence fromLong = asLong;
        Assert.Equal(3L, asLong);
        Assert.Equal(3L, fromLong.Value);
    }

    [Fact]
    public void WidePositive_SaturatesTheValue_AndKeepsTheExactText()
    {
        Occurrence o = CobolPosition<PositionUse.Subscript>.Read(I("100000000000000000001"), Profile(21, 0));
        Assert.Equal(long.MaxValue, o.Value);
        Assert.Equal("100000000000000000001", o.ToString());
    }

    [Fact]
    public void WideNegative_SaturatesTheValue_AndKeepsTheExactText()
    {
        Occurrence o = CobolPosition<PositionUse.Subscript>.Read(I("-100000000000000000001"), Profile(21, 0, signed: true));
        Assert.Equal(long.MinValue, o.Value);
        Assert.Equal("-100000000000000000001", o.ToString());
    }

    /// <summary>The message names the item's VALUE, not its storage: 10^20 + 1 stored at scale 2 is 10^22 + 100.</summary>
    [Fact]
    public void ScaledItem_NamesTheValueNotTheStorage()
    {
        Occurrence o = CobolPosition<PositionUse.Subscript>.Read(I("10000000000000000000100"), Profile(23, 2));
        Assert.Equal(long.MaxValue, o.Value);
        Assert.Equal("100000000000000000001", o.ToString());
    }

    /// <summary>A trailing-P item stores digits that are multiples of 10^|scale| (§2023:13.18.40.4 GR14): <c>5</c> at scale
    /// −20 is 5 × 10^20, past <c>long</c>, and the text says so.</summary>
    [Fact]
    public void TrailingP_NamesTheValueNotTheStorage()
    {
        Occurrence o = CobolPosition<PositionUse.Subscript>.Read(5L, Profile(1, -20));
        Assert.Equal(long.MaxValue, o.Value);
        Assert.Equal("500000000000000000000", o.ToString());
    }

    /// <summary>The unsigned-wide carrier (a 16-byte unsigned COMP-5 item) holds values past <c>Int128</c>: the
    /// occurrence is read as the UInt128 it is, so neither the saturation nor the text goes through an Int128 that
    /// cannot hold it.</summary>
    [Fact]
    public void UnsignedWide_PastInt128_KeepsTheExactText()
    {
        Occurrence o = CobolPosition<PositionUse.Subscript>.Read(UInt128.MaxValue, Profile(39, 0));
        Assert.Equal(long.MaxValue, o.Value);
        Assert.Equal("340282366920938463463374607431768211455", o.ToString());
    }

    /// <summary>A scale that divides a UInt128 back inside <c>long</c>'s range makes it a VALID occurrence. The read
    /// does not saturate every value past Int128 "whatever its fraction": this one positions 3402823669209384634, not the saturated
    /// <c>long</c>.</summary>
    [Fact]
    public void UnsignedWide_PastInt128_WithAScaleThatBringsItBackInside_IsThatOccurrence()
    {
        UInt128 pow20 = 1;
        for (int i = 0; i < 20; i++) pow20 *= 10;
        UInt128 value = (UInt128)3402823669209384634UL * pow20;
        Assert.True(value > (UInt128)Int128.MaxValue);
        Occurrence o = CobolPosition<PositionUse.Subscript>.Read(value, Profile(39, 20));
        Assert.Equal(3402823669209384634L, o.Value);
        Assert.Equal("3402823669209384634", o.ToString());
    }

    /// <summary>The expression intake keeps the EXACT integer up to the 38-digit segment temporary's capacity and
    /// saturates by sign past it (never wraps: a wrapped value could land back inside 1..n).</summary>
    [Fact]
    public void ExpressionIntake_IsExactToTheTemporarysCapacity_AndSaturatesBySign()
    {
        Int128 cap = I("99999999999999999999999999999999999999");
        Assert.Equal(I("1000000000000000000000"), CobolPosition<PositionUse.Subscript>.Value(I("1000000000000000000000"), 0));
        Assert.Equal(I("100000000000000000001"), CobolPosition<PositionUse.Subscript>.Value(I("10000000000000000000100"), 2));
        Assert.Equal(cap, CobolPosition<PositionUse.Subscript>.Value(Int128.MaxValue, 0));
        Assert.Equal(-cap, CobolPosition<PositionUse.Subscript>.Value(Int128.MinValue + 1, 0));
        Assert.Equal(cap, CobolPosition<PositionUse.Subscript>.Value(1, -40));
        Assert.Equal((Int128)5000, CobolPosition<PositionUse.Subscript>.Value(5, -3));
        Assert.Equal(cap, CobolPosition<PositionUse.Subscript>.ValueReal(1e300));
        Assert.Equal(-cap, CobolPosition<PositionUse.Subscript>.ValueReal(double.NegativeInfinity));
        Assert.Equal((Int128)0, CobolPosition<PositionUse.Subscript>.ValueReal(double.NaN));
        Assert.Equal((Int128)123456789012, CobolPosition<PositionUse.Subscript>.ValueReal(123456789012.0));
    }

    /// <summary>At the temporary's capacity the intake is exact up to 10^38 − 1 and clamps the exact value past it,
    /// for the SDIDI and binary64 carriers too: the double nearest 10^38 (99999999999999997748809823456034029568) is
    /// BELOW 10^38, so a pre-check written at 1e38 saturated values the temporary holds exactly (train 1053 review).</summary>
    [Fact]
    public void ExpressionIntake_AtTheCapacity_IsExactForEveryCarrier()
    {
        Int128 cap = I("99999999999999999999999999999999999999");
        Assert.Equal(I("99999999999999998000000000000000000000"),
            CobolPosition<PositionUse.Subscript>.ValueDec(CobolDec.From(99999999999999998, -21)));
        Assert.Equal(cap, CobolPosition<PositionUse.Subscript>.ValueDec(CobolDec.From(1, -38)));
        Assert.Equal(-cap, CobolPosition<PositionUse.Subscript>.ValueDec(CobolDec.From(-1, -38)));
        Assert.Equal(I("99999999999999997748809823456034029568"), CobolPosition<PositionUse.Subscript>.ValueReal(1e38));
        Assert.Equal(cap, CobolPosition<PositionUse.Subscript>.ValueReal(1.6e38));
        Assert.Equal(-cap, CobolPosition<PositionUse.Subscript>.ValueReal(-1.6e38));
    }

    // ── The reference-modification chain: the same carrier, the same exactness ──

    /// <summary>A reference-modifier position item reads exactly as a subscript does (§2023:8.4.3.3.4 GR5 over §2023:8.4.2.3.4 GR2):
    /// the saturated <c>long</c> beside the value the program holds, for every carrier.</summary>
    [Fact]
    public void RefModPosition_WideItem_KeepsTheExactText()
    {
        Occurrence o = CobolPosition<PositionUse.RefMod>.Read(I("100000000000000000001"), Profile(21, 0));
        Assert.Equal(long.MaxValue, o.Value);
        Assert.Equal("100000000000000000001", o.ToString());
        Occurrence scaled = CobolPosition<PositionUse.RefMod>.Read(I("10000000000000000000100"), Profile(23, 2));
        Assert.Equal("100000000000000000001", scaled.ToString());
        Occurrence inLong = CobolPosition<PositionUse.RefMod>.Read(5000000000L, Profile(10, 0));
        Assert.Equal(5000000000L, inLong.Value);
        Assert.Equal("5000000000", inLong.ToString());
    }

    /// <summary>The unsigned-wide carrier: read as the UInt128 it is, never saturated "whatever its fraction" to <c>long.MaxValue</c> for every value past Int128.
    /// A fraction is still a violation, and a scale that
    /// divides it back inside <c>long</c> makes it a valid position.</summary>
    [Fact]
    public void RefModPosition_UnsignedWide_IsReadAsItself()
    {
        Occurrence max = CobolPosition<PositionUse.RefMod>.Read(UInt128.MaxValue, Profile(39, 0));
        Assert.Equal(long.MaxValue, max.Value);
        Assert.Equal("340282366920938463463374607431768211455", max.ToString());
        UInt128 pow20 = 1;
        for (int i = 0; i < 20; i++) pow20 *= 10;
        Occurrence back = CobolPosition<PositionUse.RefMod>.Read((UInt128)3402823669209384634UL * pow20, Profile(39, 20));
        Assert.Equal(3402823669209384634L, back.Value);
        Assert.Throws<WiseOwl.Cobol.Runtime.Exceptions.CobolImplementorFatalException>(
            () => CobolPosition<PositionUse.RefMod>.Read(UInt128.MaxValue, Profile(39, 2)));
    }

    /// <summary>The expression intake keeps the EXACT integer (as the subscript use's does) and the position
    /// read after the temporary names it.</summary>
    [Fact]
    public void RefModValue_IsExact_AndTheReadAfterItNamesTheValue()
    {
        Int128 position = CobolPosition<PositionUse.RefMod>.Value(I("100000000000000000006"), 0);
        Assert.Equal(I("100000000000000000006"), position);
        Assert.Equal(I("99999999999999999999999999999999999999"), CobolPosition<PositionUse.RefMod>.Value(Int128.MaxValue, 0));
        Assert.Equal(I("100000000000000000000"), CobolPosition<PositionUse.RefMod>.ValueDec(CobolDec.From(1, -20)));
        Assert.Equal((Int128)123456789012, CobolPosition<PositionUse.RefMod>.ValueReal(123456789012.0));
        Occurrence o = CobolPosition<PositionUse.RefMod>.Read(position, Profile(38, 0, signed: true));
        Assert.Equal("100000000000000000006", o.ToString());
    }

    /// <summary>A SPECIFIED length is floored one above the omitted sentinel so it can never read as "to the end", and the
    /// floor keeps the exact text of the value it moved.</summary>
    [Fact]
    public void SpecifiedRefModLength_FloorKeepsTheValueTheProgramHolds()
    {
        Occurrence huge = CobolString.SpecifiedRefModLength(CobolPosition<PositionUse.RefMod>.Read(I("-100000000000000000001"), Profile(21, 0, signed: true)));
        Assert.Equal(CobolString.OmittedRefModLength + 1L, huge.Value);
        Assert.Equal("-100000000000000000001", huge.ToString());
        Occurrence minusInt = CobolString.SpecifiedRefModLength(-2147483648L);
        Assert.Equal(CobolString.OmittedRefModLength + 1L, minusInt.Value);
        Assert.Equal("-2147483648", minusInt.ToString());
        Assert.Equal(7L, CobolString.SpecifiedRefModLength(7L).Value);
        Assert.Equal("7", CobolString.SpecifiedRefModLength(7L).ToString());
    }

    /// <summary>The range test positions by the saturated long and the raise names the exact position, for the read, the
    /// write and the address; an in-range reference is unchanged.</summary>
    [Fact]
    public void RefModRaise_NamesTheExactPositions()
    {
        Occurrence wide = CobolPosition<PositionUse.RefMod>.Read(I("100000000000000000001"), Profile(21, 0));
        string read = Assert.Throws<WiseOwl.Cobol.Runtime.Exceptions.CobolImplementorFatalException>(() => CobolString.RefMod("ABCDE", wide, 1)).Message;
        Assert.Contains("(100000000000000000001:1) out of range for a 5-position item", read);
        string write = Assert.Throws<WiseOwl.Cobol.Runtime.Exceptions.CobolImplementorFatalException>(() => CobolString.SpliceInto("ABCDE", 1, wide, "z")).Message;
        Assert.Contains("(1:100000000000000000001) out of range for a 5-position receiver", write);
        string address = Assert.Throws<WiseOwl.Cobol.Runtime.Exceptions.CobolImplementorFatalException>(
            () => CobolString.RefModStartOffset(wide, CobolString.OmittedRefModLength, 5)).Message;
        Assert.Contains("(100000000000000000001:) out of range for a 5-position item", address);
        Assert.Equal("BC", CobolString.RefMod("ABCDE", 2, 2));
        Assert.Equal("BCDE", CobolString.RefMod("ABCDE", 2, CobolString.OmittedRefModLength));
        Assert.Equal(4, CobolString.RefModStartOffset(5, CobolString.OmittedRefModLength, 5));
        Assert.Equal("AzCDE", CobolString.SpliceInto("ABCDE", 2, 1, "z"));
    }

    /// <summary>A literal past <c>long</c> (<c>PositionWideConstant</c>) is the saturated long with the literal's text.</summary>
    [Theory]
    [InlineData("100000000000000000001", long.MaxValue, "100000000000000000001")]
    [InlineData("-100000000000000000001", long.MinValue, "-100000000000000000001")]
    [InlineData("+100000000000000000001", long.MaxValue, "100000000000000000001")]
    [InlineData("000000000000000000000000000000000000000000000000000000000000000000000000007", 7L, "7")]
    public void OfLiteral_SaturatesTheValue_AndKeepsTheLiteralsText(string literal, long value, string text)
    {
        Occurrence o = Occurrence.OfLiteral(literal);
        Assert.Equal(value, o.Value);
        Assert.Equal(text, o.ToString());
    }

    /// <summary>The temporary's value goes back through the subscript read, which is where the narrowing — and so the
    /// exact text — lives: an expression past <c>long</c> is named by its value.</summary>
    [Fact]
    public void ExpressionThenRead_NamesTheComputedValue()
    {
        Int128 position = CobolPosition<PositionUse.Subscript>.Value(I("100000000000000000006"), 0);
        Occurrence o = CobolPosition<PositionUse.Subscript>.Read(position, Profile(38, 0, signed: true));
        Assert.Equal(long.MaxValue, o.Value);
        Assert.Equal("100000000000000000006", o.ToString());
    }
}
