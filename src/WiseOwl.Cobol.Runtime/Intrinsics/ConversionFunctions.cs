// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Runtime.Intrinsics;

/// <summary>
/// The functions that give a value another representation (ISO §2023:15): BASECONVERT, CONVERT, DISPLAY-OF, NATIONAL-OF, BOOLEAN-OF-INTEGER and
/// INTEGER-OF-BOOLEAN.
/// </summary>
[GeneratedCodeCallable]
public static class ConversionFunctions
{
    /// <summary>BASECONVERT (§2023:15.12.4 RV1, 2023): the unsigned integer whose digits are <paramref name="value"/> in
    /// base <paramref name="fromBase"/>, re-expressed as a string of 0-9 / A-F digits in base <paramref name="toBase"/>.
    /// Each §2023:15.12.3 rule the value breaks sets EC-ARGUMENT-FUNCTION (§2023:15.3 AR14) and returns the zero-length result
    /// (docs/conformance row DOC-A.1-90): a base outside 2 to 16 or two equal bases (AR1), a base below 11 when argument-1
    /// is not an unsigned integer data item or literal (AR1; <paramref name="integerSource"/> is the binder's answer for
    /// argument-1), and a character that is not a digit of the source base, or no digit at all (AR2,
    /// <see cref="BaseConvertDigitViolation"/>). A literal base is screened at compile time; this screens a data-item base.</summary>
    /// <param name="value">Argument-1: the digits of the number, without a sign.</param>
    /// <param name="fromBase">Argument-2: the base of argument-1, 2 to 16.</param>
    /// <param name="toBase">Argument-3: the base of the result, 2 to 16.</param>
    /// <param name="integerSource">Whether argument-1 is an unsigned integer data item or literal.</param>
    /// <remarks><para>The returned-value length is capped by the documented §2023:15.4 maximum (<see cref="TextFunctions.ReturnedValueMaximum"/>,
    /// docs/conformance row DOC-A.1-93): past it, EC-ARGUMENT-FUNCTION, which also bounds §2023:15.12.3 AR3's input side
    /// ("neither it nor the returned value would exceed that defined by the implementor for a data item": an input
    /// whose value needs more output digits than the maximum takes the same raise).</para></remarks>
    [GeneratedCodeCallable]
    public static string BaseConvert(string value, long fromBase, long toBase, bool integerSource)
    {
        if (fromBase is < 2 or > 16 || toBase is < 2 or > 16)
            return RunUnit.Current.Exceptions.Arguments.ArgumentErrorZeroLength(
                $"BASECONVERT base(s) {fromBase}/{toBase} out of the range 2..16 (§2023:15.12.3 AR1)");
        // §2023:15.12.3 AR1: "with UNEQUAL values": the runtime twin of the compile-time equal-literals screen;
        // reachable only through data-item bases the binder cannot read.
        if (fromBase == toBase)
            return RunUnit.Current.Exceptions.Arguments.ArgumentErrorZeroLength(
                $"BASECONVERT argument-2 and argument-3 shall have unequal values — both are {fromBase} (§2023:15.12.3 AR1)");
        // §2023:15.12.3 AR1: "if the base specified in argument-2 is less than 11, [argument-1] shall also be an unsigned
        // integer data item or literal": the runtime twin of the compile-time screen of a literal base.
        if (fromBase < 11 && !integerSource)
            return RunUnit.Current.Exceptions.Arguments.ArgumentErrorZeroLength(
                $"BASECONVERT argument-2 is {fromBase}, less than 11, and argument-1 is not an unsigned integer data item or literal (§2023:15.12.3 AR1)");
        if (BaseConvertDigitViolation(value, fromBase) is { } bad)
            return RunUnit.Current.Exceptions.Arguments.ArgumentErrorZeroLength($"BASECONVERT argument-1 {bad} (§2023:15.12.3 AR2)");
        System.Numerics.BigInteger acc = 0;
        foreach (char ch in value)
            acc = acc * fromBase + DigitValue(ch);
        if (acc == 0) return "0";
        const string digits = "0123456789ABCDEF";
        // The digits come out low-order first and are reversed once at the end: inserting each at the front would make
        // the conversion quadratic in its own output length.
        var lowFirst = new List<char>();
        for (; acc > 0; acc /= toBase)
        {
            lowFirst.Add(digits[(int)(acc % toBase)]);
            if (TextFunctions.ReturnedValueOverMaximum("BASECONVERT", lowFirst.Count) is { } over) return over;
        }
        lowFirst.Reverse();
        return new string(lowFirst.ToArray());
    }

    /// <summary>The one copy of §2023:15.12.3 AR2: "The characters used in argument-1 shall be digits in the range
    /// appropriate to the base indicated by argument-2, where the basic-letters A to F are used in sequence to indicate the
    /// corresponding decimal equivalents of the numbers 10 to 15". Null when <paramref name="value"/> obeys it for
    /// <paramref name="fromBase"/>; otherwise what breaks it, phrased to follow "argument-1". The binder asks it of a literal
    /// argument-1 under a literal base (<c>RepertoireArgumentScreen.CheckBaseConvertArgs</c>, COBOL1642) and
    /// <see cref="BaseConvert"/> of the value at run time.</summary>
    /// <param name="value">The digits to check.</param>
    /// <param name="fromBase">The base the digits have to belong to.</param>
    /// <remarks><para>Every character of the argument is one "used in argument-1", the space fill of a fixed-width item
    /// included: a PIC X(4) item holding "FF" holds "FF  ", whose spaces are no digits, and the rule makes no exception for
    /// them (FUNCTION TRIM is the conforming way to pass the digits alone). A zero-length argument has no digit at all, and
    /// breaks the rule rather than reading as 0.</para>
    /// <para>Lowercase <c>a</c> to <c>f</c> are not digits: §2023:8.1.3.1 Table 1 defines the basic letters as the Latin
    /// capital letters; §2023:8.1.3.2 GR3a's case-insensitivity governs the compilation group's text, not run-time data.</para></remarks>
    public static string? BaseConvertDigitViolation(string value, long fromBase)
    {
        if (value.Length == 0) return "contains no digits";
        foreach (char ch in value)
        {
            int d = DigitValue(ch);
            if (d < 0 || d >= fromBase)
                return $"holds '{ch}', which is not a digit of base {fromBase}";
        }
        return null;
    }

    /// <summary>The value of one BASECONVERT digit character (0-9, then the basic-letters A-F), or -1.</summary>
    private static int DigitValue(char ch) => ch is >= '0' and <= '9' ? ch - '0' : ch is >= 'A' and <= 'F' ? ch - 'A' + 10 : -1;

    // ── CONVERT (§2023:15.19, 2023): data-representation conversion ─────────────────────────────────────────────────
    // Source codes: 0 = ANY, 1 = ANUM, 2 = HEX, 3 = NAT.  Dest codes: 1 = ANUM, 3 = NAT, 4 = BYTE.
    // Char-set model, two distinct implementor determinations:
    //   (1) The CHARACTER correspondence (Annex A.1 item 33, docs/conformance/7): both repertoires are UTF-16, one
    //       code unit per character position (item 188's substrate), so the alphanumeric↔national correspondence
    //       is the total identity in both directions, see <see cref="Repertoire"/>. No substitution, no
    //       EC-DATA-CONVERSION, on any character↔character pathway.
    //   (2) The BYTE serialization (ANUM/ANY → BYTE/HEX) is a distinct, implementor-defined 8-bit Latin-1 mapping
    //       (§2023:8.1.2 NOTE 2 leaves the usage representation implementor-defined; docs/conformance item 209's one
    //       byte per DISPLAY character position): one byte per code unit, '?' + EC-DATA-CONVERSION for a code
    //       unit > 0xFF, the r1/r3-ANALOGOUS behavior extended to the serialization legs, a documented
    //       determination (item 209; RV-15.19.4-2): §2023:15.19.4 RV2's silence about an unrepresentable unit exists
    //       because the spec's model assumes a total serialization, and ours is partial above 0xFF.
    //       National is UTF-16BE, one char/position (D-N1; NationalImage.Bytes is the one serializer).
    //       Source ANY = the item's raw storage byte image, emitted by the compiler's storage channel
    //       (StorageImage.Of, §2023:15.19.3 AR7 "it is not necessary for the contents to be valid
    //       according to the usage"): char==byte, a sub-byte USAGE BIT source arrives pre-packed high-order-
    //       first (CobolBits.Pack), never a display image. Always paired with HEX (SR8).

    /// <summary>CONVERT (§2023:15.19.4): re-express <paramref name="arg"/> (in source format <paramref name="src"/>) in
    /// the destination format (<paramref name="dst"/> + <paramref name="dstHex"/>). The character↔character
    /// pathways are the item-33 identity (no substitution, no EC); only the 8-bit BYTE serialization can
    /// substitute (see the char-set model above). An ANY source receives the raw storage byte image.</summary>
    /// <param name="arg">Argument-1; for the source format ANY, one character for each byte of the item's storage.</param>
    /// <param name="src">The source format: 1 for ANUM, 2 for HEX, 3 for NAT, 4 for BYTE or ANY.</param>
    /// <param name="dst">The destination format, in the same numbers.</param>
    /// <param name="dstHex">Whether the destination format has the word HEX, so the result is written as hexadecimal
    /// digits.</param>
    [GeneratedCodeCallable]
    public static string Convert(string arg, int src, int dst, bool dstHex)
    {
        const int ANUM = 1, HEX = 2, NAT = 3, BYTE = 4;

        // §2023:15.19.3 AR1: argument-1 shall not be of zero length, the runtime screen.
        // The bind-time COBOL1514 catches only the zero-length literal (ISO 8.5.4's shape 8);
        // the other runtime zero-length shapes (a DYNAMIC LENGTH item at length 0, a zero-occurrence ODO group,
        // …) are only visible here. EC-ARGUMENT-FUNCTION + the §2023:15.3 default, the Substitute shape.
        // Row DOC-A.1-90's ZERO-LENGTH class: §2023:15.19.4 builds the returned value out of argument-1, so the
        // returned length derives from the very argument being rejected and nothing survives to size it.
        if (IntrinsicArguments.LengthViolation("CONVERT", 1, arg, 1, null, null, "§2023:15.19.3 AR1") is { } empty)
            return RunUnit.Current.Exceptions.Arguments.ArgumentErrorZeroLength(empty);

        // Character translation (§2023:15.19.4 RV1/r3): both sides character, no HEX, the one item-33 correspondence
        // DISPLAY-OF/NATIONAL-OF share. Under the total identity the r1/r3 substitution sentences are vacuous
        // (NOTE 1/2 name those functions as "the same facility", and they agree).
        if (!dstHex && dst != BYTE && (src == ANUM || src == NAT))
            return Repertoire(arg);

        // A national source serializes to two bytes per position before anything below measures it, so its returned
        // length (four hexadecimal digits or two bytes per position) is asked first: a value past the maximum is never
        // serialized, which past half the carrier ceiling the serializer could not even hold.
        if (src == NAT && TextFunctions.ReturnedValueOverMaximum("CONVERT", (dstHex ? 4L : 2L) * arg.Length) is { } natOver)
            return natOver;

        // Bit/byte pathway: reduce argument-1 to a byte string per the source format.
        byte[] bytes = src switch
        {
            // national → UTF-16BE through the one serializer (2 bytes/position, the r4 basis); every serialized
            // char is ≤ 0xFF by construction, so the shared reduction below can never substitute here.
            NAT => RawBytes(NationalImage.Bytes(arg)),
            HEX => HexDigitsToBytes(arg),                            // a string of hex digits representing complete bytes (SR4)
            // ANUM = the characters under the 1-byte serialization; ANY = the raw storage byte image the
            // compiler emitted (char==byte, a wide char can only arrive through an alphanumeric carrier whose
            // storage is its chars, where the documented item-209 substitution applies as for ANUM).
            _ => RawBytes(arg),
        };

        // Render the byte string in the destination format.
        if (dstHex)                                                  // r2 (ANUM HEX) / r4 (NAT HEX): the hex digits are the same code points in both
        {
            // §2023:15.19.4 RV2/r4, trailing zero-BIT padding to a whole destination character. r2 (8 bits per
            // alphanumeric character): every reduction above is byte-aligned, and a sub-byte ANY source (USAGE
            // BIT) arrives pre-packed with its trailing partial byte zero-filled high-order-first
            // (CobolBits.Pack), so the multiple-of-8 pad is already materialized, B"101" → 0xA0 → "A0".
            // r4 (16 bits per national character, D-N1): an odd byte count takes one trailing zero byte,
            // CONVERT("A" ANUM NAT HEX) = "4100", B"101" ANY NAT HEX = "A000" (RV-15.19.4-4; example c of NOTE 3 is an
            // error of the text: docs/conformance/3/D-CONVERT-NOTE-3.md).
            if (dst == NAT && (bytes.Length & 1) != 0)
                System.Array.Resize(ref bytes, bytes.Length + 1);
            // Two hexadecimal digits per byte (four per national source position), so a returned value can pass
            // the §2023:15.4 maximum from an argument within it.
            return TextFunctions.ReturnedValueOverMaximum("CONVERT", bytes.Length * 2L) ?? ToHex(bytes);
        }
        // The byte pathways below return at most one character per byte; a national source serializes to two
        // bytes per position, so a BYTE destination can still double the length.
        if (TextFunctions.ReturnedValueOverMaximum("CONVERT", dst == NAT ? (bytes.Length + 1L) / 2 : bytes.Length) is { } over)
            return over;
        if (dst == NAT)                                              // HEX → NAT (r3): 2 bytes → one national char, pad a trailing odd byte
        {
            var sb = new System.Text.StringBuilder();
            for (int i = 0; i < bytes.Length; i += 2)
                sb.Append((char)((bytes[i] << 8) | (i + 1 < bytes.Length ? bytes[i + 1] : 0)));
            return sb.ToString();
        }
        // ANUM (r1) / BYTE (r5): one alphanumeric character per byte, by the storage-byte law RawBytes reads it back with (FF is U+FFFF).
        var chars = new char[bytes.Length];
        for (int i = 0; i < bytes.Length; i++) chars[i] = StorageByte.ToChar(bytes[i]);
        return new string(chars);
    }

    /// <summary>DISPLAY-OF (§2023:15.26.4): each national character of argument-1 converted to its corresponding
    /// alphanumeric character (rule 1, the item-33 total identity, see <see cref="Repertoire"/>). Under a total
    /// correspondence no national character lacks a correspondent, so the argument-2 substitution (rule 2) and
    /// the '?'+EC-DATA-CONVERSION arm (rule 3) are vacuous by declaration: <paramref name="sub"/> never replaces a
    /// character. It is still an argument, and §2023:15.26.3 AR2 asks it to be "one character position in length" whatever the
    /// conversion needs (<see cref="Substituted"/>). Result length = the argument's character count (rule 4, one display position
    /// per national position).</summary>
    /// <param name="arg">Argument-1, the national characters.</param>
    /// <param name="sub">Argument-2, the substitution character, or null when it is not written.</param>
    [GeneratedCodeCallable]
    public static string DisplayOf(string arg, string? sub = null) => Substituted("DISPLAY-OF", arg, sub, "§2023:15.26.3 AR2");

    /// <summary>NATIONAL-OF (§2023:15.66.4): each alphanumeric character of argument-1 converted to its corresponding
    /// national character (rule 1, the item-33 total identity, see <see cref="Repertoire"/>). Every character
    /// has a correspondent, so the argument-2 substitution character (rules 2/3) never replaces one, and
    /// §2023:15.66.3 AR2's "one character in length" is asked of it all the same (<see cref="Substituted"/>).</summary>
    /// <param name="arg">Argument-1, the alphanumeric characters.</param>
    /// <param name="sub">Argument-2, the substitution character, or null when it is not written.</param>
    [GeneratedCodeCallable]
    public static string NationalOf(string arg, string? sub = null) => Substituted("NATIONAL-OF", arg, sub, "§2023:15.66.3 AR2");

    /// <summary>The conversion DISPLAY-OF and NATIONAL-OF share, behind the one rule their optional argument-2 has at run time: a
    /// substitution character that is not one position long is an incorrect argument (EC-ARGUMENT-FUNCTION). The returned length
    /// follows argument-1 (rule 4 of both), which survives the rejection, so with checking off the result is that many spaces (row
    /// DOC-A.1-90); the alphanumeric and the national space are the same code unit.</summary>
    private static string Substituted(string function, string arg, string? sub, string rule) =>
        sub is not null && IntrinsicArguments.LengthViolation(function, 2, sub, 1, 1, null, rule) is { } bad
            ? RunUnit.Current.Exceptions.Arguments.ArgumentErrorSpaces(bad, arg.Length)
            : Repertoire(arg);

    /// <summary>The one alphanumeric↔national correspondence (Annex A.1 item 33, docs/conformance/7 row 33;
    /// CONVERT §2023:15.19.4 RV1/r3, DISPLAY-OF §2023:15.26.4 RV1, NATIONAL-OF §2023:15.66.4 RV1, MOVE §2023:14.9.25.4 GR6,
    /// §2023:8.8.4.2.11, one mechanism, never a second converter). Both repertoires are UTF-16, one code unit per
    /// character position (item 188's substrate), so the correspondence is the total identity in both
    /// directions: every character corresponds to the same code unit, no character lacks a correspondent, the
    /// r2/r3 substitution machinery of §2023:15.26.4/§2023:15.66.4 is vacuous, and EC-DATA-CONVERSION is unreachable from
    /// any character pathway, a conforming determination (r1 grants the correspondence to the implementor),
    /// not a dead branch. A cut of NAT→ANUM at 0xFF ('?'+EC above it) would contradict item 188 at
    /// exactly one expression (DISPLAY-OF(N"Š") would give '?', ORD 64).</summary>
    private static string Repertoire(string arg) => arg;

    /// <summary>The shared char==byte reduction of the bit/byte pathway: one byte per code unit by the storage-byte
    /// law (<see cref="StorageByte"/>, the HIGH-VALUE character U+FFFF is the byte 0xFF), and for a unit
    /// with no byte image the documented item-209 disposition (§2023:15.19.4 RV2 carries
    /// no substitution sentence because the spec's model assumes the serialization is total, so where ours is partial
    /// the r1/r3-analogous substitution+EC is the smallest extension of the standard's own machinery): '?' and
    /// EC-DATA-CONVERSION, visible under checking, never silent. Not the item-33 character correspondence (that is
    /// total, and raises nothing). The substitution is <see cref="StorageByte.ReturnedByte"/>, the one runtime
    /// storage-image reader's (<see cref="StorageByte.ImageByte"/>) for a returned value.</summary>
    private static byte[] RawBytes(string s)
    {
        var b = new byte[s.Length];
        for (int i = 0; i < s.Length; i++) b[i] = StorageByte.ReturnedByte(s[i]);
        return b;
    }

    private static byte[] HexDigitsToBytes(string s)
    {
        // §2023:15.19.3 AR4: argument-1 "shall be a valid string of hexadecimal digits of display or national usage
        // representing complete bytes". A violation is the fatal EC-ARGUMENT-FUNCTION (§2023:15.3 AR14), NOT the nonfatal
        // EC-DATA-CONVERSION (which is only for an untranslatable result value, §2023:15.19.4 RV1/r3). ArgumentError throws
        // when checking is on; else the documented result stands: a non-digit reads as 0 and an odd final digit is padded
        // with 0. A zero-length source never reaches here (AR1's screen at the top of Convert).
        if (ConvertHexSourceViolation(s) is { } bad)
            RunUnit.Current.Exceptions.Arguments.ArgumentError($"CONVERT: the HEX source {bad} (§2023:15.19.3 AR4)");
        string t = (s.Length & 1) != 0 ? s + "0" : s;
        var b = new byte[t.Length / 2];
        for (int i = 0; i < b.Length; i++)
            b[i] = (byte)((Math.Max(HexVal(t[2 * i]), 0) << 4) | Math.Max(HexVal(t[2 * i + 1]), 0));
        return b;
    }

    /// <summary>The one copy of §2023:15.19.3 AR4's value half: "When the source-format is HEX, argument-1 shall be a valid
    /// string of hexadecimal digits of display or national usage representing complete bytes." Null when
    /// <paramref name="source"/> obeys it; otherwise what breaks it, phrased to follow "the HEX source". The binder asks it of a
    /// literal argument-1 (<c>ConvertBinder.BindConvert</c>, COBOL1514) and <see cref="Convert"/> of the value at run
    /// time.</summary>
    /// <param name="source">The characters to check.</param>
    /// <remarks><para>Every character is one of the string, the space fill of a fixed-width item included: a PIC X(4) item
    /// holding "41" holds "41" and two spaces, which are no hexadecimal digits, and the rule makes no exception for them
    /// (FUNCTION TRIM passes the digits alone). A leading space is no digit either.</para>
    /// <para>The letters a-f are hexadecimal digits: AR4 uses the defined term, and a hexadecimal digit is of a set "where the
    /// letters A-F are equivalent to the letters a-f" (§2023:3.98). BASECONVERT's argument-1 has another rule, which names "the
    /// basic-letters A to F" (<see cref="BaseConvertDigitViolation"/>).</para>
    /// <para>"Representing complete bytes": two digits to the byte, so an odd count breaks the rule.</para></remarks>
    public static string? ConvertHexSourceViolation(string source)
    {
        foreach (char ch in source)
            if (HexVal(ch) < 0)
                return $"holds '{ch}', which is not a hexadecimal digit";
        return (source.Length & 1) != 0 ? $"holds {source.Length} hexadecimal digits, which do not represent complete bytes" : null;
    }

    /// <summary>The value of one hexadecimal digit (§2023:3.98: "the letters A-F are equivalent to the letters a-f"), or -1.</summary>
    private static int HexVal(char c) => c switch
    {
        >= '0' and <= '9' => c - '0',
        >= 'A' and <= 'F' => c - 'A' + 10,
        >= 'a' and <= 'f' => c - 'a' + 10,
        _ => -1,
    };

    private static string ToHex(byte[] bytes)
    {
        const string D = "0123456789ABCDEF";
        var sb = new System.Text.StringBuilder(bytes.Length * 2);
        foreach (byte x in bytes) { sb.Append(D[x >> 4]); sb.Append(D[x & 0xF]); }
        return sb.ToString();
    }

    // ── FUNCTION BOOLEAN-OF-INTEGER / INTEGER-OF-BOOLEAN (§2023:15.13 / §2023:15.45): boolean conversions ─────────────

    /// <summary>BOOLEAN-OF-INTEGER (ISO §2023:15.13.4 RV1): the boolean value whose bit configuration is the binary
    /// representation of <paramref name="value"/> (the rightmost boolean position is the low-order binary
    /// digit) zero-filled or truncated on the left to exactly <paramref name="length"/> boolean positions.
    /// Left truncation is NORMAL, not an error: the result is <c>value mod 2^length</c> (Annex D.10's
    /// 544→low-6-bits worked example). §2023:15.13.3: argument-2 shall be a positive nonzero integer (r2);
    /// argument-1 shall be positive (r1), which WiseOwl COBOL reads as admitting 0, all-zero bits
    /// (docs/conformance D-BOOLEAN-OF-INTEGER-ZERO states both readings), and rejects a
    /// negative via EC-ARGUMENT-FUNCTION (§2023:15.3). The documented WiseOwl COBOL maximum returned-value length
    /// (§2023:15.4) is <see cref="TextFunctions.ReturnedValueMaximum"/>, the carrier ceiling (docs/conformance row DOC-A.1-93). The
    /// '0'/'1' string is the D-B1 boolean substrate.</summary>
    /// <param name="value">Argument-1.</param>
    /// <param name="length">Argument-2: the number of boolean positions wanted.</param>
    /// <remarks>The value is not limited by a carrier. §2023:15.13.4 RV1's "binary representation of the value of argument-1" is a
    /// mathematical bit configuration (its own NOTE says so), and §2023:15.13.3 AR1 admits ANY positive integer. This body takes a value on the
    /// <see cref="Int128"/> lane; <see cref="BooleanOfIntegerExact"/> takes any other integer.</remarks>
    [GeneratedCodeCallable]
    public static string BooleanOfInteger(Int128 value, long length)
    {
        if (BooleanLengthRefused(length, out string refused)) return refused;
        if (value < 0) return NegativeBooleanValue(value.ToString(System.Globalization.CultureInfo.InvariantCulture), length);
        Span<byte> bytes = stackalloc byte[16];
        System.Buffers.Binary.BinaryPrimitives.WriteInt128LittleEndian(bytes, value);
        return BitConfiguration(bytes, length);
    }

    /// <summary><see cref="BooleanOfInteger"/> for an integer past the <see cref="Int128"/> carrier (an arithmetic expression, a function's
    /// value, an unsigned 16-byte item): every bit of the value, so BOOLEAN-OF-INTEGER (INTEGER-OF-BOOLEAN (B), n) of an n-position B is B.</summary>
    /// <param name="value">Argument-1.</param>
    /// <param name="length">Argument-2: the number of boolean positions wanted.</param>
    [GeneratedCodeCallable]
    public static string BooleanOfIntegerExact(CobolExact value, long length)
    {
        if (BooleanLengthRefused(length, out string refused)) return refused;
        if (value.IsNonFinite(out double none)) return NegativeBooleanValue($"{none}", length);   // refused by the intake already
        return value.Sign < 0
            ? NegativeBooleanValue($"-{value.MagnitudeDigits()}", length)
            : BitConfiguration(value.IntegerMagnitudeBytes(), length);
    }

    /// <summary>The low-order <paramref name="length"/> bits of a little-endian magnitude, the rightmost position the low-order digit
    /// (§2023:15.13.4 RV1).</summary>
    private static string BitConfiguration(ReadOnlySpan<byte> magnitude, long length)
    {
        var chars = new char[length];
        for (int i = 0; i < length; i++)
            chars[length - 1 - i] = i >> 3 is var at && at < magnitude.Length && ((magnitude[at] >> (i & 7)) & 1) != 0 ? '1' : '0';
        return new string(chars);
    }

    /// <summary>The rejections of argument-2, made before the value is looked at.</summary>
    private static bool BooleanLengthRefused(long length, out string result)
    {
        result = "";
        // Three different rules, three arms, never one condition: the two argument-2 rejections below and
        // the argument-1 rejection in NegativeBooleanValue. They have different owners and, because §2023:15.13.4 RV1
        // makes the returned length argument-2 itself, two different documented substituted results.

        // ── §2023:15.13.3 AR2: an argument rule: "Argument-2 shall be a positive nonzero integer."
        // The rejected argument is the one the returned length derives from, so there is no length to return at
        // all: docs/conformance row DOC-A.1-90's zero-length class (§2023:15.3 AR14), the same answer its
        // FORMATTED-DATE / FORMATTED-DATETIME / FORMATTED-TIME / BASECONVERT siblings give.
        if (length < 1)
        {
            result = RunUnit.Current.Exceptions.Arguments.ArgumentErrorZeroLength(
                $"FUNCTION BOOLEAN-OF-INTEGER argument-2 {length} shall be a positive nonzero integer (§2023:15.13.3 AR2)");
            return true;
        }

        // ── §2023:15.4: a RETURNED-VALUE-LENGTH rule, not an argument rule. Any length past the maximum *is* a
        // positive nonzero integer, so §2023:15.13.3 AR2 is satisfied; what is violated is "the maximum length specified
        // by the implementor for a returned value", docs/conformance row DOC-A.1-93's ReturnedValueMaximum.
        // Row 93's documented result is likewise a zero-length value, asked through the one §2023:15.4 guard BEFORE
        // the value is allocated.
        if (TextFunctions.ReturnedValueOverMaximum("BOOLEAN-OF-INTEGER", length) is not { } over) return false;
        result = over;
        return true;
    }

    /// <summary>The answer for a negative argument-1.</summary>
    private static string NegativeBooleanValue(string value, long length)
    {
        // ── §2023:15.13.3 AR1: an argument rule about argument-1. The SUBSTITUTE is deliberately not zero
        // length: argument-2 is valid here, so the returned length is fully determined and row DOC-A.1-90's
        // general clause applies instead of its zero-length class, "the zero value of the type the function
        // returns", which for the §2023:15.13.4 RV1 boolean item of argument-2 positions is that many '0' positions.
        // This arm is the discriminator the two above are measured against; do not merge it with them.
        RunUnit.Current.Exceptions.Arguments.ArgumentError(
            $"FUNCTION BOOLEAN-OF-INTEGER argument-1 {value} is negative (§2023:15.13.3 AR1)");
        return new string('0', (int)length);
    }

    /// <summary>INTEGER-OF-BOOLEAN (ISO §2023:15.45.4 RV1): the unsigned binary value of argument-1's bit
    /// configuration, most-significant bit first, over a temporary boolean item sized to argument-1 (r1a/r1b), for an argument of at
    /// most <see cref="ScaledBooleanPositions"/> positions, whose value the <see cref="Int128"/> carrier always holds. An argument that
    /// may be longer takes <see cref="IntegerOfBooleanExact"/> (<c>IntrinsicCarrierFacts.ValueMayLeaveCarrier</c>).
    /// A zero-length argument (a zero-length hex-boolean literal, §2023:8.3.3.4.3) is value 0,
    /// the natural reading of an empty configuration (no explicit rule).</summary>
    /// <param name="boolean">Argument-1: one '0' or '1' for each boolean position.</param>
    [GeneratedCodeCallable]
    public static Int128 IntegerOfBoolean(string boolean)
    {
        if (!IsBooleanImage(boolean)) return NotOfClassBoolean();
        if (boolean.Length > ScaledBooleanPositions)
            throw new ArgumentException($"a boolean value of {boolean.Length} positions has no Int128 form (IntegerOfBooleanExact)", nameof(boolean));
        Int128 v = 0;
        foreach (char c in boolean) v = (v << 1) | (uint)(c - '0');
        return v;
    }

    /// <summary>The positions of the longest boolean value whose unsigned binary value every <see cref="Int128"/> holds: 2^127 - 1.</summary>
    public const int ScaledBooleanPositions = 127;

    /// <summary>INTEGER-OF-BOOLEAN of any length, under native arithmetic: "the unsigned binary value represented by the same bit
    /// configuration" (§2023:15.45.4 RV1b) whatever its size, since the rule sets no limit on the positions. The value is exact, as
    /// every native integer is (docs/conformance DOC-A.1-123), within the published range |value| &lt; 10^6145 (DOC-A.1-179).</summary>
    /// <param name="boolean">Argument-1: one '0' or '1' for each boolean position.</param>
    [GeneratedCodeCallable]
    public static CobolExact IntegerOfBooleanExact(string boolean) =>
        IsBooleanImage(boolean) ? CobolExact.OfBits(boolean) : CobolExact.From(NotOfClassBoolean(), 0);

    /// <summary>INTEGER-OF-BOOLEAN under a standard arithmetic mode: the exact value contained in the mode's intermediate
    /// (§2023:15.4.1; §2002:15.3.1), so it is rounded once to the intermediate's digits when it has more: 34 under STANDARD-DECIMAL
    /// (§2023:8.8.1.5.2 GR1), 32 under ARITHMETIC IS STANDARD (§2002:8.8.1.3.1.1).</summary>
    /// <param name="ar">The arithmetic in effect.</param>
    /// <param name="boolean">Argument-1: one '0' or '1' for each boolean position.</param>
    [GeneratedCodeCallable]
    public static CobolDec IntegerOfBooleanDec(DecArithmetic ar, string boolean) =>
        ar.Item(IntegerOfBooleanExact(boolean).ToDecRounded(ar.Mode));

    private static bool IsBooleanImage(string boolean) => boolean.AsSpan().IndexOfAnyExcept('0', '1') < 0;

    private static long NotOfClassBoolean() => RunUnit.Current.Exceptions.Arguments.ArgumentError(
        "FUNCTION INTEGER-OF-BOOLEAN argument-1 is not of class boolean (§2023:15.45.3 AR1)");
}
