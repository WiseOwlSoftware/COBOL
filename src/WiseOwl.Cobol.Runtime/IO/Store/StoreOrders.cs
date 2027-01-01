// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>The orders of a store's trees, handed in by whoever opens it: a tree is read and changed by the order it was built under, and a recovery changes every tree a statement
/// of the log names, with no connector in reach.</summary>
/// <param name="Prime">The order of the prime tree.</param>
/// <param name="Alternates">The orders of the alternate trees' entries, by alternate key. Fewer than the file has when the connector declares fewer
/// (<c>WISEOWL_COBOL_KEYCHECK</c>'s opt-out).</param>
/// <param name="Holdings">The order of the HOLDINGS tree, and behind the transaction's id of the UNDO tree.</param>
internal sealed record StoreOrders(IKeyOrder Prime, IReadOnlyList<IKeyOrder> Alternates, IKeyOrder Holdings)
{
    /// <summary>The attributes of the file whose trees the orders are for; null where there is one file only they can be for. While a transaction gives a file other attributes, this tells which of its two
    /// contents the orders are of.</summary>
    public FixedFileAttributes? For { get; init; }

    /// <summary>Whether the keys of <see cref="For"/> tell one file from another as well (<see cref="FixedFileAttributes.Conflicts"/>).</summary>
    public bool AreKeysValidated { get; init; } = true;

    /// <summary>Whether they are the orders of the trees of a content that is <paramref name="kind"/>.</summary>
    public bool AreOf(StoreKind kind) => !AreUnknown && (For is not { } attributes || !kind.RequireAttributes().Conflicts(attributes, AreKeysValidated));

    /// <summary>Who opens the store knows the orders of no content: he asks what the store has, not for records.</summary>
    public bool AreUnknown { get; private init; }

    /// <summary>The store is opened for its TRANSACTIONS tree alone, by who does not know the orders of the others: what the log says of those is passed over, and no checkpoint is made.</summary>
    public bool TransactionsAlone { get; private init; }

    /// <summary>The orders of the one tree that is ordered alike in every file.</summary>
    public static StoreOrders OfTransactions { get; } = new(KeyOrders.Ordinal, [], KeyOrders.Ordinal) { TransactionsAlone = true, AreUnknown = true };

    /// <summary>For who asks a store what it has (<see cref="AreUnknown"/>).</summary>
    public static StoreOrders Unknown { get; } = new(KeyOrders.Ordinal, [], KeyOrders.Ordinal) { AreUnknown = true };

    /// <summary>The orders of a relative file: record numbers.</summary>
    public static StoreOrders RecordNumbers { get; } = new(KeyOrders.Ordinal, [], HoldingsKeyOrder.RecordNumbers);

    /// <summary>The orders of the message store, which has one tree.</summary>
    public static StoreOrders Messages { get; } = new(KeyOrders.Ordinal, [], KeyOrders.Ordinal);
}

/// <summary>The order of the UNDO tree: the transaction's id, then the holding's own order. A key that is an id alone stands before every holding of that
/// transaction.</summary>
internal sealed class UndoKeyOrder(IKeyOrder holdings) : IKeyOrder
{
    /// <inheritdoc/>
    public int Compare(ReadOnlySpan<byte> left, ReadOnlySpan<byte> right)
    {
        int ids = BinaryPrimitives.ReadUInt64BigEndian(left).CompareTo(BinaryPrimitives.ReadUInt64BigEndian(right));
        if (ids != 0) return ids;
        if (left.Length == sizeof(ulong) || right.Length == sizeof(ulong)) return left.Length.CompareTo(right.Length);
        return holdings.Compare(left[sizeof(ulong)..], right[sizeof(ulong)..]);
    }

    /// <summary>Null: a transaction's holdings are few.</summary>
    public PreparedProbe? Prepare(ReadOnlySpan<byte> probe, bool prefix) => null;

    /// <summary>No seek of this tree takes a partial key: an id alone is a whole key.</summary>
    public bool PrefixNarrows(int prefixLength) => throw new NotSupportedException("an undo key is never a partial key");

    /// <inheritdoc cref="PrefixNarrows"/>
    public int ComparePrefix(ReadOnlySpan<byte> stored, ReadOnlySpan<byte> prefix) => throw new NotSupportedException("an undo key is never a partial key");

    /// <summary>Zeros: no seek of this tree asks for a bound.</summary>
    public TreeMarks MarksOf(ReadOnlySpan<byte> key) => default;

    /// <inheritdoc cref="PrefixNarrows"/>
    public int[] BoundOf(ReadOnlySpan<byte> prefix, TreeMarks marks) => throw new NotSupportedException("an undo key is never a partial key");

    /// <inheritdoc cref="PrefixNarrows"/>
    public int CompareBound(ReadOnlySpan<byte> stored, int[] bound) => throw new NotSupportedException("an undo key is never a partial key");
}
