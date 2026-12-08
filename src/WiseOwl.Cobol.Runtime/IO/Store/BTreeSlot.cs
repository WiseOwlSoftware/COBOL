// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>A leaf's value: inline bytes, an overflow chain on the medium (head and total length), or a value the pending
/// edit wrote that the flush will put in a chain (<see cref="Pending"/>). <see cref="ValueStore"/> makes, reads, writes and
/// supersedes one.</summary>
internal readonly record struct BTreeSlot(byte[]? Inline, PagePointer Head, uint Total, byte[]? Pending)
{
    /// <summary>The bytes the value takes in its leaf's page body: the inline value, or an overflow reference.</summary>
    public int StoredBytes => Inline?.Length ?? BTreeNodeCodec.OverflowReferenceBytes;
}
