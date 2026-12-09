// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>What a changing statement's reservation is sized to (2.2.1.6 R2): <see cref="Pages"/>, the pages it writes
/// itself, and <see cref="Releases"/>, the pages it stops referencing — each a change to the LEDGER (<c>released</c> or
/// <c>freed</c>, R2, R4), so a statement that drops a long overflow chain needs ledger pages for every page of it.</summary>
internal readonly record struct StatementBound(int Pages, int Releases)
{
    /// <summary>The bound of the pending edits of <paramref name="trees"/>: every page their flushes will write and every
    /// page their edits superseded (both known before the statement begins, <see cref="BTree"/>).</summary>
    public static StatementBound Of(params ReadOnlySpan<BTree> trees)
    {
        int pages = 0, releases = 0;
        foreach (var tree in trees)
        {
            pages += tree.PagesToWrite;
            releases += tree.Superseded.Count;
        }
        return new StatementBound(pages, releases);
    }
}
