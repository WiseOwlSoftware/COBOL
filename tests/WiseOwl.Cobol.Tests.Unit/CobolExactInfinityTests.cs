using WiseOwl.Cobol.Runtime;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>A float item's infinity on the exact native carrier (PB8253): it is ordered and selected as its binary64 (§2023:15.59.4 RV1 returns "the content of the
/// argument-1"), an operation over it is a binary64 one, its SDIDI image is the infinity too (<see cref="CobolDec"/>), and only the standard-decimal lift
/// (§2023:8.8.1.5.2 GR2) and an operation of two finite operands that leaves the range (§2023:14.7.5 case 5) raise EC-SIZE-OVERFLOW.</summary>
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
    public void TheStandardDecimalLift_RaisesOverflow()
    {
        Assert.Equal("EC-SIZE-OVERFLOW", Assert.Throws<CobolSizeError>(() => CobolDec.FromBinary64(double.PositiveInfinity, CobolRounding.Truncation)).EcName);
        Assert.Equal("EC-SIZE-OVERFLOW", Assert.Throws<CobolSizeError>(() => CobolDec.FromApproximation(double.NegativeInfinity)).EcName);
    }

    /// <summary>Every operation of the SDIDI over an infinite image is the binary64 operation of ISO/IEC 60559 over the values.</summary>
    [Theory]
    [InlineData(double.PositiveInfinity, 5)]
    [InlineData(double.NegativeInfinity, 5)]
    [InlineData(5, double.PositiveInfinity)]
    [InlineData(-5, double.NegativeInfinity)]
    [InlineData(double.PositiveInfinity, double.PositiveInfinity)]
    [InlineData(double.PositiveInfinity, double.NegativeInfinity)]
    [InlineData(double.NaN, double.PositiveInfinity)]
    public void AnOperationOverAnInfiniteImage_IsItsBinary64Operation(double x, double y)
    {
        CobolDec a = CobolExact.FromBinary64(x).Image, b = CobolExact.FromBinary64(y).Image;
        const CobolRounding Mode = CobolRounding.NearestEven;
        Assert.Equal(x, a.ToDouble());
        Assert.Equal((float)y, b.ToSingle());
        Assert.Equal(x + y, CobolDec.Add(a, b, Mode).ToDouble());
        Assert.Equal(x - y, CobolDec.Sub(a, b, Mode).ToDouble());
        Assert.Equal(x * y, CobolDec.Mul(a, b, Mode).ToDouble());
        Assert.Equal(double.IsFinite(x) ? 0.0 : x / y, CobolDec.Div(a, b, Mode).ToDouble());   // an SDIDI has one zero, without a sign
        Assert.Equal(double.IsFinite(x) ? 0.0 : x / y, CobolDec.DivTruncatedToOdd(a, b, 9).ToDouble());
        Assert.Equal(-x, CobolDec.Negate(a).ToDouble());
        if (!double.IsNaN(x)) Assert.Equal(x.CompareTo(y), CobolDec.Compare(a, b));
    }

    [Fact]
    public void AnInfiniteImage_HasTheUnaryValuesOfIso60559_AndAFixedPointLandingStoresZeroOrIsASizeError()
    {
        CobolDec plus = Plus.Image, minus = Minus.Image;
        Assert.Equal(double.NegativeInfinity, minus.FloorToInteger().ToDouble());
        Assert.Equal(double.PositiveInfinity, plus.TruncateToInteger().ToDouble());
        Assert.Equal(double.PositiveInfinity, CobolDec.Sqrt(plus, CobolRounding.NearestEven).ToDouble());
        Assert.Equal(1.0, CobolDec.Pow(plus, CobolDec.From(0, 0), CobolRounding.NearestEven).ToDouble());
        Assert.Equal(0.0, CobolDec.Pow(plus, CobolDec.From(-2, 0), CobolRounding.NearestEven).ToDouble());
        Assert.Equal((Int128)0, plus.ToUnscaled(2, CobolRounding.Truncation));
        Assert.Throws<CobolSizeError>(() => plus.ToUnscaledChecked(2, CobolRounding.Truncation));
        Assert.Equal(double.PositiveInfinity, CobolExact.FromDec(plus).ToDouble());
        Assert.Equal("Infinity", plus.ToFunctionText());
    }
}
