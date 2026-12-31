// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>A reference to a node of a <see cref="BTree"/>: its page, and the node itself when the tree holds it (one an edit changed: its page is
/// <see cref="PagePointer.None"/> until the next checkpoint; or the root). The default is the empty tree's root.</summary>
internal readonly record struct BTreeChild(PagePointer Pointer, BTreeNode? Node)
{
    /// <summary>The empty tree's root: no page and no node.</summary>
    public bool IsEmpty => Node is null && Pointer.IsNone;
}
