// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Frozen;
using System.Text;
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// The one case fold of a COBOL word: ISO Annex C, the "Mapping of uppercase letters to lowercase letters in the
/// COBOL character repertoire". Every table keyed by a COBOL word, and every comparison of two
/// words, folds through here and through nothing else (<c>CobolNameFoldDriftTests</c>).
/// <para><b>The rule.</b> §2023:8.1.3.2 GR3: "Equivalence of uppercase and lowercase basic letters is achieved by
/// folding from uppercase to lowercase in accordance with the case mapping described in Annex C", and 4) b): "An
/// uppercase extended letter is treated as though it were folded to its corresponding lowercase extended letter, if
/// any, in accordance with the case mapping described in Annex C". A character Annex C.2 does not list folds to
/// nothing but itself, so a COBOL word is not compared by .NET's ordinal-ignore-case, which upper-cases by the host's
/// simple case mapping and disagrees with C.2 exactly on the extended letters: it makes final sigma (U+03C2) the same
/// letter as sigma and a lowercase Cherokee syllable the same as its capital (C.2 lists neither; Annex G.2 item 2
/// explains the Cherokee omission).</para>
/// <para><b>The determination.</b> 4) b) names the
/// corresponding lowercase extended letter, so the fold applies a pair only when both of its letters are basic or both
/// extended. The pairs Annex C.2 and Annex E.2 item 14 list that cross from an extended letter to a basic one,
/// (0130,0069) latin capital letter I WITH DOT above to <c>i</c>, (0131,0069) the dotless i to <c>i</c> (a pair of the
/// 2002 and 2014 tables) and (212A,006B) KELVIN SIGN to <c>k</c>, are <see cref="NotApplied"/>: <c>CUSTOMER-İD</c> and
/// <c>CUSTOMER-ID</c> are two names, as in GnuCOBOL 3.2 (the standard leaves the latitude, GnuCOBOL
/// follows it). The generator derives that set from the lists (<c>scripts/spec/gen_annex_bc.py</c>), and a reserved word,
/// system-name or implementor-name is written in basic letters only, so no spelling with an extended letter equals one
/// through this fold (<c>AnnexBCDriftTests</c>). The UPPER-CASE and LOWER-CASE intrinsic functions are a separate,
/// implementor-defined mapping (§2023:15.97.4 RV4) and are not this fold.</para>
/// <para><b>The edition.</b> The tables are the COBOL 2023 Annex C. COBOL 2014's differ by Annex E's two recorded
/// changes: E.2 item 14 deleted (0131,0069) and (03C2,03C3) at 2023, and E.3.3 item 6 added 597 mappings; every added
/// mapping pairs at least one character that 2014's Annex B does not hold (measured by <c>AnnexBCDriftTests</c>), so a word
/// that could tell the two tables apart is refused by the Annex B screen before any fold, and of the deleted pairs only
/// (03C2,03C3) is applied (the dotless-i pair is not applied at any edition). COBOL 2002 has its own Annex D, 600 pairs
/// (§2002:8.1.2.1 GR4c, <c>D2002Mappings</c>), which has no mapping for 130 pairs of 2023's that touch a character 2002's
/// Annex C permits (the Roman numerals U+2160.., the Ohm and Angstrom signs U+2126 and U+212B, Georgian U+10A0.. and others) and prints
/// (0256,0189) beside (0189,0256), so U+0189 and U+0256 are two letters there. <see cref="EditionSpelling"/> gives a word
/// lexed under an earlier edition the spelling that makes this one comparer answer for that edition, a
/// <see cref="Reserved"/> character where the edition does not fold a character 2023 folds.</para>
/// </summary>
public static partial class CobolNames
{
    /// <summary>The lookups, built from the generated lists on first use. A nested class, because the lists are static
    /// fields of the other part of this partial class, and C# orders static initializers only within one file.</summary>
    private static class Tables
    {
        internal static readonly FrozenDictionary<int, int> Fold2023 =
            C2Mappings.ToFrozenDictionary(p => p.First, p => p.Second);
        internal static readonly FrozenDictionary<int, int> FoldedOnlyBefore2023 =
            E2Item14Deleted.ToFrozenDictionary(p => p.First, p => p.Second);
        internal static readonly FrozenSet<int> AddedIn2023 = E33Item6Added.Select(p => p.First).ToFrozenSet();

        /// <summary>The editions whose Annex C/D case mapping is their own list, not the 2023 table reversed.</summary>
        internal static readonly FrozenDictionary<int, FrozenDictionary<int, int>> Own =
            new Dictionary<int, FrozenDictionary<int, int>>
            {
                [2002] = D2002Mappings.ToFrozenDictionary(p => p.First, p => p.Second),
            }.ToFrozenDictionary();

        /// <summary>The place of each BMP character the 2023 fold maps, among them in order: <see cref="Reserved"/>'s index.</summary>
        internal static readonly FrozenDictionary<int, int> FoldedBmpRank =
            C2Mappings.Select(p => p.First).Where(c => c <= 0xFFFF).Order().Select((c, i) => (c, i))
                .ToFrozenDictionary(t => t.c, t => t.i);
    }

    /// <summary>The fold of one character: its Annex C.2 lowercase, or itself when C.2 lists no mapping for it.</summary>
    /// <param name="codePoint">The character as its Unicode code point.</param>
    public static int Fold(int codePoint) =>
        codePoint < 0x80 ? (codePoint is >= 'A' and <= 'Z' ? codePoint | 0x20 : codePoint)
        : Tables.Fold2023.TryGetValue(codePoint, out int lower) ? lower : codePoint;

    /// <summary>The fold of one character under the case mapping of the edition <paramref name="dialectLevel"/>: the
    /// edition's own list where it has one (<see cref="Tables.Own"/>: COBOL 2002's Annex D, §2002:8.1.2.1 GR4c), else the
    /// 2023 table with Annex E's changes reversed below 2023 (a mapping E.3.3 item 6 added is absent, one E.2 item 14 deleted
    /// is present).</summary>
    /// <param name="codePoint">The character as its Unicode code point.</param>
    /// <param name="dialectLevel">The edition of the standard, as its year.</param>
    public static int Fold(int codePoint, int dialectLevel)
    {
        if (!HasEditionSpelling(dialectLevel) || codePoint < 0x80) return Fold(codePoint);
        if (Tables.Own.TryGetValue(dialectLevel, out var own)) return own.TryGetValue(codePoint, out int mapped) ? mapped : codePoint;
        if (Tables.FoldedOnlyBefore2023.TryGetValue(codePoint, out int lower)) return lower;
        return Tables.AddedIn2023.Contains(codePoint) ? codePoint : Fold(codePoint);
    }

    /// <summary>The folded form of a whole word: the key two equal words share. All-basic-letter words take the
    /// ASCII path and allocate only when a letter is uppercase.</summary>
    /// <param name="word">The word, as written or already folded.</param>
    public static string Fold(string word)
    {
        int i = 0;
        while (i < word.Length && word[i] < 0x80 && word[i] is not (>= 'A' and <= 'Z')) i++;
        if (i == word.Length) return word;
        var sb = new StringBuilder(word.Length);
        sb.Append(word, 0, i);
        while (i < word.Length) AppendCodePoint(sb, NextFolded(word, ref i));
        return sb.ToString();
    }

    /// <summary>The word's one upper-case spelling: its Annex C <see cref="Fold(string)"/> with the basic letters
    /// a-z then written A-Z. Two spellings of one COBOL word give one string, so it is the key a
    /// table compared by ordinal, a derived C# identifier or an externalized name the compiler forms reads (a word
    /// compared with a keyword is compared on its basic letters alone, by <c>WiseOwl.Cobol.Editions.CobolKeywords</c>:
    /// §2023:8.1.3.2 GR4 folds extended letters in user-defined words only). Use it instead of the host's <c>ToUpperInvariant</c>, which is not the
    /// standard's mapping: at COBOL 2023 it writes the dotless i U+0131 as <c>I</c> and final sigma U+03C2 as sigma's
    /// capital, joining words Annex C keeps apart (Annex E.2 item 14). Only the basic letters are raised, because only their upper case is the standard's
    /// (§2023:8.1.3.1 Table 1: the basic letters A to Z are the "Latin capital letters (uppercase letters)"); an extended
    /// letter stays in its fold, as Annex C maps only from upper case to lower.
    /// All-basic words that are already upper case are returned as they are.</summary>
    /// <param name="word">The word, as written or already folded.</param>
    public static string UpperFold(string word)
    {
        int i = 0;
        while (i < word.Length && word[i] < 0x80 && word[i] is not (>= 'a' and <= 'z')) i++;
        if (i == word.Length) return word;
        var sb = new StringBuilder(word.Length);
        sb.Append(word, 0, i);
        while (i < word.Length)
        {
            int cp = NextFolded(word, ref i);
            AppendCodePoint(sb, cp is >= 'a' and <= 'z' ? cp & ~0x20 : cp);
        }
        return sb.ToString();
    }

    /// <summary>The folded code point at <paramref name="i"/>, advancing past it, one UTF-16 unit, two for a
    /// surrogate pair, and a lone surrogate is its own unit (left unfolded: no mapping names one). Every Annex C
    /// mapping keeps a character's UTF-16 width (a BMP letter folds to a BMP letter, a supplementary one to a
    /// supplementary one; <c>AnnexBCDriftTests</c> holds it), so a word and its fold are the same length and their
    /// code points line up, which is what lets the span operations below compare in place.</summary>
    private static int NextFolded(ReadOnlySpan<char> s, ref int i)
    {
        char c = s[i];
        if (c < 0x80) { i++; return c is >= 'A' and <= 'Z' ? c | 0x20 : c; }
        if (char.IsHighSurrogate(c) && i + 1 < s.Length && char.IsLowSurrogate(s[i + 1]))
        {
            int cp = char.ConvertToUtf32(c, s[i + 1]);
            i += 2;
            return Fold(cp);
        }
        i++;
        return Fold((int)c);
    }

    private static void AppendCodePoint(StringBuilder sb, int codePoint)
    {
        if (codePoint > 0xFFFF) sb.Append(char.ConvertFromUtf32(codePoint));
        else sb.Append((char)codePoint);
    }

    /// <summary>Two COBOL words are the same word when their folds are equal. Two nulls are the same; a null and a
    /// word are not.</summary>
    /// <param name="a">One word, or null.</param>
    /// <param name="b">The other word, or null.</param>
    public static bool Same(string? a, string? b) =>
        ReferenceEquals(a, b) || (a is not null && b is not null && Same(a.AsSpan(), b.AsSpan()));

    /// <summary><see cref="Same(string?, string?)"/> over spans of source text, allocation-free.</summary>
    /// <param name="a">One word.</param>
    /// <param name="b">The other word.</param>
    public static bool Same(ReadOnlySpan<char> a, ReadOnlySpan<char> b)
    {
        if (a.Length != b.Length) return false;
        for (int i = 0, j = 0; i < a.Length;)
            if (NextFolded(a, ref i) != NextFolded(b, ref j)) return false;
        return true;
    }

    /// <summary>The comparer every table keyed by a COBOL word uses (not
    /// <see cref="StringComparer.OrdinalIgnoreCase"/>, wherever a COBOL word is the key).</summary>
    public static StringComparer Comparer { get; } = new FoldComparer();

    /// <summary>True when the fold of <paramref name="word"/> begins with the fold of <paramref name="prefix"/>.</summary>
    /// <param name="word">The word, as written or already folded.</param>
    /// <param name="prefix">The beginning to look for.</param>
    public static bool StartsWith(ReadOnlySpan<char> word, ReadOnlySpan<char> prefix) =>
        word.Length >= prefix.Length && Same(word[..prefix.Length], prefix);

    /// <summary>True when the fold of <paramref name="word"/> ends with the fold of <paramref name="suffix"/>.</summary>
    /// <param name="word">The word, as written or already folded.</param>
    /// <param name="suffix">The end to look for.</param>
    public static bool EndsWith(ReadOnlySpan<char> word, ReadOnlySpan<char> suffix) =>
        word.Length >= suffix.Length && Same(word[^suffix.Length..], suffix);

    /// <summary>True when the fold of <paramref name="text"/> contains the fold of <paramref name="part"/>.</summary>
    /// <param name="text">The characters to search.</param>
    /// <param name="part">The characters to look for.</param>
    public static bool Contains(ReadOnlySpan<char> text, ReadOnlySpan<char> part)
    {
        for (int start = 0; start + part.Length <= text.Length; start++)
            if (Same(text.Slice(start, part.Length), part)) return true;
        return false;
    }

    /// <summary>True when the edition <paramref name="dialectLevel"/>'s Annex C differs from the 2023 table the one comparer
    /// implements, so a name must be written in <see cref="EditionSpelling"/> to be compared as that edition would: every
    /// edition below 2023 (Annex E.2 item 14 deleted the final-sigma mapping at 2023, and the dotless-i one the fold never applies). The single question
    /// the lexer's spelling, the bind-time literal formation and the emitted run-time name formation all ask.</summary>
    /// <param name="dialectLevel">The edition of the standard, as its year.</param>
    [EditionDerived]
    public static bool HasEditionSpelling(int dialectLevel) => !DialectBehaviors.IsActive(DialectBehavior.CaseMappingOf2023, dialectLevel);

    /// <summary>The spelling under which the one (2023) comparer answers as the edition <paramref name="dialectLevel"/>'s
    /// case mapping would: each character whose fold differs between the edition's table and 2023's is written as the key
    /// the edition gives it (<see cref="Fold(int, int)"/>), final sigma U+03C2 as sigma U+03C3 (Annex E.2 item 14), or,
    /// when 2023's fold would still move that key (the edition does not fold the character, as 2002's Annex D does not fold
    /// the Roman numeral U+2160 that 2023 folds to U+2170), as the one <see cref="Reserved"/> character no table folds and
    /// no word may be written with, so the two spellings stay two names. The lexer applies it to every word it emits, so the
    /// word is that edition's word from then on (the character screen reads the written text, not this spelling,
    /// <c>WordCharacterScreen</c>). At 2023 and for a word of basic characters it returns <paramref name="word"/> itself.</summary>
    /// <param name="word">The word, as written or already folded.</param>
    /// <param name="dialectLevel">The edition of the standard, as its year.</param>
    public static string EditionSpelling(string word, int dialectLevel)
    {
        if (!HasEditionSpelling(dialectLevel)) return word;
        int i = 0;
        while (i < word.Length && word[i] < 0x80) i++;
        if (i == word.Length) return word;
        StringBuilder? sb = null;
        for (int at = i; at < word.Length;)
        {
            int width = char.IsHighSurrogate(word[at]) && at + 1 < word.Length && char.IsLowSurrogate(word[at + 1]) ? 2 : 1;
            int cp = width == 2 ? char.ConvertToUtf32(word[at], word[at + 1]) : word[at];
            int key = Fold(cp, dialectLevel);
            if (key != Fold(cp))
            {
                sb ??= new StringBuilder(word.Length).Append(word, 0, at);
                AppendCodePoint(sb, Fold(key) == key ? key : Reserved(key));
            }
            else sb?.Append(word, at, width);
            at += width;
        }
        return sb?.ToString() ?? word;
    }

    /// <summary>The character that stands for <paramref name="key"/>, a character the 2023 fold maps, in a word that must keep
    /// it apart from the lowercase letter 2023 would join it to: a private-use character no Annex B or Annex C permits in a
    /// word and no table folds, one per key (a BMP key by its place among the BMP characters the fold maps, in the BMP
    /// private-use area U+E000..U+F8FF, which keeps the character's UTF-16 width; a supplementary key at U+F0000 plus its
    /// offset in the supplementary planes).</summary>
    private static int Reserved(int key) =>
        key <= 0xFFFF ? 0xE000 + Tables.FoldedBmpRank[key] : 0xF0000 + (key - 0x10000);

    /// <summary>True when <paramref name="word"/> holds a <see cref="Reserved"/> character (U+E000..U+F8FF, or a high
    /// surrogate of plane 15), so it is an <see cref="EditionSpelling"/> of a source word and not the text the user wrote:
    /// the character screen must read the written text of such a word (<c>CobolWordRule.WrittenText</c>). The same test
    /// finds a word a user wrote with a private-use character, which the screen refuses either way.</summary>
    /// <param name="word">The word, as written or already folded.</param>
    public static bool HasReservedSpelling(string word)
    {
        foreach (char c in word)
            if (c is >= '' and <= '' or >= '\uDB80' and <= '\uDBBF') return true;
        return false;
    }

    /// <summary>The fold comparison, by code point, with a fast path for two basic characters.</summary>
    private sealed class FoldComparer : StringComparer
    {
        public override int Compare(string? x, string? y)
        {
            if (ReferenceEquals(x, y)) return 0;
            if (x is null) return -1;
            if (y is null) return 1;
            int i = 0, j = 0;
            while (i < x.Length && j < y.Length)
            {
                int a = NextFolded(x, ref i), b = NextFolded(y, ref j);
                if (a != b) return a.CompareTo(b);
            }
            return (x.Length - i).CompareTo(y.Length - j);
        }

        public override bool Equals(string? x, string? y) => Compare(x, y) == 0;

        public override int GetHashCode(string obj)
        {
            var hash = new HashCode();
            for (int i = 0; i < obj.Length;) hash.Add(NextFolded(obj, ref i));
            return hash.ToHashCode();
        }
    }
}
