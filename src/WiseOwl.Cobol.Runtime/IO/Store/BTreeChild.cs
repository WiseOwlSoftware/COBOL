// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>A reference to a node of a <see cref="BTree"/>: its page, and the node itself when it is in memory (a
/// <see cref="ResidentTree"/>'s, or one the pending edit changed — then the page is <see cref="PagePointer.None"/> until the
/// flush). The default is the empty tree's root.</summary>
internal readonly record struct BTreeChild(PagePointer Pointer, BTreeNode? Node)
{
    /// <summary>The empty tree's root: no page and no node.</summary>
    public bool IsEmpty => Node is null && Pointer.IsNone;
}
