using WiseOwl.Cobol.Runtime;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>A float item's infinity on the exact native carrier (PB8253): it is ordered and selected as its binary64 (§2023:15.59.4 RV1 returns "the content of the
/// argument-1"), an operation over it is a binary64 one, and only the standard-decimal lift (§2023:8.8.1.5.2 GR2), a use that needs digits, and an
/// operation of two finite operands that leaves the range (§2023:14.7.5 case 5) raise EC-SIZE-OVERFLOW.</summary>
public class CobolExactInfinityTests
{
    private static readonly CobolExact Plus = CobolExact.FromBinary64(double.PositiveInfinity), Minus = CobolExact.FromBinary64(double.NegativeInfinity),
        NotANumber = CobolExact.FromBinary64(double.NaN), Huge = CobolExact.From(Int128.MaxValue, 0), Five = CobolExact.From(5, 0);

    [Fact]
    public void Compare_OrdersNaNThenMinusInfinityThenTheFiniteValuesThenInfinity()
    {
        CobolExact[] ascending = [NotANumber, Minus, CobolExact.Negate(Huge), Five, Huge, Plus];
        for (int i = 0; i < ascending.Length; i++)
            for (int j = 0; j < ascending.Length; j++)
                Assert.Equal(i.CompareTo(j), Math.Sign(CobolExact.Compare(ascending[i], ascending[j])));
    }

    [Fact]
    public void AnOperationOverAnInfinity_IsItsBinary64Operation()
    {
        Assert.Equal(double.PositiveInfinity, CobolExact.Add(Plus, Five).ToDouble());
        Assert.Equal(double.PositiveInfinity, CobolExact.Sub(Five, Minus).ToDouble());
        Assert.Equal(double.NegativeInfinity, CobolExact.Mul(Minus, Five).ToDouble());
        Assert.Equal(double.NegativeInfinity, CobolExact.Negate(Plus).ToDouble());
        Assert.True(double.IsNaN(CobolExact.Add(Plus, Minus).ToDouble()));
        Assert.Equal(double.NegativeInfinity, CobolExact.Pow(Minus, 3).ToDouble());
    }

    [Fact]
    public void TwoFiniteOperandsThatLeaveTheRange_RaiseOverflow()
    {
        var big = CobolExact.FromBinary64(1E+200);
        Assert.Equal("EC-SIZE-OVERFLOW", Assert.Throws<CobolSizeError>(() => CobolExact.Pow(big, 2)).EcName);
    }

    [Fact]
    public void AUseThatNeedsDigits_RaisesOverflow()
    {
        Assert.Equal("EC-SIZE-OVERFLOW", Assert.Throws<CobolSizeError>(() => Plus.Image).EcName);
        Assert.Equal("EC-SIZE-OVERFLOW", Assert.Throws<CobolSizeError>(() => CobolDec.FromBinary64(double.PositiveInfinity, CobolRounding.Truncation)).EcName);
    }
}
