// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Store;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>The WEIGHTED key order: the channel bytes decoded to the native character set — the medium's one byte per
/// character position, then the CODE-SET conversion's input rule (§2023:13.18.13.4 GR6a), then the storage-byte law
/// (<see cref="FileCharacterSet.FromChannel"/>) — and compared under the key's collating sequence (§2023:12.4.5.7.4) exactly as
/// <c>IndexedConnector.KeyCompare</c> compares today: native ordinal with no sequence; a locale sequence through its
/// materialized keys, which its collator's key cache builds once per distinct value (kb/Work PB106); any other declared
/// sequence by its weights. A file with a CODE-SET clause and no COLLATING SEQUENCE takes this order with no collation,
/// because its channel byte order is the coded set's and not the native one. <paramref name="keyLength"/> is the key's
/// length in character positions (one byte each), the length of the record key a START's partial key is a prefix of
/// (§2023:14.9.41.4 GR14); a key or prefix longer than it is the caller's defect and is refused.
/// <para>It is the connectors' and not the page layer's (kb/Work PB6543): it decodes channel bytes through
/// <see cref="FileCharacterSet"/> and a CODE-SET clause's <see cref="CodeSetConversion"/>, which the connector that chooses it
/// owns; the page layer knows only <see cref="IKeyOrder"/>.</para>
/// <para>⛔ A POSITIONAL ORDER COMPARES BYTES THROUGH ONE WEIGHT TABLE (kb/Work PB6552). The channel is one byte per
/// character position and the decoding maps each byte alone, so under native ordinal or a standard comparison
/// (§2023:8.8.4.2.7 GR1, position by position) the order of two keys is the order of their bytes' weights: the table,
/// built once from <see cref="FileCharacterSet.FromChannel"/> and the sequence's <see cref="CobolCollation.Weight"/>, lets a
/// search compare stored keys with no string per comparison. A shorter operand compares as itself under ordinal and as
/// padded with spaces under a declared sequence (§2023:8.8.4.2.7 GR2), as <see cref="CobolCollation.Compare"/> does.</para>
/// <para>⛔ A LOCALE-BASED SEQUENCE (§2023:8.8.4.2.11), which is not compared position by position and so has no byte weight,
/// DECODES A KEY INTO A BUFFER AND FINDS ITS COLLATION KEY BY ITS CHARACTERS (kb/Work PB6552): each byte through the same
/// one-byte decoding the weights are built from, then the sequence's <see cref="CobolCollation.CompareByKeys"/> over the
/// spans, whose key cache is looked up with no string; and a search's probe is decoded and keyed ONCE
/// (<see cref="Prepare"/>), so each comparison of the search looks up the stored key alone.</para></summary>
internal sealed class WeightedKeyOrder(CodeSetConversion? codeSet, CobolCollation? collation, int keyLength) : IKeyOrder
{
    /// <summary>The weight of each channel byte under a positional order — native ordinal, or a sequence compared by the
    /// standard comparison (<see cref="CobolCollation.UsesStandardComparison"/>) — indexed by the byte; null under a
    /// locale-based sequence.</summary>
    private readonly int[]? _weights = collation is null || collation.UsesStandardComparison ? WeightsOf(CharsOf(codeSet), collation) : null;

    /// <summary>The native character of each channel byte, indexed by the byte, under a locale-based sequence; null under a
    /// positional order, whose weights are built from the same characters.</summary>
    private readonly char[]? _chars = collation is { UsesStandardComparison: false } ? CharsOf(codeSet) : null;

    private bool Positional => _weights is not null;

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
    public bool PrefixNarrows(int prefixLength) => Positional || prefixLength >= keyLength;

    /// <inheritdoc/>
    public int Compare(ReadOnlySpan<byte> left, ReadOnlySpan<byte> right)
    {
        if (_weights is { } weights) return ComparePositional(weights, left, right);
        WithinKey(left);
        WithinKey(right);
        int both = left.Length + right.Length;
        Span<char> chars = both <= StackChars ? stackalloc char[both] : new char[both];
        return collation!.CompareByKeys(Decode(left, chars), Decode(right, chars[left.Length..]));
    }

    /// <inheritdoc/>
    public int ComparePrefix(ReadOnlySpan<byte> stored, ReadOnlySpan<byte> prefix) =>
        Compare(stored[..Math.Min(stored.Length, prefix.Length)], prefix);

    /// <summary>Null under a positional order, whose table compares the probe's bytes as cheaply as any prepared form;
    /// under a locale-based sequence the probe decoded and keyed once (<see cref="CobolCollation.ProbeOf"/>), against which
    /// each stored key, truncated to a partial key's length, is decoded and looked up.</summary>
    public PreparedProbe? Prepare(ReadOnlySpan<byte> probe, bool prefix)
    {
        if (Positional) return null;
        return new LocaleProbe(this, collation!.ProbeOf(Decoded(probe)), prefix ? probe.Length : null);
    }

    /// <summary>A probe under a locale-based sequence (<see cref="Against"/>).</summary>
    private sealed class LocaleProbe : PreparedProbe
    {
        private readonly WeightedKeyOrder _order;
        private readonly CollationProbe _probe;
        private readonly int? _prefixLength;

        public LocaleProbe(WeightedKeyOrder order, CollationProbe probe, int? prefixLength)
        {
            _order = order;
            _probe = probe;
            _prefixLength = prefixLength;
        }

        public override int Against(ReadOnlySpan<byte> stored) => _order.Against(stored, _probe, _prefixLength);
    }

    /// <summary>A stored key against a locale probe: cut to <paramref name="prefixLength"/> positions for a partial key
    /// (as <see cref="ComparePrefix"/> cuts it), decoded, and compared with the probe's key.</summary>
    private int Against(ReadOnlySpan<byte> stored, CollationProbe probe, int? prefixLength)
    {
        if (prefixLength is { } length) stored = stored[..Math.Min(stored.Length, length)];
        WithinKey(stored);
        Span<char> chars = stored.Length <= StackChars ? stackalloc char[stored.Length] : new char[stored.Length];
        return probe.Against(Decode(stored, chars));
    }

    /// <summary>The key's prefix shape under its collating sequence's operand rule
    /// (<see cref="CobolCollation.PrefixShapeOf"/>); zeros for a positional comparison, whose prefixes narrow.</summary>
    public TreeMarks MarksOf(ReadOnlySpan<byte> key)
    {
        if (Positional) return default;
        return TreeMarks.Of(collation!.PrefixShapeOf(Decoded(key)));
    }

    /// <inheritdoc/>
    public int[] BoundOf(ReadOnlySpan<byte> prefix, TreeMarks marks)
    {
        if (Positional) return [];
        return collation!.PrimaryBound(Decoded(prefix), marks.Margin(prefix.Length));
    }

    /// <inheritdoc/>
    public int CompareBound(ReadOnlySpan<byte> stored, int[] bound)
    {
        if (bound.Length == 0) return 0;
        WithinKey(stored);
        Span<char> chars = stored.Length <= StackChars ? stackalloc char[stored.Length] : new char[stored.Length];
        return collation!.ComparePrimary(Decode(stored, chars), bound);
    }

    /// <summary>The channel bytes decoded into the start of <paramref name="into"/> through the one-byte decoding
    /// (<see cref="CharsOf"/>): what <see cref="FileCharacterSet.FromChannel"/> makes of the whole key, with no string.
    /// The per-comparison asks decode into a stack buffer.</summary>
    private ReadOnlySpan<char> Decode(ReadOnlySpan<byte> channel, Span<char> into)
    {
        var chars = _chars!;
        for (int i = 0; i < channel.Length; i++) into[i] = chars[channel[i]];
        return into[..channel.Length];
    }

    /// <summary>The key decoded into an array of its own: the asks made once per search or per inserted key (a prepared
    /// probe, a bound, a key's marks), never per comparison.</summary>
    private char[] Decoded(ReadOnlySpan<byte> channel)
    {
        WithinKey(channel);
        var into = new char[channel.Length];
        Decode(channel, into);
        return into;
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
            throw new ArgumentException($"a key of {channel.Length} positions is longer than the key's {keyLength}", nameof(channel));
    }
}
