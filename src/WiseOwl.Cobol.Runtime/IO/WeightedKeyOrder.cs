// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Store;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>The WEIGHTED key order: the channel bytes decoded to the native character set — the medium's one byte per
/// character position, then the CODE-SET conversion's input rule (§2023:13.18.13.4 GR6a), then the storage-byte law
/// (<see cref="FileCharacterSet.FromChannel"/>) — and compared under the key's collating sequence (§2023:12.4.5.7.4) exactly as
/// <c>IndexedConnector.KeyCompare</c> compares today: native ordinal with no sequence; a locale sequence through its
/// materialized keys, which its collator's key cache builds once per distinct value; any other declared
/// sequence by its weights. A file with a CODE-SET clause and no COLLATING SEQUENCE takes this order with no collation,
/// because its channel byte order is the coded set's and not the native one. <paramref name="keyLength"/> is the key's
/// length in bytes, the length of the record key a START's partial key is a prefix of
/// (§2023:14.9.41.4 GR14); a key or prefix longer than it is the caller's defect and is refused.
/// <para>A key of class NATIONAL (<paramref name="national"/>) under a declared national sequence (§2023:12.4.5.7.4 GR3 and GR6)
/// is decoded in its own character positions, <see cref="NationalImage.BytesPerNational"/> bytes each, high-order byte first
/// (D-N1), and compared as those characters. Under the native national sequence (GR5) the bytes' own order is the
/// characters' order, so such a key never needs the flag.</para>
/// <para>It is the connectors' and not the page layer's: it decodes channel bytes through
/// <see cref="FileCharacterSet"/> and a CODE-SET clause's <see cref="CodeSetConversion"/>, which the connector that chooses it
/// owns; the page layer knows only <see cref="IKeyOrder"/>.</para>
/// <para>⛔ A POSITIONAL ORDER COMPARES BYTES THROUGH ONE WEIGHT TABLE. The channel is one byte per
/// character position and the decoding maps each byte alone, so under native ordinal or a standard comparison
/// (§2023:8.8.4.2.7 GR1, position by position) the order of two keys is the order of their bytes' weights: the table,
/// built once from <see cref="FileCharacterSet.FromChannel"/> and the sequence's <see cref="CobolCollation.Weight"/>, lets a
/// search compare stored keys with no string per comparison. A shorter operand compares as itself under ordinal and as
/// padded with spaces under a declared sequence (§2023:8.8.4.2.7 GR2), as <see cref="CobolCollation.Compare"/> does.</para>
/// <para>⛔ A LOCALE-BASED SEQUENCE (§2023:8.8.4.2.11), which is not compared position by position and so has no byte weight,
/// DECODES A KEY INTO A BUFFER AND FINDS ITS COLLATION KEY BY ITS CHARACTERS: each byte through the same
/// one-byte decoding the weights are built from, then the sequence's <see cref="CobolCollation.CompareByKeys"/> over the
/// spans, whose key cache is looked up with no string; and a search's probe is decoded and keyed ONCE
/// (<see cref="Prepare"/>), so each comparison of the search looks up the stored key alone.</para></summary>
internal sealed class WeightedKeyOrder(CodeSetConversion? codeSet, CobolCollation? collation, int keyLength, bool national = false) : IKeyOrder
{
    /// <summary>True when the sequence compares character position by character position: native ordinal, or a sequence
    /// compared by the standard comparison (<see cref="CobolCollation.UsesStandardComparison"/>).</summary>
    private readonly bool _positional = collation is null || collation.UsesStandardComparison;

    /// <summary>The bytes of one character position of the key. Only a declared sequence orders positions wider than a byte.</summary>
    private readonly int _positionBytes = !national ? 1 : collation is not null ? NationalImage.BytesPerNational
        : throw new ArgumentException("the native national sequence is the order of the key's bytes: it takes no national flag", nameof(national));

    /// <summary>The weight of each channel byte under a positional order of one-byte positions, indexed by the byte; null
    /// for every other order, whose keys are decoded and compared as characters.</summary>
    private readonly int[]? _weights = !national && (collation is null || collation.UsesStandardComparison)
        ? WeightsOf(CharsOf(codeSet), collation) : null;

    /// <summary>What each channel byte decodes to, indexed by the byte, under an order that decodes its keys: the native
    /// character, or for a national key the storage byte of a character position's half. Null beside <see cref="_weights"/>,
    /// which are built from the same characters.</summary>
    private readonly char[]? _chars = national ? StorageBytesOf(CharsOf(codeSet))
        : collation is { UsesStandardComparison: false } ? CharsOf(codeSet) : null;

    /// <summary>The most character positions one comparison decodes on the stack (both of <see cref="Compare"/>'s keys
    /// together); more are decoded into an array.</summary>
    private const int StackChars = 512;

    /// <summary>The weight a declared positional sequence gives the space that pads the shorter operand; null under native
    /// ordinal, where a shorter key is below a longer one it begins.</summary>
    private readonly int? _padWeight = collation is { UsesStandardComparison: true } ? collation.Weight(' ') : null;

    /// <summary>Each channel byte decoded alone by <see cref="FileCharacterSet.FromChannel"/>: the decoding maps each byte by
    /// itself, so this table IS the decoding of a key, position by position.</summary>
    private static char[] CharsOf(CodeSetConversion? codeSet)
    {
        var chars = new char[256];
        for (int b = 0; b < chars.Length; b++)
            chars[b] = FileCharacterSet.FromChannel(((char)b).ToString(), codeSet)[0];
        return chars;
    }

    /// <summary>The storage byte of each decoded character (<see cref="StorageByte.ToByte"/>).</summary>
    private static char[] StorageBytesOf(char[] chars)
    {
        var bytes = new char[chars.Length];
        for (int b = 0; b < bytes.Length; b++) bytes[b] = (char)StorageByte.ToByte(chars[b]);
        return bytes;
    }

    /// <summary>Each channel byte's weight: its native character's code under native ordinal, or its weight in the
    /// declared sequence.</summary>
    private static int[] WeightsOf(char[] chars, CobolCollation? collation)
    {
        var weights = new int[chars.Length];
        for (int b = 0; b < weights.Length; b++)
            weights[b] = collation is null ? chars[b] : collation.Weight(chars[b]);
        return weights;
    }

    /// <summary>The decoding is one character per byte position, so a prefix narrows at every length exactly when the
    /// comparison is positional — native ordinal, or a sequence compared by the standard comparison
    /// (<see cref="CobolCollation.UsesStandardComparison"/>) — and otherwise only at the key's whole length, where
    /// §2023:14.9.41.4 GR17c truncates nothing.</summary>
    public bool PrefixNarrows(int prefixLength) => _positional || prefixLength >= keyLength;

    /// <inheritdoc/>
    public int Compare(ReadOnlySpan<byte> left, ReadOnlySpan<byte> right)
    {
        if (_weights is { } weights) return ComparePositional(weights, left, right);
        int positions = PositionsOf(left), both = positions + PositionsOf(right);
        Span<char> chars = both <= StackChars ? stackalloc char[both] : new char[both];
        return collation!.CompareByKeys(Decode(left, chars), Decode(right, chars[positions..]));
    }

    /// <inheritdoc/>
    public int ComparePrefix(ReadOnlySpan<byte> stored, ReadOnlySpan<byte> prefix) =>
        Compare(stored[..Math.Min(stored.Length, prefix.Length)], prefix);

    /// <summary>Null under a weight table, which compares the probe's bytes as cheaply as any prepared form;
    /// under an order that decodes its keys the probe decoded, and keyed under a locale-based sequence, once (<see cref="CobolCollation.ProbeOf"/>), against which
    /// each stored key, truncated to a partial key's length, is decoded and looked up.</summary>
    public PreparedProbe? Prepare(ReadOnlySpan<byte> probe, bool prefix)
    {
        if (_weights is not null) return null;
        return new DecodedProbe(this, collation!.ProbeOf(Decoded(probe)), prefix ? probe.Length : null);
    }

    /// <summary>A probe under an order that decodes its keys (<see cref="Against"/>).</summary>
    private sealed class DecodedProbe : PreparedProbe
    {
        private readonly WeightedKeyOrder _order;
        private readonly CollationProbe _probe;
        private readonly int? _prefixLength;

        public DecodedProbe(WeightedKeyOrder order, CollationProbe probe, int? prefixLength)
        {
            _order = order;
            _probe = probe;
            _prefixLength = prefixLength;
        }

        public override int Against(ReadOnlySpan<byte> stored) => _order.Against(stored, _probe, _prefixLength);
    }

    /// <summary>A stored key against a decoded probe: cut to <paramref name="prefixLength"/> bytes for a partial key
    /// (as <see cref="ComparePrefix"/> cuts it), decoded, and compared with the probe's key.</summary>
    private int Against(ReadOnlySpan<byte> stored, CollationProbe probe, int? prefixLength)
    {
        if (prefixLength is { } length) stored = stored[..Math.Min(stored.Length, length)];
        int positions = PositionsOf(stored);
        Span<char> chars = positions <= StackChars ? stackalloc char[positions] : new char[positions];
        return probe.Against(Decode(stored, chars));
    }

    /// <summary>Set the condition the sequence sets when it does not order all characters of <paramref name="key"/>
    /// (<see cref="CobolCollation.RequireOrdered"/>): asked of the key a statement names, or of its leading positions for a
    /// START, before the search by it.</summary>
    public void RequireOrdered(ReadOnlySpan<byte> key)
    {
        if (!_positional) collation!.RequireOrdered(Decoded(key));
    }

    /// <summary>The key's prefix shape under its collating sequence's operand rule
    /// (<see cref="CobolCollation.PrefixShapeOf"/>); zeros for a positional comparison, whose prefixes narrow.</summary>
    public TreeMarks MarksOf(ReadOnlySpan<byte> key)
    {
        if (_positional) return default;
        return TreeMarks.Of(collation!.PrefixShapeOf(Decoded(key)));
    }

    /// <inheritdoc/>
    public int[] BoundOf(ReadOnlySpan<byte> prefix, TreeMarks marks)
    {
        if (_positional) return [];
        char[] characters = Decoded(prefix);
        return collation!.PrimaryBound(characters, marks.Margin(characters.Length));
    }

    /// <inheritdoc/>
    public int CompareBound(ReadOnlySpan<byte> stored, int[] bound)
    {
        if (bound.Length == 0) return 0;
        int positions = PositionsOf(stored);
        Span<char> chars = positions <= StackChars ? stackalloc char[positions] : new char[positions];
        return collation!.ComparePrimary(Decode(stored, chars), bound);
    }

    /// <summary>The channel bytes decoded into the start of <paramref name="into"/> through the one-byte decoding
    /// (<see cref="CharsOf"/>), a national key's in pairs: what <see cref="FileCharacterSet.FromChannel"/>, and
    /// <see cref="NationalImage.ReadWindow"/> over it, make of the whole key, with no string.
    /// The per-comparison asks decode into a stack buffer.</summary>
    private ReadOnlySpan<char> Decode(ReadOnlySpan<byte> channel, Span<char> into)
    {
        var chars = _chars!;
        int positions = channel.Length / _positionBytes;
        if (_positionBytes == 1)
            for (int i = 0; i < positions; i++) into[i] = chars[channel[i]];
        else
            for (int i = 0; i < positions; i++) into[i] = (char)((chars[channel[2 * i]] << 8) | chars[channel[2 * i + 1]]);
        return into[..positions];
    }

    /// <summary>The key decoded into an array of its own: the asks made once per search or per inserted key (a prepared
    /// probe, a bound, a key's marks), never per comparison.</summary>
    private char[] Decoded(ReadOnlySpan<byte> channel)
    {
        var into = new char[PositionsOf(channel)];
        Decode(channel, into);
        return into;
    }

    /// <summary>The character positions of a key or prefix, which passes the guard and holds whole positions.</summary>
    private int PositionsOf(ReadOnlySpan<byte> channel)
    {
        WithinKey(channel);
        if (channel.Length % _positionBytes != 0)
            throw new ArgumentException($"a national key of {channel.Length} bytes does not hold whole character positions", nameof(channel));
        return channel.Length / _positionBytes;
    }

    /// <summary>The order of two keys position by position through the byte weights: the first unequal pair decides; then a
    /// shorter key is below a longer one it begins under native ordinal, and compares as padded with spaces under a
    /// declared sequence (<see cref="CobolCollation.Compare"/>).</summary>
    private int ComparePositional(int[] weights, ReadOnlySpan<byte> left, ReadOnlySpan<byte> right)
    {
        WithinKey(left);
        WithinKey(right);
        int common = Math.Min(left.Length, right.Length);
        for (int i = 0; i < common; i++)
        {
            int a = weights[left[i]], b = weights[right[i]];
            if (a != b) return a < b ? -1 : 1;
        }
        if (left.Length == right.Length) return 0;
        int longerSign = left.Length > right.Length ? 1 : -1;
        if (_padWeight is not { } pad) return longerSign;
        foreach (byte rest in (left.Length > right.Length ? left : right)[common..])
        {
            int w = weights[rest];
            if (w != pad) return w > pad ? longerSign : -longerSign;
        }
        return 0;
    }

    /// <summary>The one guard every key and prefix passes: a longer one would make a whole-length prefix truncate after all.</summary>
    private void WithinKey(ReadOnlySpan<byte> channel)
    {
        if (channel.Length > keyLength)
            throw new ArgumentException($"a key of {channel.Length} bytes is longer than the key's {keyLength}", nameof(channel));
    }
}
