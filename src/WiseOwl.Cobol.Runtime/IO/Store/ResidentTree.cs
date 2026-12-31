// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>A <see cref="BTree"/> that holds every node in memory: the
/// ledger, read whole at every adoption anyway (<see cref="Ledger"/>). A flushed node stays in memory beside its page, so the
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
    /// <see cref="PageCheck.Whole"/>, or what the first page that did not verify found, <see cref="PageCheck.Unreadable"/>
    /// when the medium refused the read, so a caller (the OPEN's adoption rule) can tell a refusal from damage.</summary>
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

    /// <summary>The tree keeps every node in memory.</summary>
    private protected override bool KeepsNodes => true;

    /// <summary>A second handle on this tree as its last flush left it, whose edits leave this one untouched (the nodes are
    /// shared and never changed in place).</summary>
    public ResidentTree Fork() => new(File, Order, FlushedRoot) { _countedRoot = _countedRoot, _pageCount = _pageCount };

    /// <summary><see cref="BTree.Put(ReadOnlySpan{byte}, ReadOnlySpan{byte})"/>; true when the key was absent. The tree reads nothing, so the change cannot be refused.</summary>
    public bool Set(ReadOnlySpan<byte> key, ReadOnlySpan<byte> value)
    {
        if (Put(key, value, out bool isNew) != StoreStatus.Ok) throw new InvalidOperationException("a resident tree's change was refused");
        return isNew;
    }

    /// <summary>Delete <paramref name="key"/>; false when it is absent.</summary>
    public bool Remove(ReadOnlySpan<byte> key)
    {
        if (Delete(key, out bool deleted) != StoreStatus.Ok) throw new InvalidOperationException("a resident tree's change was refused");
        return deleted;
    }

    /// <summary>The leaf that holds <paramref name="key"/> in the pending edit's view, and where; null when the key is absent.</summary>
    public BTreeNode? Holding(ReadOnlySpan<byte> key, out int index)
    {
        index = 0;
        if (ViewRoot.Node is not { } node) return null;
        var probe = new KeySearch.KeyProbe(Order, key, prefix: false);
        while (!node.IsLeaf) node = node.Child(KeySearch.Bound(node, probe, orEqual: true)).Node!;
        index = KeySearch.Bound(node, probe, orEqual: false);
        return index < node.Count && probe.Against(node.Key(index)) == 0 ? node : null;
    }

    /// <summary>The number of the tree's pages, as its last flush left it: counted once for each flush.</summary>
    public int PageCount
    {
        get
        {
            var root = FlushedRoot.Node;
            if (!ReferenceEquals(root, _countedRoot)) (_countedRoot, _pageCount) = (root, root is null ? 0 : CountPages(root));
            return _pageCount;
        }
    }

    private BTreeNode? _countedRoot;
    private int _pageCount;

    private static int CountPages(BTreeNode node)
    {
        int pages = 1;
        for (int i = 0; !node.IsLeaf && i < node.ChildCount; i++) pages += CountPages(node.Child(i).Node!);
        return pages;
    }

    /// <summary>The tree's pages, as its last flush left it.</summary>
    public List<PagePointer> Pages()
    {
        var pages = new List<PagePointer>();
        CollectPages(FlushedRoot, pages);
        return pages;
    }

    /// <summary>The tree's leaves in key order, in the pending edit's view.</summary>
    public IEnumerable<BTreeNode> Leaves() => ViewRoot.Node is { } root ? Leaves(root) : [];

    /// <summary>The subtree at <paramref name="pointer"/>, every node read into memory. A node read from a page is never
    /// changed, so an internal node's in-memory children are set on another node over the same page.</summary>
    private static BTreeChild LoadAll(PagedFile file, PagePointer pointer, int depth)
    {
        if (depth > MaxDepth) throw new TornPage(PageCheck.ChecksumFails);
        var node = Fetch(file, pointer);
        if (!node.IsLeaf)
        {
            var children = new BTreeNode[node.ChildCount];
            for (int i = 0; i < children.Length; i++) children[i] = LoadAll(file, node.Child(i).Pointer, depth + 1).Node!;
            node = node.WithChildren(children);
        }
        return new BTreeChild(pointer, node);
    }

    private static void CollectPages(BTreeChild c, List<PagePointer> into)
    {
        if (c.Node is not { } node) return;
        into.Add(c.Pointer);
        if (!node.IsLeaf)
            for (int i = 0; i < node.ChildCount; i++) CollectPages(node.Child(i), into);
    }

    private static IEnumerable<BTreeNode> Leaves(BTreeNode node)
    {
        if (node.IsLeaf)
        {
            yield return node;
            yield break;
        }
        for (int i = 0; i < node.ChildCount; i++)
            foreach (var leaf in Leaves(node.Child(i).Node!)) yield return leaf;
    }
}
