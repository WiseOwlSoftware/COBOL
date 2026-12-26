// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Collation;
using WiseOwl.Cobol.Runtime.Globalization;
using WiseOwl.Cobol.Runtime.Collation.Locale;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// Family F3 — character intrinsics (ISO §15). CHAR and ORD are PCS-relative (the program collating sequence,
/// §2023:15.15 / §2023:15.70): the parameterless overloads realize the NATIVE sequence (ordinal char codes — the greenfield
/// <c>CollatingModel</c> normalizes STANDARD-1/STANDARD-2/NATIVE to this identity, and CHAR takes the 128 positions of
/// STANDARD-1/STANDARD-2 as its bound); the
/// <see cref="AlphanumericCollation"/> overloads take the program's emitted <c>__COLLATE</c> object (
/// positions + the §2023:15.15.4 RV2 representative array + NextFree; comparison paths read its raw
/// <c>.Positions</c>), passed ONLY when the binder flagged a non-identity PCS (hazard H5 — the field does not
/// exist otherwise).
/// </summary>
public static partial class CobolIntrinsics
{
    /// <summary>The returned length of <c>CHAR</c> and <c>CHAR-NATIONAL</c> — ONE character position, fixed by
    /// the FUNCTION (§2023:15.15.4 / §2023:15.16.4 each return "the character in ordinal position argument-1"), never by
    /// the argument. That is what puts a rejected CHAR / CHAR-NATIONAL in docs/CONFORMANCE.md row
    /// <c>DOC-A.1-90</c>'s general "spaces" clause rather than in its zero-length class, and it is the length
    /// the four §2023:15.15.3 / §2023:15.16.3 guards hand to <see cref="Exceptions.ExceptionEngine.ArgumentErrorSpaces"/>
    /// (the guards pass it rather than spelling <c>" "</c> themselves).</summary>
    private const int CharPositions = 1;

    /// <summary>⛔ THE §2023:15.4 RETURNED-VALUE MAXIMUM, ONE NUMBER (docs/CONFORMANCE.md row <c>DOC-A.1-93</c>).
    /// §2023:15.4: "If the length of the returned value exceeds the maximum length specified by the implementor
    /// for a returned value, an EC-ARGUMENT-FUNCTION exception condition is set to exist." The maximum is the
    /// CARRIER's own ceiling, <see cref="CobolDynString.MaxLength"/> (a returned value IS a .NET
    /// <see cref="string"/>), the determination row <c>DOC-A.1-62</c> already makes for a dynamic-length item: the
    /// owner's rule-1 precedence takes GnuCOBOL's answer where the standard leaves the choice, and GnuCOBOL 3.2
    /// returns a 10,000-position UPPER-CASE, REVERSE, CONCAT and SUBSTITUTE whole. It is NOT the 8,191-position
    /// literal maximum (§2023:8.3.3.4.3 SR1, <c>CobolLiteral.MaxLiteralPositions</c>): that bounds what source text can
    /// write, and a returned value is sized by run-time data.</summary>
    public const int ReturnedValueMaximum = CobolDynString.MaxLength;

    /// <summary>The ONE §2023:15.4 guard: <see langword="null"/> while <paramref name="length"/> is within
    /// <see cref="ReturnedValueMaximum"/>, else EC-ARGUMENT-FUNCTION is set and the row <c>DOC-A.1-93</c> result,
    /// the zero-length value, is returned for the caller to return. Asked by every function whose returned value can
    /// outgrow its arguments (CONCAT, SUBSTITUTE, CONVERT, BASECONVERT, BOOLEAN-OF-INTEGER); a function whose length
    /// follows an argument cannot pass the maximum, because no item is longer than the carrier.</summary>
    private static string? ReturnedValueOverMaximum(string function, long length) =>
        length <= ReturnedValueMaximum ? null
        : Exceptions.ExceptionState.ArgumentErrorZeroLength(
            $"FUNCTION {function}'s returned value reaches {length.ToString("N0", System.Globalization.CultureInfo.InvariantCulture)} "
            + $"character positions, past the documented maximum of {ReturnedValueMaximum.ToString("N0", System.Globalization.CultureInfo.InvariantCulture)} "
            + "(ISO §2023:15.4; CONFORMANCE.md row DOC-A.1-93)");

    /// <summary>CHAR (§2023:15.15.4): the character in ORDINAL position <paramref name="n"/> (1-based) of the
    /// alphanumeric program collating sequence — native sequence: position n is char code n−1 (IF105A asserts
    /// CHAR(37) = '$', ASCII 36). Out-of-range ordinal → EC-ARGUMENT default one-space result (§2023:15.3).</summary>
    [GeneratedCodeCallable]
    public static string Char(long n) => Char(n, NativeCollatingSequence.Positions);

    /// <summary>CHAR under an identity program collating sequence over FEWER characters than the native set: STANDARD-1 /
    /// STANDARD-2, ISO/IEC 646's 128 characters (§2002:12.2.6.3 GR7c / §2023:12.3.7.4 GR7c), and the ASCII code-name.
    /// Its positions are the native set's first <paramref name="positions"/>, in native order.</summary>
    /// <param name="n">The ordinal position.</param>
    /// <param name="positions">The number of positions in the program collating sequence, the bound §2002:15.13.2 AR2 /
    /// §2023:15.15.3 AR2 put on <paramref name="n"/>.</param>
    [GeneratedCodeCallable]
    public static string Char(long n, int positions)
    {
        long c = n - 1;
        if (c < 0 || c >= positions)
        {
            // EC-ARGUMENT-FUNCTION raise point (the string-result twin of the long sites): the raise when
            // checking is on; otherwise docs/CONFORMANCE.md row DOC-A.1-90's GENERAL clause, ONE SPACE — CHAR's
            // returned length is fixed by the FUNCTION at one character position (§2023:15.15.4), not by the rejected
            // argument, so the row's zero-length class does not reach here.
            return Exceptions.ExceptionState.ArgumentErrorSpaces(
                $"CHAR argument {n} outside the collating sequence of {positions} positions ({Exceptions.ExceptionState.EditionRule("§1989:A.2.9.3 AR2", "§2023:15.15.3 AR2")})", CharPositions);
        }
        return ((char)c).ToString();
    }

    /// <summary>CHAR under a non-identity PCS (§2023:15.15.4): the character at ordinal position <paramref name="n"/>
    /// of the sequence — a shared (ALSO) position returns "the first character DEFINED for that character
    /// position" (rule 2 / §2023:12.3.7.4 GR7 1.6: literal-1, in SOURCE order), an above-block position returns its
    /// native code unit (GR7 1.3), and the §2023:15.15.3 AR2 domain is the sequence's own
    /// <see cref="AlphanumericCollation.PositionCount"/> ("greater than zero and less than or equal to the
    /// number of positions").</summary>
    /// <remarks>⛔ THE ONE COLLATION READER A body that
    /// dropped the native-ordinal fallback ORD keeps (CHAR(255) under an ALSO collapse would return the EC
    /// default, CHAR(257) two positions low — CHAR and ORD would not be inverses), scanned <c>weights[]</c> for the
    /// LOWEST-coded member of a shared position (CHAR(1) = 'A' where literal-1 'C' is owed), or bounded the
    /// domain by the 256-entry block (255 refused, 65,536 admitted — inverted on both ends) would be wrong.
    /// <see cref="AlphanumericCollation.CharAt"/> and <see cref="AlphanumericCollation.Weight"/> are exact
    /// inverses by construction, which is what makes ORD∘CHAR the identity the golden asserts.</remarks>
    [GeneratedCodeCallable]
    public static string Char(long n, CobolCollation collation)
    {
        int c = collation.CharAt(n - 1);
        if (c < 0)
        {
            return Exceptions.ExceptionState.ArgumentErrorSpaces(     // row DOC-A.1-90's general clause — §2023:15.15.4 fixes the length at 1
                $"CHAR argument {n} outside the collating sequence of "
                + $"{collation.PositionCount} positions ({Exceptions.ExceptionState.EditionRule("§1989:A.2.9.3 AR2", "§2023:15.15.3 AR2")})", CharPositions);
        }
        return ((char)c).ToString();
    }

    /// <summary>CHAR-NATIONAL (§2023:15.16.4): the character in ORDINAL position <paramref name="n"/> (1-based) of
    /// the NATIVE national collating sequence — UTF-16 code-unit order (one char per national position, D-N1;
    /// position n is code unit n−1). This parameterless body serves every IDENTITY national program collating
    /// sequence (none declared, NATIVE, UCS-4 — the §2023:8.5.1.4 codepoint≡code-unit equivalence); a non-native
    /// <c>ALPHABET … FOR NATIONAL</c> literal phrase routes to the <see cref="NationalCollation"/> overload.
    /// An out-of-range ordinal violates §2023:15.16.3 AR2 — EC-ARGUMENT-FUNCTION, with the §2023:15.3 default
    /// one-space result when checking is off. The result is CLASS NATIONAL (§2023:15.16.1) — the catalog row's
    /// National category carries that.</summary>
    [GeneratedCodeCallable]
    public static string CharNational(long n)
    {
        long c = n - 1;
        if (c is < 0 or >= NativeCollatingSequence.Positions)
        {
            return Exceptions.ExceptionState.ArgumentErrorSpaces(     // row DOC-A.1-90's general clause — §2023:15.16.4 fixes the length at 1
                $"CHAR-NATIONAL argument {n} outside the national collating sequence (§2023:15.16.3 AR2)", CharPositions);
        }
        return ((char)c).ToString();
    }

    /// <summary>CHAR-NATIONAL under a NON-native national program collating sequence (§2023:15.16.4; the emitted
    /// <c>__COLLATE_NAT</c> table): the character at position n−1 — a shared (ALSO) position returns the FIRST
    /// character defined for it (rule 2, deterministic per implementor item 22).</summary>
    [GeneratedCodeCallable]
    public static string CharNational(long n, CobolCollation national)
    {
        int c = national.CharAt(n - 1);
        if (c < 0)
        {
            return Exceptions.ExceptionState.ArgumentErrorSpaces(     // row DOC-A.1-90's general clause — §2023:15.16.4 fixes the length at 1
                $"CHAR-NATIONAL argument {n} outside the national collating sequence (§2023:15.16.3 AR2)", CharPositions);
        }
        return ((char)c).ToString();
    }

    /// <summary>ORD (§2023:15.70.4): the 1-based ordinal position of the argument's (single) character in the
    /// alphanumeric program collating sequence (r1) — native: char code + 1. The inverse of CHAR. A NATIONAL
    /// argument (§2023:15.70.3 admits category national) reads the NATIONAL program collating sequence instead
    /// (r2) — this same parameterless body IS the r2 value for every IDENTITY national sequence (none declared,
    /// NATIVE, UCS-4 — D-N3 code-unit order); a non-native <c>ALPHABET … FOR NATIONAL</c> sequence routes to
    /// the <see cref="NationalCollation"/> overload below, and the binder never routes a national argument to
    /// the alphanumeric-weights overload (its 256-entry domain would alias national characters).</summary>
    [GeneratedCodeCallable]
    public static long Ord(string s) => OrdArgumentViolation(s) is { } bad
        ? Exceptions.ExceptionState.ArgumentError(bad)
        : s[0] + 1;

    /// <summary>ORD under a NON-identity collating sequence — the ONE <see cref="CobolCollation"/> carrier
    /// (§2023:15.70.4 RV1 for the alphanumeric program collating sequence, r2 for the national one; a LOCALE sequence
    /// answers through its materialized positions, DESIGN-locale-facility L7): the character's collating position
    /// + 1. ALSO members share one position; a character past a table's positioned block continues the sequence per
    /// §2023:12.3.7.4 GR7 1.3 (the PB3 arithmetic, living in the ONE <see cref="AlphanumericCollation.Weight"/> reader
    /// beside its exact inverse <see cref="AlphanumericCollation.CharAt"/>).</summary>
    [GeneratedCodeCallable]
    public static long Ord(string s, CobolCollation collation) => OrdArgumentViolation(s) is { } bad
        ? Exceptions.ExceptionState.ArgumentError(bad)
        : collation.Weight(s[0]) + 1L;

    /// <summary>§2023:15.70.3 AR1 (§2002:15.57.2 AR1, §2014:15.65.2 AR1, §1989:A.2.31.3 AR1): "Argument-1 shall be one character
    /// position in length". Both forms of ORD ask it; an argument that breaks it has the numeric result 0 when checking is off
    /// (row DOC-A.1-90), which is no ordinal position, never the position of the first of several characters.</summary>
    private static string? OrdArgumentViolation(string s) =>
        IntrinsicArguments.LengthViolation("ORD", 1, s, 1, 1, "§1989:A.2.31.3 AR1", "§2023:15.70.3 AR1");

    /// <summary>UPPER-CASE (§2023:15.97.4): every lowercase letter replaced by its uppercase correspondent; result
    /// length = argument length (the fixed-width field image in carries the width out). A zero-length argument
    /// (an OCCURS DEPENDING ON group at zero occurrences, a zero-length reference modification) violates
    /// §2023:15.97.3 AR1 and sets EC-ARGUMENT-FUNCTION (§2023:15.3 AR14 / §2002:15.2 AR13).</summary>
    [GeneratedCodeCallable]
    public static string UpperCase(string s) => s.Length == 0 ? CaseArgumentZeroLength("UPPER-CASE", "§1989:A.2.44.3 AR1", "§2023:15.97.3 AR1") : s.ToUpperInvariant();

    /// <summary>LOWER-CASE (§2023:15.57.4): every uppercase letter replaced by its lowercase correspondent. A zero-length
    /// argument violates §2023:15.57.3 AR1 (<see cref="UpperCase(string)"/>).</summary>
    [GeneratedCodeCallable]
    public static string LowerCase(string s) => s.Length == 0 ? CaseArgumentZeroLength("LOWER-CASE", "§1989:A.2.22.3 AR1", "§2023:15.57.3 AR1") : s.ToLowerInvariant();

    /// <summary>REVERSE (§2023:15.78.4): the argument's characters in reverse order; same length. A zero-length
    /// argument violates §2023:15.78.3 AR1 (<see cref="UpperCase(string)"/>).</summary>
    [GeneratedCodeCallable]
    public static string Reverse(string s)
    {
        if (s.Length == 0) return CaseArgumentZeroLength("REVERSE", "§1989:A.2.38.3 AR1", "§2023:15.78.3 AR1");
        char[] a = s.ToCharArray();
        Array.Reverse(a);
        return new string(a);
    }

    /// <summary>The ONE zero-length-argument guard of the length-preserving text functions UPPER-CASE, LOWER-CASE and
    /// REVERSE (§2023:15.97.3 / §2023:15.57.3 / §2023:15.78.3 AR1, "shall be at least one character position in length";
    /// §2002:15.78.2 / §2002:15.65.2 AR1 say the same): the static screen (IntrinsicArgumentRules MinWidth) sees only a
    /// width known at bind time, so an argument that is empty at run time arrives here. The returned value's length IS the
    /// argument's, so the checking-off answer is the zero-length class of row DOC-A.1-90 (<see
    /// cref="Exceptions.ExceptionState.ArgumentErrorZeroLength"/>). <paramref name="rule1985"/> and <paramref name="rule"/> are the function's
    /// argument rule in the 1989 amendment and in COBOL-2023, the message citing the activation's edition's
    /// (<see cref="Exceptions.ExceptionEngine.EditionRule"/>). The locale-bearing forms (<see cref="CobolLocale"/>)
    /// call it too, so every carrier agrees.</summary>
    internal static string CaseArgumentZeroLength(string function, string rule1985, string rule) =>
        Exceptions.ExceptionState.ArgumentErrorZeroLength(
            IntrinsicArguments.LengthViolation(function, 1, "", 1, null, rule1985, rule)!);

    /// <summary>LENGTH (§2023:15.50.4) — the RUNTIME residue of the bind-time fold (deep-dive D7): the length in
    /// character positions of a value only the backend rendered (a nested string-function result, whose padded
    /// fixed-width image length IS its character-position count). Fixed items and literals fold at bind time and
    /// never reach here.</summary>
    [GeneratedCodeCallable]
    public static long Length(string s) => s.Length;

    /// <summary>FUNCTION BYTE-LENGTH's runtime body (§2023:15.14.4): the length of the argument's
    /// STORAGE image, which the emitter renders through the ONE byte channel (<c>StorageImage.Of</c> —
    /// char==byte; a national view is its UTF-16BE bytes) for the shapes the compile-time fold cannot size: a
    /// reference-modified view, an ANY LENGTH or DYNAMIC LENGTH item, an OCCURS DEPENDING group's current extent.
    /// FUNCTION LENGTH's §2023:15.50.4 RV6 (a dynamic-length item's current length in BYTES) rides the same body.</summary>
    [GeneratedCodeCallable]
    public static long ByteLength(string storage) => storage.Length;

    /// <summary>BYTE-LENGTH (§2023:15.14.4 RV1) of a NATIONAL function result: the result's string image holds one UTF-16
    /// code unit per national position, and a national position is 2 bytes (D-N1).</summary>
    [GeneratedCodeCallable]
    public static long ByteLengthNational(string image) => 2L * image.Length;

    /// <summary>BYTE-LENGTH (§2023:15.14.4 RV1, r4) of a BOOLEAN function result: the result's string image holds one
    /// '0'/'1' character per boolean position, and a boolean function's implicit usage is BIT (§2023:15.2 GR2), 8
    /// positions to the byte — "rounded to the next larger integer value" when they do not fill one.</summary>
    [GeneratedCodeCallable]
    public static long ByteLengthBoolean(string image) => (image.Length + 7L) / 8;

    /// <summary>CONCAT (§2023:15.18.4, 2023): the characters of all arguments in order — argument-1 followed by each
    /// argument-2 (rules 1 &amp; 4). Each argument arrives as its fixed-width display IMAGE (trailing padding
    /// included — §2023:15.18.4 RV1 "all of the characters"), so the result length is the sum of the argument
    /// widths. That sum is the one CONCAT length that can pass the §2023:15.4 maximum (<see cref="ReturnedValueMaximum"/>),
    /// so it is measured before the value is built. The format's argument-2 is required (§2023:15.18.2), so a table(ALL) that
    /// is the whole list and has one element in its range gives a list with no argument-2.</summary>
    [GeneratedCodeCallable]
    public static string Concat(params ReadOnlySpan<string> parts)
    {
        IntrinsicArguments.RequireArguments(parts.Length - 1, "CONCAT");
        long length = 0;
        foreach (var part in parts) length += part.Length;
        return ReturnedValueOverMaximum("CONCAT", length) ?? string.Concat(parts);
    }

    /// <summary>BASECONVERT (§2023:15.12.4 RV1, 2023): the unsigned integer whose digits are <paramref name="value"/> in
    /// base <paramref name="fromBase"/>, re-expressed as a string of 0-9 / A-F digits in base <paramref name="toBase"/>.
    /// Each §2023:15.12.3 rule the value breaks sets EC-ARGUMENT-FUNCTION (§2023:15.3 AR14) and returns the zero-length result
    /// (CONFORMANCE.md row DOC-A.1-90): a base outside 2 to 16 or two equal bases (AR1), a base below 11 when argument-1
    /// is not an unsigned integer data item or literal (AR1; <paramref name="integerSource"/> is the binder's answer for
    /// argument-1), and a character that is not a digit of the source base, or no digit at all (AR2,
    /// <see cref="BaseConvertDigitViolation"/>). A literal base is screened at compile time; this screens a data-item base.</summary>
    /// <remarks><para>The returned-value length is capped by the documented §2023:15.4 maximum (<see cref="ReturnedValueMaximum"/>,
    /// CONFORMANCE.md row DOC-A.1-93): past it, EC-ARGUMENT-FUNCTION, which also bounds §2023:15.12.3 AR3's input side
    /// ("neither it nor the returned value would exceed that defined by the implementor for a data item": an input
    /// whose value needs more output digits than the maximum takes the same raise).</para></remarks>
    [GeneratedCodeCallable]
    public static string BaseConvert(string value, long fromBase, long toBase, bool integerSource)
    {
        if (fromBase is < 2 or > 16 || toBase is < 2 or > 16)
            return Exceptions.ExceptionState.ArgumentErrorZeroLength(
                $"BASECONVERT base(s) {fromBase}/{toBase} out of the range 2..16 (§2023:15.12.3 AR1)");
        // §2023:15.12.3 AR1 — "with UNEQUAL values": the runtime twin of the compile-time equal-literals screen;
        // reachable only through data-item bases the binder cannot read.
        if (fromBase == toBase)
            return Exceptions.ExceptionState.ArgumentErrorZeroLength(
                $"BASECONVERT argument-2 and argument-3 shall have unequal values — both are {fromBase} (§2023:15.12.3 AR1)");
        // §2023:15.12.3 AR1 — "if the base specified in argument-2 is less than 11, [argument-1] shall also be an unsigned
        // integer data item or literal": the runtime twin of the compile-time screen of a literal base.
        if (fromBase < 11 && !integerSource)
            return Exceptions.ExceptionState.ArgumentErrorZeroLength(
                $"BASECONVERT argument-2 is {fromBase}, less than 11, and argument-1 is not an unsigned integer data item or literal (§2023:15.12.3 AR1)");
        if (BaseConvertDigitViolation(value, fromBase) is { } bad)
            return Exceptions.ExceptionState.ArgumentErrorZeroLength($"BASECONVERT argument-1 {bad} (§2023:15.12.3 AR2)");
        System.Numerics.BigInteger acc = 0;
        foreach (char ch in value)
            acc = acc * fromBase + DigitValue(ch);
        if (acc == 0) return "0";
        const string digits = "0123456789ABCDEF";
        // The digits come out low-order first and are reversed once at the end: inserting each at the front made
        // the conversion quadratic in its own output length.
        var lowFirst = new List<char>();
        for (; acc > 0; acc /= toBase)
        {
            lowFirst.Add(digits[(int)(acc % toBase)]);
            if (ReturnedValueOverMaximum("BASECONVERT", lowFirst.Count) is { } over) return over;
        }
        lowFirst.Reverse();
        return new string(lowFirst.ToArray());
    }

    /// <summary>⛔ THE ONE COPY OF §2023:15.12.3 AR2: "The characters used in argument-1 shall be digits in the range
    /// appropriate to the base indicated by argument-2, where the basic-letters A to F are used in sequence to indicate the
    /// corresponding decimal equivalents of the numbers 10 to 15". Null when <paramref name="value"/> obeys it for
    /// <paramref name="fromBase"/>; otherwise what breaks it, phrased to follow "argument-1". The binder asks it of a literal
    /// argument-1 under a literal base (<c>RepertoireArgumentScreen.CheckBaseConvertArgs</c>, COBOL1642) and
    /// <see cref="BaseConvert"/> of the value at run time.</summary>
    /// <remarks><para>⛔ EVERY CHARACTER OF THE ARGUMENT IS ONE "USED IN ARGUMENT-1", the space fill of a fixed-width item
    /// included: a PIC X(4) item holding "FF" holds "FF  ", whose spaces are no digits, and the rule makes no exception for
    /// them (FUNCTION TRIM is the conforming way to pass the digits alone). A zero-length argument has no digit at all, and
    /// breaks the rule rather than reading as 0.</para>
    /// <para>⛔ LOWERCASE <c>a</c>–<c>f</c> ARE NOT DIGITS: §2023:8.1.3.1 Table 1 defines the basic letters as the Latin
    /// CAPITAL letters; §2023:8.1.3.2 GR3a's case-insensitivity governs the compilation group's TEXT, not run-time data.</para></remarks>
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

    // ── CONVERT (§2023:15.19, 2023) — data-representation conversion ─────────────────────────────────────────────────
    // Source codes: 0 = ANY, 1 = ANUM, 2 = HEX, 3 = NAT.  Dest codes: 1 = ANUM, 3 = NAT, 4 = BYTE.
    // Char-set model, TWO distinct implementor determinations:
    //   (1) The CHARACTER correspondence (Annex A.1 item 33, CONFORMANCE.md §7): both repertoires are UTF-16, one
    //       code unit per character position (item 188's substrate), so the alphanumeric↔national correspondence
    //       is the TOTAL IDENTITY in both directions — see <see cref="Repertoire"/>. No substitution, no
    //       EC-DATA-CONVERSION, on any character↔character pathway.
    //   (2) The BYTE serialization (ANUM/ANY → BYTE/HEX) is a DISTINCT, implementor-defined 8-bit Latin-1 mapping
    //       (§2023:8.1.2 NOTE 2 leaves the usage representation implementor-defined; CONFORMANCE.md item 209's one
    //       byte per DISPLAY character position): one byte per code unit, '?' + EC-DATA-CONVERSION for a code
    //       unit > 0xFF — the r1/r3-ANALOGOUS behavior extended to the serialization legs, a DOCUMENTED
    //       determination (item 209; RV-15.19.4-2): §2023:15.19.4 RV2's silence about an unrepresentable unit exists
    //       because the spec's model assumes a total serialization, and ours is partial above 0xFF.
    //       National is UTF-16BE, one char/position (D-N1; NationalImage.Bytes is the ONE serializer).
    //       ⛔ Source ANY = the item's RAW STORAGE byte image, emitted by the compiler's storage channel
    //       (StorageImage.Of — §2023:15.19.3 AR7 "it is not necessary for the contents to be valid
    //       according to the usage"): char==byte, a sub-byte USAGE BIT source arrives PRE-PACKED high-order-
    //       first (CobolBits.Pack), never a display image. Always paired with HEX (SR8).

    /// <summary>CONVERT (§2023:15.19.4): re-express <paramref name="arg"/> (in source format <paramref name="src"/>) in
    /// the destination format (<paramref name="dst"/> + <paramref name="dstHex"/>). The character↔character
    /// pathways are the item-33 identity (no substitution, no EC); only the 8-bit BYTE serialization can
    /// substitute (see the char-set model above). An ANY source receives the raw storage byte image.</summary>
    [GeneratedCodeCallable]
    public static string Convert(string arg, int src, int dst, bool dstHex)
    {
        const int ANUM = 1, HEX = 2, NAT = 3, BYTE = 4;

        // §2023:15.19.3 AR1: argument-1 shall not be of zero length — the RUNTIME screen.
        // The bind-time COBOL1514 catches only the zero-length LITERAL (ISO 8.5.4's shape 8);
        // the other runtime zero-length shapes (a DYNAMIC LENGTH item at length 0, a zero-occurrence ODO group,
        // …) are only visible here. EC-ARGUMENT-FUNCTION + the §2023:15.3 default, the Substitute shape.
        // Row DOC-A.1-90's ZERO-LENGTH class: §2023:15.19.4 builds the returned value out of argument-1, so the
        // returned length derives from the very argument being rejected and nothing survives to size it.
        if (IntrinsicArguments.LengthViolation("CONVERT", 1, arg, 1, null, null, "§2023:15.19.3 AR1") is { } empty)
            return Exceptions.ExceptionState.ArgumentErrorZeroLength(empty);

        // Character translation (§2023:15.19.4 RV1/r3): both sides character, no HEX — the ONE item-33 correspondence
        // DISPLAY-OF/NATIONAL-OF share. Under the total identity the r1/r3 substitution sentences are vacuous
        // (NOTE 1/2 name those functions as "the same facility", and they agree).
        if (!dstHex && dst != BYTE && (src == ANUM || src == NAT))
            return Repertoire(arg);

        // A national source serializes to two bytes per position before anything below measures it, so its returned
        // length (four hexadecimal digits or two bytes per position) is asked first: a value past the maximum is never
        // serialized, which past half the carrier ceiling the serializer could not even hold (train 1045 review).
        if (src == NAT && ReturnedValueOverMaximum("CONVERT", (dstHex ? 4L : 2L) * arg.Length) is { } natOver)
            return natOver;

        // Bit/byte pathway — reduce argument-1 to a byte string per the source format.
        byte[] bytes = src switch
        {
            // national → UTF-16BE through the ONE serializer (2 bytes/position, the r4 basis); every serialized
            // char is ≤ 0xFF by construction, so the shared reduction below can never substitute here.
            NAT => RawBytes(NationalImage.Bytes(arg)),
            HEX => HexDigitsToBytes(arg),                            // a string of hex digits representing complete bytes (SR4)
            // ANUM = the characters under the 1-byte serialization; ANY = the RAW STORAGE byte image the
            // compiler emitted (char==byte — a wide char can only arrive through an alphanumeric CARRIER whose
            // storage IS its chars, where the documented item-209 substitution applies as for ANUM).
            _ => RawBytes(arg),
        };

        // Render the byte string in the destination format.
        if (dstHex)                                                  // r2 (ANUM HEX) / r4 (NAT HEX) — same digit code points (D-N4)
        {
            // §2023:15.19.4 RV2/r4 — trailing zero-BIT padding to a whole destination character. r2 (8 bits per
            // alphanumeric character): every reduction above is byte-aligned, and a sub-byte ANY source (USAGE
            // BIT) arrives PRE-PACKED with its trailing partial byte zero-filled high-order-first
            // (CobolBits.Pack), so the multiple-of-8 pad is already materialized — B"101" → 0xA0 → "A0".
            // r4 (16 bits per national character, D-N1): an ODD byte count takes one trailing zero byte —
            // CONVERT("A" ANUM NAT HEX) = "4100", B"101" ANY NAT HEX = "A000" (RV-15.19.4-4; example c of NOTE 3 is an
            // error of the text: docs/conformance/3/D-CONVERT-NOTE-3.md).
            if (dst == NAT && (bytes.Length & 1) != 0)
                System.Array.Resize(ref bytes, bytes.Length + 1);
            // Two hexadecimal digits per byte (four per national source position), so a returned value can pass
            // the §2023:15.4 maximum from an argument within it.
            return ReturnedValueOverMaximum("CONVERT", bytes.Length * 2L) ?? ToHex(bytes);
        }
        // The byte pathways below return at most one character per byte; a national source serializes to two
        // bytes per position, so a BYTE destination can still double the length.
        if (ReturnedValueOverMaximum("CONVERT", dst == NAT ? (bytes.Length + 1L) / 2 : bytes.Length) is { } over)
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
    /// alphanumeric character (rule 1 — the item-33 TOTAL IDENTITY, see <see cref="Repertoire"/>). Under a total
    /// correspondence no national character lacks a correspondent, so the argument-2 substitution (rule 2) and
    /// the '?'+EC-DATA-CONVERSION arm (rule 3) are vacuous BY DECLARATION — <paramref name="sub"/> never replaces a
    /// character. It is still an argument, and §2023:15.26.3 AR2 asks it to be "one character position in length" whatever the
    /// conversion needs (<see cref="Substituted"/>). Result length = the argument's character count (rule 4 — one display position
    /// per national position).</summary>
    [GeneratedCodeCallable]
    public static string DisplayOf(string arg, string? sub = null) => Substituted("DISPLAY-OF", arg, sub, "§2023:15.26.3 AR2");

    /// <summary>NATIONAL-OF (§2023:15.66.4): each alphanumeric character of argument-1 converted to its corresponding
    /// national character (rule 1 — the item-33 TOTAL IDENTITY, see <see cref="Repertoire"/>). Every character
    /// has a correspondent, so the argument-2 substitution character (rules 2/3) never replaces one, and
    /// §2023:15.66.3 AR2's "one character in length" is asked of it all the same (<see cref="Substituted"/>).</summary>
    [GeneratedCodeCallable]
    public static string NationalOf(string arg, string? sub = null) => Substituted("NATIONAL-OF", arg, sub, "§2023:15.66.3 AR2");

    /// <summary>The conversion DISPLAY-OF and NATIONAL-OF share, behind the one rule their optional argument-2 has at run time: a
    /// substitution character that is not one position long is an incorrect argument (EC-ARGUMENT-FUNCTION). The returned length
    /// follows argument-1 (rule 4 of both), which survives the rejection, so with checking off the result is that many spaces (row
    /// DOC-A.1-90); the alphanumeric and the national space are the same code unit.</summary>
    private static string Substituted(string function, string arg, string? sub, string rule) =>
        sub is not null && IntrinsicArguments.LengthViolation(function, 2, sub, 1, 1, null, rule) is { } bad
            ? Exceptions.ExceptionState.ArgumentErrorSpaces(bad, arg.Length)
            : Repertoire(arg);

    /// <summary>⛔ THE ONE alphanumeric↔national correspondence (Annex A.1 item 33 — CONFORMANCE.md §7 row 33;
    /// CONVERT §2023:15.19.4 RV1/r3, DISPLAY-OF §2023:15.26.4 RV1, NATIONAL-OF §2023:15.66.4 RV1, MOVE §2023:14.9.25.4 GR6,
    /// §2023:8.8.4.2.11 — one mechanism, never a second converter). Both repertoires are UTF-16, one code unit per
    /// character position (item 188's substrate), so the correspondence is the TOTAL IDENTITY in BOTH
    /// directions: every character corresponds to the same code unit, no character lacks a correspondent, the
    /// r2/r3 substitution machinery of §2023:15.26.4/§2023:15.66.4 is vacuous, and EC-DATA-CONVERSION is unreachable from
    /// any character pathway — a conforming determination (r1 grants the correspondence to the implementor),
    /// not a dead branch. A cut of NAT→ANUM at 0xFF ('?'+EC above it) would contradict item 188 at
    /// exactly one expression (DISPLAY-OF(N"Š") would give '?', ORD 64).</summary>
    private static string Repertoire(string arg) => arg;

    /// <summary>The shared char==byte reduction of the bit/byte pathway: one byte per code unit by the storage-byte
    /// law (<see cref="StorageByte"/> — the HIGH-VALUE character U+FFFF is the byte 0xFF), and for a unit
    /// with no byte image the documented item-209 disposition (§2023:15.19.4 RV2 carries
    /// no substitution sentence because the spec's model assumes the serialization is total, so where ours is partial
    /// the r1/r3-analogous substitution+EC is the smallest extension of the standard's own machinery): '?' and
    /// EC-DATA-CONVERSION, visible under checking, never silent. ⚠ NOT the item-33 character correspondence (that is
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
        // representing complete bytes". A violation is the FATAL EC-ARGUMENT-FUNCTION (§2023:15.3 AR14), NOT the nonfatal
        // EC-DATA-CONVERSION (which is only for an untranslatable RESULT value, §2023:15.19.4 RV1/r3). ArgumentError throws
        // when checking is on; else the documented result stands: a non-digit reads as 0 and an odd final digit is padded
        // with 0. A zero-length source never reaches here (AR1's screen at the top of Convert).
        if (ConvertHexSourceViolation(s) is { } bad)
            Exceptions.ExceptionState.ArgumentError($"CONVERT: the HEX source {bad} (§2023:15.19.3 AR4)");
        string t = (s.Length & 1) != 0 ? s + "0" : s;
        var b = new byte[t.Length / 2];
        for (int i = 0; i < b.Length; i++)
            b[i] = (byte)((Math.Max(HexVal(t[2 * i]), 0) << 4) | Math.Max(HexVal(t[2 * i + 1]), 0));
        return b;
    }

    /// <summary>⛔ THE ONE COPY OF §2023:15.19.3 AR4's VALUE HALF: "When the source-format is HEX, argument-1 shall be a valid
    /// string of hexadecimal digits of display or national usage representing complete bytes." Null when
    /// <paramref name="source"/> obeys it; otherwise what breaks it, phrased to follow "the HEX source". The binder asks it of a
    /// literal argument-1 (<c>ConvertBinder.BindConvert</c>, COBOL1514) and <see cref="Convert"/> of the value at run
    /// time.</summary>
    /// <remarks><para>⛔ EVERY CHARACTER IS ONE OF THE STRING, the space fill of a fixed-width item included: a PIC X(4) item
    /// holding "41" holds "41" and two spaces, which are no hexadecimal digits, and the rule makes no exception for them
    /// (FUNCTION TRIM passes the digits alone). A leading space is no digit either.</para>
    /// <para>⛔ THE LETTERS a–f ARE HEXADECIMAL DIGITS: AR4 uses the defined term, and a hexadecimal digit is of a set "where the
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

    /// <summary>SUBSTITUTE (§2023:15.87.4): argument-1 (<paramref name="source"/>) with each occurrence of a
    /// <paramref name="froms"/> substring replaced by the parallel <paramref name="tos"/> string. Each pair's
    /// <paramref name="modes"/> flags select FIRST (bit 0, only the first occurrence — rule 3.a), LAST (bit 1,
    /// only the last — rule 3.b), or ALL (default), and ANYCASE (bit 2, case-folded matching per LOWER-CASE —
    /// rule 5). The scan is a single left-to-right pass: at each position the first pair (in listed order) whose
    /// argument-2 matches AND is eligible is substituted, then the scan resumes past the matched SOURCE substring
    /// (rules 3/4 — a substituted argument-3 is never re-scanned, so two replaced substrings never overlap). A zero-length argument-1 or any zero-length argument-2 sets EC-ARGUMENT-FUNCTION and returns
    /// a zero-length value (rule 1). FIRST and LAST target the leftmost and the rightmost substring of the source that matches, one
    /// that overlaps another included (<see cref="Occurrences"/>): LAST "aa" of "aaa" is at character 2
    /// (docs/conformance/3/D-SUBSTITUTE-LAST.md).</summary>
    [GeneratedCodeCallable]
    public static string Substitute(string source, string[] froms, string[] tos, int[] modes, LocaleFacts? classification = null)
    {
        if (source.Length == 0 || froms.Any(f => f.Length == 0))                 // §2023:15.87.4 RV1
        {
            // §2023:15.87.4 RV1 states the result itself — "the returned value is of zero length" — so this arm does
            // NOT rest on an implementor determination; it shares only the mechanism.
            return Exceptions.ExceptionState.ArgumentErrorZeroLength(
                "SUBSTITUTE argument-1 or an argument-2 is of zero length (§2023:15.87.4 RV1)");
        }
        int k = froms.Length;
        // ANYCASE (rule 5) folds via LOWER-CASE without the LOCALE argument - the ONE fold every ANYCASE matcher
        // reads (CobolLocale.FoldLower: the module's CHARACTER CLASSIFICATION when it has one, §2023:15.57.4 RV3, else the
        // implementor's correspondence, r4). Length-preserving, so positions over the lowered images align.
        string srcLower = CobolLocale.FoldLower(source, classification);
        var fromsLower = new string[k];
        for (int p = 0; p < k; p++) fromsLower[p] = CobolLocale.FoldLower(froms[p], classification);
        static bool MatchAt(string s, string sLower, int i, string f, string fLower, bool anycase) =>
            i + f.Length <= s.Length
            && (anycase ? string.CompareOrdinal(sLower, i, fLower, 0, f.Length) == 0
                        : string.CompareOrdinal(s, i, f, 0, f.Length) == 0);
        // The single designated position for a FIRST/LAST pair (rule 3.a/3.b): the leftmost or the rightmost occurrence in the
        // SOURCE, as FIND-STRING finds it (Occurrences); −1 means "every occurrence" (the default) or "no occurrence".
        var target = new int[k];
        for (int p = 0; p < k; p++)
        {
            bool anycase = (modes[p] & 4) != 0;
            if ((modes[p] & 3) == 0) { target[p] = -1; continue; }               // ALL — no single target
            var found = anycase ? Occurrences(srcLower, fromsLower[p]) : Occurrences(source, froms[p]);
            target[p] = found.Count == 0 ? -1 : (modes[p] & 1) != 0 ? found[0] : found[^1];   // FIRST or LAST
        }
        var sb = new System.Text.StringBuilder(source.Length);
        for (int i = 0; i < source.Length; )
        {
            int hit = -1;
            for (int p = 0; p < k; p++)
                if (MatchAt(source, srcLower, i, froms[p], fromsLower[p], (modes[p] & 4) != 0)
                    && (target[p] == -1 ? (modes[p] & 3) == 0 : target[p] == i)) // ALL, or the FIRST/LAST target
                { hit = p; break; }
            if (hit >= 0) { sb.Append(tos[hit]); i += froms[hit].Length; }        // rule 3 — resume past the source match
            else { sb.Append(source[i]); i++; }
            // An argument-3 longer than its argument-2 grows the value, so the §2023:15.4 maximum is asked as it grows
            // (both lengths are within the carrier, so one append cannot overflow the builder first).
            if (ReturnedValueOverMaximum("SUBSTITUTE", sb.Length) is { } over) return over;
        }
        return sb.ToString();
    }

    /// <summary>SUBSTITUTE with a table(ALL) argument (ISO §2023:15.3 over §2023:15.87.2's
    /// `argument-1 { argument-2 argument-3 } …`): which argument an element is, is a RUN-TIME fact. Each
    /// <paramref name="parts"/> entry is a written operand (a singleton) or an enumerated table(ALL); the first element
    /// of all is argument-1, wherever the table(ALL) stands, and the rest are
    /// paired in order — the first of two is an argument-2, the next its argument-3 — and each pair's mode is
    /// the flag on the part whose FIRST element opens the pair (<paramref name="partFlags"/>, the keywords that preceded
    /// it in the source; the keywords precede argument-2). The §2023:15.87.2 shapes the binder cannot decide statically are
    /// decided here and set EC-ARGUMENT-FUNCTION with a zero-length result: an odd element count (an argument-2 without
    /// its argument-3), a keyword flag on an argument-3 element, or FIRST together with LAST. A list of argument-1 alone
    /// is the empty argument list of <see cref="IntrinsicArguments.RequireArguments"/>. The substitution itself is
    /// the ONE <see cref="Substitute"/> kernel.</summary>
    [GeneratedCodeCallable]
    public static string SubstituteFlat(string[][] parts, int[] partFlags, LocaleFacts? classification = null)
    {
        int n = -1;                                                              // argument-1 is of no pair
        foreach (var p in parts) n += p.Length;
        IntrinsicArguments.RequireArguments(n, "SUBSTITUTE");
        if (n % 2 != 0)
        {
            // Row DOC-A.1-90's ZERO-LENGTH class for all three shape screens here: §2023:15.87.4 RV3 populates the
            // returned value by copying argument-1 THROUGH the argument-2 / argument-3 pairing, so it is the
            // pairing that determines the returned length — and the pairing is exactly what is rejected. (r1
            // states zero length outright, but only for a zero-length argument-1 / argument-2; these three rest
            // on the row.)
            return Exceptions.ExceptionState.ArgumentErrorZeroLength(
                "SUBSTITUTE: the enumerated argument-2 / argument-3 list has an odd number of elements — every argument-2 needs its argument-3 (ISO §2023:15.87.2 over §2023:15.3)");
        }
        var froms = new string[n / 2];
        var tos = new string[n / 2];
        var modes = new int[n / 2];
        string source = parts[0][0];                                             // an enumeration is never empty (AllArgs)
        int at = -1;
        for (int p = 0; p < parts.Length; p++)
            for (int e = 0; e < parts[p].Length; e++, at++)
            {
                if (at < 0) continue;                                            // argument-1
                int flag = e == 0 ? partFlags[p] : 0;
                if ((at & 1) == 0)
                {
                    if ((flag & 3) == 3)
                        return Exceptions.ExceptionState.ArgumentErrorZeroLength(   // row DOC-A.1-90 zero-length class, as above
                            "SUBSTITUTE: FIRST and LAST are specified for one argument-2 / argument-3 pair (ISO §2023:15.87.2)");
                    froms[at / 2] = parts[p][e];
                    modes[at / 2] = flag;
                }
                else
                {
                    if (flag != 0)
                        return Exceptions.ExceptionState.ArgumentErrorZeroLength(   // row DOC-A.1-90 zero-length class, as above
                            "SUBSTITUTE: an ANYCASE / FIRST / LAST keyword precedes an argument-3 element — the keywords precede argument-2 (ISO §2023:15.87.2)");
                    tos[at / 2] = parts[p][e];
                }
            }
        return Substitute(source, froms, tos, modes, classification);
    }

    /// <summary>FIND-STRING (§2023:15.37.4): the 1-based character position of argument-2 (<paramref name="needle"/>)
    /// within argument-1 (<paramref name="hay"/>). With <paramref name="last"/> the LAST occurrence is sought
    /// (rule 1); <paramref name="skip"/> is argument-3 — the number of matches to ignore before determining the
    /// position returned (rule 2, counted from the first occurrence, or from the last when <paramref name="last"/>);
    /// <paramref name="anycase"/> folds case per LOWER-CASE without a LOCALE argument (rule 4) - under the module's
    /// <paramref name="classification"/> when it has one (§2023:15.57.4 RV3). A zero-length argument-1 or
    /// argument-2 (rule 5), or no remaining match (rule 3), returns 0. An OCCURRENCE is any character position at
    /// which argument-2 matches a substring of argument-1 (§2023:15.37.4 RV1 — a plain substring match, OVERLAPPING
    /// occurrences included; §2023:15.37 defines no consumption/advance and never references INSPECT's scanning).</summary>
    /// <remarks>⛔ <paramref name="skip"/> IS <c>Int128</c> BECAUSE ARGUMENT-3 IS TOTAL.
    /// §2023:15.37.3 AR3 is the whole argument rule — "argument-3 shall be an integer data item or integer literal" —
    /// and places no constraint on the value, while §2023:15.37.4 RV2/r3 answer for every integer: ignore that many
    /// matches, and return 0 when none is left. So argument-3 must NOT cross <c>NumericArguments.IntegerArg</c>,
    /// the §2023:15.3 landing for the PARTIAL integer functions — that landing answered an argument past
    /// <c>long</c> with the checking-off default 0, i.e. "ignore no matches", and returned the FIRST match
    /// where rule 3 requires zero; under <c>&gt;&gt;TURN EC-ARGUMENT-FUNCTION CHECKING ON</c> it terminated the
    /// run unit on conforming source. kb/Work R08 removed the same narrowing ONE LEVEL DOWN (an <c>(int)</c>
    /// cast inside this body) and left the <c>Int128</c>→<c>long</c> one at the intake.</remarks>
    [GeneratedCodeCallable]
    public static long FindString(string hay, string needle, bool last, Int128 skip, bool anycase,
                                  LocaleFacts? classification = null)
    {
        if (hay.Length == 0 || needle.Length == 0) return 0;                     // §2023:15.37.4 RV5
        // rule 4 - the LOWER-CASE-without-LOCALE fold, ONE for every ANYCASE matcher: the module's
        // CHARACTER CLASSIFICATION when it has one (§2023:15.57.4 RV3), else the implementor's correspondence (r4).
        string h = anycase ? CobolLocale.FoldLower(hay, classification) : hay;
        string n = anycase ? CobolLocale.FoldLower(needle, classification) : needle;
        var positions = Occurrences(h, n);
        if (positions.Count == 0) return 0;                                      // rule 3 — no match
        if (skip < 0) skip = 0;
        // The comparison stays in the WIDEST domain the argument can arrive on — an
        // unchecked (int) narrowing would let any argument-3 whose LOW 32 BITS fall in 0..Count-1 return a match
        // position where rule 2 leaves no matches and rule 3 requires zero (2^32 shows it; 2^31 and 2^32-1
        // miss it by luck), and the Int128→long narrowing at the INTAKE would do the same thing one level up.
        if (skip >= positions.Count) return 0;                                   // rule 2 exhausts the matches → 0 (rule 3)
        int s = (int)skip;                                                       // exact — 0 ≤ skip < positions.Count
        return positions[last ? positions.Count - 1 - s : s] + 1;                // rule 1 (first/LAST) + rule 2 (ignore skip), 1-based
    }

    /// <summary>⛔ THE OCCURRENCES OF ONE STRING IN ANOTHER, for FIND-STRING and for the FIRST and LAST of SUBSTITUTE: every 0-based
    /// position at which <paramref name="sought"/> matches a substring of <paramref name="text"/>, leftmost first, an occurrence that
    /// overlaps another included. Under ANYCASE both strings are the folded ones.</summary>
    private static List<int> Occurrences(string text, string sought)
    {
        var positions = new List<int>();
        for (int i = 0; (i = text.IndexOf(sought, i, StringComparison.Ordinal)) >= 0; i++)
            positions.Add(i);
        return positions;
    }

    /// <summary>TRIM whose LEADING or TRAILING keyword follows a table(ALL) in argument-1's place (§2023:15.96.2's
    /// `argument-1 [LEADING|TRAILING] [ argument-2 ] …` over §2023:15.3): one element in the range is argument-1 and the
    /// keyword stands where the format prints it. A second element is an argument-2 before the keyword, a list the format
    /// does not have: EC-ARGUMENT-FUNCTION, and unchecked the zero-length value (row DOC-A.1-90: the returned length comes
    /// from the rejected list), as <see cref="SubstituteFlat"/> answers a keyword at the wrong element.</summary>
    [GeneratedCodeCallable]
    public static string TrimEnumerated(string[] lead, long mode, params ReadOnlySpan<string> chars) =>
        lead.Length == 1 ? Trim(lead[0], mode, chars)
            : Exceptions.ExceptionState.ArgumentErrorZeroLength(
                "TRIM: the LEADING / TRAILING keyword follows an argument-2 — the table(ALL) before it has " + lead.Length
                + " elements in its range, and the keyword follows argument-1 (ISO §2023:15.96.2 over §2023:15.3)");

    /// <summary>TRIM (§2023:15.96.4): the argument with LEADING (<paramref name="mode"/> 1), TRAILING (2), or BOTH
    /// (0) characters that match the delete set removed. The delete set is each argument-2's single character
    /// (§2023:15.96.3 AR2); with no argument-2 it is a space (rule 3.a). An argument consisting only of delete-set
    /// characters (or of zero length) returns a zero-length string (rule 4).</summary>
    [GeneratedCodeCallable]
    public static string Trim(string s, long mode, params ReadOnlySpan<string> chars)
    {
        // ⛔ SEQUENTIAL folds, never a set union (§2023:15.96.4 RV5 — "each argument-2 is processed completely in the
        // order that they are specified"; its NOTE: TRIM(a b c) ≡ TRIM(TRIM(a b) c), and TRIM("aabbcc" "c" "b")
        // is "aa"). The former one-pass s.Trim(set) removed interleavings the nesting cannot reach:
        // TRIM("bcab" "c" "b") is "ca" per the rule — the inner fold strips nothing ('c' guards neither edge) —
        // where the union gave "a" (the §15 close-out's find). The NOTE's own example agrees
        // under both readings, which is why a NOTE-derived golden would have passed over the defect.
        // ⛔ r3's ANTECEDENT IS SYNTACTIC — "When no argument-2 is specified" (§2023:15.96.3 AR3) — and an EMPTY
        // `chars` array IS exactly that syntactic fact, which is why it may be decided here: IntrinsicRenderer's
        // "Trim" arm emits no `chars` at all for the one-argument form, and the table(ALL) lane cannot deliver an
        // empty list (IntrinsicArguments.AllArgs raises EC-ARGUMENT-FUNCTION on an enumeration over no occurrences).
        // Nothing else reaches this branch. r3 a) and b) are ONE fold because the typed-native model stores a
        // national item as UTF-16 code units, one per national character position, so the national space IS
        // U+0020 and a separate constant would be a second mechanism (AR-15.96.3-3).
        // (r3 is not decided on an `any` flag computed AFTER every zero-length argument-2
        // is filtered out: that would re-apply r3's default where its antecedent is FALSE —
        // `FUNCTION TRIM(X DYN-ITEM)` over an empty ANY LENGTH / DYNAMIC LENGTH argument-2 would silently trim
        // SPACES, a value the source never asked for.)
        if (chars.Length == 0) return TrimOne(s, mode, ' ');
        string r = s;
        foreach (string c in chars)
        {
            // §2023:15.96.3 AR2 — argument-2 "shall be a single character". IntrinsicArgumentRules' ExactWidth(1)
            // predicate decides every argument-2 whose width is STATIC and fails OPEN on the rest (an ANY
            // LENGTH or DYNAMIC LENGTH item, a computed-length ref-mod, a table(ALL) element), so the VALUE
            // screen is owed here: a specified argument-2 that is not one character position is an incorrect
            // argument value, §2023:15.3 AR14 — "If the evaluation of an argument results in an incorrect value
            // for that argument … the EC-ARGUMENT-FUNCTION exception condition is set to exist". The
            // substituted result is the zero-length value (docs/CONFORMANCE.md DOC-A.1-90's first class:
            // TRIM's returned LENGTH is derived from the rejected argument, since argument-2 alone decides
            // which character positions are removed, so no length survives the rejection).
            if (IntrinsicArguments.LengthViolation("TRIM", 2, c, 1, 1, null, "§2023:15.96.3 AR2") is { } bad)
                return Exceptions.ExceptionState.ArgumentErrorZeroLength(bad);
            r = TrimOne(r, mode, c[0]);
        }
        return r;

        static string TrimOne(string t, long mode, char c) => mode switch
        {
            1 => t.TrimStart(c),     // LEADING (rule 1)
            2 => t.TrimEnd(c),       // TRAILING (rule 2)
            _ => t.Trim(c),          // both (rule 3)
        };
    }

    // ── FUNCTION STANDARD-COMPARE (§2023:15.85) — the cultural-ordering comparison ────────────────────────────────

    /// <summary>
    /// STANDARD-COMPARE (ISO §2023:15.85.4): compare <paramref name="a"/> and <paramref name="b"/> "in accordance with
    /// the ordering table and ordering level being used" (r5) and return <c>"&lt;"</c>, <c>"="</c> or <c>"&gt;"</c>
    /// (r6), one character long (r7).
    /// </summary>
    /// <param name="orderingTable">The ordering table's name: the DECODED literal-9 of the ORDER TABLE clause the call's
    /// ordering-name-1 resolves to, or, where the call names none, the default table of the edition the program is compiled at
    /// (§2023:15.85.3 AR5; <see cref="DefaultOrderingTable"/>).</param>
    /// <param name="level">Argument-4, the ordering level; <see langword="null"/> means it was not specified, which
    /// §2023:15.85.4 RV1 resolves to "the highest level defined in the ordering table" — four here (the ISO/IEC 14651-style
    /// four-level ordering: primary, secondary, tertiary, and the shifted variable weights). A specified value of
    /// zero or less violates §2023:15.85.3 AR6 (EC-ARGUMENT-FUNCTION); one past the table's highest is §2023:15.85.4 RV2's
    /// EC-ORDER-NOT-SUPPORTED.</param>
    /// <remarks>
    /// <para><b>r2 — the unavailable table or level.</b> "If the cultural ordering table is not available on the
    /// processor, or the specified ordering level is not available, or the level number specified by argument-4
    /// is not defined in the ordering table, the EC-ORDER-NOT-SUPPORTED exception condition is set to exist."
    /// Both legs route through the ONE raise site (<see cref="CheckedCondition.OrderNotSupported"/>): fatal when
    /// checking is enabled, and otherwise the §2023:14.6.13.1.3 #8 implementor choice — this implementation continues
    /// and answers <c>"="</c>, a defined deterministic value rather than an undefined one.</para>
    /// <para><b>r3 — the national conversion.</b> "If the arguments are of different classes, and one is
    /// national, the other argument is converted to class national for purposes of comparison." On the D-N1
    /// substrate an alphanumeric position and a national position are both ONE UTF-16 code unit and the two
    /// repertoires are the same 65,536 code units, so that conversion is the IDENTITY and both operands arrive
    /// here as <see cref="string"/> already in it. Nothing to do — recorded so its absence is not mistaken for
    /// an omission.</para>
    /// <para><b>r4 — the operands.</b> "For purposes of comparison, trailing spaces are truncated from the
    /// operands except that an operand consisting of all spaces is truncated to a single space" — the SAME rule
    /// §2023:8.8.4.2.11 states for locale-based comparison, so it is the same one implementation
    /// (<c>LocaleCollation.TrimForLocale</c>), never a second copy. Note it is not a plain trim: <c>"    "</c>
    /// becomes <c>" "</c>, not <c>""</c>.</para>
    /// <para><b>The alternate handling is SHIFTED</b>, at every level: that is the ISO/IEC 14651 default the
    /// default ordering table names — variable elements (space, punctuation, symbols other than currency signs) ignored through level 3
    /// and weighted at level 4 — so <c>"a-b"</c> and <c>"ab"</c> compare equal at levels 1–3 and differ at 4.</para>
    /// </remarks>
    [GeneratedCodeCallable]
    public static string StandardCompare(string? a, string? b, string orderingTable, long? level)
    {
        // ⛔ §2023:15.85.3 AR6 is an ARGUMENT rule, decided on the VALUE of a specified argument-4: a data
        // item holding 0 or a negative integer violates "shall be a positive nonzero integer" and sets
        // EC-ARGUMENT-FUNCTION - it is neither "unspecified" (the old 0 sentinel silently compared at level 4) nor a
        // level the table does not define (r2's EC-ORDER-NOT-SUPPORTED, which a NEGATIVE one raised instead). The
        // result is DOC-A.1-90's fixed one-character class: one space.
        if (level is <= 0)
            return Exceptions.ExceptionState.ArgumentErrorSpaces(
                $"FUNCTION STANDARD-COMPARE argument-4 {level} shall be a positive nonzero integer (§2023:15.85.3 AR6)", 1);
        // r1: an unspecified argument-4 is the highest level the ordering table defines. The derived table's
        // levels are UCA's four, so that is 4 — Quaternary under Shifted.
        long lvl = level ?? 4;
        if (!LocaleCollationResolver.TryGetOrderingTable(orderingTable, out CollationTable table))
            return OrderNotSupported($"the cultural ordering table '{orderingTable}' is not available on this "
                + "processor (ISO §2023:15.85.4 RV2; §2023:12.3.7.4 GR17 leaves literal-9's allowable content to the "
                + "implementor)" + (LocaleCollationResolver.ResolveLocale(orderingTable).Failure is { } failure
                    ? $": its site collation data cannot be used ({failure.Message})" : ""));
        if (lvl is < 1 or > 4)
            return OrderNotSupported($"ordering level {lvl} is not defined in the ordering table '{orderingTable}', which defines levels 1..4 "
                + "(ISO §2023:15.85.4 RV2)");

        // The table and level are resolved and cached once per program; the operands are trimmed as spans,
        // so a space-padded PIC X(n) argument costs no substring per call.
        int c = CollationEngine.OrderingAtLevel(table, (int)lvl)
            .Compare(LocaleCollation.TrimForLocale(a.AsSpan()), LocaleCollation.TrimForLocale(b.AsSpan()));
        return c < 0 ? "<" : c > 0 ? ">" : "=";                // r6, one character (r7)

        static string OrderNotSupported(string detail)
        {
            Exceptions.ExceptionState.RaiseIfEnabled(CheckedCondition.OrderNotSupported, "FUNCTION STANDARD-COMPARE: " + detail);
            return "=";   // checking off — the §2023:14.6.13.1.3 #8 implementor choice, documented in CONFORMANCE.md
        }
    }

    // ── FUNCTION BOOLEAN-OF-INTEGER / INTEGER-OF-BOOLEAN (§2023:15.13 / §2023:15.45) — boolean conversions ─────────────

    /// <summary>BOOLEAN-OF-INTEGER (ISO §2023:15.13.4 RV1): the boolean value whose bit configuration is the binary
    /// representation of <paramref name="value"/> — the rightmost boolean position is the low-order binary
    /// digit — zero-filled or TRUNCATED ON THE LEFT to exactly <paramref name="length"/> boolean positions.
    /// Left truncation is NORMAL, not an error: the result is <c>value mod 2^length</c> (Annex D.10's
    /// 544→low-6-bits worked example). §2023:15.13.3: argument-2 shall be a positive nonzero integer (r2);
    /// argument-1 shall be positive (r1), which WiseOwl COBOL reads as admitting 0, all-zero bits
    /// (docs/conformance D-BOOLEAN-OF-INTEGER-ZERO states both readings), and rejects a
    /// negative via EC-ARGUMENT-FUNCTION (§2023:15.3). The documented WiseOwl COBOL maximum returned-value length
    /// (§2023:15.4) is <see cref="ReturnedValueMaximum"/>, the carrier ceiling (docs/CONFORMANCE.md row DOC-A.1-93). The
    /// '0'/'1' string is the D-B1 boolean substrate.</summary>
    /// <remarks>⛔ THE VALUE IS NOT LIMITED BY A CARRIER. §2023:15.13.4 RV1's "binary representation of the value of argument-1" is a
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
        // ⛔ THREE DIFFERENT RULES, THREE ARMS — never one condition. The three rejections below
        // have different OWNERS and, because §2023:15.13.4 RV1 makes the returned LENGTH argument-2 itself, two
        // different documented substituted results. A single `length < 1 || length > 8191` arm answering "0"
        // conflated the first two and got the answer wrong for both.

        // ── §2023:15.13.3 AR2 — an ARGUMENT rule: "Argument-2 shall be a positive nonzero integer."
        // The rejected argument IS the one the returned length derives from, so there is no length to return at
        // all: docs/CONFORMANCE.md row DOC-A.1-90's zero-length class (§2023:15.3 AR14), the same answer its
        // FORMATTED-DATE / FORMATTED-DATETIME / FORMATTED-TIME / BASECONVERT siblings give.
        if (length < 1)
        {
            result = Exceptions.ExceptionState.ArgumentErrorZeroLength(
                $"FUNCTION BOOLEAN-OF-INTEGER argument-2 {length} shall be a positive nonzero integer (§2023:15.13.3 AR2)");
            return true;
        }

        // ── §2023:15.4 — a RETURNED-VALUE-LENGTH rule, NOT an argument rule. Any length past the maximum *is* a
        // positive nonzero integer, so §2023:15.13.3 AR2 is satisfied; what is violated is "the maximum length specified
        // by the implementor for a returned value", docs/CONFORMANCE.md row DOC-A.1-93's ReturnedValueMaximum.
        // Row 93's documented result is likewise a zero-length value, asked through the one §2023:15.4 guard BEFORE
        // the value is allocated.
        if (ReturnedValueOverMaximum("BOOLEAN-OF-INTEGER", length) is not { } over) return false;
        result = over;
        return true;
    }

    /// <summary>The answer for a negative argument-1.</summary>
    private static string NegativeBooleanValue(string value, long length)
    {
        // ── §2023:15.13.3 AR1 — an ARGUMENT rule about argument-1. ⚠ THE SUBSTITUTE IS DELIBERATELY NOT ZERO
        // LENGTH: argument-2 is valid here, so the returned length is fully determined and row DOC-A.1-90's
        // general clause applies instead of its zero-length class — "the zero value of the type the function
        // returns", which for the §2023:15.13.4 RV1 boolean item of argument-2 positions is that many '0' positions.
        // This arm is the discriminator the two above are measured against; do not merge it with them.
        Exceptions.ExceptionState.ArgumentError(
            $"FUNCTION BOOLEAN-OF-INTEGER argument-1 {value} is negative (§2023:15.13.3 AR1)");
        return new string('0', (int)length);
    }

    /// <summary>INTEGER-OF-BOOLEAN (ISO §2023:15.45.4 RV1): the unsigned binary value of argument-1's bit
    /// configuration, most-significant bit first, over a temporary boolean item sized to argument-1 (r1a/r1b), for an argument of at
    /// most <see cref="ScaledBooleanPositions"/> positions, whose value the <see cref="Int128"/> carrier always holds. An argument that
    /// may be longer takes <see cref="IntegerOfBooleanExact"/> (<c>IntrinsicCarrierFacts.ValueMayLeaveCarrier</c>).
    /// A zero-length argument (a zero-length hex-boolean literal, §2023:8.3.3.4.3) is value 0,
    /// the natural reading of an empty configuration (no explicit rule).</summary>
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

    /// <summary>⛔ INTEGER-OF-BOOLEAN OF ANY LENGTH, UNDER NATIVE ARITHMETIC: "the unsigned binary value represented by the same bit
    /// configuration" (§2023:15.45.4 RV1b) whatever its size, since the rule sets no limit on the positions. The value is exact, as
    /// every native integer is (docs/conformance DOC-A.1-123), within the published range |value| &lt; 10^6145 (DOC-A.1-179).</summary>
    [GeneratedCodeCallable]
    public static CobolExact IntegerOfBooleanExact(string boolean) =>
        IsBooleanImage(boolean) ? CobolExact.OfBits(boolean) : CobolExact.From(NotOfClassBoolean(), 0);

    /// <summary>INTEGER-OF-BOOLEAN under a standard arithmetic mode: the exact value contained in the mode's intermediate
    /// (§2023:15.4.1; §2002:15.3.1), so it is rounded once to the intermediate's digits when it has more: 34 under STANDARD-DECIMAL
    /// (§2023:8.8.1.5.2 GR1), 32 under ARITHMETIC IS STANDARD (§2002:8.8.1.3.1.1).</summary>
    [GeneratedCodeCallable]
    public static CobolDec IntegerOfBooleanDec(DecArithmetic ar, string boolean) =>
        ar.Item(IntegerOfBooleanExact(boolean).ToDecRounded(ar.Mode));

    private static bool IsBooleanImage(string boolean) => boolean.AsSpan().IndexOfAnyExcept('0', '1') < 0;

    private static long NotOfClassBoolean() => Exceptions.ExceptionState.ArgumentError(
        "FUNCTION INTEGER-OF-BOOLEAN argument-1 is not of class boolean (§2023:15.45.3 AR1)");
}
