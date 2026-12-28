// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Runtime.Values.Text;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE PINNED BYTES (V59 step 3 — the codec). Every expected value here is computed FROM the pinned
/// representation, never from observed output: ISO/IEC 1989:2023 §2023:13.18.60.4 GR4 gives USAGE BINARY "a radix of
/// 2" and leaves the rest to the implementor, GR11 gives PACKED-DECIMAL "a radix of 10 … the minimum possible
/// configuration", and §2023:4.2.16 (Annex A.1 items 205/215) obliges us to DOCUMENT our choice — so these vectors
/// ARE that documentation, executable.
/// <para>
/// Wise Owl COBOL's choices, each following the IBM / Micro Focus / GnuCOBOL survey so a data file interchanges:
/// BINARY is two's complement BIG-ENDIAN in exactly <c>StorageLength</c> bytes; PACKED is BCD two digits per
/// byte with a trailing sign nibble <c>0xC</c>/<c>0xD</c>, or <c>0xF</c> when the item has no operational sign;
/// PACKED WITH NO SIGN (COBOL-2023) has no sign nibble at all.
/// </para>
/// <para>
/// The profiles are built through the COMPILER's own <c>PicInfo</c> mapping, so a test passing here is a
/// statement about what the compiler actually emits, not about a hand-written profile.
/// </para>
/// </summary>
public sealed class RecordImageCodecTests
{
    private static NumProfile P(Usage usage, int digits, bool signed, int scale = 0, bool noSign = false)
    {
        var pic = new PicInfo(PicCategory.Numeric, usage, Length: digits, Digits: digits, Scale: scale,
            Signed: signed) { PackedNoSign = noSign };
        return new NumProfile
        {
            Digits = digits,
            FractionDigits = scale,
            Signed = signed,
            SignKind = usage is Usage.Display ? NumericSign.TrailingOverpunch : NumericSign.BinaryMinus,
            Truncation = pic.Truncation,
            ByteForm = pic.ByteForm,
            StorageLength = pic.StorageWidth,
        };
    }

    private static string Bytes(params int[] bytes)
    {
        var chars = new char[bytes.Length];
        for (int i = 0; i < bytes.Length; i++) chars[i] = StorageByte.ToChar((byte)bytes[i]);   // the storage-byte law
        return new string(chars);
    }

    /// <summary>The image's BYTES in hex — each character read back through the storage-byte law, so the assertion is
    /// about the bytes a medium would carry, and a character that is not a byte image fails it visibly.</summary>
    private static string Hex(string image) => string.Join(" ", image.Select(c =>
        StorageByte.HasByte(c) ? StorageByte.ToByte(c).ToString("X2") : $"U+{(int)c:X4}"));

    private static void AssertImage(string expected, string actual) =>
        Assert.Equal(Hex(expected), Hex(actual));   // hex on failure — a raw Latin-1 diff is unreadable

    /// <summary>Every packed description of 1 to 31 digits, with a sign, without one and WITH NO SIGN, at the values where its digits, its bytes and the carrier of its arithmetic change: the
    /// nibbles are the decimal digits, right-aligned over zeros, then the sign nibble when the form has one, and an image reads back as the value it was made from.</summary>
    [Fact]
    public void Packed_EveryDigitCount_WritesItsDecimalDigits_AndReadsThemBack()
    {
        for (int digits = 1; digits <= 31; digits++)
            foreach (var (signed, noSign) in ((bool, bool)[])[(true, false), (false, false), (false, true)])
            {
                var item = P(Usage.Packed, digits, signed, noSign: noSign);
                string nines = new('9', digits), mixed = "1234567890987654321012345678901"[..digits];
                foreach (string text in (string[])["0", "1", "9", "10", "99", "100", nines, mixed, nines[1..] + "0", "1" + new string('0', digits - 1), "7" + nines])
                    foreach (bool negative in (bool[])[false, true])
                    {
                        Int128 value = Int128.Parse(text.Length == 0 ? "0" : text);
                        string kept = text.Length > digits ? text[^digits..] : text;   // the digits a longer value does not keep are its high-order ones
                        bool minus = negative && signed && value != 0;
                        string sign = noSign ? "" : !signed ? "F" : minus ? "D" : "C";
                        string nibbles = kept.PadLeft(2 * item.StorageLength - sign.Length, '0') + sign;
                        string image = NumericImage.FormatImage(negative ? -value : value, item);
                        Assert.Equal(nibbles, Hex(image).Replace(" ", ""));
                        Assert.Equal(minus ? -Int128.Parse(kept) : Int128.Parse(kept), NumericImage.ParseImage(image, item));
                    }
            }
    }

    /// <summary>Every width of a binary item, at the ends of its range: the bytes are the two's complement of the value, most significant first, and read back as it.</summary>
    [Fact]
    public void Binary_EveryWidth_WritesItsTwosComplement_AndReadsItBack()
    {
        foreach (int width in (int[])[1, 2, 3, 4, 5, 6, 7, 8, 12, 16])
            foreach (bool signed in (bool[])[true, false])
            {
                var item = P(Usage.Binary, 4, signed) with { StorageLength = width };
                Int128 top = width == 16 ? Int128.MaxValue : (Int128.One << (8 * width - 1)) - 1;
                foreach (Int128 value in (Int128[])[0, 1, 127, top, top - 1, .. signed ? (Int128[])[-1, -128, -top, -top - 1] : width < 16 ? (Int128[])[top + 1, 2 * top + 1] : []])
                {
                    string image = NumericImage.FormatImage(value, item);
                    Assert.Equal(((UInt128)value).ToString("X32")[^(2 * width)..], Hex(image).Replace(" ", ""));
                    Assert.Equal(value, NumericImage.ParseImage(image, item));
                }
            }
    }

    // ── BINARY: radix 2, two's complement, big-endian, StorageLength bytes (§2023:13.18.60.4 GR4) ──

    [Fact]
    public void Binary_Unsigned_IsBigEndianTwosComplement()
    {
        AssertImage(Bytes(0x04, 0xD2), NumericImage.FormatImage(1234, P(Usage.Binary, 4, signed: false)));
        AssertImage(Bytes(0x63), NumericImage.FormatImage(99, P(Usage.Binary, 2, signed: false)));
        AssertImage(Bytes(0x07, 0x5B, 0xCD, 0x15), NumericImage.FormatImage(123456789, P(Usage.Binary, 9, signed: false)));
    }

    [Fact]
    public void Binary_Signed_NegativeIsTwosComplement()
    {
        AssertImage(Bytes(0x04, 0xD2), NumericImage.FormatImage(1234, P(Usage.Binary, 4, signed: true)));
        AssertImage(Bytes(0xFB, 0x2E), NumericImage.FormatImage(-1234, P(Usage.Binary, 4, signed: true)));   // 65536−1234
        AssertImage(Bytes(0xFF), NumericImage.FormatImage(-1, P(Usage.Binary, 2, signed: true)));
        AssertImage(Bytes(0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF),
            NumericImage.FormatImage(-1, P(Usage.Binary, 18, signed: true)));
    }

    /// <summary>An UNSIGNED receiver holds the absolute value (ISO §2023:14.9.25.4 GR6d.2.b), so the image can never carry
    /// a two's-complement negative for one — a sign that leaked into the bytes would read back as an enormous
    /// positive.</summary>
    [Fact]
    public void Binary_Unsigned_StoresTheMagnitude()
    {
        AssertImage(Bytes(0x00, 0x05), NumericImage.FormatImage(-5, P(Usage.Binary, 4, signed: false)));
        Assert.Equal(5, NumericImage.ParseImage(Bytes(0x00, 0x05), P(Usage.Binary, 4, signed: false)));
    }

    /// <summary>The 16-byte tier: §2023:13.18.60.4 GR4 requires storage "sufficient … to contain the maximum range of
    /// values implied by the associated decimal picture character-string", and a signed 19-digit picture
    /// (max 10^19−1) does not fit 8 bytes (2^63−1 ≈ 9.22×10^18).</summary>
    [Fact]
    public void Binary_AboveEighteenDigits_TakesTheSixteenByteTier()
    {
        var p = P(Usage.Binary, 19, signed: true);
        Assert.Equal(16, p.StorageLength);
        Int128 v = Int128.Parse("1000000000000000000");   // 10^18 = 0x0DE0B6B3A7640000
        AssertImage(Bytes(0, 0, 0, 0, 0, 0, 0, 0, 0x0D, 0xE0, 0xB6, 0xB3, 0xA7, 0x64, 0x00, 0x00),
            NumericImage.FormatImage(v, p));
        Assert.Equal(v, NumericImage.ParseImage(NumericImage.FormatImage(v, p), p));
        Assert.Equal(-v, NumericImage.ParseImage(NumericImage.FormatImage(-v, p), p));
    }

    // ── PACKED-DECIMAL: radix 10 BCD, sign nibble 0xC/0xD/0xF (§2023:13.18.60.4 GR11) ──

    [Fact]
    public void Packed_SignNibbleIsCorDorF()
    {
        AssertImage(Bytes(0x01, 0x23, 0x4C), NumericImage.FormatImage(1234, P(Usage.Packed, 4, signed: true)));
        AssertImage(Bytes(0x01, 0x23, 0x4D), NumericImage.FormatImage(-1234, P(Usage.Packed, 4, signed: true)));
        AssertImage(Bytes(0x01, 0x23, 0x4F), NumericImage.FormatImage(1234, P(Usage.Packed, 4, signed: false)));
    }

    /// <summary>The implied decimal point occupies no nibble — the image is the UNSCALED digit run, exactly as
    /// the value is held in storage (§2023:13.18.40.4: V occupies no position). <c>PIC S9(3)V99 COMP-3</c> = 5 digits.</summary>
    [Fact]
    public void Packed_ScaleIsImplied_NotRepresented()
    {
        AssertImage(Bytes(0x12, 0x34, 0x5C), NumericImage.FormatImage(12345, P(Usage.Packed, 5, signed: true, scale: 2)));
    }

    /// <summary>⛔ THE COLLISION: at an ODD digit count the signed and WITH NO SIGN forms occupy the SAME number
    /// of bytes and lay them out DIFFERENTLY. This is why the byte FORM, never the width, decides whether a
    /// sign nibble is present — a decoder inferring it from the byte count reads 123's last digit as a sign.</summary>
    [Fact]
    public void Packed_WithNoSign_SameWidth_DifferentBytes()
    {
        var signed3 = P(Usage.Packed, 3, signed: true);
        var noSign3 = P(Usage.Packed, 3, signed: false, noSign: true);
        Assert.Equal(2, signed3.StorageLength);
        Assert.Equal(2, noSign3.StorageLength);
        AssertImage(Bytes(0x12, 0x3C), NumericImage.FormatImage(123, signed3));
        AssertImage(Bytes(0x01, 0x23), NumericImage.FormatImage(123, noSign3));
        Assert.Equal(123, NumericImage.ParseImage(Bytes(0x01, 0x23), noSign3));
    }

    [Fact]
    public void Packed_WithNoSign_EvenDigits_IsPureBcd()
    {
        AssertImage(Bytes(0x12, 0x34), NumericImage.FormatImage(1234, P(Usage.Packed, 4, signed: false, noSign: true)));
    }

    /// <summary>Every packed producer agrees on the sign READING: 0xB and 0xD are negative, everything else
    /// positive. A file written by another COBOL system decodes correctly.</summary>
    [Theory]
    [InlineData(0x0C, 1234)]
    [InlineData(0x0F, 1234)]
    [InlineData(0x0A, 1234)]
    [InlineData(0x0E, 1234)]
    [InlineData(0x0D, -1234)]
    [InlineData(0x0B, -1234)]
    public void Packed_ForeignSignNibbles_Decode(int nibble, int expected)
    {
        var p = P(Usage.Packed, 4, signed: true);
        Assert.Equal(expected, NumericImage.ParseImage(Bytes(0x01, 0x23, 0x40 | nibble), p));
    }

    // ── ZONED: unchanged, and the codec routes to it ──

    [Fact]
    public void Zoned_RoutesToTheDisplayImage()
    {
        var p = P(Usage.Display, 4, signed: false);
        Assert.Equal("1234", NumericImage.FormatImage(1234, p));
        Assert.Equal(ZonedImage.FormatDisplay(1234, p), NumericImage.FormatImage(1234, p));
        Assert.Equal(1234, NumericImage.ParseImage("1234", p));
    }

    // ── The invariants that hold for EVERY form ──

    public static TheoryData<Usage, int, bool> Grid()
    {
        var data = new TheoryData<Usage, int, bool>();
        foreach (var usage in new[] { Usage.Display, Usage.Binary, Usage.Packed })
            foreach (int digits in new[] { 1, 2, 3, 4, 5, 9, 10, 18 })
                foreach (bool signed in new[] { false, true })
                    data.Add(usage, digits, signed);
        return data;
    }

    /// <summary>THE ONE-WIDTH INVARIANT at the codec: an item's image is EXACTLY the bytes it occupies in
    /// storage — the property <c>FUNCTION BYTE-LENGTH</c> (§2023:15.14.4 RV1) and <c>FUNCTION LENGTH</c> (§2023:15.50.4
    /// GR3) cannot disagree about.</summary>
    [Theory]
    [MemberData(nameof(Grid))]
    public void ImageIsExactlyTheStorageWidth(Usage usage, int digits, bool signed)
    {
        var p = P(usage, digits, signed);
        int expected = usage is Usage.Display ? digits : p.StorageLength;
        Assert.Equal(expected, NumericImage.FormatImage(0, p).Length);
        Assert.Equal(expected, NumericImage.FormatImage(signed ? -1 : 1, p).Length);
    }

    /// <summary>Every character the codec emits is a byte image under the storage-byte law (U+0000–U+00FE and U+FFFF
    /// for 0xFF) — any other character would be a byte the framing cannot write.</summary>
    [Theory]
    [MemberData(nameof(Grid))]
    public void EveryEmittedCharIsAByte(Usage usage, int digits, bool signed)
    {
        var p = P(usage, digits, signed);
        foreach (char c in NumericImage.FormatImage(signed ? -1 : 1, p))
            Assert.True(StorageByte.HasByte(c) && c != '\u00FF', $"U+{(int)c:X4} is not a storage-byte image");
    }

    [Theory]
    [MemberData(nameof(Grid))]
    public void RoundTrips(Usage usage, int digits, bool signed)
    {
        var p = P(usage, digits, signed);
        Int128 cap = Int128.One;
        for (int i = 0; i < digits; i++) cap *= 10;
        foreach (Int128 v in new[] { Int128.Zero, Int128.One, cap - 1, cap / 2 })
        {
            Assert.Equal(v, NumericImage.ParseImage(NumericImage.FormatImage(v, p), p));
            if (signed) Assert.Equal(-v, NumericImage.ParseImage(NumericImage.FormatImage(-v, p), p));
            else Assert.Equal(v, NumericImage.ParseImage(NumericImage.FormatImage(-v, p), p));   // magnitude (§2023:14.9.25.4 GR6d.2.b)
        }
    }

    /// <summary>A form-less profile (USAGE INDEX, §2023:13.18.60.4 GR10) at a byte boundary is a compiler invariant
    /// break. It fails LOUD — inventing bytes for it is the class of defect the codec exists to retire.</summary>
    [Fact]
    public void NoByteForm_FailsLoud()
    {
        var index = new NumProfile
        {
            Digits = 0, FractionDigits = 0, Signed = false,
            Truncation = NumericTruncation.DigitCount, ByteForm = NumericByteForm.None,
        };
        Assert.Throws<InvalidOperationException>(() => NumericImage.FormatImage(1, index));
        Assert.Throws<InvalidOperationException>(() => NumericImage.ParseImage("x", index));
    }
}
