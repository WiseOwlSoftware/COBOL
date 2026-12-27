// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The infinities of standard-decimal arithmetic. §2023:8.8.1.5.3 and §2014:8.8.1.5.2 perform the four operations as ISO/IEC 60559
/// specifies them, and Clause 6 of that standard is their arithmetic over an infinity, which decimal128 contains. A combination that signals the 'invalid
/// operation' state (infinity - infinity, infinity * 0, infinity / infinity) is EC-DATA-INCOMPATIBLE (§2023:8.8.1.5.1, §2014:8.8.1.5), no size error, and
/// unchecked a quiet NaN. Native arithmetic has the same results and signals nothing.
/// </summary>
public sealed class CobolDecInfinityTests
{
    private const CobolRounding Mode = CobolRounding.NearestAwayFromZero;
    private static readonly CobolDec Infinity = CobolDec.FromBinary64(double.PositiveInfinity, Mode);
    private static readonly CobolDec Minus = CobolDec.FromBinary64(double.NegativeInfinity, Mode);
    private static readonly CobolDec Native = CobolDec.OfNative(double.PositiveInfinity, Mode);
    private static readonly CobolDec Two = CobolDec.From(2, 0);
    private static readonly CobolDec Zero = CobolDec.From(0, 0);

    /// <summary>The largest finite decimal128 value's neighborhood: an infinity is larger than it.</summary>
    private static readonly CobolDec Huge = CobolDec.FromParsed(9, 6144, Mode);

    [Fact]
    public void AnInfinity_WithAFiniteOperand_IsExact()
    {
        Assert.Equal(double.PositiveInfinity, CobolDec.Add(Infinity, Two, Mode).ToDouble());
        Assert.Equal(double.PositiveInfinity, CobolDec.Add(Infinity, Infinity, Mode).ToDouble());
        Assert.Equal(double.NegativeInfinity, CobolDec.Sub(Two, Infinity, Mode).ToDouble());
        Assert.Equal(double.PositiveInfinity, CobolDec.Sub(Infinity, Minus, Mode).ToDouble());
        Assert.Equal(double.NegativeInfinity, CobolDec.Mul(Infinity, CobolDec.From(-2, 0), Mode).ToDouble());
        Assert.Equal(double.PositiveInfinity, CobolDec.Mul(Minus, Minus, Mode).ToDouble());
        Assert.Equal(double.NegativeInfinity, CobolDec.Div(Minus, Two, Mode).ToDouble());
        Assert.Equal(double.PositiveInfinity, CobolDec.DivFinal(Infinity, Two, Mode, 2).ToDouble());
        Assert.Equal(0, CobolDec.Compare(Zero, CobolDec.Div(Two, Infinity, Mode)));
        Assert.Equal(0, CobolDec.Compare(Zero, CobolDec.DivFinal(Two, Minus, Mode, 2)));
        Assert.Equal(double.NegativeInfinity, CobolDec.Negate(Infinity).ToDouble());
        Assert.Equal(double.PositiveInfinity, CobolDec.Sub(Infinity, Huge, Mode).ToDouble());
    }

    /// <summary>§2023:8.8.1.5.4 GR1 to GR3, each by its equivalent expression.</summary>
    [Fact]
    public void APower_OfAnInfinity_IsItsEquivalentExpression()
    {
        Assert.Equal(1.0, CobolDec.Pow(Infinity, Zero, Mode).ToDouble());
        Assert.Equal(double.PositiveInfinity, CobolDec.Pow(Minus, Two, Mode).ToDouble());
        Assert.Equal(double.NegativeInfinity, CobolDec.Pow(Minus, CobolDec.From(3, 0), Mode).ToDouble());
        Assert.Equal(0, CobolDec.Compare(Zero, CobolDec.Pow(Infinity, CobolDec.From(-2, 0), Mode)));
        Assert.Equal(double.PositiveInfinity, CobolDec.Pow(Two, Infinity, Mode).ToDouble());
        Assert.Equal(0, CobolDec.Compare(Zero, CobolDec.Pow(CobolDec.From(5, 1), Infinity, Mode)));
    }

    [Fact]
    public void AnInfinity_OrdersPastEveryFiniteValue_AndEqualsItself()
    {
        Assert.Equal(1, Math.Sign(CobolDec.Compare(Infinity, Huge)));
        Assert.Equal(-1, Math.Sign(CobolDec.Compare(Minus, Zero)));
        Assert.Equal(-1, Math.Sign(CobolDec.Compare(Minus, Infinity)));
        Assert.Equal(0, CobolDec.Compare(Infinity, Infinity));
        Assert.Equal(0, CobolDec.Compare(Infinity, Native));
    }

    private static Func<CobolDec>[] Invalid(CobolDec infinity) =>
    [
        () => CobolDec.Sub(infinity, infinity, Mode),
        () => CobolDec.Add(infinity, CobolDec.Negate(infinity), Mode),
        () => CobolDec.Mul(infinity, Zero, Mode),
        () => CobolDec.Mul(Zero, infinity, Mode),
        () => CobolDec.Div(infinity, infinity, Mode),
        () => CobolDec.DivFinal(infinity, infinity, Mode, 2),
    ];

    [Fact]
    public void Checked_AnInvalidOperation_RaisesTheFatalCondition_WhichIsNoSizeError()
    {
        RunUnit.Current.Exceptions.SetChecking(CheckedCondition.DataIncompatible, true);
        try
        {
            foreach (Func<CobolDec> operation in Invalid(Infinity))
            {
                var ec = Assert.Throws<CobolFatalException>(() => { operation(); });   // the exact type: not the CobolSizeError that derives from it
                Assert.Equal("EC-DATA-INCOMPATIBLE", ec.EcName);
            }
            // native arithmetic's infinity has the result and no condition
            Assert.All(Invalid(Native), operation => Assert.True(double.IsNaN(operation().ToDouble())));
        }
        finally { RunUnit.Current.Exceptions.SetChecking(CheckedCondition.DataIncompatible, false); }
    }

    [Fact]
    public void Unchecked_AnInvalidOperation_GivesAQuietNaN() =>
        Assert.All(Invalid(Infinity), operation => Assert.True(double.IsNaN(operation().ToDouble())));

    /// <summary>A zero divisor is the size error condition's own cause (§2023:14.7.5), for an infinite dividend too.</summary>
    [Fact]
    public void AnInfinity_OverZero_IsADivisionByZero() =>
        Assert.Equal("EC-SIZE-ZERO-DIVIDE", Assert.Throws<CobolSizeError>(() => CobolDec.Div(Infinity, Zero, Mode)).EcName);

    [Fact]
    public void ALanding_HoldsTheInfinity_OrIsASizeError()
    {
        Assert.True(FloatResultant.TryFromDec(Infinity, CobolRounding.Truncation, single: true, underflowIsSizeError: true, out double landed));
        Assert.Equal(double.PositiveInfinity, landed);
        Assert.Throws<CobolSizeError>(() => Infinity.ToUnscaledChecked(2, CobolRounding.Truncation));
        Assert.Equal((Int128)0, Infinity.ToUnscaled(2, CobolRounding.Truncation));   // unchecked, a fixed-point item stores zero (DOC-A.1-70)
    }

    /// <summary>No digits describe the value, so its text is a floating-point item's.</summary>
    [Fact]
    public void TheDeviceText_IsAFloatingPointItems()
    {
        Assert.Equal("Infinity", DeviceNumber.DeviceFunctionText(Infinity, commaMode: false));
        Assert.Equal("-Infinity", DeviceNumber.DeviceFunctionText(Minus, commaMode: false));
        Assert.Equal("NaN", DeviceNumber.DeviceFunctionText(CobolDec.FromBinary64(double.NaN, Mode), commaMode: false));
    }

    /// <summary>The conversion of an infinity into the item of COBOL 2014's standard arithmetic, which holds none, stays EC-SIZE-OVERFLOW (§2014:8.8.1.3.1 GR2).</summary>
    [Fact]
    public void TheStandardIntermediateDataItem_HoldsNoInfinity() =>
        Assert.Equal("EC-SIZE-OVERFLOW", Assert.Throws<CobolSizeError>(() => Native.ToSidi(Mode)).EcName);
}
