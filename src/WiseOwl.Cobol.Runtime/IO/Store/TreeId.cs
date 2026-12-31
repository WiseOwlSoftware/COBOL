// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>The numbers of a store's trees, in the edits of a log record and in <see cref="PagedFile.Tree"/>.</summary>
internal static class TreeId
{
    /// <summary>The prime tree of an INDEXED file, the record-number tree of a RELATIVE one, the message store's one tree.</summary>
    public const byte Prime = 0;

    /// <summary>The most alternate trees the numbering has room for.</summary>
    public const int MaxAlternates = 249;

    /// <summary>The open transactions (<see cref="TransactionKeys"/>).</summary>
    public const byte Transactions = 250;

    /// <summary>The before-images of the open transactions.</summary>
    public const byte Undo = 251;

    /// <summary>What the open transactions hold.</summary>
    public const byte Holdings = 252;

    /// <summary>One more than the highest number.</summary>
    public const int Count = Holdings + 1;

    /// <summary>The tree of alternate key <paramref name="index"/> (0: the first).</summary>
    public static byte Alternate(int index) => checked((byte)(index + 1));
}
