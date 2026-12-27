using System.Globalization;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The PACKED-DECIMAL image of a value and of a zero with a sign (<c>NumericImage.FormatImage</c>, <c>FormatImageSendersSign</c>,
/// <c>ParseImage</c>, <c>ImageIsNegative</c>). The expected bytes are written out here from the documented representation (DOC-A.1-215,
/// §2023:13.18.60.4 GR11): two digits a byte, most significant first, padded on the left with a zero nibble, and a trailing sign
/// nibble, C positive and D negative. The lengths cross the 64-bit and the 128-bit arithmetic of the encoder and the decoder.
/// </summary>
public sealed class PackedImageSignTests
{
    private const string Digits = "98765432109876543210987654321098765432";

    private static NumProfile Packed(int digits) => new()
    {
        Digits = digits,
        FractionDigits = 0,
        Signed = true,
        SignKind = NumericSign.BinaryMinus,
        Truncation = NumericTruncation.DigitCount,
        ByteForm = NumericByteForm.Packed,
        StorageLength = digits / 2 + 1,
    };

    /// <summary>The bytes of <paramref name="digits"/> (as many as the item has) and a sign nibble.</summary>
    private static string Bytes(string digits, char sign)
    {
        string nibbles = (digits.Length % 2 == 0 ? "0" : "") + digits + sign;
        return string.Concat(Enumerable.Range(0, nibbles.Length / 2)
            .Select(i => (char)byte.Parse(nibbles.AsSpan(2 * i, 2), NumberStyles.HexNumber, CultureInfo.InvariantCulture)));
    }

    public static TheoryData<int> Lengths => [1, 2, 3, 17, 18, 19, 20, 31, 37];

    [Theory, MemberData(nameof(Lengths))]
    public void AValue_IsItsDigitsAndItsSignNibble(int length)
    {
        string digits = Digits[..length];
        var item = Packed(length);
        Int128 value = Int128.Parse(digits, CultureInfo.InvariantCulture);
        Assert.Equal(Bytes(digits, 'C'), NumericImage.FormatImage(value, item));
        Assert.Equal(Bytes(digits, 'D'), NumericImage.FormatImage(-value, item));
        Assert.Equal(value, NumericImage.ParseImage(Bytes(digits, 'C'), item));
        Assert.Equal(-value, NumericImage.ParseImage(Bytes(digits, 'D'), item));
    }

    /// <summary>The picture holds the low digits only (§2023:14.6.8.2 GR4: "zero fill or truncation on either end").</summary>
    [Theory, MemberData(nameof(Lengths))]
    public void AValueLongerThanThePicture_KeepsItsLowDigits(int length)
    {
        string digits = Digits[..length];
        Int128 longer = Int128.Parse("1" + digits, CultureInfo.InvariantCulture);
        Assert.Equal(Bytes(digits, 'D'), NumericImage.FormatImage(-longer, Packed(length)));
    }

    /// <summary>"The sign of the numeric value shall be represented in the receiving operand" (§2023:14.9.25.4 GR6d.2.a): a zero
    /// takes the sender's sign, and a store by value writes a positive zero.</summary>
    [Theory, MemberData(nameof(Lengths))]
    public void AZero_HoldsTheSendersSign(int length)
    {
        var item = Packed(length);
        string zeros = new('0', length);
        Assert.Equal(Bytes(zeros, 'D'), NumericImage.FormatImageSendersSign((Int128)0, true, item));
        Assert.Equal(Bytes(zeros, 'C'), NumericImage.FormatImageSendersSign((Int128)0, false, item));
        Assert.Equal(Bytes(zeros, 'C'), NumericImage.FormatImage((Int128)0, item));
        Assert.True(ZonedImage.ImageIsNegative(Bytes(zeros, 'D'), item));
        Assert.False(ZonedImage.ImageIsNegative(Bytes(zeros, 'C'), item));
        Assert.Equal((Int128)0, NumericImage.ParseImage(Bytes(zeros, 'D'), item));
    }

    /// <summary>A floating-point item's zero has the sign ISO/IEC 60559 represents, and the store places the sender's.</summary>
    [Fact]
    public void AFloatingPointZero_HoldsTheSendersSign()
    {
        Assert.True(double.IsNegative(CobolFloat.SendersSign(0.0, true)));
        Assert.False(double.IsNegative(CobolFloat.SendersSign(0.0, false)));
        Assert.Equal(-1.5, CobolFloat.SendersSign(-1.5, true));
        Assert.True(float.IsNegative(CobolFloat.SendersSignSingle(0f, true)));
        Assert.False(float.IsNegative(CobolFloat.SendersSignSingle(0f, false)));
        Assert.True(NumericImage.IsNegativeContent(-0.0));
        Assert.False(NumericImage.IsNegativeContent(0.0));
        Assert.True(NumericImage.IsNegativeContent(-2.0));
    }
}
