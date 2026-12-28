// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Runtime.Intrinsics;

namespace WiseOwl.Cobol.Runtime.Values.Numeric;

/// <summary>
/// The decimal device form of a numeric item: what a DISPLAY statement shows of a numeric operand under
/// <c>decimal</c>, the default of the compile option <c>--numeric-display</c>.
/// ISO/IEC 1989:2023 §2023:14.9.11.4 GR1 ("Any conversion of data
/// required between literal-1 or the data item referenced by identifier-1 and the device is defined by the
/// implementor") leaves the form to the implementor, and docs/conformance DOC-A.1-56 documents ours: the
/// digits at the value's positions with the decimal point where the scale puts it, and a signed item's sign as a
/// leading <c>+</c> or <c>-</c> character (GnuCOBOL 3.2.0's default form). The other value of the option,
/// <c>digits</c>, is the digit image <see cref="ZonedImage.FormatDisplay(Int128, in NumProfile)"/> writes and
/// is not reached from here.
/// <para>One composition (<see cref="Compose"/>) serves every carrier, a native value (<c>Int128</c>, <c>UInt128</c>)
/// and a character image (an item stored as its image, a REDEFINES / reference-modification window), so the
/// form cannot differ between two storages of one value (§2023:13.18.44.4 GR1: one storage, two descriptions).</para>
/// </summary>
[GeneratedCodeCallable]
public static class DeviceNumber
{
    /// <summary>The decimal device form of a value carried natively as its unscaled integer
    /// (<c>long</c>, <c>ulong</c> and <c>Int128</c> carriers all bind here). A binary-capacity item
    /// (COMP-5, BINARY-CHAR … BINARY-DOUBLE) holds any value of its container, past its PICTURE's digit count, so it
    /// shows the container's digits (<see cref="DeviceDigits"/>) and a value is never cut to the picture.</summary>
    /// <param name="unscaled">The value without its decimal point.</param>
    /// <param name="receiver">The numeric description of the item shown.</param>
    /// <param name="commaMode">The unit's decimal separator: <c>,</c> under DECIMAL-POINT IS COMMA (§2023:12.3.7.4 GR14),
    /// else <c>.</c>.</param>
    [GeneratedCodeCallable]
    public static string DisplayDecimal(Int128 unscaled, in NumProfile receiver, bool commaMode) =>
        Compose(unscaled < 0, DecUnscaled.UAbs(unscaled).ToString(CultureInfo.InvariantCulture), receiver, commaMode);

    /// <summary>The unsigned-wide twin (a 16-byte unsigned COMP-5's UInt128 carrier), distinctly named for the reason
    /// <see cref="ZonedImage.FormatDisplayU"/> is: an int constant converts to both <c>Int128</c> and <c>UInt128</c>.</summary>
    /// <param name="unscaled">The value without its decimal point.</param>
    /// <param name="receiver">The numeric description of the item shown.</param>
    /// <param name="commaMode">Whether DECIMAL-POINT IS COMMA applies.</param>
    [GeneratedCodeCallable]
    public static string DisplayDecimalU(UInt128 unscaled, in NumProfile receiver, bool commaMode) =>
        Compose(false, unscaled.ToString(CultureInfo.InvariantCulture), receiver, commaMode);

    /// <summary>The same form of a value given as its sign and its unscaled magnitude at the item's scale (a function's returned
    /// value, <see cref="FunctionValueField"/>).</summary>
    internal static string DisplayDecimal(bool negative, UInt128 magnitude, in NumProfile receiver, bool commaMode) =>
        Compose(negative, magnitude.ToString(CultureInfo.InvariantCulture), receiver, commaMode);

    /// <inheritdoc cref="DisplayDecimal(bool, UInt128, in NumProfile, bool)"/>
    internal static string DisplayDecimal(bool negative, string magnitudeDigits, in NumProfile receiver, bool commaMode) =>
        Compose(negative, magnitudeDigits, receiver, commaMode);

    /// <summary>The decimal device form of an item whose storage is its character image: the sign-aware DISPLAY
    /// image <see cref="ZonedImage.FormatDisplay(Int128, in NumProfile)"/> writes (an item the whole-group analysis stored as its image, a
    /// REDEFINES view or reference-modification window, a BINARY/PACKED window decoded and re-imaged). The digit
    /// positions are carried through as stored, so content a group MOVE deposited that is not a digit stays visible
    /// (§2023:14.6.13.2: it is undefined, and a decode-and-reformat round trip would turn it into zeros); only the sign
    /// position is read, by the item's own <see cref="NumProfile.SignKind"/> and over-punch convention.</summary>
    /// <param name="image">The characters of the item, as a DISPLAY item of the same description holds them.</param>
    /// <param name="receiver">The numeric description of the item shown.</param>
    /// <param name="commaMode">Whether DECIMAL-POINT IS COMMA applies.</param>
    [GeneratedCodeCallable]
    public static string DisplayDecimal(string image, in NumProfile receiver, bool commaMode)
    {
        if (!receiver.Signed) return Compose(false, image, receiver, commaMode, padTo: false);
        var sign = new ZonedLayout(receiver.SignKind).Read(image, receiver.SignEncoding);
        string digits = sign.Index < 0 ? image
            : sign.Separate ? image.Remove(sign.Index, 1)
            : string.Concat(image.AsSpan(0, sign.Index), [(char)('0' + sign.Digit)], image.AsSpan(sign.Index + 1));
        return Compose(sign.Negative, digits, receiver, commaMode, padTo: false);
    }

    /// <summary>The digits an <see cref="Int128"/> unscaled value holds: the widest capacity the device conversion
    /// reads, whatever the item (a binary-capacity item keeps every digit of its container, past its PICTURE's).</summary>
    private const int DeviceReadDigits = 38;

    /// <summary>The ACCEPT-side reader of the decimal device form (the inverse of
    /// <see cref="DisplayDecimal(Int128, in NumProfile, bool)"/>; ISO/IEC 1989:2023 §2023:14.9.1.4 GR1, "Any conversion of data
    /// required between the device and the data item referenced by identifier-1 is defined by the implementor";
    /// docs/conformance DOC-A.1-1). It converts the characters an ACCEPT of a fixed-point numeric item transferred
    /// (<paramref name="window"/>: the item's own size in characters, whatever its usage, <c>AcceptSource.DeviceNumeric</c>;
    /// §2023:14.9.1.4 GR4b) to the item's unscaled value, one conversion for every usage, the one GnuCOBOL 3.2.0 makes for a
    /// DISPLAY item (measured):
    /// <list type="bullet">
    ///   <item>leading spaces, then an optional sign (<c>+</c> or <c>-</c>; an unsigned item drops it), then the number:
    ///         digits, one decimal separator (the program's, a comma under DECIMAL-POINT IS COMMA, §2023:12.3.7.4 GR14),
    ///         with spaces and the other separator character skipped wherever they stand;</item>
    ///   <item>a character that is none of those makes the whole text invalid and the value zero: a trailing sign
    ///         (<c>12.5-</c>), a second separator, a letter. No exception is set (§2023:14.6.13.2: undefined content);</item>
    ///   <item>the fraction keeps its first <see cref="NumProfile.FractionDigits"/> digits (truncation, never rounding);
    ///         integer digits past the item's capacity lose their high-order end, so the item keeps the low-order digits
    ///         (§2023:14.6.8.2 GR4, "zero fill or truncation on either end", the alignment a MOVE applies), the unscaled value is
    ///         reduced to the PICTURE's digit count here, a binary-capacity item's container excepted: it keeps every digit its
    ///         container holds and the value wraps to the container (<see cref="FixedPointStore.WrapBinary"/>, DOC-A.1-208), as GnuCOBOL's does.
    ///         The characters ahead of the last integer digit dropped are skipped unexamined, a non-digit among them
    ///         included (<c>Y123</c> into <c>PIC 9(2)V99</c> is 23.00, <c>1Y23</c> is invalid);</item>
    ///   <item>the text is read only until the item's last digit position is filled, so whatever follows is never examined
    ///         (<c>12.50CR</c> into <c>PIC 9(5)V99</c> is 12.50).</item>
    /// </list>
    /// A P-scaled item is read by value: <c>PIC 9(3)PP</c> given 1200 holds 12 (its digits are the hundreds), and a
    /// packed <c>PIC PP9(3)</c> given .00123 holds 123 (a DISPLAY one is cut by its three-character window first).</summary>
    /// <param name="window">The transferred characters.</param>
    /// <param name="receiver">The receiving item's profile.</param>
    /// <param name="commaMode">The unit's decimal separator: <c>,</c> under DECIMAL-POINT IS COMMA, else <c>.</c>.</param>
    public static Int128 ParseDeviceDecimal(string window, in NumProfile receiver, bool commaMode)
    {
        char point = commaMode ? ',' : '.';
        char group = commaMode ? '.' : ',';
        int i = 0, n = window.Length;
        while (i < n && window[i] == ' ') i++;
        bool negative = false;
        if (i < n && window[i] is '+' or '-') { negative = window[i] == '-'; i++; }

        bool binaryCapacity = receiver.Truncation == NumericTruncation.BinaryCapacity;
        int scale = receiver.FractionDigits;
        int digits = binaryCapacity ? DeviceReadDigits : Math.Min(receiver.Digits, DeviceReadDigits);
        int fractionCap = Math.Max(scale, 0);
        int integerCap = Math.Min(Math.Max(digits - scale, 0), DeviceReadDigits);

        // The integer digits the text carries: every digit before the first separator, junk or not. The surplus past the item's
        // integer positions is dropped from the front of the run, never from its end, and the characters that stand ahead of
        // the last dropped digit are skipped unexamined, a non-digit among them included (GnuCOBOL 3.2.0's
        // cob_move_alphanum_to_display, which advances over characters until that many digits are consumed; measured: `Y123`
        // into PIC 9(2)V99 holds 23.00, where `1Y23` is invalid).
        int count = 0;
        for (int k = i; k < n && window[k] != point; k++)
            if (char.IsAsciiDigit(window[k])) count++;
        int skip = Math.Max(0, count - integerCap);
        for (int dropped = 0; dropped < skip; i++)
            if (char.IsAsciiDigit(window[i])) dropped++;

        Int128 integer = 0, fraction = 0;
        int integerRead = skip, fractionRead = 0;
        bool pointSeen = false;
        for (; i < n; i++)
        {
            // The last digit position is filled: the rest of the window is ignored.
            if (integerRead == count && fractionRead == fractionCap) break;
            char c = window[i];
            if (char.IsAsciiDigit(c))
            {
                int d = c - '0';
                if (!pointSeen)
                {
                    integerRead++;
                    integer = integer * 10 + d;
                }
                else if (fractionRead < fractionCap)
                {
                    fraction = fraction % Pow10.AsWide(DeviceReadDigits - 1) * 10 + d;   // the low-order digits are the ones kept
                    fractionRead++;
                }
            }
            else if (c == point)
            {
                if (pointSeen) return 0;
                pointSeen = true;
            }
            else if (c != ' ' && c != group) return 0;
        }

        // The unscaled value: the integer at the scale plus the fraction padded to the scale, then the store's high-order truncation to
        // the item's digits.
        Int128 value;
        if (scale >= 0)
        {
            int pad = fractionCap - fractionRead;
            Int128 high = scale < digits ? integer * Pow10.AsWide(scale) : 0;
            Int128 low = pad >= digits ? 0 : fraction % Pow10.AsWide(digits - pad) * Pow10.AsWide(pad);
            value = high + low;
        }
        else value = -scale > DeviceReadDigits ? 0 : integer / Pow10.AsWide(-scale);
        if (negative && receiver.Signed) value = -value;
        return binaryCapacity ? FixedPointStore.WrapBinary(value, receiver) : value % Pow10.AsWide(digits);
    }

    /// <summary>The digit positions a numeric item shows under the decimal device form: its PICTURE's, except a
    /// binary-capacity item's, which are its container's (the decimal digits of the largest unsigned value of
    /// <see cref="NumProfile.StorageLength"/> bytes: 3, 5, 10, 20 and 39 for 1, 2, 4, 8 and 16 bytes, GnuCOBOL 3.2.0's
    /// width for COMP-5 and BINARY-CHAR … BINARY-DOUBLE, signed and unsigned alike).</summary>
    private static int DeviceDigits(in NumProfile item) =>
        item.Truncation == NumericTruncation.BinaryCapacity && item.StorageLength > 0
            ? Math.Max(item.Digits, (int)Math.Ceiling(item.StorageLength * 8 * 0.301029995663981195))
            : item.Digits;

    /// <summary>The one composition: the sign character, the digit run and the decimal point at the item's scale
    /// (<see cref="NumProfile.FractionDigits"/>, the net of V fraction digits, leading P and trailing P).
    /// <list type="bullet">
    ///   <item>scale &gt; 0, the point stands before the last <c>scale</c> digits; a scale past the digit run (leading
    ///         <c>P</c>) writes the point and then the zeros the Ps stand for: <c>PIC PP9(3)</c> holding .00123 is <c>.00123</c>;</item>
    ///   <item>scale &lt; 0, trailing <c>P</c> positions are zeros that occupy no storage and are written:
    ///         <c>PIC 9(3)PP</c> holding 1200 is <c>01200</c>. DISPLAY is none of the operations a) to d) of §2023:13.18.40.4 GR14 (symbol P)
    ///         that use the item's algebraic value, so the Ps are not counted in the item's size; writing their zeros is this GR1
    ///         conversion's choice (the value as a reader writes it, DOC-A.1-56), and the transfer is the converted text's size (GR6);</item>
    ///   <item>a signed item always shows <c>+</c> or <c>-</c>, so zero is <c>+</c>: leading, except that an item the
    ///         program wrote <c>SIGN TRAILING SEPARATE</c> shows it where the program put it, trailing
    ///         (<c>001.50-</c>), the character position §2023:13.18.52.4 GR6a gives it;</item>
    /// </list></summary>
    private static string Compose(bool negative, string digits, in NumProfile item, bool commaMode, bool padTo = true)
    {
        if (padTo) digits = digits.PadLeft(DeviceDigits(item), '0');
        int scale = item.FractionDigits;
        string body;
        if (scale > 0)
        {
            char separator = commaMode ? ',' : '.';
            body = scale >= digits.Length
                ? separator + new string('0', scale - digits.Length) + digits
                : digits[..^scale] + separator + digits[^scale..];
        }
        else body = scale < 0 ? digits + new string('0', -scale) : digits;
        if (!item.Signed) return body;
        string sign = negative ? "-" : "+";
        return item.SignKind == NumericSign.TrailingSeparate ? body + sign : sign + body;
    }

    /// <summary>
    /// The device form of a numeric function's returned value when the value alone describes its temporary
    /// (ISO/IEC 1989:2023 §2023:15.4:"The evaluation of a function produces a returned value in a temporary elementary data item";
    /// §2023:15.4.1: "When native arithmetic is in effect, the characteristics and representation of the returned value are defined
    /// by the implementor"; §2023:14.9.11.4 GR1; docs/conformance DOC-A.1-92). The standard leaves the temporary's description to
    /// the implementor, and Wise Owl COBOL follows GnuCOBOL 3.2.0, whose <c>cob_alloc_field</c> derives it
    /// from the value (<see cref="ReturnedValueProfile(CobolDec, out string, out int)"/>), and DISPLAY then shows the temporary as it shows any numeric item of
    /// that description (<see cref="Compose"/>): <c>FUNCTION INTEGER(-12.5)</c> is <c>-000000013</c>, <c>FUNCTION NUMVAL("12.50")</c>
    /// is <c>00000012.5</c>, <c>FUNCTION NUMVAL("0.000000001")</c> is <c>.000000001</c>.
    /// </summary>
    /// <param name="value">The exact returned value (an SDIDI, which carries any scale the value has).</param>
    /// <param name="commaMode">The unit's decimal separator (§2023:12.3.7.4 GR14).</param>
    [GeneratedCodeCallable]
    public static string DeviceFunctionText(CobolDec value, bool commaMode) =>
        DeviceFunctionText(value, signedItem: value.Sig < 0, commaMode);

    /// <summary>The same text for a temporary whose sign position was fixed when it was made: <paramref name="signedItem"/> is true for
    /// the magnitude an ABS holds in a copy of a negative value's item, which shows <c>+</c> (GnuCOBOL's signed temporary).</summary>
    internal static string DeviceFunctionText(CobolDec value, bool signedItem, bool commaMode)
    {
        if (value.IsNonFinite) return CobolFloat.Display(value.ToDouble());   // no digits describe it: the text of a floating-point item
        NumProfile temporary = ReturnedValueProfile(value, out string digits, out _) with { Signed = signedItem };
        return Compose(value.Sig < 0, digits, temporary, commaMode);
    }

    /// <summary>The same text for a returned value carried as a scaled integer (<c>unscaled</c> at <paramref name="scale"/> fraction
    /// digits, the native exact lanes') - the value lifted to an SDIDI with no rounding, then <see cref="DeviceFunctionText(CobolDec, bool)"/>.</summary>
    /// <param name="unscaled">The value without its decimal point.</param>
    /// <param name="scale">The number of fraction digits of the value; below zero for the positions of a trailing P.</param>
    /// <param name="commaMode">Whether DECIMAL-POINT IS COMMA applies.</param>
    [GeneratedCodeCallable]
    public static string DeviceFunctionText(Int128 unscaled, int scale, bool commaMode) =>
        DeviceFunctionText(CobolDec.From(unscaled, scale), commaMode);

    /// <summary>The same text for a returned value carried on the exact wide intermediate (<paramref name="value"/> at
    /// <paramref name="scale"/> fraction digits): an argument expression past the <see cref="Int128"/> carrier, and
    /// the value of an exact function over one, show every digit, as GnuCOBOL's arbitrary-precision temporary does.</summary>
    /// <param name="value">The returned value, unscaled: the digits without the decimal point.</param>
    /// <param name="scale">The number of fraction digits of the value; below zero for the positions of a trailing P.</param>
    /// <param name="commaMode">Whether DECIMAL-POINT IS COMMA applies.</param>
    [GeneratedCodeCallable]
    public static string DeviceFunctionText(CobolWide value, int scale, bool commaMode) =>
        DeviceFunctionText(value, scale, signedItem: value.Sign < 0, commaMode);

    /// <summary>The wide value's text for a temporary whose sign position was fixed when it was made (see
    /// <see cref="DeviceFunctionText(CobolDec, bool, bool)"/>).</summary>
    internal static string DeviceFunctionText(CobolWide value, int scale, bool signedItem, bool commaMode)
    {
        NumProfile temporary = ReturnedValueProfile(value, scale, out string digits, out _) with { Signed = signedItem };
        return Compose(value.Sign < 0, digits, temporary, commaMode);
    }

    /// <summary>The text of a temporary holding an exact value of the wide form or past it (<paramref name="signedItem"/> as for
    /// <see cref="DeviceFunctionText(CobolDec, bool, bool)"/>): every digit of an arbitrary-precision value, as of a wide one.</summary>
    internal static string DeviceFunctionText(CobolExact value, bool signedItem, bool commaMode)
    {
        NumProfile temporary = ReturnedValueProfile(value, out string digits, out _) with { Signed = signedItem };
        return Compose(value.Sign < 0, digits, temporary, commaMode);
    }

    /// <summary>The description of the temporary an exact value describes: the wide value's own digits
    /// under the same rule, on whichever form holds it.</summary>
    internal static NumProfile ReturnedValueProfile(CobolExact value, out string digits, out int storageBytes)
    {
        int sign = value.Sign, scale = value.Scale;
        string magnitude = value.MagnitudeDigits();
        if (sign != 0 && scale < 0) magnitude += new string('0', -scale);   // trailing P positions are integer digits
        return ReturnedValueProfile(sign < 0, magnitude, sign != 0 && scale > 0 ? scale : 0, out digits, out storageBytes);
    }

    /// <summary>
    /// The description of the temporary a VALUE describes, GnuCOBOL 3.2.0's <c>cob_alloc_field</c>:
    /// <list type="number">
    ///   <item>trailing zeros of the fraction are dropped first (<c>12.50</c> is <c>12.5</c>, <c>0.00</c> is <c>0</c>);</item>
    ///   <item>a value whose magnitude fits 31 bits (32 for a non-negative one) with at most 9 fraction digits is a 4-byte
    ///         binary item of <b>9</b> digit positions; one that fits 63 bits (64) with at most 18 fraction digits is an 8-byte
    ///         binary item of <b>20</b>; any other is a DISPLAY item of exactly its digits (at least its fraction digits);</item>
    ///   <item>the item is signed exactly when the value is negative, so a positive value shows no sign and a negative one a
    ///         leading <c>-</c>, and a copy of the item that holds the magnitude (ABS) keeps the sign position.</item>
    /// </list>
    /// <para>Two things GnuCOBOL does are not copied, because each shows a figure the value does not have: a 10-digit value
    /// of a 4-byte item (<c>2147483647</c>) loses its high-order digit there (<c>147483647</c>), and a DISPLAY item's digit count
    /// there is a GMP size estimate that can exceed the true count by one (a leading zero). The digit count here is
    /// <c>max(positions, the value's digits)</c>, so no digit is ever cut and none is invented.</para>
    /// </summary>
    /// <param name="value">The exact returned value.</param>
    /// <param name="digits">The magnitude's digits after the trailing fraction zeros are dropped (unpadded).</param>
    /// <param name="storageBytes">The bytes the temporary occupies, which is what <c>FUNCTION LENGTH</c> and <c>FUNCTION BYTE-LENGTH</c> of the
    /// call answer (§2023:15.50.4 RV3, §2023:15.14.4 RV1): 4 for the 4-byte binary item, 8 for the 8-byte one, otherwise the DISPLAY item's
    /// digit count (its sign is carried in the last digit and takes no position). The profile's <c>Digits</c> cannot say which, because it is
    /// the digit positions DISPLAY pads to (9 or 20 for a binary item).</param>
    internal static NumProfile ReturnedValueProfile(CobolDec value, out string digits, out int storageBytes)
    {
        string magnitude = DecUnscaled.UAbs(value.Sig).ToString(CultureInfo.InvariantCulture);
        if (value.Sig != 0 && value.Exp > 0) magnitude += new string('0', value.Exp);   // an integer value written with a positive exponent
        return ReturnedValueProfile(value.Sig < 0, magnitude, value.Sig != 0 && value.Exp < 0 ? -value.Exp : 0, out digits, out storageBytes);
    }

    /// <summary>The description of the temporary an exact wide value describes (<paramref name="value"/> at <paramref name="scale"/>
    /// fraction digits): the same rule as the SDIDI value's, over the wide value's own digits.</summary>
    internal static NumProfile ReturnedValueProfile(CobolWide value, int scale, out string digits, out int storageBytes)
    {
        string magnitude = value.MagnitudeDigits();
        if (value.Sign != 0 && scale < 0) magnitude += new string('0', -scale);   // trailing P positions are integer digits
        return ReturnedValueProfile(value.Sign < 0, magnitude, value.Sign != 0 && scale > 0 ? scale : 0, out digits, out storageBytes);
    }

    /// <summary>The one statement of <c>cob_alloc_field</c>'s description, over a value given as its sign, the digits of its
    /// unscaled magnitude and its fraction digits, whichever carrier held it.</summary>
    private static NumProfile ReturnedValueProfile(bool negative, string magnitude, int scale, out string digits, out int storageBytes)
    {
        digits = magnitude;
        if (scale > 0)
        {
            int end = digits.Length;
            while (scale > 0 && end > 1 && digits[end - 1] == '0') { end--; scale--; }   // cob_trim_decimal
            digits = digits[..end];
        }

        // mpz_sizeinbase (value, 2): the bit length of the magnitude, 1 for zero. A magnitude of more than 38 digits is past 64 bits.
        int bits = digits.Length > 38 ? int.MaxValue : Math.Max(1, 128 - (int)UInt128.LeadingZeroCount(UInt128.Parse(digits, CultureInfo.InvariantCulture)));
        int sign = negative ? 1 : 0;
        int positions = bits < 33 - sign && scale < 10 ? 9
                      : bits < 65 - sign && scale < 19 ? 20
                      : 0;
        int shown = Math.Max(positions, Math.Max(digits.Length, scale));
        storageBytes = positions switch { 9 => 4, 20 => 8, _ => shown };
        return new NumProfile
        {
            Digits = shown,
            FractionDigits = scale,
            Signed = negative,
            SignKind = NumericSign.LeadingSeparate,
            Truncation = NumericTruncation.DigitCount,
            ByteForm = NumericByteForm.Zoned,
        };
    }
}
