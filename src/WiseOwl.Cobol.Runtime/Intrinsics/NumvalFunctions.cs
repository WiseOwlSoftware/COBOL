// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Globalization;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Runtime.Intrinsics;

/// <summary>
/// NUMVAL, NUMVAL-C, NUMVAL-F and their validators TEST-NUMVAL, TEST-NUMVAL-C and TEST-NUMVAL-F (ISO §2023:15.67 to §2023:15.69, §2023:15.93 to
/// §2023:15.95). One positional scan per format family answers both a function and its validator, so a value is never taken from a text that the
/// validator refuses: <see cref="NvScan"/> for NUMVAL and NUMVAL-C, <see cref="NvfScan"/> for NUMVAL-F, and <see cref="NumvalCLocaleScan"/> for
/// NUMVAL-C with the LOCALE keyword.
/// </summary>
[GeneratedCodeCallable]
public static class NumvalFunctions
{
    /// <summary>
    /// The NUMVAL-family digit cap: one raise site for the value-producing half.
    /// </summary>
    /// <remarks>
    /// §2023:15.67.3 AR3/r4 (NUMVAL), §2023:15.68.3 AR6/r7 (NUMVAL-C) and §2023:15.69.3 AR2/r3 (NUMVAL-F) all cap argument-1 at
    /// <b>31 digits under native arithmetic, 34 under standard-decimal</b> (35 standard-binary, unreachable,
    /// that mode is loudly refused). At COBOL-85 the cap of the first two is 18 (§1989:A.2.29.3 AR2, §1989:A.2.30.3 AR3). NUMVAL-F counts the digits of the <b>significand</b>, not of the whole
    /// literal, which is why the check sits on each body's own count rather than on a shared scan.
    /// <para><b>The three validators enforce it and the three value producers must too</b>. Without the cap in a value
    /// producer, at <c>--std 2023</c> under <c>&gt;&gt;TURN EC-ARGUMENT-FUNCTION CHECKING ON</c>, with a 34-digit argument,
    /// <c>TEST-NUMVAL</c> and <c>TEST-NUMVAL-C</c> would report position 32, while <c>NUMVAL</c>,
    /// <c>NUMVAL-C</c> and <c>NUMVAL-F</c> would return an <c>Int128.MaxValue</c> saturation artifact
    /// (0141183460469231731687303715884) and execution would continue, the fatal exception condition never set and
    /// a plausible-looking 31-digit number returned instead.</para>
    /// </remarks>
    internal static Int128 DigitCapExceeded(string fn, int digits, int cap, string clause) =>
        RunUnit.Current.Exceptions.Arguments.ArgumentError(
            $"{fn}: argument-1 has more than {cap} digits ({digits} so far), the most it may have ({clause})");

    /// <summary>The §2023:15.67 reject projection of a non-conforming scan: one message per family, shared by the
    /// native (Int128) and standard-decimal (<see cref="NumvalDec"/>) value projections so the two arithmetic
    /// modes cannot drift apart on what they say about the same malformed argument. Returns the §2023:15.3
    /// implementor-defined default (0) with checking off.</summary>
    private static Int128 NumvalReject(NvParse p, string text, int digitCap) =>
        p.CapHit
            ? DigitCapExceeded("NUMVAL", digitCap + 1, digitCap, RunUnit.Current.Exceptions.EditionRule("§1989:A.2.29.3 AR2", "ISO §2023:15.67.3 AR3, AR4"))
            : RunUnit.Current.Exceptions.Arguments.ArgumentError(
                $"NUMVAL argument-1 \"{text}\" does not conform to the {RunUnit.Current.Exceptions.EditionRule("§1989:A.2.29.3 AR1", "§2023:15.67.3")} formats (first character "
                + $"in error at position {p.ErrPos}{RunUnit.Current.Exceptions.EditionRule("", "; §2023:15.93 TEST-NUMVAL reports the same position")})");

    // ── The SDIDI projections of the same scans ────────────────
    // §2023:15.4.1: under a standard arithmetic mode "the returned value for numeric and integer functions is
    // contained in a temporary standard data item in the intermediate form defined for the arithmetic mode in
    // effect", the SDIDI (§2023:8.8.1.5.2, 34 digits). §2023:15.67.4 RV1 / §2023:15.68.4 RV1 fix that value with no latitude
    // ("the numeric value represented by argument-1"), and §2023:15.69.4 RV3 says it outright for NUMVAL-F ("If
    // standard-decimal arithmetic is in effect, the returned value is the numeric value represented by
    // argument-1", where r2 grants native arithmetic only an approximation, which the implementor resolves to the
    // same exact value). So the value is the scan's (sign, unscaled, frac[, exp]) lifted to
    // CobolDec exactly at the parsed scale in every mode, no working scale, no receiver, no ≥6/≥9 floor. A native Int128
    // projection at a fixed working scale would not do: a receiver-less DISPLAY of NUMVAL("1.2345678") would print 1.234567, and a 34-digit
    // argument (legal under the r4 cap) would rescale past the Int128 carrier and render a saturation artifact
    // (170141183460469231731687303715884.105727) as if it were the value. The digit cap keeps the significand
    // ≤34 digits, which Int128 carries exactly, so the lift itself never rounds; NUMVAL-F's E-exponent can reach
    // past decimal128's range and passes through the one §2023:8.8.1.5.2 GR2 range check (CobolDec.FromParsed).
    //
    // The whole family reaches here under native arithmetic too. §2023:15.4.1's closing
    // sentence withdraws the implementor latitude "unless otherwise specified in the function definition", and
    // §2023:15.67.4 RV1 / §2023:15.68.4 RV1 specify it (with no arithmetic-mode qualification) so the native value of NUMVAL
    // and NUMVAL-C is the parsed value exactly, and only the representation is the implementor's. NUMVAL-F is the
    // one whose definition leaves the native value an approximation (§2023:15.69.4 RV2, which is why r3 states the
    // standard-decimal value separately); the implementor's determination is the same exact value, because another
    // approximation would make the value depend on the receiver (an Int128 truncation at a receiver-capped working
    // scale for a fixed-point receiver, a binary64 for the rest) and round a fixed-point receiver's value twice.
    //
    // One digitCap convention for the whole family: the omitted default is the NATIVE cap 31 (§2023:15.67.3 AR3), and
    // the emitter names the cap exactly when the mode's cap differs (FunctionSettings.DigitCapFlag, keyed on
    // ArithmeticModes.NumvalDigitCap and the edition, against its DefaultDigitCap = 31). These four bodies default to 31, as
    // every Int128 body and every TEST- validator do;
    // a default of 34 would admit 34 digits silently under native arithmetic.

    /// <summary>NUMVAL's §2023:15.67.4 RV1 value as an SDIDI, exact at the parsed scale: the projection every
    /// arithmetic mode uses (see the family comment above). Same <see cref="NvScan"/>, same reject projection as
    /// the TEST- validator, so the value can never accept what the validator rejects.</summary>
    /// <param name="text">Argument-1.</param>
    /// <param name="commaMode">DECIMAL-POINT IS COMMA.</param>
    /// <param name="digitCap">The mode's digit cap.</param>
    /// <param name="spacesBeforeFirstDigitIgnored">The edition's embedded-space rule (<see cref="NvScan"/>): from 2014.</param>
    [GeneratedCodeCallable]
    public static CobolDec NumvalDec(string text, bool commaMode = false, int digitCap = 31, bool spacesBeforeFirstDigitIgnored = true)
    {
        NvParse p = NvScan(text, commaMode, "", false, digitCap, allowGroup: false, spacesBeforeFirstDigitIgnored: spacesBeforeFirstDigitIgnored);
        if (p.ErrPos != 0) return CobolDec.From(NumvalReject(p, text, digitCap), 0);
        return CobolDec.From(p.Neg ? -p.Unscaled : p.Unscaled, p.Frac);
    }

    /// <summary>NUMVAL-C's §2023:15.68.4 RV1 value as an SDIDI, exact at the parsed scale: the projection every
    /// arithmetic mode uses; the currency and grouping rules are the one scan's. <paramref name="contentUnrestricted"/> is
    /// the COBOL-85 rule (<c>DialectBehavior.NumvalCCurrencyContentRules</c> inactive): the 1989 module
    /// puts no rule on argument-2's characters (§1989:A.2.30.3 AR1, AR4), so §2023:15.68.3 AR2's content screen is not
    /// applied and the scan looks for the currency string as written.</summary>
    /// <param name="text">Argument-1.</param>
    /// <param name="currency">Argument-2, the currency string, or the program's own when it is not written.</param>
    /// <param name="commaMode">Whether DECIMAL-POINT IS COMMA applies.</param>
    /// <param name="anycase">Whether the ANYCASE phrase is written, so the currency string matches in either case.</param>
    /// <param name="digitCap">The largest number of digits the arithmetic in effect admits.</param>
    /// <param name="classification">The locale in effect for character classification, or null when there is none.</param>
    /// <param name="contentUnrestricted">Whether any character is admitted in the currency string, as in COBOL-85.</param>
    [GeneratedCodeCallable]
    public static CobolDec NumvalCDec(string text, string currency, bool commaMode = false, bool anycase = false,
                                      int digitCap = 31, LocaleFacts? classification = null, bool contentUnrestricted = false)
    {
        if (!contentUnrestricted && CurrencyStringViolatesContentRules(currency))
            return CobolDec.From(NumvalCInvalidCurrency(currency), 0);
        NvParse p = NvScan(text, commaMode, currency, anycase, digitCap, allowGroup: true, classification);
        if (p.ErrPos != 0) return CobolDec.From(NumvalCReject(p, text, digitCap), 0);
        return CobolDec.From(p.Neg ? -p.Unscaled : p.Unscaled, p.Frac);
    }

    /// <summary>NUMVAL-F's value in every arithmetic mode (§2023:15.69.4 RV3's exact value as an SDIDI; native and
    /// standard-binary arithmetic are granted "an approximation" by r2, which the implementor resolves to the same value so
    /// the function has one value in every channel):
    /// significand × 10^(exponent − fraction digits), through the §2023:8.8.1.5.2 GR2 range check (a 4-digit
    /// E-exponent can exceed decimal128's ±6144 adjusted exponent, EC-SIZE-OVERFLOW / underflow, the same
    /// disposition every SDIDI operation result gets). <paramref name="mode"/> is the INTERMEDIATE ROUNDING
    /// mode (§2023:11.9.11) the range check's subnormal re-round uses. <paramref name="exponentDigits"/> and
    /// <paramref name="embeddedSpacesIgnored"/> are the edition's argument rules (<see cref="NvfScan"/>).</summary>
    /// <param name="mode">The rounding of the intermediate result.</param>
    /// <param name="text">Argument-1.</param>
    /// <param name="commaMode">Whether DECIMAL-POINT IS COMMA applies.</param>
    /// <param name="digitCap">The largest number of digits the arithmetic in effect admits.</param>
    /// <param name="exponentDigits">The largest number of digits the exponent may have in the edition: 3 or 4.</param>
    /// <param name="embeddedSpacesIgnored">Whether the edition ignores a space that stands outside the digits of the
    /// significand.</param>
    [GeneratedCodeCallable]
    public static CobolDec NumvalFDec(CobolRounding mode, string text, bool commaMode = false, int digitCap = 31, int exponentDigits = 4,
                                      bool embeddedSpacesIgnored = true)
    {
        NvfParse p = NvfScan(text, commaMode, digitCap, exponentDigits, embeddedSpacesIgnored, capacityExponent: null);
        if (p.ErrPos != 0) return CobolDec.From(NumvalFReject(p, text, digitCap), 0);
        return CobolDec.FromParsed(p.Neg ? -p.Unscaled : p.Unscaled, p.Exp - p.Frac, mode);
    }

    /// <summary>NUMVAL-F's value converted once into a BINARY32 receiver of an ACCEPT device transfer (ISO §2023:14.6.8.3 GR2: "in a manner
    /// consistent with the specifications of ISO/IEC 60559:2020", one correctly rounded conversion):
    /// <see cref="CobolFloat.ScaledToSingle"/> of the scan's exact (significand, scale). Narrowing
    /// <see cref="NumvalFDouble"/> would round twice: a text a hair above a binary32 midpoint lands on that
    /// midpoint in binary64 and the cast then ties to even. The result is returned as the binary64 that holds the
    /// binary32 exactly, so the caller's <c>(float)</c> cast is exact (the <see cref="FloatResultant"/>
    /// convention). Same scan and reject projection as <see cref="NumvalFDouble"/>; <paramref name="exponentDigits"/> and
    /// <paramref name="embeddedSpacesIgnored"/> are the edition's argument rules (<see cref="NvfScan"/>).</summary>
    /// <param name="text">Argument-1.</param>
    /// <param name="commaMode">Whether DECIMAL-POINT IS COMMA applies.</param>
    /// <param name="digitCap">The largest number of digits the arithmetic in effect admits.</param>
    /// <param name="exponentDigits">The largest number of digits the exponent may have in the edition: 3 or 4.</param>
    /// <param name="embeddedSpacesIgnored">Whether the edition ignores a space that stands outside the digits of the
    /// significand.</param>
    [CorrectlyRounded]
    public static double NumvalFSingle(string text, bool commaMode = false, int digitCap = 31, int exponentDigits = 4,
                                       bool embeddedSpacesIgnored = true)
    {
        NvfParse p = NvfScan(text, commaMode, digitCap, exponentDigits, embeddedSpacesIgnored, capacityExponent: null);
        if (p.ErrPos != 0) return (double)NumvalFReject(p, text, digitCap);
        // The scan accumulates a non-negative magnitude below 10^digitCap (the cap is tested BEFORE each digit and
        // is at most 34), so negating it is total: Int128.MinValue is unreachable here;
        // CobolIntrinsicsMinValueTests pins the largest admitted significand.
        return CobolFloat.ScaledToSingle(p.Neg ? -p.Unscaled : p.Unscaled, p.Frac - p.Exp);
    }

    /// <summary>NUMVAL-F's value as the one correctly rounded binary64 of the scan's exact (significand, scale): the text
    /// of an ACCEPT device transfer into a binary64 receiver (<see cref="IO.AcceptSource.DeviceFloat"/>), where the record
    /// is the NUMVAL-F argument format and no function-reference lands it. The function reference does not use it:
    /// <c>FUNCTION NUMVAL-F</c> returns <see cref="NumvalFDec"/>'s exact value in every channel, and a
    /// COMP-2 receiver converts that exact value once, so the binary64 here and the one the receiver stores are the
    /// same number. The conversion is <see cref="CobolFloat.ScaledToDouble"/>, the one correctly rounded scaled→binary64
    /// conversion (as <see cref="NumvalFSingle"/> is <see cref="CobolFloat.ScaledToSingle"/>), never a
    /// multiply chain of two roundings; a magnitude past binary64 is ±Infinity. Same scan, same reject projection as the
    /// twins; <paramref name="exponentDigits"/> and <paramref name="embeddedSpacesIgnored"/> are the edition's argument rules
    /// (<see cref="NvfScan"/>).</summary>
    /// <param name="text">Argument-1.</param>
    /// <param name="commaMode">Whether DECIMAL-POINT IS COMMA applies.</param>
    /// <param name="digitCap">The largest number of digits the arithmetic in effect admits.</param>
    /// <param name="exponentDigits">The largest number of digits the exponent may have in the edition: 3 or 4.</param>
    /// <param name="embeddedSpacesIgnored">Whether the edition ignores a space that stands outside the digits of the
    /// significand.</param>
    [CorrectlyRounded]
    public static double NumvalFDouble(string text, bool commaMode = false, int digitCap = 31, int exponentDigits = 4,
                                       bool embeddedSpacesIgnored = true)
    {
        NvfParse p = NvfScan(text, commaMode, digitCap, exponentDigits, embeddedSpacesIgnored, capacityExponent: null);
        if (p.ErrPos != 0) return (double)NumvalFReject(p, text, digitCap);
        // A non-negative magnitude below 10^digitCap, so the negation is total (see NumvalFSingle).
        return CobolFloat.ScaledToDouble(p.Neg ? -p.Unscaled : p.Unscaled, p.Frac - p.Exp);
    }

    /// <summary>The §2023:15.69 reject projection: shared by <see cref="NumvalFSingle"/>, <see cref="NumvalFDouble"/> and
    /// <see cref="NumvalFDec"/> (see <see cref="NumvalReject"/>).</summary>
    private static Int128 NumvalFReject(NvfParse p, string text, int digitCap) =>
        p.CapHit
            ? DigitCapExceeded("NUMVAL-F", digitCap + 1, digitCap, "ISO §2023:15.69.3 AR2, AR3")
            : RunUnit.Current.Exceptions.Arguments.ArgumentError(
                $"NUMVAL-F argument-1 \"{text}\" does not conform to the §2023:15.69.3 format (first character "
                + $"in error at position {p.ErrPos}; §2023:15.95 TEST-NUMVAL-F reports the same position)");

    /// <summary>TEST-NUMVAL-F (§2023:15.95, COBOL-2014+): 0 if the string conforms to the NUMVAL-F format; else the
    /// 1-based position of the first character in error (an embedded space inside the significand ⇒ the first
    /// non-space after it, r b.1; a significand longer than the cap ⇒ the cap+1-th significand digit, r b.2;
    /// a standard-decimal magnitude past the SDIDI's ±6144 range ⇒ the exponent's first digit, r b.6);
    /// else (all spaces, empty, or a valid-but-incomplete string like <c>" +."</c>) LENGTH+1
    /// (r c). A projection of the one <see cref="NvfScan"/> the NUMVAL-F value path also rides.</summary>
    /// <param name="text">Argument-1.</param>
    /// <param name="commaMode">Whether DECIMAL-POINT IS COMMA applies.</param>
    /// <param name="digitCap">The §2023:15.95.4 RV1b sub-note cap, 31 native, 34 standard-decimal; the emitter's
    /// <c>DigitCapFlag</c>, exactly as TEST-NUMVAL/TEST-NUMVAL-C already receive it (a hardcoded 31 would not
    /// follow the mode's cap).</param>
    /// <param name="exponentDigits">The edition's exponent width: 3 at 2002, 4 from 2014 (<see cref="NvfScan"/>).</param>
    /// <param name="embeddedSpacesIgnored">Whether §2014:15.64.2 AR5 ignores an embedded space outside the significand's digits
    /// (inside the exponent's digits, or after a lone decimal point before the first digit): from 2014, not at 2002, whose
    /// figure alone admits spaces (<see cref="NvfScan"/>).</param>
    /// <param name="capacityExponent">The largest adjusted exponent the mode's standard intermediate data item admits for the
    /// r1b.6 leg, or null where the edition and mode state no such leg (the emitter's <c>ArithmeticModes.NumvalFCapacityExponent</c>).</param>
    [GeneratedCodeCallable]
    public static long TestNumvalF(string text, bool commaMode = false, int digitCap = 31, int exponentDigits = 4,
                                   bool embeddedSpacesIgnored = true, int? capacityExponent = null) =>
        TestNumvalFText(text, commaMode, digitCap, exponentDigits, embeddedSpacesIgnored, capacityExponent);

    /// <summary><see cref="TestNumvalF"/> of an argument examined where it stands: the first character in error ends it.</summary>
    /// <param name="text">Argument-1.</param>
    /// <param name="commaMode">Whether DECIMAL-POINT IS COMMA applies.</param>
    /// <param name="digitCap">The §2023:15.95.4 RV1b sub-note cap, 31 native, 34 standard-decimal; the emitter's
    /// <c>DigitCapFlag</c>, exactly as TEST-NUMVAL/TEST-NUMVAL-C already receive it (a hardcoded 31 would not
    /// follow the mode's cap).</param>
    /// <param name="exponentDigits">The edition's exponent width: 3 at 2002, 4 from 2014 (<see cref="NvfScan"/>).</param>
    /// <param name="embeddedSpacesIgnored">Whether §2014:15.64.2 AR5 ignores an embedded space outside the significand's digits
    /// (inside the exponent's digits, or after a lone decimal point before the first digit): from 2014, not at 2002, whose
    /// figure alone admits spaces (<see cref="NvfScan"/>).</param>
    /// <param name="capacityExponent">The largest adjusted exponent the mode's standard intermediate data item admits for the
    /// r1b.6 leg, or null where the edition and mode state no such leg (the emitter's <c>ArithmeticModes.NumvalFCapacityExponent</c>).</param>
    [GeneratedCodeCallable]
    public static long TestNumvalFText(ExaminedText text, bool commaMode = false, int digitCap = 31, int exponentDigits = 4,
                                   bool embeddedSpacesIgnored = true, int? capacityExponent = null)
    {
        // §2023:15.95.4 RV1b.6: a conforming scan can still carry the capacity
        // flag, TEST-NUMVAL-F reports it; the value twins do not (their own range check disposes).
        NvfParse p = NvfScan(text, commaMode, digitCap, exponentDigits, embeddedSpacesIgnored, capacityExponent);
        return p.ErrPos != 0 ? p.ErrPos : p.CapPos;
    }

    /// <summary>The §2023:15.68.3 AR2 runtime reject of an invalid argument-2 of <see cref="NumvalCDec"/> (TEST-NUMVAL-C
    /// carries its own r1c LENGTH+1 leg beside its own raise).</summary>
    private static Int128 NumvalCInvalidCurrency(string currency) =>
        RunUnit.Current.Exceptions.Arguments.ArgumentError(
            $"NUMVAL-C argument-2 \"{currency}\" shall contain at least one non-space character and none "
            + "of the digits 0-9, the characters '*' '+' '-' ',' '.', or the letter pair CR/DB in any "
            + "case (§2023:15.68.3 AR2)");

    /// <summary>The §2023:15.68 reject projection of <see cref="NumvalCDec"/> (see <see cref="NumvalReject"/>).</summary>
    private static Int128 NumvalCReject(NvParse p, string text, int digitCap) =>
        p.CapHit
            ? DigitCapExceeded("NUMVAL-C", digitCap + 1, digitCap, RunUnit.Current.Exceptions.EditionRule("§1989:A.2.30.3 AR3", "ISO §2023:15.68.3 AR6, AR7"))
            : RunUnit.Current.Exceptions.Arguments.ArgumentError(
                $"NUMVAL-C argument-1 \"{text}\" does not conform to either {RunUnit.Current.Exceptions.EditionRule("§1989:A.2.30.3 AR1", "§2023:15.68.3 AR4a")} format "
                + $"(first character in error at position {p.ErrPos}{RunUnit.Current.Exceptions.EditionRule("", "; §2023:15.94 TEST-NUMVAL-C reports the same position")})");

    /// <summary>§2023:15.68.3 AR2's content bans on the currency string (after the rule's own edge-space trim):
    /// empty/all-space, any digit 0-9, any of <c>* + - , .</c> (the characters are named outright, the
    /// comma/period ban does not flex with DECIMAL-POINT IS COMMA), or a CR/DB letter pair in any case.
    /// The one copy of the rule: the binder asks it of a literal argument-2 at compile time
    /// (<c>NumvalCBinder.BindNumvalCFamily</c>, COBOL1627) and NUMVAL-C and TEST-NUMVAL-C of a data item's content at run time
    /// (§2023:15.94.3 AR1 mirrors the argument rules), each only where the edition has the rule (from 2002,
    /// <c>DialectBehavior.NumvalCCurrencyContentRules</c>; TEST-NUMVAL-C is itself a 2002 function).</summary>
    /// <param name="currency">The currency string to check.</param>
    public static bool CurrencyStringViolatesContentRules(string currency)
    {
        string cur = currency.Trim();
        return cur.Length == 0
            || cur.Any(c => char.IsAsciiDigit(c) || c is '*' or '+' or '-' or ',' or '.')
            || cur.Contains("CR", StringComparison.OrdinalIgnoreCase)   // not a COBOL word: a currency-string character test on data
            || cur.Contains("DB", StringComparison.OrdinalIgnoreCase);   // not a COBOL word: a currency-string character test on data
    }

    // ── The §2023:15.93/§2023:15.94 TEST validators: position-reporting scanners beside their value parsers ────────────

    /// <summary>TEST-NUMVAL (§2023:15.93.4): 0 when argument-1 conforms to the §2023:15.67.3 NUMVAL formats (r1a); else
    /// the 1-based ordinal position of the first character in error (r1b, an embedded space after the first
    /// digit reports the first NON-space character following it, sub-note 1: <c>"0 1"</c> → 3; the
    /// <paramref name="digitCap"/>+1-th digit reports its own position, sub-notes 2/4, 31 native, 34
    /// standard-decimal and 2002's STANDARD [sub-note 3's standard-binary 35 is in
    /// <c>ArithmeticModes.NumvalDigitCap</c> and unreachable: the mode is declined at bind);
    /// else, no specific character in error: zero-length, only spaces, or valid-but-incomplete like
    /// <c>" +."</c>, LENGTH+1 (r1c). A pure projection of the one <see cref="NvScan"/> the NUMVAL value path also rides:
    /// positions are ordinal in the original string, which is exactly why the scan never
    /// pre-normalizes.</summary>
    /// <param name="text">Argument-1.</param>
    /// <param name="commaMode">Whether DECIMAL-POINT IS COMMA applies.</param>
    /// <param name="digitCap">The largest number of digits the arithmetic in effect admits.</param>
    /// <param name="spacesBeforeFirstDigitIgnored">Whether the edition ignores a space before the first digit, as from
    /// 2014.</param>
    [GeneratedCodeCallable]
    public static long TestNumval(string text, bool commaMode = false, int digitCap = 31, bool spacesBeforeFirstDigitIgnored = true) =>
        TestNumvalText(text, commaMode, digitCap, spacesBeforeFirstDigitIgnored);

    /// <summary><see cref="TestNumval"/> of an argument examined where it stands: the first character in error ends it.</summary>
    /// <param name="text">Argument-1.</param>
    /// <param name="commaMode">Whether DECIMAL-POINT IS COMMA applies.</param>
    /// <param name="digitCap">The largest number of digits the arithmetic in effect admits.</param>
    /// <param name="spacesBeforeFirstDigitIgnored">Whether the edition ignores a space before the first digit, as from
    /// 2014.</param>
    [GeneratedCodeCallable]
    public static long TestNumvalText(ExaminedText text, bool commaMode = false, int digitCap = 31, bool spacesBeforeFirstDigitIgnored = true) =>
        NvScan(text, commaMode, "", false, digitCap, allowGroup: false, spacesBeforeFirstDigitIgnored: spacesBeforeFirstDigitIgnored).ErrPos;

    /// <summary>TEST-NUMVAL-C (§2023:15.94.4): the §2023:15.93.4-shaped verdict over the §2023:15.68.3 NUMVAL-C formats,
    /// <c>[sp] [sign] [sp] [currency] [sp] digits[,digits]… [dec [digits]] [sp]</c> (format A, sign BEFORE the
    /// currency) or <c>[sp] [currency] [sp] digits… [sp] [sign|CR|DB] [sp]</c> (format B, trailing sign). The
    /// currency (argument-2, or the binder-injected compilation-unit currency, §2023:15.68.3 AR3) matches character
    /// for character (r4a): case-folded under ANYCASE (r4f); it appears at most once, BEFORE the digits (no
    /// trailing-currency or currency-then-sign form). Grouping separators are ARBITRARY-length digit groups
    /// (r4a's <c>digit [, digit]…</c>, no 3-digit constraint; <c>"1,23,4.5"</c> conforms) and are illegal
    /// after the decimal separator; DECIMAL-POINT is comma swaps the two roles (r4d). Verdicts: 0 (r1a) /
    /// first-error position (r1b, same sub-notes as TEST-NUMVAL) / LENGTH+1 (r1c). <paramref name="contentUnrestricted"/> is the
    /// COBOL-2002 rule (<c>DialectBehavior.TestNumvalCImportsNumvalCArgumentRules</c> inactive): §2002:15.76.2 AR2 asks
    /// argument-2 only the class of argument-1, so the content screen is not applied and the scan looks for the currency string as written.</summary>
    /// <param name="text">Argument-1.</param>
    /// <param name="currency">Argument-2, the currency string, or the program's own when it is not written.</param>
    /// <param name="commaMode">Whether DECIMAL-POINT IS COMMA applies.</param>
    /// <param name="anycase">Whether the ANYCASE phrase is written, so the currency string matches in either case.</param>
    /// <param name="digitCap">The largest number of digits the arithmetic in effect admits.</param>
    /// <param name="classification">The locale in effect for character classification, or null when there is none.</param>
    /// <param name="contentUnrestricted">Whether any character is admitted in the currency string, as in COBOL-85.</param>
    [GeneratedCodeCallable]
    public static long TestNumvalC(string text, string currency, bool commaMode = false, bool anycase = false,
        int digitCap = 31, LocaleFacts? classification = null, bool contentUnrestricted = false) =>
        TestNumvalCText(text, currency, commaMode, anycase, digitCap, classification, contentUnrestricted);

    /// <summary><see cref="TestNumvalC"/> of an argument examined where it stands: the first character in error ends it.</summary>
    /// <param name="text">Argument-1.</param>
    /// <param name="currency">Argument-2, the currency string, or the program's own when it is not written.</param>
    /// <param name="commaMode">Whether DECIMAL-POINT IS COMMA applies.</param>
    /// <param name="anycase">Whether the ANYCASE phrase is written, so the currency string matches in either case.</param>
    /// <param name="digitCap">The largest number of digits the arithmetic in effect admits.</param>
    /// <param name="classification">The locale in effect for character classification, or null when there is none.</param>
    /// <param name="contentUnrestricted">Whether any character is admitted in the currency string, as in COBOL-85.</param>
    [GeneratedCodeCallable]
    public static long TestNumvalCText(ExaminedText text, string currency, bool commaMode = false, bool anycase = false,
        int digitCap = 31, LocaleFacts? classification = null, bool contentUnrestricted = false)
    {
        // §2023:15.68.3 AR2 via §2023:15.94.3 AR1, an invalid runtime currency raises EC-ARGUMENT-FUNCTION; the
        // checking-off verdict is the r1c "no specific character in error" LENGTH+1 leg (no character OF
        // ARGUMENT-1 is in error, the argument-2 is, and 0 would falsely certify conformance).
        if (!contentUnrestricted && CurrencyStringViolatesContentRules(currency))
        {
            RunUnit.Current.Exceptions.Arguments.ArgumentError(
                $"TEST-NUMVAL-C argument-2 \"{currency}\" shall contain at least one non-space character and "
                + "none of the digits 0-9, the characters '*' '+' '-' ',' '.', or the letter pair CR/DB in "
                + "any case (§2023:15.68.3 AR2 via §2023:15.94.3 AR1)");
            return text.Length + 1;
        }
        return NvScan(text, commaMode, currency, anycase, digitCap, allowGroup: true, classification).ErrPos;
    }

    // ── NUMVAL-C and TEST-NUMVAL-C with the LOCALE keyword (ISO §2023:15.68.3 AR5, §2023:15.94.3 AR1) ─────────────────────────

    /// <summary>NUMVAL-C LOCALE's §2023:15.68.4 RV1 value as an SDIDI, exact at the parsed scale (the same lift as
    /// <see cref="NumvalCDec"/>): the projection every arithmetic mode uses; the omitted
    /// <paramref name="digitCap"/> is the family's one convention, the NATIVE §2023:15.67.3 AR3 cap.</summary>
    /// <param name="text">Argument-1.</param>
    /// <param name="localeTag">The locale-name of the LOCALE phrase as a language tag, or null for the current
    /// locale.</param>
    /// <param name="anycase">Whether the ANYCASE phrase is written, so the currency string matches in either case.</param>
    /// <param name="digitCap">The largest number of digits the arithmetic in effect admits.</param>
    [GeneratedCodeCallable]
    public static CobolDec NumvalCLocaleDec(string text, string? localeTag, bool anycase = false, int digitCap = 31)
    {
        NvParse p = NumvalCLocaleScan.NvScanLocale(text, localeTag, anycase, digitCap, "NUMVAL-C");
        if (p.ErrPos != 0) return CobolDec.From(NumvalCLocaleReject(p, text, digitCap), 0);
        return CobolDec.From(p.Neg ? -p.Unscaled : p.Unscaled, p.Frac);
    }

    /// <summary>TEST-NUMVAL-C with the LOCALE keyword (§2023:15.94.4 over the §2023:15.68.3 AR5 language): 0, the first
    /// error position (r1 b, under a template alternation the reported position is 1 + the longest prefix any
    /// admissible template consumes, which realizes r1 b.1's "first non-space character following the spaces"
    /// example verbatim), or LENGTH+1 (r1 c, every character admissible but the scan ran off the end).
    /// Never raises EC-ARGUMENT-FUNCTION for content (reporting it is the function's purpose); the locale
    /// conditions still gate.</summary>
    /// <param name="text">Argument-1.</param>
    /// <param name="localeTag">The locale-name of the LOCALE phrase as a language tag, or null for the current
    /// locale.</param>
    /// <param name="anycase">Whether the ANYCASE phrase is written, so the currency string matches in either case.</param>
    /// <param name="digitCap">The largest number of digits the arithmetic in effect admits.</param>
    [GeneratedCodeCallable]
    public static long TestNumvalCLocale(string text, string? localeTag, bool anycase = false, int digitCap = 31)
        => NumvalCLocaleScan.NvScanLocale(text, localeTag, anycase, digitCap, "TEST-NUMVAL-C").ErrPos;

    private static Int128 NumvalCLocaleReject(NvParse p, string text, int digitCap) =>
        p.CapHit
            ? DigitCapExceeded("NUMVAL-C", digitCap + 1, digitCap, "ISO §2023:15.68.3 AR6, AR7")
            : RunUnit.Current.Exceptions.Arguments.ArgumentError(
                $"NUMVAL-C argument-1 \"{text}\" is not in a format consistent with locale category LC_MONETARY "
                + $"in the locale in use (ISO §2023:15.68.3 AR5 b; first character in error at position {p.ErrPos}; "
                + "§2023:15.94 TEST-NUMVAL-C reports the same position)");

    // ── The one positional format scan per family ─────────────────────────────────────────────
    // §2023:15.67.3 (NUMVAL) and §2023:15.68.3 AR4a (NUMVAL-C) share one grammar shape: [sp] [sign] [sp] [currency] [sp]
    // digit-groups [dec [digits]] [sp] [trailing sign|CR|DB] [sp], differing only in whether a currency and
    // grouping separators are admitted. §2023:15.69.3 (NUMVAL-F) is the E-form. Each scan validates positionally
    // (the §2023:15.93/94/95 error-position contract, r1b/r1c) and accumulates the value in the same pass, so the
    // TEST- twins and the value functions are projections of one parse and can never disagree about what
    // conforms. There is no remove-then-scan step (Trim/Replace pre-normalization): that would value a TAB-led
    // argument clean, "-12-" positive, an embedded significand space clean, and a conforming "R123.45CR" 0 when
    // the currency Replace consumes the R of CR. The digit cap is tested before accumulating, so the cap+1-th digit reports its own position
    // (§2023:15.93.4 RV1b sub-notes 2/4) and the accumulator can never saturate into a plausible value.

    /// <summary>One scan's result: <c>ErrPos</c> 0 = conforming (the TEST- verdict), else the 1-based first
    /// error position (LENGTH+1 for the no-specific-character legs); <c>CapHit</c> distinguishes the digit-cap
    /// error so value projections raise the dedicated §2023:15.67.3 AR3/r4-family message; the value fields are
    /// meaningful only when <c>ErrPos</c> is 0.</summary>
    internal readonly record struct NvParse(long ErrPos, bool CapHit, bool Neg, Int128 Unscaled, int Frac);

    /// <param name="text">Argument-1.</param>
    /// <param name="commaMode">Whether DECIMAL-POINT IS COMMA applies.</param>
    /// <param name="currency">The currency string, or an empty string for NUMVAL, which has none.</param>
    /// <param name="anycase">Whether the currency string matches in either case.</param>
    /// <param name="digitCap">The largest number of digits the arithmetic in effect admits.</param>
    /// <param name="allowGroup">Whether grouping separators may stand between the digits.</param>
    /// <param name="classification">The locale in effect for character classification, or null when there is none.</param>
    /// <param name="spacesBeforeFirstDigitIgnored">NUMVAL's §2014:15.62.2 AR2 (§2023:15.67.3 AR2): "Embedded spaces in argument-1
    /// are ignored only if they appear before the first digit" - from 2014, for NUMVAL alone (NUMVAL-C has no such rule,
    /// §2023:15.68.3 AR4e). The figure already admits every space before the first digit but one after a lone decimal
    /// point, so that space is the one this decides: ignored from 2014 (" . 5" conforms), the first character in error at
    /// 85 and 2002, whose figure alone admits spaces (§1989:A.2.29.3 AR1, §2002:15.54.2 AR1; " . 5" → 3).</param>
    private static NvParse NvScan(ExaminedText text, bool commaMode, string currency, bool anycase,
        int digitCap, bool allowGroup, LocaleFacts? classification = null, bool spacesBeforeFirstDigitIgnored = false)
    {
        // The figure brackets the currency (§2023:15.68.3 AR4a), so the content is read with it and, when that reading fails,
        // without it. The first character in error (§2023:15.94.4 RV1b) is the first one no conforming content could have there:
        // the further of the two readings.
        NvParse with = NvScanAs(text, commaMode, currency, anycase, digitCap, allowGroup, classification, spacesBeforeFirstDigitIgnored);
        if (with.ErrPos == 0 || currency.Length == 0) return with;
        NvParse without = NvScanAs(text, commaMode, "", false, digitCap, allowGroup, null, spacesBeforeFirstDigitIgnored);
        return without.ErrPos == 0 || without.ErrPos > with.ErrPos ? without : with;
    }

    /// <summary>One reading of the content for <see cref="NvScan"/>: with the currency string where the text has it, or, given an
    /// empty <paramref name="currency"/>, without one.</summary>
    private static NvParse NvScanAs(ExaminedText argument, bool commaMode, string currency, bool anycase,
        int digitCap, bool allowGroup, LocaleFacts? classification, bool spacesBeforeFirstDigitIgnored)
    {
        var text = new TextCursor(argument);
        char dec = commaMode ? ',' : '.';
        char group = commaMode ? '.' : ',';
        string cur = currency.Trim();                                 // r2: argument-2's edge spaces are ignored
        // §2023:15.68.3 AR4f: ANYCASE matches the currency "as if all uppercase letters in argument-1 and in the currency
        // string were replaced by their corresponding lowercase letters as specified in the rules for the LOWER-CASE
        // function without the LOCALE argument" - the one fold (CobolLocale.FoldLower, the module's CHARACTER
        // CLASSIFICATION per §2023:15.57.4 RV3 when it has one), applied to the comparison images only: it is
        // length-preserving, so every error position stays ordinal in the original text (the
        // uppercase fold of OrdinalIgnoreCase would disagree with FIND-STRING and SUBSTITUTE).
        string matchCur = anycase ? CobolLocale.FoldLower(cur, classification) : cur;
        int n = text.Length, i = 0, digits = 0, frac = -1;
        Int128 unscaled = 0;
        bool anyDigit = false, sawDot = false, leadSign = false, neg = false, pendingGroup = false;
        while (i < n && text[i] == ' ') i++;                          // leading space-string (§2023:15.67.3 AR2, SPACE only)
        if (i < n && text[i] is '+' or '-') { leadSign = true; neg = text[i] == '-'; i++; }   // format-A sign, BEFORE the currency
        while (i < n && text[i] == ' ') i++;
        // The at-most-once currency, at its r4a position: "matching character for character the currency string", so of a partly
        // matching string the characters that match conform, and the one that does not is the first in error ("EUX 5" with EUR → 3,
        // as "12CX" → 4 below); text that ends inside it is valid but incomplete (r1c, LENGTH+1).
        var there = text.Span(i, Math.Min(cur.Length, n - i));
        int matched = (anycase ? CobolLocale.FoldLower(there.ToString(), classification) : there).CommonPrefixLength(matchCur);
        i += matched;
        if (matched > 0 && matched < cur.Length) return new(i + 1, false, false, 0, 0);
        while (i < n && text[i] == ' ') i++;                          // spaces after the currency / before the first digit
        for (; i < n; i++)                                            // digit groups + one decimal separator
        {
            char c = text[i];
            if (char.IsAsciiDigit(c))
            {
                anyDigit = true;
                pendingGroup = false;                                 // r4a: a grouping separator is ", digit" - a digit clears it
                if (++digits > digitCap) return new(i + 1, true, false, 0, 0);   // r1b sub-notes 2/4
                unscaled = unscaled * 10 + (c - '0');
                if (frac >= 0) frac++;
                continue;
            }
            // §2023:15.68.3 AR4a: a grouping separator is `digit [ , digit ] ...` - admitted only as ", digit", never
            // doubled and never ahead of the decimal separator, a space, a sign or the end of the text.
            // Grouping only BEFORE the decimal separator (§2023:15.68.4 RV2).
            if (allowGroup && c == group && !sawDot && anyDigit && !pendingGroup) { pendingGroup = true; continue; }
            if (pendingGroup) break;
            if (c == dec && !sawDot) { sawDot = true; frac = 0; continue; }
            if (c == ' ' && sawDot && !anyDigit && spacesBeforeFirstDigitIgnored) continue;
            break;
        }
        // A grouping separator no digit followed: the character that is not a digit is the first one in error
        // (§2023:15.94.4 RV1b); text that ends right after the separator is valid-but-incomplete (r1c, LENGTH+1).
        if (pendingGroup) return new(i < n ? i + 1 : n + 1, false, false, 0, 0);
        // No digit anywhere: a scan that broke on a real character reports that character (r1b, e.g. a
        // misplaced sign); a scan that ran off the end with only valid-but-incomplete content (" +.",
        // all-spaces, zero-length) is the r1c LENGTH+1 leg.
        if (!anyDigit) return new(i < n ? i + 1 : n + 1, false, false, 0, 0);
        while (i < n && text[i] == ' ') i++;                          // spaces before a trailing sign
        if (i < n)
        {
            char c = text[i];
            // Format-B trailing sign / CR / DB (any case, §2023:15.67.3 AR1), only when no leading sign was taken
            // (the two formats are alternatives, so a second sign is an ERROR POSITION, never a toggle).
            // §2023:15.67.4 RV2's "contains CR, DB, or the minus sign, the returned value is negative" holds by construction: the one
            // sign the format admits decides.
            if (!leadSign && c is '+' or '-') { neg = c == '-'; i++; }
            else if (!leadSign && i + 1 < n
                     && ((c is 'C' or 'c' && text[i + 1] is 'R' or 'r')
                         || (c is 'D' or 'd' && text[i + 1] is 'B' or 'b'))) { neg = true; i += 2; }
            // A C or D that opens the CR / DB pair but is not completed (only when no leading sign was taken: with
            // one, CR/DB is not admitted at all and the C or D itself is the character in error): the C or D is a
            // valid prefix, so the first character in error is the one that fails to complete it (§2023:15.93.4 RV1b) -
            // "12CX" → 4, "1 D B" → 4), and when the text ends right after it the argument is valid but incomplete
            // (§2023:15.93.4 RV1c, NOTE: LENGTH+1 - "4.5 D" → 6).
            else if (!leadSign && c is 'C' or 'c' or 'D' or 'd') return new(i + 1 < n ? i + 2 : n + 1, false, false, 0, 0);
            else return new(i + 1, false, false, 0, 0);               // r1b: first char in error ("0 1" → 3)
        }
        while (i < n && text[i] == ' ') i++;                          // trailing space-string
        if (i != n) return new(i + 1, false, false, 0, 0);
        return new(0, false, neg, unscaled, frac < 0 ? 0 : frac);
    }

    /// <summary>The §2023:15.69.3 E-form scan (see the family comment above): mantissa sign · significand with one
    /// decimal separator · optional <c>E{+|-}n(1..4)</c>. Spaces are legal leading, trailing, between sign and
    /// first digit, and around the exponent parts. A space may not split the significand (§2023:15.69.3 AR5's
    /// except-clause; §2023:15.95.4 RV1b 1 reports the first non-space character following it); from 2014 a space
    /// inside the exponent's <c>n</c> is ignored (AR5), at 2002 it ends <c>n</c> (the exponent loop below).</summary>
    /// <param name="ErrPos">0 when the text conforms, else the 1-based position of the first character in error.</param>
    /// <param name="CapHit">Whether the error is a digit too many.</param>
    /// <param name="Neg">Whether the significand is negative.</param>
    /// <param name="Unscaled">The digits of the significand without the decimal point.</param>
    /// <param name="Frac">The number of fraction digits of the significand.</param>
    /// <param name="Exp">The exponent with its sign, 0 when none is written.</param>
    /// <param name="CapPos">§2023:15.95.4 RV1b sub-note 6: when the scan conforms but the magnitude
    /// exceeds the standard intermediate data item's capacity for the mode in effect (the scan's
    /// <c>capacityExponent</c>: the SDIDI's 6144 adjusted exponent under standard-decimal, §2023:8.8.1.5.2 NOTE 2; 999 under
    /// standard arithmetic from 2014, §2014:8.8.1.3.1.1), the 1-based position of the first digit of the exponent; else 0. A separate field, not an <c>ErrPos</c>, because the
    /// twins project it differently: TEST-NUMVAL-F reports it (r1b.6), while NUMVAL-F's argument rules
    /// (§2023:15.69.3) say nothing about magnitude, there the value path's own §2023:8.8.1.5.2 range check disposes
    /// (EC-SIZE-OVERFLOW), so the scan must not reject. Native arithmetic has no r1b.6 leg (the rule names only the
    /// standard modes) nor has 2002 (§2002:15.77.3 RV1 states none).</param>
    private readonly record struct NvfParse(long ErrPos, bool CapHit, bool Neg, Int128 Unscaled, int Frac, int Exp,
        long CapPos = 0);

    /// <summary>The one NUMVAL-F scan. <paramref name="exponentDigits"/> is the width of the exponent's <c>n</c>: "n is one, two,
    /// or three digits representing the exponent" at 2002 (§2002:15.56.2 AR1), "one, two, three, or four digits" from 2014
    /// (§2014:15.64.2 AR1), the digit past it the character in error (§2002:15.77.3 RV1 NOTE 2, the 4th; §2014:15.88.3 RV1 NOTE 5,
    /// the fifth). <paramref name="embeddedSpacesIgnored"/> is §2014:15.64.2 AR5 ("Embedded spaces in argument-1 are ignored
    /// except between the first numeric digit and the last digit that precedes a letter 'E'"), false at 2002, whose figure
    /// alone admits spaces. <paramref name="capacityExponent"/> is the largest adjusted exponent of the r1b.6 leg, null
    /// where none applies.</summary>
    private static NvfParse NvfScan(ExaminedText argument, bool commaMode, int digitCap, int exponentDigits, bool embeddedSpacesIgnored,
                                    int? capacityExponent)
    {
        char dec = commaMode ? ',' : '.';
        var text = new TextCursor(argument);
        int n = text.Length, i = 0, sig = 0, frac = -1, exp = 0;
        Int128 unscaled = 0;
        bool anyDigit = false, sawDot = false, pendingSpace = false, neg = false;
        long Pos() => i + 1;
        while (i < n && text[i] == ' ') i++;                          // leading spaces (r5)
        if (i < n && (text[i] == '+' || text[i] == '-')) { neg = text[i] == '-'; i++; }
        while (i < n && text[i] == ' ') i++;                          // spaces before the first digit (r5)
        for (; i < n; i++)                                            // significand: { digit [ . [digit] ] | . digit }
        {
            char c = text[i];
            if (char.IsAsciiDigit(c))
            {
                // §2023:15.95.4 RV1b 1: the first non-space character following a space embedded in a digit run.
                // The significand is where §2023:15.69.3 AR5's EXCEPT-clause puts it beyond argument; the exponent's
                // run answers the same way, by the determination at the exponent loop below.
                if (pendingSpace) return new(Pos(), false, false, 0, 0, 0);
                anyDigit = true;
                if (++sig > digitCap) return new(Pos(), true, false, 0, 0, 0);   // r b.2: the cap+1-th significand digit
                unscaled = unscaled * 10 + (c - '0');
                if (frac >= 0) frac++;
                continue;
            }
            if (c == dec && !sawDot) { if (pendingSpace) return new(Pos(), false, false, 0, 0, 0); sawDot = true; frac = 0; continue; }
            // A space after a decimal point with no digit before it, ahead of the first digit. At 2002 the figure decides
            // alone: the `. digit` alternative puts the digit straight after the point and the figure's [space] stands
            // only after the whole significand, so the space is the first character in error (§2002:15.56.2 AR1,
            // §2002:15.77.3 RV1b): " . 5" → 3, " +. " → 4 (text ending at the point is RV1c's incomplete leg, " +." → 4).
            // From 2014 AR5 ignores it, being an embedded space before the first numeric digit (§2014:15.64.2 AR5,
            // §2023:15.69.3 AR5): " . 5" conforms, and " +. " is incomplete (LENGTH+1).
            if (c == ' ' && sawDot && !anyDigit)
            {
                if (!embeddedSpacesIgnored) return new(Pos(), false, false, 0, 0, 0);
                continue;
            }
            if (c == ' ') { pendingSpace = true; continue; }          // trailing/interior space: decided by what follows
            break;                                                    // 'E' or a bad char: the exponent scan decides
        }
        // No digit anywhere: a scan that broke on a real character reports that character (r1b, "ABC" → 1,
        // "--1" → 2, "$1.5" → 1); only a scan that ran off the end with valid-but-incomplete content
        // (zero-length, all-spaces, " +.") is the r1c LENGTH+1 leg, the same discrimination NvScan makes
        // (returning n+1 unconditionally would misreport leg b as leg c).
        if (!anyDigit) return new(i < n ? Pos() : n + 1, false, false, 0, 0, 0);
        pendingSpace = false;
        long expDig1 = 0;                                             // position of the exponent's first digit (r1b.6)
        if (i < n && (text[i] == 'E' || text[i] == 'e'))
        {
            i++;
            while (i < n && text[i] == ' ') i++;
            if (i >= n) return new(n + 1, false, false, 0, 0, 0);     // r c: dangling E
            bool eneg;
            if (text[i] == '+') { eneg = false; i++; }
            else if (text[i] == '-') { eneg = true; i++; }
            else return new(Pos(), false, false, 0, 0, 0);            // a sign is required after E (§2023:15.69.3)
            while (i < n && text[i] == ' ') i++;
            int ed = 0, ev = 0;
            // A SPACE inside the exponent's `n` is ignored from 2014. §2023:15.69.3 AR5 (§2014:15.64.2 AR5 the
            // same): "Embedded spaces in argument-1 are ignored except between the first numeric digit and the last
            // digit that precedes a letter 'E'". The except-clause spans the significand alone, so a space between two
            // exponent digits is ignored and the digits on either side are one `n`: "1E+1 234" conforms (0), and
            // "1E+1 2345" has a five-digit exponent whose fifth digit, at 9, is the character in error. §2023:15.95.4
            // RV1b 1 ("the position of the first non-space character following the spaces") is a leg of RV1b, which
            // applies only to content that does not conform, so it reaches the significand's spaces, not these.
            // §2002:15.56.2 has no such rule: its figure alone admits spaces, around `n` and not inside it, so at
            // 2002 a space ends `n` and the next non-space character is in error (DialectBehavior.NumvalFExponentRules).
            // Pinned by conformance:cases/15.95.4-Returned-value-rule/pb256_test_numval_f_spaces.
            while (i < n && (char.IsAsciiDigit(text[i]) || (embeddedSpacesIgnored && text[i] == ' ')))
            {
                if (text[i] == ' ') { i++; continue; }
                // §2014:15.88.3 RV1 NOTE 5 (the fifth digit; §2002:15.77.3 RV1 NOTE 2) the 4th
                if (++ed > exponentDigits) return new(Pos(), false, false, 0, 0, 0);
                if (ed == 1) expDig1 = Pos();
                ev = ev * 10 + (text[i] - '0');
                i++;
            }
            // No exponent digit. The spaces after the sign are already consumed, so a remaining character is a
            // character in error (§2023:15.95.4 RV1b): "12.34E+AB" → 8, "1E++2" → 4, "1E+ A" → 5, only text that ends
            // here is valid-but-incomplete (r1 c: "1E+" → 4, "1E+ " → 5), the same discrimination the significand
            // arm and NvScan make.
            if (ed == 0) return new(i < n ? Pos() : n + 1, false, false, 0, 0, 0);
            exp = eneg ? -ev : ev;
        }
        while (i < n && text[i] == ' ') i++;                          // trailing spaces (r5)
        if (i != n) return new(Pos(), false, false, 0, 0, 0);         // any leftover char is in error
        // §2023:15.95.4 RV1b.6: under a standard mode with a capacity leg (see CapPos) a conforming
        // argument whose magnitude exceeds the intermediate's range flags the exponent's first digit. The most-significant
        // digit's exponent is (digits₁₀(unscaled) − 1) + exp − frac; with the significand within the mode's digit cap the value
        // is within the range iff that is ≤ capacityExponent. Underflow is not this leg: a small magnitude does not "exceed
        // the capacity" (the value twin's range check disposes of it). Overflow implies a written exponent, so expDig1 is
        // always set when this fires.
        long capPos = 0;
        if (capacityExponent is int maxAdjusted && unscaled != 0)
        {
            int d10 = DecUnscaled.DigitCount((UInt128)unscaled);
            if (d10 - 1 + exp - (frac < 0 ? 0 : frac) > maxAdjusted) capPos = expDig1;
        }
        return new(0, false, neg, unscaled, frac < 0 ? 0 : frac, exp, capPos);
    }
}
