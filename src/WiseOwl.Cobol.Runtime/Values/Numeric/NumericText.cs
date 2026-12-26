// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// The text of a numeric value that no data item describes: the literal form of a function's returned value or of a value a
/// diagnostic names, the digits such a value sends to a group, and the value an alphanumeric sending operand's characters have
/// (ISO §2023:14.9.25.4 GR6 d).
/// </summary>
[GeneratedCodeCallable]
public static class NumericText
{
    /// <summary>
    /// ⛔ THE TEXT IMAGE OF AN INTRINSIC FUNCTION'S RETURNED VALUE (DA2). A function's value lives in a
    /// "temporary elementary data item" (ISO §2023:15.4) whose characteristics, under native arithmetic, are
    /// explicitly <b>defined by the implementor</b> (§2023:15.4.1); §2023:14.9.11.4 GR1 likewise makes any conversion
    /// between a DISPLAY operand and the device implementor-defined. WiseOwl COBOL's determination — documented as
    /// an Annex A.1 item — is the <b>literal form of the value</b>: the significant digits with no leading-zero
    /// padding, a leading <c>-</c> when negative, and a decimal point followed by exactly
    /// <paramref name="scale"/> fraction digits when the value is scaled.
    /// <para>
    /// ⛔ WHY THIS RULE AND NOT A FIXED FIELD WIDTH: an intrinsic whose arguments are all literals is FOLDED at
    /// compile time to a numeric literal, and a numeric literal renders as its own text (<c>DISPLAY 42</c> →
    /// <c>42</c>). If a computed result rendered in a padded fixed width instead, then
    /// <c>DISPLAY FUNCTION LENGTH(X)</c> and <c>DISPLAY FUNCTION ORD(C)</c> would print in different formats for
    /// no reason a COBOL programmer can see — the optimization would have become OBSERVABLE. One rule, so the
    /// fold cannot be detected.
    /// </para>
    /// </summary>
    /// <param name="deSign">⛔ §2023:14.9.25.4 GR6a — "If the sending operand is described as being signed numeric, the
    /// operational sign is not moved." True for every context that MOVES this value to an alphanumeric/national/
    /// edited receiver, compares it as text (§2023:8.8.4.2.5 routes that through the MOVE rules), or INSPECTs it: the
    /// MAGNITUDE travels, never the sign. This is a GENERAL rule with no implementor latitude — the §2023:15.4.1 /
    /// §2023:14.9.11.4 GR1 latitude this determination rests on covers the FORM of the text, not whether the sign
    /// travels. False for DISPLAY, where the sign IS part of the value being shown.</param>
    /// <param name="commaMode">⛔ The decimal separator is the PROGRAM'S: under DECIMAL-POINT IS COMMA
    /// "the character written in numeric literals to represent the decimal separator shall be the comma" (§2023:12.3.7.4
    /// GR14 a), and this text IS the literal form of the value — the same image <c>DISPLAY 1,5</c> gives the literal
    /// (DOC-A.1-56), which is why <c>DISPLAY FUNCTION NUMVAL("1,5")</c> must agree with it, as it does
    /// in GnuCOBOL 3.2. The emitter passes the referencing unit's mode (a returned value is a temporary of the unit
    /// that evaluates it); false is the C#-facing '.' radix of a compile-time fold's canonical text
    /// (<c>AlgebraicRanges.Decimalize</c>), which never reaches COBOL source.</param>
    [GeneratedCodeCallable]
    public static string FormatFunctionText(Int128 unscaled, int scale, bool deSign = false, bool commaMode = false) =>
        // The magnitude is the UNSIGNED one: negating the signed value leaves Int128.MinValue (-2^127) NEGATIVE,
        // which printed as "--170141…" here.
        FunctionText(unscaled < 0, DecUnscaled.UAbs(unscaled).ToString(CultureInfo.InvariantCulture), scale, deSign, commaMode);

    /// <summary>The same text for a returned value carried on the EXACT WIDE intermediate (<paramref name="value"/> at
    /// <paramref name="scale"/> fraction digits): every digit of an exact function's value over an argument expression
    /// past the <see cref="Int128"/> carrier, as a MOVE to an alphanumeric item or a STRING sends it.</summary>
    [GeneratedCodeCallable]
    public static string FormatWideFunctionText(CobolWide value, int scale, bool deSign = false, bool commaMode = false) =>
        FunctionText(value.Sign < 0, value.MagnitudeDigits(), scale, deSign, commaMode);

    /// <summary>The same text for a returned value carried as a run-time-scaled exact value (<see cref="CobolExact"/>,
    /// e.g. <c>ABS (P + NUMVAL ("2"))</c>): its wide form's every digit, or its SDIDI value's past the form (DOC-A.1-123).</summary>
    [GeneratedCodeCallable]
    public static string FormatExactFunctionText(CobolExact value, bool deSign = false, bool commaMode = false) =>
        value.TryWide(out CobolWide wide, out int scale)
            ? FormatWideFunctionText(wide, scale, deSign, commaMode)
            : value.Image.ToFunctionText(deSign, commaMode);

    /// <summary>The ONE statement of the literal-form text, over a value given as its sign and the digits of its unscaled magnitude.</summary>
    private static string FunctionText(bool negative, string digits, int scale, bool deSign, bool commaMode)
    {
        bool neg = negative && !deSign;
        string body;
        if (scale <= 0)
        {
            // A NEGATIVE scale is a P-scaled value: the Ps are trailing zeros that occupy no storage
            // (§2023:13.18.40.4 GR14 symbol P, operations b)), so they are restored here.
            body = scale < 0 ? digits + new string('0', -scale) : digits;
        }
        else
        {
            // Left-pad so a value smaller than one full unit still shows the leading "0." (1 unscaled at
            // scale 2 is 0.01, never .01).
            digits = digits.PadLeft(scale + 1, '0');
            body = digits[..^scale] + (commaMode ? ',' : '.') + digits[^scale..];
        }
        return neg ? "-" + body : body;
    }

    /// <summary>An unscaled/scale pair rendered as its plain decimal VALUE — for the diagnostic text of the two
    /// position conditions, so the message names the value the program computed (2.5) and never its storage (25).
    /// A negative scale is a trailing-P value, its storage times 10^|scale| (§2023:13.18.40.4 GR14's
    /// sweep): 1 at scale −2 is 100, never 1.</summary>
    public static string PlainValue(Int128 unscaled, int scale)
    {
        if (scale < 0 && unscaled != 0) return unscaled.ToString() + new string('0', -scale);
        if (scale <= 0) return unscaled.ToString();
        bool neg = unscaled < 0;
        Int128 mag = neg ? -unscaled : unscaled, div = CobolNum.Pow10Wide(scale);
        return $"{(neg ? "-" : "")}{mag / div}.{(mag % div).ToString().PadLeft(scale, '0')}";
    }

    /// <summary><see cref="PlainValue(Int128, int)"/> for an UNSIGNED-WIDE value (a 16-byte unsigned COMP-5 item's
    /// [0, 2^128) range), which an <see cref="Int128"/> cannot hold above 2^127 − 1.</summary>
    internal static string PlainValue(UInt128 unscaled, int scale)
    {
        if (unscaled <= (UInt128)Int128.MaxValue) return PlainValue((Int128)unscaled, scale);
        if (scale <= 0) return IntegerValueText(unscaled, scale);
        UInt128 div = CobolNum.Pow10U(scale);
        return $"{unscaled / div}.{(unscaled % div).ToString().PadLeft(scale, '0')}";
    }

    /// <summary>The INTEGER an unscaled/scale pair denotes, as its plain decimal text — the value truncated toward
    /// zero, which is the position <see cref="CobolNum.PositionOf(Int128, int)"/> narrows. For the diagnostic that must name
    /// the value the program computed when the position it narrowed to is the saturated <c>long</c>
    /// (<see cref="Occurrence"/>).</summary>
    internal static string IntegerValueText(Int128 unscaled, int scale) =>
        scale > 0 ? (unscaled / CobolNum.Pow10Wide(scale)).ToString(System.Globalization.CultureInfo.InvariantCulture)
                  : PlainValue(unscaled, scale);

    /// <inheritdoc cref="IntegerValueText(Int128, int)"/>
    internal static string IntegerValueText(UInt128 unscaled, int scale) =>
        scale > 0 ? (unscaled / CobolNum.Pow10U(scale)).ToString(System.Globalization.CultureInfo.InvariantCulture)
        : scale < 0 && unscaled != 0 ? unscaled.ToString(System.Globalization.CultureInfo.InvariantCulture) + new string('0', -scale)
        : unscaled.ToString(System.Globalization.CultureInfo.InvariantCulture);

    /// <summary>⛔ THE CHARACTERS A NUMERIC VALUE WITH NO STATED REPRESENTATION SENDS TO A GROUP: its DIGITS, in the order the
    /// text carries them, with neither the sign nor the decimal separator (docs/CONFORMANCE.md D-B4).
    /// §2023:14.9.25.4 GR4 preserves a sender's internal representation, and a numeric literal states none; a numeric or integer
    /// function's returned value states none either (§2023:15.2 4)-5) give it "an operational sign" and no usage, and §2023:15.4.1 leaves
    /// its "characteristics and representation" to the implementor under native arithmetic), so the owner's determination for
    /// the literal is the one for the value. THE ONE READER of that rule: the compiler calls it on a literal's canonical text
    /// when it writes the emitted string, and the emitted code calls it on a function value's run-time text, so a function the
    /// compiler folded to a literal and the same call evaluated at run time send the same characters.
    /// <para>A floating-point text sends the digits of its SIGNIFICAND as written - <c>1.5E+3</c> sends 15, never the digits of
    /// the scaled value, and never the exponent (a literal with a large exponent must not become thousands of characters);
    /// cobc 3.2.0 does the same for a literal.</para></summary>
    /// <param name="text">A numeric value's text: an optional sign, digits with at most one decimal separator ('.' or ',',
    /// the program's DECIMAL-POINT mode, §2023:12.3.7.4 GR14a, and an optional exponent.</param>
    [GeneratedCodeCallable]
    public static string GroupDigits(string text)
    {
        int end = text.IndexOfAny(['E', 'e']);
        ReadOnlySpan<char> significand = end >= 0 ? text.AsSpan(0, end) : text;
        int count = 0;
        foreach (char c in significand)
            if (c is >= '0' and <= '9') count++;
        if (count == text.Length) return text;   // the common case, a bare digit run: no copy
        Span<char> digits = count <= 128 ? stackalloc char[count] : new char[count];
        int at = 0;
        foreach (char c in significand)
            if (c is >= '0' and <= '9') digits[at++] = c;
        return new string(digits);
    }

    /// <summary>⛔ THE CHARACTERS OF A NUMERIC ARGUMENT THAT IS NO DATA ITEM, WHERE NO DESCRIPTION OF A FORMAL SIZES THEM: its digits (<see cref="GroupDigits"/>), a negative value's
    /// sign over-punched on the last one. ISO §2023:14.2.3 GR9 makes the record of an ANY LENGTH formal parameter "a data item of the same category, usage, and length as the
    /// argument", so a literal or a function's value is the DISPLAY item of the digits it is written with (docs/CONFORMANCE.md DOC-A.1-92), signed when it is negative, and keeps
    /// the sign the way that item holds it. The compiler calls it on a literal's text, the emitted code on a function value's.</summary>
    /// <param name="text">The value's text, as <see cref="GroupDigits"/> reads it.</param>
    /// <param name="encoding">The program's over-punch convention.</param>
    [GeneratedCodeCallable]
    public static string SignedDigits(string text, SignEncoding encoding)
    {
        string digits = GroupDigits(text);
        if (text is not ['-', ..] || digits.Length == 0) return digits;
        bool negative = digits.AsSpan().ContainsAnyExcept('0');
        return string.Concat(digits.AsSpan(0, digits.Length - 1), [ZonedSign.Punch(encoding, digits[^1] - '0', negative)]);
    }

    // ── THE ALPHANUMERIC SENDING OPERAND (ISO §2023:14.9.25.4 GR6d) ─────────────────────────────────────────────
    //
    // GR6 d) governs "when a numeric or numeric-edited item is the receiving item". Its three clauses about an
    // ALPHANUMERIC or NATIONAL sending operand are THREE SEPARATE QUESTIONS, and each has exactly one method
    // here — that separation is the point of this block (one mechanism):
    //
    //   d) 3     — HOW BIG is the operand:  the SIZE RULE       → FromAlphanumeric        (the rightmost 31)
    //   d) 1     — is its content VALID:    EC-DATA-INCOMPATIBLE → FromAlphanumericSending (the checked read)
    //   §2023:14.6.13.2 — what the digits decode to when it is not   → DigitMagnitude          (the tolerant scan)
    //
    // ⛔ DigitMagnitude IS NOT A SPELLING OF FromAlphanumeric. The size rule belongs to the alphanumeric SENDING
    // OPERAND and to nothing else: a caller decoding an image whose size is already fixed by its OWN data
    // description — a numeric item's character image on the storage-form bridges (CobolPosition<PositionUse.Subscript>.Read,
    // CobolPosition<PositionUse.RefMod>.Read), or GR6 d) 3 b)'s figurative
    // replication across the RECEIVER's digit positions — takes DigitMagnitude, because the standard asks no size
    // question of them at all.
    //
    // MEASURED, so that the next reader does not have to re-derive it: those bridges DO see 32-character images
    // today (a PIC S9(31) SIGN TRAILING SEPARATE leaf under a whole-group MOVE images as 31 digits plus the sign
    // character — probed), and routing them through the capped entry was tried and changed NO answer, because the
    // position the window would drop is a leading zero in every reachable case. The split is therefore not a bug
    // fix on those paths; it is what stops the NEXT change to the alphanumeric sending rule — a widened window, a
    // sign reading, a raise — from silently becoming a change to five callers that never asked for it.

    /// <summary>The deterministic digit decode of a character image whose SIZE is already fixed by its own data
    /// description — no size rule is applied here (ISO §2023:14.6.13.2: incompatible content in a numeric context is
    /// undefined, and WiseOwl COBOL's determination is deterministic — a non-digit position contributes no digit, an
    /// all-non-digit or empty image is 0). The unsigned MAGNITUDE only: no operational sign is decoded.
    /// <para>⛔ An ALPHANUMERIC or NATIONAL SENDING OPERAND takes <see cref="FromAlphanumeric"/> instead, which
    /// applies §2023:14.9.25.4 GR6d 3's 31-character size rule before this scan.</para></summary>
    [GeneratedCodeCallable]
    public static Int128 DigitMagnitude(string image) => DigitMagnitude(image.AsSpan());

    /// <inheritdoc cref="DigitMagnitude(string)"/>
    /// <remarks>The span overload is the core, so <see cref="FromAlphanumeric"/>'s 31-position window costs no
    /// allocation — it slices rather than substrings. The emitted C# always passes a <c>string</c> and binds to
    /// the overload above.</remarks>
    [GeneratedCodeCallable]
    public static Int128 DigitMagnitude(ReadOnlySpan<char> image) => DigitMagnitude(0, image);

    /// <summary>The scan of <see cref="DigitMagnitude(ReadOnlySpan{char})"/> continuing from the digits already read,
    /// <paramref name="leading"/>: the leading over-punch decode seeds it with the punched first digit.</summary>
    internal static Int128 DigitMagnitude(Int128 leading, ReadOnlySpan<char> image)
    {
        Int128 mag = leading;
        foreach (char c in image)
            if (c is >= '0' and <= '9') mag = mag * 10 + (c - '0');
        return mag;
    }

    /// <summary>⛔ THE SIZE OF AN ALPHANUMERIC SENDING OPERAND, AND THE REASON THE Int128 CARRIER IS UNREACHABLE
    /// (ISO §2023:14.9.25.4 GR6d 3). When the sending operand is described as alphanumeric or
    /// national it "is treated as if it were an unsigned integer of category numeric" whose size the standard
    /// CAPS: a) "the number of digits is the number of character positions in the sending data item unless the
    /// number of character positions is greater than 31, in which case the rightmost 31 character positions are
    /// used"; c) for a literal, "if the number of characters exceeds 31, the size of the sending operand is 31
    /// digits and only the rightmost 31 characters in the literal are used". Both clauses say the same thing —
    /// the rightmost 31 CHARACTER POSITIONS — so one window serves both.
    /// <para>The cap is on CHARACTER POSITIONS, not on digit characters: §2023:14.6.13.2 lets a non-digit position
    /// contribute no digit, so the window is taken over the IMAGE and only then scanned
    /// (<see cref="DigitMagnitude"/>). <c>"12X4567890123456789012345678901234"</c> and
    /// <c>"1234567890123456789012345678901234"</c> therefore give different answers, as they must.</para>
    /// <para>Without the cap the accumulator consumed every position of the operand and a 39-character digit run
    /// WRAPPED the signed Int128: <c>MOVE A40 TO PIC 9(9)</c> stored 838277934 where §2023:14.6.8.2 GR4's
    /// decimal-point alignment of the capped operand gives 234567890 — a silent wrong answer on ordinary source
    /// at every edition. 31 digits &lt; 10^31 &lt; Int128.MaxValue, so with the cap in place no alphanumeric
    /// operand can reach the carrier at all.</para></summary>
    [GeneratedCodeCallable]
    public static Int128 FromAlphanumeric(string image)
    {
        ReadOnlySpan<char> s = image;
        return DigitMagnitude(s.Length > MaxSendingCharacterPositions ? s[^MaxSendingCharacterPositions..] : s);
    }

    /// <summary>§2023:14.9.25.4 GR6d 3 a) / c): the number of character positions of an alphanumeric or national
    /// sending operand that a numeric receiver sees.</summary>
    public const int MaxSendingCharacterPositions = 31;

    /// <summary>The CHECKED read of an alphanumeric or national sending operand moving to a numeric or
    /// numeric-edited receiver (ISO §2023:14.9.25.4 GR6d 1's closing sentence): "Otherwise, if the
    /// content of the sending operand would result in a false value in a numeric class condition, the
    /// EC-DATA-INCOMPATIBLE exception condition is set to exist, and the results of the execution of the MOVE
    /// statement are undefined." The class condition is §2023:8.8.4.4.4 GR3n 2 — a non-numeric-category operand is
    /// numeric iff its content "consists entirely of the characters 0, 1, 2, 3, …, 9" — so the ONE predicate
    /// <see cref="CobolClass.IsNumeric"/> answers it, including the zero-length answer (GR1: false).
    /// <para>The exact twin of <see cref="NumericImage.ParseImageSending"/>, which carries §2023:14.6.13.2 GR2 for a numeric
    /// sending item; that rule cannot cover this case, because an alphanumeric item holding <c>"Q"</c> is
    /// perfectly valid for its OWN data description — it is the MOVE that asks a numeric question of it. With
    /// checking OFF the flag test short-circuits before the scan and the tolerant decode stands, which is
    /// conformant precisely because the standard makes the result undefined here.</para>
    /// <para>⛔ The raise is the WHOLE content's, not the capped window's: d) 1 speaks of "the content of the
    /// sending operand" and is evaluated before d) 3 narrows it, so <c>PIC X(40) VALUE "Q0000…"</c> raises even
    /// though its rightmost 31 positions are all digits.</para></summary>
    [GeneratedCodeCallable]
    public static Int128 FromAlphanumericSending(string image)
    {
        if (ExceptionState.IsChecked(CheckedCondition.DataIncompatible) && !CobolClass.IsNumeric(image))
            ExceptionState.RaiseIfEnabled(CheckedCondition.DataIncompatible,
                "the content of an alphanumeric or national sending operand is not numeric "
                + "(ISO §2023:14.9.25.4 GR6 d) 1 — it would result in a false value in a numeric class condition)");
        return FromAlphanumeric(image);
    }
}
