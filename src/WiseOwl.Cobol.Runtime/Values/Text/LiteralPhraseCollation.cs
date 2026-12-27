// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.Values.Text;

/// <summary>
/// The one implementation of ISO §2023:12.3.7.4 GR7 k (an <c>ALPHABET</c> literal phrase's collating sequence and
/// coded character set) over a native character set of 65,536 characters (the UTF-16 code units: the native
/// ALPHANUMERIC repertoire and, per D-N1/§2023:8.5.1.4, the native NATIONAL one alike). Both classes' sequences obey
/// the same six sub-rules, so both classes' carriers are this class; <see cref="AlphanumericCollation"/> and
/// <see cref="NationalCollation"/> are its two named arms and add nothing but their identity and their
/// §2023:12.3.7.4 GR8/GR9 defaults.
/// <para>Why it is sparse. The clause positions the characters it names; everything else follows in native
/// relative order (GR7 k3). Tabulating only the named characters keeps the emitted carrier proportional to the
/// SOURCE (a dense 65,536-entry array would be emitted into every generated program for a handful of remapped
/// characters) while still admitting any character of the repertoire. A dense alphanumeric arm
/// over a 256-entry Latin-1 block would mask every operand with <c>&amp; 0xFF</c>, so <c>ALPHABET A IS 305 THRU
/// 300</c> (legal source naming U+012B..U+0130) would silently reverse <c>'+'</c>…<c>'0'</c>.</para>
/// <para>Why there is still an O(1) fast path. <see cref="Weight"/> is on the comparison hot path (every
/// relation under a PROGRAM COLLATING SEQUENCE, every SORT/MERGE key character, every indexed-key compare), so a
/// binary search per character would be a real cost. The constructor materializes <c>_fast</c> (the weight of
/// every code unit from 0 through the highest specified one) from the sparse arrays, and above that block every
/// code unit is unspecified, so its weight is the closed form <c>NextFree + (c − |specified|)</c>. That is a
/// cache of the one rule, never a second rule: <c>_fast</c> is filled by the same GR7 k3 arithmetic the closed
/// form uses. A typical alphabet names only Latin-1 characters, so <c>_fast</c> is 256 ints.</para>
/// </summary>
[GeneratedCodeCallable]
public abstract class LiteralPhraseCollation : CobolCollation
{
    /// <summary>The number of characters in the native character set (D-N1: the 65,536 UTF-16 code units, for
    /// the alphanumeric and the national repertoire alike, §2023:12.3.7.3 SR14 b1/c1's ordinal bound and SR14 b4/c4's
    /// character-count bound, and the divisor of GR7 k3's tail).</summary>
    public const int Repertoire = 0x10000;

    private readonly ushort[] _codes;      // the specified code units, sorted ascending by code (the search key)
    private readonly ushort[] _repByPos;   // per specified position: the first character defined there (§2023:15.15.4 RV2 / §2023:15.16.4 RV2)
    private readonly int _nextFree;        // the first position after the specified block (§2023:12.3.7.4 GR7 k3)
    private readonly int[] _fast;          // code → weight, for every code up to the highest specified one (the cache)

    /// <param name="codes">The specified code units, ascending.</param>
    /// <param name="positions">Parallel to <paramref name="codes"/>: 0-based collating positions.</param>
    /// <param name="repByPos">Per position 0..<paramref name="nextFree"/>−1: the first character defined there.</param>
    /// <param name="nextFree">The first position after the specified block.</param>
    /// <param name="highValue">The sequence's HIGH-VALUE character (§2023:12.3.7.4 GR8, computed by the binder, which
    /// alone knows the source order the GR8 tie rule needs).</param>
    /// <param name="lowValue">The sequence's LOW-VALUE character (§2023:12.3.7.4 GR9).</param>
    protected LiteralPhraseCollation(ushort[] codes, ushort[] positions, ushort[] repByPos, int nextFree,
        char highValue, char lowValue)
    {
        _codes = codes;
        _repByPos = repByPos;
        _nextFree = nextFree;
        HighValue = highValue;
        LowValue = lowValue;

        // The cache: every code unit from 0 through the highest specified one. Below the block a code is either
        // tabulated (its position) or unspecified (GR7 k3: NextFree + the count of unspecified codes below it).
        int blockLength = codes.Length == 0 ? 0 : codes[^1] + 1;
        _fast = new int[blockLength];
        for (int c = 0, i = 0, unspecified = 0; c < blockLength; c++)
        {
            if (i < codes.Length && codes[i] == c) _fast[c] = positions[i++];
            else _fast[c] = nextFree + unspecified++;
        }
    }

    /// <summary>The values that <paramref name="runs"/> states. A THROUGH phrase gives adjacent characters adjacent positions, so a table that a
    /// compiled program constructs is written as runs, and its size follows the ALPHABET clause and not the number of characters the clause covers.</summary>
    /// <param name="runs">Three numbers for each run: its first value, what each further value adds to the one before, and how many values it has.</param>
    [GeneratedCodeCallable]
    public static ushort[] Values(params int[] runs)
    {
        ArgumentNullException.ThrowIfNull(runs);
        int count = 0;
        for (int r = 0; r < runs.Length; r += 3) count += runs[r + 2];
        var values = new ushort[count];
        for (int r = 0, at = 0; r < runs.Length; r += 3)
            for (int i = 0; i < runs[r + 2]; i++) values[at++] = (ushort)(runs[r] + i * runs[r + 1]);
        return values;
    }

    /// <inheritdoc/>
    public override char HighValue { get; }

    /// <inheritdoc/>
    public override char LowValue { get; }

    /// <summary>
    /// Compare two values under this sequence (ISO §2023:8.8.4.2.7 for the alphanumeric arm, "with respect to the
    /// collating sequence of characters specified for the current alphanumeric program collating sequence", and
    /// §2023:8.8.4.2.9 for the national one): the shorter operand space-extends on the right (§2023:8.8.4.2.1, the pad
    /// SPACE itself weighs through the sequence), and the first position whose weights differ decides.
    /// </summary>
    /// <param name="left">The characters of the first operand; null counts as empty.</param>
    /// <param name="right">The characters of the second operand; null counts as empty.</param>
    public override int Compare(string? left, string? right) => CompareByKeys(left, right);

    /// <summary><see cref="Compare"/> over spans: a table sequence has no key to build, so the comparison is the same one, and a
    /// consumer that decodes its operands into a buffer makes no string for them.</summary>
    internal override int CompareByKeys(ReadOnlySpan<char> left, ReadOnlySpan<char> right)
    {
        int n = Math.Max(left.Length, right.Length);
        for (int i = 0; i < n; i++)
        {
            int a = Weight(i < left.Length ? left[i] : ' ');
            int b = Weight(i < right.Length ? right[i] : ' ');
            if (a != b) return a < b ? -1 : 1;
        }
        return 0;
    }

    /// <summary>The standard comparison of §2023:8.8.4.2.7 GR1: <see cref="Compare"/> above, position by position.</summary>
    internal override bool UsesStandardComparison => true;

    /// <summary>The total number of collating positions: the specified block plus one distinct position per
    /// unspecified character (ISO §2023:12.3.7.4 GR7 k3, never a shared bucket). Under an ALSO collapse the block has
    /// fewer positions than characters, so this is smaller than <see cref="Repertoire"/>.</summary>
    public override int PositionCount => _nextFree + (Repertoire - _codes.Length);

    /// <summary>The 0-based collating position of <paramref name="c"/>, the ORD arithmetic (§2023:15.70.4 RV1/r2): a
    /// specified character's tabulated position, else <c>NextFree + (c − |specified codes below c|)</c>, the
    /// §2023:12.3.7.4 GR7 k3 ascending-native-order placement above the specified block. Above the cached block every
    /// specified code is below <paramref name="c"/>, so the count is the whole specified set.</summary>
    /// <param name="c">The character.</param>
    public override int Weight(char c) => c < _fast.Length ? _fast[c] : _nextFree + (c - _codes.Length);

    /// <summary>The character at 0-based <paramref name="position"/>, the CHAR / CHAR-NATIONAL inverse
    /// (§2023:15.15.4 RV2 / §2023:15.16.4 RV2): a specified position returns the first character defined for it (source
    /// order, literal-1 of an ALSO group, GR7 k6); an unspecified position returns the rank-th unspecified code
    /// unit in ascending code order (GR7 k3). Returns −1 outside the sequence. Exact inverse of
    /// <see cref="Weight"/> by construction.</summary>
    /// <param name="position">The 0-based position in the sequence.</param>
    public override int CharAt(long position)
    {
        if (position < 0 || position >= PositionCount) return -1;
        if (position < _nextFree) return _repByPos[position];
        long rank = position - _nextFree;         // rank among the unspecified code units, ascending
        int prev = -1;
        for (int i = 0; i <= _codes.Length; i++)
        {
            int next = i < _codes.Length ? _codes[i] : Repertoire;
            int gap = next - prev - 1;             // unspecified code units strictly between prev and next
            if (rank < gap) return prev + 1 + (int)rank;
            rank -= gap;
            prev = next;
        }
        return -1;                                 // unreachable: PositionCount bounds the walk
    }
}
