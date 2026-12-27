// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Frontend.Common;

/// <summary>Which decimal-separator rule a numeric literal violated, if any (ISO/IEC 1989:2023 §2023:12.3.7.4 GR14a /
/// §2023:8.3.3.3.2). Returned by <see cref="NumericLiteral.Normalize"/> so each caller can route the diagnostic to its
/// own channel with its own code: the algorithm stays a single pure function.</summary>
public enum NumericSeparatorIssue
{
    /// <summary>The separator matched the active mode, no violation.</summary>
    None,

    /// <summary>Under DECIMAL-POINT IS COMMA the literal used a '.' where the comma is the decimal separator.</summary>
    DecimalPointUnderCommaMode,

    /// <summary>Without DECIMAL-POINT IS COMMA the literal used a ',' decimal separator (only '.' is admitted).</summary>
    CommaWithoutCommaMode,
}

/// <summary>A canonical numeric literal's text split once into its parts: the significand's written
/// sign, its unscaled digit string (leading zeros kept, the decimal point removed), its scale (the digits written right of
/// the point), and, for the ISO §2023:8.3.3.3.3 floating-point form, the exponent's written sign and digits. Every reader
/// of a literal's sign, digits, point or exponent asks <see cref="NumericLiteral.TryParse"/> for this value, so no
/// second routine re-splits the text and two readers cannot disagree on what a leading sign or a 36-digit significand
/// is. The exponent is kept as TEXT: a diagnosed literal may carry more exponent digits than an <see cref="int"/>
/// holds (§2023:8.3.3.3.3 SR3 refuses it, but the literal still travels), and <see cref="TryExponent"/> is the one
/// bounded reader of its value.</summary>
/// <param name="Sign">The significand's written sign, <c>'+'</c> or <c>'-'</c>, or null when none was written.</param>
/// <param name="Digits">The significand's digits without sign or point, leading zeros kept; never empty.</param>
/// <param name="Scale">How many digits were written right of the decimal point (0 when none was written).</param>
/// <param name="IsFloating">True for the floating-point form (significand, E, exponent).</param>
/// <param name="ExponentSign">The exponent's written sign, or null (always null for the fixed-point form).</param>
/// <param name="ExponentDigits">The exponent's digits (empty for the fixed-point form).</param>
public readonly record struct NumericLiteralParts(char? Sign, string Digits, int Scale, bool IsFloating, char? ExponentSign, string ExponentDigits)
{
    /// <summary>True when the significand was written with a minus sign.</summary>
    public bool Negative => Sign == '-';

    /// <summary>True when every significand digit is zero: the literal's value is zero whatever its exponent
    /// (§2023:8.3.3.3.3 GR5: the exponent cannot make a zero significand nonzero).</summary>
    public bool IsZero => !Digits.AsSpan().ContainsAnyExcept('0');

    /// <summary>The signed exponent's value (0 for the fixed-point form); false when it lies past <see cref="int"/>,
    /// which only a literal already refused by §2023:8.3.3.3.3 SR3 can carry.</summary>
    public bool TryExponent(out int exponent)
    {
        exponent = 0;
        if (!IsFloating) return true;
        if (!int.TryParse(ExponentDigits, System.Globalization.NumberStyles.None, System.Globalization.CultureInfo.InvariantCulture, out int magnitude))
            return false;
        exponent = ExponentSign == '-' ? -magnitude : magnitude;
        return true;
    }
}

/// <summary>
/// The one numeric-literal normalizer (ISO/IEC 1989:2023 §2023:12.3.7.4 GR14a: under DECIMAL-POINT IS COMMA "the
/// character written in numeric literals to represent the decimal separator shall be the comma"; §2023:8.3.3.3.2
/// admits only the decimal point as the separator in a fixed-point literal). It converts a numeric literal's
/// source text to the canonical dot-decimal form the whole decode pipeline consumes and reports (via the returned
/// <see cref="NumericSeparatorIssue"/>, not by emitting anything itself) whether the source used the wrong
/// separator for the active mode.
///
/// This algorithm lives in the Frontend, not inline in <c>SpecialNamesBinder.NormalizeNumericLiteral</c>, so both the compiler binder (which keeps emitting COBOL0895 with its own descriptor) AND the
/// compile-time expression evaluator (which routes the issue to a frontend code) share one normalization rule,
/// with no second normalizer to drift from it.
/// </summary>
public static class NumericLiteral
{
    /// <summary>Normalize <paramref name="text"/> to canonical dot-decimal, reporting any §2023:12.3.7.4 GR14a separator
    /// violation for the active <paramref name="decimalPointIsComma"/> mode through <paramref name="issue"/>. The
    /// returned text is always well-formed dot-decimal (a violation is normalized too, so downstream decode stays
    /// well-formed while the caller emits the diagnostic).</summary>
    public static string Normalize(string text, bool decimalPointIsComma, out NumericSeparatorIssue issue)
    {
        if (decimalPointIsComma)
        {
            issue = text.Contains('.') ? NumericSeparatorIssue.DecimalPointUnderCommaMode : NumericSeparatorIssue.None;
            return text.Replace(',', '.');
        }
        issue = text.Contains(',') ? NumericSeparatorIssue.CommaWithoutCommaMode : NumericSeparatorIssue.None;
        return text.Replace(',', '.');
    }

    /// <summary>The one integer-literal form test, ISO §2023:8.3.3.3.2: "An integer literal is a fixed-point numeric
    /// literal that contains no decimal point." It is the form, not the value: <c>1.0</c> is not an integer literal
    /// though its value is integral, and no §2023:8.3.3.3.3 floating-point literal is one (its significand includes a
    /// decimal point). Either separator counts: the text may be as written (a ',' under DECIMAL-POINT IS COMMA) or
    /// canonical. Read by the compiler's integer classifier (<c>OperandClass.IsIntegerOperand</c>) and the
    /// compile-time boolean-shift count, so the two lanes answer §2023:5.5 SR2a the same way.</summary>
    public static bool IsIntegerLiteralForm(string text) => !text.Contains('.') && !text.Contains(',');

    /// <summary>The digits a fixed-point numeric literal is written in, leading zeros included, the way the PICTURE rule counts digit
    /// positions: the one count of the digit capacity (EditionInfo.DigitCapacityExcess), asked by the literal screen, which reports an
    /// excess, and by the VALUE binder, which then asks no range of a literal already refused.</summary>
    public static int WrittenDigits(string text) => text.Count(char.IsAsciiDigit);

    /// <summary>The one "written without a sign" test, ISO §2023:8.3.3.3.2 SR2: "If a sign is used, it shall appear as the
    /// leftmost character of the literal." A literal is UNSIGNED when no sign is written, whatever its value, so <c>+3</c>
    /// and <c>+0</c> are signed literals and fail a rule that requires an unsigned integer (§2023:5.5 SR1's integer-n;
    /// §1985:III.2's "neither signed nor zero unless explicitly allowed"). Read by every screen of an
    /// operand position that requires an unsigned literal (WRITE ADVANCING integer-1, the CONCAT and BASECONVERT
    /// argument rules), so a '+' is never admitted by one of them and refused by another.</summary>
    public static bool IsUnsignedForm(string text) => text.TrimStart() is not ['+' or '-', ..];

    /// <summary>True when <paramref name="text"/> (canonical dot-decimal) has the floating-point numeric literal form
    /// of ISO §2023:8.3.3.3.3: a fixed-point significand (optional sign, digits, at most one decimal point), the letter E,
    /// and an optionally signed integer exponent, <c>1.5E+3</c>, <c>-2.5E-2</c>. Fixed-point text and any
    /// non-numeric operand return false. (Whether the significand carries the decimal point the standard requires, and
    /// whether that point is not its rightmost character (§2023:8.3.3.3.2 SR3), is the lexer's question: FLOAT_BODY's
    /// significand is the fixed-point DEC_BODY; a text of this shape only ever arrives from a
    /// numeric-literal token.)</summary>
    public static bool IsFloatingPointForm(string text) => TryParse(text, out var parts) && parts.IsFloating;

    /// <summary>The one fixed-point numeric literal spelling test, ISO §2023:8.3.3.3.2, on the text exactly as given (no
    /// trimming, no digit-count limit): at least one digit (rule 1), at most one sign and it the leftmost character
    /// (rule 2), at most one decimal point and never as the rightmost character (rule 3). <c>7</c>, <c>-2.5</c> and
    /// <c>+.5</c> are fixed-point numeric literals; <c>5.</c>, <c>1,000</c>, <c>+</c>, <c>1E5</c> and <c>" 7"</c> are not.
    /// It is the form only, whether the digit count fits the edition's capacity (1 through 31 digits) is the
    /// compile-time evaluator's, which reports it where the literal is used.</summary>
    public static bool IsFixedPointLiteralForm(string text) =>
        TryScan(text, out var parts) && !parts.IsFloating && !text.EndsWith('.');

    /// <summary>The one split of a numeric literal's text into its <see cref="NumericLiteralParts"/>:
    /// the text, trimmed, is a significand (an optional leading sign, digits and at most one decimal point, at least
    /// one digit; §2023:8.3.3.3.2 SR1, SR2 and SR3 less SR3's rightmost-point rule, which is the lexer's) optionally followed by
    /// E or e and an exponent (an optional sign and at least one digit, no point; §2023:8.3.3.3.3). False for any other
    /// text: a quoted, national, boolean or figurative operand, a data-name.</summary>
    public static bool TryParse(string text, out NumericLiteralParts parts) => TryScan(text.Trim(), out parts);

    /// <summary><see cref="TryParse"/> on the text exactly as given (no trimming), so the spelling test
    /// <see cref="IsFixedPointLiteralForm"/> refuses a surrounding space.</summary>
    private static bool TryScan(string t, out NumericLiteralParts parts)
    {
        parts = default;
        int e = t.AsSpan().IndexOfAny('E', 'e');
        string significand = e < 0 ? t : t[..e];
        if (!TrySignedDigits(significand, allowPoint: true, out char? sign, out string digits, out int scale)) return false;
        if (e < 0)
        {
            parts = new NumericLiteralParts(sign, digits, scale, IsFloating: false, ExponentSign: null, ExponentDigits: "");
            return true;
        }
        if (!TrySignedDigits(t[(e + 1)..], allowPoint: false, out char? expSign, out string expDigits, out _)) return false;
        parts = new NumericLiteralParts(sign, digits, scale, IsFloating: true, expSign, expDigits);
        return true;
    }

    /// <summary>An optional leading sign, then digits and (when <paramref name="allowPoint"/>) at most one decimal
    /// point, with at least one digit: the shared body of a significand and an exponent.</summary>
    private static bool TrySignedDigits(string s, bool allowPoint, out char? sign, out string digits, out int scale)
    {
        sign = null; digits = ""; scale = 0;
        int start = s.Length > 0 && s[0] is '+' or '-' ? 1 : 0;
        int point = -1;
        bool digit = false;
        for (int j = start; j < s.Length; j++)
        {
            if (char.IsAsciiDigit(s[j])) { digit = true; continue; }
            if (s[j] == '.' && allowPoint && point < 0) { point = j; continue; }
            return false;
        }
        if (!digit) return false;
        if (start == 1) sign = s[0];
        if (point < 0) digits = s[start..];
        else
        {
            digits = string.Concat(s.AsSpan(start, point - start), s.AsSpan(point + 1));
            scale = s.Length - point - 1;
        }
        return true;
    }

    /// <summary>Which ISO §2023:8.3.3.3.3 form rule a floating-point literal violates, or None.</summary>
    public enum FloatingLiteralIssue
    {
        None,
        /// <summary>SR2: the significand shall be from 1 to 36 digits (1 through 31 at COBOL-2002).</summary>
        SignificandDigits,
        /// <summary>SR3: the exponent shall have a maximum of four digits (three at COBOL-2002).</summary>
        ExponentDigits,
        /// <summary>SR4: a zero significand requires a zero exponent, and neither part may carry a negative sign.</summary>
        ZeroForm,
    }

    /// <summary>The widest significand and exponent a floating-point literal may carry from COBOL-2014 on (§2014:8.3.1.2.2.2, items 2-3,
    /// §2023:8.3.3.3.3 SR2/SR3): 36 digits and four digits.</summary>
    public const int WideSignificandDigits = 36, WideExponentDigits = 4;

    /// <summary>The widest significand and exponent COBOL-2002 allows (§2002:8.3.1.2.2.2, items 2-3): 31 digits and three digits.</summary>
    public const int NarrowSignificandDigits = 31, NarrowExponentDigits = 3;

    /// <summary>The largest exponent magnitude any edition's floating-point literal may carry: <see cref="WideExponentDigits"/>
    /// nines (§2023:8.3.3.3.3 SR3). A literal past it has been refused by that rule, so no reader expands or scales it.</summary>
    public const int WidestExponent = 9999;

    /// <summary>The ISO §2023:8.3.3.3.3 SR2/SR3/SR4 form check of a canonical floating-point literal text (which shall
    /// satisfy <see cref="IsFloatingPointForm"/>). SR2's "shall include a decimal point" is the lexer's shape
    /// (a point-less <c>1E10</c> is a user-defined word, §2023:8.3.2.1), and so is the point's position: the significand
    /// is the fixed-point DEC_BODY, whose point is never the rightmost character (§2023:8.3.3.3.2 SR3, so
    /// <c>3.E2</c> is no token of this shape); the digit counts and the zero form are checked
    /// here, the one place, since both the expression funnel and the VALUE funnel normalize through it.
    /// <paramref name="wideLimits"/> is the edition's: the 36-digit significand and four-digit exponent from COBOL-2014
    /// (<see cref="WideSignificandDigits"/>), the 31 and three of §2002:8.3.1.2.2.2, items 2-3 below it.</summary>
    public static FloatingLiteralIssue CheckFloatingPointForm(string text, bool wideLimits)
    {
        int maxSignificand = wideLimits ? WideSignificandDigits : NarrowSignificandDigits;
        int maxExponent = wideLimits ? WideExponentDigits : NarrowExponentDigits;
        if (!TryParse(text, out var p) || !p.IsFloating)
            throw new ArgumentException($"'{text}' is not a floating-point numeric literal", nameof(text));
        if (p.Digits.Length > maxSignificand) return FloatingLiteralIssue.SignificandDigits;
        if (p.ExponentDigits.Length > maxExponent) return FloatingLiteralIssue.ExponentDigits;
        bool expZero = !p.ExponentDigits.AsSpan().ContainsAnyExcept('0');
        if (p.IsZero && (!expZero || p.Negative || p.ExponentSign == '-')) return FloatingLiteralIssue.ZeroForm;
        return FloatingLiteralIssue.None;
    }

    /// <summary>True when the numeric literal's value (fixed-point or floating-point form) is representable in the
    /// IEEE binary64 (<paramref name="single"/>: binary32) range, finite, and not a nonzero value that rounds to
    /// zero (below the smallest subnormal). The implementor-defined exponent range of ISO §2023:8.3.3.3.3 SR3 for a
    /// literal that evaluates in a binary floating-point form: a procedure-division floating-point literal (which is
    /// binary64) and a VALUE on a FLOAT-SHORT / FLOAT-LONG / FLOAT-BINARY-32/64 item.</summary>
    public static bool FitsBinaryFloat(string text, bool single = false)
    {
        string t = text.Trim();
        var style = System.Globalization.NumberStyles.Float;
        var inv = System.Globalization.CultureInfo.InvariantCulture;
        bool zeroLiteral = TryParse(t, out var parts) && parts.IsZero;
        if (single)
        {
            if (!float.TryParse(t, style, inv, out float f) || float.IsInfinity(f)) return false;
            return f != 0f || zeroLiteral;
        }
        if (!double.TryParse(t, style, inv, out double d) || double.IsInfinity(d)) return false;
        return d != 0d || zeroLiteral;
    }

    /// <summary>False for an integer literal ("a fixed-point numeric literal that contains no decimal point", §2023:8.3.3.3.2) whose value the IEEE
    /// binary64 (<paramref name="single"/>: binary32) format cannot hold exactly: more significant bits than its 53 (24) once the trailing zero
    /// bits are dropped. True for every other text; the range is <see cref="FitsBinaryFloat"/>'s.</summary>
    public static bool IntegerIsExactInBinaryFloat(string text, bool single)
    {
        if (!TryParse(text, out var p) || p.IsFloating || p.Scale > 0 || p.IsZero) return true;
        var value = System.Numerics.BigInteger.Parse(p.Digits, System.Globalization.NumberStyles.None, System.Globalization.CultureInfo.InvariantCulture);
        long significant = (long)value.GetBitLength() - (long)System.Numerics.BigInteger.TrailingZeroCount(value);
        return significant <= (single ? 24 : 53);
    }

    /// <summary>The exact value of a canonical numeric literal of either form as a significand and a power of ten
    /// (ISO §2023:8.3.3.3.3 GR5 for the floating form; a fixed-point literal is its unscaled digits at 10^−scale): the one
    /// exact parser the binder's range checks, the standard-decimal literal operand and the VALUE initializer share.
    /// False for any non-numeric text; a significand wider than Int128 (never a legal literal,
    /// 36 digits fit) also returns false.</summary>
    public static bool TryParseExact(string text, out Int128 sig, out int exp10)
    {
        sig = 0; exp10 = 0;
        if (!TryParse(text, out var p) || p.Digits.Length > 38) return false;
        if (!Int128.TryParse(p.Digits, System.Globalization.NumberStyles.None, System.Globalization.CultureInfo.InvariantCulture, out var u)) return false;
        if (!p.TryExponent(out int exp)) return false;
        sig = p.Negative ? -u : u;
        exp10 = exp - p.Scale;
        return true;
    }

    /// <summary>The one exact unscaled decomposition of a numeric literal, in either notation: the signed
    /// unscaled digit string and the fraction-digit scale, so that the literal's value is exactly
    /// <c>digits × 10^−scale</c>. A FIXED-POINT literal is its digits at its decimal-point position (ISO
    /// §2023:8.3.3.3.2 GR4, "The value of a fixed-point numeric literal is the algebraic quantity represented by
    /// the characters in the fixed-point numeric literal"); a floating-point literal decomposes to the same
    /// kind of pair, because ISO §2023:8.3.3.3.3 GR5 makes its value "the algebraic product of the value of its
    /// significand and the quantity derived by raising ten to the power of the exponent", an exact scaled
    /// integer, never an approximation.
    /// <para>Never a text expansion. The pair comes from <see cref="TryParseExact"/>'s (significand,
    /// power of ten). Expanding the value to digit text would build a string as long as the literal's decade
    /// bound allows, and that bound is decimal128's (COBOL1661, enforced on the literal at bind):
    /// thousands of characters for one argument. The scale simply goes negative instead (<c>1.0E+300</c> is 1
    /// at scale −300) which <c>CobolNum.Rescale</c> already carries (it is the same negative scale a PICTURE-P
    /// trailing-scaled item uses).</para>
    /// <para>The pair is normalized toward a non-negative scale while the unscaled magnitude still fits
    /// <see cref="Int128"/>, so <c>1.5E+3</c> decomposes exactly as <c>1500</c> does: a literal's notation never
    /// changes the value it contributes, on the argument lane as elsewhere.</para>
    /// <para>It lives here, in the layer every compiler layer reaches, because the code generator's operand rendering
    /// (<c>EmitText.UnscaledLit</c>, the CALL argument lane) and the bind-time lane prediction (<c>FunctionValueLane</c>)
    /// read the same pair: a literal's digit bound is asked of one decomposition.</para>
    /// Returns false for text that is not a canonical numeric literal; the binder has already diagnosed it
    /// (COBOL1661 for an out-of-range exponent, the §2023:8.3.3.3.3 SR2/SR3 form checks for the rest).</summary>
    public static bool TryUnscaledParts(string text, out string digits, out int scale)
    {
        digits = ""; scale = 0;
        if (!TryParse(text, out var p)) return false;
        if (!p.IsFloating)
        {
            // The FIXED-POINT form, textually: leading zeros and a minus sign are kept, a plus sign is not (the code
            // generator's EmitText.IntLiteralCore does the magnitude test).
            digits = p.Negative ? "-" + p.Digits : p.Digits;
            scale = p.Scale;
            // No literal a program writes is past 128 bits. A folded extreme of a 16-byte binary item with trailing P positions is
            // (2^127 - 1 times 1000): it is the item's own unscaled value at the item's negative scale.
            if (scale == 0 && p.Digits.Length >= 39 && !UInt128.TryParse(p.Digits, System.Globalization.NumberStyles.None, System.Globalization.CultureInfo.InvariantCulture, out _))
            {
                digits = digits.TrimEnd('0');
                scale = (p.Negative ? -1 : 0) - p.Digits.Length + digits.Length;
            }
            return true;
        }
        if (!TryParseExact(text, out Int128 sig, out int exp10)) return false;
        // Normalize toward scale ≥ 0 while the magnitude still fits the Int128 carrier (the guard keeps the
        // multiply from overflowing; a literal's significand is at most 36 digits per §2023:8.3.3.3.3 SR2).
        Int128 limit = Int128.MaxValue / 10;
        while (exp10 > 0 && sig >= -limit && sig <= limit) { sig *= 10; exp10--; }
        digits = sig.ToString(System.Globalization.CultureInfo.InvariantCulture);
        scale = -exp10;
        return true;
    }

    /// <summary>The digit bound of an unscaled literal digit string (<see cref="TryUnscaledParts"/>'s <c>digits</c>):
    /// its significant digits (leading zeros carry no magnitude and the sign is not a digit) at least 1 and at most
    /// 39 (a compiler-synthesized HIGHEST-ALGEBRAIC literal of a 16-byte unsigned container is 2^128−1, 39 digits). The
    /// one reader of a literal's magnitude bound: <c>EmitText.UnscaledLit</c>'s <c>NumX.Digits</c> and the bind-time
    /// lane prediction's aligned operand (<c>FunctionValueLane</c>) both ask it.</summary>
    public static int UnscaledDigitBound(string unscaledDigits) =>
        Math.Clamp(unscaledDigits.TrimStart('-', '+').TrimStart('0').Length, 1, 39);

    /// <summary>The integer VALUE of a numeric literal of either form, whatever notation it was written in: <c>30</c>,
    /// <c>30.0</c> and <c>3.0E+1</c> are one operand (trailing zeros past the point are notation, not scale; ISO
    /// §2023:8.3.3.3.3 GR5 makes a floating-point literal's value "the algebraic product of the value of its significand
    /// and the quantity derived by raising ten to the power of the exponent" and nothing more). False for a literal
    /// whose value is not an integer, and for one past <see cref="Int128"/>. The one reader of "is this literal an
    /// integer VALUE": the native exact-integer exponentiation arm keys on it
    /// (<c>NumericRenderer.IntegerLiteralValue</c>) and so does the bind-time lane prediction that must agree with
    /// that arm (<c>FunctionValueLane</c>).</summary>
    public static bool TryGetIntegerValue(string text, out Int128 value)
    {
        value = 0;
        if (!TryParseExact(text, out Int128 sig, out int exp10)) return false;
        while (exp10 < 0 && sig % 10 == 0) { sig /= 10; exp10++; }   // trailing zeros are notation, not scale
        if (exp10 < 0) return false;                                  // a genuinely non-integer value
        for (int i = 0; i < exp10; i++)
        {
            if (Int128.Abs(sig) > Int128.MaxValue / 10) return false; // past Int128
            sig *= 10;
        }
        value = sig;
        return true;
    }

    /// <summary>The exact value of a floating-point numeric literal (ISO §2023:8.3.3.3.3 GR5: "the algebraic product of
    /// the value of its significand and the quantity derived by raising ten to the power of the exponent") as a
    /// canonical fixed-point literal text, <c>1.5E+3</c> → <c>1500</c>, <c>-1.234E-5</c> → <c>-0.00001234</c>,
    /// <c>0.0E+0</c> → <c>0.0</c>, <c>+1.5E+0</c> → <c>+1.5</c> (a written sign is kept). The one expansion the VALUE-clause pipeline applies when a floating-point literal
    /// seeds a FIXED-POINT numeric subject (§2023:13.18.63.3 SR2, a numeric literal whose value shall be representable
    /// exactly, checked downstream on the expanded text). False, with <paramref name="expanded"/> the text unchanged,
    /// when <paramref name="text"/> is not the floating-point form or its exponent's magnitude passes
    /// <see cref="WidestExponent"/>: only a literal §2023:8.3.3.3.3 SR3 has already refused carries such an exponent, and
    /// its expansion would be a text as long as the exponent's value.</summary>
    public static bool TryExpandFloatingPoint(string text, out string expanded)
    {
        expanded = text;
        if (!TryParse(text, out var p) || !p.IsFloating || !p.TryExponent(out int exp) || Math.Abs((long)exp) > WidestExponent)
            return false;
        // The significand's written sign survives the expansion: "If the significand is signed, the floating-point
        // numeric literal is considered to be signed" (§2023:8.3.3.3.3 SR2), and the SR3 test downstream
        // (ValueLiteralScreen.ValidateNumericValue) reads the sign off the text, so dropping a '+' would make +1.5E+0 an
        // unsigned literal.
        string digits = p.Digits;
        int newScale = p.Scale - exp;                     // digits × 10^-scale × 10^exp = digits × 10^-(scale - exp)
        string body;
        if (newScale <= 0) body = digits + new string('0', -newScale);
        else if (newScale >= digits.Length) body = "0." + new string('0', newScale - digits.Length) + digits;
        else body = digits[..^newScale] + "." + digits[^newScale..];
        // canonical: no superfluous leading integer zeros (keep one before a point or alone), no trailing zeros
        // stripped (the fraction digits are the literal's scale, a VALUE 1.50E+0 keeps its two decimals like 1.50)
        int ip = body.IndexOf('.') is >= 0 and var d ? d : body.Length;
        int lead = 0;
        while (lead < ip - 1 && body[lead] == '0') lead++;
        body = body[lead..];
        expanded = p.Sign is { } c ? c + body : body;
        return true;
    }
}
