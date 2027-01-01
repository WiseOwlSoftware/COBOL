// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>A leaf's value, read in its page: inline bytes, an overflow chain on the medium (head and total length), or a value an
/// edit wrote that the next checkpoint will put in a chain (<see cref="Pending"/>). <see cref="ValueStore"/> reads, writes and
/// supersedes one.</summary>
internal readonly ref struct BTreeSlot
{
    /// <summary>An inline value.</summary>
    public BTreeSlot(ReadOnlySpan<byte> inline)
    {
        IsInline = true;
        Inline = inline;
        Total = (uint)inline.Length;
    }

    /// <summary>An overflow value: on the medium at <paramref name="head"/>, or still <paramref name="pending"/>.</summary>
    public BTreeSlot(PagePointer head, uint total, byte[]? pending)
    {
        Head = head;
        Total = total;
        Pending = pending;
    }

    /// <summary>Whether the value is in the leaf.</summary>
    public bool IsInline { get; }

    /// <summary>The value, when it is in the leaf.</summary>
    public ReadOnlySpan<byte> Inline { get; }

    /// <summary>The head of the value's chain; none for an inline or pending value.</summary>
    public PagePointer Head { get; }

    /// <summary>The value's length.</summary>
    public uint Total { get; }

    /// <summary>The value, while it waits for its chain.</summary>
    public byte[]? Pending { get; }
}
