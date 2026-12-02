// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>A <see cref="BTree"/> read page by page (docs/rearchitecture/DESIGN-runtime-library.md 2.2.1.4): a walk reads the
/// nodes it needs, and the tree keeps none past a flush — the prime and alternate trees of an INDEXED file, the record-number
/// tree of a RELATIVE file, the FREE tree (2.2.1.6 R2), and the TRANSACTIONS, UNDO and HOLDINGS trees of 2.2.1.10.</summary>
internal sealed class PagedTree : BTree
{
    /// <summary>A tree whose root is <paramref name="root"/> (<see cref="PagePointer.None"/>: empty), read page by page.</summary>
    public PagedTree(PagedFile file, IKeyOrder order, PagePointer root) : base(file, order, new BTreeChild(root, null))
    {
    }

    /// <summary>The page alone: the node is read again from it when a walk needs it.</summary>
    private protected override BTreeChild Retained(BTreeChild flushed) => new(flushed.Pointer, null);

    /// <summary>Take <paramref name="root"/> — the root the store adopted at a coherent entry (2.2.1.7: another run unit's
    /// statement moved page 2) — as this tree's. A cursor positioned under the old root re-seeks from its key at its
    /// next step, so it never walks the superseded path, whose pages that run unit may already have reused.</summary>
    public void Adopt(PagePointer root)
    {
        if (HasPendingChanges) throw new InvalidOperationException("a tree with a pending edit adopts nothing");
        if (root == Root) return;
        Rebase(new BTreeChild(root, null));
    }
}
