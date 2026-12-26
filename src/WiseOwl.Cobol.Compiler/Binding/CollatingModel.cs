// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using CodeSetConversion = WiseOwl.Cobol.Runtime.IO.CodeSetConversion;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// ⛔ THE ONE literal-phrase collating-sequence / coded-character-set model (ISO §2023:12.3.6 PROGRAM COLLATING
/// SEQUENCE; §2023:12.3.7.2 ALPHABET; §2023:12.3.7.4 GR7k — for the ALPHANUMERIC arm and the <c>FOR NATIONAL</c> arm
/// ALIKE. GR7 k states ONE set of six sub-rules "where the native coded character set is the type of coded
/// character set or collating sequence being defined, either alphanumeric or national", and both native sets are
/// the 65,536 UTF-16 code units on this substrate (implementor item 188 / D-N1), so one table shape serves both.
/// <para>SPARSE by design: only the SPECIFIED characters are tabulated; every unspecified character takes a
/// DISTINCT ascending position above the highest specified one, in native relative order (GR7 k3), which the
/// runtime computes arithmetically (<c>WiseOwl.Cobol.Runtime.LiteralPhraseCollation</c>). ⛔ The alphanumeric arm is NOT
/// dense over a 256-entry Latin-1 block that masks every operand with <c>&amp; 0xFF</c>: that would make
/// <c>ALPHABET A IS 305 THRU 300</c> — legal source naming U+012B..U+0130 — silently reverse <c>'+'</c>…
/// <c>'0'</c> instead. The table width IS the repertoire.</para>
/// <para>Built once per alphabet by the SPECIAL-NAMES binder; an identity sequence (NATIVE / STANDARD-1 /
/// STANDARD-2 / UCS-4 / the ASCII code-name) normalizes to "no table" at the PCS resolution so the native fast
/// path costs nothing.</para>
/// <para>⛔ AND IT IS NOT ONLY THE LITERAL PHRASE'S SHAPE. An implementor code-name (§2023:12.3.7.4 GR7 i/j —
/// <c>ImplementorCodeNames</c>) uses the SAME record and the same <see cref="Build"/>: the EBCDIC row tabulates
/// the 256 native characters its code page spells at the positions the page gives them, and every native
/// character the page does NOT spell takes GR7 k3's tail position, which this implementation adopts as its GR7 i
/// specification. That is why the sparse shape earns its keep — a dense table would have been 65 536 wide for a
/// 256-character code (kb/Work PB793).</para>
/// </summary>
/// <param name="Codes">The specified characters, sorted ASCENDING BY CODE (the runtime's lookup key).</param>
/// <param name="Positions">Parallel to <paramref name="Codes"/>: each specified character's 0-based collating
/// position. ALSO members share one position (§2023:12.3.7.4 GR7 k6).</param>
/// <param name="RepByPos">Indexed by position 0..<paramref name="NextFree"/>−1: the FIRST character DEFINED at
/// that position, in SOURCE order — literal-1 of an ALSO group (§2023:15.15.4 RV2 / §2023:15.16.4 RV2's "first character
/// defined" / GR7 k6, the CHAR representative, which is the first character DEFINED,
/// not the LOWEST-coded member).</param>
/// <param name="NextFree">The first position AFTER the specified block (= the number of DISTINCT positions it
/// occupies; ALSO groups make it smaller than <c>Codes.Length</c>). Unspecified character <c>c</c> takes position
/// <c>NextFree + (c − |specified codes &lt; c|)</c> (GR7 k3), giving the sequence
/// <c>NextFree + (0x10000 − Codes.Length)</c> positions — the §2023:15.15.3 AR2 domain bound.</param>
/// <param name="HighValue">The runtime HIGH-VALUE character under this sequence (§2023:12.3.7.4 GR8 + §2023:8.3.3.6.4 GR6/7):
/// the character at the HIGHEST position; a tie (an ALSO group at the top) takes the LAST character specified.
/// Both classes compute it over the whole 65,536-unit repertoire (owner decision kb/Work R52).</param>
/// <param name="LowValue">The runtime LOW-VALUE character (§2023:12.3.7.4 GR9): lowest position; tie takes the FIRST
/// character specified.</param>
public sealed record CollatingTable(ushort[] Codes, ushort[] Positions, ushort[] RepByPos, int NextFree,
    char HighValue, char LowValue)
{
    /// <summary>The number of characters in the native character set of either class (D-N1: the 65,536 UTF-16
    /// code units) — §2023:12.3.7.3 SR14 b1/c1's ordinal bound, SR14 b4/c4's count bound, and GR7 k3's tail size.
    /// The runtime twin is <c>WiseOwl.Cobol.Runtime.LiteralPhraseCollation.Repertoire</c>.</summary>
    public const int Repertoire = 0x10000;

    /// <summary>⛔ THE ONE builder of a sparse table from a finished position assignment — the array shaping and
    /// the §2023:12.3.7.4 GR8/GR9 extremes written down ONCE, for the literal-phrase arm (GR7 k, the SPECIAL-NAMES
    /// binder walking the clause's operands) and the implementor code-name arm (GR7 i/j,
    /// <c>ImplementorCodeNames</c> walking a code page) alike. Neither caller re-derives HIGH-VALUE or
    /// LOW-VALUE.</summary>
    /// <param name="pos">Every SPECIFIED character and its 0-based collating position.</param>
    /// <param name="specOrder">The specified characters in the order the definition gives them — GR8's "<i>the
    /// last character specified</i>" and GR9's "<i>the first character specified</i>" tie rules read this.</param>
    /// <param name="repByPos">Per position 0…<paramref name="nextFree"/>−1, the FIRST character DEFINED there
    /// (§2023:12.3.7.4 GR7 k6 / §2023:15.15.4 RV2 — an ALSO group's literal-1).</param>
    /// <param name="nextFree">The first position after the specified block.</param>
    /// <remarks>⛔ POSITIONS AND COUNTS ARE <see cref="int"/> HERE, AND ONLY THE STORED ARRAYS ARE 16-BIT. A position is 0 … <see cref="Repertoire"/> − 1, which a <see cref="ushort"/> holds; the COUNT of
    /// positions is 0 … <see cref="Repertoire"/>, which it does not. An alphabet that specifies every native
    /// character — legal, since §2023:12.3.7.3 SR14 b4/c4 bound the count by the native set's size, "<i>shall not
    /// exceed</i>" — has <paramref name="nextFree"/> = 65,536, and a count held in a
    /// <see cref="ushort"/> would wrap to 0: the table would then claim no specified block at all, so CHAR/ORD would read
    /// the wrong characters and every ordinal of its coded character set would "not exist". The invariants are
    /// asserted, not assumed, so a builder that miscounts fails HERE rather than in a user's program.</remarks>
    public static CollatingTable Build(Dictionary<char, int> pos, List<char> specOrder, List<char> repByPos,
        int nextFree)
    {
        if (nextFree is < 0 or > Repertoire || repByPos.Count != nextFree)
            throw new ArgumentOutOfRangeException(nameof(nextFree), nextFree,
                $"a collating table has 0 … {Repertoire} specified positions, one representative per position "
                + $"({repByPos.Count} representatives given)");
        char[] codes = [.. pos.Keys.Order()];
        var positions = new ushort[codes.Length];
        for (int i = 0; i < codes.Length; i++)
        {
            int p = pos[codes[i]];
            if (p < 0 || p >= nextFree)
                throw new ArgumentOutOfRangeException(nameof(pos), p,
                    $"U+{(int)codes[i]:X4} is at position {p}, outside the specified block 0 … {nextFree - 1}");
            positions[i] = (ushort)p;
        }
        var (high, low) = Extremes(pos, specOrder, positions);
        return new CollatingTable([.. codes.Select(c => (ushort)c)], positions,
            [.. repByPos.Select(c => (ushort)c)], nextFree, high, low);
    }

    /// <summary>⛔ THIS TABLE AS A LIVE <see cref="WiseOwl.Cobol.Runtime.CobolCollation"/> — the SAME runtime carrier
    /// class the generated program gets (<c>CollationEmit.New</c> renders its constructor as text; this
    /// materializes it in the compiler's own process), so a COMPILE-TIME question about the ordering this
    /// sequence gives is answered by the ONE §2023:12.3.7.4 GR7 k weighting and the ONE §2023:8.8.4.2.7 comparison, never
    /// by a second copy of either.
    /// <para>Asked by the §2023:13.18.63.3 SR27b screen: "<i>when literal-2 is of class alphanumeric
    /// or national, and the runtime collating sequence is known, the value of literal-4 shall not be equal to the
    /// value of any literal-2 or any value in the range of any occurrence of literal-2 through literal-3,
    /// inclusive</i>" — a rule the compiler can only enforce by ordering the literals itself.</para>
    /// <para>⚠ NOT memoized, and deliberately: <see cref="CollatingTable"/> is a record, so a cache field would
    /// join its synthesized value equality and make two identical tables unequal. The carrier's constructor
    /// builds a weight block, so the ONE caller hoists it into a local for the whole screen rather than asking
    /// per comparison.</para>
    /// <para>⚠ A LOCALE sequence has no table and is deliberately NOT reachable here: §2023:13.18.63.3 SR26's NOTE
    /// puts it on the other side of the rule ("<i>The runtime collating sequence is unknown when the collating
    /// sequence is defined by a locale or the collating sequence is otherwise determined at runtime</i>"), so the
    /// caller drops the screen rather than inventing an ordering.</para></summary>
    /// <param name="national">Which runtime arm — the two differ only in identity and their GR8/GR9 defaults,
    /// both of which this table supplies explicitly, so the ordering is the same either way.</param>
    public WiseOwl.Cobol.Runtime.CobolCollation Collation(bool national) =>
        national
            ? new WiseOwl.Cobol.Runtime.NationalCollation(Codes, Positions, RepByPos, NextFree, HighValue, LowValue)
            : new WiseOwl.Cobol.Runtime.AlphanumericCollation(Codes, Positions, RepByPos, NextFree, HighValue, LowValue);

    /// <summary>The §2023:12.3.7.4 GR8/GR9 extremes of a non-identity sequence — the characters at the HIGHEST and
    /// LOWEST positions, a tie going to the LAST (GR8) / FIRST (GR9) character specified.
    /// <para>The LOW end is common to both classes: position 0 belongs to the first character specified, and a
    /// position-0 ALSO tie resolves to that same character.</para>
    /// <para>The HIGH end is the same rule for both classes, over the ONE native repertoire (the 65,536 UTF-16 code
    /// units, D-N1; owner decision kb/Work R52: the alphanumeric arm carries no Latin-1 pin).
    /// Unspecified characters sit above every specified one (GR7 k3), so GR8's character is the largest UNSPECIFIED
    /// code unit — U+FFFF unless the definition specified it. A 256-entry single-byte code-name page (EBCDIC)
    /// specifies only U+0000–U+00FF, so its HIGH-VALUE is U+FFFF too, which crosses a byte medium as 0xFF by the
    /// storage-byte law (<c>WiseOwl.Cobol.Runtime.StorageByte</c>). Only a definition that specifies EVERY code unit
    /// falls through to GR8's own tie rule over the specified positions.</para></summary>
    private static (char High, char Low) Extremes(Dictionary<char, int> pos, List<char> specOrder,
        ushort[] positions)
    {
        char low = specOrder[0];
        char high = WiseOwl.Cobol.Runtime.NativeCollatingSequence.HighValue;
        while (pos.ContainsKey(high) && high > WiseOwl.Cobol.Runtime.NativeCollatingSequence.LowValue) high--;
        if (pos.ContainsKey(high))               // the whole block is specified — GR8's tie rule over it
        {
            ushort maxPos = positions.Max();
            foreach (char c in specOrder) if (pos[c] == maxPos) high = c;      // tie → LAST specified (GR8)
        }
        return (high, low);
    }
}

/// <summary>
/// A LOCALE-based collating sequence (ISO §2023:12.3.7.2 <c>ALPHABET … IS LOCALE [locale-name-2]</c>; §2023:8.8.4.2.11;
/// DESIGN-locale-facility §4.4.2): the runtime <c>LocaleCollation</c> arm of the ONE
/// <c>CobolCollation</c> carrier — the derived CLDR/UCA engine for the locale NAMED here or, when
/// <paramref name="LocaleName"/> is null, for the locale CURRENT at each use (§2023:12.3.7.4 GR7e: "*otherwise by the
/// locale that is current at the time the collating sequence is used at runtime*").
/// </summary>
/// <param name="Locale">The ONE "which locale" operand (<see cref="LocaleRef"/>): <see cref="LocaleRef.Current"/> for the
/// phrase without a locale-name; the SPECIAL-NAMES locale-name (§2023:12.3.7.3 SR24) whose external identification binds
/// the sequence for <c>IS LOCALE locale-name-2</c> — its normalized tag is what the emitted carrier holds, and its
/// availability is decided at use (EC-LOCALE-MISSING; L1 item 4).</param>
/// <param name="IncompatibleRule">The rule of the edition in force that sets EC-LOCALE-INCOMPATIBLE for a comparison the sequence does
/// not order, as the run-time message prints it, or null where it is COBOL-2023's, the text the runtime's <c>LocaleCollation</c>
/// already writes (kb/Work PB7672): chosen by the binder, which knows the edition, and handed to the carrier's constructor.</param>
/// <param name="MissingRule">The same for EC-LOCALE-MISSING, a named locale that is not available.</param>
public sealed record LocaleCollatingSpec(LocaleRef Locale, string? IncompatibleRule = null, string? MissingRule = null)
{
    /// <summary>The phrase without a locale-name — the locale current at each use.</summary>
    public static LocaleCollatingSpec CurrentLocale { get; } = new(LocaleRef.Current);
}

/// <summary>An alphabet-name a COLLATING SEQUENCE clause or phrase wrote (the file control entry's, the OBJECT-COMPUTER's PROGRAM
/// COLLATING SEQUENCE, a SORT or MERGE statement's),
/// with what it names in each of the two disjoint alphabet classes, read where it is written
/// (<c>SpecialNamesBinder.WrittenAlphabet</c>): the one value the class test <c>SpecialNamesBinder.CollatingAlphabetFault</c> and
/// the key resolutions read, so none looks the name up again.</summary>
/// <param name="Name">The alphabet-name as written, for the diagnostics.</param>
/// <param name="Alphanumeric">The alphanumeric alphabet the name declares, or null.</param>
/// <param name="National">The national alphabet the name declares, or null.</param>
/// <param name="DeclarationRefused">The word names no alphabet because the ALPHABET clause that declared it failed its own
/// screens (that clause reported; a second "not declared" would be false about the source).</param>
public sealed record CollatingAlphabet(string Name, AlphabetDef? Alphanumeric, AlphabetDef? National, bool DeclarationRefused)
{
    /// <summary>The name declares an alphabet of either class.</summary>
    public bool IsAlphabetName => Declared is not null;

    /// <summary>The alphabet the name declares, the alphanumeric one first (the two classes are disjoint, so at most one is
    /// set for a name declared once).</summary>
    public AlphabetDef? Declared => Alphanumeric ?? National;
}

/// <summary>
/// One SPECIAL-NAMES alphabet of either class (an <c>ALPHABET</c> clause, ISO §2023:12.3.7): what the
/// name references — the compile-time twin of the runtime's ONE <c>CobolCollation</c> carrier. Exactly one of the
/// arms is set for a NON-identity sequence: <paramref name="Table"/> for a literal phrase, <paramref name="Locale"/>
/// for the LOCALE phrase; both null for the identity sequences NATIVE / STANDARD-1 / STANDARD-2 (ISO/IEC 646
/// order IS the native order here — no carrier is emitted and the native fast path costs nothing).
/// <see cref="HighValue"/>/<see cref="LowValue"/> are the sequence's §2023:12.3.7.4 GR8/GR9 extremes: a table's are
/// computed by the binder; a LOCALE sequence's are U+FFFF / U+0000 under EVERY CLDR/UCA table (U+FFFF carries the
/// maximum primary, U+0000 is completely ignorable — the runtime's <c>LocaleCollation</c> materializes the same
/// answer, DESIGN-locale-facility L7), so the figurative constants can still fold at compile time.
/// <para>A national alphabet references per Table 6 a coded character set, a collating sequence, or both:</para>
/// <list type="bullet">
/// <item><c>NATIVE</c> — the native national coded character set AND collating sequence (GR7 d2): identity,
/// no table.</item>
/// <item><c>UCS-4</c> — the ISO/IEC 10646 UTF-32 coded character set AND the ISO/IEC 10646 appearance-order
/// collating sequence (GR7 f; Table 6 row UCS-4: both). On the D-N1 substrate the collating sequence is the
/// IDENTITY: the implementor correspondence (implementor item 188) maps UTF-32 character U+0000..U+FFFF to the
/// SAME native code unit, and §2023:8.5.1.4 makes each UTF-16 code element its OWN character position with "no
/// special handling or recognition of surrogate pairs" — so the codepoint-vs-code-unit divergence above
/// U+FFFF (a surrogate PAIR weighed as one supplementary codepoint) is UNREACHABLE in COBOL's per-position
/// comparison model, and ISO 10646 order over the 65,536 single-position characters IS code-unit order (D-N3).</item>
/// <item><c>UTF-16</c> / <c>UTF-8</c> — coded character sets ONLY (Table 6: their collating-sequence column is
/// EMPTY): legal where an alphabet references a coded character set (CODE-SET, SYMBOLIC … IN, CLASS … IN), an
/// SR violation where a collating sequence is required (§2023:12.3.6.3 SR2, §2023:12.4.5.7, SORT/MERGE). UTF-16 as a coded
/// set is the D-N1 native identity; UTF-8's external form matters only at a codec boundary (none exists yet —
/// the CODE-SET clause has no compiler surface, so declaring it is well-formed but inert).</item>
/// <item>literal-phrase — a user collating sequence AND coded character set (Table 6 last row): the sparse
/// <see cref="CollatingTable"/> - the same record the alphanumeric arm builds (GR7 k governs both).</item>
/// <item><c>LOCALE [locale-name-2]</c> — a locale-based national collating sequence (Table 6 row LOCALE: a
/// collating sequence, NOT a coded character set — §2023:12.3.7.3 SR16g/SR17d forbid it in CODE-SET / SYMBOLIC / CLASS):
/// the <see cref="LocaleCollatingSpec"/> arm; DETERMINATION L5 — one locale sequence serves both classes on the
/// D-N1 substrate, so the same runtime <c>LocaleCollation</c> is emitted.</item>
/// </list>
/// </summary>
/// <param name="Class">Which of the two disjoint alphabet classes the ALPHABET clause declared (FOR ALPHANUMERIC, the
/// default, or FOR NATIONAL; one record carries the class as a value, not a second type).</param>
/// <param name="Table">The non-identity collating table (a literal phrase or a code-name's), or null (an identity
/// sequence, a coded-character-set-only national alphabet, or the LOCALE arm).</param>
/// <param name="Locale">The LOCALE phrase's arm, or null.</param>
/// <param name="Phrase">The defining phrase, for diagnostics ("NATIVE", "STANDARD-1", "STANDARD-2", "UCS-4", "UTF-8",
/// "UTF-16", "literal-phrase", "LOCALE", or a supported code-name's own spelling).</param>
/// <param name="HasCollatingSequence">Table 6's collating-sequence column: false only for the national UTF-8 / UTF-16
/// alphabets (coded character set only) — referencing such an alphabet as a collating sequence is the SR violation.
/// Every alphanumeric alphabet has one.</param>
/// <param name="CodeName">The <c>ImplementorCodeNames</c> row when the definition is a code-name-1 / code-name-2 (ISO
/// §2023:12.3.7.3 SR15 / §2023:12.3.7.4 GR7 i and j), else null. It is what carries GR7 i's OTHER two obligations — the
/// set's ordinal count and its correspondence with the native set — which <see cref="CodedCharacterSet"/> reads; the
/// collating half is already in <paramref name="Table"/>.</param>
public sealed record AlphabetDef(CodedSetClass Class, CollatingTable? Table, LocaleCollatingSpec? Locale, string Phrase,
    bool HasCollatingSequence = true, ImplementorCodeName? CodeName = null)
{
    /// <summary>The identity (native-order) alphanumeric alphabet: NATIVE, STANDARD-1, STANDARD-2 (their <see cref="Phrase"/>
    /// differs — the coded character SETS differ per Table 6 even though the sequences are all the native order).</summary>
    public static AlphabetDef Native { get; } = new(CodedSetClass.Alphanumeric, null, null, "NATIVE");

    /// <summary>True for an <c>ALPHABET … FOR NATIONAL</c> alphabet.</summary>
    public bool IsNational => Class == CodedSetClass.National;

    /// <summary>True when the alphabet IS the native order of its class, or no sequence at all — no runtime carrier is emitted.</summary>
    public bool IsIdentity => Table is null && Locale is null;

    /// <summary>This alphabet when it needs a runtime carrier; null for an identity sequence, whose comparison IS the native
    /// order of its class (the fast path every collating slot keeps: D-N3).</summary>
    public AlphabetDef? NonIdentity => IsIdentity ? null : this;

    /// <summary>The sequence as one value that two source elements compare: a table by every character it places and where, a LOCALE sequence by its
    /// locale's identification, and any other by the phrase that defines it. An alphabet-name is the element's own word (ISO §2023:8.4.6.2), so two elements can
    /// give one name to two sequences and two names to one, and only this tells them apart.</summary>
    public string SequenceIdentity =>
        Locale is { } l ? $"LOCALE {l.Locale.Tag ?? "current"}"
        : Table is not { } t ? Phrase
        : "table " + Convert.ToHexString(System.Security.Cryptography.SHA256.HashData(
            [.. System.Runtime.InteropServices.MemoryMarshal.AsBytes<ushort>(t.Codes), .. System.Runtime.InteropServices.MemoryMarshal.AsBytes<ushort>(t.Positions)]));

    /// <summary>The number of positions in the collating sequence — the CHAR domain (§2002:15.13.2 AR2, §2023:15.15.3
    /// AR2: "less than or equal to the number of positions") — or null for a LOCALE sequence, whose count the run time
    /// takes from the locale (<c>LocaleCollation.PositionCount</c>). A table's is <c>NextFree + (Repertoire −
    /// Codes.Length)</c> (GR7 k3's tail). An identity sequence's is its coded character set's, within the native
    /// repertoire: STANDARD-1 and STANDARD-2 collate "by the order in which characters appear in ISO/IEC 646"
    /// (§2002:12.2.6.3 GR7c, §2023:12.3.7.4 GR7c), 128 positions, and so does the ASCII code-name (the same set);
    /// NATIVE and UCS-4 have the 65,536 code units (D-N1/D-N3).</summary>
    public int? PositionCount => Locale is not null ? null
        : Table is { } t ? t.NextFree + (CollatingTable.Repertoire - t.Codes.Length)
        : Math.Min(CodedSet!.OrdinalCount, CollatingTable.Repertoire);

    /// <summary>The positions of an IDENTITY sequence over FEWER characters than the native set (STANDARD-1, STANDARD-2,
    /// the ASCII code-name: the native set's first 128), else null. It needs no comparison carrier, since the order of
    /// those characters is the native order, but the extent is its own: CHAR's domain and the HIGH-VALUE
    /// character are read from it.</summary>
    public int? BoundedIdentityPositions => IsIdentity && PositionCount is int p && p < CollatingTable.Repertoire ? p : null;

    /// <summary>The sequence's HIGH-VALUE character (§2002:12.2.6.3 GR8 / §2023:12.3.7.4 GR8 / §2023:8.3.3.6.4 GR6: "the
    /// character that has the highest ordinal position in the program collating sequence"): the table's; for a bounded
    /// identity sequence the character at its last position (U+007F, DEL, under STANDARD-1); else U+FFFF (a LOCALE
    /// sequence's maximum and the native pin of both classes alike).</summary>
    public char HighValue => Table?.HighValue
        ?? (BoundedIdentityPositions is int positions ? (char)(positions - 1) : WiseOwl.Cobol.Runtime.NativeCollatingSequence.HighValue);

    /// <summary>The sequence's LOW-VALUE character (§2023:12.3.7.4 GR9 / §2023:8.3.3.6.4 GR7): the table's, else U+0000.</summary>
    public char LowValue => Table?.LowValue ?? WiseOwl.Cobol.Runtime.NativeCollatingSequence.LowValue;

    /// <summary>The CODED CHARACTER SET this alphabet defines (ISO §2023:12.3.7.4 GR7 Table 6), or null
    /// for a LOCALE alphabet — Table 6's one blank coded-character-set row (the reference sites raise COBOL1669
    /// through <c>SpecialNamesBinder.CodedCharacterSetOf</c>, the ONE resolver).</summary>
    public CodedCharacterSet? CodedSet => Locale is not null ? null : new CodedCharacterSet(Phrase, IsNational, Table, CodeName);
}

/// <summary>The two disjoint alphabet classes an ALPHABET clause declares (ISO §2023:12.3.7: FOR ALPHANUMERIC, the default,
/// and FOR NATIONAL).</summary>
public enum CodedSetClass
{
    /// <summary>An alphanumeric alphabet (code-name-1, STANDARD-1/2, NATIVE, a literal phrase, LOCALE).</summary>
    Alphanumeric,
    /// <summary>A national alphabet (code-name-2, NATIVE, UCS-4, UTF-8, UTF-16, a literal phrase, LOCALE).</summary>
    National,
}


/// <summary>
/// The CODED CHARACTER SET an alphabet-name references (ISO §2023:12.3.7.4 GR7 + Table 6 — the model
/// the four coded-set reference sites share: the class condition's alphabet-name-1, §2023:8.8.4.4.4 GR3 a; SYMBOLIC
/// CHARACTERS … IN, GR11 b/c; CLASS … IN, GR12 a; CODE-SET, §2023:13.18.13). A set associates each of its characters
/// with an ORDINAL POSITION (GR6), and for a literal-phrase alphabet the ordinals ARE the collating positions + 1
/// (GR7 k4's implementor determination — the unspecified characters follow the highest specified position in
/// native relative order, exactly as the collating sequence places them; documented in CONFORMANCE.md).
/// <b>Determinations:</b> the native alphanumeric set is the UTF-16 repertoire in code-unit order (ordinal n =
/// code unit n−1 — the same correspondence FUNCTION CHAR / ORD use, §2023:15.15.4 RV1 / §2023:15.70.4 RV1); STANDARD-1 /
/// STANDARD-2 are ISO/IEC 646 IRV, 128 characters, the identity correspondence on U+0000–U+007F (GR7 c);
/// NATIVE / UTF-16 national sets are the UTF-16 code units (GR7 d2/h); UCS-4 / UTF-8 are the ISO/IEC 10646
/// scalar values (GR7 f/g — an unpaired surrogate is not a character of these sets).
/// </summary>
/// <param name="CodeName">The <c>ImplementorCodeNames</c> row when this set is the one an implementor code-name
/// references (§2023:12.3.7.4 GR7 i/j), else null — it supplies the two obligations a keyword set answers from the
/// standard instead: how many characters the set HAS and how they correspond to the native ones.</param>
public sealed record CodedCharacterSet(string Phrase, bool National, CollatingTable? Table,
    ImplementorCodeName? CodeName = null)
{
    /// <summary>The number of ordinal positions in the set (the §2023:12.3.7.3 SR16 e/f and SR17 b2 range bound):
    /// a code-name's own count (§2023:12.3.7.4 GR7 i/j — "<i>the implementor shall specify the ordinal number of each
    /// character</i>"); 128 for STANDARD-1/2; 65 536 for the native / UTF-16 / literal-phrase sets (a literal
    /// phrase's set contains every native character — GR7 k4); 0x110000 scalar values for UCS-4 / UTF-8.</summary>
    public int OrdinalCount => CodeName?.OrdinalCount ?? Phrase switch
    {
        "STANDARD-1" or "STANDARD-2" => 128,
        "UCS-4" or "UTF-8" => 0x110000 - 0x800,   // the scalar values (surrogate code points are not characters)
        _ => 65536,
    };

    /// <summary>⛔ THE ONE ANSWER to "what does §2023:13.18.13.4 GR6 have to DO to a record described with this coded
    /// character set on the storage medium?" — asked by the CODE-SET binder and by nothing else, so the A.3
    /// item 27 refusal is a PROPERTY OF THE SET rather than a list of phrase names in the file-description
    /// binder: spelling it as <c>Table is not null</c> would refuse every code-name set that gains a table.</summary>
    public CodeSetMedium Medium => MediumNotProvided ? CodeSetMedium.NotProvided
        : NationalMedium is not null ? CodeSetMedium.National
        : MediumCorrespondence is null ? CodeSetMedium.Identity : CodeSetMedium.Translated;

    /// <summary>The documented A.3 item 27 non-support: a literal-phrase alphabet's remapped ordinals (GR7 k4). A code-name's
    /// set is never one — its row carries its own correspondence (GR7 i).</summary>
    private bool MediumNotProvided => CodeName is null && Table is not null;

    /// <summary>The coded characters of a national set that is not the native UTF-16 (GR7 f and g), or null.</summary>
    public WiseOwl.Cobol.Runtime.IO.NationalMediumCode? NationalMedium => Phrase switch
    {
        "UCS-4" => WiseOwl.Cobol.Runtime.IO.NationalMediumCode.Ucs4,
        "UTF-8" => WiseOwl.Cobol.Runtime.IO.NationalMediumCode.Utf8,
        _ => null,
    };

    /// <summary>§2023:13.18.13.4 GR6's correspondence, as the native character each medium code unit represents —
    /// non-null exactly when <see cref="Medium"/> is <see cref="CodeSetMedium.Translated"/>: a code-name's own
    /// translated correspondence (EBCDIC, GR7 i), OR the identity over the set's characters when the set is the
    /// identity but SMALLER than the one-byte record channel — STANDARD-1 / STANDARD-2 (GR7 c, ISO/IEC 646 IRV,
    /// this native set's first 128 positions, implementor item 188) and the <c>ASCII</c> code-name (the same
    /// set). ⛔ Those carry the identity table rather than nothing because GR6 b replaces a native character
    /// only "<i>with its associated coded character as defined in the alphabet being used</i>", so a record
    /// character above U+007F has none and must be REFUSED by the output statement — which the runtime can do
    /// only if it knows where the set ends (with no table, <c>é</c> would be written as X'E9' with
    /// status '00'). The whole-channel identity sets — NATIVE (GR7 d) and UTF-16 (GR7 h on the D-N1 substrate) —
    /// need no conversion: the file character set's own screen covers them (<c>FileCharacterSet</c>).</summary>
    public char[]? MediumCorrespondence => MediumNotProvided ? null
        : CodeName?.MediumCorrespondence
          ?? (OrdinalCount < CodeSetConversion.ChannelUnits
              ? Enumerable.Range(0, OrdinalCount).Select(unit => (char)unit).ToArray()
              : null);

    /// <summary>⛔ THE CHARACTER an ordinal names where the reference needs ONE character — SYMBOLIC CHARACTERS
    /// (GR11 b/c: the figurative constant is a single character, so for an ALSO group "<i>only literal-1 is used to
    /// represent the character in the native character set</i>", GR7 k6's last sentence). As a native STRING (a
    /// UCS-4/UTF-8 supplementary character is its UTF-16 surrogate pair — one character, two code units). Null when
    /// the ordinal is outside the set (the caller's range diagnostic). A reference that names a SET of characters
    /// (a CLASS numeric literal, GR12 a) asks <see cref="CharactersAt"/> instead — never this, which would apply
    /// GR7 k6's SYMBOLIC-CHARACTERS-only exception to every reference.</summary>
    public string? CharAt(int ordinal)
    {
        if (ordinal < 1 || ordinal > OrdinalCount) return null;
        // ⛔ ONE literal-phrase arm for both classes: a second alphanumeric-arm copy
        // that hard-coded the Latin-1 block width — `256 + (ordinal - 1) - NextFree` — would name the wrong character for an ordinal above the
        // block once the table stops being 256 wide. The sparse walk below is the
        // general §2023:12.3.7.4 GR7 k3 inverse and has no block width in it at all.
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
            if (scalar >= 0xD800) scalar += 0x800;                                 // skip the surrogate block — not scalar values
            return char.ConvertFromUtf32(scalar);
        }
        return ((char)(ordinal - 1)).ToString();                                   // the native / STANDARD / UTF-16 identity
    }

    /// <summary>⛔ EVERY CHARACTER an ordinal names, for a reference that names a SET of characters — a CLASS numeric
    /// literal under IN (GR12 a: "<i>the ordinal number of a character within … the character set referenced by
    /// alphabet-name-4</i>"; the class "<i>consists of</i>" the characters the literals specify). GR7 k6 gives an
    /// ALSO group ONE ordinal position in the coded character set — "<i>the characters of the native character set
    /// specified by the value of literal-1 and literal-3 are assigned to the same ordinal position … in the character
    /// code set</i>" — and restricts a reference to literal-1 ALONE only for SYMBOLIC CHARACTERS, so every other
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

/// <summary>What ISO §2023:13.18.13.4 GR1/GR6 conversion a coded character set asks of the storage medium — the
/// four states a CODE-SET clause can be in, decided once by <see cref="CodedCharacterSet.Medium"/>.</summary>
public enum CodeSetMedium
{
    /// <summary>The set's correspondence with the native character set is the IDENTITY over the WHOLE one-byte
    /// record channel (NATIVE, UTF-16), so GR6's replacement is a no-op and the record crosses the boundary
    /// byte-exactly. No conversion is emitted; the file character set's own screen refuses what the channel
    /// cannot carry.</summary>
    Identity,

    /// <summary>The set is a single-byte code whose correspondence with the native set this processor realizes:
    /// GR6 a replaces each medium code unit with its native character on input, GR6 b the reverse on output,
    /// through <see cref="CodedCharacterSet.MediumCorrespondence"/> — a translated code (EBCDIC), or the identity
    /// over FEWER characters than the channel holds (ISO/IEC 646: STANDARD-1, STANDARD-2, ASCII), which the
    /// connector needs so an output statement can refuse a character outside the set.</summary>
    Translated,

    /// <summary>The set is UCS-4 or UTF-8 (<see cref="CodedCharacterSet.NationalMedium"/>): its characters are the native national ones, each
    /// coded in another number of bytes, so a record converted whole has another size on the medium (§2023:13.18.43.4 GR2).</summary>
    National,

    /// <summary>The set names a medium representation this processor does not provide — Annex A §2023:A.3 item 27,
    /// "<i>The CODE-SET clause is dependent upon a device capable of supporting the specified code</i>". Refused
    /// loudly (COBOL1672), never silently treated as the identity.</summary>
    NotProvided,
}

/// <summary>
/// ⛔ THE COMPARISON CLASS that selects WHICH collating sequence applies to an operand — the ONE place the rule is
/// written down. ISO §2023:8.8.4.2 gives one comparison clause per class and only two of them consult a sequence:
/// §2023:8.8.4.2.7 (alphanumeric — the alphanumeric sequence), §2023:8.8.4.2.9 (national — "the collating sequence of
/// characters specified for the current national program collating sequence"), §2023:8.8.4.2.8 (boolean — "a comparison
/// of their boolean value, regardless of their usage", never collated) and §2023:8.8.4.2.4 (numeric — algebraic, never
/// collated). §2023:14.9.40.4 GR5 / §2023:14.9.24.4 GR5 say the same thing for SORT/MERGE keys in one sentence: "The
/// alphanumeric collating sequence that applies to the comparison of key data items of class alphabetic and class
/// alphanumeric, and the national collating sequence that applies to the comparison of key data items of class
/// national, are each separately determined …".
/// <para>Every consumer picks its own RENDERING from this one classification — the relation-condition renderer's
/// trailing <c>__COLLATE</c>/<c>__COLLATE_NAT</c> argument, the table sort's comparer argument, the file sort's
/// runtime key descriptor — but none of them re-decides which class an operand IS (a SORT key
/// comparator without a national arm, or one that gives boolean keys the alphanumeric weights, would misorder them).</para>
/// </summary>
public enum CollatingClass
{
    /// <summary>Class alphabetic / alphanumeric (and the edited categories, which compare as alphanumeric), plus
    /// every ordinary GROUP operand — §2023:8.8.4.2.1 "For comparison, an alphanumeric group item shall be treated as an
    /// elementary alphanumeric data item. A class alphabetic operand shall be treated as though it were an operand
    /// of class alphanumeric." (⛔ NOT §2023:8.8.4.2.3 SR2: SR2 is the identifier-CLASS syntax
    /// rule and says nothing about groups.)
    /// </summary>
    Alphanumeric,

    /// <summary>Class national (§2023:8.8.4.2.9) — including a national GROUP, which operates as an elementary item of
    /// PICTURE N(m) (§2023:13.18.29.4 GR2b).</summary>
    National,

    /// <summary>Class boolean (§2023:8.8.4.2.8) — including a bit GROUP (§2023:13.18.29.4 GR1b).</summary>
    Boolean,

    /// <summary>Class numeric (§2023:8.8.4.2.4) — algebraic comparison by value, regardless of usage.</summary>
    Numeric,
}

/// <summary>The classifiers for <see cref="CollatingClass"/>, asked once so no consumer re-decides them.
/// <para>⛔ THERE ARE TWO QUESTIONS HERE AND THEY ARE NOT THE SAME QUESTION. <see cref="Of(PicCategory?)"/> answers
/// the ONE-OPERAND question — "what class is this SORT/MERGE KEY, and which of §2023:14.9.40.4 GR5 / §2023:14.9.24.4 GR5's
/// two separately-determined sequences does it take?", where a key of class numeric takes NEITHER.
/// <see cref="ForComparison"/> answers the TWO-OPERAND question — "which of §2023:8.8.4.2's per-class comparison rules
/// does this relation select?", where §2023:8.8.4.2.5 makes a numeric integer operand compared with an ALPHANUMERIC
/// operand an alphanumeric comparison that §2023:8.8.4.2.7 collates. Folding the comparison question onto the SORT-key
/// classifier dropped the program collating sequence from every <c>numeric-item &lt; SPACE</c> relation and turned
/// NIST NC215A's SEQ-TEST-GF-6/-7 from PASS to FAIL*.</para></summary>
public static class CollatingSelection
{
    /// <summary>⛔ THE ONE data-CATEGORY reading of a bound relation operand — literals carry their own tag
    /// (<see cref="Bound.BoundStringLiteral.Category"/>); a reference-modified field is the unique item of its
    /// inner's class view (alphanumeric for the classic categories, ISO §2023:8.4.3.3.4 GR6 — but national/boolean ref-mod
    /// stays national/boolean, GR1/GR5a); a plain field asks <c>DataItem.OperandPic</c>, never raw <c>Pic</c>, so a
    /// bit / national GROUP answers as the elementary item §2023:13.18.29.4 GR1b/GR2b makes it; null only for the
    /// genuinely context-dependent shapes (a figurative, whose category §2023:8.3.3.6.4 GR1 takes from its context;
    /// an error operand).
    /// <para>It is named here rather than in the renderer because the BINDER asks it too: §2023:14.9.13.3 SR3 admits a
    /// range's <c>IN alphabet-name-1</c> phrase only "when the literals or identifiers specified in the THROUGH
    /// phrase are of class alphabetic, alphanumeric, or national", and chooses the alphabet's own class from the
    /// same reading. Two copies of a category reader is precisely the shape that handed a GROUP-USAGE NATIONAL
    /// operand the alphanumeric weight table twice already.</para>
    /// <para>⛔ ONE COPY ONLY, HERE. This name is the body of the OTHER category reader
    /// (<see cref="IntrinsicResultType.OperandCategory"/>), which is total and declares itself the single definition, so a
    /// shape added there is seen here. A second switch (literal / ref-mod / field arms, plus a STRING-ONLY arm for a function
    /// result) answers null for every shape it does not carry, which <see cref="ForComparison"/> reads as the ALPHANUMERIC
    /// arm. That is harmless for a RELATION (a numeric operand against an alphanumeric one IS an alphanumeric comparison,
    /// §2023:8.8.4.2.5, and two numeric operands never reach the string branch) and NOT harmless for the question a BINDER
    /// asks of a THROUGH range, where §2023:14.7.8's GR1 / GR2 split IS the range's class: an arithmetic-expression-ended
    /// range (numeric by §2023:8.8.1.1) would answer ALPHANUMERIC, so <c>EVALUATE N WHEN A + 1 THRU B + 2 IN AL</c> would
    /// sail past SR3 and be evaluated as a STRING range.</para>
    /// <para>⛔ ONE ARM IS THIS READER'S OWN, AND IT IS THE CLASS: a comparison is collated by
    /// CLASS — §2023:8.8.4.2.9 compares "an operand of class national" under "the current national program collating
    /// sequence" — and Table 2 (§2023:8.5.2.1) puts a numeric-edited item "if usage is national" in class NATIONAL
    /// while its category stays numeric-edited, which the shared category reader keeps answering for the
    /// category-worded rules. So that one operand answers National here; before, two <c>PIC Z9 USAGE NATIONAL</c>
    /// items were compared under the ALPHANUMERIC program collating sequence.</para></summary>
    public static PicCategory? OperandCategory(Bound.BoundOperand o) =>
        IntrinsicResultType.OperandCategory(o) is var category
            && category is PicCategory.NumericEdited
            && IntrinsicArgumentRules.ClassOf(o) is CobolClass.NumericEditedNational
            ? PicCategory.National
            : category;

    /// <summary>⛔ THE §2023:14.7.8 CLASS OF A THROUGH RANGE, asked of BOTH ends at once and written down ONCE for the
    /// two clauses that print the phrase — "This specification applies to THROUGH phrases specified in the VALUE
    /// clause and the EVALUATE statement" (§2023:14.7.8 opening sentence), so one sentence governs both and one
    /// function answers for both.
    /// <para>The pair has ONE class to have: §2023:14.9.13.3 SR4 — "The two operands in a range-expression shall be of
    /// the same class and shall not be of class boolean, message-tag, object, or pointer" — and the same-class
    /// rule is §2023:13.18.63.3's in the VALUE clause, where both ends are literals of the conditional variable's own
    /// category. Asking <see cref="ForComparison"/> over both ends rather than classifying one of them is the
    /// rule: a comparison class is a property of the PAIR.</para></summary>
    public static CollatingClass ThroughRangeClass(Bound.BoundOperand low, Bound.BoundOperand high) =>
        ForComparison(OperandCategory(low), OperandCategory(high));

    /// <summary>⛔ WHICH OF §2023:14.7.8'S TWO RULES GOVERNS A THROUGH RANGE, in ONE place for every site that asks —
    /// true when the range is §2023:14.7.8 GR2's ("When the range of values is defined by alphanumeric or national
    /// literals, the range of values depends on the collating sequence used for evaluation of the range"), false
    /// when it is GR1's ("When the range of values is defined by numeric literals, the range of values
    /// includes literal-1, literal-2, and all algebraic values between literal-1 and literal-2" — algebraic, no
    /// sequence, and NO exception condition).
    /// <para>⛔ THE ANSWER IS THE RANGE'S CLASS, NOT ITS OPERANDS' WRITTEN FORM. GR2 names
    /// "literal-1"/"literal-2" because §2023:14.7.8 introduces the phrase with "A THROUGH phrase specifies a range of
    /// values, literal-1 through literal-2"; EVALUATE's range-expression has no literal-1 or literal-2 at all
    /// (§2023:14.9.13.2 prints literal-3/identifier-3/arithmetic-expression-3 THROUGH literal-4/identifier-4/
    /// arithmetic-expression-4), and §2023:14.9.13.3 SR3 — a rule about THIS phrase — says "the literals <b>or
    /// identifiers</b> specified in the THROUGH phrase are of class alphabetic, alphanumeric, or national".
    /// Reading GR2's "literals" as a restriction on the OPERAND FORM would therefore make the whole of GR2
    /// — its collating sequence, its IN alphabet-name sentence and its exception alike — inapplicable to every
    /// EVALUATE range, which is not a reading anything in the standard supports and is not the reading the
    /// alphabet arm of this compiler already takes.</para>
    /// <para>THREE CALLERS, ONE RULE: the EVALUATE range's EC gate, the level-88 VALUE range's EC gate, and
    /// <c>SpecialNamesBinder.TryResolveRangeAlphabet</c>'s §2023:14.9.13.3 SR3 / §2023:13.18.63.3 SR31 screen. Before this they
    /// were three separately-written tests and two of them disagreed — the EVALUATE gate demanded a
    /// string-LITERAL pair while the level-88 gate asked the class, so <c>88 X VALUE "M" THRU "A"</c> raised
    /// EC-RANGE-INVALID and <c>EVALUATE X WHEN WS-M THRU WS-A</c> over the identical values raised nothing
    /// (measured on 861b6387).</para></summary>
    public static bool IsCollatedThroughRange(CollatingClass rangeClass) =>
        rangeClass is CollatingClass.Alphanumeric or CollatingClass.National;

    /// <summary>The SORT/MERGE KEY class of an operand described by <paramref name="operandPic"/> — which shall be
    /// the item's OPERAND picture (<c>DataItem.OperandPic</c>: its own PICTURE for an elementary item, the
    /// §2023:13.18.29.4 GR1b/GR2b as-if PICTURE for a bit / national group), never <c>Pic</c> guarded by
    /// <c>IsGroup</c>. A null picture is an ordinary (alphanumeric) group — §2023:8.8.4.2.1 "For comparison, an
    /// alphanumeric group item shall be treated as an elementary alphanumeric data item".</summary>
    public static CollatingClass Of(PicInfo? operandPic) => Of(operandPic?.Category);

    /// <summary>The SORT/MERGE KEY class keyed directly on a category. ⛔ NOT the comparison-class rule: a relation
    /// condition has TWO operands and its rule is chosen from BOTH — call <see cref="ForComparison"/> there.
    /// §2023:14.9.40.4 GR5 / §2023:14.9.24.4 GR5 name a sequence for keys of class alphabetic/alphanumeric and for keys of
    /// class national only, so a numeric key answers <see cref="CollatingClass.Numeric"/> = no sequence.</summary>
    public static CollatingClass Of(PicCategory? category) => category switch
    {
        PicCategory.National => CollatingClass.National,
        PicCategory.Boolean => CollatingClass.Boolean,
        PicCategory.Numeric => CollatingClass.Numeric,
        _ => CollatingClass.Alphanumeric,
    };

    /// <summary>⛔ THE COMPARISON-CLASS RULE, written down ONCE: which of ISO §2023:8.8.4.2's per-class comparison
    /// clauses a relation condition selects, given the categories of BOTH operands (null = an ordinary alphanumeric
    /// group or a category-less operand). Every relation-condition surface — the direct relation, the figurative
    /// relation, the level-88 membership test and the EVALUATE THRU range — asks THIS, so none of them can decide
    /// half a comparison from one operand.
    /// <para>Both arguments shall be OPERAND categories (<c>DataItem.OperandPic</c>'s, so a bit / national GROUP
    /// answers as the elementary item §2023:13.18.29.4 GR1b/GR2b makes it); a figurative constant has no category of its
    /// own and takes its context's (§2023:8.3.3.6.4 GR1).</para>
    /// <para>The categories §2023:8.8.4.2.14/.15/.16 govern — message-tag, object and pointer — never reach here: those
    /// relations are reference-IDENTITY comparisons with no sequence of any kind, and the relation renderer returns
    /// them before any category is classified (pinned by <c>CollatingComparisonClassDriftTests</c>).</para></summary>
    /// <param name="left">The subject operand's category (§2023:8.8.4.2.1 — "The first operand is called the subject").</param>
    /// <param name="right">The object operand's category. The rule is symmetric; both orders answer alike.</param>
    public static CollatingClass ForComparison(PicCategory? left, PicCategory? right)
    {
        // §2023:8.8.4.2.8 — a boolean comparison is "a comparison of their boolean value, regardless of their usage":
        // NO sequence, and the shorter operand is boolean-zero extended. §2023:8.8.4.2.1 GR4 defines the comparison
        // only for TWO class-boolean operands and a class mix is bind-rejected (COBOL0844), so either side
        // answering boolean settles it. First, because an alphanumeric weight table that reorders '0' and '1'
        // would otherwise invert a boolean test over the D-B1 character substrate.
        if (left is PicCategory.Boolean || right is PicCategory.Boolean) return CollatingClass.Boolean;
        // §2023:8.8.4.2.9 — a national comparison is made "with respect to the collating sequence of characters
        // specified for the current national program collating sequence". BOTH mixed forms land here: §2023:8.8.4.2.6
        // converts a class-alphanumeric operand to national and then compares "by the rules for comparison of two
        // operands of class national", and §2023:8.8.4.2.5 moves a numeric integer operand to an item "of the same
        // class and usage as the alphanumeric or national operand". So one national operand makes the comparison
        // national (§2023:8.8.4.2.1 items 5, 6 and 7).
        if (left is PicCategory.National || right is PicCategory.National) return CollatingClass.National;
        // §2023:8.8.4.2.4 — ONLY when BOTH operands are class numeric is the comparison algebraic ("a comparison is
        // made with respect to the algebraic value of the operands regardless of the manner in which their usage
        // is described") and therefore sequence-free. ⛔ ONE numeric operand does NOT make a numeric comparison:
        // that is §2023:8.8.4.2.5's case and it falls through to the alphanumeric arm below.
        if (left is PicCategory.Numeric && right is PicCategory.Numeric) return CollatingClass.Numeric;
        // §2023:8.8.4.2.7 — everything else is an alphanumeric comparison, "made with respect to the collating sequence
        // of characters specified for the current alphanumeric program collating sequence": two alphanumeric
        // operands (§2023:8.8.4.2.1 GR3), the §2023:8.8.4.2.1 normalizations (an alphanumeric GROUP and a class
        // alphabetic operand are "treated as" elementary alphanumeric — a null category is that group), the edited
        // categories (§2023:8.8.4.2.1 NOTE — "All comparisons involving numeric-edited data items are alphanumeric or
        // national comparisons"), and §2023:8.8.4.2.5's numeric integer against an alphanumeric operand, which is
        // "treated as though it were moved … to an elementary data item … of the same class and usage as the
        // alphanumeric … operand" and then compared "by the rules for comparison of that alphanumeric … item".
        return CollatingClass.Alphanumeric;
    }
}

/// <summary>
/// The PAIR of collating sequences one SORT/MERGE statement resolves (ISO §2023:14.9.40.4 GR5 / §2023:14.9.24.4 GR5 — the two
/// are "each separately determined", in this order of precedence: a) the statement's COLLATING SEQUENCE phrase,
/// alphabet-name-1 for keys of class alphabetic and alphanumeric and alphabet-name-2 for keys of class national;
/// b) the program collating sequences). Either half is null for the native order of its class, and the two are
/// independent — a statement may name one, both or neither.
/// </summary>
/// <param name="Alphanumeric">The GR5-resolved sequence for keys of class alphabetic and alphanumeric (and for
/// ordinary group keys, §2023:8.8.4.2.1 — "an alphanumeric group item shall be treated as an elementary alphanumeric
/// data item").</param>
/// <param name="National">The GR5-resolved sequence for keys of class national.</param>
public sealed record SortCollation(AlphabetDef? Alphanumeric, AlphabetDef? National)
{
    /// <summary>Both halves native — no carrier is emitted for either.</summary>
    public static SortCollation Native { get; } = new(null, null);
}

/// <summary>
/// One per-runtime-module carrier for a collating sequence a THROUGH range's <c>IN alphabet-name-1</c> phrase names
/// (ISO §2023:14.7.8 GR2). It is made by <c>SpecialNamesBinder.TryResolveRangeAlphabet</c> when the phrase resolves, and
/// the range's node carries its identity (<see cref="Id"/>: <c>BoundRangeMembership.Collation</c>,
/// <c>Condition88.Collation</c>); its field is declared by <c>ObjectComputerEmit</c> in the type of the unit that
/// made it, and a contained program that renders the node reaches it through that type (<c>Lowering.Emit.RangeCollationFields</c>;
/// docs/rearchitecture/DESIGN-listing.md section 6.7.1, "Step 6b, slice 4": the renderer does not look the alphabet-NAME up in a
/// table of its own, a lookup by name outside the symbol table).
/// </summary>
/// <param name="Id">The identity the range's node carries; its name is alphabet-name-1 as first written.</param>
/// <param name="Table">The non-identity collating table, or null for the LOCALE arm / an identity alphabet.</param>
/// <param name="Locale">The LOCALE arm, or null for a table / an identity alphabet.</param>
/// <param name="National">True when the alphabet is an <c>ALPHABET … FOR NATIONAL</c> one — it becomes a
/// <c>NationalCollation</c> rather than an <c>AlphanumericCollation</c>.</param>
public sealed record RangeCollationCarrier(RangeCollationId Id, CollatingTable? Table,
    LocaleCollatingSpec? Locale, bool National)
{
    /// <summary>True when THIS carrier owns its field's declaration (<see cref="RangeCollationSequence.Own"/>). False for an identity
    /// alphabet (no field) and for one that IS the program collating sequence, whose field is already declared: the carrier still
    /// exists so the range's node names the sequence its phrase chose.</summary>
    public bool Declare => Id.Sequence is RangeCollationSequence.Own;
}
