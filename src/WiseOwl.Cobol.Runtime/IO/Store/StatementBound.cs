// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>What a changing statement's reservation is sized to: <see cref="Pages"/>, the pages it writes
/// itself, and <see cref="Releases"/>, the pages it stops referencing, each a change to the ledger (<c>released</c> or
/// <c>freed</c>), so a statement that drops a long overflow chain needs ledger pages for every page of it.</summary>
internal readonly record struct StatementBound(int Pages, int Releases)
{
    /// <summary>The bound of the pending edits of <paramref name="trees"/>: every page their flushes will write and every
    /// page their edits superseded (both known before the statement begins, <see cref="BTree"/>).</summary>
    public static StatementBound Of(params ReadOnlySpan<BTree> trees)
    {
        var bound = default(StatementBound);
        foreach (var tree in trees) bound = bound.With(tree);
        return bound;
    }

    /// <summary>The bound with the pending edit of <paramref name="tree"/> too.</summary>
    public StatementBound With(BTree tree) => new(Pages + tree.PagesToWrite, Releases + tree.Superseded.Count);
}
