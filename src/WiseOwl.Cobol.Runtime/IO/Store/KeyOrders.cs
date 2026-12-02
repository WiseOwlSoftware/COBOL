// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Buffers.Binary;

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>The KEY ORDERS of docs/rearchitecture/DESIGN-runtime-library.md 2.2.1.4: <see cref="Ordinal"/> (the bytes;
/// also the NUMERIC order of a relative record number and of the page-number keys of the FREE and LEDGER trees, stored
/// big-endian so that byte order IS numeric order), <c>WeightedKeyOrder</c> (decode, then the key's collating
/// sequence; the connectors' layer, because it decodes channel bytes through <c>FileCharacterSet</c>, kb/Work PB6543) and <see cref="CompositeKeyOrder"/> (a key order, then the trailing big-endian ordinal of an alternate
/// tree's entry), and the key codecs of the numeric keys.</summary>
internal static class KeyOrders
{
    /// <summary>The ORDINAL order: unsigned bytes, left to right, a shorter key below a longer one it begins.</summary>
    public static IKeyOrder Ordinal { get; } = new OrdinalKeyOrder();

    /// <summary>A page number as a key (the FREE and LEDGER trees): big-endian, so that <see cref="Ordinal"/> is the
    /// numeric order.</summary>
    public static byte[] PageKey(uint page)
    {
        var key = new byte[sizeof(uint)];
        BinaryPrimitives.WriteUInt32BigEndian(key, page);
        return key;
    }

    /// <summary>The inverse of <see cref="PageKey"/>.</summary>
    public static uint PageOf(ReadOnlySpan<byte> key) => BinaryPrimitives.ReadUInt32BigEndian(key);

    /// <summary>A relative record number as its key (2.2.1.4, "A RELATIVE record is one entry"): 8 bytes big-endian.</summary>
    public static byte[] RecordNumberKey(ulong recordNumber)
    {
        var key = new byte[sizeof(ulong)];
        BinaryPrimitives.WriteUInt64BigEndian(key, recordNumber);
        return key;
    }
}

/// <summary>The ORDINAL key order: unsigned bytes. With no CODE-SET clause the channel byte of a character position is
/// its ISO/IEC 8859-1 code under the storage-byte law (<c>FileCharacterSet</c>; HIGH-VALUE is 0xFF), so this IS
/// the native order of a key no COLLATING SEQUENCE clause names (§2023:12.4.5.7.4 GR4: <i>"the native alphanumeric collating
/// sequence applies"</i>) — the order <c>IndexedConnector.KeyCompare</c> gives
/// such a key with <see cref="string.CompareOrdinal(string, string)"/>.</summary>
internal sealed class OrdinalKeyOrder : IKeyOrder
{
    /// <inheritdoc/>
    public bool PrefixNarrows(int prefixLength) => true;

    /// <inheritdoc/>
    public int Compare(ReadOnlySpan<byte> left, ReadOnlySpan<byte> right) => left.SequenceCompareTo(right);

    /// <inheritdoc/>
    public int ComparePrefix(ReadOnlySpan<byte> stored, ReadOnlySpan<byte> prefix) =>
        stored[..Math.Min(stored.Length, prefix.Length)].SequenceCompareTo(prefix);

    /// <summary>Null: the bytes are compared as they are.</summary>
    public PreparedProbe? Prepare(ReadOnlySpan<byte> probe, bool prefix) => null;

    /// <summary>Zeros: the bytes' prefixes narrow at every length.</summary>
    public TreeMarks MarksOf(ReadOnlySpan<byte> key) => default;

    /// <summary>Empty: the bytes' prefixes narrow at every length, so no seek asks for a bound.</summary>
    public int[] BoundOf(ReadOnlySpan<byte> prefix, TreeMarks marks) => [];

    /// <inheritdoc/>
    public int CompareBound(ReadOnlySpan<byte> stored, int[] bound) => 0;
}

/// <summary>The COMPOSITE key order of an ALTERNATE tree's entry (2.2.1.4): the alternate key's own order over the key
/// part, then the trailing 8-byte big-endian release ordinal (§2023:14.9.51.4 GR40), so the duplicates of one key value are
/// in the order their ordinals were minted (§2023:14.9.35.4 GR24). A prefix compares the key part only.</summary>
internal sealed class CompositeKeyOrder(IKeyOrder keyOrder) : IKeyOrder
{
    /// <summary>The bytes of the trailing ordinal.</summary>
    public const int OrdinalBytes = sizeof(ulong);

    /// <inheritdoc/>
    public bool PrefixNarrows(int prefixLength) => keyOrder.PrefixNarrows(prefixLength);

    /// <inheritdoc/>
    public int Compare(ReadOnlySpan<byte> left, ReadOnlySpan<byte> right)
    {
        int c = keyOrder.Compare(left[..^OrdinalBytes], right[..^OrdinalBytes]);
        return c != 0 ? c : left[^OrdinalBytes..].SequenceCompareTo(right[^OrdinalBytes..]);
    }

    /// <inheritdoc/>
    public int ComparePrefix(ReadOnlySpan<byte> stored, ReadOnlySpan<byte> prefix) =>
        keyOrder.ComparePrefix(stored[..^OrdinalBytes], prefix);

    /// <summary>The key order's prepared probe over the key part (a partial key is a prefix of the key part alone), then,
    /// for a whole key, the ordinal's bytes; null when the key order has no prepared form.</summary>
    public PreparedProbe? Prepare(ReadOnlySpan<byte> probe, bool prefix) =>
        keyOrder.Prepare(prefix ? probe : probe[..^OrdinalBytes], prefix) is { } part
            ? new ComposedProbe(part, prefix ? null : probe[^OrdinalBytes..].ToArray())
            : null;

    /// <summary>An entry key prepared: a stored entry's key part against the key part's prepared form, then, for a whole
    /// key (an ordinal given), the ordinals compared as bytes.</summary>
    private sealed class ComposedProbe : PreparedProbe
    {
        private readonly PreparedProbe _part;
        private readonly byte[]? _ordinal;

        public ComposedProbe(PreparedProbe part, byte[]? ordinal)
        {
            _part = part;
            _ordinal = ordinal;
        }

        public override int Against(ReadOnlySpan<byte> stored)
        {
            int c = _part.Against(stored[..^OrdinalBytes]);
            return c != 0 || _ordinal is null ? c : stored[^OrdinalBytes..].SequenceCompareTo(_ordinal);
        }
    }

    /// <summary>The key part's marks: the ordinal is no part of a START's key.</summary>
    public TreeMarks MarksOf(ReadOnlySpan<byte> key) => keyOrder.MarksOf(key[..^OrdinalBytes]);

    /// <inheritdoc/>
    public int[] BoundOf(ReadOnlySpan<byte> prefix, TreeMarks marks) => keyOrder.BoundOf(prefix, marks);

    /// <inheritdoc/>
    public int CompareBound(ReadOnlySpan<byte> stored, int[] bound) => keyOrder.CompareBound(stored[..^OrdinalBytes], bound);

    /// <summary>The entry key of an alternate key value <paramref name="keyPart"/> and its release ordinal.</summary>
    public static byte[] Compose(ReadOnlySpan<byte> keyPart, ulong ordinal)
    {
        var key = new byte[keyPart.Length + OrdinalBytes];
        keyPart.CopyTo(key);
        BinaryPrimitives.WriteUInt64BigEndian(key.AsSpan(keyPart.Length), ordinal);
        return key;
    }
}
