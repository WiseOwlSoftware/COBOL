// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// The one literal-phrase collating-sequence / coded-character-set model (ISO §2023:12.3.6 PROGRAM COLLATING
/// SEQUENCE; §2023:12.3.7.2 ALPHABET; §2023:12.3.7.4 GR7k, for the ALPHANUMERIC arm and the <c>FOR NATIONAL</c> arm
/// alike. GR7 k states one set of six sub-rules "where the native coded character set is the type of coded
/// character set or collating sequence being defined, either alphanumeric or national", and both native sets are
/// the 65,536 UTF-16 code units in this implementation (<c>docs/conformance</c> DOC-A.1-188), so one table shape serves both.
/// <para>Sparse by design: only the specified characters are tabulated; every unspecified character takes a
/// distinct ascending position above the highest specified one, in native relative order (GR7 k3), which the
/// runtime computes arithmetically (<c>WiseOwl.Cobol.Runtime.Values.Text.LiteralPhraseCollation</c>). The table width is the
/// whole repertoire. A 256-entry table that masked every operand with <c>&amp; 0xFF</c> would be wrong:
/// <c>ALPHABET A IS 305 THRU 300</c> (legal source naming U+012B..U+0130) would silently reverse <c>'+'</c>…
/// <c>'0'</c>.</para>
/// <para>Built once per alphabet by the SPECIAL-NAMES binder; an identity sequence (NATIVE / STANDARD-1 /
/// STANDARD-2 / UCS-4 / the ASCII code-name) normalizes to "no table" at the PCS resolution so the native fast
/// path costs nothing.</para>
/// <para>This shape is not only the literal phrase's. An implementor code-name (§2023:12.3.7.4 GR7 i/j,
/// <c>ImplementorCodeNames</c>) uses the same record and the same <see cref="Build"/>: the EBCDIC row tabulates
/// the 256 native characters its code page spells at the positions the page gives them, and every native
/// character the page does not spell takes GR7 k3's tail position, which this implementation adopts as its GR7 i
/// specification. That is why the sparse shape earns its keep, a dense table would have been 65 536 wide for a
/// 256-character code.</para>
/// </summary>
/// <param name="Codes">The specified characters, sorted ascending by code (the runtime's lookup key).</param>
/// <param name="Positions">Parallel to <paramref name="Codes"/>: each specified character's 0-based collating
/// position. ALSO members share one position (§2023:12.3.7.4 GR7 k6).</param>
/// <param name="RepByPos">Indexed by position 0..<paramref name="NextFree"/>−1: the first character defined at
/// that position, in source order, literal-1 of an ALSO group (§2023:15.15.4 RV2 / §2023:15.16.4 RV2's "first character
/// defined" / GR7 k6, the CHAR representative, which is the first character defined,
/// not the lowest-coded member).</param>
/// <param name="NextFree">The first position after the specified block (= the number of distinct positions it
/// occupies; ALSO groups make it smaller than <c>Codes.Length</c>). Unspecified character <c>c</c> takes position
/// <c>NextFree + (c − |specified codes &lt; c|)</c> (GR7 k3), giving the sequence
/// <c>NextFree + (0x10000 − Codes.Length)</c> positions, the §2023:15.15.3 AR2 domain bound.</param>
/// <param name="HighValue">The runtime HIGH-VALUE character under this sequence (§2023:12.3.7.4 GR8 + §2023:8.3.3.6.4 GR6/7):
/// the character at the highest position; a tie (an ALSO group at the top) takes the last character specified.
/// Both classes compute it over the whole 65,536-unit repertoire.</param>
/// <param name="LowValue">The runtime LOW-VALUE character (§2023:12.3.7.4 GR9): lowest position; tie takes the first
/// character specified.</param>
public sealed record CollatingTable(ushort[] Codes, ushort[] Positions, ushort[] RepByPos, int NextFree,
    char HighValue, char LowValue)
{
    /// <summary>The number of characters in the native character set of either class (the 65,536 UTF-16
    /// code units), §2023:12.3.7.3 SR14 b1/c1's ordinal bound, SR14 b4/c4's count bound, and GR7 k3's tail size.
    /// The runtime twin is <c>WiseOwl.Cobol.Runtime.Values.Text.LiteralPhraseCollation.Repertoire</c>.</summary>
    public const int Repertoire = 0x10000;

    /// <summary>The one builder of a sparse table from a finished position assignment: the array shaping and
    /// the §2023:12.3.7.4 GR8/GR9 extremes written down once, for the literal-phrase arm (GR7 k, the SPECIAL-NAMES
    /// binder walking the clause's operands) and the implementor code-name arm (GR7 i/j,
    /// <c>ImplementorCodeNames</c> walking a code page) alike. Neither caller re-derives HIGH-VALUE or
    /// LOW-VALUE.</summary>
    /// <param name="pos">Every specified character and its 0-based collating position.</param>
    /// <param name="specOrder">The specified characters in the order the definition gives them, GR8's "<i>the
    /// last character specified</i>" and GR9's "<i>the first character specified</i>" tie rules read this.</param>
    /// <param name="repByPos">Per position 0…<paramref name="nextFree"/>−1, the first character defined there
    /// (§2023:12.3.7.4 GR7 k6 / §2023:15.15.4 RV2, an ALSO group's literal-1).</param>
    /// <param name="nextFree">The first position after the specified block.</param>
    /// <remarks>positions and counts are <see cref="int"/> here, and only the stored arrays are 16-bit. A position is 0 … <see cref="Repertoire"/> − 1, which a <see cref="ushort"/> holds; the COUNT of
    /// positions is 0 … <see cref="Repertoire"/>, which it does not. An alphabet that specifies every native
    /// character (legal, since §2023:12.3.7.3 SR14 b4/c4 bound the count by the native set's size, "<i>shall not
    /// exceed</i>") has <paramref name="nextFree"/> = 65,536, and a count held in a
    /// <see cref="ushort"/> would wrap to 0: the table would then claim no specified block at all, so CHAR/ORD would read
    /// the wrong characters and every ordinal of its coded character set would "not exist". The invariants are
    /// asserted, not assumed, so a builder that miscounts fails here rather than in a user's program.</remarks>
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

    /// <summary>This table as a live <see cref="WiseOwl.Cobol.Runtime.Values.Text.CobolCollation"/>: the same runtime carrier
    /// class the generated program gets (<c>CollationEmit.Node</c> emits its construction; this
    /// materializes it in the compiler's own process), so a compile-time question about the ordering this
    /// sequence gives is answered by the one §2023:12.3.7.4 GR7 k weighting and the one §2023:8.8.4.2.7 comparison, never
    /// by a second copy of either.
    /// <para>Asked by the §2023:13.18.63.3 SR27b screen: "<i>when literal-2 is of class alphanumeric
    /// or national, and the runtime collating sequence is known, the value of literal-4 shall not be equal to the
    /// value of any literal-2 or any value in the range of any occurrence of literal-2 through literal-3,
    /// inclusive</i>", a rule the compiler can only enforce by ordering the literals itself.</para>
    /// <para>Deliberately not memoized: <see cref="CollatingTable"/> is a record, so a cache field would
    /// join its synthesized value equality and make two identical tables unequal. The carrier's constructor
    /// builds a weight block, so a caller keeps the result in a local for a whole screen rather than asking
    /// per comparison.</para>
    /// <para>A LOCALE sequence has no table and is deliberately NOT reachable here: §2023:13.18.63.3 SR26's NOTE
    /// puts it on the other side of the rule ("<i>The runtime collating sequence is unknown when the collating
    /// sequence is defined by a locale or the collating sequence is otherwise determined at runtime</i>"), so the
    /// caller drops the screen rather than inventing an ordering.</para></summary>
    /// <param name="national">Which runtime arm, the two differ only in identity and their GR8/GR9 defaults,
    /// both of which this table supplies explicitly, so the ordering is the same either way.</param>
    public WiseOwl.Cobol.Runtime.Values.Text.CobolCollation Collation(bool national) =>
        national
            ? new WiseOwl.Cobol.Runtime.Values.Text.NationalCollation(Codes, Positions, RepByPos, NextFree, HighValue, LowValue)
            : new WiseOwl.Cobol.Runtime.Values.Text.AlphanumericCollation(Codes, Positions, RepByPos, NextFree, HighValue, LowValue);

    /// <summary>The §2023:12.3.7.4 GR8/GR9 extremes of a non-identity sequence: the characters at the highest and
    /// lowest positions, a tie going to the last (GR8) / first (GR9) character specified.
    /// <para>The low end is common to both classes: position 0 belongs to the first character specified, and a
    /// position-0 ALSO tie resolves to that same character.</para>
    /// <para>The high end is the same rule for both classes, over the one native repertoire (the 65,536 UTF-16 code
    /// units; the alphanumeric class is not limited to Latin-1).
    /// Unspecified characters sit above every specified one (GR7 k3), so GR8's character is the largest unspecified
    /// code unit: U+FFFF unless the definition specified it. A 256-entry single-byte code-name page (EBCDIC)
    /// specifies only U+0000-U+00FF, so its HIGH-VALUE is U+FFFF too, which crosses a byte medium as 0xFF by the
    /// storage-byte law (<c>WiseOwl.Cobol.Runtime.Values.Text.StorageByte</c>). Only a definition that specifies every code unit
    /// falls through to GR8's own tie rule over the specified positions.</para></summary>
    private static (char High, char Low) Extremes(Dictionary<char, int> pos, List<char> specOrder,
        ushort[] positions)
    {
        char low = specOrder[0];
        char high = WiseOwl.Cobol.Runtime.Values.Text.NativeCollatingSequence.HighValue;
        while (pos.ContainsKey(high) && high > WiseOwl.Cobol.Runtime.Values.Text.NativeCollatingSequence.LowValue) high--;
        if (pos.ContainsKey(high))               // the whole block is specified: GR8's tie rule over it
        {
            ushort maxPos = positions.Max();
            foreach (char c in specOrder) if (pos[c] == maxPos) high = c;      // tie → last specified (GR8)
        }
        return (high, low);
    }
}
