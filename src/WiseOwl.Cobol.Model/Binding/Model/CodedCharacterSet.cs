// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using CodeSetConversion = WiseOwl.Cobol.Runtime.IO.CodeSetConversion;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// The coded character set an alphabet-name references (ISO §2023:12.3.7.4 GR7 + Table 6, the model
/// the four coded-set reference sites share: the class condition's alphabet-name-1, §2023:8.8.4.4.4 GR3 a; SYMBOLIC
/// CHARACTERS … IN, GR11 b/c; CLASS … IN, GR12 a; CODE-SET, §2023:13.18.13). A set associates each of its characters
/// with an ordinal position (GR6), and for a literal-phrase alphabet the ordinals are the collating positions + 1
/// (GR7 k4's implementor determination, the unspecified characters follow the highest specified position in
/// native relative order, exactly as the collating sequence places them; documented in docs/conformance).
/// <b>Determinations:</b> the native alphanumeric set is the UTF-16 repertoire in code-unit order (ordinal n =
/// code unit n−1, the same correspondence FUNCTION CHAR / ORD use, §2023:15.15.4 RV1 / §2023:15.70.4 RV1); STANDARD-1 /
/// STANDARD-2 are ISO/IEC 646 IRV, 128 characters, the identity correspondence on U+0000-U+007F (GR7 c);
/// NATIVE / UTF-16 national sets are the UTF-16 code units (GR7 d2/h); UCS-4 / UTF-8 are the ISO/IEC 10646
/// scalar values (GR7 f/g, an unpaired surrogate is not a character of these sets).
/// </summary>
/// <param name="Phrase">The ALPHABET clause's defining phrase (<see cref="AlphabetDef.Phrase"/>), <c>UTF-8</c> for
/// example.</param>
/// <param name="National">True for a national set, false for an alphanumeric one.</param>
/// <param name="Table">The collating table of a literal-phrase alphabet or a code-name, null where the set's order is the
/// native one.</param>
/// <param name="CodeName">The <c>ImplementorCodeNames</c> row when this set is the one an implementor code-name
/// references (§2023:12.3.7.4 GR7 i/j), else null, it supplies the two obligations a keyword set answers from the
/// standard instead: how many characters the set has and how they correspond to the native ones.</param>
public sealed record CodedCharacterSet(string Phrase, bool National, CollatingTable? Table,
    ImplementorCodeName? CodeName = null)
{
    /// <summary>The number of ordinal positions in the set (the §2023:12.3.7.3 SR16 e/f and SR17 b2 range bound):
    /// a code-name's own count (§2023:12.3.7.4 GR7 i/j, "<i>the implementor shall specify the ordinal number of each
    /// character</i>"); 128 for STANDARD-1/2; 65 536 for the native / UTF-16 / literal-phrase sets (a literal
    /// phrase's set contains every native character, GR7 k4); 0x110000 scalar values for UCS-4 / UTF-8.</summary>
    public int OrdinalCount => CodeName?.OrdinalCount ?? Phrase switch
    {
        "STANDARD-1" or "STANDARD-2" => 128,
        "UCS-4" or "UTF-8" => 0x110000 - 0x800,   // the scalar values (surrogate code points are not characters)
        _ => 65536,
    };

    /// <summary>The one answer to "what does §2023:13.18.13.4 GR6 have to DO to a record described with this coded
    /// character set on the storage medium?": asked by the CODE-SET binder and by nothing else, so the A.3
    /// item 27 refusal is a property of the set rather than a list of phrase names in the file-description
    /// binder: spelling it as <c>Table is not null</c> would refuse every code-name set that gains a table.</summary>
    public CodeSetMedium Medium => MediumNotProvided ? CodeSetMedium.NotProvided
        : NationalMedium is not null ? CodeSetMedium.National
        : MediumCorrespondence is null ? CodeSetMedium.Identity : CodeSetMedium.Translated;

    /// <summary>The documented A.3 item 27 non-support: a literal-phrase alphabet's remapped ordinals (GR7 k4). A code-name's
    /// set is never one: its row carries its own correspondence (GR7 i).</summary>
    private bool MediumNotProvided => CodeName is null && Table is not null;

    /// <summary>The coded characters of a national set that is not the native UTF-16 (GR7 f and g), or null.</summary>
    public WiseOwl.Cobol.Runtime.IO.NationalMediumCode? NationalMedium => Phrase switch
    {
        "UCS-4" => WiseOwl.Cobol.Runtime.IO.NationalMediumCode.Ucs4,
        "UTF-8" => WiseOwl.Cobol.Runtime.IO.NationalMediumCode.Utf8,
        _ => null,
    };

    /// <summary>§2023:13.18.13.4 GR6's correspondence, as the native character each medium code unit represents,
    /// non-null exactly when <see cref="Medium"/> is <see cref="CodeSetMedium.Translated"/>: a code-name's own
    /// translated correspondence (EBCDIC, GR7 i), or the identity over the set's characters when the set is the
    /// identity but smaller than the one-byte record channel, STANDARD-1 / STANDARD-2 (GR7 c, ISO/IEC 646 IRV,
    /// this native set's first 128 positions, <c>docs/conformance</c> DOC-A.1-188) and the <c>ASCII</c> code-name (the same
    /// set). Those carry the identity table rather than nothing because GR6 b replaces a native character
    /// only "<i>with its associated coded character as defined in the alphabet being used</i>", so a record
    /// character above U+007F has none and must be refused by the output statement, which the runtime can do
    /// only if it knows where the set ends (with no table, <c>é</c> would be written as X'E9' with
    /// status '00'). The whole-channel identity sets, NATIVE (GR7 d) and UTF-16 (GR7 h, the native code units),
    /// need no conversion: the file character set's own screen covers them (<c>FileCharacterSet</c>).</summary>
    public char[]? MediumCorrespondence => MediumNotProvided ? null
        : CodeName?.MediumCorrespondence
          ?? (OrdinalCount < CodeSetConversion.ChannelUnits
              ? Enumerable.Range(0, OrdinalCount).Select(unit => (char)unit).ToArray()
              : null);

    /// <summary>The character an ordinal names where the reference needs one character, SYMBOLIC CHARACTERS
    /// (GR11 b/c: the figurative constant is a single character, so for an ALSO group "<i>only literal-1 is used to
    /// represent the character in the native character set</i>", GR7 k6's last sentence). As a native string (a
    /// UCS-4/UTF-8 supplementary character is its UTF-16 surrogate pair, one character, two code units). Null when
    /// the ordinal is outside the set (the caller's range diagnostic). A reference that names a set of characters
    /// (a CLASS numeric literal, GR12 a) asks <see cref="CharactersAt"/> instead, never this, which would apply
    /// GR7 k6's SYMBOLIC-CHARACTERS-only exception to every reference.</summary>
    public string? CharAt(int ordinal)
    {
        if (ordinal < 1 || ordinal > OrdinalCount) return null;
        // One literal-phrase arm for both classes. The sparse walk below is the general §2023:12.3.7.4 GR7 k3
        // inverse and depends on no fixed block width.
        if (Table is { } t)
        {
            if (ordinal <= t.NextFree) return ((char)t.RepByPos[ordinal - 1]).ToString();
            // position p ≥ NextFree belongs to the unspecified character c with c − |specified < c| = p − NextFree
            int want = ordinal - 1 - t.NextFree;
            int specifiedBelow = 0;
            for (int c = 0; c < CollatingTable.Repertoire; c++)
            {
                if (specifiedBelow < t.Codes.Length && t.Codes[specifiedBelow] == c) { specifiedBelow++; continue; }
                if (c - specifiedBelow == want) return ((char)c).ToString();
                if (c - specifiedBelow > want) break;
            }
            return null;
        }
        if (Phrase is "UCS-4" or "UTF-8")
        {
            int scalar = ordinal - 1;
            if (scalar >= 0xD800) scalar += 0x800;                                 // skip the surrogate block: not scalar values
            return char.ConvertFromUtf32(scalar);
        }
        return ((char)(ordinal - 1)).ToString();                                   // the native / STANDARD / UTF-16 identity
    }

    /// <summary>Every character an ordinal names, for a reference that names a set of characters, a CLASS numeric
    /// literal under IN (GR12 a: "<i>the ordinal number of a character within … the character set referenced by
    /// alphabet-name-4</i>"; the class "<i>consists of</i>" the characters the literals specify). GR7 k6 gives an
    /// ALSO group one ordinal position in the coded character set ("<i>the characters of the native character set
    /// specified by the value of literal-1 and literal-3 are assigned to the same ordinal position … in the character
    /// code set</i>") and restricts a reference to literal-1 alone only for SYMBOLIC CHARACTERS, so every other
    /// reference sees all of them: the ordinal of <c>"B" ALSO "A" ALSO "Z"</c> names B, A and Z. Literal-1 (the
    /// group's first character, <see cref="CharAt"/>) comes first, the rest follow in code order; a position nobody
    /// shares answers its one character. Null when the ordinal is outside the set. This is the reading the singular
    /// "a character" of GR12 a leaves open: the other reading makes GR7 k6's exception sentence redundant.</summary>
    public IReadOnlyList<string>? CharactersAt(int ordinal)
    {
        if (CharAt(ordinal) is not { } first) return null;
        if (Table is not { } t || ordinal > t.NextFree) return [first];
        int position = ordinal - 1;
        var members = new List<string> { first };
        for (int i = 0; i < t.Codes.Length; i++)
            if (t.Positions[i] == position && t.Codes[i] != t.RepByPos[position])
                members.Add(((char)t.Codes[i]).ToString());
        return members;
    }
}
