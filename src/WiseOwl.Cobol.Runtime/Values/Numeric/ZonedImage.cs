// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.Values.Numeric;

/// <summary>
/// The DISPLAY image of a fixed-point value and its decode: the digits at the picture's positions with the sign where the item's
/// SIGN clause puts it (<see cref="ZonedLayout"/>, <see cref="ZonedSign"/>).
/// </summary>
[GeneratedCodeCallable]
public static class ZonedImage
{
    /// <summary>
    /// The COBOL DISPLAY image of a fixed-point value: its unscaled digits, zero-padded on the left to the
    /// picture's digit count, with no decimal point (the point is implied). A signed item carries its sign per the
    /// receiver's <see cref="NumProfile.SignKind"/> (over-punch, separate sign, or a binary leading minus); an
    /// unsigned item is the bare magnitude.
    /// </summary>
    /// <param name="unscaled">The value without its decimal point.</param>
    /// <param name="receiver">The numeric description of the item.</param>
    [GeneratedCodeCallable]
    public static string FormatDisplay(Int128 unscaled, in NumProfile receiver) =>
        receiver.Signed
            ? FormatDisplaySigned(unscaled, receiver)
            : FormatUnsignedDisplay(unscaled, receiver.Digits);

    /// <summary>Storage-form bridge (the <c>CobolPosition&lt;PositionUse.Subscript&gt;.Read</c> pattern): a numeric-DISPLAY field whose backing the
    /// post-bind whole-group analysis turned into its character image is already display-formatted, pass through.
    /// Lets the compiler emit one expression for an image view whose field's storage form is decided later.</summary>
    /// <param name="image">The characters of the item.</param>
    /// <param name="receiver">The numeric description of the item.</param>
    [GeneratedCodeCallable]
    public static string FormatDisplay(string image, in NumProfile receiver) => image;

    /// <summary>The DISPLAY image of an unsigned wide item's value: the unsigned-wide sibling of
    /// <see cref="FormatDisplay(Int128, in NumProfile)"/> (a 16-byte unsigned COMP-5 item is always unsigned, so
    /// the image is the bare magnitude run at the picture's digit count). The digit count is the PICTURE's even
    /// for a BinaryCapacity item holding a beyond-PICTURE value, a determination, not an oversight: ISO §2023:14.9.11.4
    /// GR1 leaves "any conversion of data required between … identifier-1 and the device" to the implementor, the
    /// vendors split (IBM prints the container value, GnuCOBOL the PICTURE-digit image), and Wise Owl COBOL follows
    /// GnuCOBOL (docs/conformance DOC-A.1-56; golden <c>comp5_display_beyond_picture</c>).
    /// Distinctly named, not an overload:
    /// an <c>int</c> constant converts implicitly to both <see cref="Int128"/> and <see cref="UInt128"/>
    /// (the constant-expression conversion chains through <c>uint</c>), so a same-name overload pair would make
    /// every emitted <c>Store(0, …)</c>-shaped call a CS0121 ambiguity. The emitter picks the U-named lane from the
    /// operand's static carrier (<c>UnsignedWideCarrier</c>).</summary>
    /// <param name="value">The content of the item, unscaled: the digits without the decimal point.</param>
    /// <param name="receiver">The numeric description of the item.</param>
    [GeneratedCodeCallable]
    public static string FormatDisplayU(UInt128 value, in NumProfile receiver) =>
        FormatUnsignedDisplayU(value, receiver.Digits);

    /// <summary>The characters of a numeric item in STANDARD DATA FORMAT (§1985:IV.4.3.4), the size SEND counts: the
    /// zero-padded magnitude digits, and for a signed item the sign fused onto the last digit as a DISPLAY item of the same picture
    /// holds it (the S is "not counted in determining the size", §1985:VI.5.9.4 GR8d, so no character is added for it, unlike
    /// <see cref="FormatDisplay(Int128, in NumProfile)"/> whose binary sign is a leading minus).</summary>
    /// <param name="unscaled">The value without its decimal point.</param>
    /// <param name="item">The numeric description of the item.</param>
    public static string FormatStandardData(Int128 unscaled, in NumProfile item) =>
        item.Signed
            ? FormatZoned(unscaled, unscaled < 0, item.Digits, NumericSign.TrailingOverpunch, item.SignEncoding)
            : FormatUnsignedDisplay(unscaled, item.Digits);

    /// <summary>Store a (possibly spliced) DISPLAY image back into a numeric field: the write half of an image
    /// view over a numeric item (reference modification / a RENAMES span leaf, ISO §2023:8.4.3.3.4 GR6 / §2023:13.18.45). The
    /// overload set is the storage-form bridge: the <paramref name="current"/> dummy selects the conversion for
    /// the field's actual storage (native <c>long</c>/<c>Int128</c> → sign-aware decode; an image-stored string
    /// field keeps the image).</summary>
    /// <param name="image">The characters of the item.</param>
    /// <param name="receiver">The numeric description of the item.</param>
    /// <param name="current">Not used: its type names the carrier of the field.</param>
    [GeneratedCodeCallable]
    public static long StoreDisplay(string image, in NumProfile receiver, long current) =>
        (long)ParseDisplay(image, receiver);

    /// <inheritdoc cref="StoreDisplay(string, in NumProfile, long)"/>
    [GeneratedCodeCallable]
    public static Int128 StoreDisplay(string image, in NumProfile receiver, Int128 current) =>
        ParseDisplay(image, receiver);

    /// <inheritdoc cref="StoreDisplay(string, in NumProfile, long)"/>
    [GeneratedCodeCallable]
    public static string StoreDisplay(string image, in NumProfile receiver, string current) => image;

    /// <inheritdoc cref="StoreDisplay(string, in NumProfile, long)"/>
    /// <remarks>The unsigned-carrier bridges: the parsed image of an unsigned item is a
    /// non-negative digit run of at most 31 positions, so the casts are exact.</remarks>
    [GeneratedCodeCallable]
    public static ulong StoreDisplay(string image, in NumProfile receiver, ulong current) =>
        (ulong)ParseDisplay(image, receiver);

    /// <inheritdoc cref="StoreDisplay(string, in NumProfile, ulong)"/>
    [GeneratedCodeCallable]
    public static UInt128 StoreDisplay(string image, in NumProfile receiver, UInt128 current) =>
        (UInt128)ParseDisplay(image, receiver);

    // The over-punch tables live in ZonedSign, not here. They are not private consts on
    // this type: the class condition's valid-sign set would then be written a second time in CobolClass,
    // one rule in two places, and a copy to change whenever the over-punch convention option changes.

    /// <summary>
    /// The DISPLAY image of a <b>signed</b> fixed-point value, applying the receiver's sign convention to the
    /// zero-padded magnitude digits:
    /// <list type="bullet">
    ///   <item><see cref="NumericSign.TrailingOverpunch"/>/<see cref="NumericSign.LeadingOverpunch"/>, fuse the
    ///         sign onto the last / first digit via the program's <see cref="ZonedSign"/> tables (ISO §2023:13.18.52.4
    ///         GR4 / GR5, Annex A.1 item 177, the convention is <c>receiver.SignEncoding</c>);</item>
    ///   <item><see cref="NumericSign.LeadingSeparate"/>/<see cref="NumericSign.TrailingSeparate"/>, a leading /
    ///         trailing <c>+</c>/<c>-</c> character (always present);</item>
    ///   <item><see cref="NumericSign.BinaryMinus"/>, a leading <c>-</c> only when negative (positive/zero bare).</item>
    /// </list>
    /// </summary>
    /// <param name="unscaled">The value without its decimal point.</param>
    /// <param name="receiver">The numeric description of the item.</param>
    public static string FormatDisplaySigned(Int128 unscaled, in NumProfile receiver) =>
        FormatDisplaySigned(unscaled, unscaled < 0, receiver);

    /// <summary>The signed DISPLAY image with the sign given apart from the magnitude: the only way to write a
    /// negative zero, which a value cannot be (<see cref="RetainSign"/>).</summary>
    internal static string FormatDisplaySigned(Int128 unscaled, bool neg, in NumProfile receiver) =>
        FormatZoned(unscaled, neg, receiver.Digits, receiver.SignKind, receiver.SignEncoding);

    // ── The one zoned image writer ──────────────────────────────────────────────────────────────
    //
    // Every DISPLAY image of a fixed-point value (unsigned, over-punched, separate-signed or binary-minus, and the
    // STANDARD DATA FORMAT image SEND counts) is one string written in place: the low digits straight into the
    // result (WriteDigits), the sign fused onto a digit position or written into its own position. Writing in place
    // matters on hot paths: under the default SignEncoding.Ibm every signed image is over-punched, positive or not,
    // because the IBM positive table is not the plain digits, so formatting and then rebuilding the string to place
    // the sign would allocate intermediate strings for each.

    /// <summary>The zoned image of <paramref name="unscaled"/>'s low <paramref name="digits"/> digits carrying the
    /// sign <paramref name="neg"/> under <paramref name="kind"/>: a trailing or leading over-punch through the
    /// program's <see cref="ZonedSign"/> tables (§2023:13.18.52.4 GR4 / GR5, Annex A.1 item 177; the convention is
    /// <paramref name="encoding"/>), a trailing or leading separate <c>+</c>/<c>-</c> (always
    /// present), or a leading <c>-</c> only when negative (<see cref="NumericSign.BinaryMinus"/>). A picture with no
    /// digit positions has nothing to punch: its over-punched image is empty.</summary>
    private static string FormatZoned(Int128 unscaled, bool neg, int digits, NumericSign kind, SignEncoding encoding)
    {
        if (digits < 0) digits = 0;
        var layout = new ZonedLayout(kind);   // where the sign sits and how wide it is
        int length = digits + layout.ExtraWidth(neg);
        if (length == 0) return "";
        return string.Create(length, (Magnitude: LowDigits(unscaled, digits), Neg: neg, Layout: layout, Encoding: encoding),
            static (image, z) =>
            {
                int at = z.Layout.SignIndex(image.Length);
                if (z.Layout.ExtraWidth(z.Neg) == 1)
                {
                    // A separate sign, or a binary minus of a negative value: a character of its own beside the digits.
                    image[at] = z.Neg ? '-' : '+';
                    WriteDigits(z.Layout.Leading ? image[1..] : image[..^1], z.Magnitude);
                    return;
                }
                WriteDigits(image, z.Magnitude);
                if (z.Layout.Overpunch) image[at] = ZonedSign.Punch(z.Encoding, image[at] - '0', z.Neg);
            });
    }

    /// <summary>The magnitude of <paramref name="value"/>'s low <paramref name="digits"/> decimal digits: the part of
    /// a value that a picture of that many digit positions holds.</summary>
    private static UInt128 LowDigits(Int128 value, int digits)
    {
        if (digits <= 0) return 0;
        Int128 v = value % CobolNum.Pow10Wide(digits);
        return (UInt128)(v < 0 ? -v : v);
    }

    /// <summary>Write <paramref name="magnitude"/> (below 10^<c>digits.Length</c>) into <paramref name="digits"/> as
    /// its zero-padded decimal digits, most significant first: the one place a DISPLAY image's digit run is laid
    /// out. The 128-bit division runs only while the magnitude is past the 64-bit range.</summary>
    private static void WriteDigits(Span<char> digits, UInt128 magnitude)
    {
        int i = digits.Length - 1;
        for (; i >= 0 && magnitude > ulong.MaxValue; i--)
        {
            digits[i] = (char)('0' + (int)(magnitude % 10));
            magnitude /= 10;
        }
        ulong m = (ulong)magnitude;
        for (; i >= 0; i--)
        {
            digits[i] = (char)('0' + (int)(m % 10));
            m /= 10;
        }
    }

    /// <summary>The DISPLAY image of an unsigned integer with <paramref name="digits"/> digit positions: the
    /// magnitude's low <paramref name="digits"/> digits, zero-padded.</summary>
    /// <param name="value">The integer.</param>
    /// <param name="digits">The number of digit positions; 0 or less gives an empty string.</param>
    [GeneratedCodeCallable]
    public static string FormatUnsignedDisplay(Int128 value, int digits) =>
        digits <= 0 ? "" : string.Create(digits, LowDigits(value, digits), static (image, m) => WriteDigits(image, m));

    /// <summary>The unsigned-wide sibling of <see cref="FormatUnsignedDisplay(Int128, int)"/> (distinctly
    /// named, see <see cref="FormatDisplayU"/>).</summary>
    /// <param name="value">The integer.</param>
    /// <param name="digits">The number of digit positions; 0 or less gives an empty string.</param>
    [GeneratedCodeCallable]
    public static string FormatUnsignedDisplayU(UInt128 value, int digits) =>
        digits <= 0 ? "" : string.Create(digits, value % CobolNum.Pow10U(digits), static (image, m) => WriteDigits(image, m));

    /// <summary>
    /// Decode a USAGE DISPLAY numeric item's character image back to its unscaled <see cref="long"/> value: the
    /// inverse of <see cref="FormatDisplay(Int128, in NumProfile)"/>. The image is the zoned digit run at the item's
    /// scale (no decimal point, the point is implied); the operational sign is decoded per the receiver's
    /// <see cref="NumProfile.SignKind"/> (over-punch, separate <c>+</c>/<c>-</c>, or a leading minus). Non-digit
    /// characters (e.g. the spaces a whole-group MOVE legitimately deposits, ISO/IEC 1989:2023 §2023:14.9.25.4 MOVE GR4 fills
    /// without consideration for subordinate items) contribute no digit; an all-non-digit image decodes to 0, since
    /// using incompatible data in a numeric context is undefined (§2023:14.6.13.2 / the EC-DATA-INCOMPATIBLE condition),
    /// so a deterministic 0 is conformant.
    /// </summary>
    /// <param name="image">The characters of the item.</param>
    /// <param name="receiver">The numeric description of the item.</param>
    [GeneratedCodeCallable]
    public static Int128 ParseDisplay(string image, in NumProfile receiver)
    {
        Int128 mag = ParseDisplayMagnitude(image, receiver, out bool negative);
        return negative ? -mag : mag;
    }

    /// <summary>The magnitude half of <see cref="ParseDisplay"/>, with the decoded sign returned apart from it.
    /// <para>It reads the image in place: the digit scan is
    /// <see cref="NumericText.DigitMagnitude(ReadOnlySpan{char})"/>'s, and only the sign carrier is read apart from it. A separate
    /// sign or a binary minus is not a digit, so the scan passes over it. An over-punched position decodes through
    /// <paramref name="receiver"/>'s <see cref="ZonedSign"/> tables (the program's §2023:13.18.52.4 GR5b
    /// sign set) to its digit, which takes that position in the magnitude; a character in neither table (a plain digit
    /// under the IBM convention, or incompatible content, §2023:14.6.13.2) is scanned as it stands and the sign stays
    /// positive.</para></summary>
    private static Int128 ParseDisplayMagnitude(string image, in NumProfile receiver, out bool negative)
    {
        negative = false;
        if (string.IsNullOrEmpty(image)) return 0;
        ReadOnlySpan<char> s = image;
        if (!receiver.Signed) return NumericText.DigitMagnitude(s);

        var sign = new ZonedLayout(receiver.SignKind).Read(s, receiver.SignEncoding);
        negative = sign.Negative;
        if (sign.Digit < 0) return NumericText.DigitMagnitude(s);   // no punched digit: a separate sign or minus is no digit, and the scan passes it
        return sign.Index == 0 ? NumericText.DigitMagnitude(sign.Digit, s[1..]) : NumericText.DigitMagnitude(s[..^1]) * 10 + sign.Digit;
    }

    /// <summary>The sign an item's image carries: the one fact an <see cref="Int128"/> cannot hold for a
    /// zero (there is no negative zero in a value). For a zoned image, the same decode <see cref="ParseDisplay"/> performs, stopped
    /// before the magnitude is signed: an unsigned item, an empty image and a positive or unpunched sign answer
    /// false (ISO §2023:14.9.22.4 GR4d). For a PACKED-DECIMAL one, its sign nibble (DOC-A.1-215).</summary>
    /// <param name="image">The characters of the item.</param>
    /// <param name="receiver">The numeric description of the item.</param>
    [GeneratedCodeCallable]
    public static bool ImageIsNegative(string image, in NumProfile receiver)
    {
        if (receiver.ByteForm is NumericByteForm.Packed)
            return receiver.Signed && !string.IsNullOrEmpty(image) && NumericImage.PackedSignIsNegative(image[^1]);
        ParseDisplayMagnitude(image, receiver, out bool negative);
        return negative;
    }

    /// <summary>The characters INSPECT sees in a signed numeric item's image: "as though it had been moved to an unsigned numeric data item with length equal to the length of
    /// the signed item excluding any separate sign position" (ISO §2023:14.9.22.4 GR4 d). A separate sign is dropped and an over-punched digit is its plain digit; every other
    /// character stands as it is, a character an earlier INSPECT put there included, so <see cref="RetainSign"/> and this are inverses.</summary>
    /// <param name="image">The characters of the item.</param>
    /// <param name="item">The numeric description of the item.</param>
    [GeneratedCodeCallable]
    public static string InspectedDigits(string image, in NumProfile item)
    {
        if (string.IsNullOrEmpty(image)) return "";
        var layout = new ZonedLayout(item.SignKind);
        var sign = layout.Read(image, item.SignEncoding);
        if (sign.Separate) return image.Remove(sign.Index, 1);
        if (sign.Digit < 0) return image;
        return string.Create(image.Length, (Image: image, sign.Index, sign.Digit), static (chars, s) =>
        {
            s.Image.CopyTo(chars);
            chars[s.Index] = (char)('0' + s.Digit);
        });
    }

    /// <summary>The image a signed numeric DISPLAY item holds after INSPECT REPLACING or converting: the replaced characters, beside the item's original sign
    /// (ISO §2023:14.9.22.4 GR4 d: "If identifier-1 is a signed numeric item, the original value of the sign is retained upon completion of the INSPECT statement").
    /// <paramref name="digits"/> is the item's digit positions as INSPECT left them, digits or not, produced from <see cref="InspectedDigits"/>, <paramref name="current"/> the item's image before the statement. The characters
    /// are stored as they are, digits or not: each matched occurrence "is replaced by literal-3" (GR17 b). A separate sign keeps its position beside them; an over-punched sign is
    /// written over the character of its position when that is a digit, a zero included, so a negative item whose digits all became zeros stays negative zero (<c>00}</c>), which a
    /// store of the value could not write. A character that is not a digit in that position is stored as it is and no sign is written over it (docs/conformance D-INS5).</summary>
    /// <param name="digits">The digit positions of the item as INSPECT left them.</param>
    /// <param name="current">The characters of the item before the INSPECT statement.</param>
    /// <param name="receiver">The numeric description of the item.</param>
    [GeneratedCodeCallable]
    public static string RetainSign(string digits, string current, in NumProfile receiver)
    {
        var layout = new ZonedLayout(receiver.SignKind);
        bool negative = ImageIsNegative(current, receiver);
        if (layout.ExtraWidth(negative) > 0)
            return layout.Leading ? (negative ? "-" : "+") + digits : digits + (negative ? "-" : "+");
        if (!layout.Overpunch || digits.Length == 0) return digits;
        int at = layout.SignIndex(digits.Length);
        return !char.IsAsciiDigit(digits[at]) ? digits
            : string.Create(digits.Length, (digits, at, Sign: ZonedSign.Punch(receiver.SignEncoding, digits[at] - '0', negative)), static (image, s) =>
            {
                s.digits.CopyTo(image);
                image[s.at] = s.Sign;
            });
    }
}
