// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>The state of a transaction in a store: the first byte of its entry.</summary>
internal enum TransactionState : byte
{
    /// <summary>Its owner changes records; a dead owner's is rolled back.</summary>
    Open = 1,

    /// <summary>Its owner's COMMIT prepared it; the decide file says what becomes of it.</summary>
    Prepared = 2,

    /// <summary>The file it is in is to be replaced by the COMMIT that named it.</summary>
    ToBeReplaced = 3,

    /// <summary>It is committed, and what it held is being given back in more than one statement of the store.</summary>
    Committed = 4,
}

/// <summary>A transaction whose owner is dead: the store's own id of it, its state, and who decides about it.</summary>
internal sealed record DeadTransaction(ulong StoreTransactionId, TransactionState State, Guid Tid, int ParticipantIndex, string Path);

/// <summary>Whether a store still holds a prepared transaction of a COMMIT (<see cref="KeyedStore.AsksFor"/>), asked before the file that decides about it is
/// removed.</summary>
internal enum HoldsPrepared
{
    /// <summary>It holds none, and what that rests on is on the medium.</summary>
    No,

    /// <summary>It holds one.</summary>
    Yes,

    /// <summary>The store cannot be opened, read, locked or synced: the deciding file stays.</summary>
    CannotTell,
}

/// <summary>What the head of a file says of the COMMIT that made it and of the one that replaces it: the transaction that made the file (all zero: none), the one
/// that is replacing it (all zero: none), and where that one's log is.</summary>
internal sealed record HeadFacts(Guid MadeBy, Guid BeingReplacedBy, string LogPath)
{
    /// <summary>No COMMIT made or replaces the file.</summary>
    public static HeadFacts None { get; } = new(Guid.Empty, Guid.Empty, "");

    /// <summary>The longest <see cref="LogPath"/>, in bytes of UTF-8.</summary>
    public const int MaxPathBytes = 1024;
}
