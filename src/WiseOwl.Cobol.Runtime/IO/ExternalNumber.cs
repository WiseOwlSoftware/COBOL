// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// The text of a numeric item on the storage medium (ISO §2023:13.18.24.4 GR8 and GR10; Annex A.1 item 84, docs/conformance/7/DOC-A.1-84.md): what <see cref="RecordFormat"/> writes for an item a
/// FORMAT clause selects, and the item's bytes from that text.
/// <para><b>The text is one-to-one with the item's content, not with its value</b>, because reading restores "the same internal representation" (GR11) and one value has several: +12 in PIC S99 is
/// <c>1B</c> and <c>12</c>, +123 in a packed item ends in C or F, and zero has two signs. GR11 excepts no content, valid or not, so content that is no number has a text too. GR10 leaves the
/// representation to the implementor, "including any control information"; the control information here is what the sign position holds:</para>
/// <list type="bullet">
/// <item><c>+</c> or <c>-</c>: the operational sign of the form a store writes (GR8: "Signs are presented as SIGN IS LEADING SEPARATE"); digits follow.</item>
/// <item>a space: a packed item whose sign half-byte is F, which is no operational sign, and a display item whose over-punched sign position is not of the form a store writes, or whose other
/// positions are not digits; the display item's own characters follow as they are.</item>
/// <item>a hexadecimal digit: a packed item's sign half-byte when it is none of C, D and F.</item>
/// </list>
/// <para>Every text is as wide as its item needs for any content, so a record's external length is fixed by its record description entry. A text no content of the item has is a
/// <see cref="FormatException"/>: the READ is unsuccessful.</para>
/// </summary>
internal static class ExternalNumber
{
    /// <summary>The width of the text of a fixed-point item whose image is <paramref name="positions"/> characters (bytes, or the national positions of a usage national item).</summary>
    public static int Width(in NumProfile item, int positions) => item.ByteForm switch
    {
        NumericByteForm.Binary => (item.Signed ? 1 : 0) + BinaryDigits(item),
        // The sign position and 2n - 1 digit half-bytes; WITH NO SIGN has 2n digit half-bytes and no sign.
        NumericByteForm.Packed or NumericByteForm.PackedNoSign => 2 * positions,
        _ => HasSignPosition(item) ? 1 + positions : positions,
    };

    /// <summary>The text of a fixed-point item whose image is <paramref name="image"/>.</summary>
    public static string TextOf(string image, in NumProfile item) => item.ByteForm switch
    {
        NumericByteForm.Binary => BinaryText(image, item),
        NumericByteForm.Packed => PackedText(image, signed: true),
        NumericByteForm.PackedNoSign => PackedText(image, signed: false),
        _ => ZonedText(image, item),
    };

    /// <summary>The image of a fixed-point item whose text is <paramref name="text"/>.</summary>
    public static string ImageOf(string text, in NumProfile item) => item.ByteForm switch
    {
        NumericByteForm.Binary => BinaryImage(text, item),
        NumericByteForm.Packed => PackedImage(text, signed: true),
        NumericByteForm.PackedNoSign => PackedImage(text, signed: false),
        _ => ZonedImage(text, item),
    };

    // ── DISPLAY and NATIONAL ─────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Whether the text of a display or national item has a sign position its image has not: a signed item with no separate sign character. An item described SIGN SEPARATE has the
    /// character already, and an unsigned item has no sign.</summary>
    private static bool HasSignPosition(in NumProfile item) => item.Signed && !new ZonedLayout(item.SignKind).AlwaysSeparate;

    /// <summary>Whether the text of a display or national item is the item's image, character for character: an unsigned item, and one whose separate sign character leads.</summary>
    public static bool IsItsImage(in NumProfile item) => !item.Signed || new ZonedLayout(item.SignKind) is { AlwaysSeparate: true, Leading: true };

    private static string ZonedText(string image, in NumProfile item)
    {
        if (IsItsImage(item)) return image;
        var layout = new ZonedLayout(item.SignKind);
        if (layout.AlwaysSeparate) return image[^1] + image[..^1];   // the character of its own, in front
        return StoredSign(image, layout, item.SignEncoding) is { } sign
            ? (sign.Negative ? "-" : "+") + WithSignPosition(image, sign.Index, (char)('0' + sign.Digit))
            : " " + image;
    }

    /// <summary>The over-punched sign of an image of the form a store writes: a sign character of the program's own convention and digits beside it; null for any other content.</summary>
    private static ZonedLayout.SignRead? StoredSign(string image, ZonedLayout layout, SignEncoding encoding)
    {
        if (!layout.Overpunch) return null;
        var sign = layout.Read(image, encoding);
        if (sign.Index < 0) return null;
        for (int i = 0; i < image.Length; i++)
            if (i != sign.Index && image[i] is < '0' or > '9') return null;
        return sign;
    }

    private static string ZonedImage(string text, in NumProfile item)
    {
        if (IsItsImage(item)) return text;
        var layout = new ZonedLayout(item.SignKind);
        if (layout.AlwaysSeparate) return text[1..] + text[0];
        string rest = text[1..];
        if (text[0] == ' ') return rest;
        if (text[0] is not ('+' or '-') || !layout.Overpunch) throw new FormatException("a signed item's external text opens with its sign");
        foreach (char c in rest)
            if (c is < '0' or > '9') throw new FormatException("an external digit is not 0 - 9");
        int at = layout.SignIndex(rest.Length);
        return WithSignPosition(rest, at, ZonedSign.Punch(item.SignEncoding, rest[at] - '0', text[0] == '-'));
    }

    private static string WithSignPosition(string characters, int at, char sign) =>
        string.Create(characters.Length, (characters, at, sign), static (image, s) =>
        {
            s.characters.CopyTo(image);
            image[s.at] = s.sign;
        });

    // ── PACKED-DECIMAL ───────────────────────────────────────────────────────────────────────────────────────────────

    private const string HexDigits = "0123456789ABCDEF";

    /// <summary>The half-bytes of a packed item as hexadecimal digits, a decimal digit being itself, with the sign half-byte (the last one) moved to the front as its sign.</summary>
    private static string PackedText(string image, bool signed) =>
        string.Create(2 * image.Length, (image, signed), static (text, p) =>
        {
            int at = p.signed ? 1 : 0;
            for (int i = 0; i < p.image.Length; i++)
            {
                byte b = StorageByte.ImageByte(p.image[i]);
                text[at++] = HexDigits[b >> 4];
                if (at < text.Length) text[at++] = HexDigits[b & 0x0F];
                else text[0] = SignOf(b & 0x0F);
            }
        });

    private static char SignOf(int halfByte) => halfByte switch { 0x0C => '+', 0x0D => '-', 0x0F => ' ', _ => HexDigits[halfByte] };

    private static string PackedImage(string text, bool signed)
    {
        var image = new char[text.Length / 2];
        for (int i = 0, at = signed ? 1 : 0; i < image.Length; i++)
        {
            int high = HalfByte(text[at++]);
            image[i] = StorageByte.ToChar((byte)((high << 4) | (at < text.Length ? HalfByte(text[at++]) : SignHalfByte(text[0]))));
        }
        return new string(image);
    }

    private static int HalfByte(char c) =>
        HexDigits.IndexOf(c) is >= 0 and var value ? value : throw new FormatException("a hexadecimal digit of the external text is not 0 - 9 or A - F");

    private static int SignHalfByte(char c) => c switch
    {
        '+' => 0x0C,
        '-' => 0x0D,
        ' ' => 0x0F,
        'C' or 'D' or 'F' => throw new FormatException("the sign half-bytes C, D and F are written as a sign or a space"),
        _ => HalfByte(c),
    };

    // ── BINARY ───────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The largest magnitude the item's bytes hold: 2^b - 1 for an unsigned item, 2^(b-1) for a signed one (its negative limit).</summary>
    private static UInt128 LargestMagnitude(in NumProfile item)
    {
        int bits = item.StorageLength * 8 - (item.Signed ? 1 : 0);
        return item.Signed ? UInt128.One << bits : bits >= 128 ? UInt128.MaxValue : (UInt128.One << bits) - 1;
    }

    /// <summary>The digits of a binary item's text: enough for any value its bytes hold (PIC S9(4) COMP holds 32768, five digits), never fewer than its PICTURE's.</summary>
    private static int BinaryDigits(in NumProfile item) =>
        Math.Max(item.Digits, LargestMagnitude(item).ToString(CultureInfo.InvariantCulture).Length);

    /// <summary>A binary item has one representation of each value, so its text is its value's.</summary>
    private static string BinaryText(string image, in NumProfile item)
    {
        UInt128 bits = NumericImage.ParseImageU128(image, item);   // the value, sign-extended to 128 bits
        bool negative = item.Signed && (Int128)bits < 0;
        string digits = (negative ? UInt128.Zero - bits : bits).ToString(CultureInfo.InvariantCulture).PadLeft(BinaryDigits(item), '0');
        return item.Signed ? (negative ? "-" : "+") + digits : digits;
    }

    private static string BinaryImage(string text, in NumProfile item)
    {
        bool negative = item.Signed && text[0] == '-';
        if (item.Signed && !negative && text[0] != '+') throw new FormatException("a signed item's external text opens with its sign");
        if (!UInt128.TryParse(text.AsSpan(item.Signed ? 1 : 0), NumberStyles.None, CultureInfo.InvariantCulture, out UInt128 magnitude))
            throw new FormatException("an external digit is not 0 - 9");
        UInt128 limit = LargestMagnitude(item);
        if (magnitude > (item.Signed && !negative ? limit - 1 : limit) || (negative && magnitude == 0)) throw new FormatException("the external digits are no value of the item");
        return item.Signed ? NumericImage.FormatImage(unchecked((Int128)(negative ? UInt128.Zero - magnitude : magnitude)), item) : NumericImage.FormatImage(magnitude, item);
    }

    // ── Floating-point ───────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The width of a floating-point item's text, whatever its content: a sign and an <c>E</c> exponent form of 9 (binary32) or 17 (binary64) significant digits, which restores every finite
    /// value exactly, a negative zero among them. The text of an infinity or a not-a-number is shorter and is filled with spaces.</summary>
    public static int FloatWidth(in NumProfile item) => item.ByteForm is NumericByteForm.Ieee32 ? 16 : 24;

    private const string InfinityText = "Infinity";
    private const string NaNText = "NaN(";

    /// <summary>The bits of the fraction field of the item's ISO/IEC 60559 interchange format, which the exponent field stands above.</summary>
    private static int FractionBits(in NumProfile item) => item.ByteForm is NumericByteForm.Ieee32 ? 23 : 52;

    /// <summary>The exponent field, all ones in an infinity and a not-a-number.</summary>
    private static ulong ExponentField(in NumProfile item) => item.ByteForm is NumericByteForm.Ieee32 ? 0x7F80_0000UL : 0x7FF0_0000_0000_0000UL;

    private static ulong SignBit(in NumProfile item) => item.ByteForm is NumericByteForm.Ieee32 ? 0x8000_0000UL : 0x8000_0000_0000_0000UL;

    /// <summary>The text of a floating-point item whose image is <paramref name="image"/>: a finite value's sign and digits, <c>+Infinity</c>, or a not-a-number's sign and its fraction field in
    /// hexadecimal, <c>+NaN(8000000000000)</c>, which holds the quiet bit and the payload. The bits are asked, never the decoded value: a widening to binary64 quiets a signaling NaN.</summary>
    public static string FloatTextOf(string image, in NumProfile item)
    {
        ulong bits = NumericImage.ImageFloatBits(image, item);
        ulong exponent = ExponentField(item);
        int fractionBits = FractionBits(item);
        if ((bits & exponent) == exponent)
        {
            ulong fraction = bits & ((1UL << fractionBits) - 1);
            string sign = (bits & SignBit(item)) == 0 ? "+" : "-";
            string content = fraction == 0 ? InfinityText : NaNText + fraction.ToString("X" + HexDigitsOf(fractionBits), CultureInfo.InvariantCulture) + ")";
            return (sign + content).PadRight(FloatWidth(item));
        }
        double value = NumericImage.ParseImageFloat(image, item);
        string body = item.ByteForm is NumericByteForm.Ieee32
            ? Math.Abs((float)value).ToString("E8", CultureInfo.InvariantCulture)
            : Math.Abs(value).ToString("E16", CultureInfo.InvariantCulture);
        return (double.IsNegative(value) ? "-" : "+") + body;
    }

    private static string HexDigitsOf(int bits) => ((bits + 3) / 4).ToString(CultureInfo.InvariantCulture);

    /// <summary>The image of a floating-point item whose text is <paramref name="text"/>.</summary>
    public static string FloatImageOf(string text, in NumProfile item)
    {
        if (text.Length == 0 || text[0] is not ('+' or '-')) throw new FormatException("a floating-point item's external text opens with its sign");
        bool single = item.ByteForm is NumericByteForm.Ieee32;
        if (text.Length > 1 && text[1] is 'I' or 'N')
        {
            ulong bits = ExponentField(item) | NonFiniteFraction(text.AsSpan(1).TrimEnd(' '), item);
            if (text[0] == '-') bits |= SignBit(item);
            return single ? NumericImage.FormatImageSingle(BitConverter.UInt32BitsToSingle((uint)bits), item) : NumericImage.FormatImageFloat(BitConverter.UInt64BitsToDouble(bits), item);
        }
        double value = single ? float.Parse(text, NumberStyles.Float, CultureInfo.InvariantCulture) : double.Parse(text, NumberStyles.Float, CultureInfo.InvariantCulture);
        if (!double.IsFinite(value)) throw new FormatException("the external text exceeds the floating-point item");
        return single ? NumericImage.FormatImageSingle((float)value, item) : NumericImage.FormatImageFloat(value, item);
    }

    /// <summary>The fraction field that <c>Infinity</c> or <c>NaN(hexadecimal digits)</c> states: zero for an infinity, any other value for a not-a-number.</summary>
    private static ulong NonFiniteFraction(ReadOnlySpan<char> text, in NumProfile item)
    {
        if (text.SequenceEqual(InfinityText)) return 0;
        int digits = (FractionBits(item) + 3) / 4;
        ulong fraction = 0;
        if (text.Length == NaNText.Length + digits + 1 && text.StartsWith(NaNText, StringComparison.Ordinal) && text[^1] == ')')
            foreach (char c in text.Slice(NaNText.Length, digits))
                fraction = (fraction << 4) | (uint)HalfByte(c);
        if (fraction == 0 || fraction >> FractionBits(item) != 0) throw new FormatException("the external text is no infinity and no not-a-number of the floating-point item");
        return fraction;
    }
}
