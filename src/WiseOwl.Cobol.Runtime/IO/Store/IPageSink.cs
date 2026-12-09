// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>Where a tree's changed pages go: a statement's reservation (2.2.1.6 R2), which stamps each page with the
/// statement's generation, and the pages the tree stops referencing (released or freed by the ledger's rule).</summary>
internal interface IPageSink
{
    /// <summary>Write a new page; its POINTER, or <see cref="PagePointer.None"/> once the medium has refused a write.
    /// <paramref name="marks"/> are the header's tree marks: a tree's own on its root, zeros on every other page.</summary>
    PagePointer Write(PageKind kind, ReadOnlySpan<byte> body, byte flags, ushort entries, uint next, TreeMarks marks);

    /// <summary>A page the tree no longer references.</summary>
    void Release(PagePointer page);
}
