// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Editions;

/// <summary>Where Annex B.3 permits a character in a user-defined word.</summary>
public enum WordCharacterPosition
{
    /// <summary>Not in the edition's Annex B: the character may not appear in a COBOL word at all.</summary>
    NotPermitted,
    /// <summary>B.3 item 1: anywhere (the XID_Start characters and the basic digits).</summary>
    Anywhere,
    /// <summary>B.3 item 2: anywhere except as the start character (combining marks and other continuers).</summary>
    NotFirst,
    /// <summary>B.3 item 3: neither first nor last (hyphen, underscore and, from 2023, KATAKANA middle DOT).</summary>
    Medial,
}

/// <summary>
/// The characters of a COBOL word, ISO §2023:8.3.2.1 and §2023:8.1.3.2 GR4 over Annex B, "Characters permitted in
/// user-defined words". §2023:8.3.2.1: "Each character of a COBOL word that is not a special character
/// word shall be selected from the set of basic letters, basic digits, extended letters, and the basic special
/// characters hyphen and underscore." §2023:8.1.3.2 GR4: the extended letters are the Annex B repertoire "excluding any
/// character that is defined as a basic letter, basic digit, or basic special character", and GR4 a): "A character in
/// Annex B is included in the set of extended letters if it exists in the implementor-defined compile-time coded
/// character set", Wise Owl COBOL's is UTF-16 (DOC-A.1-25), which holds every one, so the extended letters are the
/// rest of Annex B (Annex A.4.6, claimed).
/// <para><b>Two questions, two answers, never mixed.</b> <see cref="IsWordCharacter"/> is lexical: which characters
/// a word is made of when source text is split into words, the lexer's <c>NAME_BODY</c> class and every text-stage
/// word scanner ask it, so they all agree where a word ends. It is a superset (every character outside the basic
/// repertoire except the internal noncharacters), because the character's legality is the second question,
/// <see cref="Violation"/>, asked of the finished word with the edition in hand, so a character outside Annex B is
/// named in a diagnostic of its own rather than ending the word with an unexplained "unexpected" (the underscore
/// follows the same approach: the lexer accepts a superset and a later check narrows it).</para>
/// <para><b>Editions.</b> The tables are COBOL 2023's Annex B.3; COBOL 2014 has its own repertoire, Annex B of that edition
/// (TR 10176:2003): §2014:8.1.2.1 GR4b bars the special characters of Annex B and its combining characters
/// from the first and the last place of a word, which makes both <see cref="WordCharacterPosition.Medial"/>
/// (<see cref="Edition2014"/>; reversing the changes Annex E of 2023 lists gives the same characters,
/// <c>AnnexBCDriftTests</c>). COBOL 2002 has its own repertoire, Annex C of that edition (TR 10176:2001, narrower
/// than 2014's): §2002:8.1.2.1 GR4b bars the special characters of Annex C
/// and the combining characters of TR 10176:2001 Annex A from the first and the last place of a word, which makes both
/// <see cref="WordCharacterPosition.Medial"/>; Annex C does not label the combining characters, so the rows COBOL 2014's
/// Annex B.3.1 labels combining, within the 2002 repertoire, stand for them (<see cref="Edition2002"/>). COBOL-85 has no extended letters: the gate is the construct
/// <c>user-word-extended-letter-2002</c>, asked before <see cref="Violation"/>, except for a character no edition's
/// Annex B holds (<see cref="ViolationAtEveryEdition"/>), which is no extended letter and draws COBOL2773.</para>
/// </summary>
public static partial class CobolCharacterRepertoire
{
    /// <summary>The lexical word character: a basic letter, basic digit, hyphen or underscore, or any character
    /// outside the basic repertoire except the Unicode noncharacters U+FDD0-U+FDEF and U+FFFE-U+FFFF, which the
    /// text stages use as internal markers (the debugging-line carrier). A surrogate is a word character, so a
    /// supplementary-plane letter (Adlam, Osage, …) stays inside its word.</summary>
    public static bool IsWordCharacter(char c) =>
        c < 0x80 ? char.IsAsciiLetterOrDigit(c) || c is '-' or '_'
        : c is not ((>= '﷐' and <= '﷯') or '￾' or '￿');

    /// <summary>A basic letter or an extended letter: §2023:8.3.2.2's "each user-defined word shall contain at least one
    /// basic letter or extended letter". Annex B.1: every character of the repertoire beyond the basic letters, basic
    /// digits, hyphen and underscore is an extended letter (a combining mark or a digit of another script included)
    /// so every character outside the basic repertoire counts; whether the edition's Annex B holds it is
    /// <see cref="Violation"/>'s question.</summary>
    public static bool IsLetter(char c) => IsBasicLetter(c) || (c >= 0x80 && IsWordCharacter(c));

    /// <summary>The one basic-letter predicate: the basic letters of §2023:8.1.3.1 Table 1 are the Latin letters
    /// A-Z and a-z and nothing else, an extended letter (Annex B; §2023:8.1.3.2 GR4) is a distinct row of the same table,
    /// so "any basic letter in the COBOL character set" (§2023:13.18.40.3 SR8, a PICTURE EDITING phrase's character-1)
    /// excludes every one of them. <see cref="char.IsLetter(char)"/> is not this question: it admits
    /// every Unicode letter, which is the word-character question's superset
    /// (<see cref="IsLetter"/>/<see cref="IsWordCharacter"/>), and a rule that says "basic" shall not ask it.</summary>
    public static bool IsBasicLetter(char c) => char.IsAsciiLetter(c);

    /// <summary>The shape of a COBOL word (§2023:8.3.2.1), as every text-stage word reader asks it: one or more
    /// <see cref="IsWordCharacter"/> characters, "The hyphen or underscore shall not appear as the first or last
    /// character". The edition's Annex B question is <see cref="Violation"/>, asked of the word afterwards.</summary>
    public static bool IsWordShape(string word)
    {
        if (word.Length == 0 || BreaksSeparatorPosition(word)) return false;
        foreach (char c in word) if (!IsWordCharacter(c)) return false;
        return true;
    }

    /// <summary>Whether <paramref name="word"/> has the shape of a user-defined word that is no section-name, paragraph-name or
    /// level-number: a COBOL word (<see cref="IsWordShape"/>) that holds a letter, for "With the exception of section-names,
    /// paragraph-names, and level-numbers, each user-defined word shall contain at least one basic letter or extended letter"
    /// (§2023:8.3.2.2). Every text-stage reader of a word a directive declares asks it.</summary>
    public static bool IsLetteredWordShape(string word)
    {
        if (!IsWordShape(word)) return false;
        foreach (char c in word) if (IsLetter(c)) return true;
        return false;
    }

    /// <summary>True when <paramref name="word"/> holds a character outside the basic repertoire: an extended letter,
    /// or a character that will be refused as not one.</summary>
    public static bool HasExtendedCharacter(string word)
    {
        foreach (char c in word) if (c >= 0x80) return true;
        return false;
    }

    /// <summary>Whether <paramref name="codePoint"/> is a character the edition <paramref name="dialectLevel"/>'s COBOL character
    /// repertoire lacks: a character beyond the basic characters (the ASCII range, whose basic special characters
    /// the word scanners and the lexer judge) that is not an extended letter of the edition's Annex B, below 2002 every one, for
    /// COBOL-85 has no extended letters (see <see cref="PositionOf"/>).</summary>
    public static bool IsOutsideRepertoire(int codePoint, int dialectLevel)
        => codePoint >= 0x80 && (dialectLevel < 2002 || PositionOf(codePoint, dialectLevel) == WordCharacterPosition.NotPermitted);

    /// <summary>The length of a COBOL word in CHARACTERS (§2023:8.3.2.1's 63): one per code point, so a supplementary-plane
    /// letter is one character, and §2023:8.1.3.2 GR4c ("the base character and each combining character are treated as
    /// separate characters in determining the length of a user-defined word") holds because a combining character is
    /// a code point of its own.</summary>
    public static int LengthInCharacters(string word)
    {
        int n = 0;
        for (int i = 0; i < word.Length; i++, n++)
            if (char.IsHighSurrogate(word[i]) && i + 1 < word.Length && char.IsLowSurrogate(word[i + 1])) i++;
        return n;
    }

    /// <summary>The edition whose repertoire judges a word at <paramref name="dialectLevel"/>: 2023's Annex B.3, 2014's own Annex B or 2002's own Annex C, the one place the three are told apart.</summary>
    private static int RepertoireOf(int dialectLevel) => dialectLevel >= 2023 ? 2023 : dialectLevel >= 2014 ? 2014 : 2002;

    /// <summary>Where the repertoire annex of edition <paramref name="dialectLevel"/> permits <paramref name="codePoint"/>.
    /// A level below 2002 is answered from the COBOL 2002 table. COBOL-85 itself has only the basic characters, which is
    /// for the caller to apply (<see cref="IsOutsideRepertoire"/> does, and the construct gate names an extended letter).</summary>
    public static WordCharacterPosition PositionOf(int codePoint, int dialectLevel)
    {
        var table = RepertoireOf(dialectLevel) switch
        {
            2023 => Edition2023.Value,
            2014 => Edition2014.Value,
            _ => Edition2002.Value,
        };
        foreach (var (classSet, position) in table)
            if (Contains(classSet, codePoint)) return position;
        return WordCharacterPosition.NotPermitted;
    }

    /// <summary>Are <paramref name="word"/>'s characters where some edition's Annex B permits them (<see cref="Violation"/>
    /// is null at 2023, 2014 or 2002; COBOL-85's basic repertoire is a subset of all three)? A word
    /// no edition admits is no COBOL word whatever edition is targeted, so a reading of the source that takes it for
    /// one is no reading the standard has (the parse layer's missing-period guess).</summary>
    public static bool IsWordAtSomeEdition(string word) =>
        !BreaksSeparatorPosition(word) && (Violation(word, 2023) is null || Violation(word, 2014) is null || Violation(word, 2002) is null);

    /// <summary>The basic separators' position rule, as a message, §2023:8.3.2.1: "The hyphen or underscore shall not
    /// appear as the first or last character in such words." Edition-free (it holds at COBOL-85 as at 2023), so it
    /// belongs to no Annex B table: <see cref="Violation"/> judges the extended letters by the edition's Annex B.3, whose
    /// item 3 mirrors this rule for them, and this judges the two basic characters. Null when the word starts and ends
    /// on something else. The lexer's word class takes <c>_A</c> and <c>A_</c> whole so that this rule can name them,
    /// and the frontend's word screen joins a hyphen the lexer gave the minus (<c>A-</c>, <c>-A</c>)
    /// back into its word for the same question; <see cref="IsWordShape"/> asks it of the text-stage
    /// word readers.
    /// <para>The rule is cited by the edition in force: COBOL-85 says "the hyphen may not appear as the first
    /// or last character in such words" of a word whose characters are "selected from the set of letters, digits, and the hyphen"
    /// (§1985:IV.4.2.2.1), which makes an underscore no word character there at all.</para></summary>
    public static string? SeparatorPositionViolation(string word, int dialectLevel)
    {
        if (!BreaksSeparatorPosition(word)) return null;
        bool first = word[0] is '-' or '_';
        char edge = first ? word[0] : word[^1];
        string where = $"the COBOL word '{word}' has the {(edge == '_' ? "underscore" : "hyphen")} as its "
            + $"{(first ? "first" : "last")} character: ";
        const string later = "\"The hyphen or underscore shall not appear as the first or last character in such words\" (ISO §2023:8.3.2.1)";
        return where + EditionInfo.Of(dialectLevel).Cite(
            (edge == '_'
                ? "\"Each character of a COBOL word that is not a special character word is selected from the set of letters, "
                  + "digits, and the hyphen\""
                : "\"the hyphen may not appear as the first or last character in such words\"") + " (§1985:IV.4.2.2.1)",
            later,
            y2002: "\"The hyphen or underscore shall not appear as the first or last character in such words\" (ISO §2002:8.3.1.1 p1)",
            y2014: "\"The hyphen or underscore shall not appear as the first or last character in such words\" (ISO §2014:8.3.1.1)");
    }

    /// <summary>True when <paramref name="word"/> begins or ends with a hyphen or an underscore: the one test of the position rule
    /// (<see cref="SeparatorPositionViolation"/> words it).</summary>
    private static bool BreaksSeparatorPosition(string word) =>
        word.Length > 0 && (word[0] is '-' or '_' || word[^1] is '-' or '_');

    /// <summary>The first Annex B violation in <paramref name="word"/> at <paramref name="dialectLevel"/> (a
    /// character outside the repertoire, a B.3 item 2 character first, or a B.3 item 3 character first or last) as
    /// the diagnostic's message; null when every character is where Annex B permits it. The basic hyphen and
    /// underscore are not judged here: their position rule is edition-free (<see cref="SeparatorPositionViolation"/>).
    /// <para>Each arm cites the rule of the edition whose repertoire judges the word (<see cref="RepertoireOf"/>):
    /// COBOL-2023's §2023:8.3.2.1 and Annex B.3, COBOL-2014's §2014:8.3.1.1 and §2014:8.1.2.1 GR4 over its Annex B, and
    /// COBOL-2002's §2002:8.3.1.1 and §2002:8.1.2.1 GR4 over its Annex C. Neither earlier edition sorts its characters into B.3's
    /// three items: what bars a character from the first or the last place there is GR4b, "special characters" and "combining
    /// characters" "shall not be written as the first or last character of a user-defined word".</para></summary>
    public static string? Violation(string word, int dialectLevel)
    {
        int edition = RepertoireOf(dialectLevel);
        var judging = EditionInfo.Of(edition);   // never COBOL-85, which has no extended letters to judge (see the type)
        for (int i = 0; i < word.Length;)
        {
            int start = i;
            int cp = NextCodePoint(word, ref i);
            if (cp < 0x80) continue;
            bool first = start == 0, last = i == word.Length;
            string what = $"the COBOL word '{word}' contains U+{cp:X4}";
            switch (PositionOf(cp, dialectLevel))
            {
                case WordCharacterPosition.NotPermitted:
                    return $"{what}, which is not a character of a COBOL word at COBOL-{edition}: a word is made of "
                        + "basic letters, basic digits, hyphen, underscore and the extended letters of "
                        + judging.CiteFrom2002("Annex C (ISO §2002:8.3.1.1; §2002:8.1.2.1 GR4)",
                            "Annex B (ISO §2023:8.3.2.1; §2023:8.1.3.2 GR4)", "Annex B (ISO §2014:8.3.1.1; §2014:8.1.2.1 GR4)");
                case WordCharacterPosition.NotFirst when first:   // only COBOL-2023's table has the class (B.3 item 2)
                    return $"{what} as its first character, which Annex B.3 item 2 permits in a word only after the start "
                        + "character (COBOL-2023; ISO §2023:8.3.2.1)";
                case WordCharacterPosition.Medial when first || last:
                    return $"{what} as its {(first ? "first" : "last")} character, " + judging.CiteFrom2002(
                        "a special or combining character of Annex C, which may be neither the first nor the last character of a word "
                            + "(COBOL-2002; ISO §2002:8.1.2.1 GR4b)",
                        "which Annex B.3 item 3 permits only inside a word (COBOL-2023; ISO §2023:8.3.2.1)",
                        "a special or combining character of Annex B, which may be neither the first nor the last character of a word "
                            + "(COBOL-2014; ISO §2014:8.1.2.1 GR4b)");
            }
        }
        return null;
    }

    /// <summary>Is <paramref name="codePoint"/> (beyond the basic repertoire) in some edition's Annex B: the 2023 table or the
    /// 2014 one (every character of the 2002 Annex C is in one of the two, <c>AnnexBCDriftTests</c>)? Such a character is an extended letter (§2023:8.1.3.2 GR4: Annex B less the basic characters), which COBOL-85
    /// lacks; one in neither is no extended letter at all (U+00A0, the euro sign). The one place that distinction is drawn:
    /// <see cref="HasExtendedLetter"/> and <see cref="ViolationAtEveryEdition"/> both ask it.</summary>
    private static bool IsInSomeAnnexB(int codePoint) =>
        PositionOf(codePoint, 2023) != WordCharacterPosition.NotPermitted
        || PositionOf(codePoint, 2014) != WordCharacterPosition.NotPermitted;

    /// <summary>True when <paramref name="word"/> holds an extended letter, a character beyond the basic repertoire that some
    /// edition's Annex B holds (<see cref="IsInSomeAnnexB"/>), whatever else the word holds. The question is per CHARACTER:
    /// below COBOL-2002 the construct gate <c>user-word-extended-letter-2002</c> is asked of a word that holds one, even when
    /// the same word also holds a character no edition's Annex B has (<see cref="ViolationAtEveryEdition"/> names that one
    /// separately).</summary>
    public static bool HasExtendedLetter(string word)
    {
        for (int i = 0; i < word.Length;)
        {
            int cp = NextCodePoint(word, ref i);
            if (cp >= 0x80 && IsInSomeAnnexB(cp)) return true;
        }
        return false;
    }

    /// <summary>The first character of <paramref name="word"/> that no edition's Annex B holds anywhere (outside the
    /// COBOL 2023 repertoire and the 2002/2014 one alike) as the diagnostic's message; null when every character is
    /// in some edition's Annex B. This is the question a pre-2002 target asks: COBOL-85 has no extended letters, so
    /// <see cref="Violation"/> has no repertoire to judge by there and the construct gate
    /// <c>user-word-extended-letter-2002</c> names an extended letter, which a character in no edition's Annex B is
    /// not (U+00A0, the euro sign): it is no character of a COBOL word at any edition, so the target is not the cause
    /// and the message says so.</summary>
    public static string? ViolationAtEveryEdition(string word, int dialectLevel)
    {
        const string LaterWordCharacters = "basic letters, basic digits, hyphen, underscore and the extended letters of Annex B "
            + "(ISO §2023:8.3.2.1; §2023:8.1.3.2 GR4)";
        for (int i = 0; i < word.Length;)
        {
            int cp = NextCodePoint(word, ref i);
            if (cp >= 0x80 && !IsInSomeAnnexB(cp))
                return $"the COBOL word '{word}' contains U+{cp:X4}, which is in no edition's Annex B, so it is not a "
                    + "character of a COBOL word at any edition: a word is made of "
                    + EditionInfo.Of(dialectLevel).Cite("letters, digits and the hyphen (§1985:IV.4.2.2.1)",
                        LaterWordCharacters,
                        y2002: "basic letters, basic digits, hyphen, underscore and the extended letters of Annex C "
                            + "(ISO §2002:8.3.1.1 p1; §2002:8.1.2.1 GR4)",
                        y2014: "basic letters, basic digits, hyphen, underscore and the extended letters of Annex B "
                            + "(ISO §2014:8.3.1.1; §2014:8.1.2.1 GR4)");
        }
        return null;
    }

    /// <summary>The code point at <paramref name="i"/> (a surrogate pair is one), advancing <paramref name="i"/> past it.</summary>
    private static int NextCodePoint(string word, ref int i)
    {
        char c = word[i++];
        return char.IsHighSurrogate(c) && i < word.Length && char.IsLowSurrogate(word[i])
            ? char.ConvertToUtf32(c, word[i++]) : c;
    }

    private static bool Contains((int First, int Second)[] ranges, int codePoint)
    {
        int lo = 0, hi = ranges.Length - 1;
        while (lo <= hi)
        {
            int mid = (lo + hi) >>> 1;
            if (codePoint < ranges[mid].First) hi = mid - 1;
            else if (codePoint > ranges[mid].Second) lo = mid + 1;
            else return true;
        }
        return false;
    }

    // Each edition's three B.3 classes, as sorted, merged ranges, asked in order (a character sits in one class).
    private static readonly Lazy<((int First, int Second)[] Set, WordCharacterPosition Position)[]> Edition2023 =
        new(() => [(B3Anywhere, WordCharacterPosition.Anywhere), (B3NotFirst, WordCharacterPosition.NotFirst),
                   (B3Medial, WordCharacterPosition.Medial)]);

    /// <summary>The COBOL 2014 classes, from that edition's own Annex B: the letters and digits of B.3.1 are
    /// permitted anywhere, except that §2014:8.1.2.1 GR4b bars the special characters (B.3.1's special row and B.3.2's
    /// middle DOT) and the combining characters (B.3.1's rows labelled combining) from the first and the last place, both
    /// <see cref="WordCharacterPosition.Medial"/>. Annex B does not sort its characters into 2023's B.3 items, so there is no
    /// <see cref="WordCharacterPosition.NotFirst"/> class at 2014.</summary>
    private static readonly Lazy<((int First, int Second)[] Set, WordCharacterPosition Position)[]> Edition2014 = new(() =>
    {
        var medial = Expand(B2014Special);
        medial.UnionWith(Expand(B2014Additional));
        medial.UnionWith(Expand(B2014Combining));
        var anywhere = Expand(B2014Letters);
        anywhere.ExceptWith(medial);
        return [(Ranges(anywhere), WordCharacterPosition.Anywhere), (Ranges(medial), WordCharacterPosition.Medial)];
    });

    /// <summary>The COBOL 2002 classes, from that edition's own Annex C: the letters and digits of C.2.1
    /// are permitted anywhere, except that §2002:8.1.2.1 GR4b bars the special characters (C.2.1's special row and
    /// C.2.2's middle DOT) and the combining characters from the first and the last place, both <see cref="WordCharacterPosition.Medial"/>.
    /// The combining characters are those COBOL 2014's Annex B.3.1 labels combining that lie in the 2002 repertoire.</summary>
    private static readonly Lazy<((int First, int Second)[] Set, WordCharacterPosition Position)[]> Edition2002 = new(() =>
    {
        var medial = Expand(C2002Special);
        medial.UnionWith(Expand(C2002Additional));
        var combining = Expand(B2014Combining);
        var anywhere = Expand(C2002Letters);
        combining.IntersectWith(anywhere);
        medial.UnionWith(combining);
        anywhere.ExceptWith(medial);
        return [(Ranges(anywhere), WordCharacterPosition.Anywhere), (Ranges(medial), WordCharacterPosition.Medial)];
    });

    private static HashSet<int> Expand((int First, int Second)[] ranges)
    {
        var set = new HashSet<int>();
        foreach (var (first, last) in ranges) for (int cp = first; cp <= last; cp++) set.Add(cp);
        return set;
    }

    private static (int First, int Second)[] Ranges(HashSet<int> set)
    {
        var sorted = set.Order().ToArray();
        var ranges = new List<(int, int)>();
        for (int i = 0; i < sorted.Length;)
        {
            int j = i;
            while (j + 1 < sorted.Length && sorted[j + 1] == sorted[j] + 1) j++;
            ranges.Add((sorted[i], sorted[j]));
            i = j + 1;
        }
        return [.. ranges];
    }
}
