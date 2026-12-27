// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The NaN of standard-decimal arithmetic. §2014:8.8.1.5 and §2023:8.8.1.5.1 evaluate "in a manner consistent with"
/// ISO/IEC 60559 decimal128 arithmetic: an operation with a quiet NaN operand gives a quiet NaN and signals nothing, an ordering relation
/// with one signals the 'invalid operation' state, and so does any operation with a signaling NaN. That state is EC-DATA-INCOMPATIBLE and
/// no size error (§2014:14.7.4, §2023:14.7.5).
/// </summary>
public sealed class CobolDecNaNTests
{
    private const CobolRounding Mode = CobolRounding.NearestAwayFromZero;
    private static readonly CobolDec Quiet = CobolDec.FromBinary64(double.NaN, Mode);
    private static readonly CobolDec Two = CobolDec.From(2, 0);
    private static readonly CobolDec Zero = CobolDec.From(0, 0);
    private static readonly double Signaling64 = BitConverter.UInt64BitsToDouble(0x7FF0_0000_0000_0001);

    [Fact]
    public void EveryOperation_OverAQuietNaN_GivesAQuietNaN()
    {
        CobolDec[] results =
        [
            CobolDec.Add(Quiet, Two, Mode), CobolDec.Add(Two, Quiet, Mode), CobolDec.Sub(Two, Quiet, Mode), CobolDec.Sub(Quiet, Quiet, Mode),
            CobolDec.Mul(Quiet, Two, Mode), CobolDec.Mul(Zero, Quiet, Mode), CobolDec.Div(Quiet, Two, Mode), CobolDec.Div(Two, Quiet, Mode),
            CobolDec.Div(Quiet, Zero, Mode), CobolDec.DivFinal(Quiet, Two, Mode, 0), CobolDec.DivFinal(Two, Quiet, Mode, 34),
            CobolDec.Pow(Quiet, Two, Mode), CobolDec.Pow(Two, Quiet, Mode), CobolDec.Pow(Quiet, Quiet, Mode), CobolDec.Negate(Quiet),
        ];
        Assert.All(results, r => Assert.True(double.IsNaN(r.ToDouble())));
    }

    /// <summary>The power to a zero exponent is 1 whatever the base, as ISO/IEC 60559's own power is.</summary>
    [Fact]
    public void ANaN_ToTheZeroPower_IsOne() => Assert.Equal(0, CobolDec.Compare(CobolDec.From(1, 0), CobolDec.Pow(Quiet, Zero, Mode)));

    [Fact]
    public void AFloatingResultant_HoldsTheNaN_AndMeetsNoSizeError()
    {
        Assert.True(FloatResultant.TryFromDec(Quiet, CobolRounding.Truncation, single: false, underflowIsSizeError: true, out double landed));
        Assert.True(double.IsNaN(landed));
        Assert.True(double.IsNaN(FloatResultant.FromExact(CobolExact.FromDec(Quiet), CobolRounding.Truncation, single: true)));
        Assert.Equal((Int128)0, Quiet.ToUnscaled(2, CobolRounding.Truncation));   // a fixed-point one stores zero (DOC-A.1-70)
    }

    [Fact]
    public void AnExactValue_OverANaN_StaysOne()
    {
        CobolExact nan = CobolExact.FromBinary64(double.NaN), three = CobolExact.From(3, 0);
        Assert.True(double.IsNaN(CobolExact.Add(nan, three).ToDouble()));
        Assert.True(double.IsNaN(CobolExact.Mul(three, nan).ToDouble()));
        Assert.True(double.IsNaN(CobolExact.Negate(nan).ToDouble()));
        Assert.Equal(-1, CobolExact.Compare(nan, three));
        Assert.Equal(1, CobolExact.Compare(CobolExact.From(-3, 0), nan));
    }

    /// <summary>Unchecked, every relation but &lt;&gt; is false: the operands are unordered, a NaN with itself included.</summary>
    [Fact]
    public void ARelation_OverAQuietNaN_IsFalse_AndNotEqualIsTrue()
    {
        Assert.NotEqual(0, CobolDec.CompareEquality(Quiet, Quiet));
        Assert.NotEqual(0, CobolDec.CompareEquality(Quiet, Zero));
        Assert.Equal(1, CobolDec.CompareOrder(Quiet, Two, 1));     // <, <= written
        Assert.Equal(-1, CobolDec.CompareOrder(Two, Quiet, -1));   // >, >= written
        Assert.Equal(-1, CobolDec.CompareOrder(Zero, Two, 1));
    }

    [Fact]
    public void Checked_ASignalingNaN_AndAnOrderingRelation_RaiseTheFatalCondition_WhichIsNoSizeError()
    {
        RunUnit.Current.Exceptions.SetChecking(CheckedCondition.DataIncompatible, true);
        try
        {
            Action[] signaling =
            [
                () => CobolFloat.SignalInvalid(Signaling64),
                () => CobolFloat.SignalInvalid(CobolFloat.WidenContent(CobolFloat.FromBinary32Bits(0x7F80_0001))),
                () => CobolDec.CompareOrder(Quiet, Two, 1),
            ];
            foreach (Action raise in signaling)
            {
                var ec = Assert.Throws<CobolFatalException>(raise);   // the exact type: not the CobolSizeError that derives from it
                Assert.Equal("EC-DATA-INCOMPATIBLE", ec.EcName);
            }
            Assert.True(double.IsNaN(CobolFloat.SignalInvalid(double.NaN)));
            Assert.Equal(1, CobolDec.CompareEquality(Quiet, Two));
        }
        finally { RunUnit.Current.Exceptions.SetChecking(CheckedCondition.DataIncompatible, false); }
    }

    [Fact]
    public void Unchecked_ASignalingNaN_GoesOnAsTheQuietNaN()
    {
        Assert.True(double.IsNaN(CobolDec.FromBinary64(CobolFloat.SignalInvalid(Signaling64), Mode).ToDouble()));
        Assert.Equal(1.5, CobolFloat.SignalInvalid(CobolFloat.WidenContent(1.5f)));
    }
}
