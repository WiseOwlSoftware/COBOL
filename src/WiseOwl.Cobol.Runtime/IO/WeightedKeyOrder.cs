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
/// owns; the page layer knows only <see cref="IKeyOrder"/>.</para></summary>
internal sealed class WeightedKeyOrder(CodeSetConversion? codeSet, CobolCollation? collation, int keyLength) : IKeyOrder
{
    private readonly bool _positional = collation is null || collation.UsesStandardComparison;

    /// <summary>The decoding is one character per byte position, so a prefix narrows at every length exactly when the
    /// comparison is positional — native ordinal, or a sequence compared by the standard comparison
    /// (<see cref="CobolCollation.UsesStandardComparison"/>) — and otherwise only at the key's whole length, where
    /// §2023:14.9.41.4 GR17c truncates nothing.</summary>
    public bool PrefixNarrows(int prefixLength) => _positional || prefixLength >= keyLength;

    /// <inheritdoc/>
    public int Compare(ReadOnlySpan<byte> left, ReadOnlySpan<byte> right) => CompareNative(Native(left), Native(right));

    /// <inheritdoc/>
    public int ComparePrefix(ReadOnlySpan<byte> stored, ReadOnlySpan<byte> prefix) =>
        CompareNative(Native(stored[..Math.Min(stored.Length, prefix.Length)]), Native(prefix));

    /// <summary>The key's prefix shape under its collating sequence's operand rule
    /// (<see cref="CobolCollation.PrefixShapeOf"/>); zeros for a positional comparison, whose prefixes narrow.</summary>
    public TreeMarks MarksOf(ReadOnlySpan<byte> key) =>
        _positional ? default : TreeMarks.Of(collation!.PrefixShapeOf(Native(key)));

    /// <inheritdoc/>
    public int[] BoundOf(ReadOnlySpan<byte> prefix, TreeMarks marks) =>
        _positional ? [] : collation!.PrimaryBound(Native(prefix), marks.Margin(prefix.Length));

    /// <inheritdoc/>
    public int CompareBound(ReadOnlySpan<byte> stored, int[] bound) =>
        bound.Length == 0 ? 0 : collation!.ComparePrimary(Native(stored), bound);

    private string Native(ReadOnlySpan<byte> channel)
    {
        // The one place every key and prefix passes: a longer one would make a whole-length prefix truncate after all.
        if (channel.Length > keyLength)
            throw new ArgumentException($"a key of {channel.Length} positions is longer than the key's {keyLength}", nameof(channel));
        return FileCharacterSet.FromChannel(FileCharacterSet.Medium.GetString(channel), codeSet);
    }

    private int CompareNative(string left, string right) =>
        collation is null ? string.CompareOrdinal(left, right) : collation.CompareByKeys(left, right);
}
