// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>The binary search of one node's keys that every descent of a <see cref="BTree"/> takes, the edit engine's and the
/// <see cref="BTreeCursor"/>'s, and the probes it compares a stored key with.</summary>
internal static class KeySearch
{
    /// <summary>The number of keys of <paramref name="node"/> below <paramref name="probe"/> (or at or below it when
    /// <paramref name="orEqual"/>) a lower or upper bound, by binary search; the probe says what a stored key is compared
    /// by (<see cref="IProbe"/>).</summary>
    public static int Bound<TProbe>(BTreeNode node, scoped in TProbe probe, bool orEqual) where TProbe : IProbe, allows ref struct
    {
        int lo = 0, hi = node.Count;
        while (lo < hi)
        {
            int mid = (lo + hi) >>> 1;
            int c = probe.Against(node.Key(mid));
            if (c < 0 || (orEqual && c == 0)) lo = mid + 1;
            else hi = mid;
        }
        return lo;
    }

    /// <summary>What a binary search compares a stored key with: a stored key against the probe, negative, zero or
    /// positive, monotone in the tree's order.</summary>
    public interface IProbe
    {
        int Against(ReadOnlySpan<byte> stored);
    }

    /// <summary>A whole key, or a START's partial key under the order's prefix comparison (items c) and d) of §2023:14.9.41.4 GR17),
    /// prepared once for the search when the order has a prepared form of it (<see cref="IKeyOrder.Prepare"/>).</summary>
    public readonly ref struct KeyProbe(IKeyOrder order, ReadOnlySpan<byte> key, bool prefix) : IProbe
    {
        private readonly ReadOnlySpan<byte> _key = key;
        private readonly PreparedProbe? _prepared = order.Prepare(key, prefix);

        public int Against(ReadOnlySpan<byte> stored) =>
            _prepared is { } prepared ? prepared.Against(stored)
            : prefix ? order.ComparePrefix(stored, _key) : order.Compare(stored, _key);
    }

    /// <summary>A partial key's primary-level bound (<see cref="IKeyOrder.BoundOf"/>).</summary>
    public readonly struct BoundProbe(IKeyOrder order, int[] bound) : IProbe
    {
        public int Against(ReadOnlySpan<byte> stored) => order.CompareBound(stored, bound);
    }
}
