// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>Where a tree's changed pages go: a statement's reservation, which stamps each page with the
/// statement's generation, and the pages the tree stops referencing (released or freed by the ledger's rule).</summary>
internal interface IPageSink
{
    /// <summary>Write a new page; its POINTER, or <see cref="PagePointer.None"/> once the medium has refused a write.
    /// <paramref name="page"/> is the whole page with its body in place; the sink writes the header into it and nobody changes it afterwards.
    /// <paramref name="marks"/> are the header's tree marks: a tree's own on its root, zeros on every other page.</summary>
    PagePointer Write(PageKind kind, byte[] page, byte flags, ushort entries, uint next, TreeMarks marks);

    /// <summary>A page the tree stops referencing.</summary>
    void Release(PagePointer page);
}
