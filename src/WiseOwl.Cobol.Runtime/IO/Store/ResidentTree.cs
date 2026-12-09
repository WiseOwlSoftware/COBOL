// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>A <see cref="BTree"/> that holds every node in memory (docs/rearchitecture/DESIGN-runtime-library.md 2.2.1.6 R2): the
/// LEDGER, read whole at every adoption anyway (<see cref="Ledger"/>). A flushed node stays in memory beside its page, so the
/// tree lists its own pages and its entries without reading, and a <see cref="Fork"/> shares every node (none is ever
/// changed in place: an edit copies the nodes on its path).</summary>
internal sealed class ResidentTree : BTree
{
    private ResidentTree(PagedFile file, IKeyOrder order, BTreeChild root) : base(file, order, root)
    {
    }

    /// <summary>An empty tree.</summary>
    public static ResidentTree Empty(PagedFile file, IKeyOrder order) => new(file, order, default);

    /// <summary>Read the whole tree at <paramref name="root"/> into memory, every page verified through its stamp:
    /// <see cref="PageCheck.Whole"/>, or what the first page that did not verify found — <see cref="PageCheck.Unreadable"/>
    /// when the medium refused the read, so a caller can tell a refusal from damage (2.2.1.6 R6 step 3).</summary>
    public static PageCheck Load(PagedFile file, IKeyOrder order, PagePointer root, out ResidentTree? tree)
    {
        try
        {
            tree = new ResidentTree(file, order, root.IsNone ? default : LoadAll(file, root, 0));
            return PageCheck.Whole;
        }
        catch (TornPage torn)
        {
            tree = null;
            return torn.Check;
        }
    }

    /// <summary>The page and the node: the tree keeps every node in memory.</summary>
    private protected override BTreeChild Retained(BTreeChild flushed) => flushed;

    /// <summary>A second handle on this tree as its last flush left it, whose edits leave this one untouched (the nodes are
    /// shared and never changed in place).</summary>
    public ResidentTree Fork() => new(File, Order, FlushedRoot);

    /// <summary>The tree's pages, as its last flush left it.</summary>
    public List<PagePointer> Pages()
    {
        var pages = new List<PagePointer>();
        CollectPages(FlushedRoot, pages);
        return pages;
    }

    /// <summary>The tree's entries in key order, as its last flush left it; an overflow value (which the ledger's short
    /// values never are) is <c>null</c>.</summary>
    public IEnumerable<(byte[] Key, byte[]? Value)> Entries() => Entries(FlushedRoot);

    /// <summary>The subtree at <paramref name="pointer"/>, every node read into memory. A node read from a page is never
    /// changed, so an internal node's in-memory children are set on a copy that carries the same page.</summary>
    private static BTreeChild LoadAll(PagedFile file, PagePointer pointer, int depth)
    {
        if (depth > MaxDepth) throw new TornPage(PageCheck.ChecksumFails);
        var node = Fetch(file, pointer);
        if (!node.IsLeaf)
        {
            var whole = node.Clone();
            whole.Page = pointer;
            for (int i = 0; i < whole.Children.Count; i++)
                whole.Children[i] = LoadAll(file, whole.Children[i].Pointer, depth + 1);
            node = whole;
        }
        return new BTreeChild(pointer, node);
    }

    private static void CollectPages(BTreeChild c, List<PagePointer> into)
    {
        if (c.Node is not { } node) return;
        into.Add(c.Pointer);
        if (!node.IsLeaf)
            foreach (var child in node.Children) CollectPages(child, into);
    }

    private static IEnumerable<(byte[] Key, byte[]? Value)> Entries(BTreeChild c)
    {
        if (c.Node is not { } node) yield break;
        if (node.IsLeaf)
        {
            for (int i = 0; i < node.Keys.Count; i++) yield return (node.Keys[i], node.Slots[i].Inline);
            yield break;
        }
        foreach (var child in node.Children)
            foreach (var entry in Entries(child)) yield return entry;
    }
}
