// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Runtime.Values.Numeric;

/// <summary>
/// The record-image codec for a fixed-point numeric item: the one place a value becomes the bytes it occupies,
/// and back. Every byte boundary goes through it: the whole-group
/// character image, a file record, a SORT/MERGE key window and a Tier-B REDEFINES backing.
/// <para>
/// The bytes are carried in a <see cref="string"/> under the LATIN-1 convention the record framing already uses,
/// chars 0-255 map 1:1 to bytes (<c>RecordFraming</c>), so a binary or packed leaf rides the same image carrier
/// as a DISPLAY leaf and no second whole-group mechanism appears.
/// </para>
/// <para>
/// The representations are implementor-defined (ISO/IEC 1989:2023 §2023:13.18.60.4 GR4 BINARY "a radix of 2 is used",
/// GR11 PACKED-DECIMAL "a radix of 10 … each digit position shall occupy the minimum possible configuration",
/// GR7 DISPLAY) and §2023:4.2.16 obliges us to document ours: <see cref="NumericByteForm"/> carries that
/// documentation and this file is its implementation. Widths come from <see cref="NumProfile.StorageLength"/>,
/// which is what <c>FUNCTION BYTE-LENGTH</c> reports (§2023:15.14.4 RV1): one width, never two answers.
/// </para>
/// <para>
/// Scale is not represented: the image carries the unscaled digits and the decimal point stays implied, exactly
/// as it is in storage (§2023:13.18.40.4: V occupies no position).
/// </para>
/// </summary>
[GeneratedCodeCallable]
public static class NumericImage
{
    /// <summary>Encode a fixed-point value as the bytes it occupies in a record, per the item's
    /// <see cref="NumProfile.ByteForm"/>. The result is exactly the item's image width: its
    /// <see cref="NumProfile.StorageLength"/> for a binary/packed form, its digit run (plus a separate sign
    /// position) for the zoned form.</summary>
    /// <param name="unscaled">The value without its decimal point.</param>
    /// <param name="item">The numeric description of the item.</param>
    [GeneratedCodeCallable]
    public static string FormatImage(Int128 unscaled, in NumProfile item) => item.ByteForm switch
    {
        NumericByteForm.Zoned => ZonedImage.FormatDisplay(unscaled, item),
        NumericByteForm.Binary => FormatBinaryImage(unscaled, item),
        NumericByteForm.Packed or NumericByteForm.PackedNoSign => FormatPackedImage(unscaled, item),
        _ => throw NoByteImage(item),
    };

    /// <summary>The image a subscripted reference to a number held as its image reads: <paramref name="image"/>, or zero's when the reference
    /// selected no occurrence, whose image has no character (<see cref="Text.CobolString.Window(string?, int, int)"/>). A number out of range counts as zero
    /// however it is held (docs/conformance D-FATAL-UNCHECKED), and an occurrence's own image has a position at least.</summary>
    /// <param name="image">The characters of the item's storage, one for each byte.</param>
    /// <param name="item">The numeric description of the item.</param>
    [GeneratedCodeCallable]
    public static string SelectedImage(string image, in NumProfile item) => image.Length != 0 ? image : ZeroImage(item);

    private static string ZeroImage(in NumProfile item) => item.ByteForm switch
    {
        NumericByteForm.Ieee32 => FormatImageSingle(0f, item),
        NumericByteForm.Ieee64 => FormatImageFloat(0d, item),
        _ => FormatImage(Int128.Zero, item),
    };

    /// <summary>The numeric store into an image-carried sign holder. §1985:VI.6.19.4 GR4b.1 and
    /// §2002:14.8.24.3 GR4b.1: "When a signed numeric item is the receiving item, the sign of the sending operand is placed in
    /// the receiving item"; §2014:14.9.24.3 GR6d.2.a and §2023:14.9.25.4 GR6d.2.a: "the sign of the numeric value shall be
    /// represented in the receiving operand", the value before its digits are truncated. The sign is the sender's,
    /// not the stored value's, so a sender whose digits all truncate away leaves a negative zero, which a zoned
    /// image holds in its sign character and a PACKED-DECIMAL one in its sign nibble (D, DOC-A.1-215): this is
    /// <see cref="FormatImage(Int128, in NumProfile)"/>, except that a zero value of such a signed
    /// item takes <paramref name="senderNegative"/>. A non-zero value's sign is its own (the sender's, since
    /// the store never changes a sign). A BINARY image is two's complement, which has one zero (D-EDIT-SIGN-ZERO).</summary>
    /// <param name="unscaled">The value to store, without its decimal point.</param>
    /// <param name="senderNegative">Whether the sending value is negative before its digits are cut.</param>
    /// <param name="item">The numeric description of the item.</param>
    [GeneratedCodeCallable]
    public static string FormatImageSendersSign(Int128 unscaled, bool senderNegative, in NumProfile item) =>
        unscaled != 0 || !senderNegative || !item.Signed ? FormatImage(unscaled, item)
        : item.ByteForm switch
        {
            NumericByteForm.Zoned => ZonedImage.FormatDisplaySigned(Int128.Zero, true, item),
            NumericByteForm.Packed => FormatPackedImage(Int128.Zero, true, item),
            _ => FormatImage(unscaled, item),
        };

    /// <summary>Is a sending value negative? The one sign test of <see cref="FormatImageSendersSign"/>'s
    /// <c>senderNegative</c> over every carrier a sending value is rendered on, so the compiler reads the sender once
    /// and asks its sign before the store truncates it.</summary>
    /// <param name="value">The sending value.</param>
    [GeneratedCodeCallable]
    public static bool IsNegative(long value) => value < 0;

    /// <inheritdoc cref="IsNegative(long)"/>
    [GeneratedCodeCallable]
    public static bool IsNegative(Int128 value) => value < 0;

    /// <inheritdoc cref="IsNegative(long)"/>
    [GeneratedCodeCallable]
    public static bool IsNegative(UInt128 value) => false;

    /// <inheritdoc cref="IsNegative(long)"/>
    [GeneratedCodeCallable]
    public static bool IsNegative(ulong value) => false;

    /// <inheritdoc cref="IsNegative(long)"/>
    [GeneratedCodeCallable]
    public static bool IsNegative(double value) => value < 0;

    /// <inheritdoc cref="IsNegative(long)"/>
    [GeneratedCodeCallable]
    public static bool IsNegative(CobolDec value) => value.Sig < 0;

    /// <inheritdoc cref="IsNegative(long)"/>
    [GeneratedCodeCallable]
    public static bool IsNegative(CobolWide value) => value.Sign < 0;

    /// <inheritdoc cref="IsNegative(long)"/>
    [GeneratedCodeCallable]
    public static bool IsNegative(CobolExact value) => value.Sign < 0 || value.IsNegativeZero;

    /// <summary>Is the content of a floating-point item negative? <see cref="IsNegative(double)"/> for a non-zero value, and a zero's
    /// sign bit, which ISO/IEC 60559 gives it: the sign of the sending operand when that operand is the item itself, or a function that
    /// returns the item's content (MAX, MIN, §2023:15.59.4 RV1). The value of any other function is a value, whose zero is
    /// positive. A NaN has no sign of its own.</summary>
    /// <param name="value">The content of the floating-point item.</param>
    [GeneratedCodeCallable]
    public static bool IsNegativeContent(double value) => value < 0 || (value == 0 && double.IsNegative(value));

    /// <summary>Storage-shape bridge (the <see cref="ZonedImage.FormatDisplay(string, in NumProfile)"/> pattern): a field whose
    /// backing the whole-group analysis already turned into its character image is in image form, pass it
    /// through. Lets the compiler emit one expression whose field storage is decided later.</summary>
    /// <param name="image">The characters of the item's storage, one for each byte.</param>
    /// <param name="item">The numeric description of the item.</param>
    [GeneratedCodeCallable]
    public static string FormatImage(string image, in NumProfile item) => image;

    /// <summary>Store a (possibly spliced) record image back into a numeric field: the write half of an image
    /// view over a numeric item (reference modification, a RENAMES span leaf). The <paramref name="current"/>
    /// dummy selects the conversion for the field's actual storage, the same overload bridge
    /// <see cref="ZonedImage.StoreDisplay(string, in NumProfile, long)"/> is: a native field decodes, an image-stored field
    /// keeps the image.</summary>
    /// <param name="image">The characters of the item's storage, one for each byte.</param>
    /// <param name="item">The numeric description of the item.</param>
    /// <param name="current">Not used: its type names the carrier of the field.</param>
    [GeneratedCodeCallable]
    public static long StoreImage(string image, in NumProfile item, long current) => (long)ParseImage(image, item);

    /// <inheritdoc cref="StoreImage(string, in NumProfile, long)"/>
    [GeneratedCodeCallable]
    public static Int128 StoreImage(string image, in NumProfile item, Int128 current) => ParseImage(image, item);

    /// <inheritdoc cref="StoreImage(string, in NumProfile, long)"/>
    [GeneratedCodeCallable]
    public static string StoreImage(string image, in NumProfile item, string current) => image;

    /// <summary>The unsigned carrier lanes: a <c>ulong</c>/<c>UInt128</c>-carried
    /// BinaryCapacity item (an unsigned <c>PIC 9(10..)</c> COMP-5 / BINARY-DOUBLE) writes its container value
    /// as the unsigned big-endian magnitude bytes at <see cref="NumProfile.StorageLength"/>.
    /// The overloads are needed for the group codec's emitted <c>FormatImage(field, …)</c> to compile for
    /// such a leaf (UInt128→Int128 is an explicit conversion).
    /// <para>The unsigned value must not enter the signed lane.
    /// <see cref="FormatBinaryImage"/> applies §2023:14.9.25.4 GR6d.2.b ("when an unsigned numeric item is the
    /// receiving item, the ABSOLUTE VALUE of the sending value is used"), and that rule is about a negative
    /// value, while a 16-byte container value ≥ 2^127 reinterprets to a negative <c>Int128</c> that is not a
    /// negative value at all. The rule would negate the bit pattern: an item holding 2^128−1 would encode as
    /// <c>00…01</c>. The 8-byte reinterpretation is safe (every <c>ulong</c> is a non-negative <c>Int128</c>), but
    /// that lane routes through the same unsigned path.</para></summary>
    /// <param name="unscaled">The value without its decimal point.</param>
    /// <param name="item">The numeric description of the item.</param>
    [GeneratedCodeCallable]
    public static string FormatImage(ulong unscaled, in NumProfile item) =>
        FormatImage((UInt128)unscaled, item);

    /// <inheritdoc cref="FormatImage(ulong, in NumProfile)"/>
    [GeneratedCodeCallable]
    public static string FormatImage(UInt128 unscaled, in NumProfile item) =>
        item.ByteForm is NumericByteForm.Binary
            ? BinaryBytes(Mask(unscaled, Width(item)), Width(item))
            : FormatImage(unchecked((Int128)unscaled), item);

    /// <inheritdoc cref="FormatImage(ulong, in NumProfile)"/>
    [GeneratedCodeCallable]
    public static ulong StoreImage(string image, in NumProfile item, ulong current) =>
        unchecked((ulong)ParseImage(image, item));

    /// <summary>The unsigned read of <see cref="ParseImage"/>: a
    /// UInt128-carried BinaryCapacity item read through a byte-form window decodes to its unsigned container
    /// value. The signed lane's Int128 result reinterprets bit-identically, as in the unsigned StoreImage
    /// lanes (the two's-complement bytes of the reinterpreted value are the unsigned magnitude bytes).
    /// Reading such a window signed would give a wrong answer for values above Int128.MaxValue's
    /// bit pattern. A ulong-carried item needs no twin: the signed lane already returns its full width as a
    /// non-negative Int128.</summary>
    /// <param name="image">The characters of the item's storage, one for each byte.</param>
    /// <param name="item">The numeric description of the item.</param>
    [GeneratedCodeCallable]
    public static UInt128 ParseImageU128(string image, in NumProfile item) =>
        unchecked((UInt128)ParseImage(image, item));

    /// <inheritdoc cref="FormatImage(ulong, in NumProfile)"/>
    [GeneratedCodeCallable]
    public static UInt128 StoreImage(string image, in NumProfile item, UInt128 current) =>
        unchecked((UInt128)ParseImage(image, item));

    /// <summary>The float carrier lanes: a <c>float</c>/<c>double</c>-carried item's
    /// image is its IEEE 754 interchange encoding, 4 bytes for <see cref="NumericByteForm.Ieee32"/> / 8 for
    /// <see cref="NumericByteForm.Ieee64"/>, bit reinterpretation, never a numeric conversion, packed one
    /// byte per char exactly like the binary lane. The byte order follows the profile's effective FLOAT-BINARY
    /// endianness (<see cref="NumProfile.FloatLittleEndian"/>, §2023:13.18.60.4 GR19 + §2023:11.9.8; big-endian is the
    /// documented default and the only order the non-standard float usages take). A double value entering an
    /// Ieee32 profile narrows to binary32 first (the item's own precision).
    /// Distinctly named (not FormatImage overloads): an integer argument converts implicitly to both Int128
    /// and float, so overloading would make every integer call site ambiguous (CS0121).</summary>
    /// <param name="value">The content of the floating-point item.</param>
    /// <param name="item">The numeric description of the item.</param>
    [GeneratedCodeCallable]
    public static string FormatImageFloat(double value, in NumProfile item) =>
        item.ByteForm is NumericByteForm.Ieee32
            ? FormatIeeeBits(BitConverter.SingleToUInt32Bits((float)value), 4, item.FloatLittleEndian)
            : FormatIeeeBits(BitConverter.DoubleToUInt64Bits(value), 8, item.FloatLittleEndian);

    /// <summary>The BINARY32 carrier's own encode lane: a <c>float</c> in, its binary32 bits
    /// out, with no binary64 anywhere between. <see cref="FormatImageFloat(double, in NumProfile)"/> cannot be that
    /// lane for a <c>float</c> value: the argument widens to <c>double</c> at the call, and an ISO/IEC 60559 format
    /// conversion quiets a signaling NaN (x64 <c>cvtss2sd</c> sets the quiet bit). Through it, SET CONTENT …
    /// FLOAT-NOT-A-NUMBER-SIGNALING into a windowed FLOAT-BINARY-32 would store <c>0x7FC00001</c> (a quiet NaN) where
    /// ISO §2023:14.9.39.4 GR35 requires "a canonical representation of a signaling NaN", and a same-usage MOVE or a
    /// group image round trip would quiet one that §2023:14.9.25.4 GR6c says "is transferred to the receiving data
    /// item without change". The emitter picks this lane from the item (the float image's
    /// <c>single</c> argument), never from the value's C# type. Distinctly named for its twin's CS0121 reason.</summary>
    /// <param name="value">The content of the floating-point item.</param>
    /// <param name="item">The numeric description of the item.</param>
    [GeneratedCodeCallable]
    public static string FormatImageSingle(float value, in NumProfile item) =>
        item.ByteForm is NumericByteForm.Ieee32
            ? FormatIeeeBits(BitConverter.SingleToUInt32Bits(value), 4, item.FloatLittleEndian)
            : FormatImageFloat(value, item);

    /// <summary>The binary32 carrier's own decode lane, the twin of <see cref="FormatImageSingle"/>: the image's
    /// binary32 bits reinterpreted as a <c>float</c>, never through <see cref="ParseImageFloat"/>'s <c>double</c>,
    /// whose Ieee32 arm widens and so quiets a signaling NaN. <see cref="ParseImageFloat"/> is
    /// the arithmetic read, where the widening is the operation.</summary>
    /// <param name="image">The characters of the item's storage, one for each byte.</param>
    /// <param name="item">The numeric description of the item.</param>
    [GeneratedCodeCallable]
    public static float ParseImageSingle(string image, in NumProfile item) =>
        item.ByteForm is NumericByteForm.Ieee32
            ? BitConverter.UInt32BitsToSingle((uint)ImageFloatBits(image, item))
            : (float)ParseImageFloat(image, item);

    /// <inheritdoc cref="FormatImageFloat(double, in NumProfile)"/>
    [GeneratedCodeCallable]
    public static double ParseImageFloat(string image, in NumProfile item)
    {
        ulong bits = ImageFloatBits(image, item);
        return item.ByteForm is NumericByteForm.Ieee32
            ? BitConverter.UInt32BitsToSingle((uint)bits) : BitConverter.UInt64BitsToDouble(bits);
    }

    /// <summary>The raw interchange-format bits of a float carrier's image (binary32 in the low 32 bits for
    /// <see cref="NumericByteForm.Ieee32"/>): the decode <see cref="ParseImageFloat"/> performs, stopped before
    /// any numeric conversion. It exists because a binary32 → binary64 widening quiets a signaling NaN, so a
    /// question about which NaN an image holds (ISO §2023:8.8.4.4.4 GR3 j)/k)) must be asked of these
    /// bits and never of the decoded <c>double</c>.</summary>
    /// <param name="image">The characters of the item's storage, one for each byte.</param>
    /// <param name="item">The numeric description of the item.</param>
    public static ulong ImageFloatBits(string image, in NumProfile item)
    {
        int n = item.ByteForm is NumericByteForm.Ieee32 ? 4 : 8;
        ulong bits = 0;
        int take = image is null ? 0 : Math.Min(n, image.Length);
        // HIGH-ORDER-RIGHT (§2023:13.18.60.4 GR19b): the last byte is the most significant, walk reversed.
        if (item.FloatLittleEndian)
            for (int i = take - 1; i >= 0; i--) bits = (bits << 8) | StorageByte.ImageByte(image![i]);
        else
            for (int i = 0; i < take; i++) bits = (bits << 8) | StorageByte.ImageByte(image![i]);
        return bits;
    }

    /// <inheritdoc cref="FormatImageFloat(double, in NumProfile)"/>
    [GeneratedCodeCallable]
    public static float StoreImage(string image, in NumProfile item, float current) =>
        ParseImageSingle(image, item);

    /// <inheritdoc cref="FormatImageFloat(double, in NumProfile)"/>
    [GeneratedCodeCallable]
    public static double StoreImage(string image, in NumProfile item, double current) =>
        ParseImageFloat(image, item);

    private static string FormatIeeeBits(ulong bits, int n, bool littleEndian)
    {
        var chars = new char[n];
        for (int i = 0; i < n; i++)
            chars[i] = StorageByte.ToChar((byte)(bits >> (8 * (littleEndian ? i : n - 1 - i))));
        return new string(chars);
    }

    /// <summary>Decode an item's record-image bytes back to its unscaled value: the inverse of
    /// <see cref="FormatImage(Int128, in NumProfile)"/>.</summary>
    /// <param name="image">The characters of the item's storage, one for each byte.</param>
    /// <param name="item">The numeric description of the item.</param>
    [GeneratedCodeCallable]
    public static Int128 ParseImage(string image, in NumProfile item) => item.ByteForm switch
    {
        NumericByteForm.Zoned => ZonedImage.ParseDisplay(image, item),
        NumericByteForm.Binary => ParseBinaryImage(image, item),
        NumericByteForm.Packed or NumericByteForm.PackedNoSign => ParsePackedImage(image, item),
        _ => throw NoByteImage(item),
    };

    // ── §2023:14.6.13.2 GR2: the checked sending read of a FIXED-POINT numeric item ─────────────────────────────
    //
    // §2023:14.6.13.2 states sibling conditions over the content of a sending operand that is not valid:
    //   rule 1  a boolean sending item that would evaluate false in a boolean class condition  → EC-DATA-INCOMPATIBLE
    //   rule 2  a numeric sending item that is not standard floating-point and would evaluate  → EC-DATA-INCOMPATIBLE
    //           false in a numeric class condition
    //   rule 3  a standard floating-point sending operand that is ±Inf / NaN                   → EC-DATA-NOT-FINITE
    //   rule 4  the numeric-edited sender of a de-editing MOVE holding a non-editing result    → EC-DATA-INCOMPATIBLE
    // Rule 3 is raised by CobolFloat.Sending at the float sending reads and rule 4 by the de-edit
    // (FloatEdit.DeEditFloat / CobolEdit.DeEdit). Rule 2, which covers every arithmetic statement's operands, is
    // raised here: `ADD 1 TO N` over a DISPLAY window holding "AB1" raises under
    // `>>TURN EC-DATA-INCOMPATIBLE CHECKING ON`.
    //
    // Where it can fire. Only a numeric leaf whose storage is a character window (a Tier-B REDEFINES view, or a
    // whole-group-aliased StoreAsImage leaf) can hold content that fails its own class condition: the typed-native
    // model stores every other numeric leaf in a native carrier that can only hold digits, which is exactly why
    // ConditionRenderer folds `IS NUMERIC` on such a leaf to the compile-time constant `true` (§2023:8.8.4.4.4 GR3n.1).
    // So the check rides the windowed decode, which is already the slow path, and a native-carrier read pays
    // nothing, not even a branch.

    /// <summary>The checked read of a FIXED-POINT numeric sending operand stored as its character image
    /// (ISO §2023:14.6.13.2 GR2): return the decoded value, but when EC-DATA-INCOMPATIBLE checking is enabled and
    /// the content "would evaluate to false in a numeric class condition", <see cref="IsNumericImage"/>, the one
    /// §2023:8.8.4.4.4 GR3 n)1 predicate, raise the fatal EC-DATA-INCOMPATIBLE (via
    /// <see cref="CheckedCondition.DataIncompatible"/>). The twin of <see cref="CobolFloat.Sending(double)"/>,
    /// emitted at the same two sending-read chokepoints (the numeric-value read and the string-image read).
    /// <para>Rule 2's exemption list is exactly two entries ("a sending item is referenced in a class condition"
    /// and "a sending item is processed in a VALIDATE statement") where rule 3's is four (it adds a sign
    /// condition and a same-usage MOVE). The two lists are carried by the compiler's <c>SendingRef</c> and
    /// realized as a raw <see cref="ParseImage"/> at the exempt sites, so this wrap never appears there.</para>
    /// <para>With checking off the flag test short-circuits before the O(digits) scan and the caller's tolerant
    /// value stands, which is conformant because the standard
    /// makes the result of the reference undefined in exactly this case.</para></summary>
    /// <param name="image">The characters of the item's storage, one for each byte.</param>
    /// <param name="item">The numeric description of the item.</param>
    [GeneratedCodeCallable]
    public static Int128 ParseImageSending(string image, in NumProfile item)
    {
        if (RunUnit.Current.Exceptions.IsChecked(CheckedCondition.DataIncompatible) && !IsNumericImage(image, item))
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.DataIncompatible, Rule2Detail);
        return ParseImage(image, item);
    }

    /// <summary>The checked read of a GO TO … DEPENDING selector stored as its character image. Under checking it is <see cref="ParseImageSending"/>. With checking off,
    /// §2023:14.9.17.4 GR2 states the outcome that §2023:14.6.13.2 GR2 leaves undefined elsewhere: "If the content of identifier-1 is not numeric … no transfer occurs and
    /// control passes to the next statement". Such content therefore reads as zero, which selects no procedure-name, and never as the digits it happens to hold ("1A" is not 1).</summary>
    /// <param name="image">The characters of the item's storage, one for each byte.</param>
    /// <param name="item">The numeric description of the item.</param>
    [GeneratedCodeCallable]
    public static Int128 ParseImageSelector(string image, in NumProfile item) =>
        RunUnit.Current.Exceptions.IsChecked(CheckedCondition.DataIncompatible) || IsNumericImage(image, item) ? ParseImageSending(image, item) : 0;

    /// <summary>The one wording for rule 2's condition detail, both checked reads report the same thing, and
    /// two copies of it would be two things to keep in step for no reason.</summary>
    private const string Rule2Detail =
        "the content of a numeric sending item is not valid for its data description "
        + "(ISO §2023:14.6.13.2 GR2 — it would evaluate to false in a numeric class condition)";

    /// <inheritdoc cref="ParseImageSending(string, in NumProfile)"/>
    [GeneratedCodeCallable]
    public static UInt128 ParseImageU128Sending(string image, in NumProfile item) =>
        unchecked((UInt128)ParseImageSending(image, item));

    /// <summary>The rule-2 checked sending read on the STRING channel, a zoned window whose stored image is its
    /// text, so it is handed on verbatim rather than decoded (a decode-and-
    /// reformat round trip would silently turn the incompatible content into zeros, which is the very content
    /// this condition exists to report). §2023:14.6.13.2 GR2 speaks of the content being "referenced during the
    /// execution of a statement" with no numeric-context qualification, so <c>DISPLAY N</c> and
    /// <c>MOVE N TO alphanumeric-item</c> reference it exactly as <c>ADD 1 TO N</c> does, the same two
    /// exemptions, the same raise, the same verbatim value once it has been reported.</summary>
    /// <param name="image">The characters of the item's storage, one for each byte.</param>
    /// <param name="item">The numeric description of the item.</param>
    [GeneratedCodeCallable]
    public static string SendingImage(string image, in NumProfile item)
    {
        if (RunUnit.Current.Exceptions.IsChecked(CheckedCondition.DataIncompatible) && !IsNumericImage(image, item))
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.DataIncompatible, Rule2Detail);
        return image;
    }

    /// <summary>The magnitude digits of a signed zoned numeric image that is the de-signed source of an alphanumeric MOVE or compare (ISO §2023:14.9.25.4
    /// GR6a: "the operational sign is not moved"). A valid image is decoded and re-emitted (an over-punched digit becomes its plain digit); content
    /// that is not a valid representation (a numeric item still holding the spaces it was initialized with, such as an unused DEBUG-SUB-n) is
    /// copied as it stands, its separate sign character dropped, because the standard leaves the content of such a sender undefined and
    /// GnuCOBOL's display-to-alphanumeric MOVE copies the characters; decoding it would fabricate the digits <c>0000</c> for spaces.</summary>
    /// <param name="image">The characters of the item's storage, one for each byte.</param>
    /// <param name="item">The numeric description of the item.</param>
    /// <param name="digits">The number of digit positions of the item.</param>
    [GeneratedCodeCallable]
    public static string DeSignImage(string image, in NumProfile item, int digits)
    {
        if (IsNumericImage(image, item)) return ZonedImage.FormatUnsignedDisplay(ParseImage(image, item), digits);
        var layout = new ZonedLayout(item.SignKind);   // only a separate sign character is dropped as it stands
        return layout.AlwaysSeparate && image.Length > 0 ? image.Remove(layout.SignIndex(image.Length), 1) : image;
    }

    /// <summary><see cref="DeSignImage"/> as the checked sending read of §2023:14.6.13.2 GR2 (the twin of <see cref="SendingImage"/>): invalid content
    /// raises EC-DATA-INCOMPATIBLE under checking, and the verbatim digits stand once it has been reported.</summary>
    /// <param name="image">The characters of the item's storage, one for each byte.</param>
    /// <param name="item">The numeric description of the item.</param>
    /// <param name="digits">The number of digit positions of the item.</param>
    [GeneratedCodeCallable]
    public static string DeSignImageSending(string image, in NumProfile item, int digits)
    {
        if (RunUnit.Current.Exceptions.IsChecked(CheckedCondition.DataIncompatible) && !IsNumericImage(image, item))
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.DataIncompatible, Rule2Detail);
        return DeSignImage(image, item, digits);
    }

    /// <summary>
    /// The one numeric class condition over a numeric item's stored image (ISO §2023:8.8.4.4.4 GR3n.1): "the content
    /// of a data item … consists entirely of a valid representation for the usage". Two callers need this exact
    /// question and writing it twice would guarantee drift: the class condition itself (<c>IF W IS NUMERIC</c> over
    /// a REDEFINES window) and §2023:14.6.13.2 GR2's checked sending read above, whose test the standard defines BY
    /// REFERENCE to the class condition ("would evaluate to false in a numeric class condition"). One rule, one
    /// place.
    /// <para><b>Keyed on the byte form, because that is what "a valid representation for the usage" means</b>
    /// (§2023:13.18.60.4 GR7/GR11/GR12 leave each representation to the implementor and <see cref="NumericByteForm"/>
    /// is Wise Owl COBOL's documentation of ours):</para>
    /// <list type="bullet">
    /// <item>zoned, GR3 n)1.a exactly: "the presence or absence of an operational sign … is in agreement with
    /// the data description … and … the content, except for the operational sign, consists entirely of the
    /// characters 0, 1, 2, …, 9". Delegated to the same <see cref="CobolClass.IsNumericZoned"/> /
    /// <see cref="CobolClass.IsNumeric"/> the class condition already emitted for this case.</item>
    /// <item>PACKED / PACKED-DECIMAL WITH NO SIGN, GR3 n)1.c: every digit nibble is 0-9, and for the signed form
    /// the trailing nibble is a SIGN nibble (0xA-0xF), never a digit. A window shorter than the pinned width is
    /// not a representation of the item at all.</item>
    /// <item>BINARY: GR3 n)1.c's second half. Every two's-complement byte pattern is a valid representation, so
    /// the only test left is the range one: "if a PICTURE clause is specified, the numeric value is within the
    /// range of values implied by the PICTURE clause". That range is the item's own capacity discipline
    /// (<see cref="NumProfile.Truncation"/>), asked through <see cref="FixedPointStore.Fits"/>, the same test every store's checked
    /// commit asks: 10^Digits for <see cref="NumericTruncation.DigitCount"/>/<see cref="NumericTruncation.PackedDecimal"/>,
    /// and for <see cref="NumericTruncation.BinaryCapacity"/> the container range, a COMP-5 / BINARY-* item's
    /// value range is its storage, so testing it against a picture would condemn values the item legitimately
    /// holds.</item>
    /// <item>Standard floating-point, not this predicate's question. GR3 n)1.b is finiteness and §2023:14.6.13.2
    /// rule 3 owns it as EC-DATA-NOT-FINITE (<see cref="CobolFloat.Sending(double)"/>); answering <c>true</c>
    /// here keeps the fixed-point raise off a float operand rather than double-reporting it.</item>
    /// </list>
    /// </summary>
    /// <param name="image">The characters of the item's storage, one for each byte.</param>
    /// <param name="item">The numeric description of the item.</param>
    [GeneratedCodeCallable]
    public static bool IsNumericImage(string? image, in NumProfile item) => item.ByteForm switch
    {
        NumericByteForm.Zoned => IsNumericZonedImage(image, item),
        NumericByteForm.Packed or NumericByteForm.PackedNoSign => IsNumericPackedImage(image, item),
        NumericByteForm.Binary => image is not null && image.Length >= Width(item)
                                  && FixedPointStore.Fits(ParseBinaryImage(image, item), item),
        // Ieee32/Ieee64 (rule 3's subject) and None (a construction bug the codec's own guard catches) are not
        // this rule's question, never claim incompatibility we have not tested for.
        _ => true,
    };

    /// <summary>§2023:8.8.4.4.4 GR3n.1a over a zoned image: the class condition's own predicates, picked by the
    /// item's <see cref="NumProfile.SignKind"/> so the "in agreement with the data description" half is the
    /// item's declared sign presentation and not a guess. <see cref="NumericSign.BinaryMinus"/> on a zoned item
    /// is the leading-<c>-</c>-only form <see cref="ZonedImage.ParseDisplay"/> decodes, so it is tested as written: an
    /// optional leading minus over an otherwise all-digit run.</summary>
    private static bool IsNumericZonedImage(string? image, in NumProfile item)
    {
        if (!item.Signed) return CobolClass.IsNumeric(image);
        if (item.SignKind is NumericSign.BinaryMinus)
            return !string.IsNullOrEmpty(image) && CobolClass.IsNumeric(image[0] == '-' ? image[1..] : image);
        // The position and kind of the sign are the layout's; an over-punch's valid-sign set is the item's own
        // §2023:13.18.52.4 GR5b convention, never a fixed one.
        var layout = new ZonedLayout(item.SignKind);
        return CobolClass.IsNumericZoned(image, layout.AlwaysSeparate ? 2 : 1, layout.Leading, item.SignEncoding);
    }

    /// <summary>§2023:8.8.4.4.4 GR3n.1c over a PACKED image: every digit nibble is 0-9, the trailing nibble of the form that
    /// reserves one is C, D or F (the valid representations of a sign, DOC-A.1-86 and DOC-A.1-215; decoding still reads every
    /// nibble, B and D as negative, so another system's file reads), and the decoded value is within the picture's range. The nibble layout is <see cref="ParsePackedImage"/>'s, read the same
    /// way in both directions.</summary>
    private static bool IsNumericPackedImage(string? image, in NumProfile item)
    {
        int n = Width(item);
        if (image is null || image.Length < n) return false;
        bool hasSignNibble = item.ByteForm is NumericByteForm.Packed;
        int digitNibbles = 2 * n - (hasSignNibble ? 1 : 0);
        for (int i = 0; i < digitNibbles; i++)
            if (((i % 2 == 0 ? StorageByte.ToByte(image[i / 2]) >> 4 : StorageByte.ToByte(image[i / 2])) & 0x0F) > 9) return false;
        // The storage-byte law's byte of each position (the one ParsePackedImage decodes) so the class test and the
        // value agree on a position holding a character with no byte image.
        if (hasSignNibble && (StorageByte.ToByte(image[n - 1]) & 0x0F) is not (0x0C or 0x0D or 0x0F)) return false;
        return InPackedPictureRange(ParsePackedImage(image, item), item);
    }

    /// <summary>GR3 n)1.c's range half over a packed image: "the numeric value is within the range of values implied by the PICTURE clause". The
    /// magnitude is the item's capacity discipline (<see cref="FixedPointStore.Fits"/>). A PICTURE with no S implies no negative value (§2023:13.18.40.4 GR14d: the
    /// symbol 'S' "indicates the presence ... of an operational sign"), and the packed form is the one representation in which an unsigned item can
    /// still carry a negative sign (its sign half-byte, D before a nonzero value), so it is out of range there. A binary image has no sign of its own:
    /// an unsigned one decodes as its magnitude. A store keeps the magnitude in an unsigned receiver (§2023:14.9.25.4 GR6d.2.b), which is why
    /// <see cref="FixedPointStore.Fits"/> itself asks only the magnitude.</summary>
    private static bool InPackedPictureRange(Int128 value, in NumProfile item) => FixedPointStore.Fits(value, item) && (item.Signed || value >= 0);

    /// <summary>An item with no byte representation (<see cref="NumericByteForm.None"/>, which no numeric usage with a
    /// profile takes; the guard for an unstated future usage) reached a byte boundary. That is a
    /// compiler invariant break, never a COBOL runtime condition: the binder's <c>IsImageCapable</c> gate is
    /// supposed to make it unreachable. Fail loud rather than invent bytes: inventing them is exactly the class
    /// of defect this codec exists to prevent.</summary>
    private static InvalidOperationException NoByteImage(in NumProfile item) =>
        new($"no byte representation for a numeric item with ByteForm={item.ByteForm} "
            + $"(Digits={item.Digits}, StorageLength={item.StorageLength}) — it must never reach a record image");

    // ── BINARY (radix 2, §2023:13.18.60.4 GR4/GR6/GR12) ────────────────────────────────────────────────────────────
    // Two's complement, most significant byte first, in exactly StorageLength bytes. Big-endian is the choice
    // GR4 asks the implementor to make and is what IBM, Micro Focus and GnuCOBOL all write for USAGE BINARY, so
    // a data file interchanges. An UNSIGNED item holds the magnitude (§2023:14.9.25.4 GR6d.2.b, "the absolute value").

    private static string FormatBinaryImage(Int128 unscaled, in NumProfile item)
    {
        int n = Width(item);
        // §2023:14.9.25.4 GR6d.2.b: an unsigned receiving item takes the absolute value of the sending value. This is a
        // value-domain rule, and the content of an unsigned 16-byte container has no negative Int128 value: the store returns its
        // bits (FixedPointStore.StoreU, ParseImage), which are encoded as they are.
        if (!item.Signed && unscaled < 0 && !item.ImageExceedsInt128) unscaled = -unscaled;
        return BinaryBytes(Mask(unchecked((UInt128)unscaled), n), n);
    }

    /// <summary>The radix-2 rendering itself: <paramref name="raw"/>'s low <paramref name="n"/> bytes, most
    /// significant first, one byte per char, written straight into the image string. The one place
    /// binary bytes are laid out: the signed lane reaches it after §2023:14.9.25.4 GR6d.2.b normalization, the unsigned
    /// carrier lanes directly.</summary>
    private static string BinaryBytes(UInt128 raw, int n) => n <= sizeof(ulong)
        ? string.Create(n, (ulong)raw, static (image, r) =>
        {
            for (int i = image.Length - 1; i >= 0; i--, r >>= 8) image[i] = StorageByte.ToChar((byte)r);
        })
        : string.Create(n, raw, static (image, r) =>
        {
            for (int i = image.Length - 1; i >= 0; i--, r >>= 8) image[i] = StorageByte.ToChar((byte)r);
        });

    private static Int128 ParseBinaryImage(string image, in NumProfile item)
    {
        int n = Width(item);
        if (n <= sizeof(ulong) && image is not null && image.Length >= n)
        {
            ulong word = 0;
            for (int i = 0; i < n; i++) word = (word << 8) | StorageByte.ImageByte(image[i]);
            int unused = 64 - 8 * n;
            return item.Signed ? (long)(word << unused) >> unused : word;   // signed: the top bit of the pinned width is the sign
        }
        UInt128 raw = 0;
        // A window shorter than the pinned width can only arrive from incompatible data (a short record's pad,
        // §2023:14.6.13.2 leaves it undefined): the bytes present are read as the low-order bytes, deterministically.
        int take = image is null ? 0 : Math.Min(n, image.Length);
        for (int i = 0; i < take; i++) raw = (raw << 8) | StorageByte.ImageByte(image![i]);
        // Unchecked: a 16-byte unsigned container value ≥ 2^127 has no Int128 image, and the reinterpretation is
        // exactly what ParseImageU128 converts back, an overflow throw here would be a wrong stage, not a
        // diagnosis (the value is legal; DOC-A.1-208 gives the item its full container range).
        if (!item.Signed) return unchecked((Int128)raw);
        // Sign-extend from the pinned width: a set top bit is a negative two's-complement value.
        if (n >= 16) return unchecked((Int128)raw);
        UInt128 span = UInt128.One << (8 * n);
        return raw >= (span >> 1) ? (Int128)raw - (Int128)span : (Int128)raw;
    }

    private static UInt128 Mask(UInt128 v, int bytes) =>
        bytes >= 16 ? v : v & ((UInt128.One << (8 * bytes)) - 1);

    // ── PACKED-DECIMAL (radix 10 BCD, §2023:13.18.60.4 GR11) ───────────────────────────────────────────────────────
    // Two digits per byte, most significant first, zero-padded on the left. NumericByteForm.Packed reserves
    // the low nibble of the last byte for the sign: 0xC positive, 0xD negative, 0xF for an item with no
    // operational sign (the IBM / Micro Focus / GnuCOBOL convention); NumericByteForm.PackedNoSign is the 2023
    // WITH NO SIGN form, which "reserves no storage for representing any sign value" (GR11), so every nibble is a
    // digit. The two forms can occupy the same number of bytes at an odd digit count (3 digits is 2 bytes either
    // way) which is why the form, never the width, decides whether a sign nibble is present.

    private const byte SignPositive = 0x0C;
    private const byte SignNegative = 0x0D;
    private const byte SignUnsigned = 0x0F;

    private static string FormatPackedImage(Int128 unscaled, in NumProfile item) => FormatPackedImage(unscaled, unscaled < 0, item);

    /// <summary>The packed image of a value whose sign the caller states: a zero can be negative (<see cref="FormatImageSendersSign"/>).</summary>
    private static string FormatPackedImage(Int128 unscaled, bool negativeValue, in NumProfile item)
    {
        int n = Width(item);
        bool hasSignNibble = item.ByteForm is NumericByteForm.Packed;
        bool negative = item.Signed && negativeValue;
        Int128 mag = unscaled < 0 ? -unscaled : unscaled;
        if (item.Digits > 0 && mag >= CobolNum.Pow10Wide(item.Digits)) mag %= CobolNum.Pow10Wide(item.Digits);   // the picture's digit capacity, as the zoned form does
        int sign = !hasSignNibble ? -1 : item.Signed ? (negative ? SignNegative : SignPositive) : SignUnsigned;

        // 64-bit arithmetic is the processor's own, and 128-bit arithmetic a call for each digit.
        if (mag <= ulong.MaxValue)
            return string.Create(n, (Magnitude: (ulong)mag, Sign: sign), static (image, p) =>
            {
                ulong m = p.Magnitude;
                int i = image.Length - 1;
                if (p.Sign >= 0)
                {
                    (m, ulong high) = Math.DivRem(m, 10);
                    image[i--] = StorageByte.ToChar((byte)((high << 4) | (uint)p.Sign));
                }
                for (; i >= 0; i--)
                {
                    (m, ulong pair) = Math.DivRem(m, 100);
                    image[i] = StorageByte.ToChar((byte)(pair + 6 * (pair / 10)));   // the tens digit in the high nibble: 16 * tens + ones
                }
            });

        // Written straight into the image string, least significant nibble first: the last byte's
        // low nibble is the sign when the form reserves one, and every other nibble takes the magnitude's next digit,
        // so the digits fill the 2n - (sign ? 1 : 0) digit nibbles from the right and a leading pad nibble is zero.
        return string.Create(n, (Magnitude: mag, Sign: sign), static (image, p) =>
        {
            Int128 m = p.Magnitude;
            for (int i = image.Length - 1; i >= 0; i--)
            {
                int low = i == image.Length - 1 && p.Sign >= 0 ? p.Sign : NextDigit(ref m);
                int high = NextDigit(ref m);
                image[i] = StorageByte.ToChar((byte)((high << 4) | low));
            }
        });
    }

    /// <summary>The magnitude's least significant decimal digit, removed from it.</summary>
    private static int NextDigit(ref Int128 magnitude)
    {
        int d = (int)(magnitude % 10);
        magnitude /= 10;
        return d;
    }

    private static Int128 ParsePackedImage(string image, in NumProfile item)
    {
        int n = Width(item);
        bool hasSignNibble = item.ByteForm is NumericByteForm.Packed;
        int take = image is null ? 0 : Math.Min(n, image.Length);
        int digitNibbles = 2 * take - (hasSignNibble ? 1 : 0);

        // The first 18 digits accumulate in 64 bits, which hold them all; only a longer item goes on in 128.
        ulong leading = 0;
        int narrow = Math.Min(digitNibbles, 18);
        for (int i = 0; i < narrow; i++)
            if (Nibble(image!, i) is <= 9 and var nib) leading = leading * 10 + (ulong)nib;
        Int128 mag = leading;
        for (int i = narrow; i < digitNibbles; i++)
            if (Nibble(image!, i) is <= 9 and var nib) mag = mag * 10 + nib;
        if (!hasSignNibble || take == 0) return mag;
        return PackedSignIsNegative(image![take - 1]) ? -mag : mag;
    }

    /// <summary>The <paramref name="i"/>-th half byte of a packed image, most significant first. A non-decimal one is incompatible data
    /// (§2023:14.6.13.2, undefined), which contributes no digit, exactly as the zoned decoder ignores a non-digit character, so the
    /// decode stays deterministic.</summary>
    private static int Nibble(string image, int i)
    {
        int pair = StorageByte.ImageByte(image[i / 2]);
        return i % 2 == 0 ? pair >> 4 : pair & 0x0F;
    }

    /// <summary>The sign of a PACKED-DECIMAL image from its last byte, the IBM sign-nibble reading every packed producer agrees on: 0xB and
    /// 0xD are negative, everything else (0xA, 0xC, 0xE, 0xF, and a digit written by a careless producer) is positive.</summary>
    internal static bool PackedSignIsNegative(char last) => (StorageByte.ImageByte(last) & 0x0F) is 0x0B or 0x0D;

    /// <summary>The pinned byte width a binary/packed form lays out. Zero would mean the profile claims a byte
    /// form without a width: a construction bug (<c>NumericByteFormDriftTests</c> pins the pairing), so it
    /// fails loud here rather than silently producing an empty image.</summary>
    private static int Width(in NumProfile item) =>
        item.StorageLength > 0 ? item.StorageLength : throw NoByteImage(item);
}
