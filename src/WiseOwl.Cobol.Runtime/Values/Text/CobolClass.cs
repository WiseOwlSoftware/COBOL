// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Globalization;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Runtime.Values.Text;

/// <summary>
/// Class-condition predicates over a value's character image (ISO §2023:8.8.4.4). ALPHABETIC is the closed Latin set
/// {A-Z, a-z, space}, not <c>char.IsLetter</c>; NUMERIC over an alphanumeric operand is the
/// digits 0-9 only (no operational sign, §2023:8.8.4.4.4 GR3n.2).
/// </summary>
[GeneratedCodeCallable]
public static class CobolClass
{
    /// <summary>
    /// The NUMERIC class test of a non-numeric-category operand (ISO §2023:8.8.4.4.4 GR3 n)2, "If the category of the
    /// data item referenced by identifier-1 is not numeric, the condition is true if the content of the data item
    /// referenced by identifier-1 consists entirely of the characters 0, 1, 2, 3, …, 9"): true iff the value
    /// consists entirely of those digits. An operational sign is not a valid character here: n)2 admits none. So
    /// <c>"+1234"</c> and <c>"12A"</c> are both non-numeric; an empty value is non-numeric (GR1, every class
    /// condition on a zero-length item is false).
    /// <para>A numeric-category operand takes n)1 instead, which is keyed on the item's USAGE and lives in
    /// <see cref="NumericImage.IsNumericImage"/>; for the common native-carrier leaf the compiler folds it to the
    /// constant <c>true</c>, since such a leaf can only hold digits. This method is reached for a numeric-category
    /// item only as n)1.a's zoned delegate.</para>
    /// </summary>
    /// <param name="s">The characters of the operand; null counts as empty.</param>
    [GeneratedCodeCallable]
    public static bool IsNumeric(string? s)
    {
        if (string.IsNullOrEmpty(s)) return false;
        foreach (char c in s)
            if (c is < '0' or > '9') return false;
        return true;
    }

    /// <summary>The boolean class test (ISO §2023:8.8.4.4.4 GR3e): "the condition is true if the content of the data
    /// item referenced by identifier-1 consists entirely of the boolean values '0' and '1'". A zero-length operand
    /// is false, like every other class condition (§2023:8.8.4.4.4 GR1).
    /// <para>The zero-length answer is why <see cref="HasNonBooleanPosition"/> exists beside this. §2023:14.6.13.2
    /// rule 1 asks a nearly identical question of a boolean sending operand, but the two differ exactly at zero
    /// length, where the class condition is false while rule 1 has no content to call invalid (the clause's closing
    /// paragraph: "If the content of a sending operand is not referenced by a given execution of a statement, any
    /// incompatible data in that operand is not detected"), and a zero-length boolean operand is ordinary
    /// (§2023:8.5.4; §2023:8.8.2 NOTE 2 combines two of them into a zero-length result). So the scan is written once and the
    /// two callers put their own zero-length answer on it, rather than one of them inheriting the other's.</para></summary>
    /// <param name="s">The characters of the operand; null counts as empty.</param>
    [GeneratedCodeCallable]
    public static bool IsBoolean(string? s) => !string.IsNullOrEmpty(s) && !HasNonBooleanPosition(s);

    /// <summary>Does the value carry a position that is neither <c>'0'</c> nor <c>'1'</c>? The scan behind
    /// <see cref="IsBoolean"/> and behind <see cref="CobolBool.Sending"/>'s §2023:14.6.13.2 GR1 test, see the
    /// zero-length note there. A null value has no positions.</summary>
    /// <param name="s">The characters of the operand; null counts as empty.</param>
    public static bool HasNonBooleanPosition(string? s)
    {
        if (s is null) return false;
        foreach (char c in s)
            if (c is not ('0' or '1')) return true;
        return false;
    }

    /// <summary>ALPHABETIC under a CHARACTER CLASSIFICATION locale (ISO §2023:8.8.4.4.4 GR3 b1, "consists only of characters
    /// identified as alphabetic in locale category LC_CTYPE"): a Unicode letter, or a
    /// character of the locale's <c>upper</c> or <c>lower</c> class (<see cref="IsOfCase"/>), the POSIX <c>alpha</c>
    /// class, which holds both. As the rule reads, the locale case names letters only: space is not
    /// <c>alpha</c> (b2, the coded-character-set case, lists space explicitly; b1 does not), documented in
    /// docs/conformance/4 item 5. <paramref name="facts"/> null (no classification, or the coded character set's) is the
    /// closed Latin set of <see cref="IsAlphabetic(string?)"/>.</summary>
    /// <param name="s">The characters of the operand; null counts as empty.</param>
    /// <param name="facts">The locale in effect for character classification, or null when there is none.</param>
    [GeneratedCodeCallable]
    public static bool IsAlphabetic(string? s, Globalization.LocaleFacts? facts)
    {
        facts = facts?.Require(LocaleCategory.Ctype, "class condition ALPHABETIC under the CHARACTER CLASSIFICATION", "ISO §2023:8.8.4.4.4 GR3 b1 / §2023:12.3.6.4 GR7b");
        if (facts is null || !facts.HasCultureData) return IsAlphabetic(s);
        if (string.IsNullOrEmpty(s)) return false;
        foreach (var r in s.EnumerateRunes())
            if (!System.Text.Rune.IsLetter(r) && !IsOfCase(r, facts, upper: true) && !IsOfCase(r, facts, upper: false)) return false;
        return true;
    }

    /// <summary>ALPHABETIC-UPPER under a classification locale (§2023:8.8.4.4.4 GR3 d1, "uppercase alphabetic in LC_CTYPE",
    /// the POSIX <c>upper</c> class): every character <see cref="IsOfCase"/> finds uppercase; null facts → the Latin set.</summary>
    /// <param name="s">The characters of the operand; null counts as empty.</param>
    /// <param name="facts">The locale in effect for character classification, or null when there is none.</param>
    [GeneratedCodeCallable]
    public static bool IsAlphabeticUpper(string? s, Globalization.LocaleFacts? facts)
    {
        facts = facts?.Require(LocaleCategory.Ctype, "class condition ALPHABETIC-UPPER under the CHARACTER CLASSIFICATION", "ISO §2023:8.8.4.4.4 GR3 d1 / §2023:12.3.6.4 GR7b");
        return facts is null || !facts.HasCultureData ? IsAlphabeticUpper(s) : AreLettersOfCase(s, facts, upper: true);
    }

    /// <summary>ALPHABETIC-LOWER under a classification locale (§2023:8.8.4.4.4 GR3 c1, the POSIX <c>lower</c> class): every
    /// character <see cref="IsOfCase"/> finds lowercase; null facts → the Latin set.</summary>
    /// <param name="s">The characters of the operand; null counts as empty.</param>
    /// <param name="facts">The locale in effect for character classification, or null when there is none.</param>
    [GeneratedCodeCallable]
    public static bool IsAlphabeticLower(string? s, Globalization.LocaleFacts? facts)
    {
        facts = facts?.Require(LocaleCategory.Ctype, "class condition ALPHABETIC-LOWER under the CHARACTER CLASSIFICATION", "ISO §2023:8.8.4.4.4 GR3 c1 / §2023:12.3.6.4 GR7b");
        return facts is null || !facts.HasCultureData ? IsAlphabeticLower(s) : AreLettersOfCase(s, facts, upper: false);
    }

    /// <summary>The one membership rule of ALPHABETIC-UPPER and ALPHABETIC-LOWER under a classification locale (§2023:8.8.4.4.4
    /// GR3 d1 and c1, the POSIX <c>upper</c> and <c>lower</c> classes): <paramref name="s"/> is non-empty and every
    /// character is of the asked case.</summary>
    private static bool AreLettersOfCase(string? s, Globalization.LocaleFacts facts, bool upper)
    {
        if (string.IsNullOrEmpty(s)) return false;
        foreach (var r in s.EnumerateRunes())
            if (!IsOfCase(r, facts, upper)) return false;
        return true;
    }

    /// <summary>Whether the locale's LC_CTYPE holds <paramref name="r"/> as uppercase (<paramref name="upper"/>) or as
    /// lowercase: a Unicode uppercase (lowercase) letter, or a character LOWER-CASE (UPPER-CASE) changes under the locale.
    /// The functions replace only "uppercase letters" (§2023:15.57.4 RV1; "lowercase letters", §2023:15.97.4 RV1), by the
    /// correspondence of the same LC_CTYPE the class conditions read (§2023:12.3.6.4 GR7), so what they change is of that
    /// case: the dotted and dotless I under <c>tr</c>, the Roman numerals U+2160 to U+217F, the circled letters U+24B6 to
    /// U+24E9, which Unicode has as Uppercase or Lowercase though they are no letters.</summary>
    private static bool IsOfCase(System.Text.Rune r, Globalization.LocaleFacts facts, bool upper)
    {
        if (upper ? System.Text.Rune.IsUpper(r) : System.Text.Rune.IsLower(r)) return true;
        if (!r.IsBmp) return false;
        char c = (char)r.Value;
        return (upper ? facts.TextInfo.ToLower(c) : facts.TextInfo.ToUpper(c)) != c;
    }

    /// <summary>The runtime membership test of a class condition whose class is an alphabet-name (ISO §2023:8.8.4.4.4
    /// GR3 a, "consists entirely of characters in the coded character set identified by alphabet-name-1"). The compile-time binder maps the alphabet's phrase to the set's membership rule (§2023:12.3.7.4 GR7
    /// Table 6 + the CodedCharacterSet determinations).</summary>
    [GeneratedCodeCallable]
    public enum CodedSetKind
    {
        /// <summary>NATIVE, UTF-16, or a literal-phrase alphabet: the set contains every native character (GR7 k4
        /// places the whole native set in a literal alphabet's code set), so the condition is true for any content,
        /// deliberate, not vacuous (the set is total even where the sequence is remapped).</summary>
        AllNative,
        /// <summary>STANDARD-1 / STANDARD-2: the 128 ISO/IEC 646 IRV characters (GR7 c: the identity correspondence
        /// on U+0000-U+007F).</summary>
        Ascii,
        /// <summary>UCS-4 / UTF-8: the ISO/IEC 10646 scalar values (GR7 f/g): every character except an unpaired
        /// surrogate code unit, which is not a character of these sets.</summary>
        ScalarValues,
    }

    /// <summary>The GR3 a class condition: true iff <paramref name="s"/> consists entirely of characters of the
    /// coded character set (a zero-length operand is false, GR1, enforced like the other class tests).</summary>
    /// <param name="s">The characters of the operand; null counts as empty.</param>
    /// <param name="kind">The coded character set the characters have to belong to.</param>
    [GeneratedCodeCallable]
    public static bool IsInCodedSet(string? s, CodedSetKind kind)
    {
        if (string.IsNullOrEmpty(s)) return false;
        switch (kind)
        {
            case CodedSetKind.AllNative: return true;
            case CodedSetKind.Ascii:
                foreach (char c in s) if (c > 0x7F) return false;
                return true;
            default:   // ScalarValues: well-formed UTF-16 (no unpaired surrogate)
                for (int i = 0; i < s.Length; i++)
                {
                    if (char.IsHighSurrogate(s[i]))
                    {
                        if (i + 1 >= s.Length || !char.IsLowSurrogate(s[i + 1])) return false;
                        i++;
                    }
                    else if (char.IsLowSurrogate(s[i])) return false;
                }
                return true;
        }
    }

    /// <summary>True if every character is A-Z, a-z, or space (ISO §2023:8.8.4.4).</summary>
    /// <param name="s">The characters of the operand; null counts as empty.</param>
    [GeneratedCodeCallable]
    public static bool IsAlphabetic(string? s)
    {
        if (string.IsNullOrEmpty(s)) return false;   // a zero-length operand: the class condition is false (ISO §2023:8.8.4.4.4 GR1)
        foreach (char c in s)
            if (c is not (>= 'A' and <= 'Z' or >= 'a' and <= 'z' or ' ')) return false;
        return true;
    }

    /// <summary>True if every character is A-Z or space.</summary>
    /// <param name="s">The characters of the operand; null counts as empty.</param>
    [GeneratedCodeCallable]
    public static bool IsAlphabeticUpper(string? s)
    {
        if (string.IsNullOrEmpty(s)) return false;   // a zero-length operand: the class condition is false (ISO §2023:8.8.4.4.4 GR1)
        foreach (char c in s)
            if (c is not (>= 'A' and <= 'Z' or ' ')) return false;
        return true;
    }

    /// <summary>True if every character is a-z or space.</summary>
    /// <param name="s">The characters of the operand; null counts as empty.</param>
    [GeneratedCodeCallable]
    public static bool IsAlphabeticLower(string? s)
    {
        if (string.IsNullOrEmpty(s)) return false;   // a zero-length operand: the class condition is false (ISO §2023:8.8.4.4.4 GR1)
        foreach (char c in s)
            if (c is not (>= 'a' and <= 'z' or ' ')) return false;
        return true;
    }

    /// <summary>The NUMERIC class test of a signed zoned item's character image (ISO §2023:8.8.4.4.4 GR3n.1)a: "the
    /// presence or absence of an operational sign … is in agreement with the data description … and … the content,
    /// except for the operational sign, consists entirely of the characters 0, 1, 2, 3, …, 9"). <paramref name="signMode"/> 1 = overpunch (the
    /// sign zone shares the digit position); 2 = SEPARATE (a leading/trailing <c>+</c>/<c>-</c> character position,
    /// §2023:13.18.52.4 GR6 b, which carries no implementor latitude). Every other position must be a digit.
    /// <para>The over-punch set is <b>not written here</b>: n)1.a closes with "Valid operational
    /// signs are defined in 13.18.52, SIGN clause", §2023:13.18.52.4 GR5b makes that set the implementor's, and this compiler
    /// makes it a compile option, so the answer comes from <see cref="ZonedSign.IsSignCharacter"/> over the
    /// program's <paramref name="encoding"/>, the same tables <c>ZonedImage</c> encodes and decodes with. A
    /// literal range pattern would be a second copy of those tables and could only ever answer for one convention.</para></summary>
    /// <param name="s">The characters of the operand; null counts as empty.</param>
    /// <param name="signMode">Where the sign is: 1 in the zone of a digit, 2 in a character position of its own.</param>
    /// <param name="leading">Whether the sign stands at the first character and not at the last.</param>
    /// <param name="encoding">The compiled program's over-punch convention (Annex A.1 items 177/178). Consulted
    /// only when <paramref name="signMode"/> is 1: a SEPARATE sign has no latitude to consult.</param>
    public static bool IsNumericZoned(string? s, int signMode, bool leading, SignEncoding encoding)
    {
        if (string.IsNullOrEmpty(s)) return false;
        int signIdx = leading ? 0 : s.Length - 1;
        for (int i = 0; i < s.Length; i++)
        {
            char c = s[i];
            if (i == signIdx)
            {
                bool ok = signMode == 2 ? c is '+' or '-' : ZonedSign.IsSignCharacter(encoding, c);
                if (!ok) return false;
                continue;
            }
            if (c is < '0' or > '9') return false;
        }
        return true;
    }

    /// <summary>A user-defined class test (ISO §2023:8.8.4.4 with a SPECIAL-NAMES class-name, §2023:12.3.7): true iff the
    /// value consists entirely of the class's member characters (<paramref name="members"/>, the clause's
    /// literals/THRU ranges expanded at compile time). Spaces are members only if listed; a zero-length item is
    /// false (ISO §2023:8.8.4.4.4 GR1, every class condition on a zero-length operand is false; zero-length items are
    /// 2002+, reachable via a dynamic-length item, an ODO group with count 0, or ref-mod X(1:0)).</summary>
    /// <param name="s">The characters of the operand; null counts as empty.</param>
    /// <param name="members">Every character that belongs to the class.</param>
    [GeneratedCodeCallable]
    public static bool IsInClass(string? s, string members)
    {
        if (string.IsNullOrEmpty(s)) return false;   // a zero-length operand: the class condition is false (ISO §2023:8.8.4.4.4 GR1)
        foreach (char c in s)
            if (!members.Contains(c)) return false;
        return true;
    }
}
