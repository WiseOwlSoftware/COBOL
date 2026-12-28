// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Collation;
using WiseOwl.Cobol.Runtime.Collation.Locale;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Globalization;
using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Runtime.Intrinsics;

/// <summary>
/// The functions of characters and strings (ISO §2023:15): CHAR, CHAR-NATIONAL, ORD, UPPER-CASE, LOWER-CASE, REVERSE, LENGTH, BYTE-LENGTH, CONCAT,
/// SUBSTITUTE, FIND-STRING, TRIM and STANDARD-COMPARE, with the maximum length of a returned value (§2023:15.4).
/// </summary>
/// <remarks>CHAR and ORD are relative to the program collating sequence (§2023:15.15, §2023:15.70): the overload without a collation is the native
/// sequence (ordinal character codes; STANDARD-1 and STANDARD-2 are this identity, and CHAR takes their 128 positions as its bound), and the
/// <see cref="CobolCollation"/> overload takes the program's collation object, which the generated code passes only for a program whose sequence is not the
/// identity.</remarks>
[GeneratedCodeCallable]
public static class TextFunctions
{
    /// <summary>The returned length of <c>CHAR</c> and <c>CHAR-NATIONAL</c>: one character position, fixed by
    /// the function (§2023:15.15.4 / §2023:15.16.4 each return "the character in ordinal position argument-1"), never by
    /// the argument. That is what puts a rejected CHAR / CHAR-NATIONAL in docs/conformance row
    /// <c>DOC-A.1-90</c>'s general "spaces" clause rather than in its zero-length class, and it is the length
    /// the four §2023:15.15.3 / §2023:15.16.3 guards hand to <see cref="Exceptions.ArgumentExceptions.ArgumentErrorSpaces"/>
    /// (the guards pass it rather than spelling <c>" "</c> themselves).</summary>
    private const int CharPositions = 1;

    /// <summary>The §2023:15.4 returned-value maximum, one number (docs/conformance row <c>DOC-A.1-93</c>).
    /// §2023:15.4: "If the length of the returned value exceeds the maximum length specified by the implementor
    /// for a returned value, an EC-ARGUMENT-FUNCTION exception condition is set to exist." The maximum is the
    /// carrier's own ceiling, <see cref="CobolDynString.MaxLength"/> (a returned value is a .NET
    /// <see cref="string"/>), the determination row <c>DOC-A.1-62</c> already makes for a dynamic-length item: where the
    /// standard leaves the choice, Wise Owl COBOL takes GnuCOBOL's answer, and GnuCOBOL 3.2
    /// returns a 10,000-position UPPER-CASE, REVERSE, CONCAT and SUBSTITUTE whole. It is not the 8,191-position
    /// literal maximum (§2023:8.3.3.4.3 SR1, <c>CobolLiteral.MaxLiteralPositions</c>): that bounds what source text can
    /// write, and a returned value is sized by run-time data.</summary>
    public const int ReturnedValueMaximum = CobolDynString.MaxLength;

    /// <summary>The one §2023:15.4 guard: <see langword="null"/> while <paramref name="length"/> is within
    /// <see cref="ReturnedValueMaximum"/>, else EC-ARGUMENT-FUNCTION is set and the row <c>DOC-A.1-93</c> result,
    /// the zero-length value, is returned for the caller to return. Asked by every function whose returned value can
    /// outgrow its arguments (CONCAT, SUBSTITUTE, CONVERT, BASECONVERT, BOOLEAN-OF-INTEGER); a function whose length
    /// follows an argument cannot pass the maximum, because no item is longer than the carrier.</summary>
    internal static string? ReturnedValueOverMaximum(string function, long length) =>
        length <= ReturnedValueMaximum ? null
        : RunUnit.Current.Exceptions.Arguments.ArgumentErrorZeroLength(
            $"FUNCTION {function}'s returned value reaches {length.ToString("N0", System.Globalization.CultureInfo.InvariantCulture)} "
            + $"character positions, past the documented maximum of {ReturnedValueMaximum.ToString("N0", System.Globalization.CultureInfo.InvariantCulture)} "
            + "(ISO §2023:15.4; Wise Owl COBOL's conformance statement, DOC-A.1-93)");

    /// <summary>CHAR (§2023:15.15.4): the character in ordinal position <paramref name="n"/> (1-based) of the
    /// alphanumeric program collating sequence, native sequence: position n is char code n−1 (IF105A asserts
    /// CHAR(37) = '$', ASCII 36). Out-of-range ordinal → EC-ARGUMENT default one-space result (§2023:15.3).</summary>
    /// <param name="n">Argument-1: the ordinal position of the character, from 1.</param>
    [GeneratedCodeCallable]
    public static string Char(long n) => Char(n, NativeCollatingSequence.Positions);

    /// <summary>CHAR under an identity program collating sequence over fewer characters than the native set: STANDARD-1 /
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
            // checking is on; otherwise docs/conformance row DOC-A.1-90's general clause, one space, CHAR's
            // returned length is fixed by the function at one character position (§2023:15.15.4), not by the rejected
            // argument, so the row's zero-length class does not reach here.
            return RunUnit.Current.Exceptions.Arguments.ArgumentErrorSpaces(
                $"CHAR argument {n} outside the collating sequence of {positions} positions ({RunUnit.Current.Exceptions.EditionRule("§1989:A.2.9.3 AR2", "§2023:15.15.3 AR2")})", CharPositions);
        }
        return ((char)c).ToString();
    }

    /// <summary>CHAR under a non-identity PCS (§2023:15.15.4): the character at ordinal position <paramref name="n"/>
    /// of the sequence, a shared (ALSO) position returns "the first character DEFINED for that character
    /// position" (rule 2 / §2023:12.3.7.4 GR7 1.6: literal-1, in SOURCE order), an above-block position returns its
    /// native code unit (GR7 1.3), and the §2023:15.15.3 AR2 domain is the sequence's own
    /// <see cref="CobolCollation.PositionCount"/> ("greater than zero and less than or equal to the
    /// number of positions").</summary>
    /// <param name="n">Argument-1: the ordinal position of the character, from 1.</param>
    /// <param name="collation">The alphanumeric program collating sequence.</param>
    /// <remarks>One collation reader serves CHAR and ORD. A body that dropped the native-ordinal fallback ORD keeps
    /// (CHAR(255) under an ALSO collapse would return the EC default, CHAR(257) two positions low, and CHAR and ORD
    /// would not be inverses), scanned <c>weights[]</c> for the lowest-coded member of a shared position (CHAR(1) =
    /// 'A' where literal-1 'C' is owed), or bounded the domain by the 256-entry block (255 refused, 65,536 admitted,
    /// inverted on both ends) would be wrong. <see cref="CobolCollation.CharAt"/> and <see cref="CobolCollation.Weight"/> are exact
    /// inverses by construction, which is what makes ORD∘CHAR the identity the golden asserts.</remarks>
    [GeneratedCodeCallable]
    public static string Char(long n, CobolCollation collation)
    {
        int c = collation.CharAt(n - 1);
        if (c < 0)
        {
            return RunUnit.Current.Exceptions.Arguments.ArgumentErrorSpaces(     // row DOC-A.1-90's general clause: §2023:15.15.4 fixes the length at 1
                $"CHAR argument {n} outside the collating sequence of "
                + $"{collation.PositionCount} positions ({RunUnit.Current.Exceptions.EditionRule("§1989:A.2.9.3 AR2", "§2023:15.15.3 AR2")})", CharPositions);
        }
        return ((char)c).ToString();
    }

    /// <summary>CHAR-NATIONAL (§2023:15.16.4): the character in ordinal position <paramref name="n"/> (1-based) of
    /// the native national collating sequence, UTF-16 code-unit order (one char per national position, D-N1;
    /// position n is code unit n−1). This parameterless body serves every identity national program collating
    /// sequence (none declared, NATIVE, UCS-4, the §2023:8.5.1.4 codepoint≡code-unit equivalence); a non-native
    /// <c>ALPHABET … FOR NATIONAL</c> literal phrase routes to the <see cref="NationalCollation"/> overload.
    /// An out-of-range ordinal violates §2023:15.16.3 AR2: EC-ARGUMENT-FUNCTION, with the §2023:15.3 default
    /// one-space result when checking is off. The result is of class national (§2023:15.16.1): the catalog row's
    /// National category carries that.</summary>
    /// <param name="n">Argument-1: the ordinal position of the character, from 1.</param>
    [GeneratedCodeCallable]
    public static string CharNational(long n)
    {
        long c = n - 1;
        if (c is < 0 or >= NativeCollatingSequence.Positions)
        {
            return RunUnit.Current.Exceptions.Arguments.ArgumentErrorSpaces(     // row DOC-A.1-90's general clause: §2023:15.16.4 fixes the length at 1
                $"CHAR-NATIONAL argument {n} outside the national collating sequence (§2023:15.16.3 AR2)", CharPositions);
        }
        return ((char)c).ToString();
    }

    /// <summary>CHAR-NATIONAL under a non-native national program collating sequence (§2023:15.16.4; the emitted
    /// <c>__COLLATE_NAT</c> table): the character at position n−1, a shared (ALSO) position returns the first
    /// character defined for it (rule 2, deterministic per implementor item 22).</summary>
    /// <param name="n">Argument-1: the ordinal position of the character, from 1.</param>
    /// <param name="national">The national program collating sequence.</param>
    [GeneratedCodeCallable]
    public static string CharNational(long n, CobolCollation national)
    {
        int c = national.CharAt(n - 1);
        if (c < 0)
        {
            return RunUnit.Current.Exceptions.Arguments.ArgumentErrorSpaces(     // row DOC-A.1-90's general clause: §2023:15.16.4 fixes the length at 1
                $"CHAR-NATIONAL argument {n} outside the national collating sequence (§2023:15.16.3 AR2)", CharPositions);
        }
        return ((char)c).ToString();
    }

    /// <summary>ORD (§2023:15.70.4): the 1-based ordinal position of the argument's (single) character in the
    /// alphanumeric program collating sequence (r1), native: char code + 1. The inverse of CHAR. A NATIONAL
    /// argument (§2023:15.70.3 admits category national) reads the national program collating sequence instead
    /// (r2), this same parameterless body is the r2 value for every identity national sequence (none declared,
    /// NATIVE, UCS-4, code-unit order); a non-native <c>ALPHABET … FOR NATIONAL</c> sequence routes to
    /// the <see cref="NationalCollation"/> overload below, and the binder never routes a national argument to
    /// the alphanumeric-weights overload (its 256-entry domain would alias national characters).</summary>
    /// <param name="s">Argument-1, one character.</param>
    [GeneratedCodeCallable]
    public static long Ord(string s) => OrdArgumentViolation(s) is { } bad
        ? RunUnit.Current.Exceptions.Arguments.ArgumentError(bad)
        : s[0] + 1;

    /// <summary>ORD under a NON-identity collating sequence, the one <see cref="CobolCollation"/> carrier
    /// (§2023:15.70.4 RV1 for the alphanumeric program collating sequence, r2 for the national one; a LOCALE sequence
    /// answers through its materialized positions): the character's collating position
    /// + 1. ALSO members share one position; a character past a table's positioned block continues the sequence per
    /// §2023:12.3.7.4 GR7 1.3 (that arithmetic lives in the one <see cref="CobolCollation.Weight"/> reader
    /// beside its exact inverse <see cref="CobolCollation.CharAt"/>).</summary>
    /// <param name="s">Argument-1, one character.</param>
    /// <param name="collation">The program collating sequence of the argument's class.</param>
    [GeneratedCodeCallable]
    public static long Ord(string s, CobolCollation collation) => OrdArgumentViolation(s) is { } bad
        ? RunUnit.Current.Exceptions.Arguments.ArgumentError(bad)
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
    /// <param name="s">Argument-1.</param>
    [GeneratedCodeCallable]
    public static string UpperCase(string s) => s.Length == 0 ? CaseArgumentZeroLength("UPPER-CASE", "§1989:A.2.44.3 AR1", "§2023:15.97.3 AR1") : s.ToUpperInvariant();

    /// <summary>LOWER-CASE (§2023:15.57.4): every uppercase letter replaced by its lowercase correspondent. A zero-length
    /// argument violates §2023:15.57.3 AR1 (<see cref="UpperCase(string)"/>).</summary>
    /// <param name="s">Argument-1.</param>
    [GeneratedCodeCallable]
    public static string LowerCase(string s) => s.Length == 0 ? CaseArgumentZeroLength("LOWER-CASE", "§1989:A.2.22.3 AR1", "§2023:15.57.3 AR1") : s.ToLowerInvariant();

    /// <summary>REVERSE (§2023:15.78.4): the argument's characters in reverse order; same length. A zero-length
    /// argument violates §2023:15.78.3 AR1 (<see cref="UpperCase(string)"/>).</summary>
    /// <param name="s">Argument-1.</param>
    [GeneratedCodeCallable]
    public static string Reverse(string s)
    {
        if (s.Length == 0) return CaseArgumentZeroLength("REVERSE", "§1989:A.2.38.3 AR1", "§2023:15.78.3 AR1");
        char[] a = s.ToCharArray();
        Array.Reverse(a);
        return new string(a);
    }

    /// <summary>The one zero-length-argument guard of the length-preserving text functions UPPER-CASE, LOWER-CASE and
    /// REVERSE (§2023:15.97.3 / §2023:15.57.3 / §2023:15.78.3 AR1, "shall be at least one character position in length";
    /// §2002:15.78.2 / §2002:15.65.2 AR1 say the same): the static screen (IntrinsicArgumentRules MinWidth) sees only a
    /// width known at bind time, so an argument that is empty at run time arrives here. The returned value's length is the
    /// argument's, so the checking-off answer is the zero-length class of row DOC-A.1-90 (<see
    /// cref="ArgumentExceptions.ArgumentErrorZeroLength"/>). <paramref name="rule1985"/> and <paramref name="rule"/> are the function's
    /// argument rule in the 1989 amendment and in COBOL-2023, the message citing the activation's edition's
    /// (<see cref="Exceptions.ExceptionEngine.EditionRule"/>). The locale-bearing forms (<see cref="CobolLocale"/>)
    /// call it too, so every carrier agrees.</summary>
    internal static string CaseArgumentZeroLength(string function, string rule1985, string rule) =>
        RunUnit.Current.Exceptions.Arguments.ArgumentErrorZeroLength(
            IntrinsicArguments.LengthViolation(function, 1, "", 1, null, rule1985, rule)!);

    /// <summary>LENGTH (§2023:15.50.4): the runtime residue of the bind-time fold: the length in
    /// character positions of a value only the backend rendered (a nested string-function result, whose padded
    /// fixed-width image length is its character-position count). Fixed items and literals fold at bind time and
    /// never reach here.</summary>
    /// <param name="s">The characters of argument-1.</param>
    [GeneratedCodeCallable]
    public static long Length(string s) => s.Length;

    /// <summary><see cref="Length"/> of an argument examined where it stands, which is not read for it.</summary>
    /// <param name="s">The argument.</param>
    [GeneratedCodeCallable]
    public static long LengthText(ExaminedText s) => s.Length;

    /// <summary>FUNCTION BYTE-LENGTH's runtime body (§2023:15.14.4): the length of the argument's
    /// storage image, which the emitter renders through the one byte channel (<c>StorageImage.Of</c>,
    /// char==byte; a national view is its UTF-16BE bytes) for the shapes the compile-time fold cannot size: a
    /// reference-modified view, an ANY LENGTH or DYNAMIC LENGTH item, an OCCURS DEPENDING group's current extent.
    /// FUNCTION LENGTH's §2023:15.50.4 RV6 (a dynamic-length item's current length in BYTES) rides the same body.</summary>
    /// <param name="storage">The storage of argument-1, one character for each byte.</param>
    [GeneratedCodeCallable]
    public static long ByteLength(string storage) => storage.Length;

    /// <summary><see cref="ByteLength"/> of an argument examined where it stands, which is not read for it.</summary>
    /// <param name="storage">The storage of the argument, one character for each byte.</param>
    [GeneratedCodeCallable]
    public static long ByteLengthText(ExaminedText storage) => storage.Length;

    /// <summary>BYTE-LENGTH (§2023:15.14.4 RV1) of a NATIONAL function result: the result's string image holds one UTF-16
    /// code unit per national position, and a national position is 2 bytes (D-N1).</summary>
    /// <param name="image">The characters of the function's result.</param>
    [GeneratedCodeCallable]
    public static long ByteLengthNational(string image) => 2L * image.Length;

    /// <summary>BYTE-LENGTH (§2023:15.14.4 RV1, r4) of a BOOLEAN function result: the result's string image holds one
    /// '0'/'1' character per boolean position, and a boolean function's implicit usage is BIT (§2023:15.2 GR2), 8
    /// positions to the byte, "rounded to the next larger integer value" when they do not fill one.</summary>
    /// <param name="image">The characters of the function's result.</param>
    [GeneratedCodeCallable]
    public static long ByteLengthBoolean(string image) => (image.Length + 7L) / 8;

    /// <summary>CONCAT (§2023:15.18.4, 2023): the characters of all arguments in order, argument-1 followed by each
    /// argument-2 (rules 1 &amp; 4). Each argument arrives as its fixed-width display image (trailing padding
    /// included, §2023:15.18.4 RV1 "all of the characters"), so the result length is the sum of the argument
    /// widths. That sum is the one CONCAT length that can pass the §2023:15.4 maximum (<see cref="ReturnedValueMaximum"/>),
    /// so it is measured before the value is built. The format's argument-2 is required (§2023:15.18.2), so a table(ALL) that
    /// is the whole list and has one element in its range gives a list with no argument-2.</summary>
    /// <param name="parts">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static string Concat(params ReadOnlySpan<string> parts)
    {
        IntrinsicArguments.RequireArguments(parts.Length - 1, "CONCAT");
        long length = 0;
        foreach (var part in parts) length += part.Length;
        return ReturnedValueOverMaximum("CONCAT", length) ?? string.Concat(parts);
    }

    /// <summary>SUBSTITUTE (§2023:15.87.4): argument-1 (<paramref name="source"/>) with each occurrence of a
    /// <paramref name="froms"/> substring replaced by the parallel <paramref name="tos"/> string. Each pair's
    /// <paramref name="modes"/> flags select FIRST (bit 0, only the first occurrence, rule 3.a), LAST (bit 1,
    /// only the last, rule 3.b), or ALL (default), and ANYCASE (bit 2, case-folded matching per LOWER-CASE,
    /// rule 5). The scan is a single left-to-right pass: at each position the first pair (in listed order) whose
    /// argument-2 matches AND is eligible is substituted, then the scan resumes past the matched SOURCE substring
    /// (rules 3/4, a substituted argument-3 is never re-scanned, so two replaced substrings never overlap). A zero-length argument-1 or any zero-length argument-2 sets EC-ARGUMENT-FUNCTION and returns
    /// a zero-length value (rule 1). FIRST and LAST target the leftmost and the rightmost substring of the source that matches, one
    /// that overlaps another included (<see cref="Occurrence"/>): LAST "aa" of "aaa" is at character 2
    /// (docs/conformance/3/D-SUBSTITUTE-LAST.md).</summary>
    /// <param name="source">Argument-1.</param>
    /// <param name="froms">The argument-2 of each pair: the characters to replace.</param>
    /// <param name="tos">The argument-3 of each pair: the characters that replace them.</param>
    /// <param name="modes">The keywords of each pair as a sum: 1 for FIRST, 2 for LAST, 4 for ANYCASE.</param>
    /// <param name="classification">The locale in effect for character classification, or null when there is none.</param>
    [GeneratedCodeCallable]
    public static string Substitute(string source, string[] froms, string[] tos, int[] modes, LocaleFacts? classification = null)
    {
        if (source.Length == 0 || froms.Any(f => f.Length == 0))                 // §2023:15.87.4 RV1
        {
            // §2023:15.87.4 RV1 states the result itself ("the returned value is of zero length") so this arm does
            // not rest on an implementor determination; it shares only the mechanism.
            return RunUnit.Current.Exceptions.Arguments.ArgumentErrorZeroLength(
                "SUBSTITUTE argument-1 or an argument-2 is of zero length (§2023:15.87.4 RV1)");
        }
        int k = froms.Length;
        // ANYCASE (rule 5) folds via LOWER-CASE without the LOCALE argument - the one fold every ANYCASE matcher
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
        // SOURCE, as FIND-STRING finds it (Occurrence); −1 means "every occurrence" (the default) or "no occurrence".
        var target = new int[k];
        for (int p = 0; p < k; p++)
        {
            bool anycase = (modes[p] & 4) != 0;
            if ((modes[p] & 3) == 0) { target[p] = -1; continue; }               // ALL: no single target
            bool last = (modes[p] & 1) == 0;                                     // FIRST or LAST
            target[p] = anycase ? Occurrence(srcLower, fromsLower[p], last, skip: 0) : Occurrence(source, froms[p], last, skip: 0);
        }
        var sb = new System.Text.StringBuilder(source.Length);
        for (int i = 0; i < source.Length; )
        {
            int hit = -1;
            for (int p = 0; p < k; p++)
                if (MatchAt(source, srcLower, i, froms[p], fromsLower[p], (modes[p] & 4) != 0)
                    && (target[p] == -1 ? (modes[p] & 3) == 0 : target[p] == i)) // ALL, or the FIRST/LAST target
                { hit = p; break; }
            if (hit >= 0) { sb.Append(tos[hit]); i += froms[hit].Length; }        // rule 3: resume past the source match
            else { sb.Append(source[i]); i++; }
            // An argument-3 longer than its argument-2 grows the value, so the §2023:15.4 maximum is asked as it grows
            // (both lengths are within the carrier, so one append cannot overflow the builder first).
            if (ReturnedValueOverMaximum("SUBSTITUTE", sb.Length) is { } over) return over;
        }
        return sb.ToString();
    }

    /// <summary>SUBSTITUTE with a table(ALL) argument (ISO §2023:15.3 over §2023:15.87.2's
    /// `argument-1 { argument-2 argument-3 } …`): which argument an element is, is a run-time fact. Each
    /// <paramref name="parts"/> entry is a written operand (a singleton) or an enumerated table(ALL); the first element
    /// of all is argument-1, wherever the table(ALL) stands, and the rest are
    /// paired in order (the first of two is an argument-2, the next its argument-3) and each pair's mode is
    /// the flag on the part whose FIRST element opens the pair (<paramref name="partFlags"/>, the keywords that preceded
    /// it in the source; the keywords precede argument-2). The §2023:15.87.2 shapes the binder cannot decide statically are
    /// decided here and set EC-ARGUMENT-FUNCTION with a zero-length result: an odd element count (an argument-2 without
    /// its argument-3), a keyword flag on an argument-3 element, or FIRST together with LAST. A list of argument-1 alone
    /// is the empty argument list of <see cref="IntrinsicArguments.RequireArguments"/>. The substitution itself is
    /// the one <see cref="Substitute"/> kernel.</summary>
    /// <param name="parts">The arguments in the order written, each a written operand or the elements of a
    /// table(ALL).</param>
    /// <param name="partFlags">The keywords written before each part, as a sum: 1 for FIRST, 2 for LAST, 4 for
    /// ANYCASE.</param>
    /// <param name="classification">The locale in effect for character classification, or null when there is none.</param>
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
            // pairing that determines the returned length, and the pairing is exactly what is rejected. (r1
            // states zero length outright, but only for a zero-length argument-1 / argument-2; these three rest
            // on the row.)
            return RunUnit.Current.Exceptions.Arguments.ArgumentErrorZeroLength(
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
                        return RunUnit.Current.Exceptions.Arguments.ArgumentErrorZeroLength(   // row DOC-A.1-90 zero-length class, as above
                            "SUBSTITUTE: FIRST and LAST are specified for one argument-2 / argument-3 pair (ISO §2023:15.87.2)");
                    froms[at / 2] = parts[p][e];
                    modes[at / 2] = flag;
                }
                else
                {
                    if (flag != 0)
                        return RunUnit.Current.Exceptions.Arguments.ArgumentErrorZeroLength(   // row DOC-A.1-90 zero-length class, as above
                            "SUBSTITUTE: an ANYCASE / FIRST / LAST keyword precedes an argument-3 element — the keywords precede argument-2 (ISO §2023:15.87.2)");
                    tos[at / 2] = parts[p][e];
                }
            }
        return Substitute(source, froms, tos, modes, classification);
    }

    /// <summary>FIND-STRING (§2023:15.37.4): the 1-based character position of argument-2 (<paramref name="needle"/>)
    /// within argument-1 (<paramref name="hay"/>). With <paramref name="last"/> the last occurrence is sought
    /// (rule 1); <paramref name="skip"/> is argument-3: the number of matches to ignore before determining the
    /// position returned (rule 2, counted from the first occurrence, or from the last when <paramref name="last"/>);
    /// <paramref name="anycase"/> folds case per LOWER-CASE without a LOCALE argument (rule 4) - under the module's
    /// <paramref name="classification"/> when it has one (§2023:15.57.4 RV3). A zero-length argument-1 or
    /// argument-2 (rule 5), or no remaining match (rule 3), returns 0. An occurrence is any character position at
    /// which argument-2 matches a substring of argument-1 (§2023:15.37.4 RV1, a plain substring match, overlapping
    /// occurrences included; §2023:15.37 defines no consumption/advance and never references INSPECT's scanning).</summary>
    /// <param name="hay">Argument-1, the characters to search.</param>
    /// <param name="needle">Argument-2, the characters to find.</param>
    /// <param name="last">Whether the LAST phrase is written.</param>
    /// <param name="skip">Argument-3: the number of matches to pass over; 0 when it is not written.</param>
    /// <param name="anycase">Whether the ANYCASE phrase is written.</param>
    /// <param name="classification">The locale in effect for character classification, or null when there is none.</param>
    /// <remarks><paramref name="skip"/> is <c>Int128</c> because argument-3 is total.
    /// §2023:15.37.3 AR3 is the whole argument rule, "argument-3 shall be an integer data item or integer literal",
    /// and places no constraint on the value, while §2023:15.37.4 RV2/r3 answer for every integer: ignore that many
    /// matches, and return 0 when none is left. So argument-3 must not cross <c>NumericArguments.IntegerArg</c>,
    /// the §2023:15.3 landing for the partial integer functions: that landing answers an argument past
    /// <c>long</c> with the checking-off default 0, i.e. "ignore no matches", and would return the first match
    /// where rule 3 requires zero; under <c>&gt;&gt;TURN EC-ARGUMENT-FUNCTION CHECKING ON</c> it would terminate the
    /// run unit on conforming source.</remarks>
    [GeneratedCodeCallable]
    public static long FindString(string hay, string needle, bool last, Int128 skip, bool anycase,
                                  LocaleFacts? classification = null) => FindStringText(hay, needle, last, skip, anycase, classification);

    /// <summary><see cref="FindString"/> in an argument examined where it stands: the search ends at the occurrence it returns.</summary>
    /// <param name="hay">Argument-1, the characters to search.</param>
    /// <param name="needle">Argument-2, the characters to find.</param>
    /// <param name="last">Whether the LAST phrase is written.</param>
    /// <param name="skip">Argument-3: the number of matches to pass over; 0 when it is not written.</param>
    /// <param name="anycase">Whether the ANYCASE phrase is written.</param>
    /// <param name="classification">The locale in effect for character classification, or null when there is none.</param>
    [GeneratedCodeCallable]
    public static long FindStringText(ExaminedText hay, string needle, bool last, Int128 skip, bool anycase,
                                      LocaleFacts? classification = null)
    {
        if (hay.Length == 0 || needle.Length == 0) return 0;                     // §2023:15.37.4 RV5
        // rule 4 - the LOWER-CASE-without-LOCALE fold, one for every ANYCASE matcher: the module's
        // CHARACTER CLASSIFICATION when it has one (§2023:15.57.4 RV3), else the implementor's correspondence (r4).
        ExaminedText searched = anycase ? CobolLocale.FoldLower(hay.ToString(), classification) : hay;
        return Occurrence(searched, anycase ? CobolLocale.FoldLower(needle, classification) : needle, last, skip < 0 ? 0 : skip) + 1;   // 1-based, and 0 for no match (rule 3)
    }

    /// <summary>An occurrence of one string in another, for FIND-STRING and for the FIRST and LAST of SUBSTITUTE: the 0-based
    /// position at which <paramref name="sought"/> matches a substring of <paramref name="text"/>, the leftmost one or with <paramref name="last"/> the rightmost, after
    /// <paramref name="skip"/> others, an occurrence that overlaps another included; −1 when there is none. Under ANYCASE both strings are the folded ones.</summary>
    /// <remarks><paramref name="skip"/> is counted down in the widest domain argument-3 can arrive on: narrowed to an <c>int</c>, a value whose low 32 bits are small would return a match where
    /// rule 2 leaves none.</remarks>
    private static int Occurrence(ExaminedText text, string sought, bool last, Int128 skip)
    {
        var characters = new TextCursor(text);
        for (int from = 0, end = characters.Length; ; skip--)
        {
            int at = last ? characters.LastIndexOf(sought, from, end) : characters.IndexOf(sought, from, end);
            if (at < 0 || skip == 0) return at;
            if (last) end = at + sought.Length - 1; else from = at + 1;
        }
    }

    /// <summary>TRIM whose LEADING or TRAILING keyword follows a table(ALL) in argument-1's place (§2023:15.96.2's
    /// `argument-1 [LEADING|TRAILING] [ argument-2 ] …` over §2023:15.3): one element in the range is argument-1 and the
    /// keyword stands where the format prints it. A second element is an argument-2 before the keyword, a list the format
    /// does not have: EC-ARGUMENT-FUNCTION, and unchecked the zero-length value (row DOC-A.1-90: the returned length comes
    /// from the rejected list), as <see cref="SubstituteFlat"/> answers a keyword at the wrong element.</summary>
    /// <param name="lead">The elements that stand before the keyword.</param>
    /// <param name="mode">Which end is trimmed: 1 for LEADING, 2 for TRAILING, 0 for both.</param>
    /// <param name="chars">The characters to remove, each argument-2 a string of one character; empty for the space.</param>
    [GeneratedCodeCallable]
    public static string TrimEnumerated(string[] lead, long mode, params ReadOnlySpan<string> chars) =>
        lead.Length == 1 ? Trim(lead[0], mode, chars)
            : RunUnit.Current.Exceptions.Arguments.ArgumentErrorZeroLength(
                "TRIM: the LEADING / TRAILING keyword follows an argument-2 — the table(ALL) before it has " + lead.Length
                + " elements in its range, and the keyword follows argument-1 (ISO §2023:15.96.2 over §2023:15.3)");

    /// <summary>TRIM (§2023:15.96.4): the argument with LEADING (<paramref name="mode"/> 1), TRAILING (2), or both
    /// (0) characters that match the delete set removed. The delete set is each argument-2's single character
    /// (§2023:15.96.3 AR2); with no argument-2 it is a space (rule 3.a). An argument consisting only of delete-set
    /// characters (or of zero length) returns a zero-length string (rule 4).</summary>
    /// <param name="s">Argument-1.</param>
    /// <param name="mode">Which end is trimmed: 1 for LEADING, 2 for TRAILING, 0 for both.</param>
    /// <param name="chars">The characters to remove, each argument-2 a string of one character; empty for the space.</param>
    [GeneratedCodeCallable]
    public static string Trim(string s, long mode, params ReadOnlySpan<string> chars)
    {
        // Sequential folds, never a set union (§2023:15.96.4 RV5, "each argument-2 is processed completely in the
        // order that they are specified"; its NOTE: TRIM(a b c) ≡ TRIM(TRIM(a b) c), and TRIM("aabbcc" "c" "b")
        // is "aa"). A one-pass s.Trim(set) would remove interleavings the nesting cannot reach:
        // TRIM("bcab" "c" "b") is "ca" per the rule, since the inner fold strips nothing ('c' guards neither edge),
        // where the union gives "a". The NOTE's own example agrees under both readings, so it cannot test this.
        // r3's antecedent is syntactic, "When no argument-2 is specified" (§2023:15.96.3 AR3), and an empty
        // `chars` array is exactly that syntactic fact, which is why it may be decided here: TextFunctionRenderer.Trim
        // emits no `chars` at all for the one-argument form, and the table(ALL) lane cannot deliver an
        // empty list (IntrinsicArguments.AllArgs raises EC-ARGUMENT-FUNCTION on an enumeration over no occurrences).
        // Nothing else reaches this branch. r3 a) and b) are one fold because the typed-native model stores a
        // national item as UTF-16 code units, one per national character position, so the national space IS
        // U+0020 and a separate constant would be a second mechanism (AR-15.96.3-3).
        // (r3 is not decided on an `any` flag computed after every zero-length argument-2
        // is filtered out: that would re-apply r3's default where its antecedent is false, and
        // `FUNCTION TRIM(X DYN-ITEM)` over an empty ANY LENGTH / DYNAMIC LENGTH argument-2 would silently trim
        // spaces, a value the source never asked for.)
        if (chars.Length == 0) return TrimOne(s, mode, ' ');
        string r = s;
        foreach (string c in chars)
        {
            // §2023:15.96.3 AR2: argument-2 "shall be a single character". IntrinsicArgumentRules' ExactWidth(1)
            // predicate decides every argument-2 whose width is static and fails OPEN on the rest (an ANY
            // LENGTH or DYNAMIC LENGTH item, a computed-length ref-mod, a table(ALL) element), so the VALUE
            // screen is owed here: a specified argument-2 that is not one character position is an incorrect
            // argument value, §2023:15.3 AR14, "If the evaluation of an argument results in an incorrect value
            // for that argument … the EC-ARGUMENT-FUNCTION exception condition is set to exist". The
            // substituted result is the zero-length value (docs/conformance DOC-A.1-90's first class:
            // TRIM's returned LENGTH is derived from the rejected argument, since argument-2 alone decides
            // which character positions are removed, so no length survives the rejection).
            if (IntrinsicArguments.LengthViolation("TRIM", 2, c, 1, 1, null, "§2023:15.96.3 AR2") is { } bad)
                return RunUnit.Current.Exceptions.Arguments.ArgumentErrorZeroLength(bad);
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

    // ── FUNCTION STANDARD-COMPARE (§2023:15.85): the cultural-ordering comparison ────────────────────────────────

    /// <summary>
    /// STANDARD-COMPARE (ISO §2023:15.85.4): compare <paramref name="a"/> and <paramref name="b"/> "in accordance with
    /// the ordering table and ordering level being used" (r5) and return <c>"&lt;"</c>, <c>"="</c> or <c>"&gt;"</c>
    /// (r6), one character long (r7).
    /// </summary>
    /// <param name="a">Argument-1; null counts as an empty value.</param>
    /// <param name="b">Argument-2; null counts as an empty value.</param>
    /// <param name="orderingTable">The ordering table's name: the decoded literal-9 of the ORDER TABLE clause the call's
    /// ordering-name-1 resolves to, or, where the call names none, the default table of the edition the program is compiled at
    /// (§2023:15.85.3 AR5; <see cref="DefaultOrderingTable"/>).</param>
    /// <param name="level">Argument-4, the ordering level; <see langword="null"/> means it was not specified, which
    /// §2023:15.85.4 RV1 resolves to "the highest level defined in the ordering table", four here (the ISO/IEC 14651-style
    /// four-level ordering: primary, secondary, tertiary, and the shifted variable weights). A specified value of
    /// zero or less violates §2023:15.85.3 AR6 (EC-ARGUMENT-FUNCTION); one past the table's highest is §2023:15.85.4 RV2's
    /// EC-ORDER-NOT-SUPPORTED.</param>
    /// <remarks>
    /// <para><b>r2, the unavailable table or level.</b> "If the cultural ordering table is not available on the
    /// processor, or the specified ordering level is not available, or the level number specified by argument-4
    /// is not defined in the ordering table, the EC-ORDER-NOT-SUPPORTED exception condition is set to exist."
    /// Both legs route through the one raise site (<see cref="CheckedCondition.OrderNotSupported"/>): fatal when
    /// checking is enabled, and otherwise the §2023:14.6.13.1.3 #8 implementor choice, this implementation continues
    /// and answers <c>"="</c>, a defined deterministic value rather than an undefined one.</para>
    /// <para><b>r3, the national conversion.</b> "If the arguments are of different classes, and one is
    /// national, the other argument is converted to class national for purposes of comparison." On the D-N1
    /// substrate an alphanumeric position and a national position are both one UTF-16 code unit and the two
    /// repertoires are the same 65,536 code units, so that conversion is the identity and both operands arrive
    /// here as <see cref="string"/> already in it. Nothing to do, recorded so its absence is not mistaken for
    /// an omission.</para>
    /// <para><b>r4, the operands.</b> "For purposes of comparison, trailing spaces are truncated from the
    /// operands except that an operand consisting of all spaces is truncated to a single space", the same rule
    /// §2023:8.8.4.2.11 states for locale-based comparison, so it is the same one implementation
    /// (<c>LocaleCollation.TrimForLocale</c>), never a second copy. Note it is not a plain trim: <c>"    "</c>
    /// becomes <c>" "</c>, not <c>""</c>.</para>
    /// <para><b>The alternate handling is shifted</b>, at every level: that is the ISO/IEC 14651 default the
    /// default ordering table names, variable elements (space, punctuation, symbols other than currency signs) ignored through level 3
    /// and weighted at level 4, so <c>"a-b"</c> and <c>"ab"</c> compare equal at levels 1-3 and differ at 4.</para>
    /// </remarks>
    [GeneratedCodeCallable]
    public static string StandardCompare(string? a, string? b, string orderingTable, long? level)
    {
        // §2023:15.85.3 AR6 is an argument rule, decided on the VALUE of a specified argument-4: a data
        // item holding 0 or a negative integer violates "shall be a positive nonzero integer" and sets
        // EC-ARGUMENT-FUNCTION - it is neither "unspecified" (which compares at level 4) nor a
        // level the table does not define (r2's EC-ORDER-NOT-SUPPORTED). The
        // result is DOC-A.1-90's fixed one-character class: one space.
        if (level is <= 0)
            return RunUnit.Current.Exceptions.Arguments.ArgumentErrorSpaces(
                $"FUNCTION STANDARD-COMPARE argument-4 {level} shall be a positive nonzero integer (§2023:15.85.3 AR6)", 1);
        // r1: an unspecified argument-4 is the highest level the ordering table defines. The derived table's
        // levels are UCA's four, so that is 4: Quaternary under Shifted.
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
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.OrderNotSupported, "FUNCTION STANDARD-COMPARE: " + detail);
            return "=";   // checking off: the §2023:14.6.13.1.3 #8 implementor choice, documented in docs/conformance
        }
    }
}
