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
/// padded with spaces under a declared sequence (§2023:8.8.4.2.7 GR2), as <see cref="CobolCollation.Compare"/> does. Only a LOCALE-BASED sequence,
/// which is not compared position by position, still decodes both keys to strings for its key cache.</para></summary>
internal sealed class WeightedKeyOrder(CodeSetConversion? codeSet, CobolCollation? collation, int keyLength) : IKeyOrder
{
    /// <summary>The weight of each channel byte under a positional order — native ordinal, or a sequence compared by the
    /// standard comparison (<see cref="CobolCollation.UsesStandardComparison"/>) — indexed by the byte; null under a
    /// locale-based sequence.</summary>
    private readonly int[]? _weights = collation is null || collation.UsesStandardComparison ? WeightsOf(codeSet, collation) : null;

    private bool Positional => _weights is not null;

    /// <summary>The weight a declared positional sequence gives the space that pads the shorter operand; null under native
    /// ordinal, where a shorter key is below a longer one it begins.</summary>
    private readonly int? _padWeight = collation is { UsesStandardComparison: true } ? collation.Weight(' ') : null;

    /// <summary>Each channel byte's weight: the byte decoded alone by <see cref="FileCharacterSet.FromChannel"/> (the
    /// decoding maps each byte by itself), then its code under native ordinal or its weight in the declared sequence.</summary>
    private static int[] WeightsOf(CodeSetConversion? codeSet, CobolCollation? collation)
    {
        var weights = new int[256];
        for (int b = 0; b < weights.Length; b++)
        {
            char native = FileCharacterSet.FromChannel(((char)b).ToString(), codeSet)[0];
            weights[b] = collation is null ? native : collation.Weight(native);
        }
        return weights;
    }

    /// <summary>The decoding is one character per byte position, so a prefix narrows at every length exactly when the
    /// comparison is positional — native ordinal, or a sequence compared by the standard comparison
    /// (<see cref="CobolCollation.UsesStandardComparison"/>) — and otherwise only at the key's whole length, where
    /// §2023:14.9.41.4 GR17c truncates nothing.</summary>
    public bool PrefixNarrows(int prefixLength) => Positional || prefixLength >= keyLength;

    /// <inheritdoc/>
    public int Compare(ReadOnlySpan<byte> left, ReadOnlySpan<byte> right) =>
        _weights is { } weights ? ComparePositional(weights, left, right) : collation!.CompareByKeys(Native(left), Native(right));

    /// <inheritdoc/>
    public int ComparePrefix(ReadOnlySpan<byte> stored, ReadOnlySpan<byte> prefix) =>
        Compare(stored[..Math.Min(stored.Length, prefix.Length)], prefix);

    /// <summary>The key's prefix shape under its collating sequence's operand rule
    /// (<see cref="CobolCollation.PrefixShapeOf"/>); zeros for a positional comparison, whose prefixes narrow.</summary>
    public TreeMarks MarksOf(ReadOnlySpan<byte> key) =>
        Positional ? default : TreeMarks.Of(collation!.PrefixShapeOf(Native(key)));

    /// <inheritdoc/>
    public int[] BoundOf(ReadOnlySpan<byte> prefix, TreeMarks marks) =>
        Positional ? [] : collation!.PrimaryBound(Native(prefix), marks.Margin(prefix.Length));

    /// <inheritdoc/>
    public int CompareBound(ReadOnlySpan<byte> stored, int[] bound) =>
        bound.Length == 0 ? 0 : collation!.ComparePrimary(Native(stored), bound);

    private string Native(ReadOnlySpan<byte> channel)
    {
        WithinKey(channel);
        return FileCharacterSet.FromChannel(FileCharacterSet.Medium.GetString(channel), codeSet);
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
